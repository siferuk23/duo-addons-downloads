local _,M=...
-- Independent consumable coverage. Food, flasks and temporary weapon
-- enchants are different families from scrolls/elixirs; no arbitrary
-- "other" group that causes unrelated elixirs to satisfy one another.
local E={}
M.effects=E
local function norm(s)
    return (s or ""):lower():gsub("’","'"):gsub("‘","'"):gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r","")
end
E.norm=norm
local function contains(s,t) return s:find(t,1,true)~=nil end
local names={
 {"troll's blood","health regeneration"},{"troll blood","health regeneration"},{"trolls blood","health regeneration"},
 {"mageblood","mana regeneration"},{"wicked regeneration","health regeneration","mana regeneration"},
 {"mongoose","agility","critical strike"},{"the owl","intellect","critical strike"},
 {"sages","spirit","critical strike"},{"the whale","spirit","critical strike"},
 {"the grizzly","strength","critical strike"},{"juju power","strength"},{"juju might","attack power"},
 {"firewater","attack power"},{"cunning","agility"},{"cleric's elixir","healing power"},
 {"bogling root","physical damage"},{"gift of arthas","enemy damage taken"},{"the giants","strength"},{"the brute","strength"},{"the eagle","intellect","stamina"},
 {"phalanx","health","armor"},{"fortitude","health"},{"defense","armor"},{"protection","armor"},
 {"arcane elixir","spell power"},{"shadow power","shadow power"},{"fire power","fire power"},
 {"nature power","nature power"},{"frost power","frost power"},{"holy power","holy power"},
 {"minor force","physical damage"},
}
local statNames={"attack power","spell power","healing power","strength","agility","intellect","spirit","stamina","armor","critical strike"}
local classEffects={
 ["arcane intellect"]="intellect",["arcane brilliance"]="intellect",
 ["divine spirit"]="spirit",["prayer of spirit"]="spirit",
 ["power word: fortitude"]="stamina",["prayer of fortitude"]="stamina",
}
local spellFamilies={[3219]="health regeneration",[3222]="health regeneration"}
function E.family(name,body,kind)
    local n,t=norm(name),norm(body)
    if contains(n,"flask of") or kind=="flask" then return {"flask"} end
    if classEffects[n] then return {classEffects[n]} end
    for _,v in ipairs(names) do if contains(n,v[1]) then
        -- Scroll of Fortitude isn't the max-health elixir.
        if v[1]=="fortitude" and contains(n,"scroll") then return {"stamina"} end
        local out={} for i=2,#v do out[#out+1]=v[i] end return out
    end end
    local out,seen={},{}
    local function add(k) if not seen[k] then seen[k]=true out[#out+1]=k end end
    for _,stat in ipairs(statNames) do
        if contains(n,stat) then add(stat) end
    end
    if #out==0 then
        -- Parse only tooltip effect text, never unrelated active aura names.
        if contains(t,"regenerate") or contains(t,"regenerates") or contains(t,"regeneration") then
            if contains(t,"health") then add("health regeneration") end
            if contains(t,"mana") then add("mana regeneration") end
        end
        for _,stat in ipairs(statNames) do
            if contains(t,stat) then add(stat) end
        end
    end
    if #out>0 then return out end
    local base=n:gsub("^elixir of ",""):gsub("^scroll of ",""):gsub("^elixir ","")
    base=base:gsub("^minor ",""):gsub("^lesser ",""):gsub("^greater ",""):gsub("^major ",""):gsub("^superior ",""):gsub("^mighty ",""):gsub(" [ivx]+$","")
    return {"special:"..base}
end
function E.group(families)
    return "buff-"..families[1],families[1]:gsub("^special:","")
end
function E.allowed(d,id)
    local v=d.itemWatch and d.itemWatch[id]
    if d.watchMode=="selected" then return v==true end
    return v~=false
end
function E.mark(active,families)
    for _,f in ipairs(families or {}) do active[f]=true end
end
function E.covered(active,families)
    if not families or #families==0 then return false end
    -- Each listed effect must already be covered. A crit bonus alone must
    -- not hide an agility elixir; a food buff never covers an elixir.
    for _,f in ipairs(families) do if not active[f] then return false end end
    return true
end
function E.active(auras,catalog)
    local out,byName,byID={},{},{}
    for _,v in pairs(catalog or {}) do
        if v.families then
            if v.spell then byName[norm(v.spell)]=v.families end
            if v.name then byName[norm(v.name)]=v.families end
            if v.sid then byID[v.sid]=v.families end
        end
    end
    for _,a in ipairs(auras) do
        local n=norm(a.name)
        if n~="" then
            local f=byID[a.spellId or a.spellID] or byName[n]
            local direct=spellFamilies[a.spellId or a.spellID] or classEffects[n]
            if direct then E.mark(out,{direct}) end
            if f then E.mark(out,f)
            elseif contains(n,"elixir") or contains(n,"scroll of") or contains(n,"flask of") or contains(n,"troll's blood") or contains(n,"mageblood") or contains(n,"trolls blood") or contains(n,"juju ") or contains(n,"firewater") then E.mark(out,E.family(n,a.body or ""))
            -- Scroll auras often just use the stat as their name. Restrict
            -- to exact known aura names, not e.g. a proc containing "power".
            else
                for _,s in ipairs(statNames) do
                    if n==s or n==s.." ii" or n==s.." iii" or n==s.." iv" or n==s.." v" then E.mark(out,{s}) break end
                end
            end
        elseif spellFamilies[a.spellId or a.spellID] then E.mark(out,{spellFamilies[a.spellId or a.spellID]}) end
    end
    return out
end

-- Shared by the AH and the bag reminders. Secondary crit can overlap,
-- but primary effects, including both parts of Phalanx, are exclusive.
function E.conflicts(used,families)
    for _,f in ipairs(families or {}) do
        if used[f] and (f~="critical strike" or #families==1) then return true end
    end
    return false
end
function E.nutritious(text)
    local n=norm(text)
    return contains(n,"well fed") or contains(n,"well-fed") or contains(n,"nutritious")
        or contains(n,"experience gained") or contains(n,"experience from kills") or contains(n,"xp gain")
end
-- Nutritious Food is a short eating/trigger aura in Forever; it is NOT
-- the final Well Fed effect. Never hide a food reminder based on eating.
function E.wellFed(name)
    if type(name)~="string" or (issecretvalue and issecretvalue(name)) then return false end
    local n=norm(name)
    return n=="well fed" or n=="well-fed" or n:match("^well fed%s*[:%-]")~=nil or n:match("^well%-fed%s*[:%-]")~=nil
end
-- A stat-oriented levelling shortlist. A higher-scoring scanned food can win.
E.food={
 {1,"Roasted Boar Meat","str",1},{1,"Spiced Wolf Meat","agi",1},{1,"Herb Baked Egg","sta",1},{1,"Crispy Bat Wing","int",1},
 {5,"Dry Pork Ribs","str",3},{5,"Coyote Steak","agi",3},{5,"Redridge Goulash","int",3},{5,"Longjaw Mud Snapper","ap",10},
 {15,"Lean Venison","str",5},{15,"Lean Wolf Steak","agi",5},{15,"Curiously Tasty Omelet","sta",5},{15,"Roast Raptor","int",5},
 {25,"Hot Wolf Ribs","agi",10},{25,"Heavy Kodo Stew","sta",10},{25,"Spiced Chili Crab","int",10},{25,"Mithril Head Trout","ap",20},
 {35,"Savory Stag Sliders","str",15},{35,"Tender Wolf Steak","agi",15},{35,"Monster Omelet","sta",15},
 {35,"Runn Tum Tuber Surprise","int",15},{35,"Poached Sunscale Salmon","ap",40},{35,"Nightfin Soup","sp",22},
 {45,"Swiftstrike Steak","agi",20},{45,"Smoked Desert Dumplings","str",20},{45,"Savory Turtle Stew","sta",20},
 {45,"Soaring Pamplona","int",20},{45,"Sage's Tea","heal",44},{45,"Baked Salmon","sp",28},
}
E.byFood={}
for _,v in ipairs(E.food) do E.byFood[norm(v[2])]=v end
E.stat={str="strength",agi="agility",int="intellect",sta="stamina",ap="attack power",sp="spell power",heal="healing power",
    spi="spirit",crit="critical strike",spellcrit="critical strike",mp5="mana regeneration",hp5="health regeneration",hp="health",armor="armor"}
