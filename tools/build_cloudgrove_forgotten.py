import sys, math, json
from pathlib import Path
REPO,DEST=map(Path,sys.argv[sys.argv.index("--")+1:])
exec((REPO/"tools/build_cloudgrove_academy.py").read_text(encoding="utf8").rsplit("rows=[]",1)[0])
OUT=DEST
stone="8993a0"; bronze="a79168"; dark="485363"; moss="789d85"
def citadel():
    B((0,0,.16),(7.4,4.4,.32),stone)
    B((0,.35,1.65),(4.7,3.3,2.7),dark)
    for x in [-3.0,3.0]:
        C((x,0,1.48),.64,.92,2.75,stone,10)
        ring((x,0,2.64),.70,.05,bronze)
        for i in range(5):
            t=i*math.tau/6
            B((x+.62*math.cos(t),.62*math.sin(t),3.05),(.30,.30,.51),cream)
        S((x,-.6,1.75),(.16,.08,.31),crystal)
    for x in [-1.9,1.9]:
        B((x,-1.39,1.54),(.24,.25,2.43),cream)
    for i in range(9):
        t=i*math.pi/8
        B((.95*math.cos(t),-1.45,1.52+.95*math.sin(t)),(.26,.35,.22),bronze,(0,t,0))
    B((0,.35,3.03),(4.9,3.4,.24),stone)
    for x in [-1.8,-.9,.9,1.8]:B((x,-1.12,3.34),(.48,.42,.43),stone)
    S((0,0,3.58),(.28,.28,.38),crystal)
def engine():
    C((0,0,.14),.8,.94,.28,stone,12)
    C((0,0,.63),.43,.60,.78,dark,10)
    ring((0,0,1.09),.61,.06,bronze)
    S((0,0,1.42),(.34,.34,.41),crystal)
    for i in range(6):
        t=i*math.tau/6
        L((.67*math.cos(t),.67*math.sin(t),.22),(.36*math.cos(t),.36*math.sin(t),1.5),.065,.045,bronze)
def guardian():
    C((0,0,.23),.33,.42,.32,dark,8)
    for s in [-1,1]:
        B((s*.20,-.04,.16),(.31,.49,.25),bronze)
        L((s*.22,0,.22),(s*.24,0,.67),.11,.14,stone)
    B((0,0,1.0),(.70,.48,.74),dark)
    S((0,-.27,1.08),(.23,.10,.23),crystal)
    for s in [-1,1]:
        S((s*.46,0,1.20),(.25,.25,.22),bronze)
        L((s*.49,0,1.17),(s*.69,0,.73),.13,.11,stone)
        B((s*.69,0,.58),(.27,.31,.35),dark)
        for z in [.88,1.16]:
            B((s*.36,-.25,z),(.10,.08,.22),bronze)
    C((0,0,1.43),.23,.30,.16,bronze,8)
    B((0,0,1.68),(.52,.40,.42),stone)
    B((0,-.23,1.72),(.40,.10,.10),crystal)
    for s in [-1,1]:L((s*.22,0,1.84),(s*.30,.05,2.02),.06,.02,bronze)
    ring((0,0,1.99),.30,.025,bronze)
def sentinel():
    guardian()
    for s in [-1,1]:
        B((s*.53,.10,1.35),(.35,.36,.42),dark)
        L((s*.48,.14,1.34),(s*.78,.20,1.58),.07,.025,bronze)
    S((0,-.30,.83),(.11,.06,.11),"d7aa78")
rows=[]
for name,fn in [("citadel",citadel),("engine",engine),("guardian_survey",guardian),("guardian_warden",sentinel)]:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop("forgotten_"+name))
(OUT/'manifest.json').write_text(json.dumps(rows,indent=2)+'\n')
print("FORGOTTEN_ASSETS",rows,flush=True)
