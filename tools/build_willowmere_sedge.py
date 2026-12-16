"""Sedgewater Seed Kiosk kit: the fen's walled seed garden east of the landing.
Blender 5.2.1 source, one vertex-coloured single-surface GLB per prop.
Run: blender -b --factory-startup -P tools/build_willowmere_sedge.py -- <repo> <dest>
"""
import sys, math, json
from pathlib import Path
REPO,DEST=map(Path,sys.argv[sys.argv.index("--")+1:])
exec((REPO/"tools/build_cloudgrove_academy.py").read_text(encoding="utf8").rsplit("rows=[]",1)[0])
OUT=DEST
wood="917a65"; sage="7ea08a"; cream2="e3dfcd"; slate="4f6f7a"; reed="6f9a6c"; lily="d9a7b8"; amber="e8c377"; dew="9fd8e0"; rose="c98ea4"
def kiosk():
    B((0,0,.11),(5.6,4.2,.22),wood)
    for x in [-2.55,2.55]:
        for y in [-1.85,1.85]:
            B((x,y,.95),(.24,.24,1.66),cream2)
    B((0,1.72,1.35),(5.1,.18,2.50),sage)
    B((0,1.62,2.46),(5.26,.26,.14),wood)
    for side in [-1,1]:
        B((side*2.52,0,1.05),(.16,3.2,1.60),cream2)
        B((side*1.95,-1.86,.95),(1.30,.16,1.50),sage)
    B((0,-1.86,2.32),(4.2,.16,.22),wood)
    for x in [-.66,.66]:
        B((x,-1.90,1.15),(.14,.20,1.60),wood)
        B((x,-1.90,.98),(.34,.24,1.20),sage)
    for x in [-1.05,1.05]:
        B((x,-2.02,.86),(1.0,.26,.22),wood)
        for i in range(4):S((x-.33+i*.22,-2.02,1.02),(.10,.10,.08),[lily,amber,reed,dew][i])
    for i,(w,d,z) in enumerate([(6.0,4.6,2.72),(5.0,3.8,3.08),(3.7,2.8,3.42),(2.2,1.5,3.72)]):
        B((0,0,z),(w,d,.32 if i<2 else .28),slate if i%2==0 else "46626f")
    S((0,0,3.96),(.16,.16,.24),brass)
    L((0,-2.0,2.30),(0,-2.12,2.06),.03,.03,brass)
    B((0,-2.14,1.86),(.96,.08,.44),cream2)
    B((0,-2.18,1.86),(.70,.04,.28),sage)
    for x in [-1.05,1.05]:
        B((x,-2.06,1.98),(.22,.22,.30),amber)
        B((x,-2.06,2.16),(.28,.28,.05),wood)
    B((0,-2.16,.11),(1.6,.5,.20),cream2)
def stall():
    for x in [-1.05,1.05]:
        for y in [-.5,.5]:
            B((x,y,.62),(.12,.12,1.24),wood)
    B((0,0,.72),(2.3,1.1,.10),cream2)
    B((0,-.52,.52),(2.3,.08,.16),wood)
    for i in range(6):
        x=-.95+i*.38
        B((x,0,1.62),(.38,1.5,.08),sage if i%2 else cream2,(0.16,0,0))
    B((0,-.74,1.42),(2.36,.06,.10),brass)
    for i in range(3):
        x=-.72+i*.72
        C((x,0,.89),.19,.23,.20,wood,8)
        ring((x,0,1.00),.22,.03,brass)
        for j in range(4):
            S((x+.07*math.cos(j*math.tau/4),.07*math.sin(j*math.tau/4),1.02),(.075,.075,.06),[lily,amber,dew,reed][j])
def arbor():
    for x in [-1.35,1.35]:
        C((x,0,.10),.18,.24,.20,cream2,8)
        L((x,0,.20),(x,0,2.16),.085,.10,wood)
    for i in range(11):
        t=math.pi*i/10
        x=1.35*math.cos(t); z=2.16+.62*math.sin(t)
        B((x,0,z),(.20,.16,.16),wood,(0,t+math.pi/2,0))
    for t in [0.30,0.50,0.70]:
        x=1.35*math.cos(math.pi*t); z=2.16+.62*math.sin(math.pi*t)
        L((x,0,z-.06),(x,0,z-.34),.02,.02,brass)
        B((x,0,z-.52),(.20,.20,.28),amber)
        B((x,0,z-.36),(.26,.26,.05),brass)
        B((x,0,z-.68),(.24,.24,.05),brass)
    for x in [-1.35,1.35]:
        for j in range(4):
            S((x+.09*(1 if x>0 else -1),.10,.66+j*.40),(.15,.14,.12),reed)
            if j%2==0:S((x+.15*(1 if x>0 else -1),.16,.78+j*.40),(.09,.09,.07),[lily,rose][(j//2)%2])
def urn():
    C((0,0,.08),.34,.40,.16,cream2,12)
    C((0,0,.26),.16,.26,.24,cream2,10)
    C((0,0,.46),.40,.30,.20,cream2,12)
    C((0,0,.565),.34,.34,.03,"327d8a",12)
    ring((0,0,.56),.38,.035,brass)
    for i in range(6):
        t=i*math.tau/6+.3
        x=.24*math.cos(t); y=.24*math.sin(t)
        L((x,y,.58),(x+.05,y,.98+.10*math.sin(i*2)),.03,.02,reed)
        S((x+.05,y,1.0+.10*math.sin(i*2)),(.10,.10,.08),[lily,rose,dew][i%3])
def counter():
    B((0,0,.42),(2.4,.9,.84),wood)
    B((0,0,.90),(2.52,.96,.12),cream2)
    for i in range(4):
        x=-.9+i*.6
        B((x,-.46,.46),(.48,.06,.42),cream2)
        B((x,-.50,.50),(.14,.04,.05),brass)
        if i%2==0:B((x,-.49,.60),(.26,.03,.18),sage)
    C((.92,0,1.04),.12,.16,.06,brass,10)
    L((.92,0,1.08),(.92,0,1.34),.02,.02,brass)
    L((.70,0,1.34),(1.14,0,1.34),.025,.025,brass)
    for x in [-.22,.22]:
        C((.92+x,0,1.28),.12,.06,.05,brass,10)
    ring((.92,0,1.34),.10,.02,brass,(math.pi/2,0,0))
def shelf():
    for x in [-.95,.95]:
        B((x,0,.85),(.14,.5,1.70),wood)
    for z in [.12,.55,.98,1.41]:
        B((0,0,z),(2.06,.56,.08),cream2)
    for r in range(3):
        z=.55+r*.43+.13
        for i in range(5):
            x=-.78+i*.39
            if (i+r)%3==2:
                C((x,0,z-.06),.09,.11,.20,[lapis,plum,sage][i%3],8)
            else:
                B((x,0,z-.05),(.24,.06,.27),[sage,lily,dew,amber][i%4])
    B((0,0,1.72),(2.14,.56,.10),brass)
def stool():
    C((0,0,.42),.32,.32,.10,wood,12)
    C((0,0,.47),.26,.26,.03,reed,12)
    ring((0,0,.44),.30,.03,brass)
    for i in range(4):
        t=i*math.tau/4+.6
        L((.22*math.cos(t),.22*math.sin(t),.38),(.32*math.cos(t),.32*math.sin(t),.02),.04,.045,wood)
rows=[]
for name,fn in [("kiosk",kiosk),("stall",stall),("arbor",arbor),("urn",urn),("counter",counter),("shelf",shelf),("stool",stool)]:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop("sedge_"+name))
(OUT/"manifest.json").write_text(json.dumps(rows,indent=2)+"\n")
print("WILLOWMERE_SEDGE_ASSETS",rows,flush=True)
