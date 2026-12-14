"""Compact original Blender workstations and moving instruments for civic scenes."""
from pathlib import Path
exec((Path(__file__).resolve().parent/'build_lebellia_environment.py').read_text().split('rows=[]\njobs=')[0])
OUT=ROOT/'art/civic_work';OUT.mkdir(exist_ok=True)
def station(kind):
    if kind=='oven':
        C((0,0,.23),.48,.52,.46,stone,10)
        S((0,0,.49),(.48,.43,.27),stone)
        B((0,-.37,.28),(.45,.10,.31),dark)
        B((0,-.43,.15),(.57,.09,.07),gold)
        for x in [-.12,.12]:C((x,-.43,.27),.07,.012,.18,'e7ae63',5)
        C((.24,.10,.76),.07,.10,.27,wood)
        return
    if kind=='sail':
        B((0,0,.10),(1.12,.65,.20),wood)
        for x in [-.43,.43]:L((x,0,.20),(x,0,1.12),.045,.035,wood)
        L((-.47,0,1.12),(.47,0,1.12),.045,.045,gold)
        cloth_panel([(-.38,-.02,1.05),(.38,-.02,1.05),(.25,-.10,.32),(-.36,-.10,.40)],ivory)
        for x in [-.30,0,.30]:L((x,0,.45),(x,0,1.05),.012,.012,blue)
        return
    if kind=='fungi':
        B((0,0,.13),(1.10,.66,.26),wood)
        B((0,0,.27),(.98,.54,.04),dark)
        for i,(x,y) in enumerate([(-.30,.03),(.30,.09),(0,-.16),(.12,.18),(-.19,.19)]):
            h=.25+.06*(i%3)
            L((x,y,.29),(x,y,.29+h),.047,.028,ivory)
            S((x,y,.29+h),(.14,.12,.068),[glass,plum,blue][i%3])
        return
    desk(teal if kind in ('shell','weave') else wood)
    if kind=='seed':
        for x in [-.34,0,.34]:
            C((x,0,.65),.14,.10,.12,wood)
            for j in range(5):
                a=j*math.tau/5;S((x+.08*math.cos(a),.08*math.sin(a),.72),(.035,.03,.026),gold if j%2 else leaf)
    elif kind=='weave':
        for x in [-.40,.40]:L((x,0,.59),(x,0,1.15),.037,.037,wood)
        L((-.42,0,1.15),(.42,0,1.15),.045,.045,gold)
        for j in range(9):
            x=-.32+j*.08;L((x,-.05,.66),(x,-.05,1.10),.012,.012,ivory)
        cloth_panel([(-.34,-.07,.65),(.34,-.07,.65),(.34,-.07,.87),(-.34,-.07,.87)],rose)
    elif kind=='shell':
        for x,c in [(-.33,ivory),(0,glass),(.33,plum)]:
            S((x,0,.68),(.15,.12,.095),c)
            for j in [-1,0,1]:L((x,0,.75),(x+j*.09,-.09,.69),.012,.012,gold)
    elif kind=='lantern':
        lantern(-.24,0,.59)
        B((.24,0,.63),(.33,.40,.08),ivory)
        for x in [.16,.31]:L((x,-.15,.69),(x,.15,.69),.016,.016,wood)
def tool(kind):
    if kind=='quill':
        L((-.10,0,0),(.10,0,.06),.018,.006,wood)
        S((.035,0,.09),(.09,.025,.035),ivory)
    elif kind=='shuttle':
        S((0,0,.035),(.13,.045,.035),wood)
        ring((0,0,.06),.045,.012,gold)
    else:
        L((-.12,0,.015),(.09,0,.05),.023,.023,wood)
        B((.09,0,.06),(.095,.13,.08),stone)
rows=[]
jobs=[('station_'+k,lambda k=k:station(k)) for k in ['seed','oven','weave','sail','shell','lantern','fungi']]
jobs += [('tool_'+k,lambda k=k:tool(k)) for k in ['quill','shuttle','hammer']]
for id,fn in jobs:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop(id));print('CIVIC_WORK',rows[-1],flush=True)
(OUT/'manifest.json').write_text(json.dumps(rows,indent=2)+'\n')
