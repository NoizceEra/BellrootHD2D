import sys, math, json
from pathlib import Path
REPO,DEST=map(Path,sys.argv[sys.argv.index("--")+1:])
exec((REPO/"tools/build_cloudgrove_academy.py").read_text(encoding="utf8").rsplit("rows=[]",1)[0])
OUT=DEST
wood="917a65"; sage="80aa96"
def home(tint,roof):
    B((0,0,.12),(5.9,3.9,.24),cream)
    B((0,.1,1.45),(4.85,3.0,2.66),tint)
    for x in [-2.35,2.35]:
        B((x,-1.46,1.45),(.19,.18,2.66),cream)
    B((0,0,2.86),(5.3,3.5,.18),brass)
    C((0,0,3.39),.22,2.83,.94,roof,6)
    S((0,0,3.95),(.12,.12,.20),crystal)
    for x in [-1.55,1.55]:
        B((x,-1.49,1.58),(.78,.09,.83),indigo)
        B((x,-1.56,1.58),(.61,.065,.66),crystal)
        B((x,-1.60,1.58),(.055,.05,.72),brass)
        B((x,-1.60,1.58),(.66,.05,.055),brass)
    B((0,-1.48,.92),(.88,.14,1.60),indigo)
    B((0,-1.65,1.84),(1.25,.42,.16),brass)
    for x in [-1.8,1.8]:
        B((x,-1.91,.31),(1.24,.69,.16),wood)
        for dx in [-.54,.54]:
            L((x+dx,-2.18,.39),(x+dx,-2.18,1.02),.045,.045,brass)
        L((x-.54,-2.18,1.02),(x+.54,-2.18,1.02),.045,.045,brass)
        for i in range(3):
            S((x-.36+i*.36,-1.91,.51),(.18,.19,.16),sage)
            S((x-.36+i*.36,-1.92,.71),(.11,.11,.09),plum)
def bed():
    B((0,0,.25),(1.55,2.03,.27),wood)
    for x in [-.65,.65]:
        for y in [-.85,.85]: B((x,y,.13),(.17,.17,.26),brass)
    B((0,0,.48),(1.40,1.9,.24),cream)
    B((0,.30,.64),(1.42,1.18,.12),lapis)
    B((0,-.63,.66),(1.10,.46,.16),cream)
    B((0,-1.01,.77),(1.57,.15,1.07),indigo)
    for x in [-.62,.62]:S((x,-1.01,1.35),(.10,.10,.13),brass)
def stove():
    B((0,0,.14),(1.32,.94,.28),stone if 'stone' in globals() else cream)
    B((0,0,.67),(1.20,.86,.81),indigo)
    B((0,-.45,.58),(.67,.08,.45),wood)
    B((0,-.50,.58),(.12,.05,.12),brass)
    B((0,0,1.11),(1.35,.94,.16),brass)
    C((-.34,0,1.28),.23,.26,.22,lapis,10)
    C((.30,0,1.31),.16,.21,.29,cream,8)
    C((0,.27,1.65),.12,.12,.99,indigo,8)
def table():
    for x in [-.68,.68]:
        for y in [-.36,.36]:B((x,y,.39),(.14,.14,.78),wood)
    B((0,0,.85),(1.76,1.02,.14),cream)
    B((0,0,.94),(.45,1.02,.035),plum)
    for x in [-.51,.51]:
        C((x,0,.99),.20,.22,.06,brass,10)
        C((x,.23,1.09),.075,.08,.21,lapis,8)
def loom():
    for x in [-.63,.63]:
        B((x,0,.12),(.22,.8,.24),wood)
        B((x,0,.91),(.14,.14,1.58),cream)
    for z in [.48,1.58]:L((-.63,0,z),(.63,0,z),.06,.06,brass)
    for i in range(9):
        x=-.48+i*.12
        L((x,0,.53),(x,0,1.53),.012,.012,cream)
    B((0,-.04,.86),(1.03,.08,.48),lapis)
    for z in [.69,.85,1.01]:B((0,-.09,z),(1.03,.028,.035),brass)
rows=[]
for name,fn in [("home_lapis",lambda:home(lapis,indigo)),("home_sage",lambda:home(sage,plum)),("bed",bed),("stove",stove),("table",table),("loom",loom)]:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop("residential_"+name))
(OUT/'manifest.json').write_text(json.dumps(rows,indent=2)+'\n')
print("RESIDENTIAL_ASSETS",rows,flush=True)
