local _,A=...
-- Each group contains mutually exclusive purchases. Keep a frontier sorted
-- by cost with strictly increasing gains. All prices stay in integer copper.
local function group(v)
    if v.slot=="Two-hand" or v.slot=="Main hand" or v.slot=="Off hand" then return "Hands pair" end
    return v.slot
end
local function cheaper(a,b)
    if a.price~=b.price then return a.price<b.price end
    if a.delta~=b.delta then return a.delta>b.delta end
    return a.link<b.link
end
local function choices(rows,dual)
    table.sort(rows,cheaper)
    local result={}
    local best,runner
    for _,v in ipairs(rows) do
        -- For paired slots retain a second distinct item ID. A cheaper,
        -- stronger option may already occupy the other slot.
        local blocker=best
        if dual and best and best.id~=v.id then blocker=runner end
        if not blocker or blocker.delta<v.delta then
            result[#result+1]=v
            if not best or v.delta>best.delta then
                if best and best.id~=v.id then runner=best end
                best=v
            elseif best.id~=v.id and (not runner or v.delta>runner.delta) then runner=v end
        end
    end
    return result
end
local function prepare(g)
    local left,right,other={},{},{}
    local dual=g.name=="Rings" or g.name=="Trinkets"
    for _,v in ipairs(g.rows) do
        local t=v.slot=="Off hand" and right or v.slot=="Two-hand" and other or left
        t[#t+1]=v
    end
    g.left=choices(left,dual or g.name=="Hands pair")
    g.right=dual and g.left or choices(right,true)
    g.dual=dual
    g.i=1 g.k=dual and 2 or 1
    g.opts={}
    for _,v in ipairs(g.rows) do
        g.opts[#g.opts+1]={price=v.price,delta=v.delta,a=v,link=v.link}
    end
end
local function compact(options)
    table.sort(options,cheaper)
    local result={}
    local peak=0
    for _,o in ipairs(options) do
        if o.delta>peak then result[#result+1]=o peak=o.delta end
    end
    return result
end
local function pairsStep(g,w)
    for n=1,800 do
        local a,b=g.left[g.i],g.right[g.k]
        if not a then return true end
        if not b or a.price+b.price>w.cap then
            g.i=g.i+1 g.k=g.dual and g.i+1 or 1
        else
            g.k=g.k+1
            -- One copy per base item ID, including unique rings/trinkets.
            if a.id~=b.id then
                local first,second=a,b
                if g.dual and a.delta>b.delta then first,second=b,a end
                local delta=g.dual and (second.second or 0) or second.delta
                local base=(second.base or 0)+second.delta-delta
                if delta>0 and (not g.dual or (first.second or 0)>0)
                    and (not g.dual or base<=0 or 100*delta/base+.00000001>=w.min) then
                    local row=second
                    if g.dual then
                        row=A.copy(second)
                        row.delta=delta row.gain=base>0 and 100*delta/base or nil
                    end
                    g.opts[#g.opts+1]={a=first,b=row,link=first.link,price=a.price+b.price,delta=first.delta+delta}
                end
            end
        end
    end
    -- Bound temporary pair storage on unusually crowded markets.
    if #g.opts>(g.compactAt or 4000) then
        g.opts=compact(g.opts)
        g.compactAt=#g.opts+4000
    end
end
-- Merge each option with the frontier from the preceding slot, never with
-- another option in its own group. Yield between chunks even for big scans.
local function mergeStep(g,w)
    local m=g.merge
    local o=g.opts[g.index]
    if not o then return true end
    if not m then m={i=1,k=1,out={},best=-1} g.merge=m end
    for n=1,600 do
        local x,y=g.next[m.i],w.front[m.k]
        if y and y.price+o.price>w.cap then y=nil end
        if not x and not y then
            g.next=m.out g.merge=nil g.index=g.index+1
            return
        end
        local chosen
        if y and (not x or y.price+o.price<x.price or
           (y.price+o.price==x.price and y.delta+o.delta>x.delta)) then
            local value=y.delta+o.delta
            if value>m.best then chosen={price=y.price+o.price,delta=value,prev=y,opt=o} end
            m.k=m.k+1
        else
            chosen=x m.i=m.i+1
        end
        if chosen and chosen.delta>m.best then
            m.best=chosen.delta m.out[#m.out+1]=chosen
        end
    end
end
function A.resetPlan()
    A.planning=nil A.plan=nil A.other=nil
    if A.pages then A.pages.Plan=1 end
end
function A.buildPlan()
    if A.invalid or A.busy() then return A.say("Complete the scan and check the filters first.",true) end
    if A.planning then
        A.resetPlan() A.render() return A.say("Planning stopped.")
    end
    local d=A.db
    if not d.total or d.total<=0 then return A.say("Enter your total budget in gold first.",true) end
    A.resetPlan()
    if A.view~="Plan" then A.tab("Plan") end
    local settings=A.planSettings()
    local options=A.candidates(settings,true)
    local cap=settings.affordable and math.min(d.total,GetMoney()) or d.total
    local limit=cap
    cap=math.min(math.floor(limit*1.15+.5),math.max(limit,GetMoney()))
    local w={cap=cap,limit=limit,min=settings.min,groups={},index=1,front={{price=0,delta=0}}}
    local by={}
    for _,v in ipairs(options) do
        if v.price<=cap and not A.owned(v) then
            local name=group(v)
            if not by[name] then
                by[name]={name=name,rows={}}
                w.groups[#w.groups+1]=by[name]
            end
            table.insert(by[name].rows,v)
        end
    end
    if #w.groups==0 then
        A.render()
        return A.say("No unowned upgrades fit. Check your budget and filters.",true)
    end
    A.planning=w A.message=nil A.render()
end
local function step(w)
    local g=w.groups[w.index]
    if not g then
        local base=w.front[1]
        for _,o in ipairs(w.front) do if o.price<=w.limit then base=o else break end end
        local function assemble(best,extra)
        local plan={price=best.price,delta=best.delta,cap=w.limit,rows={},extra=extra}
        while best.opt do
            table.insert(plan.rows,best.opt.a)
            if best.opt.b then table.insert(plan.rows,best.opt.b) end
            best=best.prev
        end
        return plan
        end
        A.plan=assemble(base)
        for _,o in ipairs(w.front) do
            if o.price>w.limit and o.delta>=math.max(1,base.delta*1.15) then
                A.other=assemble(o,true) break
            end
        end
        A.planning=nil
        if A.view=="Plan" then A.db.page=1 A.message=nil end
        A.render()
    elseif not g.left then prepare(g)
    elseif not g.index then
        if pairsStep(g,w) then
            g.opts=compact(g.opts) g.next=w.front g.index=1
        end
    elseif mergeStep(g,w) then
        w.front=g.next w.index=w.index+1
    end
end
function A.planStep()
    local start=debugprofilestop and debugprofilestop()
    for n=1,15 do
        if not A.planning then break end
        step(A.planning)
        if start and debugprofilestop()-start>2 then break end
    end
end
