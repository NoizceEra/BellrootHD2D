"""Cloudgrove canopy kit: the tree's branches, foliage, islets and organic island edges. One vertex-coloured mesh each.
Run: python tools/run_blender.py tools/build_cloudgrove_canopy.py -- <repo> <dest>
"""
import sys, math, json, random
from pathlib import Path
REPO,DEST=map(Path,sys.argv[sys.argv.index("--")+1:])
src=(REPO/"tools/build_lebellia_environment.py").read_text(encoding="utf8").split("rows=[]\njobs=")[0]
src=src.replace("Path(__file__).resolve().parents[1]","Path(r'%s')"%REPO)
exec(src)
DEST.mkdir(parents=True,exist_ok=True)
OUT=DEST
random.seed(5521)
bark='86675a'; bark2='6d5248'; moss='8fcfae'; grass='7fb89a'; earth='a58d78'; rock='9aa3b8'
teal='6bbfa8'; teal2='4fa592'; lilac='b79adf'; pink='f0a8bd'; mint='9ad0b4'; cream='ffe3a0'; lapis='426c9f'; crystal='91cce0'; glowy='d9f0ff'
def branch():
    pts=[]
    for i in range(9):
        t=i/8; pts.append((t*12-6,0.25*math.sin(t*3.0),0.9*math.sin(t*math.pi*.8)-.3))
    for i in range(8):
        r1=.62-.04*i; r2=.62-.04*(i+1)
        L(pts[i],pts[i+1],r1,max(r2,.2),bark if i%2==0 else bark2)
    for k,(i,dy,dz) in enumerate([(2,1.8,.9),(4,-2.0,1.2),(6,1.6,1.3)]):
        a=pts[i]; b=(a[0]+.9,a[1]+dy,a[2]+dz); L(a,b,.2,.1,bark)
        for j in range(3): S((b[0]+random.uniform(-.4,.4),b[1]+random.uniform(-.4,.4),b[2]+random.uniform(0,.5)),(.55,.5,.4),[teal,lilac,teal2][j])
    for p in pts[1:7]: S((p[0],p[1],p[2]+.5),(.34,.30,.1),moss)
    for j in range(5): S((pts[8][0]+random.uniform(-.5,.5),random.uniform(-.5,.5),pts[8][2]+random.uniform(0,.7)),(.7,.6,.5),[teal,lilac,pink,teal2,mint][j])
def foliage():
    for j in range(11):
        a=j*2.4; r=random.uniform(0,1.5)
        S((r*math.cos(a),r*math.sin(a),random.uniform(-.2,.9)),(random.uniform(.8,1.3),random.uniform(.8,1.3),random.uniform(.6,1.0)),[teal,lilac,teal2,mint,teal][j%5])
    for j in range(7):
        a=j*1.1; S((1.4*math.cos(a),1.4*math.sin(a),.9+.15*(j%3)),(.13,.13,.1),pink if j%2 else cream)
def islet():
    C((0,0,-1.0),.15,1.5,2.2,rock,9)
    C((0,0,-1.0),.15,1.5,2.2,rock,9)
    C((0,0,.1),1.6,1.5,.22,grass,10)
    for i in range(6):
        a=i*math.tau/6; L((.7*math.cos(a),.7*math.sin(a),-.2),(.3*math.cos(a),.3*math.sin(a),-2.0-.3*(i%3)),.05,.02,bark2)
    L((.2,0,.2),(.2,.05,1.1),.08,.06,bark); S((.2,.05,1.55),(.6,.55,.5),teal); S((.55,.1,1.25),(.35,.3,.3),lilac)
    for i in range(7):
        a=i*.9; S((.9*math.cos(a),.9*math.sin(a),.28),(.09,.09,.07),[pink,cream,lilac][i%3])
def edge_lobe():
    S((0,0,-.62),(1.15,.85,.6),earth)
    S((.15,.1,-.30),(1.2,.9,.34),grass)
    S((-.55,.25,-.15),(.5,.4,.2),grass)
    S((.5,-.45,-.55),(.45,.35,.32),rock)
    for i in range(4): S((-.5+i*.38,-.2+.15*(i%2),.04),(.07,.07,.06),[pink,cream,lilac,mint][i])
def vine():
    L((0,0,0),(.05,0,-1.4),.035,.03,'5f9a6a'); L((.05,0,-1.4),(-.1,0,-2.6),.03,.02,'5f9a6a')
    for i,z in enumerate([-.3,-.7,-1.1,-1.6,-2.0,-2.4]):
        sgn=1 if i%2 else -1; S((sgn*.14+.02*i*sgn,0,z),(.14,.04,.09),[teal,mint,teal2][i%3])
    S((-.1,0,-2.7),(.1,.1,.1),pink); S((0,.05,-2.5),(.08,.08,.08),cream)
def crystal_cluster():
    S((0,0,.05),(.55,.5,.14),rock)
    for i,(x,y,h,c) in enumerate([(0,0,1.0,crystal),(.3,.12,.6,lilac),(-.28,.1,.7,glowy),(.1,-.3,.5,pink),(-.1,.28,.45,crystal)]):
        C((x,y,h/2+.08),.17,.03,h,c,5,(.12*(i-2),.1*(2-i),0))
def sky_lantern():
    S((0,0,0),(.34,.34,.42),cream); S((0,0,0),(.2,.2,.3),'fff3c8')
    C((0,0,.4),.12,.04,.14,lapis,8); C((0,0,-.45),.04,.1,.16,lapis,8)
    L((0,0,-.52),(.04,0,-.95),.012,.01,'e59a86'); S((.04,0,-1.0),(.06,.06,.08),pink)
rows=[]
for name,fn in [("limb",branch),("foliage",foliage),("islet",islet),("edge_lobe",edge_lobe),("vine",vine),("crystal_cluster",crystal_cluster),("sky_lantern",sky_lantern)]:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop("canopy_"+name))
(OUT/'manifest.json').write_text(json.dumps(rows,indent=2)+'\n')
print("CANOPY",[(r['id'],r['triangles'],r['bytes']) for r in rows],flush=True)
