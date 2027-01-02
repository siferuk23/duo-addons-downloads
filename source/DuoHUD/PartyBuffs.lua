-- Main learned party buffs, queried independently of combat debuff alerts.
local _,A=...
if not A.active then return end
local families={
    DRUID={{"MotW","Mark of the Wild","Gift of the Wild"},{"Thorns","Thorns"}},
    MAGE={{"AI","Arcane Intellect","Arcane Brilliance"}},
    PRIEST={{"PW:F","Power Word: Fortitude","Prayer of Fortitude"},{"DS","Divine Spirit","Prayer of Spirit"}},
    WARRIOR={{"BS","Battle Shout","Commanding Shout"}},
    PALADIN={{"BoM","Blessing of Might","Blessing of Wisdom","Blessing of Kings","Blessing of Sanctuary",
        "Blessing of Light","Blessing of Salvation","Greater Blessing of Might","Greater Blessing of Wisdom",
        "Greater Blessing of Kings","Greater Blessing of Sanctuary","Greater Blessing of Light","Greater Blessing of Salvation"}},
}
local rankIDs={
    ["Mark of the Wild"]={1126,5232,6756,5234,8907,9884,9885},
    ["Gift of the Wild"]={21849,21850},
    ["Thorns"]={467,782,1075,8914,9756,9910},
    ["Prayer of Fortitude"]={21562,21564},
    ["Prayer of Spirit"]={27681},
    ["Arcane Brilliance"]={23028},
}
local abbreviations={
    ["Mark of the Wild"]="MotW",["Gift of the Wild"]="GotW",
    ["Power Word: Fortitude"]="PW:F",["Prayer of Fortitude"]="PoF",
    ["Divine Spirit"]="DS",["Prayer of Spirit"]="PoS",
    ["Arcane Intellect"]="AI",["Arcane Brilliance"]="AB",
    ["Battle Shout"]="BS",["Commanding Shout"]="CS",
    ["Blessing of Might"]="BoM",["Greater Blessing of Might"]="GBoM",
    ["Blessing of Wisdom"]="BoW",["Greater Blessing of Wisdom"]="GBoW",
    ["Blessing of Kings"]="BoK",["Greater Blessing of Kings"]="GBoK",
    ["Blessing of Sanctuary"]="BoSanc",["Greater Blessing of Sanctuary"]="GBoSanc",
    ["Blessing of Light"]="BoL",["Greater Blessing of Light"]="GBoL",
    ["Blessing of Salvation"]="BoSalv",["Greater Blessing of Salvation"]="GBoSalv",
}
local reagent={
    ["Gift of the Wild"]={[21849]=17021,[21850]=17026},
    ["Prayer of Fortitude"]={[21562]=17028,[21564]=17029},
    ["Prayer of Spirit"]=17029,["Arcane Brilliance"]=17020,
}
local give,states,knownSpells={},{},{}
local missingHistory,partyEvents,observedIDs={},{},{}
function A.clearPartyBuffHistory(u)
    if u then missingHistory[u]=nil partyEvents[u]=nil observedIDs[u]=nil
    else missingHistory={} partyEvents={} observedIDs={} end
end
local function read(fn,...)
    if type(fn)~="function" then return nil,false end
    local ok,v=pcall(fn,...)
    if ok and A.safe(v) then return v,true end
    return nil,false
end
-- Read only public, helpful aura events. The cache is per roster slot and
-- reset when that slot's identity changes. It is evidence of a confirmed
-- applied buff, not an inference from the caster's spell success.
function A.notePartyBuffAura(u,info)
    if type(u)~="string" or not u:match("^party[1-4]$") then return end
    if not A.safe(info) or type(info)~="table" or not A.safe(info.isFullUpdate) or info.isFullUpdate==true then
        partyEvents[u]=nil return
    end
    local cache=partyEvents[u] or {} partyEvents[u]=cache
    local function visit(list,fn)
        if A.safe(list) and type(list)=="table" then
            for _,v in ipairs(list) do if A.safe(v) then fn(v) end end
        end
    end
    local function remember(v)
        if not A.safe(v) or type(v)~="table" then return end
        local instance=A.good(v.auraInstanceID)
        if type(instance)~="number" then return end
        local name,id=A.good(v.name),A.good(v.spellId)
        local expiry=A.good(v.expirationTime)
        if A.good(v.isHelpful)==true and (type(name)=="string" or type(id)=="number") then
            cache[instance]={name=name,id=id,expiry=type(expiry)=="number" and expiry or nil}
        else cache[instance]=nil end
    end
    visit(info.removedAuraInstanceIDs,function(id) if type(id)=="number" then cache[id]=nil end end)
    visit(info.updatedAuraInstanceIDs,function(id)
        if type(id)~="number" then return end
        cache[id]=nil
        local v=read(C_UnitAuras and C_UnitAuras.GetAuraDataByAuraInstanceID,u,id)
        remember(v)
    end)
    visit(info.addedAuras,remember)
end
local function learned(name)
    -- Check the actual highest known rank, not merely the base spell.
    local ranks=rankIDs[name] or {}
    for i=#ranks,1,-1 do if A.trained(ranks[i]) then return ranks[i] end end
    local found
    for _,v in ipairs(A.cdKnown or {}) do
        if v.name==name then
            if type(v.id)=="number" and (type(found)~="number" or v.id>found) then found=v.id
            elseif not found then found=true end
        end
    end
    if found then return found end
    local info=read(C_Spell and C_Spell.GetSpellInfo,name)
    if type(info)=="table" and A.good(info.spellID) and A.trained(info.spellID) then return info.spellID end
end
function A.partyBuffBook()
    give={} knownSpells={}
    for _,group in ipairs(families[A.class] or {}) do
        local has=false
        for i=2,#group do
            local ok,id=pcall(learned,group[i])
            if ok and id then knownSpells[group[i]]=id has=true end
        end
        if has then give[#give+1]=group end
    end
end
local function groupReagent(name)
    if name:find("^Greater Blessing of ") then return 21177 end
    local r=reagent[name]
    if type(r)=="table" then return r[knownSpells[name]] or false end
    return r
end
local function hasReagent(id)
    if not id then return false end
    local n,ok=read(C_Item and C_Item.GetItemCount or GetItemCount,id,false,false)
    return ok and type(n)=="number" and n>0
end
local function choice(group,u)
    local ordered={}
    if A.class=="PALADIN" then
        -- Blessings from one paladin do not stack. Prefer Kings when known;
        -- otherwise Wisdom for mana users and Might for melee.
        local power=read(UnitPowerType,u)
        local names={"Kings",power==0 and "Wisdom" or "Might",power==0 and "Might" or "Wisdom","Sanctuary","Light","Salvation"}
        for _,n in ipairs(names) do
            ordered[#ordered+1]="Greater Blessing of "..n
            ordered[#ordered+1]="Blessing of "..n
        end
    elseif A.class=="WARRIOR" then
        ordered={group[2],group[3]}
    else
        for i=#group,2,-1 do ordered[#ordered+1]=group[i] end
    end
    local unavailable
    for _,name in ipairs(ordered) do
        if knownSpells[name] then
            local r=groupReagent(name)
            local isGroup=r~=nil
            local item={label=abbreviations[name] or group[1],spell=name,family=group[1],
                unit=A.class=="WARRIOR" and "player" or u,group=isGroup or A.class=="WARRIOR",
                cast=not isGroup or hasReagent(r)}
            if item.cast then return item end
            unavailable=unavailable or item
        end
    end
    return unavailable
end
-- Do not touch global self-cast, focus-cast or automatic self-heal settings.
-- Choose a free modifier and re-evaluate when the client settings change.
local keyNames={alt="Alt",ctrl="Ctrl",shift="Shift"}
function A.partyBuffModifier()
    local preferred=A.db and A.db.partyBuffKey or "auto"
    if not keyNames[preferred] then preferred="alt" end
    local reserved={}
    if type(GetModifiedClick)~="function" then return nil,"Cannot check the game's cast modifiers" end
    for _,action in ipairs({"SELFCAST","FOCUSCAST","MOUSEOVERCAST"}) do
        local ok,v=pcall(GetModifiedClick,action)
        if not ok or not A.safe(v) then
            -- Some older clients do not expose a mouseover modifier.
            if action=="SELFCAST" then return nil,"Cannot check the game's Self Cast key" end
        elseif type(v)=="string" then
            v=v:lower()
            for k in pairs(keyNames) do
                if v:find(k,1,true) or k=="ctrl" and v:find("control",1,true) then reserved[k]=action end
            end
        end
    end
    -- The optional existing Druid heal shortcut owns Shift-left. Do not
    -- silently overwrite it even when the game itself has no Shift bind.
    if A.class=="DRUID" and A.db and A.db.quickCast and A.trained(774) then
        reserved.shift=reserved.shift or "REJUVENATION"
    end
    for _,k in ipairs({preferred,"alt","ctrl","shift"}) do
        if not reserved[k] then
            local conflict=reserved[preferred]
            return k,conflict and (keyNames[preferred].." is assigned to "..({SELFCAST="Self Cast",FOCUSCAST="Focus Cast",MOUSEOVERCAST="Mouseover Cast",REJUVENATION="Rejuvenation"})[conflict]) or nil
        end
    end
    return nil,"All three modifiers are assigned to cast shortcuts"
end
function A.partyBuffKeyLabel(key) return keyNames[key] or "Unavailable" end

-- Plan actions for the existing, secure party cards BEFORE combat. Missing
-- aura state must never choose or change a protected spell. Select one
-- action per family; group spells are preferred only while reagents exist.
-- A Paladin has one ordinary blessing family; do not offer a second spell
-- that would overwrite it. Situational buffs with drawbacks are excluded.
local secondary={Thorns=true,DS=true}
function A.partyBuffPlan(u)
    local plan={}
    if not A.enabled("partyClicks") or not A.enabled("checkBuff") then return plan end
    if type(u)~="string" or not u:match("^party[1-4]$") then return plan end
    local modifier,reason=A.partyBuffModifier()
    if not modifier then return plan,nil,reason end
    for _,group in ipairs(give) do
        local item=choice(group,u)
        if item and item.cast then
            item.family=group[1]
            item.button=secondary[group[1]] and 2 or 1
            item.modifier=modifier
            item.full=A.partyBuffKeyLabel(modifier).." + "..(item.button==1 and "left-click" or "right-click")
            plan[#plan+1]=item
        end
    end
    return plan,modifier,reason
end
local lastNotice
function A.partyBuffNotice(key,reason)
    local state=(key or "none")..":"..(reason or "")
    if state==lastNotice then return end
    lastNotice=state
    if reason then
        A.message("Party buffs: "..reason..". "..(key and ("Use "..keyNames[key].." + left-click instead.") or "Choose a free cast modifier in Options > Combat.").." Your self-cast settings are unchanged.")
    end
end
function A.partyBuffDebug()
    local names={}
    for _,g in ipairs(give) do names[#names+1]=g[1] end
    local key,reason=A.partyBuffModifier()
    local out={"buff click: "..A.partyBuffKeyLabel(key)..(reason and " ("..reason..")" or ""), "learned: "..(#names>0 and table.concat(names,", ") or "none")}
    for i=1,math.min(4,GetNumSubgroupMembers()) do
        local u="party"..i
        out[#out+1]=u..": "..(states[u] or "not sampled")
        local card=A.partyMembers and A.partyMembers[i]
        if card then
            for _,e in ipairs(card.buffActions or {}) do out[#out+1]=u.." "..e.full.." -> "..e.spell end
        end
    end
    return table.concat(out," | ")
end
-- Visibility alone is not a range check. Require positive spell range for
-- targeted casts, and leave the badge advisory on an unknown result.
function A.buffInReach(n)
    if not n or not n.cast then return false end
    if n.unit=="player" then return A.class=="WARRIOR" end
    local u=n.unit
    if not u then return false end
    if type(UnitInRange)=="function" then
        local ok,inside,checked=pcall(UnitInRange,u)
        if ok and A.safe(inside) and inside==false and A.safe(checked) and checked==true then return false end
    end
    if not u:match("^party[1-4]$") or read(UnitExists,u)~=true or read(UnitIsConnected,u)~=true
        or read(UnitIsDeadOrGhost,u)~=false or read(UnitIsUnit,u,"player")~=false then return false end
    local check=C_Spell and C_Spell.IsSpellInRange or IsSpellInRange
    local v=read(check,n.spell,u)
    if v==nil and type(knownSpells[n.spell])=="number" then v=read(check,knownSpells[n.spell],u) end
    return v==true or v==1
end
function A.partyBuffNeed(u)
    local function done(state,value) states[u]=state return value end
    if #give==0 then return done("no learned group buff") end
    if not A.enabled("checkBuff") then return done("disabled") end
    if A.quiet() or IsInRaid() then return done("paused") end
    if read(UnitExists,u)==false or read(UnitIsConnected,u)==false or read(UnitIsDeadOrGhost,u)==true then
        A.clearPartyBuffHistory(u) return done("not available")
    end
    local visible,visChecked=read(UnitIsVisible,u)
    if visChecked and visible==false and not A.busy() then return done("not visible") end
    -- UnitInRange can be secret or unchecked in Forever. A real checked
    -- out-of-range result rules out a nearby recipient; an unknown result
    -- is not treated as false when the unit is known visible.
    local checkedInRange=false
    if type(UnitInRange)=="function" then
        local ok,inRange,checked=pcall(UnitInRange,u)
        if ok and A.safe(inRange) and A.safe(checked) and checked~=false then
            checkedInRange=inRange==true
        end
    end
    if not A.busy() and not checkedInRange and not (visChecked and visible==true) then return done("range/visibility unknown") end
    local api=C_UnitAuras
    if not api then return done("aura API unavailable") end
    local buffs,complete={},false
    local ids=observedIDs[u] or {} observedIDs[u]=ids
    local restricted=read(C_Secrets and C_Secrets.ShouldAurasBeSecret)==true
    if api.GetAuraDataByIndex then
        local readable=true
        for i=1,255 do
            local v,ok=read(api.GetAuraDataByIndex,u,i,"HELPFUL")
            if not ok then readable=false break end
            if v==nil then complete=readable and not restricted break end
            if type(v)~="table" then readable=false break end
            local name=A.good(v.name)
            if type(name)=="string" then
                buffs[name]=true
                local id=A.good(v.spellId)
                if type(id)=="number" then ids[name]=id end
            else readable=false end
        end
    end
    if complete then partyEvents[u]=nil end
    local history=missingHistory[u] or {}
    missingHistory[u]=history
    local missing,needs,unknown={},{},false
    for _,group in ipairs(give) do
        local covered,known=false,complete
        for i=2,#group do if buffs[group[i]] then covered=true break end end
        if not covered and not complete then
            known=visible==true or checkedInRange
            for i=2,#group do
                local name=group[i]
                local secrecy,checked=read(C_Secrets and C_Secrets.ShouldSpellAuraBeSecret,name)
                -- Try by name, then exact known or observed rank, even if
                -- the indexed scan failed. Never infer missing from a
                -- restricted or invisible query.
                local aura,ok=read(api.GetAuraDataBySpellName,u,name,"HELPFUL")
                if ok and type(aura)=="table" then covered=true break end
                local candidates,added={},{ }
                local function candidate(id)
                    if type(id)=="number" and not added[id] then candidates[#candidates+1]=id added[id]=true end
                end
                candidate(ids[name]) candidate(knownSpells[name])
                for _,id in ipairs(rankIDs[name] or {}) do candidate(id) end
                for _,id in ipairs(candidates) do
                    local v,success=read(api.GetUnitAuraBySpellID,u,id)
                    if success and type(v)=="table" then covered=true ids[name]=id break end
                end
                if covered then break end
                if not ok or (checked and secrecy~=false) or (restricted and not checked) then known=false end
            end
            if not covered and not known then
                local now=GetTime and GetTime() or 0
                for instance,a in pairs(partyEvents[u] or {}) do
                    if a.expiry and a.expiry>0 and a.expiry<=now then partyEvents[u][instance]=nil
                    else
                        for i=2,#group do
                            local name=group[i]
                            if a.name==name or type(a.id)=="number" and (a.id==ids[name] or a.id==knownSpells[name]) then covered=true break end
                            if type(a.id)=="number" then
                                for _,id in ipairs(rankIDs[name] or {}) do if a.id==id then covered=true break end end
                            end
                            if covered then break end
                        end
                    end
                    if covered then break end
                end
            end
        end
        if covered then history[group[1]]=nil
        elseif known then
            local item=choice(group,u)
            history[group[1]]=item~=nil
            if item then needs[#needs+1]=item missing[#missing+1]=item.label end
        else
            unknown=true
            -- Retain confirmed pre-combat absence only as an advisory.
            -- A question mark distinguishes it from a current observation.
            if A.busy() and history[group[1]] then
                local item=choice(group,u)
                if item then
                    item.cast=false item.uncertain=true item.label=item.label.."?"
                    needs[#needs+1]=item missing[#missing+1]=item.label
                end
            end
        end
    end
    if #missing>0 then
        local warning="Need "..table.concat(missing," + ")
        states[u]=warning
        return warning,needs
    end
    return done(unknown and "buff data restricted" or "covered")
end
