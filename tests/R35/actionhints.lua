local A={active=true}
local secret={}
function A.safe(v) return v~=secret end
local now=100
function GetTime() return now end
local active,actions,keys={}, {}, {}
local function make(name,slot)
 _G[name]={IsVisible=function() return active[name] end,GetAttribute=function() return slot end}
 active[name]=true
end
make("ActionButton1",73)
make("MultiBarBottomLeftButton2",62)
make("MultiBarRightButton3",27)
make("ActionButton4",4)
make("ActionButton5",5)
actions[73]={"spell",7744};actions[62]={"item",5509};actions[27]={"spell",11958};actions[4]={"macro",1};actions[5]={"item",secret}
keys.ACTIONBUTTON1="F";keys.MULTIACTIONBAR1BUTTON2="SHIFT-F";keys.MULTIACTIONBAR3BUTTON3="G";keys.ACTIONBUTTON4="H";keys.ACTIONBUTTON5="J"
function GetActionInfo(id) if actions[id] then return table.unpack(actions[id]) end end
function GetBindingKey(command) return keys[command] end
local override
function GetBindingAction(key,o)
 if key==override then return "OTHER" end
 for c,k in pairs(keys) do if key==k then return c end end
end
assert(loadfile("DuoHUD/ActionHints.lua"))("DuoHUD",A)
local function hint(typ,id) return A.actionHint({type=typ,id=id}) end
assert(hint("spell",7744)=="F")
assert(hint("item",5509)=="SHIFT-F")
assert(hint("spell",11958)=="G")
assert(not hint("spell",1))
assert(not hint("item",123))
assert(not A.actionHint({name="Preview"}))
override="F";A.invalidateActionHints();assert(not hint("spell",7744))
override=nil;active.MultiBarBottomLeftButton2=false;A.invalidateActionHints()
assert(not hint("item",5509))
actions[73]={"spell",1953};now=now+1
assert(hint("spell",1953)=="F" and not hint("spell",7744))
print("PASS actual visible action key, paged slot, modifier binding, hidden/overridden/macro/private excluded, refresh")

