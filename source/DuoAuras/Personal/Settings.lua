local _,B=...
local M=B
if B.isAuraBundle then M=B.personal if not M then return end end
local E=M.effects
local frame=CreateFrame("Frame","DuoAurasPersonalSettings",UIParent)
frame:SetSize(426,534) frame:SetPoint("CENTER",UIParent,"CENTER",0,0)
frame:SetFrameStrata("HIGH") frame:SetClampedToScreen(true)
frame:EnableMouse(true) frame:SetMovable(true) frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart",frame.StartMoving) frame:SetScript("OnDragStop",frame.StopMovingOrSizing)
local function fill(parent,layer,r,g,b,a)
    local t=parent:CreateTexture(nil,layer) t:SetAllPoints() t:SetColorTexture(r,g,b,a or 1) return t
end
fill(frame,"BACKGROUND",.036,.067,.104,.98)
local function text(parent,x,y,w,h,s,small)
    local t=parent:CreateFontString(nil,"OVERLAY",small and "GameFontHighlightSmall" or "GameFontHighlight")
    t:SetPoint("TOPLEFT",x,-y) t:SetWidth(w) t:SetHeight(h) t:SetJustifyH("LEFT") t:SetWordWrap(false)
    t:SetText(s or "") return t
end
local function button(parent,x,y,w,h,s,fn)
    local b=CreateFrame("Button",nil,parent)
    b:SetPoint("TOPLEFT",x,-y) b:SetSize(w,h)
    b.bg=fill(b,"BACKGROUND",.11,.18,.25)
    fill(b,"HIGHLIGHT",.38,.83,.74,.15)
    b.txt=text(b,8,0,w-16,h,s,true) b.txt:SetJustifyH("CENTER")
    b:SetScript("OnClick",fn) return b
end
local function active(b,on)
    if on then b.bg:SetColorTexture(.10,.30,.29,1) b.txt:SetTextColor(.48,.98,.82)
    else b.bg:SetColorTexture(.11,.18,.25,1) b.txt:SetTextColor(.88,.91,.96) end
end
local title=text(frame,16,12,344,27,"Duo Auras • Personal buffs")
title:SetFont(STANDARD_TEXT_FONT,18,"")
button(frame,386,10,28,28,"X",function() frame:Hide() end)
local hint=text(frame,16,46,394,26,"Choose what should appear as missing. Bag items only.",true)
hint:SetTextColor(.70,.79,.86)
local modeAll,modeOnly,modeSmart,itemsTab,groupsTab,spellTab
local page,view=1,"Items"
local function refresh()
    M.refreshSettings()
    M.updateSettings()
end
local function mode(x,caption,key)
    return button(frame,x,75,128,28,caption,function()
        M.settingsData().watchMode=key page=1 refresh()
    end)
end
modeSmart=mode(16,"Suggested","suggested")
modeOnly=mode(149,"Selected only","selected")
modeAll=mode(282,"All eligible","all")
local function tab(x,caption)
    return button(frame,x,110,128,27,caption,function() view=caption page=1 M.updateSettings() end)
end
itemsTab=tab(16,"Items")
spellTab=tab(149,"Spells")
groupsTab=tab(282,"Groups")
local search=CreateFrame("EditBox",nil,frame,"InputBoxTemplate")
search:SetPoint("TOPLEFT",23,-146) search:SetSize(383,26) search:SetAutoFocus(false) search:SetMaxLetters(80)
search:SetScript("OnTextChanged",function() page=1 M.updateSettings() end)
search:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
search:SetScript("OnEnterPressed",function(self) self:ClearFocus() end)
local placeholder=text(search,4,2,360,22,"Filter by name",true)
local rows={}
local function toggle(self,button)
    local d=M.settingsData()
    local k=self.key
    if not k then return end
    if view=="Groups" then
        d.hide[k]=not d.hide[k]
    else
        local v=view=="Items" and d.catalog[k] or M.spells[k]
        if not v then return end
        local on=(not self.on or d.hide[v.key]) and button~="RightButton"
        if view=="Items" then d.itemWatch[k]=on else d.spellOff[k]=not on end
        local function set(group)
            if on then d.hide[group]=nil end
            if on or d.pin[group]==(v.id or k) then d.pin[group]=nil end
        end
        set(v.key)
        for group in pairs(v.hands or {}) do set(group) end
    end
    refresh()
end
for i=1,8 do
    local b=CreateFrame("Button",nil,frame)
    b:SetPoint("TOPLEFT",16,-181-(i-1)*27) b:SetSize(394,25)
    b.bg=fill(b,"BACKGROUND",.083,.132,.183)
    fill(b,"HIGHLIGHT",.38,.83,.74,.14)
    b.check=text(b,7,1,31,23,"",true)
    b.icon=b:CreateTexture(nil,"ARTWORK") b.icon:SetPoint("LEFT",37,0) b.icon:SetSize(19,19)
    b.name=text(b,63,1,271,23,"",true)
    b.state=text(b,333,1,56,23,"",true) b.state:SetJustifyH("RIGHT")
    b:RegisterForClicks("LeftButtonUp","RightButtonUp")
    b:SetScript("OnClick",toggle) rows[i]=b
end
local previous=button(frame,16,404,38,28,"<",function() page=page-1 M.updateSettings() end)
local counter=text(frame,62,407,190,24,"",true)
button(frame,252,404,38,28,">",function() page=page+1 M.updateSettings() end)
button(frame,296,404,114,28,"Close",function() frame:Hide() end)
button(frame,16,449,128,30,"Clear choices",function() M.command("unpin") refresh() end)
button(frame,149,449,128,30,"Unhide groups",function() M.settingsData().hide={} refresh() end)
button(frame,282,449,128,30,"Reset filters",function() M.command("restore") page=1 refresh() end)
local learn=button(frame,16,488,194,28,"",function()
    M.command(M.settingsData().noLearn and "learn on" or "learn off") refresh()
end)
button(frame,216,488,194,28,"Clear learned items",function() M.command("learn clear") refresh() end)
function M.updateSettings()
    if not frame:IsShown() then return end
    local d=M.settingsData()
    if not d then return end
    active(learn,not d.noLearn)
    learn.txt:SetText(d.noLearn and "Learn from use   OFF" or "Learn from use   ON")
    active(modeSmart,d.watchMode=="suggested") active(spellTab,view=="Spells")
    active(modeAll,d.watchMode=="all") active(modeOnly,d.watchMode=="selected")
    active(itemsTab,view=="Items") active(groupsTab,view=="Groups")
    local query=E.norm(search:GetText())
    placeholder:SetShown(query=="")
    local list={}
    if view=="Items" or view=="Spells" then
        local spells=view=="Spells"
        local catalog=spells and (M.spells or {}) or d.catalog
        for id,v in pairs(catalog) do
            if E.norm(v.name):find(query,1,true) then
                local pin=d.pin[v.key]
                local automatic=not spells and d.watchMode=="suggested" and d.itemWatch[id]==nil
                local on=E.allowed(d,id)
                if automatic then on=(M.suggested or {})[id] or false end
                if spells then on=not d.spellOff[id] elseif v.stone then on=d.itemWatch[id]~=false end
                local favourite=pin==(v.id or id)
                local missing=not spells and not (M.bag or {})[id]
                local note=d.hide[v.key] and "Group off" or missing and (favourite and "Refill" or "No stock") or favourite and "Saved" or pin and "Other" or automatic and on and not d.noLearn and d.learnedUses[id] and "Learned" or automatic and on and "Auto" or ""
                list[#list+1]={key=id,name=v.name,icon=v.icon,on=on,note=note,missing=missing}
            end
        end
    else
        for k,name in pairs(d.groupNames) do if E.norm(name):find(query,1,true) then list[#list+1]={key=k,name=name,on=not d.hide[k]} end end
    end
    table.sort(list,function(a,b)
        if a.missing~=b.missing then return not a.missing end
        if a.name==b.name then return tostring(a.key)<tostring(b.key) end
        return a.name<b.name
    end)
    local pages=math.max(1,math.ceil(#list/8))
    page=math.max(1,math.min(page,pages))
    for i,b in ipairs(rows) do
        local v=list[(page-1)*8+i]
        b:SetShown(v~=nil)
        b.key=v and v.key b.on=v and v.on
        if v then
            b.check:SetText(v.on and "|cff82f2cdON|r" or "|cff93a2b1OFF|r")
            b.icon:SetTexture(v.icon or 134400) b.icon:SetShown(view~="Groups")
            b.name:SetText(v.name)
            b.state:SetText(v.note or "")
            b.state:SetTextColor(.95,.75,.45)
        end
    end
    counter:SetText(#list.." "..view:lower().."  /  "..page.." of "..pages)
    if view=="Groups" then hint:SetText("Disable entire buff groups or learned class spells.")
    elseif view=="Spells" then hint:SetText("Click a learned spell to enable it or right-click to hide.")
    elseif d.watchMode=="suggested" then hint:SetText("Role picks plus used scrolls and elixirs. Right-click to hide.")
    elseif d.watchMode=="selected" then hint:SetText("Chosen items plus Soulstones. Switch off unwanted stones here.")
    else hint:SetText("New bag items are enabled unless you switch them off.") end
end
function M.settings()
    if InCombatLockdown() then return print("Open personal buff settings outside combat.") end
    if not M.settingsData() then return end
    if frame:IsShown() then frame:Hide() return end
    view="Items" page=1 search:SetText("") frame:Show() search:ClearFocus()
    M.refreshSettings() M.updateSettings()
end
function M.hideSettings() frame:Hide() end
frame:Hide()
if UISpecialFrames then table.insert(UISpecialFrames,"DuoAurasPersonalSettings") end
