-- Stable per-card spell actions. Never change protected attributes because
-- an aura appeared, a cooldown ended, or a teammate's health changed.
local _,A=...
if not A.active then return end
local layouts={
 DRUID={{"Curse",2},{"Poison",3}},
 MAGE={{"Curse",2}},
 PRIEST={{"Magic",2},{"Disease",3}},
 PALADIN={{"Magic",2},{"Poison",3},{"Disease",4}},
 SHAMAN={{"Poison",2},{"Disease",3},{"Curse",4}},
 WARLOCK={{"Magic",2}},
}
local full={[2]="Right-click",[3]="Middle-click",[4]="Mouse 4"}
local short={[2]="Right",[3]="Middle",[4]="M4"}
function A.partyDispelPlan()
    local plan,map,byName={}, {}, {}
    if not A.enabled("partyClicks") or not A.enabled("partyDispelClicks") then return plan,map end
    local kinds=A.dispelKinds()
    local names=A.dispelNames or {}
    for _,v in ipairs(layouts[A.class] or {}) do
        local kind,button=v[1],v[2]
        local name=names[kind]
        if kinds[kind] and name then
            local entry=byName[name]
            if not entry then
                -- Paladin Cleanse is one action for every supported type.
                -- At lower levels Purify uses right click rather than leaving a gap.
                if A.class=="PALADIN" then button=2+#plan end
                entry={button=button,name=name,id=kinds[kind],full=full[button],short=short[button],kinds={}}
                plan[#plan+1]=entry byName[name]=entry
            end
            entry.kinds[kind]=true map[kind]=entry
        end
    end
    return plan,map
end
function A.partyDispelSignature(plan)
    local keys={}
    for _,e in ipairs(plan) do keys[#keys+1]=e.button..":"..e.name..":"..tostring(e.id) end
    return table.concat(keys,"|")
end
function A.bindPartyDispels(a,plan,map)
    if InCombatLockdown() then return false end
    local b=a.button
    -- No fallback to the selected target or the player. Native spell action
    -- on an explicit party unit; the game decides range, form and cooldown.
    for i=2,4 do
        b:SetAttribute("type"..i,nil)
        b:SetAttribute("spell"..i,nil)
        b:SetAttribute("unit"..i,a.unit)
        b:SetAttribute("checkselfcast"..i,false)
        b:SetAttribute("checkfocuscast"..i,false)
        b:SetAttribute("checkmouseovercast"..i,false)
    end
    b:SetAttribute("shift-type2",nil)
    b:SetAttribute("shift-spell2",nil)
    for _,e in ipairs(plan) do
        b:SetAttribute("type"..e.button,"spell")
        b:SetAttribute("spell"..e.button,e.name)
    end
    a.dispelActions=plan a.dispelMap=map
    return true
end
function A.partyDispelHint(a,kind)
    local e=kind and a.dispelMap and a.dispelMap[kind]
    if not e or not A.enabled("partyClicks") or not A.enabled("partyDispelClicks") then return end
    -- If the actual learned action changed while in combat, don't advertise
    -- a stale button as if it were the new spell.
    if not A.dispelNames or A.dispelNames[kind]~=e.name or not A.dispelKinds()[kind] then return end
    return e.short
end

-- The card is already a protected unit button. Explicit modifier-specific
-- actions coexist with its normal target, heal and dispel bindings.
function A.partyBuffSignature(plan,modifier)
    local keys={modifier or ""}
    for _,e in ipairs(plan) do keys[#keys+1]=e.button..":"..e.spell..":"..e.unit end
    return table.concat(keys,"|")
end
function A.bindPartyBuffs(a,plan,modifier,quickHeal)
    if InCombatLockdown() then return false end
    local b=a.button
    for _,prefix in ipairs({"alt-","ctrl-","shift-"}) do
        for i=1,2 do
            b:SetAttribute(prefix.."type"..i,nil)
            b:SetAttribute(prefix.."spell"..i,nil)
            b:SetAttribute(prefix.."macrotext"..i,nil)
            b:SetAttribute(prefix.."unit"..i,nil)
            b:SetAttribute(prefix.."checkselfcast"..i,false)
            b:SetAttribute(prefix.."checkfocuscast"..i,false)
            b:SetAttribute(prefix.."checkmouseovercast"..i,false)
        end
    end
    -- Keep the existing optional shortcut and never compete with it.
    if quickHeal then
        b:SetAttribute("shift-type1","spell")
        b:SetAttribute("shift-spell1","Rejuvenation")
        b:SetAttribute("shift-unit1",a.unit)
    end
    local active={}
    if #plan>0 and (modifier=="alt" or modifier=="ctrl" or modifier=="shift" and not quickHeal) then
        local prefix=modifier.."-"
        -- Unassigned primary/secondary clicks must not fall through to a
        -- different action (such as a dispel) under the chosen modifier.
        for i=1,2 do b:SetAttribute(prefix.."type"..i,"none") end
        for _,e in ipairs(plan) do
            if (e.button==1 or e.button==2) and
               (e.unit==a.unit or (A.class=="WARRIOR" and e.unit=="player")) then
                local i=e.button
                -- Explicit target, with no selected-target/self fallback.
                -- The client decides actual range, cooldown, form and mana.
                b:SetAttribute(prefix.."unit"..i,e.unit)
                b:SetAttribute(prefix.."type"..i,"spell")
                b:SetAttribute(prefix.."spell"..i,e.spell)
                active[#active+1]=e
            end
        end
    end
    a.buffActions=active
    a.buffModifier=#active>0 and modifier or nil
    return true
end
function A.partyBuffCardHint(a,need)
    if not need or not A.enabled("partyClicks") or not A.enabled("checkBuff") then return end
    -- The exact pre-bound spell is advertised, not a dynamically selected
    -- alternative after a reagent/roster change. Uncertain aura state stays
    -- marked with ?, while the player may still use a fixed manual action.
    for _,e in ipairs(a.buffActions or {}) do
        if e.family==need.family and e.spell==need.spell and e.unit==need.unit then
            return e
        end
    end
end
