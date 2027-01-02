-- Shared header and cell dimensions for readable and native aura displays.
local _,B=...
local M=B
if B.isAuraBundle then M=B.enemy if not M then return end end
local C={heading=17,gap=5,columns=6,spacing=4,footer=16}
M.compactLayout=C
function C.width(size)
    return math.max(136,C.columns*(size+C.spacing)-C.spacing)
end
function C.line(size)
    return C.columns*(size+C.spacing)-C.spacing
end
function C.cell(size)
    return C.heading+size+C.footer+C.gap
end
local function outlined(f,size)
    if f.SetFont and STANDARD_TEXT_FONT then f:SetFont(STANDARD_TEXT_FONT,size,"OUTLINE") end
end
local function marker(parent,file,n,r,g,b)
    local t=parent:CreateTexture(nil,"OVERLAY")
    t:SetTexture("Interface\\AddOns\\DuoAuras\\Enemy\\"..file..".tga")
    t:SetSize(n,n) t:SetVertexColor(r,g,b)
    return t
end
function C.header(parent,width)
    local ui={parent=parent,width=width}
    ui.rail=parent:CreateTexture(nil,"ARTWORK")
    ui.rail:SetPoint("TOPLEFT",parent,"TOPLEFT",0,-2)
    ui.rail:SetSize(2,10)
    ui.target=marker(parent,"Target",12,.25,1,.9)
    ui.hover=marker(parent,"Pointer",11,1,.78,.31)
    ui.focus=marker(parent,"Focus",9,.81,.66,1)
    ui.id=parent:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    ui.id:SetTextColor(.97,.82,.47) ui.id:SetJustifyH("LEFT")
    ui.id:SetWordWrap(false) outlined(ui.id,10)
    ui.name=parent:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    ui.name:SetJustifyH("LEFT") ui.name:SetWordWrap(false)
    ui.name:SetTextColor(1,1,1) outlined(ui.name,12)
    ui.estimate=parent:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    ui.estimate:SetPoint("TOPRIGHT",parent,"TOPRIGHT",-1,0) ui.estimate:SetTextColor(.62,1,.73) ui.estimate:SetJustifyH("RIGHT") outlined(ui.estimate,10) ui.estimate:Hide()
    return ui
end
-- Attach only to the restricted container, never inspect its protected children.
-- Its height collapses with the last aura. Clip all decoration with it.
function C.nativeHeader(frame,root,width)
    local clip=CreateFrame("Frame",nil,root,"DisableUntrustedLayoutScriptsTemplate")
    clip:Hide() clip:EnableMouse(false)
    clip:SetPoint("TOPLEFT",frame,"TOPLEFT",0,0)
    clip:SetPoint("BOTTOMRIGHT",frame,"BOTTOMLEFT",width,0)
    clip:SetClipsChildren(true)
    local layer=CreateFrame("Frame",nil,clip)
    layer:EnableMouse(false) layer:SetAllPoints(clip)
    local ui=C.header(layer,width)
    ui.clip=clip
    return ui
end
local function placeMark(t,parent,x,on,n)
    t:SetShown(not not on)
    if not on then return x end
    t:ClearAllPoints()
    t:SetPoint("TOPLEFT",parent,"TOPLEFT",x,-math.floor((14-n)/2))
    return x+n+2
end
function C.paint(ui,name,id,t,h,f,estimate)
    local state=(t and 1 or 0)+(h and 2 or 0)+(f and 4 or 0)+(id and 8 or 0)
    if ui.state~=state or ui.lastID~=id or ui.lastEstimate~=estimate then
        local x=placeMark(ui.target,ui.parent,5,t,12)
        x=placeMark(ui.hover,ui.parent,x,h,11)
        x=placeMark(ui.focus,ui.parent,x,f,9)
        ui.id:SetShown(not not id)
        if id then
            local w=id>=10 and 23 or 17
            ui.id:ClearAllPoints() ui.id:SetPoint("TOPLEFT",ui.parent,"TOPLEFT",x,0)
            ui.id:SetSize(w,14) ui.id:SetText("#"..id)
            x=x+w
        end
        ui.name:ClearAllPoints() ui.name:SetPoint("TOPLEFT",ui.parent,"TOPLEFT",x,0)
        ui.name:SetSize(math.max(32,ui.width-x-(estimate and 69 or 0)),16)
        ui.estimate:SetShown(not not estimate)
        if estimate then ui.estimate:SetText(estimate) end
        ui.lastEstimate=estimate
        if t then ui.rail:SetColorTexture(.18,.94,.86,1)
        elseif h then ui.rail:SetColorTexture(1,.72,.31,1)
        elseif f then ui.rail:SetColorTexture(.72,.50,1,1)
        else ui.rail:SetColorTexture(.5,.58,.64,.60) end
        ui.state=state ui.lastID=id
    end
    if ui.lastName~=name then ui.name:SetText(name or "Enemy") ui.lastName=name end
end
-- Bind all time visuals directly to Blizzard's aura clock. No secret values
-- are read, compared or taken out of a restricted widget.
function C.button(b,c,size)
    b:SetSize(size,C.cell(size))
    if b.SetMouseClickEnabled then pcall(b.SetMouseClickEnabled,b,false) end
    if b.SetMouseMotionEnabled then pcall(b.SetMouseMotionEnabled,b,true) end
    local border=b:CreateTexture(nil,"BACKGROUND")
    border:SetPoint("TOPLEFT",b,"TOPLEFT",0,-C.heading)
    border:SetSize(size,size) border:SetColorTexture(c[1],c[2],c[3],1)
    local icon=b:CreateTexture(nil,"ARTWORK")
    icon:SetPoint("TOPLEFT",b,"TOPLEFT",1,-C.heading-1)
    icon:SetSize(size-2,size-2)
    icon:SetTexCoord(.035,.965,.035,.965) b:SetIcon(icon)
    local time=b:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    time:SetPoint("TOP",b,"TOP",0,-C.heading-size-4)
    outlined(time,math.max(10,math.min(14,math.floor(size*.58))))
    time:SetTextColor(1,1,1)
    local options={}
    if C.flash and C.flash>0 and C_CurveUtil and C_CurveUtil.CreateColorCurve and CreateColor then
        pcall(function()
            local curve=C_CurveUtil.CreateColorCurve()
            if Enum and Enum.LuaCurveType then curve:SetType(Enum.LuaCurveType.Step) end
            curve:AddPoint(0,CreateColor(1,.47,.25,1))
            curve:AddPoint(C.flash,CreateColor(1,1,1,1))
            options.textColor={curve=curve,property=0}
        end)
    end
    local ok,result=pcall(b.SetDurationText,b,time,options)
    if not ok or result==false then b:SetDurationText(time,{}) end
    if b.SetDurationBar then
        local bar
        local got,result=pcall(function()
            bar=CreateFrame("StatusBar",nil,b)
            bar:SetPoint("TOPLEFT",b,"TOPLEFT",0,-C.heading-size-1)
            bar:SetSize(size,3)
            bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
            bar:SetStatusBarColor(c[1],c[2],c[3],1)
            local base=bar:CreateTexture(nil,"BACKGROUND")
            base:SetAllPoints(bar) base:SetColorTexture(.16,.20,.24,.95)
            return b:SetDurationBar(bar,{direction=(Enum and Enum.StatusBarTimerDirection and Enum.StatusBarTimerDirection.RemainingTime) or 1})
        end)
        if not got or result==false then if bar then bar:Hide() end M.durationBarUnsupported=true
        else M.durationBarBound=true end
    else M.durationBarUnsupported=true end
end
