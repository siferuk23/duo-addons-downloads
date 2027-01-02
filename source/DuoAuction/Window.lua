local _,A=...
local path="Interface\\AddOns\\DuoAuction\\"
local p=CreateFrame("Frame","DuoAuctionWindow",UIParent)
A.panel=p
local W,H=584,676
p:SetSize(W,H) p:SetPoint("RIGHT",UIParent,"RIGHT",-16,0)
p:SetClampedToScreen(true) p:SetMovable(true) p:SetFrameStrata("HIGH")
p:EnableMouse(true) p:RegisterForDrag("LeftButton")
p:SetScript("OnDragStart",p.StartMoving)
p:SetScript("OnDragStop",function(self)
    self:StopMovingOrSizing()
    local x,y=self:GetCenter()
    if x then
        local s=self:GetScale()
        A.db.x=x*s/UIParent:GetWidth() A.db.y=y*s/UIParent:GetHeight()
    end
end)
p:Hide()
if UISpecialFrames then table.insert(UISpecialFrames,"DuoAuctionWindow") end
local mint={.45,.93,.80}
local muted={.65,.73,.81}
local white={.91,.95,.99}
local amber={1,.79,.46}
local function at(f,x,y,w,h) f:SetPoint("TOPLEFT",x,-y) f:SetSize(w,h) end
local function skin(f,file,r,g,b,layer)
    local t=f:CreateTexture(nil,layer or "BACKGROUND")
    t:SetAllPoints(f) t:SetTexture(path..file..".tga")
    t:SetVertexColor(r or 1,g or 1,b or 1,1) return t
end
skin(p,"Window")
local logo=p:CreateTexture(nil,"ARTWORK") logo:SetTexture(path.."Mark.tga") at(logo,15,12,31,31)
local function label(f,x,y,w,sz,align,str,color)
    local t=f:CreateFontString(nil,"OVERLAY","GameFontHighlight")
    t:SetPoint("TOPLEFT",x,-y) t:SetWidth(w) t:SetWordWrap(false)
    t:SetJustifyH(align or "LEFT") t:SetFont(STANDARD_TEXT_FONT,sz,"")
    local c=color or white
    t:SetTextColor(c[1],c[2],c[3]) t:SetText(str or "")
    return t
end
local function tipOff(self)
    if GameTooltip and GameTooltip:IsOwned(self) then GameTooltip:Hide() end
end
local function hint(b,s)
    b:SetScript("OnEnter",function(self)
        GameTooltip:SetOwner(self,"ANCHOR_TOP")
        GameTooltip:SetText(s,1,1,1,278,true)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave",tipOff) b:SetScript("OnHide",tipOff)
end
local function btn(parent,x,y,w,h,caption,fn,tip)
    local b=CreateFrame("Button",nil,parent)
    at(b,x,y,w,h)
    local file=w<=40 and "Square" or "Pill"
    b.bg=skin(b,file,.12,.19,.25)
    skin(b,file,.6,1,.92,"HIGHLIGHT"):SetAlpha(.13)
    b.txt=label(b,0,math.floor((h-12)/2),w,12,"CENTER",caption)
    b:SetScript("OnClick",fn)
    if tip then hint(b,tip) end
    return b
end
local function active(b,on)
    if on then b.bg:SetVertexColor(.12,.33,.32) b.txt:SetTextColor(.57,1,.86)
    else b.bg:SetVertexColor(.12,.18,.245) b.txt:SetTextColor(.84,.91,.96) end
end
local function input(x,y,w,limit,parent)
    local b=CreateFrame("EditBox",nil,parent or p)
    at(b,x,y,w,30)
    b.bg=skin(b,"Pill",.115,.175,.237)
    b:SetFont(STANDARD_TEXT_FONT,13,"") b:SetAutoFocus(false)
    b:SetJustifyH("LEFT") b:SetTextInsets(10,8,0,0) b:SetMaxLetters(limit)
    b:SetScript("OnEditFocusGained",function(self) self:HighlightText() self.bg:SetVertexColor(.12,.27,.31) end)
    b:SetScript("OnEditFocusLost",function(self) self:HighlightText(0,0) self.bg:SetVertexColor(.115,.175,.237) end)
    b:SetScript("OnEnterPressed",function(self) self:ClearFocus() end)
    b:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
    return b
end
local function line(parent,x,y,w,h,r,g,b)
    local t=parent:CreateTexture(nil,"ARTWORK")
    t:SetColorTexture(r,g,b,1) at(t,x,y,w,h) return t
end
local function section()
    local f=CreateFrame("Frame",nil,p)
    at(f,18,96,548,99) return f
end
-- Shared visual primitives for the Supplies page.
A.ui={at=at,skin=skin,label=label,btn=btn,input=input,line=line,active=active,hint=hint,tipOff=tipOff,mint=mint,muted=muted,white=white,amber=amber}
local search,planner,cart=section(),section(),section()
local menus={}
local cover=CreateFrame("Button",nil,p)
at(cover,0,0,W,H) cover:SetFrameLevel(p:GetFrameLevel()+18) cover:Hide()
local function closeMenus()
    for _,f in ipairs(menus) do f:Hide() end
    cover:Hide()
end
cover:SetScript("OnClick",closeMenus)
local function menu(x,y,w,h)
    local f=CreateFrame("Frame",nil,p)
    at(f,x,y,w,h) f:EnableMouse(true)
    f:SetFrameLevel(p:GetFrameLevel()+20)
    skin(f,"Window") f:Hide()
    menus[#menus+1]=f return f
end
local tools=menu(362,48,204,425)
local filters=menu(342,194,224,207)
local slots=menu(18,154,464,220)
local sources=menu(132,154,184,118)
local function blur()
    for _,field in ipairs(A.inputs or {}) do field:ClearFocus() end
    if A.copyBox then A.copyBox:ClearFocus() end
    if A.supplyBlur then A.supplyBlur() end
end
local function openMenu(f)
    return function()
        local was=f:IsShown()
        blur() closeMenus()
        if not was then cover:Show() f:Show() end
    end
end
local function dismiss(fn)
    return function() closeMenus() fn() end
end
local function clearMessage()
    if not A.busy() then A.message=nil A.warning=nil end
end
local function resetPage(changed)
    if changed and A.planSettings()==A.settings() then A.resetPlan() end
    A.db.page=1 closeMenus() clearMessage() A.render()
end
function A.tab(view)
    A.quote=nil
    blur() closeMenus()
    if A.view~=view then
        if A.copyBox then A.copyBox:SetText("") end
        A.pages[A.view]=A.db.page
        A.db.page=A.pages[view] or 1
    end
    A.view=view clearMessage()
    if view=="Supplies" and A.supplyInvalidate then A.supplyInvalidate() end
    A.sync() A.render()
    if view~="Supplies" and A.target and not A.targetSnapshot and A.api() and A.market.latest and not A.busy() then A.scoreBuild() end
end
label(p,49,18,119,18,"LEFT","Duo Auction")
local peopleMenu=menu(166,48,194,348)
local buildsMenu=menu(166,48,400,405)
local peopleOffset=0
local personRows={}
local function fillPeople()
    local names={}
    for n,p in pairs(A.market.people) do
        if n==A.me or p.gear or p.scored then names[#names+1]=n end
    end
    table.sort(names)
    peopleOffset=math.max(0,math.min(peopleOffset,#names-9))
    for i,b in ipairs(personRows) do
        local n=names[i+peopleOffset]
        b.name=n b:SetShown(n~=nil)
        if n then
            local p=A.market.people[n]
            local lv=p.gear and p.gear.level or p.scored and p.scored.level or "?"
            b.txt:SetText(n.."  /  "..lv)
            active(b,n==A.who)
        end
    end
    peopleMenu:SetHeight(66+math.min(#names,9)*30)
end
label(peopleMenu,12,10,172,11,"LEFT","CHARACTER",muted)
for i=1,9 do
    local b=btn(peopleMenu,10,29+(i-1)*30,174,27,"",function(self)
        closeMenus() A.switch(self.name)
    end)
    personRows[i]=b
end
local peopleInfo=peopleMenu:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
peopleInfo:SetPoint("BOTTOMLEFT",10,10) peopleInfo:SetWidth(174) peopleInfo:SetJustifyH("LEFT")
peopleInfo:SetText("Log into alts once. Scroll for more.")
peopleMenu:EnableMouseWheel(true)
peopleMenu:SetScript("OnMouseWheel",function(_,d) peopleOffset=peopleOffset-d fillPeople() end)
local character=btn(p,166,13,96,30,"",function()
    local was=peopleMenu:IsShown() blur() closeMenus()
    if not was then peopleOffset=0 fillPeople() cover:Show() peopleMenu:Show() end
end,"Choose a saved character. Log into each alt once to capture equipment.")
local pickedClass,buildLevelBox
local classRows,specRows={},{}
local specHint=label(buildsMenu,147,67,240,10,"LEFT","",muted)
label(buildsMenu,12,11,130,12,"LEFT","CLASS",muted)
label(buildsMenu,147,11,235,12,"LEFT","SPEC / BUILD",muted)
local function fillBuilds(c)
    pickedClass=c
    buildLevelBox:SetText(tostring(A.buildLevel(c)))
    for k,b in pairs(classRows) do active(b,k==c) end
    local list=A.specs(c)
    for i,b in ipairs(specRows) do
        local spec=list[i]
        b.spec=spec b:SetShown(spec~=nil)
        if spec then
            local f=A.api()
            local meta=f and f.GetBuild and f.GetBuild(c,spec)
            b.txt:SetText(A.specName(spec)..(type(meta)=="table" and meta.fromLevel and ("  (Lv "..meta.fromLevel.."+)") or ""))
            active(b,A.target and A.target.class==c and A.target.spec==spec)
        end
    end
    local p=A.market.people[A.who]
    specHint:SetText(p.gear and p.gear.class==c and "Compare saved gear" or "Preview: no equipped gear baseline")
end
label(buildsMenu,147,38,91,12,"LEFT","Score level",muted)
buildLevelBox=input(240,29,60,2,buildsMenu)
for i,c in ipairs(A.classes) do
    local class=c
    classRows[class]=btn(buildsMenu,10,31+(i-1)*32,125,28,A.className(class),function() fillBuilds(class) end)
end
for i=1,10 do
    local b=btn(buildsMenu,147,85+(i-1)*27,241,25,"",function(self)
        local n=tonumber(buildLevelBox:GetText())
        if not n or n~=math.floor(n) or n<1 or n>60 then return A.say("Enter a build level from 1 to 60.",true) end
        local spec=self.spec
        buildLevelBox:ClearFocus() closeMenus()
        A.pickBuild(pickedClass,spec,n)
    end)
    specRows[i]=b
end
btn(buildsMenu,10,326,125,28,"Auto / main",function()
    closeMenus() A.switch(A.who)
end,"Return to this character's normal saved spec.")
label(buildsMenu,12,370,375,11,"LEFT","Select a class, level and spec. No talent swap or new scan.",muted)
local buildSelect=btn(p,268,13,93,30,"Build  >",function()
    local was=buildsMenu:IsShown() blur() closeMenus()
    if was then return end
    local f=A.api()
    if (not f or not f.GetSpecs or not f.GetWeights) and A.view~="Supplies" then return A.say("Import Pawn weights in Tools or update FLB to use build search.",true) end
    local gear=A.market.people[A.who].gear
    fillBuilds(A.target and A.target.class or gear and gear.class or select(2,UnitClass("player")))
    cover:Show() buildsMenu:Show()
end,"Independently select any class and spec. Uses the cached auction scan.")
local scan=btn(p,369,13,88,30,"Scan AH",function()
    if A.busy() then A.cancel() else A.request() end
end,"Run a full scan at the auctioneer. During a scan, Stop keeps the previous results.")
btn(p,465,13,65,30,"Tools",openMenu(tools))
btn(p,538,13,28,30,"X",function() p:Hide() end)
local tabs={}
line(p,18,86,548,1,.18,.25,.31)
for i,v in ipairs({{"Browse","Gear"},{"Deals","Deals"},{"Plan","Budget"},{"Shopping","Shopping"},{"Supplies","Supplies"}}) do
    local id,title=v[1],v[2]
    local b=CreateFrame("Button",nil,p)
    at(b,18+(i-1)*109.6,50,109.6,38)
    b.txt=label(b,0,9,109.6,15,"CENTER",title)
    b.bar=line(b,4,35,101.6,3,.45,.93,.8)
    skin(b,"Pill",.4,.91,.8,"HIGHLIGHT"):SetAlpha(.09)
    b:SetScript("OnClick",function() A.tab(id) end)
    tabs[id]=b
end
local function tool(y,caption,fn,tip)
    return btn(tools,12,y,180,29,caption,dismiss(fn),tip)
end
label(tools,16,12,160,11,"LEFT","SCAN & SETTINGS",muted)
local history=tool(33,"Previous scan",function()
    if A.target then return A.say("Choose Build > Auto / main for earlier scans.",true) end
    if A.alt then return A.say("Switch back to "..A.me.." for earlier scans.",true) end
    if not A.db.history[2] then return A.say("A second scan is needed for history.") end
    A.db.index=3-A.db.index A.resetPlan() A.pages={}
    if A.view~="Deals" then A.view="Browse" end
    A.sync() resetPage()
end,"Switch between the two most recent results for your character.")
tool(65,"Recover",A.recover,"Read the snapshot still held by the AH without a fresh scan.")
tool(97,"Rescore",A.rescore,"Update gear scores without changing prices.")
tool(129,"Score shared",A.sharedScan,"Use the latest account scan with the logged-in character's gear and spec. No auctioneer required.")
local tips=tool(161,"Tips on",function() A.db.noTips=not A.db.noTips A.render() end,"Toggle item previews on hover.")
tool(193,"Reset position",function()
    A.db.x=nil A.db.y=nil p:ClearAllPoints() p:SetPoint("RIGHT",UIParent,"RIGHT",-16,0)
end)
local external=tool(257,"Auctionator",A.historyToggle,"Use Auctionator history and pick up other addons’ full scans. Recover reads a scan already held by the client.")
local auto=tool(289,"Close after scan",function() A.db.closeAfter=not A.db.closeAfter A.status() end,"Close the AH after a fresh scan. Speak to the auctioneer again to buy.")
local dock=tool(321,"AH dock",function() A.db.docked=not A.db.docked A.show() end,"Attach to the AH while it is open. /duoauction still works on the road.")
tool(353,"Close AH now",A.closeAH)
tool(385,"Gear scoring / Pawn",function() A.openProfiles() end,"Import or select personal stat weights, or use Forever Leveling BiS.")
function A.dock()
    if not AuctionHouseFrame or A.launch then return end
    A.launch=btn(AuctionHouseFrame,6,-34,104,29,"Duo Auction",function()
        if p:IsShown() then p:Hide() else A.show() end
    end)
end
local reload
reload=btn(tools,12,225,180,29,"Save & reload",function(self)
    if A.busy() or A.planning then closeMenus() return A.say("Stop the scan or planner before reloading.",true) end
    if InCombatLockdown() then closeMenus() return A.say("Reload after combat.",true) end
    if not A.confirm or A.confirm<GetTime() then
        A.confirm=GetTime()+6 self.txt:SetText("Confirm reload") return
    end
    A.confirm=nil closeMenus() self.txt:SetText("Save & reload")
    A.db.reopen=true A.db.reopenLevel=A.levelText A.db.reopenDealLevel=A.dealLevel
    local fn=ReloadUI or (C_UI and C_UI.Reload)
    A.say("If the UI does not reload, type /reload in chat.",true)
    if fn then pcall(fn) end
end,"Click twice to reload the UI and write your saved data. Save your plan to Shopping first.")
tools:SetScript("OnHide",function() A.confirm=nil reload.txt:SetText("Save & reload") end)
-- Gear and Deals reuse the controls but keep independent search state.
label(search,2,8,110,11,"LEFT","GEAR SLOT",muted)
label(search,124,8,125,11,"LEFT","ITEM NAME",muted)
label(search,270,8,76,11,"LEFT","LEVEL",muted)
label(search,359,8,85,11,"LEFT","MIN GAIN %",muted)
label(search,451,8,96,11,"LEFT","MAX GOLD",muted)
local slot=btn(search,0,26,114,32,"All slots",openMenu(slots))
local nameBox=input(122,27,138,64,search)
local levelBox=input(268,27,81,12,search)
local minimum=input(357,27,84,14,search)
local budget=input(449,27,99,22,search)
local cats={}
for i,v in ipairs(A.categories) do
    local entry=v
    cats[i]=btn(slots,12+147*((i-1)%3),12+33*math.floor((i-1)/3),141,30,v,function()
        A.settings().slot=entry resetPage(true)
    end)
end
local searchHint=label(search,2,72,352,12,"LEFT","",muted)
local more=btn(search,363,65,114,27,"Filters",openMenu(filters))
local function setSearchLevel(value)
    if A.view=="Deals" then
        local _,_,ok=A.parseLevel(value)
        if ok then A.dealLevel=value end
        return ok
    end
    return A.setLevel(value)
end
btn(search,484,65,64,27,"Clear",function()
    local d=A.settings()
    setSearchLevel("")
    d.min=0 d.copper=nil d.query="" d.slot="All slots"
    d.affordable=false d.starOnly=false d.hideNew=false d.showOwned=false
    A.sync() resetPage(true)
end,"Clear only this tab's filters. Your shopping list and other searches are safe.")
local flags={}
local function flag(x,y,w,title,k,help)
    local b=btn(filters,x,y,w,30,title,function()
        local d=A.settings() d[k]=not d[k]
        if A.planSettings()==d then A.resetPlan() end
        A.db.page=1 clearMessage() A.render()
    end,help)
    flags[k]=b
end
label(filters,14,12,185,11,"LEFT","NARROW RESULTS",muted)
flag(12,33,96,"Affordable","affordable","Within the logged-in character's gold.")
flag(114,33,98,"Pinned","starOnly","Only items saved to Shopping.")
flag(12,69,96,"Hide new","hideNew","Exclude upgrades for empty or unscored slots.")
flag(114,69,98,"Show owned","showOwned","Include items equipped, in bags or marked bought.")
btn(filters,12,105,96,30,"Next 5",function()
    local n=A.viewLevel()
    if n>=60 then closeMenus() return A.say("At level 60. Leave Level empty for Auto.") end
    setSearchLevel((n+1).."-"..math.min(n+5,60)) A.sync() resetPage(true)
end,"Only gear requiring one of your next five levels.")
btn(filters,114,105,98,30,"My level",function() setSearchLevel("") A.sync() resetPage(true) end)
line(filters,12,145,200,1,.21,.3,.36)
local function setOrder(order)
    if A.view=="Browse" or A.view=="Deals" then A.settings().order=order
    else A.orders=A.orders or {} A.orders[A.view]=order end
    resetPage()
end
local order=btn(filters,12,157,200,32,"",function()
    local nextSort={Upgrade="Price",Price="Value",Value="Points",Points=A.view=="Deals" and "Discount" or "Upgrade",Discount="Upgrade"}
    setOrder(nextSort[A.order()] or "Upgrade")
end,"Cycle through upgrade, price, points per gold, total points and deal savings.")
-- The budget controls never occupy room on the search pages.
label(planner,2,8,112,11,"LEFT","BUDGET (G)",muted)
label(planner,116,8,126,11,"LEFT","CHOOSE FROM",muted)
label(planner,250,8,87,11,"LEFT","LEVEL",muted)
local total=input(0,27,106,22,planner)
local source=btn(planner,114,26,126,32,"",openMenu(sources),
    "All gear ignores search filters. Gear search and Deals use their other filters. Budget always uses its own Level.")
local planLevel=input(248,27,88,12,planner)
local sourceTitles={All="All gear",Browse="Gear search",Deals="Deals only"}
for i,id in ipairs({"All","Browse","Deals"}) do
    local k=id
    btn(sources,12,10+(i-1)*34,160,30,sourceTitles[k],function()
        A.db.planSource=k A.resetPlan() resetPage()
    end)
end
local build=btn(planner,344,26,104,32,"Best plan",function() A.buildPlan() end,
    "Find the highest combined score within budget. No automatic purchases.")
local save=btn(planner,456,26,92,32,"Save plan",function()
    if A.plan then A.savePlan() else A.say("Calculate a plan before saving it.") end
end,"Add these items to Shopping without removing previous pins.")
local stretch=btn(planner,328,64,220,29,"",function()
    if A.other then A.plan,A.other=A.other,A.plan A.db.page=1 A.render() end
end,"Preview a stronger plan. Your entered budget stays unchanged.")
stretch:Hide()
local planSummary=label(planner,2,72,320,13,"LEFT","",mint)
-- Purchases and saved items share a single destination.
local saved=btn(cart,0,20,115,32,"Saved",function() A.tab("Shopping") end)
local purchased=btn(cart,121,20,110,32,"Bought",function() A.tab("Bought") end)
local cartTotal=label(cart,237,26,307,16,"RIGHT","",mint)
local cartHint=label(cart,2,70,544,12,"LEFT","",muted)
A.inputs={minimum,budget,nameBox,levelBox,total,planLevel}
local anyPrice=label(budget,10,8,81,12,"LEFT","Any",muted)
local autoLevel=label(levelBox,10,8,64,12,"LEFT","",mint)
local anyName=label(nameBox,10,8,115,12,"LEFT","Search items",muted)
local totalHint=label(total,10,8,88,12,"LEFT","e.g. 10g",muted)
local planAuto=label(planLevel,10,8,68,12,"LEFT","",mint)
local function placeholders()
    autoLevel:SetText("Auto "..A.viewLevel())
    planAuto:SetText("Auto "..A.viewLevel())
    planAuto:SetShown(planLevel:GetText()=="" and not planLevel:HasFocus())
    autoLevel:SetShown(levelBox:GetText()=="" and not levelBox:HasFocus())
    anyPrice:SetShown(budget:GetText()=="" and not budget:HasFocus())
    anyName:SetShown(nameBox:GetText()=="" and not nameBox:HasFocus())
    totalHint:SetShown(total:GetText()=="" and not total:HasFocus())
end
hint(minimum,"Minimum percentage gain per slot. Blank includes all positive gains.")
hint(budget,"Maximum per item. Enter 2.75 or 2g 75s. Leave blank for any price.")
hint(levelBox,"Blank follows your level. Enter 35 for up to level 35, or 31-35 for that range.")
hint(nameBox,"Search for part of an item name.")
hint(total,"Total for all items combined. Enter 10 or 10g 50s.")
hint(planLevel,"Required level for the entire budget plan. Blank = Auto (selected character/build). Enter 35 for up to level 35, or 31-35 for only that range. Does not change score weights.")
function A.sync()
    local d=A.settings()
    A.invalid=nil
    minimum:SetText(tostring(d.min)) budget:SetText(A.gold(d.copper)) nameBox:SetText(d.query)
    levelBox:SetText(A.view=="Deals" and A.dealLevel or A.levelText)
    total:SetText(A.gold(A.db.total)) planLevel:SetText(A.db.planLevel or "") placeholders()
end
local function readInputs(field)
    if field==total or field==planLevel then
        local n,ok=A.amount(total:GetText(),true)
        local text=planLevel:GetText()
        local _,_,levelOK=A.parseLevel(text)
        A.invalid=not ok and "Use a total in gold, e.g. 10 or 10g 50s." or not levelOK and "Enter a level from 1 to 60, or a range like 31-35." or nil
        A.resetPlan()
        if ok then A.db.total=n end
        if levelOK then A.db.planLevel=text:match("^%s*(.-)%s*$") end
        resetPage() return
    end
    local n,ok=A.amount(minimum:GetText(),false)
    local c,ok2=A.amount(budget:GetText(),true)
    A.invalid=not ok and "Enter a percentage, e.g. 7.5." or not ok2 and "Enter gold, e.g. 2.5 or 2g 50s." or nil
    if not A.invalid and not setSearchLevel(levelBox:GetText()) then A.invalid="Enter a level from 1 to 60 or a range like 31-35." end
    if A.invalid then A.status() return end
    local d=A.settings()
    d.min=n d.copper=c d.query=nameBox:GetText():gsub("^%s+",""):gsub("%s+$","")
    resetPage(true)
end
local tabOrder={nameBox,levelBox,minimum,budget}
for i,field in ipairs(A.inputs) do
    field:SetScript("OnTextChanged",function(self,user) if user and A.db then readInputs(self) end placeholders() end)
    field:HookScript("OnEditFocusGained",placeholders)
    field:HookScript("OnEditFocusLost",placeholders)
    field:SetScript("OnEscapePressed",function(self) self:ClearFocus() A.sync() A.render() end)
end
for i,field in ipairs(tabOrder) do
    local nextField=tabOrder[i%#tabOrder+1]
    field:SetScript("OnTabPressed",function() nextField:SetFocus() end)
end
total:SetScript("OnEnterPressed",function(self) self:ClearFocus() A.buildPlan() end)
planLevel:SetScript("OnEnterPressed",function(self) self:ClearFocus() A.buildPlan() end)
total:SetScript("OnTabPressed",function() planLevel:SetFocus() end)
planLevel:SetScript("OnTabPressed",function() total:SetFocus() end)
local function header(x,w,s,key,help)
    local b=CreateFrame("Button",nil,p)
    at(b,x,198,w,23)
    b.text=label(b,0,5,w,11,"RIGHT",s,muted)
    b:SetScript("OnClick",function() if key=="Upgrade" then
            local nextSort={Upgrade="Value",Value="Points",Points="Upgrade"}
            setOrder(nextSort[A.order()] or "Upgrade")
        elseif key=="Level" and A.view=="Deals" then setOrder("Discount")
        else setOrder(key) end end)
    hint(b,help) return b
end
local itemHeader=label(p,52,203,208,11,"LEFT","ITEM",muted)
local levelHead=header(267,70,"REQ LV","Level","Sort by required level, or by savings on the Deals page.")
local gainHead=header(351,79,"UPGRADE","Upgrade","Click to cycle upgrade percentage, points per gold and score gained.")
local costHead=header(448,108,"BUYOUT","Price","Sort by cheapest buyout.")
local rows={}
A.rows=rows
local perPage=8
local empty=label(p,32,376,520,14,"CENTER","",white)
local sub=label(p,28,406,528,12,"CENTER","",muted)
local copy=input(18,596,264,120)
A.copyBox=copy
local copyHint=label(copy,10,8,241,12,"LEFT","Choose an item to check or copy",muted)
local live=btn(p,285,596,111,30,"Live price",function()
    if A.fresh then A.closeAH()
    elseif A.quote and A.quote.id then A.buy()
    elseif A.intent and A.intent.person==A.person then A.findLive(A.intent.row)
    else A.say("Select an item first.") end
end)
local pages=label(p,398,605,68,12,"CENTER","",muted)
local age=label(p,20,646,180,11,"LEFT","",muted)
local clock=label(p,423,645,140,12,"RIGHT","",mint)
local status=label(p,20,646,539,12,"LEFT","",muted)
local footer=label(p,195,646,221,11,"CENTER","",muted)
line(p,18,635,548,1,.18,.25,.31)
local function turn(delta)
    A.quote=nil
    A.db.page=math.max(1,A.db.page+delta) A.draw()
end
btn(p,469,596,45,30,"<",function() turn(-1) end)
btn(p,521,596,45,30,">",function() turn(1) end)
p:EnableMouseWheel(true)
p:SetScript("OnMouseWheel",function(_,d) if not cover:IsShown() then if A.view=="Supplies" and A.supplyTurn then A.supplyTurn(d>0 and -1 or 1) else turn(d>0 and -1 or 1) end end end)
copy:SetScript("OnTextChanged",function(self) copyHint:SetShown(self:GetText()=="") end)
local function pin(v) A.togglePin(v) end
local function rowClick(b,button)
    A.quote=nil
    local v=b.item
    if not v then return end
    if IsAltKeyDown and IsAltKeyDown() then A.toggleBought(v) return end
    if button=="RightButton" and A.view=="Bought" and IsShiftKeyDown() then A.virtual(v) return end
    if button=="RightButton" then pin(v) return end
    if IsShiftKeyDown() and ChatEdit_InsertLink and ChatEdit_InsertLink(v.link) then return end
    A.quote=nil
    A.intent={row=v,person=A.person,time=GetTime()}
    copy:SetText(v.name) copyHint:Hide() copy:SetFocus() copy:HighlightText()
    A.say(A.open and "Live price checks this item. Ctrl+C copies it for manual search." or "Press Ctrl+C to copy the item name.")
end
local function itemTip(b)
    if A.db.noTips then return end
    local v=b.item
    if not v then return end
    local ok,err=pcall(function()
        GameTooltip:SetOwner(b,"ANCHOR_LEFT")
        -- Restore Blizzard's full item tooltip, including stats, while keeping
        -- the Duo-specific score and price details below it. /duoauction tips
        -- remains the switch to disable the full tooltip if another addon flickers.
        GameTooltip:SetHyperlink(v.link)
        if v.req then
            GameTooltip:AddLine("Required level "..v.req..(v.req>A.viewLevel() and "  /  Future upgrade" or ""),1,.8,.44)
        end
        GameTooltip:AddLine(v.unscored and "Duo Auction: not scored for this build" or "Duo Auction    +"..string.format("%.2f",v.delta).." points",.47,.96,.80)
        if not v.unscored then GameTooltip:AddLine(string.format("%.2f points per gold",10000*v.delta/v.price),.86,.91,1) end
        GameTooltip:AddLine("Cheapest of "..(v.count or 1).." at scan time",.83,.88,1)
        if v.typical then
            GameTooltip:AddLine((v.source or "Duo").." median   "..A.money(v.typical).."   /   "..v.samples.." scans",.5,.94,.85)
        end
        local snap=A.current()
        local past=A.history(A.starKey(v),A.view=="Shopping" and A.market.latest and A.market.latest.stamp or snap and snap.stamp)
        if #past>0 then
            local trail={}
            for i=1,math.min(#past,5) do trail[i]=A.gold(past[i]).."g" end
            GameTooltip:AddLine("Prior lows   "..table.concat(trail,"  /  "),.78,.86,.92)
        end
        if A.target then
            GameTooltip:AddLine(A.className(A.target.class).." / "..A.specName(A.target.spec).." at level "..A.target.level, .45,.93,.80)
            if A.target.fromLevel and A.target.level<A.target.fromLevel then GameTooltip:AddLine("Endgame build intended for level "..A.target.fromLevel.."+; weights may reflect that level.",1,.8,.44,true) end
            if not v.unscored and v.estimate and v.scoreSource~="pawn" then GameTooltip:AddLine("Estimated from FLB weights. Caps, procs, racials and some effects are not modeled.",1,.8,.44,true) end
        elseif A.alt then GameTooltip:AddLine("Duo scores for "..A.who..". Other addons may show your own spec.",1,.8,.44,true) end
        if v.unscored then GameTooltip:AddLine("Saved using another score; not re-evaluated for this profile.",1,.8,.44,true) end
        if v.scoreSource=="pawn" and not v.unscored then GameTooltip:AddLine("Duo Pawn-weight estimate. Not a full simulation; caps, procs, sets and some effects are not modeled.",1,.8,.44,true) end
        GameTooltip:AddLine("Right-click to pin. Alt-click to mark or undo.",1,.8,.44)
        GameTooltip:Show()
    end)
    if not ok then
        tipOff(b) A.lastError=tostring(err) A.db.noTips=true tips.txt:SetText("Tips off")
        A.say("Tooltip error. Item previews disabled. Type /duoauction tips to restore.",true)
    end
end
for i=1,perPage do
    local b=CreateFrame("Button",nil,p)
    at(b,18,224+(i-1)*45,548,42)
    local l=i%2==1 and 1 or .78
    skin(b,"Row",.10*l,.148*l,.208*l)
    skin(b,"Row",.44,.86,.77,"HIGHLIGHT"):SetAlpha(.12)
    b:RegisterForClicks("LeftButtonUp","RightButtonUp")
    b:SetScript("OnClick",rowClick)
    b:SetScript("OnEnter",itemTip)
    b:SetScript("OnLeave",tipOff) b:SetScript("OnHide",tipOff)
    local mark=CreateFrame("Button",nil,b)
    at(mark,2,9,26,24)
    mark.icon=skin(mark,"Mark")
    mark:SetScript("OnClick",function() pin(b.item) end)
    hint(mark,"Pin or unpin this item.")
    b.mark=mark
    b.icon=b:CreateTexture(nil,"ARTWORK")
    at(b.icon,32,6,30,30) b.icon:SetTexCoord(.07,.93,.07,.93)
    b.nameLabel=label(b,71,4,202,14)
    b.slot=label(b,71,23,213,11,"LEFT","",muted)
    b.required=label(b,276,14,43,13,"RIGHT","",muted)
    b.gain=label(b,326,14,86,14,"RIGHT","",mint)
    b.price=label(b,418,14,120,12,"RIGHT")
    rows[i]=b b:Hide()
end
local function ageLabel(s)
    if not s then return "No saved scan" end
    local age=s.stamp and math.max(0,A.now()-s.stamp)
    local text=not age and "age unknown" or age<60 and "just now" or age<3600 and math.floor(age/60).." min ago" or age<86400 and math.floor(age/3600).." h ago" or math.floor(age/86400).." d ago"
    return ((A.alt or A.db.index==1) and "Latest" or "Previous").."  /  "..text
end
function A.status()
    local s=A.current()
    if A.view=="Shopping" then
        age:SetText((ageLabel(A.market.latest):gsub("^Previous","Latest")))
    elseif A.view=="Bought" then age:SetText("Recorded purchases")
    else age:SetText(ageLabel(s)) end
    local remain=A.remaining()
    local busy=A.busy()
    scan.txt:SetText(busy and "Stop" or "Scan AH")
    if busy then scan.bg:SetVertexColor(.49,.2,.19) scan.txt:SetTextColor(1,.9,.84)
    else scan.bg:SetVertexColor(.39,.87,.74) scan.txt:SetTextColor(.02,.13,.14) end
    clock:SetText(remain>0 and string.format("Next   %02d:%02d",math.floor(remain/60),remain%60) or (A.open and "At auctioneer" or "Away from AH"))
    history.txt:SetText(A.db.index==1 and "Previous scan" or "Latest scan")
    if A.confirm and GetTime()>A.confirm then A.confirm=nil reload.txt:SetText("Save & reload") end
    external.txt:SetText(A.db.auctionator and "Auctionator history ON" or "Auctionator history OFF")
    auto.txt:SetText(A.db.closeAfter and "Close after scan ON" or "Close after scan OFF")
    dock.txt:SetText(A.db.docked and "AH dock ON" or "AH dock OFF")
    live:SetShown(A.open and not busy or false)
    live.txt:SetText(A.pending and "Waiting..." or A.fresh and "Close AH" or A.quote and (A.quote.id and ("Buy "..A.gold(A.quote.price).."g") or "Checking...") or "Live price")
    local m=A.message
    if m~=A.statusLast then
        A.statusLast=m A.statusUntil=GetTime()+(A.warning and 10 or 6)
    end
    if not busy and not A.planning and m and GetTime()>(A.statusUntil or 0) then
        A.message=nil m=nil A.statusLast=nil
    end
    if A.closeFailed then m="Close the AH manually, then speak to the auctioneer again."
    elseif A.closingUntil then m="Closing the auction house..."
    elseif A.fresh and not busy then m="Close and reopen the AH before comparing gear or buying."
    elseif A.quote and A.quote.id then m=A.quote.row.name.."   /   "..A.money(A.quote.price).."   /   Click Buy to confirm." end
    if A.planning and A.view=="Plan" then m="Finding the best combination..." end
    if not m and (A.view=="Browse" or A.view=="Deals" or A.view=="Plan") then
        local high=A.high
        if A.view=="Deals" then local _,hi=A.parseLevel(A.dealLevel) high=hi
        elseif A.view=="Plan" then local _,hi=A.planRange() high=hi end
        if s and not s.levels then m="Legacy scan. Use Tools > Recover or Scan AH to add levels."
        elseif s and high and high>A.viewLevel() and not s.future then
            m=s.scoreSource=="pawn" and "Pawn scales are level-specific. Select a matching level profile." or "Update Forever Leveling BiS and recover or scan for future gear."
        end
    end
    m=A.invalid or m
    local visible=m~=nil
    status:SetShown(visible)
    age:SetShown(not visible) clock:SetShown(not visible) footer:SetShown(not visible)
    if A.view=="Supplies" and A.supplyStatus then A.supplyStatus(m,remain,busy) end
    if visible then
        status:SetText(m)
        if A.invalid or (A.message and A.warning) then status:SetTextColor(1,.76,.42)
        else status:SetTextColor(.68,.9,.86) end
    end
end
function A.draw()
    local d=A.db
    local list=A.list or {}
    local total=math.max(1,math.ceil(#list/perPage))
    d.page=math.min(total,math.max(1,d.page))
    if A.view=="Browse" then d.gearPage=d.page end
    pages:SetText(d.page.." / "..total)
    local s=A.current()
    local deal=A.view=="Deals"
    if A.view=="Shopping" then
        empty:SetText("Your shopping list is empty") sub:SetText("Right-click an upgrade or save a budget plan.")
    elseif A.view=="Bought" then
        empty:SetText("No purchases recorded") sub:SetText("Auction wins appear here. Alt-click an item to mark it bought.")
    elseif not s and A.target then
        empty:SetText(A.busy() and "Scoring selected build..." or "No build results yet")
        sub:SetText(A.busy() and "Using cached listings. No new scan needed." or "Use Tools > Rescore or Scan AH if no saved listings exist.")
    elseif not s then
        empty:SetText("Find your next upgrade")
        sub:SetText(A.market.latest and "Use Tools > Score shared to use the latest account scan." or "Click Scan AH at the auctioneer, then browse anywhere.")
    elseif A.view=="Plan" then
        empty:SetText(A.planning and "Comparing combinations..." or "What can you get for your gold?")
        sub:SetText(A.planning and "You can switch tabs while the plan runs." or "Enter total gold and level, then click Best plan.")
    elseif deal and not A.db.auctionator and #A.market.scans<4 then
        empty:SetText("Building your price history")
        sub:SetText("Deals need three previous prices for the same item.")
    elseif A.alt and not A.target then
        empty:SetText("No matches for "..A.who) sub:SetText("Check the filters or use Score shared while logged in as "..A.who..".")
    else
        empty:SetText(deal and "No matching deals" or "No matching upgrades")
        sub:SetText("Try Clear or change the level range or price.")
    end
    empty:SetShown(#list==0) sub:SetShown(#list==0)
    local use=A.order()
    itemHeader:SetText(deal and "ITEM  /  USUAL PRICE" or "ITEM")
    levelHead.text:SetText(deal and "SAVING" or "REQ LV")
    gainHead.text:SetText(use=="Value" and "PTS / G" or (use=="Points" or A.target and not A.target.character) and "POINTS" or "UPGRADE")
    local function tint(b,on)
        local c=on and mint or muted b.text:SetTextColor(c[1],c[2],c[3])
    end
    tint(levelHead,use=="Level" or use=="Discount") tint(costHead,use=="Price")
    tint(gainHead,use=="Upgrade" or use=="Points" or use=="Value")
    for i,b in ipairs(rows) do
        local v=list[(d.page-1)*perPage+i]
        if b.item~=v then tipOff(b) end
        b.item=v b:SetShown(v~=nil)
        if v then
            b.icon:SetTexture(v.icon or 134400)
            b.nameLabel:SetText(v.name)
            local color=v.link:match("|c%x%x(%x%x%x%x%x%x)")
            if color then b.nameLabel:SetTextColor(.33+.67*tonumber(color:sub(1,2),16)/255,.33+.67*tonumber(color:sub(3,4),16)/255,.33+.67*tonumber(color:sub(5,6),16)/255)
            else b.nameLabel:SetTextColor(.9,.95,1) end
            local details=v.slot
            if (v.count or 1)>1 then details=details.."   x"..v.count end
            local state=A.owned(v)
            if deal and v.typical then
                details=(v.source or v.slot).."   /   "..A.money(math.floor(v.typical+.5)).."   /   Lv "..(v.req or "?")
            end
            if v.virtual then state="Baseline" end
            if state then details=details.."   |cffffce7a"..state.."|r"
            elseif not deal and A.isDeal(v) then details=details.."   |cff78f2c3-"..math.floor(100*A.discount(v)+.5).."% vs median|r" end
            b.slot:SetText(details) b.price:SetText(v.absent and "|cffacbac9No listing|r" or A.money(v.price))
            b.required:SetText(deal and string.format("%.0f%%",100*(A.discount(v) or 0)) or v.req and tostring(v.req) or "?")
            local c=deal and mint or (v.req and v.req>A.viewLevel()) and amber or muted
            b.required:SetTextColor(c[1],c[2],c[3])
            b.mark.icon:SetAlpha(A.person.stars[A.starKey(v)] and 1 or .22)
            local gain=use=="Value" and string.format("%.2f",10000*v.delta/v.price) or use=="Points" and string.format("+%.2f",v.delta)
            b.gain:SetText(v.unscored and "--" or gain or (v.gain and string.format("+%.1f%%",v.gain) or A.target and not A.target.character and string.format("%.2f",v.delta) or "|cffffcf73New|r"))
        end
    end
end
function A.render()
    local d=A.settings()
    local view=A.view
    local buying=view=="Shopping" or view=="Bought"
    local deals=view=="Deals"
    search:SetShown(view=="Browse" or deals)
    planner:SetShown(view=="Plan") cart:SetShown(buying)
    for id,b in pairs(tabs) do
        local selected=id==view or (buying and id=="Shopping")
        local c=selected and mint or muted
        b.bar:SetShown(selected) b.txt:SetTextColor(c[1],c[2],c[3])
    end
    placeholders()
    character.txt:SetText(A.target and not A.target.character and "Preview  >" or A.who.."  >")
    active(character,A.alt~=nil)
    local caption=A.target and A.specName(A.target.spec) or "Build"
    if #caption>13 then caption=caption:sub(1,11).."..." end
    buildSelect.txt:SetText(caption.." >")
    active(buildSelect,A.target~=nil)
    build.txt:SetText(A.planning and "Stop plan" or "Best plan")
    build.bg:SetVertexColor(.16,.41,.38)
    active(save,A.plan~=nil)
    active(saved,view=="Shopping") active(purchased,view=="Bought")
    source.txt:SetText(sourceTitles[A.db.planSource].."   >")
    tips.txt:SetText(A.db.noTips and "Tips off" or "Tips on")
    if A.db.noTips then for _,b in ipairs(rows) do tipOff(b) end end
    slot.txt:SetText(d.slot.."   >")
    order.txt:SetText("Sort   "..d.order.."   >")
    for i,b in ipairs(cats) do active(b,A.categories[i]==d.slot) end
    local count=0
    for k,b in pairs(flags) do
        active(b,d[k])
        if d[k] then count=count+1 end
    end
    more.txt:SetText(count>0 and "Filters ("..count..")" or "Filters")
    active(more,count>0)
    if A.supplyPanel then A.supplyPanel:SetShown(view=="Supplies") end
    if view=="Supplies" then A.supplyRender() A.status() return end
    A.filter()
    local snap=A.current()
    local hintText="Right-click to save an item to Shopping."
    if A.target then
        hintText=A.className(A.target.class).." / "..A.specName(A.target.spec).."  /  Lv "..A.target.level..(snap and snap.estimate and "  /  Est." or "")..(not A.target.character and "  /  Preview" or "")
    elseif deals then
        hintText="At least 20% below median   /   "..#A.market.scans..(#A.market.scans==1 and " scan" or " scans")
    elseif A.alt then
        hintText="Saved scores only. Refresh on "..A.who.."."
    elseif snap and snap.profile then
        hintText=snap.profile.."    /    Scored at level "..snap.level
    elseif A.gearProfiles.active() then
        local scale=A.gearProfiles.active()
        hintText=scale.level~=A.playerLevel() and ("Pawn scale is for level "..scale.level.."; import matching weights.") or ("Pawn: "..scale.name.."  /  Lv "..scale.level.."  /  Score shared")
    elseif not A.api() then
        hintText="Gear scoring: import Pawn weights in Tools or enable FLB."
    end
    searchHint:SetText(hintText)
    footer:SetText(A.alt and not A.target and "Saved profile" or (#(A.list or {}).." found  /  Right-click to save"))
    if buying then
        if view=="Shopping" then
            cartTotal:SetText("To buy    "..A.money(A.listCost))
            cartHint:SetText(A.missing.." missing    /    Right-click to remove. Alt-click to mark bought.")
        else
            cartTotal:SetText(#A.list.." recorded")
            cartHint:SetText("Alt-click undoes. Shift-right-click sets a slot baseline.")
        end
        footer:SetText("Latest saved prices")
    elseif view=="Plan" then
        local t=A.plan
        stretch:SetShown(A.other~=nil)
        if A.other then
            stretch.txt:SetText(t.extra and "Back to budget" or string.format("+%sg for +%.1f pts  >",A.gold(A.other.price-t.cap),A.other.delta-t.delta))
        end
        if t then
            planSummary:SetText(string.format("%d items  %sg  +%.2f pts  %s%s",#t.rows,A.gold(t.price),t.delta,A.planLevelLabel(),t.extra and "  Preview" or ""))
        elseif A.planning then planSummary:SetText("Comparing prices and slot scores...")
        elseif A.db.planSource=="All" then planSummary:SetText(A.planLevelLabel().."  /  All gear, owned items excluded.")
        elseif A.db.planSource=="Deals" then planSummary:SetText(A.planLevelLabel().."  /  Deals filters and price history.")
        else planSummary:SetText(A.planLevelLabel().."  /  Gear filters including price cap.") end
    end
    A.draw() A.status()
end
function A.show()
    local d=A.db
    local scale=math.min(1,UIParent:GetHeight()/(H+20),UIParent:GetWidth()/(W+20))
    p:SetScale(scale)
    p:ClearAllPoints() p:SetPoint("RIGHT",UIParent,"RIGHT",-16,0)
    if d.docked and A.open and AuctionHouseFrame then
        p:ClearAllPoints() p:SetPoint("TOPLEFT",AuctionHouseFrame,"TOPRIGHT",8,0)
    elseif d.x and d.y then
        p:ClearAllPoints()
        p:SetPoint("CENTER",UIParent,"BOTTOMLEFT",d.x*UIParent:GetWidth()/scale,d.y*UIParent:GetHeight()/scale)
    end
    A.sync() A.render() p:Show()
end
p:SetScript("OnHide",function() A.quote=nil closeMenus() blur() end)
