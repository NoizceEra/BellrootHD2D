import sys, math, json
from pathlib import Path
REPO,DEST=map(Path,sys.argv[sys.argv.index("--")+1:])
exec((REPO/"tools/build_cloudgrove_academy.py").read_text(encoding="utf8").rsplit("rows=[]",1)[0])
OUT=DEST
def palace():
    B((0,0,.18),(8.0,4.4,.36),cream)
    B((0,.15,2.0),(5.7,3.65,3.25),lapis)
    for x in [-3.1,3.1]:
        C((x,0,2.2),.64,.84,3.8,cream,10)
        C((x,0,4.45),.03,.92,1.35,indigo,10)
        S((x,0,5.19),(.12,.12,.21),brass)
    B((0,0,3.65),(6.2,4.1,.27),brass)
    C((0,0,4.44),.10,1.58,1.55,indigo,12)
    S((0,0,5.34),(.22,.22,.36),crystal)
    for x in [-2.1,-1.25,1.25,2.1]:
        B((x,-1.75,1.65),(.28,.14,1.9),cream)
        B((x,-1.84,2.15),(.18,.08,.9),crystal)
    B((0,-1.83,.99),(1.1,.13,1.65),indigo)
    for x in [-.78,.78]:
        C((x,-2.02,.99),.16,.22,1.65,cream,8)
    B((0,-2.04,1.91),(1.86,.4,.22),brass)
def shelves():
    B((0,0,.15),(1.65,.65,.30),cream)
    B((0,.16,1.13),(1.5,.36,1.9),indigo)
    for x in [-.72,.72]: B((x,-.05,1.15),(.11,.56,1.96),cream)
    for z in [.37,.96,1.55]:
        B((0,-.10,z),(1.5,.52,.08),brass)
        for i in range(6):
            x=-.60+i*.22
            B((x,-.1,z+.23),(.14,.34,.36+[0,.08,.04][i%3]),[plum,lapis,cream][i%3])
    C((0,0,2.19),.02,.63,.32,lapis,8)
    S((0,0,2.42),(.11,.11,.15),crystal)
def lens():
    C((0,0,.12),.57,.65,.24,cream,12)
    C((0,0,.62),.23,.35,.76,indigo,10)
    for t in [0,math.pi/3,2*math.pi/3]:
        ring((0,0,1.44),.58,.035,brass,(math.pi/2,t,0))
    S((0,0,1.44),(.27,.27,.27),crystal)
    for i in range(6):
        t=i*math.tau/6
        S((.58*math.cos(t),.58*math.sin(t),1.44),(.07,.07,.07),plum)
def warden(tint,root):
    S((0,0,.88),(.39,.32,.54),tint)
    C((0,0,1.38),.28,.44,.22,brass,8)
    S((0,0,1.65),(.31,.28,.31),cream)
    for side in [-1,1]:
        S((side*.18,-.24,1.67),(.10,.07,.10),crystal)
        S((side*.52,0,1.16),(.26,.29,.28),tint)
        L((side*.53,0,1.15),(side*.8,-.02,.64),.15,.10,cream)
        S((side*.80,-.02,.60),(.16,.14,.18),brass)
        for j in range(3):
            L((side*.34,.16,.85+j*.23),(side*(.62+j*.10),.22,1.28+j*.18),.10,.028,brass if root else lapis)
        L((side*.18,0,.52),(side*.30,0,.17),.14,.08,indigo)
    S((0,-.30,.99),(.16,.075,.20),crystal)
    ring((0,0,1.93),.43,.035,brass)
    if root:ring((0,0,.65),.47,.028,plum)
rows=[]
for name,fn in [("eternal_palace",palace),("eternal_archive",shelves),("eternal_lens",lens),("eternal_guardian_echo",lambda:warden(lapis,False)),("eternal_guardian_root",lambda:warden(plum,True))]:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop(name))
(OUT/'manifest.json').write_text(json.dumps(rows,indent=2)+'\n')
print("ETERNAL_ASSETS",rows,flush=True)
