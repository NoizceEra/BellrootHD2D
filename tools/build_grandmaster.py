import sys, math, json
from pathlib import Path
REPO,DEST=map(Path,sys.argv[sys.argv.index("--")+1:])
exec((REPO/"tools/build_cloudgrove_academy.py").read_text(encoding="utf8").rsplit("rows=[]",1)[0])
OUT=DEST
def sentinel(tint,form):
    C((0,0,.29),.40,.53,.38,indigo,8)
    S((0,0,.94),(.48,.34,.58),tint)
    C((0,0,1.40),.28,.44,.22,brass,8)
    S((0,0,1.66),(.32,.27,.32),cream)
    for x in [-.20,.20]:
        S((x,-.23,1.69),(.105,.075,.105),crystal)
    B((0,-.31,1.50),(.13,.12,.16),brass)
    for side in [-1,1]:
        x=side*.62
        S((x,0,1.08),(.23,.28,.30),tint)
        L((x,0,1.13),(side*.86,-.02,.59),.15,.12,cream)
        S((side*.87,-.02,.53),(.17,.16,.22),brass)
        if form==0:
            L((side*.39,.12,1.18),(side*1.0,.22,1.66),.17,.045,lapis)
        elif form==1:
            B((side*.57,.12,1.27),(.26,.45,.44),brass)
        else:
            S((side*.60,.13,1.40),(.18,.17,.23),crystal)
    ring((0,0,1.05),.57,.035,brass)
    if form==2:ring((0,0,2.02),.40,.035,brass)
    S((0,-.34,1.05),(.14,.08,.18),crystal)
def scepter():
    L((0,0,0),(0,0,1.40),.07,.05,indigo)
    ring((0,0,1.50),.28,.045,brass,(math.pi/2,0,0))
    S((0,0,1.51),(.14,.12,.22),crystal)
def bow():
    for i in range(12):
        t=-math.pi/2+i*math.pi/12;u=t+math.pi/12
        L((.43*math.cos(t),0,.76+.70*math.sin(t)),(.43*math.cos(u),0,.76+.70*math.sin(u)),.055,.055,lapis)
    L((0,0,.06),(0,0,1.46),.012,.012,ivory)
    S((.43,0,.76),(.09,.09,.12),brass)
def blade():
    L((0,0,0),(0,0,.35),.065,.065,indigo)
    B((0,0,.36),(.48,.15,.10),brass)
    L((0,0,.42),(0,0,1.58),.18,.012,crystal)
def maul():
    L((0,0,0),(0,0,1.20),.065,.065,indigo)
    B((0,0,1.25),(.82,.42,.38),lapis)
    for x in [-.40,.40]:B((x,0,1.25),(.12,.45,.44),brass)
def hook():
    L((0,0,0),(0,0,1.02),.06,.06,indigo)
    for i in range(9):
        t=math.pi-i*math.pi/9;u=t-math.pi/9
        L((.30+.30*math.cos(t),0,1.08+.30*math.sin(t)),(.30+.30*math.cos(u),0,1.08+.30*math.sin(u)),.055,.042,brass)
    S((0,0,1.04),(.10,.10,.11),crystal)
rows=[]
jobs=[("grand_guardian_wind",lambda:sentinel(lapis,0)),("grand_guardian_crown",lambda:sentinel("8d7556",1)),("grand_guardian_star",lambda:sentinel(plum,2)),("grand_scepter",scepter),("grand_bow",bow),("grand_blade",blade),("grand_maul",maul),("grand_hook",hook)]
for name,fn in jobs:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop(name))
(OUT/'manifest.json').write_text(json.dumps(rows,indent=2)+'\n')
print('GRAND_ASSETS',rows,flush=True)
