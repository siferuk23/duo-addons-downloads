local _,A=...
local key=A.starKey
local function copy(v)
    local out={}
    for k,x in pairs(v) do out[k]=x end
    return out
end
A.copy=copy
local function fromLink(link)
    if not link then return end
    local id=link:match("item:(%d+)")
    local name=A.linkName(link)
    if name and id then return id.."|"..name end
end
function A.startMarket()
    DuoAuctionMarketDB=DuoAuctionMarketDB or {}
    local realm=(GetRealmName and GetRealmName()) or "Local"
    local faction=(UnitFactionGroup and UnitFactionGroup("player")) or "Local"
    local group=realm.."|"..faction
    local market=DuoAuctionMarketDB[group] or {people={},scans={}}
    DuoAuctionMarketDB[group]=market
    A.me=(UnitName and UnitName("player")) or "Player"
    A.who=A.me A.market=market A.view="Browse"
    local person=market.people[A.me] or {cart={},bought={},owned={},stars={}}
    market.people[A.me]=person
    A.person=person
    if not A.db.newPins then
        for k in pairs(A.db.stars) do person.stars[k]=true end
        for _,s in ipairs(A.db.history) do
            for _,v in ipairs(s.rows) do
                local k=key(v)
                if person.stars[k] and not person.cart[k] then person.cart[k]=copy(v) end
            end
        end
        A.db.newPins=true
    end
    A.db.stars=person.stars
    A.checkBags()
end
-- Only completed fresh scans establish price samples. Each sample is the
-- cheapest observed buyout, never a sale. Recover and Rescore add no data.
local function history(k,stamp)
    local prices={}
    for _,scan in ipairs(A.market.scans) do
        if (not stamp or scan.stamp<stamp) and scan.values[k] then
            prices[#prices+1]=scan.values[k]
        end
    end
    return prices
end
A.history=history
local function annotate(v,stamp)
    local values=history(key(v),stamp)
    local n=#values
    v.typical=nil v.samples=n v.source=nil
    if n>=3 then
        table.sort(values)
        v.typical=(values[math.floor((n+1)/2)]+values[math.floor(n/2)+1])/2
    end
    if A.db.auctionator then A.external(v) end
end
A.annotate=annotate
function A.discount(v)
    if v.typical and not v.absent then return 1-v.price/v.typical end
end
function A.isDeal(v) return (A.discount(v) or 0)>=.199999999 end
local function repriced(v,q)
    local t=copy(v)
    t.link=q.link t.icon=q.icon t.price=q.price t.count=q.count
    t.absent=nil
    annotate(t,A.market.latest.stamp)
    return t
end
local function loadProfile(name)
    A.who=name A.person=A.market.people[name]
    A.alt=nil
    if name==A.me then return end
    local s=A.person.scored
    if not s then
        A.alt={rows={},level=A.person.gear and A.person.gear.level or 1,levels=true}
        return
    end
    local t=copy(s)
    local m=A.market.latest
    if m then
        t.rows={} t.stamp=m.stamp
        for _,v in ipairs(s.rows) do
            local q=m.raw[key(v)]
            if q then t.rows[#t.rows+1]=repriced(v,q) end
        end
    end
    A.alt=t
end
function A.switch(name)
    if A.busy() then return A.say("Finish or stop the scan before switching profiles.",true) end
    if A.pending then return A.say("Wait for the purchase confirmation.",true) end
    local names={}
    for n,p in pairs(A.market.people) do
        if n==A.me or p.scored or p.gear then names[#names+1]=n end
    end
    table.sort(names)
    if #names==1 and not name then return A.say("Log into your alt and click Score shared to add its profile.",true) end
    if not name then
        for i,n in ipairs(names) do if n==A.who then name=names[i%#names+1] break end end
    end
    if not name or not A.market.people[name] then return end
    A.quote=nil A.intent=nil
    if A.copyBox then A.copyBox:SetText("") end
    A.clearBuild()
    loadProfile(name)
    A.resetPlan() A.view=A.view=="Supplies" and "Supplies" or "Browse" A.setLevel("") A.dealLevel="" A.db.planLevel="" A.db.page=1 A.pages={}
    if A.view=="Supplies" then A.supplies.settings().level="" A.supplyInvalidate() end
    A.message=nil A.sync() A.render()
end
function A.publishScan(j,s)
    local m=A.market
    if not j.base and not j.shared then
        m.latest={stamp=s.stamp,place=s.place,raw=j.raw}
        if j.fresh and (not m.scans[1] or s.stamp>m.scans[1].stamp) then
            local prices={}
            for k,v in pairs(j.raw) do prices[k]=v.price end
            table.insert(m.scans,1,{stamp=s.stamp,values=prices})
            m.scans[14]=nil
        end
    end
    for _,v in ipairs(s.rows) do annotate(v,s.stamp) end
    if s==A.db.history[1] then
        local person=m.people[A.me]
        person.scored=s
        person.updated=A.now()
        for _,v in ipairs(s.rows) do
            local k=key(v)
            if person.stars[k] then person.cart[k]=copy(v) end
        end
    end
    if A.alt and not A.target then loadProfile(A.who) end
    A.resetPlan()
end
function A.togglePin(v)
    if not v then return end
    local k=key(v)
    local p=A.person
    if p.stars[k] then p.stars[k]=nil p.cart[k]=nil
    else p.stars[k]=true p.cart[k]=copy(v) end
    if A.planSettings().starOnly then A.resetPlan() end
    A.render()
end
function A.savePlan()
    if not A.plan then return end
    for _,v in ipairs(A.plan.rows) do
        local k=key(v)
        A.person.stars[k]=true A.person.cart[k]=copy(v)
    end
    A.pages.Shopping=1 A.tab("Shopping")
    A.say("Saved the plan to "..(A.target and not A.target.character and A.specName(A.target.spec) or A.who).."'s shopping list.")
end
function A.owned(v)
    local k=key(v)
    local p=A.person
    if p.bought[k] then return p.bought[k].reason end
    if p.owned[k] then return "Owned" end
end
function A.checkBags()
    local p=A.market.people[A.me]
    if not A.captureGear(p) then
        A.gearRetryUntil=A.gearRetryUntil or GetTime()+5
        if GetTime()<A.gearRetryUntil then A.bagsAt=GetTime()+.5
        else A.gearRetryUntil=nil end
        return
    end
    A.gearRetryUntil=nil
    local owned={}
    local function add(link)
        local k=fromLink(link)
        if k then owned[k]=true end
    end
    for i=1,18 do add(p.gear.worn[i]) end
    local count=C_Container and C_Container.GetContainerNumSlots or GetContainerNumSlots
    local link=C_Container and C_Container.GetContainerItemLink or GetContainerItemLink
    if count and link then
        for bag=0,(NUM_BAG_SLOTS or 4) do
            for i=1,(count(bag) or 0) do add(link(bag,i)) end
        end
    end
    local changed=false
    for k in pairs(owned) do if not p.owned[k] then changed=true break end end
    for k in pairs(p.owned) do if not owned[k] then changed=true break end end
    p.owned=owned
    for i=1,18 do
        local k=fromLink(p.gear.worn[i])
        if k and p.bought[k] then p.bought[k].virtual=nil end
    end
    if changed and A.person==p then
        A.resetPlan()
        if A.panel:IsShown() then A.render() end
    end
end
local function mark(p,v,reason)
    A.quote=nil
    local k=key(v)
    if reason then
        local row=copy(v)
        row.reason=reason row.when=A.now()
        p.bought[k]=row
    else p.bought[k]=nil end
    if p==A.person then
        if reason and A.plan then
            A.other=nil
            for i=#A.plan.rows,1,-1 do
                local r=A.plan.rows[i]
                if key(r)==k then
                    table.remove(A.plan.rows,i)
                    A.plan.price=A.plan.price-r.price
                    A.plan.cap=math.max(0,A.plan.cap-r.price)
                    A.plan.delta=A.plan.delta-r.delta
                end
            end
        else A.resetPlan() end
        A.render()
    end
end
A.mark=mark
function A.toggleBought(v)
    if not v then return end
    local undo=A.person.bought[key(v)]
    if undo then mark(A.person,v,nil) else mark(A.person,v,"Marked") end
    A.say(undo and "Mark removed. Bag and equipped checks still apply." or "Marked as bought. Alt-click in Bought to undo.")
end
-- Confirmation comes from the game's auction-win message. Selection, a
-- spinner, money changes, or a failed buyout alone never count as wins.
function A.win(message)
    if type(message)~="string" then return end
    local template=ERR_AUCTION_WON_S or "You won an auction for %s"
    local a,b=template:match("^(.-)%%s(.*)$")
    if not a then return end
    local function plain(s) return (s:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r","")) end
    local msg=plain(message)
    a,b=plain(a),plain(b)
    if msg:sub(1,#a)~=a or (#b>0 and msg:sub(-#b)~=b) then return end
    local text=msg:sub(#a+1,#msg-#b)
    local name=A.linkName(text,text:gsub("%.$",""))
    local itemKey=fromLink(text)
    local function matches(v) return v.name==name and (not itemKey or key(v)==itemKey) end
    local intent=A.intent
    local person=A.market.people[A.me]
    local found
    if intent and GetTime()-intent.time<180 and matches(intent.row) then
        found=intent.row person=intent.person
    else
        local s=A.db.history[1]
        if s then
            for _,v in ipairs(s.rows) do
                if matches(v) then
                    if found and key(found)~=key(v) then return end
                    found=v
                end
            end
        end
    end
    if found then
        A.intent=nil
        if A.pending and key(A.pending.row)==key(found) then A.pending=nil end
        mark(person,found,"Bought")
        if person==A.person then A.say("Bought "..name..". Alt-click in Bought to undo.") end
    end
end
local function matches(v,d,cash,q,low,high,auto,deals)
    local levelOK=(v.req and v.req>=low and v.req<=high) or (not v.req and auto)
    return levelOK and (not v.gain or v.gain+.00000001>=d.min)
        and (not d.copper or v.price<=d.copper) and (not cash or v.price<=cash)
        and A.matchSlot(v.slot,d.slot) and (not d.hideNew or v.gain)
        and (not d.starOnly or A.person.stars[key(v)]) and (not deals or A.isDeal(v))
        and (d.showOwned or not A.owned(v))
        and (q=="" or v.name:lower():find(q,1,true))
end
local allGear={min=0,slot="All slots",query=""}
function A.planSettings()
    if A.db.planSource=="Deals" then return A.db.bargains end
    if A.db.planSource=="Browse" then return A.db end
    return allGear
end
-- A pending delivery can stand in for one ordinary armour slot. Weapon
-- pairs and ring/trinket replacement require both actual equipped items.
local function virtualSlots()
    local scores={}
    if A.target then return scores end
    for _,v in pairs(A.person.bought) do
        if v.virtual and v.slot and v.base and v.delta and A.gearProfiles.rowMatches(v,A.current()) then
            scores[v.slot]=math.max(scores[v.slot] or 0,v.base+v.delta)
        end
    end
    return scores
end
function A.virtual(v)
    if A.target then return A.say("Virtual baselines are disabled in custom build search. Equip and Rescore instead.",true) end
    if not v or not A.person.bought[key(v)] then return end
    if not A.gearProfiles.rowMatches(v,A.current()) then return A.say("Purchase scored with different weights. Equip and Rescore instead.",true) end
    if v.slot=="Rings" or v.slot=="Trinkets" or v.slot:find("hand") or not v.base then
        return A.say("Equip this item and use Rescore for paired slots.",true)
    end
    v.virtual=not v.virtual
    A.resetPlan() A.render()
    A.say(v.virtual and "Using the purchase as your slot baseline. Shift-right-click to clear." or "Using equipped scores again.")
end
-- Budget has its own required-level filter regardless of its source.
function A.planRange()
    local low,high=A.parseLevel(A.db.planLevel or "")
    return low or 1,high or A.viewLevel(),not high
end
function A.planLevelLabel()
    local lo,hi,auto=A.planRange()
    return auto and ("Auto "..hi) or lo==1 and ("Lv "..hi) or ("Lv "..lo.."-"..hi)
end
function A.candidates(d,plan)
    local snapshot=A.current()
    local list={}
    if not snapshot then return list end
    local deals=d==A.db.bargains
    local cash=d.affordable and GetMoney() or nil
    local q=d.query:lower()
    local low,high
    local auto
    if plan then low,high,auto=A.planRange()
    else
        if deals then low,high=A.parseLevel(A.dealLevel)
        elseif d==A.db then low,high=A.low,A.high end
        auto=not high
        low,high=low or 1,high or A.viewLevel()
    end
    local virtual=virtualSlots()
    for _,v in ipairs(snapshot.rows) do
        local floor=virtual[v.slot]
        local row=v
        if floor and v.base and floor>v.base then
            row=copy(v) row.base=floor row.delta=v.base+v.delta-floor row.gain=100*row.delta/floor
        end
        if row.delta>0 and matches(row,d,cash,q,low,high,auto,deals) then list[#list+1]=row end
    end
    return list
end
function A.filter()
    local list={}
    A.listCost=0 A.missing=0
    if A.view=="Shopping" then
        local latest=A.market.latest
        local activeRows={}
        if A.current() then
            for _,v in ipairs(A.current().rows) do activeRows[key(v)]=v end
        end
        for k,v in pairs(A.person.cart) do
            local quote=latest and latest.raw[k]
            local t=quote and repriced(v,quote) or copy(v)
            t.absent=not quote
            if A.target or not A.gearProfiles.rowMatches(v,A.current()) then
                local a=activeRows[k]
                if a then
                    t.base=a.base t.delta=a.delta t.gain=a.gain
                    t.scoreSource=a.scoreSource t.pawnRevision=a.pawnRevision t.estimate=a.estimate
                else t.unscored=true t.gain=nil end
            end
            if not A.owned(t) then
                if quote then A.listCost=A.listCost+t.price else A.missing=A.missing+1 end
            end
            if not A.owned(t) then list[#list+1]=t end
        end
    elseif A.view=="Bought" then
        for _,v in pairs(A.person.bought) do list[#list+1]=v end
    elseif A.view=="Plan" then
        if A.plan then for _,v in ipairs(A.plan.rows) do list[#list+1]=v end end
    else list=A.candidates(A.settings()) end
    A.sortList(list)
    A.list=list
end
