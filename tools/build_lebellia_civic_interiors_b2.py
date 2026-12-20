"""Lebellia civic interiors batch 2: 2 area-specific props per capital
civic room (court/exchangehall/foundry/conservatory/embassyhall/
freighthall), tied to each keeper's trade in
scripts/lebellia_civic_interiors.gd DETAILS (Alderwick, Cassia, Opal,
Primrose, Hazel, Cinnabar) with each room's accent palette; placed
in-room by scripts/lebellia_civic_b2_props.gd in the same slice.
Observatory/posthouse are the next batch (b3).
Lean by design (quality ratchet: kit avg bytes regressed on main):
chunky silhouettes, low segment counts, ~650 tris/prop target.
Blank labels/charts only (no text/numerals), lantern motif, weather
fixed per region, no player weather bells.
Run: blender --background --factory-startup --python tools/build_lebellia_civic_interiors_b2.py -- [--sheet /abs/sheet.png]
Writes art/models/lebellia_civic_interiors_b2/ (+MANIFEST.json). Z up, -Y faces
game camera, pivot base centre, metres, interior scale (<=2.2m tall),
one mesh + ONE vertex-colour material (COLOR_0 only).
"""
import bpy, bmesh, math, json, sys, random
from pathlib import Path
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[1]
args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
sheet_path = None
if "--sheet" in args:
    i = args.index("--sheet"); sheet_path = Path(args[i + 1])
TRI_BUDGET = 1500
random.seed(12187)
PAL = dict(darkwood='4a3620', wood='9a7a52', palewood='c8a878', rope='c8a878',
           paper='fff8e6', cream='f5e6c4', brass='b08a4c', iron='4a4f58',
           stone='8a8f96', stonedark='5c6068', gold='e8b84e', gold2='ffe2a0',
           marsh='a7dd77', marshdeep='4a8a5e', reed='7ab87a', lily='5ec98a',
           amber='f4bf71', amberdeep='c96a3a', feather='8a6a42', feather2='c9a86a',
           glass='9ee7ff', glassdeep='3a8ab8', frost='e8f4f8', mist='c8e8f4',
           ember='ff905f', emberdeep='c94a2a', coal='2e2a30', tonic='e87a3a',
           star='c8b4ff', stardeep='5a4a9a', night='2a3558', moon='f2e8c9',
           root='ded5f4', rootdeep='6a5a8a', shard='9a7ae8', glow='ffe9b0',
           court='916b52', courtgold='efca85', exchange='b88b55',
           exchangegold='ead2a3', saffron='e0a83c', foundry='5f9294',
           foundrygold='e8bc78', conservatory='75975d',
           conservatorygold='e2c2d0', leaf='7ab87a', leafdeep='4a8a5e',
           petal='e2a8c8', petalgold='f2d492', soil='5a4632',
           embassy='8076a6', embassygold='d9bcdd', bannerblue='849cba',
           freight='aa7846', freightgold='edcb7b')

def lin(h):
    c = PAL.get(h, h)
    return tuple(((int(c[i:i+2], 16)/255) ** 2.2) for i in (0, 2, 4)) + (1.0,)

def paint(o, c):
    me = o.data
    attr = me.color_attributes.get('Col') or me.color_attributes.new(name='Col', type='FLOAT_COLOR', domain='CORNER')
    col = lin(c)
    for d in attr.data: d.color = col
    return o

def B(p, s, c, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=1, location=p, rotation=rot)
    o = bpy.context.object; o.scale = s
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return paint(o, c)

def C(p, r1, r2, h, c, n=7, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cone_add(vertices=n, radius1=r1, radius2=r2, depth=h, location=p, rotation=rot)
    return paint(bpy.context.object, c)

def S(p, s, c, detail=0):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=detail, radius=1, location=p)
    o = bpy.context.object; o.scale = s
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return paint(o, c)

def L(a, b, r1, r2, c, n=5):
    a, b = Vector(a), Vector(b); d = b - a
    o = C((a+b)/2, r1, r2, d.length, c, n)
    o.rotation_euler = d.to_track_quat('Z', 'Y').to_euler()
    return o

def ring(p, r, t, c, rot=(0, 0, 0), maj=9, mnr=2):
    bpy.ops.mesh.primitive_torus_add(location=p, rotation=rot, major_radius=r, minor_radius=t,
                                     major_segments=maj, minor_segments=mnr)
    return paint(bpy.context.object, c)

# ---- shared lean helpers ----
def lantern(x, y, z, s=1.0, glow='glow', cap='darkwood'):
    C((x, y, z+.22*s), .15*s, .07*s, .13*s, cap, 6)
    S((x, y, z), (.13*s, .11*s, .16*s), glow, 0)
    C((x, y, z-.2*s), .11*s, .09*s, .08*s, cap, 6)

def feather(x, y, z, h=.45, c='feather2', lean=0.0):
    L((x, y, z), (x+lean, y, z+h), .013, .007, 'feather', 4)
    S((x+lean*.6, y, z+h*.62), (.05, .016, h*.34), c, 0)

def jar(x, y, z, c, s=1.0, lid='gold'):
    C((x, y, z+.13*s), .085*s, .072*s, .26*s, c, 7)
    C((x, y, z+.28*s), .088*s, .088*s, .045*s, lid, 7)

def book(x, y, z, c, w=.32, d=.24, yaw=0.0):
    B((x, y, z+.03), (w, d, .06), c, (0, 0, yaw))
    B((x, y, z+.035), (w*.9, d*.88, .045), 'paper', (0, 0, yaw))

def cushion(x, y, z, c, s=.3):
    S((x, y, z), (s, s*.9, s*.4), c, 0)

def stool(x, y, c):
    C((x, y, .45), .26, .26, .08, 'wood', 8)
    C((x, y, .51), .23, .23, .05, c, 8)
    for i in range(3):
        a = i*math.tau/3 + .4
        L((x+.16*math.cos(a), y+.16*math.sin(a), .42),
          (x+.21*math.cos(a), y+.21*math.sin(a), 0), .03, .026, 'darkwood', 5)

def frame(w=2.1, h=2.0, c='darkwood'):
    for sx in (-1, 1):
        L((sx*w/2, .28, 0), (sx*w/2, .28, h), .045, .04, c, 5)
        L((sx*w/2, -.42, 0), (sx*w/2, .28, h*.55), .03, .026, 'wood', 5)
    L((-w/2-.08, .28, h+.03), (w/2+.08, .28, h+.03), .038, .038, c, 5)

def bench(w=2.2, top='wood', front='darkwood'):
    B((0, .05, .86), (w, .9, .09), top)
    for sx in (-1, 1):
        B((sx*(w/2-.14), .05, .42), (.12, .78, .84), front)
    B((0, -.34, .46), (w-.3, .04, .6), front)

# ---- lebellia_court: Alderwick, council clerk (916b52/efca85) ----
def court_petition_lectern():
    B((0,.18,.06),(1.7,.72,.12),'darkwood')            # plinth
    for sx in (-1,1): L((sx*.62,.18,.1),(sx*.5,.05,1.05),.05,.042,'darkwood',5)
    B((0,.02,1.12),(1.55,.62,.07),'wood',(math.radians(-24),0,0))  # sloped desk
    B((0,-.02,1.17),(1.3,.46,.03),'paper',(math.radians(-24),0,0)) # blank petition sheet
    C((-.42,-.16,1.06),.07,.07,.5,'cream',7,(0,math.radians(90),0)) # rolled scroll
    C((.45,-.14,1.08),.06,.06,.42,'paper',7,(0,math.radians(90),0))
    ring((.45,-.14,1.08),.065,.014,'court',rot=(0,math.radians(90),0),maj=8)
    jar(.68,.28,.1,'court',.9,'gold')                  # ink jar on plinth
    feather(-.68,.26,.12,.42,'cream',.08)
    B((0,.42,1.62),(1.5,.07,.5),'court')               # petition pigeonholes back
    for i,x in enumerate((-.5,0,.5)):
        B((x,.37,1.62),(.4,.04,.36),'paper' if i!=1 else 'courtgold')
    for sx in (-1,1): L((sx*.72,.42,.1),(sx*.72,.42,1.9),.04,.036,'darkwood',5)
    B((0,.42,1.93),(1.62,.1,.09),'gold')
    cushion(-.45,-.62,.14,'court',.29); cushion(.5,-.62,.14,'courtgold',.27)

def court_seal_press():
    bench(1.95,'wood','court')
    for sx in (-1,1): L((sx*.55,.18,.9),(sx*.55,.18,1.72),.045,.04,'iron',5)
    B((0,.18,1.76),(1.3,.16,.14),'darkwood')           # press beam
    L((0,.18,1.7),(0,.18,1.18),.07,.06,'iron',6)       # screw
    C((0,.18,1.12),.2,.16,.12,'gold',8)                # council seal die (blank face)
    B((0,.18,.94),(.72,.5,.05),'paper')                # blank charter under die
    S((0,.18,.99),(.13,.12,.035),'emberdeep',0)        # wax pool
    L((-.85,.18,1.76),(.85,.18,1.76),.028,.028,'wood',5) # press handle bar
    S((-.88,.18,1.76),(.07,)*3,'court',0); S((.88,.18,1.76),(.07,)*3,'court',0)
    for i,x in enumerate((-.78,-.6)):
        C((x,-.22,.97),.06,.05,.16,'emberdeep' if i else 'court',6)  # wax sticks
    book(.68,-.2,.9,'court',.36,.26,-.1)
    jar(.86,.3,.9,'brass',.8)
    stool(-.4,-.85,'court'); cushion(.55,-.85,.15,'courtgold',.28)

# ---- lebellia_exchangehall: Factor Cassia, honest weights (b88b55/ead2a3) ----
def exchange_saffron_scales():
    B((0,.1,.07),(1.85,.8,.14),'darkwood')
    L((0,.12,.12),(0,.12,1.78),.055,.045,'brass',6)    # pillar
    C((0,.12,.2),.3,.22,.16,'exchange',8)
    B((0,.12,1.82),(1.9,.07,.09),'brass')              # beam
    S((0,.12,1.95),(.09,.08,.11),'gold',0)
    C((0,.12,1.62),.02,.09,.2,'gold',6)                # pointer
    for sx in (-1,1):
        for dx in (-.16,.16):
            L((sx*.88,.12,1.8),(sx*.88+dx,.12,1.28),.011,.011,'iron',4)  # chains
        C((sx*.88,.12,1.22),.3,.13,.13,'gold',9)       # pan
    S((-.88,.12,1.32),(.2,.18,.09),'saffron',0)        # saffron heap
    for i,(dx,dy) in enumerate(((-.1,0),(.08,.06),(0,-.08))):
        S((.88+dx,.12+dy,1.32),(.075,.07,.06),'brass',0)  # counterweights
    for i,x in enumerate((-.62,-.38,.42,.66)):         # spice jars on plinth
        jar(x,-.28,.14,('saffron','exchange','ember','gold')[i],.85)
    cushion(0,-.68,.14,'exchange',.3)

def exchange_weight_stand():
    frame(1.95,1.9,'darkwood')
    for z in (.5,1.05,1.58):
        B((0,.14,z),(1.95,.5,.07),'wood')
    for r,z in enumerate((.54,1.09,1.62)):             # graduated blank weights
        for i,x in enumerate((-.72,-.36,0,.36,.72)):
            s=.16-r*.03-i*.012
            C((x,.12,z+s*.8),s,s*.72,s*1.6,'brass' if (i+r)%2 else 'gold',7)
            ring((x,.12,z+s*1.75),s*.45,.016,'iron',maj=7)
    B((-.55,-.5,.3),(.85,.55,.6),'exchange')           # saffron crate
    S((-.55,-.5,.64),(.3,.2,.1),'saffron',0)
    B((.6,-.5,.24),(.8,.5,.48),'palewood')
    book(.6,-.5,.48,'exchange',.4,.3,.08)              # blank tally book
    cushion(.05,-.78,.13,'exchangegold',.27)

# ---- lebellia_foundry: Glasswright Opal (5f9294/e8bc78) ----
def foundry_bell_mould_rack():
    frame(2.0,1.95,'darkwood')
    for z in (.55,1.18):
        B((0,.14,z),(2.0,.52,.07),'wood')
    for r,z in enumerate((.59,1.22)):                  # bell moulds, blank castings
        for i,x in enumerate((-.68,0,.68)):
            C((x,.14,z+.24),.26,.13,.48,'stonedark' if (i+r)%2 else 'foundry',8)
            C((x,.14,z+.52),.1,.06,.1,'iron',6)
            ring((x,.14,z+.06),.27,.025,'brass',maj=9)
    for i,x in enumerate((-.45,.45)):                  # finished glass bells on top
        C((x,.2,1.78),.2,.09,.34,'glass' if i else 'foundrygold',8)
        S((x,.2,1.58),(.055,)*3,'brass',0)
    B((0,.2,1.98),(1.7,.08,.08),'darkwood')
    C((-.85,-.52,.24),.28,.21,.48,'foundry',8)         # cullet basket
    for i,(dx,dy) in enumerate(((-.1,0),(.09,.05),(0,-.09))):
        S((-.85+dx,-.52+dy,.5),(.09,.08,.07),'glass',0)
    cushion(.55,-.65,.14,'foundry',.29)

def foundry_polishing_bench():
    bench(2.05,'wood','foundry')
    ring((-.5,.15,1.42),.42,.07,'stone',rot=(math.radians(90),0,0),maj=11,mnr=3)  # polishing wheel
    L((-.98,.15,.9),(-.98,.15,1.42),.04,.036,'iron',5)
    L((-.02,.15,.9),(-.02,.15,1.42),.04,.036,'iron',5)
    L((-1.0,.15,1.42),(0,.15,1.42),.035,.035,'brass',5)
    B((-.5,.12,.93),(.7,.6,.05),'foundry')             # drip tray
    for i,x in enumerate((.35,.68)):                   # polished glass bells
        C((x,-.12,1.08),.17,.08,.3,'glass' if i else 'foundrygold',8)
        S((x,-.12,.92),(.05,)*3,'brass',0)
    jar(.88,.3,.9,'foundry',.85,'gold')                # polishing grit
    book(.15,.32,.9,'foundry',.34,.25,.1)              # blank pattern book
    stool(-.45,-.85,'foundry'); cushion(.55,-.85,.15,'foundrygold',.28)
    lantern(1.22,-.3,.55,.8,'foundrygold','foundry')
    L((1.22,-.3,0),(1.22,-.3,.34),.026,.024,'darkwood',5)

# ---- lebellia_conservatory: Seedkeeper Primrose (75975d/e2c2d0) ----
def conservatory_seed_tray_tower():
    for sx in (-1,1):
        for sy in (-.28,.32): L((sx*.85,sy,0),(sx*.8,sy,1.92),.042,.038,'darkwood',5)
    for r,z in enumerate((.28,.78,1.28,1.78)):         # stacked seed trays
        B((0,.02,z),(1.85,.78,.09),'wood')
        B((0,-.38,z+.07),(1.85,.05,.2),'conservatory')
        for i,x in enumerate((-.66,-.22,.22,.66)):
            S((x,.02,z+.1),(.16,.24,.07),'soil',0)
            S((x,.02,z+.2),(.11,.1,.12),('leaf','petal','leafdeep','petalgold')[(i+r)%4],0)
            L((x,.02,z+.12),(x,.02,z+.2),.014,.011,'leafdeep',4)
    for i,x in enumerate((-.5,.5)):                    # blank seed packets
        B((x,-.42,2.02),(.3,.03,.24),'paper',(math.radians(-12),0,(i-.5)*.2))
    C((-.95,-.55,.2),.24,.17,.4,'conservatory',8)      # spare pot
    S((-.95,-.55,.46),(.15,.14,.13),'petal',0)
    cushion(.6,-.68,.14,'conservatory',.29)

def conservatory_watering_stand():
    bench(1.9,'palewood','conservatory')
    for i,x in enumerate((-.62,0,.62)):                # watering bells (cans)
        C((x,.08,1.1),.21,.15,.4,('conservatory','brass','petal')[i],8)
        L((x-.16,.08,1.02),(x-.42,-.1,1.3),.035,.055,'brass',5)  # spout + rose
        C((x-.45,-.12,1.33),.075,.05,.08,'gold',7,(0,math.radians(50),0))
        ring((x+.05,.08,1.38),.13,.02,'darkwood',rot=(0,math.radians(90),0),maj=8)
    for i,x in enumerate((-.4,.35)):                   # potted seedlings
        C((x,-.3,.99),.11,.08,.18,'emberdeep',7)
        S((x,-.3,1.16),(.1,.09,.11),'leaf' if i else 'petal',0)
    jar(.85,-.28,.9,'conservatorygold',.8)
    B((0,-.05,.45),(1.5,.06,.5),'leafdeep')            # moss mat under bench
    stool(-.4,-.85,'conservatory'); cushion(.55,-.85,.15,'petal',.28)

# ---- lebellia_embassyhall: Interpreter Hazel (8076a6/d9bcdd) ----
def embassy_banner_loom():
    frame(2.05,2.0,'darkwood')
    B((0,.26,1.94),(1.9,.09,.09),'embassy')
    B((0,.26,.42),(1.9,.09,.09),'embassy')
    for i,x in enumerate((-.66,-.22,.22,.66)):         # half-woven banners, blank
        c=('bannerblue','embassy','leaf','saffron')[i]
        B((x,.26,1.32),(.38,.04,1.15),c)
        B((x,.26,.68),(.38,.04,.16),'embassygold')
        C((x,.26,.52),.16,.01,.18,c,4)                 # pointed tail
        for dx in (-.14,0,.14):
            L((x+dx,.26,.44),(x+dx,.26,.6),.008,.008,'cream',4)  # warp threads
    for i,x in enumerate((-.6,-.2,.2,.6)):             # yarn balls in basket
        S((x,-.52,.3),(.13,.12,.12),('bannerblue','embassygold','leaf','saffron')[i],0)
    C((0,-.52,.16),.55,.42,.32,'feather',9)
    cushion(-.85,-.65,.14,'embassy',.28)

def embassy_phrase_tile_desk():
    bench(2.0,'wood','embassy')
    B((0,.3,1.42),(1.8,.08,.95),'darkwood',(math.radians(-14),0,0))  # tile board
    for r in range(3):                                 # blank phrase tiles, no glyphs
        for i in range(5):
            c=('paper','embassygold','bannerblue','leaf','petal')[(i+r)%5]
            B((-.64+i*.32,.22-r*.02,1.68-r*.27),(.26,.04,.2),c,(math.radians(-14),0,0))
    for sx in (-1,1): L((sx*.82,.38,.9),(sx*.82,.38,1.86),.038,.034,'darkwood',5)
    B((-.55,-.22,.93),(.7,.44,.04),'paper')            # blank greeting sheet
    for i,x in enumerate((.3,.52,.74)):                 # spare blank tiles
        B((x,-.24,.95),(.18,.16,.05),('embassy','paper','embassygold')[i],(0,0,(i-1)*.18))
    jar(.88,.28,.9,'embassy',.8,'gold')
    feather(-.85,-.2,.92,.4,'embassygold',.08)
    stool(-.4,-.85,'embassy'); cushion(.55,-.85,.15,'embassygold',.28)

# ---- lebellia_freighthall: Dispatcher Cinnabar (aa7846/edcb7b) ----
def freight_seal_stamp_table():
    bench(2.0,'wood','freight')
    for i,x in enumerate((-.7,-.42,-.14)):             # seal stamps, blank faces
        C((x,-.15,1.0),.11,.13,.2,'brass' if i!=1 else 'gold',7)
        L((x,-.15,1.08),(x,-.15,1.3),.035,.03,'darkwood',5)
        S((x,-.15,1.35),(.065,)*3,'freight',0)
    B((.45,-.12,.94),(.85,.55,.05),'paper')            # blank manifest
    S((.32,-.2,.98),(.12,.11,.03),'emberdeep',0)       # wax seal pools
    S((.62,-.02,.98),(.1,.09,.03),'freightgold',0)
    jar(.88,.3,.9,'emberdeep',.85,'gold')              # wax pot
    for i,(x,z) in enumerate(((-.75,.35),(-.35,.35))): # tied parcels behind
        B((x,.32,.9+z*.0+ .22),(.55,.42,.44),'palewood' if i else 'freight')
        B((x,.1,1.12),(.57,.03,.1),'rope'); B((x,.1,1.12),(.1,.03,.46),'rope')
    stool(-.4,-.85,'freight'); cushion(.55,-.85,.15,'freightgold',.28)
    lantern(1.22,-.3,.55,.8,'freightgold','freight')
    L((1.22,-.3,0),(1.22,-.3,.34),.026,.024,'darkwood',5)

def freight_caravan_tag_board():
    B((0,.3,1.05),(2.0,.12,1.9),'darkwood')            # board back
    B((0,.22,1.05),(1.84,.06,1.72),'freight')
    for sx in (-1,1): B((sx*.95,.12,.5),(.12,.55,1.0),'darkwood')
    B((0,.22,2.04),(2.12,.3,.1),'gold')
    for r in range(3):                                 # rows of blank caravan tags
        z=1.62-r*.5
        L((-.85,.14,z+.16),(.85,.14,z+.16),.012,.012,'rope',4)
        for i in range(5):
            x=-.68+i*.34
            c=('paper','freightgold','leaf','bannerblue','petal')[(i+r)%5]
            B((x,.13,z),(.24,.03,.32),c,(math.radians(6),0,(i-2)*.04))
            ring((x,.13,z+.19),.035,.01,'brass',maj=6)
    C((-.8,-.5,.26),.3,.23,.52,'wood',8)               # rope coil barrel
    ring((-.8,-.5,.55),.24,.045,'rope',maj=9)
    B((.65,-.52,.28),(.85,.55,.56),'freight')          # crate
    B((.65,-.8,.28),(.87,.04,.14),'darkwood')
    cushion(.05,-.78,.13,'freight',.27)

PROPS = [
 ('court_petition_lectern', court_petition_lectern, 'Sloped petition lectern with blank sheet, rolled scrolls and pigeonholes (lebellia_court)'),
 ('court_seal_press', court_seal_press, 'Council seal press with blank die over a blank charter and wax pool (lebellia_court)'),
 ('exchange_saffron_scales', exchange_saffron_scales, 'Brass balance scales: saffron heap against counterweights, spice jars (lebellia_exchangehall)'),
 ('exchange_weight_stand', exchange_weight_stand, 'Tiered stand of graduated blank brass weights over a saffron crate (lebellia_exchangehall)'),
 ('foundry_bell_mould_rack', foundry_bell_mould_rack, 'Bell mould rack with blank castings and finished glass bells (lebellia_foundry)'),
 ('foundry_polishing_bench', foundry_polishing_bench, 'Polishing wheel bench with polished glass bells and grit jar (lebellia_foundry)'),
 ('conservatory_seed_tray_tower', conservatory_seed_tray_tower, 'Four-tier seed tray tower with sprouts and blank seed packets (lebellia_conservatory)'),
 ('conservatory_watering_stand', conservatory_watering_stand, 'Watering bell cans and potted seedlings on a palewood stand (lebellia_conservatory)'),
 ('embassy_banner_loom', embassy_banner_loom, 'Banner loom with four half-woven blank banners and yarn basket (lebellia_embassyhall)'),
 ('embassy_phrase_tile_desk', embassy_phrase_tile_desk, 'Interpreter desk with blank phrase tiles, no glyphs (lebellia_embassyhall)'),
 ('freight_seal_stamp_table', freight_seal_stamp_table, 'Cargo seal stamp table with blank stamps, manifest and parcels (lebellia_freighthall)'),
 ('freight_caravan_tag_board', freight_caravan_tag_board, 'Caravan tag board with rows of blank tags, rope barrel and crate (lebellia_freighthall)'),
]


def clear():
    bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)
    for m in list(bpy.data.meshes): bpy.data.meshes.remove(m)

def finish(name, out, mat_name):
    objs = [o for o in bpy.context.scene.objects if o.type == 'MESH']
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs: o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.object.join(); obj = bpy.context.object
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    me = obj.data
    m = bpy.data.materials.new(mat_name); m.use_nodes = True
    bs = m.node_tree.nodes['Principled BSDF']; bs.inputs['Roughness'].default_value = .9
    v = m.node_tree.nodes.new('ShaderNodeVertexColor'); v.layer_name = 'Col'
    m.node_tree.links.new(v.outputs['Color'], bs.inputs['Base Color'])
    me.materials.clear(); me.materials.append(m)
    for p in me.polygons: p.material_index = 0
    me.color_attributes.active_color = me.color_attributes['Col']
    bm = bmesh.new(); bm.from_mesh(me)
    bmesh.ops.dissolve_degenerate(bm, dist=1e-5, edges=bm.edges); bm.to_mesh(me); bm.free()
    bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.triangulate(bm, faces=bm.faces[:]); bm.to_mesh(me); bm.free()
    me.calc_loop_triangles(); obj.name = name; me.name = name
    mn = [min(v.co[i] for v in me.vertices) for i in range(3)]
    mx = [max(v.co[i] for v in me.vertices) for i in range(3)]
    path = out / (name + '.glb')
    bpy.ops.object.select_all(action='DESELECT'); obj.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(path), export_format='GLB', use_selection=True,
                              export_materials='EXPORT', export_yup=True, export_apply=True)
    return dict(id=name, tris=len(me.loop_triangles), meshes=1, materials=[mat_name],
                size_m=[round(mx[0]-mn[0], 3), round(mx[2]-mn[2], 3), round(mx[1]-mn[1], 3)],
                aabb_min_godot=[round(mn[0], 3), round(mn[2], 3), round(-mx[1], 3)],
                bytes=path.stat().st_size)

all_rows = []
kit, mat = 'lebellia_civic_interiors_b2', 'LebelliaCivicB2Vertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert row['size_m'][1] <= 2.2, ('height', name, row['size_m'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_lebellia_civic_interiors_b2.py',
         tri_budget=TRI_BUDGET, props=rows), indent=2) + '\n')
print('DONE', len(all_rows), 'avg_bytes', sum(r['bytes'] for r in rows)//len(rows),
      'avg_tris', sum(r['tris'] for r in rows)//len(rows), flush=True)

if sheet_path:
    clear(); sheet_path.parent.mkdir(parents=True, exist_ok=True)
    for i, row in enumerate(all_rows):
        bpy.ops.import_scene.gltf(filepath=str(ROOT / 'art/models' / row['kit'] / (row['id'] + '.glb')))
        for ob in bpy.context.selected_objects:
            if ob.parent is None:
                ob.location = ((i % 4) * 4.4 - 6.6, -(i // 4) * 5.6 + 5.6, 0)
    bpy.ops.mesh.primitive_plane_add(size=60, location=(0, 0, -.01))
    pl = bpy.context.object; pm = bpy.data.materials.new('g'); pm.use_nodes = True
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.42, .5, .58, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.7, .8, .88, 1); sc.world = w
    sun = bpy.data.lights.new('s', 'SUN'); sun.energy = 3.5
    so = bpy.data.objects.new('s', sun); so.rotation_euler = (math.radians(50), 0, math.radians(-30))
    sc.collection.objects.link(so)
    cam = bpy.data.cameras.new('c'); cam.type = 'ORTHO'; cam.ortho_scale = 19.5
    co = bpy.data.objects.new('c', cam); co.location = (0, -26, 15)
    co.rotation_euler = (math.radians(62), 0, 0); sc.collection.objects.link(co); sc.camera = co
    sc.render.engine = 'CYCLES'; sc.cycles.samples = 8; sc.cycles.device = 'CPU'
    sc.render.resolution_x = 1900; sc.render.resolution_y = 1425
    sc.render.filepath = str(sheet_path); bpy.ops.render.render(write_still=True)
    print('SHEET', sheet_path, flush=True)
