local _,M=...
DuoTalents=M
local R=M.route
local P=M.builds
-- These are optional utility suggestions, never automatic talent assignments.
local specs={
 WARRIOR={"arms","fury","protection"}, PALADIN={"holy","protection","retribution"},
 HUNTER={"beastmastery","marksmanship","survival","survivalmelee"},
 ROGUE={"assassination","combat","subtlety","ambush"}, PRIEST={"discipline","holy","shadow"},
 SHAMAN={"elemental","enhancement","restoration"}, MAGE={"arcane","fire","frost"},
 WARLOCK={"affliction","demonology","destruction"}, DRUID={"balance","feral","bear","restoration"}}
local labels={beastmastery="Beast Mastery",survivalmelee="Survival melee",feral="Feral cat",bear="Feral bear",ambush="Ambush (Sub)"}
local defaults={WARRIOR=1,PALADIN=3,HUNTER=1,ROGUE=2,PRIEST=3,SHAMAN=2,MAGE=3,WARLOCK=1,DRUID=2}
local utility={
 WARRIOR="Concussion Blow,Last Stand,Improved Shield Bash,Improved Thunder Clap",
 ROGUE="Improved Kick,Blade Flurry,Improved Sprint,Improved Gouge",
 PALADIN="Improved Righteous Fury,Holy Shield,Illumination,Holy Shock",
 HUNTER="Intimidation,Scatter Shot,Trueshot Aura,Deterrence",
 PRIEST="Improved Power Word: Shield,Meditation,Penance,Prayer of Mending",
 SHAMAN="Water Shield,Healing Focus,Mana Tide Totem,Nature's Swiftness",
 MAGE="Improved Blizzard,Arcane Concentration,Frost Channeling,Arcane Shielding",
 WARLOCK="Improved Health Funnel,Improved Imp,Demonic Embrace,Fel Domination",
 DRUID="Feral Charge,Thick Hide,Natural Reaction,Nature's Swiftness,Swiftmend"}
local modes={"Level PvE","Level PvP","Raid","Dungeon","PvP 60"}
local formats={"Point order","Char. levels","Ranks"}
local views={"Full route","Next only"}
local function specName(key) return labels[key] or (key:gsub("^%l",string.upper)) end
local d,class,cache,elapsed
local driver=CreateFrame("Frame")
local path="Interface\\AddOns\\DuoTalents\\"
local gold={1,.84,.54}
local ink={.045,.055,.073}
local bright={.94,.94,.91}
local mint={.47,.98,.83}
local soft={.70,.76,.81}
local function color(t,c) t:SetTextColor(c[1],c[2],c[3]) end
local function fill(t,c,a) t:SetVertexColor(c[1],c[2],c[3],a or 1) end
local function shape(f,layer,key,c,delta)
    local t=f:CreateTexture(nil,layer)
    t:SetTexture(path..key..".tga")
    if delta then t:SetPoint("TOPLEFT",delta,-delta) t:SetPoint("BOTTOMRIGHT",-delta,delta) end
    fill(t,c)
    return t
end
local function label(f,anchor,x,y,w,align,small)
    local t=f:CreateFontString(nil,"OVERLAY",small and "GameFontHighlightSmall" or "GameFontHighlight")
    t:SetPoint(anchor,f,anchor,x,y) t:SetWidth(w) t:SetWordWrap(false)
    t:SetJustifyH(align or "CENTER")
    return t
end
local panel=CreateFrame("Frame",nil,UIParent)
panel:SetSize(482,84) panel:SetClampedToScreen(true) panel:SetFrameStrata("DIALOG")
panel:SetMovable(true) panel:EnableMouse(true) panel:RegisterForDrag("LeftButton")
panel:Hide()
local function position()
    panel:ClearAllPoints()
    if d.x and d.y then panel:SetPoint("CENTER",UIParent,"CENTER",d.x,d.y)
    else panel:SetPoint("TOP",UIParent,"TOP",0,-6) end
end
panel:SetScript("OnDragStart",panel.StartMoving)
panel:SetScript("OnDragStop",function(self)
    self:StopMovingOrSizing()
    local x,y=self:GetCenter()
    if x and y then d.x=x-UIParent:GetWidth()/2 d.y=y-UIParent:GetHeight()/2 end
end)
shape(panel,"BACKGROUND","Band",{.40,.32,.22},0)
shape(panel,"BORDER","Band",ink,1)
local nextLine=label(panel,"BOTTOMLEFT",13,25,300,"LEFT")
local source=label(panel,"BOTTOMRIGHT",-13,25,157,"RIGHT",true)
local detail=label(panel,"BOTTOMLEFT",13,7,456,"LEFT",true)
color(detail,soft)
color(source,soft)
local dropdown=CreateFrame("Frame",nil,panel)
dropdown:SetFrameStrata("FULLSCREEN_DIALOG") dropdown:SetClampedToScreen(true)
dropdown:EnableMouse(true) dropdown:Hide()
shape(dropdown,"BACKGROUND","Band",{.42,.34,.22},0)
shape(dropdown,"BORDER","Band",ink,1)
local options,controls={},{}
local function dismiss() dropdown:Hide() end
panel:SetScript("OnHide",dismiss)
local function selectRow(self)
    local key=dropdown.field
    if key=="spec" or key=="mode" then cache=nil end
    if key=="view" then d.one=self.index==2 else d[key]=self.index end
    dismiss() elapsed=1
end
local function expand(b)
    if dropdown:IsShown() and dropdown.field==b.field then dismiss() return end
    dropdown.field=b.field
    local width=math.max(b:GetWidth(),142)
    local array=b.values
    dropdown:SetSize(width,10+#array*26)
    dropdown:ClearAllPoints()
    dropdown:SetPoint("TOPLEFT",b,"BOTTOMLEFT",0,-3)
    for i,s in ipairs(array) do
        local row=options[i]
        if not row then
            row=CreateFrame("Button",nil,dropdown)
            row.index=i row:SetPoint("TOPLEFT",5,-5-(i-1)*26)
            row:SetHeight(25)
            row.bg=shape(row,"BACKGROUND","Field",{.10,.21,.22},0)
            fill(shape(row,"HIGHLIGHT","Field",bright,0),bright,.11)
            row.title=label(row,"LEFT",9,0,120,"LEFT")
            row:SetScript("OnClick",selectRow)
            options[i]=row
        end
        row:SetWidth(width-10) row.title:SetWidth(width-26)
        row.title:SetText(s) row.bg:SetShown(i==b.choice)
        color(row.title,i==b.choice and mint or bright) row:Show()
    end
    for i=#array+1,#options do options[i]:Hide() end
    dropdown:Show()
end
local function control(x,w,key,values)
    local b=CreateFrame("Button",nil,panel)
    b.field=key b.values=values
    b:SetPoint("TOPLEFT",x,-7) b:SetSize(w,26)
    shape(b,"BACKGROUND","Field",{.105,.126,.155},0)
    fill(shape(b,"HIGHLIGHT","Field",gold,0),gold,.13)
    b.title=label(b,"LEFT",8,0,w-25,"LEFT",true)
    local arrow=shape(b,"ARTWORK","Caret",gold)
    arrow:SetSize(11,11) arrow:SetPoint("RIGHT",-7,0)
    b:SetScript("OnClick",expand)
    controls[#controls+1]=b
    return b
end
local choose=control(8,130,"spec",{})
local activity=control(143,104,"mode",modes)
local format=control(252,105,"fmt",formats)
local view=control(362,86,"view",views)
local close=CreateFrame("Button",nil,panel)
close:SetSize(24,24) close:SetPoint("TOPRIGHT",-6,-8)
local cross=shape(close,"ARTWORK","Close",soft)
cross:SetSize(14,14) cross:SetPoint("CENTER")
close:SetScript("OnClick",function() d.off=true panel:Hide() elapsed=1 end)
close:SetScript("OnEnter",function() fill(cross,gold) end)
close:SetScript("OnLeave",function() fill(cross,soft) end)
local function set(b,k)
    b.choice=k b.title:SetText(b.values[k])
end
local marks={}
local function clear(start)
    for i=start or 1,#marks do local b=marks[i] b:Hide() b:ClearAllPoints() b.anchor=nil end
end
local function badge(i,v,s,focus)
    local b=marks[i]
    if not b then
        b=CreateFrame("Frame",nil,panel)
        b:EnableMouse(false)
        b.edge=shape(b,"BACKGROUND","Chip",ink,0)
        b.back=shape(b,"BORDER","Chip",ink,1)
        b.line=label(b,"CENTER",0,0,54,nil,true)
        b.line:SetFont(STANDARD_TEXT_FONT,11,"")
        b.line:SetShadowOffset(0,0)
        marks[i]=b
    end
    -- Centre each label over the talent without occupying the click area.
    local w=math.min(57,math.max(30,12+6*#(s:gsub("–","-"))))
    b:SetSize(w,15)
    if b.anchor~=v.b then
        b:ClearAllPoints() b:SetPoint("BOTTOM",v.b,"TOP",0,1) b.anchor=v.b
    end
    b.line:SetWidth(w-4) b.line:SetText(s)
    if b.line:IsTruncated() then
        b:SetWidth(57) b.line:SetWidth(54)
        if b.line:IsTruncated() then b.line:SetText(R.short(s)) end
    end
    if focus then
        fill(b.edge,mint) fill(b.back,mint) color(b.line,ink)
    elseif v.done then
        fill(b.edge,{.25,.32,.35},.85) fill(b.back,ink,.92) color(b.line,soft)
    else
        fill(b.edge,{.42,.33,.20},.94) fill(b.back,ink,.98) color(b.line,gold)
    end
    b:Show()
end

-- Build the sequence from differences between successive cards. Never infer
-- a spending order from the position of a talent in the tree.
local function card(spec,level)
    local api=ForeverLevelingBiS_API
    if not api or not api.GetBuildCard then return end
    local ok,c=pcall(api.GetBuildCard,class,spec,level)
    if ok and c and type(c.talents)=="table" then return c end
end
local function readOrder(spec,goal)
    local prev,order={},{}
    for p=1,50 do
        local c
        if p==50 then c=goal else c=card(spec,p+9) end
        if not c or c.source~="leveling" then return end
        local cur,added={},nil
        for _,t in ipairs(c.talents) do
            local id,r=t.spellID,t.rank
            if not id or type(r)~="number" or r<0 or r%1~=0 then return end
            if r>0 then
                if cur[id] then return end
                cur[id]=r
                if r~=(prev[id] or 0) then
                    if added or r~=(prev[id] or 0)+1 then return end
                    added=id
                end
            end
        end
        for id in pairs(prev) do if not cur[id] then return end end
        if not added then return end
        order[added]=order[added] or {}
        order[added][cur[added]]=p
        prev=cur
    end
    local last=goal.nextTalent
    if not last or not last.spellID or last.level~=60 then return end
    local id=last.spellID
    order[id]=order[id] or {}
    table.insert(order[id],51)
    return order
end
local function unavailable(title,why)
    return {ids={},names={},defs={},title=title,hasOrder=false,reason=why}
end
local function load(spec)
    local mode=d.mode
    if mode==2 or spec=="ambush" and (mode==1 or mode==5) then
        local build,err=P.duo(class,spec,mode)
        return build or unavailable("Duo route invalid",err or "No verified route for this build")
    end
    local api=ForeverLevelingBiS_API
    local externalSpec=spec=="ambush" and "subtlety" or spec
    if mode==5 then
        local goal=card(externalSpec.."pvp",60)
        if goal and goal.source=="pvp" then
            local data=P.external(class,goal,nil,"FLB · PvP 60")
            if data then return data end
        end
        local data=P.duo(class,spec,5)
        if data then data.reason="No valid FLB PvP card; Duo levelling endpoint." return data end
        return unavailable("No PvP card","Choose Level PvP for a Duo route.")
    end
    if not api or not api.GetBuildCard then
        return unavailable("FLB unavailable","Enable current Forever Leveling BiS for PvE, Raid and Dungeon.")
    end
    local result,why
    if mode==1 then
        local lev=card(externalSpec,59)
        if lev and lev.source=="leveling" then
            local seq=readOrder(externalSpec,lev)
            if seq then result,why=P.external(class,lev,seq,"FLB · PvE route") end
        end
        if not result then
            local goal=card(externalSpec,60)
            result,why=P.external(class,goal,nil,"FLB · goal ranks")
            if result then result.reason="No valid full levelling order; level-60 target only." end
        end
    else
        local goal=card(externalSpec,60)
        result,why=P.external(class,goal,nil,mode==4 and "FLB · Dungeon ranks" or "FLB · Raid ranks")
        if result and spec=="ambush" then result.reason="Ambush is a levelling build; this is FLB Subtlety." end
        if result and mode==4 then
            local priorities={} local i=0
            for name in utility[class]:gmatch("[^,]+") do i=i+1 priorities[name]=i end
            for name,t in pairs(result.names) do if t then t.weight=priorities[name] end end
        end
    end
    return result or unavailable("FLB card invalid",why or "Update Forever Leveling BiS or choose Level PvP.")
end
local function caption(v)
    if not v.t.order or d.fmt==3 then
        return math.min(v.have,v.t.rank).."/"..v.t.rank,"Ranks"
    end
    local levels=d.fmt==2
    return R.ranges(v.t.order,levels and 9 or 0),levels and "Levels" or "Points"
end
local function gather(tree)
    local cfg=C_ClassTalents.GetActiveConfigID()
    if not cfg then return {} end
    local nodes,visited,all={},{},{}
    local function visit(b,depth)
        local id=b.GetNodeID and b:GetNodeID() or b.nodeID
        if type(id)=="number" and b:IsVisible() and not visited[id] then
            visited[id]=true
            local n=C_Traits.GetNodeInfo(cfg,id)
            local eid=n and ((n.activeEntry and n.activeEntry.entryID) or (n.entryIDs and n.entryIDs[1]))
            local entry=eid and C_Traits.GetEntryInfo(cfg,eid)
            local def=entry and entry.definitionID and C_Traits.GetDefinitionInfo(entry.definitionID)
            local sid=def and def.spellID
            local name=sid and C_Spell.GetSpellName(sid)
            if not n or not sid then return end
            local rank=n.currentRank or n.ranksPurchased or 0
            local definition=entry and entry.definitionID
            all[id]={b=b,id=id,spell=sid,def=definition,name=name,n=n,have=rank}
            local t=P.match(cache,definition)
            if not t then return end
            local order=t.order and t.order[rank+1]
            local can=n.canPurchaseRank and n.isAvailable~=false and n.meetsEdgeRequirements~=false
            nodes[#nodes+1]={b=b,id=id,name=name or tostring(sid),done=rank>=t.rank,
                can=can and true or false,t=t,have=rank,step=order,n=n,
                score=order or (100+(t.weight or 20)+(n.posY or 0)*.0001)}
        elseif depth>0 and b.GetChildren then
            for _,child in ipairs({b:GetChildren()}) do visit(child,depth-1) end
        end
    end
    if tree.EnumerateAllTalentButtons then
        for b in tree:EnumerateAllTalentButtons() do visit(b,0) end
    end
    if not next(visited) then visit(tree,5) end
    return nodes,all,cfg
end
local function draw()
    local tree=PlayerSpellsFrame and PlayerSpellsFrame.TalentsFrame or ClassTalentFrame and ClassTalentFrame.TalentsTab
    if d.off or InCombatLockdown() or not tree or not tree:IsVisible() then
        if panel:IsShown() then clear() panel:Hide() end
        return
    end
    local spec=specs[class][d.spec]
    if not cache or cache.spec~=spec or cache.mode~=d.mode then
        cache=load(spec) cache.spec=spec cache.mode=d.mode
    end
    local nodes,all,cfg=gather(tree)
    local verified,validation=P.liveCheck(cache,all,cfg)
    if cache.reason and not next(cache.defs) then validation=cache.reason end
    M.audit={spec=spec,mode=modes[d.mode],source=cache.title,status=validation,verified=verified,metadata=M.pvpData.source}
    if verified~=true then nodes={} end
    set(choose,d.spec) set(activity,d.mode) set(view,d.one and 2 or 1)
    set(format,cache.hasOrder and verified==true and d.fmt or 3)
    format:SetEnabled(cache.hasOrder==true and verified==true)
    format:SetAlpha(cache.hasOrder and verified==true and 1 or .66)
    panel:Show()
    table.sort(nodes,function(a,b)
        if a.done~=b.done then return not a.done end
        if a.can~=b.can then return a.can end
        if a.score~=b.score then return a.score<b.score end
        return a.id<b.id
    end)
    local x=nodes[1]
    if x and x.done then x=nil end
    local hover,count=nil,0
    for _,v in ipairs(nodes) do
        if not d.one or v==x or v.done then
            count=count+1
            local s=caption(v)
            badge(count,v,R.short(s),v==x)
            if v.b.IsMouseOver and v.b:IsMouseOver() then hover=v end
        end
    end
    clear(count+1)
    local v=hover or x
    source:SetText(verified==false and next(cache.defs) and "Tree mismatch" or cache.title)
    local extra=0
    for _,entry in pairs(all or {}) do
        local target=P.match(cache,entry.def)
        extra=extra+math.max(0,entry.have-(target and target.rank or 0))
    end
    detail:SetText(verified~=true and (validation or "Waiting for talent data") or extra>0 and (extra.." off-route point(s) • no automatic respec") or cache.reason or cache.hasOrder and "Ranges stay fixed. Hover a talent for the full route." or "Final rank goals only.")

    if v then
        local s,unit=caption(v)
        local prefix
        if hover then prefix=""
        elseif not v.step then prefix="Goal: "
        elseif v.step+9<UnitLevel("player") then prefix="Earlier step: "
        elseif not v.can then prefix="Locked: "
        else prefix="Next: " end
        nextLine:SetText(prefix..v.name.."  "..math.min(v.have,v.t.rank).."/"..v.t.rank)
        color(nextLine,v.done and soft or v==x and mint or gold)
        if hover then
            detail:SetText(unit..": "..s.."  •  "..v.have.." invested / "..v.t.rank.." target"..(v.have>v.t.rank and (" (+"..(v.have-v.t.rank).." extra)") or ""))
        elseif v.step then
            detail:SetText("Point "..v.step.." · normal level "..(v.step+9)..(extra>0 and ("  •  "..extra.." off-route points") or ""))
        end
    else
        color(nextLine,bright)
        if verified~=true then nextLine:SetText(next(cache.defs) and "Guide waiting for valid talent data" or "No verified build card")
        elseif #nodes>0 then
            local total=0 for _ in pairs(cache.defs) do total=total+1 end
            nextLine:SetText(#nodes==total and "All goals complete" or "Visible goals complete · other nodes hidden")
        else nextLine:SetText("No matching talents visible") end
    end
end
function M.open()
    d.off=false cache=nil elapsed=1
    print("Duo Talents  •  Open Talents and choose Point order or Char. levels. Hover an icon for details.")
end
driver:SetScript("OnEvent",function(_,event)
    if event=="PLAYER_LOGIN" then
        class=select(2,UnitClass("player"))
        if not specs[class] then return end
        DuoTalentsDB=DuoTalentsDB or {}
        d=DuoTalentsDB
        if not specs[class][d.spec] then d.spec=defaults[class] end
        if not modes[d.mode] then
            local flb=ForeverLevelingBiS_API and ForeverLevelingBiS_API.GetBuildCard
            d.mode=UnitLevel("player")<60 and (flb and 1 or 2) or (flb and 3 or 5)
        end
        if not formats[d.fmt] then d.fmt=1 end
        for i,k in ipairs(specs[class]) do choose.values[i]=specName(k) end
        position()
        SLASH_DUOTALENTS1="/duotalents"
        SlashCmdList.DUOTALENTS=function(s)
            if s=="audit" or s=="debug" then
                local a=M.audit
                print("Duo Talents 1.3.0 beta 1 | Forever metadata "..M.pvpData.date)
                print("WoWSims Forever: https://github.com/wowsims/forever")
                print("Tree commit "..M.pvpData.source)
                if a then print(a.spec,a.mode,a.source,a.status or "Unknown") else print("Open Talents to validate your current tree.") end
                if M.lastError then print(M.lastError) end
            elseif s=="off" then d.off=true panel:Hide()
            elseif s=="reset" then d.x=nil d.y=nil position() M.open()
            else M.open() end
        end
    elseif event=="GLOBAL_MOUSE_DOWN" then
        if dropdown:IsShown() and not dropdown:IsMouseOver() then
            for _,b in ipairs(controls) do if b:IsMouseOver() then return end end
            dismiss()
        end
        return
    elseif event=="PLAYER_LEVEL_UP" or event=="PLAYER_TALENT_UPDATE" or event=="ADDON_LOADED" then cache=nil end
    elapsed=1
end)
driver:SetScript("OnUpdate",function(_,dt)
    elapsed=(elapsed or 0)+dt
    if not d or elapsed<(panel:IsShown() and .25 or .5) then return end
    elapsed=0
    local ok,err=pcall(draw)
    if not ok then
        M.lastError=err clear()
        source:SetText("Guide unavailable")
        nextLine:SetText("Could not read this talent tree")
    end
end)
for _,e in ipairs({"PLAYER_LOGIN","PLAYER_TALENT_UPDATE","PLAYER_LEVEL_UP","GLOBAL_MOUSE_DOWN","ADDON_LOADED"}) do
    pcall(driver.RegisterEvent,driver,e)
end
