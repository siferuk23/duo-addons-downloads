local A={}
assert(loadfile("DuoAuction/GearProfiles.lua"))("DuoAuction",A)
assert(loadfile("DuoAuction/DuoAuction.lua"))("DuoAuction",A)
assert(loadfile("DuoAuction/Builds.lua"))("DuoAuction",A)
local P=A.gearProfiles
A.db={history={}}
local level,class=60,"MAGE"
function UnitClass() return "Mage",class end
function UnitLevel() return level end
local raw='( Pawn: v1: "Frost raid": Class=Mage, Spec=Frost, Intellect=0.5, SpellDamage=2, Healing=0, HitRating=1.5, CritRating=0.9, Dps=0 )'
local p=assert(P.parse(raw,"rating"))
assert(p.weights.hitPct==1.5 and p.weights.critPct==.9 and p.weights.splpwr==2 and p.weights.splheal==0)
local percent=assert(P.parse(raw,"percent"))
assert(math.abs(percent.weights.hitPct-.15)<.000001 and math.abs(percent.weights.critPct-.9/14)<.000001)
assert(not P.parse(raw,nil))
assert(not P.parse('( Pawn: v1: "bad": Strength=1, MasteryRating=2 )',"rating"))
assert(not P.parse('( Pawn: v1: "bad": Strength=1, Strength=2 )',"rating"))
assert(not P.parse('( Pawn: v1: "bad": Strength=1, Intellect=1e999 )',"rating"))
assert(not P.parse('( Pawn: v1: "bad": Strength=1, Intellect=os.execute("hello") )',"rating"))
assert(not P.parse('( Pawn: v1: "bad": Strength=1, )',"rating"))
assert(not P.parse('( Pawn: v1: "bad": Strength=0 )',"rating"))
assert(P.parse('( Pawn: v1: "ok": Strength=1, MasteryRating=0, Agility=+1.2e-1 )',"rating"))
assert(not P.save(raw,"rating","WARRIOR","arms",60))
assert(not P.save(raw,"rating","MAGE","fire",60))
assert(not P.save(raw,"rating","MAGE","frost",61))
local index,profile=P.save(raw,"rating","MAGE","frost",60)
assert(index==1 and profile.revision==1)
assert(P.save('( Pawn: v1: "Frost solo": Intellect=1, Stamina=2 )',"rating","MAGE","frost",60)==2)
assert(#P.list()==2)
A.db.gearEngine="pawn" A.db.pawnActive=index
assert(not ForeverLevelingBiS_API and A.api()==P.api)
assert(P.api.GetWeights("MAGE","frost",60)==profile.weights)
assert(not P.api.GetWeights("MAGE","frost",59))
assert(not P.api.GetWeights("MAGE","fire",60))
assert(not P.api.GetWeights("WARRIOR","arms",60))
assert(P.snapshotMatches({scoreSource="pawn",pawnRevision=1,level=60}))
assert(not P.snapshotMatches({scoreSource="pawn",pawnRevision=2,level=60}))
assert(not P.snapshotMatches({level=60}))
level=59 assert(not P.snapshotMatches({scoreSource="pawn",pawnRevision=1,level=60}))
level=60
local data,tip={},{}
C_Item={GetItemStats=function(l)return data[l] end, GetItemInfoInstant=function()return 1,nil,nil,"INVTYPE_HEAD",1,4,1 end}
C_TooltipInfo={GetHyperlink=function(l)return {lines={{leftText=tip[l] or ""}}} end}
local j={worn={},out={}}
assert(A.preparePawn(j) and j.pawn and j.estimate)
local function score(l,stats,text)
    data[l]=stats tip[l]=text j.out={}
    A.scoreBuildItem(j,{link=l,kind="HEAD"},{HEAD={1}},{"Head"},60)
    return j.out[1] and j.out[1].delta or 0
end
assert(score("heal",{ITEM_MOD_HEALING_DONE_SHORT=60,ITEM_MOD_SPELL_HEALING_DONE_SHORT=60,ITEM_MOD_INTELLECT_SHORT=10})==5)
assert(score("shared",{ITEM_MOD_SPELL_POWER_SHORT=12,ITEM_MOD_SPELL_DAMAGE_DONE_SHORT=12,ITEM_MOD_HEALING_DONE_SHORT=12},"Increases damage and healing done by magic spells and effects by up to 12.")==24)
assert(score("split",{ITEM_MOD_SPELL_POWER_SHORT=54,ITEM_MOD_HEALING_DONE_SHORT=54,ITEM_MOD_SPELL_DAMAGE_DONE_SHORT=9},"Increases healing done by up to 54 and damage done by up to 9.")==18)
assert(score("hitraw",{ITEM_MOD_HIT_RATING_SHORT=10})==15)
assert(score("hitpct",{},"Equip: Improves your chance to hit by 1%.")==15)
assert(score("hitboth",{ITEM_MOD_HIT_RATING_SHORT=10},"Equip: Improves your chance to hit by 1%.")==15)
assert(score("critraw",{ITEM_MOD_CRIT_RATING_SHORT=14})==12.6)
assert(score("spell",{ITEM_MOD_SPELL_DAMAGE_DONE_SHORT=10})==20)
j.worn[1]="spell"
assert(score("upgrade",{ITEM_MOD_SPELL_DAMAGE_DONE_SHORT=12})==4)
assert(j.out[1].scoreSource=="pawn" and j.out[1].pawnRevision==1)
A.db.history[1]={scoreSource="pawn",pawnRevision=1,level=60}
A.db.index=1
assert(A.current()==A.db.history[1])
A.db.pawnActive=2 assert(A.current()==nil)
ForeverLevelingBiS_API={GetGain=function()end,ScoreItem=function()end}
A.db.gearEngine="flb" assert(A.api()==ForeverLevelingBiS_API and A.current()==nil)
A.db.history[1]={level=60} assert(A.current())
class="PRIEST" A.db.gearEngine="pawn" assert(not A.api())
print("PASS Pawn parsing/units/metadata, independent scoring, healing vs damage, ratings once, worn comparisons, profiles, level and cache isolation, FLB fallback")
assert(P.rowMatches({scoreSource="pawn",pawnRevision=1},{scoreSource="pawn",pawnRevision=1}))
assert(not P.rowMatches({scoreSource="pawn",pawnRevision=1},{scoreSource="pawn",pawnRevision=2}))
assert(not P.rowMatches({},{scoreSource="pawn",pawnRevision=1}))
assert(not P.rowMatches({scoreSource="pawn",pawnRevision=1},{}))
print("PASS stale purchased and shopping score provenance")
