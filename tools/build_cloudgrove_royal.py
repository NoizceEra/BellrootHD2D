import sys, math, json
from pathlib import Path
REPO,DEST=map(Path,sys.argv[sys.argv.index("--")+1:])
exec((REPO/"tools/build_cloudgrove_academy.py").read_text(encoding="utf8").rsplit("rows=[]",1)[0])
OUT=DEST
def villa():
    B((0,0,.18),(5.7,3.5,.36),cream)
    B((0,0,1.60),(5.3,3.1,2.65),cream)
    B((0,0,2.99),(5.75,3.45,.20),brass)
    for x in [-1.83,1.83]:
        C((x,0,3.56),1.37,.15,1.05,lapis,8)
        S((x,0,4.22),(.11,.11,.24),brass)
        for y in [-1.57,1.57]:
            B((x,y,1.82),(.78,.10,1.1),indigo)
            B((x,y*1.04,1.83),(.065,.07,1.0),brass)
            B((x,y*1.04,1.83),(.68,.07,.07),brass)
    for x in [-.72,.72]:
        C((x,-1.61,.98),.14,.20,1.73,cream,8)
        ring((x,-1.61,1.77),.17,.035,brass)
    B((0,-1.58,.97),(1.02,.12,1.65),indigo)
    B((0,-1.76,1.90),(1.75,.40,.15),brass)
    for x in [-2.53,2.53]:
        B((x,-1.59,1.54),(.23,.19,2.45),lapis)
        B((x,-1.71,2.66),(.34,.21,.16),brass)
    for x in [-1.83,1.83]:
        for i in range(7):
            t=i*math.pi/6
            B((x+.44*math.cos(t),-1.64,2.31+.32*math.sin(t)),(.16,.13,.14),brass,(0,t,0))
        B((x,-1.78,1.22),(1.0,.44,.13),cream)
        for i in range(5):
            xx=x-.38+i*.19
            S((xx,-1.86,1.38),(.12,.12,.15),"78ad9b")
    B((0,-1.67,2.60),(1.38,.12,.22),lapis)
    S((0,-1.77,2.60),(.19,.06,.22),brass)
    C((0,0,3.53),.91,.05,.96,plum,10)
    S((0,0,4.10),(.18,.18,.26),crystal)
def spire():
    C((0,0,.2),.68,.82,.40,cream,10)
    C((0,0,1.8),.42,.57,2.8,lapis,10)
    for z in [.55,1.5,2.8,3.25]:ring((0,0,z),.51,.05,brass)
    for i in range(4):
        t=i*math.tau/4
        L((.52*math.cos(t),.52*math.sin(t),.45),(.40*math.cos(t),.40*math.sin(t),3.03),.048,.045,cream)
    C((0,0,3.7),.74,.08,1.12,indigo,10)
    S((0,0,4.42),(.17,.17,.31),crystal)
def lamp():
    C((0,0,.12),.23,.32,.24,cream,8)
    L((0,0,.25),(0,0,1.72),.055,.055,brass)
    for s in [-1,1]:
        L((0,0,1.55),(s*.27,0,1.72),.035,.035,brass)
        S((s*.27,0,1.49),(.15,.15,.22),crystal)
        C((s*.27,0,1.73),.04,.19,.13,lapis,8)
def brace():
    B((0,0,-.13),(2.0,.42,.26),brass)
    for x in [-.88,.88]:
        L((x,0,-.16),(x*.31,0,-1.35),.11,.10,cream)
    B((0,0,-1.35),(.7,.36,.20),lapis)
    S((0,0,-1.58),(.18,.18,.26),crystal)
def tapestry():
    L((-.64,0,1.95),(.64,0,1.95),.035,.035,brass)
    for i in range(8):
        x=-.49+i*.14
        B((x,0,1.35),(.14,.07,1.04+(.18 if i in [3,4] else 0)),lapis if i in [0,7] else plum)
    S((0,-.07,1.47),(.24,.035,.29),brass)
    S((0,-.12,1.47),(.10,.035,.14),crystal)
def divan():
    B((0,0,.12),(2.2,.84,.24),cream)
    B((0,0,.48),(2.02,.74,.45),lapis)
    B((0,.34,.86),(2.04,.16,.48),plum)
    for x in [-.97,.97]:
        B((x,0,.75),(.18,.85,.28),brass)
    for x in [-.58,.58]:S((x,.06,.78),(.30,.23,.15),cream)
rows=[]
for name,fn in [("villa",villa),("spire",spire),("lantern",lamp),("bridge_brace",brace),("tapestry",tapestry),("divan",divan)]:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop("royal_"+name))
(OUT/'manifest.json').write_text(json.dumps(rows,indent=2)+'\n')
print("ROYAL_ASSETS",rows,flush=True)
