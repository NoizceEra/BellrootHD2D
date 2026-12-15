import sys, math, json
from pathlib import Path
REPO,DEST=map(Path,sys.argv[sys.argv.index("--")+1:])
exec((REPO/"tools/build_cloudgrove_academy.py").read_text(encoding="utf8").rsplit("rows=[]",1)[0])
OUT=DEST
def sailship():
    S((0,0,.60),(2.45,.72,.62),indigo)
    S((0,0,.99),(2.34,.64,.19),cream)
    for x in [-1.85,-1.15,0,1.15,1.85]:
        B((x,0,1.12),(.11,1.15,.12),brass)
    for y in [-.60,.60]:
        L((-2.10,y,1.10),(2.10,y,1.10),.042,.042,brass)
        for x in [-1.7,-.8,.8,1.7]: L((x,y,1.02),(x,y,1.38),.035,.035,cream)
    B((-.97,0,1.34),(.85,.83,.48),lapis)
    B((-.97,0,1.63),(1.0,1.04,.11),brass)
    for x,h in [(-.65,3.55),(1.03,3.05)]:
        L((x,0,1.04),(x,0,h),.055,.04,brass)
        for i in range(6):
            y=-.54+i*.18
            B((x+.16*math.cos(y*2.6),y,h-.86),(.065,.19,1.40),cream if i%2 else crystal,(0,.14,0))
        L((x,-.66,h-.13),(x,.66,h-.13),.038,.038,brass)
        for y in [-.6,.6]:L((x,y,h-.13),(x-.65,y*.8,1.17),.014,.014,brass)
        S((x,0,h+.08),(.09,.09,.13),crystal)
    S((2.45,0,.96),(.29,.23,.18),brass)
    for x in [-1.4,1.4]:S((x,0,.13),(.23,.23,.19),crystal)
def dock():
    C((0,0,.14),.65,.77,.28,cream,10)
    C((0,0,1.43),.29,.41,2.30,lapis,10)
    for z in [.47,1.52,2.5]:ring((0,0,z),.38,.05,brass)
    C((0,0,2.76),.46,.46,.22,cream,10)
    S((0,0,3.08),(.22,.22,.33),crystal)
    L((0,0,2.58),(.85,0,2.58),.09,.06,brass)
    ring((.87,0,2.35),.22,.035,brass,(math.pi/2,0,0))
def cargo():
    for x,z in [(-.37,.35),(.37,.27)]:
        B((x,0,z),(.67,.76,z*2),indigo)
        for y in [-.32,.32]:B((x,y,z),(.71,.09,z*2+.02),brass)
        B((x,0,z*2+.04),(.70,.79,.08),cream)
    C((0,.53,.23),.22,.26,.46,lapis,8)
    ring((0,.53,.39),.23,.03,brass)
def trellis():
    for x in [-.92,.92]:
        C((x,0,.14),.33,.43,.28,cream,8)
        L((x,0,.28),(x,0,1.89),.07,.07,brass)
    for i in range(13):
        t=i*math.pi/12
        B((.92*math.cos(t),0,1.89+.92*math.sin(t)),(.19,.33,.23),cream,(0,t,0))
        S((1.02*math.cos(t),.08,1.89+1.02*math.sin(t)),(.15,.16,.13),"78ad9b")
        if i%2==0:S((1.06*math.cos(t),-.08,1.89+1.06*math.sin(t)),(.11,.09,.10),plum)
    for x in [-.92,.92]:
        for z in [.53,.91,1.29,1.66]:S((x,.06,z),(.15,.18,.14),"78ad9b")
def garden():
    C((0,0,.15),.83,1.03,.3,cream,12)
    C((0,0,.42),.91,.73,.34,lapis,12)
    C((0,0,.59),.80,.80,.08,"648879",12)
    for i in range(7):
        t=i*math.tau/7
        x=.58*math.cos(t);y=.58*math.sin(t)
        L((x,y,.61),(x,y,1.10),.027,.019,"789d78")
        S((x,y,1.12),(.14,.13,.11),[plum,crystal,cream][i%3])
        for j in range(4):
            zz=.47-j*.27
            S((x*(1.45-j*.06),y*(1.45-j*.06),zz),(.13,.13,.21),"648879")
    S((0,0,.96),(.31,.31,.36),"8fbd92")
def roots():
    C((0,0,-.22),1.78,2.0,.44,"7e8494",10)
    C((0,0,-1.15),.43,1.73,1.42,"65718b",10)
    for i in range(6):
        t=i*math.tau/6
        L((1.58*math.cos(t),1.58*math.sin(t),-.15),(.72*math.cos(t),.72*math.sin(t),-2.2),.22,.06,"9e8968")
        S((1.42*math.cos(t),1.42*math.sin(t),-.46),(.36,.34,.30),"648879")
    S((0,0,-2.1),(.24,.24,.37),crystal)
def fall():
    for i in range(5):
        x=(i-2)*.15
        L((x,0,0),(x*.75,.16,-1.7),.13,.08,crystal)
        L((x*.75,.16,-1.7),(x*.4,.27,-3.5),.08,.045,crystal)
rows=[]
for name,fn in [("skyship",sailship),("mooring",dock),("cargo",cargo),("trellis",trellis),("hanging_planter",garden),("root_suspension",roots),("cascade",fall)]:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop("harbor_"+name))
(OUT/'manifest.json').write_text(json.dumps(rows,indent=2)+'\n')
print("HARBOR_ASSETS",rows,flush=True)
