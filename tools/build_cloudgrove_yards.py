"""Cloudgrove island-yard kit: scholarly, royal and harbor dressing, one vertex-coloured mesh each.
Run: python tools/run_blender.py tools/build_cloudgrove_yards.py -- <repo> <dest>
"""
import sys, math, json, random
from pathlib import Path
REPO,DEST=map(Path,sys.argv[sys.argv.index("--")+1:])
src=(REPO/"tools/build_lebellia_environment.py").read_text(encoding="utf8").split("rows=[]\njobs=")[0]
src=src.replace("Path(__file__).resolve().parents[1]","Path(r'%s')"%REPO)
exec(src)
DEST.mkdir(parents=True,exist_ok=True)
OUT=DEST
random.seed(1207)
cream='f1e6c9'; lapis='426c9f'; brass='d8b66d'; indigo='374d78'; crystal='91cce0'; plum='725b86'; leaf='5fa57a'; leaf2='7fc39a'; rose='f0a8bd'; wood='8a6a4a'; royal='3a56a0'; gold='e8c872'; ember='ffb060'; rope='c9a572'; stone='c9ccd8'
def topiary():
    C((0,0,.18),.34,.28,.36,cream,10); ring((0,0,.36),.32,.03,brass)
    L((0,0,.36),(0,0,.7),.06,.05,wood)
    for z,r in [(.85,.42),(1.28,.33),(1.62,.24)]: S((0,0,z),(r,r,r*.9),leaf if z<1.3 else leaf2)
    S((0,0,1.9),(.11,.11,.11),rose)
def armillary():
    C((0,0,.2),.5,.55,.4,cream,10); C((0,0,.5),.2,.3,.25,lapis,10)
    S((0,0,1.25),(.2,.2,.2),crystal)
    for i,(rad,tx,ty) in enumerate([(.55,.2,0),(.7,1.15,.4),(.85,.6,1.3)]):
        ring((0,0,1.25),rad,.03,brass,(tx,ty,0))
    for i in range(3): S((.85*math.cos(i*2.1),.85*math.sin(i*2.1),1.25+.1*i),(.07,.07,.07),[rose,crystal,gold][i])
def scroll_stand():
    for x in [-.3,.3]: L((x,0,0),(x*.55,0,1.05),.04,.035,wood)
    B((0,-.05,1.0),(.9,.5,.06),lapis,(.5,0,0))
    B((0,-.07,1.04),(.72,.4,.03),cream,(.5,0,0))
    C((-.4,-.07,1.03),.045,.045,.5,gold,8,(0,math.pi/2,0)); C((.4,-.07,1.03),.045,.045,.5,gold,8,(0,math.pi/2,0))
    for i in range(4): B((0,-.16+.0,1.1+.0),(.5,.01,.012),indigo,(.5,0,0)) if i==0 else None
    S((0,.3,.1),(.14,.1,.1),rose)
def obelisk():
    B((0,0,.12),(.9,.9,.24),cream); B((0,0,.32),(.65,.65,.16),stone)
    C((0,0,1.35),.26,.14,2.0,crystal,4,(0,0,math.pi/4))
    C((0,0,2.5),.14,.01,.4,'d9f0ff',4,(0,0,math.pi/4))
    ring((0,0,.5),.3,.025,brass); ring((0,0,1.4),.2,.02,brass)
def sundial():
    C((0,0,.12),.7,.75,.24,cream,16); C((0,0,.28),.6,.6,.06,stone,16)
    for i in range(12):
        a=i*math.tau/12; B((.5*math.cos(a),.5*math.sin(a),.33),(.05,.05,.02),brass,(0,0,a))
    B((0,0,.6),(.04,.3,.5),brass,(.0,.0,0)); L((0,.0,.33),(0,-.2,.7),.03,.01,gold)
    S((0,.35,.1),(.1,.1,.1),rose)
def star_arch():
    for x in [-.95,.95]: C((x,0,.9),.12,.14,1.8,cream,8); S((x,0,1.85),(.14,.14,.14),crystal)
    for i in range(9):
        a=math.pi*i/8; x=.95*math.cos(a); z=1.8+.5*math.sin(a)
        S((x*-1,0,z),(.1,.1,.1),brass if i%2 else lapis)
    S((0,0,2.5),(.2,.12,.2),gold)
    for i in range(5): S((-.6+i*.3,0,1.55-.08*(i%2)),(.05,.05,.07),[rose,crystal,gold,rose,crystal][i])
def royal_banner():
    C((0,0,.12),.34,.42,.24,cream,10)
    L((0,0,.2),(0,0,4.0),.07,.06,wood); S((0,0,4.1),(.11,.11,.11),gold)
    B((.4,0,3.4),(.7,.03,1.4),royal); B((.4,0,3.4),(.34,.035,1.0),gold)
    for i,x in enumerate([.12,.4,.68]): C((x,0,2.6),.14,.01,.35,royal,3,(math.pi,0,0))
    B((.4,0,4.04),(.8,.04,.06),brass)
def brazier():
    C((0,0,.35),.07,.12,.7,wood,8)
    for i in range(3):
        a=i*2.1; L((0,0,.35),(.35*math.cos(a),.35*math.sin(a),.05),.04,.03,wood)
    C((0,0,.78),.38,.3,.16,brass,12); ring((0,0,.86),.38,.03,gold)
    S((0,0,.98),(.26,.26,.3),ember); S((0,0,1.14),(.14,.14,.26),'ffe3a0')
def mooring_post():
    C((0,0,.12),.4,.45,.24,wood,10)
    C((0,0,.7),.16,.19,1.2,wood,8)
    ring((0,0,1.0),.19,.03,rope); ring((0,0,.8),.19,.03,rope)
    S((0,0,1.35),(.2,.2,.14),wood)
    L((.15,0,.55),(.5,.25,.05),.03,.03,rope); S((.5,.25,.06),(.14,.12,.07),rope)
    L((0,0,1.4),(.3,0,1.7),.025,.02,brass); S((.34,0,1.5),(.14,.14,.18),'cfe9ff'); S((.34,0,1.5),(.08,.08,.11),'ffe3a0')
rows=[]
for name,fn in [("topiary",topiary),("armillary",armillary),("scroll_stand",scroll_stand),("obelisk",obelisk),("sundial",sundial),("star_arch",star_arch),("royal_banner",royal_banner),("brazier",brazier),("mooring_post",mooring_post)]:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop("yard_"+name))
(OUT/'manifest.json').write_text(json.dumps(rows,indent=2)+'\n')
print("YARDS",[(r['id'],r['triangles'],r['bytes']) for r in rows],flush=True)
