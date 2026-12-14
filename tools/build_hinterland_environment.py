"""Blender regional heritage kit; shares wave-one geometry/export helpers."""
from pathlib import Path
exec((Path(__file__).resolve().parent/'build_lebellia_environment.py').read_text().split('rows=[]\njobs=')[0])
OUT=ROOT/'art/hinterland_environment';OUT.mkdir(exist_ok=True)
def landmark(kind):
    if kind=='root_bell':
        C((0,0,.12),.65,.78,.24,stone)
        for x in [-.47,.47]:
            L((x,0,.20),(x*.72,0,1.10),.13,.085,wood)
        L((-.40,0,1.10),(.40,0,1.10),.075,.075,wood)
        C((0,0,.78),.26,.12,.35,gold)
        S((0,0,.57),(.08,.08,.08),dark)
        for x in [-.48,.48]:flower(x,-.16,.24,rose)
    elif kind=='seed_press':
        desk(wood)
        crate(-.34,0,.59,.28);basket(.32,0,.59)
        L((0,.12,.57),(0,.12,1.04),.05,.05,gold)
        L((-.29,.12,1.04),(.29,.12,1.04),.032,.032,wood)
        C((0,.12,.63),.12,.12,.16,stone)
    elif kind=='root_bench':
        for x in [-.48,.48]:L((x,0,0),(x,.02,.39),.13,.08,wood)
        B((0,0,.41),(1.45,.46,.12),wood)
        B((0,.22,.67),(1.4,.09,.36),wood)
        for x in [-.48,.48]:L((x,.21,.36),(x,.21,.86),.05,.04,wood)
        for x in [-.66,.66]:flower(x,.21,0,plum)
    elif kind=='sail_wheel':
        C((0,0,.12),.6,.72,.24,stone)
        L((0,0,.24),(0,0,1.16),.10,.055,blue)
        ring((0,0,1.10),.36,.025,gold,(math.pi/2,0,0))
        for j in range(5):
            a=j*math.tau/5
            x,z=.30*math.cos(a),1.10+.30*math.sin(a)
            L((0,0,1.10),(x,0,z),.025,.025,blue)
            S((x,-.03,z),(.09,.05,.09),ivory)
        S((0,-.06,1.1),(.10,.08,.10),gold)
    elif kind=='star_armillary':
        C((0,0,.12),.62,.72,.24,stone);C((0,0,.48),.13,.22,.48,blue)
        for rot in [(math.pi/2,0,0),(.55,.65,0),(0,0,0)]:ring((0,0,1.02),.39,.025,gold,rot)
        S((0,0,1.02),(.16,.16,.16),glass)
    elif kind=='cloud_mooring':
        B((0,0,.11),(1.45,.65,.22),stone)
        for x in [-.49,.49]:
            C((x,0,.43),.11,.16,.42,blue);ring((x,-.06,.63),.11,.025,gold,(math.pi/2,0,0))
        for x in [-.22,.22]:ring((x,0,.24),.15,.026,ivory)
        B((0,0,.29),(.45,.29,.12),plum)
    elif kind=='reed_basin':
        C((0,0,.12),.64,.75,.24,wood);C((0,0,.27),.58,.58,.045,glass)
        for j in range(7):
            a=j*math.tau/7;x,y=.41*math.cos(a),.41*math.sin(a)
            L((x,y,.28),(x,y,.88),.025,.016,green);S((x,y,.87),(.04,.04,.12),gold)
        flower(0,0,.28,rose)
    elif kind=='shell_fountain':
        C((0,0,.12),.68,.76,.24,stone);C((0,0,.27),.61,.61,.035,glass)
        for j in range(7):
            a=-1.2+j*.4
            S((.36*math.sin(a),.03,.62+.17*math.cos(a)),(.14,.11,.30),ivory)
        S((0,-.11,.48),(.11,.08,.11),gold)
        L((0,-.12,.48),(0,-.30,.28),.025,.014,glass)
    else:
        desk(teal)
        for x in [-.34,.34]:pot(x,0,.59,plum);flower(x,0,.84,ivory)
        C((0,0,.70),.08,.16,.22,gold)
def station(kind):
    # Inside previous bench footprint, offset left and rear of resident.
    if kind=='timber':
        for x in [-.28,0,.28]:
            L((x,-.15,.08),(x,.15,.08),.10,.10,wood)
            ring((x,-.16,.08),.065,.012,ivory,(math.pi/2,0,0))
    elif kind=='basket':
        basket(-.23,0,0);basket(.23,0,0,ivory)
    elif kind in ['cloth','reed']:
        for i in range(3):
            x=-.26+i*.26
            L((x,-.14,.08),(x,.14,.08),.10,.10,[rose,green,ivory][i])
            ring((x,-.12,.08),.105,.016,gold,(math.pi/2,0,0))
    elif kind=='sail':
        B((0,0,.06),(.82,.40,.12),blue)
        for x in [-.26,0,.26]:ring((x,0,.14),.09,.018,ivory)
        L((-.34,-.14,.18),(.35,.14,.18),.027,.027,gold)
    elif kind=='chart':
        book(-.20,0,.05,blue);book(.19,0,.05,plum)
        ring((0,-.13,.14),.095,.018,gold);S((0,-.13,.14),(.035,.035,.035),glass)
    elif kind=='parcel':
        crate(-.22,0,0,.32);crate(.22,0,0,.28)
    elif kind=='shell':
        for x in [-.23,.23]:
            S((x,0,.08),(.16,.16,.13),ivory)
            for j in range(3):ring((x,0,.08+j*.035),.14-j*.025,.012,teal)
    elif kind=='tea':
        S((0,0,.13),(.15,.14,.14),teal)
        L((.10,0,.12),(.23,0,.25),.05,.025,teal)
        for x in [-.31,.31]:C((x,0,.065),.065,.09,.13,ivory)
def wagon(theme):
    main={'home':green,'sky':blue,'fen':teal}[theme]
    B((0,0,.46),(1.38,.80,.20),wood);B((0,0,.72),(1.36,.84,.36),main)
    for x in [-.47,.47]:
        for y in [-.52,.52]:
            ring((x,y,.30),.25,.037,dark,(math.pi/2,0,0))
            for j in range(4):
                a=j*math.pi/4
                L((x-.22*math.cos(a),y,.30-.22*math.sin(a)),(x+.22*math.cos(a),y,.30+.22*math.sin(a)),.023,.023,gold)
    for x in [-.63,.63]:L((x,.32,.80),(x,.32,1.59),.035,.035,wood)
    for j in range(6):
        x=-.77+j*.256
        cloth_panel([(x,-.34,1.52),(x+.255,-.34,1.52),(x+.255,.67,1.68),(x,.67,1.68)],main if j%2 else ivory)
    for x in [-.40,0,.40]:
        if theme=='home':basket(x,0,.90)
        elif theme=='sky':crate(x,0,.90,.28)
        else:pot(x,0,.90,teal)
    for x in [-.60,.60]:lantern(x,-.22,1.17)
rows=[]
jobs=[('district_'+k,lambda k=k:landmark(k)) for k in ['root_bell','seed_press','root_bench','sail_wheel','star_armillary','cloud_mooring','reed_basin','shell_fountain','tide_tea']]
jobs += [('station_'+k,lambda k=k:station(k)) for k in ['timber','basket','cloth','sail','chart','parcel','reed','shell','tea']]
jobs += [('wagon_'+k,lambda k=k:wagon(k)) for k in ['home','sky','fen']]
for id,fn in jobs:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop(id));print('HERITAGE_PROP',rows[-1],flush=True)
(OUT/'manifest.json').write_text(json.dumps(rows,indent=2)+'\n')
