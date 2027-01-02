-- Compact native tracker: a single engine-owned AuraContainer per enemy.
-- Never inspect protected AuraButtons/counts. Group colours are fixed at
-- initialization; the engine decides which of our personal auras exist.
local _,B=...
local M=B
if B.isAuraBundle then M=B.enemy if not M then return end end
local legacy={}
for _,k in ipairs({"nativeInit","nativeOptions","nativeRefresh","nativeSetMode","nativeWidth","nativeActive","nativePlace","nativeStatus","syncPlates","dropPlate","usesPlate"}) do legacy[k]=M[k] end
local groups={
    {key="damage",color={.27,.86,.76}},
    {key="control",color={1,.72,.30}},
    {key="debuffs",color={.74,.54,.98}},
}
local settings,root,fallback,ready
local slots,assigned,ordered={},{},{}
local plateTarget,engineMode=nil,true
local limit=8
local C=M.compactLayout
local size,iconWidth,width=22,C.line(22),C.width(22)
local function public(x)
    if issecretvalue and issecretvalue(x) then return nil end
    return x
end
local function hostile(u)
    return public(UnitExists(u))==true and public(UnitCanAttack("player",u))==true and public(UnitIsDeadOrGhost(u))==false
end
local function enabled(key)
    return not settings.disabled[key] and (key=="damage" or not settings.only)
end
local function filters(d)
    local damage,control,exclude={},{},{}
    local function register(name,id)
        if type(id)~="number" or id<=0 then return end
        local canonical=M.canonical(name,id)
        local k=canonical:lower()
        if d.hide[k] then exclude[id]=true return end
        if M.auraGroups[canonical]=="control" then
            control[id]=true exclude[id]=true
        elseif not M.auraGroups[canonical] and (M.dotSpells[canonical]~=nil or d.add[k]) then
            damage[id]=true exclude[id]=true
        end
    end
    for id,name in pairs(M.rankNames) do register(name,id) end
    local function lookup(n)
        if not C_Spell or not C_Spell.GetSpellInfo then return end
        local ok,v=pcall(C_Spell.GetSpellInfo,n)
        if ok and public(v) then register(n,public(v.spellID)) end
    end
    for n in pairs(M.dotSpells) do lookup(n) end
    for n in pairs(M.auraGroups) do lookup(n) end
    for n in pairs(d.add) do lookup(d.customNames[n] or n) end
    for n in pairs(d.hide) do lookup(n) end
    return {damage={includeSpellIDs=damage,isFromPlayerOrPlayerPet=true},
            control={includeSpellIDs=control,isFromPlayerOrPlayerPet=true},
            debuffs={excludeSpellIDs=exclude,isFromPlayerOrPlayerPet=true}}
end
local function makeSlot(n,map)
    local s={number=n}
    local f=CreateFrame("AuraContainer",nil,root,"CustomAuraContainerTemplate,DisableUntrustedLayoutScriptsTemplate")
    s.frame=f
    f:Hide() f:SetSize(1,1) f:SetPoint("TOPLEFT",root,"TOPLEFT",0,0)
    if f.SetEditModePreviewEnabled then f:SetEditModePreviewEnabled(false) end
    local wrap=f.SetFlowLayoutMaximumLineSize or f.SetAuraLayoutRowWidth
    assert(wrap and f.SetAuraGroupEnabled,"Compact group layout unavailable")
    local point=f.SetFlowLayoutAnchorPoint or f.SetAuraLayoutAnchorPoint
    if point then point(f,"TOPLEFT") end
    local growth=f.SetFlowLayoutGrowthDirection or f.SetAuraLayoutGrowthDirection
    if growth then growth(f,1,-1) end
    wrap(f,iconWidth)
    for i,g in ipairs(groups) do
        local color=g.color
        f:AddAuraGroup(g.key,"HARMFUL|PLAYER",{
            maxFrameCount=settings.rows or 14,candidateFilters=map[g.key],
            layout={elementWidth=size,elementHeight=C.cell(size),elementSpacing=C.spacing,lineSpacing=2,
                groupSpacing=3,groupLineSpacing=2,forceNewLine=false,layoutIndex=i},
            initializeFrame=function(b) C.button(b,color,size) end,
        })
        f:SetAuraGroupEnabled(g.key,enabled(g.key))
    end
    s.ui=C.nativeHeader(s.frame,root,width)
    return s
end
local function matches(u,v)
    if not u or public(UnitExists(v))~=true then return false end
    if UnitIsUnit then
        local ok,same=pcall(UnitIsUnit,u,v)
        if ok and public(same)~=nil then return same end
    end
    local a,b=public(UnitGUID(u)),public(UnitGUID(v))
    if a and b then return a==b end
    if C_NamePlate and C_NamePlate.GetNamePlateForUnit then
        local ok,x=pcall(C_NamePlate.GetNamePlateForUnit,u)
        local ok2,y=pcall(C_NamePlate.GetNamePlateForUnit,v)
        if ok and ok2 and public(x) and public(y) then return x==y end
    end
    return nil
end
local function updateLabel(s,u,selected)
    local ui=s.ui
    local name=public(UnitName(u)) or "Enemy"
    local t=selected and not settings.noTarget
    local h=not settings.noHover and matches(u,"mouseover")==true
    local f=not settings.noFocus and matches(u,"focus")==true
    local id=not settings.noIds and s.number
    s.estimate=M.publicPrediction and M.predictionText(M.publicPrediction(u,GetTime(),settings)) or nil
    C.paint(ui,name,id,t,h,f,s.estimate)
end
local function display(s,on)
    if s.on~=on then
        s.frame:SetShown(on) s.ui.clip:SetShown(on) s.on=on
    end
end
local function bind(s,u)
    if s.binding==u then return end
    display(s,false)
    s.frame:SetUnit(u) s.frame:UpdateAllAuras()
    s.binding=u s.predAt=nil s.estimate=nil
end
local function release(s)
    if s.unit then assigned[s.unit]=nil end
    display(s,false) s.unit=nil s.binding=nil
end
local function disable(reason)
    M.nativeError=tostring(public(reason) or "restricted")
    ready=false
    if root then root:Hide() end
end
local function sync(units,priority)
    local candidates,active={},{}
    plateTarget=nil
    for u in pairs(units) do
        if hostile(u) then
            local yes=matches(u,"target")
            if yes then priority[u]=priority.counter or 0 plateTarget=u end
            if yes~=nil then candidates[#candidates+1]=u end
        end
    end
    table.sort(candidates,function(a,b)
        if a==b then return false end
        if a==plateTarget then return true elseif b==plateTarget then return false end
        local x,y=priority[a] or 0,priority[b] or 0
        if x~=y then return x>y end
        if assigned[a] and not assigned[b] then return true end
        if assigned[b] and not assigned[a] then return false end
        local i,j=tonumber(a:match("%d+$")),tonumber(b:match("%d+$"))
        if i and j and i~=j then return i<j end
        return a<b
    end)
    local reserve=not plateTarget and hostile("target")
    local count=math.min(limit-(reserve and 1 or 0),#candidates)
    for i=1,count do active[candidates[i]]=true end
    for _,s in ipairs(slots) do if s.unit and not active[s.unit] then release(s) end end
    for i=1,count do
        local u=candidates[i]
        if not assigned[u] then
            for _,s in ipairs(slots) do
                if not s.unit then s.unit=u assigned[u]=s break end
            end
        end
    end
    ordered={}
    for _,s in ipairs(slots) do
        if s.unit then
            ordered[#ordered+1]=s
            bind(s,s.unit==plateTarget and "target" or s.unit)
            updateLabel(s,s.unit,s.unit==plateTarget)
        end
    end
    -- Never bind/show a friendly or missing target. A self buff such
    -- as Boosted Rest must not appear as an offensive effect.
    if reserve then bind(fallback,"target") updateLabel(fallback,"target",true)
    else display(fallback,false) fallback.binding=nil end
end
function M.syncPlates(units,priority)
    if not M.nativeActive() then return end
    local ok,why=pcall(sync,units,priority)
    if not ok then disable(why) end
end
function M.dropPlate(u)
    if not ready then return end
    if u then if assigned[u] then release(assigned[u]) end
    else
        for _,s in ipairs(slots) do release(s) end
        ordered={} plateTarget=nil
        display(fallback,false) fallback.binding=nil
    end
end
function M.usesPlate(u)
    if not M.nativeActive() then return false end
    if assigned[u] then return true end
    if u=="mouseover" or u=="focus" then
        for _,s in ipairs(ordered) do if matches(s.unit,u) then return true end end
    end
    return false
end
local function build(d)
    if C_AddOns and C_AddOns.LoadAddOn and C_AddOns.IsAddOnLoaded and not C_AddOns.IsAddOnLoaded("Blizzard_AuraContainer") then
        pcall(C_AddOns.LoadAddOn,"Blizzard_AuraContainer")
    end
    settings=d
    size=math.max(16,math.min(32,math.floor(tonumber(d.iconSize) or 22)))
    iconWidth=C.line(size)
    width=C.width(size)
    root=CreateFrame("Frame",nil,UIParent,"DisableUntrustedLayoutScriptsTemplate")
    root:SetSize(1,1) root:SetPoint("CENTER",UIParent,"CENTER")
    root:SetFrameStrata("MEDIUM") root:Hide()
    local map=filters(d)
    fallback=makeSlot(nil,map)
    for n=1,limit do slots[n]=makeSlot(n,map) end
    ready=true
    M.compactNative=true
end
function M.nativeInit(d)
    local ok,why=pcall(build,d)
    if ok then return end
    disable(why)
    M.compactError=M.nativeError
    -- Retain the proven R13 native engine as a compatibility option if
    -- the client's multi-group API differs. Friendly gate fixed there too.
    if legacy.nativeInit then
        for k,v in pairs(legacy) do M[k]=v end
        M.compactNative=false
        legacy.nativeInit(d)
    end
end
function M.nativeOptions()
    if not ready then return end
    local function change()
        local map=filters(settings)
        local function one(s)
            for _,g in ipairs(groups) do
                s.frame:SetAuraGroupCandidateFilters(g.key,map[g.key])
                s.frame:SetAuraGroupMaxFrameCount(g.key,settings.rows or 14)
                s.frame:SetAuraGroupEnabled(g.key,enabled(g.key))
            end
            if s.binding then s.frame:UpdateAllAuras() end
        end
        one(fallback) for _,s in ipairs(slots) do one(s) end
    end
    local ok,why=pcall(change)
    if not ok then disable(why) end
end
function M.nativeRefresh()
    if not ready or not engineMode then return end
    -- Immediately remove every target-bound display on target change;
    -- do not refresh "target" while the new unit might be friendly.
    display(fallback,false) fallback.binding=nil
    for _,s in ipairs(slots) do
        if s.binding=="target" then display(s,false) s.binding=nil end
    end
end
function M.nativeSetMode(use) engineMode=use end
function M.nativeWidth() return width end
function M.nativeActive()
    return ready and engineMode and not settings.off and not settings.move and not M.hudMode and not settings.nativeOff
end
local function place(offsets,columns)
    if not M.nativeActive() then if root then root:Hide() end return end
    local col=columns.damage
    if not col then root:Hide() return end
    local x=col.x-width/2
    local y=col.y-(offsets[col.id] or 0)
    local prior
    local function put(s,on)
        if not on then display(s,false) return end
        if s.prior~=prior or not prior and (s.x~=x or s.y~=y) then
            s.frame:ClearAllPoints()
            if prior then s.frame:SetPoint("TOPLEFT",prior,"BOTTOMLEFT",0,0)
            else s.frame:SetPoint("TOPLEFT",UIParent,"CENTER",x,y) end
            s.prior=prior s.x=x s.y=y
        end
        prior=s.frame display(s,true)
    end
    -- Stable numbered slots always precede the unnumbered target fallback.
    -- No name is drawn for an empty aura container (clipping).
    for _,s in ipairs(ordered) do put(s,true) end
    put(fallback,not plateTarget and hostile("target"))
    if not root:IsShown() then
        root:Show()
        if fallback.binding then fallback.frame:UpdateAllAuras() end
        for _,s in ipairs(ordered) do if s.binding then s.frame:UpdateAllAuras() end end
    end
end
function M.nativePlace(offsets,columns)
    if not ready then return end
    local ok,why=pcall(place,offsets,columns)
    if not ok then disable(why) end
end
function M.nativeStatus()
    if not ready then return "compact unavailable: "..(M.nativeError or "not loaded") end
    if not engineMode then return "compact readable mode" end
    if not M.nativeActive() then return "off or moving" end
    return "compact ready | nameplates "..#ordered.."/"..limit.." | "..(plateTarget and "target #"..assigned[plateTarget].number or (hostile("target") and "target fallback" or "no hostile target"))
end
