-- Native, privacy-preserving combat cue icons. Never read aura counts,
-- spell IDs, region sizes or names from the managed aura containers.
local _,A=...
if not A.active then return end
local root,slots,unavailable,lastVisible=nil,{},nil,false
local playerGroups={}
local function icon(b,color,pulse,kind,unit)
    b:SetSize(22,22)
    if b.SetMouseClickEnabled then pcall(b.SetMouseClickEnabled,b,false) end
    if b.SetMouseMotionEnabled then pcall(b.SetMouseMotionEnabled,b,true) end
    local bg=b:CreateTexture(nil,"BACKGROUND")
    bg:SetAllPoints(b) bg:SetColorTexture(.055,.074,.09,1)
    local t=b:CreateTexture(nil,"ARTWORK")
    t:SetPoint("TOPLEFT",b,"TOPLEFT",2,-2)
    t:SetSize(18,18) t:SetTexCoord(.07,.93,.07,.93) b:SetIcon(t)
    local edge=b:CreateTexture(nil,"OVERLAY")
    edge:SetAllPoints(b) edge:SetTexture(A.path.."PartyCueBorder.tga")
    edge:SetVertexColor(color[1],color[2],color[3],1)
    local time=b:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    time:SetPoint("BOTTOMRIGHT",b,"BOTTOMRIGHT",-1,1)
    time:SetFont(STANDARD_TEXT_FONT,10,"OUTLINE") b:SetDurationText(time,{})
    if kind and unit=="player" then
        local label=b:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
        label:SetPoint("RIGHT",b,"LEFT",-4,0)
        label:SetTextColor(color[1],color[2],color[3])
        label:SetText(({Poison="DEPOISON",Disease="CURE DISEASE",Curse="DECURSE",Magic="DISPEL"})[kind])
    end
    -- Animation is installed once on the border, not an aura-derived
    -- data read or a protected Show/Hide hook.
    if pulse then pcall(function()
        local ag=edge:CreateAnimationGroup()
        ag:SetLooping("BOUNCE")
        local a=ag:CreateAnimation("Alpha")
        a:SetFromAlpha(pulse and .26 or .55) a:SetToAlpha(1)
        a:SetDuration(pulse and .38 or .65)
        ag:Play()
    end) end
end
local dispelGroups={
    {kind="Magic",color={.40,.83,1}},
    {kind="Curse",color={.80,.55,1}},
    {kind="Poison",color={.48,.92,.54}},
    {kind="Disease",color={1,.76,.36}},
}
-- Each native group gets a separate visibility-only wrapper. A covered
-- Poison/Disease group can be hidden without changing a native aura group,
-- candidate filter, unit, or layout in combat, and without hiding CC.
local function createGroup(unit,key,filter,color,pulse,kind)
    local wrap=CreateFrame("Frame",nil,root,"DisableUntrustedLayoutScriptsTemplate")
    wrap:SetPoint("CENTER",UIParent,"CENTER") wrap:SetSize(22,22) wrap:Hide()
    if wrap.EnableMouse then wrap:EnableMouse(false) end
    local f=CreateFrame("AuraContainer",nil,wrap,"CustomAuraContainerTemplate,DisableUntrustedLayoutScriptsTemplate")
    f:SetPoint("TOPLEFT",wrap,"TOPLEFT",0,0) f:SetSize(1,1)
    if f.SetEditModePreviewEnabled then f:SetEditModePreviewEnabled(false) end
    local width=f.SetFlowLayoutMaximumLineSize or f.SetAuraLayoutRowWidth
    assert(width and f.SetAuraGroupEnabled,"native party layout unavailable")
    width(f,22)
    local point=f.SetFlowLayoutAnchorPoint or f.SetAuraLayoutAnchorPoint
    if point then point(f,"TOPLEFT") end
    local growth=f.SetFlowLayoutGrowthDirection or f.SetAuraLayoutGrowthDirection
    if growth then growth(f,1,-1) end
    local candidates=kind and {includeDispelTypes={[kind]=true}} or nil
    f:AddAuraGroup(key,filter,{
        maxFrameCount=1,candidateFilters=candidates,
        layout={elementWidth=22,elementHeight=22,elementSpacing=2,lineSpacing=2,layoutIndex=1},
        initializeFrame=function(b) icon(b,color,pulse,kind,unit) end})
    if candidates then f:SetAuraGroupCandidateFilters(key,candidates) end
    f:SetAuraGroupEnabled(key,true)
    f:SetUnit(unit) f:UpdateAllAuras() f:Show()
    return {wrap=wrap,frame=f,key=key,visible=false}
end
local function build(members)
    if C_AddOns and C_AddOns.LoadAddOn and C_AddOns.IsAddOnLoaded and not C_AddOns.IsAddOnLoaded("Blizzard_AuraContainer") then
        pcall(C_AddOns.LoadAddOn,"Blizzard_AuraContainer")
    end
    root=CreateFrame("Frame",nil,UIParent,"DisableUntrustedLayoutScriptsTemplate")
    root:SetPoint("CENTER",UIParent,"CENTER") root:SetSize(1,1)
    root:SetFrameStrata("MEDIUM") root:Hide()
    for i,a in ipairs(members) do
        slots[i]={unit=a.unit,groups={},cc=createGroup(a.unit,"cc","HARMFUL|CROWD_CONTROL",{1,.20,.26},true,nil)}
    end
end
local function place(g,x,y,index)
    local px=x+((index-1)%2)*24
    local py=y-math.floor((index-1)/2)*24
    if g.x~=px or g.y~=py then
        g.wrap:ClearAllPoints() g.wrap:SetPoint("TOPLEFT",UIParent,"CENTER",px,py)
        g.x,g.y=px,py
    end
end
local function visible(g,on)
    if g.visible~=on then
        g.wrap:SetShown(on) g.visible=on
        if on then pcall(g.frame.UpdateAllAuras,g.frame) end
    end
end
local function refresh(members,w,h,gap)
    if not root then build(members) end
    local restricted=InCombatLockdown()
    local kinds=A.dispelKinds()
    local cc=A.enabled("cc")
    local dispel=A.enabled("dispel") and next(kinds)~=nil
    if not restricted and not A.demo then
        local count=0
        for _,a in ipairs(members) do if a.slot and a.slot>0 then count=count+1 end end
        local x,y=A.db.anchor.party[1],A.db.anchor.party[2]
        local edgeX,edgeY=(UIParent:GetWidth()-w)/2,(UIParent:GetHeight()-count*gap)/2
        x=math.max(-edgeX,math.min(edgeX-((A.enabled("checkBuff") or cc or dispel) and 61 or 0),x))
        y=math.max(-edgeY,math.min(edgeY,y))
        for i,a in ipairs(members) do
            local q=slots[i]
            q.on=a.slot and a.slot>0
            if q.on then
                local px,py=math.max(-UIParent:GetWidth()/2+1,x-w/2-50),y+((count+1)/2-a.slot)*gap+h/2-2
                local index=1
                if cc then place(q.cc,px,py,index) index=index+1 end
                for _,g in ipairs(dispelGroups) do
                    if dispel and kinds[g.kind] then
                        local entry=q.groups[g.kind]
                        if not entry then
                            entry=createGroup(a.unit,"dispel"..g.kind,"HARMFUL|RAID",g.color,false,g.kind)
                            q.groups[g.kind]=entry
                        end
                        place(entry,px,py,index) index=index+1
                    end
                end
            end
        end
    end
    -- For restricted player debuffs the engine can render its own
    -- type-specific warning even when Lua cannot identify an action.
    local solo=not A.demo and dispel and A.enabled("reactive") and not A.quiet()
    local readable=solo and A.reactive and A.reactive.readableDispels or {}
    local own=solo and A.dispelCoverage("player") or {}
    local pos=A.db.anchor.reactive
    for idx,spec in ipairs(dispelGroups) do
        local k=spec.kind
        if not restricted and solo and kinds[k] then
            if not playerGroups[k] then
                playerGroups[k]=createGroup("player","personal"..k,"HARMFUL|RAID",spec.color,false,k)
            end
            place(playerGroups[k],pos[1]-146,pos[2]+76-(idx-1)*25,1)
        end
        local g=playerGroups[k]
        if g then visible(g,not not (solo and kinds[k] and not own[k] and not readable[k])) end
    end
    local partyOn=not A.demo and A.enabled("partner") and not IsInRaid() and (cc or dispel)
    local on=partyOn or solo
    for _,q in ipairs(slots) do
        local enabled=partyOn and q.on
        local covered=enabled and dispel and A.dispelCoverage and A.dispelCoverage(q.unit) or {}
        visible(q.cc,not not (enabled and cc and A.busy()))
        for kind,g in pairs(q.groups) do
            -- Only hide the covered type; CC and other learned dispels stay.
            visible(g,not not (enabled and dispel and kinds[kind] and not covered[kind]))
        end
    end
    if lastVisible~=on then root:SetShown(on) lastVisible=on end
end
function A.partyNative(members,w,h,gap)
    if unavailable then return end
    if not AuraUtil or not AuraUtil.AuraFilters or not AuraUtil.AuraFilters.CrowdControl then return end
    if not root and (InCombatLockdown() or A.demo) then return end
    local ok,err=pcall(refresh,members,w,h,gap)
    if not ok then
        unavailable=A.good(err) or "restricted"
        if root then pcall(root.Hide,root) end
    end
end
function A.partyNativeStatus()
    return unavailable and "fallback: "..tostring(unavailable) or root and "native CC/dispel icons ready" or "readable scan only"
end
