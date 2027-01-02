local _,A=...
local AH=C_AuctionHouse
local slots={HEAD={1},NECK={2},SHOULDER={3},CLOAK={15},CHEST={5},ROBE={5},WRIST={9},HAND={10},WAIST={6},LEGS={7},FEET={8},FINGER={11,12},TRINKET={13,14},WEAPONMAINHAND={16},WEAPON={16},["2HWEAPON"]={16,17},WEAPONOFFHAND={17},SHIELD={17},HOLDABLE={17},RANGED={18},RANGEDRIGHT={18},THROWN={18},RELIC={18}}
local titles={"Head","Neck","Shoulders","","Chest","Waist","Legs","Feet","Wrists","Hands","Rings","Rings","Trinkets","Trinkets","Back","Main hand","Off hand","Ranged"}
A.categories={"All slots","Head","Neck","Shoulders","Back","Chest","Wrists","Hands","Waist","Legs","Feet","Rings","Trinkets","Main hand","Off hand","Two-hand","Ranged","Weapons"}
local function now() return (GetServerTime and GetServerTime()) or time() end
A.now=now
function A.api()
    if A.db and A.db.gearEngine=="pawn" then
        return A.gearProfiles.active() and A.gearProfiles.api or nil
    end
    local f=ForeverLevelingBiS_API
    if f and f.GetGain and f.ScoreItem then return f end
end
-- Required character levels, independent of item level and scoring weights.
function A.playerLevel()
    return math.max(A.levelEvent or 1,tonumber(UnitLevel("player")) or 1)
end
function A.viewLevel()
    return A.target and A.target.level or A.alt and A.alt.level or A.playerLevel()
end
function A.parseLevel(value)
    local t=value:match("^%s*(.-)%s*$")
    if t=="" then return nil,nil,true end
    local lo,hi=t:match("^(%d+)%s*%-%s*(%d+)$")
    if not lo then lo,hi=1,t:match("^(%d+)$") end
    lo,hi=tonumber(lo),tonumber(hi)
    if not hi or lo<1 or hi>60 or lo>hi then return nil,nil,false end
    return lo,hi,true
end
function A.setLevel(value)
    local lo,hi,ok=A.parseLevel(value)
    if not ok then return false end
    A.low,A.high=lo,hi
    A.levelText=hi and value or ""
    return true
end
local function profile()
    local f=A.api()
    if f and f.GetSpec then
        local spec,setup,class=f.GetSpec()
        if spec and class then return class:sub(1,1)..class:sub(2):lower().." / "..spec:sub(1,1):upper()..spec:sub(2),setup end
    end
end
function A.init()
    if type(DuoAuctionDB)~="table" then DuoAuctionDB={} end
    local d=DuoAuctionDB
    if d.version~=2 then
        d.min=tonumber(d.min) or 5
        if d.cap==nil then d.cap=5 end
        d.copper=d.cap>0 and math.floor(d.cap*10000+.5) or nil
        d.cap=nil d.version=2
    end
    d.history=d.history or {}
    -- Per character. Preserve an explicit opt-out, including pre-update saves.
    if d.closeAfter==nil then d.closeAfter=true end
    d.stars=d.stars or {}
    d.query=d.query or ""
    d.slot=d.slot or "All slots"
    d.order=d.order or "Upgrade"
    d.page=d.gearPage or d.page or 1
    d.index=d.history[d.index or 1] and (d.index or 1) or 1
    -- The existing filters remain the Gear search. Deals owns a separate set.
    d.deals=nil
    d.bargains=d.bargains or {min=0,slot="All slots",query="",order="Discount"}
    d.planSource=d.planSource or "All"
    if type(d.planLevel)~="string" or not select(3,A.parseLevel(d.planLevel)) then d.planLevel="" end
    A.db=d
    A.pages={} A.dealLevel=d.reopen and d.reopenDealLevel or ""
    d.reopenDealLevel=nil
    A.startMarket()
    for _,s in ipairs(d.history) do A.repriceSnapshot(s) end
    A.setLevel(d.reopen and d.reopenLevel or "")
    d.reopenLevel=nil
end
function A.current()
    if A.target then return A.targetSnapshot end
    if A.alt then return A.alt end
    local s=A.db.history[A.db.index]
    if A.gearProfiles.snapshotMatches(s) then return s end
end
function A.remaining() return math.max(0,math.min(900,(A.db.ready or 0)-now())) end
function A.busy() return A.wait or A.job end
function A.amount(input,price)
    local s=input:lower():gsub("%s+",""):gsub(",",".")
    if s=="" then if price then return nil,true end return 0,true end
    if price and s:find("[gsc]") and not s:match("^[%d.]+g$") then
        local total,prev=0,100000
        local units={g=10000,s=100,c=1}
        while s~="" do
            local digits,coin,tail=s:match("^(%d+)([gsc])(.*)$")
            if not coin or units[coin]>=prev then return nil,false end
            prev=units[coin] total=total+tonumber(digits)*prev s=tail
        end
        return total,total<=9007199254740991
    end
    s=s:gsub(price and "g$" or "%%$","")
    if not s:match("^%d*%.?%d*$") or not tonumber(s) then return nil,false end
    local cents=s:match("%.(%d+)$")
    if price and cents and #cents>4 then return nil,false end
    local n=tonumber(s)
    if price then n=math.floor(n*10000+.5) end
    return n,n<=9007199254740991
end
function A.gold(c)
    if not c then return "" end
    return (string.format("%.4f",c/10000):gsub("0+$",""):gsub("%.$",""))
end
function A.money(c)
    return string.format("%d|cfff4c66eg|r %02d|cffbcd1e1s|r %02d|cffdd976bc|r",math.floor(c/10000),math.floor(c/100)%100,c%100)
end

function A.itemName(name)
    return type(name)=="string" and name:find("%S") and name or nil
end
function A.itemIcon(icon)
    return icon and icon~=0 and icon~="" and icon~=134400 and icon or nil
end
function A.linkName(link,fallback)
    return A.itemName(type(link)=="string" and link:match("%[([^%]]+)%]")) or A.itemName(fallback)
end
-- Sort ties at the precision shown to the player, not invisible decimals.
function A.roundRank(value,places)
    return tonumber(string.format("%."..places.."f",value))
end
function A.starKey(row)
    -- Keep random suffixes distinct while ignoring the viewer's level.
    return tostring(row.id).."|"..row.name
end
function A.matchSlot(slot,wanted)
    return wanted=="All slots" or slot==wanted or (wanted=="Weapons" and
        (slot=="Main hand" or slot=="Off hand" or slot=="Two-hand" or slot=="Ranged"))
end
local function metric(row,order)
    if order=="Discount" then return A.roundRank(100*(A.discount(row) or -1),0) end
    if order=="Level" then return -(row.req or 99) end
    if order=="Price" then return -row.price end
    if order=="Value" then return A.roundRank(10000*row.delta/row.price,2) end
    if order=="Points" then return A.roundRank(row.delta,2) end
    if A.target and not A.target.character then return A.roundRank(row.delta,2) end
    return row.gain and A.roundRank(row.gain,1) or math.huge
end
function A.settings()
    return A.view=="Deals" and A.db.bargains or A.db
end
function A.order()
    if A.view=="Browse" or A.view=="Deals" then return A.settings().order end
    return A.orders and A.orders[A.view] or "Upgrade"
end
function A.sortList(list)
    local order=A.order()
    table.sort(list,function(a,b)
        local m,n=metric(a,order),metric(b,order)
        if m~=n then return m>n end
        if (not not a.absent)~=(not not b.absent) then return not a.absent end
        if a.price~=b.price then return a.price<b.price end
        if a.name~=b.name then return a.name<b.name end
        return a.link<b.link
    end)
end
local function say(t,warning) A.message=t A.warning=warning A.status() end
A.say=say
local function snapshotCount()
    if not AH or not AH.GetNumReplicateItems then return 0 end
    local ok,n=pcall(AH.GetNumReplicateItems)
    return ok and tonumber(n) or 0
end
-- Never clear completed results to make room for a pending request.
function A.cancel(message)
    A.job=nil A.wait=nil
    say(message or "Stopped. Your completed scans are still available.")
end
local function beginRead(count,fresh)
    if not count or count<=0 then return say("No client snapshot available. Your saved results are unchanged.",true) end
    A.wait=nil
    local stamp=fresh and now() or nil
    if fresh then A.db.ready=stamp+900 end
    A.job={stage="read",index=0,total=count,raw={},missing=0,stamp=stamp,
        place=GetRealZoneText and GetRealZoneText() or "",fresh=fresh,supplies={},supplyOnly=not A.api()}
    say("Reading auction listings...")
end
function A.recover()
    if A.busy() then return end
    if A.planning then return say("Finish or stop the plan first.",true) end
    if not A.open then return say("Visit an auctioneer to read the client snapshot.",true) end
    if not A.api() and A.view~="Supplies" then return say("Import Pawn weights in Tools, enable FLB, or choose Supplies.",true) end
    local n=snapshotCount()
    if n==0 then return say("No snapshot in the client. Use saved results or Scan AH.",true) end
    A.wait={cached=true,n=n,changed=GetTime(),started=GetTime(),poll=0}
    say("Checking the existing client snapshot...")
end
function A.request()
    if A.pending then return say("Wait for the purchase confirmation.",true) end
    A.quote=nil A.externalAt=nil
    if A.busy() then return end
    if A.planning then return say("Finish or stop the plan first.",true) end
    if not A.open then return say("Visit an auctioneer to request a new scan.",true) end
    if not A.api() and A.view~="Supplies" then return say("Import Pawn weights in Tools, enable FLB, or choose Supplies.",true) end
    if A.remaining()>0 then return say("Full scan on cooldown. Change any filter or use Recover.",true) end
    if not AH or not AH.ReplicateItems then return say("This client does not expose full auction scans.",true) end
    if AH.IsThrottledMessageSystemReady and not AH.IsThrottledMessageSystemReady() then
        return say("Auction house busy. Wait for the current search to finish.",true)
    end
    local t=GetTime()
    local before=snapshotCount()
    A.wait={started=t,poll=t,before=before,changed=t}
    local ok,accepted=pcall(AH.ReplicateItems)
    if not ok or accepted==false then return A.cancel("Scan declined. Try Recover for the existing snapshot.") end
    say("Request sent. Keep the auction house open.")
end
function A.received()
    local w=A.wait
    if not w or not A.open then return end
    local n=snapshotCount()
    if w.n~=n then w.n=n w.changed=GetTime() end
    if n~=w.before then w.different=true end
end
local function record(j,i)
    local name,icon,count,_,_,_,_,_,_,price,_,_,_,owner,_,_,id=AH.GetReplicateItemInfo(i)
    if not price or price<=0 or not id or (owner and owner~="") then return end
    local _,_,_,loc,instantIcon,cl,sub=C_Item.GetItemInfoInstant(id)
    icon=A.itemIcon(icon) or A.itemIcon(instantIcon)
    if A.supplies.category(name,cl,sub) or not A.itemName(name) and (cl==0 or cl==8 or cl==15) then
        A.supplies.record(j,name,icon,count,price,id,AH.GetReplicateItemLink(i),cl,sub)
    end
    if j.supplyOnly or count~=1 then return end
    local kind=loc and loc:gsub("^INVTYPE_","")
    if not slots[kind] then return end
    local link=AH.GetReplicateItemLink(i)
    if not link or link=="" then j.missing=j.missing+1 return end
    name=A.linkName(link,name)
    if not name then j.missing=j.missing+1 return end
    local k=tostring(id).."|"..name
    local prev=j.raw[k]
    if not prev or price<prev.price then
        j.raw[k]={link=link,price=price,kind=kind,id=id,name=name,icon=icon,count=prev and prev.count+1 or 1}
    else prev.count=prev.count+1 end
end
-- An equipped item can have an ID before its hyperlink is ready. Never
-- score that slot as empty or overwrite a complete saved outfit with it.
function A.readWorn()
    local worn={}
    for i=1,18 do
        local link=GetInventoryItemLink("player",i)
        if link=="" then link=nil end
        if i~=4 and not link and GetInventoryItemID then
            local id=GetInventoryItemID("player",i)
            if id and id>0 then return nil,i end
        end
        worn[i]=link or false
    end
    return worn
end
local function closeAfterScan(j)
    if j.fresh and A.fresh and A.open and A.db.closeAfter then A.closeAH() end
end
local function deferredScore(j)
    local msg="Item data unavailable. Previous scores kept. Retry Rescore."
    if j.shared or (not j.base and next(j.raw)) then
        if not j.shared then A.market.latest={stamp=j.stamp,place=j.place,raw=j.raw} end
        msg="Item data unavailable. Listings kept. Use Tools > Score shared when ready."
    end
    A.cancel(msg)
    print("|cff74edccDuo Auction|r  "..msg)
    closeAfterScan(j)
    return false
end
local function prepare(j)
    if not A.target or A.target.character==A.me then
        local worn,slot=A.readWorn()
        if not worn then
            local t=GetTime()
            j.gearUntil=j.gearUntil or t+5
            if t<j.gearUntil then
                j.stage="gear" j.at=t+.5
                say("Waiting for equipped gear ("..titles[slot]..")...")
                return false
            end
            return deferredScore(j)
        end
        j.worn=worn
    end
    j.queue={} j.pending={} j.stage="score" j.index=1 j.round=1 j.out={}
    for _,v in pairs(j.raw) do j.queue[#j.queue+1]=v end
    if A.target then return A.prepareBuild(j) end
    if A.api() and A.api().localPawn then return A.preparePawn(j) end
    j.level=A.playerLevel()
    j.profile,j.setup=profile()
    A.prepareMage(j)
    j.later=(tonumber(A.api().version) or 1)>=4
    return true
end
A.prepareJob=prepare
function A.sharedScan()
    if A.target then return A.scoreBuild() end
    if A.busy() then return end
    if A.alt then return A.say("Log into "..A.who.." to refresh that profile.",true) end
    if not A.api() then return A.say("Import Pawn weights in Tools or enable FLB to score the shared scan.",true) end
    local m=A.market.latest
    if not m then return A.say("Scan at an auctioneer on any character first.",true) end
    local j={missing=0,raw=m.raw,stamp=m.stamp,place=m.place,shared=true}
    A.job=j
    if not prepare(j) then return end
    say("Scoring saved listings for "..A.me.."...")
end
function A.rescore()
    if A.target then return A.scoreBuild() end
    if A.alt then return A.say("Log into "..A.who.." and use Score shared to update gear.",true) end
    if A.busy() then return end
    if not A.api() then return say("Import Pawn weights in Tools or enable FLB to update gear scores.",true) end
    local s=A.current()
    if not s then if A.market.latest then return A.sharedScan() end return A.recover() end
    local full=A.full and A.full.snapshot==s
    local j={missing=0,raw=full and A.full.raw or s.rows,base=s,stamp=s.stamp,place=s.place,partial=not full}
    A.job=j
    if not prepare(j) then return end
    say(full and "Rechecking all scanned gear..." or "Rechecking the saved upgrades only...")
end
local function requirement(v)
    if v.req then return v.req end
    local lookup=C_Item.GetItemInfo or GetItemInfo
    if not lookup then return end
    -- The fifth GetItemInfo field is the required character level. Auction
    -- display levels and the fourth field can describe item power instead.
    local name,_,_,_,req=lookup(v.link)
    req=tonumber(req)
    if name and req and req>=0 then
        return math.max(1,req)
    end
end
local function score(j,v)
    if j.estimate then return A.scoreBuildItem(j,v,slots,titles,requirement(v)) end
    local f=A.api()
    local gain,loading=f.GetGain(v.link,j.line)
    if loading then return true end
    local later=false
    if gain==nil and j.later and j.level<60 then
        -- Only ask for future gear if the normal suitability check declined
        -- this item. Never treat an arbitrary high stat score as equippable.
        gain,loading=f.GetGain(v.link,j.line,{later=true})
        if loading then return true end
        later=true
    end
    if not gain or gain<=0 then return end
    local req=requirement(v)
    if not req then return true end
    if req>60 or (later and req<=j.level) then return end
    local pair=slots[v.kind]
    local both=v.kind=="2HWEAPON"
    local best,slot,upper
    for _,s in ipairs(pair) do
        local link=j.worn[s]
        local old=0
        if link then
            local busy
            old,busy=f.ScoreItem(link,s==17,j.line)
            if busy then return true end
            if not old then return end
        end
        upper=math.max(upper or 0,old)
        if both then best=(best or 0)+old
        elseif not best or old<best then best=old slot=titles[s] end
    end
    if pair[1]==17 then
        local main=j.worn[16]
        if main and select(4,C_Item.GetItemInfoInstant(main))=="INVTYPE_2HWEAPON" then return end
    end
    local new,busy=f.ScoreItem(v.link,pair[1]==17,j.line)
    if busy then return true end
    if not new or new<=best or new==math.huge or new~=new then return end
    local name=v.link:match("%[([^%]]+)%]") or v.name
    if not name or name=="" then name=C_Item.GetItemInfo(v.link) or ("Item "..v.id) end
    -- Empty slots use a missing percentage. Never persist infinity in SavedVariables.
    local delta=new-best
    j.out[#j.out+1]={count=v.count or 1,second=(#pair==2 and not both) and new-upper or nil,
        base=best,req=req,id=v.id,name=name,icon=v.icon,link=v.link,kind=v.kind,price=v.price,
        slot=both and "Two-hand" or slot,delta=delta,gain=best>0 and 100*delta/best or nil}
end
local function finish(j)
    local d=A.db
    local unresolved=j.missing+#j.pending
    if j.fresh and #j.out==0 and #j.pending>0 then return deferredScore(j) end
    if not A.api() or (#j.out==0 and (unresolved>0 or not next(j.raw))) then
        return A.cancel("No usable data. Previous results kept. Try Recover or Rescore.")
    end
    if j.base and unresolved>0 then return A.cancel("Some items were unavailable. Keeping previous scores. Retry Rescore.") end
    local s={rows=j.out,levels=true,estimate=j.estimate,future=j.later and (not j.partial or j.base.future) or false,
        profile=j.profile,scoreSource=j.scoreSource,pawnRevision=j.pawnRevision,setup=j.setup,stamp=j.stamp,place=j.place,level=j.level,missing=unresolved,partial=j.partial}
    if j.target then
        s.estimate=j.estimate s.preview=j.preview
        A.targetSnapshot=s
        A.publishScan(j,s)
        A.job=nil A.pages={} A.db.page=1
        A.render()
        say(#j.out.." build matches from saved listings"..(unresolved>0 and (" / "..unresolved.." unresolved") or "")..".")
        closeAfterScan(j)
        return
    end
    if j.base then
        for i,entry in ipairs(d.history) do if entry==j.base then d.history[i]=s break end end
    else
        d.history={s,d.history[1]} d.index=1 d.page=1
    end
    A.pages={}
    A.publishScan(j,s)
    if not j.partial then A.full={snapshot=s,raw=j.raw} end
    A.job=nil
    A.render()
    local suffix=unresolved>0 and ("   /   "..unresolved.." unresolved") or ""
    if j.shared then say("Updated "..A.me.." using the shared scan."..suffix)
    elseif j.base then say("Scores updated. Prices are from the original scan."..suffix)
    elseif not j.fresh then say("Client snapshot recovered. Original price age unknown."..suffix)
    elseif not s.future and j.level<60 then say((j.pawn and "Current-level gear only. Pawn scales are level-specific." or "Current gear only. Update Forever Leveling BiS for future gear.")..suffix,true)
    else say(#(A.list or {}).." shown. Save & reload to keep this scan."..suffix) end
    closeAfterScan(j)
end
function A.step()
    local w=A.wait
    local t=GetTime()
    if w and t>=w.poll then
        w.poll=t+.3
        if t-w.started>75 then return A.cancel("No full reply. Your last scan is still available. Try Recover.") end
        if w.n and w.n>0 then
            local n=snapshotCount()
            if n~=w.n then w.n=n w.changed=t w.different=true end
            if n>0 and t-w.changed>=2.6 then
                if not w.cached and not w.different then
                    return A.cancel("The client returned the same count. Use Recover to inspect that list.")
                end
                beginRead(n,not w.cached or w.external==true)
            else say("Receiving listings   "..n) end
        elseif t-w.started>8 then say("Waiting for the server. Stop and use Recover to try the client cache.") end
    end
    local j=A.job
    if not j or (j.at and t<j.at) then return end
    if j.stage=="gear" then prepare(j) return end
    local scan=j.stage=="read"
    local begin=debugprofilestop and debugprofilestop()
    for _=1,(scan and 600 or 25) do
        if scan then
            if j.index>=j.total then
                if snapshotCount()~=j.total then return A.cancel("Listings changed during the scan. Use Recover to read the latest list.") end
                A.market.supplies={items=j.supplies,stamp=j.stamp,place=j.place}
                if A.supplyInvalidate then A.supplyInvalidate() end
                if j.fresh and A.open then A.fresh=true end
                if j.supplyOnly or not A.api() then
                    A.job=nil
                    A.render()
                    say("Supply listings saved. Gear scoring needs imported Pawn weights or FLB.")
                    closeAfterScan(j)
                    return
                end
                prepare(j) return
            end
            if not pcall(record,j,j.index) then j.missing=j.missing+1 end
        else
            local v=j.queue[j.index]
            if not v then
                if #j.pending>0 and j.round<5 then
                    j.round=j.round+1 j.at=t+1 j.index=1 j.queue=j.pending j.pending={}
                else finish(j) end
                return
            end
            local ok,retry=pcall(score,j,v)
            if not ok then j.missing=j.missing+1
            elseif retry then j.pending[#j.pending+1]=v end
        end
        j.index=j.index+1
        if begin and debugprofilestop()-begin>=2.2 then break end
    end
    if not j.paint or t>=j.paint then
        j.paint=t+.16
        say((scan and "Reading listings   " or "Scoring gear   ")..(j.index-(scan and 0 or 1)).." / "..(scan and j.total or #j.queue))
    end
end
