local _,M=...
local R={}
M.route=R
-- Build a complete, unique point schedule for the goal. Every destination
-- rank must fit its real node cap, tier gate and prerequisite. Do not splice
-- rank totals from one card onto point numbers from another.
function R.plan(nodes,total,main,reference)
    local ranks,spent,order={}, {}, {}
    local index={}
    local sum=0
    for _,n in ipairs(nodes) do
        if not n.id or index[n.id] or type(n.tree)~="number" or type(n.goal)~="number" or n.goal<1 or n.goal~=math.floor(n.goal) or type(n.max)~="number" or n.goal>n.max or type(n.need)~="number" then return end
        index[n.id]=n ranks[n.id]=0 order[n.id]={} sum=sum+n.goal
    end
    if sum~=total then return end
    local function filled(id) return index[id] and ranks[id]>=index[id].max end
    local function legal(n,p)
        if ranks[n.id]>=n.goal or (spent[n.tree] or 0)<n.need or p+9<(n.minLevel or 10) then return false end
        for _,id in ipairs(n.requires or {}) do if not filled(id) then return false end end
        if n.any and #n.any>0 then
            local ok=false for _,id in ipairs(n.any) do if filled(id) then ok=true break end end
            if not ok then return false end
        end
        return true
    end
    local function priority(n,p)
        local nextRank=ranks[n.id]+1
        local ref=reference and reference[n.spell] and reference[n.spell][nextRank]
        -- Progress the main tree to its capstone before filling secondary
        -- trees; a handful of early PvP utility points may come first.
        local value=n.tree==main and 0 or 1000
        if n.utility and p<=10 and (n.need or 0)==0 then value=value-1200 end
        return value+(ref or (100+n.need*2+(n.utility or 20)))*2
    end
    for p=1,total do
        local best,weight
        for _,n in ipairs(nodes) do if legal(n,p) then
            local w=priority(n,p)
            if not best or w<weight or w==weight and n.id<best.id then best,weight=n,w end
        end end
        if not best then return end
        local id=best.id ranks[id]=ranks[id]+1 spent[best.tree]=(spent[best.tree] or 0)+1
        order[id][ranks[id]]=p
    end
    return order
end
function R.ranges(order,offset)
    local runs={}
    local i=1
    while i<=#order do
        local a=order[i]+offset
        while i<#order and order[i+1]==order[i]+1 do i=i+1 end
        local b=order[i]+offset
        runs[#runs+1]=a==b and tostring(a) or a.."–"..b
        i=i+1
    end
    return table.concat(runs,",")
end
-- Badge remains readable; the entire sequence is displayed on hover.
function R.short(s)
    if #(s:gsub("–","-"))<=8 then return s end
    return (s:match("^[^,]+") or s).."…"
end
