local A={active=true,db={off={}},cdKnown={}}
local combat,trained,auras,stock,mods,power=false,{},{},{},{},{}
function A.enabled(n) return not A.db.off[n] end
function A.safe(v) return true end
function A.good(v) return v end
function A.trained(id) return trained[id] or false end
function A.busy() return combat end
function A.quiet() return false end
function A.dispelKinds() return {} end
function A.message() end
function InCombatLockdown() return combat end
function GetModifiedClick(n) return mods[n] or "NONE" end
function UnitPowerType(u) return power[u] or 0 end
function UnitExists(u) return true end
function UnitIsConnected(u) return true end
function UnitIsDeadOrGhost(u) return false end
function UnitIsVisible(u) return true end
function UnitIsUnit(a,b) return a==b end
function UnitInRange(u) return true,true end
function IsInRaid() return false end
C_Item={GetItemCount=function(id) return stock[id] or 0 end}
C_UnitAuras={GetAuraDataByIndex=function(u,i) return (auras[u] or {})[i] end}
assert(loadfile("DuoHUD/PartyBuffs.lua"))("DuoHUD",A)
assert(loadfile("DuoHUD/PartyClicks.lua"))("DuoHUD",A)
local function learn(class,spells,ids)
 A.class=class A.druid=class=="DRUID" A.cdKnown={} trained=ids or {}
 for i,name in ipairs(spells) do A.cdKnown[i]={name=name,id=100000+i} end
 A.partyBuffBook()
end
local function card(u)
 local b={attrs={["*type1"]="target",type2="spell",spell2="Dispel",unit2=u}}
 function b:SetAttribute(k,v) assert(not combat,"protected write in combat: "..k); self.attrs[k]=v end
 return {button=b,unit=u}
end
local function prepare(a,heal)
 local p,m=A.partyBuffPlan(a.unit)
 assert(A.bindPartyBuffs(a,p,m,heal))
 return p,m,a.button.attrs
end
local function match(attrs,mod,i,spell,unit)
 local prefix=mod.."-"
 assert(attrs[prefix.."type"..i]=="spell")
 assert(attrs[prefix.."spell"..i]==spell, tostring(attrs[prefix.."spell"..i]).." != "..spell)
 assert(attrs[prefix.."unit"..i]==unit)
 for _,flag in ipairs({"checkselfcast","checkfocuscast","checkmouseovercast"}) do
  assert(attrs[prefix..flag..i]==false)
 end
end

learn("DRUID",{"Mark of the Wild","Thorns"},{[1126]=true,[774]=true})
for i=1,4 do
 local u="party"..i
 local a=card(u)
 auras[u]={{name="Mark of the Wild"},{name="Thorns"}}
 assert(not A.partyBuffNeed(u))
 local plan,mod,x=prepare(a)
 assert(#plan==2 and mod=="alt")
 match(x,"alt",1,"Mark of the Wild",u)
 match(x,"alt",2,"Thorns",u)
 assert(x["*type1"]=="target" and x.type2=="spell" and x.spell2=="Dispel")
 local sig=A.partyBuffSignature(plan,mod)
 combat=true
 auras[u]={}
 local msg,needs=A.partyBuffNeed(u)
 assert(msg=="Need MotW + Thorns")
 assert(A.partyBuffCardHint(a,needs[1]).button==1)
 assert(A.partyBuffCardHint(a,needs[2]).button==2)
 assert(not A.bindPartyBuffs(a,{},nil,false))
 assert(A.partyBuffSignature(a.buffActions,a.buffModifier)==sig)
 match(x,"alt",1,"Mark of the Wild",u)
 match(x,"alt",2,"Thorns",u)
 auras[u]={{name="Thorns"}}
 local _,remaining=A.partyBuffNeed(u)
 assert(#remaining==1 and remaining[1].spell=="Mark of the Wild")
 combat=false
end
print("PASS four cards; buff actions prepared even when covered, combat warnings update without protected writes, ordinary target and dispel unchanged")

local a=card("party2")
learn("DRUID",{"Mark of the Wild","Gift of the Wild","Thorns"},{[1126]=true,[21849]=true,[774]=true})
stock[17021]=1
local p,m,x=prepare(a)
match(x,"alt",1,"Gift of the Wild","party2")
combat=true stock[17021]=0
auras.party2={}
local _,needs=A.partyBuffNeed("party2")
assert(needs[1].spell=="Mark of the Wild")
assert(not A.partyBuffCardHint(a,needs[1]))
match(x,"alt",1,"Gift of the Wild","party2")
combat=false
p,m,x=prepare(a)
match(x,"alt",1,"Mark of the Wild","party2")
mods.SELFCAST="ALT"
p,m,x=prepare(a)
assert(m=="ctrl" and not x["alt-type1"])
match(x,"ctrl",1,"Mark of the Wild","party2")
A.db.quickCast=true A.db.partyBuffKey="shift"
p,m,x=prepare(a,true)
assert(m=="ctrl" and x["shift-spell1"]=="Rejuvenation")
match(x,"ctrl",2,"Thorns","party2")
mods.FOCUSCAST="CTRL"
p,m,x=prepare(a,true)
assert(#p==0 and not m and not x["ctrl-type1"] and x["shift-spell1"]=="Rejuvenation")
mods={} A.db.quickCast=false A.db.partyBuffKey="auto"
print("PASS group reagent changes only rebind outside combat, exact hint, modifier conflicts/cleanup and optional Shift Rejuvenation preserved")

learn("MAGE",{"Arcane Intellect","Arcane Brilliance","Amplify Magic"})
p,m,x=prepare(a)
match(x,"alt",1,"Arcane Intellect","party2")
assert(#p==1 and x["alt-type2"]=="none")
stock[17020]=1 p,m,x=prepare(a)
match(x,"alt",1,"Arcane Brilliance","party2")
learn("PRIEST",{"Power Word: Fortitude","Divine Spirit"})
p,m,x=prepare(a)
match(x,"alt",1,"Power Word: Fortitude","party2")
match(x,"alt",2,"Divine Spirit","party2")
learn("PALADIN",{"Blessing of Wisdom","Blessing of Might"})
p,m,x=prepare(a) match(x,"alt",1,"Blessing of Wisdom","party2")
power.party2=1 p,m,x=prepare(a) match(x,"alt",1,"Blessing of Might","party2")
assert(#p==1)
learn("WARRIOR",{"Battle Shout"})
p,m,x=prepare(a) match(x,"alt",1,"Battle Shout","player")
for _,class in ipairs({"HUNTER","WARLOCK","SHAMAN","ROGUE"}) do
 learn(class,{"Fake Spell"})
 p,m,x=prepare(a) assert(#p==0 and not x["alt-type1"] and not x["alt-type2"])
end
learn("MAGE",{"Arcane Intellect"})
p,m,x=prepare(a) assert(#p==1)
A.db.off.checkBuff=true p,m,x=prepare(a) assert(#p==0 and not x["alt-type1"])
A.db.off.checkBuff=false A.db.off.partyClicks=true
p,m,x=prepare(a) assert(#p==0 and not x["alt-type1"])
print("PASS class-aware learned buffs, reagent variant, Paladin nonstacking role selection, warrior group shout, no irrelevant action, disabled controls")
A.db.off.partyClicks=false
learn("DRUID",{"Mark of the Wild","Thorns"},{[774]=true})
A.db.quickCast=true
mods.SELFCAST="ALT"
function A.dispelKinds() return {Curse=2782,Poison=2893} end
A.dispelNames={Curse="Remove Curse",Poison="Abolish Poison"}
local d,dm=A.partyDispelPlan()
local a=card("party4")
A.bindPartyDispels(a,d,dm)
local buffs,mod,attrs=prepare(a,true)
match(attrs,"ctrl",1,"Mark of the Wild","party4")
match(attrs,"ctrl",2,"Thorns","party4")
assert(attrs.type2=="spell" and attrs.spell2=="Remove Curse" and attrs.unit2=="party4")
assert(attrs.type3=="spell" and attrs.spell3=="Abolish Poison" and attrs.unit3=="party4")
assert(attrs["shift-type1"]=="spell" and attrs["shift-spell1"]=="Rejuvenation")
assert(attrs["*type1"]=="target")
assert(A.partyDispelHint(a,"Curse")=="Right" and A.partyDispelHint(a,"Poison")=="Middle")
print("PASS actual dispel and buff configuration together; Ctrl buff, Shift heal, plain target/curse/poison coexist")
