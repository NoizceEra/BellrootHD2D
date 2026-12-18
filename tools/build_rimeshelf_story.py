"""Rimeshelf story kit. Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_rimeshelf_story.py -- [--sheet /abs/sheet.png]
Writes art/models/rimeshelf_story/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE vertex-colour material.
Lore: Rimeshelf is snow country where sounds stay in the ice; Frozen Peal guardian shrine,
Hoarwen's marker, frost bells, snow cairns, ice-preserved sound. No asset settles an open
mystery (why sounds keep, who made the Bell); Chorlings are never caged.
Palette: silver-blue snow, ice 9cd0f0 / glow 8ad8ff, pale stone, frost-violet accents.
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
random.seed(1207)
PAL = dict(snow='eaf4ff', snow2='cfe2f6', shadow='a9c4e4', ice='9cd0f0', glow='8ad8ff',
           deepice='4a90c8', stone='c7d3de', stone2='9fb2c4', darkstone='7186a0',
           pine='2e6b6b', pine2='3f8a80', trunk='5a4636', wood='7a5a3d', darkwood='4e3a2a',
           violet='a98ae0', violet2='8a6fd0', brass='c9a86a', silver='d8e8f4',
           warm='ffd98a', reed='b8a888')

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

def C(p, r1, r2, h, c, n=8, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cone_add(vertices=n, radius1=r1, radius2=r2, depth=h, location=p, rotation=rot)
    return paint(bpy.context.object, c)

def S(p, s, c, detail=0):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=detail, radius=1, location=p)
    o = bpy.context.object; o.scale = s
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return paint(o, c)

def L(a, b, r1, r2, c, n=6):
    a, b = Vector(a), Vector(b); d = b - a
    o = C((a+b)/2, r1, r2, d.length, c, n)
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
    me.from_pydata([tuple(v) for v in verts] + ([(v[0], v[1]+thick, v[2]) for v in verts] if thick else []),
                   [], [tuple(range(n))] + ([tuple(range(2*n-1, n-1, -1))] if thick else []) +
                   ([(i, (i+1) % n, n+(i+1) % n, n+i) for i in range(n)] if thick else []))
    me.update()
    if not thick:
        bm = bmesh.new(); bm.from_mesh(me); bm.faces.ensure_lookup_table()
        vs = [v.co.copy() for v in bm.faces[0].verts]
        nv = [bm.verts.new(v) for v in reversed(vs)]; bm.faces.new(nv)
        bm.to_mesh(me); bm.free()
    return paint(o, c)

def rnd(a, b): return random.uniform(a, b)

def bell(cx, cy, top, r, h, col='silver'):
    C((cx, cy, top-h*0.18), r*0.45, r*0.3, h*0.36, col, 8)
    C((cx, cy, top-h*0.62), r, r*0.45, h*0.62, col, 10)
    ring((cx, cy, top-h*0.93), r*0.98, r*0.1, col, maj=10, mnr=3)
    S((cx, cy, top-h*1.02), (r*0.24,)*3, 'darkstone')

def icicles(cx, cy, z, spread, count, col='ice'):
    for i in range(count):
        x = cx + (i/(count-1)-0.5)*spread if count > 1 else cx
        ln = rnd(0.14, 0.3)
        C((x, cy+rnd(-.03, .03), z-ln/2), 0.004, 0.032, ln, col, 5)

def snowcap(p, s):
    S(p, s, 'snow', 1)

# ---------------- Rimeshelf story kit ----------------
def frozen_peal_shrine():
    # Frozen Peal guardian: a great local bell kept in ice, sound held not silenced
    C((0, 0, .12), .95, .8, .24, 'darkstone', 8); C((0, 0, .32), .7, .58, .18, 'stone2', 8)
    snowcap((0, 0, .43), (.62, .55, .07))
    for x in (-0.62, 0.62):
        C((x, .08, 1.25), .17, .12, 1.85, 'ice', 7)          # ice pillars
        C((x, .08, 2.24), .2, .05, .28, 'glow', 7)           # pillar tips
        S((x, -.12, .5), (.2, .16, .18), 'stone', 1)
    L((-0.78, .05, 2.12), (0.78, .05, 2.12), .07, .07, 'darkwood', 7)
    snowcap((0, .05, 2.22), (.8, .16, .08))
    icicles(0, -.02, 2.08, 1.3, 7)
    bell(0, 0, 2.08, .44, .82, 'brass')
    # ice shell hugging the bell skirt: preserved peal, glow showing through cracks
    C((0, 0, 1.3), .52, .4, .3, 'ice', 10)
    for i in range(6):
        a = i*math.tau/6 + .3
        L((.46*math.cos(a), .46*math.sin(a), 1.18), (.3*math.cos(a), .3*math.sin(a), 1.58), .018, .01, 'glow', 4)
    icicles(0, -.42, 1.16, .7, 5, 'glow')
    for i in range(5):  # offering sound-shards at the foot
        a = -0.9 + i*0.45
        C((0.8*math.sin(a), -0.62*math.cos(a), .24), .08, .005, .4, 'violet' if i % 2 else 'glow', 5, (0.15, 0, 0))
    snowcap((-0.85, .45, .1), (.3, .24, .12)); snowcap((0.9, -.35, .09), (.26, .2, .1))

def frost_bell_post():
    C((0, 0, .1), .38, .3, .2, 'stone2', 8)
    for i in range(5):
        a = i*math.tau/5; S((.34*math.cos(a), .34*math.sin(a), .12), (.14, .12, .1), 'stone', 1)
    L((0, 0, .1), (0.06, 0, 2.05), .065, .05, 'darkwood', 7)
    L((0.05, 0, 1.98), (0.72, 0, 2.18), .04, .03, 'darkwood', 6)
    L((0.05, 0, 1.86), (-0.5, 0, 2.02), .035, .028, 'darkwood', 6)
    snowcap((0.35, 0, 2.16), (.42, .1, .06)); snowcap((-0.25, 0, 2.02), (.3, .09, .05))
    bell(0.72, 0, 2.14, .2, .4, 'silver'); bell(-0.5, 0, 1.98, .15, .3, 'brass')
    bell(0.28, -.05, 2.02, .11, .24, 'violet')
    for x, z in ((0.72, 1.78), (-0.5, 1.72), (0.28, 1.82)):
        snowcap((x, 0, z+.34), (.13, .12, .05)); icicles(x, -.14, z, .18, 3)
    snowcap((0, -.35, .08), (.3, .2, .1))

def snow_cairn():
    # trail cairn: stacked pale stones, snow on every shoulder, violet ribbon
    tiers = [(.52, .27), (.44, .58), (.36, .86), (.28, 1.1), (.2, 1.31), (.13, 1.48)]
    for i, (r, z) in enumerate(tiers):
        S((rnd(-.04, .04), rnd(-.03, .03), z), (r, r*.85, r*.52), 'darkstone' if i % 2 else 'stone2', 1)
        snowcap((0, -.05, z+r*.45), (r*.8, r*.65, r*.13))
    C((0, 0, 1.72), .1, .01, .3, 'glow', 6)  # marker shard on top
    poly([(0.1, -.18, 1.42), (0.52, -.2, 1.3), (0.5, -.2, 1.12), (0.12, -.18, 1.24)], 'violet')
    poly([(-0.08, -.2, 1.4), (-0.4, -.22, 1.22), (-0.36, -.22, 1.08), (-0.06, -.2, 1.22)], 'violet2')
    for i in range(6):
        a = i*math.tau/6 + .4
        S((.62*math.cos(a), .55*math.sin(a), .08), (.15, .12, .09), 'snow2', 1)

def ice_sound_shard():
    # a sound kept in ice: tall shard cluster, glow core, still rings on the snow
    for rr, col in ((0.85, 'shadow'), (0.62, 'ice'), (0.4, 'glow')):
        ring((0, 0, .04), rr, .035, col, maj=16, mnr=4)
    snowcap((0, 0, .07), (.34, .3, .08))
    C((0, 0, .85), .3, .01, 1.7, 'ice', 7)
    C((0.02, -.1, .62), .16, .01, 1.15, 'glow', 6, (0.08, 0, 0))  # bright heart
    for x, y, h, lean in ((-0.42, .15, .95, -.22), (0.45, .1, .8, .25), (-0.25, -.3, .55, -.15), (0.3, -.32, .65, .18)):
        C((x, y, h/2), .17, .008, h, 'ice' if x < 0 else 'snow2', 6, (0, lean, 0))
    for i in range(7):  # frozen note-beads spiralling the shard
        a = i*0.9; z = .35 + i*.17
        S((.3*math.cos(a), .3*math.sin(a), z), (.045,)*3, 'violet' if i % 2 else 'glow')
    snowcap((-0.7, .45, .08), (.24, .18, .09)); snowcap((0.75, -.4, .07), (.2, .16, .08))

def hoarwen_marker():
    # Hoarwen's road marker: carved stone, bell glyph, warm niche light, violet scarf
    B((0, 0, .1), (1.0, .7, .2), 'darkstone')
    B((0, .05, .95), (.72, .34, 1.55), 'stone', (0, 0, 0.03))
    C((0, .05, 1.82), .42, .05, .3, 'stone2', 4, (0, 0, math.pi/4))
    snowcap((0, .02, 1.9), (.4, .3, .12))
    ring((0, -.15, 1.32), .2, .035, 'glow', rot=(math.pi/2, 0, 0), maj=14, mnr=4)  # bell glyph ring
    bell(0, -.18, 1.44, .11, .22, 'silver')
    for i in range(3):  # carved road lines under the glyph
        B((0, -.14, .92-i*.16), (.44-i*.09, .03, .05), 'deepice')
    # lantern niche at the foot, lit warm against the snow
    B((-0.55, -.3, .32), (.34, .3, .5), 'stone2')
    S((-0.55, -.42, .34), (.1, .07, .13), 'warm', 1)
    snowcap((-0.55, -.3, .62), (.22, .2, .07))
    # violet scarf draped over the shoulder, left by a traveller
    poly([(0.32, -.16, 1.18), (0.64, -.18, 1.08), (0.6, -.18, .58), (0.36, -.16, .68)], 'violet')
    poly([(0.3, -.17, 1.2), (0.02, -.18, 1.26), (0.04, -.18, 1.08), (0.32, -.16, 1.02)], 'violet2')
    icicles(0, -.16, 1.74, .5, 4)
    snowcap((0.65, .3, .09), (.28, .22, .11)); snowcap((-0.8, -.35, .08), (.24, .18, .09))

def frozen_pool_rim():
    C((0, 0, .07), 1.05, 1.0, .14, 'ice', 14)
    C((0, 0, .15), .88, .84, .05, 'glow', 14)
    # cracks: pale-dark lines radiating, sound of the pool kept underfoot
    for i in range(6):
        a = i*math.tau/6 + .35
        L((.12*math.cos(a), .12*math.sin(a), .19), (.78*math.cos(a), .78*math.sin(a), .19), .02, .008, 'deepice', 4)
        a2 = a + .5
        L((.45*math.cos(a), .45*math.sin(a), .19), (.7*math.cos(a2), .7*math.sin(a2), .19), .012, .006, 'snow', 4)
    for _ in range(9):  # trapped bubbles
        a = rnd(0, math.tau); rr = rnd(.15, .72)
        S((rr*math.cos(a), rr*math.sin(a), .18), (.05, .05, .025), 'snow')
    for i in range(10):  # rim stones with snow shoulders
        a = i*math.tau/10 + .2; x, y = 1.12*math.cos(a), 1.12*math.sin(a)
        S((x, y, .14), (.24, .2, .16), 'stone' if i % 2 else 'stone2', 1)
        snowcap((x, y-.03, .3), (.19, .15, .07))
    for x, y in ((-0.95, -0.55), (1.0, 0.5), (0.75, -0.8)):  # frozen reeds
        for k in range(3):
            L((x+k*.07-.07, y, .1), (x+k*.1-.1, y-.03, rnd(.55, .8)), .016, .006, 'reed', 4)
            S((x+k*.1-.1, y-.03, .72), (.035, .035, .07), 'violet')

def rime_pine_sapling():
    L((0, 0, 0), (0.04, 0, .55), .09, .065, 'trunk', 7)
    tiers = [(.78, .78), (.6, 1.22), (.42, 1.62), (.24, 1.98)]
    for i, (r, z) in enumerate(tiers):
        C((0.02*i, 0, z), r, r*.25, .62, 'pine' if i % 2 else 'pine2', 9)
        C((0.02*i, -.04, z+.2), r*.78, r*.3, .2, 'snow', 9)  # snow shelf on each tier
    C((0.08, 0, 2.32), .12, .01, .34, 'glow', 6)  # frost tip
    for _ in range(10):  # rime beads / violet berries
        a = rnd(0, math.tau); tier = random.choice(tiers)
        rr = tier[0]*rnd(.55, .9)
        S((rr*math.cos(a), rr*math.sin(a), tier[1]-rnd(.05, .25)), (.045,)*3,
          'violet' if random.random() < .4 else 'glow')
    snowcap((0, 0, .12), (.55, .48, .13))
    S((0.62, -0.4, .1), (.18, .14, .11), 'stone', 1); snowcap((0.62, -0.42, .2), (.15, .12, .06))

def snowdrift_mound():
    S((0, 0, .36), (1.05, .8, .38), 'snow', 1)
    S((-0.65, .25, .24), (.6, .5, .26), 'snow2', 1)
    S((0.7, -.2, .27), (.62, .52, .29), 'snow', 1)
    S((0.15, .45, .4), (.55, .42, .28), 'snow2', 1)
    S((-0.3, -.5, .16), (.5, .36, .18), 'shadow', 1)  # blue shadow fold
    # half-buried little bell, still keeping its note
    bell(0.62, -0.88, .46, .19, .36, 'brass')
    snowcap((0.62, -0.88, .5), (.17, .15, .07))
    S((0.35, -0.62, .14), (.55, .3, .16), 'shadow', 1)
    for x, y, h in ((-0.55, -0.35, .5), (-0.8, .1, .38), (0.95, .35, .44)):
        C((x, y, h/2+.1), .14, .008, h*1.25, 'deepice', 6, (rnd(-.12, .12), rnd(-.15, .15), 0))
    for _ in range(12):  # sparkle flecks
        S((rnd(-.9, .9), rnd(-.6, .5), rnd(.35, .62)), (.03,)*3, 'glow' if random.random() < .6 else 'violet')

def ice_lantern():
    C((0, 0, .1), .42, .34, .2, 'darkstone', 8)
    for x in (-0.26, 0.26):
        for y in (-0.26, 0.26):
            L((x, y, .18), (x*.88, y*.88, 1.05), .04, .032, 'darkwood', 6)
    S((0, 0, .62), (.24, .24, .3), 'glow', 1)       # ice-glow core
    S((0, -.14, .6), (.15, .12, .19), 'warm', 1)     # warm heart
    for sx in (-1, 1):  # ice panes on the sides; front stays open to the light
        poly([(sx*.27, -.24, .3), (sx*.27, .24, .3), (sx*.27, .24, .95), (sx*.27, -.24, .95)], 'ice')
    B((0, 0, 1.12), (.78, .78, .1), 'stone2')
    C((0, 0, 1.38), .55, .06, .42, 'snow', 4, (0, 0, math.pi/4))  # snow roof
    icicles(0, -.36, 1.08, .6, 5)
    bell(0.42, -.2, 1.05, .09, .18, 'brass')
    L((0.3, -.2, 1.08), (0.44, -.2, 1.08), .02, .016, 'darkwood', 5)
    snowcap((-0.45, .35, .08), (.26, .2, .1)); snowcap((0.5, -.4, .07), (.22, .17, .09))

def glacier_waystone():
    B((0, 0, .12), (1.15, .8, .24), 'darkstone')
    B((0, .05, 1.15), (.68, .36, 1.95), 'stone2', (0, 0.06, -0.04))  # tall leaning slab
    B((-0.02, .02, 2.18), (.6, .32, .18), 'stone', (0, 0.06, -0.04))
    snowcap((0, 0, 2.32), (.42, .3, .13))
    # carved chevrons pointing the road home, glow-filled
    for i, z in enumerate((1.72, 1.38, 1.04)):
        w = .26 - i*.03
        L((-w, -.16, z+.14), (0, -.17, z-.08), .035, .035, 'glow', 5)
        L((w, -.16, z+.14), (0, -.17, z-.08), .035, .035, 'glow', 5)
    ring((0, -.17, .62), .13, .028, 'violet', rot=(math.pi/2, 0, 0), maj=12, mnr=4)
    icicles(0, -.14, 2.1, .5, 4)
    for x, y, h in ((-0.62, -.3, .62), (0.66, .25, .5), (0.55, -.45, .38)):
        C((x, y, h/2), .16, .01, h, 'ice', 6, (rnd(-.1, .1), rnd(-.18, .18), 0))
    snowcap((-0.75, .4, .09), (.3, .24, .11)); snowcap((0.8, -.35, .08), (.26, .2, .1))

PROPS = [('frozen_peal_shrine', frozen_peal_shrine, 'Frozen Peal guardian shrine: silver bell kept in an ice shell between ice pillars'),
         ('frost_bell_post', frost_bell_post, 'Trail post with three frost bells under snow caps and icicles'),
         ('snow_cairn', snow_cairn, 'Stacked-stone snow cairn with glow marker shard and violet ribbons'),
         ('ice_sound_shard', ice_sound_shard, 'Sound kept in ice: glow-hearted shard cluster with still rings and note-beads'),
         ('hoarwen_marker', hoarwen_marker, "Hoarwen's road marker: bell-glyph stone, warm niche light, violet scarf"),
         ('frozen_pool_rim', frozen_pool_rim, 'Frozen pool with crack lines, trapped bubbles, snow-shouldered rim stones'),
         ('rime_pine_sapling', rime_pine_sapling, 'Young pine with snow shelves, rime beads and frost-glow tip'),
         ('snowdrift_mound', snowdrift_mound, 'Silver-blue snowdrift with half-buried bell, ice shards, sparkle flecks'),
         ('ice_lantern', ice_lantern, 'Ice-pane lantern with glow core, warm heart, snow roof and side bell'),
         ('glacier_waystone', glacier_waystone, 'Leaning glacier waystone with glow chevrons pointing the road home')]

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

out = ROOT / 'art/models/rimeshelf_story'; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, 'RimeshelfStoryVertex')
    row['description'] = desc; row['kit'] = 'rimeshelf_story'
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row)
    print('KIT rimeshelf_story', name, row['tris'], row['size_m'], row['bytes'], flush=True)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit='rimeshelf_story', generator='tools/build_rimeshelf_story.py',
         tri_budget=TRI_BUDGET, props=rows), indent=2) + '\n')
print('DONE', len(rows), flush=True)

if sheet_path:
    clear(); sheet_path.parent.mkdir(parents=True, exist_ok=True)
    for i, row in enumerate(rows):
        bpy.ops.import_scene.gltf(filepath=str(out / (row['id'] + '.glb')))
        for ob in bpy.context.selected_objects:
            if ob.parent is None:
                ob.location = ((i % 5) * 3.7 - 7.4, -(i // 5) * 4.8 + 2.4, 0)
    bpy.ops.mesh.primitive_plane_add(size=60, location=(0, 0, -.01))
    pl = bpy.context.object; pm = bpy.data.materials.new('g'); pm.use_nodes = True
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.16, .2, .3, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.45, .52, .68, 1); sc.world = w
    sun = bpy.data.lights.new('s', 'SUN'); sun.energy = 3.5
    so = bpy.data.objects.new('s', sun); so.rotation_euler = (math.radians(50), 0, math.radians(-30))
    sc.collection.objects.link(so)
    cam = bpy.data.cameras.new('c'); cam.type = 'ORTHO'; cam.ortho_scale = 21
    co = bpy.data.objects.new('c', cam); co.location = (0, -24, 14)
    co.rotation_euler = (math.radians(62), 0, 0); sc.collection.objects.link(co); sc.camera = co
    sc.render.engine = 'CYCLES'; sc.cycles.samples = 8; sc.cycles.device = 'CPU'
    sc.render.resolution_x = 1800; sc.render.resolution_y = 1100
    sc.render.filepath = str(sheet_path); bpy.ops.render.render(write_still=True)
    print('SHEET', sheet_path, flush=True)
