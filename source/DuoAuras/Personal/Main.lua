local _,B=...
local M=B
if B.isAuraBundle then M=B.personal if not M then return end end
if not B.isAuraBundle then DuoSupplies=M end
local E=M.effects
local frame=CreateFrame("Frame")
local pane=CreateFrame("Frame",nil,UIParent,"SecureHandlerStateTemplate")
local menu=CreateFrame("Frame",nil,UIParent,"SecureHandlerStateTemplate")
pane:SetSize(28,28) pane:SetClampedToScreen(true) pane:SetFrameStrata("MEDIUM") pane:SetMovable(true) pane:EnableMouse(false)
menu:SetSize(238,72) menu:SetFrameStrata("DIALOG") menu:SetClampedToScreen(true) menu:EnableMouse(true)
local function bg(f)
    local t=f:CreateTexture(nil,"BACKGROUND") t:SetAllPoints() t:SetColorTexture(.026,.061,.099,.97)
end
local function label(f,x,y,w)
    local t=f:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall") t:SetPoint("TOPLEFT",x,y)
    t:SetWidth(w) t:SetJustifyH("LEFT") t:SetWordWrap(false) return t
end
bg(menu)
local title=label(menu,9,-8,221)
local footer=label(menu,9,-30,221)
menu:Hide()
-- Only the secure state driver is allowed to hide a pending choice in combat.
if RegisterStateDriver then
    pane:SetAttribute("_onstate-battle","if newstate == 'locked' then self:Hide() end")
    RegisterStateDriver(pane,"battle","[combat] locked; ready")
    menu:SetAttribute("_onstate-battle","if newstate == 'locked' then self:Hide() end")
    RegisterStateDriver(menu,"battle","[combat] locked; ready")
end
local d,class,groups,icons,buttons,current,page,due
local moving,dragAt
local collapsed=false
local combatSnapshot={}
local renewCheckAt
local combatPane=CreateFrame("Frame",nil,UIParent)
combatPane:SetFrameStrata("MEDIUM") combatPane:SetSize(28,28) combatPane:EnableMouse(false) combatPane:Hide()
local combatIcons={}
-- The modifier is evaluated by the game's secure visibility driver.
-- Never anchor protected buttons to the ordinary dynamic hint frame.
local combatClickPane=CreateFrame("Frame",nil,UIParent,"SecureHandlerStateTemplate")
combatClickPane:SetFrameStrata("HIGH") combatClickPane:SetSize(28,28)
combatClickPane:EnableMouse(false) combatClickPane:Hide()
local combatBuffs,combatBuffByKey,combatBuffButtons={},{},{}
local combatBuffSignature,combatBuffDriver
local function clearCombatBuffs()
    if InCombatLockdown and InCombatLockdown() then return end
    combatClickPane:Hide()
    for _,b in ipairs(combatBuffButtons) do b:Hide() M.bindCombatBuff(b,nil) end
    combatBuffs,combatBuffByKey={},{}
    combatBuffSignature=nil
    if combatBuffDriver and RegisterStateDriver then
        pcall(RegisterStateDriver,combatClickPane,"visibility","hide")
    end
    combatBuffDriver=nil
end
local headerSpace=22
local moveKeys={shift=true,ctrl=true,alt=true,locked=true}
local clickKeys={alt=true,ctrl=true,shift=true,direct=true,off=true}
local function held(key)
    return (key=="shift" and IsShiftKeyDown and IsShiftKeyDown())
        or (key=="ctrl" and IsControlKeyDown and IsControlKeyDown())
        or (key=="alt" and IsAltKeyDown and IsAltKeyDown())
end
local function canMove() return held(d and d.moveKey or "shift") end
local function canClick()
    local key=d and d.clickKey or "alt"
    return key=="direct" or held(key)
end
icons={} buttons={} groups={}
local roles={caster={"intellect","spell power","spirit","mana"},melee={"strength","agility","attack power"},tank={"stamina","armor","defense"},heal={"healing","spirit","intellect","mana"},agility={"agility","attack power","strength"}}
local defaults={MAGE="caster",PRIEST="heal",WARLOCK="caster",ROGUE="agility",HUNTER="agility",DRUID="agility",SHAMAN="melee",PALADIN="melee",WARRIOR="melee"}
local reminders={
 DRUID={{"Mark","Mark of the Wild","Gift of the Wild"},{"Thorns","Thorns"}},
 MAGE={{"Intellect","Arcane Intellect","Arcane Brilliance"},{"Armour","Mage Armor","Ice Armor","Frost Armor","Molten Armor"}},
 PRIEST={{"Fortitude","Power Word: Fortitude","Prayer of Fortitude"},{"Spirit","Divine Spirit","Prayer of Spirit"},{"Fire","Inner Fire"},{"Shadow protection","Shadow Protection","Prayer of Shadow Protection"},{"Shadowguard","Shadowguard"},{"Fear Ward","Fear Ward"}},
 WARRIOR={{"Shout","Commanding Shout","Battle Shout"}},
 HUNTER={{"Aspect","Aspect of the Hawk","Aspect of the Monkey","Aspect of the Cheetah","Aspect of the Pack","Aspect of the Wild","Aspect of the Beast"}},
 PALADIN={{"Aura","Devotion Aura","Retribution Aura","Concentration Aura","Shadow Resistance Aura","Frost Resistance Aura","Fire Resistance Aura","Sanctity Aura"},
 {"Seal","Seal of Righteousness","Seal of the Crusader","Seal of Fury","Seal of Command","Seal of Justice","Seal of Light","Seal of Wisdom"},
 {"Blessing","Blessing of Might","Blessing of Wisdom","Blessing of Kings","Blessing of Sanctuary","Greater Blessing of Might","Greater Blessing of Wisdom","Greater Blessing of Kings","Greater Blessing of Sanctuary"}},
 WARLOCK={{"Armour","Demon Skin","Demon Armor","Fel Armor"},{"Soul Link","Soul Link"}},
 SHAMAN={{"Shield","Lightning Shield","Water Shield","Earth Shield"},{"hand16","Rockbiter Weapon","Flametongue Weapon","Frostbrand Weapon","Windfury Weapon"}},ROGUE={}}
-- These are deliberately optional. Threat buffs and situational magic
-- modifiers should only be suggested to players who choose them.
local optional={
 PALADIN={{"Righteous Fury","Righteous Fury"}},
 MAGE={{"Magic modifier","Dampen Magic","Amplify Magic"}},
 WARLOCK={{"Detection","Detect Invisibility"},{"Breathing","Unending Breath"}},
 PRIEST={{"Shadowform","Shadowform"}},
}
local summons={"Summon Imp","Summon Voidwalker","Summon Succubus","Summon Incubus","Summon Felhunter"}
local creationRanks={
 ["Create Soulstone"]={20757,20756,20755,20752,693},
 ["Create Healthstone"]={11730,11729,5699,6202,6201},
}
local stoneItems={[5232]=true,[16892]=true,[16893]=true,[16895]=true,[16896]=true}
local function isStone(n,kind)
    return n==kind or n=="minor "..kind or n=="lesser "..kind or n=="greater "..kind or n=="major "..kind
end
local healthItems={[5512]=true,[5511]=true,[5509]=true,[5510]=true,[9421]=true}
-- Preserve the client's cast name. The settings key stays stable across ranks.
local function creationKey(name)
    local n=(name or ""):lower():gsub("%s*%([^()]*%)%s*$",""):match("^create%s+(.+)$")
    if not n then return end
    if isStone(n,"healthstone") then return "Create Healthstone" end
    if isStone(n,"soulstone") then return "Create Soulstone" end
end
local function rankIndex(key,id)
    for i,v in ipairs(creationRanks[key]) do if v==id then return i end end
    return 0
end
local function petAlive()
    return UnitExists and UnitExists("pet") and not (UnitIsDeadOrGhost and UnitIsDeadOrGhost("pet"))
end
local function locked() return InCombatLockdown and InCombatLockdown() end
-- Disabled buttons really pass mouse presses through to the world. Merely
-- ignoring OnClick would still steal the press that starts camera movement.
local interactive=false
local swapping=false
-- This is a normal UI button, not a spell or item action. Its secure
-- parent hides it in combat along with the reminder icons.
local toggle=CreateFrame("Button",nil,pane)
toggle:SetSize(18,18)
toggle:SetPoint("TOP",pane,"TOP",0,0)
toggle:RegisterForClicks("LeftButtonUp")
toggle:EnableMouse(false)
toggle:Hide()
local toggleFace=toggle:CreateTexture(nil,"BACKGROUND")
toggleFace:SetAllPoints()
toggleFace:SetTexture("Interface\\AddOns\\DuoAuras\\Personal\\Disk.tga")
toggleFace:SetVertexColor(.065,.12,.15,.96)
local toggleRim=toggle:CreateTexture(nil,"ARTWORK")
toggleRim:SetAllPoints()
toggleRim:SetTexture("Interface\\AddOns\\DuoAuras\\Personal\\Rim.tga")
local toggleText=toggle:CreateFontString(nil,"OVERLAY","GameFontNormal")
toggleText:SetAllPoints()
local function updateToggleLook()
    toggleText:SetText(collapsed and "+" or "-")
    if collapsed then
        toggleText:SetTextColor(1,.8,.37)
        toggleRim:SetVertexColor(1,.8,.37)
    else
        toggleText:SetTextColor(.49,.95,.8)
        toggleRim:SetVertexColor(.49,.95,.8)
    end
end
local function clearToggleTip()
    if GameTooltip and GameTooltip:IsOwned(toggle) then GameTooltip:Hide() end
end
toggle:SetScript("OnEnter",function()
    if locked() or not held("alt") or not GameTooltip then return end
    GameTooltip:SetOwner(toggle,"ANCHOR_RIGHT")
    GameTooltip:SetText(collapsed and "Show reminders" or "Hide reminders",.49,.95,.8)
    GameTooltip:AddLine("Alt + left-click to "..(collapsed and "restore" or "collapse").." all reminders.",1,1,1,true)
    GameTooltip:Show()
end)
toggle:SetScript("OnLeave",clearToggleTip)
toggle:SetScript("OnHide",clearToggleTip)
local toggleInteractive=false
local function showSwaps()
    return class=="ROGUE" and not d.off and not collapsed and canClick() and true or false
end
local reserve=false
local function reserveTop(want)
    if reserve==want then return end
    reserve=want
    for i,b in ipairs(icons) do
        b:ClearAllPoints() b:SetPoint("TOP",0,-headerSpace-(i-1)*29-(want and 29 or 0))
    end
end
local function updateInput()
    if locked() then return end
    local want=not d.off and not collapsed and (canClick() or canMove()) and true or false
    local swap=showSwaps()
    local toggleWant=not d.off and held("alt") and true or false
    if reserve and not canClick() and not (IsMouseButtonDown and IsMouseButtonDown()) then reserveTop(false) end
    if want==interactive and swap==swapping and toggleWant==toggleInteractive then return end
    -- Never arm or disarm a button during an existing press/drag. In
    -- particular, a modifier pressed while turning must not capture input.
    if moving or (IsMouseButtonDown and IsMouseButtonDown()) then return end
    if toggleWant~=toggleInteractive then
        toggleInteractive=toggleWant
        toggle:EnableMouse(toggleWant)
        if not toggleWant then clearToggleTip() end
    end
    if want==interactive and swap==swapping then return end
    interactive,swapping=want,swap
    for _,b in ipairs(icons) do
        b:EnableMouse(want)
        if b.swap==true then b:SetShown(swap and not collapsed) end
    end
end
local function position()
    pane:ClearAllPoints() pane:SetPoint("TOP",UIParent,"CENTER",d.x or 138,d.top or ((d.y or 0)+13+headerSpace))
    combatClickPane:ClearAllPoints()
    combatClickPane:SetPoint("TOP",UIParent,"CENTER",d.x or 138,d.top or ((d.y or 0)+13+headerSpace))
end
local function close()
    if locked() then return end
    menu:Hide() current=nil
end
-- Temporary display state only. No preferences or saved item choices
-- are touched. Keep the header visible until the player expands it.
toggle:SetScript("OnClick",function(_,button)
    if button~="LeftButton" or not d or d.off or locked() or not held("alt") or not toggleInteractive or moving then return end
    collapsed=not collapsed
    close()
    clearToggleTip()
    reserveTop(false)
    updateToggleLook()
    if collapsed then
        clearCombatBuffs()
        for _,b in ipairs(icons) do b:Hide() end
        pane:SetHeight(headerSpace)
    end
    due=0
    updateInput()
end)
local x=CreateFrame("Button",nil,menu)
x:SetSize(20,20) x:SetPoint("TOPRIGHT",-4,-3)
local xt=x:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
xt:SetAllPoints() xt:SetText("X")
x:SetScript("OnClick",close)
title:SetWidth(197)
local function cooldownWidgets(b,choice)
    b.cdShade=b:CreateTexture(nil,"OVERLAY")
    b.cdShade:SetAllPoints(b.pic)
    if choice then
        b.cdShade:SetColorTexture(.01,.02,.03,.73)
    else
        -- Art already has circular alpha: no square shadow over round icons.
        b.cdShade:SetTexture("Interface\\AddOns\\DuoAuras\\Personal\\Disk.tga")
        b.cdShade:SetVertexColor(.01,.02,.03,.68)
    end
    b.cdShade:Hide()
    b.cdText=b:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    if choice then
        b.cdText:SetPoint("RIGHT",b,"RIGHT",-4,0)
        b.cdText:SetWidth(34)
    else
        b.cdText:SetPoint("CENTER",b.pic,"CENTER",0,0)
        b.cdText:SetWidth(26)
    end
    b.cdText:SetJustifyH(choice and "RIGHT" or "CENTER")
    b.cdText:SetTextColor(1,.78,.27)
    b.cdText:Hide()
end
local function refreshCooldown(b,item,now)
    local seconds=M.cooldown(item,now)
    b.cdShade:SetShown(seconds>0)
    b.cdText:SetText(M.cooldownText(seconds))
    b.cdText:SetShown(seconds>0)
    b.cdRemaining=seconds
end
local function reminderLook(b,name,expiry,now)
    b.txt:SetText(name..(expiry and ("  "..E.renewalText(expiry,now)) or ""))
    b.txt:SetTextColor(1,expiry and .76 or 1,expiry and .33 or 1)
    if b.rim then
        if expiry then b.rim:SetVertexColor(1,.76,.33) else b.rim:SetVertexColor(.49,.95,.8) end
    end
end
local function groupReminderName(g)
    if g.swap then return "Swap "..g.name:lower() end
    if g.renewal and g.auraNames and #g.list==1 then return g.list[1].name end
    return g.name
end
local function combatBuffButton(i)
    if combatBuffButtons[i] then return combatBuffButtons[i] end
    local b=CreateFrame("Button",nil,combatClickPane,"SecureActionButtonTemplate")
    combatBuffButtons[i]=b
    b:SetSize(25,25) b:SetPoint("TOP",combatClickPane,"TOP",0,-headerSpace-(i-1)*29)
    b:RegisterForClicks("AnyDown","AnyUp")
    b:EnableMouse(true)
    b.pic=b:CreateTexture(nil,"ARTWORK") b.pic:SetAllPoints() b.pic:SetTexCoord(.08,.92,.08,.92)
    local mask=b:CreateMaskTexture() mask:SetAllPoints() mask:SetTexture("Interface\\AddOns\\DuoAuras\\Personal\\Disk.tga")
    b.pic:AddMaskTexture(mask)
    b.rim=b:CreateTexture(nil,"OVERLAY") b.rim:SetAllPoints()
    b.rim:SetTexture("Interface\\AddOns\\DuoAuras\\Personal\\Rim.tga") b.rim:SetVertexColor(.49,.95,.8)
    b.txt=label(b,29,-6,170)
    -- Only texture/font values change during combat; the secure button,
    -- hit region and action stay where they were prepared.
    b.cdText=b:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    b.cdText:SetAllPoints() b.cdText:SetTextColor(1,.78,.27)
    b:HookScript("OnEnter",function(self)
        if not GameTooltip or not self.action then return end
        GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
        GameTooltip:SetText(self.action.item.name,.49,.95,.8)
        GameTooltip:AddLine(self.action.modifier:upper().." + left-click: cast on yourself",1,1,1,true)
        GameTooltip:AddLine("Prepared before combat; normal spell rules apply.",.78,.85,.93,true)
        GameTooltip:Show()
    end)
    b:HookScript("OnLeave",function(self)
        if GameTooltip and GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end)
    b:HookScript("OnHide",function(self)
        if GameTooltip and GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end)
    return b
end
local function prepareCombatBuffs(snapshot)
    if locked() then return end
    local plan,key=M.combatBuffPlan(snapshot,d,collapsed)
    local sig={key or ""}
    for _,a in ipairs(plan) do sig[#sig+1]=a.key..":"..a.item.id..":"..(a.item.castName or a.item.name) end
    sig=table.concat(sig,"|")
    if sig==combatBuffSignature then
        -- Keep the unchanged prepared actions and fixed slot assignments.
        return
    end
    clearCombatBuffs()
    combatBuffSignature=sig
    if not key or not RegisterStateDriver then return end
    for i,a in ipairs(plan) do
        local b=combatBuffButton(i)
        if not M.bindCombatBuff(b,a) then clearCombatBuffs() return end
        b.action=a b.pic:SetTexture(a.item.icon or 134400)
        b.pic:SetVertexColor(1,1,1) b.rim:SetVertexColor(.49,.95,.8)
        b.txt:SetText(a.item.name) b.cdText:SetText("")
        b:Show()
        combatBuffByKey[a.key]=a
    end
    combatClickPane:SetHeight(headerSpace+#plan*29)
    local ok,result=pcall(RegisterStateDriver,combatClickPane,"visibility",M.combatBuffCondition(key))
    if not ok or result==false then
        M.lastCombatBuffError=ok and "visibility driver rejected" or result
        clearCombatBuffs()
        combatBuffSignature=sig -- fallback to visual-only, no repeated failures
        return
    end
    combatBuffDriver=true combatBuffs=plan
end
local function render()
    if locked() or not current then return end
    local list=current.list
    local n=math.min(#list-(page-1)*8,8)
    menu:SetHeight(52+27*n)
    title:SetText("|cff74efd2"..current.name.."|r    "..(#list>8 and ("Scroll  "..page.."/"..math.ceil(#list/8)) or "Choose one"))
    footer:ClearAllPoints() footer:SetPoint("BOTTOMLEFT",menu,"BOTTOMLEFT",9,7)
    footer:SetText("Click to remember   /   Right-click to hide")
    for i=1,8 do
        local b=buttons[i]
        local item=list[(page-1)*8+i]
        if item then
            b.data=item
            b.pic:SetTexture(item.icon or 134400)
            refreshCooldown(b,item,GetTime())
            b.txt:SetText((d.pin[current.key]==item.id and "|cffffce69* |r" or "")..(item.xp and "|cff88efc8XP |r" or "")..item.name)
            b:SetAttribute("type1",nil) b:SetAttribute("spell",nil) b:SetAttribute("item",nil)
            b:SetAttribute("macrotext",nil) b:SetAttribute("unit",nil)
            if item.spell then
                b:SetAttribute("type1","spell") b:SetAttribute("spell",item.castName or item.name)
                if not item.noTarget then b:SetAttribute("unit","player") end
            elseif current.hand then
                b:SetAttribute("type1","macro")
                b:SetAttribute("macrotext","/use item:"..item.id.."\n/use "..current.hand)
            else
                b:SetAttribute("type1","item") b:SetAttribute("item","item:"..item.id)
                if item.self then b:SetAttribute("unit","player") end
            end
            b:Show()
        else b.data=nil b:Hide() end
    end
    menu:Show()
end
menu:EnableMouseWheel(true)
menu:SetScript("OnMouseWheel",function(_,delta)
    if locked() or not current then return end
    page=math.max(1,math.min(math.ceil(#current.list/8),page-delta)) render()
end)
for i=1,8 do
    local b=CreateFrame("Button",nil,menu,"SecureActionButtonTemplate")
    buttons[i]=b b:SetSize(222,26) b:SetPoint("TOPLEFT",8,-24-(i-1)*27)
    b:RegisterForClicks("AnyDown","AnyUp")
    b:SetAttribute("*type2","none")
    b.pic=b:CreateTexture(nil,"ARTWORK") b.pic:SetSize(22,22) b.pic:SetPoint("LEFT",1,0)
    b.txt=label(b,28,-7,155)
    cooldownWidgets(b,true)
    local h=b:CreateTexture(nil,"HIGHLIGHT") h:SetAllPoints() h:SetColorTexture(.29,.86,.72,.2)
    b:SetScript("OnEnter",function(self)
        if not self.data or locked() then return end
        GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
        if self.data.spell then GameTooltip:SetSpellByID(self.data.id) else GameTooltip:SetItemByID(self.data.id) end
        local cd=M.cooldown(self.data)
        if cd>0 then GameTooltip:AddLine("Cooldown: "..math.ceil(cd).." sec",1,.78,.27) end
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave",function(self) if GameTooltip:IsOwned(self) then GameTooltip:Hide() end end)
    b:SetScript("PostClick",function(self,button,down)
        if down or locked() or not current or not self.data then return end
        local k,v=current.key,self.data
        if button=="RightButton" then
            if v.spell then d.spellOff[v.name]=true else d.itemWatch[v.id]=false end
            for key,id in pairs(d.pin) do if id==v.id then d.pin[key]=nil end end
        elseif button=="LeftButton" then
            d.pin[k]=v.id
        end
        clearCombatBuffs()
        close() due=GetTime()+.28
    end)
end
-- Only pre-bind a single eligible choice. Clicking a multi-choice icon
-- opens a menu. Never bind an action to the menu opener itself.
local function bind(b,g)
    for _,key in ipairs({"type1","alt-type1","shift-type1","ctrl-type1","item","spell","unit","macrotext"}) do b:SetAttribute(key,nil) end
    b:SetAttribute("*type2","none")
    local item=g.list[1]
    b.quick=(#g.list==1 or d.pin[g.key]==item.id) and not g.hand and d.clickKey~="off" and d.moveKey~=d.clickKey
    if g.key=="Pet" and class=="WARLOCK" and (not d.pin.Pet or petAlive()) then b.quick=false end
    if not b.quick then return end
    local key=d.clickKey=="direct" and "type1" or d.clickKey.."-type1"
    b:SetAttribute(key,item.spell and "spell" or "item")
    if item.spell then b:SetAttribute("spell",item.castName or item.name) else b:SetAttribute("item","item:"..item.id) end
    if item.self or item.spell and not item.noTarget then b:SetAttribute("unit","player") end
    if d.moveKey~="locked" and d.moveKey~=d.clickKey then
        b:SetAttribute(d.moveKey.."-type1","none")
    end
end
local function icon(i)
    if icons[i] then return icons[i] end
    local b=CreateFrame("Button",nil,pane,"SecureActionButtonTemplate") icons[i]=b
    b:SetSize(25,25) b:SetPoint("TOP",0,-headerSpace-(i-1)*29-(reserve and 29 or 0))
    b.pic=b:CreateTexture(nil,"ARTWORK") b.pic:SetAllPoints() b.pic:SetTexCoord(.08,.92,.08,.92)
    local mask=b:CreateMaskTexture() mask:SetAllPoints() mask:SetTexture("Interface\\AddOns\\DuoAuras\\Personal\\Disk.tga")
    b.pic:AddMaskTexture(mask)
    local rim=b:CreateTexture(nil,"OVERLAY") rim:SetAllPoints() rim:SetTexture("Interface\\AddOns\\DuoAuras\\Personal\\Rim.tga")
    rim:SetVertexColor(.49,.95,.8)
    b.rim=rim
    b.txt=label(b,29,-6,170)
    cooldownWidgets(b,false)
    b:RegisterForDrag("LeftButton")
    b:SetScript("OnDragStart",function()
        dragAt=GetTime()
        if not locked() and canMove() then
            close() moving=true pane:StartMoving()
        end
    end)
    b:SetScript("OnDragStop",function()
        dragAt=GetTime()
        if not moving then return end
        moving=nil
        pane:StopMovingOrSizing() local x,y=pane:GetCenter()
        if x and y then d.x=x-UIParent:GetWidth()/2 d.top=pane:GetTop()-UIParent:GetHeight()/2 d.y=nil position() end
    end)
    b:SetScript("OnEnter",function(self)
        if locked() or not self.group or not canClick() or moving then return end
        local g=self.group
        GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
        GameTooltip:SetText(g.name,.47,.95,.8)
        if g.renewal then GameTooltip:AddLine("Expires in "..E.renewalText(g.renewal,GetTime())..". Refresh early if desired.",1,.76,.33,true) end
        GameTooltip:AddLine(self.quick and "Use "..g.list[1].name or "Choose from "..#g.list.." options",1,1,1,true)
        if g.key=="food" then GameTooltip:AddLine("Eat for at least 10 seconds; wait for Well Fed. Potions or movement can interrupt eating.",.88,.78,.48,true) end
        local cd=M.cooldown(g.list[1])
        if cd>0 then
            GameTooltip:AddLine("Cooldown: "..math.ceil(cd).." sec",1,.78,.27)
            if not self.quick then GameTooltip:AddLine("Check other choices in the menu.",.78,.85,.93,true) end
        end
        if g.key=="Pet" and class=="WARLOCK" then
            GameTooltip:AddLine("Right-click with your interaction key to change demon. Hide in Groups.",.78,.85,.93,true)
        else
            GameTooltip:AddLine("Right-click to hide group. Restore with /duoauras personal settings.",.78,.85,.93,true)
        end
        GameTooltip:Show()
    end)
    local function clearTip(self) if GameTooltip and GameTooltip:IsOwned(self) then GameTooltip:Hide() end end
    b:SetScript("OnLeave",clearTip) b:SetScript("OnHide",clearTip)
    b:SetScript("PostClick",function(self,button,down)
        if down or locked() or collapsed or not canClick() or not self.group or moving or (dragAt and GetTime()-dragAt<.15) then return end
        clearTip(self)
        local swap=button=="RightButton" and self.group.key=="Pet" and class=="WARLOCK"
        if button=="RightButton" and not swap then d.hide[self.group.key]=true clearCombatBuffs() close() due=0 return end
        if not swap and (self.quick or button~="LeftButton") then return end
        if menu:IsShown() and current==self.group then close() return end
        current=self.group page=1
        menu:ClearAllPoints() menu:SetPoint("TOPLEFT",self,"TOPRIGHT",2,3) render()
    end)
    b:RegisterForClicks("AnyDown","AnyUp")
    b:EnableMouse(interactive)
    return b
end
local function add(k,name,item,hand,note)
    d.groupNames[k]=name
    if item.spell then
        M.spells[item.name]={key=k,name=item.name,icon=item.icon,id=item.id}
        if d.spellOff[item.name] then return end
    else
        M.bag[item.id]=true
        local saved=d.catalog[item.id] or {}
        saved.name=item.name saved.icon=item.icon saved.key=k
        if hand then saved.hands=saved.hands or {} saved.hands[k]=true end
        saved.stone=item.stone saved.poison=item.poison
        saved.learnable=item.learnable saved.scroll=item.scroll
        if item.families then saved.families=item.families saved.spell=item.auraName saved.sid=item.auraID end
        d.catalog[item.id]=saved
    end
    if d.hide[k] or (not item.spell and not E.allowed(d,item.id) and
        not (item.stone and d.itemWatch[item.id]~=false)) then return end
    if not groups[k] then groups[k]={name=name,key=k,list={},hand=hand,note=note} end
    table.insert(groups[k].list,item)
end
local function namedAura(name)
    if not name or not C_UnitAuras or not C_UnitAuras.GetAuraDataBySpellName then return end
    local ok,a=pcall(C_UnitAuras.GetAuraDataBySpellName,"player",name,"HELPFUL")
    if ok then return E.readAura(a,name) end
end
local function has(name) return namedAura(name)~=nil end
local function auraList()
    local a={}
    if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
        for i=1,255 do
            local ok,v=pcall(C_UnitAuras.GetAuraDataByIndex,"player",i,"HELPFUL")
            if not ok or E.publicValue(v)==nil then break end
            local data=E.readAura(v)
            local n=E.norm(data and data.name)
            if C_TooltipInfo and C_TooltipInfo.GetUnitBuff and (n:find("elixir",1,true) or n:find("scroll of",1,true) or n:find("flask of",1,true)) then
                local okTip,tip=pcall(C_TooltipInfo.GetUnitBuff,"player",i,"HELPFUL")
                if okTip and tip then
                    local words={}
                    for _,l in ipairs(tip.lines or {}) do local s=E.publicValue(l.leftText) if type(s)=="string" then words[#words+1]=s end end
                    data.body=table.concat(words," ")
                end
            end
            E.addAura(a,data)
        end
    elseif UnitBuff then
        for i=1,255 do
            local n,_,_,_,duration,expiry,_,_,_,id=UnitBuff("player",i)
            if not E.publicValue(n) then break end
            E.addAura(a,E.readAura({name=n,spellId=id,duration=duration,expirationTime=expiry}))
        end
    end
    -- Also use direct lookups where enumeration is missing/partial.
    for _,v in pairs(d.catalog) do
        for _,n in ipairs({v.name or "",v.spell or ""}) do if n~="" then E.addAura(a,namedAura(n)) end end
        if v.sid and C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID then
            local ok,data=pcall(C_UnitAuras.GetPlayerAuraBySpellID,v.sid)
            if ok then E.addAura(a,E.readAura(data,v.spell or v.name,v.sid)) end
        end
    end
    for _,n in ipairs({"Minor Troll's Blood Elixir","Lesser Troll's Blood Elixir","Troll's Blood Elixir","Mighty Troll's Blood Elixir","Arcane Intellect","Arcane Brilliance","Divine Spirit","Prayer of Spirit","Power Word: Fortitude","Prayer of Fortitude"}) do
        E.addAura(a,namedAura(n))
    end
    return a
end
-- Index learned player spells only on spellbook changes. Name lookup
-- alone can resolve an obsolete rank after training a new one.
local book
local function indexBook()
    book={}
    local api=C_SpellBook
    if not (api and api.GetNumSpellBookSkillLines and api.GetSpellBookSkillLineInfo and api.GetSpellBookItemInfo) then return end
    local bank=Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player or 0
    for tab=1,api.GetNumSpellBookSkillLines() do
        local line=api.GetSpellBookSkillLineInfo(tab)
        if line and not line.isGuild and (not line.offSpecID or line.offSpecID==0) then
            for slot=1,(line.numSpellBookItems or 0) do
                local entry=api.GetSpellBookItemInfo((line.itemIndexOffset or 0)+slot,bank)
                if entry and not entry.isOffSpec and not entry.isPassive and
                    (entry.itemType==nil or not Enum or not Enum.SpellBookItemType or entry.itemType==Enum.SpellBookItemType.Spell) then
                    local id=entry.spellID or entry.spellId or entry.actionID
                    local v=id and C_Spell.GetSpellInfo(id)
                    local name=v and v.name or entry.name
                    if id and name then
                        local key=creationKey(name)
                        if not key or not book[key] or rankIndex(key,id)<=rankIndex(key,book[key].spellID) then
                            book[key or name]={name=name,spellID=id,iconID=v and v.iconID or entry.iconID}
                        end
                    end
                end
            end
        end
    end
end
local function known(n)
    if not book then pcall(indexBook) end
    local api=C_SpellBook or {}
    local function learned(id)
        if not id then return false end
        for _,fn in ipairs({api.IsSpellKnownOrInSpellBook or false,api.IsSpellKnown or false,
                IsPlayerSpell or false,IsSpellKnown or false}) do
            if fn then
                local ok,yes=pcall(fn,id)
                if ok and yes then return true end
            end
        end
    end
    local spell=book[n]
    local ranks=creationRanks[n]
    if ranks then
        for i,id in ipairs(ranks) do
            if spell and rankIndex(n,spell.spellID)<=i then break end
            if learned(id) then
                local v=C_Spell.GetSpellInfo(id)
                if not v or not v.name or creationKey(v.name)==n then
                    spell={name=v and v.name or n,spellID=id,iconID=v and v.iconID}
                    break
                end
            end
        end
    end
    if not spell then
        local v=C_Spell.GetSpellInfo(n)
        if v and learned(v.spellID) then spell=v end
    end
    if spell then return {name=n,castName=ranks and spell.name or nil,spell=true,id=spell.spellID,icon=spell.iconID,score=0} end
end
local stoneStatus,stoneProtected
local function stoneOptions(active,protected)
    stoneStatus={} stoneProtected=protected
    for _,k in ipairs({"Healthstone","Soulstone"}) do
        local n="Create "..k
        local item=known(n)
        local manual=false
        -- Only use a level fallback if the player explicitly confirmed training.
        if not item and d.stoneOverride and UnitLevel("player")>=(k=="Healthstone" and 10 or 18) then
            local ranks=creationRanks[n]
            local v=C_Spell.GetSpellInfo(n) or C_Spell.GetSpellInfo(ranks[#ranks])
            item={name=n,spell=true,id=v and v.spellID or ranks[#ranks],icon=v and v.iconID,score=0}
            manual=true
        end
        if item then
            item.noTarget=true
            add(k,n,item)
        end
        stoneStatus[k]={item=item,manual=manual,stock=active[k]}
    end
end
local function protectedSoul(auras)
    if has("Soulstone Resurrection") or has("Soulstone") then return true end
    for _,a in ipairs(auras) do
        if a.name=="Soulstone Resurrection" or a.name=="Soulstone" or a.spellId==20707 then return true end
    end
end
local function petOptions()
    if class=="WARLOCK" then
        for _,n in ipairs(summons) do
            local v=known(n)
            if v then
                v.noTarget=true v.score=d.pin.Pet==v.id and 1 or 0
                add("Pet","Pet",v)
            end
        end
    elseif class=="HUNTER" and not petAlive() then
        local revive=UnitExists and UnitExists("pet") and UnitIsDeadOrGhost and UnitIsDeadOrGhost("pet")
        local v=known(revive and "Revive Pet" or "Call Pet")
        if v then v.noTarget=true add("Pet","Pet",v) end
    end
end
local function collect()
    groups={} M.spells={} M.bag={} M.suggested={}
    local ids,active={},{}
    local auras=auraList()
    local now=GetTime()
    local weapons=E.weaponState(now)
    local protected=protectedSoul(auras)
    local mh=weapons[16] and weapons[16].active
    local oh=weapons[17] and weapons[17].active
    if class~="ROGUE" then
        active.hand16=mh active.hand17=oh
    end
    local level=UnitLevel("player")
    local function bagItem(b,s,id)
        local name,_,_,_,req,_,_,_,_,tex,_,kind,sub=C_Item.GetItemInfo(id)
        if not name or name=="" then
            if C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(id) end
            if stoneItems[id] then active.Soulstone=true end
            if healthItems[id] then active.Healthstone=true end
            return
        end
        if (req or 0)>level then return end
        local n=name:lower()
        local item={id=id,name=name,icon=tex,score=req or 0,bag=b,slot=s}
        if healthItems[id] or isStone(n,"healthstone") then active.Healthstone=true return end
        if stoneItems[id] or isStone(n,"soulstone") then
            active.Soulstone=true item.self=true item.stone=true
            if not protected then add("soulstone","Use Soulstone",item,nil,"Applies to you. Use bags for allies.") end
            return
        end
        local poison=n:find("poison") and (n:find("^deadly") or n:find("^crippling") or n:find("^instant") or n:find("^wound") or n:find("^mind%-numbing"))
        local coating=n:find("weightstone") or n:find("sharpening stone") or n:find("wizard oil") or n:find("mana oil")
        if coating or (class=="ROGUE" and poison) then
            item.poison=class=="ROGUE" and poison and true or false
            item.restOnly=true
            for hand=16,17 do
                local l=GetInventoryItemLink("player",hand)
                local _,_,_,loc,_,cl,sc
                if l then _,_,_,loc,_,cl,sc=C_Item.GetItemInfoInstant(l) end
                local blunt=sc==4 or sc==5 or sc==10 or sc==13
                if l and cl==2 and loc~="INVTYPE_RANGED"
                    and not (blunt and n:find("sharpening")) and not (not blunt and n:find("weightstone")) then
                    add("hand"..hand,hand==16 and "Main hand" or "Off hand",item,hand,"Confirm the weapon if WoW asks.")
                end
            end
            return
        end
        if n:find("^scroll of enchant") then return end
        local scroll=n:find("^scroll of ")
        local elixir=n:find("elixir") or n:find("^flask of ") or n:find("^juju ") or n:find("firewater") or n=="bogling root" or n=="gift of arthas" or sub==2 and kind==0
        if not scroll and not elixir and kind~=0 and not E.byFood[n] then return end
        local tip=C_TooltipInfo and C_TooltipInfo.GetBagItem and C_TooltipInfo.GetBagItem(b,s)
        local words={}
        for _,line in ipairs(tip and tip.lines or {}) do
            if type(line.leftText)=="string" then words[#words+1]=line.leftText:lower() end
        end
        local body=table.concat(words," ")
        item.restOnly=E.restOnly(body)
        local spell,sid
        if C_Item.GetItemSpell then spell,sid=C_Item.GetItemSpell(id) end
        if scroll or elixir then
            local families=E.family(name,body,n:find("flask of",1,true) and "flask")
            -- Do not classify combat/utility scrolls as maintained buffs.
            if scroll and families[1]:find("^special:") then return end
            local k,title=E.group(families)
            -- Required level, then named rank, then effect count.
            local rank=n:find("minor") and 1 or n:find("lesser") and 2 or n:find("greater") and 4 or n:find("major") and 5 or n:find("mighty") and 6 or 3
            item.score=item.score*100+rank*10+#families
            item.scroll=scroll~=nil
            item.learnable=item.scroll or n:find("elixir",1,true)~=nil
            item.families=families item.auraName=spell item.auraID=sid item.self=true
            local observation=namedAura(spell) or namedAura(name)
            if observation then E.mark(active,families) E.addAura(auras,observation) end
            if sid and C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID then
                local ok,a=pcall(C_UnitAuras.GetPlayerAuraBySpellID,sid)
                if ok then
                    local seen=E.readAura(a,spell or name,sid)
                    if seen then E.mark(active,families) E.addAura(auras,seen) end
                end
            end
            add(k,title:sub(1,1):upper()..title:sub(2),item,nil,"Matching active effects are hidden.")
        elseif E.byFood[n] or (sub==5 or body:find("eating")) and E.nutritious(body) then
            if n:find("drink") or (body:find("drinking") and not body:find("eating")) then return end
            item.xp=level<60 item.restOnly=true
            local dish=E.byFood[n]
            if dish then item.score=math.max(item.score,dish[1]) end
            for j,a in ipairs(roles[d.role]) do
                if dish and E.stat[dish[3]]==a or not dish and body:find(a,1,true) then
                    local value=dish and dish[4] or tonumber(body:match(a.." by (%d+)") or body:match("(%d+) "..a)) or item.score/2
                    if a=="attack power" then value=value*.5 end
                    item.score=item.score+100+value*(6-j)*4
                    break
                end
            end
            add("food","Food",item)
        end
    end
    for b=0,NUM_BAG_SLOTS or 4 do
        for s=1,C_Container.GetContainerNumSlots(b) do
            local id=C_Container.GetContainerItemID(b,s)
            if id and not ids[id] then
                ids[id]=true
                local ok,err=pcall(bagItem,b,s,id)
                if not ok then M.itemError=err end
            end
        end
    end
    for _,a in ipairs(auras) do
        if E.wellFed(a.name) then active.food=true break end
    end
    if C_UnitAuras and C_UnitAuras.GetAuraDataBySpellName then
        for _,name in ipairs({"Well Fed","Well-Fed"}) do
            local a=namedAura(name)
            if a and E.wellFed(a.name) then active.food=true E.addAura(auras,a) end
        end
    end
    local activeClassSpell,classNames={},{}
    local function reminder(names,optIn)
        local k=names[1]
        if k=="Soul Link" and not petAlive() then return end
        if k=="hand16" and class=="SHAMAN" then
            if not GetInventoryItemLink or not GetInventoryItemLink("player",16) then return end
        end
        for i=2,#names do
            local n=names[i]
            local observation=namedAura(n)
            if observation then active[k]=true activeClassSpell[k]=n E.addAura(auras,observation) end
            for _,a in ipairs(auras) do if a.name==n then active[k]=true activeClassSpell[k]=n end end
            local item=known(n)
            if item and not (n=="Demon Skin" and (known("Demon Armor") or known("Fel Armor"))) and
               not (n=="Frost Armor" and known("Ice Armor")) then
                if optIn and d.spellOff[n]==nil then d.spellOff[n]=true end
                if k=="hand16" then item.noTarget=true end
                add(k,k=="hand16" and "Main hand" or k,item)
            end
        end
        if groups[k] then
            if k~="hand16" then
                local aliases={} for j=2,#names do aliases[#aliases+1]=names[j] end
                classNames[k]=aliases groups[k].auraNames=aliases
            end
            groups[k].activeName=activeClassSpell[k]
        end
    end
    for _,names in ipairs(reminders[class] or {}) do reminder(names) end
    for _,names in ipairs(optional[class] or {}) do reminder(names,true) end
    -- Creating a replacement is a bag check. Protection only covers use.
    if class=="WARLOCK" then stoneOptions(active,protected) end
    petOptions()
    M.observeUses(d,auras)
    local coverage=E.active(auras,d.catalog)
    for k,v in pairs(active) do if v then coverage[k]=true end end
    local context=E.renewalContext(auras,d,now,weapons)
    renewCheckAt=E.nextRenewalCheck(context)
    local list,watch=M.selectGroups(d,groups,active,coverage,context)
    -- Append coated hands so pressing Alt never reorders missing buffs.
    local normal,swaps={},{}
    for _,g in ipairs(list) do
        if class=="ROGUE" and not g.renewal and (g.hand==16 and mh or g.hand==17 and oh) then
            g.swap=true swaps[#swaps+1]=g
        else normal[#normal+1]=g end
    end
    for _,g in ipairs(swaps) do normal[#normal+1]=g end
    -- Leave a blank slot after the last self buff until the modifier
    -- is released. Another click cannot spend a stone or summon a pet.
    local top=icons[1] and icons[1].group
    local heldClick=not collapsed and d.clickKey~="direct" and canClick()
    reserveTop(not not (heldClick and (reserve or top and top.repeatable and icons[1]:IsShown())
        and normal[1] and not normal[1].repeatable))
    -- Snapshot only eligible selections; keep learned class groups even
    -- while covered so a readable expiry can be noticed during combat.
    local snapshot,added={},{}
    local function remember(g,names,missing)
        if not g or not g.list or not g.list[1] or added[g.key] then return end
        added[g.key]=true
        local observedIDs={}
        for _,a in ipairs(auras) do
            for _,n in ipairs(names or {}) do
                if a.name==n and a.spellId then observedIDs[n]=a.spellId end
            end
        end
        snapshot[#snapshot+1]={key=g.key,name=g.name,list=g.list,hand=g.hand,auraNames=names,lastMissing=missing,
            activeName=activeClassSpell[g.key],observedIDs=observedIDs}
    end
    for _,g in ipairs(normal) do remember(g,classNames[g.key],not g.renewal and not g.swap) end
    for _,g in ipairs(watch or {}) do remember(g,classNames[g.key],false) end
    for key,names in pairs(classNames) do remember(groups[key],names,false) end
    combatSnapshot=snapshot
    prepareCombatBuffs(snapshot)
    for i,g in ipairs(normal) do
        local b=icon(i) b.group=g b.swap=g.swap bind(b,g)
        b.pic:SetTexture(g.list[1].icon or 134400)
        reminderLook(b,groupReminderName(g),g.renewal,now)
        refreshCooldown(b,g.list[1],now) b:SetShown(not collapsed and (not g.swap or showSwaps()))
    end
    for i=#list+1,#icons do icons[i].swap=nil icons[i]:Hide() end
    pane:SetHeight(collapsed and headerSpace or headerSpace+math.max(26,(#list+(reserve and 1 or 0))*29))
    if d.y and not d.top then d.top=d.y+math.max(26,#list*29)/2+headerSpace d.y=nil position() end
    local visible=not d.off and (collapsed or #list>0)
    toggle:SetShown(visible)
    pane:SetShown(visible)
end
local function command(s)
    local cmd,arg=s:lower():match("^%s*(%S*)%s*(.-)%s*$")
    if locked() then return print("Change supplies outside combat.") end
    if cmd=="reset" then d.x=nil d.y=nil d.top=nil position()
    elseif cmd=="move" then
        if moveKeys[arg] then d.moveKey=arg else print("Duo Auras personal buffs movement: "..d.moveKey..". /duoauras personal move shift, ctrl, alt or locked") return end
    elseif cmd=="click" then
        if clickKeys[arg] then d.clickKey=arg else print("Duo Auras personal buffs click mode: "..d.clickKey..". /duoauras personal click alt, ctrl, shift, direct or off") return end
    elseif cmd=="settings" or cmd=="" then if M.settings then M.settings() return end
    elseif cmd=="early" then
        local n=tonumber(arg)
        if arg=="off" then n=0 elseif arg=="on" then n=120 end
        if n and n>=0 and n<=300 then d.renewalMax=math.floor(n)
        else print("Duo Auras personal buffs early warning: last 10% capped at "..E.renewalLimit(d).."s. /duoauras personal early 0-300 (0 = off)") return end
    elseif cmd=="combat" then
        print("Duo Auras 1.0.0 | "..(combatBuffDriver and "modifier visibility driver prepared" or "visual-only").." | "..#combatBuffs.." prepared self buffs")
        if M.lastCombatBuffError then print("Visibility driver: "..tostring(M.lastCombatBuffError)) end
        if M.lastCombatHintError then print("Combat hints: "..tostring(M.lastCombatHintError)) end
        for _,a in ipairs(combatBuffs) do print(a.modifier:upper().." + left-click: "..a.item.name.." (self)") end
        return
    elseif cmd=="stones" and class=="WARLOCK" then
        if arg=="on" then
            d.stoneOverride=true
            for _,key in ipairs({"Healthstone","Soulstone","soulstone"}) do d.hide[key]=nil end
            for name in pairs(creationRanks) do d.spellOff[name]=nil end
            for id,v in pairs(d.catalog) do if v.stone then d.itemWatch[id]=nil end end
        elseif arg=="auto" then d.stoneOverride=nil
        elseif arg~="" then print("/duoauras personal stones [on or auto]") return end
        book=nil close() collect()
        print("Duo Auras 1.0.0 | "..(d.off and "supplies OFF" or "supplies on").." | personal protection "..(stoneProtected and "yes" or "no"))
        for _,k in ipairs({"Healthstone","Soulstone"}) do
            local t=stoneStatus[k]
            local item=t.item
            local why=d.off and "addon off" or t.stock and "in bags" or d.hide[k] and "group off"
                or d.spellOff["Create "..k] and "spell off" or not item and "spell not detected" or "showing"
            print(k.." | "..why.." | "..(item and ((t.manual and "manual " or "learned ")..item.id.." | cooldown "..math.ceil(M.cooldown(item)).."s") or "no rank"))
        end
    elseif cmd=="learn" then
        if arg=="clear" then d.learnedUses={}
        elseif arg=="on" or arg=="off" then d.noLearn=arg=="off"
        else print("/duoauras personal learn on, off or clear") return end
        M.resetUseHistory()
    elseif cmd=="restore" then d.noLearn=nil d.learnedUses={} M.resetUseHistory() d.stoneOverride=nil d.hide={} d.itemWatch={} d.spellOff={} d.pin={} d.watchMode="suggested"
    elseif cmd=="poisons" and class=="ROGUE" and arg=="on" then
        d.hide.hand16=nil d.hide.hand17=nil
        for id,v in pairs(d.catalog) do if v.poison then d.itemWatch[id]=true end end
    elseif cmd=="unpin" then d.pin={}
    elseif cmd=="role" and roles[arg] then d.role=arg
    elseif cmd=="off" or cmd=="on" then
        d.off=cmd=="off"
        if not d.off then collapsed=false updateToggleLook() end
    else print("/duoauras personal settings, on, off, reset, restore, unpin, learn on/off/clear, stones, poisons on, role melee/agility/tank/caster/heal. Hold "..(d.clickKey or "alt").." to click a reminder (direct = normal clicks, off = display only). /duoauras personal click alt/ctrl/shift/direct/off. /duoauras personal move shift/ctrl/alt/locked. Role",d.role) return end
    clearCombatBuffs()
    close() due=0 updateInput()
end
M.command=command
function M.settingsData() return d end
function M.refreshSettings() if d and not locked() then clearCombatBuffs() close() due=0 updateInput() end end
local function combatIcon(i)
    if combatIcons[i] then return combatIcons[i] end
    local b=CreateFrame("Frame",nil,combatPane) combatIcons[i]=b
    b:SetSize(25,25) b:SetPoint("TOP",0,-headerSpace-(i-1)*29)
    b:EnableMouse(false)
    b.pic=b:CreateTexture(nil,"ARTWORK") b.pic:SetAllPoints() b.pic:SetTexCoord(.08,.92,.08,.92)
    local mask=b:CreateMaskTexture() mask:SetAllPoints() mask:SetTexture("Interface\\AddOns\\DuoAuras\\Personal\\Disk.tga")
    b.pic:AddMaskTexture(mask)
    local rim=b:CreateTexture(nil,"OVERLAY") rim:SetAllPoints() rim:SetTexture("Interface\\AddOns\\DuoAuras\\Personal\\Rim.tga")
    rim:SetVertexColor(.49,.95,.8)
    b.rim=rim b.txt=label(b,29,-6,170)
    cooldownWidgets(b,false)
    return b
end
local function combatHints()
    if not d or d.off or collapsed then combatPane:Hide() return end
    local list=M.combatSupplyHints(combatSnapshot,d)
    combatPane:ClearAllPoints()
    combatPane:SetPoint("TOP",UIParent,"CENTER",d.x or 138,d.top or ((d.y or 0)+13+headerSpace))
    local shown,missing,occupied={}, {},{}
    for _,hint in ipairs(list) do missing[hint.group.key]=hint end
    local clickVisible=combatBuffDriver and combatClickPane:IsShown()
    local now=GetTime()
    for _,a in ipairs(combatBuffs) do
        local hint=missing[a.key]
        local b=combatBuffButtons[a.slot]
        if clickVisible then
            -- A covered action is still visible while holding the explicit
            -- interaction modifier. No transparent active hitboxes.
            local v=hint and 1 or .55
            b.pic:SetVertexColor(v,v,v)
            b.rim:SetVertexColor(hint and 1 or .36,hint and .83 or .47,hint and .39 or .48)
            if hint and hint.renewal then
                reminderLook(b,a.item.name,hint.renewal,now)
            else
                b.txt:SetText(a.item.name..(hint and hint.uncertain and " ?" or ""))
                b.txt:SetTextColor(hint and 1 or .67,hint and 1 or .72,hint and 1 or .73)
            end
            b.cdText:SetText(M.cooldownText(M.cooldown(a.item,now)))
        end
        if hint and not clickVisible then
            local icon=combatIcon(a.slot)
            icon.pic:SetTexture(a.item.icon or 134400)
            reminderLook(icon,a.item.name..(hint.uncertain and " ?" or ""),hint.renewal,now)
            refreshCooldown(icon,a.item,now)
            icon:Show() occupied[a.slot]=true shown[#shown+1]=a.slot
        end
    end
    local i=#combatBuffs
    for _,hint in ipairs(list) do
        local g=hint.group
        if not combatBuffByKey[g.key] then
            i=i+1
            local b=combatIcon(i)
            local item=hint.item or g.list[1]
            b.pic:SetTexture(item.icon or 134400)
            reminderLook(b,g.name..(hint.uncertain and " ?" or ""),hint.renewal,now)
            refreshCooldown(b,item,now)
            b:Show() occupied[i]=true shown[#shown+1]=i
        end
    end
    for idx,b in pairs(combatIcons) do if not occupied[idx] then b:Hide() end end
    combatPane:SetHeight(headerSpace+math.max(26,i*29))
    combatPane:SetShown(#shown>0)
end
local nextCombat=0
frame:SetScript("OnEvent",function(_,e,u,castGUID,spellID)
    if e=="UNIT_SPELLCAST_SUCCEEDED" then
        if d and E.publicValue(u)=="player" then
            if locked() then M.supplyCastReceipt(combatSnapshot,spellID) nextCombat=0 end
            if not d.noLearn and E.publicValue(spellID) then M.usedSpell(spellID) end
        end
        return
    end
    if e=="UNIT_AURA" and E.publicValue(u)=="player" and locked() then
        M.noteSupplyAuraEvent(castGUID) nextCombat=0
        return
    end
    if e=="UNIT_PET" and u and u~="player" then return end
    if e=="UNIT_HEALTH" and u~="pet" then return end
    if e=="PLAYER_LOGIN" or e=="PLAYER_ENTERING_WORLD" or e=="SPELLS_CHANGED" or e=="PLAYER_LEVEL_UP" or e=="LEARNED_SPELL_IN_TAB" then book=nil end
    if e=="UNIT_PET" and d and not locked() then close() end
    if e=="PLAYER_LOGIN" then
        class=select(2,UnitClass("player"))
        if M.saved then d=M.saved() else DuoSuppliesDB=DuoSuppliesDB or {role=defaults[class] or "melee",hide={},pin={}} d=DuoSuppliesDB end
        -- Old positions described the first icon's top. Reserve room
        -- above it once so the existing icons keep their screen location.
        if not d.toggleHeader then
            if type(d.top)=="number" then d.top=d.top+headerSpace end
            d.toggleHeader=true
        end
        collapsed=false
        updateToggleLook()
        d.hide=d.hide or {} d.pin=d.pin or {} d.catalog=d.catalog or {} d.groupNames=d.groupNames or {} d.itemWatch=d.itemWatch or {}
        if not roles[d.role] then d.role=defaults[class] or "melee" end
        d.spellOff=d.spellOff or {} d.learnedUses=d.learnedUses or {} M.resetUseHistory()
        if not d.r5 then
            if d.watchMode~="selected" then d.watchMode="suggested" end
            -- An old Demon Skin pin must never suppress the new armour.
            if class=="WARLOCK" then d.pin.Armour=nil end
            if d.pin.food==3770 or d.pin.food==7676 then d.pin.food=nil end
            d.catalog[3770]=nil d.catalog[7676]=nil
            d.r5=true
        end
        if not moveKeys[d.moveKey] then d.moveKey="shift" end
        if not clickKeys[d.clickKey] then d.clickKey="alt" end
        updateInput()
        position() SLASH_DUOSUPPLIES1="/duosupplies" SLASH_DUOSUPPLIES2="/duosupply" SlashCmdList.DUOSUPPLIES=command
    elseif e=="MODIFIER_STATE_CHANGED" or e=="GLOBAL_MOUSE_UP" then
        if d then
            if locked() then nextCombat=0 else updateInput() end
        end
        return
    elseif e=="GLOBAL_MOUSE_DOWN" then
        if current and menu:IsShown() and not locked() then
            if menu:IsMouseOver() or toggleInteractive and toggle:IsMouseOver() then return end
            for _,b in ipairs(icons) do if interactive and b:IsShown() and b:IsMouseOver() then return end end
            close()
        end
        return
    elseif e=="PLAYER_REGEN_DISABLED" then
        if M.hideSettings then M.hideSettings() end
        if moving then moving=nil end
        -- Visibility is controlled by the secure state driver during combat.
        current=nil due=0 nextCombat=0 M.resetSupplyAuraEvents() return
    elseif e=="PLAYER_REGEN_ENABLED" then
        M.resetSupplyAuraEvents()
        combatPane:Hide()
        pane:StopMovingOrSizing() position() close() due=0
    elseif e=="BAG_UPDATE_DELAYED" or e=="PLAYER_EQUIPMENT_CHANGED" or e=="UNIT_AURA" or e=="SPELLS_CHANGED" then close() end
    due=due or GetTime()+((e=="UNIT_AURA" or e=="BAG_UPDATE_DELAYED") and .10 or .28)
end)
local nextCooldown=0
frame:SetScript("OnUpdate",function()
    if not d then return end
    if locked() then
        local now=GetTime()
        if now>=nextCombat then
            nextCombat=now+.20
            local ok,err=pcall(combatHints)
            if not ok then M.lastCombatHintError=err combatPane:Hide() end
        end
        return
    end
    combatPane:Hide()
    -- Reconcile releases even if the client does not expose global mouse events.
    updateInput()
    local now=GetTime()
    if renewCheckAt and now>=renewCheckAt then renewCheckAt=nil due=0 end
    if now>=nextCooldown then
        nextCooldown=now+.15
        if pane:IsShown() then
            for _,b in ipairs(icons) do
                if b:IsShown() and b.group then
                    local g=b.group
                    reminderLook(b,groupReminderName(g),g.renewal,now)
                    refreshCooldown(b,g.list[1],now)
                end
            end
        end
        if current and menu:IsShown() then
            for _,b in ipairs(buttons) do
                if b:IsShown() and b.data then refreshCooldown(b,b.data,now) end
            end
        end
    end
    if due and now>=due and not current and not moving and not (IsMouseButtonDown and IsMouseButtonDown()) then
        due=nil
        local ok,err=pcall(collect)
        if not ok then M.lastError=err clearCombatBuffs() pane:Hide() end
        if M.updateSettings then M.updateSettings() end
    end
end)
for _,e in ipairs({"PLAYER_LOGIN","PLAYER_REGEN_DISABLED","PLAYER_REGEN_ENABLED","BAG_UPDATE_DELAYED","PLAYER_EQUIPMENT_CHANGED","SPELLS_CHANGED","PLAYER_LEVEL_UP","GET_ITEM_INFO_RECEIVED","PLAYER_ENTERING_WORLD"}) do frame:RegisterEvent(e) end
frame:RegisterUnitEvent("UNIT_AURA","player")
pcall(frame.RegisterUnitEvent,frame,"UNIT_SPELLCAST_SUCCEEDED","player")
pcall(frame.RegisterUnitEvent,frame,"UNIT_HEALTH","pet")
pcall(frame.RegisterUnitEvent,frame,"UNIT_INVENTORY_CHANGED","player")
pcall(frame.RegisterEvent,frame,"UNIT_PET")
pcall(frame.RegisterEvent,frame,"LEARNED_SPELL_IN_TAB")

pcall(frame.RegisterEvent,frame,"GLOBAL_MOUSE_DOWN")
pcall(frame.RegisterEvent,frame,"GLOBAL_MOUSE_UP")
frame:RegisterEvent("MODIFIER_STATE_CHANGED")
