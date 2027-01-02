-- Read the real client cooldown for the exact item/spell being displayed.
-- In particular, different elixir effects can still share a use cooldown.
local _,B=...
local M=B
if B.isAuraBundle then M=B.personal if not M then return end end
local function readable(v)
    if not (issecretvalue and issecretvalue(v)) then return v end
end
local function remaining(now,fn,...)
    if type(fn)~="function" then return end
    local ok,start,duration,enabled=pcall(fn,...)
    if not ok or (issecretvalue and issecretvalue(start)) then return end
    if type(start)=="table" then
        local info=start
        start,duration,enabled=info.startTime,info.duration,info.isEnabled
    end
    start,duration,enabled=readable(start),readable(duration),readable(enabled)
    if type(start)~="number" or type(duration)~="number" then return end
    if enabled==false or enabled==0 or start<=0 or duration<=0 then return 0 end
    -- These are buff/consumable reminder overlays, not action buttons.
    -- Do not shade them for a global lock or a wand recovery. Filter on
    -- original duration so long potion and elixir timers still reach zero.
    if duration<=1.6 then return 0 end
    if duration<=3 then
        local get=C_Spell and C_Spell.GetSpellCooldown
        if get then
            for _,id in ipairs({1283885,61304,5019}) do
                local got,info=pcall(get,id)
                if got and readable(info) and type(info)=="table" then
                    local a,b=readable(info.startTime),readable(info.duration)
                    if type(a)=="number" and type(b)=="number" and math.abs(a-start)<.03 and math.abs(b-duration)<.03 then return 0 end
                end
            end
        end
        if M.wandActive then return 0 end
    end
    -- startTime + duration is the client's absolute end time.
    return math.max(0,start+duration-now)
end
function M.cooldown(item,now)
    if not item then return 0 end
    now=now or GetTime()
    if item.spell then
        return remaining(now,C_Spell and C_Spell.GetSpellCooldown,item.id)
            or remaining(now,GetSpellCooldown,item.id) or 0
    end
    local best
    local function take(fn,...)
        local n=remaining(now,fn,...)
        if n~=nil then best=math.max(best or 0,n) end
    end
    take(C_Container and C_Container.GetItemCooldown,item.id)
    take(C_Item and C_Item.GetItemCooldown,item.id)
    if item.bag~=nil and item.slot and C_Container and C_Container.GetContainerItemID
        and C_Container.GetContainerItemID(item.bag,item.slot)==item.id then
        take(C_Container.GetContainerItemCooldown,item.bag,item.slot)
    end
    if best==nil then
        take(C_Spell and C_Spell.GetItemCooldown,item.id)
        take(GetItemCooldown,item.id)
    end
    return best or 0
end
function M.cooldownText(seconds)
    if seconds<=0 then return "" end
    local n=math.ceil(seconds)
    if n>=3600 then return math.ceil(n/3600).."h" end
    if n>=60 then return math.ceil(n/60).."m" end
    return tostring(n)
end

-- Supplies can run without Duo HUD.
if CreateFrame and UnitClass then
    local _,class=UnitClass("player")
    if class=="MAGE" or class=="PRIEST" or class=="WARLOCK" then
        local listener=CreateFrame("Frame")
        for _,event in ipairs({"START_AUTOREPEAT_SPELL","STOP_AUTOREPEAT_SPELL","PLAYER_ENTERING_WORLD"}) do
            pcall(listener.RegisterEvent,listener,event)
        end
        listener:SetScript("OnEvent",function(_,event) M.wandActive=event=="START_AUTOREPEAT_SPELL" end)
    end
end
