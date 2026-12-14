"""Frontier polish, original Blender environment geometry."""
from pathlib import Path
exec((Path(__file__).resolve().parent/'build_lebellia_environment.py').read_text().split('rows=[]\njobs=')[0])
OUT=ROOT/'art/frontier_polish';OUT.mkdir(exist_ok=True)
def cover(k):
    if k=='meadow':
        for x,y,h in [(-.23,.1,.42),(.18,.12,.32),(0,-.2,.47),(.3,-.1,.28)]:
            L((x,y,0),(x+.07,y,h),.055,.006,leaf)
        flower(-.15,-.1,.03,ivory)
    elif k=='wheat':
        for i in range(7):
            a=i*math.tau/7;x,y=.23*math.cos(a),.23*math.sin(a);h=.46+.12*(i%3)
            L((x,y,0),(x+.06,y,h),.025,.012,wood)
            S((x+.06,y,h),(.048,.045,.13),gold)
    elif k=='forest':
        for x,y in [(-.24,0),(.22,.10),(0,-.18)]:
            S((x,y,.20),(.25,.21,.24),green if x<0 else leaf)
        flower(.15,-.30,.05,rose)
    else:
        for x,y,h in [(-.25,0,.18),(.24,.10,.25),(0,-.22,.12)]:
            C((x,y,h/2),.22,.31,h,stone,5,(.12,.15,0))
        for x in [-.36,.36]:L((x,.1,0),(x+.05,.1,.24),.05,.009,leaf)
def tree():
    L((0,0,0),(.10,.03,3.1),.42,.19,wood)
    for x,y,z in [(-.85,0,3.6),(.85,.18,3.85),(0,-.18,4.7)]:
        L((0,0,2.1),(x,y,z),.13,.07,wood)
        S((x,y,z),(1.24,1.04,1.1),green)
        S((x-.18,y-.12,z+.36),(.88,.83,.72),leaf)
    for x in [-.45,.45]:L((0,0,.5),(x,0,.04),.15,.10,wood)
def cairn():
    for j in range(4):
        s=1.0-j*.16
        S((.10*(j%2),0,.28+j*.38),(s*.85,s*.64,.33),stone if j%2 else '8595a0')
    for x in [-.55,.55]:L((x,0,0),(x+.1,0,.34),.05,.006,leaf)
def cottage(theme):
    wall='c4b18a' if theme=='forest' else 'b5b6ad'
    roof=rose if theme=='forest' else blue
    B((0,0,1.5),(7,5,3),wall)
    B((0,0,.18),(7.04,5.04,.36),stone)
    for x in [-3.39,3.39]:
        for y in [-2.51,2.51]:B((x,y,1.6),(.17,.18,2.9),wood)
    for y in [-2.54,2.54]:
        B((0,y,2.82),(7.1,.15,.22),wood)
        B((0,y,1.1),(1.35,.13,2.2),wood)
        for x in [-2.0,2.0]:
            B((x,y,1.8),(1.08,.12,.97),wood)
            B((x,y+(-.09 if y<0 else .09),1.8),(.86,.06,.75),gold)
            B((x,y+(-.13 if y<0 else .13),1.8),(.07,.05,.81),wood)
            B((x,y+(-.13 if y<0 else .13),1.8),(.91,.05,.08),wood)
        for x in [-2.9,2.9]:L((x,y,.40),(x*.60,y,2.82),.075,.075,wood)
    for side in [-1,1]:
        for i in range(6):
            x=side*(.33+i*.62)
            z=4.48-abs(x)*.40
            B((x,0,z),(.73,5.7,.18),roof,(0,side*.38,0))
        B((side*3.6,0,3.06),(.16,5.8,.18),gold)
    L((0,-2.9,4.52),(0,2.9,4.52),.10,.10,wood)
    B((2.25,.8,4.15),(.62,.66,1.22),stone);B((2.25,.8,4.81),(.79,.81,.16),wood)
    for x in [-2.0,2.0]:
        B((x,2.65,1.29),(1.1,.35,.15),wood)
        for j in [-.35,0,.35]:flower(x+j,2.65,1.39,ivory if theme=='forest' else plum)
rows=[]
jobs=[('cover_'+k,lambda k=k:cover(k)) for k in ['meadow','wheat','forest','ridge']]
jobs += [('woodland_tree',tree),('ridge_cairn',cairn),('cottage_forest',lambda:cottage('forest')),('cottage_ridge',lambda:cottage('ridge'))]
for id,fn in jobs:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop(id));print('POLISH_PROP',rows[-1],flush=True)
(OUT/'manifest.json').write_text(json.dumps(rows,indent=2)+'\n')
