-- Read existing, visible Blizzard action buttons only; do not create or
-- change bindings. A macro or arbitrary custom button is not proof that
-- pressing its key will use the recommended spell/item.
local _,A=...
if not A.active then return end
local bars={
 {"ActionButton","ACTIONBUTTON"},
 {"MultiBarBottomLeftButton","MULTIACTIONBAR1BUTTON"},
 {"MultiBarBottomRightButton","MULTIACTIONBAR2BUTTON"},
 {"MultiBarRightButton","MULTIACTIONBAR3BUTTON"},
 {"MultiBarLeftButton","MULTIACTIONBAR4BUTTON"},
 {"MultiBar5Button","MULTIACTIONBAR5BUTTON"},
 {"MultiBar6Button","MULTIACTIONBAR6BUTTON"},
 {"MultiBar7Button","MULTIACTIONBAR7BUTTON"},
}
local function read(fn,...)
    if type(fn)~="function" then return end
    local ok,a,b=pcall(fn,...)
    if ok and A.safe(a) and A.safe(b) then return a,b end
end
local function keyFor(command,click)
    for _,binding in ipairs({command,click}) do
        local k,k2=read(GetBindingKey,binding)
        for _,key in ipairs({k or false,k2 or false}) do
            if type(key)=="string" and key~="" then
                -- A binding override can point at another button.
                local actual=read(GetBindingAction,key,true)
                if actual==binding or actual==click or (not GetBindingAction) then return key end
            end
        end
    end
end
local cache,expires={},0
function A.invalidateActionHints() expires=0 end
local function scan()
    cache={}
    for _,bar in ipairs(bars) do
        for j=1,12 do
            local name=bar[1]..j
            local b=_G[name]
            if b and read(b.IsVisible,b)==true then
                local slot=read(b.GetAttribute,b,"action")
                -- The button's active action is essential in stance/form pages.
                if type(slot)~="number" then
                    local action=b.action
                    if A.safe(action) and type(action)=="number" then slot=action end
                end
                if type(slot)=="number" and slot>0 then
                    local typ,id=read(GetActionInfo or (C_ActionBar and C_ActionBar.GetActionInfo),slot)
                    if (typ=="item" or typ=="spell") and type(id)=="number" then
                        local key=keyFor(bar[2]..j,"CLICK "..name..":LeftButton")
                        if key then
                            cache[typ..":"..id]=cache[typ..":"..id] or key
                            if typ=="spell" then
                                local info=read(C_Spell and C_Spell.GetSpellInfo,id)
                                local n=type(info)=="table" and info.name
                                if A.safe(n) and type(n)=="string" then cache["name:"..n]=cache["name:"..n] or key end
                            end
                        end
                    end
                end
            end
        end
    end
    -- Pet button names are read directly, never guessed from an action slot.
    for j=1,NUM_PET_ACTION_SLOTS or 10 do
        local name="PetActionButton"..j
        local b=_G[name]
        if b and read(b.IsVisible,b)==true then
            local n=read(GetPetActionInfo,j)
            if type(n)=="string" then
                local key=keyFor("BONUSACTIONBUTTON"..j,"CLICK "..name..":LeftButton")
                if key then cache["pet:"..n]=key end
            end
        end
    end
    expires=GetTime()+.75
end
function A.actionHint(e)
    if not e.type then return end
    if GetTime()>=expires then scan() end
    if e.pet then return cache["pet:"..e.name] end
    local key=cache[e.type..":"..tostring(e.id)]
    -- Don't label a lower-rank spell or arbitrary macro with the wrong key.
    return key
end
