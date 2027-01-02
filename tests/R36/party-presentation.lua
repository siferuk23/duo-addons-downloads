local secret={}
local A={active=true,class="MAGE",db={}}
function A.safe(v) return v~=secret end
function A.good(v) return A.safe(v) and v end
local name,guid,power,value,max="Maggie","player-a",0,73,100
local invalidations=0
function A.clearPartyBuffHistory() invalidations=invalidations+1 end
function UnitName(u) if u=="party1" then return name end end
function UnitGUID(u) if u=="party1" then return guid end end
function UnitExists(u) return u=="party1" end
function UnitPowerType() return power end
function UnitPower() return value end
function UnitPowerMax() return max end
assert(loadfile("DuoHUD/PartyPresentation.lua"))("DuoHUD",A)
assert(A.partyIdentity("party1")=="Maggie")
name="" assert(A.partyIdentity("party1")=="Maggie")
name=secret guid=secret assert(A.partyIdentity("party1")=="Maggie")
A.refreshPartyIdentities()
assert(A.partyIdentity("party1")=="Party 1")
name="New" guid="player-b" assert(A.partyIdentity("party1")=="New")
name=secret guid="player-c" assert(A.partyIdentity("party1")=="Party 1")
assert(invalidations>0)
local B={}
function B:SetStatusBarColor(r,g,b) self.color={r,g,b} end
function B:SetMinMaxValues(lo,hi) self.max=hi end
function B:SetValue(v) self.value=v end
function B:SetShown(v) self.shown=v end
function B:Hide() self.shown=false end
for _,p in ipairs({0,1,3,secret}) do
 power=p assert(A.partyPowerMeter(B,"party1") and B.value==73 and B.max==100 and B.shown)
end
value=secret max=secret assert(A.partyPowerMeter(B,"party1") and B.value==secret and B.max==secret)
max=0 assert(not A.partyPowerMeter(B,"party1") and not B.shown)
print("PASS identity cache, empty/private names, roster invalidation, GUID reuse, mana/rage/energy/current opaque native power, no power")
