local A={}
assert(loadfile("DuoAuction/Builds.lua"))("DuoAuction",A)
local weights={splpwr=2,splheal=4,int=1}
local data,tip={},{}
function A.api() return {GetSpec=function()return "frost","held","MAGE" end,GetWeights=function()return weights end} end
C_Item={GetItemStats=function(l)return data[l] end, GetItemInfoInstant=function()return 1,nil,nil,"HEAD",1,4,1 end}
C_TooltipInfo={GetHyperlink=function(l)return {lines={{leftText=tip[l] or ""}}} end}
local j={level=36,worn={},out={}}
A.prepareMage(j)
assert(j.estimate and j.mageTarget.class=="MAGE")
local function score(l,stats,text)
 data[l]=stats tip[l]=text
 j.out={}
 A.scoreBuildItem(j,{link=l,kind="HEAD"},{HEAD={1}},{"Head"},36)
 return j.out[1] and j.out[1].delta or 0
end
assert(score("healer",{ITEM_MOD_SPELL_HEALING_DONE_SHORT=54,ITEM_MOD_INTELLECT_SHORT=5})==5)
assert(score("damage",{ITEM_MOD_SPELL_DAMAGE_DONE_SHORT=12,ITEM_MOD_INTELLECT_SHORT=5})==29)
assert(score("hybrid",{ITEM_MOD_SPELL_POWER_SHORT=12,ITEM_MOD_SPELL_DAMAGE_DONE_SHORT=12,ITEM_MOD_HEALING_DONE_SHORT=12},"Increases damage and healing done by magic spells and effects by up to 12.")==24)
assert(score("mixed",{},"Increases healing done by up to 52 and damage done by up to 9.")==18)
assert(score("frost",{},"Increases damage done by Frost spells and effects by up to 17.")==34)
assert(score("fire",{},"Increases damage done by Fire spells and effects by up to 17.")==0)
j.worn[1]="healer"
assert(score("replace",{ITEM_MOD_SPELL_DAMAGE_DONE_SHORT=12,ITEM_MOD_INTELLECT_SHORT=5})==24)
j.target={class="PRIEST",spec="holy",level=36} j.scores={} j.worn={}
assert(score("priest",{ITEM_MOD_SPELL_HEALING_DONE_SHORT=54})==216)
print("PASS Mage scores, weighted damage, healing, duplicates, schools, worn comparison and Priest preservation")

