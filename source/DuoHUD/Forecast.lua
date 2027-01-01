-- A cast spends downwards from the current fill. A heal extends the fill.
-- The underlying native bar and number always show the actual amount.
local _,A=...
if not A.active then return end
local cast,ended,calculator
local report={cost="No cast sampled",heal="No incoming heal sampled"}
local function number(x)
    return A.safe(x) and type(x)=="number" and x>=0 and x<math.huge
end
local function idOK(x)
    return not A.safe(x) or (number(x) and x>0)
end
local function different(a,b)
    return A.safe(a) and A.safe(b) and a~=nil and b~=nil and a~=b
end
function A.forecastEvent(event,guid,id)
    if event=="UNIT_SPELLCAST_START" or event=="UNIT_SPELLCAST_DELAYED" then
        cast={guid=guid,id=id,at=GetTime()}
        ended=nil
        report.cost="Cast started, waiting for power data"
    elseif event=="PLAYER_ENTERING_WORLD" or event=="UNIT_SPELLCAST_CHANNEL_START" then
        cast=nil ended=GetTime()
    elseif cast and different(guid,cast.guid) then
        return -- Late completion of the previous cast.
    elseif event=="UNIT_SPELLCAST_STOP" or event=="UNIT_SPELLCAST_INTERRUPTED"
        or event=="UNIT_SPELLCAST_FAILED" or event=="UNIT_SPELLCAST_SUCCEEDED" then
        cast=nil ended=GetTime()
    end
end
function A.forecastCasting() return cast~=nil end
function A.forecastStatus()
    return "Cast preview • "..report.cost.." | Healing • "..report.heal
end
local function spellCost(id,power)
    local ok,list=pcall(C_Spell.GetSpellPowerCost,id)
    if not ok or not A.safe(list) or type(list)~="table" then return nil,"cost unavailable" end
    for _,e in pairs(list) do
        if A.safe(e) and type(e)=="table" and A.good(e.type)==power
            and (A.good(e.hasRequiredAura)==true or (A.safe(e.requiredAuraID) and
                (not e.requiredAuraID or e.requiredAuraID==0))) then
            if not A.safe(e.cost) or number(e.cost) then return e.cost end
        end
    end
    return nil,"no matching power cost"
end
local function cost(power)
    if not C_Spell or not C_Spell.GetSpellPowerCost then return nil,"cost API unavailable" end
    if ended and GetTime()-ended<.30 then return end
    local name,id
    if UnitCastingInfo then
        local ok,n,_,_,_,_,_,_,_,sid=pcall(UnitCastingInfo,"player")
        if ok then name=n id=sid end
    end
    -- A bare cast event remains authoritative even when casting info is
    -- restricted. Clear it on STOP, or time it out if an event was lost.
    if cast and GetTime()-cast.at>12 and A.safe(name) and not name and not idOK(id) then cast=nil end
    -- The start event can precede the first readable casting-info frame.
    -- Prefer the exact rank from the event. Forward an opaque spell ID
    -- directly to the spell API, without inspecting it or guessing a rank.
    local source,why
    if cast and idOK(cast.id) then
        local amount,err=spellCost(cast.id,power)
        if not A.safe(amount) or amount~=nil then return amount,"event" end
        source,why="event",err
    end
    if idOK(id) then
        local amount,err=spellCost(id,power)
        if not A.safe(amount) or amount~=nil then return amount,"cast" end
        source,why="cast",err
    end
    if cast or source then return nil,why or "no usable spell ID" end
end
local function incoming(unit)
    if UnitGetIncomingHeals then
        local ok,x=pcall(UnitGetIncomingHeals,unit)
        if ok and (not A.safe(x) or (number(x) and x>0)) then return x,"heal API" end
    end
    if CreateUnitHealPredictionCalculator and UnitGetDetailedHealPrediction then
        calculator=calculator or CreateUnitHealPredictionCalculator()
        if calculator.Reset then calculator:Reset() end
        UnitGetDetailedHealPrediction(unit,nil,calculator)
        local value=calculator:GetIncomingHeals()
        return value,"calculator"
    end
end
local function amountFor(unit,power,m)
    if A.demo then return m*(power==nil and .12 or .1),"demo" end
    if power==nil then return incoming(unit) end
    if number(power) then return cost(power) end
end
local function range(power,v,m,amount)
    if not number(v) or not number(m) or not number(amount) or amount<=0 or m<=0 or v>m then return end
    if power==nil then
        if v<m then return v/m,math.min(1,(v+amount)/m) end
    elseif v>0 then return math.max(0,(v-amount)/m),v/m end
end
function A.forecastRange(unit,power,v,m)
    return range(power,v,m,amountFor(unit,power,m))
end
local function makeBand(bar,spend,horizontal)
    local clip=CreateFrame("Frame",nil,bar)
    clip:Hide()
    clip:SetAllPoints(bar)
    clip:EnableMouse(false)
    clip:SetFrameLevel(bar:GetFrameLevel()+2)
    clip:SetClipsChildren(true)
    -- This second bar is one full track long, but starts at the end
    -- of the actual fill. Its value is the cost/heal alone, never HP+heal.
    local b=CreateFrame("StatusBar",nil,clip)
    b:EnableMouse(false)
    b:SetOrientation(horizontal and "HORIZONTAL" or "VERTICAL")
    b:SetReverseFill(spend)
    b:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
    if spend then b:SetStatusBarColor(.012,.035,.105,.84)
    else b:SetStatusBarColor(.39,1,.82,.78) end
    local fill=bar:GetStatusBarTexture()
    if horizontal then b:SetPoint("LEFT",fill,"RIGHT",0,0)
    elseif spend then b:SetPoint("TOP",fill,"TOP",0,0)
    else b:SetPoint("BOTTOM",fill,"TOP",0,0) end
    local tex=b:GetStatusBarTexture()
    if bar.mask or bar.partyMask then
        -- Keep the mask stationary even though the prediction moves.
        local mask=b:CreateMaskTexture()
        mask:SetAllPoints(bar)
        clip.art=bar.partyMask and "PartyBladeMask" or "Arc"..bar.side..bar.lastT
        mask:SetTexture(A.path..clip.art..".tga","CLAMPTOBLACKADDITIVE","CLAMPTOBLACKADDITIVE")
        tex:AddMaskTexture(mask)
        clip.mask=mask
    end
    if spend then
        local edge=b:CreateTexture(nil,"OVERLAY")
        edge:SetColorTexture(.68,.91,1,.94)
        edge:SetPoint("BOTTOMLEFT",tex,"BOTTOMLEFT",0,0)
        edge:SetPoint("BOTTOMRIGHT",tex,"BOTTOMRIGHT",0,0)
        edge:SetHeight(1.6)
        if clip.mask then edge:AddMaskTexture(clip.mask) end
        clip.edge=edge
    end
    clip.band=b
    return clip
end
local function prepare(bar,power,horizontal)
    if bar.forecastBand or bar.forecastFailed then return end
    local ok,layer=pcall(makeBand,bar,power~=nil,horizontal)
    if ok then bar.forecastBand=layer else bar.forecastFailed=true end
end
-- Fallback for clients rejecting the native fill anchor. Only public
-- values can be used for explicit screen positions.
local function fallback(bar,power,v,m,amount,horizontal)
    local lo,hi=range(power,v,m,amount)
    if not lo then return false end
    local t=bar.forecastFallback
    if not t then
        t=bar:CreateTexture(nil,"OVERLAY",nil,7)
        t:Hide()
        local mask=bar.mask or bar.partyMask
        if mask then t:AddMaskTexture(mask) end
        bar.forecastFallback=t
    end
    t:ClearAllPoints()
    if horizontal then
        local w=bar:GetWidth()
        t:SetPoint("TOPLEFT",bar,"TOPLEFT",w*lo,0)
        t:SetPoint("BOTTOMRIGHT",bar,"BOTTOMLEFT",w*hi,0)
    else
        local h=bar:GetHeight()
        t:SetPoint("BOTTOMLEFT",bar,"BOTTOMLEFT",0,h*lo)
        t:SetPoint("TOPRIGHT",bar,"BOTTOMRIGHT",0,h*hi)
    end
    if power==nil then t:SetColorTexture(.39,1,.82,.78)
    else t:SetColorTexture(.012,.035,.105,.84) end
    t:Show()
    return true
end
local function paint(bar,unit,power,v,m,horizontal)
    if A.safe(m) and (not number(m) or m<=0) then return end
    prepare(bar,power,horizontal)
    local amount,source=amountFor(unit,power,m)
    local kind=power==nil and "heal" or "cost"
    if A.safe(amount) and (not number(amount) or amount<=0) then
        if power~=nil and source and not A.demo then
            report.cost=number(amount) and "Free cast" or source
        end
        return
    end
    if number(v) and number(m) and (power==nil and v>=m or power~=nil and v==0) then return end
    local clip=bar.forecastBand
    if not clip then
        local drawn=fallback(bar,power,v,m,amount,horizontal)
        if unit=="player" then report[kind]=drawn and "public fallback" or "anchor unavailable" end
        return drawn
    end
    if clip.mask then
        local path=bar.partyMask and "PartyBladeMask" or "Arc"..bar.side..bar.lastT
        if clip.art~=path then
            clip.mask:SetTexture(A.path..path..".tga","CLAMPTOBLACKADDITIVE","CLAMPTOBLACKADDITIVE")
            clip.art=path
        end
    end
    local b=clip.band
    b:SetSize(bar:GetWidth(),bar:GetHeight())
    b:SetMinMaxValues(0,m)
    b:SetValue(amount)
    if clip.edge then clip.edge:SetShown(number(amount)) end
    clip:Show()
    if not A.demo and unit=="player" then
        report[kind]=source.." • "..(number(amount) and tostring(amount) or "native value").." • band submitted"
    end
    return true
end
function A.forecast(bar,unit,power,v,m,horizontal)
    local ok,err=pcall(paint,bar,unit,power,v,m,horizontal)
    if not ok then
        if bar.forecastBand then bar.forecastBand:Hide() end
        local retry,drawn=pcall(function()
            return fallback(bar,power,v,m,amountFor(unit,power,m),horizontal)
        end)
        report[power==nil and "heal" or "cost"]=retry and drawn and "public fallback" or "preview rejected"
        A.errors=A.errors or {}
        A.errors.Forecast=A.safe(err) and tostring(err) or "restricted"
        if retry and drawn then return end
    elseif err and bar.forecastBand and bar.forecastFallback then
        bar.forecastFallback:Hide()
    end
    if not ok or not err then
        if bar.forecastBand then bar.forecastBand:Hide() end
        if bar.forecastFallback then bar.forecastFallback:Hide() end
    end
end
