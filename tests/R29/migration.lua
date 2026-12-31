function UnitClass() return "Druid","DRUID" end
local A={}
assert(loadfile("DuoHUD/Core.lua"))("DuoHUD",A)
DuoHUDDB={revision=9,reactiveClicks="Hold",anchor={reactiveDock={-410,-300},reactive={-500,-50}}}
A.init()
assert(A.db.revision==10 and A.db.reactiveClicks=="Direct")
assert(A.db.anchor.reactiveDock[2]==-200 and A.db.anchor.reactive[1]==-500)
DuoHUDDB={revision=9,reactiveClicks="Off",anchor={reactiveDock={-505,-333}}}
A.init()
assert(A.db.reactiveClicks=="Off" and A.db.anchor.reactiveDock[1]==-505 and A.db.anchor.reactiveDock[2]==-333)
DuoHUDDB={revision=10,reactiveClicks="Hold"}
A.init();assert(A.db.reactiveClicks=="Hold")
DuoHUDDB=nil A.init();assert(A.db.reactiveClicks=="Direct" and A.db.revision==10)
print("PASS stock migration, preserve explicit Off and custom positions, retain selected Hold after migration, new install default")
