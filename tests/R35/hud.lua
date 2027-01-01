local secret,combat,range={},false,true
local A={class="DRUID",active=true,druid=true,db={}}
function A.safe(x) return x~=secret end
function A.good(x) return A.safe(x) and x end
function A.module() return {} end
function A.label() return {} end
function A.enabled() return true end
function A.busy() return combat end
function A.quiet() return false end
function GetTime() return 100 end
function UnitIsConnected() return true end
function UnitExists() return true end
function UnitIsDeadOrGhost() return false end
function UnitIsUnit(a,b) return a==b end
function UnitIsVisible() return true end
function UnitInRange() return range,true end
function IsInRaid() return false end
function IsPlayerSpell(n) return n==1126 or n==8946 or n==2782 end
function GetModifiedClick(k) return k=="SELFCAST" and "ALT" or "NONE" end
C_Spell={IsSpellInRange=function(n,u) return range end}
AuraUtil={AuraFilters={Raid="RAID"}}
local poison={name="Poisoned Shot",isHarmful=true,expirationTime=152,dispelName="Poison"}
local buffs={}
C_UnitAuras={GetAuraDataByIndex=function(u,i,f)
 if i==1 and f=="HELPFUL" then return buffs[u] end
 if i==1 and f=="HARMFUL" then return poison end
end}
for _,f in ipairs({"Track","PartyBuffs","Forecast"}) do assert(loadfile("DuoHUD/"..f..".lua"))("DuoHUD",A) end
A.partyBuffBook()
for _,busy in ipairs({true,false}) do
 combat=busy
 local _,_,d,k=A.effects("party1")
 assert(d=="DEPOISON" and k=="Poison",d)
 assert(A.reactiveDebuffs("player").dispels.Poison.name=="Poisoned Shot")
 buffs.party1={name="Abolish Poison",expirationTime=108}
 assert(not A.reactiveDebuffs("party1").dispels.Poison and not A.effects("party1"))
 assert(A.reactiveDebuffs("player").dispels.Poison)
 buffs.party1.expirationTime=99
 assert(A.effects("party1")=="DEPOISON")
 buffs.party1=nil
 poison.dispelName=secret
 assert(A.effects("party1")=="DEPOISON")
 poison.name=secret
 assert(not A.effects("party1"))
 poison.name="Poisoned Shot" poison.dispelName="Poison" poison.canActivePlayerDispel=false
 assert(not A.effects("party1"))
 poison.canActivePlayerDispel=nil
 local s,n=A.partyBuffNeed("party1")
 assert(s=="Need MotW" and n[1].unit=="party1" and A.partyBuffModifier()=="ctrl")
 for _,r in ipairs({true,false,secret}) do range=r assert(A.buffInReach(n[1])==(r==true)) end
 range=true
 assert(not A.buffInReach({unit="player",cast=true}))
 buffs.party1={name="Mark of the Wild"}
 assert(not A.partyBuffNeed("party1"))
 buffs.party1=nil
 print("PASS poison with empty RAID, coverage expiration, secret handling, MotW and range gating, combat="..tostring(combat))
end
local cast=123
function UnitCastingInfo() return "Heal",nil,nil,nil,nil,nil,nil,nil,cast end
function C_Spell.GetSpellPowerCost() return {{type=0,cost=300},{type=3,cost=45}} end
function UnitGetIncomingHeals(u) return u=="party1" and 600 or 150 end
local function expect(lo,hi,...) local a,b=A.forecastRange(...) assert(a==lo and b==hi,tostring(a).." "..tostring(b)) end
expect(.5,.8,"player",0,800,1000)
expect(0,.25,"player",3,25,100)
expect(.8,1,"party1",nil,800,1000)
expect(.8,.95,"player",nil,800,1000)
expect(nil,nil,"player",nil,secret,1000)
cast=nil expect(nil,nil,"player",0,800,1000)
cast=secret expect(.5,.8,"player",0,800,1000) -- spell API accepts an opaque ID
C_Spell.GetSpellPowerCost=function() error("ID unavailable") end
expect(nil,nil,"player",0,800,1000)
print("PASS power type, cancel, secret values, incoming player and party heals, over-heal cap")

