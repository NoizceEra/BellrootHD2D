"""VFX kit: static effect-proxy props (spell/bell effects for placement/animation reference). Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_vfx.py -- [--sheet /abs/sheet.png]
Writes art/models/vfx/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE vertex-colour material.
Bright vertex colours only (no emission material). Each effect rises from a small
ground ring/plinth so pivot/base reads; animate by scaling/rotating/fading in engine.
Lore: bell chimes, rain/frost/thunder tolls, moss/ember/dew/leaf/star/root/tide/
lantern effects -- cozy storybook, never grim, no mystery answered.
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
random.seed(1218)
PAL = dict(gold='f2c14e', gold2='ffe08a', brass='b08a4c', cream='fff3d0', white='ffffff',
           blue='3f8fd2', blue2='8fd0ff', deepblue='2a5f9e', ice='bfeaff', ice2='e6fbff', frost='6fc3e8',
           amber='ffb02e', amber2='ffe27a', orange='ff7a2e', ember='ff5a2e', ember2='ffc46b',
           moss='5c9a4c', moss2='9ad67a', spore='d8f0a0', mist='d8ecec', mist2='a8c8cc',
           leaf='4fae4a', leaf2='a8e06b', star='fff0a0', star2='ffd94e', violet='9a7ae0',
           root='6b4a30', root2='8a6238', sprout='7ac74f', foam='ffffff', sea='2e9db8', sea2='7ad8e0',
           warm='ffb84e', warm2='ffe6a8', wood='6b4a30', darkwood='4c3420', stone='8a8f88', pink='ffb8d0')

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

def ring(p, r, t, c, rot=(0, 0, 0), maj=14, mnr=3):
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

def base(c, c2, r=.85):
    # ground ring/plinth: flat disc + bright ring + inner disc (footprint ~1.7-1.9m)
    C((0, 0, .035), r, r*.96, .07, c, 12)
    ring((0, 0, .08), r*.88, .035, c2, maj=14, mnr=3)
    C((0, 0, .085), r*.62, r*.58, .03, c2, 10)
    for i in range(8):  # dots on ring (decor, no meaning/mystery)
        a = i*math.tau/8
        B((r*.88*math.cos(a), r*.88*math.sin(a), .11), (.07, .07, .05), c2, (0, 0, a))

def bell(cx, cy, cz, s, c='gold'):
    S((cx, cy, cz), (.22*s, .2*s, .26*s), c, 1)
    C((cx, cy, cz-.22*s), .26*s, .18*s, .16*s, c, 10)
    ring((cx, cy, cz-.3*s), .24*s, .035*s, 'gold2', maj=10, mnr=3)
    S((cx, cy, cz-.38*s), (.07*s,)*3, 'brass', 0)       # clapper
    L((cx, cy, cz+.24*s), (cx, cy, cz+.38*s), .035*s, .03*s, 'brass', 5)
    ring((cx, cy, cz+.44*s), .07*s, .02*s, 'brass', rot=(0, math.pi/2, 0), maj=8, mnr=3)

def spark(x, y, z, s, c):
    # 4-point star sparkle (two crossed elongated octahedra; flat polys shade black)
    S((x, y, z), (s*.3, .035, s), c, 0)
    S((x, y, z), (s, .035, s*.3), c, 0)

def drop(x, y, z, s, c):
    C((x, y, z), .095*s, .008, .3*s, c, 6)  # single teardrop cone

def leaf(x, y, z, s, c, rotz=0.0):
    # pointed leaf: two triangles-ish diamond, thick
    dx, dy = math.cos(rotz), math.sin(rotz)
    px, py = -dy, dx
    poly([(x+dx*s, y+dy*s, z), (x+px*s*.42, y+py*s*.42, z+.03),
          (x-dx*s, y-dy*s, z), (x-px*s*.42, y-py*s*.42, z+.03)], c, thick=.02)
    L((x-dx*s*.8, y-dy*s*.8, z+.02), (x+dx*s*.8, y+dy*s*.8, z+.02), .012, .008, 'moss', 3)

# ---------------- VFX kit ----------------
def bell_chime_rings():
    base('stone', 'gold2')
    bell(0, 0, 1.15, 1.25)
    for i, (r, z, tilt) in enumerate(((.55, 1.15, .35), (.72, 1.05, -.25), (.88, .95, .15))):
        ring((0, 0, z), r, .035, 'gold' if i % 2 == 0 else 'gold2',
             rot=(math.pi/2+tilt, tilt*.6, 0), maj=18, mnr=3)
    ring((0, 0, .45), .6, .03, 'gold2', maj=16, mnr=3)
    for i in range(6):
        a = i*math.tau/6 + .3
        spark(.72*math.cos(a), .72*math.sin(a), .75+.35*math.sin(a*2), .13, 'gold2')
    L((0, 0, .1), (0, 0, .62), .03, .025, 'gold', 5)  # rising chime beam

def rain_bell_splash():
    base('deepblue', 'blue2')
    bell(0, .25, 1.5, .8, 'blue2')
    ring((0, 0, .18), .68, .04, 'blue2', maj=16, mnr=3)   # splash rings
    ring((0, 0, .14), .45, .035, 'white', maj=14, mnr=3)
    for i in range(10):  # droplet arcs outward/up
        a = i*math.tau/10
        for t, rr, zz in ((0, .25, .35), (1, .5, .62), (2, .72, .42)):
            drop(rr*math.cos(a+t*.12), rr*math.sin(a+t*.12), zz, .75-t*.12,
                 'blue2' if t % 2 == 0 else 'blue')
    for x, y, z in ((-.3, -.2, 1.15), (.32, -.15, 1.3), (0, -.35, .95), (-.55, .3, .9), (.55, .35, 1.05)):
        drop(x, y, z, .9, 'blue2')
    L((0, 0, .1), (0, .1, 1.05), .025, .02, 'blue2', 5)

def frost_peal_burst():
    base('frost', 'ice2')
    # central ice crystal star: tall shards radiating
    C((0, 0, .85), .2, .01, 1.5, 'ice', 6)
    C((0, 0, .7), .13, .01, 1.1, 'ice2', 6, (0, .18, 0))
    for i in range(8):
        a = i*math.tau/8
        tip = (.78*math.cos(a), .78*math.sin(a), .75+.3*math.cos(a*2))
        L((0, 0, .35), tip, .09, .005, 'ice' if i % 2 == 0 else 'frost', 5)
        L((0, 0, .2), (.62*math.cos(a+.4), .62*math.sin(a+.4), .28), .06, .005, 'ice2', 5)
    for i in range(8):  # snow sparkles
        a = i*math.tau/8 + .2
        spark(.6*math.cos(a), .6*math.sin(a), 1.05+.25*math.sin(a*3), .11, 'white')
    bell(0, 0, 1.72, .55, 'ice2')

def thunder_toll_arc():
    base('stone', 'amber2')
    bell(0, 0, 1.62, .75, 'amber')
    # three zigzag lightning bolts (thick polylines)
    for k, a0 in enumerate((-.9, .15, 1.2)):
        pts = []
        for i in range(6):
            t = i/5
            r = .15 + .55*t
            a = a0 + (0.35 if i % 2 else -0.2)
            pts.append((r*math.cos(a), r*math.sin(a), 1.45-1.25*t))
        for i in range(5):
            L(pts[i], pts[i+1], .08, .058, 'orange' if i % 2 == 0 else 'amber', 5)
        spark(pts[-1][0], pts[-1][1], .28, .15, 'amber2')
    ring((0, 0, .2), .66, .04, 'amber', maj=16, mnr=3)
    for i in range(6):
        a = i*math.tau/6
        spark(.5*math.cos(a), .5*math.sin(a), .9+.3*math.cos(a*2), .1, 'amber2')

def moss_spore_puff():
    base('moss', 'spore')
    # cluster of soft puff spheres rising, spore dots
    puffs = [(0, 0, .55, .42), (-.38, -.15, .45, .3), (.4, -.1, .5, .32), (-.2, .3, .75, .28),
             (.28, .28, .85, .26), (0, -.05, 1.05, .3), (-.45, .25, .35, .22), (.5, .3, .38, .2)]
    for i, (x, y, z, s) in enumerate(puffs):
        S((x, y, z), (s, s*.9, s*.85), 'moss2' if i % 2 == 0 else 'moss', 1 if i < 3 else 0)
    for i in range(10):
        a = i*2.4; r = .25+.45*((i*37) % 10)/10
        S((r*math.cos(a), r*math.sin(a), .7+.75*((i*53) % 10)/10), (.055,)*3, 'spore', 0)
    for x, y in ((-.55, -.45), (.6, -.4), (.15, -.65)):  # little mushrooms at base
        C((x, y, .18), .05, .04, .2, 'cream', 7)
        C((x, y, .32), .14, .05, .12, 'moss2', 9)

def ember_spark_swirl():
    base('darkwood', 'ember2')
    C((0, 0, .24), .3, .16, .34, 'ember', 9)            # ember core mound
    S((0, 0, .46), (.2, .18, .16), 'orange', 1)
    for i in range(22):  # spiral of sparks rising
        t = i/21; a = t*math.tau*2.2
        r = .68-.4*t
        s = .09-.04*t
        S((r*math.cos(a), r*math.sin(a), .25+1.55*t), (s,)*3,
          'ember2' if i % 3 == 0 else ('orange' if i % 3 == 1 else 'ember'), 0)
    for i in range(6):
        a = i*math.tau/6 + .5
        spark(.62*math.cos(a), .62*math.sin(a), .55+.18*i, .12, 'ember2')
    ring((0, 0, .16), .7, .035, 'orange', maj=16, mnr=3)

def dew_mist_curl():
    base('mist2', 'mist')
    # curling mist: flattened pale spheres along two spiral curls
    for k, phase in enumerate((0, math.pi)):
        for i in range(11):
            t = i/10; a = phase + t*math.tau*1.4
            r = .66-.38*t
            s = .25-.1*t
            S((r*math.cos(a), r*math.sin(a), .3+1.3*t), (s, s*.9, s*.8),
              'mist' if (i+k) % 2 == 0 else 'white', 1 if i % 4 == 0 else 0)
    for i in range(10):  # dew beads
        a = i*2.1
        S((.55*math.cos(a), .55*math.sin(a), .55+.8*((i*41) % 10)/10), (.05,)*3, 'blue2', 0)
    spark(0, 0, 1.72, .14, 'white')

def leaf_gust_spiral():
    base('moss', 'leaf2')
    for i in range(18):  # leaves spiralling up
        t = i/17; a = t*math.tau*2.0 + .4
        r = .7-.42*t
        leaf(r*math.cos(a), r*math.sin(a), .28+1.5*t, .2-.06*t,
             'leaf' if i % 2 == 0 else 'leaf2', rotz=a+1.2)
    # gust curl rings (tilted)
    ring((0, 0, .65), .62, .028, 'leaf2', rot=(.35, .15, 0), maj=16, mnr=3)
    ring((0, 0, 1.25), .42, .025, 'spore', rot=(-.3, .2, 0), maj=14, mnr=3)
    for x, y in ((-.6, -.5), (.62, -.45), (0, -.72)):
        leaf(x, y, .14, .22, 'leaf', rotz=x*2)

def starfall_glimmer():
    base('violet', 'star2')
    # column of stars/sparkles falling in a gentle spiral
    for i in range(12):
        t = i/11; a = t*math.tau*1.6
        r = .55-.3*t
        spark(r*math.cos(a), r*math.sin(a), .35+1.6*t, .16-.05*t,
              'star' if i % 2 == 0 else 'star2')
    spark(0, 0, 1.05, .3, 'star2'); spark(0, 0, 1.05, .18, 'white')
    for i in range(12):
        a = i*2.7; r = .2+.5*((i*31) % 10)/10
        S((r*math.cos(a), r*math.sin(a), .4+1.5*((i*47) % 10)/10), (.045,)*3, 'star', 0)
    ring((0, 0, .18), .68, .035, 'star2', maj=16, mnr=3)
    L((0, 0, .1), (0, 0, .75), .022, .016, 'star2', 5)

def root_growth_burst():
    base('root', 'sprout')
    # roots bursting outward/up from centre, sprouts at tips
    for i in range(7):
        a = i*math.tau/7 + .25
        mid = (.42*math.cos(a), .42*math.sin(a), .42)
        tip = (.8*math.cos(a), .8*math.sin(a), .18)
        L((0, 0, .12), mid, .09, .055, 'root', 6)
        L(mid, tip, .055, .025, 'root2', 6)
        L(mid, (.62*math.cos(a+.5), .62*math.sin(a+.5), .62), .04, .018, 'root2', 5)
        # sprout at mid
        L(mid, (mid[0], mid[1], mid[2]+.22), .02, .014, 'sprout', 4)
        leaf(mid[0]-.09, mid[1], mid[2]+.28, .13, 'leaf2', rotz=math.pi)
        leaf(mid[0]+.09, mid[1], mid[2]+.32, .13, 'leaf', rotz=0)
    C((0, 0, .55), .16, .07, .9, 'root', 7)            # central sapling trunk
    S((0, 0, 1.18), (.34, .3, .3), 'leaf', 1)
    S((-.24, -.08, 1.02), (.22, .2, .2), 'leaf2', 0)
    S((.24, .06, 1.05), (.22, .2, .2), 'moss2', 0)
    for x, y, z in ((-.18, -.28, 1.22), (.2, -.24, 1.3), (0, -.34, 1.05)):
        S((x, y, z), (.06,)*3, 'pink', 0)              # blossom dots

def tide_foam_ring():
    base('sea', 'foam')
    ring((0, 0, .22), .7, .09, 'foam', maj=16, mnr=4)  # foam ring
    ring((0, 0, .3), .5, .07, 'sea2', maj=14, mnr=4)
    C((0, 0, .2), .48, .42, .18, 'sea', 12)
    # wave curl rising at back, foam crest
    for i in range(9):  # crescent wave rising behind the ring, foam crest leaning forward
        t = i/8; a = math.pi*t
        x, y = .62*math.cos(a), .58*math.sin(a)-.05
        z = .4+.75*math.sin(a)
        S((x, y, z), (.27, .24, .3), 'sea' if i % 2 == 0 else 'sea2', 1 if i in (3,4,5) else 0)
        S((x*.92, y-.16, z+.24), (.14, .12, .14), 'foam', 0)
    for i in range(8):  # foam bubbles
        a = i*math.tau/8
        S((.7*math.cos(a), .7*math.sin(a), .34), (.07,)*3, 'foam', 0)
    drop(-.35, -.3, .75, .9, 'sea2'); drop(.3, -.35, .9, .8, 'blue2'); drop(0, -.45, .6, .7, 'foam')

def lantern_glow_halo():
    base('darkwood', 'warm2')
    # little lantern on a post, warm halo rings around it
    L((0, .15, .05), (0, .15, .95), .045, .038, 'darkwood', 6)
    L((0, .15, .95), (0, -.12, 1.12), .03, .026, 'darkwood', 5)
    C((0, -.16, 1.32), .2, .1, .16, 'darkwood', 8)     # lantern cap
    S((0, -.16, 1.08), (.19, .17, .22), 'warm', 1)     # glowing body (vertex colour)
    S((0, -.16, 1.08), (.11, .1, .14), 'warm2', 0)
    C((0, -.16, .86), .16, .12, .1, 'darkwood', 8)
    for sx in (-.16, .16):
        L((sx, -.16, .9), (sx, -.16, 1.28), .016, .016, 'brass', 4)
    for i, (r, tilt) in enumerate(((.42, .3), (.6, -.2), (.78, .12))):
        ring((0, -.1, 1.08), r, .032, 'warm' if i % 2 == 0 else 'warm2',
             rot=(math.pi/2+tilt, tilt*.5, 0), maj=18, mnr=3)
    ring((0, 0, .3), .58, .03, 'warm2', maj=16, mnr=3)
    for i in range(6):
        a = i*math.tau/6 + .4
        spark(.68*math.cos(a), .68*math.sin(a)-.05, .8+.35*math.sin(a*2), .11, 'warm2')

PROPS = [('bell_chime_rings', bell_chime_rings, 'Golden bell with three tilted concentric chime rings and sparkles'),
         ('rain_bell_splash', rain_bell_splash, 'Blue rain bell over splash rings with arcing droplets'),
         ('frost_peal_burst', frost_peal_burst, 'Ice crystal star burst with radiating shards, snow sparkles and a frost bell'),
         ('thunder_toll_arc', thunder_toll_arc, 'Amber bell with three zigzag lightning arcs striking a ground ring'),
         ('moss_spore_puff', moss_spore_puff, 'Green moss puff cluster with floating spores and little mushrooms'),
         ('ember_spark_swirl', ember_spark_swirl, 'Ember core with a rising spiral of orange sparks'),
         ('dew_mist_curl', dew_mist_curl, 'Pale mist curls spiralling up with dew beads'),
         ('leaf_gust_spiral', leaf_gust_spiral, 'Green leaves spiralling up on gust curl rings'),
         ('starfall_glimmer', starfall_glimmer, 'Column of falling star sparkles over a violet ring'),
         ('root_growth_burst', root_growth_burst, 'Roots bursting outward with sprouts and a blossoming sapling'),
         ('tide_foam_ring', tide_foam_ring, 'Foam ring and curling wave crest with bubbles and droplets'),
         ('lantern_glow_halo', lantern_glow_halo, 'Post lantern with warm halo rings and sparkles')]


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
kit, mat = 'vfx', 'VfxVertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_vfx.py',
         tri_budget=TRI_BUDGET, props=rows), indent=2) + '\n')
print('DONE', len(all_rows), flush=True)

if sheet_path:
    clear(); sheet_path.parent.mkdir(parents=True, exist_ok=True)
    for i, row in enumerate(all_rows):
        bpy.ops.import_scene.gltf(filepath=str(ROOT / 'art/models' / row['kit'] / (row['id'] + '.glb')))
        for ob in bpy.context.selected_objects:
            if ob.parent is None:
                ob.location = ((i % 4) * 4.8 - 7.2, -(i // 4) * 6.0 + 6.0, 0)
    bpy.ops.mesh.primitive_plane_add(size=70, location=(0, 0, -.01))
    pl = bpy.context.object; pm = bpy.data.materials.new('g'); pm.use_nodes = True
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.16, .26, .14, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.62, .72, .6, 1); sc.world = w
    sun = bpy.data.lights.new('s', 'SUN'); sun.energy = 3.5
    so = bpy.data.objects.new('s', sun); so.rotation_euler = (math.radians(50), 0, math.radians(-30))
    sc.collection.objects.link(so)
    cam = bpy.data.cameras.new('c'); cam.type = 'ORTHO'; cam.ortho_scale = 20.5
    co = bpy.data.objects.new('c', cam); co.location = (0, -26, 15)
    co.rotation_euler = (math.radians(62), 0, 0); sc.collection.objects.link(co); sc.camera = co
    sc.render.engine = 'CYCLES'; sc.cycles.samples = 16; sc.cycles.device = 'CPU'
    sc.render.resolution_x = 1800; sc.render.resolution_y = 1350
    sc.render.filepath = str(sheet_path); bpy.ops.render.render(write_still=True)
    print('SHEET', sheet_path, flush=True)
