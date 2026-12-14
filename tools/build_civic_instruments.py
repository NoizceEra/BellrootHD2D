"""Five original compact regional musical instruments, Blender geometry."""
from pathlib import Path
exec((Path(__file__).resolve().parent/'build_lebellia_environment.py').read_text().split('rows=[]\njobs=')[0])
OUT=ROOT/'art/civic_instruments';OUT.mkdir(exist_ok=True)
def instrument(k):
    if k=="woodland":
        C((0,0,.13),.23,.30,.26,wood,10);C((0,0,.28),.25,.25,.045,ivory,10)
        ring((0,0,.25),.25,.025,gold)
        for i in range(6):
            a=i*math.tau/6;L((.23*math.cos(a),.23*math.sin(a),.04),(.25*math.cos(a+.3),.25*math.sin(a+.3),.25),.012,.012,ivory)
    elif k=="royal":
        B((0,0,.055),(.48,.23,.11),wood)
        L((-.20,0,.10),(-.20,0,.74),.035,.025,gold)
        L((.20,0,.10),(.09,0,.43),.045,.035,teal)
        L((-.20,0,.74),(.09,0,.43),.039,.035,wood)
        L((-.20,0,.10),(.20,0,.10),.04,.04,wood)
        for i in range(7):
            x=-.16+i*.045;L((x,0,.14),(x,0,.68-i*.048),.008,.008,ivory)
    elif k=="sky":
        for x in [-.26,.26]:L((x,0,0),(x,0,.76),.034,.027,wood)
        L((-.30,0,.76),(.30,0,.76),.033,.033,gold)
        for i in range(5):
            x=-.20+i*.10;h=.17+i*.05
            L((x,0,.76),(x,0,.64),.008,.008,ivory)
            C((x,0,.64-h/2),.035,.035,h,blue if i%2 else gold,8)
    elif k=="marsh":
        B((0,0,.06),(.46,.24,.12),wood)
        for i in range(6):
            x=-.19+i*.075;h=.28+i*.045
            C((x,0,.12+h/2),.030,.034,h,leaf if i%2 else gold,8)
        B((0,0,.23),(.46,.09,.07),ivory)
    else:
        C((0,0,.08),.27,.31,.16,stone,8)
        L((-.22,0,.16),(-.22,0,.64),.035,.035,wood)
        L((.22,0,.16),(.22,0,.64),.035,.035,wood)
        L((-.22,0,.64),(.22,0,.64),.035,.035,gold)
        for x,h in [(-.13,.22),(.13,.30)]:
            L((x,0,.64),(x,0,.53),.012,.012,gold)
            C((x,0,.53-h/2),.10,.045,h,plum,8)
            S((x,0,.53-h),(.035,.035,.035),gold)
rows=[]
for k in ["woodland","royal","sky","marsh","root"]:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    instrument(k);rows.append(export_prop(k))
(OUT/'manifest.json').write_text(json.dumps(rows,indent=2)+'\n')
