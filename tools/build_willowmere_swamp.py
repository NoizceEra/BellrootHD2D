"""Swamp kit for Willowmere: marsh trees, deadfall, reeds, lilies, glow fungus and a heron.
Blender 5.2.1 source, one vertex-coloured single-surface GLB per prop.
Run: blender -b --factory-startup -P tools/build_willowmere_swamp.py -- <repo> <dest>
"""
import sys, math, json
from pathlib import Path
REPO,DEST=map(Path,sys.argv[sys.argv.index("--")+1:])
exec((REPO/"tools/build_cloudgrove_academy.py").read_text(encoding="utf8").rsplit("rows=[]",1)[0])
OUT=DEST
bark="6a5a48"; barkdark="4b3f36"; moss="5b7a4a"; mosslight="7fa35e"; reed="7a9257"; cattail="6b4a32"
lily="5d8f63"; lotus="e8b6c4"; amber="e8c377"; glow="c8f0a0"; mud="4a3f33"
def cypress():
    for i in range(7):
        t=i*math.tau/7
        L((0,0,.9),(.62*math.cos(t),.62*math.sin(t),0.0),.14,.22,bark)
    C((0,0,.9),.24,.42,1.8,bark,8)
    L((0,0,1.6),(.10,0,2.9),.19,.24,bark)
    L((.10,0,2.9),(.02,.05,3.8),.15,.19,bark)
    for (x,y,z,r,h) in [(0,0,4.0,.95,1.1),(.55,.2,3.7,.62,.8),(-.5,-.25,3.75,.66,.8),(.15,.5,3.55,.5,.7),(-.2,-.55,3.6,.52,.7)]:
        S((x,y,z),(r,r*.95,h),moss)
    for i in range(9):
        t=i*math.tau/9+.3
        rr=.78 if i%2==0 else .55
        x=rr*math.cos(t); y=rr*math.sin(t)
        L((x,y,3.5),(x*1.05,y*1.05,2.4+((i*7)%5)*.12),.035,.02,mosslight)
    for z in [1.2,2.1,2.9]:
        S((.16,0,z),(.16,.14,.14),mosslight)
    S((0,0,4.7),(.12,.12,.24),mosslight)
def mangrove():
    C((0,0,.6),.20,.34,1.2,bark,8)
    L((0,0,1.1),(.15,.05,2.0),.17,.21,bark)
    for i in range(6):
        t=i*math.tau/6+.2
        x=.78*math.cos(t); y=.78*math.sin(t)
        L((.1*math.cos(t),.05*math.sin(t),1.25),(x,y,0.0),.07,.09,bark)
        L((.1*math.cos(t),.05*math.sin(t),1.15),(x*.62,y*.62,.62),.06,.07,bark)
    for (x,y,z,r,h) in [(.15,.05,2.35,1.0,.95),(-.55,.35,2.1,.62,.72),(.7,-.3,2.1,.66,.74),(.05,.4,2.2,.5,.66)]:
        S((x,y,z),(r,r,h),moss)
    for i in range(7):
        t=i*math.tau/7+.6
        x=.8*math.cos(t); y=.8*math.sin(t)
        L((x*.9,y*.9,2.0),(x,y,1.15+.1*(i%3)),.03,.018,mosslight)
def knees():
    B((0,0,.06),(1.7,1.1,.12),mud)
    for (x,y,h) in [(-.5,-.2,.62),(.0,.25,.86),(.45,-.1,.55),(-.15,-.42,.44),(.42,.36,.48)]:
        C((x,y,h*.5),.07,.18,h,bark,8)
        S((x,y,h+.02),(.09,.09,.07),mosslight)
    for (x,y) in [(-.3,.25),(.2,-.2)]:
        S((x,y,.14),(.22,.18,.10),moss)
def reeds():
    for i in range(10):
        t=i*1.7
        x=.28*math.cos(t)*((i%3)+1)*.5; y=.22*math.sin(t*1.3)
        h=.9+((i*5)%4)*.2
        tipx=x*.8+.08*math.sin(t)
        L((x,y,0),(tipx,y*.8,h),.035,.05,reed if i%2 else moss)
        if i%3==0:
            C((tipx,y*.8,h),.055,.06,.30,cattail,7)
            C((tipx,y*.8,h+.30),.02,.03,.10,bark,6)
        if i%4==1:
            S((x*.85,y*.85,.38),(.09,.09,.11),mosslight)
def lilies():
    for i in range(7):
        t=i*math.tau/7+.4; r=.32+.12*(i%3)
        C((r*math.cos(t),r*math.sin(t),.02),.30,.30,.03,lily if i%2 else "6f9f6c",10)
    for (x,y) in [(-.22,.16),(.40,-.25)]:
        for j in range(5):
            a=j*math.tau/5
            S((x+.10*math.cos(a),y+.10*math.sin(a),.12),(.09,.08,.07),lotus)
        S((x,y,.14),(.05,.05,.06),amber)
    for (x,y) in [(.12,.42),(-.48,-.30)]:
        L((x,y,.02),(x,y,.22),.025,.02,reed)
        S((x,y,.25),(.055,.055,.08),lotus)
def fungus():
    C((0,0,.10),.55,.72,.20,mud,10)
    S((0,0,.24),(.42,.40,.16),moss)
    for (x,y,h,r) in [(0,0,.62,.30),(-.34,.18,.40,.20),(.30,.24,.46,.22),(.12,-.34,.34,.17),(-.14,-.24,.52,.16)]:
        L((x,y,.2),(x,y,.2+h),.05,.08,"d8d0b0")
        S((x,y,.2+h+.02),(r,r,r*.6),"6f9f80")
        S((x,y,.2+h+.06),(r*.55,r*.55,r*.3),glow)
        for j in range(4):
            a=j*math.tau/4+.5
            S((x+r*.6*math.cos(a),y+r*.6*math.sin(a),.2+h),(.045,.045,.035),glow)
def log():
    L((-.95,0,.26),(.95,.06,.30),.26,.30,bark)
    for i in range(4):
        x=-.7+i*.45
        L((x,0,.44),(x+.15,.05,.56),.19,.21,barkdark)
    L((.55,.05,.36),(.95,-.12,.78),.08,.11,bark)
    L((-.5,0,.34),(-.85,.14,.62),.06,.09,bark)
    for (x,y,z,s) in [(-.4,0,.56,.2),(.1,.1,.62,.24),(.5,-.06,.56,.18),(-.1,-.2,.4,.16)]:
        S((x,y,z),(s,s*.8,s*.4),moss)
    for (x,side) in [(-.55,1),(.2,1),(.45,-1)]:
        B((x,side*.30,.30),(.30,.08,.06),"c9a06a",(0,0,side*.25))
        B((x,side*.34,.30),(.22,.06,.05),"e0c07a",(0,0,side*.25))
def heron():
    grey="8f9ead"; cream="ded8c8"
    for x in [-.09,.09]:
        L((x,0,.02),(x*.8,.02,.62),.026,.034,"6a6a52")
        C((x*.8,.02,.02),.05,.03,.03,"6a6a52",6)
    S((0,.02,.82),(.20,.26,.17),grey)
    L((-.20,.02,.86),(-.44,.04,.78),.06,.02,grey)
    L((.12,.02,1.0),(.20,.02,1.26),.05,.045,grey)
    L((.20,.02,1.26),(.10,.02,1.50),.045,.04,grey)
    S((.42,0,.99),(.12,.20,.09),cream)
    S((.08,.02,1.56),(.095,.09,.085),cream)
    C((.17,.02,1.55),.008,.035,.26,amber,6,(0,math.pi/2,0))
    L((.03,.04,1.63),(-.10,.04,1.42),.022,.01,cream)
rows=[]
for name,fn in [("cypress",cypress),("mangrove",mangrove),("knees",knees),("reeds",reeds),("lilies",lilies),("fungus",fungus),("log",log),("heron",heron)]:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop("swamp_"+name))
(OUT/"manifest.json").write_text(json.dumps(rows,indent=2)+"\n")
print("WILLOWMERE_SWAMP_ASSETS",rows,flush=True)
