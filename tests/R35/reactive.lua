-- Strict simulation: no protected attributes, layout or visibility mutations in combat.
local combat,mod,now=false,false,100
local writes,clicks=0,0
local secureExecution=false
local drivers={}
local uses={}
local clock,usable,stock,equipped={}, {},{[3928]=3,[5509]=1},{[13]=276895,[14]=833}
local names={[3928]="Superior Healing Potion",[5509]="Healthstone",[276895]="Transformative Cocoon",[833]="Lifestone"}
local hp,mana=2000,2000
local hidden={}
local methods={}
local function frame(secure,parent)
 return setmetatable({secure=secure,parent=parent,attrs={},shown=false}, {__index=methods})
end
local function protect(f)
 if f.secure and not secureExecution then assert(not combat,"protected mutation in combat");writes=writes+1 end
end
function methods:SetAttribute(k,v) protect(self); self.attrs[k]=v end
function methods:GetAttribute(k) return self.attrs[k] end
function methods:Show() protect(self);self.shown=true end
function methods:Hide() protect(self);self.shown=false end
function methods:SetShown(v) if v then self:Show() else self:Hide() end end
function methods:SetPoint(...) protect(self); self.point={...} end
function methods:ClearAllPoints() protect(self);self.point=nil end
function methods:GetCenter()
 if self.point then
  local x,y=self.point[2]:GetCenter()
  return x+(self.point[4] or 0),y+(self.point[5] or 0)
 end
 return 960,540
end
function methods:SetFrameRef(k,v) protect(self);self.refs=self.refs or {};self.refs[k]=v end
function methods:GetFrameRef(k) return self.refs and self.refs[k] end
function methods:Click()
 if not self:IsVisible() or not self.mouse then return end
 if self.PreClick then self:PreClick("LeftButton",false) end
 local a=self.attrs
 if a.type1 then
  assert(not combat,"simulated combat action")
  uses[#uses+1]={type=a.type1,item=a.item,spell=a.spell,unit=a.unit}
 end
end
function methods:SetSize() protect(self) end
function methods:EnableMouse(v) protect(self);self.mouse=v end
function methods:SetMouseClickEnabled(v) protect(self);self.click=v end
function methods:SetPassThroughButtons() protect(self) end
function methods:RegisterForClicks(...) protect(self); self.register={...} end
function methods:SetFrameStrata() protect(self) end
function methods:SetScript(k,v) self[k]=v end
function methods:SetText(v) self.text=v end
function methods:SetAlpha(v) self.alpha=v end
function methods:SetVertexColor(...) self.color={...} end
function methods:SetTexture(v) self.texture=v end
function methods:CreateTexture() return frame(false,self) end
function methods:CreateFontString() return frame(false,self) end
function methods:IsShown() return self.shown end
function methods:IsVisible()
 if self.driver then
  if self.driver=="hide" then return false end
  if self.driver=="[combat] hide; show" then return not combat end
  if self.driver:find("mod:ctrl",1,true) then return combat and mod end
  if self.driver:find("[combat] show",1,true) then return combat end
 end
 return self.shown and (not self.parent or self.parent==UIParent or self.parent:IsVisible())
end
for _,k in ipairs({"SetAllPoints","SetTextColor","SetWidth","SetWordWrap","SetTexCoord","SetColorTexture"}) do methods[k]=function() end end
UIParent=frame(false)
function CreateFrame(_,_,parent,template)
 local secure=template and template:find("Secure")~=nil or false
 assert(not (secure and combat),"new protected frame during combat")
 return frame(secure,parent)
end
local function state(f,k,v)
 secureExecution=true
 local handler=assert(load("return function(self,stateid,newstate) "..f.attrs["_onstate-"..k].." end"))()
 handler(f,k,v)
 secureExecution=false
end
function RegisterStateDriver(f,k,v)
 protect(f)
 if k=="duoreactive" then
  assert(v=="[combat] fight; clear")
  drivers[#drivers+1]={f=f,k=k}
  state(f,k,combat and "fight" or "clear")
 else f.driver=v end
end
local function setCombat(v)
 if combat==v then return end
 combat=v
 for _,d in ipairs(drivers) do state(d.f,d.k,v and "fight" or "clear") end
end
function UnregisterStateDriver(f) protect(f);f.driver=nil end
function GetTime() return now end
function InCombatLockdown() return combat end
function IsControlKeyDown() return mod end
function IsShiftKeyDown() return mod end
function UnitExists() return true end
function UnitIsDeadOrGhost() return false end
function UnitOnTaxi() return false end
function UnitName(u) return u=="party1" and "Oliver" or u end
function UnitHealth() return hp end
function UnitHealthMax() return 2000 end
function UnitPower() return mana end
function UnitPowerMax() return 2000 end
function GetNumSubgroupMembers() return 1 end
function UnitDistanceSquared() return 100 end
function GetInventoryItemID(_,slot) return equipped[slot] end
function GetInventoryItemCooldown(_,slot)
 local d=clock[equipped[slot]]
 return d and d[1] or 0,d and d[2] or 0,1
end
local function cd(id) local d=clock[id];return d and d[1] or 0,d and d[2] or 0,true end
C_Item={
 GetItemNameByID=function(id) return names[id] end,
 GetItemIconByID=function(id) return id end,
 GetItemCount=function(id) return stock[id] or 0 end,
 IsUsableItem=function(id) return usable[id]~=false end,
 GetItemCooldown=cd,
}
C_TooltipInfo={GetInventoryItem=function(_,slot) return {lines={{leftText=slot==14 and "Use: Restores 1000 Health." or "Use: Absorb damage and stun yourself."}}} end}
C_Container={GetContainerNumSlots=function(b) return b==0 and 2 or 0 end,GetContainerItemInfo=function(_,i) return {itemID=i==1 and 3928 or 5509} end}
local learned={["Will of the Forsaken"]=7744,["Cure Poison"]=8946,["Remove Curse"]=2782}
C_Spell={
 GetSpellInfo=function(id) for name,n in pairs(learned) do if id==name or id==n then return {name=name,spellID=n,iconID=n} end end end,
 IsSpellUsable=function() return true end,
 IsSpellInRange=function() return true end,
 GetSpellCooldown=function(id) local a,b=cd(id);return {startTime=a,duration=b,isActive=b>0} end
}
local conditions={}
local A={active=true,class="DRUID",druid=true,path="",db={off={},reactiveClicks="Direct",reactiveHealth=50,anchor={reactive={-410,-156},reactiveCC={0,0},reactiveDock={-410,-200}}}}
function A.safe(v) return v~=hidden end
function A.enabled(k) return not A.db.off[k] end
function A.trained(id) for _,n in pairs(learned) do if n==id then return true end end return false end
function A.busy() return combat end
function A.form() return 1 end
function A.module(k) local f=frame(false);A.panels=A.panels or {};A.panels[k]=f;local p=A.db.anchor[k];f:SetPoint("CENTER",UIParent,"CENTER",p[1],p[2]);return f end
function A.label(f) return f:CreateFontString() end
function A.reactiveDebuffs(u) return conditions[u] or {control={},dispels={}} end
function A.message() end
function A.spellCooldownRemaining(id) local a,b=cd(id);return math.max(0,a+b-now) end
function A.cooldownText(s,active) if s and s>0 then return "CD "..math.ceil(s).."s" elseif active then return "CD —" end end
assert(loadfile("DuoHUD/Reactive.lua"))("DuoHUD",A)
local R=A.reactive
A.reactiveBook()
local function find(name,unit)
 for i,e in ipairs(R.plan) do if e.name==name and (not unit or e.unit==unit) then return i,e end end
 error("missing action "..name)
end
local function alert(name)
 for _,r in ipairs(R.sideAlerts) do if r.shown and r.detail.text and r.detail.text:find(name,1,true) then return r end end
end
local pi=find("Superior Healing Potion")
local ti=find("Transformative Cocoon")
local hi=find("Lifestone")
local si=find("Healthstone")
local di=find("Cure Poison","player")
local bi=find("Will of the Forsaken")
local function noDock()
 assert(not A.panels.reactiveDock)
 assert(not R.buttons and not R.dockButtons)
 if combat then for _,b in ipairs(R.clickRows or {}) do assert(not b:IsVisible(),"combat click target") end end
end
setCombat(true) A.reactiveUpdate()
assert(not A.panels.reactive.shown and not R.centerAlert.shown)
noDock()
hp=800 A.reactiveUpdate()
assert(R.selected[pi] and R.selected[ti] and R.selected[si] and R.selected[hi])
assert(R.sideAlerts[1].detail.text:find("Healthstone",1,true))
assert(R.sideAlerts[2].detail.text:find("Lifestone",1,true))
assert(alert("Superior Healing Potion") and alert("Transformative Cocoon"))
for _,r in ipairs(R.sideAlerts) do assert(r.mouse==false) end
noDock()
print("PASS no permanent dock, no combat click targets; contextual health cue order")
clock[276895]={now,1.5} usable[276895]=false
clock[833]={now,1.5} usable[833]=false
A.reactiveUpdate()
assert(R.selected[ti].cooldown=="CD 2s" and R.selected[hi].cooldown=="CD 2s")
now=101 A.reactiveUpdate();assert(R.selected[ti].cooldown=="CD 1s")
now=102 A.reactiveUpdate();assert(R.selected[ti].cooldown=="WAIT")
usable[276895]=true usable[833]=true A.reactiveUpdate();assert(not R.selected[ti].cooling)
stock[5509]=0 A.reactiveUpdate();assert(not R.selected[si])
conditions.player={control={FEARED=true},dispels={}}
A.reactiveUpdate()
assert(R.selected[bi] and R.centerAlert.shown and not A.panels.reactive.shown)
assert(R.centerAlert.mouse==false)
noDock()
hp=2000 conditions.player=nil setCombat(false) A.reactiveUpdate()
assert(not A.panels.reactive.shown and not R.centerAlert.shown)
print("PASS stable cooldown and WAIT, depleted stock, CC-only, healthy and out-of-combat clearing")
local cases={
 DRUID={["Cure Poison"]=8946,["Remove Curse"]=2782},
 WARRIOR={["Berserker Rage"]=18499,["Last Stand"]=12975},
 ROGUE={["Evasion"]=5277},
 WARLOCK={["Sacrifice"]=7812},
 MAGE={["Remove Lesser Curse"]=475,["Blink"]=1953},
 PRIEST={["Dispel Magic"]=527,["Cure Disease"]=528},
 PALADIN={["Cleanse"]=4987,["Lay on Hands"]=633},
 SHAMAN={["Cure Poison"]=526,["Cure Disease"]=2870,["Tremor Totem"]=8143},
 HUNTER={["Deterrence"]=19263},
}
for class,spells in pairs(cases) do
 A.class=class A.druid=class=="DRUID" learned=spells
 clock={} setCombat(false) R.dirty=true A.reactiveBook()
 hp=700 setCombat(true) A.reactiveUpdate()
 assert(R.selected[find("Superior Healing Potion")],class)
 noDock()
end
local power=0
function UnitPowerType() return power end
local function check(class,book,h,m,cond)
 setCombat(false) A.class=class A.druid=class=="DRUID" learned=book hp=h mana=m
 conditions.player=cond or {control={},dispels={}}
 clock={} R.dirty=true A.reactiveBook() A.reactiveUpdate()
end
check("MAGE",{["Ice Block"]=11958,Blink=1953},2000,2000,{control={STUNNED=true},dispels={}})
assert(R.selected[find("Blink")] and not R.selected[find("Ice Block")])
check("MAGE",{["Cannibalize"]=20577,Evocation=12051},2000,150)
assert(R.selected[find("Cannibalize")] and not R.selected[find("Evocation")])
clock[20577]={now,100} A.reactiveUpdate();assert(R.selected[find("Evocation")])
check("WARLOCK",{["Life Tap"]=1454},1100,100)
assert(not R.selected[find("Life Tap")])
hp=2000 A.reactiveUpdate();assert(R.selected[find("Life Tap")])
check("DRUID",{["Cure Poison"]=8946},2000,1500,{control={},dispels={Poison={name="Poisoned Shot"}}})
assert(R.selected[find("Cure Poison","player")] and alert("Cure Poison"))
setCombat(true) A.reactiveUpdate();assert(alert("Cure Poison"))
clock[8946]={now,5} A.reactiveUpdate();assert(R.selected[find("Cure Poison")].cooldown=="CD 5s")
conditions.player=nil A.reactiveUpdate();assert(not alert("Cure Poison"))
power=3
check("ROGUE",{["Adrenaline Rush"]=13750},2000,100)
assert(R.selected[find("Adrenaline Rush")].label=="LOW ENERGY")
setCombat(true) A.reactiveUpdate();assert(R.selected[find("Adrenaline Rush")].label=="LOW ENERGY")
mana=2000 A.reactiveUpdate();assert(not R.selected[find("Adrenaline Rush")])
power=1
check("WARRIOR",{["Bloodrage"]=2687},1000,100);setCombat(true) A.reactiveUpdate()
assert(not R.selected[find("Bloodrage")])
hp=2000 A.reactiveUpdate();assert(R.selected[find("Bloodrage")].label=="LOW RAGE")
assert(not R.verifiedHealTip("use: restores 900 to 1500 mana at the cost of 600 to 1000 life."))
assert(R.directRestore("use: instantly restores 100 energy.")=="resource")
assert(R.directRestore("use: restores 500 to 600 mana.")=="mana")
assert(not R.directRestore("use: restores 500 mana over 20 seconds."))
assert(not R.directRestore("use: restores 500 health to your target."))
noDock()
print("PASS all nine classes, CC match, mana alternative, energy/rage, OOC/IC poison, cooldown, tooltip classification; simulated not live")

-- R34: bag item IDs known before item name cache loads; ALL recovery groups
-- survive temporary usability restrictions and rank selection is dynamic.
local bag={213564,2455,3385,5514,700001,700002,700003,700004,700005}
for _,id in ipairs(bag) do stock[id]=3 end
names[700001]="Conjured Water"
names[700002]="Conjured Muffin"
names[700003]="Unknown Mana Scroll"
names[700004]="Linen Bandage"
names[700005]="Scroll of Imbue Frost"
C_Container.GetContainerNumSlots=function(b) return b==0 and #bag or 0 end
C_Container.GetContainerItemInfo=function(_,i) return {itemID=bag[i]} end
C_Item.GetItemInfoInstant=function() return nil,nil,nil,nil,nil,0 end
local tips={
 [700001]="Use: Restores 151.2 Mana over 18 sec. Must remain seated while drinking.",
 [700002]="Use: Restores 61.2 Health over 18 sec. Must remain seated while eating.",
 [700003]="Use: Restores 400 Mana over 6 sec.",
 [700004]="Use: Heals 66 damage over 6 sec.",
 [700005]="Use: Imbues your weapon with frost damage."
}
C_TooltipInfo.GetItemByID=function(id)
 local lines={{leftText=tips[id]}}
 if id==700003 then lines[2]={leftText="Cannot be used while in combat"} end
 return {lines=lines}
end
local aura,channel={},nil
C_UnitAuras={GetAuraDataBySpellName=function(_,n) return aura[n] and {} or nil end}
function UnitChannelInfo() return channel end
usable[3385]=false
power=0
A.db.reactiveMana=30
check("MAGE",{Evocation=12051},2000,550)
local gem=find("Mana Agate")
local minor=find("Minor Mana Potion")
local lesser=find("Lesser Mana Potion")
local scroll=find("Scroll of Minor Evocation")
local water=find("Conjured Water")
local extraScroll=find("Unknown Mana Scroll")
local evocation=find("Evocation")
assert(R.selected[gem] and R.selected[minor] and not R.selected[lesser])
-- Higher-strength confirmed over-time scroll wins same-family grouping.
assert(R.selected[extraScroll] and not R.selected[scroll])
assert(R.selected[water] and not R.selected[evocation])
assert(alert("Mana Agate") and alert("Minor Mana Potion") and alert("Conjured Water"))
for _,e in ipairs(R.plan) do assert(e.name~="Scroll of Imbue Frost") end
setCombat(true) A.reactiveUpdate()
assert(not R.selected[extraScroll] and not R.selected[scroll] and not R.selected[water])
setCombat(false) A.reactiveUpdate()
assert(R.selected[extraScroll])
stock[700003]=0 A.reactiveUpdate();assert(R.selected[scroll])
setCombat(true) A.reactiveUpdate()
assert(not alert("Scroll of Minor Evocation") and alert("Minor Mana Potion") and not alert("Conjured Water"))
usable[3385]=true A.reactiveUpdate(); assert(R.selected[lesser] and not R.selected[minor])
-- GCD/inventory usability can change without a bag scan.
usable[3385]=false clock[3385]={now,120}; A.reactiveUpdate()
assert(R.selected[minor] and not R.selected[lesser])
clock[2455]={now,120};clock[5514]={now,120};clock[213564]={now,480}
A.reactiveUpdate(); assert(R.selected[evocation])
channel="Minor Evocation"; A.reactiveUpdate()
assert(not R.selected[evocation] and not R.selected[scroll] and not R.selected[minor])
channel=nil clock={}
aura.Drink=true setCombat(false) A.reactiveUpdate()
assert(not R.selected[water] and not R.selected[gem])
aura.Drink=nil A.reactiveUpdate(); assert(R.selected[water])
mana=600 A.reactiveUpdate();assert(not R.selected[gem])
mana=599 A.reactiveUpdate();assert(R.selected[gem])
hp=800 A.reactiveUpdate(); assert(R.selected[find("Conjured Muffin")] and R.selected[find("Linen Bandage")])
aura.Food=true A.reactiveUpdate();assert(not R.selected[find("Conjured Muffin")])
aura.Food=nil aura["Recently Bandaged"]=true; A.reactiveUpdate();assert(not R.selected[find("Linen Bandage")])
aura={}
hp=2000; setCombat(true)
-- Private mana amounts: native curve result is opaque to Lua and submitted
-- directly to display alpha; no comparison against restricted numbers.
local savedPower,savedMax=UnitPower,UnitPowerMax
function UnitPower() return hidden end
function UnitPowerMax() return hidden end
local token={}
C_CurveUtil={CreateCurve=function() return {SetType=function() end,AddPoint=function() end} end}
function UnitPowerPercent(u,type,unmodified,c)
 assert(u=="player" and type==0 and unmodified==false and c)
 return token
end
A.reactiveUpdate();assert(R.manaNative and R.selected[gem].native=="mana")
local foundAlpha=false
for _,f in ipairs(R.sideAlerts) do if f.shown and f.alpha==token then foundAlpha=true end end
assert(foundAlpha)
UnitPower,UnitPowerMax=savedPower,savedMax
noDock()
print("PASS R34 retained / R43 rest-only gating: Mage scroll ID, mana potions and gems uncached, rank fallback, 30% threshold, drinking/eating, combat gating, cooldown, active channel, opaque mana curve")


-- R35: real production click setup and secure state snippet under mock
-- frames. "Click" simulates the client's secure action dispatch only.
local function clickFor(e)
 for _,b in ipairs(R.clickRows or {}) do
  if b:IsVisible() and b.entry and b.entry.name==e then return b end
 end
end
local function noClicks()
 for _,b in ipairs(R.clickRows or {}) do assert(not b:IsVisible(),"unexpected click surface") end
end
setCombat(false)
power=0 hp=2000 mana=200
stock[700003]=0
usable[3385]=true
clock={}
A.reactiveUpdate()
local milk=assert(clickFor("Conjured Water"))
local scr=assert(clickFor("Scroll of Minor Evocation"))
assert(milk.attrs.item=="item:700001" and scr.attrs.item=="item:213564")
assert(milk.attrs.type1=="item" and milk.attrs.unit=="player")
assert(milk.attrs.checkselfcast==false and milk.attrs.checkfocuscast==false)
assert(milk.register[1]=="LeftButtonDown" and milk.register[2]=="LeftButtonUp")
milk:Click(); scr:Click()
assert(uses[#uses-1].item=="item:700001" and uses[#uses].item=="item:213564")
assert(uses[#uses].unit=="player")
-- Position matches the actual visible row rather than the previous action.
for i,b in ipairs(R.clickRows) do
 if b:IsVisible() then
  local f=i==5 and R.centerAlert or R.sideAlerts[i]
  local x,y=f:GetCenter()
  local bx,by=b:GetCenter()
  assert(bx==x and by==y)
 end
end
local before=writes
setCombat(true)
noClicks()
A.reactiveUpdate()
assert(writes==before,"attempted protected write in combat")
assert(not alert("Scroll of Minor Evocation"))
setCombat(false)
noClicks() -- secure exit itself cannot resurrect stale clickable actions
A.reactiveUpdate()
assert(clickFor("Scroll of Minor Evocation"))
clock[213564]={now,480}; A.reactiveUpdate()
assert(alert("Scroll of Minor Evocation") and not clickFor("Scroll of Minor Evocation"))
clock={}
A.reactiveUpdate()
scr=assert(clickFor("Scroll of Minor Evocation"))
-- If the stack was consumed just before the click, the stale action is blocked.
stock[213564]=0
local useCount=#uses
scr:Click();assert(#uses==useCount and not scr:IsVisible())
stock[213564]=3
A.reactiveUpdate()
assert(clickFor("Scroll of Minor Evocation"))
aura.Drink=true;A.reactiveUpdate();noClicks()
aura.Drink=nil
A.reactiveUpdate()
assert(clickFor("Scroll of Minor Evocation"))
A.demo=true;A.reactiveUpdate();noClicks()
A.demo=false;A.edit=true;A.reactiveUpdate();noClicks()
A.edit=false
A.db.off.reactive=true;A.reactiveUpdate();noClicks()
A.db.off.reactive=false
function UnitOnTaxi() return true end
A.reactiveUpdate();noClicks()
function UnitOnTaxi() return false end
function UnitIsDeadOrGhost() return true end
A.reactiveUpdate();noClicks()
function UnitIsDeadOrGhost() return false end
mana=2000;A.reactiveUpdate();noClicks()
-- A spell is bound to the exact learned name, never the selected hostile.
check("MAGE",{["Remove Lesser Curse"]=475},2000,2000,{control={},dispels={Curse={name="Curse"}}})
local cure=assert(clickFor("Remove Lesser Curse"))
assert(cure.attrs.type1=="spell" and cure.attrs.spell=="Remove Lesser Curse" and cure.attrs.unit=="player")
cure:Click();assert(uses[#uses].spell=="Remove Lesser Curse")
conditions.player=nil
A.reactiveUpdate();noClicks()
-- OOC private mana may render native alpha but must not be a click target.
check("MAGE",{Evocation=12051},2000,200)
function UnitPower() return hidden end
function UnitPowerMax() return hidden end
A.reactiveUpdate()
assert(R.manaNative)
noClicks()
UnitPower,UnitPowerMax=savedPower,savedMax
-- A ready CC-breaker can use the large centre cue only when out of combat.
check("MAGE",{Blink=1953},2000,2000,{control={STUNNED=true},dispels={}})
local center=assert(clickFor("Blink"))
assert(center==R.clickRows[5] and center.attrs.spell=="Blink")
setCombat(true);noClicks()
setCombat(false);noClicks()
print("PASS R35: exact item IDs and self spell actions clicked, alignment, cooldown, consumed stock, demo/edit, off/dead/taxi, secret alpha, combat state and stale exit")
