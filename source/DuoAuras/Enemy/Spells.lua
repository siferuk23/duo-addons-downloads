-- Forever 1.60.1 class review, 28 Dec 2026.
-- Enemy timers use only live effects. The catalogue classifies damage.
local _,B=...
local M=B
if B.isAuraBundle then M=B.enemy if not M then return end end
local byClass={
    DRUID={Rake=9,Rip=12,Lacerate=15,Moonfire=12,["Insect Swarm"]=12,
        ["Pounce Bleed"]=18,["Entangling Roots"]=false,Hurricane=false,Sunfire=false},
    HUNTER={["Serpent Sting"]=15,["Black Arrow"]=false,["Immolation Trap"]=false,
        ["Immolation Trap Effect"]=false,["Explosive Trap"]=false,["Explosive Trap Effect"]=false,
        ["Explosive Shot"]=false,["Wyvern Sting"]=false,Lacerate=21,["Scorpid Poison"]=false,
        ["Savage Rend"]=false,["Lacerating Strikes"]=false,Web=false,Volley=false},
    MAGE={Fireball=8,Pyroblast=12,Ignite=false,["Frostfire Bolt"]=9,Flamestrike=false,
        Blizzard=false,["Living Bomb"]=false},
    PALADIN={Consecration=false,["Holy Vengeance"]=false,["Seal of Vengeance"]=false},
    PRIEST={["Shadow Word: Pain"]=18,["Devouring Plague"]=24,["Holy Fire"]=false,
        Starshards=false,["Vampiric Touch"]=false,["Mind Flay"]=false},
    ROGUE={Rupture=8,Garrote=18,["Deadly Poison"]=false,["Death Mark"]=false},
    SHAMAN={["Flame Shock"]=12,["Magma Totem"]=false},
    WARLOCK={Corruption=18,Immolate=15,["Bane of Agony"]=24,["Bane of Doom"]=60,
        ["Siphon Life"]=30,["Unstable Affliction"]=false,["Drain Life"]=false,["Drain Soul"]=false,
        Wrack=false,Shadowflame=false,["Rain of Fire"]=false,Hellfire=false,["Hellfire Effect"]=false},
    WARRIOR={Rend=9,["Deep Wounds"]=false}
}
-- Some legacy-client records are listed for live detection only. Their
-- existence in the data does not imply the spell is currently learnable.
local spells={}
for _,list in pairs(byClass) do
    for n,t in pairs(list) do if spells[n]==nil then spells[n]=t end end
end
spells.Lacerate=15
local aliases={["Curse of Agony"]="Bane of Agony",Agony="Bane of Agony",["Curse of Doom"]="Bane of Doom",["Deep Wound"]="Deep Wounds"}
for old,new in pairs(aliases) do spells[old]=spells[new] end
local ids={}
local function register(name,...)
    for _,id in ipairs({...}) do ids[id]=name end
end
register("Bane of Agony",980,1014,6217,11711,11712,11713)
register("Bane of Doom",603)
-- Forever's Deep Wound is the applied aura 412609, not the
-- talent (12834), dummy cast (12162), or damage tick (412613).
register("Rend",772,6546,6547,6548,11572,11573,11574)
register("Deep Wounds",412609)
-- Warrior control and utility ranks are separate from periodic damage.
register("Thunder Clap",6343,8198,8204,8205,11580,11581)
register("Demoralizing Shout",1160,6190,11554,11555,11556)
register("Sunder Armor",7386,7405,8380,11596,11597)
register("Charge Stun",7922)
register("Intercept Stun",20253)
register("Concussion Blow",12809)
register("Rake",1822,1823,1824,9904,27003)
register("Rip",1079,9492,9493,9752,9894,9896,27008)
register("Bash",5211,6798,8983)
register("Faerie Fire",770,778,9749,9907)
register("Faerie Fire (Feral)",16857,17390,17391,17392)
register("Moonfire",8921,8924,8925,8926,8927,8928,8929,9833,9834,9835)
register("Rupture",1943,8639,8640,11273,11274,11275)
register("Garrote",703,8631,8632,8633,11289,11290)
register("Corruption",172,6222,6223,7648,11671,11672,25311)
register("Frostfire Bolt",401502)
-- Rank IDs from the Forever 1.60.1 spell databases. A name lookup
-- normally returns only one rank, and trigger auras can have other IDs.
register("Insect Swarm",5570,24974,24975,24976,24977)
register("Serpent Sting",1978,13549,13550,13551,13552,13553,13554,13555)
register("Lacerating Strikes",1310536)
register("Black Arrow",14296)
register("Fireball",133,143,145,3140,8400,8401,8402,10148,10149,10150,10151,25306)
register("Consecration",26573,20116,20922,20923,20924,368235)
register("Shadow Word: Pain",589,594,970,992,2767,10892,10893,10894)
register("Holy Fire",14914,15262,15263,15264,15265,15266,15267,15261)
register("Devouring Plague",2944,19276,19277,19278,19279,19280)
register("Deadly Poison",2818,2819,11353,11354,25349)
register("Death Mark",1316709)
register("Flame Shock",8050,8052,8053,10447,10448,29228)
register("Immolate",348,707,1094,2941,11665,11667,11668,25309)
M.classUtility={WARRIOR={
    ["Thunder Clap"]=true,["Demoralizing Shout"]=true,["Sunder Armor"]=true,
    ["Charge Stun"]=true,["Intercept Stun"]=true,["Concussion Blow"]=true,
}}
local function safe(v)
    if not (issecretvalue and issecretvalue(v)) then return v end
end
local function canonical(name,id)
    return ids[id] or aliases[name] or name
end
local function describe(id)
    if not id or not C_Spell or not C_Spell.GetSpellDescription then return end
    local ok,t=pcall(C_Spell.GetSpellDescription,id)
    if ok then return safe(t) end
end
-- Classify explicit periodic damage wording. Do not mislabel a direct
-- attack which merely slows its target for a number of seconds.
local function periodicWords(t)
    if type(t)~="string" then return false end
    t=t:lower():gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r","")
    local over=t:match("damage[^%.;]-over%s+(%d+)%s*sec")
    local every=t:match("damage%s+every%s+[%d%.]+%s*sec") or t:match("damage%s+per%s+[%d%.]+%s*sec")
    local length=tonumber(over or (every and t:match("for%s+(%d+)%s*sec")))
    local isDot=over~=nil or every~=nil or t:find("damage over time",1,true)~=nil or
        t:find("periodic damage",1,true)~=nil or t:find("bleeding for",1,true)~=nil
    return isDot,length and length>0 and length<=600 and length or nil
end
local cache={}
function M.resetClassification() cache={} end
function M.isDot(name,id,unit,instance,index,filter,now)
    if spells[name]~=nil then return true end
    local key=id or name
    if cache[key] and cache[key].untilTime>now then return cache[key].yes end
    local yes=periodicWords(describe(id))
    -- A newly added effect can have a separate aura ID with no spellbook
    -- description. Inspect its actual enemy tooltip when the client allows.
    if not yes and C_TooltipInfo then
        local fn=C_TooltipInfo.GetUnitDebuffByAuraInstanceID
        local ok,tip
        if instance and fn then
            ok,tip=pcall(fn,unit,instance,filter)
        elseif index and C_TooltipInfo.GetUnitDebuff then
            ok,tip=pcall(C_TooltipInfo.GetUnitDebuff,unit,index,filter)
        end
        if ok and safe(tip) then
            for _,line in ipairs(safe(tip.lines) or {}) do
                if periodicWords(safe(line.leftText)) or periodicWords(safe(line.rightText)) then yes=true break end
            end
        end
    end
    cache[key]={yes=yes,untilTime=now+(yes and 300 or 15)}
    return yes
end
function M.keyFor(name)
    for n in pairs(spells) do if n:lower()==name then return canonical(n):lower() end end
    return name
end
M.rankNames=ids
M.canonical=canonical
M.spellAliases=aliases
M.dotSpells=spells
M.dotClasses=byClass

-- Classify the actual effect. A stun and its bleed can have different names.
local controls={
 "Bash","Pounce","Pounce Stun","Feral Charge Effect","Entangling Roots","Hibernate","Cyclone",
 "Freezing Trap","Freezing Trap Effect","Intimidation","Scatter Shot","Wyvern Sting","Web","Pinch","Scare Beast",
 "Polymorph","Frost Nova","Freeze","Impact","Improved Counterspell","Counterspell - Silenced","Frostbite","Blast Wave Stun",
 "Hammer of Justice","Repentance","Turn Undead","Reckoning Stun",
 "Psychic Scream","Silence","Blackout","Mind Control","Shackle Undead","Chastise","Psychic Horror",
 "Sap","Blind","Gouge","Cheap Shot","Kidney Shot","Garrote - Silence","Improved Kick","Kick - Silenced",
 "Frost Shock Root","Earthbind Root","Hex","Earthgrab","Stoneclaw Stun",
 "Fear","Howl of Terror","Death Coil","Seduction","Banish","Spell Lock","Spell Lock - Silenced","Shadowfury","Aftermath Stun",
 "Charge Stun","Intercept Stun","Intercept","Concussion Blow","Intimidating Shout","Improved Hamstring","Mace Stun Effect",
 "War Stomp","Stun","Stunned","Grenade","Thorium Grenade","Iron Grenade"}
local other={
 "Faerie Fire","Faerie Fire (Feral)","Faerie Fire (Cat)","Faerie Fire (Bear)","Demoralizing Roar","Growl",
 "Hunter's Mark","Concussive Shot","Wing Clip","Scorpid Sting","Viper Sting","Demoralizing Screech","Frost Trap Aura",
 "Frostbolt","Cone of Cold","Winter's Chill","Fire Vulnerability","Improved Scorch","Slow",
 "Judgement of Wisdom","Judgement of Light","Judgement of Justice","Judgement of the Crusader",
 "Weakened Soul","Shadow Weaving","Shadow Vulnerability","Vampiric Embrace","Mind Soothe",
 "Expose Armor","Crippling Poison","Wound Poison","Mind-numbing Poison","Hemorrhage",
 "Frost Shock","Earthbind","Stormstrike","Stormstrike Debuff",
 "Curse of Weakness","Curse of the Elements","Curse of Elements","Curse of Tongues","Curse of Shadow","Curse of Recklessness","Curse of Exhaustion",
 "Demoralizing Shout","Thunder Clap","Thunderclap","Sunder Armor","Hamstring","Disarm","Mortal Strike","Taunt","Mocking Blow","Piercing Howl"}
local category={}
for _,n in ipairs(controls) do category[n]="control" end
for _,n in ipairs(other) do category[n]="debuffs" end
M.auraGroups=category
function M.section(name,id,unit,instance,index,filter,now)
    if category[name] then return category[name] end
    if name:find("^Polymorph") then return "control" end
    if name:find("^Faerie Fire") then return "debuffs" end
    if M.isDot(name,id,unit,instance,index,filter,now) then return "damage" end
    return "debuffs"
end
M.shortNames={["Faerie Fire (Feral)"]="Faerie Fire",["Demoralizing Shout"]="Demo Shout",
    ["Demoralizing Roar"]="Demo Roar",["Demoralizing Screech"]="Demo Screech",
    ["Bane of Agony"]="Agony",["Mind-numbing Poison"]="Mind-numb",["Hammer of Justice"]="HoJ"}

