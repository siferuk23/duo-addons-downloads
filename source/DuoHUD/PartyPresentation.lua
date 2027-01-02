-- Public identity cache and native current-power meter for party cards.
local _,A=...
if not A.active then return end
local identities={}
local function public(fn,...)
    if type(fn)~="function" then return nil end
    local ok,v=pcall(fn,...)
    if ok and A.safe(v) then return v end
end
local function nonempty(v)
    return type(v)=="string" and v:match("%S") and v or nil
end
function A.partyIdentity(u)
    local guid=nonempty(public(UnitGUID,u))
    local old=identities[u]
    if old and guid and old.guid and old.guid~=guid then
        identities[u]=nil old=nil
        if A.clearPartyBuffHistory then A.clearPartyBuffHistory(u) end
    end
    local name=nonempty(public(UnitName,u)) or nonempty(public(UnitFullName,u)) or nonempty(public(GetUnitName,u,true))
    if name then
        if old and old.name~=name and A.clearPartyBuffHistory then A.clearPartyBuffHistory(u) end
        identities[u]={name=name,guid=guid or (old and old.guid)}
        return name
    end
    return old and old.name or ("Party "..(u:match("%d+") or ""))
end
function A.refreshPartyIdentities()
    for i=1,4 do
        local u="party"..i
        local old=identities[u]
        local guid=nonempty(public(UnitGUID,u))
        local name=nonempty(public(UnitName,u)) or nonempty(public(UnitFullName,u)) or nonempty(public(GetUnitName,u,true))
        -- A roster change invalidates unverified slot history. Keep a
        -- record only if a public GUID or public name still confirms it.
        if public(UnitExists,u)==false or not old or not ((guid and old.guid==guid) or (not guid and name and old.name==name)) then
            identities[u]=nil
            if A.clearPartyBuffHistory then A.clearPartyBuffHistory(u) end
        end
        if public(UnitExists,u)==true then A.partyIdentity(u) end
    end
end
local colors={[0]={.24,.57,1},[1]={.93,.23,.24},[2]={1,.55,.25},[3]={1,.81,.20},[4]={.4,.83,.42},[6]={.25,.8,.95},[8]={.65,.54,1},[9]={.93,.9,.64}}
function A.partyPowerMeter(bar,u,demoType,demoValue)
    local p,v,m
    if demoType~=nil then p,v,m=demoType,demoValue or 45,100
    else
        p=public(UnitPowerType,u)
        local ok
        ok,v=pcall(UnitPower,u) if not ok then v=nil end
        ok,m=pcall(UnitPowerMax,u) if not ok then m=nil end
    end
    if (A.safe(v) and type(v)~="number") or (A.safe(m) and (type(m)~="number" or m<=0)) then
        bar:Hide() return false
    end
    local c=colors[p] or {.63,.70,.77}
    bar:SetStatusBarColor(c[1],c[2],c[3])
    -- Never calculate a ratio from private values. The native meter can
    -- sometimes accept them directly even when Lua cannot inspect them.
    local ok=pcall(function() bar:SetMinMaxValues(0,m) bar:SetValue(v) end)
    bar:SetShown(ok)
    return ok
end
