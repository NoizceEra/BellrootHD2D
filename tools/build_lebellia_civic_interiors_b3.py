"""Lebellia civic interiors batch 3: 2 more area-specific props per
capital civic room (court/exchangehall/foundry/conservatory/
embassyhall/freighthall), tied to each room's keeper/inspect text
in scripts/interiors.gd (Alderwick blank line + longest-waiting,
Cassia honest measures, Opal three-material bell, Primrose
gardener-named trays, Hazel guest customs, Cinnabar maker-named
cargo) with each room's accent palette; placed in-room by
scripts/lebellia_civic_b3_props.gd in the same slice, south wall
flanking the entry. Distinct from batch 2 keeper-trade props.
Lean by design (quality ratchet): chunky silhouettes, low segment
counts, ~<650 tris/prop; packs to the tools/pack_kit_glbs.py
format in-script (quantized normals/COLOR_0, no UVs).
Blank labels/charts only (no text/numerals), lantern motif, weather
fixed per region, no player weather bells.
Run: blender --background --factory-startup --python tools/build_lebellia_civic_interiors_b3.py -- [--sheet /abs/sheet.png]
Writes art/models/lebellia_civic_interiors_b3/ (+MANIFEST.json). Z up, -Y faces
game camera, pivot base centre, metres, interior scale (<=2.2m tall),
one mesh + ONE vertex-colour material (COLOR_0 only).
"""
import bpy, bmesh, math, json, sys, random, struct
from pathlib import Path
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[1]
args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
sheet_path = None
if "--sheet" in args:
    i = args.index("--sheet"); sheet_path = Path(args[i + 1])
TRI_BUDGET = 1500
random.seed(12188)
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


# ---- lebellia_court: Alderwick, longest-waiting first (916b52/efca85) ----
def court_blank_line_board():
    frame(1.95, 1.95, 'darkwood')
    B((0,.26,1.12),(1.8,.08,1.5),'court')              # ledger board back
    B((0,.2,1.12),(1.62,.05,1.34),'paper')             # blank ledger face
    for r in range(4):                                 # petition rows, blank
        z = 1.62 - r*.3
        B((-.32,.16,z),(.95,.03,.13),'cream' if r % 2 else 'courtgold')
        S((.48,.16,z),(.07,.03,.07),'emberdeep' if r % 2 else 'court',0)
    B((-.32,.16,.42),(.95,.03,.13),'frost')            # reserved blank line
    ring((.48,.15,.42),.075,.016,'gold',rot=(math.radians(90),0,0),maj=8)
    B((0,.26,1.95),(1.95,.12,.1),'gold')
    jar(-.72,-.5,0,'court',.9,'gold')                  # ink jar at foot
    feather(.68,-.48,.02,.44,'cream',.08)
    cushion(0,-.68,.14,'court',.29)

def court_waiting_bench():
    bench(2.05,'wood','court')
    B((0,.34,1.28),(2.0,.09,.62),'court')              # high bench back
    for sx in (-1,1): L((sx*.92,.34,.9),(sx*.92,.34,1.6),.04,.036,'darkwood',5)
    B((0,.34,1.62),(2.05,.11,.09),'gold')
    for i,x in enumerate((-.62,0,.62)):                # waiting cushions
        cushion(x,-.02,.96,('courtgold','court','cream')[i],.3)
    for i,x in enumerate((-.45,.45)):                  # blank petition rolls
        C((x,-.3,.95),.055,.055,.5,'paper',7,(0,math.radians(90),0))
        ring((x,-.3,.95),.06,.013,'court',rot=(0,math.radians(90),0),maj=8)
    lantern(1.18,-.35,.55,.8,'courtgold','court')
    L((1.18,-.35,0),(1.18,-.35,.34),.026,.024,'darkwood',5)
    cushion(-.6,-.72,.14,'court',.28)

# ---- lebellia_exchangehall: Factor Cassia, honest measures (b88b55/ead2a3) ----
def exchange_honest_measure_board():
    frame(1.95, 1.95, 'darkwood')
    B((0,.26,1.1),(1.8,.08,1.55),'exchange')           # posted-weights board
    B((0,.2,1.1),(1.62,.05,1.4),'paper')
    for r in range(3):                                 # blank measure rows
        z = 1.56 - r*.42
        B((-.3,.16,z),(1.0,.03,.16),'cream' if r % 2 else 'exchangegold')
        C((.52,.14,z),.11,.085,.17,'brass' if r % 2 else 'gold',7)  # check weight
        ring((.52,.14,z+.13),.05,.014,'iron',maj=7)
    B((0,.26,1.95),(1.95,.12,.1),'gold')
    for i,x in enumerate((-.6,0,.6)):                  # stallholder jars
        jar(x,-.52,0,('saffron','exchange','ember')[i],.85)
    cushion(.72,-.68,.14,'exchange',.27)

def exchange_saffron_sack_rack():
    frame(2.0, 1.9, 'darkwood')
    for z in (.42,1.12):
        B((0,.12,z),(2.0,.55,.07),'wood')
    for r,z in enumerate((.46,1.16)):                  # tied saffron sacks
        for i,x in enumerate((-.66,0,.66)):
            S((x,.1,z+.26),(.27,.24,.3),('palewood','exchange','cream')[(i+r)%3],0)
            C((x,.1,z+.56),.09,.13,.14,'rope',6)       # tied neck
            S((x,.1,z+.5),(.16,.14,.05),'saffron',0)   # spice spill at neck
    B((-.55,-.52,.26),(.9,.55,.52),'exchange')         # open crate
    S((-.55,-.52,.56),(.32,.2,.1),'saffron',0)
    book(.62,-.5,.02,'exchange',.42,.3,.08)            # blank tally book
    cushion(.62,-.72,.13,'exchangegold',.27)

# ---- lebellia_foundry: Glasswright Opal, three materials (5f9294/e8bc78) ----
def foundry_three_material_shelf():
    frame(2.0, 1.95, 'darkwood')
    for z in (.5,1.18):
        B((0,.14,z),(2.0,.52,.07),'wood')
    for i,x in enumerate((-.66,0,.66)):                # same bell, 3 materials
        c = ('glass','brass','foundrygold')[i]
        C((x,.14,1.48),.24,.11,.44,c,8)
        S((x,.14,1.24),(.06,)*3,'iron',0)
        B((x,-.16,1.28),(.34,.03,.16),'paper')         # blank pattern card
    for i,x in enumerate((-.66,0,.66)):                # material ingots below
        B((x,.14,.68),(.42,.34,.24),('glassdeep','brass','foundry')[i],(0,0,(i-1)*.12))
    B((0,.2,1.98),(1.8,.08,.08),'darkwood')
    lantern(-1.15,-.35,.55,.8,'foundrygold','foundry')
    L((-1.15,-.35,0),(-1.15,-.35,.34),.026,.024,'darkwood',5)
    cushion(.55,-.65,.14,'foundry',.29)

def foundry_cooling_rack():
    for sx in (-1,1):
        for sy in (-.3,.3): L((sx*.88,sy,0),(sx*.82,sy,1.72),.042,.038,'iron',5)
    for r,z in enumerate((.45,1.05,1.62)):             # slatted cooling tiers
        for i in range(4):
            B((0,-.3+i*.2,z),(1.85,.11,.05),'stonedark' if r % 2 else 'foundry')
    for i,x in enumerate((-.62,0,.62)):                # bells cooling, warm glow
        C((x,.02,1.86),.19,.09,.32,('ember','foundrygold','glass')[i],8)
        S((x,.02,1.68),(.05,)*3,'brass',0)
    for i,x in enumerate((-.45,.45)):                  # cooler bells mid tier
        C((x,.02,1.26),.17,.08,.3,'glass' if i else 'foundry',8)
    C((-.8,-.58,.22),.27,.2,.44,'foundry',8)           # quench bucket
    C((-.8,-.58,.46),.24,.24,.04,'glassdeep',8)
    cushion(.6,-.68,.14,'foundrygold',.28)

# ---- lebellia_conservatory: Seedkeeper Primrose, gardener trays (75975d/e2c2d0) ----
def conservatory_gardener_tray_shelf():
    for sx in (-1,1): L((sx*1.0,.28,0),(sx*1.0,.28,1.9),.045,.04,'darkwood',5)
    L((-1.08,.28,1.93),(1.08,.28,1.93),.038,.038,'darkwood',5)
    for z in (.42,1.08,1.7):
        B((0,.12,z),(2.0,.55,.07),'palewood')
    for r,z in enumerate((.46,1.12,1.74)):             # trays named for gardeners
        for i,x in enumerate((-.66,0,.66)):
            B((x,.1,z+.1),(.52,.42,.16),'conservatory' if (i+r) % 2 else 'wood')
            B((x,.1,z+.19),(.44,.34,.03),'soil')
            S((x-.1,.1,z+.3),(.1,.09,.12),('leaf','petal','petalgold')[(i+r)%3],0)
            B((x+.16,-.14,z+.24),(.16,.03,.2),'paper',(math.radians(-14),0,0))  # blank name tag
    cushion(-.6,-.68,.14,'conservatory',.29); cushion(.6,-.68,.14,'petal',.27)

def conservatory_misting_stand():
    bench(1.95,'palewood','conservatory')
    for i,x in enumerate((-.6,.05)):                   # misting bells (sprayers)
        C((x,.1,1.08),.19,.14,.38,'conservatory' if i else 'brass',8)
        L((x,.1,1.26),(x+.3,-.18,1.52),.03,.045,'brass',5)  # mist wand
        C((x+.34,-.2,1.55),.09,.05,.09,'gold',7,(math.radians(55),0,0))
        ring((x-.12,.1,1.34),.11,.018,'darkwood',rot=(0,math.radians(90),0),maj=8)
        S((x+.42,-.26,1.62),(.13,.1,.1),'mist',0)      # mist puff
    for i,x in enumerate((.55,.82)):                   # seedling pots
        C((x,-.28,.99),.11,.08,.18,'emberdeep',7)
        S((x,-.28,1.16),(.1,.09,.11),'petal' if i else 'leaf',0)
    jar(-.88,-.28,.9,'conservatorygold',.8)
    B((0,-.05,.45),(1.5,.06,.5),'leafdeep')            # moss mat under bench
    stool(-.4,-.85,'conservatory'); cushion(.55,-.85,.15,'petal',.28)

# ---- lebellia_embassyhall: Interpreter Hazel, guests keep customs (8076a6/d9bcdd) ----
def embassy_customs_screen():
    for sx in (-1,1): L((sx*1.0,.3,0),(sx*1.0,.3,1.98),.045,.04,'darkwood',5)
    for i,x in enumerate((-.66,0,.66)):                # three guest panels
        c = ('bannerblue','embassy','leaf')[i]
        B((x,.3,1.05),(.6,.06,1.7),c)
        B((x,.26,1.62),(.44,.04,.34),'embassygold')    # blank crest field
        B((x,.26,.55),(.44,.04,.5),'paper')            # blank customs card
        C((x,.3,1.98),.09,.02,.16,'gold',6)            # finial
    B((0,.3,.14),(2.05,.1,.16),'darkwood')
    for i,x in enumerate((-.5,.5)):                    # guest cushions
        cushion(x,-.55,.15,('embassy','embassygold')[i],.3)
    jar(0,-.55,0,'embassy',.85,'gold')                 # greeting jar

def embassy_banner_pole_rack():
    frame(2.0, 1.9, 'darkwood')
    B((0,.16,.5),(2.0,.5,.08),'wood')                  # rack shelf
    B((0,.16,1.5),(2.0,.14,.08),'embassy')             # pole rest bar
    for i,x in enumerate((-.75,-.38,0,.38,.75)):       # visiting banner poles
        c = ('bannerblue','saffron','leaf','embassy','petal')[i]
        L((x,-.05,.54),(x,.22,1.92),.026,.022,'darkwood',5)
        B((x+.13,.18,1.62),(.24,.03,.42),c)            # small blank banner
        S((x,.22,1.96),(.05,)*3,'gold',0)
        C((x,-.08,.66),.11,.09,.24,'brass',7)          # pole socket cup
    C((-.7,-.55,.24),.3,.23,.48,'feather',8)           # rolled banner basket
    for i,dx in enumerate((-.12,.02,.14)):
        C((-.7+dx,-.55,.62),.055,.055,.5,('bannerblue','leaf','saffron')[i],6,(math.radians(14),0,dx))
    cushion(.6,-.68,.14,'embassy',.29)

# ---- lebellia_freighthall: Dispatcher Cinnabar, makers named (aa7846/edcb7b) ----
def freight_maker_basket_rack():
    frame(2.0, 1.9, 'darkwood')
    for z in (.42,1.12):
        B((0,.12,z),(2.0,.55,.07),'wood')
    for r,z in enumerate((.46,1.16)):                  # seed baskets, maker tags
        for i,x in enumerate((-.66,0,.66)):
            C((x,.1,z+.24),.27,.2,.42,('freight','palewood','feather')[(i+r)%3],7)
            S((x,.1,z+.48),(.19,.17,.08),('saffron','leaf','cream')[(i+r)%3],0)
            B((x,-.2,z+.3),(.2,.03,.24),'paper',(math.radians(10),0,0))  # blank maker tag
    B((.6,-.55,.26),(.85,.52,.52),'freight')           # woven cloth crate
    B((.6,-.55,.56),(.7,.42,.1),'bannerblue')
    cushion(-.6,-.7,.14,'freightgold',.28)

def freight_lampglass_crate_stack():
    for r,(x,z,w) in enumerate(((-.48,.3,1.05),(.52,.3,.95),(-.2,.88,1.15),(.35,1.42,.9))):
        B((x,.08,z),(w,.62,.56),'freight' if r % 2 else 'palewood')  # crates
        B((x,-.24,z),(w+.02,.04,.13),'darkwood')       # crate band
        for dx in (-.24,.24):                          # lamp glass panes, blank
            B((x+dx*w,-.26,z+.08),(.3,.03,.34),'glass' if (r % 2) else 'frost')
    lantern(1.12,-.4,.55,.85,'freightgold','freight')  # finished lamp
    L((1.12,-.4,0),(1.12,-.4,.34),.026,.024,'darkwood',5)
    C((-.85,-.58,.22),.26,.19,.44,'wood',8)            # straw packing barrel
    S((-.85,-.58,.47),(.18,.16,.09),'petalgold',0)
    cushion(.35,-.72,.13,'freight',.27)

PROPS = [
 ('court_blank_line_board', court_blank_line_board, 'Public petition ledger board with the reserved blank line ringed in gold (lebellia_court)'),
 ('court_waiting_bench', court_waiting_bench, 'Waiting bench with cushions and blank petition rolls, longest-waiting first (lebellia_court)'),
 ('exchange_honest_measure_board', exchange_honest_measure_board, 'Posted-weights board with blank measure rows and check weights (lebellia_exchangehall)'),
 ('exchange_saffron_sack_rack', exchange_saffron_sack_rack, 'Tiered rack of tied saffron sacks over an open crate (lebellia_exchangehall)'),
 ('foundry_three_material_shelf', foundry_three_material_shelf, 'Same bell shape in glass, brass and goldglass with blank pattern cards (lebellia_foundry)'),
 ('foundry_cooling_rack', foundry_cooling_rack, 'Slatted cooling rack of warm glass bells over a quench bucket (lebellia_foundry)'),
 ('conservatory_gardener_tray_shelf', conservatory_gardener_tray_shelf, 'Seed trays with blank gardener name tags on a palewood shelf (lebellia_conservatory)'),
 ('conservatory_misting_stand', conservatory_misting_stand, 'Misting bell sprayers with mist puffs and seedling pots (lebellia_conservatory)'),
 ('embassy_customs_screen', embassy_customs_screen, 'Three-panel guest customs screen with blank crest fields and cards (lebellia_embassyhall)'),
 ('embassy_banner_pole_rack', embassy_banner_pole_rack, 'Rack of visiting banner poles with small blank banners (lebellia_embassyhall)'),
 ('freight_maker_basket_rack', freight_maker_basket_rack, 'Seed baskets with blank maker tags over a woven cloth crate (lebellia_freighthall)'),
 ('freight_lampglass_crate_stack', freight_lampglass_crate_stack, 'Stacked lamp-glass crates with blank panes and a finished lamp (lebellia_freighthall)'),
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
kit, mat = 'lebellia_civic_interiors_b3', 'LebelliaCivicB3Vertex'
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
    dict(kit=kit, generator='tools/build_lebellia_civic_interiors_b3.py',
         tri_budget=TRI_BUDGET, props=rows), indent=2) + '\n')
print('DONE', len(all_rows), 'avg_bytes', sum(r['bytes'] for r in rows)//len(rows),
      'avg_tris', sum(r['tris'] for r in rows)//len(rows), flush=True)

# Pack to tools/pack_kit_glbs.py format (quantized int8 normals,
# ubyte COLOR_0, no UVs) so reruns stay lean without gltfpack.
def pack_glb(path):
    d = path.read_bytes()
    clen, = struct.unpack_from('<I', d, 12)
    g = json.loads(d[20:20+clen])
    blen, = struct.unpack_from('<I', d, 20+clen)
    buf = d[28+clen:28+clen+blen]
    prim = g['meshes'][0]['primitives'][0]
    def acc(name):
        a = g['accessors'][prim['attributes'][name]] if name != 'indices' else g['accessors'][prim['indices']]
        bv = g['bufferViews'][a['bufferView']]
        off = bv.get('byteOffset', 0) + a.get('byteOffset', 0)
        return a, buf[off:off+bv['byteLength']]
    pa, pos = acc('POSITION'); na, nrm = acc('NORMAL')
    ca, col = acc('COLOR_0'); ia, idx = acc('indices')
    n = pa['count']
    nf = struct.unpack('<%df' % (n*3), nrm[:n*12])
    nq = bytearray()
    for i in range(n):
        for v in nf[i*3:i*3+3]:
            nq.append(max(-127, min(127, round(v*127))) & 0xff)
        nq.append(0)
    cf = struct.unpack('<%df' % (n*3), col[:n*12])
    cq = bytearray()
    for i in range(n):
        for v in cf[i*3:i*3+3]:
            cq.append(max(0, min(255, round(v*255))))
        cq.append(255)
    parts = [(pos[:n*12], 34962, 12), (bytes(nq), 34962, 4),
             (bytes(cq), 34962, 4), (idx, 34963, None)]
    newbuf = bytearray(); views = []
    for data, target, stride in parts:
        view = {'buffer': 0, 'byteOffset': len(newbuf),
                'byteLength': len(data), 'target': target}
        if stride: view['byteStride'] = stride
        views.append(view); newbuf += data
        while len(newbuf) % 4: newbuf.append(0)
    g['bufferViews'] = views
    g['accessors'] = [
        {'bufferView': 0, 'byteOffset': 0, 'componentType': 5126,
         'count': n, 'type': 'VEC3', 'min': pa['min'], 'max': pa['max']},
        {'bufferView': 1, 'byteOffset': 0, 'componentType': 5120,
         'count': n, 'type': 'VEC3', 'normalized': True},
        {'bufferView': 2, 'byteOffset': 0, 'componentType': 5121,
         'count': n, 'type': 'VEC4', 'normalized': True},
        {'bufferView': 3, 'byteOffset': 0, 'componentType': ia['componentType'],
         'count': ia['count'], 'type': 'SCALAR'}]
    prim['attributes'] = {'POSITION': 0, 'NORMAL': 1, 'COLOR_0': 2}
    prim['indices'] = 3
    g['buffers'] = [{'byteLength': len(newbuf)}]
    js = json.dumps(g, separators=(',', ':')).encode()
    js += b' ' * ((4 - len(js) % 4) % 4)
    path.write_bytes(struct.pack('<III', 0x46546C67, 2,
                     12+8+len(js)+8+len(newbuf))
                     + struct.pack('<II', len(js), 0x4E4F534A) + js
                     + struct.pack('<II', len(newbuf), 0x004E4942)
                     + bytes(newbuf))
    return path.stat().st_size

for row in rows:
    row['bytes'] = pack_glb(out / (row['id'] + '.glb'))
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_lebellia_civic_interiors_b3.py',
         tri_budget=TRI_BUDGET, props=rows), indent=2) + '\n')
print('PACKED avg_bytes', sum(r['bytes'] for r in rows)//len(rows), flush=True)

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
