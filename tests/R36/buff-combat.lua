local secret={}
local combat,restricted=false,false
local aura={}
local A={active=true,class="MAGE",db={},cdKnown={{id=1459,name="Arcane Intellect"}}}
function A.safe(v) return v~=secret end
function A.good(v) return A.safe(v) and v end
function A.trained() return false end
function A.enabled() return true end
function A.busy() return combat end
function A.quiet() return false end
function UnitExists() return true end
function UnitIsConnected() return true end
function UnitIsDeadOrGhost() return false end
function UnitIsVisible() return true end
function IsInRaid() return false end
function IsPlayerSpell() return true end
C_Secrets={ShouldAurasBeSecret=function() return restricted end,ShouldSpellAuraBeSecret=function() return restricted end}
C_UnitAuras={GetAuraDataByIndex=function(u,i) return aura[i] end,GetAuraDataBySpellName=function(u,n)
 for _,v in ipairs(aura) do if v.name==n then return v end end
end}
assert(loadfile("DuoHUD/PartyBuffs.lua"))("DuoHUD",A)
A.partyBuffBook()
local warn,needs=A.partyBuffNeed("party1")
assert(warn=="Need AI" and needs[1].cast)
combat=true restricted=true
warn,needs=A.partyBuffNeed("party1")
assert(warn=="Need AI?" and not needs[1].cast and needs[1].uncertain)
assert(not A.partyBuffNeed("party2")) -- no earlier evidence
aura={{name="Arcane Intellect"}} assert(not A.partyBuffNeed("party1"))
aura={} assert(not A.partyBuffNeed("party1"))
restricted=false assert(A.partyBuffNeed("party1")=="Need AI")
restricted=true A.clearPartyBuffHistory("party1") assert(not A.partyBuffNeed("party1"))
print("PASS confirmed buff warnings during combat, private stale badge is advisory only, no false initial inference, positive coverage and roster invalidation")
local M={}
function issecretvalue(v) return v==secret end
assert(loadfile("DuoAuras/Personal/Effects.lua"))("DuoSupplies",M)
assert(loadfile("DuoAuras/Personal/CombatHints.lua"))("DuoSupplies",M)
local db={catalog={},hide={}}
local g={name="Intellect",key="Intellect",list={{spell=true,id=1459}},auraNames={"Arcane Intellect","Arcane Brilliance"},lastMissing=true}
local food={name="Food",key="food",list={{id=1}},lastMissing=true}
local s={g,food}
local count=5
C_Item={GetItemCount=function() return count end}
assert(#M.combatSupplyHints(s,db)==1)
assert(M.combatSupplyHints(s,db)[1].uncertain)
aura={{name="Arcane Brilliance"}} assert(#M.combatSupplyHints(s,db)==0)
aura={} assert(#M.combatSupplyHints(s,db)==0)
restricted=false assert(#M.combatSupplyHints(s,db)==1)
aura={{name="Well Fed"}} assert(#M.combatSupplyHints(s,db)==1)
aura={} count=0 assert(#M.combatSupplyHints(s,db)==1)
db.hide.Intellect=true assert(#M.combatSupplyHints(s,db)==0)
print("PASS combat personal reminders, readable expiration, secret advisory, group spell equivalence, food deferred, depleted item and hidden groups")
