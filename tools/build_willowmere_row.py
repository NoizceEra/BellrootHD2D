"""Lilygate Row kit: Reedgate's western hamlet on the Willowmere branch.
Blender 5.2.1 source, one vertex-coloured single-surface GLB per prop.
Run: blender -b --factory-startup -P tools/build_willowmere_row.py -- <repo> <dest>
"""
import sys, math, json
from pathlib import Path
REPO,DEST=map(Path,sys.argv[sys.argv.index("--")+1:])
exec((REPO/"tools/build_cloudgrove_academy.py").read_text(encoding="utf8").rsplit("rows=[]",1)[0])
OUT=DEST
wood="917a65"; sage="7ea08a"; thatch="c9a968"; heron="cfd3c0"; slate="5f7f8c"; reed="6f9a6c"; lily="d9a7b8"; amber="e8c377"
def home(tint,roof,trim):
    B((0,0,.12),(5.9,3.9,.24),cream)
    B((0,.1,1.42),(4.85,3.0,2.55),tint)
    # Corner posts and a half-timbered band give the two cottages distinct silhouettes.
    for x in [-2.35,2.35]:
        B((x,-1.46,1.42),(.19,.18,2.55),trim)
    B((0,-1.50,2.36),(4.9,.12,.20),trim)
    B((0,0,2.78),(5.35,3.55,.18),brass)
    # Steep thatched gable: stacked cornice slabs instead of a plain cone.
    for i,(w,d,z) in enumerate([(5.45,3.65,2.92),(4.5,3.05,3.30),(3.3,2.25,3.66),(2.0,1.35,3.98)]):
        B((0,0,z),(w,d,.34 if i<2 else .30),roof)
    S((0,0,4.22),(.14,.14,.22),brass)
    # Arched door, round windows either side, and a lantern bracket.
    B((0,-1.53,.94),(.86,.12,1.52),trim)
    B((0,-1.60,.94),(.70,.10,1.34),indigo)
    C((0,-1.62,1.70),.0,.43,.30,trim,10,(math.pi/2,0,0))
    for x in [-1.62,1.62]:
        ring((x,-1.55,1.55),.30,.06,brass,(math.pi/2,0,0))
        S((x,-1.58,1.55),(.27,.08,.27),crystal)
        B((x,-1.56,1.55),(.05,.04,.56),brass)
    B((.90,-1.62,1.88),(.22,.26,.28),amber)
    B((.90,-1.63,2.06),(.30,.30,.06),trim)
    # Low stone step and two planters of reeds.
    B((0,-1.98,.14),(1.5,.5,.22),cream)
    for x in [-2.05,2.05]:
        C((x,-1.90,.30),.26,.34,.34,wood,8)
        ring((x,-1.90,.47),.33,.04,brass)
        for i in range(5):
            t=i*math.tau/5
            L((x+.09*math.cos(t),-1.90+.09*math.sin(t),.44),(x+.17*math.cos(t),-1.90+.17*math.sin(t),1.02+.16*math.sin(i*1.7)),.03,.015,reed)
            S((x+.17*math.cos(t),-1.90+.17*math.sin(t),1.04+.16*math.sin(i*1.7)),(.075,.075,.06),[lily,amber,cream][i%3])
def lantern():
    C((0,0,.09),.26,.34,.18,cream,10)
    C((0,0,.18),.13,.16,.06,brass,10)
    L((0,0,.18),(0,0,2.30),.06,.085,wood)
    # Curved bracket arm and the hanging reed lantern.
    L((0,0,2.24),(.42,0,2.36),.045,.035,brass)
    L((.42,0,2.36),(.42,0,2.08),.025,.025,brass)
    B((.42,0,1.78),(.34,.34,.50),amber)
    B((.42,0,2.06),(.44,.44,.08),brass)
    B((.42,0,1.51),(.40,.40,.07),brass)
    for x in [-.17,.17]:
        for y in [-.17,.17]:
            L((.42+x,y,1.54),(.42+x,y,2.04),.022,.022,indigo)
    for i in range(4):
        t=i*math.tau/4+math.pi/4
        S((.42+.24*math.cos(t),.24*math.sin(t),.28),(.13,.13,.10),reed)
        L((.42+.24*math.cos(t),.24*math.sin(t),.30),(.42+.19*math.cos(t),.19*math.sin(t),.72),.024,.016,reed)
        S((.42+.19*math.cos(t),.19*math.sin(t),.76),(.09,.09,.07),lily if i%2 else amber)
def planter():
    C((0,0,.10),.72,.86,.20,cream,12)
    C((0,0,.34),.88,.80,.30,wood,12)
    ring((0,0,.50),.80,.05,brass)
    C((0,0,.49),.74,.74,.05,"327d8a",12)
    for i in range(7):
        t=i*math.tau/7+.3
        x=.46*math.cos(t);y=.46*math.sin(t)
        C((x,y,.535),.24,.26,.03,reed if i%2 else "7fb27a",9)
        if i%2==0:
            S((x,y,.62),(.075,.075,.07),lily)
            S((x+.10,y,.60),(.06,.06,.055),amber)
        else:
            L((x,y,.53),(x,y,1.00),.026,.018,reed)
            S((x,y,1.04),(.08,.08,.20),"9c7d55")
def bench():
    for x in [-.86,.86]:
        B((x,0,.30),(.17,.56,.58),wood)
        B((x,0,.84),(.13,.14,.96),cream)
    for z in [.14]:
        B((0,0,.62),(2.05,.50,.12),wood)
    for i in range(3):
        B((0,.26,.94+i*.20),(2.0,.10,.15),cream if i%2 else wood)
    for x in [-.9,0,.9]:
        B((x,0,1.50),(.12,.16,.10),brass)
def bed():
    B((0,0,.25),(1.55,2.03,.27),wood)
    for x in [-.65,.65]:
        for y in [-.85,.85]: B((x,y,.13),(.17,.17,.26),brass)
    B((0,0,.48),(1.40,1.9,.24),cream)
    B((0,.30,.64),(1.42,1.18,.12),sage)
    B((0,-.63,.66),(1.10,.46,.16),cream)
    B((0,-1.01,.77),(1.57,.15,1.07),wood)
    for x in [-.62,.62]:S((x,-1.01,1.35),(.10,.10,.13),brass)
def table():
    for x in [-.68,.68]:
        for y in [-.36,.36]:B((x,y,.39),(.14,.14,.78),wood)
    B((0,0,.85),(1.76,1.02,.14),cream)
    B((0,0,.94),(.45,1.02,.035),sage)
    for x in [-.51,.51]:
        C((x,0,.99),.20,.22,.06,brass,10)
    C((0,.18,1.02),.16,.20,.22,wood,8)
    for i in range(3):
        S((0,.18,1.16),(.12,.12,.055),[lily,amber,reed][i])
def loom():
    for x in [-.63,.63]:
        B((x,0,.12),(.22,.8,.24),wood)
        B((x,0,.91),(.14,.14,1.58),cream)
    for z in [.48,1.58]:L((-.63,0,z),(.63,0,z),.06,.06,brass)
    for i in range(9):
        x=-.48+i*.12
        L((x,0,.53),(x,0,1.53),.012,.012,cream)
    B((0,-.04,.86),(1.03,.08,.48),sage)
    for z in [.69,.85,1.01]:B((0,-.09,z),(1.03,.028,.035),brass)
    # A half-woven reed panel hanging on the frame.
    B((0,.06,1.24),(.94,.05,.22),reed)
def hearth():
    B((0,0,.10),(1.34,.94,.20),cream)
    C((0,0,.52),.52,.62,.72,sage,10)
    ring((0,0,.88),.50,.07,brass)
    B((0,-.46,.44),(.56,.10,.40),indigo)
    B((0,-.50,.44),(.10,.05,.10),brass)
    C((0,.20,1.02),.16,.22,.26,wood,8)
    C((0,.20,1.20),.20,.10,.18,amber,8)
    for x in [-.44,.44]:
        L((x,0,.88),(x,0,1.34),.05,.03,wood)
        L((x,0,1.34),(0,0,1.44),.04,.03,wood)
rows=[]
for name,fn in [("home_reed",lambda:home(sage,thatch,cream)),("home_heron",lambda:home(heron,slate,wood)),
                ("lantern",lantern),("planter",planter),("bench",bench),
                ("bed",bed),("table",table),("loom",loom),("hearth",hearth)]:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop("row_"+name))
(OUT/"manifest.json").write_text(json.dumps(rows,indent=2)+"\n")
print("WILLOWMERE_ROW_ASSETS",rows,flush=True)
