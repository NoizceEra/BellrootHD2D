"""Regional hospitality: original one-surface Blender food and furniture kits."""
from pathlib import Path
exec((Path(__file__).resolve().parent/'build_lebellia_environment.py').read_text().split('rows=[]\njobs=')[0])
OUT=ROOT/'art/hospitality';OUT.mkdir(exist_ok=True)
def cup(x,y,z,c):
    C((x,y,z+.055),.072,.055,.11,c,8)
    C((x,y,z+.112),.056,.056,.008,dark,8)
    ring((x+.073,y,z+.06),.043,.011,c,(math.pi/2,0,0))
def bowl(x,y,z,c,food):
    C((x,y,z+.065),.16,.085,.13,c,10)
    C((x,y,z+.134),.138,.138,.016,food,10)
    for i in range(5):
        a=i*math.tau/5;S((x+.084*math.cos(a),y+.084*math.sin(a),z+.15),(.035,.03,.022),[leaf,ivory,rose][i%3])
def bread(x,y,z,c):
    S((x,y,z+.07),(.17,.11,.075),c)
    for a in [-.08,0,.08]:B((x+a,y,z+.135),(.016,.13,.014),ivory,(0,0,.2))
def meal(kind,inn=False):
    colors={"woodland":(wood,rose,"c6934e"),"royal":(teal,gold,"d4a75c"),"sky":(blue,ivory,"e4d0a2"),"marsh":(green,glass,"899e5d"),"root":(plum,gold,"a487b3"),"amber":(wood,gold,"dfab64"),"glass":(teal,glass,"a7cfc2"),"ember":(dark,rose,"d37e44"),"star":(plum,blue,"b29acb")}
    c,trim,food=colors[kind]
    z=.76 if inn else .54
    if inn:
        for x in [-.65,.65]:
            B((x,0,.34),(.12,.76,.68),wood)
        B((0,0,.70),(1.6,1.0,.12),wood)
        B((0,0,.768),(.47,.96,.022),c)
        B((0,-.50,.70),(1.6,.035,.045),trim)
    else:
        C((0,0,.23),.12,.22,.46,wood,8)
        C((0,0,.49),.36,.36,.10,c,12)
        ring((0,0,.52),.345,.018,trim)
    factor=1.0 if inn else .65
    for x in [-.23,.23]:
        cup(x*factor,-.19*factor,z,trim)
    bowl(0,.06,z,c,food)
    if inn:
        bread(-.48,.13,z,food);bread(.48,.13,z,food)
        for x in [-.42,.42]:B((x,-.24,z+.012),(.15,.22,.02),ivory)
    else:
        for x in [-.22,.22]:S((x,.12,z+.045),(.065,.055,.045),food)
def market(kind):
    c={"woodland":rose,"royal":teal,"marsh":green}[kind]
    C((0,0,.23),.12,.22,.46,wood,8);C((0,0,.49),.36,.36,.10,c,12)
    for x in [-.21,.21]:
        C((x,0,.61),.13,.10,.14,wood,8)
        for i in range(4):
            a=i*math.tau/4
            S((x+.065*math.cos(a),.065*math.sin(a),.70),(.062,.06,.065),[rose,leaf,gold][i%3])
def books_table():
    C((0,0,.23),.12,.22,.46,wood,8);C((0,0,.49),.36,.36,.10,plum,12)
    for x in [-.12,.12]:
        B((x,0,.57),(.21,.28,.05),ivory,(0,.12 if x>0 else -.12,0))
        for y in [-.08,-.02,.04,.10]:B((x,y,.604),(.13,.012,.008),dark)
    cup(.20,-.18,.54,gold)
def lantern_pair():
    for x in [-.26,.26]:
        C((x,0,.16),.15,.20,.32,stone,8);lantern(x,0,.32)
rows=[]
jobs=[('meal_'+k,lambda k=k:meal(k)) for k in ['woodland','royal','sky','marsh','root']]
jobs += [('inn_'+k,lambda k=k:meal(k,True)) for k in ['woodland','royal','sky','marsh','root','amber','glass','ember','star']]
jobs += [('market_'+k,lambda k=k:market(k)) for k in ['woodland','royal','marsh']]
jobs += [('poetry_table',books_table),('lantern_pair',lantern_pair)]
for id,fn in jobs:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop(id))
(OUT/'manifest.json').write_text(json.dumps(rows,indent=2)+'\n')
