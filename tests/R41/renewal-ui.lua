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
C_Container={GetContainerNumSlots=function(b) return b==0 and 1 or 0 end,GetContainerItemID=function() return 2680 end}
C_Item={GetItemCount=function() return 1 end,GetItemInfo=function() return "Spiced Wolf Meat",nil,nil,nil,1,nil,nil,nil,nil,999,nil,0,5 end}
local auras={{name="Frost Armor",spellId=168,duration=1800,expirationTime=1800},{name="Arcane Intellect",spellId=1459,duration=1800,expirationTime=1800},{name="Well Fed",spellId=19705,duration=900,expirationTime=900}}
C_UnitAuras={GetAuraDataByIndex=function(_,i) return auras[i] end,
 GetAuraDataBySpellName=function(_,n) for _,a in ipairs(auras) do if a.name==n then return a end end end}
C_Secrets={ShouldAurasBeSecret=function() return false end}
SlashCmdList={}
DuoSuppliesDB={role="caster",hide={},pin={},clickKey="alt",moveKey="shift"}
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

local function visibleText(pattern)
 for _,f in ipairs(frames) do
  if f.kind=="FontString" and f:IsVisible() and type(f.text)=="string" and f.text:match(pattern) then return f.text end
 end
end
event("PLAYER_LOGIN") update() update()
assert(not visibleText("^Food  "))
now=809 update()
assert(not visibleText("^Food  "))
now=810.1 update()
assert(visibleText("^Food  1:30$"),"15-minute food must warn at 90s without UNIT_AURA")
combat=true event("PLAYER_REGEN_DISABLED") update()
assert(not visibleText("^Food"),"food renewal must be hidden during combat")
combat=false event("PLAYER_REGEN_ENABLED") update()
assert(visibleText("^Food  "),"food renewal must return after combat")
auras[3].expirationTime=now+900
event("UNIT_AURA","player") update()
assert(not visibleText("^Food  "),"refresh clears timer")
now=1679 update()
assert(not visibleText("^Frost Armor  "))
now=1680.1 update()
assert(visibleText("^Frost Armor  2:00$"),"30-minute Frost Armor must warn at 120s")
combat=true event("PLAYER_REGEN_DISABLED") update()
assert(visibleText("^Frost Armor  2:00$"),"renewal must survive combat")
alt=true event("MODIFIER_STATE_CHANGED") update()
assert(visibleText("^Frost Armor  1:59$") or visibleText("^Frost Armor  2:00$"),"renewal must appear on prepared click layer")
auras[1].expirationTime=now+1800
update()
assert(not visibleText("^Frost Armor  "),"refresh in combat clears renewal")
alt=false event("MODIFIER_STATE_CHANGED") update()
assert(not visibleText("^Frost Armor"),"covered combat reminder cleared")
print("PASS actual UI: timed thresholds without aura events, food and Frost Armor, refreshed clear, secure combat renewal")
