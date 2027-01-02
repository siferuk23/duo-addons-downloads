local M={}
local secret={}
function issecretvalue(v) return v==secret end
local now=10000
function GetTime() return now end
assert(loadfile("DuoAuras/Personal/Effects.lua"))("DuoSupplies",M)
assert(loadfile("DuoAuras/Personal/Choices.lua"))("DuoSupplies",M)
assert(loadfile("DuoAuras/Personal/CombatHints.lua"))("DuoSupplies",M)
local E=M.effects
local d={pin={},hide={},spellOff={},catalog={},itemWatch={},role="caster",watchMode="all"}
local function aura(name,id,duration,remaining)
 return {name=name,spellId=id,duration=duration,expirationTime=now+remaining}
end
for _,row in ipairs({{30,3},{120,12},{300,30},{600,60},{900,90},{1800,120},{3600,120}}) do
 local duration,lead=row[1],row[2]
 assert(not E.renewalExpiry(aura("Frost Armor",168,duration,lead+.1),d,now))
 assert(E.renewalExpiry(aura("Frost Armor",168,duration,lead),d,now)==now+lead)
end
assert(not E.renewalExpiry({duration=0,expirationTime=0},d,now))
assert(not E.renewalExpiry({duration=secret,expirationTime=now+20},d,now))
assert(not E.renewalExpiry({duration=300,expirationTime=secret},d,now))
assert(not E.renewalExpiry(aura("Expired",1,300,0),d,now))
d.renewalMax=0 assert(not E.renewalExpiry(aura("Frost Armor",168,1800,1),d,now))
d.renewalMax=45 assert(not E.renewalExpiry(aura("Frost Armor",168,1800,46),d,now))
d.renewalMax=nil
assert(E.renewalText(now+90,now)=="1:30" and E.renewalText(now+30,now)=="30s")
print("PASS adaptive 30s/2m/5m/10m/15m/30m/60m durations, exact boundary, configurable cap/off, secret/permanent/expired timing")

local frost={name="Frost Armor",id=168,spell=true,score=0}
local food={name="Roasted Boar Meat",id=2681,score=10}
local elixir={name="Elixir of Defense",id=3389,score=10,self=true,families={"armor"},auraName="Defense",auraID=3220}
d.catalog[3389]={name=elixir.name,spell=elixir.auraName,sid=elixir.auraID,key="buff-armor",families=elixir.families}
local function groups()
 return {
 Armour={key="Armour",name="Armour",auraNames={"Frost Armor","Ice Armor"},activeName="Frost Armor",list={frost}},
 food={key="food",name="Food",list={food}},
 ["buff-armor"]={key="buff-armor",name="Armor",list={elixir}},
 }
end
local active={Armour=true,food=true}
local au={aura("Frost Armor",168,1800,120),aura("Well Fed",200,900,90),aura("Defense",3220,300,30),aura("Nutritious Food",201,10,1)}
local context=E.renewalContext(au,d,now,{})
M.suggested={}
local list,watch=M.selectGroups(d,groups(),active,E.active(au,d.catalog),context)
assert(#list==3 and #watch==0)
local map={} for _,g in ipairs(list) do map[g.key]=g.renewal end
assert(map.Armour==now+120 and map.food==now+90 and map["buff-armor"]==now+30)
-- Refreshed food / armor disappear; short unrelated eating aura is not a replacement.
au={aura("Frost Armor",168,1800,1700),aura("Well Fed",200,900,890),aura("Defense",3220,300,280),aura("Nutritious Food",201,10,1)}
context=E.renewalContext(au,d,now,{})
list,watch=M.selectGroups(d,groups(),active,E.active(au,d.catalog),context)
assert(#list==0 and #watch==3)
assert(E.nextRenewalCheck(context)>now)
assert(not next(E.groupRenewals(groups().food,E.renewalContext({aura("Nutritious Food",201,10,1)},d,now,{}))))
-- A second, longer matching aura blocks early reapplication.
local mixed={aura("Frost Armor",168,1800,15),aura("Ice Armor",7302,1800,1200)}
assert(not next(E.groupRenewals(groups().Armour,E.renewalContext(mixed,d,now,{}))))
-- An identical-name stat proc with another public ID is not the known elixir.
local proc={aura("Defense",999,30,2)}
assert(not next(E.groupRenewals(groups()["buff-armor"],E.renewalContext(proc,d,now,{}))))
-- Stable coverage blocks an early recommendation; matching known item rank may refresh.
local conflict={aura("Defense",3220,300,20),aura("Scroll of Protection",999,900,800)}
assert(not next(E.groupRenewals(groups()["buff-armor"],E.renewalContext(conflict,d,now,{}))))
local oldRank={name="Old Defense Elixir",id=9991,score=1,self=true,families={"armor"},auraName="Old Defense",auraID=9992}
d.catalog[9991]={name=oldRank.name,spell=oldRank.auraName,sid=oldRank.auraID,key="buff-armor",families={"armor"}}
assert(E.groupRenewals(groups()["buff-armor"],E.renewalContext({aura("Old Defense",9992,900,70)},d,now,{}))[elixir.id]==now+70)
print("PASS early class/food/elixir groups, refreshed coverage and snapshots, no eating/proc/longer equivalent false warnings, known equivalent item rank")

-- Combat observation preserves timings and newly missing groups.
local restricted=false
C_Secrets={ShouldAurasBeSecret=function() return restricted end}
C_UnitAuras={GetAuraDataByIndex=function(_,i) return au[i] end,GetAuraDataBySpellName=function(_,name)
 for _,a in ipairs(au) do if a.name==name then return a end end
end}
C_Item={GetItemCount=function() return 3 end}
function GetWeaponEnchantInfo() return false,nil,nil,nil,false end
local snap=watch
local hint=M.combatSupplyHints(snap,d) assert(#hint==0)
au={aura("Frost Armor",168,1800,100),aura("Well Fed",200,900,80),aura("Defense",3220,300,20)}
hint=M.combatSupplyHints(snap,d) assert(#hint==2)
for _,h in ipairs(hint) do assert(h.renewal and not h.uncertain) end
au={aura("Frost Armor",168,1800,1799),aura("Well Fed",200,900,899),aura("Defense",3220,300,299)}
assert(#M.combatSupplyHints(snap,d)==0)
au={} restricted=true assert(#M.combatSupplyHints(snap,d)==0)
restricted=false hint=M.combatSupplyHints(snap,d) assert(#hint==2)
for _,h in ipairs(hint) do assert(not h.renewal) end
print("PASS combat class/elixir early refresh, food deferred, cleared after recast, restricted absence not guessed, confirmed missing")

local left=300000
function GetWeaponEnchantInfo() return true,left,0,55,false end
local w=E.weaponState(now)[16]
assert(w.active and w.observed==300 and not E.weaponRenewal(w,d,now))
now=now+270 left=30000
w=E.weaponState(now)[16]
assert(w.observed==300 and E.weaponRenewal(w,d,now)==now+30)
now=now+1 left=1800000
w=E.weaponState(now)[16] assert(w.observed==1800 and not E.weaponRenewal(w,d,now))
now=now+1680 left=120000 w=E.weaponState(now)[16] assert(E.weaponRenewal(w,d,now)==now+120)
left=secret assert(not E.weaponRenewal(E.weaponState(now)[16],d,now))
print("PASS temporary weapon renewal based on observed length, 5 min/30 min thresholds, renewal reset, secret remaining not guessed")
