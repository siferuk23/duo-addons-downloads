-- Combat warnings are ordinary visual frames. A separate prepared
-- modifier-controlled secure pane can expose fixed class spell actions.
local _,M=...
local E=M.effects
local function public(fn,...)
    if type(fn)~="function" then return nil,false end
    local ok,v=pcall(fn,...)
    if ok and not (issecretvalue and issecretvalue(v)) then return v,true end
    return nil,false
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
    local probed={}
    local function probe(name,id)
        if type(name)=="string" and name~="" and not probed[name] then
            probed[name]=true
            local aura,ok=public(C_UnitAuras and C_UnitAuras.GetAuraDataBySpellName,"player",name,"HELPFUL")
            if ok then
                local data=E.readAura(aura,name)
                if data then seen[data.name or name]=true E.addAura(a,data) end
            end
        end
        if id and not probed[id] then
            probed[id]=true
            local aura,ok=public(C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID,id)
            if ok then
                local data=E.readAura(aura,name,id)
                if data then if data.name then seen[data.name]=true end E.addAura(a,data) end
            end
        end
    end
    for _,g in ipairs(snapshot or {}) do
        for _,name in ipairs(g.auraNames or {}) do probe(name) end
        if g.key=="food" then probe("Well Fed") probe("Well-Fed") end
        for _,item in ipairs(g.list or {}) do
            if item.families then probe(item.auraName or item.name,item.auraID) probe(item.name) end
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
        if covered then g.lastMissing=false
        elseif g.hand and weapons[g.hand] and weapons[g.hand].active==false
            or complete and (g.auraNames or g.key=="food" or item.families) then g.lastMissing=true end
        if not db.hide[g.key] then
            if expiry then
                out[#out+1]={group=g,item=renewable,renewal=expiry,uncertain=false}
            elseif g.lastMissing and not covered and available(item) then
                out[#out+1]={group=g,item=item,uncertain=not complete or not g.auraNames}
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
