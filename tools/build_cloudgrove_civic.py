import sys, math, json
from pathlib import Path
REPO,DEST=map(Path,sys.argv[sys.argv.index("--")+1:])
exec((REPO/"tools/build_cloudgrove_academy.py").read_text(encoding="utf8").rsplit("rows=[]",1)[0])
OUT=DEST
def pavilion():
    B((0,0,.12),(3.5,2.8,.24),cream)
    for x in [-1.35,1.35]:
        for y in [-1,1]:
            C((x,y,1.10),.12,.20,1.9,cream,8)
            ring((x,y,1.93),.18,.035,brass)
    C((0,0,2.31),.35,1.90,.72,lapis,8)
    S((0,0,2.76),(.16,.16,.24),crystal)
def fountain():
    C((0,0,.12),1.16,1.28,.24,cream,16)
    C((0,0,.27),1.03,1.03,.08,lapis,16)
    ring((0,0,.36),1.10,.07,brass)
    C((0,0,.60),.23,.38,.61,cream,10)
    C((0,0,.98),.46,.18,.18,lapis,12)
    S((0,0,1.22),(.16,.16,.24),crystal)
    for i in range(8):
        t=i*math.tau/8
        L((.2*math.cos(t),.2*math.sin(t),1.00),(.78*math.cos(t),.78*math.sin(t),.35),.022,.032,crystal)
def stall():
    B((0,0,.14),(2.1,1.22,.28),cream)
    B((0,.1,.58),(1.94,.9,.70),indigo)
    B((0,-.1,.99),(2.14,1.1,.14),brass)
    for x in [-.94,.94]:
        for y in [-.45,.45]:
            C((x,y,1.52),.055,.055,1.15,cream,6)
    for i in range(7):
        B((-.87+i*.29,0,2.12),(.29,1.37,.10),lapis if i%2 else cream,(.12,0,0))
    for i in range(4):
        C((-.66+i*.43,-.14,1.18),.12,.16,.25,[plum,crystal,brass,lapis][i],8)
def dispatch():
    B((0,0,.10),(1.4,.83,.2),cream)
    B((0,.05,.55),(1.25,.65,.73),indigo)
    B((0,0,.98),(1.5,.90,.13),brass)
    for i in range(3):
        B((-.40+i*.4,-.15,1.09),(.28,.44,.06),cream,(0,0,.12*i))
        B((-.40+i*.4,-.15,1.13),(.12,.12,.025),plum)
    for x in [-.55,.55]:
        C((x,.27,1.15),.08,.11,.26,lapis,8)
def bench():
    for x in [-.75,.75]:
        B((x,0,.25),(.19,.57,.50),cream)
    B((0,0,.53),(1.9,.62,.14),lapis)
    B((0,.29,.82),(1.9,.13,.45),indigo)
    for x in [-.88,.88]:
        S((x,.31,1.08),(.09,.09,.13),brass)
rows=[]
for name,fn in [("civic_pavilion",pavilion),("civic_fountain",fountain),("civic_stall",stall),("civic_dispatch",dispatch),("civic_bench",bench)]:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop(name))
(OUT/'manifest.json').write_text(json.dumps(rows,indent=2)+'\n')
print("CIVIC_ASSETS",rows,flush=True)
