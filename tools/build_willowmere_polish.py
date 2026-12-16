"""Willowmere polish kit: mossy boulders, marsh flowers, carved stone lantern, rope garland
with glowing bulbs, garden bench, plus interior clutter (crate, barrel, jar shelf, rug,
hanging herb bundle). Blender 5.2.1, one vertex-coloured single-surface GLB per prop.
Run: blender -b --factory-startup -P tools/build_willowmere_polish.py -- <repo> <dest>
"""
import sys, math, json
from pathlib import Path
REPO,DEST=map(Path,sys.argv[sys.argv.index("--")+1:])
exec((REPO/"tools/build_cloudgrove_academy.py").read_text(encoding="utf8").rsplit("rows=[]",1)[0])
OUT=DEST
wood="6a5544"; plank="7d6652"; plank2="8f7860"; rope="c9b48a"; stone="8fa093"; stonedark="77897e"; moss="4f7047"; mosslight="7fa35e"
bulb="ffe6a8"; glowc="ffd27a"; clay="b7794f"; claydark="96603d"; cloth="b05a6a"; cloth2="e6d3bd"; blossom="efc0cf"; blossom2="f2e6d4"; berry="e8a04a"; leaf="5d8a55"; fernc="4e7f4f"
def boulder():
    C((0,0,.26),.46,.62,.54,stone,9,(.1,.2,.14))
    S((-.42,.18,.20),(.36,.32,.26),stonedark)
    S((.44,-.12,.16),(.30,.28,.22),stone)
    S((.1,.42,.34),(.20,.18,.12),moss)
    S((-.5,.2,.36),(.16,.14,.08),mosslight)
    S((.36,.2,.3),(.12,.1,.06),mosslight)
    for i in range(5):
        a=i*1.6+.3
        L((.72*math.cos(a),.6*math.sin(a),.02),(.78*math.cos(a),.64*math.sin(a),.38),.02,.03,leaf)
def flower():
    S((0,0,.03),(.28,.26,.05),moss)
    for i in range(5):
        a=i*1.25; r=.18*((i%2)+1)
        x=r*math.cos(a); y=r*math.sin(a); h=.34+((i*3)%3)*.1
        L((x,y,0),(x*.8,y*.8,h),.022,.028,leaf)
        for j in range(5):
            b=j*math.tau/5
            S((x*.8+.07*math.cos(b),y*.8+.07*math.sin(b),h+.03),(.055,.05,.035),blossom if i%2 else blossom2)
        S((x*.8,y*.8,h+.05),(.035,.035,.035),berry)
        L((x*.6,y*.6,.12),(x*.6+.15*math.cos(a+1),y*.6+.15*math.sin(a+1),.21),.06,.02,fernc)
    for i in range(3):
        a=i*2.1
        S((.24*math.cos(a),.22*math.sin(a),.2),(.06,.06,.08),mosslight)
def stone_lantern():
    C((0,0,.06),.30,.36,.12,stonedark,8)
    C((0,0,.44),.11,.15,.64,stone,8)
    B((0,0,.20),(.36,.36,.08),stone)
    B((0,0,.78),(.48,.48,.10),stone)
    B((0,0,.97),(.30,.30,.24),bulb)
    for x in [-.17,.17]:
        for y in [-.17,.17]:
            B((x,y,.97),(.07,.07,.26),stonedark)
    B((0,0,1.13),(.58,.58,.10),stone)
    C((0,0,1.26),.10,.32,.17,stonedark,4)
    S((0,0,1.38),(.07,.07,.07),mosslight)
    S((.22,.1,1.19),(.13,.1,.05),moss)
    S((-.2,-.1,.24),(.14,.12,.05),mosslight)
def garland():
    pts=[(-6.0+i, -0.62*(1.0-((-6.0+i)/6.0)**2)) for i in range(13)]
    for i in range(1,13):
        L((pts[i-1][0],0,pts[i-1][1]),(pts[i][0],0,pts[i][1]),.03,.03,rope)
    for i in range(1,12):
        x=pts[i][0]; z=pts[i][1]
        S((x,0,z+.03),(.055,.05,.05),moss)
        if i%2==0:
            S((x,0,z-.10),(.075,.075,.11),bulb)
            S((x,0,z-.19),(.04,.04,.05),glowc)
        else:
            L((x,0,z-.02),(x+.1,0,z-.24),.02,.02,leaf)
            S((x+.1,0,z-.26),(.06,.05,.06),blossom)
    S((-6,0,0),(.06,.06,.06),rope); S((6,0,0),(.06,.06,.06),rope)
    S((-5.4,0,-.1),(.09,.08,.06),mosslight); S((5.3,0,-.12),(.09,.08,.06),mosslight)
def crate():
    B((0,0,.28),(.56,.56,.56),plank)
    for x in [-.26,.26]:
        for y in [-.26,.26]:
            B((x,y,.28),(.06,.06,.62),wood)
    B((0,0,.6),(.62,.62,.05),plank2)
    for y in [-.2,0,.2]:
        B((0,y,.14),(.58,.03,.05),plank2)
    S((0,0,.64),(.14,.06,.05),rope)
    S((-.16,.22,.63),(.1,.09,.04),mosslight)
def barrel():
    C((0,0,.36),.25,.30,.72,plank,12)
    C((0,0,.14),.29,.31,.06,stone,12)
    C((0,0,.34),.30,.30,.05,stone,12)
    C((0,0,.56),.28,.29,.06,stone,12)
    C((0,0,.725),.24,.25,.04,plank2,12)
    S((0,0,.3),(.05,.05,.14),rope) if False else None
    L((-.06,-.3,.5),(-.06,.3,.5),.02,.02,rope)
    S((.1,.12,.74),(.1,.09,.03),mosslight)
def jars():
    B((0,0,.06),(.86,.32,.07),plank)
    for x in [-.74,.74]:
        B((x,0,.08),(.06,.34,.14),wood)
    for (x,rz,c) in [(-.28,0,clay),(-.06,.05,claydark),(.16,-.04,clay),(.34,.04,cloth)]:
        C((x,rz,.16),.10,.13,.22,c,9)
        S((x,rz,.28),(.115,.115,.06),c)
        C((x,rz,.33),.05,.06,.06,rope,8)
        S((x,rz,.37),(.035,.035,.035),cloth2)
    S((.1,-.1,.12),(.07,.06,.04),mosslight)
def herb_bundle():
    L((0,0,0),(0,0,-.22),.02,.02,rope)
    L((-.07,0,-.2),(.07,0,-.2),.035,.035,wood)
    for i in range(7):
        a=i*math.tau/7
        h=-.58-((i*3)%3)*.1
        L((.02*math.cos(a),.02*math.sin(a),-.22),(.14*math.cos(a),.14*math.sin(a),h),.04,.028,leaf if i%2 else fernc)
        S((.14*math.cos(a),.14*math.sin(a),h-.03),(.05,.05,.06),blossom if i%3==0 else mosslight)
    S((0,0,-.24),(.065,.065,.05),rope)
    for j in range(3):
        S((.03*(-1)**j,.04,.02),(.05,.05,.05),moss)
def rug():
    S((0,0,.012),(1.0,.68,.018),cloth)
    S((0,0,.02),(.8,.52,.018),cloth2)
    S((0,0,.027),(.56,.35,.018),cloth)
    S((0,0,.034),(.3,.18,.018),blossom2)
    for x in [-.5,-.25,.25,.5]:
        B((x,0,.03),(.05,.9,.012),cloth2)
def bench():
    for x in [-.62,.62]:
        B((x,0,.22),(.12,.5,.44),wood)
        B((x,0,.48),(.14,.56,.08),plank2)
    B((0,0,.46),(1.5,.56,.10),plank)
    for y in [-.2,0,.2]:
        B((0,y,.515),(1.46,.04,.03),plank2)
    B((0,.25,.72),(1.5,.10,.34),plank)
    B((0,.25,.9),(1.54,.12,.05),plank2)
    S((-.4,0,.52),(.34,.22,.03),moss)
    S((.42,.02,.52),(.26,.2,.03),mosslight)
    for x in [-.5,.5]:
        L((x,.3,.72),(x,.34,.98),.025,.03,fernc)
rows=[]
for name,fn in [("boulder",boulder),("flower",flower),("stone_lantern",stone_lantern),("garland",garland),("crate",crate),("barrel",barrel),("jars",jars),("herb_bundle",herb_bundle),("rug",rug),("bench",bench)]:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop("deep_"+name))
mf=OUT/"manifest.json"
old=json.loads(mf.read_text()) if mf.exists() else []
ids={r["id"] for r in old}
old=[r for r in old if r["id"] not in ids] if False else old
combined=old+[r for r in rows if r["id"] not in {o["id"] for o in old}]
mf.write_text(json.dumps(combined,indent=2)+"\n")
print("WILLOWMERE_POLISH_ASSETS",rows,flush=True)
