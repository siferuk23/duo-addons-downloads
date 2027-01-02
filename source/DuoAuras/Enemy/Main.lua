-- Timed personal debuffs on real unit tokens. No combat log required.
local _,B=...
local M=B
if B.isAuraBundle then M=B.enemy if not M then return end end
if not B.isAuraBundle then DuoDots=M end
local events=CreateFrame("Frame")
local pane=CreateFrame("Frame",nil,UIParent)
pane:SetSize(230,24) pane:SetClampedToScreen(true) pane:SetMovable(true)
local spells,aliases,canonical,keyFor=M.dotSpells,M.spellAliases,M.canonical,M.keyFor
local d,units,seen=nil,{},{}
M.confirmedOnly=true
local recent,known,stats={},{},{}
local priority={counter=1}
local seq,elapsed=0,0
local function safe(v)
    if not (issecretvalue and issecretvalue(v)) then return v end
    return nil
end
-- One movable enemy ledger. Individual effect categories retain toggles
-- (and separate coloured icon borders), not separate movable panels.
local panels={}
local dragging
local function moving() return d and (d.move or M.hudMode=="move") or false end
local function previewing() return moving() or M.hudMode=="test" end
pane:SetFrameStrata("MEDIUM")
pane:RegisterForDrag("LeftButton")
local section={frame=pane,key="damage",rows={},label="ENEMY TIMERS"}
panels[1]=section panels.damage=section
M.panels=panels
local grip=CreateFrame("Frame",nil,pane)
grip:SetSize(126,21) grip:SetPoint("BOTTOMLEFT",pane,"TOPLEFT",0,4)
local bg=grip:CreateTexture(nil,"BACKGROUND") bg:SetAllPoints(grip)
bg:SetColorTexture(.035,.065,.08,.95)
local title=grip:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
title:SetPoint("CENTER",grip,"CENTER") title:SetTextColor(.35,1,.85)
title:SetText("Move enemy timers")
grip:RegisterForDrag("LeftButton") grip:EnableMouse(false) grip:Hide()
local function startDrag()
    if moving() and not dragging then dragging=pane pane:StartMoving() end
end
local function stopDrag()
    if dragging~=pane then return end
    pane:StopMovingOrSizing() dragging=nil
    local cx,cy=UIParent:GetCenter()
    local x,y=pane:GetCenter(),pane:GetTop()
    if x and y and cx and cy then d.x=x-cx d.y=y-cy end
    section.anchor=nil
end
pane:SetScript("OnDragStart",startDrag)
pane:SetScript("OnDragStop",stopDrag)
grip:SetScript("OnDragStart",startDrag)
grip:SetScript("OnDragStop",stopDrag)
section.grip=grip
local C=M.compactLayout
local iconSize=22
local function rowWidth() return C.width(iconSize) end
local sectionGap=C.gap
local function lane(d,width)
    -- Keep the default icon start at the R15 position, clear of the shield.
    -- A manually dragged tracker keeps its saved centre.
    local x,y=d.x or (328+width/2),d.y or 82
    if UIParent.GetWidth then
        local w=safe(UIParent:GetWidth())
        if type(w)=="number" then
            local edge=math.max(0,(w-width)/2-4)
            x=math.max(-edge,math.min(edge,x))
        end
    end
    local col={id=1,x=x,y=y}
    return {damage=col,control=col,debuffs=col}
end
M.layoutColumns=lane
local groupColors={damage={.27,.86,.76},control={1,.72,.30},debuffs={.74,.54,.98}}
local groupOrder={damage=1,control=2,debuffs=3}
local function row(i)
    if section.rows[i] then return section.rows[i] end
    local f=CreateFrame("Frame",nil,pane)
    section.rows[i]=f
    f:EnableMouse(false)
    f.header=C.header(f,rowWidth())
    f.icons={}
    return f
end
local function icon(f,i)
    if f.icons[i] then return f.icons[i] end
    local a=CreateFrame("Frame",nil,f)
    a:SetSize(iconSize,iconSize+C.footer)
    a:SetPoint("TOPLEFT",f,"TOPLEFT",((i-1)%C.columns)*(iconSize+C.spacing),-C.heading-math.floor((i-1)/C.columns)*(iconSize+C.footer+3))
    a.edge=a:CreateTexture(nil,"BACKGROUND") a.edge:SetPoint("TOPLEFT",a,"TOPLEFT",0,0) a.edge:SetSize(iconSize,iconSize)
    a.img=a:CreateTexture(nil,"ARTWORK")
    a.img:SetPoint("TOPLEFT",a,"TOPLEFT",1,-1) a.img:SetSize(iconSize-2,iconSize-2)
    a.img:SetTexCoord(.035,.965,.035,.965)
    a.time=a:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    a.time:SetPoint("TOP",a,"TOP",0,-iconSize-4)
    a.lineBack=a:CreateTexture(nil,"BACKGROUND") a.lineBack:SetPoint("TOPLEFT",a,"TOPLEFT",0,-iconSize-1) a.lineBack:SetSize(iconSize,3) a.lineBack:SetColorTexture(.16,.2,.24,.95)
    a.line=a:CreateTexture(nil,"ARTWORK") a.line:SetPoint("TOPLEFT",a,"TOPLEFT",0,-iconSize-1) a.line:SetSize(iconSize,3)
    if a.time.SetFont and STANDARD_TEXT_FONT then a.time:SetFont(STANDARD_TEXT_FONT,math.max(10,math.min(14,math.floor(iconSize*.58))),"OUTLINE") end
    a.time:SetTextColor(1,1,1)
    if a.SetMouseMotionEnabled and a.SetMouseClickEnabled then
        a:SetMouseMotionEnabled(true) a:SetMouseClickEnabled(false)
    end
    a:SetScript("OnEnter",function(self)
        if previewing() or not self.effect or not GameTooltip then return end
        local v=self.effect
        GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
        if v.spellID and GameTooltip.SetSpellByID then
            local ok=pcall(GameTooltip.SetSpellByID,GameTooltip,v.spellID)
            if not ok then GameTooltip:SetText(v.name) end
        else GameTooltip:SetText(v.name) end
        GameTooltip:AddLine(v.mob..(v.untimed and " • active" or (" • "..math.max(0,math.ceil(v.finish-GetTime())).."s remaining")),.75,.91,.88)
        GameTooltip:Show()
    end)
    local function leave(self) if GameTooltip and GameTooltip:IsOwned(self) then GameTooltip:Hide() end end
    a:SetScript("OnLeave",leave) a:SetScript("OnHide",leave)
    f.icons[i]=a
    return a
end
local function paint(f,g,main,hovered,focus,now)
    local t=g.g==main and not d.noTarget
    local h=g.g==hovered and not d.noHover
    local c=g.g==focus and not d.noFocus
    local id=not d.noIds and seen[g.g] and seen[g.g].serial
    C.paint(f.header,g.mob,id,t,h,c,g.estimate)
    for i,v in ipairs(g.effects) do
        local a=icon(f,i)
        a.effect=v
        a.img:SetTexture(v.icon or 134400)
        local left=v.finish-now
        local warning=not v.untimed and d.flash>0 and left<=d.flash
        local color=warning and {1,.37,.18} or groupColors[v.group]
        a.edge:SetColorTexture(color[1],color[2],color[3],.88)
        local timed=not v.untimed and type(v.duration)=="number" and v.duration>0
        a.line:SetShown(timed) a.lineBack:SetShown(timed)
        if timed then a.line:SetWidth(math.max(.01,iconSize*math.min(1,math.max(0,left/v.duration)))) a.line:SetColorTexture(color[1],color[2],color[3],1) end
        a.time:SetTextColor(warning and 1 or 1,warning and .57 or 1,warning and .32 or 1)
        a.time:SetText(v.untimed and "" or left>=60 and math.ceil(left/60).."m" or tostring(math.max(1,math.ceil(left))).."s")
        a:Show()
    end
    for i=#g.effects+1,#f.icons do f.icons[i].effect=nil f.icons[i]:Hide() end
    f:Show()
end
-- Give identical names small numbers in discovery order. Keep them stable
-- until each enemy's last tracked timer is gone, even after a target swap.
local function numberTwins(list)
    local names={}
    for _,v in ipairs(list) do
        local group=names[v.mob]
        if not group then group={count=0,used={}} names[v.mob]=group end
        if not group[v.g] then
            group[v.g]=true group.count=group.count+1
            local id=seen[v.g].serial
            if id then group.used[id]=true end
        end
    end
    for _,v in ipairs(list) do
        local group,e=names[v.mob],seen[v.g]
        if group.count>1 and not e.serial then
            local n=1
            while group.used[n] do n=n+1 end
            e.serial=n group.used[n]=true
        end
    end
end
local function target(u)
    if not safe(UnitExists(u)) then return end
    local g=safe(UnitGUID(u))
    -- Unit tokens can still be queried even when enemy GUIDs are hidden.
    -- No token ever carries an effect forward from an earlier scan.
    if not g then
        g="@"..u
        if UnitIsUnit then
            for _,key in ipairs({"target","mouseover","focus"}) do
                if key==u then break end
                if safe(UnitIsUnit(u,key)) then g=safe(UnitGUID(key)) or "@"..key break end
            end
        end
    end
    if safe(UnitIsDeadOrGhost(u)) then seen[g]=nil return end
    if safe(UnitCanAttack("player",u)) then return g,safe(UnitName(u)) or "Enemy" end
end
local function put(g,mob,name,finish,duration,icon,count,instance,group,untimed,spellID)
    name=canonical(name)
    if d.hide[name:lower()] then return end
    if not seen[g] then seq=seq+1 seen[g]={order=seq,data={}} end
    local e=seen[g]
    e.data[name]={group=group or "damage",untimed=untimed,mob=mob,name=name,finish=finish,duration=duration,icon=icon,count=count,instance=instance,spellID=spellID,g=g,order=e.order}
end
-- The client may allow direct lookups even when it blocks enumeration.
-- A cast supplies a lookup key only. Every row needs a current aura.
local function remember(id,name,now)
    if type(id)=="number" and id>0 then
        recent[id]={name=name,untilTime=now+90}
    end
end
-- Resolve the current ranks once, including DoTs already active on reload.
local function rebuild()
    known={}
    local class=UnitClass and select(2,UnitClass("player"))
    if not class then return end
    local classDots=M.dotClasses[class] or {}
    local utility=M.classUtility and M.classUtility[class] or {}
    -- Know the actual ranks and triggered auras even if the spellbook
    -- only returns the talent or cannot answer during combat.
    for id,name in pairs(M.rankNames) do
        if classDots[name]~=nil or utility[name] then known[id]=name end
    end
    if not (C_Spell and C_Spell.GetSpellInfo) then return end
    local function add(name)
        local ok,info=pcall(C_Spell.GetSpellInfo,name)
        if not ok or type(safe(info))~="table" then return end
        local id=safe(info.spellID) or safe(info.spellId)
        if type(id)=="number" and id>0 then known[id]=canonical(name,id) end
    end
    for name in pairs(classDots) do add(name) end
    for name in pairs(utility) do add(name) end
    for n in pairs(d.add) do add(d.customNames[n] or n) end
end
local function query(fn,...)
    local ok,value=pcall(fn,...)
    if not ok then stats.errors=stats.errors+1 return nil,false end
    if issecretvalue and issecretvalue(value) then stats.hidden=stats.hidden+1 return nil,false end
    return value,true
end
local function scan(u,g,mob,now,confirmed)
    local api=C_UnitAuras
    if not api then return end
    stats.units=stats.units+1
    local actual={}
    local filter="HARMFUL|PLAYER"
    local function consume(a,i,filtered,byID)
        if type(safe(a))~="table" then return end
        local source=safe(a.sourceUnit)
        local harmful=safe(a.isHarmful)
        if harmful==false then return end
        -- isFromPlayerOrPlayerPet is a broad origin classification,
        -- not proof that the caster is me. Require a readable source
        -- even when the client returned a PLAYER-filtered result.
        local mine=source=="player" or source=="pet" or source=="vehicle"
        if not mine and type(source)=="string" and UnitIsUnit then
            for _,token in ipairs({"player","pet","vehicle"}) do
                local exists=UnitExists and safe(UnitExists(token))
                if exists then
                    local ok,same=pcall(UnitIsUnit,source,token)
                    if ok and safe(same)==true then mine=true break end
                end
            end
        end
        if not mine then
            stats.rejected=(stats.rejected or 0)+1
            return
        end
        if byID and harmful~=true then return end
        local id=safe(a.spellId) or safe(a.spellID)
        if byID and id and id~=byID then return end
        id=id or byID
        local name=canonical(safe(a.name),id)
        if type(name)~="string" or name=="" or actual[name] then return end
        local finish=safe(a.expirationTime)
        local untimed=type(finish)~="number" or finish==0
        if untimed then finish=math.huge elseif finish<=now then return end
        local instance=safe(a.auraInstanceID)
        local group=M.section(name,id,u,instance,i,filtered and filter or "HARMFUL",now)
        if d.add[name:lower()] and not M.auraGroups[name] then group="damage" end
        actual[name]=true
        remember(id,name,now)
        stats.found=stats.found+1
        if u=="target" then stats.target=stats.target+1 end
        if d.only and group~="damage" or d.hide[name:lower()] then return end
        local duration=safe(a.duration)
        put(g,mob,name,finish,type(duration)=="number" and duration>0 and duration or finish-now,
            safe(a.icon),safe(a.applications),instance,group,untimed,id)
        seen[g].data[name].unit=u
        confirmed[seen[g].data[name]]=true
    end
    local function readList(f)
        if api.GetAuraDataByIndex then
            for i=1,255 do
                local a,ok=query(api.GetAuraDataByIndex,u,i,f)
                if not a then return ok end
                consume(a,i,f==filter)
            end
        elseif api.GetUnitAuras then
            local all=query(api.GetUnitAuras,u,f,255)
            if type(all)=="table" then
                for _,a in ipairs(all) do consume(a,nil,f==filter) end
                return true
            end
        end
        return false
    end
    local readable=false
    if not stats.restricted then
        readable=readList(filter)
        if not next(actual) and api.GetAuraDataByIndex then readList("HARMFUL") end
    end
    local tried={}
    local function named(n)
        if n and not tried[n] and not actual[canonical(n)] and api.GetAuraDataBySpellName then
            tried[n]=true
            local a=query(api.GetAuraDataBySpellName,u,n,filter)
            if a then consume(a,nil,true) end
        end
    end
    local function probe(id,name)
        if actual[name] then return end
        if api.GetUnitAuraBySpellID then
            stats.probes=stats.probes+1
            local a=query(api.GetUnitAuraBySpellID,u,id)
            if a then consume(a,nil,false,id) end
        end
        if not readable or u=="target" then named(name) end
    end
    for id,hint in pairs(recent) do probe(id,hint.name) end
    if not readable or (u=="target" and not next(actual)) then
        for id,n in pairs(known) do if not recent[id] then probe(id,n) end end
    end
    if not readable then
        local class=UnitClass and select(2,UnitClass("player"))
        for n in pairs(M.dotClasses[class] or (not class and spells or {})) do named(n) end
        if not d.only and not class then for n in pairs(M.auraGroups) do named(n) end end
        for n in pairs(d.add) do named(d.customNames[n] or n) end
    end
end
-- Preview and real effects share this exact frame and layout. No separate
-- HUD-only fake tracker, and no position jump when the drag tab disappears.
local function render(mobs,main,hovered,focus,now,native)
    local offsets={}
    local width=rowWidth()
    local laneWidth=(native or previewing()) and M.nativeWidth and math.max(width,M.nativeWidth()) or width
    local columns=lane(d,laneWidth)
    local col=columns.damage
    local y=0
    local unlocked=moving()
    pane:SetClampedToScreen(unlocked)
    pane:SetFrameStrata(unlocked and "HIGH" or "MEDIUM")
    pane:SetWidth(laneWidth)
    grip:SetShown(unlocked) grip:EnableMouse(unlocked)
    if not dragging then
        if section.anchor~=col.x or section.top~=col.y then
            pane:ClearAllPoints() pane:SetPoint("TOP",UIParent,"CENTER",col.x,col.y)
            section.anchor=col.x section.top=col.y
        end
    end
    for i,g in ipairs(mobs) do
        local f=row(i)
        local height=C.heading+math.max(1,math.ceil(#g.effects/C.columns))*(iconSize+C.footer+3)-3
        f:SetSize(width,height)
        if f.y~=y then f:ClearAllPoints() f:SetPoint("TOPLEFT",pane,"TOPLEFT",0,-y) f.y=y end
        paint(f,g,main,hovered,focus,now)
        y=y+height+sectionGap
    end
    for i=#mobs+1,#section.rows do section.rows[i]:Hide() end
    pane:SetHeight(math.max(y,24))
    pane:EnableMouse(unlocked)
    pane:SetShown(#mobs>0 or unlocked)
    if #mobs>0 then offsets[col.id]=y end
    if M.nativePlace then M.nativePlace(offsets,columns) end
end
local examples={
 DRUID={{"Rake","damage"},{"Moonfire","damage"},{"Faerie Fire","debuffs"}},
 WARRIOR={{"Rend","damage"},{"Thunder Clap","debuffs"},{"Demoralizing Shout","debuffs"}},
 ROGUE={{"Garrote","damage"},{"Rupture","damage"},{"Kidney Shot","control"}},
 WARLOCK={{"Corruption","damage"},{"Curse of Agony","damage"},{"Fear","control"}},
 MAGE={{"Pyroblast","damage"},{"Frost Nova","control"},{"Polymorph","control"}},
 PRIEST={{"Shadow Word: Pain","damage"},{"Devouring Plague","damage"},{"Psychic Scream","control"}},
 PALADIN={{"Judgement of Justice","debuffs"},{"Hammer of Justice","control"},{"Repentance","control"}},
 SHAMAN={{"Flame Shock","damage"},{"Frost Shock","debuffs"},{"Earthbind","debuffs"}},
 HUNTER={{"Serpent Sting","damage"},{"Hunter's Mark","debuffs"},{"Freezing Trap","control"}},
}
local function preview(now)
    local class=UnitClass and safe(select(2,UnitClass("player")))
    local sample=examples[class] or examples.DRUID
    local mobs={{g="preview1",mob="Current target",effects={}},{g="preview2",mob="Second enemy",effects={}}}
    for i,v in ipairs(sample) do
        if not d.disabled[v[2]] and (not d.only or v[2]=="damage") then
            local icon=134400
            if C_Spell and C_Spell.GetSpellInfo then
                local ok,info=pcall(C_Spell.GetSpellInfo,v[1])
                if ok and type(safe(info))=="table" then icon=safe(info.iconID) or safe(info.icon) or icon end
            end
            local list=mobs[i==3 and 2 or 1].effects
            list[#list+1]={name=v[1],group=v[2],icon=icon,finish=now+({6,11,8})[i],duration=12}
        end
    end
    for i=#mobs,1,-1 do if #mobs[i].effects==0 then table.remove(mobs,i) end end
    render(mobs,"preview1",nil,nil,now,false)
end
local function update()
    if d.off then
        if M.nativePlace then M.nativePlace({},{}) end
        for _,p in ipairs(panels) do p.frame:Hide() end
        return
    end
    local now=GetTime()
    if previewing() then
        -- Engine containers must be hidden before any mock rows are shown.
        if M.nativePlace then M.nativePlace({},{}) end
        preview(now)
        return
    end
    stats={units=0,found=0,target=0,errors=0,hidden=0,probes=0,restricted=false}
    if C_Secrets and C_Secrets.ShouldAurasBeSecret then
        stats.restricted=safe(query(C_Secrets.ShouldAurasBeSecret))==true
    end
    for id,hint in pairs(recent) do if hint.untilTime<now then recent[id]=nil end end
    local main=target("target")
    -- The local caster can be verified directly when aura data is public.
    -- During combat use the game's own native PLAYER filter. Never use
    -- casts, flags alone or spell IDs as a substitute for caster identity.
    local locked=InCombatLockdown and safe(InCombatLockdown())==true
    if M.nativeSetMode then M.nativeSetMode(stats.restricted or locked or not (C_Secrets and C_Secrets.ShouldAurasBeSecret)) end
    local native=M.nativeActive and M.nativeActive()
    if native and M.syncPlates then M.syncPlates(units,priority) end
    local done,confirmed={},{}
    local function take(u)
        local g,mob=target(u)
        if native and (u=="target" or (main and g==main) or (M.usesPlate and M.usesPlate(u))) then return end
        if g and not done[g] then
            local ok,err=pcall(scan,u,g,mob,now,confirmed)
            if not ok then M.lastError=safe(err) or "Restricted scan" end
            done[g]=ok
        end
    end
    take("target")
    local hovered=target("mouseover")
    local focus=target("focus")
    take("mouseover") take("focus")
    for u in pairs(units) do pcall(take,u) end
    local list={}
    for g,e in pairs(seen) do
        for k,v in pairs(e.data) do
            if not confirmed[v] or v.finish<=now or d.hide[k:lower()] then
                e.data[k]=nil
            elseif not d.disabled[v.group] and (not d.only or v.group=="damage") then list[#list+1]=v end
        end
        if not next(e.data) then seen[g]=nil end
    end
    if not d.noIds then
        table.sort(list,function(a,b) return a.order<b.order end)
        numberTwins(list)
    end
    -- Group all enabled effects for the same unit, then sort the icons
    -- by category and name rather than time remaining (no timer shuffle).
    table.sort(list,function(a,b)
        if a.g~=b.g then return a.order<b.order end
        if a.group~=b.group then return groupOrder[a.group]<groupOrder[b.group] end
        return a.name<b.name
    end)
    local mobs,byUnit={},{}
    for _,v in ipairs(list) do
        local g=byUnit[v.g]
        if not g then
            g={g=v.g,mob=v.mob,effects={},counts={}}
            byUnit[v.g]=g mobs[#mobs+1]=g
        end
        local n=g.counts[v.group] or 0
        if n<(d.rows or 14) then
            g.effects[#g.effects+1]=v g.counts[v.group]=n+1
        end
    end
    if not d.noPrediction and M.prediction then
        for _,g in ipairs(mobs) do
            local unit=g.effects[1] and g.effects[1].unit
            if unit then g.estimate=M.predictionText(M.prediction(unit,g.effects,now)) end
        end
    end
    render(mobs,main,hovered,focus,now,native)
end

local function command(s)
    local cmd,arg=s:lower():match("^(%S*)%s*(.-)%s*$")
    local flag=({hover="noHover",focus="noFocus",target="noTarget",ids="noIds"})[cmd]
    if cmd=="native" and (arg=="on" or arg=="off") then
        d.nativeOff=arg=="off"
        update()
        print("Duo Auras enemy tracker target display",M.nativeStatus and M.nativeStatus() or "unavailable")
        return
    elseif cmd=="debug" then
        if d.off then print("Duo Auras 1.0.0 disabled. Use /duoauras enemy on.") return end
        update()
        local class=UnitClass and select(2,UnitClass("player")) or "unknown"
        print("Duo Auras 1.0.0 | "..(safe(class) or "unknown").." | native target",M.nativeStatus and M.nativeStatus() or "unavailable")
        print("Damage",not d.disabled.damage and "on" or "off","| Control",not d.only and not d.disabled.control and "on" or "off","| Debuffs",not d.only and not d.disabled.debuffs and "on" or "off")
        if M.compactError then print("Compact fallback:",M.compactError) end
        print("Native duration strip",M.durationBarBound and "bound" or M.durationBarUnsupported and "unavailable" or "not initialized")
        print("Other scans",stats.restricted and "restricted" or "normal","| enemies",stats.units,"| effects",stats.found,"| failed calls",stats.errors,"| rejected caster",stats.rejected or 0)
        if M.lastError then print("Last error",M.lastError) end
        return
    elseif cmd=="damage" or cmd=="control" or cmd=="debuffs" then
        if arg=="on" then d.disabled[cmd]=nil
        elseif arg=="off" then d.disabled[cmd]=true
        elseif arg=="" then d.disabled[cmd]=not d.disabled[cmd] else return end
        if d.only and cmd~="damage" and not d.disabled[cmd] then
            d.disabled[cmd=="control" and "debuffs" or "control"]=true d.only=false
        end
        if M.nativeOptions then M.nativeOptions() end
        update() return
    elseif flag then
        if arg=="off" then d[flag]=true elseif arg=="on" then d[flag]=false elseif arg=="" then d[flag]=not d[flag] else return end
        update() return
    elseif cmd=="prediction" then
        if arg=="on" or arg=="off" then d.noPrediction=arg=="off" else d.noPrediction=not d.noPrediction end
        print("Duo Auras enemy tracker: likely-lethal estimate",d.noPrediction and "off" or "on (public data only)")
    elseif cmd=="style" then
        print("Duo Auras enemy tracker uses the compact enemy layout. /duoauras enemy size 16-32 adjusts icons after reload.")
        return
    elseif cmd=="size" then
        local n=tonumber(arg)
        if not n then print("Duo Auras enemy tracker icon size:",d.iconSize," | /duoauras enemy size 16-32") return end
        d.iconSize=math.max(16,math.min(32,math.floor(n)))
        print("Duo Auras enemy tracker: icon size saved. Type /reload outside combat to apply it.")
        return
    elseif cmd=="flash" then
        d.flash=arg=="off" and 0 or math.min(10,math.max(0,tonumber(arg) or 3))
        print("Duo Auras enemy tracker warning",d.flash==0 and "off" or d.flash.."s","| /reload applies native text colour")
        return
    elseif cmd=="move" then
        if M.hudMode=="move" then print("Duo Auras enemy tracker: finish shared layout with /duohud lock.") return end
        if dragging then stopDrag() end
        d.move=not d.move
    elseif cmd=="off" or cmd=="on" then d.off=cmd=="off"
    elseif cmd=="reset" then if dragging then stopDrag() end d.x=nil d.y=nil d.locations={}
    elseif cmd=="rows" then d.rows=math.min(40,math.max(1,math.floor(tonumber(arg) or 14)))
    elseif cmd=="only" then d.only=not d.only
    elseif cmd=="estimate" then
        print("Duo Auras enemy tracker uses confirmed effects only. Cast estimates are disabled.")
        return
    elseif cmd=="hide" or cmd=="show" then d.hide[keyFor(arg)]=cmd=="hide" or nil
    elseif cmd=="add" then
        local name=s:match("^%S+%s+(.+)")
        if name then
            name=name:gsub("%s+%d+$","")
            local key=keyFor(name:lower())
            d.add[key]=true d.customNames[key]=name d.hide[key]=nil
            rebuild()
        end
    else print("/duoauras enemy on, off, move, reset, rows 14, size 16-32, hover/target/focus/ids on/off, flash 3/off, damage/control/debuffs on/off, only, debug, hide/show NAME, add NAME") return end
    if M.nativeOptions and (cmd=="rows" or cmd=="hide" or cmd=="show" or cmd=="add" or cmd=="damage" or cmd=="control" or cmd=="debuffs" or cmd=="only") then M.nativeOptions() end
    if cmd=="off" or cmd=="only" or cmd=="add" then seen={} end
    update()
    print("Duo Auras enemy tracker",d.off and "off" or d.only and "damage effects" or "all timed debuffs","confirmed only")
end
M.command=command
function M.settingsData() return d end
function M.setHudMode(mode)
    if dragging then stopDrag() end
    M.hudMode=(mode=="move" or mode=="test") and mode or nil
    if d then
        d.move=false
        update()
    end
end
local function event(_,e,u,id,spell)
    if e=="PLAYER_LOGIN" then
        if M.saved then d=M.saved() else DuoDotsDB=DuoDotsDB or {hide={},add={}} d=DuoDotsDB end d.move=false
        d.hide=d.hide or {} d.add=d.add or {} d.customNames=d.customNames or {} d.flash=tonumber(d.flash) or 3
        for old,new in pairs(aliases) do
            for _,t in ipairs({d.hide,d.add}) do
                if t[old:lower()] then t[new:lower()]=t[old:lower()] t[old:lower()]=nil end
            end
        end
        d.disabled=d.disabled or {} d.locations=d.locations or {}
        d.iconSize=math.max(16,math.min(32,math.floor(tonumber(d.iconSize) or 22)))
        iconSize=d.iconSize
        C.flash=d.flash
        d.classic=false
        d.noEst=true d.confirmedDefault=true
        if M.nativeInit then M.nativeInit(d) end
        SLASH_DUODOTS1="/duodots" SlashCmdList.DUODOTS=command
        rebuild()
    elseif not d then return
    elseif e=="PLAYER_TARGET_CHANGED" or e=="UPDATE_MOUSEOVER_UNIT" or e=="PLAYER_FOCUS_CHANGED" then
        if e=="PLAYER_TARGET_CHANGED" then
            priority.counter=priority.counter+1
            if M.nativeRefresh then M.nativeRefresh() end
        end
        elapsed=.21
    elseif e=="UNIT_AURA" then
        if safe(u) and (u=="target" or u=="focus" or u=="mouseover" or units[u]) then
            elapsed=math.max(elapsed,.13)
        end
    elseif e=="PLAYER_REGEN_DISABLED" or e=="PLAYER_REGEN_ENABLED" then elapsed=.21
    elseif e=="SPELLS_CHANGED" then M.resetClassification() rebuild() if M.nativeOptions then M.nativeOptions() end
    elseif e=="PLAYER_ENTERING_WORLD" then
        units={} seen={} recent={} priority={counter=1} elapsed=.21
        if M.dropPlate then M.dropPlate() end
        for n=1,40 do
            local token="nameplate"..n
            if safe(UnitExists(token)) then units[token]=true end
        end
        if M.nativeRefresh then M.nativeRefresh() end
    elseif e=="NAME_PLATE_UNIT_ADDED" and safe(u) then
        if M.dropPlate then M.dropPlate(u) end
        units[u]=true priority[u]=nil elapsed=.21
    elseif e=="NAME_PLATE_UNIT_REMOVED" and safe(u) then
        if M.dropPlate then M.dropPlate(u) end
        units[u]=nil priority[u]=nil elapsed=.21
    elseif e=="UNIT_SPELLCAST_SUCCEEDED" and safe(u)=="player" and not d.off then
        local key=safe(spell)
        if type(key)~="number" then return end
        local info=C_Spell and C_Spell.GetSpellInfo and safe(C_Spell.GetSpellInfo(key))
        remember(key,canonical(info and safe(info.name),key),GetTime())
        elapsed=.21
    end
end
events:SetScript("OnEvent",function(...) local ok,err=pcall(event,...) if not ok then M.lastError=err end end)
events:SetScript("OnUpdate",function(_,dt)
    elapsed=elapsed+dt if d and elapsed>.2 then elapsed=0 local ok,err=pcall(update) if not ok then M.lastError=safe(err) or "Restricted update" for _,p in ipairs(panels) do p.frame:Hide() end if M.nativeSetMode and M.nativePlace then M.nativeSetMode(false) M.nativePlace({},{}) end end end
end)
for _,e in ipairs({"PLAYER_LOGIN","UNIT_AURA","SPELLS_CHANGED","PLAYER_ENTERING_WORLD","NAME_PLATE_UNIT_ADDED","NAME_PLATE_UNIT_REMOVED","UNIT_SPELLCAST_SUCCEEDED"}) do events:RegisterEvent(e) end

for _,e in ipairs({"PLAYER_TARGET_CHANGED","UPDATE_MOUSEOVER_UNIT","PLAYER_FOCUS_CHANGED","PLAYER_REGEN_DISABLED","PLAYER_REGEN_ENABLED"}) do pcall(events.RegisterEvent,events,e) end

