local _,A=...
if not A.active then return end
local driver=CreateFrame("Frame")
local ready,bagAt,dirty=false,0,false
local function safe(key,fn,...)
    if not A.call(key,fn,...) then
        if key=="Duo" then A.frames.notice:Hide() A.frames.party:Hide()
        elseif key=="Bear" then A.frames.tank:Hide()
        elseif key=="Resources" then A.frames.bars:Hide() A.frames.shield:Hide()
        elseif key=="Absorbs" then A.frames.shield:Hide()
        elseif key=="Casting" then A.frames.cast:Hide()
        elseif key=="Level" then A.frames.xp:Hide() end
    end
end
local function inventory()
    if A.bagDirty and not A.busy() and GetTime()>=bagAt then
        bagAt=GetTime()+2
        safe("Inventory",A.scan)
        if A.retry and (A.rounds or 0)<3 then
            A.rounds=(A.rounds or 0)+1
            A.bagDirty=true
        end
        A.redraw()
    end
end
local function slow()
    if A.reactive and (A.bookDirty or A.bagDirty or A.stoneDirty) then A.reactive.dirty=true end
    if A.stoneDirty then
        A.stoneDirty=false
        safe("Stone items",A.stoneBags)
        if A.class=="WARLOCK" then
            safe("Soulstone",A.recoverSoulstone,"player")
            for i=1,math.min(4,GetNumSubgroupMembers()) do safe("Soulstone",A.recoverSoulstone,"party"..i) end
        end
    end
    if A.bookDirty and not A.busy() then A.bookDirty=false safe("Spells",A.book) end
    if A.reactive and A.reactive.dirty and not A.busy() then safe("Reactive actions setup",A.reactiveBook) end
    inventory()
    safe("Supplies",A.reagents)
    A.buffs()
    safe("Level",A.levelling)
end
local function fast()
    A.combo()
    safe("Resources",A.power)
    safe("Casting",A.casting)
end
function A.update()
    if not ready then return end
    safe("Duo",A.social)
    safe("Bear",A.bearWatch)
    safe("Talents",A.checkTalents)
    slow() fast() safe("Timers",A.track)
    if A.reactiveUpdate then safe("Reactive actions",A.reactiveUpdate) end
end
local a,b,c,tick=0,0,0,0
driver:SetScript("OnUpdate",function(_,elapsed)
    if not ready then return end
    a,b,c=a+elapsed,b+elapsed,c+elapsed
    tick=tick+elapsed
    if tick>=.28 then tick=0 safe("Timers",A.track) if A.reactiveUpdate then safe("Reactive actions",A.reactiveUpdate) end end
    if a>=.16 then
        if A.forecastCasting() then safe("Resources",A.power) end
        a=0
        if A.frames.combo:IsShown() or A.good(UnitExists("target")) then A.combo() end
    end
    if b>=.45 then
        b=0
        local mode=A.pvp
        safe("Duo",A.social)
        safe("Bear",A.bearWatch)
        safe("Talents",A.checkTalents)
        if mode~=A.pvp then dirty=true end
        safe("Casting",A.casting)
    end
    if c>=1 or (dirty and c>=.10) then
        c=0 dirty=false
        slow()
        safe("Resources",A.power)
    end
end)
driver:SetScript("OnEvent",function(_,e,u,castGUID,spellID)
    if e=="PLAYER_ENTERING_WORLD" or (ready and A.good(u)=="player" and e:find("^UNIT_SPELLCAST")) then
        A.forecastEvent(e,castGUID,spellID)
    end
    if e=="PLAYER_LOGIN" then
        A.init() A.bookDirty=true A.stoneDirty=true
        A.bagDirty=true
        A.style()
        A.resetXP()
        ready=true
        SLASH_DUOHUD1="/duohud"
        SLASH_DUOHUD2="/duobuff"
        SLASH_DUOHUD3="/feralduo"
        SlashCmdList.DUOHUD=A.command
        A.update()
    elseif not ready then return
    elseif e=="UPDATE_BINDINGS" or e=="ACTIONBAR_SLOT_CHANGED" or e=="ACTIONBAR_PAGE_CHANGED" or e=="UPDATE_BONUS_ACTIONBAR" then
        A.invalidateActionHints()
    elseif e=="START_AUTOREPEAT_SPELL" or e=="STOP_AUTOREPEAT_SPELL" then
        A.wandRepeat(e=="START_AUTOREPEAT_SPELL")
    elseif e=="BAG_UPDATE_COOLDOWN" or e=="SPELL_UPDATE_COOLDOWN" or e=="SPELL_UPDATE_CHARGES" then
        if e=="SPELL_UPDATE_COOLDOWN" then safe("Cooldown event",A.cooldownEvent) end
        tick=math.max(tick,.20)
    elseif e=="CHAT_MSG_COMBAT_XP_GAIN" then
        safe("Rested",A.restMessage,u)
    elseif e=="SPELLS_CHANGED" or e=="UNIT_PET" or e=="PET_BAR_UPDATE" or e=="PLAYER_TALENT_UPDATE" or e=="UPDATE_SHAPESHIFT_FORM" then
        A.bookDirty=true dirty=true fast()
    elseif e=="MERCHANT_SHOW" then
        safe("Spells",A.book) safe("Supplies",A.reagents)
    elseif e=="UNIT_SPELLCAST_SUCCEEDED" then
        if A.good(u)=="player" then safe("Cast timer",A.castDone,spellID) safe("Resources",A.power) end
    elseif e=="NAME_PLATE_UNIT_ADDED" then
        if A.safe(u) and u then A.plates[u]=true end
    elseif e=="NAME_PLATE_UNIT_REMOVED" then
        if A.safe(u) and u then A.plates[u]=nil A.forgetPlate(u) end
    elseif e=="PLAYER_ENTERING_WORLD" then
        if A.clearPartyBuffHistory then A.clearPartyBuffHistory() end
        A.wandRepeat(false) A.clearDots() A.stoneDirty=true A.bookDirty=true A.plates={} A.untilTime=0 A.bagDirty=true A.update()
    elseif e=="PLAYER_REGEN_DISABLED" then
        A.combatEvent=true
        if A.demo or A.edit then A.editMode("off")
        else A.panel:Hide() A.update() end
    elseif e=="PLAYER_REGEN_ENABLED" then
        A.combatEvent=false
        A.bookDirty=true A.bagDirty=true A.update()
    elseif e=="PLAYER_XP_UPDATE" then
        A.gain() dirty=true
    elseif e=="PLAYER_LEVEL_UP" or e=="BAG_UPDATE_DELAYED" or e=="PLAYER_EQUIPMENT_CHANGED" or e=="UNIT_INVENTORY_CHANGED" or e=="GET_ITEM_INFO_RECEIVED" or e=="ITEM_DATA_LOAD_RESULT" then
        if A.reactive then A.reactive.dirty=true end
        A.stoneDirty=true A.rounds=0 A.bagDirty=true bagAt=GetTime()+.2 dirty=true
    elseif e=="LOSS_OF_CONTROL_ADDED" or e=="LOSS_OF_CONTROL_UPDATE" then
        if A.reactiveUpdate then safe("Reactive actions",A.reactiveUpdate) end
    elseif e=="UNIT_AURA" then
        if A.class=="WARLOCK" and A.good(u) and (u=="player" or u:find("^party")) then
            safe("Soulstone",A.recoverSoulstone,u)
        end
        if A.good(u)=="player" then
            A.invalidateShieldAuras()
            safe("Absorbs",A.absorbs)
            if not A.busy() then dirty=true end
        elseif A.safe(u) and u and u:match("^party[1-4]$") then
            if A.notePartyBuffAura then safe("Party buff aura",A.notePartyBuffAura,u,castGUID) end
            b=math.max(b,.45)
        end
    elseif e=="GROUP_ROSTER_UPDATE" then
        safe("Party identity",A.refreshPartyIdentities)
        if A.reactive then A.reactive.dirty=true end
        safe("Duo",A.social) dirty=true b=0
    elseif e=="UNIT_ABSORB_AMOUNT_CHANGED" then
        if A.good(u)=="player" then safe("Absorbs",A.absorbs) end
    elseif e=="UNIT_POWER_FREQUENT" or e=="UNIT_POWER_UPDATE" or e=="UNIT_MAXPOWER" or e=="UNIT_DISPLAYPOWER" then
        if A.safe(u) and u=="player" then A.combo() safe("Resources",A.power)
        elseif A.safe(u) and type(u)=="string" and u:match("^party[1-4]$") then b=math.max(b,.24) end
    elseif e=="UNIT_HEALTH" or e=="UNIT_MAXHEALTH" or e=="UNIT_HEAL_PREDICTION" then
        if A.good(u)=="player" then safe("Resources",A.power)
        elseif A.safe(u) and u and u:find("^party") then
            if e=="UNIT_HEAL_PREDICTION" then safe("Party prediction",A.partyForecast,u)
            else b=math.max(b,.24) end
        end
    elseif e=="UNIT_TARGET" then
        b=math.max(b,.30)
    elseif e:find("^UNIT_SPELLCAST") then
        if A.good(u)=="player" then safe("Resources",A.power) elseif A.good(u)=="target" then safe("Casting",A.casting) end
    elseif e=="COMBO_TARGET_CHANGED" then A.combo()
    elseif e=="PLAYER_TARGET_CHANGED" then
        A.forgetTarget()
        safe("Duo",A.social) fast() dirty=true
    else
        dirty=true fast() b=1
    end
end)
for _,e in ipairs({"PLAYER_LOGIN","UPDATE_BINDINGS","ACTIONBAR_SLOT_CHANGED","ACTIONBAR_PAGE_CHANGED","UPDATE_BONUS_ACTIONBAR","START_AUTOREPEAT_SPELL","STOP_AUTOREPEAT_SPELL","BAG_UPDATE_COOLDOWN","SPELL_UPDATE_COOLDOWN","SPELL_UPDATE_CHARGES","CHAT_MSG_COMBAT_XP_GAIN","UNIT_SPELLCAST_SUCCEEDED","SPELLS_CHANGED","MERCHANT_SHOW","PLAYER_TALENT_UPDATE","PLAYER_ENTERING_WORLD","PLAYER_TARGET_CHANGED","GROUP_ROSTER_UPDATE",
    "UNIT_PET","PET_BAR_UPDATE","UNIT_TARGET","UNIT_HEAL_PREDICTION","UNIT_ABSORB_AMOUNT_CHANGED","UNIT_HEALTH","UNIT_MAXHEALTH","UNIT_POWER_UPDATE","UNIT_POWER_FREQUENT","UNIT_MAXPOWER",
    "UNIT_DISPLAYPOWER","COMBO_TARGET_CHANGED","UPDATE_SHAPESHIFT_FORM","NAME_PLATE_UNIT_ADDED",
    "NAME_PLATE_UNIT_REMOVED","BAG_UPDATE_DELAYED","PLAYER_EQUIPMENT_CHANGED","UNIT_INVENTORY_CHANGED",
    "PLAYER_XP_UPDATE","PLAYER_LEVEL_UP","UNIT_AURA","PLAYER_DEAD","PLAYER_ALIVE","PLAYER_UNGHOST",
    "PLAYER_REGEN_DISABLED","PLAYER_REGEN_ENABLED","LOSS_OF_CONTROL_ADDED","LOSS_OF_CONTROL_UPDATE","GET_ITEM_INFO_RECEIVED","ITEM_DATA_LOAD_RESULT","UNIT_SPELLCAST_START","UNIT_SPELLCAST_DELAYED","UNIT_SPELLCAST_STOP",
    "UNIT_SPELLCAST_CHANNEL_START","UNIT_SPELLCAST_CHANNEL_STOP","UNIT_SPELLCAST_FAILED","UNIT_SPELLCAST_INTERRUPTED"}) do
    pcall(driver.RegisterEvent,driver,e)
end
