local _,A=...
-- Query the installed FLB public API. No copied weights or build data.
A.classes={"DRUID","HUNTER","MAGE","PALADIN","PRIEST","ROGUE","SHAMAN","WARLOCK","WARRIOR"}
local function title(s) return s:sub(1,1):upper()..s:sub(2):lower() end
A.className=title
local names={beastmastery="Beast Mastery",survivalweave="Melee Weave",survivalmelee="Melee Survival",combatvenom="Combat Venom",hemosealfate="Hemo Seal Fate",arcanefire="Arcane Fire",frostfire="Frostfire",firebrand="Fire Brand",feral="Feral (Cat)",bear="Feral (Bear)"}
function A.specName(s)
    if s:sub(-3)=="pvp" then return A.specName(s:sub(1,-4)).." PvP" end
    return names[s] or title(s)
end
function A.specs(c)
    local f=A.api()
    if A.view=="Supplies" and f and f.localPawn then return A.gearProfiles.specs[c] or {} end
    if not f or not f.GetSpecs or not f.GetWeights then
        if A.view=="Supplies" then
            local defaults={DRUID={"feral","bear","balance","restoration"},HUNTER={"beastmastery","marksmanship","survival"},MAGE={"arcane","fire","frost"},PALADIN={"holy","protection","retribution"},PRIEST={"discipline","holy","shadow"},ROGUE={"assassination","combat","subtlety"},SHAMAN={"elemental","enhancement","restoration"},WARLOCK={"affliction","demonology","destruction"},WARRIOR={"arms","fury","protection"}}
            return defaults[c] or {}
        end
        return {}
    end
    local ok,t=pcall(f.GetSpecs,c)
    return ok and type(t)=="table" and t or {}
end
function A.captureGear(p,w)
    local _,class=UnitClass("player")
    w=w or A.readWorn()
    if not w then return false end
    local s,setup
    local f=A.api()
    if f and f.GetSpec then s,setup=f.GetSpec() end
    p.gear={class=class,level=A.playerLevel(),worn=w,spec=s,setup=setup}
    return true
end
function A.clearBuild()
    A.target=nil A.targetSnapshot=nil
end
local function levelFor(c)
    local p=A.market.people[A.who]
    if p and p.gear and p.gear.class==c then return p.gear.level end
    return A.playerLevel()
end
function A.buildLevel(c)
    if A.target and A.target.class==c then return A.target.level end
    return levelFor(c)
end
function A.pickBuild(c,s,level)
    if A.pending then return A.say("Wait for the purchase confirmation.",true) end
    if A.busy() then return A.say("Finish or stop the scan before changing builds.",true) end
    local f=A.api()
    if A.view~="Supplies" and (not f or not f.GetSpecs or not f.GetWeights) then return A.say("Import Pawn weights in Tools or update FLB to use build search.",true) end
    local valid=false
    for _,v in ipairs(A.specs(c)) do if v==s then valid=true break end end
    if not valid then return A.say("Choose a supported build.",true) end
    local person=A.market.people[A.who]
    local gear=person and person.gear
    local known=gear and gear.class==c
    level=math.floor(tonumber(level) or levelFor(c))
    if level<1 or level>60 then return A.say("Enter a build level from 1 to 60.",true) end
    if A.view~="Supplies" then
        local ok,w=pcall(f.GetWeights,c,s,level)
        if not ok or type(w)~="table" or not next(w) then return A.say("No weights available for this build. Choose another level or spec.",true) end
    end
    A.quote=nil A.intent=nil A.resetPlan()
    if A.copyBox then A.copyBox:SetText("") end
    local t={class=c,spec=s,level=level,character=known and A.who or nil}
    local meta=f and f.GetBuild and f.GetBuild(c,s)
    t.fromLevel=type(meta)=="table" and meta.fromLevel or nil
    A.target=t A.targetSnapshot=nil
    -- A hypothetical character has a separate cart and owned marks.
    if known then A.person=person
    else
        A.market.previews=A.market.previews or {}
        local k=c.."|"..s
        A.market.previews[k]=A.market.previews[k] or {cart={},bought={},owned={},stars={}}
        A.person=A.market.previews[k]
    end
    local supplies=A.view=="Supplies"
    A.setLevel("") A.dealLevel="" A.db.planLevel="" A.view=supplies and "Supplies" or "Browse" A.db.page=1 A.pages={}
    if supplies then A.supplies.settings().level="" A.supplyInvalidate() end
    A.sync() A.render()
    if not supplies then A.scoreBuild() end
end
function A.scoreBuild()
    if A.busy() then return end
    if not A.api() then return A.say("Import Pawn weights in Tools or enable FLB for gear scoring.",true) end
    local m=A.market.latest
    if not m or not m.raw then return A.say("Choose Scan AH once to get listings for this build.",true) end
    A.resetPlan()
    local j={missing=0,raw=m.raw,stamp=m.stamp,place=m.place,shared=true}
    A.job=j
    if not A.prepareJob(j) then return end
    A.say("Scoring cached listings for "..A.specName(A.target.spec).."...")
end
local function defaultSetup(t)
    local c,s=t.class,t.spec:gsub("pvp$","")
    if c=="ROGUE" then return "dualwield" end
    if c=="WARRIOR" then return s=="protection" and "shield" or s=="fury" and t.level>=20 and "dualwield" or "twohand" end
    if c=="PALADIN" then return s=="protection" and "shield" or (s=="holy" or s=="shockadin") and "held" or "twohand" end
    if c=="SHAMAN" then return s=="enhancement" and "twohand" or "held" end
    if c=="HUNTER" or c=="DRUID" and (s=="feral" or s=="bear") then return "twohand" end
    return "held"
end
local stats={
 ITEM_MOD_STRENGTH_SHORT="str",ITEM_MOD_AGILITY_SHORT="agi",ITEM_MOD_STAMINA_SHORT="sta",ITEM_MOD_INTELLECT_SHORT="int",ITEM_MOD_SPIRIT_SHORT="spi",
 ITEM_MOD_ATTACK_POWER_SHORT="atkpwr",ITEM_MOD_RANGED_ATTACK_POWER_SHORT="rgdatkpwr",ITEM_MOD_FERAL_ATTACK_POWER_SHORT="feratkpwr",
 ITEM_MOD_SPELL_POWER_SHORT="splpwr",ITEM_MOD_SPELL_DAMAGE_DONE_SHORT="spldmg",ITEM_MOD_HEALING_DONE_SHORT="splheal",ITEM_MOD_SPELL_HEALING_DONE_SHORT="splheal",
 ITEM_MOD_SPELL_PENETRATION_SHORT="splpen",ITEM_MOD_DEFENSE_SKILL_RATING_SHORT="defrtng",ITEM_MOD_DEFENSE_SKILL_SHORT="defrtng",
 ITEM_MOD_MANA_REGENERATION_SHORT="manargn",ITEM_MOD_HEALTH_REGEN_SHORT="healthrgn",ITEM_MOD_BLOCK_VALUE_SHORT="block",RESISTANCE0_NAME="armor",ITEM_MOD_ARMOR_SHORT="armor",ITEM_MOD_EXTRA_ARMOR_SHORT="armorbonus",
 ITEM_MOD_CRIT_RATING_SHORT="critPct",ITEM_MOD_HIT_RATING_SHORT="hitPct",ITEM_MOD_EXPERTISE_RATING_SHORT="expPct",ITEM_MOD_DODGE_RATING_SHORT="dodgePct",ITEM_MOD_PARRY_RATING_SHORT="parryPct",ITEM_MOD_BLOCK_RATING_SHORT="blockPct",ITEM_MOD_HASTE_RATING_SHORT="hastePct",
}
local armor={WARRIOR=3,PALADIN=3,HUNTER=2,SHAMAN=2,DRUID=2,ROGUE=2,PRIEST=1,MAGE=1,WARLOCK=1}
local weapons={
 WARRIOR={0,1,2,3,4,5,6,7,8,10,13,15,16,18},PALADIN={0,1,4,5,6,7,8},
 HUNTER={0,1,2,3,6,7,8,10,13,15,16,18},ROGUE={0,2,3,4,7,13,15,16,18},
 DRUID={4,5,10,13,15,6},SHAMAN={0,1,4,5,10,13,15},PRIEST={4,10,15,19},MAGE={7,10,15,19},WARLOCK={7,10,15,19}
}
local function contains(list,value)
    for _,v in ipairs(list or {}) do if v==value then return true end end
    return false
end
local function tooltip(link)
    if not C_TooltipInfo or not C_TooltipInfo.GetHyperlink then return "" end
    local ok,t=pcall(C_TooltipInfo.GetHyperlink,link)
    if not ok or not t then return "" end
    local out={}
    for _,l in ipairs(t.lines or {}) do
        if type(l.leftText)=="string" then out[#out+1]=l.leftText end
        if type(l.rightText)=="string" then out[#out+1]=l.rightText end
    end
    return table.concat(out,"\n"):lower()
end
-- Mage scoring uses the installed build's weights, with no credit for
-- healing-only power. Reconcile API and tooltip representations once.
local function magePower(found,body,spec)
    local shared,damage,school=0,0,0
    for line in body:gmatch("[^\n]+") do
        if not line:find("use:",1,true) and not line:find("chance on",1,true) and not line:find("set:",1,true) then
            local both=line:match("damage and healing.-by up to (%d+)") or line:match("spell power by (%d+)") or line:match("%+(%d+) spell power")
            local dmg=line:match("spell damage by up to (%d+)") or line:match("spell damage by (%d+)") or line:match("%+(%d+) spell damage")
                or line:match("damage done by magic spells and effects by up to (%d+)") or line:match("damage done by up to (%d+)")
            shared=math.max(shared,tonumber(both) or 0)
            damage=math.max(damage,tonumber(dmg) or 0)
            for _,k in ipairs({"fire","frost","arcane"}) do
                if spec:find(k,1,true) then
                    local amount=line:match("damage done by "..k.." spells.-by up to (%d+)") or line:match("%+(%d+) "..k.." spell damage")
                    school=math.max(school,tonumber(amount) or 0)
                end
            end
        end
    end
    local power=found.splpwr or 0
    -- Some healing tooltips include a separate, much smaller damage bonus.
    if shared==0 and power>0 and (body:find("healing done",1,true) or body:find("healing spells",1,true) or body:find("healing power",1,true)) and not body:find("damage and healing",1,true) then
        power=0
    end
    found.splheal=nil
    found.splpwr=math.max(power,shared)
    local general=math.max(found.spldmg or 0,damage)
    found.spldmg=math.max(0,general-found.splpwr)+school
end
-- Imported scales use canonical rating points, unlike legacy FLB estimates.
-- Prefer explicit tooltip values to client aliases when they identify the units.
local function pawnStats(found,body)
    local P=A.gearProfiles
    local ratingNames={hitPct="hit",critPct="critical strike",hastePct="haste",expPct="expertise",dodgePct="dodge",parryPct="parry",blockPct="block",arpPct="armor penetration"}
    local shared,damage,heal=0,0,0
    for line in body:gmatch("[^\n]+") do
        if not line:find("use:",1,true) and not line:find("chance on",1,true) and not line:find("set:",1,true) then
            local both=line:match("damage and healing.-by up to (%d+)") or line:match("spell power by (%d+)") or line:match("%+(%d+) spell power")
            local dmg=line:match("spell damage by up to (%d+)") or line:match("spell damage by (%d+)") or line:match("%+(%d+) spell damage")
                or line:match("damage done by magic spells and effects by up to (%d+)") or line:match("damage done by up to (%d+)")
            local h=line:match("healing done by up to (%d+)") or line:match("healing spells.-by up to (%d+)") or line:match("%+(%d+) healing")
            shared=math.max(shared,tonumber(both) or 0)
            damage=math.max(damage,tonumber(dmg) or 0)
            heal=math.max(heal,tonumber(h) or 0)
            for stat,name in pairs(ratingNames) do
                local pts=line:match(name.." rating by (%d+%.?%d*)") or line:match("%+(%d+%.?%d*) "..name.." rating")
                local pct=line:match(name..".-by (%d+%.?%d*)%%") or line:match("%+(%d+%.?%d*)%% "..name)
                if pts then found[stat]=tonumber(pts)
                elseif pct then found[stat]=tonumber(pct)*P.factors[stat] end
            end
            for _,school in ipairs({"fire","frost","arcane","nature","shadow","holy"}) do
                local amount=line:match("damage done by "..school.." spells.-by up to (%d+)") or line:match("%+(%d+) "..school.." spell damage")
                if amount then local key=school.."Power" found[key]=math.max(found[key] or 0,tonumber(amount)) end
            end
        end
    end
    -- Some item API aliases return shared power along with damage and healing.
    -- If the tooltip explicitly says split damage/healing, prefer those values.
    if shared==0 and (damage>0 or heal>0) then
        if heal>0 and damage==0 then found.splpwr=0 end
        if heal>0 and damage>0 then found.splpwr=0 end
    end
    local sp=math.max(found.splpwr or 0,shared)
    found.splpwr=sp
    found.spldmg=math.max(0,math.max(found.spldmg or 0,damage)-sp)
    found.splheal=math.max(0,math.max(found.splheal or 0,heal)-sp)
end
local function scoreLink(j,link,slot)
    local k=link.."|"..slot
    if j.scores[k]~=nil then return j.scores[k] end
    local read=C_Item.GetItemStats or GetItemStats
    local data=read and read(link)
    if type(data)~="table" then return nil,true end
    local w=j.weights local v=0 local found={}
    local extended={ITEM_MOD_ARMOR_PENETRATION_RATING_SHORT="arpPct",ITEM_MOD_FIRE_SPELL_DAMAGE_SHORT="firePower",ITEM_MOD_FROST_SPELL_DAMAGE_SHORT="frostPower",ITEM_MOD_ARCANE_SPELL_DAMAGE_SHORT="arcanePower",ITEM_MOD_NATURE_SPELL_DAMAGE_SHORT="naturePower",ITEM_MOD_SHADOW_SPELL_DAMAGE_SHORT="shadowPower",ITEM_MOD_HOLY_SPELL_DAMAGE_SHORT="holyPower"}
    for key,n in pairs(data) do
        local st=stats[key] or j.pawn and extended[key]
        if st and type(n)=="number" then
            -- Multiple aliases for the same stat are not separate bonuses.
            found[st]=j.pawn and math.max(found[st] or 0,n) or (found[st] or 0)+n
        end
    end
    local body=tooltip(link)
    local function one(key,pattern)
        if found[key]==nil then
            local n=tonumber(body:match(pattern))
            if n then found[key]=n end
        end
    end
    one("str","%+(%d+) strength")
    one("agi","%+(%d+) agility")
    one("sta","%+(%d+) stamina")
    one("int","%+(%d+) intellect")
    one("spi","%+(%d+) spirit")
    one("armor","(%d+) armor")
    one("atkpwr","attack power by (%d+)")
    local target=j.target or j.mageTarget
    if j.pawn then pawnStats(found,body)
    elseif target.class=="MAGE" then
        magePower(found,body,target.spec)
    else
    if not found.splpwr then found.splpwr=tonumber(body:match("spell power by (%d+)")) or tonumber(body:match("damage and healing.-by up to (%d+)")) end
    one("spldmg","spell damage by (%d+)")
    if not found.splheal and not found.splpwr then one("splheal","healing.-by up to (%d+)") end
    end
    one("feratkpwr","attack power.-cat.-by (%d+)")
    one("manargn","restores (%d+) mana per 5 sec")
    if not j.pawn then
    one("critPct","chance to.-critical.-by (%d+%.?%d*)%%")
    one("hitPct","chance to hit by (%d+%.?%d*)%%")
    one("expPct","expertise by (%d+%.?%d*)%%")
    one("dodgePct","chance to dodge by (%d+%.?%d*)%%")
    one("parryPct","chance to parry by (%d+%.?%d*)%%")
    one("blockPct","chance to block by (%d+%.?%d*)%%")
    end
    for stat,n in pairs(found) do
        local weight=w[stat]
        if weight==nil and (stat=="splheal" or stat=="spldmg") then weight=w.splpwr end
        v=v+n*(weight or 0)
    end
    local _,_,_,loc,_,cl=C_Item.GetItemInfoInstant(link)
    if cl==2 then
        local prefix=slot==17 and "oh" or slot==18 and "ranged" or ""
        local function wk(key) return prefix=="" and key or prefix..key:sub(1,1):upper()..key:sub(2) end
        local dps=tonumber(body:match("(%d+%.?%d*) damage per second")) or 0
        local speed=tonumber(body:match("speed%s+(%d+%.?%d*)"))
        local ref=w[wk("speedRef")] or (slot==18 and 2.8 or loc=="INVTYPE_2HWEAPON" and 3.3 or 2.4)
        local extra=speed and 10*(speed-ref)*(w[wk("speed")] or 0) or 0
        v=v+(j.pawn and dps*(w[wk("dps")] or 0) or math.max(0,dps*(w[wk("dps")] or 0)+extra))
    end
    j.scores[k]=v return v
end
local function eligible(j,v,req)
    local t=j.target or j.mageTarget local c=t.class
    local _,_,_,_,_,cl,sub=C_Item.GetItemInfoInstant(v.link)
    if not cl then return false end
    if cl==4 then
        local max=armor[c]
        if math.max(t.level,req)>=40 then
            if c=="WARRIOR" or c=="PALADIN" then max=4 elseif c=="SHAMAN" or c=="HUNTER" then max=3 end
        end
        if sub>=1 and sub<=4 and sub>max then return false end
        if v.kind=="SHIELD" and not (c=="WARRIOR" or c=="PALADIN" or c=="SHAMAN") then return false end
        if v.kind=="RELIC" and not ((c=="PALADIN" and sub==7) or (c=="DRUID" and sub==8) or (c=="SHAMAN" and sub==9)) then return false end
    elseif cl==2 and not contains(weapons[c],sub) then return false end
    local body=tooltip(v.link)
    local restricted=body:match("classes:%s*([^\n]+)")
    if restricted and not restricted:find(c:lower(),1,true) then return false end
    local s=j.setup
    if v.kind=="2HWEAPON" and s~="twohand" and not j.flexible then return false end
    if v.kind=="WEAPONOFFHAND" and s~="dualwield" then return false end
    if (v.kind=="WEAPON" or v.kind=="WEAPONMAINHAND") and s=="twohand" and not j.flexible then return false end
    if (v.kind=="SHIELD" or v.kind=="HOLDABLE") and (s=="dualwield" or s=="twohand" and not j.flexible) then return false end
    if v.kind=="HOLDABLE" and s=="shield" and (t.spec:find("protection") or c=="WARRIOR") then return false end
    return true
end
function A.prepareMage(j)
    local f=A.api()
    if not f or not f.GetSpec or not f.GetWeights then return end
    local spec,setup,class=f.GetSpec()
    if (class or select(2,UnitClass("player")))~="MAGE" or type(spec)~="string" then return end
    local ok,w=pcall(f.GetWeights,"MAGE",spec,j.level,setup)
    if not ok or type(w)~="table" or not next(w) then return end
    j.mageTarget={class="MAGE",level=j.level,spec=spec}
    j.estimate=true j.flexible=true j.weights=w j.scores={}
end
function A.preparePawn(j,t)
    local p=A.gearProfiles.active()
    t=t or {class=select(2,UnitClass("player")),spec=p and p.spec,level=A.playerLevel()}
    if not p or p.class~=t.class or p.spec~=t.spec or p.level~=t.level then
        A.cancel("Selected Pawn scale is for another level/spec. Import or select matching weights in Tools.")
        return false
    end
    j.level=t.level j.mageTarget=t
    j.pawn=true j.scoreSource="pawn" j.pawnRevision=p.revision
    j.profile="Pawn: "..p.name.." / "..A.specName(p.spec)
    j.setup=j.setup or defaultSetup(t)
    local c=t.class
    j.flexible=c=="MAGE" or c=="PRIEST" or c=="WARLOCK" or c=="DRUID" or c=="SHAMAN" and t.spec~="enhancement" or c=="PALADIN" and t.spec=="holy"
    if j.flexible and j.worn[16] and select(4,C_Item.GetItemInfoInstant(j.worn[16]))=="INVTYPE_2HWEAPON" then j.setup="twohand" end
    j.estimate=true j.weights=p.weights j.scores={} j.later=t.level==60
    return true
end
function A.prepareBuild(j)
    local t=A.target
    local f=A.api()
    j.target=t j.level=t.level j.profile=A.className(t.class).." / "..A.specName(t.spec)
    j.setup=defaultSetup(t)
    local p=t.character and A.market.people[t.character]
    local gear=p and p.gear
    if p and t.character==A.me then A.captureGear(p,j.worn) gear=p.gear end
    -- Worn gear is the baseline, not currently selected spec's item scores.
    j.worn=gear and gear.worn or {} j.preview=not gear
    -- Use a saved matching setup when available, otherwise a reasonable
    -- default. Casters may use a staff or a one-handed/held combination.
    if gear and gear.spec==t.spec and gear.setup then j.setup=gear.setup end
    local c=t.class
    local flexible=(c=="MAGE" or c=="WARLOCK" or c=="PRIEST" or c=="DRUID" or c=="SHAMAN" and not t.spec:find("enhancement") or c=="PALADIN" and t.spec:find("holy"))
    if flexible then
        j.flexible=true
        if j.worn[16] and select(4,C_Item.GetItemInfoInstant(j.worn[16]))=="INVTYPE_2HWEAPON" then j.setup="twohand" end
    end
    if f.localPawn then return A.preparePawn(j,t) end
    -- Exact FLB scoring when the selected line really compares worn gear.
    local lines=f.GetSpecLines and f.GetSpecLines() or {}
    if c~="MAGE" and t.character==A.me and t.level==A.playerLevel() then
        for i,line in ipairs(lines) do
            if line.spec==t.spec and line.compare=="worn" then
                j.line=i j.setup=line.setup or j.setup j.later=(tonumber(f.version) or 1)>=4
                return true
            end
        end
    end
    local w=f.GetWeights(t.class,t.spec,t.level,j.setup)
    if type(w)~="table" or not next(w) then A.cancel("No build weights available. Choose another spec or level.") return false end
    j.estimate=true j.weights=w j.scores={} j.later=true
    return true
end
function A.scoreBuildItem(j,v,slots,titles,req)
    if not req then return true end
    if req>60 or j.pawn and req>j.level or not eligible(j,v,req) then return end
    local pair=slots[v.kind]
    local both=v.kind=="2HWEAPON"
    local slot,best,upper
    for _,i in ipairs(pair) do
        local old=0 local link=j.worn[i]
        if link then old=scoreLink(j,link,i) if old==nil then return true end end
        upper=math.max(upper or 0,old)
        if both then best=(best or 0)+old
        elseif not best or old<best then best=old slot=titles[i] end
    end
    if pair[1]==17 and j.worn[16] and select(4,C_Item.GetItemInfoInstant(j.worn[16]))=="INVTYPE_2HWEAPON" then return end
    local new=scoreLink(j,v.link,pair[1])
    if not new then return true end
    if new<=best or new~=new or new==math.huge then return end
    local delta=new-best
    j.out[#j.out+1]={count=v.count or 1,second=#pair==2 and not both and new-upper or nil,
        base=best,req=req,id=v.id,name=v.name,icon=v.icon,link=v.link,kind=v.kind,price=v.price,
        slot=both and "Two-hand" or slot,delta=delta,gain=best>0 and 100*delta/best or nil,estimate=true,scoreSource=j.scoreSource,pawnRevision=j.pawnRevision}
end
