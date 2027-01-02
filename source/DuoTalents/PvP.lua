local _,M=...
local D=M.pvpData
local P={} M.builds=P
-- Metadata array: spell ID, tree index, row index (zero based), rank cap,
-- prerequisite definition ID. Talent definition IDs are independent of UI
-- transient button/node IDs and resolve across ranks/locales.
function P.validate(class,order,goals)
    local data=D.classes[class]
    if not data or type(order)~="table" or #order~=51 then return nil,"51 points required" end
    local spent,ranks={},{}
    for i=1,51 do
        local id=order[i]
        local n=id and data.nodes[id]
        if not n then return nil,"unknown talent at point "..i end
        local r=(ranks[id] or 0)+1
        if r>n[4] then return nil,"rank cap at point "..i end
        if (spent[n[2]] or 0)<n[3]*5 then return nil,"tier gate at point "..i end
        if n[5]~=0 then
            local req=data.nodes[n[5]]
            if not req or (ranks[n[5]] or 0)<req[4] then return nil,"prerequisite at point "..i end
        end
        ranks[id]=r spent[n[2]]=(spent[n[2]] or 0)+1
    end
    if goals then
        for id,rank in pairs(goals) do if ranks[id]~=rank then return nil,"goal changed" end end
        for id,rank in pairs(ranks) do if goals[id]~=rank then return nil,"extra talent" end end
    end
    return ranks,spent
end
local function name(id)
    return C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(id)
end
local function result(class,ranks,order,title)
    local data={ids={},names={},defs={},hasOrder=order~=nil,title=title,class=class,sequence=order,sourceSet=D.classes[class].nodes}
    local steps={}
    if order then
        for i,id in ipairs(order) do
            steps[id]=steps[id] or {}
            steps[id][#steps[id]+1]=i
        end
    end
    for id,rank in pairs(ranks) do
        local n=data.sourceSet[id]
        local t={id=n[1],def=id,tree=n[2],rank=rank,order=steps[id]}
        data.defs[id]=t data.ids[n[1]]=t
        local text=name(n[1])
        if text then
            if data.names[text] then data.names[text]=false else data.names[text]=t end
        end
    end
    return data
end
function P.duo(class,spec,mode)
    local c=D.classes[class]
    local key=spec=="ambush" and mode==1 and "ambush_pve" or spec
    local order=c and c.routes[key]
    if not order then return nil end
    local ranks,err=P.validate(class,order)
    if not ranks then return nil,err end
    local ranksOnly=mode==5
    local title=ranksOnly and "Duo Lv60 goal" or spec=="ambush" and (mode==1 and "Duo Ambush PvE" or "Duo Ambush PvP") or "Duo PvP · Jan 2"
    local data=result(class,ranks,not ranksOnly and order or nil,title)
    data.original=true data.profile=key data.sourceDate=D.date
    return data
end
-- FLB is queried through its public API; its own build tables are not copied.
-- Resolve a reported spell to a single talent definition using exact spell,
-- or an unambiguous client-resolved talent name if the spell is a rank alias.
local function resolver(class)
    local c=D.classes[class]
    if not c then return function() end end
    local spells,texts={},{}
    for id,n in pairs(c.nodes) do
        if spells[n[1]]~=nil then spells[n[1]]=false else spells[n[1]]=id end
        local txt=name(n[1])
        if txt then
            if texts[txt]~=nil then texts[txt]=false else texts[txt]=id end
        end
    end
    return function(spell)
        if type(spell)~="number" then return end
        local id=spells[spell]
        if id then return id end
        local txt=name(spell)
        return txt and texts[txt] or nil
    end
end
function P.external(class,card,order,title)
    if not card or type(card.talents)~="table" then return nil,"No build card" end
    local resolve=resolver(class)
    local goals,seq={},{}
    local c=D.classes[class]
    for _,t in ipairs(card.talents) do
        if type(t.rank)~="number" or t.rank~=math.floor(t.rank) or t.rank<0 then return nil,"Invalid rank" end
        if t.rank>0 then
            local id=resolve(t.spellID)
            local n=id and c.nodes[id]
            if not n or goals[id] or t.rank>n[4] then return nil,"Unknown/changed talent or duplicate" end
            goals[id]=t.rank
        end
    end
    if order then
        -- The level-59 card contains 50 points; the final nextTalent gives
        -- point 51. It may be a new node or the next rank of an existing one.
        for spell,steps in pairs(order) do
            local id=resolve(spell)
            if not id or type(steps)~="table" then return nil,"Unknown route talent" end
            local n=c.nodes[id]
            for i,p in ipairs(steps) do
                if type(p)~="number" or p%1~=0 or p<1 or p>51 or seq[p] then return nil,"Duplicate point or missing route" end
                seq[p]=id
                if p==51 then
                    if (goals[id] or 0)~=i-1 then return nil,"Final point disagrees with build" end
                    goals[id]=i
                end
            end
            if #steps~=goals[id] or #steps>n[4] then return nil,"Rank/point mismatch" end
        end
        local rank,err=P.validate(class,seq,goals)
        if not rank then return nil,err end
        return result(class,rank,seq,title)
    end
    -- Validate unnumbered endgame goals by constructing a legal ordering;
    -- use only the rank totals, not the synthetic order.
    local list={}
    for id,rank in pairs(goals) do
        local n=c.nodes[id]
        list[#list+1]={id=id,tree=n[2],goal=rank,max=n[4],need=n[3]*5,requires=n[5]~=0 and {n[5]} or {}}
    end
    local plan=M.route.plan(list,51,1)
    if not plan then return nil,"Illegal or incomplete target ranks" end
    return result(class,goals,nil,title)
end
function P.match(data,def)
    return data and data.defs and data.defs[def]
end
-- Reconcile visible live metadata with the pinned data. A partial tree is
-- not proof of absence, but a visible mismatch must never be labelled a
-- current, spendable route. No protected functions are called.
function P.liveCheck(data,all,cfg)
    if not data or not data.sourceSet then return false,"No verified build" end
    if not all or not next(all) then return nil,"Waiting for talent data" end
    local seen,byID,ys,seenY={},{},{},{}
    local expected,count=0,0
    for _ in pairs(data.sourceSet) do expected=expected+1 end
    for id,v in pairs(all) do
        local n=data.sourceSet[v.def]
        if not n or seen[v.def] then return false,"Talent tree changed; update Duo" end
        if type(v.n.maxRanks)~="number" then return nil,"Waiting for rank metadata" end
        if v.n.maxRanks~=n[4] then return false,"Talent rank cap changed; update Duo" end
        seen[v.def]=true byID[id]=v.def count=count+1
        local y=v.n.posY
        if type(y)=="number" and not seenY[y] then seenY[y]=true ys[#ys+1]=y end
    end
    -- Compare live row coordinates only when all seven rows can be resolved.
    -- If the API does not expose a clean row layout, do not infer it.
    local rowsMatched=false
    if #ys==7 then
        table.sort(ys)
        local row={} for i,y in ipairs(ys) do row[y]=i-1 end
        rowsMatched=true
        for _,v in pairs(all) do
            local actual=row[v.n.posY]
            if actual==nil then rowsMatched=false
            elseif actual~=data.sourceSet[v.def][3] then return false,"Talent moved tier; update Duo" end
        end
    end
    if data.sequence then
        local fullAt,firstAt={},{}
        local ranks={}
        for p,id in ipairs(data.sequence) do
            firstAt[id]=firstAt[id] or p
            ranks[id]=(ranks[id] or 0)+1
            if ranks[id]==data.sourceSet[id][4] then fullAt[id]=p end
        end
        local ors,visibleReq={},{}
        local edgesComplete=count==expected and rowsMatched
        for _,v in pairs(all) do
            local first=firstAt[v.def]
            if first and cfg and C_Traits and C_Traits.GetConditionInfo then
                for _,condition in ipairs(v.n.conditionIDs or {}) do
                    local ok,c=pcall(C_Traits.GetConditionInfo,cfg,condition)
                    if ok and c then
                        -- A gate needing more total points than this plan
                        -- has, or a higher normal level, is definitely invalid.
                        if type(c.spentAmountRequired)=="number" and c.spentAmountRequired>first-1 then return false,"Live point gate changed; update Duo" end
                        if type(c.playerLevel)=="number" and c.playerLevel>first+9 then return false,"Live level gate changed; update Duo" end
                    end
                end
            end
            local edges=v.n.visibleEdges
            if type(edges)~="table" then edgesComplete=false
            else
                for _,e in ipairs(edges) do
                    local dst=byID[e.targetNode]
                    if dst and firstAt[dst] then
                        if e.type==3 then
                            visibleReq[dst]=visibleReq[dst] or {}
                            visibleReq[dst][v.def]=true
                            if not fullAt[v.def] or fullAt[v.def]>=firstAt[dst] then return false,"Live prerequisite differs; update Duo" end
                        elseif e.type==2 then
                            ors[dst]=ors[dst] or {}
                            ors[dst][#ors[dst]+1]=v.def
                        elseif e.type~=0 and e.type~=nil and e.type~=1 then return false,"Unsupported live prerequisite; update Duo" end
                    elseif not dst and e.targetNode then edgesComplete=false end
                end
            end
        end
        for dst,choices in pairs(ors) do
            local ok=false
            for _,id in ipairs(choices) do if fullAt[id] and fullAt[id]<firstAt[dst] then ok=true break end end
            if not ok and edgesComplete then return false,"Live prerequisite differs; update Duo" end
        end
        -- We need not require every edge to be exposed; source validation
        -- established the full original route. But if the entire current
        -- tree is present and a required source edge is missing, do not
        -- mark it as fully live-confirmed.
        if edgesComplete then
            for id in pairs(firstAt) do
                local req=data.sourceSet[id][5]
                if req~=0 and not (visibleReq[id] and visibleReq[id][req]) and not ors[id] then edgesComplete=false end
            end
        end
        return true,edgesComplete and "Live ranks/edges matched" or "Source checked; live tree partial"
    end
    return true,count==expected and rowsMatched and "Live rank caps/tiers matched" or "Source checked; live tree partial"
end
