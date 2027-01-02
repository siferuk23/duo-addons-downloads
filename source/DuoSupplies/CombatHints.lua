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
            local n,id=v.name,v.spellId
            if not (issecretvalue and issecretvalue(n)) and type(n)=="string" then
                seen[n]=true
                if issecretvalue and issecretvalue(id) then id=nil end
                a[#a+1]={name=n,spellId=id}
            else readable=false end
        end
    end
    return a,seen,complete
end
function M.combatSupplyHints(snapshot,db)
    local a,seen,complete=M.supplyAuraObservation()
    local coverage=E.active(a,db.catalog)
    local out={}
    for _,g in ipairs(snapshot or {}) do
        local item=g.list[1]
        local covered=false
        for _,name in ipairs(g.auraNames or {}) do
            local aura,ok=public(C_UnitAuras and C_UnitAuras.GetAuraDataBySpellName,"player",name,"HELPFUL")
            if seen[name] or ok and type(aura)=="table" then covered=true break end
        end
        if g.key=="food" then
            for n in pairs(seen) do if E.wellFed(n) then covered=true break end end
        elseif item.families then covered=covered or E.covered(coverage,item.families)
        elseif g.hand then
            local ok,mh,_,_,_,oh=pcall(GetWeaponEnchantInfo)
            if ok then
                local v=oh
                if g.hand==16 then v=mh end
                if not (issecretvalue and issecretvalue(v)) and v==true then covered=true end
            end
        end
        local depleted=false
        if not item.spell then
            local count=public(C_Item and C_Item.GetItemCount or GetItemCount,item.id)
            depleted=type(count)=="number" and count<=0
        end
        -- A complete aura scan can determine new missing class buffs.
        -- Other inventory reminders retain the last safe bag observation.
        if covered then g.lastMissing=false
        elseif g.auraNames and complete and #g.auraNames>0 then g.lastMissing=true end
        if g.lastMissing and not covered and not depleted and not db.hide[g.key] then
            out[#out+1]={group=g,uncertain=not complete or not g.auraNames}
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
