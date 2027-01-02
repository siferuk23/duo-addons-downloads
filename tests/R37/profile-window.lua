local A={}
assert(loadfile("DuoAuction/GearProfiles.lua"))("DuoAuction",A)
assert(loadfile("DuoAuction/Builds.lua"))("DuoAuction",A)
local P=A.gearProfiles
local objects={}
local function frame()
    local f={scripts={},value=""}
    function f:SetText(v) self.value=v end
    function f:GetText() return self.value end
    function f:SetScript(s,fn) self.scripts[s]=fn end
    function f:Show() self.shown=true end
    function f:Hide() self.shown=false end
    function f:GetFrameLevel() return 1 end
    setmetatable(f,{__index=function() return function() end end})
    return f
end
local buttons,inputs={},{}
A.ui={at=function()end,skin=function()end,active=function(b,v)b.active=v end,label=function()return frame()end,
 btn=function(_,x,y,w,h,title,fn) local f=frame() f.txt=frame() f.txt:SetText(title) f.click=fn buttons[title]=f return f end,
 input=function() local f=frame() inputs[#inputs+1]=f return f end}
function CreateFrame(kind) local f=frame() objects[kind]=f return f end
function UnitClass() return "Mage","MAGE" end
A.db={}
A.panel=frame()
A.playerLevel=function()return 60 end
A.api=function() return P.active() and P.api or nil end
A.busy=function() return false end
A.say=function(t) error(t) end
P.activate=function(i) A.db.gearEngine=i and "pawn" or "flb" if i then A.db.pawnActive=i end return true end
assert(loadfile("DuoAuction/ProfileWindow.lua"))("DuoAuction",A)
A.openProfiles()
assert(inputs[1]:GetText()=="60")
objects.EditBox:SetText('( Pawn: v1: "Raid": Intellect=1, HitRating=2 )')
buttons["Import and use"].click()
assert(#P.list()==0) -- units not selected
buttons["Per rating point (raw sim)"].click()
buttons["Import and use"].click()
assert(#P.list()==1 and P.active().name=="Raid")
buttons["Use Forever Leveling BiS"].click()
assert(not P.active() and #P.list()==1)
buttons["Use selected profile"].click()
assert(P.active().name=="Raid")
print("PASS profile window open, paste, explicit rating unit, import, select, FLB switch")
