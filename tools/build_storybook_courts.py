"""Five original single-surface garden compositions using Bellroot's Blender kit.
Run with Blender -b --factory-startup -t 2 -P this.py -- REPO OUTPUT.
Local coordinates match existing domestic court rear half, preserving approach.
"""
import sys
from pathlib import Path
REPO,DEST=map(Path,sys.argv[sys.argv.index("--")+1:])
# Helpers derive their root from __file__, so resolve the existing kit's source.
kit=REPO/"tools/build_lebellia_environment.py"
original=__file__;__file__=str(kit)
exec(kit.read_text(encoding="utf8").split("rows=[]\njobs=")[0])
__file__=original
OUT=DEST;OUT.mkdir(parents=True,exist_ok=True)
def blooms(x,y,z,colors):
    for j in range(3):
        a=j*math.tau/3
        flower(x+.13*math.cos(a),y+.11*math.sin(a),z,colors[j])
    for dx in [-.12,.12]:S((x+dx,y,z+.12),(.12,.065,.035),leaf)
def planter(x,y,style):
    B((x,y,.13),(.78,.62,.26),stone if style in ["royal","root"] else wood)
    B((x,y,.27),(.82,.66,.06),gold if style in ["royal","root"] else teal)
    B((x,y,.31),(.70,.54,.035),dark)
    if style=="root":
        for j in range(3):
            xx=x+(j-1)*.20;h=.17+.07*(j%2)
            L((xx,y,.33),(xx,y,.33+h),.04,.028,ivory)
            S((xx,y,.34+h),(.13,.12,.058),[plum,glass,blue][j])
    elif style=="marsh":
        for j in range(3):
            xx=x+(j-1)*.17
            S((xx,y,.34),(.13,.12,.023),leaf)
            for i in range(5):
                a=i*math.tau/5
                S((xx+.055*math.cos(a),y+.055*math.sin(a),.40),(.05,.05,.026),ivory if j%2 else rose)
            S((xx,y,.425),(.032,.032,.024),gold)
    else:blooms(x,y,.33,[rose,ivory,blue if style=="sky" else gold])
def arch(style):
    # Open freestanding back-edge arch, inside old trellis envelope.
    frame=stone if style=="root" else wood
    accent=gold if style in ["royal","root"] else teal
    for x in [-1.22,1.22]:
        C((x,.9,.075),.13,.16,.15,frame)
        L((x,.9,.15),(x,.9,1.13),.055,.05,frame)
        C((x,.9,1.11),.085,.085,.075,accent)
        for j in range(3):
            z=.45+j*.22
            side=1 if x<0 else -1
            S((x+side*.075,.87,z),(.10,.04,.07),leaf if style!="root" else plum)
    points=[(-1.22,.9,1.13),(-.90,.9,1.39),(-.48,.9,1.54),(0,.9,1.61),(.48,.9,1.54),(.90,.9,1.39),(1.22,.9,1.13)]
    for a,b in zip(points,points[1:]):L(a,b,.053,.053,frame)
    for i,(x,y,z) in enumerate(points[1:-1]):
        S((x,y-.04,z),(.13,.06,.06),leaf if style!="root" else green)
        S((x,y-.09,z-.035),(.055,.045,.055),[ivory,rose,gold][i%3] if style!="root" else glass)
    for x in [-.92,.92]:
        L((x,.9,1.33),(x,.9,1.17),.017,.017,gold)
        lantern(x,.9,.86)
    planter(-.79,.43,style);planter(.30,.43,style)
    if style=="root":
        # Tiny humidity collector and sight glass: no new interactive machine.
        C((1.04,.45,.24),.16,.16,.46,wood)
        for z in [.04,.44]:C((1.04,.45,z),.18,.18,.065,gold)
        L((1.04,.45,.47),(1.04,.45,.69),.045,.045,gold)
        L((1.04,.45,.69),(.82,.45,.69),.045,.045,gold)
        L((.82,.45,.69),(.82,.45,.44),.045,.045,gold)
        B((1.04,.275,.24),(.085,.025,.23),glass)
    else:
        C((1.04,.45,.15),.14,.18,.30,teal if style=="sky" else wood)
        C((1.04,.45,.31),.15,.15,.04,gold)
        blooms(1.04,.45,.33,[ivory,rose,blue])
rows=[]
for style in ["woodland","royal","sky","marsh","root"]:
    bpy.ops.object.select_all(action="SELECT");bpy.ops.object.delete(use_global=False)
    arch(style);rows.append(export_prop("court_"+style))
(OUT/"manifest.json").write_text(json.dumps(rows,indent=2)+"\n")
print("STORYBOOK_MODELS",rows,flush=True)
