"""Cloudgrove sky-garden props: pastel storybook dressing, one vertex-coloured mesh each.
Run: python tools/run_blender.py tools/build_cloudgrove_props.py -- <repo> <dest>
"""
import sys, math, json, random
from pathlib import Path
REPO,DEST=map(Path,sys.argv[sys.argv.index("--")+1:])
src=(REPO/"tools/build_lebellia_environment.py").read_text(encoding="utf8").split("rows=[]\njobs=")[0]
src=src.replace("Path(__file__).resolve().parents[1]","Path(r'%s')"%REPO)
exec(src)
DEST.mkdir(parents=True,exist_ok=True)
OUT=DEST
random.seed(9031)
cloud='f4f6ff'; cloud2='dfe8fa'; cream='f1e6c9'; lapis='426c9f'; brass='d8b66d'; crystal='91cce0'; rose='f0a8bd'; lilac='bfa8e0'; mint='9ad0b4'; sun='f6d78a'; coral='e59a86'; wood='8a6a4a'; leaf='6fae7c'; indigo='374d78'
def puff_bush():
    for x,y,z,r in [(0,0,.30,.42),(.34,.05,.24,.30),(-.32,-.04,.25,.31),(.05,.30,.22,.26),(-.05,-.30,.23,.27)]:
        S((x,y,z),(r,r,r*.85),cloud if (x+y)>-.05 else cloud2)
    for i in range(5):
        a=i*math.tau/5+.3; S((.3*math.cos(a),.3*math.sin(a),.5),(.07,.07,.07),[rose,sun,lilac][i%3])
def planter():
    B((0,0,.22),(1.1,.55,.44),cream)
    B((0,0,.46),(1.18,.62,.06),lapis)
    S((0,0,.58),(.55,.28,.14),leaf)
    for i in range(7):
        x=-.45+i*.15
        L((x,0,.6),(x,0,.82+.1*(i%3)),.014,.01,leaf)
        S((x,0,.88+.1*(i%3)),(.09,.09,.07),[rose,sun,lilac,coral][i%4])
def windmill():
    B((0,0,.15),(.9,.9,.30),cream)
    C((0,0,.95),.34,.20,1.5,cream,8)
    for i in range(4):
        a=i*math.tau/4
        B((.18*math.cos(a)*1.0,-.30,1.55+.5*math.sin(a)*1.0+0*a),(.14,.04,.9),[lapis,rose,lapis,rose][i],(a+math.pi/2,0,0))
    C((0,-.2,1.55),.07,.07,.14,brass,8,(math.pi/2,0,0))
    C((0,0,1.78),.40,.04,.28,lapis,8)
    S((0,0,1.96),(.09,.09,.12),brass)
def wind_spinner():
    L((0,0,0),(0,0,1.7),.04,.03,wood)
    S((0,0,.05),(.28,.28,.08),cloud)
    for i,c in enumerate([rose,sun,lapis,mint,lilac,coral]):
        a=i*math.tau/6
        B((.22*math.cos(a),0,1.75+.22*math.sin(a)),(.32,.03,.2),c,(0,a,0))
    S((0,0,1.75),(.07,.07,.07),brass)
def bunting():
    L((-.8,0,0),(-.8,0,1.9),.05,.04,wood); L((.8,0,0),(.8,0,1.9),.05,.04,wood)
    S((-.8,0,1.95),(.08,.08,.08),brass); S((.8,0,1.95),(.08,.08,.08),brass)
    for i in range(7):
        t=(i+.5)/7; x=-.8+1.6*t; z=1.85-.28*math.sin(t*math.pi)
        B((x,0,z-.09),(.16,.02,.2),[rose,sun,lapis,mint,lilac,coral,cream][i],(0,0,0))
    B((0,0,1.58),(1.6,.02,.02),brass)
    S((-.8,0,.05),(.22,.22,.07),cloud); S((.8,0,.05),(.22,.22,.07),cloud)
def kite_stand():
    L((0,0,0),(0,0,1.2),.04,.03,wood)
    S((0,0,.04),(.24,.24,.07),cloud2)
    B((0,.02,1.6),(.55,.03,.55),rose,(0,math.pi/4,0))
    B((0,.03,1.6),(.28,.03,.28),sun,(0,math.pi/4,0))
    L((0,0,1.2),(0,.02,1.35),.012,.012,brass)
    for i,z in enumerate([1.18,.95,.75]):
        B((.02*(1 if i%2 else -1),.04,z),(.12,.02,.08),[lapis,mint,coral][i],(0,0,.5))
def cloud_lantern():
    L((0,0,0),(0,0,1.7),.05,.04,wood)
    S((0,0,.05),(.26,.26,.08),cloud)
    L((0,0,1.7),(.34,0,1.85),.03,.025,brass)
    L((.34,0,1.85),(.34,0,1.65),.012,.012,brass)
    S((.34,0,1.45),(.2,.2,.24),'cfe9ff')
    S((.34,0,1.45),(.12,.12,.16),sun)
    C((.34,0,1.7),.2,.04,.12,lapis,8)
def picnic():
    B((0,0,.02),(1.7,1.3,.04),rose)
    B((0,0,.045),(1.7,.22,.01),cream); B((0,0,.045),(.22,1.3,.01),cream)
    C((-.45,.25,.22),.20,.24,.36,wood,10); ring((-.45,.25,.40),.22,.025,brass)
    S((-.45,.25,.46),(.2,.2,.08),mint)
    S((.45,-.2,.14),(.28,.28,.14),lilac); S((.5,.35,.12),(.24,.24,.12),sun)
    C((.1,-.35,.1),.10,.10,.18,cream,8); S((.1,-.35,.22),(.11,.11,.06),coral)
def seed_pods():
    for x,y,h,c in [(0,0,.9,mint),(.35,.12,.65,lilac),(-.30,.15,.55,rose),(.08,-.33,.7,sun)]:
        L((x,y,0),(x,y,h-.1),.03,.02,leaf)
        S((x,y,h),(.17,.17,.24),c); S((x,y,h+.12),(.08,.08,.08),cloud)
    S((0,0,.05),(.4,.4,.09),cloud2)
rows=[]
for name,fn in [("puff_bush",puff_bush),("planter",planter),("windmill",windmill),("wind_spinner",wind_spinner),("bunting",bunting),("kite_stand",kite_stand),("cloud_lantern",cloud_lantern),("picnic",picnic),("seed_pods",seed_pods)]:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop("cloud_"+name))
(OUT/'manifest.json').write_text(json.dumps(rows,indent=2)+'\n')
print("CLOUD_PROPS",[(r['id'],r['triangles'],r['bytes']) for r in rows],flush=True)
