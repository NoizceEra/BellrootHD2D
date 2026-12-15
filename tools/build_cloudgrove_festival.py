import sys, math, json
from pathlib import Path
REPO,DEST=map(Path,sys.argv[sys.argv.index("--")+1:])
exec((REPO/"tools/build_cloudgrove_academy.py").read_text(encoding="utf8").rsplit("rows=[]",1)[0])
OUT=DEST
def stage():
    C((0,0,.15),2.6,2.65,.30,cream,12)
    ring((0,0,.31),2.47,.06,brass)
    C((0,0,.32),2.37,2.37,.04,lapis,12)
    for x in [-1.9,1.9]:
        C((x,.7,1.36),.10,.17,2.14,cream,8)
        S((x,.7,2.54),(.14,.14,.22),crystal)
    L((-1.9,.7,2.36),(1.9,.7,2.36),.06,.06,brass)
    for i in range(9):
        x=-1.8+i*.45
        B((x,.74,2.07),(.29,.08,.46),[plum,crystal,brass][i%3])
def chimes():
    C((0,0,.12),.64,.74,.24,cream,10)
    L((0,0,.24),(0,0,2.54),.10,.08,lapis)
    C((0,0,2.54),.64,.14,.25,brass,10)
    for i in range(8):
        t=i*math.tau/8;x=.5*math.cos(t);y=.5*math.sin(t)
        L((x,y,2.45),(x,y,1.75+(i%3)*.13),.015,.015,brass)
        C((x,y,1.65+(i%3)*.13),.065,.10,.38,crystal if i%2 else brass,8)
    S((0,0,2.80),(.15,.15,.24),crystal)
def feast():
    for x in [-.88,.88]: B((x,0,.42),(.20,.78,.84),cream)
    B((0,0,.89),(2.38,1.05,.15),indigo)
    B((0,0,.99),(.43,1.10,.04),plum)
    for x in [-.83,0,.83]:
        C((x,0,1.08),.28,.30,.09,brass,10)
        for i in range(3):
            S((x-.16+i*.16,0,1.19),(.09,.09,.1),[crystal,plum,cream][i])
def banner():
    for x in [-1.65,1.65]:
        C((x,0,.14),.24,.35,.28,cream,8)
        L((x,0,.28),(x,0,2.80),.055,.045,brass)
        S((x,0,2.91),(.12,.12,.18),crystal)
    for i in range(10):
        x=-1.5+i/3;z=2.4+.13*(x*x)
        B((x,0,z),(.28,.055,.34),[lapis,plum,cream,brass][i%4])
        if i<9:L((x,0,z+.2),(x+1/3,0,2.4+.13*(x+1/3)**2+.2),.018,.018,brass)
def ticket():
    C((0,0,.1),.40,.50,.20,cream,10)
    C((0,0,.65),.16,.23,.9,lapis,8)
    B((0,0,1.20),(1.0,.25,.66),indigo)
    B((0,-.14,1.2),(.76,.035,.43),cream)
    for x in [-.23,0,.23]: S((x,-.17,1.2),(.063,.023,.06),crystal)
    S((0,0,1.68),(.14,.14,.22),brass)
rows=[]
for name,fn in [("stage",stage),("chimes",chimes),("feast",feast),("banner",banner),("ticket",ticket)]:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop("festival_"+name))
(OUT/'manifest.json').write_text(json.dumps(rows,indent=2)+'\n')
print("FESTIVAL_ASSETS",rows,flush=True)
