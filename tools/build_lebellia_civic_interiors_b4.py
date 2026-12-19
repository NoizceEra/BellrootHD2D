"""Lebellia civic interiors batch 4: 4 area-specific props per
capital room with zero bespoke GLBs before (lebellia_hearth
Hearthroot Inn, lebellia_guildhall Charter Hall, lebellia_archive
Rootsong Reading Hall), tied to each room's inspect text in
scripts/interiors.gd (guestbook in many hands + safe road home,
charter empty place kept for travelers + invitation not oath,
disputed ledgers) with each room's accent palette; placed
in-room by scripts/lebellia_civic_b4_props.gd in the same slice.
Lean by design (quality ratchet): chunky silhouettes, low segment
counts, ~<650 tris/prop; packs to the tools/pack_kit_glbs.py
format in-script (quantized normals/COLOR_0, no UVs).
Blank labels/charts only (no text/numerals), lantern motif, weather
fixed per region, no player weather bells.
Run: blender --background --factory-startup --python tools/build_lebellia_civic_interiors_b4.py -- [--sheet /abs/sheet.png]
Writes art/models/lebellia_civic_interiors_b4/ (+MANIFEST.json). Z up, -Y faces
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
random.seed(12199)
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
           guildhallgold='e8d9a8', archive='8b729e', archivegold='e6d3f2')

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


# ---- lebellia_hearth: Hearthroot Inn, guestbook + safe road home (688d77) ----
def hearth_guestbook_stand():
    bench(1.95,'wood','hearth')
    B((0,.1,1.02),(.95,.62,.07),'hearth',(math.radians(-18),0,0))  # sloped lectern top
    for sx in (-1,1):  # open guestbook, blank pages, different hands implied
        B((sx*.24,.02,1.1),(.46,.5,.04),'paper',(math.radians(-18),0,sx*.06))
        B((sx*.24,-.01,1.13),(.38,.4,.02),'cream' if sx<0 else 'hearthgold',(math.radians(-18),0,sx*.06))
    feather(.62,-.3,.95,.42,'cream',.07)
    jar(-.68,-.32,.9,'hearth',.85,'gold')              # ink jar
    lantern(.88,-.35,.55,.8,'hearthgold','hearth')
    L((.88,-.35,0),(.88,-.35,.34),.026,.024,'darkwood',5)
    cushion(-.55,-.72,.14,'hearth',.28)

def hearth_road_home_board():
    frame(1.95, 1.95, 'darkwood')
    B((0,.26,1.12),(1.8,.08,1.5),'hearth')             # wish board back
    B((0,.2,1.12),(1.62,.05,1.34),'paper')
    for r in range(3):                                 # blank road-home wish cards
        z = 1.56 - r*.42
        for i,x in enumerate((-.52,0,.52)):
            B((x,.16,z),(.42,.03,.3),('cream','hearthgold','frost')[(i+r)%3],(0,0,(i-1)*.05))
            S((x,.14,z+.17),(.045,)*3,'gold',0)        # card pin
    B((0,.26,1.95),(1.95,.12,.1),'gold')
    for i,x in enumerate((-.55,.55)):                  # small road bells at foot
        C((x,-.5,.2),.16,.08,.3,'gold' if i else 'brass',7)
        S((x,-.5,.04),(.05,)*3,'iron',0)
    cushion(0,-.7,.14,'hearthgold',.28)

def hearth_teacup_shelf():
    frame(2.0, 1.9, 'darkwood')
    for z in (.45,1.12):
        B((0,.12,z),(2.0,.55,.07),'wood')
    for r,z in enumerate((.49,1.16)):                  # teacups for every traveler
        for i,x in enumerate((-.72,-.36,0,.36,.72)):
            C((x,.05,z+.1),.09,.065,.11,('cream','hearth','hearthgold','frost','petal')[(i+r)%5],7)
            C((x,.05,z+.04),.11,.11,.025,'paper',8)    # saucer
    C((-.62,.08,1.62),.2,.14,.3,'hearth',8)            # teapot, top shelf
    L((-.62,.08,1.76),(-.62,.08,1.92),.03,.02,'darkwood',5)
    S((-.4,.08,1.66),(.09,.07,.09),'hearthgold',0)     # teapot spout knob
    jar(.55,.05,1.5,'hearthgold',.9)                   # honey jar
    cushion(.6,-.68,.14,'hearth',.28)

def hearth_pack_rack():
    frame(1.95, 1.95, 'darkwood')
    B((0,.24,1.62),(1.9,.1,.09),'hearth')              # peg rail
    for i,x in enumerate((-.62,0,.62)):                # traveler packs hung up
        S((x,.05,1.05),(.3,.24,.42),('ember','bannerblue','hearth')[(i)%3],0)
        B((x,-.16,1.18),(.4,.05,.3),'cream' if i%2 else 'hearthgold')  # pack flap
        ring((x,.18,1.56),.07,.015,'rope',rot=(math.radians(90),0,0),maj=7)
    for i,x in enumerate((-.45,.45)):                  # road boots below
        B((x,-.35,.16),(.24,.5,.3),'darkwood')
        B((x,-.5,.3),(.24,.2,.34),'feather')
    cushion(0,-.7,.14,'hearth',.27)

# ---- lebellia_guildhall: Charter Hall, empty place kept (557f8b) ----
def guild_empty_place_table():
    bench(1.95,'wood','guildhall')
    B((0,-.02,.95),(1.5,.7,.05),'paper')               # charter cloth
    C((-.45,-.05,1.02),.2,.2,.04,'frost',9)            # empty place plate
    C((-.45,-.05,1.05),.13,.13,.03,'guildhallgold',9)
    C((-.05,-.05,1.06),.07,.05,.14,'glass',7)          # waiting cup
    C((.5,-.05,1.0),.06,.06,.55,'cream',7,(0,math.radians(90),0))  # blank charter roll
    ring((.5,-.05,1.0),.065,.014,'gold',rot=(0,math.radians(90),0),maj=8)
    stool(-.45,-.95,'guildhall')                       # chair pulled out, waiting
    lantern(.85,-.35,.55,.8,'guildhallgold','guildhall')
    L((.85,-.35,0),(.85,-.35,.34),.026,.024,'darkwood',5)

def guild_invitation_board():
    frame(1.95, 1.95, 'darkwood')
    B((0,.26,1.12),(1.8,.08,1.5),'guildhall')          # invitation board
    B((0,.2,1.12),(1.62,.05,1.34),'paper')
    for r in range(3):                                 # blank invitation cards
        z = 1.56 - r*.42
        B((-.35,.16,z),(.95,.03,.3),'cream' if r%2 else 'guildhallgold')
        ring((.5,.15,z),.11,.018,'gold',rot=(math.radians(90),0,0),maj=8)  # open ring, no oath
    B((0,.26,1.95),(1.95,.12,.1),'gold')
    feather(-.68,-.5,.02,.44,'cream',.08)
    jar(.68,-.5,0,'guildhall',.9,'gold')
    cushion(0,-.7,.14,'guildhall',.28)

def guild_expedition_shelf():
    frame(2.0, 1.9, 'darkwood')
    for z in (.45,1.12):
        B((0,.12,z),(2.0,.55,.07),'wood')
    for i,x in enumerate((-.66,-.22,.22,.66)):         # blank chart rolls
        C((x,.05,.78),.09,.09,.62,('cream','paper','guildhallgold','frost')[i],7)
        ring((x,.05,.78),.095,.014,'guildhall',maj=8)
    for i,x in enumerate((-.6,0,.6)):                  # brass route markers
        C((x,.05,1.32),.13,.07,.3,'brass' if i%2 else 'gold',7)
        S((x,.05,1.52),(.06,)*3,'guildhallgold',0)
    ring((.62,-.3,1.32),.16,.025,'brass',rot=(math.radians(90),0,0),maj=9)  # compass ring
    cushion(-.6,-.68,.14,'guildhallgold',.28)

def guild_dispatch_cabinet():
    frame(2.0, 1.95, 'darkwood')
    B((0,.16,1.0),(1.9,.5,1.8),'guildhall')            # cabinet body
    for r,z in enumerate((.55,1.05,1.55)):             # blank dispatch folio slots
        for i,x in enumerate((-.6,0,.6)):
            B((x,-.12,z),(.48,.06,.36),('paper','cream','guildhallgold')[(i+r)%3])
            S((x,-.17,z),(.05,.03,.05),'gold',0)       # slot pull
    B((0,.16,1.95),(2.0,.55,.09),'gold')
    book(-.6,-.55,.02,'guildhall',.45,.32,.06)         # blank dispatch book
    cushion(.6,-.7,.14,'guildhall',.28)

# ---- lebellia_archive: Rootsong Reading Hall, disputed ledgers (8b729e) ----
def archive_disputed_ledger_shelf():
    frame(1.95, 1.95, 'darkwood')
    for z in (.45,1.12):
        B((0,.12,z),(1.95,.55,.07),'wood')
    for r,z in enumerate((.49,1.16)):                  # ledgers facing off, two claims
        for i,x in enumerate((-.72,-.36,0,.36,.72)):
            c = ('archive','archivegold','bannerblue','emberdeep','leafdeep')[(i+r*2)%5]
            B((x,.08,z+.24),(.26,.4,.46),c,(0,0,(i-2)*.04))
            B((x,-.14,z+.24),(.18,.03,.3),'paper')     # blank spine label
    B((0,-.2,.95),(.3,.03,.2),'frost',(math.radians(-12),0,0))  # blank dispute tag
    cushion(-.55,-.7,.14,'archive',.28); cushion(.55,-.7,.14,'archivegold',.27)

def archive_reading_lamp_desk():
    bench(1.95,'wood','archive')
    book(-.4,-.02,.92,'archive',.7,.5,.05)             # open disputed ledger, blank
    book(.45,-.02,.92,'archivegold',.6,.44,-.07)       # the other account
    L((.78,.25,.9),(.62,-.1,1.62),.028,.024,'brass',5) # reading lamp arm (glow only)
    C((.6,-.14,1.66),.17,.09,.2,'archivegold',8,(math.radians(35),0,0))
    S((.6,-.2,1.56),(.09,.08,.09),'glow',0)
    ring((-.05,-.35,1.0),.14,.02,'brass',rot=(math.radians(90),0,0),maj=9)  # magnifier
    feather(-.82,-.35,.95,.4,'cream',.06)
    stool(0,-.95,'archive')

def archive_scroll_cradle():
    frame(1.5, 1.85, 'darkwood')
    for z in (.4,1.0,1.55):
        B((0,.1,z),(1.5,.5,.07),'wood')
    for r,z in enumerate((.44,1.04,1.59)):             # cradled blank scrolls
        for i,x in enumerate((-.42,0,.42)):
            C((x,.02,z+.14),.1,.1,.55,('cream','paper','archivegold')[(i+r)%3],7,(0,math.radians(90),0))
            ring((x,.02,z+.14),.105,.014,'archive',rot=(0,math.radians(90),0),maj=8)
    cushion(0,-.68,.14,'archive',.27)

def archive_quiet_bell_stand():
    frame(1.5, 1.9, 'darkwood')
    B((0,.2,1.72),(1.45,.12,.1),'archive')             # stand crossbar
    L((0,.2,1.7),(0,.05,1.42),.02,.018,'rope',4)
    C((0,.02,1.18),.3,.15,.5,'archivegold',9)          # muffled reading bell
    S((0,.02,.9),(.07,)*3,'archive',0)
    B((0,.02,.62),(.62,.5,.1),'archive')               # cushion pad under bell
    cushion(0,-.05,.68,'archivegold',.3)
    for i,x in enumerate((-.45,.45)):                  # blank quiet cards
        B((x,-.3,.95),(.34,.03,.44),'paper',(math.radians(-10),0,(i-.5)*.1))
    jar(-.55,-.5,0,'archive',.85,'gold')
    cushion(.5,-.68,.14,'archive',.26)


PROPS = [
 ('hearth_guestbook_stand', hearth_guestbook_stand, 'Guestbook lectern with blank pages, quill and ink (lebellia_hearth)'),
 ('hearth_road_home_board', hearth_road_home_board, 'Road-home wish board of blank cards over small road bells (lebellia_hearth)'),
 ('hearth_teacup_shelf', hearth_teacup_shelf, 'Shelf of teacups and saucers under a teapot and honey jar (lebellia_hearth)'),
 ('hearth_pack_rack', hearth_pack_rack, 'Traveler pack rack with hung packs and road boots (lebellia_hearth)'),
 ('guild_empty_place_table', guild_empty_place_table, 'Charter table keeping one empty place, chair pulled out waiting (lebellia_guildhall)'),
 ('guild_invitation_board', guild_invitation_board, 'Invitation board of blank cards with open gold rings, invitation not oath (lebellia_guildhall)'),
 ('guild_expedition_shelf', guild_expedition_shelf, 'Expedition shelf of blank chart rolls, brass route markers, compass ring (lebellia_guildhall)'),
 ('guild_dispatch_cabinet', guild_dispatch_cabinet, 'Dispatch cabinet of blank folio slots with gold pulls (lebellia_guildhall)'),
 ('archive_disputed_ledger_shelf', archive_disputed_ledger_shelf, 'Disputed ledgers facing off in two claims, blank spine labels (lebellia_archive)'),
 ('archive_reading_lamp_desk', archive_reading_lamp_desk, 'Reading desk with both blank accounts, lamp and magnifier (lebellia_archive)'),
 ('archive_scroll_cradle', archive_scroll_cradle, 'Cradle of blank scrolls tied with archive bands (lebellia_archive)'),
 ('archive_quiet_bell_stand', archive_quiet_bell_stand, 'Muffled quiet bell over a cushion pad, blank quiet cards (lebellia_archive)'),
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
kit, mat = 'lebellia_civic_interiors_b4', 'LebelliaCivicB4Vertex'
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
    dict(kit=kit, generator='tools/build_lebellia_civic_interiors_b4.py',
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
    dict(kit=kit, generator='tools/build_lebellia_civic_interiors_b4.py',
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
