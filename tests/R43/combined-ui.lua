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
function F:GetText() return self.text or "" end
function F:GetValue() return self.value or 0 end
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
DuoSuppliesDB={noLearn=true,role="caster",hide={},pin={},clickKey="alt",moveKey="shift",x=301,top=87}
DuoDotsDB={x=277,y=43,iconSize=26,disabled={control=true},hide={},add={}}

local oldPersonal,oldEnemy=DuoSuppliesDB,DuoDotsDB
local B={}
for line in io.lines("DuoAuras/DuoAuras.toc") do
 if line:match("%.lua$") then assert(loadfile("DuoAuras/"..line))("DuoAuras",B) end
end
assert(B.enemy and B.personal and B.enemy~=B.personal and DuoAuras==B)
assert(not DuoDots and not DuoSupplies,"no duplicated public old runtime modules")
-- SavedVariables arrive after the file chunks but before ADDON_LOADED.
assert(not DuoAurasDB)
for _,f in ipairs(frames) do if f.scripts.OnEvent then f.scripts.OnEvent(f,"ADDON_LOADED","DuoAuras") end end
assert(DuoAurasDB.enemy.x==277 and DuoAurasDB.personal.x==301)
assert(DuoAurasDB.enemy~=oldEnemy and DuoAurasDB.personal~=oldPersonal and DuoAurasDB.enemy.disabled~=oldEnemy.disabled)
local eventFrames={}
for _,f in ipairs(frames) do if f.scripts.OnEvent then eventFrames[#eventFrames+1]=f end end
for _,f in ipairs(eventFrames) do f.scripts.OnEvent(f,"PLAYER_LOGIN") end
assert(B.enemy.settingsData()==DuoAurasDB.enemy and B.personal.settingsData()==DuoAurasDB.personal)
assert(not B.enemy.lastError,B.enemy.lastError)
assert(SlashCmdList.DUOAURAS and SlashCmdList.DUODOTS and SlashCmdList.DUOSUPPLIES)
for _,f in ipairs(eventFrames) do if f.scripts.OnUpdate then f.scripts.OnUpdate(f,.4) end end
assert(not B.enemy.lastError,B.enemy.lastError) assert(not B.personal.lastError,B.personal.lastError)
SlashCmdList.DUOAURAS("enemy off")
assert(DuoAurasDB.enemy.off and not DuoAurasDB.personal.off)
SlashCmdList.DUOAURAS("personal off")
assert(DuoAurasDB.enemy.off and DuoAurasDB.personal.off)
SlashCmdList.DUOAURAS("enemy on")
assert(not DuoAurasDB.enemy.off and DuoAurasDB.personal.off)
assert(oldEnemy.off==nil and oldPersonal.off==nil)
print("PASS combined TOC: both private namespaces loaded, settings migration copy and persisted references, independent toggles, legacy commands, no duplicate public old modules")
