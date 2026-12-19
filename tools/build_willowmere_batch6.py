"""Willowmere batch 6 kit: tide-letter / kettle-landing / reedmarsh
set dressing (story bible digest, Ch II Willowmere). The chain of
whispers at work on the water: turtles bask by the ferry rope,
frogs keep chorus on stepping stones, tide letters dry blank on a
rack, a kettle hangs over the landing fire, Chorlings perch on an
open reed arch, never caged; lantern light ends every cluster.
Lean by design (ratchet: kit avg must not regress): fewer, larger
primitives, avg <=750 tris. Procedural low-poly GLBs, primitives
only. NO open mystery answered: no Bell maker/crack, no energy
source, no XII, no Listener, no wall builder, no Chorling origins.
Letters/boards blank. Willowmere decor rule: each prop is a
self-contained replace/merge cluster, no stacking.

Run: blender --background --factory-startup --python tools/build_willowmere_batch6.py -- [--sheet /abs/sheet.png]
Writes art/models/willowmere_batch6/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE
vertex-colour material. Palette: fog green, reed gold, lantern amber,
lily pink, turtle slate, moss, marsh teal water, chalk cream.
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
random.seed(121912)
PAL = dict(wood='8a6a48', wood2='a8845c', darkwood='5f4630', bark='6e5138',
           weathered='9a8a72', pale='e8d3a8', cream='fff3d0', paper='fff8e6',
           chalk='f4f1e4', amber='ffb84e', amber2='ffe6a8', brass='b08a4c',
           brass2='d9b06a', reed='c9b458', reed2='a8a04e', sage='7ea08a',
           fog='9db8a4', moss='5e8a4e', moss2='7aa85e', lily='d9a7b8',
           lily2='eec3d2', pad='4e8a5e', pad2='6aa86e', water='3e7a7e',
           water2='5e9a9e', mirror='bfe3e2', slate='4f6f7a', stone='a89a80',
           stone2='8d8272', stone3='c2b49a', rope='c8a878', frog='6aa84e',
           frog2='8ac46a', shell='5e7a52', shell2='7a9a62', dew='9fd8e0',
           cushion='b85e6a', cushion2='e3c46a', teal='2e7a7a', dark='3a322a',
           peat='4a3826', heron='b8c4c8', berry='8e3a5e', ear='e8b8a0')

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

def ring(p, r, t, c, rot=(0, 0, 0), maj=9, mnr=3):
    bpy.ops.mesh.primitive_torus_add(location=p, rotation=rot, major_radius=r, minor_radius=t,
                                     major_segments=maj, minor_segments=mnr)
    return paint(bpy.context.object, c)

# ---------------- shared marsh helpers (lean) ----------------
def ground(w=3.0, d=2.2, water=True):
    """Marsh clearing: two lean discs, bank rim + water/moss."""
    for z, r, cc, h in ((.05, w/2, 'sage', .1), (.11, w/2-.3, 'water' if water else 'moss', .05)):
        o = C((0, 0, z), r, r-.08, h, cc, 9)
        o.scale = (1, d/w, 1)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

def reeds(x, y, s=1.0):
    for i in range(3):
        dx = .14*math.cos(i*2.1+x); dy = .1*math.sin(i*2.1+x)
        h = (.8+.16*i)*s
        L((x+dx, y+dy, .08), (x+dx+.1*s, y+dy, .08+h), .026*s, .008*s,
          'reed' if i % 2 else 'pad2', 4)
    S((x+.1*s, y, .16+.96*s), (.05*s, .05*s, .12*s), 'reed2', 0)

def lantern(x, y, z, s=1.0):
    C((x, y, z+.28*s), .19*s, .08*s, .16*s, 'brass', 7)
    S((x, y, z), (.16*s, .14*s, .19*s), 'amber', 0)
    S((x, y, z), (.09*s, .08*s, .12*s), 'amber2', 0)
    C((x, y, z-.24*s), .14*s, .1*s, .09*s, 'brass', 7)

def lantern_post(x, y, h=1.5, s=1.0):
    L((x, y, .06), (x, y, h), .045, .038, 'darkwood', 5)
    lantern(x, y-.05, h+.12, s)

def lily_pad(x, y, z=.15, r=.34):
    o = C((x, y, z), r, r-.05, .05, 'pad', 8)
    o.scale = (1, .82, 1); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    S((x, y, z+.1), (.1, .09, .09), 'lily', 0)
    S((x, y, z+.16), (.06, .06, .07), 'amber2', 0)

def frog(x, y, z, s=1.0):
    S((x, y, z+.13*s), (.18*s, .16*s, .15*s), 'frog', 0)
    for sx in (-1, 1):
        S((x+sx*.09*s, y-.08*s, z+.28*s), (.06*s,)*3, 'frog2', 0)

def turtle(x, y, z, s=1.0):
    S((x, y, z+.17*s), (.35*s, .43*s, .21*s), 'shell', 0)
    S((x, y+.02*s, z+.3*s), (.2*s, .26*s, .1*s), 'moss', 0)
    S((x, y-.5*s, z+.15*s), (.11*s, .13*s, .1*s), 'frog2', 0)
    for sx in (-1, 1):
        S((x+sx*.34*s, y, z+.05*s), (.12*s, .32*s, .06*s), 'frog2', 0)

# ---------------- Willowmere batch 6 kit ----------------
def tide_gauge_float_post():
    ground(3.1, 2.3)
    L((-.3, .25, .08), (-.3, .25, 2.0), .07, .055, 'darkwood', 6)
    B((-.3, .16, 1.35), (.42, .07, 1.15), 'cream')
    for i in range(4):
        B((-.38, .11, .95+i*.27), (.2, .04, .05), 'teal' if i % 2 else 'berry')
    B((-.12, .1, 1.22), (.3, .05, .09), 'amber', (0, 0, -.18))
    ring((.55, -.35, .2), .34, .09, 'cushion', maj=9, mnr=3)
    S((.55, -.35, .2), (.2, .18, .1), 'cream', 0)
    L((-.28, .2, 1.7), (.5, -.3, .32), .016, .016, 'rope', 4)
    frog(-1.05, -.6, .14, .85)
    lantern_post(1.25, .5, 1.35, .9); reeds(-1.4, .8)

def tide_letter_drying_rack():
    ground(3.2, 2.2, water=False)
    for sx in (-1, 1):
        L((sx*1.15, .3, .08), (sx*1.15, .3, 1.85), .06, .05, 'darkwood', 6)
        L((sx*1.15, .3, 1.7), (sx*.75, .3, 1.15), .035, .03, 'darkwood', 5)
    for j, z in enumerate((1.68, 1.18)):
        L((-1.2, .28, z), (1.2, .28, z), .018, .018, 'rope', 4)
        for i in range(4):
            x = -.82+i*.55+(.14 if j else 0)
            B((x, .24, z-.26), (.4, .04, .48), 'paper', (0, 0, .07*((i+j) % 3-1)))
            B((x, .21, z-.06), (.1, .05, .1), 'brass2')
    C((.95, -.6, .28), .3, .24, .44, 'wood2', 7)
    B((.95, -.6, .58), (.42, .34, .07), 'paper', (0, 0, .15))
    frog(-1.2, -.65, .12, .85)
    lantern_post(-1.45, .5, 1.3, .88); reeds(1.5, .85)

def reed_harvest_rick():
    ground(3.1, 2.2, water=False)
    for i, (x, y, tilt) in enumerate(((-.75, .25, .16), (0, .4, 0), (.75, .25, -.16))):
        C((x, y, .78), .34, .2, 1.45, 'reed' if i % 2 else 'reed2', 8, (0, tilt, 0))
        ring((x-tilt*.6, y, .55), .3, .045, 'rope', maj=8, mnr=3)
        ring((x-tilt*1.2, y, 1.05), .25, .04, 'rope', maj=8, mnr=3)
        S((x-tilt*1.7, y, 1.58), (.14, .12, .18), 'cushion2', 0)
    for sx in (-1, 1):
        L((sx*1.05, -.55, .16), (sx*.35, -.55, .16), .09, .09, 'bark', 6)
    C((0, -.62, .3), .26, .21, .42, 'wood2', 7)
    lantern_post(-1.4, .5, 1.3, .88); reeds(1.45, .8)

def ferry_kettle_tripod():
    ground(3.1, 2.3, water=False)
    for i in range(3):
        a = math.radians(90+i*120)
        L((.72*math.cos(a), .15+.6*math.sin(a), .1), (0, .15, 1.75), .045, .038, 'darkwood', 5)
    L((0, .15, 1.72), (0, .15, 1.18), .02, .02, 'dark', 4)
    S((0, .15, .92), (.34, .32, .3), 'slate', 0)
    C((0, .15, 1.22), .17, .13, .1, 'dark', 7)
    L((-.3, .1, 1.0), (-.58, .02, 1.22), .055, .03, 'slate', 5)
    ring((0, .15, 1.32), .24, .03, 'dark', rot=(0, 0, 0), maj=8, mnr=3)
    for i in range(5):
        a = i*math.tau/5
        S((.5*math.cos(a), .15+.45*math.sin(a), .2), (.16, .14, .12), 'stone2', 0)
    S((0, .15, .3), (.3, .27, .16), 'amber', 0)
    S((0, .15, .42), (.17, .15, .12), 'amber2', 0)
    turtle(1.05, -.6, .12, .8); frog(-1.1, -.6, .12, .85)
    lantern_post(-1.4, .55, 1.3, .88); reeds(1.45, .85)

def lily_lantern_float_trio():
    ground(3.3, 2.3)
    for x, y, s in ((-.95, -.25, .95), (.1, .35, 1.1), (1.0, -.3, .9)):
        lily_pad(x, y, .16, .42*s)
        lantern(x, y, .62*s, .85*s)
        L((x, y, .2), (x, y, .42*s), .03, .026, 'darkwood', 4)
    ring((0, -.05, .18), 1.05, .035, 'rope', maj=11, mnr=3)
    frog(-.15, -.78, .14, .85)
    reeds(-1.5, .8); reeds(1.5, .75)

def stilt_boardwalk_segment():
    ground(3.4, 2.3)
    for sy in (-1, 1):
        B((0, sy*.52, .68), (3.0, .14, .16), 'darkwood')
    for i in range(5):
        x = -1.25+i*.62
        B((x, 0, .8), (.54, 1.2, .1), 'pale' if i % 2 else 'wood2')
    for x in (-1.35, 0, 1.35):
        for sy in (-1, 1):
            L((x, sy*.48, .08), (x, sy*.48, .8), .055, .05, 'bark', 5)
    L((-1.45, .55, 1.35), (1.45, .55, 1.35), .04, .04, 'bark', 5)
    for x in (-1.35, 0, 1.35):
        L((x, .55, .8), (x, .55, 1.38), .038, .034, 'bark', 5)
    lantern_post(1.45, -.62, 1.25, .88)
    frog(-1.3, -.8, .14, .8); lily_pad(.75, -.85, .14, .26)

def dew_collector_funnel():
    ground(3.0, 2.2, water=False)
    for i in range(3):
        a = math.radians(90+i*120)
        L((.62*math.cos(a), .1+.52*math.sin(a), .08), (.3*math.cos(a), .1+.26*math.sin(a), 1.05), .04, .034, 'darkwood', 5)
    C((0, .1, 1.42), .16, .78, .72, 'dew', 9)
    ring((0, .1, 1.79), .78, .045, 'brass', maj=11, mnr=3)
    for i in range(4):
        a = i*math.tau/4+.4
        S((.55*math.cos(a), .1+.55*math.sin(a), 1.86), (.07, .07, .1), 'mirror', 0)
    C((0, .1, .62), .24, .19, .52, 'mirror', 8)
    S((0, .02, .55), (.14, .12, .18), 'water2', 0)
    C((0, .1, .93), .17, .17, .06, 'brass', 8)
    frog(1.0, -.6, .12, .85)
    lantern_post(-1.35, .5, 1.3, .88); reeds(1.4, .8)

def three_voice_choir_stones():
    ground(3.2, 2.2, water=False)
    for x, h, cc in ((-.95, 1.15, 'stone'), (0, 1.6, 'stone3'), (.95, 1.15, 'stone')):
        C((x, .35, h/2+.08), .42, .3, h, cc, 8)
        S((x, .35, h+.14), (.32, .28, .14), 'moss2', 0)
        C((x, .02, h*.62), .2, .2, .05, 'mirror', 8, (math.pi/2.3, 0, 0))
    B((0, -.45, .3), (.9, .5, .34), 'wood2')
    lantern(0, -.45, .78, .95)
    frog(-1.25, -.65, .12, .85); turtle(1.2, -.6, .12, .75)
    reeds(-1.5, .85); reeds(1.5, .85)

def turtle_basking_log_ramp():
    ground(3.3, 2.3)
    L((-1.35, .3, .52), (1.05, .3, .52), .3, .26, 'bark', 8)
    C((-1.38, .3, .52), .29, .29, .06, 'pale', 8, (0, math.pi/2, 0))
    S((-.7, .3, .86), (.4, .3, .13), 'moss2', 0)
    turtle(-.15, .28, .72, .95)
    for i in range(3):
        B((1.15+i*.34, -.28-i*.1, .42-i*.14), (.4, .72, .09), 'wood2', (0, -.32, 0))
    frog(-1.15, -.7, .14, .85)
    lantern_post(1.45, .65, 1.3, .88); lily_pad(-1.4, -.95, .14, .26)

def frog_chorus_stepping_stones():
    ground(3.3, 2.3)
    for i, (x, y) in enumerate(((-1.15, -.35), (-.4, .3), (.4, -.3), (1.15, .3))):
        C((x, y, .2), .42, .36, .24, 'stone3' if i % 2 else 'stone', 8)
        S((x+.18, y+.15, .36), (.18, .15, .09), 'moss2', 0)
    frog(-1.15, -.35, .32, .95); frog(.4, -.3, .32, .85); frog(1.15, .3, .32, .75)
    lily_pad(-.45, -.8, .14, .28); lily_pad(.95, -.8, .14, .24)
    lantern_post(-1.45, .7, 1.3, .88); reeds(1.5, -.75)

def ferry_rope_coil_bollard():
    ground(3.0, 2.2, water=False)
    C((-.25, .2, .62), .3, .24, 1.1, 'darkwood', 8)
    C((-.25, .2, 1.22), .36, .3, .16, 'wood2', 8)
    for i, z in enumerate((.38, .58, .78)):
        ring((-.25, .2, z), .36, .075, 'rope' if i % 2 else 'reed', maj=9, mnr=3)
    L((.05, .15, .45), (1.0, -.55, .2), .045, .04, 'rope', 5)
    B((.72, .45, .78), (.72, .07, .62), 'slate')
    L((.72, .5, .08), (.72, .5, .55), .05, .045, 'darkwood', 5)
    C((1.15, -.55, .28), .25, .2, .42, 'teal', 7)
    turtle(-1.05, -.6, .12, .8)
    lantern_post(-1.4, .55, 1.35, .9); reeds(1.45, .85)

def chorling_reed_perch_arch():
    ground(3.2, 2.3, water=False)
    for sx in (-1, 1):
        L((sx*1.05, .3, .08), (sx*1.05, .3, 1.55), .065, .052, 'reed2', 6)
        S((sx*1.05, .3, .16), (.26, .22, .16), 'moss2', 0)
    ring((0, .3, 1.55), 1.05, .055, 'reed', rot=(0, 0, 0), maj=12, mnr=3)
    L((-.72, .28, 1.28), (.72, .28, 1.28), .04, .04, 'bark', 5)
    C((0, .28, 1.42), .42, .34, .18, 'cushion', 9)
    C((0, .28, 1.54), .3, .24, .12, 'cushion2', 9)
    for i, x in enumerate((-.62, 0, .62)):
        z = 2.42-.3*abs(i-1)
        L((x, .28, z), (x, .28, z-.24), .014, .014, 'rope', 4)
        lantern(x, .24, z-.42, .62)
    frog(-1.2, -.65, .12, .85)
    C((1.15, -.6, .28), .26, .21, .42, 'wood2', 7)
    lantern_post(1.45, .5, 1.3, .88); reeds(-1.5, .85)

PROPS = [('tide_gauge_float_post', tide_gauge_float_post, 'Tide gauge float post: cream gauge board with coloured tide ticks and amber pointer, rope to a ring float on the water, frog and a lit lantern'),
         ('tide_letter_drying_rack', tide_letter_drying_rack, 'Tide letter drying rack: two lines of blank tide letters pegged to dry, letter basket, frog and a lit lantern'),
         ('reed_harvest_rick', reed_harvest_rick, 'Reed harvest rick: three rope-tied reed bundles stacked to dry, cut logs, basket and a lit lantern'),
         ('ferry_kettle_tripod', ferry_kettle_tripod, 'Ferry kettle tripod: kettle hung from a tripod over a stone-ring landing fire, turtle, frog and a lit lantern'),
         ('lily_lantern_float_trio', lily_lantern_float_trio, 'Lily lantern float trio: three lily pads each carrying a lit lantern, roped together on the water with a frog'),
         ('stilt_boardwalk_segment', stilt_boardwalk_segment, 'Stilt boardwalk segment: plank walkway on bark stilts over marsh water with a back rail, frog and a lit lantern'),
         ('dew_collector_funnel', dew_collector_funnel, 'Dew collector funnel: brass-rimmed dew funnel on a tripod dripping into a glass jar, frog and a lit lantern'),
         ('three_voice_choir_stones', three_voice_choir_stones, 'Three voice choir stones: three moss-capped stones in an arc with mirror discs (Three Reflections hint), central lantern, frog and turtle'),
         ('turtle_basking_log_ramp', turtle_basking_log_ramp, 'Turtle basking log ramp: turtle basking on a mossy fallen log with a plank ramp, frog and a lit lantern'),
         ('frog_chorus_stepping_stones', frog_chorus_stepping_stones, 'Frog chorus stepping stones: four mossy stepping stones with three frogs mid-chorus, lily pads and a lit lantern'),
         ('ferry_rope_coil_bollard', ferry_rope_coil_bollard, 'Ferry rope coil bollard: mooring bollard wound with rope coils, blank slate sign, bucket, turtle and a lit lantern'),
         ('chorling_reed_perch_arch', chorling_reed_perch_arch, 'Chorling reed perch arch: open reed arch with perch bar and cushion nest (open, never caged), three hanging lanterns and a frog')]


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
    for old in list(bpy.data.materials):
        if old.name.startswith(mat_name): bpy.data.materials.remove(old)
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
kit, mat = 'willowmere_batch6', 'WillowmereBatch6Vertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
avg = sum(r['tris'] for r in rows) / len(rows)
print('AVG_TRIS', round(avg, 1), flush=True)
assert avg <= 750, ('lean avg target', avg)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_willowmere_batch6.py',
         tri_budget=TRI_BUDGET, props=rows), indent=2) + '\n')
print('DONE', len(all_rows), flush=True)

if sheet_path:
    clear(); sheet_path.parent.mkdir(parents=True, exist_ok=True)
    for i, row in enumerate(all_rows):
        bpy.ops.import_scene.gltf(filepath=str(ROOT / 'art/models' / row['kit'] / (row['id'] + '.glb')))
        for ob in bpy.context.selected_objects:
            if ob.parent is None:
                ob.location = ((i % 4) * 5.6 - 8.4, -(i // 4) * 7.2 + 7.2, 0)
    bpy.ops.mesh.primitive_plane_add(size=80, location=(0, 0, -.01))
    pl = bpy.context.object; pm = bpy.data.materials.new('g'); pm.use_nodes = True
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.3, .36, .3, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.4, .46, .42, 1); sc.world = w
    sun = bpy.data.lights.new('s', 'SUN'); sun.energy = 3.5
    so = bpy.data.objects.new('s', sun); so.rotation_euler = (math.radians(50), 0, math.radians(-30))
    sc.collection.objects.link(so)
    cam = bpy.data.cameras.new('c'); cam.type = 'ORTHO'; cam.ortho_scale = 24.5
    co = bpy.data.objects.new('c', cam); co.location = (0, -28, 16)
    co.rotation_euler = (math.radians(62), 0, 0); sc.collection.objects.link(co); sc.camera = co
    sc.render.engine = 'CYCLES'; sc.cycles.samples = 8; sc.cycles.device = 'CPU'
    sc.render.resolution_x = 1900; sc.render.resolution_y = 1425
    sc.render.filepath = str(sheet_path); bpy.ops.render.render(write_still=True)
    print('SHEET', sheet_path, flush=True)
