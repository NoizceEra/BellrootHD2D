"""Lantern Quay kit: the stilted fen harbor south of Lilyglass Fen.
Blender 5.2.1 source, one vertex-coloured single-surface GLB per prop.
Run: blender -b --factory-startup -P tools/build_willowmere_quay.py -- <repo> <dest>
"""
import sys, math, json
from pathlib import Path
REPO,DEST=map(Path,sys.argv[sys.argv.index("--")+1:])
exec((REPO/"tools/build_cloudgrove_academy.py").read_text(encoding="utf8").rsplit("rows=[]",1)[0])
OUT=DEST
wood="917a65"; sage="7ea08a"; thatch="c9a968"; slate="4f6f7a"; reed="6f9a6c"; lily="d9a7b8"; amber="e8c377"; tawny="9a8f74"; rope="c9b48a"
def hut():
    # Plank deck on short stilts, walls proud of the deck, wide slate roof.
    B((0,0,.12),(6.0,4.4,.24),wood)
    for x in [-2.6,2.6]:
        for y in [-1.8,1.8]:
            B((x,y,.36),(.22,.22,.34),tawny)
    B((0,0,1.38),(5.0,3.0,2.30),tawny)
    for x in [-2.42,2.42]:
        B((x,-1.48,1.38),(.20,.18,2.30),wood)
    B((0,-1.50,2.30),(5.0,.12,.18),wood)
    B((0,0,2.70),(5.4,3.5,.18),wood)
    for i,(w,d,z) in enumerate([(5.6,3.7,2.90),(4.6,3.05,3.28),(3.3,2.2,3.64),(2.0,1.3,3.96)]):
        B((0,0,z),(w,d,.34 if i<2 else .30),slate)
    S((0,0,4.20),(.14,.14,.22),brass)
    B((0,-1.54,.92),(.92,.12,1.50),wood)
    B((0,-1.61,.92),(.74,.10,1.32),indigo)
    C((0,-1.63,1.66),.0,.45,.30,wood,10,(math.pi/2,0,0))
    for x in [-1.66,1.66]:
        ring((x,-1.56,1.58),.30,.06,brass,(math.pi/2,0,0))
        S((x,-1.59,1.58),(.27,.08,.27),crystal)
    for x in [1.0]:
        L((x,-1.60,2.2),(x+.42,-1.60,2.34),.04,.03,brass)
        B((x+.42,-1.60,1.86),(.28,.28,.42),amber)
        B((x+.42,-1.60,2.10),(.34,.34,.07),brass)
    B((0,-2.02,.14),(1.6,.42,.20),cream)
    for x in [-2.3,2.3]:
        C((x,-1.95,.24),.24,.30,.26,wood,8)
        ring((x,-1.95,.38),.29,.04,brass)
        for i in range(4):
            t=i*math.tau/4
            L((x+.08*math.cos(t),-1.95+.08*math.sin(t),.40),(x+.15*math.cos(t),-1.95+.15*math.sin(t),.86),.028,.014,reed)
def pier():
    B((0,0,0.0),(4.0,6.0,.18),wood)
    for i in range(6):
        y=-2.5+i*1.0
        B((0,y,.10),(3.96,.06,.03),brass if i%2==0 else cream)
    for x in [-1.85,1.85]:
        for y in [-2.7,-.9,.9,2.7]:
            C((x,y,.34),.12,.14,1.60,wood,8)
            S((x,y,1.18),(.16,.16,.10),brass)
            L((x,y,1.02),(x,y+.55,1.12) if y<2.7 else (x,y-.55,1.12),.035,.03,rope)
        for y in [-1.8,0.0,1.8]:
            L((x,y-.9,.96),(x,y+.9,.96),.035,.035,rope)
    C((1.35,2.6,.86),.07,.09,1.5,wood,7)
    L((1.35,2.6,1.56),(1.35-.42,2.6,1.68),.04,.03,brass)
    B((.93,2.6,1.42),(.26,.26,.36),amber)
    B((.93,2.6,1.62),(.32,.32,.06),brass)
def skiff():
    C((0,0,.16),.18,.24,.32,wood,8)
    B((0,0,.24),(2.2,.46,.10),wood)
    for y in [-.25,.25]:
        B((0,y,.42),(2.2,.09,.28),tawny)
        for x in [-.82,0,.82]:
            B((x,y,.56),(.07,.11,.26),wood)
    S((1.16,0,.36),(.26,.22,.20),wood)
    B((0,0,.53),(.86,.44,.07),cream)
    B((-.55,0,.68),(.34,.36,.34),wood)
    ring((-.55,0,.86),.17,.035,brass)
    C((.98,0,.86),.05,.07,1.30,wood,7)
    L((.98,0,1.50),(.56,0,1.62),.035,.025,brass)
    B((.54,0,1.38),(.24,.24,.34),amber)
    B((.54,0,1.57),(.30,.30,.06),brass)
    L((-1.12,0,.50),(1.12,0,.46),.05,.03,wood)
def shrine():
    C((0,0,.10),.92,.98,.20,cream,12)
    C((0,0,.32),.78,.82,.24,tawny,12)
    for x in [-.52,.52]:
        C((x,0,1.10),.10,.13,1.56,wood,8)
        S((x,0,1.90),(.15,.15,.11),brass)
    B((0,0,1.92),(1.36,.20,.18),slate)
    B((0,0,2.06),(1.5,.26,.08),brass)
    L((0,0,1.86),(0,0,1.58),.02,.02,brass)
    C((0,0,1.42),.16,.24,.26,brass,10)
    S((0,0,1.44),(.25,.25,.25),amber)
    ring((0,0,1.44),.32,.035,brass)
    C((0,0,.62),.42,.46,.36,slate,10)
    S((0,0,.86),(.30,.30,.14),crystal)
    for i in range(4):
        t=i*math.tau/4+math.pi/4
        S((.62*math.cos(t),.62*math.sin(t),.44),(.12,.12,.10),reed)
        L((.62*math.cos(t),.62*math.sin(t),.46),(.52*math.cos(t),.52*math.sin(t),.82),.026,.016,reed)
        S((.52*math.cos(t),.52*math.sin(t),.84),(.08,.08,.06),lily if i%2 else amber)
def lantern():
    C((0,0,.08),.28,.34,.16,cream,10)
    C((0,0,.16),.14,.17,.34,wood,10)
    ring((0,0,.48),.17,.045,rope)
    ring((0,0,.56),.15,.045,rope)
    L((0,0,.30),(0,0,2.20),.075,.10,wood)
    ring((0,0,1.40),.13,.04,rope)
    L((0,0,2.12),(.44,0,2.26),.045,.035,brass)
    L((.44,0,2.26),(.44,0,1.98),.025,.025,brass)
    B((.44,0,1.66),(.32,.32,.46),amber)
    B((.44,0,1.94),(.42,.42,.07),brass)
    B((.44,0,1.41),(.38,.38,.06),brass)
    for x in [-.16,.16]:
        for y in [-.16,.16]:
            L((.44+x,y,1.44),(.44+x,y,1.92),.02,.02,indigo)
def crate():
    B((0,0,.30),(1.02,.86,.60),wood)
    for x in [-.40,.40]:
        B((x,0,.60),(.08,.88,.05),brass)
    for z in [.30,.44,.58]:
        B((0,0,z),(1.04,.88,.03),cream if z==.44 else wood)
    C((.12,.22,.86),.26,.32,.28,tawny,10)
    ring((.12,.22,1.00),.31,.04,brass)
    for i in range(5):
        t=i*math.tau/5
        S((.12+.18*math.cos(t),.22+.18*math.sin(t),1.02),(.09,.09,.07),[lily,amber,reed][i%3])
    ring((-.28,-.28,.24),.16,.045,rope,(0,.4,0))
    ring((-.28,-.28,.30),.14,.04,rope,(0,.6,0))
    B((-.30,.18,.14),(.36,.36,.26),cream)
def oars():
    for x in [-.70,.70]:
        B((x,0,.16),(.18,.42,.24),wood)
        B((x,0,.86),(.12,.12,1.48),cream)
    L((-.70,0,.42),(.70,0,.42),.055,.055,brass)
    L((-.70,0,1.32),(.70,0,1.32),.045,.045,brass)
    for x in [-.34,.34]:
        L((x,.06,1.50),(x+.34,-.20,.30),.045,.05,wood)
        B((x+.36,-.22,.24),(.24,.10,.60),cream,(0,.3,0))
        B((x+.06,.04,1.46),(.14,.10,.07),brass)
def bed():
    B((0,0,.25),(1.55,2.03,.27),wood)
    for x in [-.65,.65]:
        for y in [-.85,.85]: B((x,y,.13),(.17,.17,.26),brass)
    B((0,0,.48),(1.40,1.9,.24),cream)
    B((0,.30,.64),(1.42,1.18,.12),slate)
    B((0,-.63,.66),(1.10,.46,.16),cream)
    B((0,-1.01,.77),(1.57,.15,1.07),wood)
    for x in [-.62,.62]:S((x,-1.01,1.35),(.10,.10,.13),brass)
    S((0,.20,.76),(.38,.30,.06),sage)
def table():
    for x in [-.68,.68]:
        for y in [-.36,.36]:B((x,y,.39),(.14,.14,.78),wood)
    B((0,0,.85),(1.76,1.02,.14),cream)
    B((0,0,.94),(.45,1.02,.035),slate)
    C((-.42,.10,1.00),.10,.11,.30,cream,10,(0,0,0))
    B((-.42,.10,.99),(.52,.34,.03),cream,(0,.08,0))
    C((-.42,.10,1.02),.085,.085,.04,brass,10)
    S((.44,-.14,1.06),(.10,.10,.20),amber)
    C((.44,-.14,1.01),.12,.14,.06,brass,10)
    ring((.34,.22,1.00),.09,.03,rope)
rows=[]
for name,fn in [("hut",hut),("pier",pier),("skiff",skiff),("shrine",shrine),("lantern",lantern),("crate",crate),("oars",oars),("bed",bed),("table",table)]:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop("quay_"+name))
(OUT/"manifest.json").write_text(json.dumps(rows,indent=2)+"\n")
print("WILLOWMERE_QUAY_ASSETS",rows,flush=True)
