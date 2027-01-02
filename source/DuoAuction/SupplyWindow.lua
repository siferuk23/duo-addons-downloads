local _,A=...
local S,U=A.supplies,A.ui
local at,skin,label,btn,input,line,active,hint,tipOff=U.at,U.skin,U.label,U.btn,U.input,U.line,U.active,U.hint,U.tipOff
local p=CreateFrame("Frame",nil,A.panel)
-- Overlay the existing page only, leaving the shared character/build picker
-- and scan button accessible. The parent's Tools menu remains above us.
at(p,12,88,560,578)
p:SetFrameLevel(A.panel:GetFrameLevel()+5)
local bg=p:CreateTexture(nil,"BACKGROUND")
bg:SetAllPoints(p) bg:SetColorTexture(.043,.075,.111,1)
p:EnableMouse(true) p:Hide()
A.supplyPanel=p
local page=1
local read
local dirty=true
local job=nil
local rows,shown={},{}
local total=0
local inputs={}
local menus={}
local function hideMenus() for _,m in ipairs(menus) do m:Hide() end end
local function blur()
    hideMenus()
    for _,b in ipairs(inputs) do b:ClearFocus() end
end
A.supplyBlur=blur
local function invalidate()
    dirty=true job=nil rows={} shown={} page=1
end
A.supplyInvalidate=invalidate
function A.supplyStop() job=nil dirty=false end
local function dropdown(x,y,w,choices,key)
    local menu=CreateFrame("Frame",nil,p)
    at(menu,x,y+31,w,#choices*25+8)
    menu:SetFrameLevel(p:GetFrameLevel()+10)
    skin(menu,"Window") menu:EnableMouse(true) menu:Hide()
    menus[#menus+1]=menu
    local b=btn(p,x,y,w,30,"",function()
        local was=menu:IsShown() blur()
        if not was then menu:Show() end
    end)
    for i,value in ipairs(choices) do
        local v=value
        btn(menu,4,4+(i-1)*25,w-8,24,v,function()
            hideMenus() if not read() then return end S.settings()[key]=v invalidate() A.supplyRender()
        end)
    end
    return b
end
local mode={}
for i,v in ipairs({"Explore","Budget kit","Saved"}) do
    local value=v
    mode[v]=btn(p,8+(i-1)*181,8,177,29,v,function()
        blur() if not read() then return end S.settings().mode=value invalidate() A.supplyRender()
    end)
end
label(p,8,46,128,10,"LEFT","ACTIVITY",U.muted)
label(p,142,46,111,10,"LEFT","ROLE",U.muted)
label(p,260,46,130,10,"LEFT","CATEGORY",U.muted)
label(p,400,46,73,10,"LEFT","LEVEL",U.muted)
label(p,480,46,72,10,"LEFT","HOURS",U.muted)
local activity=dropdown(8,60,127,S.activities,"activity")
local role=dropdown(142,60,111,S.roles,"role")
local category=dropdown(260,60,133,S.categories,"category")
-- Category dropdown deliberately wide enough for its longest label.
local level=input(400,60,73,2,p)
local hours=input(480,60,72,4,p)
local auto=label(level,8,8,60,12,"LEFT","Auto",U.muted)
level:HookScript("OnEditFocusGained",function() auto:Hide() end)
level:HookScript("OnEditFocusLost",function() auto:SetShown(level:GetText()=="") end)
level:SetScript("OnTextChanged",function(self) auto:SetShown(self:GetText()=="" and not self:HasFocus()) end)
hint(level,"Blank = selected character or build level. Enter a number from 1 to 60. Click Refresh to apply.")
hint(hours,"Hours to plan, from 0.25 to 8. Click Refresh to apply.")
local gold=input(82,99,83,16,p)
inputs={level,hours,gold}
label(p,8,108,72,11,"LEFT","Budget (g)",U.muted)
local refresh=btn(p,173,99,100,30,"Refresh",function() end,"Recalculate using the saved listings and current bag counts. Does not request a scan.")
local sort=btn(p,280,99,136,30,"",function()
    local d=S.settings()
    d.sort=({Value="Effect",Effect="Price",Price="Value"})[d.sort or "Value"]
    if read() then invalidate() A.supplyRender() end
end,"Sort by estimated usefulness per gold, estimated effect, or full planned cost. Equal ranks put the cheapest whole-stack total first.")
local save=btn(p,423,99,129,30,"Save kit",function()
    local d=S.settings()
    if d.mode~="Budget kit" or job or dirty then return A.say("Open Budget kit and wait for recommendations first.",true) end
    local ctx=S.context()
    local saved=S.saved(ctx)
    for _,r in ipairs(shown) do saved[r.id]={name=r.name,link=r.link,icon=r.icon,need=r.need} end
    A.say("Supply kit saved. Open Saved to view it.")
end,"Save selected item quantities to your chosen character/build.")
local services=btn(p,423,99,129,30,"Enchant help",function(self)
    local d=S.settings()
    local ctx=S.context()
    local lv=tonumber(d.level) or ctx.level
    local r=d.role=="Auto" and S.role(ctx.class,ctx.spec) or d.role
    GameTooltip:SetOwner(self,"ANCHOR_TOP")
    GameTooltip:SetText("Enchanter service ideas",.45,.93,.80)
    GameTooltip:AddLine("Ask for a quote. Services are not auction listings and have no estimated price here.",.86,.91,.96,true)
    if lv<50 then
        GameTooltip:AddLine("Levelling: choose inexpensive enhancements for gear you will keep. Consider armor kits, boots movement speed, and affordable role stats.",.86,.91,.96,true)
        if ctx.class=="WARRIOR" then GameTooltip:AddLine("Ask about Enchant Weapon - Recovery; check current weapon eligibility and price.",.86,.91,.96,true) end
    else
        GameTooltip:AddLine("At 50–60, consider upgrades on gear you expect to retain.",.86,.91,.96,true)
        if ctx.class=="DRUID" and (r=="Agility" or r=="Tank") then GameTooltip:AddLine("Feral: ask about Superior Impact (two-hand) and necklace Agility.",.86,.91,.96,true)
        elseif r=="Melee" and (ctx.class=="WARRIOR" or ctx.class=="ROGUE") then GameTooltip:AddLine("Ask about Enchant Weapon - Crusader for a long-term weapon.",.86,.91,.96,true)
        elseif r=="Caster" and ctx.class=="MAGE" then GameTooltip:AddLine("Ask about Spellblasting (two-hand) or Revelation (one-hand).",.86,.91,.96,true)
        elseif r=="Ranged" then GameTooltip:AddLine("Compare scopes on a long-term ranged weapon, plus agility enchants.",.86,.91,.96,true) end
    end
    local wanted={Melee="Strength / hit",Agility="Agility / attack power",Ranged="Agility / ranged power",Caster="Spell power / intellect",Healer="Healing / mana regeneration",Tank="Stamina / armor / defense"}
    GameTooltip:AddLine("Prioritise: "..(wanted[r] or "appropriate role stats")..".",.45,.93,.80,true)
    GameTooltip:AddLine("Check target gear level, slots, reputation, profession requirements and server patch. These are examples, not a verified service list.",1,.8,.46,true)
    GameTooltip:Show()
end)
services:SetScript("OnLeave",tipOff) services:SetScript("OnHide",tipOff)
local info=label(p,9,140,542,12,"LEFT","",U.mint)
local advice=label(p,9,159,542,11,"LEFT","",U.muted)
local status=label(p,8,556,544,11,"LEFT","",U.muted)
local empty=label(p,18,303,524,14,"CENTER","",U.white)
local sub=label(p,18,329,524,11,"CENTER","",U.muted)
label(p,13,188,238,10,"LEFT","ITEM  /  ROLE ESTIMATE",U.muted)
label(p,257,188,73,10,"RIGHT","TO BUY",U.muted)
label(p,344,188,89,10,"RIGHT","EACH FROM",U.muted)
label(p,445,188,102,10,"RIGHT","LOT COST",U.muted)
local copy=input(8,510,295,120,p)
inputs[#inputs+1]=copy
local topFood
local foodPick=btn(p,8,155,544,23,"",function()
    if topFood then copy:SetText(topFood.name) copy:SetFocus() copy:HighlightText() end
end,"Click to copy the name. Compares known dishes with eligible scanned food for this level, activity and role. Ignores the budget; picks the cheapest equal-effect listing. A guide pick may be unavailable.")
foodPick:Hide()
local copyHint=label(copy,10,8,273,12,"LEFT","Select an item to copy its name",U.muted)
copy:SetScript("OnTextChanged",function(self) copyHint:SetShown(self:GetText()=="") end)
local close=btn(p,310,510,105,30,"Close AH",function() if A.open then A.closeAH() else A.say("Visit an auctioneer to buy.",true) end end,"After a fresh scan, close and reopen the AH before manually purchasing.")
local pager=label(p,422,519,60,12,"CENTER","1 / 1",U.muted)
local function money(v) return v and A.money(v) or "—" end
local visibleRows={}
local function itemTip(b)
    if A.db.noTips or not b.item then return end
    local r=b.item
    local ok=pcall(function()
        GameTooltip:SetOwner(b,"ANCHOR_LEFT")
        GameTooltip:SetHyperlink(r.link or ("item:"..r.id))
        GameTooltip:AddLine("Duo Auction • Supplies",.45,.93,.80)
        GameTooltip:AddLine("Required level: "..(r.req or "?").."  /  Estimated role score: "..string.format("%.1f",r.score or 0),.8,.88,.95)
        if r.families then GameTooltip:AddLine("Effect groups  /  "..table.concat(r.families,", "),.45,.93,.8,true) end
        if r.category=="Enchant" then
            GameTooltip:AddLine(r.gearReq and ("Target item level "..r.gearReq.." or higher. Check slot.") or "Check gear level, weapon type and eligible slots.",1,.8,.46,true)
        end
        if r.need then GameTooltip:AddLine("Target quantity: "..r.need..(r.bag~=nil and ("  /  In bags: "..r.bag) or "  /  Bag count unavailable"),.8,.88,.95,true) end
        if r.restricted then GameTooltip:AddLine("Known skill/class restriction; omitted from automatic budget kit.",1,.8,.46,true) end
        if r.estimated then GameTooltip:AddLine("Estimated usage; actual duration and consumption may vary.",1,.8,.46,true) end
        if r.stackPrice then GameTooltip:AddLine("Lowest unit price listing: "..r.stack.." for "..money(r.stackPrice),.8,.88,.95,true) end
        if r.cost then
            GameTooltip:AddLine("Buy "..r.cost.qty.." in whole stacks: "..money(r.cost.cost),.45,.93,.80)
            local counts={}
            for _,lot in ipairs(r.cost.stacks) do
                local k=lot.qty.." × "..A.gold(lot.price).."g"
                counts[k]=(counts[k] or 0)+1
            end
            for k,n in pairs(counts) do GameTooltip:AddLine(n.." listing(s) of "..k,.8,.88,.95) end
        else GameTooltip:AddLine("Not enough matching listings in the saved scan.",1,.8,.46,true) end
        GameTooltip:AddLine("Check live price, class, item, profession and effect restrictions before purchase.",1,.8,.46,true)
        GameTooltip:AddLine("Left-click to copy  /  Right-click to save or remove.",.8,.88,.95)
        GameTooltip:Show()
    end)
    if not ok then tipOff(b) end
end
for i=1,7 do
    local b=CreateFrame("Button",nil,p)
    at(b,8,205+(i-1)*42,544,39)
    skin(b,"Row",.10,.15,.208)
    skin(b,"Row",.44,.86,.77,"HIGHLIGHT"):SetAlpha(.13)
    b.icon=b:CreateTexture(nil,"ARTWORK") at(b.icon,6,5,29,29)
    b.name=label(b,42,3,238,13,"LEFT","")
    b.detail=label(b,42,21,219,11,"LEFT","",U.muted)
    b.quantity=label(b,255,12,68,12,"RIGHT","",U.white)
    b.unit=label(b,328,12,97,11,"RIGHT","",U.muted)
    b.cost=label(b,435,12,104,12,"RIGHT","",U.mint)
    b:RegisterForClicks("LeftButtonUp","RightButtonUp")
    b:SetScript("OnEnter",itemTip) b:SetScript("OnLeave",tipOff) b:SetScript("OnHide",tipOff)
    b:SetScript("OnClick",function(self,button)
        local r=self.item if not r then return end
        if button=="RightButton" then
            local list=S.saved(S.context())
            if list[r.id] then list[r.id]=nil else list[r.id]={name=r.name,icon=r.icon,link=r.link,need=r.need} end
            A.supplyRender() return
        end
        if IsShiftKeyDown and IsShiftKeyDown() and r.link and ChatEdit_InsertLink and ChatEdit_InsertLink(r.link) then return end
        if not A.itemName(r.name) then
            S.identity(r)
            if not A.itemName(r.name) then return A.say("Item name is still loading. Click Refresh and try again.",true) end
            A.supplyRender()
        end
        copy:SetText(r.name) copy:SetFocus() copy:HighlightText()
        A.say("Ctrl+C copies the name. Check the live stack price before buying.")
    end)
    visibleRows[i]=b b:Hide()
end
local function viewRows()
    local d=S.settings()
    local ctx=S.context()
    local saved=S.saved(ctx)
    shown={} total=0
    if d.mode=="Budget kit" then
        local budget=A.amount(d.gold,true) or 0
        local candidates={}
        for _,r in ipairs(rows) do if r.category~="Enchant" or d.category=="Enchant" then candidates[#candidates+1]=r end end
        shown,total=S.budget(candidates,budget)
    elseif d.mode=="Saved" then
        local got={}
        for _,r in ipairs(rows) do if saved[r.id] then
            local v=A.market.supplies and A.market.supplies.items[r.id]
            local q={} for k,val in pairs(r) do q[k]=val end
            saved[r.id].name=r.name saved[r.id].icon=r.icon saved[r.id].link=r.link
            q.need=saved[r.id].need or r.need
            if v then q.cost=S.lotCost(v.lots,math.max(0,q.need-(q.bag or 0))) end
            shown[#shown+1]=q got[r.id]=true
        end end
        for id,r in pairs(saved) do
            if not got[id] then
                r.id=id S.identity(r)
                shown[#shown+1]={id=id,name=r.name,link=r.link,icon=r.icon,need=r.need,category="Review",score=0,missing=true}
            end
        end
        for _,r in ipairs(shown) do if r.cost then total=total+r.cost.cost end end
    else
        for _,r in ipairs(rows) do shown[#shown+1]=r end
    end
    if d.mode~="Budget kit" then
        S.sort(shown,d.sort or "Value")
    end
end
local function draw()
    local d=S.settings()
    local ctx=S.context()
    ctx.level=tonumber(d.level) or ctx.level
    local roleName=d.role=="Auto" and S.role(ctx.class,ctx.spec) or d.role
    local saved=S.saved(ctx)
    topFood=nil
    if (d.category=="Food" or d.category=="All supplies") and d.mode~="Saved" then
        topFood=S.bestFood(ctx,roleName,d.activity,rows)
    end
    advice:SetShown(not topFood)
    foodPick:SetShown(topFood~=nil)
    if topFood then
        foodPick.txt:SetText("Best food  /  "..topFood.name.."  /  "..(topFood.id and "Scanned" or "Guide").."  /  Any price")
    end
    local pages=math.max(1,math.ceil(#shown/7))
    page=math.min(pages,math.max(1,page))
    pager:SetText(page.." / "..pages)
    empty:SetShown(#shown==0) sub:SetShown(#shown==0)
    if job or dirty and A.market.supplies then
        empty:SetText("Checking item effects...")
        sub:SetText("Uses saved prices. You can continue playing.")
    elseif d.category=="Enchant" and d.mode~="Saved" then
        local suggestions={Melee="Attack power kit or weapon damage",Agility="Agility enchant or attack power kit",Ranged="Ranged scope or agility enchant",Tank="Stamina enchant or armour kit",Caster="Spell power kit or intellect enchant",Healer="Healing, intellect or mana regeneration"}
        empty:SetText(suggestions[roleName] or "Ask an enchanter for a quote")
        if d.mode=="Budget kit" then sub:SetText("No priced kit fits. Open Explore for alternatives and Enchant help.")
        elseif not A.market.supplies then sub:SetText("Scan AH for tradeable kits. Ask an enchanter for direct services.")
        else sub:SetText("No matching listings. Try a new scan or click Enchant help.") end
    elseif not A.market.supplies and d.mode~="Saved" then
        empty:SetText("No supply scan yet")
        sub:SetText("Scan AH once, or use Tools > Recover at the auctioneer.")
    elseif d.mode=="Saved" then
        empty:SetText("No saved supplies")
        sub:SetText("Right-click an item or save a budget kit.")
    else
        empty:SetText("No matching recommendations")
        sub:SetText("Try All supplies, another activity or Refresh after item data loads.")
    end
    for i,b in ipairs(visibleRows) do
        local r=shown[(page-1)*7+i]
        if r~=b.item then tipOff(b) end
        b.item=r b:SetShown(r~=nil)
        if r then
            b.icon:SetTexture(r.icon or 134400)
            b.name:SetText((saved[r.id] and "|cff74ebcc◆|r " or "")..(r.name or ("Item #"..r.id.." (loading)")))
            b.detail:SetText(r.missing and "Not in current recommendations" or r.category.."  /  Lv "..r.req.."  /  "..(r.restricted and "Check use" or r.score==0 and "Review" or string.format("%.1f",r.score).." pts"))
            b.quantity:SetText(r.cost and tostring(r.cost.qty) or r.missing and "Review" or "—")
            b.unit:SetText(r.unit and money(math.ceil(r.unit)) or "—")
            b.cost:SetText(r.cost and (r.cost.cost==0 and "In bags" or money(r.cost.cost)) or "No quote")
        end
    end
    if d.mode=="Budget kit" and not job then
        info:SetText(#shown.." types  /  "..money(total).." of "..money(A.amount(d.gold,true) or 0).."  /  Whole stacks")
    elseif d.mode=="Saved" and not job then info:SetText(#shown.." saved  /  Known cost "..money(total))
    end
end
function A.supplyTurn(delta) page=page+delta draw() end
btn(p,485,510,31,30,"<",function() A.supplyTurn(-1) end)
btn(p,521,510,31,30,">",function() A.supplyTurn(1) end)
line(p,8,548,544,1,.18,.25,.31)
read=function()
    local d=S.settings()
    local l=level:GetText():match("^%s*(.-)%s*$")
    local n=tonumber(l)
    local h=tonumber(hours:GetText())
    local g,ok=A.amount(gold:GetText(),true)
    if l~="" and (not n or n~=math.floor(n) or n<1 or n>60) then A.say("Enter a level from 1 to 60, or leave blank for Auto.",true) return false end
    if not h or h<.25 or h>8 then A.say("Enter a session between 0.25 and 8 hours.",true) return false end
    if not ok then A.say("Enter a gold budget, e.g. 5 or 2g 50s.",true) return false end
    d.level=l d.hours=tostring(h) d.gold=g and gold:GetText() or "0" return true
end
local function start()
    blur()
    if read() then invalidate() A.supplyRender() end
end
refresh:SetScript("OnClick",start)
for _,b in ipairs({level,hours,gold}) do b:SetScript("OnEnterPressed",start) end
p:SetScript("OnHide",function() blur() end)
p:EnableMouseWheel(true)
p:SetScript("OnMouseWheel",function(_,d) A.supplyTurn(d>0 and -1 or 1) end)
function A.supplyRender()
    local d=S.settings()
    local ctx=S.context()
    ctx.level=tonumber(d.level) or ctx.level
    local currentRole=d.role=="Auto" and S.role(ctx.class,ctx.spec) or d.role
    activity.txt:SetText(d.activity.."  >")
    role.txt:SetText((d.role=="Auto" and "Auto: "..currentRole or d.role).." >")
    category.txt:SetText(d.category.." >")
    sort.txt:SetText("Sort: "..(d.sort or "Value"))
    for k,b in pairs(mode) do active(b,k==d.mode) end
    save:SetShown(d.mode=="Budget kit")
    services:SetShown(d.mode~="Budget kit" and d.category=="Enchant")
    if not level:HasFocus() then level:SetText(d.level) end
    auto:SetShown(level:GetText()=="" and not level:HasFocus())
    if not hours:HasFocus() then hours:SetText(d.hours) end
    if not gold:HasFocus() then gold:SetText(d.gold) end
    info:SetText(A.className(ctx.class).."  /  "..(ctx.spec and A.specName(ctx.spec) or currentRole).."  /  Lv "..ctx.level..(ctx.current and "  /  Bags included" or "  /  Preview"))
    local tips={Tank="Enchants: stamina, armor, defense and threat; verify slot and level.",Agility="Enchants: agility, attack power, hit; verify slot and level.",Melee="Enchants: strength, hit, weapon damage; verify slot and level.",Ranged="Enchants: agility, ranged power, scope; verify weapon and level.",Healer="Enchants: healing, mana regeneration, intellect; verify slot and level.",Caster="Enchants: spell power, hit, intellect; verify slot and level."}
    advice:SetText(d.category=="Enchant" and tips[currentRole] or d.mode=="Budget kit" and "Checks known overlaps. Select Enchant for a separate kit." or "Role estimates only. Hover for effects, quantities and full stack breakdown.")
    if dirty and not job then
        dirty=false rows={} shown={}
        local snap=A.market.supplies
        if snap then
            local queue={} for _,v in pairs(snap.items) do queue[#queue+1]=v end
            job={queue=queue,i=1,ctx=ctx,settings=A.copy(d),missing=0}
        end
    end
    if not job then viewRows() end
    draw()
end
function A.supplyTick()
    if dirty and not job then A.supplyRender() end
    if not job then return end
    local j=job
    local t=debugprofilestop and debugprofilestop()
    for _=1,10 do
        local v=j.queue[j.i]
        if not v then
            job=nil viewRows() draw()
            if j.missing>0 then A.say(j.missing.." items without readable effects/levels. Refresh after item data loads.") end
            return
        end
        local m,link=S.meta(v)
        if m then
            if link then v.link=link end
            if j.settings.category=="All supplies" or j.settings.category==m.category or j.settings.mode=="Saved" then
                local r=S.row(v,m,j.ctx,j.settings)
                if r then rows[#rows+1]=r end
            end
        else j.missing=j.missing+1 end
        j.i=j.i+1
        if t and debugprofilestop()-t>2 then break end
    end
end
function A.supplyStatus(message,remain,busy)
    local snap=A.market.supplies
    local age=snap and (snap.stamp and math.max(0,math.floor((A.now()-snap.stamp)/60)).."m ago" or "age unknown") or "No scan"
    local clock=remain>0 and string.format("Next scan %02d:%02d",math.floor(remain/60),remain%60) or (A.open and "At auctioneer" or "Away from AH")
    close:SetShown(A.open and A.fresh and not busy or false)
    if busy and message then status:SetText(message)
    elseif job then status:SetText("Checking "..(job.i-1).." / "..#job.queue.."  /  "..age.."  /  "..clock)
    else status:SetText(message or (age.."  /  "..clock.."  /  Cached prices")) end
end
