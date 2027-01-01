local _,M=...
DuoTalents=M
local R=M.route
-- These are optional utility suggestions, never automatic talent assignments.
local specs={
 WARRIOR={"arms","fury","protection"}, PALADIN={"holy","protection","retribution"},
 HUNTER={"beastmastery","marksmanship","survival","survivalmelee"},
 ROGUE={"assassination","combat","subtlety"}, PRIEST={"discipline","holy","shadow"},
 SHAMAN={"elemental","enhancement","restoration"}, MAGE={"arcane","fire","frost"},
 WARLOCK={"affliction","demonology","destruction"}, DRUID={"balance","feral","bear","restoration"}}
local labels={beastmastery="Beast Mastery",survivalmelee="Survival melee",feral="Feral cat",bear="Feral bear"}
local defaults={WARRIOR=1,PALADIN=3,HUNTER=1,ROGUE=2,PRIEST=3,SHAMAN=2,MAGE=3,WARLOCK=1,DRUID=2}
local utility={
 WARRIOR={"Tactical Mastery,Improved Hamstring,Piercing Howl","Defiance,Last Stand,Improved Revenge"},
 ROGUE={"Improved Gouge,Elusiveness,Preparation","Improved Kick,Blade Flurry,Precision"},
 PALADIN={"Improved Hammer of Justice,Guardian's Favor,Improved Concentration Aura","Blessing of Sanctuary,Improved Righteous Fury,Illumination"},
 HUNTER={"Entrapment,Improved Wing Clip,Scatter Shot","Efficiency,Improved Hunter's Mark,Trueshot Aura"},
 PRIEST={"Unbreakable Will,Improved Psychic Scream,Silence","Meditation,Improved Power Word: Shield,Inspiration"},
 SHAMAN={"Improved Ghost Wolf,Earth's Grasp,Elemental Warding","Restorative Totems,Healing Focus,Nature's Swiftness"},
 MAGE={"Improved Counterspell,Cold Snap,Ice Block","Improved Blizzard,Arcane Concentration,Frost Channeling"},
 WARLOCK={"Improved Corruption,Fel Domination,Shadowburn","Improved Healthstone,Improved Imp,Demonic Embrace"},
 DRUID={"Feral Charge,Feral Swiftness,Brutal Impact,Nature's Swiftness","Feral Instinct,Thick Hide,Feral Charge,Nature's Swiftness"}}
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
            if not id or type(r)~="number" or cur[id] then return end
            cur[id]=r
            if r~=(prev[id] or 0) then
                if added or r~=(prev[id] or 0)+1 then return end
                added=id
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
local function load(spec)
    local levelling=d.mode<=2
    local pvp=d.mode==2 or d.mode==5
    local lev=levelling and card(spec,59)
    if lev and lev.source~="leveling" then lev=nil end
    local seq=lev and readOrder(spec,lev)
    local goal=pvp and card(spec.."pvp",60)
    if goal and goal.source~="pvp" then goal=nil end
    local isPvP=goal~=nil
    local weights={}
    if pvp or d.mode==4 then
        local i=0
        for name in utility[class][pvp and 1 or 2]:gmatch("[^,]+") do i=i+1 weights[name]=i end
    end
    local function make(c,order,title)
        local data={ids={},names={},title=title or "Build unavailable",hasOrder=false}
        if not c or type(c.talents)~="table" then return data end
        local function record(id,rank,tree,steps)
            local name=C_Spell.GetSpellName(id)
            local t={id=id,tree=tree,rank=rank,order=steps,weight=weights[name]}
            -- Never present a partly numbered route.
            if steps and #steps~=rank then t.order=nil end
            data.ids[id]=t if name then data.names[name]=t end
        end
        local count=0
        for _,t in ipairs(c.talents) do
            if t.spellID and t.rank and t.rank>0 then
                local steps=order and order[t.spellID]
                record(t.spellID,steps and #steps or t.rank,t.tree,steps)
                count=count+(steps and #steps or t.rank)
            end
        end
        if order then
            for id,steps in pairs(order) do if not data.ids[id] and steps[#steps]==51 then
                record(id,#steps,c.nextTalent and c.nextTalent.tree,steps) count=count+#steps
            end end
            local valid=count==51
            for _,t in pairs(data.ids) do if not t.order or #t.order~=t.rank then valid=false end end
            if valid then data.hasOrder=true
            else for _,t in pairs(data.ids) do t.order=nil end end
        end
        return data
    end
    if levelling then
        local fallback=make(lev or card(spec,60),seq,seq and "PvE levelling route" or "PvE goal ranks")
        if seq and not fallback.hasOrder then fallback.title="PvE goal ranks" end
        if d.mode==2 and isPvP then
            local data=make(goal,nil,"PvP goal · route pending")
            data.adapt=true data.reference=seq data.fallback=fallback
            data.main=1
            for i=2,3 do if (goal.points and goal.points[i] or 0)>(goal.points and goal.points[data.main] or 0) then data.main=i end end
            if not goal.points then
                local counts={} for _,t in pairs(data.ids) do if t.tree then counts[t.tree]=(counts[t.tree] or 0)+t.rank end end
                for i=2,3 do if (counts[i] or 0)>(counts[data.main] or 0) then data.main=i end end
            end
            return data
        end
        if d.mode==2 then fallback.title=fallback.hasOrder and "PvE route · no PvP card" or "PvE ranks · no PvP card" end
        return fallback
    end
    return make(goal or card(spec,60),nil,isPvP and "PvP level 60 goal" or pvp and "PvE fallback · ranks" or d.mode==4 and "Dungeon goal ranks" or "Raid goal ranks")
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
            all[id]={b=b,id=id,spell=sid,name=name,n=n,have=rank}
            local t=cache.ids[sid] or cache.names[name]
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
local function adapt(nodes,all,cfg)
    local count=0 for _ in pairs(cache.ids) do count=count+1 end
    if #nodes~=count or #nodes==0 then return end
    -- Classic-style Forever trees use 5 points per tier. Read every talent
    -- row, including unselected ones, and refuse to guess if layout differs.
    local ys,seen={},{}
    for _,v in pairs(all) do
        local y=v.n.posY
        if type(y)~="number" then return end
        if not seen[y] then seen[y]=true ys[#ys+1]=y end
    end
    table.sort(ys)
    if #ys~=7 then return end
    local tiers={} for i,y in ipairs(ys) do tiers[y]=(i-1)*5 end
    local target,byNode,seenSpell={},{},{}
    for _,v in ipairs(nodes) do
        local n=v.n
        if seenSpell[v.t.id] then return end seenSpell[v.t.id]=true
        local item={id=v.id,spell=v.t.id,tree=v.t.tree,goal=v.t.rank,max=n.maxRanks,need=tiers[n.posY],utility=v.t.weight,requires={},any={}}
        if not item.need or type(item.max)~="number" or item.max<v.t.rank then return end
        for _,cond in ipairs(n.conditionIDs or {}) do
            if not C_Traits.GetConditionInfo then return end
            local c=C_Traits.GetConditionInfo(cfg,cond)
            if not c then return end
            if c.spentAmountRequired then item.need=math.max(item.need,c.spentAmountRequired) end
            if c.playerLevel then item.minLevel=math.max(item.minLevel or 10,c.playerLevel) end
            if (c.questID or c.achievementID or c.specSetID) and not c.isMet then return end
        end
        target[#target+1]=item byNode[v.id]=item
    end
    -- Required edges demand the full prerequisite. For OR edges only
    -- one prerequisite must be complete. Unknown edge types fail closed.
    for id,v in pairs(all) do
        if type(v.n.visibleEdges)~="table" then return end
        for _,edge in ipairs(v.n.visibleEdges) do
            local dest=byNode[edge.targetNode]
            if dest then
                if edge.type==3 then dest.requires[#dest.requires+1]=id
                elseif edge.type==2 then dest.any[#dest.any+1]=id
                elseif edge.type~=0 and edge.type~=nil then return end
            end
        end
    end
    local order=R.plan(target,51,cache.main,cache.reference)
    if not order then return end
    for _,v in ipairs(nodes) do v.t.order=order[v.id] end
    cache.hasOrder=true cache.title="PvP route · adapted" cache.adapt=nil
    return true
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
    if cache.adapt and #nodes>0 then
        local ok,planned=pcall(adapt,nodes,all,cfg)
        if ok and planned then
            nodes,all,cfg=gather(tree)
        else
            local fallback=cache.fallback
            if fallback and fallback.hasOrder then
                fallback.title="PvE fallback route"
                fallback.spec=spec fallback.mode=d.mode cache=fallback
            else
                cache.adapt=nil cache.title="PvP goal ranks"
            end
            nodes,all,cfg=gather(tree)
        end
    end
    set(choose,d.spec) set(activity,d.mode) set(view,d.one and 2 or 1)
    set(format,cache.hasOrder and d.fmt or 3)
    format:SetEnabled(cache.hasOrder==true)
    format:SetAlpha(cache.hasOrder and 1 or .66)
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
    source:SetText(cache.title)
    local extra=0
    for _,entry in pairs(all or {}) do
        local target=cache.ids[entry.spell] or cache.names[entry.name]
        extra=extra+math.max(0,entry.have-(target and target.rank or 0))
    end
    detail:SetText(extra>0 and (extra.." point(s) outside this route • no automatic respec") or cache.hasOrder and "Ranges remain fixed. Hover any talent for the full route." or "Final rank goals only; no verified point order.")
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
        nextLine:SetText(#nodes>0 and "All visible goals complete" or
            next(cache.ids) and "No matching talents visible" or "Check Forever Leveling BiS")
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
        if not modes[d.mode] then d.mode=UnitLevel("player")<60 and 1 or 3 end
        if not formats[d.fmt] then d.fmt=1 end
        for i,k in ipairs(specs[class]) do choose.values[i]=specName(k) end
        position()
        SLASH_DUOTALENTS1="/duotalents"
        SlashCmdList.DUOTALENTS=function(s)
            if s=="off" then d.off=true panel:Hide()
            elseif s=="reset" then d.x=nil d.y=nil position() M.open()
            else M.open() end
        end
    elseif event=="GLOBAL_MOUSE_DOWN" then
        if dropdown:IsShown() and not dropdown:IsMouseOver() then
            for _,b in ipairs(controls) do if b:IsMouseOver() then return end end
            dismiss()
        end
        return
    elseif event=="PLAYER_LEVEL_UP" or event=="PLAYER_TALENT_UPDATE" then cache=nil end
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
for _,e in ipairs({"PLAYER_LOGIN","PLAYER_TALENT_UPDATE","PLAYER_LEVEL_UP","GLOBAL_MOUSE_DOWN"}) do
    pcall(driver.RegisterEvent,driver,e)
end
