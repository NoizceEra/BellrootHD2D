"""Fogwood ambient prop kit, wave 1. Procedural low-poly GLBs, no external or AI-generated inputs.

Run (Blender headless):
  blender --background --factory-startup --python tools/build_fogwood_wave1.py -- [out_dir] [--sheet path.png]

Writes <out_dir>/<id>.glb plus MANIFEST.json. Default out_dir: art/models/fogwood_wave1.
Conventions (same as Cloudgrove wave 2): Blender Z up, -Y faces the game camera, pivot at
base centre, metres. Each model is one mesh with ONE vertex-colour material.
Palette from Fogwood anchors: biome ground 3e4766/525a7e fleck c4a8ff, willow bark/leaves
and spirit-lantern stone/glow from tools/build_scenery.py.
"""
import bpy, bmesh, math, json, sys, random
from pathlib import Path
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[1]
args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
sheet_path = None
if "--sheet" in args:
    i = args.index("--sheet"); sheet_path = Path(args[i + 1]); del args[i:i + 2]
OUT = Path(args[0]) if args else ROOT / "art/models/fogwood_wave1"
OUT.mkdir(parents=True, exist_ok=True)
TRI_BUDGET = 1500
random.seed(1712)

PAL = dict(bark='605474', darkbark='463d57', leaf='7a96c4', leaf2='9c84c8', leaf3='6caab2',
           stone='706c8c', darkstone='525a7e', ground='3e4766', glow='bef0ff', glow2='c8ffeb',
           violet='9660dc', fleck='c4a8ff', moss='4f8a72', moss2='3d6e5c', wood='5f4430',
           palewood='8a7a94', cream='e8e2d2', brass='c9a86a', paper='dfe9f2', reed='9db8a8')


def lin(h):
    c = PAL.get(h, h)
    return tuple(((int(c[i:i + 2], 16) / 255) ** 2.2) for i in (0, 2, 4)) + (1.0,)


def paint(o, c):
    me = o.data
    attr = me.color_attributes.get('Col') or me.color_attributes.new(name='Col', type='FLOAT_COLOR', domain='CORNER')
    col = lin(c)
    for d in attr.data:
        d.color = col
    return o


def B(p, s, c, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=1, location=p, rotation=rot)
    o = bpy.context.object; o.scale = s
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return paint(o, c)


def C(p, r1, r2, h, c, n=8, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cone_add(vertices=n, radius1=r1, radius2=r2, depth=h, location=p, rotation=rot)
    return paint(bpy.context.object, c)


def S(p, s, c, detail=1):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=detail, radius=1, location=p)
    o = bpy.context.object; o.scale = s
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return paint(o, c)


def L(a, b, r1, r2, c, n=6):
    a, b = Vector(a), Vector(b); d = b - a
    o = C((a + b) / 2, r1, r2, d.length, c, n)
    o.rotation_euler = d.to_track_quat('Z', 'Y').to_euler()
    return o


def ring(p, r, t, c, rot=(0, 0, 0), maj=12, mnr=4):
    bpy.ops.mesh.primitive_torus_add(location=p, rotation=rot, major_radius=r, minor_radius=t,
                                     major_segments=maj, minor_segments=mnr)
    return paint(bpy.context.object, c)


def poly(verts, c, thick=0.0):
    me = bpy.data.meshes.new('poly'); o = bpy.data.objects.new('poly', me)
    bpy.context.collection.objects.link(o)
    n = len(verts)
    me.from_pydata([tuple(v) for v in verts] + ([(v[0], v[1] + thick, v[2]) for v in verts] if thick else []),
                   [], [tuple(range(n))] + ([tuple(range(2 * n - 1, n - 1, -1))] if thick else []) +
                   ([(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)] if thick else []))
    me.update()
    if not thick:
        bm = bmesh.new(); bm.from_mesh(me)
        bm.faces.ensure_lookup_table(); f = bm.faces[0]; vs = [v.co.copy() for v in f.verts]
        nv = [bm.verts.new(v) for v in reversed(vs)]
        bm.faces.new(nv); bm.to_mesh(me); bm.free()
    return paint(o, c)


def rnd(a, b):
    return random.uniform(a, b)


# ---------------------------------------------------------------- props
def fog_bell_post():
    # crooked trail post with a hanging bell: Wick's lantern-mending trail furniture
    C((0, 0, .07), .26, .2, .14, 'darkstone', 7)
    L((0, 0, .05), (.08, 0, 1.15), .075, .06, 'bark', 7)
    L((.08, 0, 1.15), (-.02, 0, 2.15), .06, .045, 'bark', 7)
    L((-.02, 0, 2.1), (.62, 0, 2.28), .04, .03, 'darkbark', 6)
    L((.05, 0, 1.78), (.5, 0, 2.22), .025, .02, 'darkbark', 5)
    L((.58, 0, 2.26), (.58, 0, 2.02), .012, .012, 'brass', 4)
    C((.58, 0, 1.94), .05, .1, .12, 'brass', 8)
    C((.58, 0, 1.72), .21, .1, .32, 'brass', 10)
    ring((.58, 0, 1.57), .21, .022, 'brass', maj=10, mnr=3)
    S((.58, 0, 1.5), (.05, .05, .06), 'glow', 1)
    # violet ribbon tails
    poly([(.58, -.02, 1.56), (.66, -.02, 1.56), (.64, -.02, 1.18), (.56, -.02, 1.24)], 'violet')
    poly([(.5, .02, 1.56), (.57, .02, 1.56), (.53, .02, 1.26), (.47, .02, 1.3)], 'fleck')
    S((-.18, .14, .1), (.16, .13, .1), 'moss')
    S((.2, -.16, .07), (.13, .11, .07), 'moss2')


def echo_stone():
    # violet echo clue: crystal shards rising from a ring of standing stones
    for i in range(7):
        a = i * math.tau / 7
        x, y = .42 * math.cos(a), .42 * math.sin(a)
        h = .32 + (i % 3) * .1
        B((x, y, h / 2), (.17, .13, h), 'stone' if i % 2 else 'darkstone', (rnd(-.08, .08), rnd(-.08, .08), a))
    C((0, 0, .1), .34, .28, .2, 'darkstone', 8)
    for x, y, h, tilt, col in ((0, 0, .78, .06, 'violet'), (-.16, .08, .5, -.22, 'fleck'),
                               (.17, -.06, .56, .2, 'violet'), (.05, .16, .38, .1, 'fleck')):
        C((x + math.sin(tilt) * h / 2, y, .14 + math.cos(tilt) * h / 2), .11, .005, h, col, 6, (0, tilt, 0))
    S((0, 0, .34), (.09, .09, .11), 'glow', 1)
    for i in range(6):
        a = rnd(0, math.tau)
        S((.55 * math.cos(a), .55 * math.sin(a), .05), (.07, .06, .05), 'moss', 0)


def pale_willow_sapling():
    L((0, 0, 0), (.06, 0, .95), .11, .07, 'bark', 7)
    L((.06, 0, .95), (-.04, 0, 1.55), .07, .04, 'bark', 6)
    for x, z, s in ((-0.55, 1.95, .5), (0.5, 1.85, .45), (0.0, 2.2, .55)):
        L((0, 0, 1.35), (x * .8, 0, z - .15), .04, .02, 'darkbark', 5)
        for _ in range(7):
            p = (x + rnd(-s, s) * .7, rnd(-s, s) * .5, z + rnd(-s, s) * .4)
            r = .2 * rnd(.7, 1.2)
            S(p, (r, r * .9, r * .75), random.choice(['leaf', 'leaf2', 'leaf3']))
    for i in range(20):
        a = i * math.tau / 20
        x, y = .72 * math.cos(a), .5 * math.sin(a)
        drop = rnd(.45, 1.05)
        L((x, y, 2.0), (x * 1.07, y * 1.07, 2.0 - drop), .028, .008, random.choice(['leaf', 'leaf3', 'leaf2']), 4)
        if i % 5 == 0:
            S((x * 1.07, y * 1.07, 1.95 - drop), (.045, .045, .06), 'glow2', 0)
    S((.22, .18, .06), (.18, .14, .07), 'moss')
    S((-.25, -.1, .05), (.14, .12, .06), 'moss2')


def fog_moss_tuft():
    spec = [(0, 0, .34), (.26, .1, .24), (-.24, .12, .22), (.06, -.24, .2), (-.14, -.18, .18),
            (.34, -.14, .15), (-.36, -.02, .14), (.12, .26, .16)]
    for i, (x, y, r) in enumerate(spec):
        S((x, y, r * .68 - .01), (r, r * .92, r * .68), ['moss', 'moss2', 'leaf3'][i % 3])
    for i in range(10):
        a = i * math.tau / 10 + rnd(-.2, .2)
        L((.36 * math.cos(a), .3 * math.sin(a), 0), (.42 * math.cos(a), .36 * math.sin(a), rnd(.16, .3)),
          .018, .004, 'moss2', 4)
    for x, y, z in ((.12, -.06, .3), (-.12, .14, .26), (.24, .16, .24), (-.26, -.08, .2), (.02, .24, .22)):
        S((x, y, z), (.04, .04, .04), 'fleck', 0)
    S((.05, -.02, .36), (.035, .035, .035), 'glow', 0)


def lantern_string_fog():
    for x in (-1.7, 1.7):
        C((x, 0, .07), .24, .18, .14, 'darkstone', 7)
        L((x, 0, .05), (x + (.06 if x < 0 else -.06), 0, 2.5), .06, .045, 'bark', 7)
        S((x + (.06 if x < 0 else -.06), 0, 2.56), (.06, .06, .07), 'brass', 0)
    pts = [Vector((-1.64 + 3.28 * i / 10, 0, 2.46 - .42 * math.sin(math.pi * i / 10))) for i in range(11)]
    for a, b in zip(pts, pts[1:]):
        L(a, b, .01, .01, 'darkbark', 4)
    for k, col in ((1.6, 'paper'), (3.6, 'glow'), (5.0, 'fleck'), (6.4, 'glow'), (8.4, 'paper')):
        i = int(k); top = pts[i].lerp(pts[min(i + 1, 10)], k - i)
        L(top, top + Vector((0, 0, -.14)), .008, .008, 'darkbark', 4)
        c = top + Vector((0, 0, -.34))
        S(c, (.17, .15, .2), col, 1)
        ring(c + Vector((0, 0, .13)), .1, .016, 'brass', maj=8, mnr=3)
        ring(c + Vector((0, 0, -.16)), .09, .014, 'brass', maj=8, mnr=3)
        poly([c + Vector(v) for v in [(-.035, 0, -.18), (.035, 0, -.18), (.03, 0, -.42), (-.03, 0, -.46)]], 'violet')


def hollow_log():
    # fallen trunk lying along X, open hollow facing camera (-Y end cap ring)
    C((0, 0, .42), .42, .36, 2.4, 'bark', 10, (0, math.pi / 2, 0))
    ring((-1.2, 0, .42), .34, .09, 'palewood', rot=(0, math.pi / 2, 0), maj=10, mnr=4)
    C((-1.22, 0, .42), .27, .27, .06, 'darkbark', 10, (0, math.pi / 2, 0))
    ring((1.2, 0, .42), .3, .08, 'palewood', rot=(0, math.pi / 2, 0), maj=10, mnr=4)
    C((1.22, 0, .42), .23, .23, .06, 'palewood', 10, (0, math.pi / 2, 0))
    for x, y, r in ((-0.7, .1, .3), (-0.15, -.05, .36), (0.45, .08, .3), (0.9, -.02, .24)):
        S((x, y, .78), (r, r * .8, .13), 'moss' if x < .4 else 'moss2')
    for x, y in ((-0.95, -.38), (0.75, -.4), (1.05, .3)):
        L((x, y, 0), (x, y, .22), .035, .028, 'cream', 6)
        S((x, y, .26), (.13, .13, .07), 'violet', 1)
        S((x + .04, y - .03, .31), (.03, .03, .02), 'cream', 0)
    L((.55, .3, .55), (1.05, .62, .95), .07, .03, 'bark', 6)
    S((-1.35, .35, .08), (.2, .16, .09), 'moss2')


def root_bench():
    for x in (-.62, .62):
        L((x, -.18, 0), (x, -.1, .48), .09, .07, 'bark', 6)
        L((x, .22, 0), (x, .14, .48), .09, .07, 'bark', 6)
        L((x, -.18, .06), (x + (.28 if x < 0 else -.28), -.3, .02), .05, .02, 'darkbark', 5)
        L((x, .22, .06), (x + (.24 if x < 0 else -.24), .34, .02), .05, .02, 'darkbark', 5)
    B((0, 0, .52), (1.65, .52, .11), 'palewood')
    B((0, 0, .6), (1.5, .42, .07), 'moss')
    for x in (-.45, 0, .45):
        S((x, rnd(-.1, .1), .66), (.16, .13, .05), 'moss2')
    # low root backrest on the far side
    for x in (-.62, .62):
        L((x, .2, .5), (x, .3, 1.02), .05, .04, 'bark', 6)
    L((-.68, .3, 1.0), (.68, .3, 1.04), .045, .045, 'bark', 6)
    for i in range(7):
        x = -.55 + i * .18
        L((x, .3, 1.0), (x + rnd(-.03, .03), .32, rnd(.68, .82)), .02, .008, 'leaf3', 4)
    S((.78, -.28, .07), (.14, .12, .08), 'moss')


def fog_reed_cluster():
    C((0, 0, .05), .4, .34, .1, 'darkstone', 8)
    for i in range(13):
        a = rnd(0, math.tau); d = rnd(.05, .34)
        x, y = d * math.cos(a), d * math.sin(a) * .8
        h = rnd(.75, 1.25); lean = rnd(-.14, .14)
        top = (x + lean, y + rnd(-.06, .06), h)
        L((x, y, .04), top, .022, .01, 'reed' if i % 3 else 'moss', 5)
        if i % 3 == 0:
            C((top[0], top[1], top[2] + .09), .035, .028, .2, 'glow', 6)
        elif i % 3 == 1:
            poly([(x, y, .3), (x + .16, y + .03, .52), (x + .3, y + .05, .34), (x + .1, y, .18)], 'leaf3')
    for x, y in ((.3, .22), (-.32, -.18), (.05, -.34)):
        S((x, y, .07), (.15, .12, .07), 'moss2')


def waymarker_shard():
    B((0, 0, .12), (.72, .55, .18), 'darkstone', (0, 0, .12))
    # tilted broken pillar
    B((-.05, 0, .62), (.4, .3, 1.05), 'stone', (.1, .16, .05))
    B((.02, -.02, 1.18), (.34, .26, .16), 'darkstone', (.24, .3, .2))
    # violet rune band + glow inlay facing camera
    B((-.13, -.17, .86), (.3, .03, .12), 'violet', (.1, .16, .05))
    for dx in (-.1, 0, .1):
        S((-.13 + dx, -.19, .86 + dx * .4), (.028, .02, .028), 'glow', 0)
    B((.48, .18, .2), (.3, .24, .28), 'stone', (.3, .2, .5))
    B((-.52, -.22, .16), (.24, .2, .2), 'darkstone', (.1, -.3, .8))
    S((.3, -.3, .07), (.17, .13, .08), 'moss')
    S((-.4, .28, .06), (.14, .11, .07), 'moss2')
    L((.18, .05, .18), (.34, .12, .5), .03, .015, 'leaf3', 4)
    S((.36, .13, .54), (.05, .05, .05), 'fleck', 0)


def mist_catcher():
    # A-frame net: dew beads collect on crossed cords, jar below
    for sx in (-1, 1):
        L((sx * .72, -.3, 0), (sx * .1, 0, 1.78), .045, .035, 'bark', 6)
        L((sx * .72, .34, 0), (sx * .1, 0, 1.78), .045, .035, 'darkbark', 6)
    L((-.72, -.3, .12), (.72, -.3, .12), .03, .03, 'darkbark', 5)
    L((-.72, .34, .12), (.72, .34, .12), .03, .03, 'darkbark', 5)
    # net cords in the frame plane
    for i in range(6):
        t = i / 5
        z = .3 + t * 1.32; half = .62 - t * .48
        L((-half, .02, z), (half, .02, z), .008, .008, 'cream', 4)
    for i in range(7):
        t = i / 6; x = -.58 + t * 1.16
        L((x, .02, .3), (x * .24, .02, 1.62), .008, .008, 'cream', 4)
    for _ in range(16):
        t = rnd(.05, .95); z = .3 + t * 1.32; half = .62 - t * .48
        S((rnd(-half, half), -.01, z), (.028, .028, .034), 'glow', 0)
    C((0, -.05, .2), .17, .13, .4, 'darkstone', 8)
    ring((0, -.05, .42), .14, .02, 'brass', maj=8, mnr=3)
    S((0, -.05, .44), (.1, .1, .04), 'glow2', 1)
    S((-.8, .1, .07), (.16, .13, .08), 'moss')
    S((.82, -.12, .06), (.14, .11, .07), 'moss2')


PROPS = [
    ('fog_bell_post', fog_bell_post, 'Crooked trail post with hanging brass bell and violet ribbons'),
    ('echo_stone', echo_stone, 'Violet echo crystal shards in a ring of standing stones'),
    ('pale_willow_sapling', pale_willow_sapling, 'Young pale willow with drooping strands and glow buds'),
    ('fog_moss_tuft', fog_moss_tuft, 'Blue-green moss clump with violet flecks'),
    ('lantern_string_fog', lantern_string_fog, 'Two posts with sagging line of paper spirit lanterns'),
    ('hollow_log', hollow_log, 'Fallen hollow trunk with moss and violet mushrooms'),
    ('root_bench', root_bench, 'Root-leg bench with moss cushion and vine backrest'),
    ('fog_reed_cluster', fog_reed_cluster, 'Pale pond-edge reeds with glowing cattail tips'),
    ('waymarker_shard', waymarker_shard, 'Broken tilted stone waymarker with violet rune band'),
    ('mist_catcher', mist_catcher, 'A-frame dew net with collection jar'),
]


def clear():
    bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)
    for m in list(bpy.data.meshes):
        bpy.data.meshes.remove(m)


def shared_material():
    m = bpy.data.materials.new('FogwoodWave1Vertex'); m.use_nodes = True
    bs = m.node_tree.nodes['Principled BSDF']; bs.inputs['Roughness'].default_value = .9
    v = m.node_tree.nodes.new('ShaderNodeVertexColor'); v.layer_name = 'Col'
    m.node_tree.links.new(v.outputs['Color'], bs.inputs['Base Color'])
    return m


def finish(name):
    objs = [o for o in bpy.context.scene.objects if o.type == 'MESH']
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.object.join()
    obj = bpy.context.object
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    me = obj.data
    me.materials.clear(); me.materials.append(shared_material())
    for p in me.polygons:
        p.material_index = 0
    me.color_attributes.active_color = me.color_attributes['Col']
    bm = bmesh.new(); bm.from_mesh(me)
    bmesh.ops.dissolve_degenerate(bm, dist=1e-5, edges=bm.edges)
    bm.to_mesh(me); bm.free()
    bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.triangulate(bm, faces=bm.faces[:]); bm.to_mesh(me); bm.free()
    me.calc_loop_triangles()
    obj.name = name; me.name = name
    mn = [min(v.co[i] for v in me.vertices) for i in range(3)]
    mx = [max(v.co[i] for v in me.vertices) for i in range(3)]
    path = OUT / (name + '.glb')
    bpy.ops.object.select_all(action='DESELECT'); obj.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(path), export_format='GLB', use_selection=True,
                              export_materials='EXPORT', export_yup=True, export_apply=True)
    size = [mx[0] - mn[0], mx[2] - mn[2], mx[1] - mn[1]]
    return dict(id=name, tris=len(me.loop_triangles), meshes=1, materials=[me.materials[0].name],
                size_m=[round(s, 3) for s in size],
                aabb_min_godot=[round(mn[0], 3), round(mn[2], 3), round(-mx[1], 3)],
                bytes=path.stat().st_size), obj


rows = []
for name, fn, desc in PROPS:
    clear(); fn()
    row, _ = finish(name)
    row['description'] = desc
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.02, ('pivot not at base', name, row['aabb_min_godot'])
    rows.append(row)
    print('FOGWOOD', name, row['tris'], row['size_m'], row['bytes'], flush=True)

manifest = dict(kit='fogwood_wave1', generator='tools/build_fogwood_wave1.py',
                tri_budget=TRI_BUDGET, props=rows)
(OUT / 'MANIFEST.json').write_text(json.dumps(manifest, indent=2) + '\n')
print('FOGWOOD_DONE', len(rows), flush=True)

if sheet_path:
    clear()
    sheet_path.parent.mkdir(parents=True, exist_ok=True)
    for i, (name, _, _) in enumerate(PROPS):
        bpy.ops.import_scene.gltf(filepath=str(OUT / (name + '.glb')))
        o = bpy.context.selected_objects
        for ob in o:
            if ob.parent is None:
                ob.location = ((i % 5) * 4.2 - 8.4, -(i // 5) * 4.4 + 2.2, 0)
    bpy.ops.mesh.primitive_plane_add(size=60, location=(0, 0, -.01))
    pl = bpy.context.object; pm = bpy.data.materials.new('g'); pm.diffuse_color = (.24, .28, .4, 1)
    pm.use_nodes = True; pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.16, .19, .3, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True; w.node_tree.nodes['Background'].inputs['Color'].default_value = (.45, .5, .66, 1)
    sc.world = w
    sun = bpy.data.lights.new('s', 'SUN'); sun.energy = 3.5
    so = bpy.data.objects.new('s', sun); so.rotation_euler = (math.radians(50), 0, math.radians(-30)); sc.collection.objects.link(so)
    cam = bpy.data.cameras.new('c'); cam.type = 'ORTHO'; cam.ortho_scale = 24
    co = bpy.data.objects.new('c', cam); co.location = (0, -24, 14); co.rotation_euler = (math.radians(62), 0, 0)
    sc.collection.objects.link(co); sc.camera = co
    sc.render.engine = 'CYCLES'; sc.cycles.samples = 16; sc.cycles.device = 'CPU'
    sc.render.resolution_x = 1600; sc.render.resolution_y = 800
    sc.render.filepath = str(sheet_path); bpy.ops.render.render(write_still=True)
    print('SHEET', sheet_path, flush=True)
