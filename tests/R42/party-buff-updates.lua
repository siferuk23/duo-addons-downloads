local A={active=true,db={off={}},cdKnown={}}
local combat,restricted=false,false
local secret={}
function A.safe(v) return v~=secret end
function A.good(v) return A.safe(v) and v end
function A.enabled(n) return not A.db.off[n] end
function A.trained(id) return id==1126 or id==467 end
function A.busy() return combat end
function A.quiet() return false end
function UnitExists() return true end
function UnitIsConnected() return true end
function UnitIsDeadOrGhost() return false end
function UnitIsVisible() return true end
function UnitInRange() return true,true end
function IsInRaid() return false end
local now=10
function GetTime() return now end
local auras,ids={},{}
C_Secrets={ShouldAurasBeSecret=function() return restricted end,ShouldSpellAuraBeSecret=function() return restricted end}
C_UnitAuras={
 GetAuraDataByIndex=function(u,i) if restricted then error("cannot enumerate") end return (auras[u] or {})[i] end,
 GetAuraDataBySpellName=function(u,n) if restricted then error("cannot query name") end end,
 GetUnitAuraBySpellID=function(u,id) return (ids[u] or {})[id] end
}
C_Item={GetItemCount=function() return 0 end}
assert(loadfile("DuoHUD/PartyBuffs.lua"))("DuoHUD",A)
A.class="DRUID" A.partyBuffBook()
for _,u in ipairs({"party1","party2","party3","party4"}) do assert(A.partyBuffNeed(u)=="Need MotW + Thorns") end
combat=true restricted=true
-- Individual party targets remain distinct.
ids.party1={[1126]={name=secret,spellId=1126}}
assert(A.partyBuffNeed("party1")=="Need Thorns?")
assert(A.partyBuffNeed("party2")=="Need MotW? + Thorns?")
-- Personal or another member's event must not clear this member.
A.notePartyBuffAura("player",{addedAuras={{auraInstanceID=20,isHelpful=true,name="Mark of the Wild"}}})
assert(A.partyBuffNeed("party2")=="Need MotW? + Thorns?")
A.notePartyBuffAura("party2",{addedAuras={{auraInstanceID=21,isHelpful=true,name="Mark of the Wild",expirationTime=100}}})
assert(A.partyBuffNeed("party2")=="Need Thorns?")
A.notePartyBuffAura("party2",{addedAuras={{auraInstanceID=22,isHelpful=true,name="Thorns",expirationTime=100}}})
assert(not A.partyBuffNeed("party2"))
assert(A.partyBuffNeed("party3")=="Need MotW? + Thorns?")
-- Clear caches on identity changes; secret or harmful events cannot cover.
A.clearPartyBuffHistory("party2")
restricted=false assert(A.partyBuffNeed("party2")=="Need MotW + Thorns")
restricted=true
A.notePartyBuffAura("party2",{addedAuras={{auraInstanceID=21,isHelpful=false,name="Mark of the Wild"},{auraInstanceID=22,isHelpful=true,name=secret,spellId=secret}}})
assert(A.partyBuffNeed("party2")=="Need MotW? + Thorns?")
A.notePartyBuffAura("party2",{addedAuras={{auraInstanceID=23,isHelpful=true,name="Mark of the Wild",expirationTime=now+1}}})
assert(A.partyBuffNeed("party2")=="Need Thorns?")
-- Public full scan observes loss and alerts again.
restricted=false assert(A.partyBuffNeed("party2")=="Need MotW + Thorns")
print("PASS party exact spell ID and per-member aura deltas during restricted scans; no cross-target/secret/harmful evidence; roster and full-scan reset")
