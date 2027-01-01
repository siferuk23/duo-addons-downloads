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
