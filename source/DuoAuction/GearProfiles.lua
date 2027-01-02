local _,A=...
-- Original, dependency-free linear stat scoring. Pawn scale tags are data, never Lua.
-- The Forever combat-rating table (WoWSims Forever, CombatRatings.txt) is
-- flat across levels: https://github.com/wowsims/forever/blob/master/assets/db_inputs/basestats-forever/CombatRatings.txt
local P={} A.gearProfiles=P
P.specs={DRUID={"feral","bear","balance","restoration"},HUNTER={"beastmastery","marksmanship","survival"},MAGE={"arcane","fire","frost"},PALADIN={"holy","protection","retribution"},PRIEST={"discipline","holy","shadow"},ROGUE={"assassination","combat","subtlety"},SHAMAN={"elemental","enhancement","restoration"},WARLOCK={"affliction","demonology","destruction"},WARRIOR={"arms","fury","protection"}}
P.factors={hitPct=10,critPct=14,hastePct=10,expPct=10,dodgePct=12,parryPct=15,blockPct=5,arpPct=10}
local map={
 Strength="str",Agility="agi",Stamina="sta",Intellect="int",Spirit="spi",
 Ap="atkpwr",AttackPower="atkpwr",Rap="rgdatkpwr",RangedAttackPower="rgdatkpwr",FeralAp="feratkpwr",FeralAttackPower="feratkpwr",
 SpellPower="splpwr",SpellDamage="spldmg",Healing="splheal",SpellPenetration="splpen",
 Mp5="manargn",Hp5="healthrgn",Armor="armor",BonusArmor="armorbonus",DefenseRating="defrtng",Defense="defrtng",
 BlockValue="block",HitRating="hitPct",CritRating="critPct",HasteRating="hastePct",ExpertiseRating="expPct",
 DodgeRating="dodgePct",ParryRating="parryPct",BlockRating="blockPct",ArmorPenetrationRating="arpPct",ArmorPenetration="arpPct",
 Dps="dps",MainHandDps="dps",OffHandDps="ohDps",RangedDps="rangedDps",
 FireSpellDamage="firePower",FrostSpellDamage="frostPower",ArcaneSpellDamage="arcanePower",NatureSpellDamage="naturePower",ShadowSpellDamage="shadowPower",HolySpellDamage="holyPower",
}
local function trim(s) return (s:gsub("^%s+",""):gsub("%s+$","")) end
function P.parse(raw,unit)
    if type(raw)~="string" or #raw>12000 then return nil,"Paste one Pawn v1 scale (up to 12,000 characters)." end
    local name,body=raw:match('^%s*%(%s*Pawn:%s*v1:%s*"([^"\r\n]+)"%s*:%s*(.-)%s*%)%s*$')
    if not name or #name>100 or name:find("[%c|]") or body=="" then return nil,"Use a single ( Pawn: v1: \"Name\": Strength=1, ... ) scale." end
    local weights,seen,unknown={}, {}, {}
    local count=0 local rating=false local positive=false local meta={}
    for pair in (body..","):gmatch("(.-),") do
        local key,value=trim(pair):match("^([%a][%w_]*)%s*=%s*(%S+)$")
        if key=="Class" or key=="Spec" or key=="Color" then
            if seen[key] or not value:match("^[%w_#]+$") then return nil,"Invalid metadata: "..key end
            seen[key]=true meta[key]=value
        else
        -- Exact finite decimal/exponent, never executable code or Lua tables.
        local numeric=value and (value:match("^[+-]?%d+%.?%d*$") or value:match("^[+-]?%.%d+$") or value:match("^[+-]?%d*%.?%d+[eE][+-]?%d+$"))
        local n=numeric and tonumber(value)
        if not n or n~=n or math.abs(n)>100000 then return nil,"Invalid or out-of-range weight: "..tostring(key or trim(pair):sub(1,40)) end
        local stat=map[key]
        if seen[stat or key] then return nil,"Duplicate stat: "..key end
        seen[stat or key]=true
        if not stat then if n~=0 then unknown[#unknown+1]=key end
        else
            local factor=P.factors[stat]
            if factor and n~=0 then
                rating=true
                if unit=="percent" then n=n/factor end -- canonical weight per rating POINT
            end
            weights[stat]=n
            if n>0 then positive=true end
            count=count+1
        end
        end
    end
    if #unknown>0 then return nil,"Unsupported non-zero weights: "..table.concat(unknown,", ")..". Remove them explicitly or keep FLB." end
    if rating and unit~="rating" and unit~="percent" then return nil,"Choose ratings per point (sim) or per 1% (converted Pawn scale)." end
    if count==0 or not positive then return nil,"The scale needs at least one positive supported weight." end
    -- Shared damage/healing contributes to the supplied component weights
    -- unless an explicit generic SpellPower weight overrides them.
    if weights.splpwr==nil then weights.splpwr=(weights.spldmg or 0)+(weights.splheal or 0) end
    -- No implicit healing credit for DPS-only scales, or vice versa.
    for _,stat in pairs(map) do if weights[stat]==nil then weights[stat]=0 end end
    return {name=name,weights=weights,raw=raw,unit=unit or "rating",count=count,meta=meta}
end
function P.validSpec(class,spec)
    for _,s in ipairs(P.specs[class] or {}) do if s==spec then return true end end
    return false
end
function P.list()
    if not A.db then return {} end
    A.db.pawnProfiles=A.db.pawnProfiles or {}
    return A.db.pawnProfiles
end
function P.active()
    local p=A.db and P.list()[A.db.pawnActive or 0]
    if A.db and A.db.gearEngine=="pawn" and p and p.weights and p.class==select(2,UnitClass("player")) then return p end
end
function P.save(raw,unit,class,spec,level)
    if not P.validSpec(class,spec) or not level or level%1~=0 or level<1 or level>60 then return nil,"Choose a class spec and level 1-60." end
    local p,err=P.parse(raw,unit)
    if not p then return nil,err end
    if p.meta.Class and p.meta.Class:upper()~=class then return nil,"Scale is tagged for "..p.meta.Class..", not your class." end
    if p.meta.Spec and P.validSpec(class,p.meta.Spec:lower()) and p.meta.Spec:lower()~=spec then return nil,"Scale is tagged for "..p.meta.Spec..". Choose that spec." end
    p.class=class p.spec=spec p.level=level
    local list=P.list()
    local i
    for k,v in ipairs(list) do if v.name==p.name and v.class==class and v.spec==spec and v.level==level then i=k break end end
    if not i then if #list>=30 then return nil,"30 profiles saved. Replace a scale using its existing name, spec and level." end i=#list+1 end
    A.db.pawnRevision=(A.db.pawnRevision or 0)+1
    p.revision=A.db.pawnRevision
    list[i]=p
    return i,p
end
P.api={localPawn=true,version=4,
 GetSpecs=function(c) local p=P.active() return p and p.class==c and {p.spec} or {} end,
 GetSpec=function() local p=P.active() if p then return p.spec,nil,p.class end end,
 GetWeights=function(c,s,l) local p=P.active() if p and p.class==c and p.spec==s and p.level==l then return p.weights end end}
function P.activate(i)
    if A.busy() or A.pending then return nil,"Finish the current scan or purchase first." end
    if i and not P.list()[i] then return nil,"Import a profile first." end
    A.db.pawnActive=i or A.db.pawnActive
    A.db.gearEngine=i and "pawn" or "flb"
    A.clearBuild() A.resetPlan()
    A.switch(A.me)
    A.view="Browse" A.db.page=1 A.pages={}
    A.sync() A.render()
    if A.api() and A.market.latest and A.market.latest.raw then A.sharedScan()
    else A.say(i and "Profile selected. Scan AH to score with your weights." or "FLB selected. Scan AH or enable FLB.",not A.api()) end
    return true
end
-- Scores are comparable only within the active scale and its revision.
function P.snapshotMatches(s)
    if not s then return false end
    local p=P.active()
    if p then return s.scoreSource=="pawn" and s.pawnRevision==p.revision and s.level==p.level and s.level==A.playerLevel() end
    return A.db.gearEngine~="pawn" and s.scoreSource~="pawn"
end

function P.rowMatches(row,snapshot)
    if not snapshot then return false end
    if snapshot.scoreSource=="pawn" or row.scoreSource=="pawn" then
        return row.scoreSource==snapshot.scoreSource and row.pawnRevision==snapshot.pawnRevision
    end
    return true
end
