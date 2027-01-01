-- Player spellbook and consumable use are separate sources of cooldowns.
local _,A=...
if not A.active then return end
local spells,byID,listed,shortlist,pending={},{},{},{},{}
local confirmedAtEvent,globalAtEvent,castAt,opaque={},{},{},{}
local SHOOT=5019
local wandUntil=0
local function wandClass()
    return A.class=="MAGE" or A.class=="PRIEST" or A.class=="WARLOCK"
end
function A.wandRepeat(on)
    if wandClass() then
        wandUntil=on and math.huge or GetTime()+.35
    end
end
local stones={
    {name="Soulstone",icon="Interface\\Icons\\INV_Misc_Orb_04",seconds=1800,
        items={5232,16892,16893,16895,16896},effects={20707,20762,20763,20764,20765}},
    {name="Healthstone",icon="Interface\\Icons\\INV_Stone_04",seconds=120,
        items={5512,5511,5509,5510,9421,19004,19005,19006,19007,19008,19009,19010,19011,19012,19013},
        effects={6262,6263,5720,5723,11732,23468,23469,23470,23471,23472,23473,23474,23475,23476,23477}},
}
local effects,itemTypes={},{}
for _,s in ipairs(stones) do
    for _,id in ipairs(s.effects) do effects[id]=s end
    for _,id in ipairs(s.items) do itemTypes[id]=s end
end
local function read(fn,...)
    if not fn then return end
    local ok,v,w=pcall(fn,...)
    if ok then return A.good(v),A.good(w) end
end
local function clock()
    return GetServerTime and GetServerTime() or time and time() or GetTime()
end
local function list(name)
    if not listed[name] then
        A.cdList[#A.cdList+1]=name
        listed[name]=true
    end
end
local function include(id,name,icon)
    if not id or id==1283885 or id==61304 or not name or effects[id] or byID[id] then return end
    local v={id=id,name=name,icon=icon}
    byID[id]=v
    spells[#spells+1]=v
    local base=read(C_Spell and C_Spell.GetSpellBaseCooldown or GetSpellBaseCooldown,id)
    if type(base)=="number" and base>0 then list(name) end
end
local function indexBook()
    local api=C_SpellBook
    if not (api and api.GetNumSpellBookSkillLines and api.GetSpellBookItemInfo) then
        if not (GetNumSpellTabs and GetSpellTabInfo and GetSpellBookItemInfo) then return end
        for tab=1,GetNumSpellTabs() do
            local _,_,offset,count=GetSpellTabInfo(tab)
            for slot=offset+1,offset+count do
                local kind,id=read(GetSpellBookItemInfo,slot,BOOKTYPE_SPELL or "spell")
                if kind=="SPELL" and id and not read(IsPassiveSpell,id) then
                    local v=read(C_Spell.GetSpellInfo,id)
                    if v then include(id,v.name,v.iconID) end
                end
            end
        end
        return
    end
    local bank=Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player or 0
    local kind=Enum and Enum.SpellBookItemType
    for tab=1,read(api.GetNumSpellBookSkillLines) or 0 do
        local line=read(api.GetSpellBookSkillLineInfo,tab)
        if line and not line.isGuild and (not line.offSpecID or line.offSpecID==0) then
            for j=1,line.numSpellBookItems or 0 do
                local slot=(line.itemIndexOffset or 0)+j
                local e=read(api.GetSpellBookItemInfo,slot,bank)
                if e and not e.isOffSpec and not e.isPassive and not e.isFutureSpell
                    and (not kind or not e.itemType or e.itemType==kind.Spell) then
                    local id=e.spellID or e.spellId or e.actionID
                    local v=id and read(C_Spell.GetSpellInfo,id)
                    include(id,v and v.name or e.name,v and v.iconID or e.iconID)
                end
            end
        end
    end
end
local function trained(id)
    local api=C_SpellBook or {}
    return read(api.IsSpellKnownOrInSpellBook,id) or read(api.IsSpellKnown,id)
        or read(IsPlayerSpell,id) or read(IsSpellKnown,id)
end
function A.cooldownBook()
    if not shortlist[1] then for i,name in ipairs(A.cdList) do shortlist[i]=name end end
    spells,byID,listed,A.cdList={},{},{},{}
    confirmedAtEvent,globalAtEvent,opaque={},{},{}
    if A.class=="WARLOCK" then list("Soulstone") end
    list("Healthstone")
    for _,name in ipairs(shortlist) do
        list(name)
        local v=read(C_Spell.GetSpellInfo,name)
        if v and v.spellID and trained(v.spellID) then include(v.spellID,name,v.iconID) end
    end
    A.call("Cooldown book",indexBook)
    for name,id in pairs(A.db.extras or {}) do
        local v=read(C_Spell.GetSpellInfo,id)
        if v and v.name==name and (byID[id] or trained(id) or A.sessionSpells and A.sessionSpells[id]) then
            include(id,name,v.iconID) list(name)
        end
    end
    A.cdKnown=spells
end

-- Remember the stone's use effect and texture before the last item vanishes.
function A.stoneBags()
    local c=C_Container
    if not c or not c.GetContainerItemID then return end
    for _,s in ipairs(stones) do s.bag=nil end
    for bag=0,NUM_BAG_SLOTS or 4 do
        for slot=1,c.GetContainerNumSlots(bag) do
            local id=A.good(c.GetContainerItemID(bag,slot))
            local s=itemTypes[id]
            if s then
                s.bag,s.slot,s.item=bag,slot,id
                s.icon=read(C_Item and C_Item.GetItemIconByID,id) or s.icon
                local _,spellID=read(C_Item and C_Item.GetItemSpell or GetItemSpell,id)
                if spellID and spellID~=0 then effects[spellID]=s s.effect=spellID end
            end
        end
    end
end
local function remember(s,left,estimate)
    local saved=A.db.stoneTimers
    if not saved then saved={} A.db.stoneTimers=saved end
    saved[s.name]={expires=clock()+left,estimate=estimate,icon=s.icon,effect=s.effect,item=s.item}
end
-- Reconnect an already active, personally applied Soulstone on login.
-- A teammate's protection on the player says nothing about our cooldown.
function A.recoverSoulstone(unit)
    if A.class~="WARLOCK" or not C_UnitAuras then return end
    local saved=A.db.stoneTimers and A.db.stoneTimers.Soulstone
    if saved and saved.expires>clock() then return end
    local a=read(C_UnitAuras.GetAuraDataBySpellName,unit,"Soulstone Resurrection","HELPFUL")
    if not a or A.good(a.sourceUnit)~="player" then return end
    local finish,duration=A.good(a.expirationTime),A.good(a.duration)
    if type(finish)~="number" or type(duration)~="number" or duration<=0 then return end
    local s=stones[1]
    local left=finish-duration+s.seconds-GetTime()
    if left>0 and left<=s.seconds then
        s.icon=A.good(a.icon) or s.icon
        remember(s,left,true)
    end
end
function A.cooldownCast(id)
    if not id then return end
    if id==SHOOT then
        wandUntil=math.max(wandUntil,GetTime()+3)
        return
    end
    castAt[id]=GetTime()
    local v=read(C_Spell.GetSpellInfo,id)
    local name=v and A.good(v.name)
    local s=effects[id] or name=="Soulstone Resurrection" and stones[1] or name=="Healthstone" and stones[2]
    if s then
        s.effect=id
        s.icon=v and A.good(v.iconID) or s.icon
        list(s.name)
        remember(s,s.seconds,true)
    elseif name and not byID[id] then
        -- Success can be sent before the server starts the timer. Retry in
        -- the regular update even when the cast did not appear in the book.
        pending[id]={name=name,id=id,icon=A.good(v.iconID),untilTime=GetTime()+4}
    end
end
local function seconds(start,len,now)
    if type(start)=="number" and type(len)=="number" and start>0 and len>0 then
        local left=start+len-now
        if left>0 then return left end
    end
end
local function itemTime(fn,now,...)
    if not fn then return end
    local ok,start,len,enabled=pcall(fn,...)
    if not ok or not A.safe(start) then return end
    if type(start)=="table" then
        local t=start
        start,len,enabled=t.startTime,t.duration,t.isEnabled
    end
    start,len,enabled=A.good(start),A.good(len),A.good(enabled)
    -- A stone never has a wand-length use cooldown. Test the whole
    -- duration, preserving even the last fraction of a real stone timer.
    if enabled==false or enabled==0 or type(len)~="number" or len<=3 then return end
    return seconds(start,len,now)
end
local function stoneTime(s,now)
    local saved=A.db.stoneTimers and A.db.stoneTimers[s.name]
    if saved then
        s.effect=s.effect or saved.effect
        s.item=s.item or saved.item
        if not s.bag and saved.icon then s.icon=saved.icon end
    end
    local c=C_Container or {}
    local function byItem(id)
        return itemTime(c.GetItemCooldown,now,id)
            or itemTime(C_Item and C_Item.GetItemCooldown,now,id)
            or itemTime(C_Spell.GetItemCooldown,now,id) or itemTime(GetItemCooldown,now,id)
    end
    local left
    if s.bag and read(c.GetContainerItemID,s.bag,s.slot)==s.item then
        left=itemTime(c.GetContainerItemCooldown,now,s.bag,s.slot)
    end
    left=left or s.item and byItem(s.item)
    if not left and s.effect then left=itemTime(C_Spell.GetSpellCooldown,now,s.effect) end
    -- IDs still work after consumption on clients exposing shared cooldowns.
    if not left and (not s.nextScan or now>=s.nextScan) then
        s.nextScan=now+1
        for _,id in ipairs(s.items) do
            left=byItem(id)
            if left then s.item=id break end
        end
    end
    if left then
        list(s.name)
        if not saved or saved.estimate or math.abs(saved.expires-clock()-left)>1 then remember(s,left,false) end
        return left,false
    end
    if saved then
        local remaining=saved.expires-clock()
        if remaining>0 and remaining<=s.seconds+1 then return remaining,true end
        A.db.stoneTimers[s.name]=nil
    end
end
-- isOnGCD is only trustworthy inside SPELL_UPDATE_COOLDOWN. Capture
-- the public flags then, never a secret duration or guessed cast timer.
function A.cooldownEvent()
    local function check(id)
        local s=read(C_Spell.GetSpellCooldown,id)
        globalAtEvent[id]=s and A.safe(s.isOnGCD) and s.isOnGCD==true and GetTime() or nil
        confirmedAtEvent[id]=s and A.safe(s.isActive) and s.isActive==true and
            A.safe(s.isOnGCD) and s.isOnGCD==false and
            not (A.safe(s.isEnabled) and s.isEnabled==false) or nil
    end
    for _,v in ipairs(spells) do check(v.id) end
    for id in pairs(pending) do check(id) end
end
-- A DurationObject can exist even for a zero-span cooldown. The return
-- value may be secret, so the mere existence of an object is not evidence.
local function durationTime(api,id,active)
    local dur=read(api.GetSpellCooldownDuration,id,true) -- excludes GCD
    if not dur or not dur.GetRemainingDuration then return end
    local zero
    if dur.IsZero then
        local ok,v=pcall(dur.IsZero,dur)
        if ok and A.safe(v) and type(v)=="boolean" then zero=v end
    end
    if zero==true then return end
    local ok,val=pcall(dur.GetRemainingDuration,dur)
    if not ok then return end
    if A.safe(val) then
        if type(val)=="number" and val>0 then return val end
        return
    end
    -- Never draw unknown-duration icons merely because the client
    -- returned a secret number. Require both public evidence of active
    -- cooldown, and either a readable nonzero span or public non-GCD
    -- confirmation from the actual cooldown event.
    if active==true and (zero==false or confirmedAtEvent[id]) then return nil,dur end
end
local function matches(info,start,len)
    if not info then return false end
    local a,b=A.good(info.startTime),A.good(info.duration)
    return type(a)=="number" and type(b)=="number" and b>0
        and math.abs(a-start)<.03 and math.abs(b-len)<.03
end
local function spellTime(id,now,gcd)
    if id==1283885 or id==61304 or id==SHOOT then return end
    local api=C_Spell
    local charges=read(api.GetSpellCharges,id)
    if charges and A.good(charges.currentCharges) and A.good(charges.maxCharges)
        and charges.currentCharges<charges.maxCharges then
        local start,len=A.good(charges.cooldownStartTime),A.good(charges.cooldownDuration)
        local left=seconds(start,len,now)
        if left then return left,nil,start,len end
    end
    local s=read(api.GetSpellCooldown,id)
    local active=s and A.safe(s.isActive) and s.isActive==true or false
    if s and ((A.safe(s.isActive) and s.isActive==false) or
        (A.safe(s.isEnabled) and s.isEnabled==false)) then return end
    local start,len=s and A.good(s.startTime),s and A.good(s.duration)
    if type(start)=="number" and type(len)=="number" then
        local left=seconds(start,len,now)
        if not left then return end
        -- A matched global or wand timer is final. Never let an alternative
        -- duration query turn it back into a spell-specific icon.
        if matches(gcd.current,start,len) or matches(gcd.legacy,start,len)
            or matches(gcd.shoot,start,len) then return end
        if len<=3 then
            if globalAtEvent[id] and now-globalAtEvent[id]<3 then return end
            local used=castAt[id] and math.abs(castAt[id]-start)<.45
            if not used and (len<=1.6 or gcd.wand) then return end
        end
        return left,nil,start,len
    end
    if globalAtEvent[id] and now-globalAtEvent[id]<3 then return end
    local left,dur=durationTime(api,id,active)
    if left or dur then return left,dur,nil,nil,true end
end
function A.eachCooldown(show)
    local now=GetTime()
    -- An inactive table for one GCD identifier must not mask the other.
    local gcd={current=read(C_Spell.GetSpellCooldown,1283885),
        legacy=read(C_Spell.GetSpellCooldown,61304),
        shoot=wandClass() and read(C_Spell.GetSpellCooldown,SHOOT),
        wand=wandClass() and (now<wandUntil or read(C_Spell.IsAutoRepeatSpell or IsAutoRepeatSpell,SHOOT)==true)}
    local visible,rows,shared={},{},{}
    local function emit(name,icon,left,dur,approx,start,len)
        if visible[name] or A.db.hiddenCD[name] then return end
        visible[name]=true
        -- Collapse indistinguishable public timers only: same icon and
        -- actual start/duration. Distinct spells remain listed in the
        -- tooltip. Do not guess shared cooldowns from secret values.
        local signature
        if A.safe(icon) and (type(icon)=="number" or type(icon)=="string") and type(start)=="number" and type(len)=="number" then
            signature=tostring(icon)..":"..string.format("%.3f:%.3f",start,len)
        end
        local row=signature and shared[signature]
        if row then row.names[#row.names+1]=name return end
        row={icon=icon,left=left,dur=dur,approx=approx,names={name}}
        rows[#rows+1]=row
        if signature then shared[signature]=row end
    end
    for _,s in ipairs(stones) do
        if s==stones[2] or A.class=="WARLOCK" or s.effect or (A.db.stoneTimers and A.db.stoneTimers[s.name]) then
            local ok,left,approx=pcall(stoneTime,s,now)
            if ok and left then emit(s.name,s.icon,left,nil,approx) end
        end
    end
    local candidates,unknown,counts={},{},{}
    local function check(v)
        local left,dur,start,len,private=spellTime(v.id,now,gcd)
        if not left and not dur then return end
        local key
        if private then
            -- Several unrelated actions can be reported active at once
            -- without public durations. Count distinct names, not ranks.
            key="private"
        elseif len and len<=3 then
            key=string.format("%.2f:%.2f",start,len)
        end
        if key and not (private and opaque[v.id] and opaque[v.id].real) then
            local names=unknown[key] or {}
            unknown[key]=names
            if not names[v.name] then names[v.name]=true counts[key]=(counts[key] or 0)+1 end
        end
        candidates[#candidates+1]={spell=v,left=left,dur=dur,start=start,len=len,key=key}
    end
    local nextOpaque={}
    local function publish(entry)
        local v,left,dur,start,len=entry.spell,entry.left,entry.dur,entry.start,entry.len
        local key=entry.key
        if key=="private" then
            local state=opaque[v.id] or {since=now}
            nextOpaque[v.id]=state
            if castAt[v.id] and now-castAt[v.id]<.65 then state.real=true state.suppressed=false end
            if not state.real then
                if gcd.wand or (counts[key] or 0)>=4 then state.suppressed=true end
                if state.suppressed or now-state.since<.18 then return end
                state.real=true
            end
        elseif key and counts[key]>=4 and not (castAt[v.id] and math.abs(castAt[v.id]-start)<.45) then
            return
        end
        if not listed[v.name] or not byID[v.id] then
            include(v.id,v.name,v.icon)
            list(v.name)
            A.db.extras=A.db.extras or {}
            A.db.extras[v.name]=v.id
        end
        if pending[v.id] then
            A.sessionSpells=A.sessionSpells or {}
            A.sessionSpells[v.id]=true
        end
        pending[v.id]=nil
        emit(v.name,v.icon,left,dur,nil,start,len)
    end
    for _,v in ipairs(spells) do pcall(check,v) end
    for id,v in pairs(pending) do
        if now>v.untilTime or byID[id] then pending[id]=nil else pcall(check,v) end
    end
    for _,entry in ipairs(candidates) do pcall(publish,entry) end
    opaque=nextOpaque
    A.cooldownVisible=visible
    A.cooldownSnapshot={}
    for _,row in ipairs(rows) do
        local name=table.concat(row.names," / ")
        A.cooldownSnapshot[#A.cooldownSnapshot+1]=name..(row.left and (" ("..math.ceil(row.left).."s)") or " (native)")
        show(row.icon,row.left,row.dur,row.approx,name,row.names)
    end
end
