local frames={}
function CreateFrame() local f={} function f:RegisterEvent() end function f:SetScript(k,v) self[k]=v end frames[#frames+1]=f return f end
SlashCmdList={}
local function reset()
 frames={} DuoAurasDB=nil DuoAuras=nil DuoDots=nil DuoSupplies=nil DuoDotsDB=nil DuoSuppliesDB=nil
end
local function boot()
 local B={}
 assert(loadfile("DuoAuras/Bootstrap.lua"))("DuoAuras",B)
 frames[1].OnEvent(frames[1],"ADDON_LOADED","DuoAuras")
 return B
end
reset()
local B=boot()
assert(B.enemy.saved()==DuoAurasDB.enemy and B.personal.saved()==DuoAurasDB.personal)
assert(next(DuoAurasDB.enemy)==nil and next(DuoAurasDB.personal)==nil)
reset()
DuoAurasDB={enemy={x=999},personal={role="tank"}}
DuoDotsDB={x=111} DuoSuppliesDB={role="caster"}
B=boot()
assert(B.enemy.saved().x==999 and B.personal.saved().role=="tank","do not replace already saved R43 settings")
reset()
DuoDots={command=function() end} DuoSupplies={command=function() end}
B=boot()
assert(not B.enemy and not B.personal and not DuoAurasDB.enemy and not DuoAurasDB.personal)
-- No frames from new feature files when the corresponding old runtime is active.
for line in io.lines("DuoAuras/DuoAuras.toc") do
 if line:match("%.lua$") and line~="Bootstrap.lua" then assert(loadfile("DuoAuras/"..line))("DuoAuras",B) end
end
assert(#frames==1,"duplicate module frames!")
reset()
DuoDotsDB={x=73,hide={moonfire=true}} DuoSuppliesDB={role="caster",pin={food=18}}
assert(loadfile("Upgrade-only/DuoDots/MigrationBridge.lua"))()
assert(loadfile("Upgrade-only/DuoSupplies/MigrationBridge.lua"))()
B=boot()
assert(B.enemy.saved().x==73 and B.personal.saved().pin.food==18)
B.enemy.saved().hide.moonfire=false assert(DuoDotsDB.hide.moonfire==true)
print("PASS clean install, imported legacy tables are independent, existing R43 settings win, legacy live addons suppress duplicate UI, migration bridges non-interfering")
