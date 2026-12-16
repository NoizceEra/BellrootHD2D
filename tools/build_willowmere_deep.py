"""Deep-marsh kit for Willowmere: background forest trees, deadfall, ferns, bushes, hanging
vine/moss curtains, lily beds, a stump and marsh critters (frog, basking tortoise).
Blender 5.2.1 source, one vertex-coloured single-surface GLB per prop.
Run: blender -b --factory-startup -P tools/build_willowmere_deep.py -- <repo> <dest>
"""
import sys, math, json
from pathlib import Path
REPO,DEST=map(Path,sys.argv[sys.argv.index("--")+1:])
exec((REPO/"tools/build_cloudgrove_academy.py").read_text(encoding="utf8").rsplit("rows=[]",1)[0])
OUT=DEST
trunk="5f5344"; darkbark="473d34"; moss="4f7047"; mosslight="7fa35e"; deepmoss="3c5a3c"
fernc="4e7f4f"; fernl="7aa662"; pad="4d8a5c"; pad2="6fa86a"; lotus="efc0cf"; cream="f2e6d4"
frogc="6fa45f"; belly="c9d98a"; shellc="6a5f4a"; ridge="8a7a5e"; skin="7a8a5a"; cap="d9a86a"; glow="c8f0a0"; snagwood="6b5f50"; vine="5d8a55"
def giant():
    for i in range(9):
        t=i*math.tau/9
        L((0,0,1.1),(.86*math.cos(t),.86*math.sin(t),0.0),.17,.28,trunk)
    C((0,0,1.1),.32,.56,2.2,trunk,9)
    L((0,0,2.6),(.16,.05,4.2),.26,.32,trunk)
    L((.16,.05,4.2),(.04,.10,5.3),.20,.26,trunk)
    for i in range(3):
        a=i*2.1+.4
        L((.1,.05,2.9+i*.6),(1.1*math.cos(a),1.1*math.sin(a),3.4+i*.7),.07,.11,snagwood)
        L((1.1*math.cos(a),1.1*math.sin(a),3.4+i*.7),(1.5*math.cos(a),1.5*math.sin(a),3.1+i*.75),.03,.05,snagwood)
    for (x,y,z,r,h,c) in [(0,0,5.5,1.75,1.45,moss),(.9,.4,4.9,1.05,1.05,deepmoss),(-.95,-.5,4.85,1.1,1.05,moss),(.2,1.0,4.7,.85,.9,deepmoss),(-.3,-1.05,4.75,.9,.95,moss),(.6,-.8,4.3,.7,.8,deepmoss),(-.6,.85,4.25,.72,.8,moss)]:
        S((x,y,z),(r,r*.94,h),c)
    S((0,0,6.55),(.22,.22,.42),mosslight)
    for i in range(14):
        t=i*math.tau/14+.25
        rr=1.55 if i%2==0 else 1.15
        x=rr*math.cos(t); y=rr*math.sin(t)
        drop=2.5+((i*5)%6)*.22
        L((x*.86,y*.86,4.7),(x*1.04,y*1.04,4.7-drop),.05,.025,mosslight if i%3 else moss)
        S((x*1.04,y*1.04,4.7-drop),(.045,.045,.09),mosslight)
    for i in range(5):
        aa=i*1.9+.8
        S((.3*math.cos(aa),.3*math.sin(aa),1.4+i*.55),(.22,.18,.18),mosslight)
def snag():
    for i in range(6):
        t=i*math.tau/6+.3
        L((0,0,.5),(.62*math.cos(t),.62*math.sin(t),0.0),.12,.22,darkbark)
    C((0,0,.04),.52,.44,.62,darkbark,9)
    C((0,0,.02),.34,.36,.10,"1e1a16",9)
    L((0,0,.5),(.10,.04,2.0),.30,.36,snagwood)
    L((.10,.04,2.0),(-.08,.02,3.1),.24,.22,snagwood)
    C((-.08,.02,3.1),.20,.09,.34,snagwood,7,(.18,0,.12))
    for (a,z,ln,r) in [(.4,1.5,1.0,.12),(2.5,2.1,.8,.10),(4.3,2.6,.9,.11)]:
        bx=.10*math.cos(a); by=.10*math.sin(a)
        ex=bx+ln*math.cos(a); ey=by+ln*math.sin(a)
        L((bx,by,z),(ex,ey,z+.42),r,r*.55,snagwood)
        L((ex,ey,z+.42),(ex+.3*math.cos(a+.6),ey+.3*math.sin(a+.6),z+.30),r*.5,r*.2,darkbark)
    for z in [.8,1.6,2.4]:
        S((.22*math.cos(z),.22*math.sin(z),z),(.2,.16,.2),moss)
    for (x,y,z,s) in [(-.3,-.2,.72,.17),(.28,-.22,1.25,.13)]:
        B((x,y,z),(.26,.07,.05),cap,(0,.2,.15))
        B((x*.94,y*.94,z-.01),(.2,.05,.04),glow,(0,.2,.15))
    for i in range(4):
        a=i*1.5
        L((.42*math.cos(a),.42*math.sin(a),.03),(.5*math.cos(a),.5*math.sin(a),.44),.03,.04,fernc)
def fern():
    for i in range(9):
        a=i*math.tau/9+.2
        h=.85+((i*3)%3)*.2
        reach=1.35+((i*5)%3)*.12
        mx=reach*.55*math.cos(a); my=reach*.55*math.sin(a)
        ex=reach*math.cos(a); ey=reach*math.sin(a)
        L((.08*math.cos(a),.08*math.sin(a),.12),(mx,my,h*.95),.055,.05,fernc)
        L((mx,my,h*.95),(ex,ey,h*.55),.05,.025,fernl)
        for j in range(3):
            t=.25+j*.28
            px=.08*math.cos(a)+(mx-.08*math.cos(a))*t
            py=.08*math.sin(a)+(my-.08*math.sin(a))*t
            pz=.12+(h*.95-.12)*t
            for side in [-1,1]:
                L((px,pz and py or py,pz) if False else (px,py,pz),(px+.34*math.cos(a)*side+.14*math.cos(a),py+.34*math.sin(a)*side+.14*math.sin(a),pz+.10),.07,.02,fernc if (j+side)%2 else fernl)
    for i in range(5):
        a=i*1.4
        L((.05*math.cos(a),.05*math.sin(a),.05),(.22*math.cos(a),.22*math.sin(a),.55),.04,.03,fernc)
    S((0,0,.10),(.24,.24,.10),deepmoss)
def bush():
    for (x,y,z,r,h,c) in [(0,0,.55,1.05,.62,moss),(.62,.26,.42,.72,.5,deepmoss),(-.6,-.3,.42,.7,.48,moss),(.1,-.66,.38,.6,.44,deepmoss),(-.15,.7,.4,.64,.46,moss)]:
        S((x,y,z),(r,r*.9,h),c)
    for i in range(7):
        a=i*1.3+.5
        L((.2*math.cos(a),.2*math.sin(a),.12),(1.15*math.cos(a),1.05*math.sin(a),.92+((i*3)%3)*.12),.035,.02,snagwood)
    for i in range(8):
        a=i*1.9
        S((.8*math.cos(a),.72*math.sin(a),.78+((i*4)%3)*.1),(.14,.12,.1),mosslight)
    for i in range(5):
        a=i*1.2
        L((.5*math.cos(a),.46*math.sin(a),.04),(.55*math.cos(a),.5*math.sin(a),.4),.02,.03,fernc)
def vine_curtain():
    L((-.72,0,0),(.72,0,.02),.045,.045,vine)
    for i in range(9):
        x=-.68+i*.17
        ln=1.15+((i*5)%4)*.22
        sway=.10*math.sin(i*1.7)
        L((x,0,0),(x+sway*.5,sway*.4,-ln*.55),.026,.022,vine)
        L((x+sway*.5,sway*.4,-ln*.55),(x+sway,sway*.7,-ln),.022,.014,vine)
        for j in range(3):
            t=.25+j*.26
            lx=x+sway*t; lz=-ln*t
            S((lx+.08*(1 if j%2 else -1),.05,lz),(.10,.035,.075),fernl if j%2 else mosslight)
        S((x+sway,sway*.7,-ln-.05),(.06,.05,.09),mosslight)
    for i in range(4):
        x=-.45+i*.3
        S((x,0,-.03),(.10,.08,.08),moss)
def moss_curtain():
    L((-.8,0,0),(.8,0,0),.035,.035,moss)
    for i in range(15):
        x=-.78+i*.111
        ln=.55+((i*7)%5)*.17
        L((x,0,-.02),(x+.03*math.sin(i*2.1),.05*math.cos(i*1.3),-ln),.036,.018,mosslight if i%2 else moss)
        S((x+.03*math.sin(i*2.1),.05*math.cos(i*1.3),-ln-.04),(.045,.04,.08),mosslight)
    for i in range(6):
        S((-.7+i*.28,0,.02),(.09,.08,.07),deepmoss)
def lilybed():
    for i in range(8):
        a=i*math.tau/8+.3
        r=.35+.22*(i%3)
        x=r*math.cos(a); y=r*math.sin(a)
        pr=.42+((i*4)%3)*.12
        C((x,y,.03),pr,pr,.035,pad if i%2 else pad2,11)
        if i%3==0:
            S((x,y,.055),(.09,.09,.025),pad2)
    for (x,y) in [(-.28,.24),(.52,-.34),(.1,-.62)]:
        for j in range(6):
            a=j*math.tau/6+.4
            S((x+.15*math.cos(a),y+.15*math.sin(a),.16),(.11,.09,.085),lotus if j%2 else cream)
        S((x,y,.19),(.07,.07,.09),"e8c377")
    for (x,y) in [(.72,.52),(-.66,-.42)]:
        L((x,y,.03),(x,y,.34),.028,.022,fernc)
        S((x,y,.40),(.075,.075,.12),lotus)
def stump():
    for i in range(7):
        t=i*math.tau/7+.4
        L((0,0,.35),(.82*math.cos(t),.82*math.sin(t),0.0),.13,.22,trunk)
    C((0,0,.34),.42,.58,.72,trunk,10)
    C((0,0,.70),.40,.43,.06,"b08f6a",10)
    C((0,0,.73),.32,.34,.03,"8a6f55",10)
    S((.1,.05,.80),(.24,.22,.09),moss)
    for (x,y) in [(-.4,.2),(.34,.36),(.28,-.36)]:
        S((x,y,.78),(.2,.17,.12),mosslight)
    for (x,y,z,r) in [(.5,.12,.34,.16),(-.5,-.1,.26,.12)]:
        L((x,y,.1),(x*1.05,y,z+.16),.04,.06,"d8d0b0")
        S((x*1.05,y,z+.18),(r,r,r*.6),cap)
        S((x*1.05,y,z+.22),(r*.55,r*.55,r*.3),glow)
    for i in range(4):
        a=i*1.4+.3
        L((.6*math.cos(a),.55*math.sin(a),.02),(.66*math.cos(a),.6*math.sin(a),.42),.02,.03,fernc)
def frog():
    S((0,0,.09),(.16,.20,.095),frogc)
    S((0,.02,.05),(.13,.17,.06),belly)
    S((0,.15,.12),(.11,.10,.085),frogc)
    for x in [-.065,.065]:
        S((x,.19,.175),(.045,.045,.05),frogc)
        S((x,.20,.205),(.026,.026,.028),"151a12")
        S((x+.008,.21,.225),(.008,.008,.008),cream)
    for x in [-.13,.13]:
        S((x,-.02,.05),(.06,.10,.055),frogc)
        S((x*.9,-.14,.025),(.05,.07,.03),belly)
    S((0,-.16,.05),(.09,.08,.05),frogc)
    S((.05,.02,.13),(.05,.06,.03),mosslight)
def tortoise():
    S((0,0,.22),(.52,.68,.24),shellc)
    S((0,0,.30),(.44,.60,.20),ridge)
    S((0,0,.36),(.30,.44,.14),moss)
    for i in range(5):
        a=-.9+i*.45
        S((-.34*math.cos(a),.46*math.sin(a),.30),(.10,.13,.08),ridge)
        S((.34*math.cos(a),.46*math.sin(a),.30),(.10,.13,.08),ridge)
    S((0,-.06,.46),(.16,.20,.06),mosslight)
    L((0,.58,.22),(0,.84,.34),.11,.09,skin)
    S((0,.90,.36),(.10,.13,.095),skin)
    for x in [-.07,.07]:
        S((x,.96,.40),(.028,.028,.03),"151a12")
    S((0,.92,.33),(.07,.08,.05),belly)
    for x in [-.36,.36]:
        L((x,.36,.14),(x*1.1,.42,.03),.10,.11,skin)
        L((x,-.36,.14),(x*1.1,-.42,.03),.11,.12,skin)
    L((0,-.62,.16),(0,-.82,.12),.06,.035,skin)
    for i in range(5):
        a=i*1.3
        L((.4*math.cos(a),.5*math.sin(a),.04),(.46*math.cos(a),.56*math.sin(a),.30),.022,.03,fernc)
rows=[]
for name,fn in [("giant",giant),("snag",snag),("fern",fern),("bush",bush),("vine_curtain",vine_curtain),("moss_curtain",moss_curtain),("lilybed",lilybed),("stump",stump),("frog",frog),("tortoise",tortoise)]:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop("deep_"+name))
(OUT/"manifest.json").write_text(json.dumps(rows,indent=2)+"\n")
print("WILLOWMERE_DEEP_ASSETS",rows,flush=True)
