local _,A=...
local driver=CreateFrame("Frame")
local nextClock=0
for _,e in ipairs({"ITEM_SEARCH_RESULTS_UPDATED","AUCTION_HOUSE_PURCHASE_COMPLETED","AUCTION_HOUSE_SHOW_ERROR"}) do pcall(driver.RegisterEvent,driver,e) end
local function report(err)
    A.lastError=tostring(err)
    A.job=nil A.wait=nil A.planning=nil
    A.message="Processing stopped. Previous results kept. See /duoauction debug."
    A.warning=true
    pcall(A.status)
end
local function command(msg)
    local cmd=(msg or ""):lower():match("^%s*(%S*)") or ""
    if cmd=="debug" then
        local s=A.current()
        print("|cff7eebc5Duo Auction 4.3.6 beta 1|r",A.api() and (A.api().localPawn and "Pawn ready" or "FLB ready") or "No scoring profile",
             s and #s.rows or 0,"upgrades",A.remaining(),"seconds left")
        print("Auto-close",A.db.closeAfter and "ON" or "OFF",A.closeFailed and "manual close needed" or A.closingUntil and "closing" or A.fresh and "reopen needed" or "idle")
        if A.lastError then print(A.lastError) end
        return
    end
    if cmd=="pawn" or cmd=="weights" then A.show() A.openProfiles() return end
    if cmd=="tips" then
        A.db.noTips=not A.db.noTips
        A.show()
        A.say(A.db.noTips and "Item tooltips off." or "Item tooltips on.")
        return
    end
    if cmd=="resetpos" then
        A.db.x=nil A.db.y=nil
        A.panel:ClearAllPoints() A.panel:SetPoint("RIGHT",UIParent,"RIGHT",-16,0)
    end
    if cmd=="" and A.panel:IsShown() then A.panel:Hide() return end
    A.show()
    if cmd=="shared" then A.sharedScan()
    elseif cmd=="recover" then A.recover()
    elseif cmd=="rescore" then A.rescore()
    elseif cmd=="scan" then A.request()
    elseif cmd=="supplies" then A.tab("Supplies") end
end
driver:SetScript("OnUpdate",function()
    if not A.db then return end
    A.bridgeTick()
    if A.panel:IsShown() and A.view=="Supplies" then
        local ok,err=pcall(A.supplyTick)
        if not ok then A.supplyStop() A.lastError=tostring(err) A.say("Supply recommendations stopped. Click Refresh to retry.",true) end
    end
    if A.busy() then
        local ok,err=pcall(A.step)
        if not ok then report(err) end
    end
    if A.planning then
        local ok,err=pcall(A.planStep)
        if not ok then report(err) end
    end
    if A.bagsAt and GetTime()>=A.bagsAt then
        A.bagsAt=nil
        if A.supplyInvalidate then A.supplyInvalidate() end
        local ok,err=pcall(A.checkBags)
        if not ok then A.lastError=tostring(err) end
    end
    if A.panel:IsShown() and GetTime()>=nextClock then
        nextClock=GetTime()+1 A.status()
    end
end)
local function event(_,e,value)
    if e=="PLAYER_LOGIN" then
        A.init()
        A.bagsAt=GetTime()+1
        SLASH_DUOAUCTION1="/duoauction"
        SLASH_DUOAUCTION2="/duoah"
        SlashCmdList.DUOAUCTION=command
        if A.db.reopen then A.db.reopen=nil A.show() end
    elseif not A.db then return
    elseif e=="AUCTION_HOUSE_SHOW" then
        A.open=true A.dock()
        if not A.busy() then A.message=nil end
        A.show()
        if not A.api() then A.say("Gear scoring needs Forever Leveling BiS. Supplies can scan independently.",true) end
    elseif e=="AUCTION_HOUSE_CLOSED" then
        if A.closingUntil then print("|cff74edccDuo Auction|r  AH closed. Speak to the auctioneer again or type /duoauction anywhere.") end
        A.closingUntil=nil A.closeFailed=nil
        A.open=false A.externalAt=nil A.fresh=nil A.quote=nil
        -- The reader still needs the AH. Scoring already-copied links can finish anywhere.
        if A.wait or (A.job and A.job.stage=="read") then
            A.cancel("Auction house closed before reading finished. Try Recover when back.")
        elseif not A.busy() then A.message=nil end
        A.panel:Hide()
    elseif e=="ITEM_SEARCH_RESULTS_UPDATED" or e=="AUCTION_HOUSE_PURCHASE_COMPLETED" or e=="AUCTION_HOUSE_SHOW_ERROR" then A.liveEvent(e,value)
    elseif e=="REPLICATE_ITEM_LIST_UPDATE" then
        if A.wait then A.received()
        elseif A.open and A.db.auctionator and not A.job and not A.planning and not A.quote and not A.pending and A.api() then
            -- Another addon (including Auctionator) supplied a new full snapshot.
            -- Recover never asks the server for a second one.
            A.externalAt=GetTime()+1.2
        end
    elseif e=="PLAYER_LEVEL_UP" then
        -- UnitLevel can still report the old level while this event fires.
        A.levelEvent=tonumber(value)
        A.bagsAt=GetTime()+.3
        if not A.alt then A.resetPlan() end
        if not A.high then A.db.page=1 end
        if A.panel:IsShown() then A.render() end
        if A.current() and not A.busy() then A.say("Level up! Use Rescore for fresh gear comparisons.") end
    elseif e=="CHAT_MSG_SYSTEM" then A.win(value)
    elseif e=="BAG_UPDATE_DELAYED" or e=="PLAYER_ENTERING_WORLD" then A.bagsAt=GetTime()+.2
    elseif e=="PLAYER_MONEY" and (A.db.affordable or A.db.bargains.affordable) then
        if A.planning or not A.plan or A.plan.price>GetMoney() then A.resetPlan() end
        if A.panel:IsShown() then A.render() end
    elseif e=="PLAYER_EQUIPMENT_CHANGED" then
        A.bagsAt=GetTime()+.2
        if not A.current() or A.busy() or A.alt then return end
        A.resetPlan()
        if A.panel:IsShown() then A.render() end
        A.say("Equipment changed. Use Rescore to compare again.")
    end
end
driver:SetScript("OnEvent",function(...)
    local ok,err=pcall(event,...)
    if not ok then report(err) end
end)
for _,e in ipairs({"PLAYER_LOGIN","PLAYER_ENTERING_WORLD","CHAT_MSG_SYSTEM","BAG_UPDATE_DELAYED","PLAYER_LEVEL_UP","AUCTION_HOUSE_SHOW","AUCTION_HOUSE_CLOSED","REPLICATE_ITEM_LIST_UPDATE","PLAYER_MONEY","PLAYER_EQUIPMENT_CHANGED"}) do
    driver:RegisterEvent(e)
end
