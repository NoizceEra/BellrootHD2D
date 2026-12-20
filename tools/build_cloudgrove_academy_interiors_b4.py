"""Cloudgrove academy interiors batch 4: 4 area-specific props per
owl academy room (cloudgrove_academy Grand Academy of Wisdom,
cloudgrove_laboratory Lenswright Laboratory, cloudgrove_scriptorium
Windscript Scriptorium), tied to each room's inspect/lore text and
existing furnish code (lecture slate three first-flight accounts +
blank space for the next generation, faculty/dissertation desk,
lenswright alchemy/astrolabe, windscript scrollracks/desks) with an
owl sky/academy palette (lapis, sky glass, kite teal/violet, feather,
gold); placed in-room by scripts/cloudgrove_academy_b4_props.gd in
the same slice. Lean by design (quality ratchet): chunky silhouettes,
low segment counts, ~<650 tris/prop; packs to the
tools/pack_kit_glbs.py format in-script (quantized normals/COLOR_0,
no UVs). Blank charts/cards/pages only (no text/numerals), kite/lens/
windscript/perch identity, weather fixed per region, no player
weather bells.
Run: blender --background --factory-startup --python tools/build_cloudgrove_academy_interiors_b4.py -- [--sheet /abs/sheet.png]
Writes art/models/cloudgrove_academy_interiors_b4/ (+MANIFEST.json). Z up, -Y faces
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
random.seed(12194)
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
           freight='aa7846', freightgold='edcb7b',
           hearth='688d77', hearthgold='efcf8e', guildhall='557f8b',
           guildhallgold='e8d9a8', archive='8b729e', archivegold='e6d3f2',
           lapis='3a5a9a', lapisdeep='24365e', sky='9fdfe8',
           kite='3aa8a0', kitedeep='2a6a7a', violet='8a7ae8',
           owl='8a6a4a', owlpale='e8dcc0', lens='bfe8ff')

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


# ---- cloudgrove_academy: Grand Academy, first-flight slate (lapis) ----
def academy_first_flight_slate():
    frame(1.95, 1.95, 'darkwood')
    B((0,.26,1.12),(1.8,.08,1.5),'lapisdeep')          # lecture slate back
    for i,x in enumerate((-.58,0,.58)):                # three first-flight accounts, blank
        B((x,.2,1.34),(.5,.05,.82),('sky','owlpale','violet')[i])
        B((x,.17,1.34),(.4,.03,.68),'paper')
        feather(x-.14,-.02,.78,.34,'cream',.05)
    B((0,.2,.62),(1.62,.05,.34),'gold')                # blank space, next generation
    B((0,.17,.62),(1.48,.03,.24),'paper')
    B((0,.26,1.95),(1.95,.12,.1),'gold')
    cushion(-.55,-.7,.14,'lapis',.28); cushion(.55,-.7,.14,'kite',.27)

def academy_scholar_perch_stand():
    bench(1.95,'wood','lapis')
    for i,x in enumerate((-.6,0,.6)):                  # tiered owl perches
        L((x,.22,.9),(x,.22,1.5+i*.14),.035,.03,'darkwood',5)
        L((x-.3,.22,1.5+i*.14),(x+.3,.22,1.5+i*.14),.04,.04,'owl',5)
        cushion(x,.18,1.56+i*.14,('kite','violet','gold')[i],.17)
    for i,x in enumerate((-.55,.05,.6)):               # blank lesson cards on bench
        B((x,-.28,.94),(.42,.3,.04),('paper','cream','sky')[i],(math.radians(-14),0,(i-1)*.07))
    feather(-.85,-.35,.9,.42,'cream',.07)
    jar(.85,-.35,.9,'lapis',.85,'gold')
    lantern(.88,-.62,.55,.8,'gold2','lapisdeep')
    L((.88,-.62,0),(.88,-.62,.34),.026,.024,'darkwood',5)

def academy_wind_chart_rack():
    frame(1.95, 1.9, 'darkwood')
    for z in (.45,1.12):
        B((0,.12,z),(1.95,.55,.07),'wood')
    for i,x in enumerate((-.66,-.22,.22,.66)):         # blank wind-chart rolls
        C((x,.05,.78),.09,.09,.62,('cream','paper','sky','owlpale')[i],7)
        ring((x,.05,.78),.095,.014,'kite',maj=8)
    # diamond kite hung over the top shelf, blank sail
    B((-.5,.02,1.62),(.52,.04,.52),'kite',(0,math.radians(45),0))
    B((-.5,-.01,1.62),(.36,.03,.36),'sky',(0,math.radians(45),0))
    L((-.5,-.04,1.32),(-.42,-.1,.98),.012,.01,'rope',4)
    for i,x in enumerate((.25,.62)):                   # brass wind markers
        C((x,.05,1.32),.13,.07,.3,'brass' if i else 'gold',7)
        S((x,.05,1.52),(.06,)*3,'sky',0)
    cushion(.55,-.68,.14,'lapis',.27)

def academy_correspondence_cabinet():
    frame(2.0, 1.95, 'darkwood')
    B((0,.16,1.0),(1.9,.5,1.8),'lapis')                # faculty correspondence cabinet
    for r,z in enumerate((.55,1.05,1.55)):             # blank envelope pigeonholes
        for i,x in enumerate((-.6,0,.6)):
            B((x,-.12,z),(.48,.06,.36),('paper','cream','owlpale')[(i+r)%3])
            S((x,-.17,z),(.055,.03,.055),('gold','kite','violet')[(i+r)%3],0)  # wax seal disc
    B((0,.16,1.95),(2.0,.55,.09),'gold')
    feather(-.65,-.55,.02,.44,'cream',.08)            # dissertation quill, waiting
    book(.55,-.55,.02,'lapisdeep',.45,.32,-.06)        # blank dissertation folio
    cushion(.05,-.72,.14,'violet',.26)

# ---- cloudgrove_laboratory: Lenswright Laboratory (sky glass) ----
def lab_lens_grinding_bench():
    bench(1.95,'wood','kitedeep')
    ring((-.5,-.05,1.06),.3,.045,'brass',rot=(math.radians(90),0,0),maj=10)  # lens in ring
    C((-.5,-.05,1.06),.27,.27,.03,'lens',10,(math.radians(90),0,0))
    L((-.5,.18,.9),(-.5,.1,1.0),.035,.03,'darkwood',5)
    C((.45,.05,1.14),.34,.34,.09,'stonedark',10,(math.radians(90),0,0))      # grinding wheel
    ring((.45,-.02,1.14),.34,.03,'kite',rot=(math.radians(90),0,0),maj=10)
    L((.45,.2,.9),(.45,.12,1.1),.04,.035,'iron',5)
    for i,x in enumerate((-.05,.85)):                  # lens blanks
        C((x,-.35,.96),.13,.13,.035,'lens' if i else 'sky',9)
    jar(-.88,-.35,.9,'kite',.8,'gold')                 # polishing grit
    stool(0,-.95,'kite')

def lab_prism_lens_shelf():
    frame(2.0, 1.9, 'darkwood')
    for z in (.45,1.12):
        B((0,.12,z),(2.0,.55,.07),'wood')
    for r,z in enumerate((.49,1.16)):                  # lens blanks + prisms, no markings
        for i,x in enumerate((-.72,-.36,0,.36,.72)):
            if (i+r)%2:
                C((x,.05,z+.14),.02,.15,.28,('lens','sky','violet','kite','gold2')[(i+r)%5],3)
            else:
                C((x,.05,z+.12),.14,.14,.05,('lens','sky','frost')[(i+r)%3],9,(math.radians(72),0,0))
    C((0,.05,1.66),.2,.13,.28,'kitedeep',8)            # lenswright's cup, top shelf
    lantern(-.7,-.35,.55,.8,'sky','kitedeep')
    L((-.7,-.35,0),(-.7,-.35,.34),.026,.024,'darkwood',5)
    cushion(.6,-.68,.14,'kite',.27)

def lab_kite_calibration_frame():
    frame(1.95, 1.95, 'darkwood')
    B((0,.24,1.18),(.95,.05,.95),'violet',(0,math.radians(45),0))   # test kite sail, blank
    B((0,.2,1.18),(.68,.04,.68),'sky',(0,math.radians(45),0))
    L((0,.16,.55),(0,.16,1.82),.018,.015,'owl',4)     # kite spars
    L((-.62,.16,1.18),(.62,.16,1.18),.018,.015,'owl',4)
    for i,x in enumerate((-.68,.68)):                  # kite-silk spools
        C((x,-.45,.24),.17,.17,.4,('kite','gold')[i],8)
        ring((x,-.45,.24),.175,.018,'cream',maj=8)
        L((x,-.45,.48),(x*.4,.1,.95),.01,.008,'rope',4)
    B((0,.26,1.95),(1.95,.12,.1),'kite')
    cushion(0,-.7,.14,'violet',.27)

def lab_star_lens_cradle():
    frame(1.5, 1.9, 'darkwood')
    ring((0,.05,1.32),.44,.055,'gold',rot=(math.radians(90),0,0),maj=11)  # great star lens
    C((0,.05,1.32),.4,.4,.035,'lens',11,(math.radians(90),0,0))
    for sx in (-1,1):                                  # cradle arms
        L((sx*.55,.18,.35),(sx*.3,.1,.98),.04,.032,'darkwood',5)
    B((0,.12,.34),(1.35,.5,.08),'wood')                # cradle shelf
    for i,x in enumerate((-.42,0,.42)):                # blank star cards below
        B((x,-.18,.62),(.34,.03,.42),('paper','cream','sky')[i],(math.radians(-10),0,(i-1)*.06))
        S((x,-.22,.86),(.04,)*3,'gold',0)
    jar(-.55,-.55,0,'kitedeep',.85,'gold')
    cushion(.5,-.68,.14,'sky',.26)

# ---- cloudgrove_scriptorium: Windscript Scriptorium (violet) ----
def script_windscript_drying_rack():
    frame(1.95, 1.95, 'darkwood')
    for r,z in enumerate((1.62,1.05)):                 # drying rails
        L((-.85,.18,z),(.85,.18,z),.028,.028,'owl',5)
        for i,x in enumerate((-.58,0,.58)):            # blank windscript sheets, feather strokes implied
            B((x,.14,z-.3),(.46,.035,.56),('paper','cream','owlpale')[(i+r)%3],(0,0,(i-1)*.04))
            B((x,.11,z-.3),(.34,.02,.42),('sky','violet','kite')[(i+r)%3],(0,0,(i-1)*.04))
            S((x,.16,z+.02),(.04,)*3,'gold',0)         # hanging peg
    B((0,.26,1.95),(1.95,.12,.1),'violet')
    feather(-.7,-.55,.02,.44,'cream',.07)
    jar(.7,-.55,0,'violet',.9,'gold')                  # windscript ink
    cushion(0,-.72,.14,'violet',.27)

def script_feather_quill_cabinet():
    frame(2.0, 1.95, 'darkwood')
    B((0,.16,1.0),(1.9,.5,1.8),'stardeep')             # quill cabinet body
    for r,z in enumerate((.55,1.05,1.55)):             # blank folio slots
        for i,x in enumerate((-.6,0,.6)):
            B((x,-.12,z),(.48,.06,.36),('paper','cream','violet')[(i+r)%3])
            S((x,-.17,z),(.05,.03,.05),'gold',0)
    for i,x in enumerate((-.62,-.2,.22,.64)):          # feather quills on top rail
        feather(x,-.18,1.76,.30,('cream','sky','owlpale','violet')[i],.05 if i%2 else -.04)
    B((0,.16,1.9),(2.0,.55,.09),'gold')
    cushion(-.55,-.7,.14,'violet',.27); cushion(.55,-.7,.14,'lapis',.26)

def script_blank_folio_press():
    bench(1.95,'wood','stardeep')
    for i in range(3):                                 # stacked blank folios under press
        book(-.45,-.02,.92+i*.07,('violet','lapis','kite')[i],.68,.48,(i-1)*.05)
    for sx in (-1,1):                                  # press posts + beam
        L((-.45+sx*.42,.3,.9),(-.45+sx*.42,.3,1.62),.04,.036,'darkwood',5)
    B((-.45,.3,1.66),(1.0,.14,.12),'owl')
    C((-.45,.3,1.38),.09,.09,.34,'brass',8)            # press screw
    B((-.45,.12,1.18),(.78,.5,.07),'wood')             # press platen
    C((.55,-.05,1.02),.11,.11,.62,'cream',8,(0,math.radians(90),0))  # blank scroll roll
    ring((.55,-.05,1.02),.115,.016,'violet',rot=(0,math.radians(90),0),maj=8)
    jar(.85,-.4,.9,'stardeep',.8,'gold')
    stool(.35,-.95,'violet')

def script_perch_copyist_desk():
    bench(1.95,'wood','violet')
    book(-.35,-.05,.92,'stardeep',.72,.5,.05)          # open blank windscript folio
    feather(.28,-.3,.95,.44,'cream',.07)               # copyist quill
    jar(.62,-.32,.9,'violet',.85,'gold')               # ink
    L((-.8,.25,.9),(-.62,-.08,1.58),.028,.024,'brass',5)  # reading lamp arm (glow only)
    C((-.6,-.12,1.62),.16,.085,.19,'violet',8,(math.radians(35),0,0))
    S((-.6,-.18,1.52),(.085,.075,.085),'glow',0)
    # copyist perch stool: rail instead of a seat, owl-style
    L((-.35,-.95,0),(-.35,-.95,.62),.04,.035,'darkwood',5)
    L((-.68,-.95,.66),(-.02,-.95,.66),.045,.045,'owl',5)
    cushion(-.35,-.95,.72,'violet',.18)
    lantern(.85,-.62,.55,.8,'gold2','stardeep')
    L((.85,-.62,0),(.85,-.62,.34),.026,.024,'darkwood',5)


PROPS = [
 ('academy_first_flight_slate', academy_first_flight_slate, 'Lecture slate of three blank first-flight accounts over a blank next-generation panel (cloudgrove_academy)'),
 ('academy_scholar_perch_stand', academy_scholar_perch_stand, 'Tiered scholar perch stand with blank lesson cards, quill and ink (cloudgrove_academy)'),
 ('academy_wind_chart_rack', academy_wind_chart_rack, 'Rack of blank wind-chart rolls under a hung diamond kite (cloudgrove_academy)'),
 ('academy_correspondence_cabinet', academy_correspondence_cabinet, 'Faculty correspondence pigeonholes with blank envelopes and wax seals (cloudgrove_academy)'),
 ('lab_lens_grinding_bench', lab_lens_grinding_bench, 'Lens grinding bench with ringed lens, grinding wheel and lens blanks (cloudgrove_laboratory)'),
 ('lab_prism_lens_shelf', lab_prism_lens_shelf, 'Shelf of unmarked lens blanks and prisms (cloudgrove_laboratory)'),
 ('lab_kite_calibration_frame', lab_kite_calibration_frame, 'Blank test-kite sail on a calibration frame with kite-silk spools (cloudgrove_laboratory)'),
 ('lab_star_lens_cradle', lab_star_lens_cradle, 'Great star lens cradled over blank star cards (cloudgrove_laboratory)'),
 ('script_windscript_drying_rack', script_windscript_drying_rack, 'Drying rack of blank windscript sheets on hanging rails (cloudgrove_scriptorium)'),
 ('script_feather_quill_cabinet', script_feather_quill_cabinet, 'Quill cabinet of blank folio slots under a feather rail (cloudgrove_scriptorium)'),
 ('script_blank_folio_press', script_blank_folio_press, 'Folio press over stacked blank folios beside a blank scroll roll (cloudgrove_scriptorium)'),
 ('script_perch_copyist_desk', script_perch_copyist_desk, 'Copyist desk with open blank folio, lamp, ink and owl perch stool (cloudgrove_scriptorium)'),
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
kit, mat = 'cloudgrove_academy_interiors_b4', 'CloudgroveAcademyB4Vertex'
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
    dict(kit=kit, generator='tools/build_cloudgrove_academy_interiors_b4.py',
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
    dict(kit=kit, generator='tools/build_cloudgrove_academy_interiors_b4.py',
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
