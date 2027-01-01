local A={active=true,db={off={}}}
function A.enabled(k) return not A.db.off[k] end
local combat=false
function InCombatLockdown() return combat end
function A.safe(v) return true end
function A.good(v) return v end
function A.module() return {} end
function A.label() return {} end
local trained={}
function IsPlayerSpell(id) return trained[id]~=nil end
function UnitExists() return true end
function GetPetActionInfo(i) return trained.pet and i==3 and "Devour Magic" or nil end
assert(loadfile("DuoHUD/Track.lua"))("DuoHUD",A)
assert(loadfile("DuoHUD/PartyClicks.lua"))("DuoHUD",A)
local function refresh(class,spells)
 A.class=class trained=spells A.cdKnown={}
 A.dispelBook()
 return A.partyDispelPlan()
end
local function card(u)
 local b={attrs={}}
 function b:SetAttribute(k,v) assert(not combat,"protected attr updated in combat"); self.attrs[k]=v end
 return {button=b,unit=u}
end
local function check(plan,map,expected)
 for i=1,4 do
  local a=card("party"..i)
  assert(A.bindPartyDispels(a,plan,map))
  for kind,button in pairs(expected) do
   local e=map[kind]
   assert(e and e.button==button,kind)
   local attrs=a.button.attrs
   assert(attrs["type"..button]=="spell" and attrs["spell"..button]==e.name)
   assert(attrs["unit"..button]=="party"..i)
   assert(attrs["checkselfcast"..button]==false and attrs["checkfocuscast"..button]==false and attrs["checkmouseovercast"..button]==false)
   assert(A.partyDispelHint(a,kind)==e.short)
  end
  combat=true
  assert(not A.bindPartyDispels(a,{},{}))
  for kind in pairs(expected) do assert(A.partyDispelHint(a,kind)) end
  combat=false
  assert(A.bindPartyDispels(a,{},{}))
  for b=2,4 do assert(a.button.attrs["type"..b]==nil and a.button.attrs["spell"..b]==nil) end
 end
end
local p,m=refresh("DRUID",{[8946]=true,[2782]=true})
assert(m.Poison.name=="Cure Poison");check(p,m,{Curse=2,Poison=3})
p,m=refresh("DRUID",{[8946]=true,[2893]=true,[2782]=true})
assert(m.Poison.name=="Abolish Poison");check(p,m,{Curse=2,Poison=3})
p,m=refresh("MAGE",{[475]=true});check(p,m,{Curse=2})
p,m=refresh("PRIEST",{[527]=true,[528]=true});check(p,m,{Magic=2,Disease=3})
p,m=refresh("PRIEST",{[527]=true,[552]=true});assert(m.Disease.name=="Abolish Disease");check(p,m,{Magic=2,Disease=3})
p,m=refresh("PALADIN",{[4987]=true,[1152]=true});assert(#p==1);check(p,m,{Magic=2,Poison=2,Disease=2})
p,m=refresh("PALADIN",{[1152]=true});assert(#p==1);check(p,m,{Poison=2,Disease=2})
p,m=refresh("SHAMAN",{[526]=true,[2870]=true,[51886]=true});check(p,m,{Poison=2,Disease=3,Curse=4})
p,m=refresh("WARLOCK",{pet=true});check(p,m,{Magic=2})
p,m=refresh("WARLOCK",{});assert(#p==0)
for _,class in ipairs({"ROGUE","HUNTER","WARRIOR"}) do p,m=refresh(class,{});assert(#p==0) end
p,m=refresh("DRUID",{[8946]=true});local a=card("party4");A.bindPartyDispels(a,p,m)
combat=true
A.cdKnown={{name="Abolish Poison",id=2893}};A.dispelBook()
assert(not A.partyDispelHint(a,"Poison"))
combat=false
A.db.off.partyDispelClicks=true;p,m=A.partyDispelPlan();assert(#p==0)
print("PASS learned dispel mapping for all nine classes and every party slot; ranks, pet, Cleanse dedup, disable, stale hint, no combat writes")

