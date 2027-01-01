local _,A=...
if not A.active then return end

-- A warning about the pack, never an overlay on a nameplate.
local tank=A.module("tank",182,36,"Bear watch")
local state=A.label(tank,13,"TOP",0,-2)
local action=A.label(tank,11,"BOTTOM",0,2)
action:SetTextColor(.92,.96,1)
local function tell(title,hint,ok)
    state:SetText(title)
    state:SetTextColor(ok and .38 or 1,ok and 1 or .66,.40)
    action:SetText(hint)
    tank:Show()
end
function A.bearWatch()
    local mode=A.db.tankMode
    if not A.druid or mode=="Off" then tank:Hide() return end
    if A.demo then tell("1 on party","Check loose mob  /  Growl") return end
    local form=A.form()
    if (form~=5 and form~=8) or not A.busy() or A.quiet() or A.pvp or IsInRaid() then tank:Hide() return end
    local group=GetNumSubgroupMembers()
    local held,close,other,looking=0,0,0,0
    local function check(u)
        if not A.enemy(u) then return end
        local human=UnitIsPlayer(u)
        if not A.safe(human) or human or (UnitPlayerControlled and A.good(UnitPlayerControlled(u))) then return end
        local status
        if UnitThreatSituation then
            local ok,v=pcall(UnitThreatSituation,"player",u)
            if ok and A.safe(v) then status=v end
        end
        if status==3 then held=held+1 return end
        if status==2 then close=close+1 return end
        if not A.good(UnitAffectingCombat(u)) then return end
        local t=u.."target"
        if not A.good(UnitExists(t)) then return end
        for i=1,group do
            if A.good(UnitIsUnit(t,"party"..i)) then
                if status==0 or status==1 then other=other+1 else looking=looking+1 end
                return
            end
        end
    end
    local targetSeen,any=false,false
    for u in pairs(A.plates) do
        local ok,same=pcall(UnitIsUnit,u,"target")
        if ok and A.safe(same) and same then targetSeen=true
        else
            any=true
            pcall(check,u)
        end
    end
    if targetSeen or not any or (held+close+other+looking==0) then pcall(check,"target") end
    if other>0 then tell(other.." off you","Check loose mob  /  Growl")
    elseif looking>0 then tell(looking.." targeting party","Check target before Growl")
    elseif close>0 then tell(close.." contested","Build threat on that mob")
    elseif mode=="Summary" and held>0 then tell(held.." held","Readable threats only",true)
    else tank:Hide() end
end

-- Read-only talent card. Scores are priorities, never point requirements.
local talents={
    {"Ferocity",3,3,3,"Cheaper core attacks leave resources for your next move."},
    {"Furor",3,2,2,"Useful if you switch forms often to heal or escape."},
    {"Feral Swiftness",3,3,2,"Close gaps and spend less time travelling between pulls."},
    {"Feral Instinct",2,1,3,"Stronger Swipe helps hold packs. Prowl is harder to detect."},
    {"Brutal Impact",3,1,2,"Longer stuns help with enemy casts and setting up kills."},
    {"Thick Hide",2,1,3,"Armour helps against physical hits when you tank."},
    {"Shredding Attacks",2,3,2,"Better value when your partner holds mobs facing away."},
    {"Savage Fury",3,3,3,"Improves damage on attacks shared across both roles."},
    {"Feral Charge",3,1,3,"Use the gap closer to catch enemies or pick up a runner."},
    {"Sharpened Claws",2,3,2,"Crit improves damage in both forms."},
    {"Predatory Strikes",2,3,2,"Attack power scales as you level."},
    {"Lacerate",1,1,3,"Build threat on a durable target. A short pull may end before the bleed ticks."},
    {"Predatory Discipline",2,3,1,"Preserves extra energy when you use Ferocious Bite."},
    {"Blood Frenzy",2,3,2,"Extra resources from critical hits reward frequent attacks."},
    {"Leader of the Pack",3,3,3,"Nearby party members also benefit from the crit bonus."},
    {"Natural Instinct",3,3,2,"Boosts melee critical damage and helps with off-healing."},
    {"Rend and Tear",2,3,2,"Stronger melee abilities on bleeding enemies reward bleed uptime."},
    {"Primal Bite",1,1,3,"Strong Bear priority. Keep rage available for it."},
    {"Natural Reaction",2,1,3,"A defensive choice when you spend most of the pull in Bear."},
    {"Shifting Power",3,3,1,"Trade mana for Cat energy. Leave enough mana to escape or heal."},
    {"Heart of the Wild",3,3,3,"Restoration tree. Useful for both Cat damage and Bear stamina."}
}
A.talentList=talents
-- Pull the player's own spell totals only on request, after combat.
local function getReport(overall)
    if A.busy() or not A.db.review then return end
    local dm=C_DamageMeter
    if not dm or not dm.GetCombatSessionSourceFromType then return end
    local guid=A.good(UnitGUID("player"))
    if not guid then return end
    local sessionType=overall and 0 or 1
    local src=A.good(dm.GetCombatSessionSourceFromType(sessionType,0,guid))
    local spells=src and A.good(src.combatSpells)
    if type(spells)~="table" then return end
    local report={total=0,rows={},byName={}}
    for _,s in ipairs(spells) do
        if not A.safe(s) or not A.safe(s.totalAmount) or not A.safe(s.spellID) then return end
        local v,id=s.totalAmount,s.spellID
        if type(v)=="number" and v>0 then
            local name
            if id==6603 then name="Auto attack"
            elseif id and id>0 and C_Spell and C_Spell.GetSpellName then name=A.good(C_Spell.GetSpellName(id)) end
            name=name or ("Spell "..(id or "?"))
            local row=report.byName[name]
            if not row then row={name=name,value=0} report.rows[#report.rows+1]=row report.byName[name]=row end
            row.value=row.value+v
            report.total=report.total+v
        end
    end
    if report.total<=0 then return end
    table.sort(report.rows,function(a,b) if a.value==b.value then return a.name<b.name end return a.value>b.value end)
    if dm.GetCombatSessionFromType then
        local ok,data=pcall(dm.GetCombatSessionFromType,sessionType,0)
        local sec=ok and A.good(data) and A.good(data.durationSeconds)
        if type(sec)=="number" and sec>0 then report.seconds=sec report.dps=report.total/sec end
    end
    return report
end
function A.readReport(overall)
    local ok,result=pcall(getReport,overall)
    if ok then return result end
end
function A.advice(r)
    local seen=r.byName
    if not A.pointsClass then
        return "Compare damage over similar fights with the same buffs and target count."
    end
    if A.rogue then
        if seen["Sinister Strike"] and not seen.Eviscerate then
            return "Sinister Strike landed. Try Eviscerate while the mob still has enough health to take it."
        end
        return "Compare finishers on similar mobs. Save energy for Kick against casters."
    end
    if seen.Maul or seen.Swipe or seen.Lacerate or seen["Primal Bite"] then
        if seen.Maul and not seen.Swipe then return "If this was a pack, try Swipe early. Spend spare rage on Maul after securing the pack." end
        return "On packs, spread threat with Swipe. Keep rage for Primal Bite if learned. Use Maul with spare rage."
    end
    if seen.Claw and not seen.Shred then
        return "Claw landed but no Shred. When your partner holds the mob, try Shred from behind and compare DPS."
    end
    if seen.Rip and r.seconds and r.seconds<12 then
        return "Short fight with Rip. Test direct damage on the next similar mob. Bleeds need time to tick."
    end
    if seen.Shred then return "Shred landed. Compare several similar pulls from behind with your usual frontal attacks." end
    return "Try changing one ability on similar mobs. Compare DPS across several fights with the same buffs."
end
