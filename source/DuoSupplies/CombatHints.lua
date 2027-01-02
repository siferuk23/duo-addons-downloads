-- Combat warnings are ordinary visual frames, never secure actions.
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
