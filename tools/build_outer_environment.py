"""Underroot and frontier heritage kit: shared Blender geometry, one surface each."""
from pathlib import Path
exec((Path(__file__).resolve().parent/'build_lebellia_environment.py').read_text().split('rows=[]\njobs=')[0])
OUT=ROOT/'art/outer_environment';OUT.mkdir(exist_ok=True)
def machine(kind):
    C((0,0,.10),.49,.58,.20,stone,10)
    if kind=='landing':
        L((0,0,.19),(0,0,.80),.085,.065,wood)
        ring((0,0,.82),.29,.03,gold,(math.pi/2,0,0))
        S((0,0,.82),(.13,.10,.13),glass)
        for x in [-.33,.33]:lantern(x,0,.2)
    elif kind=='refuge':
        C((0,0,.38),.34,.40,.35,wood)
        ring((0,0,.57),.37,.045,gold)
        for i in range(5):
            a=i*math.tau/5;flower(.22*math.cos(a),.22*math.sin(a),.57,ivory)
    elif kind=='hushbell':
        for x in [-.35,.35]:L((x,0,.2),(x,0,1.05),.07,.05,plum)
        L((-.35,0,1.05),(.35,0,1.05),.055,.055,gold)
        C((0,0,.73),.27,.12,.36,plum)
        S((0,0,.49),(.07,.07,.07),glass)
    elif kind=='accord':
        B((0,0,.43),(.70,.40,.48),wood);B((0,-.035,.72),(.83,.52,.10),gold)
        book(0,-.03,.80,plum,.12)
        lantern(.30,.12,.77)
    elif kind=='lumenwater':
        C((0,0,.31),.39,.45,.25,teal);ring((0,0,.45),.39,.035,gold)
        C((0,0,.47),.35,.35,.03,glass)
        for x,y,h in [(-.19,.08,.55),(.17,0,.72),(0,-.17,.46)]:
            C((x,y,.46+h/2),.10,.15,h,glass,5)
            C((x,y,.46+h+.09),.12,.015,.18,ivory,5)
    elif kind=='archive':
        B((0,0,.61),(.82,.42,.86),wood)
        for z in [.34,.73]:
            B((0,-.025,z),(.76,.42,.06),gold)
            for i in range(4):B((-.26+i*.17,-.10,z+.13),(.13,.22,.22),[teal,plum,ivory,rose][i])
    elif kind=='annex':
        C((0,0,.43),.19,.26,.48,wood)
        ring((0,0,.82),.34,.055,gold,(math.pi/2,0,0))
        for j in range(8):
            a=j*math.tau/8
            B((.34*math.cos(a),0,.82+.34*math.sin(a)),(.16,.12,.12),gold,(0,-a,0))
            L((0,0,.82),(.26*math.cos(a),0,.82+.26*math.sin(a)),.024,.024,teal)
        S((0,-.07,.82),(.14,.08,.14),glass)
    else:
        B((0,0,.44),(.70,.45,.48),stone)
        C((0,0,.75),.22,.28,.12,gold)
        S((0,0,.90),(.19,.17,.18),glass)
        for x in [-.31,.31]:L((x,0,.20),(x*.8,0,.75),.045,.035,gold)
def counter(theme):
    # Existing provision footprint, front (positive Godot Z) remains open.
    main={'frontier':rose,'windgrass':gold,'briarwood':green,'highwind':blue}[theme]
    for x in [-1.9,1.9]:
        L((x,0,0),(x,0,1.99),.085,.055,wood)
        C((x,0,.10),.14,.14,.20,stone)
    for i in range(10):
        x=-2.13+i*.426
        cloth_panel([(x,-1.30,1.98),(x+.425,-1.30,1.98),(x+.425,1.30,2.22),(x,1.30,2.22)],main if i%2 else ivory)
        B((x+.20,-1.30,1.92),(.39,.055,.13),main if i%2 else ivory)
    B((0,-.40,.75),(2.6,.9,.18),wood)
    for x in [-1.1,1.1]:B((x,-.4,.36),(.16,.75,.72),wood)
    if theme=='frontier':
        for x in [-.8,0,.8]:basket(x,-.4,.85)
    elif theme=='windgrass':
        for x in [-.8,0,.8]:crate(x,-.4,.85,.32)
    elif theme=='briarwood':
        for x in [-.8,0,.8]:pot(x,-.4,.85,teal);flower(x,-.4,1.09,ivory)
    else:
        for x in [-.8,0,.8]:book(x,-.4,.89,blue,.1);ring((x,-.4,.98),.10,.018,gold)
    for x in [-1.85,1.85]:lantern(x,0,1.45)
def animal(kind):
    if kind=='snail':
        S((0,0,.10),(.23,.11,.09),teal)
        S((-.06,0,.24),(.17,.16,.18),wood)
        ring((-.06,-.14,.24),.095,.018,gold,(math.pi/2,0,0))
        S((.18,0,.14),(.08,.075,.08),teal)
        for y in [-.05,.05]:L((.20,y,.18),(.25,y,.30),.012,.010,teal);S((.25,y,.30),(.023,.023,.023),dark)
    elif kind=='beetle':
        S((0,0,.12),(.18,.13,.11),teal);S((.17,0,.11),(.08,.09,.08),dark)
        for y in [-.08,.08]:
            S((-.025,y,.17),(.16,.075,.10),green)
            for x in [-.13,0,.12]:L((x,y,.09),(x+.025,y*2,.025),.013,.012,wood)
    else:
        S((0,0,.13),(.14,.045,.055),dark)
        for y in [-1,1]:
            S((-.035,y*.15,.17),(.13,.17,.035),ivory)
            S((.08,y*.12,.15),(.10,.11,.026),gold)
            S((-.035,y*.21,.19),(.04,.05,.015),plum)
rows=[]
jobs=[('machine_'+k,lambda k=k:machine(k)) for k in ['landing','refuge','hushbell','accord','lumenwater','archive','annex','vault']]
jobs += [('counter_'+k,lambda k=k:counter(k)) for k in ['frontier','windgrass','briarwood','highwind']]
jobs += [('wildlife_'+k,lambda k=k:animal(k)) for k in ['snail','beetle','moth']]
for id,fn in jobs:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop(id));print('OUTER_PROP',rows[-1],flush=True)
(OUT/'manifest.json').write_text(json.dumps(rows,indent=2)+'\n')
