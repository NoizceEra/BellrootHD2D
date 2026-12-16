"""Marsh kit for the Lilyglass Fen annex: Moonreed Pools, Shellsong Marsh and Tideglass Grove.
Blender 5.2.1 source, one vertex-coloured single-surface GLB per prop.
Run: blender -b --factory-startup -P tools/build_willowmere_marsh.py -- <repo> <dest>
"""
import sys, math, json
from pathlib import Path
REPO,DEST=map(Path,sys.argv[sys.argv.index("--")+1:])
exec((REPO/"tools/build_cloudgrove_academy.py").read_text(encoding="utf8").rsplit("rows=[]",1)[0])
OUT=DEST
wood="6a5544"; weave="8a6f55"; weave2="9a7d5f"; stone="8fa093"; stonedark="77897e"; moss="5b7a4a"
pale="cfe6ff"; whitepale="eef6ff"; reedstem="6f8f7c"; reedgreen="7a9257"; shell="e6d3bd"; shellpink="d9a7b8"; pearl="f6ecdc"
glass="9fd6d0"; glasslight="d6f2ec"; deep="2e5b66"; teal="7fb9c4"; sand="cfc4a6"; brass="c9a25a"; amber="e8c377"; rope="c9b48a"
def moon_basin():
    C((0,0,.10),1.55,1.55,.10,deep,18)
    C((0,0,.13),1.42,1.42,.05,teal,18)
    C((-.45,.35,.15),.72,.62,.02,"c8efe8",14)
    for i in range(15):
        a=-math.pi*0.5+i*(math.tau*0.72/14.0)
        x=1.78*math.cos(a); y=1.78*math.sin(a)
        h=.34+((i*7)%3)*.12
        B((x,y,h*.5+.08),(.50,.34,h),stone,(0,0,a+math.pi/2))
        S((x,y,h+.10),(.19,.15,.07),stonedark)
    for i in range(5):
        a=-math.pi*0.5+0.5+i*.34
        x=1.86*math.cos(a); y=1.86*math.sin(a)
        C((x,y,.85),.13,.20,.72,stone,8)
        S((x,y,1.62),(.12,.12,.10),pale)
    for i in range(4):
        t=i*1.6+.4
        x=.85*math.cos(t); y=.8*math.sin(t)
        L((x,y,.14),(x*.9,y*.9,.86),.028,.042,reedstem)
        S((x*.9,y*.9,.95),(.07,.07,.20),pale)
        S((x*.9,y*.9,1.06),(.045,.045,.09),whitepale)
    S((0,-1.9,.14),(.26,.22,.10),moss)
def moon_reed():
    for i in range(7):
        t=i*1.5
        x=.30*math.cos(t)*(.5+(i%3)*.35); y=.26*math.sin(t*1.2)
        h=1.0+((i*4)%4)*.18
        tx=x*.85+.06*math.sin(t)
        L((x,y,0),(tx,y*.8,h),.03,.045,reedstem)
        S((tx,y*.8,h+.10),(.07,.07,.22),pale)
        S((tx,y*.8,h+.22),(.045,.045,.10),whitepale)
        S((x*.85,y*.85,.35),(.08,.08,.10),glass)
def reed_lamp():
    S((.05,0,.06),(.28,.26,.10),moss)
    L((0,0,.05),(.10,.02,2.15),.07,.09,wood)
    L((.10,.02,2.15),(.62,.02,2.34),.05,.06,wood)
    L((.62,.02,2.34),(.62,.02,2.14),.02,.02,rope)
    C((.62,.02,2.10),.12,.17,.28,"ffdca0",10)
    C((.62,.02,2.32),.17,.06,.12,wood,10)
    C((.62,.02,1.98),.10,.02,.06,wood,8)
    for i in range(4):
        a=i*1.6
        L((.12*math.cos(a),.12*math.sin(a),.05),(.32*math.cos(a),.3*math.sin(a),.72),.02,.03,reedgreen)
def shell_cairn():
    C((0,0,.16),.95,.80,.32,stonedark,10)
    S((0,0,.36),(.72,.68,.14),moss)
    h=.38
    for i in range(5):
        r=.46-i*.07; th=.26-i*.03
        cx=.04*math.cos(i*1.3); cy=.04*math.sin(i*1.3)
        S((cx,cy,h+th*.5),(r,r*.92,th),shell if i%2==0 else shellpink)
        C((cx,cy,h+th*.3),r*1.02,r*.94,th*.5,"c9b49f",12)
        h+=th*.78
    for i in range(6):
        a=i*math.tau/6
        S((.5*math.cos(a),.5*math.sin(a),.42),(.09,.09,.09),"e8dcc8")
    L((0,0,h-.05),(.32,.06,h+.42),.10,.17,"f0e2cf")
    S((.32,.06,h+.42),(.14,.14,.15),pearl)
    C((.32,.06,h+.42),.10,.13,.16,"e6d3bd",8,(0,math.radians(70),0))
    for i in range(4):
        a=i*1.5+.7
        L((.74*math.cos(a),.66*math.sin(a),.10),(.80*math.cos(a),.70*math.sin(a),.52),.02,.03,reedgreen)
def shell_chime():
    for x in [-.95,.95]:
        L((x,0,0),(x,0,1.85),.07,.09,wood)
        S((x,0,.06),(.2,.2,.08),moss)
    L((-.95,0,1.85),(.95,0,1.86),.045,.045,weave)
    for i in range(5):
        x=-.72+i*.36
        h=1.86-(.34+((i*3)%3)*.10)
        L((x,0,1.86),(x,0,h),.012,.012,rope)
        S((x,0,h-.08),(.085,.06,.13),shell if i%2==0 else shellpink)
        S((x,0,h-.17),(.055,.05,.05),pearl)
    S((0,0,.08),(.3,.26,.07),moss)
def shell_bed():
    C((0,0,.05),.85,.70,.14,sand,12)
    for i in range(9):
        a=i*2.1; r=.22+.09*(i%4)
        x=r*math.cos(a); y=r*.85*math.sin(a)
        S((x,y,.14),(.14,.10,.05),shell if i%3 else shellpink)
        S((x,y,.18),(.05,.05,.045),pearl)
    for i in range(5):
        a=i*1.3+.5
        L((.55*math.cos(a),.42*math.sin(a),.06),(.62*math.cos(a),.46*math.sin(a),.42),.02,.03,reedgreen)
def mirror_pool():
    C((0,0,.08),1.75,1.75,.10,"3d6a70",18)
    C((0,0,.11),1.55,1.55,.06,glasslight,18)
    C((-.5,.4,.135),.85,.66,.02,"e4fbf6",14)
    for i in range(12):
        a=i*math.tau/12
        x=1.86*math.cos(a); y=1.86*math.sin(a)
        S((x,y,.12),(.40,.28,.14),stone)
        if i%3==0:
            S((x,y,.24),(.24,.20,.07),stonedark)
    S((1.74,.02,.14),(.34,.34,.10),stonedark)
    B((1.76,.04,.90),(.15,1.02,1.50),glass,(0,.12,-.06))
    B((1.76,.18,.92),(.13,.84,1.24),"e4fbf6",(0,.12,-.06))
    S((1.70,.02,1.66),(.16,.40,.08),stone)
    for i in range(3):
        a=1.1+i*.8
        x=1.32*math.cos(a); y=1.32*math.sin(a)
        C((x,y,.14),.20,.26,.06,"6f9f80",8)
        S((x,y,.22),(.10,.10,.06),glass)
def tide_bell():
    S((.05,0,.07),(.25,.23,.09),moss)
    L((0,0,.05),(.06,0,2.25),.075,.10,wood)
    L((.06,0,2.25),(.66,0,2.42),.05,.065,wood)
    L((.66,0,2.42),(.66,0,2.16),.014,.014,rope)
    C((.66,0,2.02),.16,.12,.26,brass,10)
    C((.66,0,1.90),.19,.19,.06,"b88f4a",10)
    S((.66,0,1.88),(.055,.055,.06),amber)
    for i in range(3):
        a=i*2.0+.4
        L((.12*math.cos(a),.12*math.sin(a),.05),(.36*math.cos(a),.32*math.sin(a),.62),.02,.03,reedgreen)
def wattle_fence():
    for x in [-1.10,0.0,1.10]:
        L((x,0,0),(x+.02,0,.86),.055,.06,wood)
    for i in range(6):
        z=.22+i*.105
        L((-1.15,0,z),(1.15,0,z),.035,.03,weave if i%2==0 else weave2)
        for j in range(3):
            x=-.7+j*.7+((i%2)*.35)
            S((x,0,z+.02),(.05,.05,.07),weave2)
    for i in range(4):
        x=-.75+i*.5
        L((x,0,.05),(x+.03,0,.42),.02,.03,reedgreen)
rows=[]
for name,fn in [("moon_basin",moon_basin),("moon_reed",moon_reed),("reed_lamp",reed_lamp),("shell_cairn",shell_cairn),("shell_chime",shell_chime),("shell_bed",shell_bed),("mirror_pool",mirror_pool),("tide_bell",tide_bell),("wattle_fence",wattle_fence)]:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop("marsh_"+name))
(OUT/"manifest.json").write_text(json.dumps(rows,indent=2)+"\n")
print("WILLOWMERE_MARSH_ASSETS",rows,flush=True)
