import sys, math, json
from pathlib import Path
REPO,DEST=map(Path,sys.argv[sys.argv.index("--")+1:])
exec((REPO/"tools/build_cloudgrove_academy.py").read_text(encoding="utf8").rsplit("rows=[]",1)[0])
OUT=DEST
stone="8796aa"; oldgold="a99168"; bark="887564"; moss="729a89"
def ruin():
    B((0,0,.13),(6.7,4.2,.26),stone)
    for x in [-2.8,2.8]:
        C((x,0,1.5),.58,.77,2.74,cream,10)
        C((x,0,3.12),.12,.78,.58,lapis,10)
        for z in [.55,2.48]:ring((x,0,z),.69,.042,oldgold)
    B((0,.6,1.65),(4.4,2.8,2.8),indigo)
    B((0,.5,3.12),(4.8,3.15,.27),stone)
    for i in range(11):
        t=i*math.pi/10
        B((1.15*math.cos(t),-1.0,1.9+1.15*math.sin(t)),(.28,.43,.23),cream,(0,t,0))
    S((0,0,3.57),(.37,.37,.41),crystal)
    for x in [-2.4,2.4]:
        for j in range(4):
            L((x,-1.55,.15+j*.56),(x+.30*(-1)**j,-1.55,.76+j*.56),.12,.085,bark)
            S((x,-1.65,.7+j*.56),(.25,.16,.24),moss)
def column():
    C((0,0,.13),.57,.73,.26,stone,10)
    C((0,0,.7),.39,.48,.9,indigo,8)
    C((0,0,1.2),.55,.45,.23,oldgold,10)
    S((0,0,1.49),(.25,.25,.27),crystal)
    for i in range(3):
        t=i*math.tau/3
        L((.44*math.cos(t),.44*math.sin(t),.29),(.28*math.cos(t),.28*math.sin(t),1.36),.045,.035,bark)
def gate():
    for x in [-.92,.92]:
        C((x,0,.13),.38,.46,.26,stone,8)
        C((x,0,1.1),.24,.31,1.68,indigo,8)
        L((x,0,.2),(x*.83,-.2,1.96),.105,.055,bark)
    for i in range(15):
        t=i*math.pi/14
        B((.92*math.cos(t),0,1.96+.92*math.sin(t)),(.23,.45,.23),stone,(0,t,0))
    S((0,0,2.98),(.15,.18,.24),crystal)
def rootmass():
    C((0,0,-.26),2.1,2.2,.52,stone,12)
    C((0,0,-1.4),.54,1.88,1.8,indigo,10)
    for i in range(9):
        t=i*math.tau/9
        a=(1.83*math.cos(t),1.83*math.sin(t),-.27);b=(1.22*math.cos(t+.18),1.22*math.sin(t+.18),-1.8);c=(.48*math.cos(t+.4),.48*math.sin(t+.4),-3.7)
        L(a,b,.22,.13,bark);L(b,c,.13,.035,bark)
        S((a[0],a[1],-.52),(.34,.32,.29),moss)
    S((0,0,-2.82),(.26,.26,.5),crystal)
rows=[]
for name,fn in [("ruin",ruin),("column",column),("gate",gate),("rootmass",rootmass)]:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop("skyroot_"+name))
(OUT/'manifest.json').write_text(json.dumps(rows,indent=2)+'\n')
print("SKYROOT_ASSETS",rows,flush=True)
