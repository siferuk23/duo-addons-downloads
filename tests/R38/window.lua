-- Thin WoW frame/API mock exercises the actual Main.lua draws with complete
-- current Rogue talent metadata. No live-game claims are made.
local M={}
assert(loadfile("DuoTalents/Route.lua"))("DuoTalents",M)
assert(loadfile("DuoTalents/PvPData.lua"))("DuoTalents",M)
assert(loadfile("DuoTalents/PvP.lua"))("DuoTalents",M)
local frames={}
local function frame()
    local f={scripts={},shown=true}
    function f:SetScript(k,v) self.scripts[k]=v end
    function f:Show() self.shown=true end
    function f:Hide() self.shown=false end
    function f:IsShown() return self.shown end
    function f:IsVisible() return self.shown end
    function f:IsMouseOver() return false end
    function f:IsTruncated() return false end
    function f:SetText(t) self.text=t end
    function f:CreateTexture() return frame() end
    function f:CreateFontString() return frame() end
    function f:GetWidth() return 482 end
    function f:GetHeight() return 84 end
    function f:GetChildren() end
    function f:GetNodeID() return self.id end
    setmetatable(f,{__index=function(_,key) if key=="nodeID" or key=="id" then return nil end return function() end end})
    return f
end
function CreateFrame() local f=frame() frames[#frames+1]=f return f end
UIParent=frame() STANDARD_TEXT_FONT="font" SlashCmdList={}
local cls,level="ROGUE",17
function UnitClass()return cls,cls end
function UnitLevel()return level end
function InCombatLockdown()return false end
local data=M.pvpData.classes.ROGUE
local items,buttons={},{}
for id,n in pairs(data.nodes) do
    items[id]={maxRanks=n[4],posY=n[3]*100,visibleEdges={},entryIDs={id},currentRank=0,canPurchaseRank=true,isAvailable=true,meetsEdgeRequirements=true}
    local b=frame() b.id=id buttons[#buttons+1]=b
end
for id,n in pairs(data.nodes) do if n[5]~=0 then local es=items[n[5]].visibleEdges es[#es+1]={targetNode=id,type=3} end end
C_ClassTalents={GetActiveConfigID=function()return 1 end}
C_Traits={GetNodeInfo=function(_,id)return items[id] end,GetEntryInfo=function(_,id)return {definitionID=id} end,GetDefinitionInfo=function(id)return {spellID=data.nodes[id][1]} end}
C_Spell={GetSpellName=function(id)return "Talent "..id end}
PlayerSpellsFrame={TalentsFrame=frame()}
function PlayerSpellsFrame.TalentsFrame:EnumerateAllTalentButtons()
    local i=0 return function()i=i+1 return buttons[i] end
end
DuoTalentsDB={spec=4,mode=2,fmt=2}
assert(loadfile("DuoTalents/Main.lua"))("DuoTalents",M)
local driver=frames[1]
driver.scripts.OnEvent(driver,"PLAYER_LOGIN")
driver.scripts.OnUpdate(driver,1)
assert(not M.lastError,M.lastError)
assert(M.audit.spec=="ambush" and M.audit.source=="Duo Ambush PvP" and M.audit.verified==true)
-- Actual saved PvE selection chooses the independent PvE variant.
DuoTalentsDB.mode=1
driver.scripts.OnUpdate(driver,1)
assert(not M.lastError and M.audit.source=="Duo Ambush PvE" and M.audit.verified==true)
-- A spent point must not change the route or show misleading ranks.
items[M.pvpData.classes.ROGUE.routes.ambush[1]].currentRank=1
driver.scripts.OnEvent(driver,"PLAYER_TALENT_UPDATE")
driver.scripts.OnUpdate(driver,1)
assert(not M.lastError and M.audit.verified==true)
-- Change a live rank cap; route becomes unavailable, not a PvE fallback.
local first=M.pvpData.classes.ROGUE.routes.ambush[1]
items[first].maxRanks=4
driver.scripts.OnUpdate(driver,1)
assert(M.audit.verified==false and M.audit.status:find("rank cap"))
items[first].maxRanks=5
DuoTalentsDB.mode=2
driver.scripts.OnUpdate(driver,1)
assert(M.audit.verified==true)
-- General Subtlety and Ambush are different menu choices.
DuoTalentsDB.spec=3
driver.scripts.OnUpdate(driver,1)
assert(M.audit.spec=="subtlety" and M.audit.source=="Duo PvP · Jan 2")
DuoTalentsDB.mode=5
driver.scripts.OnUpdate(driver,1)
assert(M.audit.source=="Duo Lv60 goal" and M.audit.verified==true)
DuoTalentsDB.mode=1
driver.scripts.OnUpdate(driver,1)
assert(M.audit.source=="FLB unavailable" and M.audit.verified==false)
print("PASS actual UI draw (mock): Ambush PvP/PvE, spending, mismatching tree, Subtlety, PvP60 fallback and missing FLB")

-- Exercise actual readOrder/card loading through the public API with a
-- synthetic monotonic progression (NOT the real FLB card content).
local route=data.routes.subtlety
ForeverLevelingBiS_API={GetBuildCard=function(class,spec,l)
    assert(class=="ROGUE" and spec=="subtlety")
    local counts={} for i=1,l-9 do local id=route[i] counts[id]=(counts[id] or 0)+1 end
    local talents={} for id,n in pairs(counts) do talents[#talents+1]={spellID=data.nodes[id][1],rank=n} end
    return {source="leveling",talents=talents,nextTalent=l==59 and {spellID=data.nodes[route[51]][1],level=60} or nil}
end}
driver.scripts.OnEvent(driver,"ADDON_LOADED")
driver.scripts.OnUpdate(driver,1)
assert(not M.lastError and M.audit.source=="FLB · PvE route" and M.audit.verified==true)
print("PASS actual UI with synthetic FLB 10-59 progression plus point 51")
