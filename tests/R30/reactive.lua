-- Strict simulation: no protected attributes, layout or visibility mutations in combat.
local combat,mod,now=false,false,100
local writes,clicks=0,0
local clock,usable,stock,equipped={}, {},{[3928]=3,[5509]=1},{[13]=276895,[14]=833}
local names={[3928]="Superior Healing Potion",[5509]="Healthstone",[276895]="Transformative Cocoon",[833]="Lifestone"}
local hp,mana=2000,2000
local hidden={}
local methods={}
local function frame(secure,parent)
 return setmetatable({secure=secure,parent=parent,attrs={},shown=false}, {__index=methods})
end
local function protect(f)
 if f.secure then assert(not combat,"protected mutation in combat");writes=writes+1 end
end
function methods:SetAttribute(k,v) protect(self); self.attrs[k]=v end
function methods:GetAttribute(k) return self.attrs[k] end
function methods:Show() protect(self);self.shown=true end
function methods:Hide() protect(self);self.shown=false end
function methods:SetShown(v) if v then self:Show() else self:Hide() end end
function methods:SetPoint(...) protect(self); self.point={...} end
function methods:ClearAllPoints() protect(self) end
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
function RegisterStateDriver(f,_,v) protect(f);f.driver=v end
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
function A.module(k) local f=frame(false);A.panels=A.panels or {};A.panels[k]=f;return f end
function A.label(f) return f:CreateFontString() end
function A.reactiveDebuffs(u) return conditions[u] or {control={},dispels={}} end
function A.message() end
function A.spellCooldownRemaining(id) local a,b=cd(id);return math.max(0,a+b-now) end
function A.cooldownText(s,active) if s and s>0 then return "CD "..math.ceil(s).."s" elseif active then return "CD —" end end
assert(loadfile("DuoHUD/Reactive.lua"))("DuoHUD",A)
local R=A.reactive
A.reactiveBook()
local function find(name,unit)
 for i,e in ipairs(R.plan) do if e.name==name and (not unit or e.unit==unit) then return i,e,R.dockButtons[i] end end
 error("missing action "..name)
end
local pi,pe,pot=find("Superior Healing Potion")
local ti,te,trinket=find("Transformative Cocoon")
local hi,he,heal=find("Lifestone")
local si,se,stone=find("Healthstone")
local di,de,dispel=find("Cure Poison","party1")
local bi,be,breaker=find("Will of the Forsaken")
local function fire(b)
 assert(b:IsVisible() and b.mouse and b.click, "nonclickable button")
 local a=b.attrs
 assert(a["*type1"]=="item" or a["*type1"]=="spell")
 assert(not a["*macrotext1"])
 clicks=clicks+1
 return a["*type1"],a["*item1"] or a["*spell1"],a["*unit1"]
end
assert(not pot:IsVisible())
combat=true A.reactiveUpdate()
assert(A.panels.reactiveDock.shown and pot:IsVisible())
assert(not R.selected[pi] and not R.selected[ti])
assert(not A.panels.reactive.shown and pot.color==nil) -- color is icon state, not frame
local frozen=writes
hp=800 A.reactiveUpdate()
assert(R.selected[pi] and R.selected[ti] and R.selected[si] and R.selected[hi])
assert(pot.glow.alpha==1 and trinket.glow.alpha==1)
assert(not A.panels.reactive.shown,"no misleading duplicate popup")
local t,id,u=fire(pot); assert(t=="item" and id=="item:3928" and u=="player")
t,id,u=fire(trinket); assert(t=="item" and id=="item:276895")
t,id,u=fire(stone); assert(id=="item:5509")
t,id,u=fire(heal); assert(id=="item:833")
print("PASS direct health potion/Healthstone/heal trinket/absorb item have native left-click bindings and no duplicate fake alerts")
-- Simulate 1.5 second global cooldown after an unrelated cast.
clock[276895]={now,1.5} usable[276895]=false
clock[833]={now,1.5} usable[833]=false
A.reactiveUpdate()
assert(R.selected[ti] and R.selected[ti].cooldown=="CD 2s")
assert(R.selected[hi] and R.selected[hi].cooldown=="CD 2s")
assert(trinket:IsVisible() and trinket.cdLabel.text=="2s" and trinket.glow.alpha==.50)
now=101 A.reactiveUpdate()
assert(R.selected[ti].cooldown=="CD 1s")
now=102 A.reactiveUpdate()
assert(R.selected[ti].cooldown=="WAIT" and trinket:IsVisible())
usable[276895]=true usable[833]=true A.reactiveUpdate()
assert(R.selected[ti] and not R.selected[ti].cooling and trinket.glow.alpha==1)
clock[276895]={now,120} A.reactiveUpdate()
assert(R.selected[ti].cooldown=="CD 120s" and trinket:IsVisible())
assert(writes==frozen)
print("PASS stable trinket cue through GCD, real cooldown, transient unusability and ready state without protected mutations")
conditions.party1={control={},dispels={Poison={name="Venom"}}}
A.reactiveUpdate()
assert(R.selected[di] and not dispel:IsVisible() and A.panels.reactive.shown)
mod=true A.reactiveUpdate()
assert(dispel:IsVisible() and not A.panels.reactive.shown)
t,id,u=fire(dispel);assert(t=="spell" and id=="Cure Poison" and u=="party1")
mod=false clock[8946]={now,5} A.reactiveUpdate()
assert(R.selected[di].cooldown=="CD 5s")
conditions.player={control={FEARED=true},dispels={}}
A.reactiveUpdate()
assert(R.selected[bi] and R.centerAlert.shown)
t,id,u=fire(breaker);assert(t=="spell" and id=="Will of the Forsaken" and u=="player")
assert(writes==frozen)
print("PASS fixed explicit teammate dispel and self CC-break actions, cooldown on their real button")
hp=2000 conditions.player=nil conditions.party1=nil
A.reactiveUpdate()
assert(not R.selected[ti] and trinket:IsVisible() and trinket.glow.alpha==0)
combat=false A.reactiveUpdate();assert(not trinket:IsVisible())
A.reactiveCommand("clicks always")
combat=true A.reactiveUpdate();assert(dispel:IsVisible() and pot:IsVisible())
combat=false A.reactiveCommand("clicks hold")
combat=true A.reactiveUpdate();assert(not pot:IsVisible())
mod=true A.reactiveUpdate();assert(pot:IsVisible());fire(pot)
mod=false A.reactiveUpdate();assert(not pot:IsVisible())
combat=false A.reactiveCommand("clicks off")
combat=true A.reactiveUpdate();assert(not pot:IsVisible())
print("PASS Direct, Always, Hold and Off secure visibility, healthy indicators muted and no invisible interactive button in Hold")
print("PASS",clicks,"simulated native dispatches; actual WoW action execution still requires client test")
-- All nine classes share the direct action and cooldown logic. Vary
-- learned book entries rather than assume that every class can dispel.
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
combat=false
clock={} mod=false
for class,spells in pairs(cases) do
 A.class=class A.druid=class=="DRUID" A.rogue=class=="ROGUE"
 learned=spells
 A.db.reactiveClicks="Direct" R.dirty=true A.reactiveBook()
 local i,e,b=find("Superior Healing Potion")
 local k,_,cb=find("Transformative Cocoon")
 hp=700 combat=true A.reactiveUpdate()
 assert(b:IsVisible() and cb:IsVisible() and R.selected[i] and R.selected[k],class)
 assert(b.attrs.item=="item:3928" and b.attrs.type1=="item")
 local prev=writes
 clock[276895]={now,1.5} A.reactiveUpdate();assert(R.selected[k].cooldown=="CD 2s",class)
 assert(writes==prev,class)
 combat=false clock={} A.reactiveUpdate()
 print("PASS "..class.." direct click and non-flickering cooldown")
end
local function check(class,book,h,m,cond)
 A.class=class A.druid=class=="DRUID" learned=book hp=h mana=m
 conditions.player=cond or {control={},dispels={}}
 clock={} A.db.reactiveClicks="Hold" R.dirty=true A.reactiveBook() A.reactiveUpdate()
end
check("MAGE",{["Ice Block"]=11958,Blink=1953},2000,2000,{control={STUNNED=true},dispels={}})
assert(R.selected[find("Blink")] and not R.selected[find("Ice Block")])
check("MAGE",{["Ice Block"]=11958},2000,2000,{control={ROOTED=true},dispels={}})
assert(R.selected[find("Ice Block")])
check("MAGE",{["Cannibalize"]=20577,Evocation=12051},2000,150)
local can=find("Cannibalize")
assert(R.selected[can] and R.selected[find("Evocation")] and R.buttons[can]:IsVisible())
clock[20577]={now,100} A.reactiveUpdate() assert(not R.selected[can])
clock={} mana=1200 A.reactiveUpdate() assert(not R.selected[can])
check("WARLOCK",{["Life Tap"]=1454},1100,100) assert(not R.selected[find("Life Tap")])
hp=2000 A.reactiveUpdate() assert(R.selected[find("Life Tap")])
check("ROGUE",{["Shatter Curse"]=101},2000,0,{control={},dispels={},harmful={Curse="Hex"}})
assert(R.selected[find("Shatter Curse")])
check("DRUID",{["Cure Poison"]=8946},2000,1500,{control={},dispels={Poison={name="Poisoned Shot"}}})
local selfCure=find("Cure Poison","player")
assert(R.selected[selfCure] and R.buttons[selfCure]:IsVisible())
combat=true C_Spell.IsSpellUsable=function() return false end
A.reactiveUpdate()
assert(R.selected[selfCure].cooldown=="WAIT" and not R.dockButtons[selfCure]:IsVisible())
mod=true A.reactiveUpdate()
assert(not A.panels.reactive.shown and R.dockButtons[selfCure]:IsVisible())
print("PASS stun vs root, Cannibalize, Evocation, Life Tap safeguard, racial cleanse, OOC cure, WAIT and Hold")
