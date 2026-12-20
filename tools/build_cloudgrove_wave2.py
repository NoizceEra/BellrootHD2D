"""Cloudgrove ambient prop kit, wave 2. Procedural low-poly GLBs, no external or AI-generated inputs.

Run (Blender 4.x headless):
  blender --background --factory-startup --python tools/build_cloudgrove_wave2.py -- [out_dir] [--sheet path.png]

Writes <out_dir>/<id>.glb plus MANIFEST.json. Default out_dir: art/models/cloudgrove_wave2.
Conventions: Blender Z up, -Y faces the game camera, pivot at base centre, metres.
Each model is one mesh with ONE vertex-colour material (same convention as the
Cloudgrove environment kit). Palette matches the existing Cloudgrove builders.
"""
import bpy, bmesh, math, json, sys
from pathlib import Path
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[1]
args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
sheet_path = None
if "--sheet" in args:
    i = args.index("--sheet"); sheet_path = Path(args[i + 1]); del args[i:i + 2]
OUT = Path(args[0]) if args else ROOT / "art/models/cloudgrove_wave2"
OUT.mkdir(parents=True, exist_ok=True)
TRI_BUDGET = 1500

PAL = dict(cream='e3dfcd', lapis='426c9f', brass='d8b66d', indigo='374d78', crystal='91cce0',
           plum='725b86', wood='8a6444', darkwood='5f4430', rope='c9ab7a', moss='7fae6a',
           moss2='5f9060', rose='d98a8a', sun='f0cf7a', sage='9bbf9a', clay='b8704f', white='f4f1e6')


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
    """Flat cloth/flag polygon (single face, or a thin slab if thick>0)."""
    me = bpy.data.meshes.new('poly'); o = bpy.data.objects.new('poly', me)
    bpy.context.collection.objects.link(o)
    n = len(verts)
    me.from_pydata([tuple(v) for v in verts] + ([(v[0], v[1] + thick, v[2]) for v in verts] if thick else []),
                   [], [tuple(range(n))] + ([tuple(range(2 * n - 1, n - 1, -1))] if thick else []) +
                   ([(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)] if thick else []))
    me.update()
    # double-sided cloth: add reversed copy when flat
    if not thick:
        bm = bmesh.new(); bm.from_mesh(me)
        bm.faces.ensure_lookup_table(); f = bm.faces[0]; vs = [v.co.copy() for v in f.verts]
        nv = [bm.verts.new(v) for v in reversed(vs)]
        bm.faces.new(nv); bm.to_mesh(me); bm.free()
    return paint(o, c)


def pole(x, y, h, r=.06, c='wood', base=True):
    if base:
        C((x, y, .06), r * 2.2, r * 1.8, .12, 'cream', 8)
    return L((x, y, .1), (x, y, h), r, r * .8, c)


# ---------------------------------------------------------------- props
def wind_chime_cluster():
    pole(0, 0, 2.5, .055)
    L((0, 0, 2.45), (.55, 0, 2.45), .035, .03, 'wood')
    C((.55, 0, 2.38), .20, .07, .10, 'brass', 8)
    for i in range(6):
        t = i * math.tau / 6; x = .55 + .13 * math.cos(t); y = .13 * math.sin(t)
        h = .38 + (i % 3) * .10
        L((x, y, 2.33), (x, y, 2.33 - .08), .008, .008, 'cream', 4)
        C((x, y, 2.28 - h / 2), .028, .028, h, ['crystal', 'brass'][i % 2], 6)
    S((.55, 0, 2.15), (.07, .07, .09), 'plum')
    L((.55, 0, 2.33), (.55, 0, 2.15), .008, .008, 'cream', 4)
    L((0, 0, 2.28), (.40, 0, 2.45), .03, .025, 'wood')  # brace


def kite_pole():
    pole(0, 0, 3.4, .05)
    C((0, 0, 3.45), .06, .02, .10, 'brass', 6)
    L((0, 0, 3.3), (.9, -.15, 3.9), .008, .008, 'rope', 4)
    c = Vector((.9, -.15, 3.9))
    poly([c + Vector(v) for v in [(0, 0, .42), (.27, 0, .06), (0, 0, -.40), (-.27, 0, .06)]], 'rose')
    poly([c + Vector(v) for v in [(0, .003, .42), (0, .003, -.40), (.0, .003, .0)]], 'sun')
    L(c + Vector((0, 0, .42)), c + Vector((0, 0, -.40)), .012, .012, 'darkwood', 4)
    L(c + Vector((.27, 0, .06)), c + Vector((-.27, 0, .06)), .012, .012, 'darkwood', 4)
    prev = c + Vector((0, 0, -.40))
    for i, col in enumerate(['lapis', 'sun', 'rose', 'lapis']):
        nxt = prev + Vector((.04 * (1 if i % 2 else -1), .02, -.2))
        L(prev, nxt, .006, .006, 'rope', 4)
        poly([nxt + Vector(v) for v in [(-.05, 0, .03), (.05, 0, .03), (0, 0, -.06)]], col)
        prev = nxt


def laundry_line():
    for x in (-1.5, 1.5):
        pole(x, 0, 2.2, .055)
    pts = [Vector((-1.5 + 3 * i / 8, 0, 2.12 - .30 * math.sin(math.pi * i / 8))) for i in range(9)]
    for a, b in zip(pts, pts[1:]):
        L(a, b, .01, .01, 'rope', 4)
    cloths = [(1, 'white', .42, .62), (2.1, 'lapis', .5, .8), (3.4, 'rose', .36, .5), (4.6, 'cream', .46, .7),
              (5.8, 'sun', .34, .46), (7, 'sage', .44, .66)]
    for k, col, w, h in cloths:
        i = int(k); fr = k - i
        top = pts[i].lerp(pts[min(i + 1, 8)], fr)
        sag = math.sin(k * 1.7) * .02
        poly([top + Vector(v) for v in [(-w / 2, 0, 0), (w / 2, 0, 0), (w / 2 + sag, 0, -h), (-w / 2 - sag, 0, -h)]], col)


def hanging_planter():
    pole(0, 0, 2.2, .055)
    L((0, 0, 2.15), (.55, 0, 2.15), .04, .035, 'wood')
    L((0, 0, 1.95), (.40, 0, 2.15), .03, .025, 'wood')
    for dx, dy in ((.07, 0), (-.07, 0), (0, .07), (0, -.07)):
        L((.55, 0, 2.1), (.55 + dx, dy, 1.78), .006, .006, 'rope', 4)
    C((.55, 0, 1.68), .12, .16, .22, 'clay', 8)
    ring((.55, 0, 1.79), .16, .018, 'brass', maj=8, mnr=3)
    S((.55, 0, 1.84), (.17, .17, .10), 'moss')
    S((.62, .05, 1.90), (.09, .09, .08), 'moss2')
    S((.48, -.05, 1.89), (.08, .08, .08), 'moss')
    for i, (dx, dy, ln) in enumerate([(.1, .08, .42), (-.09, .1, .30), (.04, -.12, .5)]):
        L((.55 + dx, dy, 1.78), (.55 + dx * 1.3, dy * 1.2, 1.78 - ln), .018, .008, 'moss2', 4)
        S((.55 + dx * 1.3, dy * 1.2, 1.78 - ln), (.04, .04, .05), 'rose')


def bunting_string():
    for x in (-2.0, 2.0):
        pole(x, 0, 2.9, .06)
        S((x, 0, 2.97), (.07, .07, .09), 'brass')
    pts = [Vector((-2 + 4 * i / 10, 0, 2.82 - .5 * math.sin(math.pi * i / 10))) for i in range(11)]
    for a, b in zip(pts, pts[1:]):
        L(a, b, .011, .011, 'rope', 4)
    cols = ['lapis', 'rose', 'sun', 'cream', 'plum', 'sage']
    for i in range(10):
        m = pts[i].lerp(pts[i + 1], .5)
        poly([m + Vector(v) for v in [(-.15, 0, 0), (.15, 0, 0), (0, 0, -.30)]], cols[i % 6])


def rope_crate_stack():
    B((-.25, 0, .21), (.62, .55, .42), 'wood'); B((-.25, 0, .21), (.66, .59, .05), 'darkwood')
    B((.40, .05, .18), (.5, .5, .36), 'darkwood'); B((.40, .05, .18), (.54, .54, .05), 'wood')
    B((-.12, 0, .63), (.5, .46, .40), 'wood', (0, 0, .25)); B((-.12, 0, .63), (.54, .50, .05), 'darkwood', (0, 0, .25))
    for i in range(3):
        ring((.20, -.55, .05 + i * .075), .17 - i * .015, .045, 'rope', maj=10, mnr=5)
    ring((.20, -.55, .27), .09, .035, 'rope', maj=8, mnr=4)
    L((.28, -.45, .08), (.45, -.2, .06), .02, .02, 'rope', 5)
    C((-.65, -.45, .20), .16, .16, .40, 'clay', 8)
    ring((-.65, -.45, .40), .13, .025, 'darkwood', maj=8, mnr=3)


def signpost():
    pole(0, 0, 2.4, .07)
    S((0, 0, 2.48), (.1, .1, .12), 'brass')
    for z, ang, col, w in ((2.12, .08, 'cream', .85), (1.74, -.10, 'lapis', .78), (1.36, .05, 'plum', .7)):
        sgn = 1 if col != 'lapis' else -1
        B((sgn * w / 2, -.08, z), (w, .05, .26), col, (0, 0, ang * sgn))
        C((sgn * (w + .08), -.08, z), .13, .02, .1, col, 3, rot=(0, math.pi / 2 * sgn, 0))
        for k in range(2):
            B((sgn * (w * .25 + k * .22), -.11, z), (.10, .01, .035), 'brass')
        S((sgn * .05, -.12, z), (.03, .03, .03), 'brass', 0)


def cloud_moss_tuft():
    spec = [(0, 0, .14, .30), (.22, .08, .11, .22), (-.2, .1, .10, .20), (.05, -.2, .09, .18), (-.12, -.15, .08, .16),
            (.28, -.12, .07, .13), (-.3, -.02, .06, .12)]
    for i, (x, y, _z, r) in enumerate(spec):
        S((x, y, r * .72 - .01), (r, r * .95, r * .72), ['moss', 'moss2', 'sage'][i % 3])
    for i in range(8):
        t = i * math.tau / 8
        L((.3 * math.cos(t), .3 * math.sin(t), .0), (.34 * math.cos(t), .34 * math.sin(t), .2 + (i % 3) * .06), .02, .004, 'moss2', 4)
    for x, y in ((.1, -.05), (-.1, .12), (.2, .15)):
        S((x, y, .33), (.035, .035, .035), 'white', 0)


def market_awning():
    for x in (-1.2, 1.2):
        pole(x, .5, 2.45, .06)
        L((x, -.5, .1), (x, -.5, 1.95), .05, .045, 'wood')
        C((x, -.5, .06), .12, .10, .12, 'cream', 8)
    stripes = ['lapis', 'cream'] * 3
    for i, col in enumerate(stripes):
        x0 = -1.35 + i * .45
        poly([(x0, .6, 2.5), (x0 + .45, .6, 2.5), (x0 + .45, -.62, 1.98), (x0, -.62, 1.98)], col, 0.0)
        poly([(x0, -.62, 1.98), (x0 + .45, -.62, 1.98), (x0 + .225, -.62, 1.84)], col)
    B((0, -.15, .55), (2.1, .6, .12), 'wood'); B((0, -.15, .30), (1.9, .5, .56), 'darkwood')
    for i, (x, col) in enumerate(((-.6, 'rose'), (-.1, 'sun'), (.45, 'sage'))):
        C((x, -.18, .70), .14, .12, .12, 'clay', 8); S((x, -.18, .80), (.13, .13, .08), col)
    B((.8, -.1, .67), (.3, .25, .12), 'cream')


def bell_lantern():
    # Warm palette: dark wood post and arms read against the pale cloud rim; an amber glow, larger than the
    # first version, gives the lantern a warm focal point at the game camera distance.
    pole(0, 0, 2.2, .06, 'darkwood')
    L((0, 0, 2.15), (.5, 0, 2.15), .04, .035, 'darkwood')
    L((0, 0, 1.9), (.4, 0, 2.12), .03, .025, 'darkwood')
    L((.5, 0, 2.12), (.5, 0, 1.92), .01, .01, 'brass', 4)
    C((.5, 0, 1.82), .02, .09, .14, 'brass', 8)
    C((.5, 0, 1.62), .20, .09, .26, 'brass', 10)
    S((.5, 0, 1.62), (.15, .15, .19), 'ffa940')
    ring((.5, 0, 1.49), .20, .02, 'brass', maj=10, mnr=3)
    S((.5, 0, 1.45), (.045, .045, .05), 'cream')
    L((.5, 0, 1.45), (.5, 0, 1.30), .006, .006, 'rope', 4)
    B((.5, 0, 1.25), (.05, .02, .1), 'plum')


PROPS = [
    ('wind_chime_cluster', wind_chime_cluster, 'Pole-mounted brass-and-crystal wind chimes'),
    ('kite_pole', kite_pole, 'Pole with a kite on a line and ribbon tail'),
    ('laundry_line', laundry_line, 'Two posts, sagging rope, six hanging cloths'),
    ('hanging_planter', hanging_planter, 'Bracket post with hanging planter and trailing vines'),
    ('bunting_string', bunting_string, 'Two poles carrying a swag of triangular bunting'),
    ('rope_crate_stack', rope_crate_stack, 'Crate stack, rope coil and a clay jar'),
    ('signpost', signpost, 'Directional signpost with three boards'),
    ('cloud_moss_tuft', cloud_moss_tuft, 'Ground tuft of cloud-moss with tiny blooms'),
    ('market_awning', market_awning, 'Striped awning stall with a counter and goods'),
    ('bell_lantern', bell_lantern, 'Bracket post with a bell-shaped glowing lantern'),
]


def clear():
    bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)
    for m in list(bpy.data.meshes):
        bpy.data.meshes.remove(m)


def shared_material():
    m = bpy.data.materials.new('CloudgroveWave2Vertex'); m.use_nodes = True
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
    # drop zero-area faces so the smoke's no-degenerate check is honest
    bm = bmesh.new(); bm.from_mesh(me)
    bmesh.ops.dissolve_degenerate(bm, dist=1e-5, edges=bm.edges)
    bm.to_mesh(me); bm.free()
    # triangulate for an honest tri count
    bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.triangulate(bm, faces=bm.faces[:]); bm.to_mesh(me); bm.free()
    me.calc_loop_triangles()
    obj.name = name; me.name = name
    mn = [min(v.co[i] for v in me.vertices) for i in range(3)]
    mx = [max(v.co[i] for v in me.vertices) for i in range(3)]
    path = OUT / (name + '.glb')
    bpy.ops.object.select_all(action='DESELECT'); obj.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(path), export_format='GLB', use_selection=True,
                              export_materials='EXPORT', export_yup=True, export_apply=True)
    # Godot axes: x=x, y=blender z (up), z=-blender y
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
    print('WAVE2', name, row['tris'], row['size_m'], row['bytes'], flush=True)

manifest = dict(kit='cloudgrove_wave2', generator='tools/build_cloudgrove_wave2.py',
                tri_budget=TRI_BUDGET, props=rows)
(OUT / 'MANIFEST.json').write_text(json.dumps(manifest, indent=2) + '\n')
print('WAVE2_DONE', len(rows), flush=True)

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
    pl = bpy.context.object; pm = bpy.data.materials.new('g'); pm.diffuse_color = (.3, .4, .3, 1)
    pm.use_nodes = True; pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.22, .32, .2, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True; w.node_tree.nodes['Background'].inputs['Color'].default_value = (.6, .72, .85, 1)
    sc.world = w
    sun = bpy.data.lights.new('s', 'SUN'); sun.energy = 3.5
    so = bpy.data.objects.new('s', sun); so.rotation_euler = (math.radians(50), 0, math.radians(-30)); sc.collection.objects.link(so)
    cam = bpy.data.cameras.new('c'); cam.type = 'ORTHO'; cam.ortho_scale = 24
    co = bpy.data.objects.new('c', cam); co.location = (0, -24, 14); co.rotation_euler = (math.radians(62), 0, 0)
    sc.collection.objects.link(co); sc.camera = co
    sc.render.engine = 'BLENDER_WORKBENCH'
    sc.display.shading.light = 'STUDIO'; sc.display.shading.color_type = 'VERTEX'
    sc.render.resolution_x = 1600; sc.render.resolution_y = 800
    sc.render.filepath = str(sheet_path); bpy.ops.render.render(write_still=True)
    print('SHEET', sheet_path, flush=True)
