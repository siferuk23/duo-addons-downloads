local M={}
assert(loadfile("DuoTalents/Route.lua"))("DuoTalents",M)
assert(loadfile("DuoTalents/PvPData.lua"))("DuoTalents",M)
assert(loadfile("DuoTalents/PvP.lua"))("DuoTalents",M)
local P,D=M.builds,M.pvpData
local function count(t) local n=0 for _ in pairs(t) do n=n+1 end return n end
local classes,routes,talents=0,0,0
for class,c in pairs(D.classes) do
    classes=classes+1 talents=talents+count(c.nodes)
    for spec,order in pairs(c.routes) do
        routes=routes+1
        local ranks,spent=P.validate(class,order)
        assert(ranks,class.."/"..spec)
        assert(#order==51 and (spent[1] or 0)+(spent[2] or 0)+(spent[3] or 0)==51)
        local mode=spec=="ambush_pve" and 1 or 2
        local got=assert(P.duo(class,spec=="ambush_pve" and "ambush" or spec,mode))
        assert(got.hasOrder and #got.sequence==51 and got.original)
        local points,n={},0
        for id,t in pairs(got.defs) do
            assert(P.match(got,id)==t)
            assert(t.rank==#t.order)
            for _,p in ipairs(t.order) do assert(not points[p]) points[p]=true n=n+1 end
        end
        assert(n==51)
        -- Mock public FLB API final ranks from a known legal goal. Test
        -- all 31, not a fabricated claim that FLB's actual cards were read.
        local goal={talents={}}
        local prev={talents={}}
        local orderBySpell={}
        local prior={}
        for i,id in ipairs(order) do
            local spell=c.nodes[id][1]
            orderBySpell[spell]=orderBySpell[spell] or {}
            table.insert(orderBySpell[spell],i)
            if i<51 then prior[id]=(prior[id] or 0)+1 end
        end
        for id,n in pairs(ranks) do goal.talents[#goal.talents+1]={spellID=c.nodes[id][1],rank=n} end
        for id,n in pairs(prior) do prev.talents[#prev.talents+1]={spellID=c.nodes[id][1],rank=n} end
        local final=assert(P.external(class,goal,nil,"test"))
        assert(not final.hasOrder)
        local lv=assert(P.external(class,prev,orderBySpell,"test"))
        assert(lv.hasOrder and #lv.sequence==51)
        assert(not P.external(class,{talents={{spellID=-1,rank=51}}},nil,"test"))
    end
end
assert(classes==9 and routes==31 and talents==467)
print("PASS 9 classes, 467 talent definitions, 31 legal 51-point schedules and equivalent synthetic FLB goals/routes")
local c=D.classes.ROGUE
local amb=assert(P.duo("ROGUE","ambush",2))
local pve=assert(P.duo("ROGUE","ambush",1))
local function findSpell(spell)
    for id,n in pairs(c.nodes) do if n[1]==spell then return id end end
end
-- Definition IDs pinned via WoWSims data, not inferred from old Classic.
-- Direct opener damage, opener crit, kill-chain buff and repeated opener.
local ids={}
for _,id in ipairs(amb.sequence) do ids[id]=(ids[id] or 0)+1 end
-- actual numeric IDs from current tree by spell:
local opp=assert(findSpell(14057))
local imp=assert(findSpell(14079))
local rem=assert(findSpell(14144))
assert(amb.defs[opp].rank==5 and amb.defs[opp].order[5]==5)
assert(amb.defs[imp].rank==3 and amb.defs[imp].order[3]==8)
assert(amb.defs[rem].rank==2 and amb.defs[rem].order[2]==10)
assert(pve.defs[imp].rank==3 and pve.profile=="ambush_pve")
assert(P.duo("ROGUE","ambush",5).hasOrder==false)
assert(not P.validate("ROGUE",{amb.sequence[1]}))
local bad={} for i,id in ipairs(amb.sequence) do bad[i]=id end
bad[1]=amb.sequence[32] assert(not P.validate("ROGUE",bad))
bad[1]=nil assert(not P.validate("ROGUE",bad))
print("PASS separate Ambush PvP and PvE; Opportunity 5/5 at 14, Improved Ambush 3/3 at 17, Remorseless Attacks 2/2 at 19")
-- Mock complete native data set with actual prerequisite graph.
local all={}
for id,n in pairs(c.nodes) do all[id]={def=id,n={maxRanks=n[4],posY=n[3]*100,visibleEdges={}}} end
for id,n in pairs(c.nodes) do if n[5]~=0 then local es=all[n[5]].n.visibleEdges es[#es+1]={targetNode=id,type=3} end end
local ok,why=P.liveCheck(amb,all)
assert(ok and why=="Live ranks/edges matched",why)
all[opp].n.maxRanks=4 assert(P.liveCheck(amb,all)==false)
all[opp].n.maxRanks=5
all[opp].n.posY=100 assert(P.liveCheck(amb,all)==false)
all[opp].n.posY=0
all[999999]={def=999999,n={maxRanks=1}} assert(P.liveCheck(amb,all)==false)
all[999999]=nil
local late=amb.sequence[51]
all[late].n.visibleEdges[#all[late].n.visibleEdges+1]={targetNode=opp,type=3}
assert(P.liveCheck(amb,all)==false)
table.remove(all[late].n.visibleEdges)
local partial={[opp]=all[opp]}
assert(P.liveCheck(amb,partial)==true)
assert(P.liveCheck(amb,{})==nil)
C_Traits={GetConditionInfo=function() return {spentAmountRequired=1} end}
all[opp].n.conditionIDs={1}
assert(P.liveCheck(amb,all,1)==false)
C_Traits=nil
print("PASS live metadata complete/partial, changed cap/tier, unknown definition, invalid live edges/gates, missing metadata")
