"""Original regional architectural and garden decor, single-surface meshes."""
from pathlib import Path
exec((Path(__file__).resolve().parent/'build_lebellia_environment.py').read_text().split('rows=[]\njobs=')[0])
OUT=ROOT/'art/hospitality_architecture';OUT.mkdir(exist_ok=True)
styles={"woodland":(rose,wood,ivory),"royal":(teal,gold,ivory),"sky":(blue,wood,ivory),"marsh":(green,wood,glass),"root":(plum,stone,gold),"amber":(wood,gold,ivory),"glass":(teal,stone,glass),"ember":(dark,wood,rose),"star":(plum,blue,ivory)}
def shelf(k):
    c,frame,trim=styles[k]
    B((0,0,.33),(1.26,.13,.66),frame)
    for z in [.04,.35,.64]:B((0,-.15,z),(1.32,.34,.065),frame)
    for x in [-.63,.63]:B((x,-.12,.33),(.065,.28,.66),frame)
    for x in [-.47,-.29,-.10]:
        B((x,-.16,.18),(.115,.21,.24),c if x<-.2 else trim)
        B((x,-.275,.18),(.09,.018,.045),gold)
    for x in [.17,.42]:
        C((x,-.12,.15),.077,.095,.21,trim,8)
        C((x,-.12,.26),.069,.069,.032,c,8)
    for x in [-.36,0,.36]:
        B((x,-.14,.43),(.22,.22,.11),c)
        B((x,-.26,.43),(.15,.015,.025),trim)
def panel(k):
    c,frame,trim=styles[k]
    B((0,0,.30),(1.02,.09,.60),frame)
    B((0,-.055,.30),(.86,.026,.44),c)
    for x in [-.45,.45]:B((x,-.075,.30),(.04,.035,.51),trim)
    for z in [.055,.545]:B((0,-.075,z),(.93,.035,.045),trim)
    # Each panel uses a regional landscape motif in relief.
    for i,x in enumerate([-.28,0,.28]):
        if k=="root":S((x,-.10,.28),(.105,.025,.07),[plum,glass,blue][i])
        elif k=="sky" or k=="star":B((x,-.10,.29),(.13,.025,.13),trim,(0,math.pi/4,0))
        elif k=="marsh" or k=="glass":
            L((x-.09,-.09,.20),(x+.09,-.09,.32),.024,.024,trim)
            S((x,-.12,.23),(.075,.022,.035),glass)
        else:
            L((x,-.095,.13),(x,-.095,.43),.021,.017,trim)
            S((x,-.11,.34),(.10,.022,.073),trim)
def garden(k):
    c,frame,trim=styles[k]
    B((0,0,.10),(.64,.42,.20),frame)
    B((0,0,.21),(.66,.44,.055),trim)
    B((0,0,.245),(.57,.35,.035),dark)
    if k=="root":
        for i,x in enumerate([-.2,0,.2]):
            h=.14+.06*(i%2)
            L((x,0,.26),(x,0,.26+h),.031,.022,ivory)
            S((x,0,.26+h),(.09,.09,.045),[plum,glass,blue][i])
    else:
        for i,x in enumerate([-.19,0,.19]):
            flower(x,0,.26,[rose,trim,gold][i])
            S((x,.07,.31),(.10,.07,.045),leaf)
def canopy(k):
    c,frame,trim=styles[k]
    for x in [-.64,.64]:
        L((x,.42,0),(x,.42,1.26),.039,.032,frame)
        L((x,.42,1.24),(x,-.35,1.30),.026,.025,frame)
    L((-.70,.42,1.26),(.70,.42,1.26),.032,.032,frame)
    for i in range(7):
        x=-.70+i*.20
        cloth_panel([(x,.45,1.27),(x+.2,.45,1.27),(x+.2,-.37,1.33),(x,-.37,1.33)],c if i%2==0 else trim)
    L((-.70,-.37,1.33),(.70,-.37,1.33),.026,.026,frame)
def hearth(k):
    c,frame,trim=styles[k]
    B((0,0,.59),(1.70,1.19,1.18),stone)
    B((0,-.606,.45),(1.10,.035,.64),dark)
    for x in [-.60,.60]:B((x,-.62,.43),(.17,.10,.80),frame)
    B((0,-.63,.84),(1.37,.14,.14),frame)
    B((0,0,1.22),(1.88,1.30,.15),wood)
    for x in [-.32,0,.32]:
        L((x-.15,-.665,.19),(x+.13,-.67,.30),.045,.04,wood)
        S((x,-.69,.37),(.085,.035,.15),gold)
        S((x,-.72,.31),(.055,.025,.09),rose)
    B((0,-.66,.12),(1.55,.14,.08),trim)
rows=[]
jobs=[("shelf_"+k,lambda k=k:shelf(k)) for k in styles]
jobs += [("panel_"+k,lambda k=k:panel(k)) for k in styles]
jobs += [("garden_"+k,lambda k=k:garden(k)) for k in ["woodland","royal","sky","marsh","root"]]
jobs += [("canopy_"+k,lambda k=k:canopy(k)) for k in ["woodland","royal","sky"]]
jobs += [("hearth_royal",lambda:hearth("royal"))]
for id,fn in jobs:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop(id))
(OUT/'manifest.json').write_text(json.dumps(rows,indent=2)+'\n')
