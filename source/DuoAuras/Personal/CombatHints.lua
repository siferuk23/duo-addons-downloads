-- Combat warnings are ordinary visual frames. A separate prepared
-- modifier-controlled secure pane can expose fixed class spell actions.
local _,B=...
local M=B
if B.isAuraBundle then M=B.personal if not M then return end end
local E=M.effects
local function public(fn,...)
    if type(fn)~="function" then return nil,false end
    local ok,v=pcall(fn,...)
    if ok and not (issecretvalue and issecretvalue(v)) then return v,true end
    return nil,false
end
-- UNIT_AURA may still deliver readable, positive updates when indexed
-- enumeration is unavailable. Retain only confirmed helpful instances,
-- invalidate on update/removal/full scan; never interpret a secret field.
local eventAuras={}
function M.resetSupplyAuraEvents() eventAuras={} end
function M.noteSupplyAuraEvent(info)
    info=E.publicValue(info)
    if type(info)~="table" or (issecretvalue and issecretvalue(info.isFullUpdate)) or info.isFullUpdate==true then
        M.resetSupplyAuraEvents() return
    end
    local function visit(list,fn)
        list=E.publicValue(list)
        if type(list)=="table" then
            for _,v in ipairs(list) do v=E.publicValue(v) if v~=nil then fn(v) end end
        end
    end
    local function remember(v)
        if type(v)~="table" then return end
        local data=E.readAura(v)
        if data and data.instance then
            if E.publicValue(v.isHelpful)==true then eventAuras[data.instance]=data
            else eventAuras[data.instance]=nil end
        end
    end
    visit(info.removedAuraInstanceIDs,function(id) if type(id)=="number" then eventAuras[id]=nil end end)
    visit(info.updatedAuraInstanceIDs,function(id)
        if type(id)~="number" then return end
        eventAuras[id]=nil
        local v=public(C_UnitAuras and C_UnitAuras.GetAuraDataByAuraInstanceID,"player",id)
        if v then remember(v) end
    end)
    visit(info.addedAuras,remember)
end
-- Proven self-only spells can dismiss a last-known-missing advisory when
-- the client confirms their cast, NOT manufacture aura duration/coverage.
-- Targetable buffs (including Earth Shield and Mark) require actual aura evidence.
local selfOnly={
    ["Frost Armor"]=true,["Ice Armor"]=true,["Mage Armor"]=true,["Molten Armor"]=true,
    ["Demon Skin"]=true,["Demon Armor"]=true,["Fel Armor"]=true,
    ["Inner Fire"]=true,["Shadowguard"]=true,
    ["Lightning Shield"]=true,["Water Shield"]=true,["Righteous Fury"]=true,
}
function M.supplyCastReceipt(snapshot,spellID)
    spellID=E.publicValue(spellID)
    if type(spellID)~="number" then return end
    for _,g in ipairs(snapshot or {}) do
        for _,v in ipairs(g.list or {}) do
            if v.spell and v.id==spellID and (selfOnly[v.name] or
                v.name:match("^Aspect of the ") or v.name:match("^Seal of ")) then
                g.lastMissing=false
                -- Do not clear an actually readable missing/expiry result.
                -- Discard only stale event observations of the old variant.
                for id,a in pairs(eventAuras) do if a.name==v.name or a.spellId==spellID then eventAuras[id]=nil end end
            end
        end
    end
end
function M.supplyAuraObservation()
    local a,seen,complete={},{},false
    local api=C_UnitAuras
    if api and api.GetAuraDataByIndex then
        local restricted=public(C_Secrets and C_Secrets.ShouldAurasBeSecret)
        local readable=restricted~=true
        for i=1,255 do
            local v,ok=public(api.GetAuraDataByIndex,"player",i,"HELPFUL")
            if not ok then break end
            if v==nil then complete=readable break end
            if type(v)~="table" then break end
            local data=E.readAura(v)
            if data and type(data.name)=="string" then
                seen[data.name]=true
                E.addAura(a,data)
            else readable=false end
        end
    end
    return a,seen,complete
end
function M.combatSupplyHints(snapshot,db)
    local a,seen,complete=M.supplyAuraObservation()
    local now=GetTime and GetTime() or 0
    local weapons=E.weaponState(now)
    -- Direct, readable aura queries also carry real timing. Do not make
    -- the absence of a restricted query proof of expiry.
    local probed,knownAbsent={},{}
    local function add(data)
        if not data then return end
        if data.expirationTime and data.expirationTime>0 and data.expirationTime<=now then return end
        if data.name then seen[data.name]=true end
        E.addAura(a,data)
    end
    local function probe(name,id)
        if type(name)=="string" and name~="" and not probed[name] then
            probed[name]=true
            local aura,ok=public(C_UnitAuras and C_UnitAuras.GetAuraDataBySpellName,"player",name,"HELPFUL")
            if ok then
                local data=E.readAura(aura,name)
                add(data)
                if aura==nil then
                    local secrecy,checked=public(C_Secrets and C_Secrets.ShouldSpellAuraBeSecret,name)
                    knownAbsent[name]=checked and secrecy==false or false
                end
            end
        end
        if id and not probed[id] then
            probed[id]=true
            local api=C_UnitAuras or {}
            local aura,ok=public(api.GetPlayerAuraBySpellID,id)
            if ok then add(E.readAura(aura,name,id)) end
            if not ok or not aura then
                aura,ok=public(api.GetUnitAuraBySpellID,"player",id)
                if ok then add(E.readAura(aura,name,id)) end
            end
        end
    end
    for _,g in ipairs(snapshot or {}) do
        for _,name in ipairs(g.auraNames or {}) do probe(name) end
        if g.key=="food" then probe("Well Fed") probe("Well-Fed") end
        for _,item in ipairs(g.list or {}) do
            if item.spell and g.auraNames and not g.hand then probe(item.name,item.id) end
            if item.families then probe(item.auraName or item.name,item.auraID) probe(item.name) end
        end
        -- Exact previously observed IDs also cover ranks not in our spellbook.
        for name,id in pairs(g.observedIDs or {}) do probe(name,id) end
    end
    if complete then
        M.resetSupplyAuraEvents()
    else
        -- Prefer current positive queries; a prior event cannot override
        -- newer timings from a directly readable aura.
        for id,data in pairs(eventAuras) do
            if data.expirationTime and data.expirationTime>0 and data.expirationTime<=now then eventAuras[id]=nil
            else
                local current=false
                for _,v in ipairs(a) do
                    if v.instance==id or data.name and data.name==v.name or data.spellId and data.spellId==v.spellId then current=true break end
                end
                if not current then add(data) end
            end
        end
    end
    local coverage=E.active(a,db.catalog)
    local context=E.renewalContext(a,db,now,weapons)
    local out={}
    for _,g in ipairs(snapshot or {}) do
        local item=g.list[1]
        local covered=false
        for _,name in ipairs(g.auraNames or {}) do
            if seen[name] then covered=true break end
        end
        if g.auraNames and not covered then
            for _,v in ipairs(a) do
                for _,candidate in ipairs(g.list or {}) do
                    if candidate.spell and candidate.id==v.spellId then covered=true break end
                end
                if covered then break end
            end
        end
        if g.key=="food" then
            for n in pairs(seen) do if E.wellFed(n) then covered=true break end end
        elseif item.families then
            for _,v in ipairs(g.list) do
                if E.covered(coverage,v.families) then covered=true break end
            end
        elseif g.hand then
            covered=weapons[g.hand] and weapons[g.hand].active==true or false
        end
        local function available(v)
            -- Food, ordinary applied weapon coatings, and explicitly
            -- rest-only effects wait for the out-of-combat collection.
            if g.key=="food" or v.restOnly or g.hand and not v.spell then return false end
            if v.spell then return true end
            local count=public(C_Item and C_Item.GetItemCount or GetItemCount,v.id)
            return type(count)~="number" or count>0
        end
        local renewals=E.groupRenewals(g,context)
        local renewable,expiry
        for _,v in ipairs(g.list) do
            if renewals[v.id] and available(v) then renewable=v expiry=renewals[v.id] break end
        end
        -- Only previously selected groups are present in the snapshot.
        -- A complete scan can confirm an expiry for food or known
        -- consumables as well as class buffs. Weapon state is separate.
        local classAbsent=g.auraNames and #g.auraNames>0 and not g.hand
        for _,name in ipairs(g.auraNames or {}) do if not knownAbsent[name] then classAbsent=false break end end
        if covered then g.lastMissing=false
        elseif g.hand and weapons[g.hand] and weapons[g.hand].active==false
            or classAbsent or complete and (g.auraNames or g.key=="food" or item.families) then g.lastMissing=true end
        if not db.hide[g.key] then
            if expiry then
                out[#out+1]={group=g,item=renewable,renewal=expiry,uncertain=false}
            elseif g.lastMissing and not covered and available(item) then
                out[#out+1]={group=g,item=item,uncertain=not g.auraNames or not (complete or classAbsent)}
            end
        end
    end
    return out
end

-- Select one explicit, learned self-buff per maintained class family.
-- No bag items, weapon coatings, summons, stone creation, or dynamically
-- selected action. Respect user pins and prefer the currently maintained
-- variant, then the family's listed preference, without using aura state
-- to change a protected binding during combat.
function M.combatBuffPlan(snapshot,db,collapsed)
    local key=db.clickKey or "alt"
    if db.off or collapsed or db.moveKey==key or not (key=="alt" or key=="ctrl" or key=="shift") then
        return {},nil
    end
    local plan={}
    for _,g in ipairs(snapshot or {}) do
        if g.auraNames and #g.auraNames>0 and not g.hand and not (db.hide and db.hide[g.key]) then
            local options={}
            for _,item in ipairs(g.list or {}) do
                if item.spell and not item.noTarget and type(item.name)=="string"
                    and not (db.spellOff and db.spellOff[item.name]) then
                    options[item.name]=item
                end
            end
            local pin=db.pin and db.pin[g.key]
            local item
            for _,name in ipairs(g.auraNames) do
                local option=options[name]
                if option and pin and pin==option.id then item=option break end
            end
            -- Avoid spending group-buff reagents just to refresh yourself,
            -- unless the player explicitly chose that variant or no single
            -- target option exists.
            local function groupSpell(name)
                return name=="Gift of the Wild" or name=="Arcane Brilliance"
                    or name:find("^Prayer of ") or name:find("^Greater Blessing of ")
            end
            if not item and g.activeName and not groupSpell(g.activeName) then item=options[g.activeName] end
            if not item then
                for _,name in ipairs(g.auraNames) do
                    if options[name] and not groupSpell(name) then item=options[name] break end
                end
            end
            if not item then
                for _,name in ipairs(g.auraNames) do
                    if options[name] then item=options[name] break end
                end
            end
            if item then plan[#plan+1]={key=g.key,item=item,modifier=key} end
        end
    end
    table.sort(plan,function(a,b) return a.key<b.key end)
    for i,a in ipairs(plan) do a.slot=i end
    return plan,#plan>0 and key or nil
end
function M.combatBuffCondition(key)
    if key=="alt" or key=="ctrl" or key=="shift" then return "[combat,mod:"..key.."] show; hide" end
    return "hide"
end
function M.bindCombatBuff(button,action)
    if InCombatLockdown and InCombatLockdown() then return false end
    for _,p in ipairs({"alt-","ctrl-","shift-"}) do
        button:SetAttribute(p.."type1",nil)
        button:SetAttribute(p.."spell1",nil)
        button:SetAttribute(p.."unit1",nil)
        button:SetAttribute(p.."checkselfcast1",false)
        button:SetAttribute(p.."checkfocuscast1",false)
        button:SetAttribute(p.."checkmouseovercast1",false)
    end
    button:SetAttribute("*type1","none")
    button:SetAttribute("*type2","none")
    button:SetAttribute("checkselfcast",false)
    button:SetAttribute("checkfocuscast",false)
    button:SetAttribute("checkmouseovercast",false)
    if not action then return true end
    local key=action.modifier
    if key~="alt" and key~="ctrl" and key~="shift" then return false end
    if not action.item.spell or action.item.noTarget then return false end
    local p=key.."-"
    button:SetAttribute(p.."type1","spell")
    button:SetAttribute(p.."spell1",action.item.castName or action.item.name)
    button:SetAttribute(p.."unit1","player")
    return true
end
