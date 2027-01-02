local EnemyAuras=(DuoAuras and DuoAuras.enemy) or DuoDots
local PersonalAuras=(DuoAuras and DuoAuras.personal) or DuoSupplies
local function enemyDB() return EnemyAuras and EnemyAuras.settingsData and EnemyAuras.settingsData() or DuoDotsDB or {} end
local function personalDB() return PersonalAuras and PersonalAuras.settingsData and PersonalAuras.settingsData() or DuoSuppliesDB or {} end
local _,A=...
if not A.active then return end
local panel=CreateFrame("Frame","DuoHUDSettingsPanel",UIParent)
A.panel=panel
panel:Hide()
panel:SetSize(548,484)
panel:SetFrameStrata("DIALOG")
panel:SetPoint("CENTER",UIParent,"CENTER",0,0)
panel:SetClampedToScreen(true)
panel:SetMovable(true)
panel:EnableMouse(true)
panel:RegisterForDrag("LeftButton")
panel:SetScript("OnDragStart",panel.StartMoving)
panel:SetScript("OnDragStop",panel.StopMovingOrSizing)
A.paint(panel,"BACKGROUND",.036,.052,.067,.99)
if UISpecialFrames then table.insert(UISpecialFrames,"DuoHUDSettingsPanel") end
local function text(size,x,y,s)
    local t=A.label(panel,size,"TOPLEFT",x,-y,"LEFT")
    t:SetText(s)
    return t
end
local title=text(21,19,14,"Duo HUD")
title:SetTextColor(.42,.97,.78)
local mode=text(12,141,21,"")
local function button(parent,x,y,w,h,caption,fn)
    local b=A.box(parent,"Button",w,h)
    b:SetPoint("TOPLEFT",parent,"TOPLEFT",x,-y)
    b.bg=A.paint(b,"BACKGROUND",.102,.15,.19,1)
    local hl=A.paint(b,"HIGHLIGHT",.45,1,.89,.13)
    b.txt=A.label(b,12,"CENTER",0,0)
    b.txt:SetText(caption)
    if w==50 then b.txt:SetFont(STANDARD_TEXT_FONT,10,"OUTLINE") end
    b:SetScript("OnClick",function() if not InCombatLockdown() then fn() end end)
    return b
end
button(panel,494,12,36,26,"X",function() panel:Hide() end)
local done=button(UIParent,0,0,167,30,"Save positions",function() A.editMode("off") end)
done:ClearAllPoints() done:SetPoint("BOTTOM",UIParent,"BOTTOM",0,85)
done:SetFrameStrata("DIALOG") done:Hide()
A.moveButton=done
local current,page=A.pointsClass and 1 or 2,1
local report,reference,overall
local function review()
    report=A.readReport(overall)
    page=1
end
local render
local tabs,rows={},{}
for i,t in ipairs({A.pointsClass and "Points" or "Display","Buffs","Elixirs","PvP","Bars","Tools","Damage","XP + kit","Party","Timers"}) do
    local id=i
    tabs[i]=button(panel,18+(i-1)*51.5,52,50,30,t,function() current=id page=1 if id==7 then review() end render() end)
end
local hint=text(12,20,97,"")
hint:SetSize(508,38)
hint:SetJustifyV("TOP")
hint:SetTextColor(.70,.78,.84)
local function refresh()
    A.style()
    A.update()
    render()
end
for i=1,9 do
    local row=A.box(panel,nil,510,29)
    row:SetPoint("TOPLEFT",panel,"TOPLEFT",19,-136-(i-1)*32)
    if i%2==1 then A.paint(row,"BACKGROUND",.052,.078,.098,1) end
    row.label=A.label(row,13,"LEFT",8,0,"LEFT")
    row.label:SetWidth(316)
    row.label:SetWordWrap(false)
    row.main=button(row,326,1,184,27,"",function() row.change(1) refresh() end)
    row.minus=button(row,326,1,37,27,"-",function() row.change(-1) refresh() end)
    row.plus=button(row,473,1,37,27,"+",function() row.change(1) refresh() end)
    row.value=A.label(row,13,"CENTER",163,0)
    rows[i]=row
end
local function openSupplies()
    panel:Hide()
    PersonalAuras.settings()
end
local function opt(i,name,val,change,number)
    local r=rows[i]
    r:Show() r.label:SetText(name) r.change=change
    r.minus:SetShown(number or false) r.plus:SetShown(number or false)
    r.main:SetShown(not number)
    r.value:SetShown(number or false)
    if number then r.value:SetText(val) return end
    if type(val)=="boolean" then
        if val then r.main.bg:SetColorTexture(.055,.30,.24,1) r.main.txt:SetText("|cff8affd9ON|r")
        else r.main.bg:SetColorTexture(.12,.145,.177,1) r.main.txt:SetText("|cffbdc4ccOFF|r") end
    else
        r.main.bg:SetColorTexture(.11,.175,.24,1) r.main.txt:SetText(val)
    end
end
local function toggle(i,label,k)
    opt(i,label,A.enabled(k),function() A.db.off[k]=not A.db.off[k] end)
end
local function flag(i,label,k)
    opt(i,label,A.db[k],function() A.db[k]=not A.db[k] end)
end
local function step(i,label,k,lo,hi,inc,suffix)
    local d=A.db
    opt(i,label,d[k]..(suffix or ""),function(j) d[k]=math.max(lo,math.min(hi,d[k]+inc*j)) end,true)
end
local function cycle(i,label,k,values)
    opt(i,label,A.db[k].."   >",function()
        for j,x in ipairs(values) do if A.db[k]==x then A.db[k]=values[j%#values+1] break end end
    end)
end
local function partner()
    if A.db.partner then A.db.partner=nil return end
    for i=1,GetNumSubgroupMembers() do
        local u="party"..i
        if A.good(UnitIsUnit(u,"target")) then
            A.db.partner=A.good(UnitName(u)) return
        end
    end
    A.message("Target your party member first.")
end
render=function()
    local d=A.db
    mode:SetText(A.className.."   /   "..d.mode.."   /   "..(A.pvp and "PvP" or "Levelling"))
    for i,b in ipairs(tabs) do
        if current==i then b.bg:SetColorTexture(.09,.34,.29,1) else b.bg:SetColorTexture(.095,.134,.177,1) end
    end
    for _,r in ipairs(rows) do r:Hide() end
    if current==1 and not A.pointsClass then
        hint:SetText("Choose which displays to use. Move lets you drag them outside combat.")
        toggle(1,"Primary resource","power")
        toggle(2,"Resource numbers","numbers")
        toggle(3,"Cooldown bar","cooldowns")
        toggle(4,"Party frames","partner")
        toggle(5,"Session XP per hour","xp")
        if DuoTalents then opt(6,"Talent routes","Open guide",DuoTalents.open) end
        if PersonalAuras and PersonalAuras.settings then opt(7,"Class spells and pets","Configure",openSupplies) end
        step(8,"Opacity of all displays","fade",25,100,5,"%")
        opt(9,"Reset display positions","Restore positions",function()
            d.xpTop=true d.anchor={} for k,v in pairs(A.defaults.anchor) do d.anchor[k]={v[1],v[2]} end
        end)
    elseif current==1 then
        hint:SetText("Target an enemy to adjust the marks live. With no visible plate they use the movable centre position.")
        toggle(1,"Combo points","points")
        cycle(2,"Position","side",{"Right","Left","Centre"})
        cycle(3,"Style","shape",{"Claw","Gem"})
        cycle(4,"Colour","palette",{"Ember","Frost","Blood","Wild"})
        step(5,"Mark size","size",12,40,2)
        step(6,"Horizontal distance from plate","gap",-40,140,2)
        step(7,"Vertical offset","rise",-120,120,4)
        step(8,"Opacity of all displays","fade",25,100,5,"%")
        opt(9,"Reset all display positions","Restore positions",function()
            d.xpTop=true d.anchor={} for k,v in pairs(A.defaults.anchor) do d.anchor[k]={v[1],v[2]} end
            d.gap,d.rise,d.side=7,0,"Right"
        end)
    elseif (current==2 or current==3) and PersonalAuras then
        hint:SetText("Reminders pass camera clicks through by default. Hold the interaction key to choose or hide; movement uses its own key. Click a choice to remember it.")
        opt(1,"Show bag and spell reminders",not personalDB().off,function() PersonalAuras.command(personalDB().off and "on" or "off") end)
        opt(2,"Restore all reminder preferences","Restore",function() PersonalAuras.command("restore") end)
        opt(3,"Forget favourite choices","Clear pins",function() PersonalAuras.command("unpin") end)
        opt(4,"Return reminders to the right","Reset",function() PersonalAuras.command("reset") end)
        local keys={"shift","ctrl","alt","locked"}
        local keyNames={shift="Shift + drag",ctrl="Ctrl + drag",alt="Alt + drag",locked="Locked"}
        local moveKey=personalDB().moveKey or "shift"
        opt(5,"Move with modifier",keyNames[moveKey] or "Shift + drag",function()
            for i,key in ipairs(keys) do
                if key==moveKey then PersonalAuras.command("move "..keys[i%#keys+1]) return end
            end
        end)
        local roles={"agility","melee","caster","heal","tank"}
        opt(6,"Food priority",personalDB().role.."   >",function()
            for i,role in ipairs(roles) do
                if role==personalDB().role then PersonalAuras.command("role "..roles[i%#roles+1]) return end
            end
        end)
        local clickModes={"alt","ctrl","shift","direct","off"}
        local clickNames={alt="Alt + click",ctrl="Ctrl + click",shift="Shift + click",direct="Always clickable",off="Display only"}
        local clickKey=personalDB().clickKey or "alt"
        opt(7,"Interact with buff reminders",clickNames[clickKey] or "Alt + click",function()
            for i,key in ipairs(clickModes) do
                if key==clickKey then PersonalAuras.command("click "..clickModes[i%#clickModes+1]) return end
            end
        end)
        if PersonalAuras.settings then opt(8,"Choose items and buff groups","Configure",openSupplies) end
    elseif current==2 then
        hint:SetText("Reminders hide in combat. An amber countdown warns before expiry. Set the warning to zero for missing buffs only.")
        toggle(1,"Show buff reminders","buffs")
        if A.druid then
            toggle(2,"Mark or Gift of the Wild","mark")
            toggle(3,"Thorns","thorns")
        elseif A.rogue then
            toggle(2,"Main-hand poison / enchant","poisonmh")
            toggle(3,"Off-hand poison / enchant","poisonoh")
        end
        toggle(4,"Any Well Fed meal","food")
        if not A.rogue then toggle(5,"Main-hand weapon stone","stone") end
        flag(6,"Hide consumables missing from bags","onlyStock")
        toggle(7,"Item quantities","counts")
        step(8,"Icon size","buffSize",14,40,2)
        step(9,"Expiry warning","warn",0,120,10,"s")
    elseif current==3 then
        local list={}
        for k in pairs(d.known) do list[#list+1]=k end
        table.sort(list,function(a,b) return d.known[a].name<d.known[b].name end)
        local pages=math.max(1,math.ceil(#list/4))
        if page>pages then page=1 end
        hint:SetText("Strength and Agility group ranks. Other usable elixirs found in your bags appear below. Select the ones you actually want to maintain.")
        toggle(1,"All elixir reminders","elixirs")
        toggle(2,"Strength elixirs","str")
        toggle(3,"Agility elixirs","agi")
        flag(4,"Track new elixir types automatically","autoMore")
        for i=1,4 do
            local k=list[(page-1)*4+i]
            if k then
                local it=d.known[k]
                opt(i+4,it.name.."  ("..(A.stock and A.stock[k] and A.stock[k].n or 0)..")",A.extraOn(k),
                    function() d.elixirs[k]=not A.extraOn(k) end)
            end
        end
        opt(9,#list==0 and "No other elixirs found" or "Other elixirs  "..page.." / "..pages,
            pages>1 and "Next page" or "Rescan bags",function()
                if pages>1 then page=page%pages+1 else A.bagDirty=true A.scan() end
            end)
    elseif current==4 then
        hint:SetText("Auto quiets levelling info when you target an enemy player, enter a battleground or get targeted. Level disables PvP warnings. Choose your partner outside raids.")
        cycle(1,"Mode","mode",{"Auto","Level","PvP"})
        toggle(2,"Enemy player targeting me","watch")
        toggle(3,"Enemy player targeting partner","protect")
        flag(4,"Play one warning sound","sound")
        toggle(5,"Show partner health","partner")
        toggle(6,"Same / Split target indicator","sync")
        flag(7,"Automatically use sole party member","autoBuddy")
        opt(8,d.partner and "Partner   "..d.partner or "Pin a party member by name",d.partner and "Unpin" or "Use current target",partner)
        flag(9,"Hide buff reminders in PvP mode","pvpQuiet")
    elseif current==5 and page==1 then
        hint:SetText("Matched resource blades and the independent shield blade. Unlock and drag the labeled tabs to move either. The combat-only setting is under Tools.")
        toggle(1,A.rogue and "Energy" or A.druid and "Cat energy / Bear rage" or A.class=="WARRIOR" and "Rage" or "Primary resource","power")
        toggle(2,"Resource numbers","numbers")
        if A.druid then toggle(3,"Mana","mana") end
        toggle(4,"Player health","health")
        step(5,"Resource height","height",56,400,4)
        step(6,"Blade thickness","arcThickness",3,14,1)
        toggle(7,"Damage absorption shield","shield")
        step(8,"Shield height","shieldHeight",56,400,4)
        opt(9,"Additional display settings","Page 2",function() page=2 end)
    elseif current==5 then
        hint:SetText("Faction crest, number styling and additional alerts. Blade geometry is on page 1.")
        flag(1,"Low health colour warning","lowHealthGlow")
        flag(2,"10-section resource blades","segmentedBlades")
        toggle(3,"Estimated time to level","eta")
        flag(4,"Rested XP percentage","showRest")
        toggle(5,"Warning at 3 free bag slots","bags")
        opt(6,"Blade and party layout","Restore defaults",A.resetBladeLayout)
        cycle(7,"Faction crest","factionCrest",{"Auto","Horde","Alliance","None"})
        step(8,"Resource / shield number size","bladeFontSize",11,22,1)
        opt(9,"Resource and shield settings","Page 1",function() page=1 end)
    elseif current==6 and page==2 then
        hint:SetText("Left-click ready cues outside combat. In combat, reminders show existing action-bar bindings when recognised.")
        toggle(1,"Contextual emergency alerts","reactive")
        step(2,"Emergency health threshold","reactiveHealth",15,90,5,"%")
        opt(3,"Reset emergency positions","Restore",function() A.reactiveCommand("reset") end)
        opt(4,"Show prepared actions","Diagnostics",function() A.reactiveCommand("") end)
        opt(5,"Clear pinned fight","Clear",function() reference=nil end)
        step(6,"Low energy / rage threshold","reactiveResource",5,70,5,"%")
        flag(7,"Cocoon self-stun shield reminder","reactiveCocoon")
        step(8,"Low mana threshold","reactiveMana",5,70,5,"%")
        opt(9,"Tools","Previous page",function() page=1 end)
    elseif current==6 then
        hint:SetText(not A.pointsClass and "Choose class cooldowns in Timers. Use Buffs to configure your learned spells." or A.rogue and "Rogue mode uses your own settings. Poison reminders accept any temporary weapon enchant." or "Bear warnings show loose or contested mobs. Summary adds a count of secure mobs when no warnings apply.")
        opt(1,"XP, supplies and cooldowns","Open XP + kit",function() current=8 end)
        if A.druid then
            flag(2,"Also show mana outside Cat / Bear","casterMana")
            cycle(3,"Bear threat watch","tankMode",{"Warnings","Summary","Off"})
            if DuoTalents then
                opt(4,"Talent routes","Open guide",DuoTalents.open)
            else
            flag(4,"Show tags above talent icons","talentAuto")
            cycle(5,"Talent priorities","talentMode",{"PvP","Cat","Bear"})
            end
        end
        if not A.druid and DuoTalents then opt(4,"Talent routes","Open guide",DuoTalents.open) end
        flag(5,"Only show resources in combat","combatOnly")
        opt(6,"Restore bars, buffs and timers","Side layout",function()
            for _,k in ipairs({"bars","shield","buff","supply","dots"}) do
                local v=A.defaults.anchor[k] d.anchor[k]={v[1],v[2]}
            end
            d.height=A.defaults.height d.shieldHeight=A.defaults.shieldHeight d.arcThickness=A.defaults.arcThickness d.buffSize=20
        end)
        opt(7,"Read damage after combat on request",d.review,function() d.review=not d.review report=nil reference=nil end)
        opt(8,"Damage and rotation suggestions","Open review",function() current=7 review() end)
        opt(9,"Reactive action settings","Page 2",function() page=2 end)
    elseif current==8 then
        hint:SetText("Base removes reported rested bonus or estimates it. Half divides every gain by two for a flat 2x server. Actual keeps everything. Reset starts a new timed sample.")
        cycle(1,"XP rate calculation","xpMode",{"Base","Actual","Half"})
        opt(2,"Reset XP and time","Restart",function() A.resetXP() A.message("XP session restarted.") end)
        opt(3,"XP position","Top centre",function() d.xpTop=true end)
        toggle(4,"Low reagent warning","reagents")
        step(5,"Warn at or below","low",0,25,1)
        opt(6,"Reagents for highest learned ranks","Check now",function() A.book() A.reagents(true) end)
        toggle(7,"Cooldown bar","cooldowns")
        step(8,"Cooldown icon size","cdSize",16,40,2)
        opt(9,"Choose spells and timers","Open timers",function() current=10 page=1 end)
    elseif current==9 and page==1 then
        hint:SetText("Left-click targets a teammate. Choose Clicks & alerts for spell shortcuts, CC sounds and missing buffs.")
        toggle(1,"Party frames","partner")
        toggle(2,"Include people beyond my partner","group")
        toggle(3,"Show learned dispel warnings","dispel")
        toggle(4,"Crowd control warnings","cc")
        for i=1,math.min(GetNumSubgroupMembers(),4) do
            local id=A.good(UnitName("party"..i))
            if id then opt(i+4,id,not d.hiddenParty[id],function() d.hiddenParty[id]=not d.hiddenParty[id] end) end
        end
        opt(9,"Party settings   1 / 2","Clicks & alerts",function() page=2 end)
    elseif current==9 then
        hint:SetText("Left-click targets. Right/middle-click dispel. Use the buff modifier + left/right on the card in combat; hover for exact spells. Normal range/form apply.")
        toggle(1,"Clickable health cards","partyClicks")
        if A.druid then
            flag(2,"Shift + left: Rejuvenation","quickCast")
        end
        toggle(3,"Missing party buffs","checkBuff")
        toggle(8,"Class dispel clicks on cards","partyDispelClicks")
        local modifier,reason=A.partyBuffModifier()
        local wanted=d.partyBuffKey or "auto"
        local display=(wanted=="auto" and "Auto: " or "")..A.partyBuffKeyLabel(modifier)
        opt(7,"Party buff click modifier",display,function()
            local order={"auto","alt","ctrl","shift"}
            for i,k in ipairs(order) do if k==wanted then d.partyBuffKey=order[i%#order+1] return end end
            d.partyBuffKey="auto"
        end)
        if reason then hint:SetText(reason..". Party buffs use "..A.partyBuffKeyLabel(modifier).." + left/right-click on the card when available. Game self-cast settings stay unchanged.") end
        toggle(4,"Show click hints on hover","clickTips")
        flag(5,"Sound when crowd control begins","ccSound")
        opt(6,"Restore hidden party members","Show all",function() d.hiddenParty={} d.off.partner=false d.off.group=false end)
        opt(9,"Party settings   2 / 2","Back to party",function() page=1 end)
    elseif current==10 then
        hint:SetText("Timers require a readable effect. Hidden or removed effects disappear.")
        local offset=EnemyAuras and EnemyAuras.panels and 2 or 1
        local pages=offset+math.ceil(#A.cdList/8)
        page=math.min(page,pages)
        if page==1 then toggle(8,"Cooldown bar","cooldowns")
        else hint:SetText("Choose which active cooldowns to show. Soulstone and Healthstone track item use. A gold ~ means estimated time.") end
        if page==1 and EnemyAuras and EnemyAuras.panels then
            hint:SetText("Drag the combined enemy tracker. Use /duodots debug to check active effects.")
            opt(1,"Show the side panel",not enemyDB().off,function() EnemyAuras.command(enemyDB().off and "on" or "off") end)
            local hidden=enemyDB().disabled or {}
            for i,k in ipairs({"damage","control","debuffs"}) do
                local section=k
                opt(i+1,({"Damage over time","Stuns and crowd control","Other debuffs"})[i],
                    not hidden[k] and (k=="damage" or not enemyDB().only),function()
                        local off=hidden[section] or section~="damage" and enemyDB().only
                        EnemyAuras.command(section..(off and " on" or " off"))
                    end)
            end
            if EnemyAuras.confirmedOnly then
                opt(5,"Confirmed effects only","Diagnostics",function() EnemyAuras.command("debug") end)
            else
                opt(5,"Estimate unconfirmed casts (can miss)",not enemyDB().noEst,function() EnemyAuras.command("estimate") end)
            end
            opt(6,"Drag enemy tracker",enemyDB().move or false,function() EnemyAuras.command("move") end)
            opt(7,"Return tracker to the right","Reset",function() EnemyAuras.command("reset") end)
            opt(9,"Likely lethal prediction",not enemyDB().noPrediction,function() EnemyAuras.command(enemyDB().noPrediction and "prediction on" or "prediction off") end)
        elseif EnemyAuras and (page==1 or page==2 and offset==2) then
            hint:SetText("Teal target, gold mouseover and purple focus indicators. Icon size applies after /reload.")
            if offset==2 then
                opt(1,"Icon size (reload)",enemyDB().iconSize or 22,function(j)
                    EnemyAuras.command("size "..math.max(16,math.min(32,(enemyDB().iconSize or 22)+j*2)))
                end,true)
                for i,v in ipairs({{"Target crosshair","target","noTarget"},{"Mouseover highlight","hover","noHover"},
                    {"Focus diamond","focus","noFocus"},{"Number matching names","ids","noIds"}}) do
                    local cmd=v[2]
                    opt(i+1,v[1],not enemyDB()[v[3]],function() EnemyAuras.command(cmd) end)
                end
            else
                opt(1,"Show side panel",not enemyDB().off,function() EnemyAuras.command(enemyDB().off and "on" or "off") end)
                opt(2,"Damage effects only",enemyDB().only or false,function() EnemyAuras.command("only") end)
                opt(3,"Estimate from casts",not enemyDB().noEst,function() EnemyAuras.command("estimate") end)
                opt(4,"Drag the panel",enemyDB().move or false,function() EnemyAuras.command("move") end)
                opt(5,"Mouseover highlight",not enemyDB().noHover,function() EnemyAuras.command("hover") end)
            end
            local flash=enemyDB().flash or 3
            opt(6,"Expiry warning (/reload native)",flash>0 and flash.."s   >" or "Off   >",function()
                EnemyAuras.command("flash "..(flash==0 and "2" or flash==2 and "3" or flash==3 and "5" or "off"))
            end)
            opt(7,"Max effects per category",enemyDB().rows or 14,function(j)
                EnemyAuras.command("rows "..math.max(1,math.min(40,(enemyDB().rows or 14)+j)))
            end,true)
        elseif page==1 and not A.pointsClass then
            hint:SetText("Enable Duo Auras for multi-target timers. Next page shows your class cooldowns.")
        elseif page==1 then
            toggle(1,"Side panel for bleeds","bleeds")
            opt(2,"Only confirmed effects","Always on",function() end)
            step(3,"Maximum enemy rows","dotRows",2,20,1)
            step(4,"Bleed size","dotSize",14,34,2)
            opt(5,"Restore panel on the right","Reset position",function() d.anchor.dots={312,-12} end)
            for i=1,math.min(3,#A.dotList) do
                local name=A.dotList[i][1]
                opt(i+5,name,not d.hiddenDots[name],function() d.hiddenDots[name]=not d.hiddenDots[name] end)
            end
        else
            for i=1,8 do
                local name=A.cdList[(page-offset-1)*8+i]
                if name then opt(i,name,not d.hiddenCD[name],function() d.hiddenCD[name]=not d.hiddenCD[name] end) end
            end
        end
        opt(9,"Effects and cooldowns   "..page.." / "..pages,"Next page",function() page=page%pages+1 end)
    else
        local function switch() overall=not overall review() end
        opt(1,"Blizzard damage meter  /  your damage",overall and "Overall   >" or "Current   >",switch)
        if not d.review then
            hint:SetText("Damage review is disabled for this character.")
            opt(2,"Enable damage review","Enable",function() d.review=true review() end)
            opt(3,"Read the meter again","Refresh",review)
        elseif not report then
            hint:SetText("No readable damage for this segment. Check the built-in meter, finish a fight and refresh, or switch to Overall.")
            opt(2,"Try again after combat","Refresh",review)
        else
            local r=report
            local pages=math.ceil(#r.rows/5)
            page=math.min(page,pages)
            hint:SetText(A.advice(r))
            local label=string.format("%.0f damage",r.total)
            if r.dps then label=label..string.format("   /   %.1f s   /   %.1f DPS",r.seconds,r.dps) end
            opt(2,label,"Refresh",review)
            for i=1,5 do
                local row=r.rows[(page-1)*5+i]
                if row then
                    local widget=rows[i+2]
                    local name=row.name
                    if reference and not overall and r.dps then
                        local old=reference.byName[name]
                        local delta=row.value/r.seconds-(old and old.value/reference.seconds or 0)
                        name=name..string.format("    |cff9ebace%+.1f DPS|r",delta)
                    end
                    widget:Show() widget.label:SetText(name)
                    widget.main:Hide() widget.minus:Hide() widget.plus:Hide()
                    widget.value:Show()
                    widget.value:SetText(string.format("%.0f   /   %.1f%%",row.value,100*row.value/r.total))
                end
            end
            if pages>1 then opt(8,"Abilities   "..page.." / "..pages,"Next page",function() page=page%pages+1 end) end
            if not overall and r.dps then
                local stat=reference and string.format("Pinned %.1f DPS   /   Change %+.1f%%",reference.dps,100*(r.dps/reference.dps-1)) or "Pin this DPS to compare another pull"
                opt(9,stat,reference and "Replace pin" or "Pin fight",function() reference=r end)
            end
        end
    end
end
local function toggleQuick(key)
    A.db.off[key]=not A.db.off[key]
    refresh()
end
button(panel,18,440,89,28,"Preview",function() A.editMode("test") A.message("Type /duohud to return.") end)
button(panel,112,440,89,28,"Move",function() A.editMode("move") A.message("Drag displays, then click Save positions.") end)
button(panel,206,440,96,28,"New session",function() A.resetXP() refresh() end)
local castMode=button(panel,307,440,124,28,"Cast",function()
    if not A.enabled("cast") then A.db.off.cast=false A.db.castPvP=true
    elseif A.db.castPvP then A.db.castPvP=false else A.db.off.cast=true end
    refresh()
end)
local labels=button(panel,436,440,94,28,"Labels",function() toggleQuick("labels") end)
local base=render
render=function()
    base()
    castMode.txt:SetText("Cast   "..(not A.enabled("cast") and "Off" or A.db.castPvP and "Players" or "All enemies"))
    labels.txt:SetText("Labels   "..(A.enabled("labels") and "On" or "Off"))
end
function A.options(section)
    if panel:IsShown() and not section then panel:Hide() return end
    if section then current=section page=1 end
    if current==7 then review() end
    A.editMode("off")
    if A.bagDirty then A.call("Inventory",A.scan) end
    panel:SetScale(math.min(1,UIParent:GetHeight()/510,UIParent:GetWidth()/570))
    render()
    panel:Show()
end
function A.redraw() if panel:IsShown() then render() end end
local valid={poisonmh=1,poisonoh=1,points=1,mark=1,food=1,thorns=1,stone=1,agi=1,str=1,elixirs=1,cast=1,watch=1,protect=1,partner=1,sync=1,power=1,health=1,shield=1,mana=1,numbers=1,xp=1,eta=1,bags=1,buffs=1,labels=1,counts=1}
function A.command(msg)
    local k,arg=msg:lower():match("^%s*(%S*)%s*(.-)%s*$")
    if k=="forecast" then A.message(A.forecastStatus()) return end
    if k=="debug" then
        A.message(A.forecastStatus())
        A.message("7.6.9 beta 1   "..A.db.mode.."   "..A.db.side)
        local state,value=A.shieldStatus()
        A.message("Absorbs: "..state..(value and " | "..value or ""))
        A.message(A.shieldDebug())
        A.message("Party: "..A.partyStatus())
        A.message("Party buffs: "..A.partyBuffDebug())
        local choice,source=A.crestStatus()
        A.message("Party alerts: "..A.partyNativeStatus())
        A.message("Runes: "..A.runeStatus())
        if A.reactiveStatus then A.message(A.reactiveStatus()) end
        A.message("Faction: "..choice.." | "..source)
        for key,v in pairs(A.errors or {}) do A.message(key.."  "..v) end
        return
    end
    if InCombatLockdown() then A.message("Change settings after combat.") return end
    if k=="" or k=="options" then A.options() return
    elseif k=="damage" or k=="review" then A.options(7) return
    elseif k=="tools" then A.options(6) return
    elseif k=="clicks" then A.options(9) page=2 render() return
    elseif k=="party" then A.options(9) return
    elseif k=="timers" then A.options(10) return
    elseif k=="cooldowns" then
        if arg=="on" or arg=="off" or arg=="all" then
            A.db.off.cooldowns=arg=="off"
            if arg=="all" then A.db.hiddenCD={} end
            A.bookDirty=true refresh()
        elseif arg~="" then A.message("/duohud cooldowns on, off or all") return end
        local count=0
        for _,hidden in pairs(A.db.hiddenCD) do if hidden then count=count+1 end end
        A.message("Cooldown bar "..(A.enabled("cooldowns") and "on" or "off").." | "..#(A.cdKnown or {})..(#(A.cdKnown or {})==1 and " spell watched | " or " spells watched | ")..count.." hidden"..(A.quiet() and " | paused while mounted, on a taxi or dead" or ""))
        local rows=A.cooldownSnapshot or {}
        A.message(#rows>0 and ("Active cooldowns: "..table.concat(rows," | ")) or "No confirmed cooldowns currently displayed.")
        if A.class=="WARLOCK" then
            local saved=A.db.stoneTimers and A.db.stoneTimers.Soulstone
            A.message("Soulstone use | "..(A.db.hiddenCD.Soulstone and "hidden" or saved and "timer recorded" or "no timer recorded"))
        end
        return
    elseif k=="reactive" then
        if A.reactiveCommand then A.reactiveCommand(arg) end return
    elseif k=="segments" then
        if arg=="on" or arg=="off" then A.db.segmentedBlades=arg=="on" else A.db.segmentedBlades=not A.db.segmentedBlades end
        A.message("Segmented blades: "..(A.db.segmentedBlades and "on" or "off"))
    elseif k=="resources" then A.options(5) return
    elseif k=="crest" then
        local values={auto="Auto",horde="Horde",alliance="Alliance",none="None"}
        if not values[arg] then A.message("/duohud crest auto, horde, alliance or none") return end
        A.db.factionCrest=values[arg]
        A.message("Faction crest: "..A.db.factionCrest)
    elseif k=="bladelayout" then
        A.resetBladeLayout()
        A.message("Restored the default blade, shield, party and Bear watch layout. Other settings kept.")
    elseif k=="shields" then
        if arg=="reset" then
            if A.drag then A.drag:GetScript("OnDragStop")(A.drag) end
            A.resetShieldPosition() A.place() A.update()
            A.message("Shield position restored; other positions and sizes kept.")
            return
        end
        if arg=="on" or arg=="off" then A.db.off.shield=arg=="off" refresh() end
        local state,value=A.shieldStatus()
        A.message("Absorbs: "..state..(value and " | "..value or ""))
        A.message(A.shieldDebug())
        return
    elseif k=="kit" then A.options(8) return
    elseif k=="reagents" then A.book() A.reagents(true) return
    elseif k=="talents" then A.manualTalents() return
    elseif k=="unlock" then A.editMode("move") A.message("Drag the displays or the labeled shield/resource tabs. Type /duohud lock when done.") return
    elseif k=="lock" then A.editMode("off") return
    elseif k=="test" then A.editMode(A.demo and "off" or "test") return
    elseif k=="reset" then A.editMode("off") A.init(true) reference=nil report=nil A.bagDirty=true
    elseif k=="plate" or k=="left" or k=="right" or k=="centre" or k=="center" then
        A.db.side=k=="left" and "Left" or (k=="centre" or k=="center") and "Centre" or "Right"
        A.db.off.points=nil
    elseif k=="lift" and tonumber(arg) then A.db.rise=math.max(-120,math.min(120,tonumber(arg)))
    elseif k=="toggle" and valid[arg] then toggleQuick(arg) return
    elseif k=="buddy" then partner()
    elseif k=="xp" then A.resetXP() A.message("XP session restarted.")
    elseif k=="auto" or k=="pvp" or k=="level" then
        A.db.mode=k=="pvp" and "PvP" or k=="auto" and "Auto" or "Level"
        A.message("Mode  "..A.db.mode)
    else A.message("/duohud   /duohud test   /duohud unlock   /duohud lock   /duohud debug") return end
    refresh()
end
