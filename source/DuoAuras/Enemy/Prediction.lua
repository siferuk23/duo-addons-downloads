-- Advisory, deliberately fail-closed. Never reconstruct private combat data.
local _,B=...
local M=B
if B.isAuraBundle then M=B.enemy if not M then return end end
local function read(v)
    if issecretvalue and issecretvalue(v) then return nil end
    return v
end
local function query(fn,...)
    if type(fn)~="function" then return nil end
    local ok,v=pcall(fn,...)
    if ok then return read(v) end
end
local function number(v)
    v=read(v)
    if type(v)=="number" and v==v and v>=0 and v<math.huge then return v end
end
local function parse(text)
    if type(read(text))~="string" then return nil end
    -- Gun-shy grammar: an explicit per-tick damage line from the actual
    -- aura, not estimated spell rank damage or a whole spell's initial hit.
    local s=text:lower():gsub(",","")
    local dmg,period=s:match("(%d+)%s*[%a%s]*damage%s+every%s+(%d+%.?%d*)%s+sec")
    if not dmg or s:find("chance",1,true) or s:find("increas",1,true) or s:find("decreas",1,true) or s:find(" to ",1,true) and s:match("%d+%s+to%s+%d+") then return nil end
    -- Reject variable ranges, ramping, fractional ticks and vague descriptions.
    if s:match("%d+%s*[-–]%s*%d+") or s:find(" between ",1,true) or s:find(" up to ",1,true) then return nil end
    dmg,period=tonumber(dmg),tonumber(period)
    if dmg and dmg>0 and period and period>=1 and period<=10 then return dmg,period end
end
M.parseTickDamage=parse
local function ticks(u,e,now)
    if not e.instance or e.group~="damage" or e.untimed then return nil end
    local left=number(e.finish) and e.finish-now
    if not left or left<=0 or left>120 then return nil end
    local api=C_TooltipInfo and C_TooltipInfo.GetUnitAuraByAuraInstanceID
    local tooltip=query(api,u,e.instance,"HARMFUL")
    local lines=type(tooltip)=="table" and read(tooltip.lines)
    if type(lines)~="table" then return nil end
    local damage,period
    for _,row in ipairs(lines) do
        row=read(row)
        if type(row)=="table" then
            local a,b=parse(row.leftText)
            if a then
                if damage and (a~=damage or b~=period) then return nil end
                damage,period=a,b
            end
        end
    end
    if not damage then return nil end
    -- Don't count a potentially ambiguous final tick; assume each full tick
    -- lands at the latest possible point in its interval and reduce by 25%.
    local count=math.max(0,math.floor(left/period)-1)
    damage=math.floor(damage*.75)
    if damage<1 or count<1 then return nil end
    return damage,period,count
end
function M.estimateDamage(hp,absorb,events)
    hp,absorb=number(hp),number(absorb)
    if not hp or hp<=0 or not absorb or type(events)~="table" then return nil end
    local total=0
    table.sort(events,function(a,b) return a.at<b.at end)
    for _,e in ipairs(events) do
        total=total+e.damage
        if total>=hp+absorb then return math.max(1,math.ceil(e.at)) end
    end
end
function M.prediction(u,effects,now)
    if query(UnitCanAttack,"player",u)~=true or query(UnitIsPlayer,u)~=false or query(UnitIsDeadOrGhost,u)~=false then return nil end
    local class=query(UnitClassification,u)
    if class~="normal" and class~="trivial" and class~="minus" then return nil end
    local hp=number(query(UnitHealth,u))
    local max=number(query(UnitHealthMax,u))
    local shield=number(query(UnitGetTotalAbsorbs,u))
    if not hp or not max or hp<=0 or max<=0 or not shield or hp>=max then return nil end
    local schedule={}
    for _,e in ipairs(effects) do
        local damage,period,count=ticks(u,e,now)
        if damage then for i=1,count do schedule[#schedule+1]={at=i*period,damage=damage} end end
    end
    return M.estimateDamage(hp,shield,schedule)
end
function M.predictionText(seconds)
    return seconds and ("~kill "..seconds.."s") or nil
end
-- Separate public-data-only scan for native combat rows. Only verified
-- personal auras, no casts or inaccessible data, no secret decoding.
function M.publicPrediction(u,now,d)
    if not d or d.noPrediction or d.disabled.damage then return nil end
    if C_Secrets and C_Secrets.ShouldAurasBeSecret and query(C_Secrets.ShouldAurasBeSecret)~=false then return nil end
    local api=C_UnitAuras and C_UnitAuras.GetAuraDataByIndex
    if not api then return nil end
    local effects={}
    for i=1,64 do
        local ok,a=pcall(api,u,i,"HARMFUL|PLAYER")
        if not ok or (issecretvalue and issecretvalue(a)) then return nil end
        if not a then break end
        if type(a)=="table" then
            local name=M.canonical(read(a.name),read(a.spellId))
            if type(name)=="string" and M.dotSpells[name] and not M.auraGroups[name] and not d.hide[name:lower()] and read(a.sourceUnit)=="player" and read(a.isHarmful)==true then
                effects[#effects+1]={instance=number(a.auraInstanceID),finish=number(a.expirationTime),group="damage"}
            end
        end
    end
    return M.prediction(u,effects,now)
end
