-- Independent consumable market; never treat a stack price as a unit price.
local _,A=...
local S,E={},A.effects
A.supplies=S
S.activities={"Levelling","Dungeons","Raids","PvP"}
S.categories={"All supplies","Food","Elixir","Flask","Scroll","Potion","Weapon","Enchant","Utility"}
S.roles={"Auto","Melee","Agility","Caster","Healer","Tank","Ranged"}
local function has(s,word) return s:find(word,1,true)~=nil end
local function lower(s) return (s or ""):lower() end
local function category(name,cl,sub)
    local n=lower(name)
    if cl==9 or n:match("^%w+:") and not n:match("^enchant:") then return end
    if cl==8 or n:match("^enchant ") or n:match("^enchant:") or has(n,"armor kit") or has(n,"armour kit") or has(n,"scope") or has(n,"shield spike") or has(n,"enchant scroll") or has(n,"scroll of enchant") or has(n,"arcanum") or has(n,"mantle of the dawn") then return "Enchant" end
    if E.byFood[n] then return "Food" end
    if cl~=0 then return end
    if has(n,"sharpening stone") or has(n,"weightstone") or has(n,"wizard oil") or has(n,"mana oil") or has(n,"poison") and not has(n,"anti") then return "Weapon" end
    if has(n,"flask of") or sub==3 then return "Flask" end
    if has(n,"bogling root") or has(n,"gift of arthas") or has(n,"elixir") or sub==2 or has(n,"juju ") or has(n,"firewater") or has(n,"ground scorpok") or has(n,"lung juice") or has(n,"gizzard gum") or has(n,"roids") then return "Elixir" end
    if has(n,"scroll of") or sub==4 then return "Scroll" end
    if has(n,"potion") or sub==1 then return "Potion" end
    if sub==5 or has(n,"thistle tea") then return "Food" end
    if has(n,"bandage") or has(n,"anti-venom") or has(n,"healthstone") or has(n,"rumsey rum") or has(n,"restorative") then return "Utility" end
end
S.category=category
-- Retain the 64 cheapest actual listings PER stack size, enough for the
-- maximum planned quantity (64). No synthetic fractional auctions.
function S.record(j,name,icon,count,price,id,link,cl,sub)
    if not id then return end
    local v=j.supplies[id]
    name=A.linkName(link,name) or v and A.itemName(v.name)
    local cat=category(name,cl,sub) or v and v.category
    if not cat or not count or count<1 or count~=math.floor(count) or count>1000 or not price or price<1 or price~=math.floor(price) then return end
    if not v then
        v={id=id,name=name,icon=icon,link=link,category=cat,cl=cl,sub=sub,lots={}}
        j.supplies[id]=v
    else
        v.name=name or v.name
        v.icon=A.itemIcon(icon) or A.itemIcon(v.icon)
        if A.itemName(link) then v.link=link end
        v.category=cat
    end
    local prices=v.lots[count]
    if not prices then prices={} v.lots[count]=prices end
    if #prices==64 and price>=prices[64] then return end
    local i=#prices+1
    while i>1 and price<prices[i-1] do prices[i]=prices[i-1] i=i-1 end
    prices[i]=price prices[65]=nil
end
function S.unit(v)
    local unit,qty,price
    for q,prices in pairs(v.lots) do
        local p=prices[1]
        if p and (not unit or p/q<unit or p/q==unit and p<price) then unit,qty,price=p/q,q,p end
    end
    return unit,qty,price
end
-- Bounded knapsack: each auction can be bought once. Quantities beyond the
-- desired amount are allowed only as actual whole stacks, with exact copper.
function S.lotCost(lots,need)
    if need<=0 then return {cost=0,qty=0,stacks={}} end
    need=math.min(64,math.ceil(need))
    local dp={[0]={cost=0,qty=0}}
    local sizes={}
    for q in pairs(lots) do sizes[#sizes+1]=q end
    table.sort(sizes)
    for _,q in ipairs(sizes) do
        for _,p in ipairs(lots[q]) do
            for n=need-1,0,-1 do
                local prev=dp[n]
                if prev then
                    local index=math.min(need,n+q)
                    local cost,qty=prev.cost+p,prev.qty+q
                    local old=dp[index]
                    if not old or cost<old.cost or cost==old.cost and qty<old.qty then
                        dp[index]={cost=cost,qty=qty,prev=prev,stack=q,price=p}
                    end
                end
            end
        end
    end
    local best=dp[need]
    if not best then return end
    local out={cost=best.cost,qty=best.qty,stacks={}}
    while best.prev do
        out.stacks[#out.stacks+1]={qty=best.stack,price=best.price}
        best=best.prev
    end
    return out
end
local weights={
 Melee={str=1.1,agi=.75,ap=.55,crit=8,hit=9,haste=7,sta=.25,armor=.015},
 Agility={agi=1.2,str=.65,ap=.55,crit=9,hit=9,haste=7,sta=.3,armor=.015},
 Ranged={agi=1.2,rap=.65,ap=.35,crit=9,hit=9,int=.35,sta=.3},
 Caster={sp=1.2,int=.65,spi=.25,spellcrit=9,crit=5,spellhit=10,mp5=.9,sta=.3},
 Healer={heal=1.1,sp=1.05,int=.8,spi=.7,mp5=2,spellcrit=5,sta=.35},
 Tank={sta=1.5,armor=.065,def=2,agi=.85,str=.7,ap=.35,dodge=11,hit=7,block=7},
}
local terms={
 {"ranged attack power","rap"},{"attack power","ap"},{"spell damage and healing","sp"},
 {"damage and healing done by magical spells and effects","sp"},{"damage and healing","sp"},{"spell power","sp"},{"spell damage","sp"},
 {"healing done","heal"},{"healing power","heal"},{"healing","heal"},
 {"chance to critically hit","crit"},{"chance to get a critical strike","crit"},{"spell critical strike","spellcrit"},{"critical strike","crit"},{"critical hit","crit"},
 {"spell hit","spellhit"},{"hit chance","hit"},{"chance to hit","hit"},{"haste","haste"},
 {"strength","str"},{"agility","agi"},{"stamina","sta"},{"intellect","int"},{"spirit","spi"},
 {"maximum health","hp"},{"max health","hp"},{"mana per 5","mp5"},{"mana every 5","mp5"},{"health every 5","hp5"},{"health per 5","hp5"},{"defense","def"},{"defence","def"},{"armor","armor"},{"armour","armor"},{"dodge","dodge"},{"block","block"},
}
function S.role(class,spec)
    local t=lower(spec):gsub("pvp$","")
    if t=="protection" or t=="bear" or has(t,"tank") then return "Tank" end
    if t=="restoration" or t=="holy" or has(t,"discipline") then return "Healer" end
    if class=="HUNTER" then return has(t,"melee") and "Agility" or "Ranged" end
    if class=="ROGUE" or class=="DRUID" and has(t,"feral") then return "Agility" end
    if class=="WARRIOR" or class=="PALADIN" and t~="shockadin" or class=="SHAMAN" and t=="enhancement" then return "Melee" end
    if class=="DRUID" and t=="" then return "Agility" end
    return "Caster"
end
function S.context()
    local g=A.market.people[A.who] and A.market.people[A.who].gear
    local t=A.target
    local c=t and t.class or g and g.class or select(2,UnitClass("player"))
    local s=t and t.spec or g and g.spec
    local current=(not t or t.character==A.me) and A.who==A.me
    return {class=c,spec=s,level=A.viewLevel(),current=current,setup=g and g.setup}
end
function S.parse(v,text,req)
    local n=lower(v.name)
    text=E.norm(text):gsub(" value by "," by "):gsub(" rating by "," by "):gsub(" chance by "," by ")
    if text:sub(1,#n)==n then text=text:sub(#n+1) end
    local cat=v.category
    local m={req=math.max(1,req),stats={},duration=nil,category=cat}
    m.xp=has(text,"experience") and (has(text,"well fed") or has(text,"kill") or has(text,"experience gained"))
    m.fed=E.nutritious(text) or E.byFood[n]~=nil or m.xp
    -- Forever Well Fed normally grants levelling XP (see guide notes).
    m.xp=m.xp or m.fed
    m.restricted=has(text,"requires engineering") or has(text,"requires first aid") or has(text,"requires leatherworking") or has(text,"requires alchemy") or has(text,"requires enchanting") or has(text,"requires blacksmithing") or has(text,"classes:") or has(text,"requires reputation")
    local d,u=text:match("for%s+(%d+)%s*(hour)")
    if d then m.duration=tonumber(d)*60 else
        d=text:match("for%s+(%d+)%s*min")
        if d then m.duration=tonumber(d) end
    end
    -- Match longer phrases first and consume them, so spell power is not
    -- accidentally counted as melee attack power or as a second stat.
    local rest=text
    for _,term in ipairs(terms) do
        local phrase,key=term[1],term[2]
        local a,b=rest:find(phrase,1,true)
        while a do
            local before=rest:sub(math.max(1,a-24),a-1)
            local after=rest:sub(b+1,b+55)
            local num=after:match("^ *by +up +to +(%d+%.?%d*)") or after:match("^ *by +(%d+%.?%d*)") or after:match("^ *%+(%d+%.?%d*)") or before:match("(%d+%.?%d*)%%? *$")
            if num then m.stats[key]=math.max(m.stats[key] or 0,tonumber(num)) end
            rest=rest:sub(1,a-1)..string.rep("_",b-a+1)..rest:sub(b+1)
            a,b=rest:find(phrase,b+1,true)
        end
    end
    if cat=="Elixir" or cat=="Scroll" then
        m.families=E.family(n,text)
        local first=m.families[1]
        if first=="health" and not m.stats.hp then m.stats.hp=tonumber(text:match("health by (%d+)")) end
        if first=="health regeneration" or first=="mana regeneration" then
            m.stats.hp5=m.stats.hp5 or tonumber(text:match("(%d+) health"))
            m.stats.mp5=m.stats.mp5 or tonumber(text:match("(%d+) mana"))
        end
    elseif cat=="Food" and E.byFood[n] and not next(m.stats) then
        local entry=E.byFood[n]
        m.stats[entry[3]]=entry[4]
    elseif cat=="Enchant" then
        m.gearReq=tonumber(text:match("requires? an? item of level (%d+)") or text:match("requires? item level (%d+)") or text:match("item level (%d+) or higher"))
    end
    if cat=="Food" and not m.fed then
        -- Do not advertise ordinary food as having a food buff.
        if has(n,"thistle tea") then m.effect="energy" m.category="Utility"
        elseif has(text,"restores") and has(text,"mana") then m.effect="mana" m.category="Utility"
        elseif has(text,"restores") and has(text,"health") then m.effect="heal" m.category="Utility"
        else return end
    elseif cat=="Potion" then
        if has(n,"healing") or has(n,"rejuvenation") then m.effect="heal"
        elseif has(n,"mana") then m.effect="mana"
        elseif has(n,"free action") or has(n,"living action") or has(n,"swiftness") or has(n,"invisibility") then m.effect="escape"
        elseif has(n,"rage") then m.effect="rage"
        elseif has(n,"protection") then m.effect="resist"
        elseif has(n,"restorative") or has(n,"purification") then m.effect="cleanse" end
    elseif cat=="Weapon" then
        if has(n,"poison") then m.effect="poison"
        elseif has(n,"wizard oil") then m.effect="spellOil"
        elseif has(n,"mana oil") then m.effect="manaOil"
        else m.effect="physical" end
    elseif cat=="Utility" then
        if has(n,"bandage") then m.effect="bandage"
        elseif has(n,"anti-venom") then m.effect="cleanse" end
    elseif cat=="Enchant" then
        if has(n,"scope") then m.effect="scope"
        elseif has(n,"shield spike") then m.effect="spike"
        elseif has(n,"armor kit") or has(n,"armour kit") then m.effect="kit" end
    end
    return m
end
function S.score(m,ctx,role,activity)
    local w=weights[role] or weights.Melee
    local score,groups,crit=0,{},0
    for _,f in ipairs(m.families or {}) do
        if f~="critical strike" then groups["effect:"..f]=true end
    end
    for stat,value in pairs(m.stats) do
        local weight=w[stat] or 0
        if stat=="hp" then weight=(w.sta or 0)/10 end
        if stat=="hp5" and (activity=="Levelling" or role=="Tank") then weight=1 end
        if activity=="PvP" and stat=="sta" then weight=weight+.8 end
        if activity=="Raids" and (stat=="hit" or stat=="spellhit" or stat=="mp5" or stat=="heal") then weight=weight*1.2 end
        if activity=="Dungeons" and (stat=="sta" or stat=="mp5" or stat=="spi") then weight=weight*1.2 end
        if activity=="Levelling" and stat=="spi" then weight=weight+.2 end
        local family=m.category=="Elixir" or m.category=="Scroll"
        if family and (stat=="crit" or stat=="spellcrit") then
            crit=math.max(crit,weight*value)
        else
            score=score+weight*value
            if family and (not m.families or m.families[1]:find("^special:") or #m.families==0) then
                groups["effect:"..(E.stat[stat] or stat)]=true
            end
        end
    end
    score=score+crit
    if m.xp and activity=="Levelling" and ctx.level<60 then score=score+45 end
    local e=m.effect
    if e=="heal" then score=score+(activity=="PvP" and 22 or activity=="Dungeons" and 18 or activity=="Raids" and 10 or 14)
    elseif e=="mana" and (role=="Caster" or role=="Healer" or role=="Ranged" or ctx.class=="DRUID" or ctx.class=="PALADIN" or ctx.class=="SHAMAN") then score=score+15
    elseif e=="escape" and activity=="PvP" then score=score+30
    elseif e=="rage" and ctx.class=="WARRIOR" then score=score+12
    elseif e=="energy" and ctx.class=="ROGUE" then score=score+16
    elseif e=="resist" and activity=="Raids" then score=score+5
    elseif e=="cleanse" then score=score+8
    elseif e=="bandage" then score=score+8
    elseif e=="physical" and ctx.class~="DRUID" and (role=="Melee" or role=="Agility" or role=="Tank" or role=="Ranged") then score=score+10
    elseif e=="poison" and ctx.class=="ROGUE" then score=score+12
    elseif e=="spellOil" and role=="Caster" then score=score+12
    elseif e=="manaOil" and role=="Healer" then score=score+12
    elseif e=="scope" and role=="Ranged" then score=score+15
    elseif e=="spike" and role=="Tank" and ctx.class~="DRUID" then score=score+8
    elseif e=="kit" and role=="Tank" then score=score+8 end
    -- Avoid recommending weapon effects that the chosen class cannot use.
    if e=="spellOil" and not (role=="Caster" or role=="Healer") or e=="manaOil" and not (role=="Caster" or role=="Healer") or e=="physical" and not (role=="Melee" or role=="Agility" or role=="Tank" or role=="Ranged") or e=="poison" and ctx.class~="ROGUE" or e=="energy" and ctx.class~="ROGUE" or e=="rage" and ctx.class~="WARRIOR" or e=="scope" and role~="Ranged" or e=="physical" and ctx.class=="DRUID" then return 0,groups end
    local cat=m.category
    if cat=="Utility" and (e=="heal" or e=="mana") then score=score*.5 end
    if cat=="Food" or cat=="Flask" or cat=="Potion" or cat=="Weapon" or cat=="Enchant" or cat=="Utility" then groups[cat]=true end
    if (cat=="Scroll" or cat=="Elixir" or cat=="Flask") and not next(m.stats) then groups.unknownBuff=true end
    return score,groups,crit
end
-- Lower whole-stack cost wins an equal score; unit price breaks cost ties.
-- Unavailable quotes must never outrank a purchasable equal-effect item.
local function cost(r) return r.cost and r.cost.cost or math.huge end
local function unit(r) return r.unit or math.huge end
function S.cheaper(a,b)
    if cost(a)~=cost(b) then return cost(a)<cost(b) end
    if unit(a)~=unit(b) then return unit(a)<unit(b) end
    if (a.name or "")~=(b.name or "") then return (a.name or "")<(b.name or "") end
    return (a.id or math.huge)<(b.id or math.huge)
end
function S.sort(rows,order)
    local function rank(r)
        if order=="Effect" then return A.roundRank(r.score,1) end
        if order=="Price" then return -cost(r) end
        return r.score/math.max(1,cost(r))
    end
    table.sort(rows,function(a,b)
        if order~="Price" and (a.priority or 0)~=(b.priority or 0) then return (a.priority or 0)>(b.priority or 0) end
        local aa,bb=rank(a),rank(b)
        if aa~=bb then return aa>bb end
        return S.cheaper(a,b)
    end)
end
-- Best food ignores the budget, but prefers the cheaper equal-effect option.
-- Also works away from an auctioneer.
function S.bestFood(ctx,role,activity,rows)
    local best
    local function consider(v)
        if v.category=="Food" and v.req<=ctx.level and not v.restricted and v.score>0 and
            (not best or A.roundRank(v.score,1)>A.roundRank(best.score,1) or
            (A.roundRank(v.score,1)==A.roundRank(best.score,1) and
             (v.id and not best.id or ((v.id~=nil)==(best.id~=nil) and S.cheaper(v,best))))) then best=v end
    end
    for _,v in ipairs(E.food) do
        local m={category="Food",req=v[1],name=v[2],xp=true,stats={[v[3]]=v[4]}}
        m.score=S.score(m,ctx,role,activity)
        consider(m)
    end
    for _,v in ipairs(rows or {}) do consider(v) end
    return best
end
function S.quantity(m,hours)
    if m.category=="Enchant" then return 1,false end
    if m.category=="Potion" or m.category=="Utility" then return math.min(64,math.ceil(hours*3)),true end
    local fallback=m.category=="Food" and 15 or m.category=="Flask" and 120 or m.category=="Scroll" and 30 or 60
    return math.max(1,math.min(64,math.ceil(hours*60/math.max(1,m.duration or fallback)))),not m.duration
end
function S.budget(rows,budget)
    local total,chosen,used,crit=0,{},{},0
    -- Re-evaluate value after each purchase. A second crit elixir may
    -- add a new primary stat but gets only the incremental crit value.
    while true do
        local best,value,priority,gain
        for _,r in ipairs(rows) do
            if r.cost and not r.restricted and not used[r.id] and r.cost.cost+total<=budget then
                local conflict=false
                for g in pairs(r.groups) do if used[g] then conflict=true break end end
                local add=r.score-math.min(crit,r.crit or 0)
                local v,p=add/math.max(1,r.cost.cost),r.priority or 0
                if not conflict and add>0 and (not best or p>priority or p==priority and
                    (v>value or v==value and S.cheaper(r,best))) then best,value,priority,gain=r,v,p,add end
            end
        end
        if not best then break end
        local item={} for k,v in pairs(best) do item[k]=v end
        item.score=gain
        chosen[#chosen+1]=item total=total+item.cost.cost
        used[item.id]=true
        for g in pairs(item.groups) do used[g]=true end
        crit=math.max(crit,item.crit or 0)
    end
    return chosen,total
end
-- Refresh identity from the item cache, not the possibly incomplete scan.
-- This also repairs SavedVariables from older versions without dropping lots.
function S.identity(v)
    local lookup=C_Item and C_Item.GetItemInfo or GetItemInfo
    local name,link,req,icon
    if lookup then
        local function get(key)
            local n,l,_,_,r,_,_,_,_,i=lookup(key)
            return A.itemName(n),A.itemName(l),r,A.itemIcon(i)
        end
        name,link,req,icon=get(A.itemName(v.link) or v.id)
        if not name or type(req)~="number" then
            local n,l,r,i=get(v.id)
            name,link,req,icon=n or name,l or link,r or req,i or icon
        end
    end
    local instant=C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant
    local cl,sub
    if instant then
        local _,_,_,_,i,c,s=instant(v.id)
        icon=icon or A.itemIcon(i) cl=c sub=s
    end
    v.name=A.linkName(link,name) or A.linkName(v.link,v.name)
    v.link=link or A.itemName(v.link) or ("item:"..v.id)
    v.icon=icon or A.itemIcon(v.icon)
    if not v.name or type(req)~="number" then
        local request=C_Item and C_Item.RequestLoadItemDataByID
        if request then pcall(request,v.id) end
    end
    return req,cl or v.cl,sub or v.sub
end
function S.meta(v)
    local req,cl,sub=S.identity(v)
    if not v.name or type(req)~="number" then return end
    -- A formerly blank name can reveal an enchant or another category.
    v.category=category(v.name,cl,sub) or v.category
    local link=v.link
    local fn=C_TooltipInfo and C_TooltipInfo.GetHyperlink
    local function fallback()
        if v.category=="Enchant" then
            local m=S.parse(v,"",req)
            m.restricted=true
            return m,link
        end
    end
    if not fn then return fallback() end
    local ok,data=pcall(fn,link or v.link or ("item:"..v.id))
    if not ok or not data or type(data.lines)~="table" or #data.lines<2 then return fallback() end
    local all={}
    for _,l in ipairs(data.lines) do if l.leftText then all[#all+1]=l.leftText end if l.rightText then all[#all+1]=l.rightText end end
    return S.parse(v,table.concat(all,"\n"),req),link
end
function S.settings()
    A.db.supply=A.db.supply or {activity="Levelling",category="All supplies",role="Auto",hours="1",gold="5",level="",mode="Explore"}
    return A.db.supply
end
function S.saved(ctx)
    local p=A.person
    p.supplyLists=p.supplyLists or {}
    local k=(ctx.class or "?").."|"..(ctx.spec or "auto")
    p.supplyLists[k]=p.supplyLists[k] or {}
    return p.supplyLists[k]
end
function S.row(v,m,ctx,d)
    if m.req>ctx.level then return end
    local role=d.role=="Auto" and S.role(ctx.class,ctx.spec) or d.role
    local score,groups,crit=S.score(m,ctx,role,d.activity)
    if m.category=="Enchant" and m.effect=="kit" and not next(m.stats) then score=0 end
    if score<=0 and m.category~="Enchant" and m.category~="Elixir" and m.category~="Scroll" then return end
    local need,estimated=S.quantity(m,tonumber(d.hours))
    local bag
    if ctx.current then
        local fn=C_Item and C_Item.GetItemCount or GetItemCount
        if fn then local ok,n=pcall(fn,v.id,false,false); if ok then bag=tonumber(n) end end
    end
    local unit,stack,stackPrice=S.unit(v)
    return {id=v.id,name=v.name,link=v.link,icon=v.icon,category=m.category,req=m.req,score=score,groups=groups,
        priority=d.activity=="Levelling" and m.xp and ctx.level<60 and 1 or 0,
        restricted=m.restricted,crit=crit,families=m.families,gearReq=m.gearReq,
        need=need,bag=bag,estimated=estimated,unit=unit,stack=stack,stackPrice=stackPrice,
        cost=S.lotCost(v.lots,math.max(0,need-(bag or 0))),duration=m.duration}
end
