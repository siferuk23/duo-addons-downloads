function UnitClass() return "Druid","DRUID" end
local A={}
assert(loadfile("DuoHUD/Core.lua"))("DuoHUD",A)
DuoHUDDB={revision=9,reactiveClicks="Hold",anchor={reactiveDock={-410,-300},reactive={-500,-50}}}
A.init()
assert(A.db.revision==13 and A.db.reactiveClicks==nil)
assert(A.db.anchor.reactiveDock[2]==-200 and A.db.anchor.reactive[1]==-500)
DuoHUDDB={revision=9,reactiveClicks="Off",anchor={reactiveDock={-505,-333}}}
A.init()
assert(A.db.reactiveClicks==nil and A.db.anchor.reactiveDock[1]==-505 and A.db.anchor.reactiveDock[2]==-333)
DuoHUDDB={revision=10,reactiveClicks="Hold"}
A.init();assert(A.db.reactiveClicks==nil)
DuoHUDDB=nil A.init();assert(A.db.reactiveClicks==nil and A.db.revision==13)
print("PASS all old dock modes removed, existing custom positions preserved, new install reminder-only")


DuoHUDDB={revision=12,reactiveResource=25}; A.init(); assert(A.db.reactiveResource==25 and A.db.reactiveMana==30)
DuoHUDDB={revision=12,reactiveResource=35}; A.init(); assert(A.db.reactiveResource==35 and A.db.reactiveMana==35)
DuoHUDDB={revision=13,reactiveResource=25,reactiveMana=20}; A.init(); assert(A.db.reactiveResource==25 and A.db.reactiveMana==20)
print("PASS stock resource default migration, custom and post-upgrade settings preserved")
