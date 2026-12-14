"""Lebellia's twelve heraldic wards and royal street furniture, original Blender assets."""
from pathlib import Path
exec((Path(__file__).resolve().parent/'build_lebellia_environment.py').read_text().split('rows=[]\njobs=')[0])
OUT=ROOT/'art/royal_detail';OUT.mkdir(exist_ok=True)
wards=[('crown','a77c48'),('archive','77639a'),('guild','427e80'),('market','b36e48'),('artisan','a17941'),('garden','68964c'),('transit','588fb8'),('lodge','a95070'),('embassy','77639a'),('exchange','997748'),('watch','536b91'),('commons','ab5f82')]
def badge(id,c):
    # Gilt polygonal medallion with inlaid occupational symbols.
    for radius,depth,colour,y in [(.48,.10,gold,0),(.405,.075,c,-.07)]:
        C((0,y,.47),radius,radius,depth,colour,8,(math.pi/2,0,0))
    y=-.13
    if id=='crown':
        for x in [-.22,0,.22]:C((x,y,.58),.078,.018,.28,gold,5)
        B((0,y,.38),(.58,.055,.12),gold)
    elif id=='archive':
        for x in [-.145,.145]:
            B((x,y,.47),(.27,.07,.36),ivory,(0,(-.14 if x<0 else .14),0))
            for z in [.41,.51,.60]:B((x,y-.046,z),(.18,.025,.022),dark)
    elif id=='guild':
        for sign in [-1,1]:
            L((sign*.23,y,.23),(-sign*.16,y,.65),.043,.043,ivory)
        B((-.20,y,.65),(.24,.09,.105),gold,(0,-.55,0))
        B((.20,y,.65),(.24,.09,.105),gold,(0,.55,0))
    elif id=='market':
        L((0,y,.24),(0,y,.73),.035,.035,gold)
        L((-.26,y,.59),(.26,y,.59),.026,.026,ivory)
        for x in [-.22,.22]:
            L((x,y,.58),(x,y,.35),.014,.014,gold)
            C((x,y,.31),.135,.06,.10,ivory)
    elif id=='artisan':
        for x,z in [(-.19,.42),(0,.52),(.19,.42)]:C((x,y,z),.12,.008,.33,glass,5)
        B((0,y,.24),(.58,.06,.07),gold)
    elif id=='garden':
        L((0,y,.22),(0,y,.69),.022,.022,ivory)
        for side in [-1,1]:
            S((side*.12,y,.43),(.16,.04,.075),gold)
        for i in range(5):
            a=i*math.tau/5;S((.12*math.cos(a),y,.62+.12*math.sin(a)),(.085,.045,.08),ivory)
        S((0,y-.03,.62),(.055,.04,.055),gold)
    elif id=='transit':
        B((0,y,.47),(.53,.06,.34),ivory)
        for side in [-1,1]:L((side*.23,y-.043,.61),(0,y-.043,.43),.025,.025,gold)
        S((0,y-.065,.43),(.065,.03,.065),rose)
    elif id=='lodge':
        S((-.03,y,.46),(.22,.075,.17),ivory)
        ring((.20,y,.49),.125,.028,gold,(math.pi/2,0,0))
        B((0,y,.25),(.51,.04,.06),gold)
        for x in [-.10,.07]:L((x,y,.64),(x+.04,y,.76),.018,.008,ivory)
    elif id=='embassy':
        for x,colour in [(-.20,ivory),(.07,gold)]:
            L((x,y,.25),(x,y,.73),.025,.025,gold)
            cloth_panel([(x,y-.01,.70),(x+.20,y-.01,.70),(x+.17,y-.01,.48),(x,y-.01,.52)],colour)
    elif id=='exchange':
        for x,z in [(-.15,.34),(.15,.34),(0,.59)]:
            B((x,y,z),(.24,.085,.21),ivory)
            B((x,y-.054,z),(.048,.025,.22),gold)
    elif id=='watch':
        ring((0,y,.48),.24,.028,ivory,(math.pi/2,0,0))
        for i in range(4):
            a=i*math.pi/2;L((0,y,.48),(.28*math.cos(a),y,.48+.28*math.sin(a)),.022,.022,gold)
        S((0,y-.04,.48),(.075,.05,.075),glass)
    else:
        C((-.10,y,.49),.20,.11,.28,gold)
        S((-.10,y,.30),(.055,.045,.055),ivory)
        for x in [.16,.28]:S((x,y,.48+(x-.16)),(.07,.05,.07),ivory)
def royal_bench():
    for x in [-.68,.68]:
        C((x,0,.20),.095,.15,.40,stone)
        B((x,0,.04),(.30,.46,.08),gold)
        L((x,-.20,.42),(x,-.20,.95),.038,.038,gold)
        S((x,-.20,.98),(.07,.07,.08),gold)
    for i in range(4):B((0,-.20+i*.13,.45),(1.8,.112,.09),wood)
    B((0,.21,.78),(1.75,.095,.32),teal)
    B((0,.23,.95),(1.82,.13,.07),gold)
    for x in [-.48,0,.48]:S((x,.285,.78),(.09,.03,.09),gold)
    for x in [-.88,.88]:
        L((x,-.19,.48),(x,-.19,.72),.045,.045,wood)
        L((x,-.22,.73),(x,.19,.73),.055,.045,gold)
def royal_lamp():
    C((0,0,.12),.23,.30,.24,stone)
    C((0,0,.40),.14,.19,.34,teal)
    C((0,0,1.13),.07,.10,1.30,wood)
    for z in [.58,1.70,1.86]:ring((0,0,z),.11,.022,gold)
    C((0,0,1.97),.26,.15,.19,gold)
    B((0,0,2.22),(.29,.29,.38),'f8d991')
    for x in [-.18,.18]:
        for y in [-.18,.18]:L((x,y,2.02),(x,y,2.41),.025,.025,gold)
    C((0,0,2.50),.10,.32,.20,teal,8)
    S((0,0,2.65),(.06,.06,.08),gold)
def mosaic():
    # Flat gilded star/leaf rosettes on twelve existing plaza marker positions.
    for i,(id,col) in enumerate(wards):
        a=i*math.tau/12;x,y=11.2*math.cos(a),-11.2*math.sin(a)
        C((x,y,.012),.44,.44,.024,gold,8)
        C((x,y,.028),.36,.36,.012,col,8)
        for j in range(4):
            ang=a+j*math.pi/2
            S((x+.16*math.cos(ang),y+.16*math.sin(ang),.038),(.13,.055,.009),ivory)
        C((x,y,.04),.065,.065,.02,gold,8)
rows=[]
jobs=[('wardcrest_'+id,lambda id=id,c=c:badge(id,c)) for id,c in wards]
jobs += [('royal_bench',royal_bench),('royal_lamp',royal_lamp),('plaza_mosaic',mosaic)]
for id,fn in jobs:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop(id));print('ROYAL_DETAIL',rows[-1],flush=True)
(OUT/'manifest.json').write_text(json.dumps(rows,indent=2)+'\n')
