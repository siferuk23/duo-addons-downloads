local _,A=...
if not A.active then return end
local c=A.module("combo",34,70,"Combo")
local marks={}
for i=1,5 do
    local p=A.box(c,"StatusBar",22,11)
    p:SetMinMaxValues(i-1,i)
    for _,k in ipairs({"edge","dark"}) do
        local t=p:CreateTexture(nil,k=="edge" and "BACKGROUND" or "BORDER")
        t:SetAllPoints(p)
        p[k]=t
    end
    p.edge:SetVertexColor(.015,.01,.02,1)
    p.dark:SetVertexColor(.32,.34,.39,1)
    marks[i]=p
end
local palettes={Ember={{1,.56,.08},{.15,1,.57}},Frost={{.19,.82,1},{1,1,1}},
    Blood={{1,.22,.27},{1,.84,.15}},Wild={{.49,1,.23},{.96,.48,1}}}
function A.style()
    local d=A.db
    local w=d.size
    local h=math.floor(w*.5)
    local texture=A.path..d.shape
    c:SetSize(w+4,5*(h+1))
    for i,p in ipairs(marks) do
        p:SetSize(w,h)
        p:ClearAllPoints()
        p:SetPoint("CENTER",c,"CENTER",0,(i-3)*(h+1))
        p.edge:SetTexture(texture.."Edge.tga")
        p.dark:SetTexture(texture..".tga")
        p:SetStatusBarTexture(texture..".tga")
        local col=palettes[d.palette][i==5 and 2 or 1]
        p:SetStatusBarColor(col[1],col[2],col[3])
    end
    A.place()
end
local function anchor()
    local d=A.db
    local plate
    if not A.edit and d.side~="Centre" and C_NamePlate and C_NamePlate.GetNamePlateForUnit then
        plate=C_NamePlate.GetNamePlateForUnit("target")
        if plate and ((plate.IsForbidden and plate:IsForbidden()) or not plate:IsVisible()) then plate=nil end
    end
    if A.attach==plate and c:GetNumPoints()>0 then return end
    c:ClearAllPoints()
    if plate then
        local left=d.side=="Left"
        c:SetPoint(left and "RIGHT" or "LEFT",plate,left and "LEFT" or "RIGHT",left and -d.gap or d.gap,d.rise)
        c:SetClampedToScreen(false)
    else
        c:SetClampedToScreen(true)
        local pos=d.anchor.combo
        c:SetPoint("CENTER",UIParent,"CENTER",pos[1],pos[2])
    end
    A.attach=plate
end
local function combo()
    if not A.pointsClass or not A.enabled("points") or not (A.demo or ((A.rogue or A.form()==1) and A.enemy("target") and not UnitIsDeadOrGhost("player"))) then
        c:Hide() return
    end
    local n
    if A.demo then n=5 else n=GetComboPoints("player","target") end
    if A.safe(n) and type(n)~="number" then c:Hide() return end
    if not A.drag and not pcall(anchor) then
        c:ClearAllPoints()
        c:SetPoint("CENTER",UIParent,"CENTER",A.db.anchor.combo[1],A.db.anchor.combo[2])
        A.attach=nil
    end
    for i=1,5 do marks[i]:SetValue(n) end
    c:Show()
end
function A.combo()
    if not A.call("Points",combo) then c:Hide() end
end
-- Matched, tapered blades use stationary, high-resolution alpha masks. The actual game
-- StatusBar owns the fill (including secret player resource values).
-- Each number is on a separate line, never inside or above the arc.
local BLADE_WIDTH=64
local r=A.module("bars",192,320,"resources",true)
local sh=A.module("shield",208,320,"shield",true)
local function bladeHeight(v)
    return math.max(56,math.min(400,tonumber(v) or 320))
end
local function bladeThickness(v)
    return math.floor(math.max(3,math.min(14,tonumber(v) or 9)))
end
local function smooth(t)
    -- These setters are optional on older clients. Disable texel snapping
    -- if supported to avoid fractional UI scale shifting one blade.
    if t.SetSnapToPixelGrid then pcall(t.SetSnapToPixelGrid,t,false) end
    if t.SetTexelSnappingBias then pcall(t.SetTexelSnappingBias,t,0) end
end
local COLORS={
    hp={.29,.91,.32}, [0]={.24,.65,1}, [1]={.97,.22,.25},
    [2]={1,.48,.20}, [3]={1,.78,.19}, [6]={.35,.85,1},
    shield={.63,.88,1},
}
local function arc(parent,side)
    local bar=A.bar(parent,BLADE_WIDTH,320,1,1,1)
    bar:SetOrientation("VERTICAL")
    bar:SetStatusBarTexture(A.path.."ArcFill.tga")
    bar.track=bar:CreateTexture(nil,"BACKGROUND")
    bar.track:SetAllPoints(bar)
    bar.track:SetVertexColor(.038,.080,.135,.96)
    smooth(bar.track)
    local fill=bar.GetStatusBarTexture and bar:GetStatusBarTexture()
    -- If the client does not expose masks, use a clean narrow straight bar
    -- (never the full blade bounding box in place of the curved fill).
    if fill then smooth(fill) bar.bladeFill=fill end
    if fill and bar.CreateMaskTexture then
        local ok,mask=pcall(function()
            local m=bar:CreateMaskTexture()
            m:SetAllPoints(bar)
            m:SetTexture(A.path.."Arc"..side.."10.tga","CLAMPTOBLACKADDITIVE","CLAMPTOBLACKADDITIVE")
            smooth(m)
            fill:AddMaskTexture(m)
            return m
        end)
        if ok then bar.mask=mask end
    end
    if bar.mask then
        bar.bevel=bar:CreateTexture(nil,"OVERLAY")
        bar.bevel:SetAllPoints(bar)
        smooth(bar.bevel)
        -- Native status bars crop their own textures at the actual value.
        -- This overlay takes secret resource numbers directly, never compares them
        -- in addon Lua. Both layers share exactly the same stationary curve.
        local g=A.bar(bar,BLADE_WIDTH,320,1,1,1)
        g:SetAllPoints(bar)
        g:SetOrientation("VERTICAL")
        g:EnableMouse(false)
        g:SetStatusBarTexture(A.path.."GlowHorde9.tga")
        local gf=g:GetStatusBarTexture()
        smooth(gf)
        bar.runeGlow=g
        g:Hide()
    end
    bar.side=side
    bar.num=A.label(parent,14,"CENTER",0,0,"CENTER")
    bar.num:SetWidth(60)
    return bar
end
local power,mana,health=arc(r,"Left"),arc(r,"Left"),arc(r,"Left")
-- Numeric labels are children of the parent, so explicitly hide them
-- with each meter, including form changes and toggled resources.
local shield=arc(sh,"Right")
-- Forever's own UnitFramePvPIndicatorStyle names these faction atlases.
-- Use atlas lookup, not the old Timer paths which can silently render blank.
local crestGlow=r:CreateTexture(nil,"BACKGROUND")
crestGlow:SetSize(64,64)
crestGlow:SetTexture(A.path.."CrestHalo.tga")
crestGlow:SetBlendMode("ADD")
smooth(crestGlow)
crestGlow:Hide()
local crest=r:CreateTexture(nil,"ARTWORK")
crest:SetSize(44,44)
crest:SetPoint("BOTTOM",health.num,"TOP",0,4)
smooth(crest)
crest:Hide()
crestGlow:SetPoint("CENTER",crest,"CENTER",0,0)
local crestLight=r:CreateTexture(nil,"OVERLAY")
crestLight:SetAllPoints(crest)
crestLight:SetBlendMode("ADD")
smooth(crestLight)
crestLight:Hide()
local crestLabel=A.label(r,29,"CENTER",0,0,"CENTER")
crestLabel:ClearAllPoints()
crestLabel:SetPoint("CENTER",crest,"CENTER",0,0)
crestLabel:Hide()
local swords=r:CreateTexture(nil,"OVERLAY",nil,2)
swords:SetSize(34,34)
-- Fine luminous steel over the emblem; most of the crest remains visible.
swords:SetPoint("CENTER",crest,"CENTER",0,0)
swords:SetTexture(A.path.."CombatSwords.tga")
smooth(swords)
swords:Hide()
r.crest,r.swords,r.crestGlow,r.crestLight,r.crestLabel=crest,swords,crestGlow,crestLight,crestLabel
local chosenFaction,crestAtlas,crestSource,crestLit
local function combatActive()
    if A.demo then return true end
    local ok,value=pcall(A.busy)
    return ok and A.safe(value) and value==true
end
local function useAtlas(texture,name)
    if type(texture.SetAtlas)~="function" then return false end
    -- C_Texture.GetAtlasInfo confirms that the requested art exists.
    local infoFn=C_Texture and C_Texture.GetAtlasInfo or GetAtlasInfo
    if type(infoFn)=="function" then
        local ok,info=pcall(infoFn,name)
        if not ok or not A.safe(info) or not info then return false end
    elseif type(texture.GetAtlas)~="function" then
        return false
    end
    local ok,result=pcall(texture.SetAtlas,texture,name,false)
    if not ok or not A.safe(result) or result==false then return false end
    if type(texture.GetAtlas)=="function" then
        local got,current=pcall(texture.GetAtlas,texture)
        if not got or not A.safe(current) or current~=name then return false end
    end
    return true
end
local function bladeTheme()
    local choice=A.db.factionCrest
    if choice=="Auto" or choice=="None" then
        local ok,group=pcall(UnitFactionGroup,"player")
        choice=ok and A.good(group) or nil
    end
    return choice=="Alliance" and "Alliance" or "Horde"
end
local function factionBadge(visible,active)
    local choice=A.db.factionCrest
    if choice=="Auto" then
        local ok,group=pcall(UnitFactionGroup,"player")
        choice=ok and A.good(group) or nil
        if not choice and A.demo then choice="Horde" end
    end
    if not visible or (choice~="Horde" and choice~="Alliance") then
        crest:Hide() crestLight:Hide() crestGlow:Hide() crestLabel:Hide() swords:Hide()
        return
    end
    if chosenFaction~=choice then
        crestAtlas=nil
        for _,name in ipairs({"UI-HUD-UnitFrame-SmallCircle-"..choice,
                                "UI-HUD-UnitFrame-Player-PVP-"..choice.."Icon"}) do
            if useAtlas(crest,name) then crestAtlas=name break end
        end
        crestLit=crestAtlas and useAtlas(crestLight,crestAtlas)
        crestSource=crestAtlas or "atlas unavailable; letter fallback"
        chosenFaction=choice
        crestLabel:SetText(choice=="Horde" and "H" or "A")
        -- SetAtlas(false) retains our dimensions, but reapply after changing art.
        crest:SetSize(44,44)
    end
    local red=choice=="Horde"
    local rr,gg,bb=red and 1 or .2,red and .17 or .55,red and .08 or 1
    if crestAtlas then
        if crest.SetDesaturated then pcall(crest.SetDesaturated,crest,not active) end
        if active then
            -- Preserve native faction colours instead of multiplying a dark red texture by red.
            crest:SetVertexColor(1,1,1) crest:SetAlpha(1)
        else
            crest:SetVertexColor(.94,.96,1) crest:SetAlpha(.65)
        end
        crest:Show() crestLabel:Hide()
    else
        crest:Hide()
        if active then crestLabel:SetTextColor(rr,gg,bb) crestLabel:SetAlpha(1)
        else crestLabel:SetTextColor(.76,.78,.80) crestLabel:SetAlpha(.65) end
        crestLabel:Show()
    end
    crestGlow:SetVertexColor(rr,gg,bb)
    crestGlow:SetAlpha(.85)
    crestGlow:SetShown(active)
    crestLight:SetVertexColor(rr,gg,bb)
    crestLight:SetAlpha(.44)
    crestLight:SetShown(active and not not crestLit)
    swords:SetAlpha(.95)
    swords:SetShown(active)
end
function A.crestStatus()
    return chosenFaction or "not yet sampled",crestSource or "not yet sampled"
end
local peak=0
local shieldState="not yet sampled"
local shieldAmount
local function raw(fn,...)
    if type(fn)~="function" then return nil,false end
    local ok,v=pcall(fn,...)
    if ok then return v,true end
    return nil,false
end
-- Party cards also need a native health meter. R14 replaced the shared
-- meter while redesigning the player blades; restore the separate helper.
local function meter(widget,unit,demoValue)
    local v,m,okv,okm
    if A.demo then v,m,okv,okm=demoValue or 73,100,true,true
    else v,okv=raw(UnitHealth,unit) m,okm=raw(UnitHealthMax,unit) end
    if not okv or not okm or
        (A.safe(v) and type(v)~="number") or
        (A.safe(m) and (type(m)~="number" or m<=0)) then
        widget:SetMinMaxValues(0,1) widget:SetValue(0)
        return nil,nil
    end
    local ok=pcall(function() widget:SetMinMaxValues(0,m) widget:SetValue(v) end)
    if not ok then widget:SetMinMaxValues(0,1) widget:SetValue(0) return nil,nil end
    return v,m
end
local function setShape(bar,height,x,numberY,thickness,hot)
    local fontSize=A.db.bladeFontSize
    if bar.lastFont~=fontSize then
        local ok,result=pcall(bar.num.SetFont,bar.num,A.path.."ResourceSerif.ttf",fontSize,"OUTLINE")
        if not ok or result==false then bar.num:SetFont(STANDARD_TEXT_FONT,fontSize,"OUTLINE") end
        bar.lastFont=fontSize
    end
    local theme=bladeTheme()
    local segmented=A.db.segmentedBlades
    if bar.bevel and (bar.lastArtT~=thickness or bar.lastTheme~=theme or bar.lastSegmented~=segmented) then
        bar.bevel:SetTexture(A.path..(segmented and "Segment" or "Rune")..theme..(theme=="Alliance" and bar.side=="Right" and "Right" or "")..thickness..".tga")
        bar.runeGlow:SetStatusBarTexture(A.path..(segmented and "SegmentGlow" or "Glow")..theme..(bar.side=="Right" and "Right" or "")..thickness..".tga")
        smooth(bar.runeGlow:GetStatusBarTexture())
        if bar.side=="Right" and theme~="Alliance" then bar.bevel:SetTexCoord(1,0,0,1)
        else bar.bevel:SetTexCoord(0,1,0,1) end
        bar.lastArtT,bar.lastTheme,bar.lastSegmented=thickness,theme,segmented
    end
    local w=bar.mask and BLADE_WIDTH or thickness
    local path=A.path.."Arc"..bar.side..thickness..".tga"
    if bar.lastH~=height or bar.lastX~=x or bar.lastT~=thickness or bar.lastY~=numberY then
        bar:SetSize(w,height)
        bar:ClearAllPoints()
        bar:SetPoint("CENTER",bar.side=="Left" and r or sh,"CENTER",x,0)
        if bar.mask then
            bar.mask:SetTexture(path,"CLAMPTOBLACKADDITIVE","CLAMPTOBLACKADDITIVE")
            bar.track:SetTexture(path)
        else
            bar.track:SetColorTexture(.23,.26,.29,.7)
        end
        bar.num:ClearAllPoints()
        if bar.side=="Left" then bar.num:SetPoint("CENTER",r,"CENTER",-54,numberY)
        else bar.num:SetPoint("CENTER",sh,"CENTER",50,0) end
        bar.lastH,bar.lastX,bar.lastT,bar.lastY=height,x,thickness,numberY
    end
end
-- Native clipping is identical for visible and secret resource values.
-- No comparison, arithmetic, or secret-bearing frame anchors in Lua.
local function glowFill(bar,v,m,hot)
    local g=bar.runeGlow
    if not g then return end
    if not hot then g:Hide() return end
    if A.safe(v) and type(v)=="number" and v<=0 then g:Hide() return end
    local ok=pcall(function() g:SetMinMaxValues(0,m) g:SetValue(v) end)
    g:SetShown(ok)
    bar.glowState=ok and "native" or "native rejected"
end
function A.runeStatus()
    return (combatActive() and "combat" or "idle").." | HP "..(health.glowState or "not sampled")..
        " | mana "..(mana.glowState or "not sampled").." | power "..(power.glowState or "not sampled")
end
local function shown(bar,on,numbers)
    bar:SetShown(on)
    bar.num:SetShown(on and numbers)
    if not on and bar.runeGlow then bar.runeGlow:Hide() end
end
-- Keep the masked native texture in place when switching forms. A shared
-- stationary lens follows the curve while the fill supplies the colour ramp.
local ramp={[COLORS.hp]="Leaf",[COLORS[0]]="Tide",[COLORS[1]]="Fire",
    [COLORS[2]]="Ember",[COLORS[3]]="Sun",[COLORS[6]]="Frost",
    [COLORS.shield]="Frost"}
local function colour(bar,c)
    local style=ramp[c] or "Ember"
    if bar.style~=style then
        local fill=bar.bladeFill
        local ok,result=false,nil
        if fill and fill.SetTexture then
            ok,result=pcall(fill.SetTexture,fill,A.path.."Blade"..style..".tga")
        end
        if ok and result~=false then
            bar:SetStatusBarColor(1,1,1)
        else
            if fill and fill.SetTexture then pcall(fill.SetTexture,fill,A.path.."ArcFill.tga") end
            bar:SetStatusBarColor(c[1],c[2],c[3])
        end
        bar.style=style
    end
    bar.num:SetTextColor(c[1],c[2],c[3])
end
local function resource(bar,t,i,count,thickness,hot)
    local h=bladeHeight(A.db.height)
    -- All resource blades use an identical texture and height, translated
    -- horizontally only. Their centreline spacing never changes with y.
    local x=8+(i-1)*(thickness+6)
    setShape(bar,h,x,((count+1)/2-i)*math.max(20,A.db.bladeFontSize+6),thickness,hot)
    local c=COLORS[t==nil and "hp" or t] or COLORS[0]
    local v,m,okv,okm
    if A.demo then
        m=t==nil and 2600 or t==0 and 1800 or 100
        v=t==nil and 2097 or t==0 and 825 or t==1 and 42 or 85
        okv,okm=true,true
    elseif t~=nil then
        v,okv=raw(UnitPower,"player",t) m,okm=raw(UnitPowerMax,"player",t)
    else
        v,okv=raw(UnitHealth,"player") m,okm=raw(UnitHealthMax,"player")
    end
    if not okm or not okv or (A.safe(m) and (type(m)~="number" or m<=0)) or
        (A.safe(v) and type(v)~="number") then shown(bar,false,false) return false end
    bar:SetMinMaxValues(0,m) bar:SetValue(v)
    -- Only compare readable values. The native widget may still present
    -- the real secret value without exposing it to this Lua code.
    if t==nil and A.db.lowHealthGlow and A.safe(v) and A.safe(m) and v/m<=.25 then
        c={1,.44,.25}
    end
    colour(bar,c)
    A.forecast(bar,"player",t,v,m,false)
    glowFill(bar,v,m,hot,t,true)
    if A.enabled("numbers") then bar.num:SetText(v) else bar.num:SetText("") end
    shown(bar,true,A.enabled("numbers"))
    return true
end
-- Confirm the presence of readable shield auras independently of the
-- numeric API. Never treat aura points, duration, ranks or casts as
-- known remaining absorption.
local knownAbsorbs={
    ["Power Word: Shield"]=true,["Ice Barrier"]=true,["Mana Shield"]=true,
    ["Fire Ward"]=true,["Frost Ward"]=true,["Shadow Ward"]=true,
    ["Sacrifice"]=true,["Sacred Shield"]=true,["Fire Protection"]=true,
    ["Frost Protection"]=true,["Nature Protection"]=true,["Arcane Protection"]=true,
    ["Holy Protection"]=true,["Shadow Protection Potion"]=true,
    ["Greater Fire Protection"]=true,["Greater Frost Protection"]=true,
    ["Greater Nature Protection"]=true,["Greater Arcane Protection"]=true,
    ["Greater Shadow Protection"]=true,["Greater Holy Protection"]=true,
}
local auraNames,auraAt,auraState={},nil,"not yet sampled"
function A.invalidateShieldAuras() auraAt=nil end
local function shieldBuffNames()
    local now=type(GetTime)=="function" and GetTime() or nil
    if now and auraAt and now-auraAt<.35 then return auraNames end
    local names,seen={},{}
    local function add(name)
        if type(name)=="string" and knownAbsorbs[name] and not seen[name] then
            names[#names+1]=name seen[name]=true
        end
    end
    local api=C_UnitAuras
    local complete=false
    if api and api.GetAuraDataByIndex then
        local readable=true
        for i=1,255 do
            local ok,a=pcall(api.GetAuraDataByIndex,"player",i,"HELPFUL")
            if not ok or not A.safe(a) then readable=false break end
            if a==nil then complete=readable break end
            if type(a)~="table" then readable=false break end
            local name=A.good(a.name)
            if type(name)=="string" then add(name) else readable=false end
        end
    end
    if not complete and api and api.GetAuraDataBySpellName then
        -- Targeted queries can confirm a shield even if other auras are
        -- restricted. A missing/restricted query never invents an aura.
        for name in pairs(knownAbsorbs) do
            if not seen[name] then
                local ok,a=pcall(api.GetAuraDataBySpellName,"player",name,"HELPFUL")
                if ok and A.safe(a) and type(a)=="table" then add(name) end
            end
        end
    end
    table.sort(names)
    auraNames,auraAt=names,now
    auraState=#names>0 and table.concat(names,", ") or complete and "no recognized shield aura" or "no readable shield aura"
    return names
end
local shieldIcon=sh:CreateTexture(nil,"OVERLAY")
shieldIcon:SetTexture(A.path.."Absorb.tga")
shieldIcon:SetSize(23,23)
shieldIcon:SetPoint("BOTTOM",shield.num,"TOP",0,4)
shieldIcon:Hide()
local prediction
local directState,predictionState="not yet sampled","not yet sampled"
local function valueKind(v,ok)
    if not ok then return "unavailable" end
    if not A.safe(v) then return "restricted number" end
    if type(v)=="number" then return v>0 and "positive" or "zero" end
    return "unavailable"
end
local function absorbValue()
    local v,ok=raw(UnitGetTotalAbsorbs,"player")
    directState=valueKind(v,ok)
    predictionState="not needed"
    if directState=="positive" then return v,"UnitGetTotalAbsorbs" end
    -- Forever also exposes the engine's detailed heal prediction calculator.
    -- Query its raw total, not damage clamped to missing health.
    local pv,pok
    if type(CreateUnitHealPredictionCalculator)=="function" and type(UnitGetDetailedHealPrediction)=="function" then
        pok,pv=pcall(function()
            if not prediction then prediction=CreateUnitHealPredictionCalculator() end
            if not prediction then return nil end
            if prediction.Reset then prediction:Reset() end
            UnitGetDetailedHealPrediction("player",nil,prediction)
            return prediction:GetTotalDamageAbsorbs()
        end)
    end
    predictionState=valueKind(pv,pok)
    if predictionState=="positive" then return pv,"heal prediction total" end
    if directState=="restricted number" then return v,"UnitGetTotalAbsorbs" end
    if predictionState=="restricted number" then return pv,"heal prediction total" end
    if directState=="zero" then return v,"UnitGetTotalAbsorbs" end
    if predictionState=="zero" then return pv,"heal prediction total" end
end
local function hideShield(reason,reset)
    sh:Hide() shieldIcon:Hide() shieldAmount=nil shieldState=reason
    if reset then peak=0 end
end
local function shieldArt(cap,value,numbers,details)
    local d=A.db
    local h,thick=bladeHeight(d.shieldHeight),bladeThickness(d.arcThickness)
    sh:SetSize(208,h)
    setShape(shield,h,-8,0,thick,combatActive())
    colour(shield,COLORS.shield)
    shield.track:SetShown(details)
    if shield.bevel then shield.bevel:SetShown(details) end
    shield:SetMinMaxValues(0,cap) shield:SetValue(value)
    glowFill(shield,value,cap,details and combatActive())
    if numbers then shield.num:SetText(value) else shield.num:SetText("") end
    shown(shield,true,numbers)
    shieldIcon:Hide()
    sh:Show()
end
-- Only the amount label needs a tooltip. The rest of the shield, including
-- its transparent surround, always passes mouse input to other modules.
local shieldHover=A.box(sh,nil,60,36)
shieldHover:SetPoint("CENTER",sh,"CENTER",50,6)
shieldHover:EnableMouse(false)
local function shieldMouse(on)
    if shieldHover.SetMouseMotionEnabled and shieldHover.SetMouseClickEnabled then
        shieldHover:SetMouseMotionEnabled(on and not A.edit)
        shieldHover:SetMouseClickEnabled(false)
    end
end
local function auraOnly(reason)
    -- A verified shield aura deserves a cue even when the server supplies
    -- no amount. Do not draw a guessed fill or a misleading full arc.
    shieldArt(1,0,false,false)
    shield:Hide()
    shield.num:SetText("—") shield.num:Show()
    shieldIcon:Show()
    shieldAmount=nil shieldState=reason
    shieldMouse(true)
end
function A.absorbs()
    local d=A.db
    if not A.enabled("shield") then hideShield("disabled",true) return end
    if not A.demo and (A.quiet() or d.combatOnly and not A.busy()) then hideShield("hidden",false) return end
    local value,source
    if A.demo then value=420 source="preview"
    else value,source=absorbValue() end
    if A.safe(value) and type(value)=="number" and value>0 then
        local cap
        if A.demo then cap=700 else peak=math.max(peak,value) cap=peak end
        shieldArt(cap,value,true,true)
        shieldAmount=value shieldState=A.demo and "preview" or "live total"
        shieldMouse(true)
        return
    end
    local present=#shieldBuffNames()>0
    if not A.safe(value) then
        -- Secret values can still be passed directly to native status bars
        -- and font strings. No comparisons, arithmetic, formatting, or logs.
        -- When no shield aura is confirmed, show only the native fill;
        -- a zero value draws nothing and no misleading 0 label is displayed.
        local cap,ok=raw(UnitHealthMax,"player")
        if peak>0 then cap,ok=peak,true end
        if ok and (not A.safe(cap) or type(cap)=="number" and cap>0) then
            local shownOK=pcall(shieldArt,cap,value,present,present)
            if shownOK then
                shieldAmount=nil shieldState="native restricted amount ("..source..")"
                shieldMouse(present)
                return
            end
        end
    end
    if present then
        peak=0
        auraOnly("shield aura confirmed; numerical amount unavailable")
    elseif A.safe(value) and type(value)=="number" then hideShield("no active absorbs",true)
    else hideShield("unavailable or restricted by client",true) end
end
function A.shieldStatus()
    return shieldState,shieldAmount
end
function A.shieldDebug()
    shieldBuffNames()
    return "direct: "..directState.." | prediction: "..predictionState.." | auras: "..auraState
end
shieldHover:SetScript("OnEnter",function(self)
    if A.edit or not GameTooltip then return end
    GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
    GameTooltip:SetText("Remaining absorption",.63,.88,1)
    if shieldAmount then
        GameTooltip:AddLine(shieldAmount.." damage absorption",1,1,1)
        GameTooltip:AddLine("Bar scales to the highest observed total this shield cycle.",.65,.7,.75,true)
    elseif shieldState:find("native restricted",1,true) then
        GameTooltip:AddLine("Native amount; bar scales to observed peak or maximum health.",.8,.8,.8,true)
    else
        GameTooltip:AddLine("Shield aura confirmed. Remaining amount unavailable; no estimate displayed.",.8,.8,.8,true)
    end
    local names=shieldBuffNames()
    if #names>0 then
        GameTooltip:AddLine("Recognized active shield buffs:",.63,.88,1)
        for _,name in ipairs(names) do GameTooltip:AddLine(name,1,1,1) end
    end
    GameTooltip:AddLine("Combined shields; individual amounts not verified.",.65,.7,.75,true)
    GameTooltip:Show()
end)
local function shieldLeave(self) if GameTooltip and GameTooltip:IsOwned(self) then GameTooltip:Hide() end end
shieldHover:SetScript("OnLeave",shieldLeave) shieldHover:SetScript("OnHide",shieldLeave)
function A.power()
    local d=A.db
    local hot=combatActive()
    -- Absorption is independent of resource toggles.
    if not A.call("Absorbs",A.absorbs) then hideShield("client error",true) end
    if not A.demo and (A.quiet() or (d.combatOnly and not A.busy())) then factionBadge(false) r:Hide() return end
    local form=A.druid and (A.demo and 1 or A.form()) or A.rogue and 1 or 0
    local shifted=form==1 or form==5 or form==8
    local main=A.enabled("power") and (not A.pointsClass or shifted)
    local blue=A.druid and A.enabled("mana") and (d.casterMana or shifted)
    local green=A.enabled("health")
    local count=(green and 1 or 0)+(main and 1 or 0)+(blue and 1 or 0)
    if count==0 then factionBadge(false) r:Hide() return end
    local h=bladeHeight(d.height)
    local thick=bladeThickness(d.arcThickness)
    r:SetSize(192,h)
    if not main then shown(power,false,false) end
    if not blue then shown(mana,false,false) end
    if not green then shown(health,false,false) end
    local index=0
    local healthVisible=false
    if green then index=index+1 healthVisible=resource(health,nil,index,count,thick,hot) end
    if blue then index=index+1 resource(mana,0,index,count,thick,hot) end
    if main then
        local t
        if A.pointsClass then t=form==1 and 3 or 1
        else t=A.good(UnitPowerType("player")) end
        if type(t)~="number" then t=A.class=="WARRIOR" and 1 or 0 end
        index=index+1 resource(power,t,index,count,thick,hot)
    end
    factionBadge(healthVisible and A.enabled("numbers"),hot)
    r:Show()
end
-- Clicks belong to fixed secure unit buttons. Only their unprotected art is refreshed in combat.
local W,H,GAP=212,52,60 -- Compact card with one additional current-resource stripe
local party=A.module("party",W,H,"Party")
local members={}
local function texture(f,layer,file)
    local t=f:CreateTexture(nil,layer)
    t:SetTexture(A.path..file..".tga") t:SetAllPoints(f)
    return t
end
local function partyFont(label,size)
    local ok,result=pcall(label.SetFont,label,A.path.."ResourceSerif.ttf",size,"OUTLINE")
    if not ok or result==false then label:SetFont(STANDARD_TEXT_FONT,size,"OUTLINE") end
end
-- Each card has one stable, native health bar. Alerts tint only the border;
-- no protected health value is read for drawing the new geometry.
local function partyBlade(row)
    local hp=A.bar(row,W-16,7,1,1,1)
    hp:SetPoint("TOP",row,"TOP",0,-21)
    hp:SetStatusBarTexture(A.path.."PartyBladeFill.tga")
    local track=texture(hp,"BACKGROUND","PartyBladeTrack") smooth(track)
    local fill=hp:GetStatusBarTexture()
    if fill then smooth(fill) end
    if fill and hp.CreateMaskTexture then
        local ok,mask=pcall(function()
            local m=hp:CreateMaskTexture()
            m:SetAllPoints(hp)
            m:SetTexture(A.path.."PartyBladeMask.tga","CLAMPTOBLACKADDITIVE","CLAMPTOBLACKADDITIVE")
            smooth(m) fill:AddMaskTexture(m)
            return m
        end)
        if ok then hp.partyMask=mask end
    end
    if not hp.partyMask then
        -- The oldest fallback client retains a narrow, clear native meter.
        track:Hide() hp:SetWidth(W-24) A.skin(hp,"Panel")
    end
    hp.partyTrack=track
    return hp
end
local function alertPulse(glow)
    local ok,ag=pcall(function()
        local group=glow:CreateAnimationGroup()
        group:SetLooping("BOUNCE")
        local a=group:CreateAnimation("Alpha")
        a:SetFromAlpha(.33) a:SetToAlpha(1) a:SetDuration(.4)
        return group
    end)
    return ok and ag or nil
end
local function dispelColor(label,kind)
    if label:find("POISON") then return { .48,.92,.54 },"Poison" end
    if label:find("CURSE") then return { .80,.55,1 },"Curse" end
    if label:find("DISEASE") then return { 1,.76,.36 },"Disease" end
    return { .40,.83,1 },kind=="Magic" and "Magic" or "Removable"
end
local function makeRow(i)
    local u="party"..i
    local btn=CreateFrame("Button","DuoHUDUnit"..i,UIParent,"SecureUnitButtonTemplate")
    btn:Hide() btn:SetSize(W,H) btn:SetFrameStrata("MEDIUM")
    btn:SetAttribute("unit",u)
    btn:SetAttribute("*type1","target")
    btn:SetAttribute("checkselfcast",false)
    btn:SetAttribute("checkfocuscast",false)
    btn:SetAttribute("checkmouseovercast",false)
    btn:SetAttribute("useOnKeyDown",false)
    btn:RegisterForClicks("AnyDown","AnyUp")
    local row=A.box(btn,nil,W,H)
    row:SetPoint("CENTER")
    row:EnableMouse(false)
    texture(row,"BACKGROUND","PartyCard")
    local halo=row:CreateTexture(nil,"BACKGROUND",nil,-1)
    halo:SetTexture(A.path.."PartyHalo.tga")
    halo:SetPoint("TOPLEFT",row,"TOPLEFT",-7,5)
    halo:SetPoint("BOTTOMRIGHT",row,"BOTTOMRIGHT",7,-5)
    halo:Hide()
    local glow=texture(row,"BORDER","PartyAlert")
    glow:Hide()
    local hp=partyBlade(row)
    local resource=A.bar(row,W-20,4,.24,.57,1)
    resource:SetPoint("TOP",row,"TOP",0,-31)
    A.paint(resource,"BACKGROUND",.12,.16,.20,.88)
    local dot=row:CreateTexture(nil,"ARTWORK")
    dot:SetTexture(A.path.."PartyGem.tga") dot:SetSize(9,9) dot:SetPoint("TOPLEFT",8,-8)
    local name=A.label(row,13,"TOPLEFT",21,-5,"LEFT")
    -- Use the client font for player names: it supports more name glyphs.
    name:SetWidth(W-79) name:SetWordWrap(false)
    local percent=A.label(row,13,"TOPRIGHT",-9,-5,"RIGHT")
    partyFont(percent,13) percent:SetWidth(49) percent:SetTextColor(.83,.95,.9)
    local status=A.label(row,10,"BOTTOMLEFT",9,5,"LEFT")
    status:SetWidth(W-18) status:SetWordWrap(false)
    local effects=A.label(row,11,"BOTTOMLEFT",9,5,"LEFT")
    effects:SetWidth(115) effects:SetWordWrap(false)
    local detail=A.label(row,10,"BOTTOMRIGHT",-9,5,"RIGHT")
    detail:SetWidth(W-18-115-3) detail:SetWordWrap(false)
    local hover=texture(row,"OVERLAY","PartyAlert")
    hover:SetVertexColor(.72,.88,.91,1) hover:SetAlpha(.55) hover:Hide()
    local a={button=btn,unit=u,f=row,hp=hp,resource=resource,dot=dot,name=name,pct=percent,sync=status,fx=effects,detail=detail,glow=glow,halo=halo,pulse=alertPulse(glow)}
    -- A full-card, non-interactive visual overlay. Keep the underlying
    -- secure unit button and its click bindings unchanged in combat.
    local ccPanel=A.box(row,nil,W,H)
    ccPanel:SetAllPoints(row) ccPanel:EnableMouse(false)
    if ccPanel.SetMouseClickEnabled then ccPanel:SetMouseClickEnabled(false) end
    if ccPanel.SetMouseMotionEnabled then ccPanel:SetMouseMotionEnabled(false) end
    if ccPanel.SetFrameLevel and row.GetFrameLevel then ccPanel:SetFrameLevel(row:GetFrameLevel()+5) end
    A.paint(ccPanel,"BACKGROUND",.16,.025,.037,.97)
    local border=texture(ccPanel,"BORDER","PartyAlert")
    border:SetVertexColor(1,.25,.24,1)
    a.ccPanel=ccPanel a.ccBorder=border
    a.ccTitle=A.label(ccPanel,17,"TOP",0,-4)
    a.ccTitle:SetWidth(W-12) a.ccTitle:SetWordWrap(false)
    a.ccTitle:SetTextColor(1,.86,.77)
    a.ccName=A.label(ccPanel,10,"BOTTOMLEFT",8,5,"LEFT")
    a.ccName:SetWidth(W-111) a.ccName:SetWordWrap(false)
    a.ccName:SetTextColor(1,.72,.68)
    a.ccTime=A.label(ccPanel,15,"BOTTOMRIGHT",-8,3,"RIGHT")
    a.ccTime:SetWidth(100) a.ccTime:SetWordWrap(false)
    a.ccTime:SetTextColor(1,.95,.83)
    a.ccPulse=alertPulse(border)
    ccPanel:Hide()
    -- Fixed secure buttons are prepared only outside combat. A secure state
    -- driver hides the entire warning strip in combat without insecure Show/Hide.
    if type(RegisterStateDriver)=="function" then
        local strip=CreateFrame("Frame",nil,btn,"SecureHandlerStateTemplate")
        strip:SetSize(61,H)
        strip:SetPoint("TOPLEFT",btn,"TOPRIGHT",3,0)
        local ok,result=pcall(RegisterStateDriver,strip,"visibility","[combat] hide; show")
        if ok and result~=false then
            a.buffStrip=strip a.buffButtons={}
            for j=1,3 do
                local chip=CreateFrame("Button",nil,strip,"SecureActionButtonTemplate")
                chip:SetSize(55,14)
                chip:SetPoint("TOPLEFT",strip,"TOPLEFT",0,-1-(j-1)*15)
                chip:RegisterForClicks("AnyDown","AnyUp")
                chip:SetAttribute("unit",u)
                chip:SetAttribute("checkselfcast",false)
                chip:SetAttribute("checkfocuscast",false)
                chip:SetAttribute("checkmouseovercast",false)
                local bg=texture(chip,"BACKGROUND","PartyBadge")
                local label=A.label(chip,10,"CENTER",0,0)
                label:SetTextColor(1,.83,.39)
                chip.label=label
                -- Catch movement between the last party scan and the physical click.
                chip:HookScript("PreClick",function(self)
                    if InCombatLockdown() or not self.canCast then return end
                    if A.partyBuffModifier()~=self.modifier or not A.buffInReach(self.need) then
                        self:SetAttribute(self.modifier.."-type1",nil)
                        self.needKey=nil self.canCast=false
                    end
                end)
                chip:HookScript("OnEnter",function(self)
                    if not self.need then return end
                    GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
                    GameTooltip:SetText(self.need.spell)
                    if self.canCast then
                        local key=A.partyBuffKeyLabel(self.modifier)
                        GameTooltip:AddLine(key.." + left-click: "..(self.need.group and "group/class buff" or "buff this teammate"),.63,1,.87)
                        if self.modReason then GameTooltip:AddLine(self.modReason.."; game settings unchanged.",1,.78,.40,true) end
                    elseif self.need.cast and not A.buffInReach(self.need) then GameTooltip:AddLine("Out of range or range unknown",1,.65,.25)
                    elseif not self.need.cast then GameTooltip:AddLine("Required reagent unavailable",1,.65,.25)
                    elseif self.modReason then GameTooltip:AddLine(self.modReason.."; choose a free modifier.",1,.65,.25,true)
                    else GameTooltip:AddLine("Party clicks disabled",1,.65,.25) end
                    GameTooltip:Show()
                end)
                chip:HookScript("OnLeave",function(self)
                    if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
                end)
                chip:Hide()
                a.buffButtons[j]=chip
            end
        else strip:Hide() end
    end
    a.previewBadges={}
    for j=1,3 do
        local badge=A.box(row,nil,55,14)
        badge:SetPoint("TOPLEFT",row,"TOPRIGHT",3,-1-(j-1)*15)
        badge:EnableMouse(false) texture(badge,"BACKGROUND","PartyBadge")
        badge.label=A.label(badge,10,"CENTER",0,0)
        badge.label:SetTextColor(1,.83,.39) badge:Hide()
        a.previewBadges[j]=badge
    end
    btn:HookScript("OnEnter",function(self)
        hover:Show()
        if not A.db or not A.enabled("clickTips") then return end
        GameTooltip:SetOwner(self,"ANCHOR_LEFT")
        GameTooltip:SetText(A.partyIdentity(u))
        GameTooltip:AddLine("Left-click   Target",.63,1,.87)
        if a.shortcuts then GameTooltip:AddLine("Shift + left   Rejuvenation",1,1,1) end
        for _,e in ipairs(a.dispelActions or {}) do
            GameTooltip:AddLine(e.full.."   "..e.name,1,1,1)
        end
        for _,e in ipairs(a.buffActions or {}) do
            GameTooltip:AddLine(e.full.."   "..e.spell,1,.83,.39)
            if e.group then GameTooltip:AddLine("Group buff; may also affect you.",.88,.77,.57) end
        end
        if a.buffActions and #a.buffActions>0 then
            GameTooltip:AddLine("Works in combat. Buff actions are prepared before combat, not chosen by missing auras.",.7,.85,.85,true)
        end
        if (a.dispelActions and #a.dispelActions>0) or (a.buffActions and #a.buffActions>0) then
            GameTooltip:AddLine("Casts on this party member; normal range, form and cooldown apply.",.7,.85,.85,true)
        end
        GameTooltip:Show()
    end)
    btn:HookScript("OnLeave",function(self)
        hover:Hide()
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end)
    return a
end
for i=1,4 do members[i]=makeRow(i) end
A.partyMembers=members -- runtime diagnostics and regression tests; never saved
function A.partyForecast(unit)
    if A.demo then return end
    for _,a in ipairs(members) do
        if a.unit==unit and a.slot and a.slot>0 then
            local v,m=meter(a.hp,unit)
            A.forecast(a.hp,unit,nil,v,m,true)
            return
        end
    end
end
local function configure(a,slot,total,x,y,demo)
    local btn=a.button
    local clicks=A.druid and A.db.quickCast and A.enabled("partyClicks") and A.trained(774)
    local plan,map=A.partyDispelPlan()
    local buffs,modifier,reason={},nil,nil
    if slot>0 and not demo then buffs,modifier,reason=A.partyBuffPlan(a.unit) end
    local key=table.concat({x,y,slot,total,A.db.fade,tostring(demo),tostring(clicks),A.partyDispelSignature(plan),A.partyBuffSignature(buffs,modifier),tostring(A.enabled("partyClicks"))},"/")
    if key==a.key then return end
    if a.watching then pcall(UnregisterUnitWatch,btn) a.watching=false end
    btn:Hide()
    a.f:ClearAllPoints()
    a.f:SetParent(demo and party or btn)
    a.slot=slot a.shortcuts=clicks
    if slot>0 then
        local off=((total+1)/2-slot)*GAP
        if demo then
            a.f:SetPoint("CENTER",party,"CENTER",0,off)
        else
            btn:ClearAllPoints() btn:SetPoint("CENTER",UIParent,"CENTER",x,y+off)
            a.f:SetPoint("CENTER",btn,"CENTER",0,0)
            A.bindPartyDispels(a,plan,map)
            A.bindPartyBuffs(a,buffs,modifier,clicks)
            if #buffs>0 then A.partyBuffNotice(modifier,reason) end
            btn:EnableMouse(A.enabled("partyClicks"))
            btn:SetAlpha(A.db.fade/100)
            if RegisterUnitWatch and UnregisterUnitWatch then
                local ok,result=pcall(RegisterUnitWatch,btn) a.watching=ok and result~=false
                if not a.watching then btn:Show() end
            else btn:Show() end
        end
    end
    a.key=key
end
local function layout(b)
    if InCombatLockdown() then return end
    local total,slots=0,{}
    local count=A.demo and 4 or math.min(GetNumSubgroupMembers(),4)
    if A.enabled("partner") and (A.demo or not IsInRaid()) then
        for i=1,count do
            local u=members[i].unit
            local id=A.partyIdentity(u)
            if A.demo or (not A.db.hiddenParty[id] and (A.enabled("group") or u==b)) then
                total=total+1 slots[i]=total
            end
        end
    end
    party:SetSize(W,math.max(1,total)*GAP-4)
    party:SetShown(total>0)
    local pos=A.db.anchor.party
    local x,y=pos[1],pos[2]
    -- Keep the full stack on screen, including the click areas.
    local edgeX,edgeY=(UIParent:GetWidth()-W)/2,(UIParent:GetHeight()-total*GAP)/2
    x=math.max(-edgeX,math.min(edgeX-((A.enabled("checkBuff") or A.enabled("cc") or A.enabled("dispel")) and 61 or 0),x)) y=math.max(-edgeY,math.min(edgeY,y))
    for i,a in ipairs(members) do
        configure(a,slots[i] or 0,total,x,y,A.demo or false)
    end
end
local notice=A.module("notice",300,32,"PvP warning")
local line=A.label(notice,16,"CENTER",0,0)
line:SetTextColor(1,.39,.24)
local cast=A.module("cast",230,26,"Target cast")
A.paint(cast,"BACKGROUND",.06,.03,.06,.87)
local stripe=A.paint(cast,"BORDER",1,.58,.2)
stripe:ClearAllPoints() stripe:SetPoint("TOPLEFT") stripe:SetPoint("BOTTOMLEFT") stripe:SetWidth(3)
local spell=A.label(cast,13,"CENTER",0,0)
spell:SetWidth(223) spell:SetWordWrap(false)
function A.casting()
    if not A.enabled("cast") or (not A.demo and (A.quiet() or not A.enemy("target") or (A.db.castPvP and not A.foe("target")))) then cast:Hide() return end
    if A.demo then spell:SetText("Polymorph") cast:Show() return end
    local n=UnitCastingInfo("target")
    if A.safe(n) and not n then n=UnitChannelInfo("target") end
    if A.safe(n) and not n then cast:Hide() return end
    spell:SetText(n)
    cast:Show()
end
local function buddy()
    if IsInRaid() then return end
    local n=GetNumSubgroupMembers()
    if A.db.partner then
        for i=1,n do
            local u="party"..i
            local id=A.good(UnitName(u))
            if id and id==A.db.partner then return u end
        end
    elseif n==1 and A.db.autoBuddy then return "party1" end
end
local function same(a,b) return A.good(UnitIsUnit(a,b)) end
local ding=-20
local function updateBuffButtons(a,needs)
    if not a.buffButtons then return false end
    if InCombatLockdown() then return true end
    local modifier,reason
    if A.partyBuffModifier then modifier,reason=A.partyBuffModifier() end
    for j,chip in ipairs(a.buffButtons) do
        local n=needs and needs[j]
        local clicks=A.enabled("partyClicks")
        local canCast=n and clicks and modifier~=nil and A.buffInReach(n) or false
        local key=n and (n.label.."/"..n.spell.."/"..n.unit.."/"..tostring(canCast).."/"..tostring(clicks).."/"..tostring(modifier).."/"..tostring(reason)) or ""
        if n and n.cast and clicks and A.partyBuffNotice then A.partyBuffNotice(modifier,reason) end
        if chip.needKey~=key then
            chip.need=n chip.canCast=canCast chip.needKey=key
            chip.modifier=modifier chip.modReason=reason
            chip:SetAttribute("unit",n and n.unit or a.unit)
            -- Exact modifier bindings only. Without a free key the badge
            -- remains a warning; never run a conflicting or fallback cast.
            for _,prefix in ipairs({"alt-","ctrl-","shift-"}) do
                chip:SetAttribute(prefix.."type1",nil)
                chip:SetAttribute(prefix.."spell1",nil)
                chip:SetAttribute(prefix.."macrotext1",nil)
                chip:SetAttribute(prefix.."unit1",nil)
                chip:SetAttribute(prefix.."checkselfcast1",false)
                chip:SetAttribute(prefix.."checkfocuscast1",false)
                chip:SetAttribute(prefix.."checkmouseovercast1",false)
            end
            if canCast then
                local prefix=modifier.."-"
                chip:SetAttribute(prefix.."unit1",n.unit)
                chip:SetAttribute(prefix.."type1","macro")
                chip:SetAttribute(prefix.."macrotext1","/cast [@"..n.unit..",exists,help,nodead] "..n.spell)
            end
            chip.label:SetText(n and n.label or "")
            chip.label:SetTextColor(canCast and 1 or .77,canCast and .83 or .69,.39)
            chip:EnableMouse(n~=nil and clicks)
            chip:SetShown(n~=nil)
        end
    end
    return true
end
local function partyAlert(a,cc,dispel,dispelKind,ccInfo,cooldown,unitName)
    local active=cc~=nil or dispel~=nil
    local kind=cc and "cc" or dispel and "dispel" or "none"
    if a.alertKind~=kind and a.pulse then
        if kind~="none" then a.glow:SetAlpha(1) a.pulse:Play() else a.pulse:Stop() end
    end
    if a.alertKind~=kind and a.ccPulse then
        if active then a.ccPulse:Play() else a.ccPulse:Stop() end
    end
    a.alertKind=kind
    local hint=dispel and A.partyDispelHint(a,dispelKind)
    local clickHint=hint and (hint.." click") or nil
    a.ccPanel:SetShown(active)
    a.readableDispel=dispel and dispelKind or nil
    if cc then
        a.ccBorder:SetVertexColor(1,.25,.24,1)
        a.ccTitle:SetTextColor(1,.86,.77)
        a.ccTitle:SetText(ccInfo and ccInfo.name or cc)
        if ccInfo and not ccInfo.name and not A.safe(ccInfo.rawText) then
            pcall(a.ccTitle.SetText,a.ccTitle,ccInfo.rawText)
        end
        a.ccName:SetText((unitName or a.unit)..(dispel and (" • "..dispel) or ""))
        local left=ccInfo and ccInfo.remaining
        a.ccTime:SetText(left and string.format("%.1fs",left) or "—")
        if not left and ccInfo and not A.safe(ccInfo.rawTime) then
            pcall(a.ccTime.SetFormattedText,a.ccTime,"%.1fs",ccInfo.rawTime)
        end
    elseif dispel then
        local c,label=dispelColor(dispel,dispelKind)
        a.ccBorder:SetVertexColor(c[1],c[2],c[3],1)
        a.ccTitle:SetTextColor(c[1],c[2],c[3])
        a.ccTitle:SetText(dispel)
        a.ccName:SetText(unitName or a.unit)
        a.ccTime:SetText(cooldown or clickHint or label)
    end
    a.glow:SetShown(active) a.halo:SetShown(active)
    if cc then
        a.glow:SetVertexColor(1,.26,.27,1) a.halo:SetVertexColor(1,.20,.26,1)
        if not a.pulse then a.glow:SetAlpha(.65+.32*math.sin(GetTime()*6)) end
        a.halo:SetAlpha(.68)
        a.fx:SetTextColor(1,.51,.44)
        if dispel then
            local c=dispelColor(dispel,dispelKind) a.detail:SetTextColor(c[1],c[2],c[3])
        else a.detail:SetTextColor(1,.55,.48) end
        a.fx:SetText(cc) a.detail:SetText(dispel or "CC")
    elseif dispel then
        local c,label=dispelColor(dispel,dispelKind)
        a.glow:SetVertexColor(c[1],c[2],c[3],1) a.halo:SetVertexColor(c[1],c[2],c[3],1)
        a.glow:SetAlpha(.94) a.halo:SetAlpha(.45)
        a.fx:SetTextColor(c[1],c[2],c[3]) a.detail:SetTextColor(c[1],c[2],c[3])
        a.fx:SetText(dispel) a.detail:SetText(cooldown or clickHint or label)
    else
        a.fx:SetText("") a.detail:SetText("")
    end
end
local demoRows={
    {name="Partner",hp=100,class="DRUID"},
    {name="Ironheart",hp=62,class="WARRIOR",cc="POLYMORPH"},
    {name="Ashweaver",hp=78,class="MAGE",dispel="DECURSE"},
    {name="Nightfang",hp=43,class="ROGUE",dispel="DEPOISON"},
}
local function drawMember(a,i)
    local u=a.unit
    local previewBuffs={DRUID={"MotW","Thorns"},PRIEST={"PW:F","DS"},MAGE={"AI"},PALADIN={"BoM"},WARRIOR={"BS"}}
    local sample=A.demo and i==1 and previewBuffs[A.class] or nil
    for j,b in ipairs(a.previewBadges) do
        b.label:SetText(sample and sample[j] or "")
        b:SetShown(sample~=nil and sample[j]~=nil)
    end
    if not a.slot or a.slot==0 then
        partyAlert(a,nil,nil)
        updateBuffButtons(a,nil)
        a.f:Hide() a.lastCC=nil return
    end
    local exists=not A.demo and UnitExists(u)
    if not A.demo and A.safe(exists) and exists==false then
        if A.clearPartyBuffHistory then A.clearPartyBuffHistory(u) end
        a.resource:Hide()
        a.name:SetText("Left party") a.pct:SetText("") a.fx:SetText("") a.sync:SetText("")
        if a.hp.forecastBand then a.hp.forecastBand:Hide() end
        if a.hp.forecastFallback then a.hp.forecastFallback:Hide() end
        a.hp:SetValue(0) partyAlert(a,nil,nil) updateBuffButtons(a,nil) return
    end
    local demo=A.demo and demoRows[i]
    local id=demo and demo.name or A.partyIdentity(u)
    a.name:SetText(id)
    local class=demo and demo.class or A.good(select(2,UnitClass(u)))
    local color=class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    if color then a.dot:SetVertexColor(color.r,color.g,color.b)
    else a.dot:SetVertexColor(1,.63,.23) end
    A.partyPowerMeter(a.resource,u,demo and ({0,1,0,3})[i],demo and ({75,48,63,80})[i])
    local v,m=meter(a.hp,u,demo and demo.hp)
    A.forecast(a.hp,u,nil,v,m,true)
    a.f:Show()
    a.pct:SetText("—")
    if A.safe(v) and A.safe(m) and type(v)=="number" and type(m)=="number" and m>0 then a.pct:SetText(math.floor(v*100/m+.5).."%")
    elseif UnitHealthPercent and CurveConstants then
        pcall(function() a.pct:SetFormattedText("%.0f%%",UnitHealthPercent(u,true,CurveConstants.ScaleTo100)) end)
    end
    local connected=not demo and UnitIsConnected(u)
    local status,fx,cc,need,needs,dispel,dispelKind,ccInfo,cooldown="","",nil,nil,nil,nil,nil,nil,nil
    if demo then status=i==1 and "Ready" or "Same" cc=demo.cc dispel=demo.dispel fx=cc or dispel or "" if cc then ccInfo={name="Polymorph",remaining=6.4} end
    elseif A.safe(connected) and connected==false then status="Offline"
    elseif A.good(UnitIsDeadOrGhost(u)) then status="Dead"
    else
        if A.enabled("sync") and A.enemy("target") and A.enemy(u.."target") then
            local linked=UnitIsUnit("target",u.."target")
            if A.safe(linked) and linked~=nil then status=linked and "Same" or "Split" end
        end
        local ok,result,c,d,k,info,cd=pcall(A.effects,u)
        if ok then fx=result or "" cc=c dispel=d dispelKind=k ccInfo=info cooldown=cd end
        -- Buff scans are independent of the optional harmful-aura scan.
        local okBuff,missing,list=pcall(A.partyBuffNeed,u)
        if okBuff then need,needs=missing,list end
    end
    local buffHint,leftBuff,rightBuff,buffModifier
    if not demo and (InCombatLockdown() or not a.buffButtons) and needs then
        for j,b in ipairs(a.previewBadges) do
            if needs[j] then
                local action=A.partyBuffCardHint(a,needs[j])
                b.label:SetText(needs[j].label..(action and (action.button==1 and " L" or " R") or ""))
                b.label:SetTextColor(1,.83,.39) b:Show()
                if action then
                    buffModifier=action.modifier
                    if action.button==1 then leftBuff=true else rightBuff=true end
                end
            end
        end
    end
    if buffModifier then
        buffHint=A.partyBuffKeyLabel(buffModifier).." + "..(leftBuff and rightBuff and "L/R" or leftBuff and "L" or "R").." on card"
    end
    if not updateBuffButtons(a,needs) and need then
        if fx=="" then fx=need else status=need end
    end
    if cc and not A.demo and cc~=a.lastCC and A.db.ccSound and GetTime()-ding>2 then
        ding=GetTime() pcall(PlaySound,8959,"SFX")
    end
    a.lastCC=cc
    partyAlert(a,cc,dispel,dispelKind,ccInfo,cooldown,id)
    if cc or dispel then status=""
    elseif status=="" then status=fx end
    if buffHint and status=="" then status=buffHint end
    if status=="Same" then status="Same target" elseif status=="Split" then status="Split target" end
    a.sync:SetText(status)
    if status:find("^Need ") then a.sync:SetTextColor(1,.7,.25)
    elseif status=="Split target" then a.sync:SetTextColor(1,.75,.49)
    else a.sync:SetTextColor(.61,.77,.84) end
    a.f:Show()
end
local function partyInfo(b)
    layout(b)
    for i,a in ipairs(members) do A.call("Party "..i,drawMember,a,i) end
    if A.partyNative then A.call("Native party alerts",A.partyNative,members,W,H,GAP) end
end
function A.partyStatus()
    local visible=0
    for _,a in ipairs(members) do if a.slot and a.slot>0 then visible=visible+1 end end
    return "roster "..math.min(4,GetNumSubgroupMembers()).." | configured "..visible..
        " | cards "..(A.enabled("partner") and "on" or "off")..
        " | all members "..(A.enabled("group") and "on" or "off")..
        " | buff warnings "..(A.enabled("checkBuff") and "on" or "off")
end
local last,beep=nil,-10
A.plates={}
local function threats(b)
    local you,other=false,false
    local function watch(u)
        if not A.foe(u) then return end
        local t=u.."target"
        if A.good(UnitExists(t)) then
            if A.enabled("watch") and same(t,"player") then you=true end
            if A.enabled("protect") and b and same(t,b) then other=true end
        end
    end
    watch("target")
    for u in pairs(A.plates) do
        if (you or not A.enabled("watch")) and (other or not b or not A.enabled("protect")) then break end
        pcall(watch,u)
    end
    return you,other
end
function A.social()
    local d=A.db
    local b=buddy()
    if not A.call("Partner",partyInfo,b) then party:Hide() end
    local you,other=false,false
    local pvp=d.mode=="PvP" or (d.mode=="Auto" and (select(2,IsInInstance())=="pvp" or A.foe("target")))
    if d.mode~="Level" and not A.quiet() and (A.enabled("watch") or (b and A.enabled("protect"))) then
        you,other=threats(b)
    end
    if you or other then A.untilTime=GetTime()+5 end
    A.pvp=pvp or (d.mode=="Auto" and GetTime()<(A.untilTime or 0))
    local alert
    if A.demo then
        if A.enabled("watch") then alert="Enemy targeting you"
        elseif A.enabled("protect") then alert="Partner targeted" end
    elseif you and other then alert="Both of you targeted"
    elseif you then alert="Enemy targeting you"
    elseif other then alert=(A.good(UnitName(b)) or "Partner").." targeted" end
    if alert then
        line:SetText(alert) notice:Show()
        if not A.demo and not last and d.sound and GetTime()-beep>6 then
            beep=GetTime()
            PlaySound(8959,"SFX")
        end
    else notice:Hide() end
    last=alert
end
local xp=A.module("xp",396,24,"Levelling")
local summary=A.label(xp,12,"CENTER",0,0)
summary:SetTextColor(.68,.90,1)
local start,earned,prev,cap,level,rolled,rested,bonus,logged
local function rest() return A.good(GetXPExhaustion()) or 0 end
function A.resetXP()
    rested,bonus,logged=rest(),0,0
    rolled=false start=GetTime() earned=0 prev=UnitXP("player") cap=UnitXPMax("player") level=UnitLevel("player")
end
function A.gain()
    local n,l=UnitXP("player"),UnitLevel("player")
    if not start then A.resetXP() return end
    if n<prev or (l>level and not rolled) then
        earned=earned+math.max(0,cap-prev)+n
        rolled=l==level
    else
        earned=earned+n-prev
        if l>level then rolled=false end
    end
    prev=n cap=UnitXPMax("player") level=l
end
function A.restMessage(line)
    if not A.good(line) or type(line)~="string" then return end
    local n=line:lower():match("%+([%d,]+)%s*exp%s*rested bonus") or line:lower():match("%+([%d,]+)%s*xp%s*rested bonus")
    if n then logged=logged+(tonumber((n:gsub(",",""))) or 0) end
end
function A.levelling()
    local current=rest()
    if start and rested and current<rested then bonus=bonus+(rested-current)/2 end
    rested=current
    if not A.demo and (A.pvp or A.busy() or A.quiet() or A.talentPanel:IsShown()) then xp:Hide() return end
    local a={}
    if A.enabled("xp") and (A.demo or (cap and cap>0 and level<60)) then
        local mode=A.db.xpMode
        local adjusted=mode=="Base" and math.max(0,earned-(logged>0 and logged or bonus)) or mode=="Half" and earned/2 or earned
        local rate=adjusted*3600/math.max(1,GetTime()-start)
        a[#a+1]=A.demo and "18,720 XP/h" or math.floor(rate).." XP/h  "..mode
        if A.enabled("eta") and (A.demo or (rate>0 and GetTime()-start>=60)) then
            local mins=A.demo and 43 or math.ceil((cap-prev)*60/rate)
            a[#a+1]=string.format("%dh %02dm to level",math.floor(mins/60),mins%60)
        end
        local rest=GetXPExhaustion() or 0
        if A.db.showRest and (A.demo or rest>0) then
            a[#a+1]=A.demo and "5% rested" or math.floor(rest*100/cap).."% rested"
        end
    end
    if A.enabled("bags") then
        local free=0
        for i=0,(NUM_BAG_SLOTS or 4) do
            local n,t=C_Container.GetContainerNumFreeSlots(i)
            if n and (not t or t==0) then free=free+n end
        end
        if A.demo or free<=3 then a[#a+1]="|cffffaa54"..(A.demo and 2 or free).." slots free|r" end
    end
    summary:SetText(table.concat(a,"   /   "))
    xp:SetShown(#a>0)
end
