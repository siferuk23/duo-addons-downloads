-- Separate private namespaces preserve the independently tested trackers.
-- Optional legacy bridge add-ons load saved variables before this bundle.
local addon,B=...
B.isAuraBundle=true
B.enemy=not DuoDots and {} or nil
B.personal=not DuoSupplies and {} or nil
DuoAuras=B
local function clone(v,seen)
    if type(v)~="table" then return v end
    seen=seen or {}
    if seen[v] then return seen[v] end
    local out={} seen[v]=out
    for k,x in pairs(v) do out[clone(k,seen)]=clone(x,seen) end
    return out
end
function B.initialize()
    if B.initialized then return end
    B.initialized=true
    if type(DuoAurasDB)~="table" then DuoAurasDB={} end
    local import={}
    local function init(key,module,old)
        if not module then return end
        if type(DuoAurasDB[key])~="table" then
            DuoAurasDB[key]=type(old)=="table" and clone(old) or {}
            if type(old)=="table" then import[#import+1]=key end
        end
        module.saved=function() return DuoAurasDB[key] end
    end
    init("enemy",B.enemy,DuoDotsDB)
    init("personal",B.personal,DuoSuppliesDB)
    B.imported=import
    if #import>0 then
        print("Duo Auras: imported "..table.concat(import," and ").." settings for this character. /reload to save. Keep the migration bridges enabled until each character has been imported.")
    end
end
function B.command(input)
    local section,rest=(input or ""):match("^%s*(%S*)%s*(.-)%s*$")
    section=section:lower()
    local enemy=B.enemy or DuoDots
    local personal=B.personal or DuoSupplies
    if section=="enemy" and enemy and enemy.command then
        enemy.command(rest)
    elseif section=="personal" and personal and personal.command then
        personal.command(rest~="" and rest or "settings")
    elseif section=="status" then
        print("Duo Auras: enemy "..(B.enemy and "combined" or enemy and "legacy active" or "unavailable")..
            " | personal "..(B.personal and "combined" or personal and "legacy active" or "unavailable"))
    elseif section=="settings" or section=="" then
        print("Duo Auras: /duoauras personal [settings/on/off], /duoauras enemy [on/off/debug/move], /duoauras status.")
        if personal and personal.settings then personal.settings() end
    else
        print("Duo Auras: /duoauras personal, /duoauras enemy, /duoauras status.")
    end
end
local f=CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent",function(_,event,name)
    if event=="ADDON_LOADED" and name==addon then B.initialize()
    elseif event=="PLAYER_LOGIN" then
        B.initialize()
        SLASH_DUOAURAS1="/duoauras" SlashCmdList.DUOAURAS=B.command
        if not B.enemy or not B.personal then
            print("Duo Auras: old tracker addon still active; duplicate displays were prevented. Use the R43 migration bridge or remove the old folders before a clean install.")
        end
    end
end)
