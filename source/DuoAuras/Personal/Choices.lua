local _,B=...
local M=B
if B.isAuraBundle then M=B.personal if not M then return end end
local E=M.effects
-- Ranked by the selected role. Two automatic elixir families at most.
-- Always reserve a slot for the automatic choice even while it is active,
-- so new icons don't keep appearing as the player finishes buffing.
local preferences={
    agility={"agility","attack power","strength","health regeneration"},
    melee={"strength","attack power","agility","health regeneration"},
    caster={"spell power","intellect","mana regeneration","spirit"},
    heal={"healing power","mana regeneration","intellect","spirit","spell power"},
    tank={"health","armor","stamina","health regeneration","agility"},
}
local function order(role,f)
    for i,name in ipairs(preferences[role] or {}) do if name==f then return i end end
    return 99
end
local function better(a,b)
    if a.score~=b.score then return a.score>b.score end
    if a.name~=b.name then return a.name<b.name end
    return a.id<b.id
end
function M.selectGroups(d,groups,active,coverage,renewalContext)
    local suggested=d.watchMode=="suggested"
    local ready={}
    for k,g in pairs(groups) do
        local pin=d.pin[k]
        -- The pet picker must always retain all learned options. A stone
        -- pin from an old rank cannot block the next rank after training.
        if k=="Pet" or k=="Soulstone" or k=="soulstone" or k=="Healthstone" then pin=nil end
        -- A favourite orders the hand menu. It never removes other poisons.
        local favourite
        for _,v in ipairs(g.list) do
            if g.hand and v.poison then favourite=pin pin=nil break end
        end
        if pin and g.list[1] and g.list[1].spell then
            local found=false
            for _,v in ipairs(g.list) do if v.id==pin then found=true break end end
            if not found then d.pin[k]=nil pin=nil end
        end
        local chosen={}
        local special=k:find("^buff%-")
        local best,learned
        for _,v in ipairs(g.list) do
            if suggested and not pin and special and not d.noLearn and d.learnedUses and d.learnedUses[v.id]
                and d.itemWatch[v.id]==nil and (not learned or better(v,learned)) then learned=v end
            if v.poison or pin==v.id or not pin and (not suggested or v.spell or v.stone or d.itemWatch[v.id]==true) then
                chosen[#chosen+1]=v
            elseif not pin and (not best or better(v,best)) then best=v end
        end
        -- Never silently fall back to an unrelated bottle when a
        -- favourite runs out. Explicit inclusions replace the auto pick.
        if #chosen==0 and (learned or best) then chosen[1]=learned or best end
        table.sort(chosen,better)
        if favourite then
            for i,v in ipairs(chosen) do
                if v.id==favourite then table.insert(chosen,1,table.remove(chosen,i)) break end
            end
        end
        if chosen[1] then
            g.list=chosen
            g.manual=pin~=nil or d.itemWatch[chosen[1].id]==true or chosen[1]==learned
            g.rank=special and order(d.role,chosen[1].families[1]) or 0
            if not suggested or g.rank<99 or g.manual then ready[#ready+1]=g end
        end
    end
    table.sort(ready,function(a,b)
        if a.manual~=b.manual then return a.manual end
        if a.rank~=b.rank then return a.rank<b.rank end
        if a.list[1].score~=b.list[1].score then return a.list[1].score>b.list[1].score end
        return a.key<b.key
    end)
    local list,watch,auto,claimed={},{},0,{}
    for _,g in ipairs(ready) do
        local extra=suggested and g.rank>0 and not g.manual
        if not extra or auto<2 then
            local eligible,renewing={},{}
            local renewals=E.groupRenewals(g,renewalContext)
            for _,v in ipairs(g.list) do
                if not v.spell then M.suggested[v.id]=true end
                if renewals[v.id] and not E.conflicts(claimed,v.families) then
                    renewing[#renewing+1]=v
                elseif not active[g.key] and not E.conflicts(coverage,v.families) and not E.conflicts(claimed,v.families) then
                    eligible[#eligible+1]=v
                end
            end
            if extra then auto=auto+1 end
            if #renewing>0 then
                -- Renew the actual active item rather than spending some
                -- unrelated alternative. Class variants keep their usual
                -- menu/pin behaviour unless a single choice is available.
                if g.auraNames and g.activeName and not d.pin[g.key] then
                    for j,v in ipairs(renewing) do
                        if v.name==g.activeName and not v.name:find("^Prayer of ")
                            and not v.name:find("^Greater Blessing of ") and v.name~="Gift of the Wild"
                            and v.name~="Arcane Brilliance" then
                            renewing={v} break
                        end
                    end
                end
                eligible=renewing
                g.renewal=renewals[eligible[1].id]
            end
            if #eligible>0 then
                g.list=eligible
                list[#list+1]=g
                for _,v in ipairs(eligible) do E.mark(claimed,v.families) end
            elseif E.isMaintainedObservation(g,renewalContext) then
                -- Keep the selected, covered group in the combat snapshot.
                -- This allows it to become due/expire while fighting.
                watch[#watch+1]=g
            end
        end
    end
    for _,g in ipairs(list) do
        local v=g.list[1]
        -- Keep the first click point for simple self-buffs. Pet swaps,
        -- weapon selection, stones, eating and menus are deliberate actions.
        g.repeatable=(#g.list==1 or d.pin[g.key]==v.id) and not g.hand
            and ((v.spell and not v.noTarget) or (v.self and v.families~=nil)) or false
    end
    table.sort(list,function(a,b)
        if a.repeatable~=b.repeatable then return a.repeatable end
        return a.key<b.key
    end)
    return list,watch
end

-- A stock change is not sufficient proof of personal use (trades, AH, bank).
-- Match an item to a newly gained player aura, allowing either event order.
local counts,previous,spent,gained,casts={},{},{},{},{}
function M.resetUseHistory()
    counts,previous,spent,gained,casts={},{},{},{},{}
end
function M.usedSpell(id)
    if type(id)=="number" and not (issecretvalue and issecretvalue(id)) then casts[id]=GetTime() end
end
local function stock(id)
    local get=C_Item and C_Item.GetItemCount or GetItemCount
    if not get then return end
    local ok,v=pcall(get,id,false,false)
    if ok and not (issecretvalue and issecretvalue(v)) and type(v)=="number" then return v end
end
function M.observeUses(d,auras)
    if d.noLearn or d.watchMode=="selected" then M.resetUseHistory() return end
    local now=GetTime()
    for _,history in ipairs({spent,gained,casts}) do
        for k,t in pairs(history) do if now-t>4 then history[k]=nil end end
    end
    local have={}
    for _,a in ipairs(auras) do
        if a.spellId and a.spellId~=0 then have[a.spellId]=true end
        if a.name then have[E.norm(a.name)]=true end
    end
    local nextCounts,nextActive={},{}
    for id,v in pairs(d.catalog) do
        if v.learnable and (M.bag[id] or counts[id] or spent[id]) then
            local count=stock(id)
            if count and counts[id] and count<counts[id] then spent[id]=now end
            local active=have[v.sid] or have[E.norm(v.spell)] or have[E.norm(v.name)]
            if not active and v.scroll then
                local stat=v.families[1]
                for _,suffix in ipairs({""," ii"," iii"," iv"," v"," vi"}) do
                    if have[stat..suffix] then active=true break end
                end
            end
            if active and previous[id]==false then gained[id]=now end
            if gained[id] and (spent[id] or (count==nil and casts[v.sid])) then
                if d.itemWatch[id]==nil and not d.hide[v.key] and not d.pin[v.key] then d.learnedUses[id]=true end
                spent[id],gained[id]=nil,nil
            end
            if M.bag[id] then nextCounts[id]=count nextActive[id]=not not active
            elseif spent[id] then nextActive[id]=not not active end
        end
    end
    counts,previous=nextCounts,nextActive
end
