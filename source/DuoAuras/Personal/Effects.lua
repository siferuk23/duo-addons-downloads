local _,B=...
local M=B
if B.isAuraBundle then M=B.personal if not M then return end end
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
function E.restOnly(text)
    if type(text)~="string" then return false end
    local n=norm(text)
    for _,phrase in ipairs({"seated","sitting","sit down","out of combat","outside combat","not in combat",
        "cannot be used in combat","can't be used in combat","cannot use in combat",
        "cannot be used while in combat","can't be used while in combat"}) do
        if contains(n,phrase) then return true end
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

-- Renewal timers use actual, public aura duration and expiration data.
-- The last 10% (capped at 120 seconds by default) scales with the buff;
-- permanent or restricted durations never acquire an invented timer.
local function plain(v)
    if issecretvalue and issecretvalue(v) then return nil end
    return v
end
local function number(v)
    v=plain(v)
    if type(v)=="number" and v==v and v~=math.huge and v~=-math.huge then return v end
end
E.publicValue=plain
function E.readAura(v,fallbackName,fallbackID)
    v=plain(v)
    if type(v)~="table" then return nil end
    local name=plain(v.name)
    if type(name)~="string" then name=plain(fallbackName) end
    local id=number(v.spellId) or number(v.spellID) or number(fallbackID)
    if type(name)~="string" and not id then return nil end
    return {name=name,spellId=id,instance=number(v.auraInstanceID),
        duration=number(v.duration),expirationTime=number(v.expirationTime)}
end
function E.addAura(list,a)
    if not a then return end
    -- Enumeration and targeted lookup can return the same aura. Preserve
    -- real separate instances and prefer the observation with timing.
    for _,old in ipairs(list) do
        local same=old.instance and a.instance and old.instance==a.instance
        if not same and not (old.instance and a.instance) and
            (old.name and old.name==a.name or old.spellId and old.spellId==a.spellId) then
            same=not old.expirationTime or not a.expirationTime or old.expirationTime==a.expirationTime
        end
        if same then
            if not old.duration then old.duration=a.duration end
            if not old.expirationTime then old.expirationTime=a.expirationTime end
            if not old.body then old.body=a.body end
            return old
        end
    end
    list[#list+1]=a
    return a
end
function E.renewalLimit(d)
    local v=number(d and d.renewalMax)
    if not v then return 120 end
    return math.max(0,math.min(300,v))
end
function E.renewalWindow(a,d,now)
    local duration,expiry=number(a and a.duration),number(a and a.expirationTime)
    if not duration or duration<=0 or not expiry or expiry<=now then return end
    local lead=math.min(E.renewalLimit(d),duration*.10)
    if lead<=0 then return end
    return expiry,expiry-lead
end
function E.renewalExpiry(a,d,now)
    local expiry,start=E.renewalWindow(a,d,now)
    if expiry and now>=start then return expiry end
end
function E.renewalText(expiry,now)
    if not expiry then return "" end
    local n=math.max(0,math.ceil(expiry-now))
    if n>=60 then return string.format("%d:%02d",math.floor(n/60),n%60) end
    return n.."s"
end
function E.matchesItemAura(a,item)
    if not a or not item then return false end
    local n=norm(a.name)
    if item.auraID and a.spellId then return item.auraID==a.spellId end
    return n~="" and (n==norm(item.auraName) or n==norm(item.name))
end
local function equivalentItemAura(a,item,g,d)
    if E.matchesItemAura(a,item) then return true end
    -- An equivalent rank previously consumed may be out of stock.
    -- Match only catalogued effects of the same selected family/set,
    -- not unrelated procs or merely similar stat names.
    for _,v in pairs(d.catalog or {}) do
        if v.key==g.key and v.families and item.families and #v.families==#item.families
            and E.matchesItemAura(a,{auraID=v.sid,auraName=v.spell,name=v.name}) then
            local covered={}
            E.mark(covered,v.families)
            if E.covered(covered,item.families) then return true end
        end
    end
    return false
end
function E.matchedRenewal(auras,match,d,now)
    local latest,found
    for _,a in ipairs(auras or {}) do
        if match(a) then
            found=true
            local expiry=E.renewalExpiry(a,d,now)
            -- A matching longer-lasting, permanent or unreadable aura
            -- is still coverage. Do not force a premature renewal.
            if not expiry then return nil end
            latest=math.max(latest or 0,expiry)
        end
    end
    return found and latest or nil
end
local weaponHistory={}
function E.weaponState(now)
    local out={}
    if type(GetWeaponEnchantInfo)~="function" then return out end
    local ok,mh,mt,_,mid,oh,ot,_,oid=pcall(GetWeaponEnchantInfo)
    if not ok then return out end
    for _,v in ipairs({{16,mh,mt,mid},{17,oh,ot,oid}}) do
        local active,ms=plain(v[2]),number(v[3])
        if type(active)=="boolean" then
            local expiry=active and ms and ms>0 and now+ms/1000 or nil
            local old,id=weaponHistory[v[1]],number(v[4])
            if expiry then
                -- Observe a new application (or an initial existing
                -- enchant). Its first observed remaining time is a lower
                -- bound on length, never an assumed full duration.
                if not old or math.abs(expiry-old.expiry)>2 or id and old.id and id~=old.id then
                    old={expiry=expiry,observed=ms/1000,id=id}
                    weaponHistory[v[1]]=old
                else
                    old.expiry=expiry old.observed=math.max(old.observed,ms/1000)
                end
            elseif not active then
                weaponHistory[v[1]]=nil old=nil
            end
            out[v[1]]={active=active,expiry=expiry,observed=expiry and old and old.observed or nil}
        end
    end
    return out
end
function E.weaponRenewal(w,d,now)
    -- The weapon API exposes remaining time, not original duration. Use
    -- the largest observed remaining value, a conservative lower bound.
    -- This gives shorter imbues a shorter warning without guessing.
    local limit=math.min(w and w.observed and w.observed*.10 or 0,E.renewalLimit(d))
    if w and w.active and w.expiry and w.expiry>now and w.expiry-now<=limit then return w.expiry end
end
function E.renewalContext(auras,d,now,weapons)
    local stable={}
    for _,a in ipairs(auras) do if not E.renewalExpiry(a,d,now) then stable[#stable+1]=a end end
    return {auras=auras,db=d,now=now,weapons=weapons or {},stable=E.active(stable,d.catalog)}
end
function E.groupRenewals(g,ctx)
    local out={}
    if not ctx or E.renewalLimit(ctx.db)<=0 then return out end
    local auras,d,now=ctx.auras,ctx.db,ctx.now
    local expiry
    if g.hand then
        expiry=E.weaponRenewal(ctx.weapons[g.hand],d,now)
    elseif g.key=="food" then
        expiry=E.matchedRenewal(auras,function(a) return E.wellFed(a.name) end,d,now)
    elseif g.auraNames then
        expiry=E.matchedRenewal(auras,function(a)
            for _,n in ipairs(g.auraNames) do if a.name==n then return true end end
        end,d,now)
    end
    for _,item in ipairs(g.list or {}) do
        local value=expiry
        if not value and item.families and not E.conflicts(ctx.stable,item.families) then
            value=E.matchedRenewal(auras,function(a) return equivalentItemAura(a,item,g,d) end,d,now)
        end
        if value then out[item.id]=value end
    end
    return out
end
function E.isMaintainedObservation(g,ctx)
    if not ctx then return false end
    if g.key=="food" or g.hand or g.auraNames then return true end
    for _,item in ipairs(g.list or {}) do
        if item.families then
            for _,a in ipairs(ctx.auras) do if equivalentItemAura(a,item,g,ctx.db) then return true end end
        end
    end
    return false
end
function E.nextRenewalCheck(ctx)
    if not ctx or E.renewalLimit(ctx.db)<=0 then return end
    local now,nextAt=ctx.now,nil
    local function consider(t)
        if t and t>now then nextAt=math.min(nextAt or t,t) end
    end
    for _,a in ipairs(ctx.auras) do
        local expiry,start=E.renewalWindow(a,ctx.db,now)
        consider(start) consider(expiry)
    end
    for _,w in pairs(ctx.weapons) do
        if w.active and w.expiry then
            consider(w.expiry-math.min(w.observed and w.observed*.10 or 0,E.renewalLimit(ctx.db)))
            consider(w.expiry)
        end
    end
    return nextAt and nextAt+.05 or nil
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
