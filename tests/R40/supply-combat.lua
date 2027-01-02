local M={}
local combat=false
function InCombatLockdown() return combat end
local auras={}
C_UnitAuras={GetAuraDataByIndex=function(_,i) return auras[i] end,GetAuraDataBySpellName=function(_,name)
 for _,a in ipairs(auras) do if a.name==name then return a end end
end}
local secret=false
C_Secrets={ShouldAurasBeSecret=function() return secret end}
assert(loadfile("DuoAuras/Personal/Effects.lua"))("DuoSupplies",M)
assert(loadfile("DuoAuras/Personal/CombatHints.lua"))("DuoSupplies",M)
local function spell(name,id) return {name=name,id=id,spell=true,icon=id} end
local frost,ice,mage,ai,ab=spell("Frost Armor",168),spell("Ice Armor",7302),spell("Mage Armor",6117),spell("Arcane Intellect",1459),spell("Arcane Brilliance",23028)
local armour={key="Armour",name="Armour",auraNames={"Mage Armor","Ice Armor","Frost Armor"},list={mage,ice,frost},activeName="Frost Armor",lastMissing=false}
local intellect={key="Intellect",name="Intellect",auraNames={"Arcane Intellect","Arcane Brilliance"},list={ab,ai},activeName="Arcane Brilliance",lastMissing=false}
local food={key="food",list={{id=111}},lastMissing=true}
local pet={key="Pet",list={{name="Summon Imp",id=688,spell=true,noTarget=true}},lastMissing=true}
local hand={key="hand16",auraNames={"Rockbiter Weapon"},hand=16,list={{name="Rockbiter Weapon",id=8017,spell=true,noTarget=true}},lastMissing=true}
local db={clickKey="alt",moveKey="shift",hide={},pin={},catalog={},spellOff={}}
local snapshot={food,intellect,pet,armour,hand}
local p,key=M.combatBuffPlan(snapshot,db,false)
assert(key=="alt" and #p==2)
assert(p[1].key=="Armour" and p[1].slot==1 and p[1].item==frost)
assert(p[2].key=="Intellect" and p[2].slot==2 and p[2].item==ai)
assert(M.combatBuffCondition(key)=="[combat,mod:alt] show; hide")
local b={attrs={}}
function b:SetAttribute(k,v) assert(not combat,"combat attribute mutation");self.attrs[k]=v end
assert(M.bindCombatBuff(b,p[1]))
assert(b.attrs["alt-type1"]=="spell" and b.attrs["alt-spell1"]=="Frost Armor" and b.attrs["alt-unit1"]=="player")
assert(b.attrs["alt-checkselfcast1"]==false and b.attrs["alt-checkfocuscast1"]==false and b.attrs["alt-checkmouseovercast1"]==false)
assert(b.attrs["*type1"]=="none" and b.attrs["*type2"]=="none")
combat=true
auras={{name="Frost Armor",spellId=168},{name="Arcane Intellect",spellId=1459}}
C_Item={GetItemCount=function() return 2 end}
function GetWeaponEnchantInfo() return false end
local hints=M.combatSupplyHints(snapshot,db)
for _,h in ipairs(hints) do assert(h.group~=armour and h.group~=intellect) end
auras={{name="Arcane Intellect",spellId=1459}}
hints=M.combatSupplyHints(snapshot,db)
local missing
for _,h in ipairs(hints) do if h.group==armour then missing=h end end
assert(missing and not missing.uncertain and p[1].slot==1)
assert(not M.bindCombatBuff(b,p[2]) and b.attrs["alt-spell1"]=="Frost Armor")
auras={{name="Frost Armor",spellId=168},{name="Arcane Intellect",spellId=1459}}
hints=M.combatSupplyHints(snapshot,db)
for _,h in ipairs(hints) do assert(h.group~=armour) end
combat=false
db.pin.Armour=ice.id db.pin.Intellect=ab.id
p,key=M.combatBuffPlan(snapshot,db,false)
assert(p[1].item==ice and p[2].item==ab)
db.clickKey="ctrl"
p,key=M.combatBuffPlan(snapshot,db,false)
assert(M.combatBuffCondition(key)=="[combat,mod:ctrl] show; hide")
assert(M.bindCombatBuff(b,p[1]))
assert(b.attrs["alt-type1"]==nil and b.attrs["ctrl-spell1"]=="Ice Armor" and b.attrs["ctrl-unit1"]=="player")
for _,k in ipairs({"direct","off","shift"}) do
 db.clickKey=k p,key=M.combatBuffPlan(snapshot,db,false) assert(#p==0 and not key)
end
db.clickKey="alt"
assert(#M.combatBuffPlan(snapshot,db,true)==0)
db.off=true assert(#M.combatBuffPlan(snapshot,db,false)==0) db.off=false
db.hide.Armour=true p,key=M.combatBuffPlan(snapshot,db,false) assert(#p==1 and p[1].key=="Intellect")
db.hide.Armour=nil db.spellOff["Ice Armor"]=true db.pin.Armour=nil db.spellOff["Frost Armor"]=true
p,key=M.combatBuffPlan(snapshot,db,false) assert(p[1].item==mage)
assert(M.bindCombatBuff(b,nil) and not b.attrs["ctrl-type1"])
print("PASS self-only prepared combat bindings, armour expiration/reapplication, fixed slots, pins/ranks and modifier changes, no reagent default, no item/pet/weapon action, no combat attribute writes")
