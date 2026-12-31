local A={active=true}
local combat=false
function InCombatLockdown() return combat end
local t={}
function CreateFrame() return t end
function t:EnableMouse() end
function t:RegisterForClicks() end
function t:SetAttribute(k,v) self[k]=v end
t.SetFrameRef=t.SetAttribute
function t:GetAttribute(k) return self[k] end
t.GetFrameRef=t.GetAttribute
function RegisterStateDriver(f,state,rule) assert(f==t and state=="tray" and rule:find("combat")) end
function UnregisterStateDriver() end
assert(loadfile("DuoHUD/EmergencyKey.lua"))("DuoHUD",A)
local actions={}
for i=1,12 do actions[i]={Show=function(b)b.on=true end,Hide=function(b)b.on=false end} end
local function execute(state,visible)
 if state then t["state-tray"]=state end
 local body=state and t["_onstate-tray"] or t._onclick
 assert(load("return function(self,newstate) "..body.." end"))()(t,state)
 for i,b in ipairs(actions) do assert(b.on==visible) end
end
assert(A.prepareEmergencyKey("Hold",actions,12))
execute("idle",false) execute(nil,false)
combat=true execute("combat",false) execute(nil,true) execute(nil,false) execute("held",true) execute("combat",false)
execute(nil,true) execute("idle",false)
assert(not A.prepareEmergencyKey("Hold",actions,12))
combat=false assert(not A.prepareEmergencyKey("Off",actions,12))
print("PASS executed key and modifier snippets for 12 actions, exit, no combat rebuild, Off")
