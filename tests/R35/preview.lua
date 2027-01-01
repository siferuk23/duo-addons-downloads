-- Execute the same presentation code that the live HUD calls, with mock frames.
local restricted={}
local function token(n)
 local x=setmetatable({},{__tostring=function() error("restricted string") end})
 restricted[x]=n
 return x
end
local function raw(v) return restricted[v] or v end -- native widget simulation only
local A={active=true,path="art/"}
function A.safe(x) return not restricted[x] end
function A.good(x) return A.safe(x) and x end
local frame={}
function CreateFrame(kind,_,parent)
 return setmetatable({kind=kind,parent=parent,points={}}, {__index=frame})
end
function frame:SetPoint(...) table.insert(self.points,{...}) end
function frame:ClearAllPoints() self.points={} end
function frame:CreateTexture() return CreateFrame("texture",nil,self) end
frame.CreateMaskTexture=frame.CreateTexture
function frame:SetStatusBarTexture(path) self.tex=self:CreateTexture() self.tex.path=path end
function frame:GetStatusBarTexture() return self.tex end
function frame:GetFrameLevel() return 3 end
function frame:SetFrameLevel(n) self.level=n end
function frame:SetAllPoints(b) self.anchor=b end
function frame:SetSize(w,h) self.w=w self.h=h end
function frame:SetHeight(h) self.h=h end
function frame:GetWidth() return self.w end
function frame:GetHeight() return self.h end
function frame:SetTexture(p) self.path=p end
function frame:SetOrientation(v) self.orientation=v end
function frame:SetReverseFill(v) self.reverse=v end
function frame:SetClipsChildren(v) self.clipped=v end
function frame:AddMaskTexture(m) self.mask=m end
function frame:SetStatusBarColor(...) self.color={...} end
frame.SetColorTexture=frame.SetStatusBarColor
function frame:EnableMouse(v) self.mouse=v end
function frame:SetMinMaxValues(lo,hi) self.max=hi end
function frame:SetValue(n) self.value=n end
function frame:Show() self.visible=true end
function frame:Hide() self.visible=false end
function frame:SetShown(v) self.visible=v end
local function bar(party)
 local b=CreateFrame("StatusBar")
 if party then b.partyMask=true b:SetSize(220,7) else b.side="Left" b.lastT=9 b.mask=true b:SetSize(64,320) end
 b:SetStatusBarTexture("main")
 return b
end
local now=100
function GetTime() return now end
local seen,price,heal,calc=nil,40,{},{}
function UnitCastingInfo() if seen then return "Fireball",nil,nil,nil,nil,nil,nil,nil,seen end end
C_Spell={GetSpellPowerCost=function(id)
 if raw(id)~=133 then return end
 return {[2]={type=0,cost=price},[3]={type=3,cost=17}}
end}
function UnitGetIncomingHeals(u,healer) assert(healer==nil) return heal[u] end
function CreateUnitHealPredictionCalculator()
 return {GetIncomingHeals=function(self) return calc[self.unit] end}
end
function UnitGetDetailedHealPrediction(u,healer,c) assert(not healer) c.unit=u end
assert(loadfile("DuoHUD/Forecast.lua"))("DuoHUD",A)
local mana,hp,party=bar(),bar(),bar(true)
local function draw(b,u,p,v,m)
 b.value=v b.max=m
 A.forecast(b,u,p,v,m,b==party)
 assert(not A.errors,A.errors and A.errors.Forecast)
 assert(b.value==v)
 local f=b.forecastBand
 if not f or not f.visible then return end
 local child=f.band
 assert(f.level>4 and f.mouse==false and f.clipped and child.mouse==false)
 assert(child.w==b.w and child.h==b.h and child.max==m and child.tex.mask.anchor==b)
 local pt=child.points[1]
 assert(pt[2]==b.tex)
 local start=raw(v)/raw(m)
 local len=raw(child.value)/raw(child.max)
 if p then
  assert(pt[1]=="TOP" and pt[3]=="TOP" and child.reverse and child.orientation=="VERTICAL" and child.color[1]<.1)
  return math.max(0,start-len),start
 end
 assert(not child.reverse and child.color[2]==1)
 if b==party then assert(pt[1]=="LEFT" and pt[3]=="RIGHT" and child.orientation=="HORIZONTAL")
 else assert(pt[1]=="BOTTOM" and pt[3]=="TOP") end
 return start,math.min(1,start+len)
end
local function check(lo,hi,...)
 local a,b=draw(...)
 if not lo then assert(a==nil) else assert(a and math.abs(a-lo)<.00001 and math.abs(b-hi)<.00001,tostring(a)) end
end
check(nil,nil,mana,"player",0,318,350)
A.forecastEvent("UNIT_SPELLCAST_START","a",133)
check(278/350,318/350,mana,"player",0,318,350)
assert(mana.forecastBand.edge.visible)
now=now+1
check(280/350,320/350,mana,"player",0,token(320),token(350))
price=token(25)
check(295/350,320/350,mana,"player",0,token(320),350)
assert(not mana.forecastBand.edge.visible)
A.forecastEvent("UNIT_SPELLCAST_INTERRUPTED","a",133)
seen=133
check(nil,nil,mana,"player",0,320,350)
A.forecastEvent("UNIT_SPELLCAST_START","b",token(133))
A.forecastEvent("UNIT_SPELLCAST_STOP","a",133)
price=0
check(nil,nil,mana,"player",0,320,350)
price=30 mana.lastT=12
check(290/350,320/350,mana,"player",0,320,350)
assert(mana.forecastBand.mask.path=="art/ArcLeft12.tga")
A.forecastEvent("UNIT_SPELLCAST_SUCCEEDED","b",133)
check(nil,nil,mana,"player",0,290,350)
print("PASS Fireball, native opaque cost/current/max, regen, interruptions, late STOP, free cast, changing mask, success")
seen=nil
heal.player=token(125) heal.party1=230
check(.5,.75,hp,"player",nil,token(250),500)
check(.8,1,party,"party1",nil,400,500)
check(nil,nil,hp,"player",nil,500,500)
heal.player=nil calc.player=token(30)
check(.5,.56,hp,"player",nil,250,500)
heal.party1=nil calc.party1=60
check(.2,.32,party,"party1",nil,token(100),token(500))
calc={}
check(nil,nil,party,"party1",nil,100,500)
check(nil,nil,hp,"player",nil,250,500)
print("PASS player + party incoming heals, native clipping, separate units, calculator fallback, cancellation")
local old=CreateFrame
CreateFrame=function() error("missing widget") end
local b=setmetatable({points={},mask=true,w=64,h=320},{__index=frame})
b.CreateTexture=function()return old("texture") end
heal.player=150
A.forecast(b,"player",nil,250,500,false)
assert(b.forecastFallback.visible and b.forecastFallback.points[1][5]==160 and b.forecastFallback.points[2][5]==256)
print("PASS explicit public fallback when native setup unavailable")

