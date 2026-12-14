"""Inner Realms archaeological scenery, using the original Blender geometry helpers."""
from pathlib import Path
exec((Path(__file__).resolve().parent/'build_lebellia_environment.py').read_text().split('rows=[]\njobs=')[0])
OUT=ROOT/'art/inner_environment';OUT.mkdir(exist_ok=True)
def crystal(x,y,h,c):
    C((x,y,h*.46),.16,.25,h*.92,c,5,(.12,-.14,0))
    C((x-.05,y,h*.96),.19,.015,h*.22,c,5,(.12,-.14,0))
def field(kind):
    if kind=='reed':
        C((0,0,.08),.65,.72,.16,stone,9)
        for i in range(9):
            a=i*math.tau/9;x,y=.48*math.cos(a),.48*math.sin(a)
            L((x,y,.12),(x+.06,y,.68+i%3*.1),.018,.012,green)
            S((x+.06,y,.70+i%3*.1),(.035,.035,.09),gold)
        S((.12,0,.23),(.25,.20,.13),teal)
    elif kind=='amber':
        for x,y in [(-.35,-.23),(.3,.18),(0,-.1)]:
            C((x,y,.14),.24,.27,.28,stone,7)
            for j in range(4):
                a=j*math.tau/4
                L((x,y,.26),(x+.12*math.cos(a),y+.12*math.sin(a),.78),.022,.018,wood)
                S((x+.12*math.cos(a),y+.12*math.sin(a),.77),(.06,.06,.15),gold)
    elif kind=='glass':
        for x,y,h,c in [(-.34,0,.52,blue),(.24,.18,.81,glass),(0,-.22,.37,ivory)]:
            crystal(x,y,h,c)
        S((0,0,.10),(.64,.42,.12),'718a9e')
    elif kind=='ember':
        S((0,0,.13),(.64,.49,.18),'55434b')
        for x,y,h in [(-.34,.14,.47),(.22,.13,.65),(0,-.25,.32)]:crystal(x,y,h,'d98242')
        for x in [-.28,.28]:ring((x,-.25,.17),.12,.025,'b06c47')
    elif kind=='star':
        S((0,0,.10),(.61,.43,.15),plum)
        for x,y,h in [(-.30,.1,.48),(.28,.12,.75),(0,-.25,.35)]:
            crystal(x,y,h,'af9bd8');flower(x,y+.16,.12,ivory)
    else:
        for x in [-.38,.38]:
            L((x,0,0),(x*.64,.05,.60),.15,.08,dark)
            L((x*.64,.05,.60),(x*.32,.12,.82),.08,.03,wood)
        ring((0,-.02,.43),.21,.038,plum,(math.pi/2,0,0))
        for x in [-.32,.32]:S((x,-.25,.12),(.15,.15,.13),plum)
def relic(kind,c):
    # Flat-backed, carved wall memorial. No lore claim or new gameplay affordance.
    B((0,0,.48),(.98,.09,.92),dark)
    B((0,-.06,.48),(.83,.06,.79),c)
    for x in [-.40,.40]:B((x,-.10,.48),(.035,.04,.70),gold)
    for z in [.12,.84]:B((0,-.10,z),(.80,.04,.035),gold)
    if kind=='bell':
        C((0,-.13,.49),.23,.105,.38,gold);S((0,-.13,.28),(.065,.065,.065),ivory)
    elif kind=='water':
        for z in [.34,.51,.68]:
            for j in range(4):
                L((-.29+j*.145,-.13,z+(j%2)*.045),(-.145+j*.145,-.13,z+((j+1)%2)*.045),.022,.022,ivory)
    elif kind=='sun':
        ring((0,-.13,.49),.19,.032,gold,(math.pi/2,0,0))
        for j in range(8):
            a=j*math.tau/8;L((.23*math.cos(a),-.13,.49+.23*math.sin(a)),(.32*math.cos(a),-.13,.49+.32*math.sin(a)),.021,.021,ivory)
    elif kind=='crystal':
        for x,z in [(-.18,.39),(.18,.39),(0,.50)]:
            C((x,-.13,z),.10,.02,.30,ivory,5)
    elif kind=='forge':
        B((0,-.13,.42),(.38,.10,.12),gold)
        B((0,-.13,.29),(.22,.12,.16),gold)
        L((-.20,-.16,.68),(.20,-.16,.54),.025,.025,ivory)
    elif kind=='root':
        L((0,-.14,.22),(0,-.14,.75),.042,.027,gold)
        for side in [-1,1]:
            L((0,-.14,.45),(side*.24,-.14,.67),.028,.018,ivory)
            L((0,-.14,.38),(side*.24,-.14,.24),.027,.018,ivory)
rows=[]
jobs=[('field_'+k,lambda k=k:field(k)) for k in ['reed','amber','glass','ember','star','root']]
for id,kind,c in [('belfry','bell',plum),('sunken','water',green),('vault','sun',wood),('caverns','crystal',blue),('forge','forge','8f4d3e'),('deep','root','5e4d7e'),('undercroft','root',teal),('siltvault','water',teal),('frostbell','crystal','799bbd'),('silvercistern','water','497e79'),('amberreliquary','sun','a07743'),('severedroot','root','786080')]:
    jobs.append(('relic_'+id,lambda kind=kind,c=c:relic(kind,c)))
for id,fn in jobs:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop(id));print('INNER_PROP',rows[-1],flush=True)
(OUT/'manifest.json').write_text(json.dumps(rows,indent=2)+'\n')
