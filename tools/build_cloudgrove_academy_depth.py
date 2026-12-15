import sys,math,json
from pathlib import Path
REPO,DEST=map(Path,sys.argv[sys.argv.index("--")+1:])
exec((REPO/"tools/build_cloudgrove_academy.py").read_text(encoding="utf8").rsplit("rows=[]",1)[0])
OUT=DEST
def astrolabe():
    C((0,0,.12),.52,.60,.24,cream,12)
    C((0,0,.53),.20,.30,.62,lapis,10)
    for t in [0,math.pi/3,2*math.pi/3]:
        ring((0,0,1.24),.53,.025,brass,(math.pi/2,t,0))
    S((0,0,1.24),(.15,.15,.15),crystal)
    for i in range(12):
        t=i*math.tau/12
        L((.43*math.cos(t),-.03,1.24+.43*math.sin(t)),(.49*math.cos(t),-.03,1.24+.49*math.sin(t)),.013,.013,ivory)
def alchemy():
    for x in [-.66,.66]: B((x,0,.36),(.13,.64,.72),cream)
    B((0,0,.76),(1.62,.88,.13),lapis)
    for i in range(5):
        x=-.59+i*.28
        C((x,.14,.98),.095,.14,.30,[crystal,plum,teal,rose,brass][i],10)
        C((x,.14,1.17),.045,.055,.12,brass,8)
    book(-.42,-.18,.86,indigo)
    ring((.34,-.12,.91),.15,.023,brass)
def scrollrack():
    B((0,0,.12),(1.55,.62,.24),cream)
    B((0,.13,.91),(1.50,.34,1.42),lapis)
    for x in [-.65,0,.65]: B((x,-.05,.92),(.10,.50,1.5),cream)
    for z in [.48,.92,1.36]:
        B((0,-.10,z),(1.48,.48,.08),brass)
        for x in [-.49,-.26,.26,.49]:
            C((x,-.12,z+.14),.078,.078,.28,ivory,8,(math.pi/2,0,0))
            C((x,-.27,z+.14),.08,.08,.024,brass,8,(math.pi/2,0,0))
def scriptorium():
    for x in [-.65,.65]: B((x,0,.37),(.13,.64,.74),cream)
    B((0,0,.79),(1.60,.82,.13),lapis)
    for x in [-.39,.14]: book(x,-.05,.89,plum)
    B((.38,-.11,.88),(.44,.36,.03),ivory)
    for y in [-.24,-.17,-.10,-.03]: B((.38,y,.902),(.30,.012,.006),indigo)
    C((.65,.24,.96),.06,.09,.20,brass,8)
    L((.65,.24,1.04),(.52,.24,1.37),.014,.006,ivory)
def garden():
    C((0,0,.12),.51,.60,.24,cream,12)
    C((0,0,.34),.58,.48,.36,lapis,12)
    ring((0,0,.52),.53,.03,brass)
    for i in range(7):
        t=i*math.tau/7;x=.35*math.cos(t);y=.35*math.sin(t)
        flower(x,y,.52,[ivory,rose,crystal][i%3])
    S((0,0,.83),(.24,.24,.20),leaf)
def banner():
    B((0,0,.09),(.56,.50,.18),cream)
    L((0,0,.15),(0,0,2.55),.06,.045,brass)
    B((0,0,2.45),(1.18,.10,.10),brass)
    B((0,0,1.85),(.92,.065,1.10),lapis)
    ring((0,-.05,1.87),.22,.022,brass,(math.pi/2,0,0))
    for i in range(8):
        t=i*math.tau/8; L((.10*math.cos(t),-.06,1.87+.10*math.sin(t)),(.18*math.cos(t),-.06,1.87+.18*math.sin(t)),.013,.013,ivory)
rows=[]
for name,fn in [('astrolabe',astrolabe),('alchemy',alchemy),('scrollrack',scrollrack),('scriptorium',scriptorium),('garden',garden),('banner',banner)]:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop('academy_'+name))
(OUT/'manifest.json').write_text(json.dumps(rows,indent=2)+'\n')
print('ACADEMY_DEPTH',rows,flush=True)
