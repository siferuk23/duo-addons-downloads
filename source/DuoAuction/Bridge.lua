local _,A=...
local H=C_AuctionHouse
local function fail(text)
    A.quote=nil
    A.say(text,true)
end
local function manualClose()
    A.closingUntil=nil
    A.closeFailed=true
    local msg="Close the AH manually, then speak to the auctioneer again."
    print("|cffffc060Duo Auction|r  "..msg)
    A.say(msg,true)
end
function A.closeAH()
    if not A.open or A.busy() or A.pending or A.closingUntil then return end
    local close=H and H.CloseAuctionHouse or CloseAuctionHouse
    if type(close)~="function" then return manualClose() end
    -- A successful call need not mean the window closed. Wait for the
    -- matching event, which may also fire synchronously inside the call.
    A.closeFailed=nil
    A.closingUntil=GetTime()+2
    local ok,result=pcall(close)
    if A.closingUntil and (not ok or result==false) then manualClose() end
end
-- History is reference data only. Never turn an Auctionator price into an auction.
local cache={}
function A.external(v)
    local at=Auctionator
    if not (at and at.Database and at.Database.GetPriceHistory and at.Utilities and at.Utilities.DBKeyFromLink) then return end
    local k=A.starKey(v)
    local function apply(data)
        if not A.db.auctionator then return end
        v.typical=data.price v.samples=data.n v.source="Auctionator"
    end
    if cache[k] then return apply(cache[k]) end
    local done=false
    local function keys(ids)
        if done or type(ids)~="table" or not ids[1] then return end
        done=true
        pcall(function()
            local h=at.Database:GetPriceHistory(ids[1])
            local prices={}
            for i=2,math.min(#h,15) do
                local p=tonumber(h[i].minSeen)
                if p and p>0 then prices[#prices+1]=p end
            end
            local n=#prices
            if n<3 then return end
            table.sort(prices)
            cache[k]={price=(prices[math.ceil(n/2)]+prices[math.floor(n/2)+1])/2,n=n}
            apply(cache[k])
            A.historyAt=GetTime()+.35
        end)
    end
    local ok,out=pcall(at.Utilities.DBKeyFromLink,v.link,keys)
    if ok and type(out)=="table" then keys(out) end
end
function A.repriceSnapshot(s)
    if s then for _,v in ipairs(s.rows) do A.annotate(v,s.stamp) end end
end
function A.historyToggle()
    A.db.auctionator=not A.db.auctionator
    cache={}
    local s=A.current()
    if s then for _,v in ipairs(s.rows) do A.annotate(v,s.stamp) end end
    A.resetPlan() A.render()
    A.say(A.db.auctionator and "Auctionator where available. Unlabelled prices use Duo history." or "Using Duo history only.")
end
local function identity(link)
    if type(link)~="string" then return end
    local item=link:match("item:([^|]+)")
    if not item then return end
    local fields={}
    for f in (item..":"):gmatch("(.-):") do fields[#fields+1]=f end
    -- Ignore per-instance unique ID and viewer level only.
    if #fields>=9 then fields[8]="" fields[9]="" end
    return table.concat(fields,":")
end
local function quote(q)
    local best
    local n=H.GetNumItemSearchResults(q.key)
    for i=1,n do
        local v=H.GetItemSearchResultInfo(q.key,i)
        if v and v.auctionID and v.buyoutAmount and v.buyoutAmount>0
          and v.buyoutAmount<=q.row.price and not v.containsOwnerItem and not v.containsAccountItem
          and (not v.quantity or v.quantity==1) and v.itemLink and A.linkName(v.itemLink)==q.row.name
          and identity(v.itemLink)==q.identity and (not best or best.buyoutAmount>v.buyoutAmount) then best=v end
    end
    return best
end
function A.findLive(row)
    if not A.open or A.busy() or A.pending or (InCombatLockdown and InCombatLockdown()) then return end
    if not row or row.absent or A.owned(row) or not identity(row.link) then return fail("Select an available, unowned item.") end
    if A.fresh then return fail("Reopen the AH before live buys. Your scan is saved.") end
    if not H or not H.PlaceBid then return fail("Use the copy box and Blizzard Buyout on this client.") end
    local ok=pcall(function()
        local q={row=row,person=A.person,key=H.MakeItemKey(row.id),identity=identity(row.link),expires=GetTime()+10}
        A.quote=q
        local send=H.SendSellSearchQuery or H.SendSearchQuery
        assert(send(q.key,{{sortOrder=Enum.AuctionHouseSortOrder.Price,reverseSort=false}},true)~=false)
    end)
    if not ok then return fail("Live check unavailable. Copy the name to the AH instead.") end
    A.say("Checking live price for "..row.name.." ...")
end
function A.liveEvent(e,id)
    local q=A.quote
    if e=="AUCTION_HOUSE_PURCHASE_COMPLETED" then
        local t=A.pending
        if t and t.id==id then
            A.pending=nil A.intent=nil A.mark(t.person,t.row,"Bought")
            A.say("Purchased "..t.row.name..". Check your mail.")
        end
    elseif e=="AUCTION_HOUSE_SHOW_ERROR" then
        if q or A.pending then A.pending=nil fail("AH error. Check your mail and gold before retrying.") end
    elseif q and e=="ITEM_SEARCH_RESULTS_UPDATED" then
        if not id or id.itemID~=q.row.id or GetTime()>q.expires then return fail("Search changed. Select the item again.") end
        local ok,v=pcall(quote,q)
        if not ok or not v then return fail("No verified match at that price. Use the copy box for manual search.") end
        if q.id and (q.id~=v.auctionID or q.price~=v.buyoutAmount) then return fail("Listing changed. Check again.") end
        q.id=v.auctionID q.price=v.buyoutAmount
        A.say(q.row.name.."    "..A.money(q.price).."    Click Buy to confirm.")
    end
end
function A.buy()
    local q=A.quote
    if not q or not q.id or A.pending or not A.open or A.busy() or A.fresh or (InCombatLockdown and InCombatLockdown()) then return end
    A.quote=nil
    if q.person~=A.person or GetTime()>q.expires or GetMoney()<q.price or A.owned(q.row) then return fail("Check the listing and available gold again.") end
    local ok,v=pcall(quote,q)
    if not ok or not v or v.auctionID~=q.id or v.buyoutAmount~=q.price then return fail("Auction changed. No purchase sent.") end
    q.row=A.copy(q.row) q.row.price=q.price q.expires=GetTime()+15
    A.pending=q A.intent={person=q.person,row=q.row,time=GetTime()}
    local sent,answer=pcall(H.PlaceBid,q.id,q.price)
    if not sent or answer==false then A.pending=nil return fail("Buyout unavailable. Verify in the AH.") end
    A.say("Waiting for auction confirmation...")
end
function A.bridgeTick()
    if A.closingUntil and GetTime()>=A.closingUntil then manualClose() end
    if A.externalAt and GetTime()>=A.externalAt then
        A.externalAt=nil
        if A.open and A.db.auctionator and not A.busy() and not A.planning and not A.quote and not A.pending then
            A.recover()
            if A.wait then A.wait.external=true A.fresh=true end
        end
    end
    if A.historyAt and GetTime()>A.historyAt then A.historyAt=nil if A.view=="Deals" then A.render() end end
    if A.quote and GetTime()>A.quote.expires then fail("Live price expired. Check again.") end
    if A.pending and GetTime()>A.pending.expires then A.pending=nil fail("No confirmation. Check mail and gold before retrying.") end
end
