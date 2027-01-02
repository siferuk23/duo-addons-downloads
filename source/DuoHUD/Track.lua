local EnemyAuras=(DuoAuras and DuoAuras.enemy) or DuoDots
local _,A=...
if not A.active then return end
local stock=A.module("supply",24,24,"Reagents")
local cd=A.module("cool",130,30,"Cooldowns")
local fallback=A.module("dots",200,64,"Bleed timers")
local more=A.label(fallback,10,"BOTTOM",0,0)
local cooldownsByClass={
 WARLOCK={"Death Coil","Howl of Terror","Shadow Ward","Amplify Curse","Demonic Sacrifice","Fel Domination","Soul Fire","Conflagrate","Shadowburn","Inferno","Ritual of Doom","Create Soulstone","Create Healthstone","Soul Link"},
 HUNTER={"Disengage","Feign Death","Rapid Fire","Bestial Wrath","Intimidation","Deterrence","Scatter Shot","Wyvern Sting","Aimed Shot","Multi-Shot","Concussive Shot","Arcane Shot","Black Arrow","Freezing Trap","Frost Trap","Explosive Trap","Immolation Trap","Flare","Tranquilizing Shot"},
 MAGE={"Blink","Counterspell","Frost Nova","Ice Block","Ice Barrier","Cold Snap","Evocation","Presence of Mind","Arcane Power","Combustion","Fire Blast","Cone of Cold","Blast Wave","Fire Ward","Frost Ward"},
 PRIEST={"Fade","Psychic Scream","Desperate Prayer","Fear Ward","Power Infusion","Silence","Inner Focus","Mind Blast","Devouring Plague","Shadow Word: Death","Chastise","Elune's Grace","Lightwell","Penance","Power Word: Shield"},
 PALADIN={"Divine Shield","Divine Protection","Divine Intervention","Hammer of Justice","Blessing of Protection","Blessing of Freedom","Blessing of Sacrifice","Lay on Hands","Holy Shock","Divine Favor","Holy Shield","Judgement","Consecration","Exorcism","Hammer of Wrath","Holy Wrath","Repentance","Hammer of the Righteous","Holy Strike"},
 WARRIOR={"Charge","Intercept","Shield Bash","Pummel","Taunt","Challenging Shout","Intimidating Shout","Disarm","Berserker Rage","Bloodrage","Retaliation","Shield Wall","Recklessness","Last Stand","Shield Block","Concussion Blow","Whirlwind","Mortal Strike","Bloodthirst","Shield Slam","Sweeping Strikes","Death Wish","Mocking Blow"},
 SHAMAN={"Earth Shock","Flame Shock","Frost Shock","Grounding Totem","Earthbind Totem","Stoneclaw Totem","Fire Nova","Chain Lightning","Stormstrike","Elemental Mastery","Nature's Swiftness","Mana Tide Totem","Reincarnation","Astral Recall","Totemic Recall"},
}
A.cdList=cooldownsByClass[A.class] or A.druid and {"Dash","Bash","Tiger's Fury","Growl","Feral Charge","Barkskin","Frenzied Regeneration","Challenging Roar","Innervate","Rebirth","Nature's Swiftness","Nature's Grasp","Berserk","Shifting Power","Enrage","Prowl","Swiftmend","Tranquility","Primal Bite"} or {"Sprint","Evasion","Kick","Vanish","Blind","Gouge","Adrenaline Rush","Preparation","Blade Flurry","Cold Blood","Stealth"}
local resources=A.druid and {
    {"Rebirth",{20484,20739,20742,20747,20748},{17034,17035,17036,17037,17038},{"Maple Seed","Stranglethorn Seed","Ashwood Seed","Hornbeam Seed","Ironwood Seed"}},
    {"Gift of the Wild",{21849,21850},{17021,17026},{"Wild Berries","Wild Thornroot"}}
} or A.rogue and {{"Vanish",{1856,1857},{5140,5140},{"Flash Powder","Flash Powder"}},{"Blind",{2094},{5530},{"Blinding Powder"}}} or {}
local function trained(id)
    local api=C_SpellBook or {}
    for _,key in ipairs({"IsSpellKnownOrInSpellBook","IsSpellKnown"}) do
        if type(api[key])=="function" then
            local ok,v=pcall(api[key],id)
            if ok and A.good(v) then return true end
        end
    end
    for _,key in ipairs({"IsPlayerSpell","IsSpellKnown"}) do
        local f=_G[key]
        if type(f)=="function" then
            local ok,v=pcall(f,id)
            if ok and A.good(v) then return true end
        end
    end
    return false
end
A.trained=trained
local function info(n)
    if C_Spell and C_Spell.GetSpellInfo then return A.good(C_Spell.GetSpellInfo(n)) end
end
local watch={}
local attacks={"Claw","Shred","Rake","Rip","Ferocious Bite","Ravage","Pounce","Mangle (Cat)","Swipe (Cat)","Tiger's Fury","Cower"}
function A.book()
    if A.busy() then return end
    A.call("Cooldown spellbook",A.cooldownBook)
    A.call("Party buff spellbook",A.partyBuffBook)
    A.call("Party dispel spellbook",A.dispelBook)
    watch={}
    for _,v in ipairs(resources) do
        for rank=#v[2],1,-1 do
            if trained(v[2][rank]) then
                watch[#watch+1]={name=v[4][rank],id=v[3][rank],spell=v[1],rank=rank}
                break
            end
        end
    end
    if A.druid and A.db.review and C_Spell and C_Spell.GetSpellPowerCost and A.form()==1 then
        local out={}
        for _,n in ipairs(attacks) do
            local spell=info(n)
            if spell and trained(spell.spellID) then
                local ok,values=pcall(C_Spell.GetSpellPowerCost,spell.spellID)
                if ok and A.good(values) then
                    for _,c in ipairs(values) do
                        if A.good(c.type)==3 and A.good(c.cost) and c.cost>0 then
                            out[#out+1]=n.."="..c.cost
                            break
                        end
                    end
                end
            end
        end
        if #out>0 then A.db.catCosts="FD4|"..table.concat(out,"|").."|" end
    end
end
local fear={Fear=1,["Psychic Scream"]=1,["Howl of Terror"]=1,["Intimidating Shout"]=1,["Death Coil"]=1,["Scare Beast"]=1}
local stun={Bash=1,Pounce=1,["Cheap Shot"]=1,["Kidney Shot"]=1,["Hammer of Justice"]=1,Intercept=1,["War Stomp"]=1,["Concussion Blow"]=1,["Charge Stun"]=1,Blackout=1,["Impact"]=1,["Intimidation"]=1}
local otherCC={
    ["Polymorph"]="SHEEP",["Polymorph: Pig"]="POLYMORPH",["Polymorph: Turtle"]="POLYMORPH",
    Sap="SAPPED",Blind="BLINDED",Gouge="GOUGED",Hibernate="ASLEEP",Sleep="ASLEEP",
    Seduction="CHARMED",["Mind Control"]="CONTROLLED",["Freezing Trap Effect"]="FROZEN",
    ["Freezing Trap"]="FROZEN",["Frost Nova"]="ROOTED",["Entangling Roots"]="ROOTED",
    ["Improved Hamstring"]="ROOTED",["Improved Wing Clip"]="ROOTED",["Frostbite"]="ROOTED",
    ["Wyvern Sting"]="ASLEEP",["Repentance"]="INCAP",["Scatter Shot"]="DISORIENTED",
    ["Silence"]="SILENCED",["Improved Counterspell"]="SILENCED",["Spell Lock"]="SILENCED",
    ["Intimidating Shout"]="FEARED",["Howl of Terror"]="FEARED",["Reckless Charge"]="STUNNED",
    ["Concussion Blow"]="STUNNED",["Revenge Stun"]="STUNNED",["Intercept Stun"]="STUNNED",
    ["Seal of Justice Stun"]="STUNNED",["Iron Grenade"]="STUNNED",["Thorium Grenade"]="STUNNED",
    ["Pyroclasm"]="STUNNED",["War Stomp"]="STUNNED",["Feral Charge Effect"]="ROOTED"
}
-- Only advertise a dispel the current character has actually learned.
-- The engine's HARMFUL|RAID filter is the additional confirmation for
-- private combat auras; never use RAID_PLAYER_DISPELLABLE (any raid member).
local dispelSpells={
 DRUID={Curse={{"Remove Curse",2782}},Poison={{"Abolish Poison",2893},{"Cure Poison",8946}}},
 MAGE={Curse={{"Remove Lesser Curse",475},{"Remove Curse",475}}},
 PRIEST={Magic={{"Dispel Magic",527,988}},Disease={{"Abolish Disease",552},{"Cure Disease",528}}},
 PALADIN={Magic={{"Cleanse",4987}},Poison={{"Cleanse",4987},{"Purify",1152}},Disease={{"Cleanse",4987},{"Purify",1152}}},
 SHAMAN={Poison={{"Cure Poison",526}},Disease={{"Cure Disease",2870}},Curse={{"Cleanse Spirit",51886}}},
}
local dispels
local dispelText={Curse="DECURSE",Poison="DEPOISON",Magic="DISPEL",Disease="CURE DISEASE"}
local function knownDispel(spell)
    local highest
    for _,entry in ipairs(A.cdKnown or {}) do
        if entry.name==spell[1] and type(entry.id)=="number" and (not highest or entry.id>highest) then highest=entry.id end
    end
    if highest then return highest end
    if C_Spell and C_Spell.GetSpellInfo then
        local ok,d=pcall(C_Spell.GetSpellInfo,spell[1])
        if ok and A.safe(d) and type(d)=="table" and A.good(d.spellID) and A.trained(d.spellID) then return d.spellID end
    end
    for i=#spell,2,-1 do if A.trained(spell[i]) then return spell[i] end end
end
-- Shared, conservative cooldown status. An active but private duration has
-- no readable numeric countdown. A native duration object may supply one.
function A.spellCooldownRemaining(id)
    if not id or not C_Spell or not C_Spell.GetSpellCooldown then return end
    local ok,d=pcall(C_Spell.GetSpellCooldown,id)
    if not ok or not A.safe(d) or type(d)~="table" or A.good(d.isEnabled)==false then return end
    if A.good(d.isActive)==false then return 0 end
    local st,du=A.good(d.startTime),A.good(d.duration)
    if type(st)=="number" and type(du)=="number" then return math.max(0,st+du-GetTime()) end
    if C_Spell.GetSpellCooldownDuration then
        local success,o=pcall(C_Spell.GetSpellCooldownDuration,id,false)
        if success and A.safe(o) and o then
            local got,left=pcall(function() return o:GetRemainingDuration() end)
            if got and A.safe(left) and type(left)=="number" then return math.max(0,left) end
            local zero,z=pcall(function() return o:IsZero() end)
            if zero and A.safe(z) and z==true then return 0 end
            if zero and A.safe(z) and z==false then return nil,true end
        end
    end
    if A.good(d.isActive)==true then return nil,true end
end
function A.cooldownText(seconds,active)
    if type(seconds)=="number" and seconds>0 then return "CD "..math.ceil(seconds).."s" end
    if active then return "CD —" end
end
function A.dispelBook()
    dispels={} A.dispelNames={}
    for kind,spells in pairs(dispelSpells[A.class] or {}) do
        for _,spell in ipairs(spells) do
            local id=knownDispel(spell)
            if id then dispels[kind]=id A.dispelNames[kind]=spell[1] break end
        end
    end
    -- Felhunter's friendly Devour Magic is an active pet spell, not a
    -- permanently available class dispel. Check the actual pet bar.
    if A.class=="WARLOCK" and GetPetActionInfo and A.good(UnitExists("pet")) then
        for i=1,NUM_PET_ACTION_SLOTS or 10 do
            local ok,n=pcall(GetPetActionInfo,i)
            if ok and A.good(n)=="Devour Magic" then dispels.Magic=19505 A.dispelNames.Magic="Devour Magic" break end
        end
    end
end
function A.dispelKinds()
    if not dispels then A.dispelBook() end
    if A.class=="WARLOCK" and not A.good(UnitExists("pet")) then return {} end
    return dispels
end
function A.dispelCooldown(kind)
    local id=kind and A.dispelKinds()[kind]
    if not id then return end
    return A.cooldownText(A.spellCooldownRemaining(id))
end
local function ccLabel(n)
    if not n then return end
    if stun[n] then return "STUNNED" end
    if fear[n] then return "FEARED" end
    if n:find("^Polymorph") then return "POLYMORPH" end
    if n=="Blind Poison" then return "BLINDED" end
    if n=="Cyclone" or n=="Banish" then return "INCAP" end
    if n=="Disarm" or n=="Riposte" then return "DISARMED" end
    return otherCC[n]
end
local function removable(a)
    return not (A.safe(a.canActivePlayerDispel) and a.canActivePlayerDispel==false)
end
local function scan(u,filter,fn)
    local api=C_UnitAuras and (C_UnitAuras.GetAuraDataByIndex or C_UnitAuras.GetDebuffDataByIndex)
    if not api then return false end
    for i=1,64 do
        local ok,v=pcall(api,u,i,filter)
        if not ok or not A.safe(v) then return false end
        if not v then return true end
        if type(v)=="table" then
            local got,name,kind=pcall(function() return A.good(v.name),A.good(v.dispelName) end)
            if not got then name,kind=nil,nil end
            -- A client that ignores an aura-filter suffix can return
            -- helpful effects here. Do not classify them as debuffs.
            local harmful,helpful=v.isHarmful,v.isHelpful
            if not (A.safe(harmful) and harmful==false) and not (A.safe(helpful) and helpful==true) then
                local expires=A.good(v.expirationTime)
                if type(expires)~="number" or expires==0 or expires>GetTime() then
                    if name=="Poisoned Shot" and (not kind or kind=="") then kind="Poison" end
                    fn(type(name)=="string" and name or nil,type(kind)=="string" and kind or nil,v)
                end
            end
        end
    end
    return true
end
-- Persistent dispel coverage is a property of the recipient, not the
-- caster's class. A cast, cooldown, totem summon or another party member's
-- buff is not evidence that this particular unit is being cleansed.
local periodicNames={
    ["Abolish Poison"]={Poison=true},
    ["Abolish Disease"]={Disease=true},
}
local periodicIDs={
    [2893]=periodicNames["Abolish Poison"],
    [14253]=periodicNames["Abolish Poison"], -- item-use version
    [552]=periodicNames["Abolish Disease"],
    [11359]={Magic=true,Curse=true,Poison=true,Disease=true}, -- Restorative Potion: "Restoration"
}
function A.dispelCoverage(u)
    local covered={}
    local api=C_UnitAuras
    if not api then return covered end
    local function check(a)
        if not A.safe(a) or type(a)~="table" then return end
        if A.good(a.isHarmful)==true or (A.safe(a.isHelpful) and a.isHelpful==false) then return end
        local expires=A.good(a.expirationTime)
        if type(expires)=="number" and expires>0 and expires<=GetTime() then return end
        local id,name=A.good(a.spellId),A.good(a.name)
        local active=type(id)=="number" and periodicIDs[id] or nil
        if not active and type(name)=="string" then active=periodicNames[name] end
        -- "Restoration" alone is ambiguous: require its exact spell ID.
        if active then for kind in pairs(active) do covered[kind]=true end end
    end
    -- All matching buffs matter, regardless of who cast them.
    if api.GetAuraDataByIndex then
        for i=1,64 do
            local ok,a=pcall(api.GetAuraDataByIndex,u,i,"HELPFUL")
            if not ok or not A.safe(a) or not a then break end
            check(a)
        end
    end
    -- Use documented exact lookup when enumeration is incomplete. Secret
    -- or inaccessible results never count as confirmed coverage.
    if api.GetAuraDataBySpellName then
        for _,name in ipairs({"Abolish Poison","Abolish Disease","Restoration"}) do
            local applicable=periodicNames[name]
            if not applicable or not covered[next(applicable)] then
                local ok,a=pcall(api.GetAuraDataBySpellName,u,name,"HELPFUL")
                if ok then check(a) end
            end
        end
    end
    if u=="player" and api.GetPlayerAuraBySpellID and not (covered.Magic and covered.Curse and covered.Poison and covered.Disease) then
        for _,id in ipairs({2893,14253,552,11359}) do
            local ok,a=pcall(api.GetPlayerAuraBySpellID,id)
            if ok then check(a) end
        end
    end
    return covered
end
-- LossOfControl is class-agnostic, including NPC and new spell variants.
-- Names from actual auras are preferred over generic effect categories.
local locLabels={
    STUN="STUNNED",STUN_MECHANIC="STUNNED",STUNNED="STUNNED",FEAR="FEARED",FEAR_MECHANIC="FEARED",FEARED="FEARED",
    CHARM="CHARMED",SLEEP="ASLEEP",ROOT="ROOTED",ROOT_MECHANIC="ROOTED",ROOTED="ROOTED",SNARE="SNARED",
    SILENCE="SILENCED",PACIFYSILENCE="SILENCED",HORROR="HORROR",CONFUSE="DISORIENTED",DISORIENT="DISORIENTED",
    INCAPACITATE="INCAP",POLYMORPH="POLYMORPH",SAP="SAPPED",BLIND="BLINDED",FREEZE="FROZEN",
    CYCLONE="INCAP",BANISH="INCAP",POSSESS="CONTROLLED",DISARM="DISARMED",PACIFY="PACIFIED",SCHOOL_INTERRUPT="INTERRUPTED",
    INTERRUPT="INTERRUPTED",DAZE="DAZED",SILENCED="SILENCED",SNARED="SNARED",KNOCKOUT="INCAP",
}
local softCC={ROOTED=true,SNARED=true,DISARMED=true,PACIFIED=true,DAZED=true,INTERRUPTED=true}
local function number(v)
    return A.safe(v) and type(v)=="number" and v==v and v>=0 and v<math.huge and v or nil
end
local function auraRemaining(u,v)
    local expires=number(v.expirationTime)
    if expires and expires>0 then return expires-GetTime() end
    local id=number(v.auraInstanceID)
    if id and C_UnitAuras and C_UnitAuras.GetAuraDuration then
        local ok,o=pcall(C_UnitAuras.GetAuraDuration,u,id)
        if ok and A.safe(o) and o then
            local got,remaining=pcall(function() return o:GetRemainingDuration() end)
            if got then
                if not A.safe(remaining) then return nil,remaining end
                return number(remaining)
            end
        end
    end
end
local function nativeCC(u,consider)
    local api=C_LossOfControl
    if not api or not api.GetActiveLossOfControlDataCountByUnit or not api.GetActiveLossOfControlDataByUnit then return end
    local ok,n=pcall(api.GetActiveLossOfControlDataCountByUnit,u)
    n=ok and number(n) or nil
    for i=1,math.min(20,n or 0) do
        local got,v=pcall(api.GetActiveLossOfControlDataByUnit,u,i)
        if got and A.safe(v) and type(v)=="table" then
            local typ=A.good(v.locType)
            local label=type(typ)=="string" and locLabels[typ] or nil
            local left=number(v.timeRemaining)
            if not left then
                local st,du=number(v.startTime),number(v.duration)
                if st and du and du>0 then left=st+du-GetTime() end
            end
            local name=A.good(v.displayText)
            local id=number(v.spellID)
            if id and C_Spell and C_Spell.GetSpellInfo then
                local success,info=pcall(C_Spell.GetSpellInfo,id)
                if success and A.safe(info) and type(info)=="table" and type(A.good(info.name))=="string" then name=info.name end
            end
            if type(name)~="string" or name=="" then name=nil end
            -- Only pass private fields to the game's FontString setters.
            -- Never compare, concatenate, or calculate with them.
            local rawText,rawTime
            if not A.safe(v.displayText) then rawText=v.displayText end
            if not A.safe(v.timeRemaining) then rawTime=v.timeRemaining end
            consider(label or "CC",name,left,id,rawText,rawTime)
        elseif got then consider("CC",nil,nil,nil) end
    end
end
function A.effects(u)
    local control,actionable,fallback,any=nil,{},{},false
    local ccInfo
    local cc,onDispel=A.enabled("cc"),A.enabled("dispel")
    local kinds=A.dispelKinds()
    local covered=onDispel and next(kinds) and A.dispelCoverage(u) or {}
    local hasCovered=false
    for k in pairs(kinds) do if covered[k] then hasCovered=true end end
    local function action(kind)
        if kind and kinds[kind] and not covered[kind] then actionable[kind]=true end
    end
    local function consider(label,name,left,id,rawText,rawTime)
        if not label or (left and left<=0) then return end
        local priority=label=="CC" and 0 or softCC[label] and 1 or 2
        if ccInfo and ((id and ccInfo.id and id==ccInfo.id) or label==ccInfo.label and not (id and ccInfo.id and id~=ccInfo.id)) then
            -- The native API can supply a live timer for an aura whose name
            -- is readable but whose expiration was not exposed.
            if not ccInfo.remaining and left then ccInfo.remaining=left end
            if not ccInfo.name and name then ccInfo.name=name end
            if not A.safe(rawText) then ccInfo.rawText=rawText end
            if not A.safe(rawTime) then ccInfo.rawTime=rawTime end
            return
        end
        if not ccInfo or priority>ccInfo.priority or
            (priority==ccInfo.priority and not ccInfo.name and name) or
            (priority==ccInfo.priority and left and ccInfo.remaining and left>ccInfo.remaining) then
            ccInfo={label=label,name=name,remaining=left,id=id,priority=priority,rawText=rawText,rawTime=rawTime}
            control=label
        end
    end
    local function auraCC(n,_,v,filtered,fighting)
        local label=ccLabel(n)
        if not label and (A.good(v.isCrowdControl)==true or (filtered and not n and fighting)) then label="CC" end
        if label then
            local left,rawTime=auraRemaining(u,v)
            local rawText
            if not A.safe(v.name) then rawText=v.name end
            consider(label,n,left,number(v.spellId),rawText,rawTime)
        end
    end
    -- Classic names provide detail where readable. A failed or secret
    -- entry never prevents the independent engine-filtered queries.
    scan(u,"HARMFUL",function(n,t,v)
        if cc then auraCC(n,t,v,false,false) end
        if onDispel and removable(v) and t and kinds[t] and not covered[t] then fallback[t]=true end
    end)
    local f=AuraUtil and AuraUtil.AuraFilters
    local fighting=A.busy()
    if UnitAffectingCombat then
        local ok,v=pcall(UnitAffectingCombat,u)
        if ok and A.safe(v) and v==false then fighting=false end
    end
    if cc and f and f.CrowdControl then
        -- The Forever filter has returned unrelated, readable effects.
        -- Trust known names, or an explicit CC flag; an unknown readable
        -- aura is not proof of crowd control. Secret generic CC is limited
        -- to combat, where the native filter can supply additional evidence.
        scan(u,"HARMFUL|"..f.CrowdControl,function(n,_,v)
            auraCC(n,nil,v,true,fighting)
        end)
    end
    if cc then nativeCC(u,consider) end
    -- The personal filter can be empty during a cooldown or in animal form.
    if onDispel and next(kinds) and f and f.Raid then
        scan(u,"HARMFUL|"..f.Raid,function(n,t,v)
            if not removable(v) then return end
            if t then action(t)
            -- If a covered type exists, an untyped secret effect could be
            -- exactly that one. Native type-filtered icons remain active
            -- for all uncovered kinds; do not duplicate a generic prompt.
            elseif not n and not hasCovered then any=true end
        end)
    end
    for kind in pairs(fallback) do actionable[kind]=true end
    local list,primary={},nil
    for _,kind in ipairs({"Magic","Curse","Poison","Disease"}) do
        if actionable[kind] then list[#list+1]=dispelText[kind] primary=primary or kind end
    end
    local label=list[1] or (any and "DISPEL" or nil)
    if #list>1 then label=label.." +"..(#list-1) end
    local cooldown=A.dispelCooldown(primary)
    if control and label then return control.."  "..label,control,label,primary,ccInfo,cooldown end
    return control or label,control,label,primary,ccInfo,cooldown
end
-- Confirm the CC and dispel on the same aura; do not assume that a
-- simultaneous ordinary poison explains a different crowd control.
function A.reactiveDebuffs(u)
    local out={control={},dispels={},harmful={}}
    local kinds=A.dispelKinds()
    local covered=next(kinds) and A.dispelCoverage(u) or {}
    local function check(n,t,v,filtered)
        local label=n=="Death Coil" and "HORROR" or n=="Blind Poison" and "BLINDED" or ccLabel(n)
        if label then out.control[label]=true end
        if label=="BLINDED" and t=="Poison" then out.poisonBlind=true end
        if t and not covered[t] and removable(v) then out.harmful[t]=n or t end
        if t and kinds[t] and not covered[t] and removable(v) then
            local old=out.dispels[t]
            if not old or (label and not old.cc) then out.dispels[t]={name=n,cc=label} end
        end
    end
    scan(u,"HARMFUL",function(n,t,v) check(n,t,v,false) end)
    local filters=AuraUtil and AuraUtil.AuraFilters
    if filters and filters.Raid then
        scan(u,"HARMFUL|"..filters.Raid,function(n,t,v) check(n,t,v,true) end)
    end
    return out
end

local function tile(parent)
    local f=A.box(parent,nil,24,24)
    local tex=f:CreateTexture(nil,"ARTWORK")
    tex:SetAllPoints()
    if tex.AddMaskTexture then
        pcall(function()
        local mask=f:CreateMaskTexture()
        mask:SetAllPoints(f) mask:SetTexture(A.path.."Disk.tga","CLAMPTOBLACKADDITIVE","CLAMPTOBLACKADDITIVE")
        tex:AddMaskTexture(mask) f.round=mask
        end)
    end
    f.img=tex
    f.time=A.label(f,11,"CENTER",0,0)
    f:Hide()
    return f
end
local supplyIcons={}
local function supplyTile(i)
    if supplyIcons[i] then return supplyIcons[i] end
    local b=tile(stock)
    b.img:SetTexCoord(.05,.95,.05,.95)
    b.border=b:CreateTexture(nil,"OVERLAY")
    b.border:SetAllPoints(b) b.border:SetTexture(A.path.."Rim.tga")
    b.time:ClearAllPoints()
    b.time:SetPoint("BOTTOMRIGHT",b,"BOTTOMRIGHT",2,-1)
    b:SetScript("OnEnter",function(self)
        if A.edit then return end
        GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
        GameTooltip:SetText(self.info.name,1,.86,.55)
        GameTooltip:AddLine(self.info.spell.."  •  Rank "..self.info.rank,.8,.91,1)
        GameTooltip:AddLine("In bags   "..self.quantity,1,1,1)
        GameTooltip:AddLine("Buy "..math.max(1,A.db.low+1-self.quantity).." to clear this warning.",.58,1,.83)
        GameTooltip:Show()
    end)
    local function leave(self)
        if GameTooltip and GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end
    b:SetScript("OnLeave",leave) b:SetScript("OnHide",leave)
    supplyIcons[i]=b
    return b
end
function A.reagents(force)
    if not force and (not A.enabled("reagents") or (not A.demo and (A.busy() or A.quiet()))) then stock:Hide() return end
    local list={}
    local function push(v,count)
        list[#list+1]={v,count}
    end
    if A.demo and A.pointsClass and not force then
        push(A.druid and {name="Stranglethorn Seed",spell="Rebirth",id=17035,rank=2} or
            {name="Flash Powder",spell="Vanish",id=5140,rank=1},0)
    else
        for _,v in ipairs(watch) do
            local count=A.good(C_Item.GetItemCount(v.id,false,false))
            if count and (force or count<=A.db.low) then push(v,count) end
        end
    end
    if force then
        local t={}
        for _,pair in ipairs(list) do
            local v,count=pair[1],pair[2]
            t[#t+1]=v.name.."  "..count.." left   ("..v.spell.." "..v.rank..")"
        end
        A.message(#t>0 and table.concat(t,"   /   ") or "No supported reagent spells learned.") return
    end
    local size=math.min(26,A.db.buffSize)
    stock:SetSize(math.max(24,#list*(size+5)),size+4)
    for i,pair in ipairs(list) do
        local b=supplyTile(i)
        local v,count=pair[1],pair[2]
        b.info=v b.quantity=count
        b:SetSize(size,size)
        b:ClearAllPoints()
        b:SetPoint("CENTER",stock,"CENTER",(i-(#list+1)/2)*(size+5),0)
        b.img:SetTexture((C_Item.GetItemIconByID and C_Item.GetItemIconByID(v.id)) or select(10,C_Item.GetItemInfo(v.id)) or 134400)
        b.border:SetVertexColor(1,count==0 and .27 or .76,.14)
        b.time:SetText(count)
        b:EnableMouse(not A.edit)
        -- Keep the reagent tooltip, but never intercept camera clicks.
        if b.SetMouseClickEnabled then b:SetMouseClickEnabled(false)
        else b:EnableMouse(false) end
        b:Show()
    end
    for i=#list+1,#supplyIcons do supplyIcons[i]:Hide() end
    stock:SetShown(#list>0)
end
local buttons={}
local function fmt(t) return t>=60 and math.ceil(t/60).."m" or tostring(math.ceil(t)) end
local function cooldowns()
    if not A.enabled("cooldowns") or (not A.demo and A.quiet()) then A.cooldownSnapshot={} cd:Hide() return end
    local n,size=0,A.db.cdSize
    local function add(icon,left,dur,approx,name,names)
        local index=n+1
        local b=buttons[index]
        if not b then
            b=tile(cd) buttons[index]=b
            -- Identify the icon without stealing camera clicks. Clients
            -- without independent motion/click support stay click-through.
            b:EnableMouse(false)
            b:SetScript("OnEnter",function(self)
                if A.edit or A.demo or not self.cooldownName or not GameTooltip then return end
                GameTooltip:SetOwner(self,"ANCHOR_TOP")
                GameTooltip:SetText(self.cooldownNames and #self.cooldownNames>1 and "Shared cooldown display" or self.cooldownName)
                if self.cooldownNames and #self.cooldownNames>1 then
                    for _,n in ipairs(self.cooldownNames) do GameTooltip:AddLine(n,.78,.91,1) end
                end
                if self.cooldownLeft then GameTooltip:AddLine(math.ceil(self.cooldownLeft).." sec remaining",1,.79,.43) end
                GameTooltip:Show()
            end)
            local function leave(self) if GameTooltip and GameTooltip:IsOwned(self) then GameTooltip:Hide() end end
            b:SetScript("OnLeave",leave) b:SetScript("OnHide",leave)
        end
        if b.SetMouseMotionEnabled and b.SetMouseClickEnabled then
            b:SetMouseMotionEnabled(not A.edit and not A.demo) b:SetMouseClickEnabled(false)
        end
        b:SetSize(size,size) b.img:SetTexture(icon or 134400)
        b.time:SetTextColor(1,approx and .78 or 1,approx and .32 or 1)
        if left then b.time:SetText((approx and "~" or "")..fmt(left))
        else b.time:SetFormattedText("%.0f",dur:GetRemainingDuration()) end
        b.cooldownName=name b.cooldownNames=names b.cooldownLeft=left
        b:Show() n=index
    end
    if A.demo then
        local known=A.cdKnown or {}
        if #known>0 then
            for i=1,math.min(3,#known) do add(known[i].icon,10*i) end
        else add(134400,18) end
    else
        A.eachCooldown(add)
    end
    for i=n+1,#buttons do buttons[i]:Hide() end
    cd:SetSize(math.max(50,math.min(n,7)*(size+4)),math.max(1,math.ceil(n/7))*(size+4))
    for i=1,n do
        local row=math.floor((i-1)/7)
        local width=math.min(n-row*7,7)
        buttons[i]:ClearAllPoints()
        buttons[i]:SetPoint("TOP",cd,"TOP",((i-1)%7-(width-1)/2)*(size+4),-row*(size+4))
    end
    cd:SetShown(n>0 or A.edit)
end
local dots=not A.pointsClass and {} or A.druid and {{"Rake",9,"Ability_Druid_Disembowel"},{"Rip",12,"Ability_GhoulFrenzy"},{"Lacerate",15,"Ability_Druid_Lacerate"}} or {{"Rupture",8,"Ability_Rogue_Rupture"},{"Garrote",18,"Ability_Rogue_Garrote"}}
A.dotList=dots
-- Enemies share one movable panel. Unit tokens are only data sources.
local entries,rows={},{}
local serial=0
local function guid(u)
    if not UnitGUID then return end
    local ok,g=pcall(UnitGUID,u)
    if ok and A.safe(g) then return g end
end
local function record(key,name)
    if not entries[key] then
        serial=serial+1
        entries[key]={order=serial,key=key,name=name or "Enemy",effects={}}
    end
    local e=entries[key]
    e.name=name or e.name
    return e
end
function A.castDone(id)
    if A.good(id) then A.cooldownCast(id) end
end
function A.forgetTarget() entries.current=nil end
function A.forgetPlate(u) entries[u]=nil end
function A.clearDots()
    entries={} serial=0
    fallback:Hide()
end
local function scan(u,key,now,target)
    if not A.enemy(u) then
        if A.good(UnitIsDeadOrGhost(u)) then entries[key]=nil end
        return
    end
    local e=entries[key]
    for index,def in ipairs(dots) do
        if not A.db.hiddenDots[def[1]] then
            local ok,a=pcall(C_UnitAuras.GetAuraDataBySpellName,u,def[1],"HARMFUL|PLAYER")
            if ok and A.good(a) and A.good(a.expirationTime) and a.expirationTime>now
                and (A.good(a.isFromPlayerOrPlayerPet) or A.good(a.sourceUnit)=="player") then
                e=e or record(key,A.good(UnitName(u)))
                e.effects[index]={finish=a.expirationTime,icon=A.good(a.icon),count=A.good(a.applications)}
            elseif e and e.effects[index] and ok and A.safe(a) and not a then
                e.effects[index]=nil
            end
        end
    end
    if e then
        e.target=target or e.target or false
        e.seen=true
        e.name=A.good(UnitName(u)) or e.name
    end
end
local function newRow()
    local row=A.box(fallback,nil,204,32)
    local base=row:CreateTexture(nil,"BACKGROUND")
    base:SetAllPoints(row) base:SetTexture(A.path.."Card.tga")
    row.name=A.label(row,11,"LEFT",9,0,"LEFT")
    row.name:SetWordWrap(false)
    row.tiles={}
    return row
end
local function showRow(i,e,now,duplicate)
    local row=rows[i] or newRow()
    rows[i]=row
    local size=A.db.dotSize
    local height=math.max(29,size+7)
    local span=size+4
    local width=124+#dots*span
    row:SetSize(width,height)
    row:ClearAllPoints()
    row:SetPoint("TOP",fallback,"TOP",0,-(i-1)*(height+2))
    row.name:SetWidth(109)
    row.name:SetText((e.target and "> " or "")..(duplicate and "#"..e.order.." " or "")..e.name)
    if e.target then row.name:SetTextColor(1,.8,.34) else row.name:SetTextColor(.86,.94,1) end
    for j,def in ipairs(dots) do
        local value=e.effects[j]
        local b=row.tiles[j]
        if value then
            if not b then
                b=tile(row) row.tiles[j]=b
                b.stack=A.label(b,10,"BOTTOMRIGHT",2,-2)
            end
            b:SetSize(size,size) b:ClearAllPoints()
            b:SetPoint("RIGHT",row,"RIGHT",-7-(#dots-j)*span,0)
            b.img:SetTexture(value.icon or "Interface\\Icons\\"..def[3])
            b.time:SetText(math.ceil(value.finish-now))
            b.time:SetTextColor(1,1,1)
            b.stack:SetText(value.count and value.count>1 and value.count or "")
            b:Show()
        elseif b then b:Hide() end
    end
    row:Show()
end
function A.track()
    if not A.call("Cooldowns",cooldowns) then cd:Hide() end
    if not A.pointsClass or (EnemyAuras and (EnemyAuras.setHudMode or not A.demo)) or not A.enabled("bleeds") or (not A.demo and A.quiet()) then A.clearDots() return end
    local now=GetTime()
    local list,names={},{}
    if A.demo then
        list[1]={target=true,name="Current target",effects={{finish=now+6},{finish=now+11}}}
        list[2]={name="Second enemy",effects={[A.druid and 3 or 2]={finish=now+8}}}
    else
        for _,e in pairs(entries) do e.target=false e.seen=false e.effects={} end
        local target=guid("target")
        if target and entries.current then
            entries[target]=entries[target] or entries.current
            entries.current=nil
        end
        pcall(scan,"target",target or "current",now,true)
        for u in pairs(A.plates) do
            local key=guid(u)
            local same=(target and target==key) or A.good(UnitIsUnit("target",u))
            if not same then pcall(scan,u,key or u,now,false) end
        end
        for key,e in pairs(entries) do
            for j,v in pairs(e.effects) do
                if v.finish<=now or A.db.hiddenDots[dots[j][1]] or not e.seen then
                    e.effects[j]=nil
                end
            end
            if next(e.effects) then
                list[#list+1]=e
                names[e.name]=(names[e.name] or 0)+1
            else entries[key]=nil end
        end
        table.sort(list,function(a,b)
            if (not not a.target)~=(not not b.target) then return a.target end
            return a.order<b.order
        end)
    end
    local count=math.min(#list,A.db.dotRows)
    local extra=#list-count
    local step=math.max(29,A.db.dotSize+7)+2
    fallback:SetSize(124+#dots*(A.db.dotSize+4),math.max(1,count)*step+(extra>0 and 14 or 0))
    for i=1,count do
        local e=list[i]
        showRow(i,e,now,(names[e.name] or 0)>1)
    end
    for i=count+1,#rows do rows[i]:Hide() end
    more:SetText(extra>0 and "+"..extra.." more" or "")
    fallback:SetShown(count>0)
end
A.dotRows=rows

