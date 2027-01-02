-- Forever can draw an enemy's personal debuffs without exposing them to Lua.
-- We configure the display once. Blizzard owns visibility, clock and updates.
local _,B=...
local M=B
if B.isAuraBundle then M=B.enemy if not M then return end end
local groups={
    {key="damage",label="DOT",color={.37,.96,.81}},
    {key="control",label="CC",color={1,.73,.35}},
    {key="debuffs",label="DEBUFF",color={.79,.72,1}},
}
local root,settings,ready,width
local slots,ordered,assigned={},{},{}
local limit=8
local C=M.compactLayout
local size=22
local engineMode=true
local plateTarget
local otherRoot,filter,otherError
local function readable(v)
    if issecretvalue and issecretvalue(v) then return nil end
    return v
end
local function fail(reason)
    if root then root:Hide() end
    ready=false
    M.nativeError=(issecretvalue and issecretvalue(reason)) and "restricted" or tostring(reason)
end
local function decorate(b,group)
    C.button(b,group.color,size)
    group.initialized=group.initialized+1
end
-- Explicitly known ranks, supplemented by the client's spell catalogue.
-- Anything outside these sets stays visible in the residual debuff group.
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
        if ok and not (issecretvalue and issecretvalue(v)) and v then
            local id=v.spellID
            if not (issecretvalue and issecretvalue(id)) then register(n,id) end
        end
    end
    for n in pairs(M.dotSpells) do lookup(n) end
    for n in pairs(M.auraGroups) do lookup(n) end
    for n in pairs(d.add) do lookup(d.customNames[n] or n) end
    for n in pairs(d.hide) do lookup(n) end
    return {damage={includeSpellIDs=damage,isFromPlayerOrPlayerPet=true},
            control={includeSpellIDs=control,isFromPlayerOrPlayerPet=true},
            debuffs={excludeSpellIDs=exclude,isFromPlayerOrPlayerPet=true}}
end
-- The client owns the buttons after registration. Keep our decoration on a
-- sibling, clipped to the live block. No button lookups or size reads.
local function decoration(g,parent)
    return C.nativeHeader(g.frame,parent,width)
end
local function paint(g,show)
    local ui=g.ui
    if not show then ui.clip:Hide() return end
    C.paint(ui,g.mob or "Enemy",not settings.noIds and g.slot,
        g.selected and not settings.noTarget,g.over and not settings.noHover,
        g.focused and not settings.noFocus)
    if not ui.visible then ui.clip:Show() end
end
local function display(g,show)
    if g.show~=show then g.frame:SetShown(show) g.show=show end
    if g.ui and (show or g.ui.visible) then
        local ok,why=pcall(paint,g,show)
        if ok then g.ui.visible=show
        else
            g.ui.clip:Hide() g.ui=nil
            M.markerError=tostring(readable(why) or "restricted")
        end
    end
end
-- One native aura group per section, using the same setup as 1.7.
-- The heading is drawn within the first row's reserved area. It never
-- runs a separate aura query or consumes another aura result.
local function makeGroup(group,parent,d)
    local f=CreateFrame("AuraContainer",nil,parent,"CustomAuraContainerTemplate,DisableUntrustedLayoutScriptsTemplate")
    group.frame=f group.initialized=0
    f:SetSize(1,1) f:SetPoint("TOPLEFT",parent,"TOPLEFT",0,0)
    if f.SetEditModePreviewEnabled then f:SetEditModePreviewEnabled(false) end
    local wrap=f.SetFlowLayoutMaximumLineSize or f.SetAuraLayoutRowWidth
    assert(wrap,"Layout unavailable")
    wrap(f,C.line(size))
    f:AddAuraGroup("personal","HARMFUL|PLAYER",{
        maxFrameCount=d.rows or 14, candidateFilters=filter[group.key],
        layout={elementWidth=size,elementHeight=C.cell(size),elementSpacing=C.spacing,lineSpacing=0},
        initializeFrame=function(button)
            local ok,err=pcall(decorate,button,group)
            if not ok then group.error=err end
        end
    })
    assert(group.initialized>0,group.error or "No timer widgets created")
    local ok,result=pcall(decoration,group,parent)
    if ok then group.ui=result else M.markerError=tostring(readable(result) or "restricted") end
end

-- Build bounded, reusable secondary displays before combat. Each uses
-- the exact same personal filters and engine-owned timers as the target.
local function pool()
    otherRoot=CreateFrame("Frame",nil,root)
    otherRoot:SetSize(1,1) otherRoot:SetPoint("CENTER",root,"CENTER")
    for n=1,limit do
        local slot={number=n}
        slots[n]=slot
        for _,base in ipairs(groups) do
            local g={key=base.key,color=base.color,label=base.label,slot=n}
            makeGroup(g,otherRoot,settings)
            display(g,false)
            slot[base.key]=g
        end
    end
end
local function disableOther(why)
    otherError=tostring(readable(why) or "restricted")
    if otherRoot then otherRoot:Hide() end
    ordered={} assigned={} plateTarget=nil
end
local function release(s)
    if s.unit then assigned[s.unit]=nil end
    s.unit=nil s.binding=nil
    for _,base in ipairs(groups) do
        local g=s[base.key]
        display(g,false)
    end
end
function M.dropPlate(u)
    if otherError then return end
    if u then
        if assigned[u] then release(assigned[u]) end
    else
        for _,s in ipairs(slots) do if s.unit then release(s) end end
        ordered={} plateTarget=nil
    end
end
local function matches(a,b)
    if not a or not readable(UnitExists(b)) then return false end
    if UnitIsUnit then
        local ok,same=pcall(UnitIsUnit,a,b)
        if ok and readable(same)~=nil then return same end
    end
    local ga,gb=readable(UnitGUID(a)),readable(UnitGUID(b))
    if ga and gb then return ga==gb end
    if C_NamePlate and C_NamePlate.GetNamePlateForUnit then
        local ok,x=pcall(C_NamePlate.GetNamePlateForUnit,a)
        local ok2,y=pcall(C_NamePlate.GetNamePlateForUnit,b)
        if ok and ok2 and readable(x) and readable(y) then return x==y end
    end
    return nil
end
local function bind(s,unit,force)
    if not force and s.binding==unit then return end
    for _,base in ipairs(groups) do
        local g=s[base.key]
        g.frame:SetUnit(unit)
        g.frame:UpdateAllAuras()
    end
    s.binding=unit
end
local function attach(s,u)
    bind(s,u==plateTarget and "target" or u,true)
    s.unit=u
    assigned[u]=s
end
local function markUnit(groupsForUnit,u,selected)
    local ok,name=pcall(UnitName,u)
    local mob=ok and readable(name) or nil
    if not mob or mob=="" then mob=groupsForUnit and "Enemy" or "Target" end
    local hover=not settings.noHover and matches(u,"mouseover")==true
    local focused=not settings.noFocus and matches(u,"focus")==true
    for _,base in ipairs(groups) do
        local g=groupsForUnit and groupsForUnit[base.key] or base
        g.mob=mob
        g.selected=selected g.over=hover g.focused=focused
    end
end
local function sync(units,priority)
    local candidates,active={},{}
    plateTarget=nil
    for u in pairs(units) do
        if readable(UnitExists(u)) and readable(UnitCanAttack("player",u)) and
           not readable(UnitIsDeadOrGhost(u)) then
            local same=matches(u,"target")
            if same then
                priority[u]=priority.counter or 0
                plateTarget=u
            end
            if same~=nil then candidates[#candidates+1]=u end
        end
    end
    -- Rank for admission only. A target switch within the pool never
    -- rebinds a widget, changes an enemy's number or moves it to the top.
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
    local reserve=not plateTarget and readable(UnitExists("target")) and readable(UnitCanAttack("player","target"))
    local count=math.min(limit-(reserve and 1 or 0),#candidates)
    for i=1,count do active[candidates[i]]=true end
    for _,s in ipairs(slots) do if s.unit and not active[s.unit] then release(s) end end
    for i=1,count do
        local u=candidates[i]
        if not assigned[u] then
            for _,s in ipairs(slots) do if not s.unit then attach(s,u) break end end
        end
    end
    ordered={}
    for _,s in ipairs(slots) do
        if s.unit then
            ordered[#ordered+1]=s
            -- Bind the selected enemy to the proven target-token path.
            -- Rebinding leaves the existing numbered slot in place.
            bind(s,s.unit==plateTarget and "target" or s.unit)
            markUnit(s,s.unit,s.unit==plateTarget)
        end
    end
end
function M.syncPlates(units,priority)
    if not M.nativeActive() then return end
    markUnit(nil,"target",true)
    if otherError then return end
    local ok,why=pcall(sync,units,priority)
    if not ok then disableOther(why) end
end
function M.usesPlate(u)
    if not M.nativeActive() or otherError then return false end
    if assigned[u] then return true end
    if u=="mouseover" or u=="focus" then
        for _,s in ipairs(ordered) do if matches(s.unit,u) then return true end end
    end
    return false
end
local function stack(base,show,prior)
    for _,s in ipairs(ordered) do
        local g=s[base.key]
        local f=g.frame
        if show and g.prior~=prior then
            f:ClearAllPoints()
            f:SetPoint("TOPLEFT",prior,"BOTTOMLEFT",0,0)
            g.prior=prior
        end
        display(g,show)
        prior=g.frame
    end
    return prior
end
local function build(d)
    if C_AddOns and C_AddOns.LoadAddOn and C_AddOns.IsAddOnLoaded and not C_AddOns.IsAddOnLoaded("Blizzard_AuraContainer") then
        pcall(C_AddOns.LoadAddOn,"Blizzard_AuraContainer")
    end
    settings=d
    -- The game marks grouped AuraContainers with UntrustedLayoutScriptExecution.
    -- Every object we anchor to them must already carry that restriction.
    -- The template declares it before the native groups exist and propagates
    -- it to all display children. No OnSizeChanged hooks or private aura reads.
    root=CreateFrame("Frame",nil,UIParent,"DisableUntrustedLayoutScriptsTemplate")
    root:SetSize(1,1) root:SetPoint("CENTER",UIParent,"CENTER")
    root:SetFrameStrata("MEDIUM") root:Hide()
    size=d.iconSize or 22
    width=C.width(size)
    filter=filters(d)
    for _,group in ipairs(groups) do
        group.anchor=CreateFrame("Frame",nil,root,"DisableUntrustedLayoutScriptsTemplate")
        group.anchor:SetSize(1,1)
        group.selected=true
        makeGroup(group,root,d)
        group.frame:ClearAllPoints()
        group.frame:SetPoint("TOPLEFT",group.anchor,"BOTTOMLEFT",0,0)
        group.frame:SetUnit("target")
    end
    ready=true
    local ok,why=pcall(pool)
    if not ok then disableOther(why) end
end
function M.nativeInit(d)
    local ok,why=pcall(build,d)
    if not ok then fail(why) end
end
local function updateSlots(map)
    for _,s in ipairs(slots) do
        for _,base in ipairs(groups) do
            local f=s[base.key].frame
            f:SetAuraGroupCandidateFilters("personal",map[base.key])
            f:SetAuraGroupMaxFrameCount("personal",settings.rows or 14)
        end
    end
end
local function updateOptions()
    local map=filters(settings)
    filter=map
    if not otherError then
        local ok,why=pcall(updateSlots,map)
        if not ok then disableOther(why) end
    end
    for _,g in ipairs(groups) do
        g.frame:SetAuraGroupCandidateFilters("personal",map[g.key])
        g.frame:SetAuraGroupMaxFrameCount("personal",settings.rows or 14)
    end
end
function M.nativeOptions()
    if not ready then return end
    local ok,why=pcall(updateOptions)
    if not ok then fail(why) end
end
local function refresh()
    -- Hide the fallback immediately before the target token can expose
    -- a friendly aura. It is rebound by the next validated update.
    for _,g in ipairs(groups) do display(g,false) end
    -- After a target switch, hide any slot that was using "target" until
    -- synchronization has restored its nameplate binding.
    for _,slot in ipairs(slots) do
        if slot.binding=="target" then
            for _,base in ipairs(groups) do display(slot[base.key],false) end
        end
    end
end
function M.nativeRefresh()
    if not ready or not engineMode then return end
    local ok,why=pcall(refresh)
    if not ok then fail(why) end
end
function M.nativeSetMode(use) engineMode=use end
function M.nativeWidth() return width or C.width(size) end
function M.nativeActive()
    return ready and engineMode and not settings.off and not settings.move and not M.hudMode and not settings.nativeOff
end
-- Anchor one container below the next. The engine lays out active rows;
-- no addon needs to measure, read or inspect the protected child frames.
local function place(offsets,columns)
    if not M.nativeActive() then root:Hide() return end
    local d=settings
    local previous={}
    for _,g in ipairs(groups) do
        local show=not d.disabled[g.key] and (g.key=="damage" or not d.only)
        local f=g.anchor
        local col=columns[g.key]
        if show then
            local prior=previous[col.id]
            local x,y=col.x,col.y-(offsets[col.id] or 0)
            if g.x~=x or g.y~=y or g.prior~=prior then
                f:ClearAllPoints()
                if prior then f:SetPoint("TOPLEFT",prior,"BOTTOMLEFT",0,-8)
                else f:SetPoint("TOPLEFT",UIParent,"CENTER",x-width/2,y) end
                g.x=x g.y=y g.prior=prior
            end
        end
        -- The dedicated target container is a fallback for enemies
        -- without a visible plate. A hidden frame must not reserve height.
        local fallback=not plateTarget and readable(UnitExists("target"))==true and readable(UnitCanAttack("player","target"))==true and readable(UnitIsDeadOrGhost("target"))==false
        if show and fallback and not g.show then g.frame:UpdateAllAuras() end
        display(g,show and fallback)
        local tail=fallback and g.frame or f
        if not otherError then
            local ok,ret=pcall(stack,g,show,tail)
            if ok then tail=ret else disableOther(ret) display(g,show and fallback) tail=fallback and g.frame or f end
        end
        if show then previous[col.id]=tail end
    end
    if not root:IsShown() then
        root:Show()
        for _,g in ipairs(groups) do g.frame:UpdateAllAuras() end
        for _,slot in ipairs(ordered) do
            for _,base in ipairs(groups) do slot[base.key].frame:UpdateAllAuras() end
        end
    end
end
function M.nativePlace(offsets,columns)
    if not ready then return end
    local ok,why=pcall(place,offsets,columns)
    if not ok then fail(why) end
end
function M.nativeStatus()
    if not ready then return "unavailable: "..(M.nativeError or "not loaded") end
    if not engineMode then return "source-checked readable mode" end
    if not M.nativeActive() then return "off or moving" end
    if otherError then return "target ready | nameplates unavailable: "..otherError end
    local status="ready | nameplates "..#ordered.."/"..limit
    if M.markerError then return status.." | highlight error "..M.markerError end
    return status.." | "..(plateTarget and assigned[plateTarget] and "target #"..assigned[plateTarget].number or "target fallback")
end
