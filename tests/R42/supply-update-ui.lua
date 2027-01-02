-- Drive the actual DuoSupplies Main.lua with a mock client. Protected
-- frame writes throw during combat; only the simulated secure state driver
-- can change the interactive pane's visibility.
local combat,alt,now=false,false,0
local frames={}
local F={}
local mt={__index=function(t,k)
 if F[k] then return F[k] end
 if type(k)=="string" and k:match("^%u") then return function() end end
end}
local function fresh(parent,template,kind)
 local f=setmetatable({parent=parent,template=template,kind=kind,shown=true,scripts={},attrs={}},mt)
 frames[#frames+1]=f return f
end
local function protect(f,k)
 if combat and f.template and f.template:find("Secure") then error("protected "..k.." in combat") end
end
function F:SetScript(k,v) self.scripts[k]=v end
function F:HookScript(k,v) local old=self.scripts[k];self.scripts[k]=function(...) if old then old(...) end v(...) end end
function F:CreateTexture() return fresh(self,nil,"Texture") end
function F:CreateMaskTexture() return fresh(self,nil,"Mask") end
function F:CreateFontString() return fresh(self,nil,"FontString") end
function F:SetAttribute(k,v) protect(self,"SetAttribute"); self.attrs[k]=v end
function F:SetSize(w,h) protect(self,"SetSize");self.w=w self.h=h end
function F:SetHeight(h) protect(self,"SetHeight");self.h=h end
function F:SetWidth(w) self.w=w end
function F:GetWidth() return self.w or 1920 end
function F:GetHeight() return self.h or 1080 end
function F:GetCenter() return 960,540 end
function F:GetTop() return 600 end
function F:SetPoint(...) protect(self,"SetPoint");self.anchor={...} end
function F:ClearAllPoints() protect(self,"ClearAllPoints");self.anchor=nil end
function F:SetText(s) self.text=s end
function F:SetTexture(v) self.texture=v end
function F:SetVertexColor(...) self.color={...} end
function F:EnableMouse(v) protect(self,"EnableMouse");self.mouse=v end
function F:Show() protect(self,"Show");self.shown=true end
function F:Hide() protect(self,"Hide");self.shown=false end
function F:SetShown(v) if v then self:Show() else self:Hide() end end
function F:IsShown() return self.shown end
function F:IsVisible() return self.shown and (not self.parent or self.parent:IsVisible()) end
function CreateFrame(kind,name,parent,template) return fresh(parent,template,kind) end
UIParent=fresh()
function RegisterStateDriver(f,state,condition)
 assert(not combat,"secure driver registered in combat")
 f.driverState=state f.condition=condition
 if state=="visibility" then f.shown=false end
end
local function secureVisibility()
 for _,f in ipairs(frames) do
  if f.driverState=="visibility" then
   f.shown=combat and alt and f.condition=="[combat,mod:alt] show; hide"
  elseif f.driverState=="battle" and combat then f.shown=false end
 end
end
function InCombatLockdown() return combat end
function GetTime() return now end
function IsAltKeyDown() return alt end
function IsShiftKeyDown() return false end
function IsControlKeyDown() return false end
function IsMouseButtonDown() return false end
function UnitClass() return "Mage","MAGE" end
function UnitLevel() return 20 end
function UnitExists() return false end
function UnitIsDeadOrGhost() return false end
function GetWeaponEnchantInfo() return false,nil,nil,nil,false end
function GetInventoryItemLink() end
local known={[168]="Frost Armor",[1459]="Arcane Intellect"}
function IsPlayerSpell(id) return known[id]~=nil end
C_Spell={GetSpellInfo=function(n)
 for id,name in pairs(known) do if n==id or n==name then return {spellID=id,name=name,iconID=id} end end
end}
C_Container={GetContainerNumSlots=function() return 0 end}
C_Item={GetItemCount=function() return 0 end}
local auras={}
local restricted=false
local secret={}
function issecretvalue(v) return v==secret end
local byID={}
C_UnitAuras={GetAuraDataByIndex=function(_,i) if restricted then error("aura access denied") end return auras[i] end,
 GetAuraDataBySpellName=function(_,n) if restricted then error("name hidden") end for _,a in ipairs(auras) do if a.name==n then return a end end end,GetPlayerAuraBySpellID=function(id) return byID[id] end}
C_Secrets={ShouldAurasBeSecret=function() return restricted end}
SlashCmdList={}
DuoSuppliesDB={noLearn=true,role="caster",hide={},pin={},clickKey="alt",moveKey="shift"}
local M={}
for _,file in ipairs({"Effects","Choices","Cooldowns","CombatHints","Main"}) do
 assert(loadfile("DuoAuras/Personal/"..file..".lua"))("DuoSupplies",M)
end
local driver
for _,f in ipairs(frames) do if f.scripts.OnUpdate and f.scripts.OnEvent then driver=f end end
assert(driver)
local function event(ev,...) driver.scripts.OnEvent(driver,ev,...) end
local function update()
 now=now+.4 secureVisibility() driver.scripts.OnUpdate(driver)
 assert(not M.lastError,M.lastError)
 assert(not M.lastCombatHintError,M.lastCombatHintError)
end

local function visible(name)
 for _,f in ipairs(frames) do
  if f.kind=="FontString" and f:IsVisible() and type(f.text)=="string" and f.text:match("^"..name) then return f.text end
 end
end
event("PLAYER_LOGIN") update() update()
assert(visible("Armour") or visible("Frost Armor"))
combat=true restricted=true event("PLAYER_REGEN_DISABLED") update()
assert(visible("Frost Armor") and visible("Arcane Intellect"))
-- Name and enumeration fail; direct ID reads with public data still work.
byID[168]={name=secret,spellId=168,auraInstanceID=3,duration=1800,expirationTime=now+1800,isHelpful=true}
event("UNIT_AURA","player",{isFullUpdate=false}) update()
assert(not visible("Frost Armor") and visible("Arcane Intellect"),"exact rank lookup clears personal notice")
-- Secret spellcast receipt cannot dismiss a targeted buff.
event("UNIT_SPELLCAST_SUCCEEDED","player","cast",1459) update()
assert(visible("Arcane Intellect"))
event("UNIT_SPELLCAST_SUCCEEDED","player","cast",secret) update()
assert(visible("Arcane Intellect"))
-- Readable helpful delta clears the other notice even if query methods fail.
event("UNIT_AURA","player",{isFullUpdate=false,addedAuras={{name="Arcane Intellect",spellId=1459,auraInstanceID=5,isHelpful=true,duration=1800,expirationTime=now+1800}}}) update()
assert(not visible("Arcane Intellect"),"readable event clears warning")
-- On complete readable scan, reapplied buffs can be lost again.
restricted=false byID={} auras={} event("UNIT_AURA","player",{isFullUpdate=true}) update()
assert(visible("Frost Armor") and visible("Arcane Intellect"))
-- Old advisory cleared by public success of genuinely self-only spell,
-- even with learning disabled; targeted spell remains uncertain.
restricted=true event("UNIT_SPELLCAST_SUCCEEDED","player","cast",168) update()
assert(not visible("Frost Armor") and visible("Arcane Intellect"))
-- Never treat a harmful event as the friendly buff.
event("UNIT_AURA","player",{isFullUpdate=false,addedAuras={{name="Arcane Intellect",spellId=1459,auraInstanceID=6,isHelpful=false}}}) update()
assert(visible("Arcane Intellect"))
restricted=false event("UNIT_AURA","player",{isFullUpdate=true}) update()
assert(visible("Frost Armor"),"readable absence is not masked by cast receipt")
print("PASS actual UI combat: exact ID with secret name, readable aura delta, public self-only cast receipt; targeted/secret cast not presumed, reappearance on confirmed loss")
