local EnemyAuras=(DuoAuras and DuoAuras.enemy) or DuoDots
-- Duo HUD, for the English WoW Forever client. Only local, visual feedback.
local _, A = ...
local name, class = UnitClass("player")
A.class=class A.className=name or class
A.druid=class=="DRUID"
A.rogue=class=="ROGUE"
A.pointsClass=A.druid or A.rogue
A.active=true
-- Only one HUD should drive the UI. The upgrade helper has no UI.
if C_AddOns and C_AddOns.IsAddOnLoaded and C_AddOns.IsAddOnLoaded("DruidBuffCheck")
    and not DuoHUDImportSettings then
    A.active=false
    local notice=CreateFrame("Frame")
    notice:RegisterEvent("PLAYER_LOGIN")
    notice:SetScript("OnEvent",function()
        print("Duo HUD | The previous HUD is still running. Follow the included upgrade guide to replace it.")
    end)
end
if not A.active then return end
A.path="Interface\\AddOns\\DuoHUD\\"
A.defaults={
    mode="Auto", side="Right", shape="Claw", palette="Ember", gap=7, rise=0, size=22,
    buffSize=20, fade=95, warn=30, height=320, arcThickness=9, shieldHeight=320, factionCrest="Auto", bladeFontSize=14, segmentedBlades=true, reactiveHealth=50, reactiveResource=25, reactiveMana=30,reactiveCocoon=true, lowHealthGlow=true, xpMode="Base", low=3, dotSize=22, dotRows=8,ccSound=false,partyBuffKey="auto",quickCast=false, cdSize=24, talentMode="PvP", hiddenParty={}, hiddenCD={}, hiddenDots={},  casterMana=true, tankMode="Warnings", talentAuto=true, review=true, sound=false, onlyStock=true,
    pvpQuiet=false, castPvP=true, combatOnly=false, autoBuddy=true, autoMore=false, showRest=true,
    anchor={buff={108,-18},bars={-220,-48},shield={220,-48},tank={-220,158},party={-410,30},notice={0,118},
            xp={0,0},supply={108,105},cool={0,-136},dots={312,-12},reactive={-410,-156},reactiveCC={0,0},reactiveDock={-410,-200},combo={201,-65},cast={0,80}},
    off={}, elixirs={}, known={}
}
local function inherit(t,d)
    for k,v in pairs(d) do
        if type(v)=="table" then
            if type(t[k])~="table" then t[k]={} end
            inherit(t[k],v)
        elseif t[k]==nil then t[k]=v end
    end
end
function A.init(reset)
    local d=not reset and DuoHUDDB or nil
    if not reset and type(d)~="table" and type(DuoHUDImportSettings)=="function" then
        d=DuoHUDImportSettings()
        if type(d)=="table" then A.message("Imported your previous HUD settings for this character.") end
    end
    if type(d)~="table" then d={} end
    inherit(d,A.defaults)
    if (tonumber(d.revision) or 0)<2 then
        if d.x or d.y then d.anchor.buff={d.x or 0,d.y or -139} end
        if d.centre then d.side="Centre" end
        d.revision=2
    end
    if d.revision==2 then
        -- Leave positions that were dragged by the player intact.
        for k,y in pairs({bars=-66,buff=-139,combo=-65}) do
            local p=d.anchor[k]
            local v=A.defaults.anchor[k]
            if p[1]==(k=="combo" and 139 or 0) and p[2]==y then d.anchor[k]={v[1],v[2]} end
        end
        if d.buffSize>=24 then d.buffSize=math.max(16,math.ceil(d.buffSize/4)*2) end
        d.width=nil
        d.revision=3
    end
    if d.revision==3 then
        local x=d.anchor.xp
        d.xpTop=x[1]==0 and (x[2]==-218 or x[2]==0)
        d.bolts=nil
        d.revision=4
    end
    if d.revision==4 then
        for k,pos in pairs({party={-238,-79},supply={0,170},dots={-175,-136}}) do
            local a=d.anchor[k]
            if a[1]==pos[1] and a[2]==pos[2] then
                local v=A.defaults.anchor[k]
                d.anchor[k]={v[1],v[2]}
            end
        end
        d.bleedSide=nil d.dotGap=nil d.revision=5
    end
    if d.revision==5 then
        -- Preserve custom positions and explicitly chosen heights; upgrade old default.
        if d.height==96 then d.height=A.defaults.height end
        d.revision=6
    end
    if d.revision==6 then
        -- R15 doubles the previous stock display. Keep custom sizes and
        -- every anchor which differs from its R14 stock position.
        if d.height==140 then d.height=A.defaults.height end
        if d.shieldHeight==140 then d.shieldHeight=A.defaults.shieldHeight end
        if d.arcThickness==5 then d.arcThickness=A.defaults.arcThickness end
        for k,old in pairs({bars={-104,-18},shield={104,-18},party={-260,-79},tank={-166,80}}) do
            local pos=d.anchor[k]
            if pos[1]==old[1] and pos[2]==old[2] then
                local v=A.defaults.anchor[k]
                d.anchor[k]={v[1],v[2]}
            end
        end
        d.revision=7
    end
    if d.revision==7 then
        -- Only move / resize the previous stock values, not custom layouts.
        if d.height==280 then d.height=A.defaults.height end
        if d.shieldHeight==280 then d.shieldHeight=A.defaults.shieldHeight end
        if d.arcThickness==10 then d.arcThickness=A.defaults.arcThickness end
        for k,old in pairs({bars={-220,-18},shield={220,-18}}) do
            local pos=d.anchor[k]
            if pos[1]==old[1] and pos[2]==old[2] then
                local v=A.defaults.anchor[k]
                d.anchor[k]={v[1],v[2]}
            end
        end
        d.revision=8
    end
    if d.revision==8 then
        -- Move only the old stock reactive grid; preserve any deliberate drag.
        local pos=d.anchor.reactive
        if pos[1]==0 and pos[2]==-30 then
            local v=A.defaults.anchor.reactive d.anchor.reactive={v[1],v[2]}
        end
        d.revision=9
    end
    if d.revision==9 then
        -- R28's stock Hold mode produced misleading unclickable cues.
        -- Upgrade it to direct click, but preserve explicit Off/Always and
        -- deliberately dragged dock positions.
        if d.reactiveClicks=="Hold" then d.reactiveClicks="Direct" end
        local p=d.anchor.reactiveDock
        if p[1]==-410 and p[2]==-300 then
            local v=A.defaults.anchor.reactiveDock d.anchor.reactiveDock={v[1],v[2]}
        end
        d.revision=10
    end
    if not ({Auto=true,Horde=true,Alliance=true,None=true})[d.factionCrest] then d.factionCrest="Auto" end
    if d.revision==10 then
        if d.reactiveClicks=="Direct" then d.reactiveClicks="Hold" end
        d.revision=11
    end
    -- R33 removes the complete emergency dock, including old saved modes.
    if (tonumber(d.revision) or 0)<13 and d.reactiveResource~=25 then d.reactiveMana=d.reactiveResource end
    d.revision=13 d.reactiveClicks=nil
    d.reactiveResource=math.floor(math.max(5,math.min(70,tonumber(d.reactiveResource) or 25)))
    d.reactiveMana=math.floor(math.max(5,math.min(70,tonumber(d.reactiveMana) or 30)))
    d.reactiveHealth=math.floor(math.max(15,math.min(90,tonumber(d.reactiveHealth) or 50)))
    d.bladeFontSize=math.floor(math.max(11,math.min(22,tonumber(d.bladeFontSize) or 14)))
    if not d.confirmedDefault then d.off.estimate=true d.confirmedDefault=true end
    A.db=d
    DuoHUDDB=d
end
function A.resetBladeLayout()
    for _,k in ipairs({"bars","shield","party","tank"}) do
        local v=A.defaults.anchor[k]
        A.db.anchor[k]={v[1],v[2]}
    end
    for _,k in ipairs({"height","shieldHeight","arcThickness","bladeFontSize"}) do A.db[k]=A.defaults[k] end
end
function A.safe(x) return not (issecretvalue and issecretvalue(x)) end
function A.good(x) return A.safe(x) and x end
function A.message(s) print("|cffffb967Duo HUD|r  "..s) end
function A.call(label,f,...)
    local ok,why=pcall(f,...)
    if not ok then
        A.errors=A.errors or {}
        if A.safe(why) then A.errors[label]=tostring(why) else A.errors[label]="Restricted" end
    end
    return ok
end
function A.enabled(k) return not A.db.off[k] end
function A.box(parent,kind,w,h)
    local f=CreateFrame(kind or "Frame",nil,parent)
    f:SetSize(w,h)
    return f
end
function A.paint(f,layer,r,g,b,a)
    local t=f:CreateTexture(nil,layer)
    t:SetAllPoints(f)
    t:SetColorTexture(r,g,b,a or 1)
    return t
end
function A.label(f,sz,anchor,x,y,align)
    local l=f:CreateFontString(nil,"OVERLAY","GameFontHighlight")
    l:SetFont(STANDARD_TEXT_FONT,sz,"OUTLINE")
    l:SetPoint(anchor,f,anchor,x,y)
    l:SetJustifyH(align or "CENTER")
    return l
end
function A.bar(f,w,h,r,g,b)
    local s=A.box(f,"StatusBar",w,h)
    s:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
    s:SetStatusBarColor(r,g,b)

    s:SetMinMaxValues(0,1)
    return s
end
A.frames={}
function A.module(k,w,h,title,handleOnly)
    local f=A.box(UIParent,nil,w,h)
    f:SetFrameStrata("MEDIUM")
    f:SetMovable(true)
    f:SetClampedToScreen(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",function(self)
        if A.edit then self:StartMoving() A.drag=self end
    end)
    f:SetScript("OnDragStop",function(self)
        if A.drag~=self then return end
        self:StopMovingOrSizing()
        A.drag=nil
        local x,y=self:GetCenter()
        local cx,cy=UIParent:GetCenter()
        if x and y and k=="xp" then A.db.xpTop=false end
        if x and y then A.db.anchor[k]={math.floor(x-cx+.5),math.floor(y-cy+.5)} end
        A.place()
    end)
    f:EnableMouse(false)
    f.tip=A.label(f,11,"TOP",0,16)
    f.tip:SetText(title)
    f.tip:SetTextColor(.48,1,.8)
    f.tip:Hide()
    if handleOnly then
        -- The tall transparent resource frames must never intercept drags
        -- intended for another display. Only a small, visible tab moves them.
        local grip=A.box(f,"Frame",114,22)
        grip:SetPoint("BOTTOM",f,"TOP",0,7)
        grip:SetFrameStrata("HIGH")
        A.paint(grip,"BACKGROUND",.035,.065,.08,.95)
        local label=A.label(grip,11,"CENTER",0,0)
        label:SetText("Move "..title) label:SetTextColor(.48,1,.8)
        grip:RegisterForDrag("LeftButton")
        grip:SetScript("OnDragStart",function() f:GetScript("OnDragStart")(f) end)
        grip:SetScript("OnDragStop",function() f:GetScript("OnDragStop")(f) end)
        grip:EnableMouse(false) grip:Hide()
        f.grip=grip
    end
    A.frames[k]=f
    f:Hide()
    return f
end
function A.place()
    for k,f in pairs(A.frames) do
        if f~=A.drag then
            f:ClearAllPoints()
            local pos=A.db.anchor[k]
            if k=="xp" and A.db.xpTop then f:SetPoint("TOP",UIParent,"TOP",0,-24)
            else f:SetPoint("CENTER",UIParent,"CENTER",pos[1],pos[2]) end
        end
        if f.grip then
            f:EnableMouse(false)
            if f.SetMouseClickEnabled then f:SetMouseClickEnabled(false) end
            if f.SetMouseMotionEnabled then f:SetMouseMotionEnabled(false) end
            f.grip:EnableMouse(A.edit or false)
            f.grip:SetShown(A.edit or false)
            f.tip:Hide()
        else
            f:EnableMouse(A.edit or false)
            f.tip:SetShown(A.edit or false)
        end
        f:SetAlpha(A.db.fade/100)
    end
    A.attach=nil
    if A.reactive then A.reactive.dirty=true end
end
function A.editMode(mode)
    if A.drag then A.drag:GetScript("OnDragStop")(A.drag) end
    A.edit=mode=="move"
    A.demo=A.edit or mode=="test"
    if A.moveButton then A.moveButton:SetShown(A.edit) end
    if A.panel then A.panel:Hide() end
    A.place()
    if EnemyAuras and EnemyAuras.setHudMode then
        A.call("Enemy tracker layout",EnemyAuras.setHudMode,A.edit and "move" or A.demo and "test" or nil)
    end
    A.update()
end
function A.resetShieldPosition()
    local p=A.defaults.anchor.shield
    A.db.anchor.shield={p[1],p[2]}
end
function A.form()
    local f=GetShapeshiftFormID and GetShapeshiftFormID()
    if A.safe(f) and f and f~=0 then return f end
    local p=UnitPowerType("player")
    if A.safe(p) then return p==3 and 1 or p==1 and 5 or 0 end
    return 0
end
function A.alive(u)
    if not A.good(UnitExists(u)) then return false end
    local dead=UnitIsDeadOrGhost(u)
    return A.safe(dead) and not dead
end
function A.enemy(u) return A.alive(u) and A.good(UnitCanAttack("player",u)) end
function A.foe(u) return A.good(UnitIsPlayer(u)) and A.enemy(u) end
function A.busy()
    if A.combatEvent then return true end
    local ok,v=pcall(InCombatLockdown)
    if ok and A.safe(v) and v==true then return true end
    ok,v=pcall(UnitAffectingCombat,"player")
    return ok and A.safe(v) and v==true
end
function A.quiet()
    return UnitIsDeadOrGhost("player") or UnitOnTaxi("player") or IsMounted()
end

function A.skin(bar,file)
    local back=bar:CreateTexture(nil,"BORDER")
    back:SetAllPoints(bar) back:SetTexture(A.path..file..".tga")
    back:SetVertexColor(.025,.045,.065,.95)
    local fill=bar.GetStatusBarTexture and bar:GetStatusBarTexture()
    if fill and bar.CreateMaskTexture then
        pcall(function()
        local mask=bar:CreateMaskTexture()
        mask:SetTexture(A.path..file..".tga","CLAMPTOBLACKADDITIVE","CLAMPTOBLACKADDITIVE")
        mask:SetAllPoints(bar)
        fill:AddMaskTexture(mask)
        bar.roundMask=mask
        end)
    end
end
