"""Original Lebellia interior furnishings; fit existing decorative and solid footprints."""
from pathlib import Path
exec((Path(__file__).resolve().parent/'build_lebellia_environment.py').read_text().split('rows=[]\njobs=')[0])
OUT=ROOT/'art/royal_interiors';OUT.mkdir(exist_ok=True)
styles={'hearth':teal,'guildhall':blue,'archive':plum,'court':gold,'exchangehall':rose,'foundry':glass,'conservatory':leaf,'embassyhall':plum,'freighthall':wood,'observatory':blue,'posthouse':teal}
def record(kind):
    c=styles[kind]
    B((0,0,.08),(1.06,.50,.16),stone)
    for x in [-.39,.39]:
        B((x,0,.45),(.11,.40,.73),wood)
        B((x,-.215,.46),(.08,.03,.63),gold)
    B((0,.05,.43),(.68,.32,.54),c)
    B((0,-.13,.46),(.47,.06,.36),dark)
    for x in [-.17,.17]:S((x,-.18,.49),(.035,.025,.035),gold)
    B((0,0,.91),(1.10,.55,.12),wood)
    B((0,-.265,.94),(1.10,.04,.05),gold)
    # Open ledger with actual page geometry and ink lines.
    for x in [-.16,.16]:
        B((x,-.035,1.005),(.31,.34,.055),c,(0,x*.24,0))
        B((x,-.035,1.045),(.28,.30,.022),ivory,(0,x*.24,0))
        for j in range(3):B((x,-.12+j*.075,1.062),(.18,.014,.012),dark)
    if kind in ('hearth','conservatory'):
        pot(.40,.07,.97,c);flower(.40,.07,1.20,rose if kind=='hearth' else ivory)
    elif kind in ('observatory','guildhall'):
        ring((.39,.06,1.025),.085,.017,gold);S((.39,.06,1.025),(.041,.041,.041),glass)
    elif kind=='foundry':
        C((.40,.08,1.08),.09,.055,.22,glass,6)
    elif kind=='freighthall':
        crate(.39,.07,.97,.18)
    elif kind=='exchangehall':
        C((.39,.08,1.06),.08,.08,.17,gold)
    elif kind=='embassyhall':
        L((.40,.08,.97),(.40,.08,1.35),.016,.016,gold)
        cloth_panel([(.40,.08,1.32),(.55,.08,1.32),(.53,.08,1.18),(.40,.08,1.20)],c)
    else:
        C((.40,.08,1.04),.06,.075,.14,dark);L((.40,.08,1.08),(.48,.08,1.35),.018,.005,ivory)
def table_base(c):
    for x in [-.72,.72]:
        B((x,0,.39),(.14,.72,.78),wood);B((x,0,.06),(.23,.80,.12),stone)
    B((0,0,.78),(1.80,.90,.14),wood)
    B((0,-.46,.76),(1.80,.05,.11),gold)
    B((0,.33,.40),(1.44,.08,.25),c)
def side(kind):
    c=styles[kind]
    if kind=='court':
        for x in [-.63,.63]:
            B((x,0,.28),(.23,.51,.56),wood)
            L((x,.22,.45),(x,.22,1.02),.04,.04,gold)
        B((0,0,.56),(1.7,.60,.13),wood)
        B((0,.23,.87),(1.60,.10,.38),c)
        B((0,.25,1.06),(1.65,.11,.07),gold)
        for x in [-.45,0,.45]:S((x,.295,.87),(.055,.025,.055),gold)
        return
    if kind=='conservatory':
        B((0,0,.30),(1.0,1.25,.60),wood)
        B((0,0,.62),(1.04,1.27,.10),stone)
        for y in [-.38,0,.38]:
            pot(0,y,.67,c)
            for j in range(3):
                a=j*math.tau/3;flower(.09*math.cos(a),y+.09*math.sin(a),.90,[rose,ivory,plum][j])
        return
    if kind=='foundry':
        B((0,0,.78),(1.9,1.1,1.56),dark)
        B((0,-.57,.76),(1.26,.08,.92),gold)
        panelpts=[(-.48,.34),(.48,.34),(.48,.94),(.31,1.12),(-.31,1.12),(-.48,.94)]
        me=bpy.data.meshes.new("kiln aperture");me.from_pydata([(x,-.63,z) for x,z in panelpts],[],[tuple(range(len(panelpts)))]);me.update()
        ob=bpy.data.objects.new("kiln aperture",me);bpy.context.collection.objects.link(ob);ob.data.materials.append(M("3f3032"))
        for x in [-.25,0,.25]:
            C((x,-.66,.48),.09,.015,.25,"efb266",6)
        B((0,0,1.57),(1.95,1.12,.13),stone);C((.45,.20,1.82),.16,.19,.45,wood)
        return
    table_base(c)
    if kind=='exchangehall':
        for x in [-.57,0,.57]:basket(x,0,.85,c)
        L((0,.18,.85),(0,.18,1.36),.025,.025,gold)
        L((-.35,.18,1.31),(.35,.18,1.31),.025,.025,gold)
        for x in [-.30,.30]:
            L((x,.18,1.31),(x,.18,1.04),.014,.014,gold);C((x,.18,1.01),.13,.07,.06,gold)
    elif kind=='embassyhall':
        for x in [-.55,0,.55]:
            book(x,0,.91,c,.1)
            C((x,.24,.96),.06,.075,.22,ivory)
        for x in [-.50,.5]:
            L((x,.24,.85),(x,.24,1.43),.02,.02,gold)
            cloth_panel([(x,.24,1.40),(x+.25,.24,1.40),(x+.22,.24,1.15),(x,.24,1.20)],c)
    elif kind=='freighthall':
        for x in [-.58,0,.58]:crate(x,0,.85,.40)
    elif kind=='observatory':
        B((-.37,0,.88),(.67,.61,.035),ivory)
        ring((-.36,0,.92),.22,.02,blue)
        for x in [-.52,-.24]:S((x,.09,.94),(.044,.044,.044),gold)
        C((.43,0,1.03),.12,.18,.36,gold)
        ring((.43,0,1.37),.28,.035,gold,(math.pi/2,0,0))
        S((.43,0,1.37),(.13,.13,.13),glass)
    elif kind=='posthouse':
        for x in [-.57,0,.57]:
            B((x,0,.90),(.38,.40,.10),ivory)
            B((x,-.02,.97),(.10,.10,.025),rose)
            B((x,0,1.01),(.33,.37,.06),c)
rows=[]
jobs=[('record_'+k,lambda k=k:record(k)) for k in styles]
jobs += [('furniture_'+k,lambda k=k:side(k)) for k in ['court','exchangehall','foundry','conservatory','embassyhall','freighthall','observatory','posthouse']]
for id,fn in jobs:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop(id));print('ROYAL_ROOM',rows[-1],flush=True)
(OUT/'manifest.json').write_text(json.dumps(rows,indent=2)+'\n')
