local PersonalAuras=(DuoAuras and DuoAuras.personal) or DuoSupplies
local _,A=...
if not A.active then return end
local f=A.module("buff",300,64,"Missing buffs")
local icons,stock,extras,cache={},{},{},{}
local function iconAt(i)
    if icons[i] then return icons[i] end
    local a=A.box(f,nil,36,36)
    a.edge=a:CreateTexture(nil,"OVERLAY")
    a.edge:SetAllPoints(a)
    a.edge:SetTexture(A.path.."Rim.tga")
    local base=a:CreateTexture(nil,"BACKGROUND")
    base:SetAllPoints(a) base:SetTexture(A.path.."Disk.tga")
    base:SetVertexColor(.03,.035,.055)
    a.pic=a:CreateTexture(nil,"ARTWORK")
    a.pic:SetPoint("TOPLEFT",2,-2)
    a.pic:SetPoint("BOTTOMRIGHT",-2,2)
    a.pic:SetTexCoord(.08,.92,.08,.92)
    pcall(function()
        a.mask=a:CreateMaskTexture()
        a.mask:SetTexture(A.path.."Disk.tga","CLAMPTOBLACKADDITIVE","CLAMPTOBLACKADDITIVE")
        a.mask:SetAllPoints(a.pic)
        a.pic:AddMaskTexture(a.mask)
    end)
    a.tag=A.label(a,10,"LEFT",0,0,"LEFT")
    a.tag:ClearAllPoints() a.tag:SetPoint("LEFT",a,"RIGHT",4,0)
    a.count=A.label(a,10,"BOTTOMRIGHT",2,-2,"RIGHT")
    icons[i]=a
    return a
end
local function asset(name) return "Interface\\Icons\\"..name end
local ico={poisonmh=asset("Ability_Poisons"),poisonoh=asset("Ability_Poisons"),food=asset("INV_Misc_Food_15"),stone=asset("INV_Stone_WeightStone_04"),
    str=asset("INV_Potion_57"),agi=asset("INV_Potion_92"),
    mark=asset("Spell_Nature_Regeneration"),thorns=asset("Spell_Nature_Thorns")}
local sharp={[2862]=1,[2863]=1,[2871]=1,[7964]=1,[12404]=1,[18262]=1}
local blunt={[3239]=1,[3240]=1,[3241]=1,[7965]=1,[12643]=1}
local stones={[19]=1,[20]=1,[21]=1,[484]=1,[1703]=1,[40]=1,[13]=1,[14]=1,[483]=1,[1643]=1,[2506]=1}
local function inspect(b,s,id)
    if cache[id]~=nil then return cache[id] end
    local name,_,_,_,min,_,_,_,_,tex,_,classID,sub=C_Item.GetItemInfo(id)
    if not name then
        if C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(id) end
        A.retry=true
        return
    end
    local n=name:lower()
    local item={id=id,lv=min or 0,tex=tex,name=name}
    if A.rogue and (n:find("^instant poison") or n:find("^deadly poison") or n:find("^crippling poison") or n:find("^mind%-numbing poison") or n:find("^wound poison")) then item.key="poison"
    elseif sharp[id] or n:find("sharpening stone",1,true) then item.key="sharp"
    elseif blunt[id] or n:find("weightstone",1,true) then item.key="blunt"
    elseif id==3391 or n:find("elixir") and n:find("strength") then item.key="str"
    elseif id==3390 or n:find("elixir") and n:find("agility") then item.key="agi"
    elseif (classID==0 and sub==2) or n:find("elixir") then item.key="other"
    elseif classID==0 or classID==nil or id==8364 or id==4592 then
        local tip=C_TooltipInfo and C_TooltipInfo.GetBagItem(b,s)
        if tip and tip.lines then
            for _,line in ipairs(tip.lines) do
                local text=A.good(line.leftText)
                if text and text:lower():find("well fed",1,true) then item.key="food" break end
            end
        elseif not tip then A.retry=true end
        if id==8364 or id==4592 then item.key="food" end
        if not item.key and not tip then return end
    end
    if not item.key then cache[id]=false return false end
    if item.key=="str" or item.key=="agi" or item.key=="other" then
        if C_Item.GetItemSpell then item.spell,item.sid=C_Item.GetItemSpell(id) end
        if id==3391 then item.spell,item.sid="Strength",3164 end
        if id==3390 then item.spell,item.sid="Agility",3160 end
        if not item.sid and item.key=="other" then return end
    end
    cache[id]=item
    return item
end
function A.scan()
    if A.busy() then return end
    local fresh,more={},{}
    A.retry=false
    for b=0,(NUM_BAG_SLOTS or 4) do
        for s=1,C_Container.GetContainerNumSlots(b) do
            local data=C_Container.GetContainerItemInfo(b,s)
            if data and data.itemID then
                local ok,it=pcall(inspect,b,s,data.itemID)
                if ok and it and it.lv<=UnitLevel("player") then
                    local k=it.key
                    if k=="other" then
                        k="e"..it.sid
                        more[k]=it
                        A.db.known[k]={name=it.name,spell=it.spell or it.name,sid=it.sid,tex=it.tex}
                    end
                    local a=fresh[k] or {n=0,spells={}}
                    a.n=a.n+(data.stackCount or 1)
                    if not a.best or it.lv>a.best.lv then a.best=it end
                    if it.sid then a.spells[it.sid]=true end
                    fresh[k]=a
                end
            end
        end
    end
    stock,extras=fresh,more
    A.stock=stock
    A.bagDirty=false
end
local function byName(n)
    local a=C_UnitAuras.GetAuraDataBySpellName("player",n,"HELPFUL")
    if not A.safe(a) then error("Restricted aura") end
    return a
end
local function bySpell(s)
    if s and C_UnitAuras.GetPlayerAuraBySpellID then
        local a=C_UnitAuras.GetPlayerAuraBySpellID(s)
        if not A.safe(a) then error("Restricted aura") end
        return a
    end
end
local function remain(a)
    if not a then return 0 end
    local t=a.expirationTime
    if not A.safe(t) or not t or t<=0 then return math.huge end
    return math.max(0,t-GetTime())
end
local function active(k,item)
    if k=="mark" then return remain(byName("Mark of the Wild") or byName("Gift of the Wild")) end
    if k=="thorns" then return remain(byName("Thorns")) end
    if k=="food" then
        local well=byName("Well Fed")
        if well then return remain(well) end
        if byName("Food") or byName("Nutritious Food") then return math.huge end
        return 0
    end
    if k=="poisonmh" or k=="poisonoh" then
        local mh,ms,_,_,oh,os=GetWeaponEnchantInfo()
        if k=="poisonoh" then mh,ms=oh,os end
        if not A.safe(mh) then return math.huge end
        if not mh then return 0 end
        return A.safe(ms) and ms and ms/1000 or math.huge
    end
    if k=="stone" then
        local on,ms,_,id=GetWeaponEnchantInfo()
        if not A.safe(on) or not A.safe(id) then return math.huge end
        if not on or (not A.rogue and id and id~=0 and not stones[id]) then return 0 end
        return A.safe(ms) and ms and ms/1000 or math.huge
    end
    if item then return remain(bySpell(item.sid) or byName(item.spell)) end
    if stock[k] then
        for id in pairs(stock[k].spells) do
            local aura=bySpell(id)
            if aura then return remain(aura) end
        end
    end
    if k=="str" then return remain(bySpell(3164) or byName("Strength") or byName("Elixir of Ogre Strength")) end
    if k=="agi" then return remain(bySpell(3160) or byName("Agility") or byName("Elixir of Lesser Agility")) end
end
local function weapon()
    local w=GetInventoryItemID("player",16)
    if not w then return end
    local _,_,_,_,_,_,sub=C_Item.GetItemInfoInstant(w)
    if sub==4 or sub==5 or sub==10 then return "blunt" end
    if sub==6 or sub==15 or sub==0 or sub==1 or sub==7 or sub==8 then return "sharp" end
end
local function draw()
    local d=A.db
    local n=0
    local size=d.buffSize
    local function add(k,label,src,item,texture)
        if not A.enabled(k) then return end
        local a=src and stock[src]
        if src and d.onlyStock and not a and not A.demo then return end
        local t=0
        if not A.demo then
            local ok,v=pcall(active,k,item)
            if not ok or not v or v>d.warn then return end
            t=v
        end
        n=n+1
        local button=iconAt(n)
        button:SetSize(size,size)
        button.edge:SetVertexColor(1,t>0 and .79 or .28,.10,.98)
        button.pic:SetTexture(texture or ico[k] or item.tex or asset("INV_Potion_73"))
        button.count:SetText(A.enabled("counts") and a and a.n or "")
        button.tag:SetText(t>0 and math.ceil(t).."s" or (A.enabled("labels") and label or ""))
        button.tag:SetTextColor(1,t>0 and .82 or .92,.66)
        button:Show()
    end
    if A.druid then add("mark","Mark") add("thorns","Thorns") end
    add("food","Food","food")
    if A.enabled("elixirs") then
        add("str","Str","str",nil,stock.str and stock.str.best.tex)
        add("agi","Agi","agi",nil,stock.agi and stock.agi.best.tex)
        local keys={}
        for k in pairs(d.known) do
            if A.extraOn(k) and (extras[k] or not d.onlyStock) then keys[#keys+1]=k end
        end
        table.sort(keys)
        for _,k in ipairs(keys) do
            local it=d.known[k]
            local short=it.name:gsub("^Elixir of ",""):gsub("^Lesser ",""):gsub("^Minor ","")
            add(k,short:sub(1,6),k,it)
        end
    end
    if A.rogue then
        for hand=16,17 do
            local id=GetInventoryItemID("player",hand)
            local class
            if id then class=select(6,C_Item.GetItemInfoInstant(id)) end
            if A.demo or class==2 then
                add(hand==16 and "poisonmh" or "poisonoh",hand==16 and "MH" or "OH","poison",nil,stock.poison and stock.poison.best.tex)
            end
        end
    else
        local w=weapon()
        if w or A.demo then add("stone","Stone",w or "blunt",nil,w and stock[w] and stock[w].best.tex) end
    end
    local span=size+4
    local rows=math.min(8,n)
    local gap=size+52
    f:SetSize(size+6,math.max(size,span*rows-4))
    f.visibleCount=n
    for i=1,n do
        local col=math.floor((i-1)/8)
        local btn=icons[i]
        btn:ClearAllPoints()
        btn:SetPoint("CENTER",f,"CENTER",col*gap,((rows-1)/2-(i-1)%8)*span)
    end
    for i=n+1,#icons do icons[i]:Hide() end
    f:SetShown(n>0 or A.edit or false)
end
function A.extraOn(k)
    local v=A.db.elixirs[k]
    if v==nil then return A.db.autoMore end
    return v
end
function A.buffs()
    if PersonalAuras and not A.demo then f:Hide() return end
    if not A.enabled("buffs") or (not A.demo and (A.busy() or A.quiet() or (A.pvp and A.db.pvpQuiet))) then f:Hide() return end
    if not A.call("Buffs",draw) then f:Hide() end
end
