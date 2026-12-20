"""Willowmere storybook props: cozy turtle-fen dressing, one vertex-coloured mesh each.
Run: python tools/run_blender.py tools/build_willowmere_props.py -- <repo> <dest>
Z up, -Y front. Chunky, low-poly, warm: baked single models (no stacked scene assemblies).
"""
import sys, math, json, random
from pathlib import Path
REPO,DEST=map(Path,sys.argv[sys.argv.index("--")+1:])
src=(REPO/"tools/build_lebellia_environment.py").read_text(encoding="utf8").split("rows=[]\njobs=")[0]
src=src.replace("Path(__file__).resolve().parents[1]","Path(r'%s')"%REPO)
exec(src)
DEST.mkdir(parents=True,exist_ok=True)
OUT=DEST
random.seed(4417)
moss='6f9a58'; reedg='7fae5c'; cattail='8a5a3c'; shell='eadcc0'; coral='e59a86'; cap='d9685a'; cap2='e8a05a'; cap3='b98ad0'
cream='f1e6c9'; hull='5d8a86'; hullrim='d9b46a'; rope='c9a572'; barrel='9a6b43'; band='5a4030'; glow='ffd98a'; pink='f0a8bd'; clay='b9704f'; blue='6fa6b8'
def reed_clump():
    for i in range(9):
        a=i*math.tau/9+random.uniform(-.2,.2); r=random.uniform(.05,.22); h=random.uniform(.9,1.5)
        x,y=r*math.cos(a),r*math.sin(a)
        L((x,y,0),(x+.10*math.cos(a),y+.10*math.sin(a),h),.028,.012,reedg)
        if i%3==0:
            C((x+.10*math.cos(a),y+.10*math.sin(a),h-.1),.05,.05,.28,cattail,6)
    for i in range(4):
        a=i*math.tau/4+.4
        S((.30*math.cos(a),.30*math.sin(a),.05),(.15,.15,.08),moss)
def toadstools():
    spec=[(0,0,.30,.20,cap),(.34,.12,.20,.14,cap2),(-.28,.18,.16,.12,cap3),(.10,-.30,.22,.15,cap),(-.22,-.22,.13,.10,cap2)]
    for x,y,h,r,c in spec:
        C((x,y,h/2),r*.38,r*.30,h,cream,7)
        S((x,y,h+r*.1),(r,r,r*.62),c)
        for k in range(3):
            a=k*2.1+x
            S((x+r*.55*math.cos(a),y+r*.55*math.sin(a),h+r*.5),(r*.15,r*.15,r*.08),cream)
    for i in range(5):
        a=i*math.tau/5
        S((.55*math.cos(a),.55*math.sin(a),.04),(.12,.12,.05),moss)
def mushroom_lamp():
    S((0,0,.06),(.40,.40,.10),moss)
    C((0,0,.50),.12,.17,1.0,cream,8)
    S((0,0,1.05),(.52,.52,.30),'efb25f')
    S((0,0,.95),(.38,.38,.14),glow)
    for k in range(6):
        a=k*math.tau/6
        S((.34*math.cos(a),.34*math.sin(a),1.12),(.07,.07,.04),cream)
    for i in range(3):
        a=i*2.1; C((.30*math.cos(a),.30*math.sin(a),.14),.045,.04,.28,cream,6); S((.30*math.cos(a),.30*math.sin(a),.30),(.10,.10,.06),cap)
def skiff():
    B((0,0,.20),(1.9,.70,.22),hull)
    B((0,0,.33),(1.74,.82,.06),hullrim)
    B((0,.34,.30),(1.8,.07,.22),hull)
    B((0,-.34,.30),(1.8,.07,.22),hull)
    B((.98,0,.30),(.22,.50,.22),hull,(0,0,0))
    B((-.98,0,.30),(.22,.50,.22),hull)
    B((0,0,.40),(.12,.62,.05),rope)
    L((.9,-.05,.45),(1.15,-.05,.95),.03,.02,rope)
    S((1.15,-.05,.98),(.09,.09,.09),glow)
    B((-.35,0,.12),(.30,.55,.06),hullrim)
    L((-.10,.45,.40),(.55,.75,.05),.03,.025,barrel)
    B((.62,.78,.06),(.35,.12,.05),barrel)
    for x in [-1.1,1.1]:
        B((x,0,.08),(.10,.84,.16),band)
def net_rack():
    for x in [-.9,.9]:
        L((x,0,0),(x,0,1.6),.07,.06,barrel)
        S((x,0,1.64),(.10,.10,.10),hullrim)
    B((0,0,1.55),(1.9,.08,.07),barrel)
    for i in range(8):
        x=-.78+i*.22
        L((x,0,1.52),(x+.05*((i%3)-1),0,.55+.15*(i%2)),.012,.012,rope)
    for z in [.8,1.05,1.30]:
        B((0,0,z),(1.7,.02,.025),rope)
    S((-.55,.02,.55),(.09,.07,.07),shell); S((.40,.02,.62),(.08,.06,.06),coral); S((.05,.02,.70),(.09,.07,.07),shell)
    for k in range(3):
        S((.6*(k-1),.30,.12),(.17,.17,.12),moss)
def barrels():
    for x,y,h in [(-.35,0,.62),(.35,.05,.55),(0,.52,.58)]:
        C((x,y,h/2),.26,.23,h,barrel,10)
        ring((x,y,h*.30),.26,.018,band,(0,0,0)); ring((x,y,h*.72),.245,.018,band)
        C((x,y,h+.01),.24,.24,.03,'b88557',10)
    B((.75,-.45,.20),(.55,.45,.40),'b88557')
    B((.75,-.45,.41),(.58,.48,.04),cream)
    L((-.35,-.4,.02),(.1,-.58,.02),.03,.03,rope)
    S((-.38,-.38,.07),(.16,.14,.07),rope)
    S((-.78,.2,.13),(.20,.20,.13),moss)
def flower_tub():
    C((0,0,.27),.50,.58,.54,clay,12)
    ring((0,0,.50),.55,.035,'d98e6a')
    S((0,0,.62),(.52,.52,.16),moss)
    for i in range(9):
        a=i*math.tau/9; r=.14+.11*(i%3)
        x,y=r*math.cos(a),r*math.sin(a)
        L((x,y,.66),(x,y,.95+.1*(i%3)),.018,.012,reedg)
        S((x,y,1.0+.1*(i%3)),(.10,.10,.07),[pink,glow,'bfc4f0'][i%3])
def shell_chime():
    L((0,0,0),(0,0,2.1),.06,.05,barrel)
    B((.38,0,2.05),(.9,.06,.06),barrel)
    S((0,0,2.14),(.09,.09,.09),hullrim)
    for i,(x,len_) in enumerate([(.08,.55),(.30,.75),(.52,.50),(.70,.65)]):
        L((x,0,2.03),(x,0,2.03-len_),.008,.008,rope)
        S((x,0,2.03-len_),(.10,.05,.08),[shell,coral,shell,'c9dff0'][i])
    S((0,0,.07),(.34,.34,.09),moss)
rows=[]
for name,fn in [("reed_clump",reed_clump),("toadstools",toadstools),("mushroom_lamp",mushroom_lamp),("skiff",skiff),("net_rack",net_rack),("barrels",barrels),("flower_tub",flower_tub),("shell_chime",shell_chime)]:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop("willow_"+name))
(OUT/'manifest.json').write_text(json.dumps(rows,indent=2)+'\n')
print("WILLOW_PROPS",[(r['id'],r['triangles'],r['bytes']) for r in rows],flush=True)
