-- Exercise the production scan and supply timer code with controlled API replies.
local now,private=100,{}
local spells={[5019]="Shoot",[2136]="Fire Blast",[168]="Frost Armor",[116]="Frostbolt",[5504]="Conjure Water",[587]="Conjure Food",[122]="Frost Nova",[1953]="Blink"}
local A={active=true,db={hiddenCD={}},class="MAGE",cdList={}}
for _,n in pairs(spells) do A.cdList[#A.cdList+1]=n end
local M={}
function GetTime() return now end
function issecretvalue(v) return v==private end
function A.safe(v) return not issecretvalue(v) end
function A.good(v) return A.safe(v) and v end
function A.call(_,f) f() end
function IsPlayerSpell(id) return spells[id]~=nil end
local times,items,charges={},{},{}
local function cd(start,span,gcd) return {startTime=start,duration=span,isOnGCD=gcd,isActive=true,isEnabled=true} end
C_Spell={
 GetSpellInfo=function(k)
  for id,n in pairs(spells) do if k==id or k==n then return {name=n,spellID=id,iconID=id} end end
 end,
 GetSpellCooldown=function(id) return times[id] or {isActive=false,startTime=0,duration=0} end,
 GetSpellCharges=function(id) return charges[id] end,
 GetSpellCooldownDuration=function(id,ignore)
  assert(ignore)
  local v=times[id]
  if v then return {IsZero=function() return false end,GetRemainingDuration=function()
    if v.startTime==private then return private end
    return v.startTime+v.duration-now
  end} end
 end,
}
C_Item={GetItemCooldown=function(id) if items[id] then return items[id],items.len,1 end return 0,0,1 end}
local food={id=2}
local function loadAddon()
 assert(loadfile("DuoHUD/Cooldowns.lua"))("DuoHUD",A)
 assert(loadfile("DuoAuras/Personal/Cooldowns.lua"))("DuoSupplies",M)
 A.cooldownBook()
end
local function scan()
 A.cooldownEvent()
 A.eachCooldown(function() end)
 local a={}
 for n in pairs(A.cooldownVisible) do a[#a+1]=n end
 table.sort(a)
 return table.concat(a,",")
end
local errors=0
local function check(name,actual,expected)
 if actual~=expected then print("FAIL",name,actual,"expected",expected) errors=errors+1 else print("PASS",name) end
end
loadAddon()
for i,span in ipairs({1.5,1.9,2.4}) do
 now=now+4
 local gcd=(i==1 and 1283885 or i==2 and 61304 or 5019)
 times={[gcd]=cd(now,span,false)}
 for id in pairs(spells) do if id~=5019 then times[id]=cd(now,span,i==1) end end
 items={[2]=now,len=span}
 A.cooldownCast(5019)
 now=now+.08
 check("wand shot "..i,scan(),"")
 check("food "..i,M.cooldown(food,now),0)
 times[2136]=cd(now,8,false)
 check("real Fire Blast during shot "..i,scan(),"Fire Blast")
end
now=now+10
times={} items={}
scan()
for id in pairs(spells) do times[id]=cd(private,private,false) end
check("simultaneous private timers",scan(),"")
now=now+.28
check("same private timers next frame",scan(),"")
times={} scan()
now=now+10
times[2136]=cd(now-7.8,8,false)
items={[2]=now-119.5,len=120}
check("final fraction of Fire Blast",scan(),"Fire Blast")
check("last half-second on long food timer",M.cooldown(food,now),.5)
charges[1953]={currentCharges=1,maxCharges=2,cooldownStartTime=now-2,cooldownDuration=15}
check("real charge recovery",scan(),"Blink,Fire Blast")
charges={} times={} scan()
now=now+5
times[122]=cd(now,1.2,false)
A.cooldownCast(122)
check("confirmed short spell",scan(),"Frost Nova")
times={} scan()
now=now+8
times[2136]=cd(private,private,false)
A.cooldownCast(2136)
check("confirmed private timer",scan(),"Fire Blast")
times={} scan()
now=now+5
for id in pairs(spells) do times[id]=cd(now,2,false) end
times[5019]=nil
times[2136]=cd(now-2,8,false)
check("shared shot without GCD or Shoot info",scan(),"Fire Blast")
check("no wand or false food extras",A.db.extras and (A.db.extras.Shoot or A.db.extras["Conjure Food"]) or false,false)
assert(errors==0,tostring(errors).." failures")
for _,class in ipairs({"PRIEST","WARLOCK","MAGE"}) do
 now=now+12 times={} items={} A.class=class
 local handler
 function UnitClass() return class,class end
 function CreateFrame()
  return {RegisterEvent=function() end,SetScript=function(self,k,f) handler=f end}
 end
 loadAddon()
 A.wandRepeat(true) handler(nil,"START_AUTOREPEAT_SPELL")
 times[116]=cd(now,2.1,false)
 times[168]=cd(private,private,false)
 items={[2]=now,len=2.1}
 now=now+.28
 check(class.." auto repeat",scan(),"")
 check(class.." supply overlay",M.cooldown(food,now),0)
 now=now+.28
 check(class.." private shot remains quiet",scan(),"")
 A.wandRepeat(false) handler(nil,"STOP_AUTOREPEAT_SPELL")
 now=now+4 times={} scan()
 times[116]=cd(now,2.1,false)
 items={[2]=now,len=2.1}
 check(class.." resumes genuine timers",scan(),"Frostbolt")
 check(class.." supply recovery",M.cooldown(food,now)>2,true)
end
assert(errors==0)

