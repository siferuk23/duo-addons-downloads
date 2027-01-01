local _,A=...
if not A.active then return end
local panel=CreateFrame("Frame",nil,UIParent)
panel:SetSize(396,54) panel:SetFrameStrata("DIALOG") panel:SetClampedToScreen(true)
panel:SetPoint("TOP",UIParent,"TOP",0,-12)
A.paint(panel,"BACKGROUND",.026,.054,.072,.97)
local title=A.label(panel,13,"TOP",0,-7)
local body=A.label(panel,11,"BOTTOM",0,6)
body:SetWidth(380)
panel:Hide() A.talentPanel=panel
local modes={PvP=2,Cat=3,Bear=4}
local focus={
    PvP={"Feral Charge","Feral Swiftness","Brutal Impact","Furor","Ferocity","Savage Fury","Sharpened Claws","Blood Frenzy","Shifting Power"},
    Bear={"Feral Charge","Lacerate","Feral Instinct","Ferocity","Thick Hide","Savage Fury","Sharpened Claws","Primal Bite","Natural Reaction"},
    Cat={"Feral Swiftness","Ferocity","Shredding Attacks","Savage Fury","Sharpened Claws","Blood Frenzy","Predatory Strikes","Shifting Power","Leader of the Pack"}
}
local tips,marks={},{}
for _,t in ipairs(A.talentList) do tips[t[1]]=t end
local function wipeMarks()
    for _,b in ipairs(marks) do b:Hide() b:ClearAllPoints() end
end
local function buttons(tree)
    local found={}
    local function visit(b,depth)
        local id=b.GetNodeID and b:GetNodeID() or b.nodeID
        if type(id)=="number" and b:IsVisible() then found[id]=b
        elseif depth>0 and b.GetChildren then
            for _,child in ipairs({b:GetChildren()}) do visit(child,depth-1) end
        end
    end
    if tree.EnumerateAllTalentButtons then
        for b in tree:EnumerateAllTalentButtons() do visit(b,0) end
    end
    if not next(found) then visit(tree,5) end
    return found
end
local function collect(tree)
    local cfg=C_ClassTalents.GetActiveConfigID()
    local result={}
    for id,b in pairs(buttons(tree)) do
        local node=C_Traits.GetNodeInfo(cfg,id)
        local eid=node and ((node.activeEntry and node.activeEntry.entryID) or (node.entryIDs and node.entryIDs[1]))
        local entry=eid and C_Traits.GetEntryInfo(cfg,eid)
        local def=entry and entry.definitionID and C_Traits.GetDefinitionInfo(entry.definitionID)
        local name=def and ((def.spellID and C_Spell.GetSpellName(def.spellID)) or def.overrideName)
        if tips[name] then result[name]={b=b,n=node} end
    end
    return result
end
local last
function A.checkTalents()
    if DuoTalents then return end
    if not A.druid then return end
    local tree=PlayerSpellsFrame and PlayerSpellsFrame.TalentsFrame or (ClassTalentFrame and ClassTalentFrame.TalentsTab)
    if not A.db.talentAuto or A.busy() or not tree or not tree:IsVisible() then
        panel:Hide() wipeMarks() last=nil return
    end
    if last and GetTime()-last<.8 then return end
    last=GetTime()
    wipeMarks()
    local mode=A.db.talentMode
    local ok,data=pcall(collect,tree)
    if not ok then data={} end
    local pick,hover,count=nil,nil,0
    local function available(n)
        local rank=n.currentRank or n.ranksPurchased or 0
        return rank<(n.maxRanks or 1) and n.isAvailable~=false and n.meetsEdgeRequirements~=false
    end
    for _,n in ipairs(focus[mode]) do
        if data[n] and available(data[n].n) and data[n].n.canPurchaseRank then pick=n break end
    end
    if not pick then
        for _,n in ipairs(focus[mode]) do if data[n] and available(data[n].n) then pick=n break end end
    end
    for name,x in pairs(data) do
        if x.b.IsMouseOver and x.b:IsMouseOver() then hover=name end
        if available(x.n) and tips[name][modes[mode]]>=2 then
            count=count+1
            local b=marks[count]
            if not b then
                b=A.box(UIParent,nil,41,14) marks[count]=b b:SetFrameStrata("DIALOG")
                b:EnableMouse(false) A.paint(b,"BACKGROUND",.02,.05,.08,.96)
                b.text=A.label(b,10,"CENTER",0,0)
            end
            b:SetPoint("BOTTOM",x.b,"TOP",0,1)
            b.text:SetText(name==pick and "|cffffd267PICK|r" or tips[name][modes[mode]]==3 and "|cff69f8bbGreat|r" or "Good")
            b:Show()
        end
    end
    local n=hover or pick
    if next(data) and not n then panel:Hide() return end
    if not n then n=focus[mode][1] end
    title:SetText("|cff68f5c1"..mode.."|r   "..(hover and "Looking at  " or pick and "Priority  " or "Focus  ")..n)
    body:SetText(tips[n][5]) panel:Show()
end
function A.manualTalents()
    if DuoTalents then return DuoTalents.open() end
    if not A.druid then return end
    A.db.talentAuto=true last=nil
    A.message(A.db.talentMode.." priorities   "..table.concat(focus[A.db.talentMode]," > ",1,4)..". Open Talents to see tags.")
    A.checkTalents()
end
