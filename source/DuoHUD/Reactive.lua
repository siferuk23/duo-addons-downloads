-- Contextual alerts: exact secure actions only out of combat; visual reminders in combat.
-- Actual party dispels use the stable secure party cards (PartyClicks.lua).
local _,A=...
if not A.active then return end
local R={plan={},dirty=true}
A.reactive=R
local function read(fn,...)
    if type(fn)~="function" then return end
    local ok,a,b,c=pcall(fn,...)
    if ok then
        if A.safe(a) and A.safe(b) and A.safe(c) then return a,b,c end
    end
end
local function public(v) if A.safe(v) then return v end end
local function num(v)
    v=public(v)
    return type(v)=="number" and v==v and v>=0 and v<math.huge and v or nil
end
local function set(...)
    local t={} for _,v in ipairs({...}) do t[v]=true end return t
end
local broad=set("HORROR","FEARED","STUNNED","CHARMED","ASLEEP","POLYMORPH","SAPPED","BLINDED","GOUGED","INCAP","DISORIENTED","ROOTED","SNARED","FROZEN")
local fear=set("FEARED","CHARMED","ASLEEP")
local movement=set("ROOTED","SNARED")
local stunroot=set("STUNNED","ROOTED","FROZEN")
-- Only advertise confirmed CC match; e.g. Vanish, Evasion, Deterrence
-- and ordinary Free Action Potions do not generally break existing hard CC.
local breaks={
    {"Will of the Forsaken",7744,fear,1},
    {"Escape Artist",20589,movement,1},
    {"Will to Survive",59752,set("STUNNED"),1},
    {"Vanish",1856,movement,3},
    {"Berserker Rage",18499,set("FEARED","SAPPED","INCAP","GOUGED"),1,"berserker"},
    {"Blink",1953,stunroot,1},
    {"Blessing of Freedom",1044,movement,1},
    {"Stoneform",20594,set("BLINDED"),2},
    {"Divine Shield",642,broad,4},
    {"Ice Block",11958,movement,4}, -- Classic spellbook may resolve the actual rank by name.
}
local defensives={
    DRUID={{"Barkskin",22812}},
    WARRIOR={{"Last Stand",12975},{"Shield Wall",871,"defensive"}},
    ROGUE={{"Evasion",5277}}, MAGE={{"Ice Barrier",11426}},
    PRIEST={{"Power Word: Shield",17}},
    PALADIN={{"Divine Protection",498}},
    HUNTER={{"Deterrence",19263}}, SHAMAN={}, WARLOCK={{"Sacrifice",7812}},
}
local dispels={
    DRUID={{"Abolish Poison",2893,set("Poison")},{"Cure Poison",8946,set("Poison")},{"Remove Curse",2782,set("Curse")}},
    PRIEST={{"Dispel Magic",527,set("Magic")},{"Abolish Disease",552,set("Disease")},{"Cure Disease",528,set("Disease")}},
    MAGE={{"Remove Lesser Curse",475,set("Curse")},{"Remove Curse",475,set("Curse")}},
    PALADIN={{"Cleanse",4987,set("Magic","Poison","Disease")},{"Purify",1152,set("Poison","Disease")}},
    SHAMAN={{"Cure Poison",526,set("Poison")},{"Cure Disease",2870,set("Disease")},{"Cleanse Spirit",51886,set("Curse")}},
    WARLOCK={{"Devour Magic",19505,set("Magic"),"pet"}},
}
local potionRanks={["Minor Healing Potion"]=1,["Lesser Healing Potion"]=2,["Healing Potion"]=3,["Greater Healing Potion"]=4,["Superior Healing Potion"]=5,["Major Healing Potion"]=6}
local manaRanks={["Minor Mana Potion"]=1,["Lesser Mana Potion"]=2,["Mana Potion"]=3,["Greater Mana Potion"]=4,["Superior Mana Potion"]=5,["Major Mana Potion"]=6}
local stones={ [5512]=1,[19004]=1,[19005]=1,[5511]=2,[19006]=2,[19007]=2,[5509]=3,[19008]=3,[19009]=3,[5510]=4,[19010]=4,[19011]=4,[9421]=5,[19012]=5,[19013]=5 }
local insignia={[274444]=true,[274445]=true}
local healTrinkets={[833]=true} -- Lifestone; additional direct heals require explicit tooltip evidence.
local cocoon=276895
-- Confirmed instant-use items; do not treat food, bandages or self-stun
-- shields as emergency heals. Same potion family has a shared cooldown.
local extraPotions={[268881]=1,[268882]=2,[268883]=3,[282011]=7,[18253]=7}
local otherHeals={[11951]=true,[11952]=true}
local instantHeals={DRUID={{"Frenzied Regeneration",22842,"bear"}},PRIEST={{"Desperate Prayer",13908}},PALADIN={{"Lay on Hands",633}},SHAMAN={},WARRIOR={},ROGUE={},MAGE={},WARLOCK={},HUNTER={}}
-- Only entries confirmed learned in this character's spellbook are bound.
local recovery={
    DRUID={{"Innervate",29166}},
    PRIEST={{"Dispersion",47585,"Defence + mana"}},
    SHAMAN={{"Mana Tide Totem",16190}},
    MAGE={{"Evocation",12051,"Channel"}},
    HUNTER={{"Aspect of the Viper",34074,"Changes aspect"}},
    PALADIN={{"Seal of Wisdom",20166,"Melee • changes seal"}},
    WARLOCK={{"Dark Pact",18220,"Pet mana"},{"Life Tap",1454,"Costs health"}},
}
local resourceAbilities={
    ROGUE={{"Adrenaline Rush",13750,3,"Energy regeneration"}},
    WARRIOR={{"Bloodrage",2687,1,"Costs health"}},
    DRUID={{"Enrage",5229,1,"Armour penalty"}},
}
local resourceItems={
    ["Thistle Tea"]={3,1},["Rage Potion"]={1,1},["Great Rage Potion"]={1,2},["Mighty Rage Potion"]={1,3},
}
local gems={["Mana Agate"]=1,["Mana Jade"]=2,["Mana Citrine"]=3,["Mana Ruby"]=4}
-- Exact Classic/Forever items are recognised even while their tooltip is loading.
local healIDs={[118]={"Minor Healing Potion",1},[858]={"Lesser Healing Potion",2},[929]={"Healing Potion",3},
    [1710]={"Greater Healing Potion",4},[3928]={"Superior Healing Potion",5},[13446]={"Major Healing Potion",6}}
local manaIDs={[2455]={"Minor Mana Potion",1},[3385]={"Lesser Mana Potion",2},[3827]={"Mana Potion",3},
    [6149]={"Greater Mana Potion",4},[13443]={"Superior Mana Potion",5},[13444]={"Major Mana Potion",6}}
local gemIDs={[5514]={"Mana Agate",1},[5513]={"Mana Jade",2},[8007]={"Mana Citrine",3},[8008]={"Mana Ruby",4}}
local scrollIDs={[213564]={"Scroll of Minor Evocation",1}}
-- Explicit scroll identity plus conservative positive self-mana tooltip checks.
-- Other Comprehension scrolls (weapon imbues, pets, etc.) are not recovery.
-- Some items (notably the Forever Minor Evocation scroll) can have a
-- positive restoration tooltip but are rest-only. The known ID is always
-- gated; explicit restrictions in any readable tooltip line also count.
local function restOnlyTip(tip)
    if type(tip)~="string" then return false end
    tip=tip:lower()
    for _,phrase in ipairs({"seated","sitting","sit down","out of combat","outside combat",
        "not in combat","cannot be used in combat","can't be used in combat",
        "cannot use in combat","cannot be used while in combat","can't be used while in combat"}) do
        if tip:find(phrase,1,true) then return true end
    end
    return false
end
R.restOnlyTip=restOnlyTip
local function recoveryTip(tip,name)
    if not tip then return end
    if tip:find("target",1,true) or tip:find("at the cost",1,true) or tip:find("sacrific",1,true) then return end
    local seated=tip:find("seated",1,true) or tip:find("sitting",1,true)
    local mana=tip:match("^use:%s*restores%s+([%d,.]+)%s+mana%s+over%s+[%d%.]+%s*sec")
    local combined=tip:match("^use:%s*restores%s+[%d,.]+%s+health%s+and%s+([%d,.]+)%s+mana%s+over%s+[%d%.]+%s*sec")
    local health=tip:match("^use:%s*restores%s+([%d,.]+)%s+health%s+over%s+[%d%.]+%s*sec")
    local function amount(n) return n and tonumber((n:gsub(",",""))) end
    if seated then
        if combined then return "drink",amount(combined),true end
        -- Only ordinary drinking/eating effects, not buff or random scrolls.
        if mana then return "drink",amount(mana) end
        if health then
            local both=tip:match("and%s+([%d,.]+)%s+mana")
            if both then return "drink",amount(both),true end
            return "food",amount(health)
        end
    elseif mana and not tip:find("damage",1,true)
        and not tip:find("stun",1,true) and not tip:find("requires a corpse",1,true) then
        return "manaOverTime",amount(mana)
    end
    if name and name:find("Bandage",1,true) and not tip:find("stun",1,true) then
        local n=tip:match("^use:%s*heals%s+([%d,.]+)%s+damage%s+over%s+[%d%.]+%s*sec")
        if n then return "bandage",amount(n) end
    end
end
R.recoveryTip=recoveryTip
local function directRestore(tip)
    if not tip then return end
    -- Only positive, immediate self-resource effects. In particular a rune
    -- that restores mana at the cost of life is NOT a health potion.
    for _,word in ipairs({"target","damage","stun"," over ","per sec","at the cost","sacrifice","consumes","requires a corpse"}) do
        if tip:find(word,1,true) then return end
    end
    local rest=tip:match("^use:%s*instantly restores%s+(.+)") or tip:match("^use:%s*restores%s+(.+)")
    if not rest then return end
    local kind=rest:match("^[%d,]+%s+to%s+[%d,]+%s+(%a+)") or rest:match("^[%d,]+%s+(%a+)")
    if kind=="health" or kind=="life" then return "heal" end
    if kind=="mana" then return "mana" end
    if kind=="energy" then return "resource",3 end
    if kind=="rage" then return "resource",1 end
end
local function verifiedHealTip(tip)
    if directRestore(tip)=="heal" then return true end
    return tip and tip:match("^use:%s*heals you for%s+[%d,]+")~=nil
        and not tip:find(" over ",1,true) and not tip:find("per sec",1,true)
        and not tip:find("damage",1,true) and not tip:find("stun",1,true)
end
R.directRestore=directRestore
R.verifiedHealTip=verifiedHealTip
local function spell(name,id,pet)
    local api=C_Spell or {}
    local info=read(api.GetSpellInfo,name)
    if type(info)~="table" and id then info=read(api.GetSpellInfo,id) end
    if type(info)~="table" then return nil end
    local n=public(info.name)
    local sid=num(info.spellID)
    -- The rankless English name is used in the secure macro. The highest
    -- learned matching book rank supplies the usable/cooldown query ID.
    local highest
    for _,v in ipairs(A.cdKnown or {}) do
        if v.name==name and type(v.id)=="number" and (not highest or v.id>highest) then highest=v.id end
    end
    sid=highest or sid
    if n~=name or not sid then return nil end
    if pet then
        if read(UnitExists,"pet")~=true then return nil end
        local found=false
        for i=1,NUM_PET_ACTION_SLOTS or 10 do if read(GetPetActionInfo,i)==name then found=true break end end
        if not found then return nil end
    elseif not (highest or A.trained and (A.trained(sid) or (id and A.trained(id)))) then return nil end
    return {id=sid,name=name,icon=public(info.iconID) or 134400,type="spell",pet=pet}
end
local function item(id,name,rank,kind,slot)
    return {id=id,name=name,rank=rank or 1,kind=kind,type="item",slot=slot,icon=read(C_Item and C_Item.GetItemIconByID,id) or 134400}
end
local function bagItems()
    local api=C_Container
    if not api or not api.GetContainerNumSlots or not api.GetContainerItemInfo then return {} end
    local found={}
    for bag=0,NUM_BAG_SLOTS or 4 do
        local slots=num(read(api.GetContainerNumSlots,bag)) or 0
        for index=1,slots do
            local data=read(api.GetContainerItemInfo,bag,index)
            if type(data)=="table" then
                local id=num(data.itemID)
                if id and not found[id] then found[id]=true end
            end
        end
    end
    return found
end
local function getItemName(id)
    local n=read(C_Item and C_Item.GetItemNameByID,id) or read(C_Item and C_Item.GetItemInfo,id)
    if not n then read(C_Item and C_Item.RequestLoadItemDataByID,id) end
    return n
end
local function useTip(t)
    if type(t)~="table" or type(public(t.lines))~="table" then return nil end
    local text,restOnly
    for _,l in ipairs(t.lines) do
        if type(public(l))=="table" and type(public(l.leftText))=="string" then
            local s=l.leftText:lower():gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r",""):gsub("^%s+","")
            if not text and s:find("^use:") then text=s end
            if restOnlyTip(s) then restOnly=true end
        end
    end
    return text,not not restOnly
end
local function itemTooltip(slot)
    return useTip(read(C_TooltipInfo and C_TooltipInfo.GetInventoryItem,"player",slot))
end
local function consumableTip(id)
    local fn=C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant
    if type(fn)~="function" then return end
    local ok,_,_,_,_,_,classID=pcall(fn,id)
    if not ok or num(classID)~=0 then return end -- only bag consumables
    return useTip(read(C_TooltipInfo and C_TooltipInfo.GetItemByID,id))
end
local function legacyTrinket(name,tip)
    if not name or not tip or not name:find("^Insignia of the ") or not tip:find("^use: dispels all ") then return nil end
    local matches={}
    for k,words in pairs({
        FEARED={"fear"},CHARMED={"charm"},ASLEEP={"sleep"},POLYMORPH={"polymorph"},STUNNED={"stun"},
        ROOTED={"immobil","root"},SNARED={"slowing","snare","movement impair"},DISORIENTED={"disorient"},INCAP={"incapacitat"},SILENCED={"silence"}
    }) do for _,w in ipairs(words) do if tip:find(w,1,true) then matches[k]=true end end end
    return next(matches) and matches or nil
end
R.legacyTrinket=legacyTrinket
-- Cooldown and usability are independent. A GCD or a cooldown is not
-- evidence that a potion/trinket disappeared. Never rebind a slot in combat.
local function itemCooldown(e)
    local left,known,active=nil,false,false
    local function merge(st,dur,enabled)
        st,dur=num(st),num(dur)
        if st~=nil and dur~=nil then
            known=true
            local v=dur>0 and math.max(0,st+dur-GetTime()) or 0
            left=math.max(left or 0,v)
            if v>0 then active=true end
        end
    end
    if e.slot then merge(read(GetInventoryItemCooldown,"player",e.slot)) end
    merge(read(C_Item and C_Item.GetItemCooldown or GetItemCooldown,e.id))
    local cd=read(C_Spell and C_Spell.GetItemCooldown,e.id)
    if type(cd)=="table" then
        merge(cd.startTime,cd.duration,cd.isEnabled)
        if public(cd.isActive)==true then active=true
        elseif public(cd.isActive)==false then known=true end
    end
    if left and left>0 then return left,true end
    if active then return nil,true end
    if known then return 0,false end
    return nil,false
end
local function itemStatus(e)
    local present
    if e.slot then
        local equipped=read(GetInventoryItemID,"player",e.slot)
        -- An equipped slot may be inaccessible during combat. Do not
        -- advertise a different item that is confirmed to have replaced it.
        if equipped and equipped~=e.id then return {ready=false,present=false} end
        present=equipped==e.id
    else
        local n=num(read(C_Item and C_Item.GetItemCount or GetItemCount,e.id,false,false))
        if n~=nil and n<=0 then return {ready=false,present=false} end
        present=n~=nil and n>0
    end
    local seconds,active=itemCooldown(e)
    local cooling=active or (seconds and seconds>0)
    -- The second (noMana) result may be restricted independently of usable.
    local usable
    local fn=C_Item and C_Item.IsUsableItem or IsUsableItem
    if type(fn)=="function" then
        local ok,v=pcall(fn,e.id)
        if ok then usable=public(v) end
    end
    local ready=present and usable==true and seconds==0 and not cooling
    -- Retain recognised planned items even when a private or temporary
    -- usability result is unavailable; label WAIT rather than claim ready.
    local cdText=cooling and (A.cooldownText and A.cooldownText(seconds,active) or "CD") or nil
    return {ready=not not ready,present=true,cooldown=cdText,waiting=not ready and not cdText,
        unusable=usable==false and not cooling}
end
R.itemStatus=itemStatus
local function itemReady(e) return itemStatus(e).ready end
local function spellReady(e)
    if e.reagent and (num(read(C_Item and C_Item.GetItemCount or GetItemCount,e.reagent)) or 0)<1 then return false end
    if e.pet and read(UnitExists,"pet")~=true then return false end
    if e.form and (A.form()==e.form or not A.druid) then return false end
    if e.stance then
        local f=num(read(GetShapeshiftForm))
        if e.stance=="berserker" and f~=3 or e.stance=="defensive" and f~=2 then return false end
        if e.stance=="bear" and A.form()~=5 and f~=1 then return false end
    end
    local api=C_Spell or {}
    if read(api.IsSpellUsable,e.id)~=true then return false end
    if e.unit and e.unit~="player" then
        if read(UnitExists,e.unit)~=true or read(UnitIsDeadOrGhost,e.unit)~=false then return false end
        local inRange=read(api.IsSpellInRange,e.id,e.unit)
        if inRange~=true then return false end
    end
    local cd=read(api.GetSpellCooldown,e.id)
    if type(cd)~="table" then return false end
    if public(cd.isEnabled)==false then return false end
    if public(cd.isActive)==false then return true end
    local st,dur=num(cd.startTime),num(cd.duration)
    if not st or not dur then
        local o=read(api.GetSpellCooldownDuration,e.id,false)
        return o and read(o.IsZero,o)==true or false
    end
    return dur==0 or st+dur<=GetTime()
end
function R.ready(e)
    return e and (e.type=="item" and itemReady(e) or e.type=="spell" and spellReady(e)) or false
end
-- Unit tokens, not names/current target, are frozen into the secure actions.
local function copy(e) local o={} for k,v in pairs(e) do o[k]=v end return o end
function R.makePlan()
    local list,all={}, {}
    local function add(e,kind,priority,unit)
        if not e then return end
        e=copy(e) e.kind=kind e.priority=priority e.unit=unit or "player"
        list[#list+1]=e
    end
    for _,v in ipairs(breaks) do
        local e=spell(v[1],v[2])
        if e then
            e.matches=v[3] e.stance=v[5]
            if e.name=="Vanish" then e.reagent=5140 end
            add(e,"break",v[4])
        end
    end
    if A.class=="DRUID" then
        for _,v in ipairs({{"Cat Form",768,1},{"Dire Bear Form",9634,5},{"Bear Form",5487,5}}) do
            local e=spell(v[1],v[2])
            if e and not all["form"..v[3]] then e.matches=movement e.form=v[3] add(e,"break",2) all["form"..v[3]]=true end
        end
    elseif A.class=="SHAMAN" then
        local e=spell("Tremor Totem",8143)
        if e then add(e,"partyhelp",2) end
    end
    for slot=13,14 do
        local id=num(read(GetInventoryItemID,"player",slot))
        if id then
            local name=getItemName(id)
            if name then
                local tip,restricted=itemTooltip(slot)
                local first=#list+1
                local specific=legacyTrinket(name,tip)
                if insignia[id] or (tip and tip:find("removes all movement impairing effects",1,true) and tip:find("loss of control",1,true)) then
                    local e=item(id,name,1,"break",slot) e.matches=broad add(e,"break",3)
                elseif specific then
                    local e=item(id,name,1,"break",slot) e.matches=specific add(e,"break",3)
                elseif id==cocoon and A.db.reactiveCocoon~=false then
                    -- User requested this option. It is a shield, NOT a heal.
                    add(item(id,name,1,"shieldtrap",slot),"shieldtrap",8)
                elseif healTrinkets[id] or verifiedHealTip(tip) then
                    add(item(id,name,1,"heal",slot),"heal",2)
                else
                    local k,power=directRestore(tip)
                    if k=="mana" or k=="resource" then
                        local e=item(id,name,1,k,slot) e.power=power add(e,k,2)
                    end
                end
                if restricted then for i=first,#list do list[i].restOnly=true list[i].note="Out of combat" end end
            end
        end
    end
    local bagIDs={}
    for id in pairs(bagItems()) do bagIDs[#bagIDs+1]=id end
    table.sort(bagIDs)
    for _,id in ipairs(bagIDs) do
        local name=getItemName(id)
        local hid=healIDs[id]
        local rank=(hid and hid[2]) or (name and potionRanks[name]) or extraPotions[id]
        local gid,mid,sid=gemIDs[id],manaIDs[id],scrollIDs[id]
        local gem=(gid and gid[2]) or (name and gems[name])
        local mana=(mid and mid[2]) or (name and manaRanks[name])
        local scroll=A.class=="MAGE" and ((sid and sid[2]) or (name=="Scroll of Minor Evocation" and 1))
        name=name or (hid and hid[1]) or (gid and gid[1]) or (mid and mid[1]) or (sid and sid[1])
        local res=name and resourceItems[name]
        local other=otherHeals[id]
        local tip,restricted=consumableTip(id)
        local breakPotion=id==20008 or name=="Living Action Potion"
        if breakPotion then
            local e=item(id,name or "Living Action Potion",1,"break") e.restOnly=restricted e.matches=set("STUNNED","ROOTED","SNARED") add(e,"break",5)
        end
        if not rank and not mana and not gem and not scroll and not res and not stones[id] and not other and name and not breakPotion and not sid then
            local recoveryKind,power=directRestore(tip)
            local overtime,amount,both=recoveryTip(tip,name)
            if overtime then
                local e=item(id,name,amount or 1,overtime)
                e.family=overtime=="manaOverTime" and "scroll" or overtime
                e.channel=overtime=="manaOverTime" or overtime=="bandage"
                e.restOnly=restricted or overtime=="drink" or overtime=="food"
                    or overtime=="manaOverTime" and name:find("^Scroll of ")~=nil
                e.both=both
                e.note=e.restOnly and "Out of combat" or e.channel and "Over time" or nil
                add(e,(overtime=="drink" or overtime=="manaOverTime") and "mana" or "heal",e.restOnly and 2 or 4)
            elseif recoveryKind=="mana" then
                local e=item(id,name,1,"mana") e.restOnly=restricted or name:find("^Scroll of ")~=nil add(e,"mana",6)
            elseif recoveryKind=="resource" then
                local e=item(id,name,1,"resource") e.restOnly=restricted e.power=power add(e,"resource",6)
            elseif verifiedHealTip(tip) then
                local lower=name:lower()
                if lower:find("potion",1,true) or lower:find("draught",1,true) then
                    -- Unknown variants are retained separately unless a known
                    -- ranked potion is present; no guess at stronger amounts.
                    rank=0
                else other=true end
            end
        end
        if rank or mana or gem or scroll or res or stones[id] or other then
            -- Inventory membership, not transient usability, establishes the
            -- plan. Choose the strongest usable rank each time we render.
            local kind=rank and "potion" or gem and "gem" or scroll and "scroll" or mana and "manaPotion" or res and ("resource"..res[1]) or stones[id] and "stone" or "other"
            local strength=rank or gem or (scroll and 300) or mana or (res and res[2]) or stones[id] or 1
            if stones[id] then
                strength=strength*10+((id>=19004 and id<=19013) and (id-19004)%2+1 or 0)
            end
            local e=item(id,name or (stones[id] and "Healthstone" or "Item "..id),strength,kind)
            e.family=kind~="other" and kind or nil
            e.restOnly=restricted or kind=="scroll"
            if kind=="scroll" then e.channel=true e.note="Out of combat" end
            if e.restOnly then e.note="Out of combat" end
            if res then
                e.power=res[1] add(e,"resource",6)
            elseif kind=="gem" or kind=="scroll" or kind=="manaPotion" then
                add(e,"mana",kind=="gem" and 1 or kind=="scroll" and 3 or 5)
            else
                add(e,"heal",kind=="stone" and 1 or kind=="potion" and 6 or 4)
            end
        end
    end
    for _,v in ipairs(resourceAbilities[A.class] or {}) do
        local e=spell(v[1],v[2])
        if e then e.power=v[3] e.note=v[4] add(e,"resource",3) end
    end
    for _,v in ipairs(recovery[A.class] or {}) do
        local e=spell(v[1],v[2])
        if e then e.note=v[3] add(e,"mana",e.name=="Evocation" and 9 or 3) end
    end
    for _,v in ipairs({{"Cannibalize",20577,"Corpse ≤5 yd"},{"Read Ley Line",nil,"Regen"},{"Rapid Regeneration",nil,"Channel"}}) do
        local e=spell(v[1],v[2])
        if e then e.note=v[3] e.mana=e.name~="Rapid Regeneration" add(e,"regen",3) end
    end
    for _,v in ipairs({{"Stoneform",20594,set("Poison","Disease","Bleed")},{"Shatter Curse",nil,set("Curse","Bane")}}) do
        local e=spell(v[1],v[2])
        if e then
            -- Stoneform can also break a poison Blind. Reuse its existing button.
            local found
            for _,b in ipairs(list) do if b.name==e.name then b.cures=v[3] found=true end end
            if not found then e.cures=v[3] add(e,"racial",2) end
        end
    end
    if A.class=="WARRIOR" then add(spell("Enraged Regeneration",55694),"regen",1) end
    if A.class=="PALADIN" then add(spell("Holy Shock",20473),"heal",4) end
    if A.class=="SHAMAN" then add(spell("Riptide",61295),"regen",2) end
    for _,v in ipairs(instantHeals[A.class] or {}) do
        local e=spell(v[1],v[2])
        if e then e.stance=v[3] add(e,"heal",5) end
    end
    for _,v in ipairs(defensives[A.class] or {}) do
        local e=spell(v[1],v[2])
        if e then e.stance=v[3] add(e,"defensive",5) end
    end
    for _,v in ipairs(dispels[A.class] or {}) do
        local e=spell(v[1],v[2],v[4]=="pet")
        if e then
            local kinds={}
            for kind in pairs(v[3]) do if not all[kind] then all[kind]=true kinds[kind]=true end end
            if next(kinds) then
                e.kinds=kinds
                -- Party cards already provide class-aware cleansing. Only
                -- self-dispels belong on the personal reminder panel.
                add(e,"selfdispel",4)
            end
        end
    end
    return list
end
local loc={
    FEAR="FEARED",FEARED="FEARED",FEAR_MECHANIC="FEARED",STUN="STUNNED",STUNNED="STUNNED",STUN_MECHANIC="STUNNED",CHARM="CHARMED",
    SLEEP="ASLEEP",ROOT="ROOTED",ROOTED="ROOTED",ROOT_MECHANIC="ROOTED",SNARE="SNARED",SNARED="SNARED",SILENCE="SILENCED",PACIFYSILENCE="SILENCED",
    HORROR="HORROR",CONFUSE="DISORIENTED",DISORIENT="DISORIENTED",INCAPACITATE="INCAP",POLYMORPH="POLYMORPH",
    SAP="SAPPED",BLIND="BLINDED",FREEZE="FROZEN"
}
local hard=set("HORROR","FEARED","STUNNED","CHARMED","ASLEEP","POLYMORPH","SAPPED","BLINDED","GOUGED","INCAP","DISORIENTED","FROZEN","SILENCED")
function R.conditions(u)
    local out=A.reactiveDebuffs and A.reactiveDebuffs(u) or {control={},dispels={}}
    local api=C_LossOfControl or {}
    local n=u=="player" and num(read(api.GetActiveLossOfControlDataCount)) or nil
    if n==nil then n=num(read(api.GetActiveLossOfControlDataCountByUnit,u)) end
    local unknown=false
    for i=1,math.min(20,n or 0) do
        local data=u=="player" and read(api.GetActiveLossOfControlData,i) or nil
        if not data then data=read(api.GetActiveLossOfControlDataByUnit,u,i) end
        if type(data)=="table" then
            local k=public(data.locType)
            local left=num(data.timeRemaining)
            if type(k)=="string" and (left==nil or left>0) then
                local name=loc[k]
                -- Generic disorientation can include Blind; exact aura wins.
                if name and not (name=="DISORIENTED" and (out.control.BLINDED or out.control.POLYMORPH)) then out.control[name]=true end
            elseif k==nil then unknown=true end
        else unknown=true end
    end
    out.unknown=unknown and not next(out.control)
    return out
end
local function status(e)
    if e.type=="item" then return itemStatus(e) end
    local ready=R.ready(e)
    local seconds,active
    if not ready and A.spellCooldownRemaining then seconds,active=A.spellCooldownRemaining(e.id) end
    local cd=A.cooldownText and A.cooldownText(seconds,active)
    return {ready=ready,present=true,cooldown=cd,waiting=not ready and not cd}
end
R.status=status
local function hasAura(name)
    return read(C_UnitAuras and C_UnitAuras.GetAuraDataBySpellName,"player",name,"HELPFUL")~=nil
end
local function recovering()
    local channel=read(UnitChannelInfo,"player")
    local hp,mp=false,false
    for _,n in ipairs({"Food","Refreshment","Cannibalize","Rapid Regeneration","First Aid","Bandage","Frenzied Regeneration","Enraged Regeneration"}) do
        if channel==n or hasAura(n) then hp=true break end
    end
    for _,n in ipairs({"Drink","Refreshment","Evocation","Minor Evocation","Scroll of Minor Evocation","Cannibalize","Innervate","Read Ley Line","Dispersion","Mana Tide"}) do
        if channel==n or hasAura(n) then mp=true break end
    end
    return hp,mp,channel
end
function R.select(plan,self,party,health,mana,resource,busy)
    if busy==nil then busy=A.busy() end
    local healing,drinking,channel=recovering()
    -- Preserve the distinction between low, normal and native/secret.
    local lowMana=mana==true or mana=="native"
    local lowHealth=health==true or health==nil
    local selected,states={},{}
    local hardCC=false
    local bestBreak,healCount,bestDef=nil,0,nil
    for k in pairs(self.control) do if hard[k] then hardCC=true break end end
    local function choice(i,color,label,native)
        local st=states[i]
        selected[i]={color=color,label=label,native=native,cooling=not st.ready,
            cooldown=st.cooldown or (st.waiting and "WAIT" or nil)}
    end
    for i,e in ipairs(plan) do
        local st=status(e) states[i]=st
        local actionable=st.present and (st.ready or st.cooldown or e.kind=="dispel" or e.kind=="selfdispel" or e.kind=="break" or (e.type=="item" and st.waiting))
        if e.restOnly and busy then actionable=false end
        if e.family=="bandage" and (hasAura("Recently Bandaged") or hasAura("Recently Bandaged (Debuff)") or read(C_UnitAuras and C_UnitAuras.GetAuraDataBySpellName,"player","Recently Bandaged","HARMFUL")) then actionable=false end
        if e.cures and not (e.restOnly and busy) and not hardCC and st.ready then
            for k in pairs(e.cures) do
                if self.harmful and self.harmful[k] and not self.dispels[k] then choice(i,"dispel",self.harmful[k]) break end
            end
        end
        if actionable then
            if (e.kind=="dispel" or e.kind=="selfdispel") and not hardCC and not self.unknown then
                local cond=e.unit=="player" and self or party[e.unit]
                for k in pairs(e.kinds or {}) do
                    local v=cond and cond.dispels[k]
                    if v and (not selected[i] or v.cc) then choice(i,v.cc and "cc" or "dispel",({Poison="DEPOISON",Disease="CURE DISEASE",Curse="DECURSE",Magic="DISPEL"})[k] or v.name or k) end
                end
            elseif e.kind=="break" then
                for k in pairs(self.control) do
                    if e.matches[k] and (e.name~="Stoneform" or self.poisonBlind) then
                        -- Prefer an actually ready breaker, else show the
                        -- best matching cooldown honestly rather than blink.
                        local prev=bestBreak and states[bestBreak]
                        if not prev or st.ready and not prev.ready or st.ready==prev.ready and e.priority<plan[bestBreak].priority then
                            bestBreak=i selected.breakLabel=k
                        end
                    end
                end
            elseif e.kind=="partyhelp" and not hardCC and not self.unknown then
                for u,cond in pairs(party) do
                    local ds=num(read(UnitDistanceSquared,u))
                    if ds and ds<=900 and (cond.control.FEARED or cond.control.CHARMED or cond.control.ASLEEP) then choice(i,"cc","Tremor • "..(read(UnitName,u) or u)) break end
                end
            elseif e.kind=="regen" and st.ready and not hardCC then
                local active=read(C_UnitAuras and C_UnitAuras.GetAuraDataBySpellName,"player",e.name,"HELPFUL")
                local channel=read(UnitChannelInfo,"player")
                if not active and channel~=e.name then
                    if health==true and not healing then choice(i,"heal","LOW HEALTH")
                    elseif lowMana and e.mana and not drinking then choice(i,"mana","LOW MANA",mana=="native" and "mana" or nil)
                    elseif lowHealth and not healing then choice(i,"heal","LOW HEALTH","health") end
                end
            elseif e.kind=="mana" and lowMana and not drinking and not hardCC then
                local active=read(C_UnitAuras and C_UnitAuras.GetAuraDataBySpellName,"player",e.name,"HELPFUL")
                local hp,max=num(read(UnitHealth,"player")),num(read(UnitHealthMax,"player"))
                if not active and channel~=e.name and (e.name~="Life Tap" or hp and max and hp>max*.65)
                    and (e.name~="Dark Pact" or read(UnitExists,"pet")==true) then
                    choice(i,"mana","LOW MANA",mana=="native" and "mana" or nil)
                end
            elseif e.kind=="mana" and e.both and lowHealth and not healing and not hardCC then
                choice(i,"heal","LOW HEALTH",health==nil and "health" or nil)
            elseif e.kind=="resource" and resource==e.power and not hardCC then
                local active=read(C_UnitAuras and C_UnitAuras.GetAuraDataBySpellName,"player",e.name,"HELPFUL")
                local hp,max=num(read(UnitHealth,"player")),num(read(UnitHealthMax,"player"))
                if not active and (e.name~="Bloodrage" or hp and max and hp>max*.65) then
                    choice(i,"mana",e.power==3 and "LOW ENERGY" or "LOW RAGE")
                end
            elseif e.kind=="heal" and not hardCC and lowHealth and not healing then
                choice(i,"heal","LOW HEALTH",health==nil and "health" or nil)
                if st.ready then healCount=healCount+1 end
            elseif e.kind=="shieldtrap" and busy and not hardCC and not healing and lowHealth then
                choice(i,"defense","ABSORB • SELF-STUN",health==nil and "health" or nil)
            elseif e.kind=="defensive" and busy and not hardCC and not healing and lowHealth then
                if not bestDef or st.ready and not states[bestDef].ready then bestDef=i end
            end
        end
    end
    -- One strongest currently usable item per shared family. A lower
    -- available rank beats a stronger item with a cooldown/level restriction.
    local best={}
    for i,e in ipairs(plan) do
        local c=selected[i]
        if c and e.family then
            local prev=best[e.family]
            local st=states[i]
            if not prev or st.ready and not states[prev].ready or st.ready==states[prev].ready and
                ((not st.unusable and states[prev].unusable) or
                (not st.unusable)==(not states[prev].unusable) and ((st.cooldown==nil and states[prev].cooldown~=nil) or
                (not not st.cooldown)==(not not states[prev].cooldown) and
                (e.rank>plan[prev].rank or e.rank==plan[prev].rank and e.id<plan[prev].id))) then
                if prev then selected[prev]=nil end
                best[e.family]=i
            else selected[i]=nil end
        end
    end
    -- Evocation is the channeled fallback, not an equal-priority prompt
    -- when a quicker known resource recovery action is actually ready.
    local faster=false
    for i,e in ipairs(plan) do
        if selected[i] and selected[i].label=="LOW MANA" and e.name~="Evocation" and states[i].ready then faster=true end
    end
    if faster then for i,e in ipairs(plan) do if e.name=="Evocation" then selected[i]=nil end end end
    if bestBreak then choice(bestBreak,"break",selected.breakLabel) end
    if healCount==0 and bestDef and not healing and busy then choice(bestDef,"heal","LOW HEALTH",health==nil and "health" or nil) end
    return selected,states
end
local panel=A.module("reactive",224,160,"Reactive alerts",true)
local ccPanel=A.module("reactiveCC",230,112,"CC break",true)
panel:EnableMouse(false) ccPanel:EnableMouse(false)
local colors={["break"]={1,.34,.24},heal={1,.69,.28},cc={.90,.66,1},dispel={.35,1,.64},mana={.45,.76,1},defense={.74,.72,1}}
local function row(parent,y,big)
    local f=CreateFrame("Frame",nil,parent)
    f:SetSize(big and 230 or 224,big and 108 or 36)
    f:SetPoint("CENTER",parent,"CENTER",0,y)
    f:EnableMouse(false)
    local size=big and 60 or 30
    f.icon=f:CreateTexture(nil,"ARTWORK")
    f.icon:SetSize(size,size)
    f.icon:SetPoint(big and "TOP" or "LEFT",f,big and "TOP" or "LEFT",big and 0 or 2,big and -2 or 0)
    f.edge=f:CreateTexture(nil,"OVERLAY")
    f.edge:SetPoint("TOPLEFT",f.icon,"TOPLEFT",-2,2)
    f.edge:SetPoint("BOTTOMRIGHT",f.icon,"BOTTOMRIGHT",2,-2)
    f.edge:SetTexture(A.path.."PartyCueBorder.tga")
    f.title=A.label(f,big and 16 or 13,big and "TOP" or "TOPLEFT",big and 0 or 40,big and -66 or -2,big and "CENTER" or "LEFT")
    f.detail=A.label(f,big and 13 or 11,big and "TOP" or "BOTTOMLEFT",big and 0 or 40,big and -88 or 2,big and "CENTER" or "LEFT")
    f.title:SetWidth(big and 230 or 182)
    f.detail:SetWidth(big and 230 or 182)
    f.title:SetWordWrap(false) f.detail:SetWordWrap(false)
    f.detail:SetTextColor(.96,.96,.98)
    f:Hide()
    return f
end
local big=row(ccPanel,0,true)
local rows={row(panel,60,false),row(panel,20,false),row(panel,-20,false),row(panel,-60,false)}
R.centerAlert=big R.sideAlerts=rows
-- Keep all protected click surfaces completely separate from the visual
-- alert frames. Anchoring/sizing/attributes happen ONLY outside lockdown.
-- A secure state driver hides the holder and each child on entry to combat;
-- on leaving combat no old alert can be clicked until it is revalidated.
local clickHost,clickRows
local function unlocked()
    return read(InCombatLockdown)==false
end
local function clearClick(b)
    if b:IsShown() then b:Hide() end
    if b.signature then
        b:SetAttribute("type1",nil)
        b:SetAttribute("spell",nil)
        b:SetAttribute("item",nil)
        b.signature=nil
    end
    b.entry=nil
end
function A.hideReactiveClicks()
    if clickRows and unlocked() then
        for _,b in ipairs(clickRows) do clearClick(b) end
    end
end
local function setupClicks()
    if clickHost then return true end
    if not unlocked() or A.busy() or not RegisterStateDriver then return false end
    if R.clickSetupAttempted then return false end
    R.clickSetupAttempted=true
    local holder=CreateFrame("Frame",nil,UIParent,"SecureHandlerStateTemplate")
    holder:Hide()
    holder:SetAllPoints(UIParent)
    holder:EnableMouse(false)
    local buttons={}
    for i=1,5 do
        local b=CreateFrame("Button",nil,holder,"SecureActionButtonTemplate")
        b:Hide()
        b:SetFrameStrata("HIGH")
        b:SetSize(i==5 and 230 or 224,i==5 and 108 or 36)
        b:EnableMouse(true)
        b:RegisterForClicks("LeftButtonDown","LeftButtonUp")
        b:SetAttribute("useOnKeyDown",false)
        b:SetAttribute("unit","player")
        b:SetAttribute("checkselfcast",false)
        b:SetAttribute("checkfocuscast",false)
        b:SetAttribute("checkmouseovercast",false)
        -- Last-moment inventory/cooldown validation. Never write in combat.
        -- The secure state driver handles combat visibility independently.
        b:SetScript("PreClick",function(self)
            if unlocked() and (A.busy() or not self.entry or not R.ready(self.entry)) then clearClick(self) end
        end)
        b:SetScript("OnEnter",function(self)
            if not self.entry or not GameTooltip then return end
            GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
            GameTooltip:SetText(self.entry.name)
            GameTooltip:AddLine("Left-click to use (out of combat)",.42,1,.80)
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave",function(self)
            if GameTooltip and GameTooltip:IsOwned(self) then GameTooltip:Hide() end
        end)
        b:SetScript("OnHide",function(self)
            if GameTooltip and GameTooltip:IsOwned(self) then GameTooltip:Hide() end
        end)
        holder:SetFrameRef("alert"..i,b)
        buttons[i]=b
    end
    holder:SetAttribute("_onstate-duoreactive",[[
        -- Both transitions hide every child; a stale action never reappears.
        for i=1,5 do
            local button=self:GetFrameRef("alert"..i)
            if button then button:Hide() end
        end
        if newstate=="fight" then self:Hide() else self:Show() end
    ]])
    RegisterStateDriver(holder,"duoreactive","[combat] fight; clear")
    clickRows=buttons
    clickHost=holder
    R.clickHost=holder R.clickRows=clickRows
    return true
end
local function syncClicks(wanted)
    -- No opaque native-alpha cue may acquire a click surface. No protected
    -- changes at all during lockdown, even if the visual rows are reordered.
    if not unlocked() then return end
    if A.busy() or A.demo or A.edit or A.drag then A.hideReactiveClicks() return end
    if not clickHost and not next(wanted) then return end
    if not setupClicks() then return end
    local ux,uy=read(UIParent.GetCenter,UIParent)
    for i,b in ipairs(clickRows) do
        local v=wanted[i]
        local e=v and v.e
        local x,y
        if v and type(ux)=="number" and type(uy)=="number" then x,y=read(v.f.GetCenter,v.f) end
        -- Keep the hit region exact and refuse unconfirmed/invalid geometry.
        if e and type(x)=="number" and type(y)=="number" and (e.type=="item" or e.type=="spell") then
            local sig=e.type..":"..e.id
            if b.signature~=sig then
                clearClick(b)
                if e.type=="item" then
                    b:SetAttribute("item","item:"..e.id)
                    b:SetAttribute("type1","item")
                else
                    b:SetAttribute("spell",e.name)
                    b:SetAttribute("type1","spell")
                end
                b.signature=sig
            end
            b.entry=e
            local dx,dy=x-ux,y-uy
            if b.dx~=dx or b.dy~=dy then
                b:ClearAllPoints()
                b:SetPoint("CENTER",UIParent,"CENTER",dx,dy)
                b.dx,b.dy=dx,dy
            end
            if not b:IsShown() then b:Show() end
        else
            clearClick(b)
        end
    end
end
local function render(f,e,choice)
    local col=colors[choice.color]
    f:SetAlpha(1)
    f.icon:SetTexture(e.icon)
    f.edge:SetVertexColor(col[1],col[2],col[3],1)
    f.title:SetTextColor(col[1],col[2],col[3])
    local label=choice.label
    if e.note then label=label.." • "..(e.restOnly and "Rest" or e.note) end
    if e.kind=="dispel" then label=(read(UnitName,e.unit) or e.unit).." • "..label end
    f.title:SetText(label)
    local key=A.actionHint and A.actionHint(e)
    f.detail:SetText((key and ("["..key.."] ") or "")..(choice.cooldown and (choice.cooldown.." • ") or "")..e.name)
    if choice.cooling then
        f.icon:SetVertexColor(.64,.64,.64)
        f.detail:SetTextColor(1,.77,.43)
    else
        f.icon:SetVertexColor(1,1,1)
        f.detail:SetTextColor(.96,.96,.98)
    end
    f:Show()
end
function A.reactiveBook()
    if A.busy() or read(InCombatLockdown)==true then R.dirty=true return end
    R.plan=A.enabled("reactive") and R.makePlan() or {}
    R.dirty=false
end
local curves={}
local function hpState()
    local h=num(read(UnitHealth,"player"))
    local m=num(read(UnitHealthMax,"player"))
    if h and m and m>0 then return h/m*100<A.db.reactiveHealth end
    return nil
end
local function nativeAlpha(f,kind)
    local threshold=kind=="mana" and (A.db.reactiveMana or 30) or A.db.reactiveHealth
    local fn=kind=="mana" and UnitPowerPercent or UnitHealthPercent
    if not C_CurveUtil or not C_CurveUtil.CreateCurve or not fn then return false end
    local entry=curves[kind]
    if not entry or entry.threshold~=threshold then
        local ok,c=pcall(C_CurveUtil.CreateCurve)
        if not ok or not A.safe(c) or not c then return false end
        local built=pcall(function()
            c:SetType((Enum and Enum.LuaCurveType and Enum.LuaCurveType.Step) or 1)
            c:AddPoint(0,1) c:AddPoint(threshold/100,0) c:AddPoint(1,0)
        end)
        if not built then return false end
        entry={curve=c,threshold=threshold} curves[kind]=entry
    end
    -- Never test or branch on a secret value. Only submit it to native alpha.
    return pcall(function()
        if kind=="mana" then f:SetAlpha(UnitPowerPercent("player",0,false,entry.curve))
        else f:SetAlpha(UnitHealthPercent("player",true,entry.curve)) end
    end)
end
function R.powerState(busy)
    local power=num(read(UnitPowerType,"player"))
    local limit=(A.db.reactiveResource or 25)/100
    local manaLimit=(A.db.reactiveMana or 30)/100
    local mp,mm=num(read(UnitPower,"player",0)),num(read(UnitPowerMax,"player",0))
    local mana=false
    local manaClass=A.class~="ROGUE" and A.class~="WARRIOR"
    if power==0 or (power==nil and manaClass and A.class~="DRUID") then
        if mp and mm then mana=mm>0 and mp/mm<manaLimit
        elseif UnitPowerPercent and C_CurveUtil then mana="native" end
    end
    local resource
    if power==1 or power==3 then
        local p,m=num(read(UnitPower,"player",power)),num(read(UnitPowerMax,"player",power))
        -- Energy regenerates for free outside combat. Rage normally decays;
        -- do not spend a potion to maintain rage while merely standing idle.
        local prePull=power==1 and read(UnitExists,"target")==true and read(UnitCanAttack,"player","target")==true and read(UnitIsDeadOrGhost,"target")==false
        if p and m and m>0 and p/m<limit and (busy or power==3 or prePull) then resource=power end
    end
    return mana,resource
end
local function drawReactive()
    local wanted={}
    local busy=A.busy() or read(InCombatLockdown)==true
    if not busy and R.dirty then A.reactiveBook() end
    big:Hide()
    for _,f in ipairs(rows) do f:Hide() f:SetAlpha(1) end
    panel:Hide() ccPanel:Hide()
    R.healthNative=false R.manaNative=false
    if not A.enabled("reactive") then return end
    if A.demo then
        render(big,{name="Will of the Forsaken",icon=136187},{color="break",label="FEARED"})
        render(rows[1],{name="Healthstone",icon=135230},{color="heal",label="LOW HEALTH"})
        render(rows[2],{name="Healing Potion",icon=134831},{color="heal",label="LOW HEALTH"})
        ccPanel:Show() panel:Show()
        return
    end
    if read(UnitIsDeadOrGhost,"player")==true or read(UnitOnTaxi,"player")==true then return end
    local self=R.conditions("player")
    R.readableDispels=self.dispels
    local party={}
    for i=1,math.min(4,num(read(GetNumSubgroupMembers)) or 0) do party["party"..i]=R.conditions("party"..i) end
    local state=hpState()
    local mana,resource=R.powerState(busy)
    local selected,states=R.select(R.plan,self,party,state,mana,resource,busy)
    R.locUnknown=self.unknown R.control=self.control R.selected=selected
    local side={}
    local priority={heal=1,cc=2,dispel=3,mana=4,defense=5}
    for i,e in ipairs(R.plan) do
        local c=selected[i]
        if c then
            if c.color=="break" then
                render(big,e,c) ccPanel:Show()
                if not busy and not c.cooling and not c.native and e.type then wanted[5]={e=e,f=big} end
            else side[#side+1]={i=i,e=e,c=c,p=priority[c.color] or 9} end
        end
    end
    table.sort(side,function(a,b)
        if (not a.c.native)~=(not b.c.native) then return not a.c.native end
        if a.c.cooling~=b.c.cooling then return not a.c.cooling end
        if a.p~=b.p then return a.p<b.p end
        if a.e.priority~=b.e.priority then return a.e.priority<b.e.priority end
        return a.i<b.i
    end)
    local count=0
    for _,v in ipairs(side) do
        if count>=#rows then break end
        local f=rows[count+1]
        render(f,v.e,v.c)
        local visible=true
        if v.c.native then
            visible=nativeAlpha(f,v.c.native)
            if v.c.native=="mana" then R.manaNative=visible else R.healthNative=visible end
            if not visible then f:Hide() end
        end
        if visible then
            count=count+1
            if not busy and not v.c.cooling and not v.c.native and v.e.type then
                wanted[count]={e=v.e,f=f}
            end
        end
    end
    panel:SetShown(count>0 or A.edit)
    -- Secret effect types never identify a specific breaker. Generic cue
    -- is still useful but cannot claim a particular key/ability is usable.
    if not ccPanel:IsShown() and self.unknown then
        render(big,{name="Check your CC breakers",icon=134400},{color="break",label="CC • type restricted"})
        ccPanel:Show()
    end
    if A.edit then ccPanel:Show() end
    return wanted
end
function A.reactiveUpdate()
    local ok,wanted=pcall(drawReactive)
    if not ok then
        A.hideReactiveClicks()
        error(wanted)
    end
    local synced,err=pcall(syncClicks,wanted or {})
    if not synced then
        A.hideReactiveClicks()
        error(err)
    end
end
function A.reactiveStatus()
    return "Reactive alerts: "..#R.plan.." actions checked | "..(R.clickSetupAttempted and not R.clickHost and "click setup failed; /reload" or "click outside combat").." | health "..(R.healthNative and "native curve" or "public only / unavailable")..(R.manaNative and " | mana native curve" or " | mana public / unavailable").." | "..(A.enabled("reactive") and "on" or "off")
end
function A.reactiveCommand(arg)
    if arg=="on" or arg=="off" then A.db.off.reactive=arg=="off"
    elseif arg:match("^clicks") then A.message("Ready emergency alerts can be left-clicked outside combat. In combat use the item or spell keybinding; party dispels still use the party cards.") return
    elseif arg=="reset" then
        for _,k in ipairs({"reactive","reactiveCC"}) do
            local p=A.defaults.anchor[k] A.db.anchor[k]={p[1],p[2]}
        end
        A.place()
    elseif arg:match("^health%s+%d+$") then A.db.reactiveHealth=math.max(15,math.min(90,tonumber(arg:match("%d+"))))
    elseif arg:match("^resource%s+%d+$") then A.db.reactiveResource=math.max(5,math.min(70,tonumber(arg:match("%d+"))))
    elseif arg:match("^mana%s+%d+$") then A.db.reactiveMana=math.max(5,math.min(70,tonumber(arg:match("%d+"))))
    elseif arg~="" then A.message("/duohud reactive on/off, reset, health 50, mana 30, resource 25") return end
    R.dirty=true A.reactiveBook() A.reactiveUpdate()
    A.message(A.reactiveStatus().." | health "..A.db.reactiveHealth.."% | mana "..(A.db.reactiveMana or 30).."% | energy/rage "..(A.db.reactiveResource or 25).."%")
    if arg=="" then
        local names={}
        for _,e in ipairs(R.plan) do if e.unit=="player" then names[#names+1]=e.name end end
        if #names>0 then A.message("Checked: "..table.concat(names,", ")) end
        local labels={} for k in pairs(R.control or {}) do labels[#labels+1]=k end
        A.message("CC: "..(R.locUnknown and "restricted" or #labels>0 and table.concat(labels,", ") or "none/read unavailable"))
        for _,e in ipairs(R.plan) do if e.kind=="heal" or e.kind=="mana" or e.kind=="resource" or e.kind=="regen" then local st=R.status(e) A.message(e.name..": "..(st.ready and "ready" or st.cooldown or st.unusable and "unusable" or "unavailable/wait")) end end
    end
end
