"""Hinterland interiors enrichment kit, batch 2: Cloudgrove trio
(aether_windhouse/starweft_lens/nimbus_camp), 4 area-specific props
per room tied to each resident in scripts/hinterland_residents.gd
(Cirrus sailwright, Vesper sky observer, Lark travelling
cartographer) plus each room's chorling (spoolfin/starpip/
coppercoil). Batch 1 (tools/build_hinterland_interiors.py) dressed
the Chimecross + Willowmere hinterland rooms; this batch finishes
the thin-room enrichment queue in docs/AGENT_COORDINATION.md.
Placed in-room by scripts/hinterland_b2_interior_props.gd in the
same slice. Compact footprints (<=2.0m wide) so four props dress a
12x9 room without crowding entry/rest/inspect/chest/gather spots.
Lean by design (quality ratchet): chunky silhouettes, low segment
counts, ~550 tris/prop target. Blank charts/maps only (no
text/numerals), weather fixed per region, no player weather bells.
Run: blender --background --factory-startup --python tools/build_hinterland_interiors_b2.py -- [--sheet /abs/sheet.png]
Writes art/models/hinterland_interiors_b2/ (+MANIFEST.json). Z up,
-Y faces game camera, pivot base centre, metres, interior scale
(<=2.2m tall), one mesh + ONE vertex-colour material (COLOR_0 only).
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
random.seed(12188)
PAL = dict(darkwood='4a3620', wood='9a7a52', palewood='c8a878', rope='c8a878',
           paper='fff8e6', cream='f5e6c4', canvas='e8dcc0', brass='b08a4c',
           copper='b87347', iron='4a4f58', stone='8a8f96', stonedark='5c6068',
           gold='e8b84e', gold2='ffe2a0', feather='8a6a42', feather2='c9a86a',
           owlbrown='7a5c3e', glass='9ee7ff', glassdeep='3a8ab8',
           frost='e8f4f8', mist='c8e8f4', sky='a5cbd1', skydeep='4a7a9a',
           star='c8b4ff', stardeep='5a4a9a', night='2a3558', moon='f2e8c9',
           drift='9ee7d8', driftdeep='3a9a8a', berry='b84a6a',
           ember='ff905f', glow='ffe9b0', moss='7ab87a')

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

# ---- shared lean helpers (compact: keep |x| <= .95) ----
def lantern(x, y, z, s=0.8, glow='glow', cap='darkwood'):
    C((x, y, z+.22*s), .15*s, .07*s, .13*s, cap, 6)
    S((x, y, z), (.13*s, .11*s, .16*s), glow, 0)
    C((x, y, z-.2*s), .11*s, .09*s, .08*s, cap, 6)
    L((x, y, 0), (x, y, z-.24*s), .026, .024, 'darkwood', 5)

def feather(x, y, z, h=.45, c='feather2', lean=0.0):
    L((x, y, z), (x+lean, y, z+h), .013, .007, 'feather', 4)
    S((x+lean*.6, y, z+h*.62), (.05, .016, h*.34), c, 0)

def jar(x, y, z, c, s=1.0, lid='gold'):
    C((x, y, z+.13*s), .085*s, .072*s, .26*s, c, 7)
    C((x, y, z+.28*s), .088*s, .088*s, .045*s, lid, 7)

def book(x, y, z, c, w=.32, d=.24, yaw=0.0):
    B((x, y, z+.03), (w, d, .06), c, (0, 0, yaw))
    B((x, y, z+.035), (w*.9, d*.88, .045), 'paper', (0, 0, yaw))

def cushion(x, y, c, s=.27):
    S((x, y, .13), (s, s*.9, s*.42), c, 0)

def stool(x, y, c):
    C((x, y, .45), .24, .24, .08, 'wood', 8)
    C((x, y, .51), .21, .21, .05, c, 8)
    for i in range(3):
        a = i*math.tau/3 + .4
        L((x+.15*math.cos(a), y+.15*math.sin(a), .42),
          (x+.2*math.cos(a), y+.2*math.sin(a), 0), .03, .026, 'darkwood', 5)

def frame(w=1.8, h=1.95, c='darkwood'):
    for sx in (-1, 1):
        L((sx*w/2, .26, 0), (sx*w/2, .26, h), .045, .04, c, 5)
        L((sx*w/2, -.4, 0), (sx*w/2, .26, h*.55), .03, .026, 'wood', 5)
    L((-w/2-.06, .26, h+.03), (w/2+.06, .26, h+.03), .038, .038, c, 5)

def bench(w=1.9, top='wood', front='darkwood'):
    B((0, .05, .86), (w, .85, .09), top)
    for sx in (-1, 1):
        B((sx*(w/2-.13), .05, .42), (.12, .74, .84), front)
    B((0, -.32, .46), (w-.28, .04, .6), front)

def perch(x, y, h, c='darkwood'):
    L((x, y, 0), (x, y, h), .045, .038, c, 6)
    L((x-.34, y, h), (x+.34, y, h), .032, .032, 'wood', 5)
    C((x, y, .06), .3, .36, .12, 'stone', 8)

# ---- aether_windhouse: Cirrus, sailwright (wind that returns) ----
def aether_sail_pattern_frame():
    frame(1.8, 1.95)
    # triangular sail cloth: two leaning canvas panels meeting at mast
    B((-.42, .24, 1.32), (.78, .04, 1.05), 'canvas', (0, 0, .32))
    B((.42, .24, 1.32), (.78, .04, 1.05), 'sky', (0, 0, -.32))
    L((0, .22, .72), (0, .22, 1.95), .03, .024, 'darkwood', 5)   # mast
    # two return arrows: chevrons pointing opposite ways, neither crossed out
    for sx, z, c in ((-1, 1.52, 'skydeep'), (1, 1.12, 'berry')):
        B((sx*.4, .18, z), (.5, .03, .09), c)
        B((sx*.68, .18, z+.1), (.24, .03, .09), c, (0, 0, sx*.7))
        B((sx*.68, .18, z-.1), (.24, .03, .09), c, (0, 0, -sx*.7))
    for i, x in enumerate((-.55, 0, .55)):                        # silk offcuts below
        S((x, -.28, .26), (.24, .2, .26), ('sky', 'canvas', 'mist')[i], 0)
    cushion(-.62, -.62, 'sky'); lantern(.78, -.45, .55, .8, 'mist', 'skydeep')

def aether_kite_silk_rack():
    for sx in (-1, 1):
        L((sx*.88, .26, 0), (sx*.88, .26, 1.9), .045, .04, 'darkwood', 5)
    for r, z in enumerate((.52, 1.08, 1.64)):
        B((0, .14, z), (1.85, .5, .07), 'wood')
        for i, x in enumerate((-.56, 0, .56)):                    # kite-silk bolts
            L((x-.24, .12, z+.16), (x+.24, .12, z+.16), .13, .13,
              ('sky', 'mist', 'canvas', 'berry')[(i + r) % 4], 7)
            ring((x, .12, z+.16), .135, .018, 'rope', (0, math.pi/2, 0), maj=8)
    cushion(.6, -.62, 'mist'); stool(-.45, -.68, 'sky')

def aether_wind_vane_bench():
    bench(1.9, 'palewood', 'skydeep')
    for i, x in enumerate((-.6, 0, .6)):                          # bench vanes, all turned home
        L((x, .18, .9), (x, .18, 1.5), .024, .02, 'brass', 5)
        B((x+.14, .18, 1.44), (.3, .03, .2), ('sky', 'canvas', 'berry')[i], (0, 0, .18))
        C((x-.12, .18, 1.44), .02, .09, .2, 'gold', 6, (0, 0, math.pi/2))
    book(-.68, -.22, .9, 'skydeep', .34, .25, .08)                # blank pattern book
    jar(.72, -.2, .9, 'mist', .85, 'skydeep')                     # kite_silk dye jar
    stool(-.35, -.72, 'canvas'); cushion(.55, -.72, 'sky')

def aether_spoolfin_perch():
    perch(-.35, .05, 1.55)
    ring((-.35, .05, 1.66), .3, .09, 'feather', maj=9)            # spoolfin nest
    for i, (dx, dy) in enumerate(((-.12, 0), (.12, .05), (0, -.13))):
        S((-.35+dx, .05+dy, 1.72), (.11, .1, .13), 'mist' if i != 1 else 'sky', 0)
    for i in range(3):                                            # shed feathers in a jar
        feather(.48 + (i-1)*.09, -.1, .42, .55, 'feather2', (i-1)*.14)
    C((.48, -.1, .21), .16, .13, .42, 'skydeep', 7)
    B((.45, .28, .95), (.62, .05, .8), 'canvas', (0, 0, -.14))    # spare mini-sail
    L((.45, .26, .5), (.45, .26, 1.42), .026, .022, 'darkwood', 5)
    cushion(.1, -.65, 'canvas'); lantern(-.82, -.45, .55, .8, 'glow', 'skydeep')

# ---- starweft_lens: Vesper, sky observer (stars under the branch) ----
def starweft_lens_cradle():
    for sx in (-1, 1):                                            # cradle A-frames
        L((sx*.8, .3, 0), (sx*.55, .05, 1.35), .05, .04, 'darkwood', 6)
        L((sx*.8, -.45, 0), (sx*.55, .05, 1.35), .04, .034, 'wood', 5)
    L((-.62, .05, 1.32), (.62, .05, 1.32), .035, .035, 'brass', 6)
    # spare lens tilted DOWN: it points beneath the branch
    ring((0, -.02, 1.05), .52, .07, 'brass', (math.radians(58), 0, 0), maj=12)
    C((0, -.02, 1.05), .46, .46, .05, 'glass', 12, (math.radians(58), 0, 0))
    ring((0, -.02, 1.05), .3, .035, 'stardeep', (math.radians(58), 0, 0), maj=10)
    for i, x in enumerate((-.6, .6)):                             # small spare lenses below
        ring((x, -.42, .34), .24, .045, 'copper', (math.radians(70), 0, 0), maj=9)
        C((x, -.42, .34), .2, .2, .04, 'mist', 9, (math.radians(70), 0, 0))
    cushion(0, -.72, 'star'); lantern(.82, -.45, .55, .8, 'star', 'stardeep')

def starweft_star_chart_desk():
    bench(1.9, 'palewood', 'stardeep')
    B((-.3, .02, .94), (.95, .62, .04), 'night', (0, 0, .05))     # blank night chart
    for i, (dx, dy) in enumerate(((-.55, -.15), (-.3, .12), (-.05, -.05),
                                  (-.42, .2), (-.12, -.2))):      # star beads, no numerals
        S((dx, dy, .99), (.045, .045, .03), 'gold2' if i % 2 else 'star', 0)
    B((.58, .05, .93), (.5, .55, .03), 'paper', (0, 0, -.07))     # the blank next page
    feather(.62, -.28, .9, .42, 'feather2', .18)                  # observer quill
    jar(.8, .28, .9, 'star', .8, 'gold')                          # star ink
    stool(-.3, -.72, 'stardeep'); cushion(.55, -.72, 'moon')

def starweft_skydew_still():
    bench(1.85, 'wood', 'skydeep')
    S((-.55, .15, 1.18), (.3, .26, .3), 'copper', 0)              # condenser dome
    C((-.55, .15, 1.5), .1, .06, .16, 'brass', 7)
    L((-.55, .15, 1.42), (.25, .15, 1.42), .032, .032, 'copper', 6)  # coil arm
    for i in range(3):
        ring((-.25 + i*.22, .15, 1.28), .13, .028, 'copper', (0, math.pi/2, 0), maj=8)
    for i, x in enumerate((.18, .52, .82)):                       # sky_dew jars filling
        jar(x, -.05, .9, ('mist', 'glass', 'sky')[i], .95, 'brass')
    C((-.55, -.28, 1.02), .09, .07, .16, 'ember', 7)              # gentle burner
    book(-.05, -.3, .9, 'stardeep', .32, .24, -.1)                # blank dew ledger
    cushion(-.55, -.72, 'mist'); stool(.5, -.72, 'sky')

def starweft_starpip_perch():
    perch(.35, .05, 1.6, 'stardeep')
    ring((.35, .05, 1.72), .3, .09, 'owlbrown', maj=9)            # starpip nest
    for i, (dx, dy) in enumerate(((-.12, 0), (.12, .05), (0, -.13))):
        S((.35+dx, .05+dy, 1.78), (.11, .1, .13), 'star' if i != 1 else 'moon', 0)
    for i, x in enumerate((-.62, -.3)):                           # hanging star ornaments
        L((x, .2, 1.95), (x, .2, 1.5 - i*.22), .012, .012, 'rope', 4)
        S((x, .2, 1.42 - i*.22), (.13, .05, .13), 'gold' if i == 0 else 'star', 0)
    L((-.85, .2, 0), (-.85, .2, 1.95), .035, .03, 'darkwood', 5)
    L((-.9, .2, 1.95), (-.1, .2, 1.95), .028, .028, 'wood', 5)
    cushion(-.2, -.65, 'stardeep'); lantern(.84, -.45, .55, .8, 'moon', 'stardeep')

# ---- nimbus_camp: Lark, travelling cartographer (upside-down map) ----
def nimbus_upside_down_map_board():
    frame(1.8, 1.95, 'owlbrown')
    B((0, .24, 1.3), (1.45, .05, 1.15), 'paper', (0, 0, math.pi))  # map hung upside down
    B((0, .2, 1.3), (1.3, .03, .95), 'mist', (0, 0, math.pi))
    for i, (dx, dz) in enumerate(((-.45, 1.62), (-.1, 1.35), (.28, 1.5), (.5, 1.05))):
        S((dx, .17, dz), (.06, .04, .06), ('berry', 'gold', 'driftdeep', 'skydeep')[i], 0)
        if i:
            px, pz = ((- .45, 1.62), (-.1, 1.35), (.28, 1.5))[i-1]
            L((px, .17, pz), (dx, .17, dz), .016, .016, 'berry', 4)  # route string
    ring((-.52, .17, .98), .16, .03, 'brass', (math.pi/2, 0, 0), maj=9)  # compass rose
    S((-.52, .17, .98), (.05, .04, .05), 'gold', 0)
    for i, x in enumerate((-.5, .05, .6)):                         # rolled spare maps below
        L((x, -.3, .14), (x, -.3, .78), .09, .09, ('canvas', 'paper', 'mist')[i], 7)
        ring((x, -.3, .46), .095, .018, 'berry', maj=8)
    cushion(-.62, -.66, 'drift'); lantern(.8, -.45, .55, .8, 'glow', 'driftdeep')

def nimbus_camp_log_stand():
    bench(1.85, 'wood', 'driftdeep')
    B((-.32, .05, 1.0), (.85, .55, .07), 'paper', (math.radians(-16), 0, .03))  # camp log
    B((-.32, .02, .98), (.92, .6, .05), 'owlbrown', (math.radians(-16), 0, .03))
    for i in range(3):                                             # blank welcome strokes
        B((-.52 + i*.2, -.04, 1.06), (.1, .02, .28), 'driftdeep',
          (math.radians(-16), 0, (i-1)*.14))
    S((.55, .18, 1.08), (.24, .2, .22), 'copper', 0)               # traveller kettle
    C((.55, .18, 1.32), .11, .08, .09, 'brass', 7)
    for i, x in enumerate((.35, .72)):                             # guest mugs for finders
        C((x, -.25, .97), .09, .07, .14, 'cream' if i else 'drift', 7)
    stool(-.32, -.72, 'driftdeep'); cushion(.55, -.72, 'canvas')

def nimbus_driftglass_sorter():
    bench(1.9, 'palewood', 'driftdeep')
    for i, x in enumerate((-.62, 0, .62)):                         # sorting trays
        B((x, .02, .94), (.48, .55, .06), 'wood')
        for j in range(3):                                         # driftglass shards
            C((x + (j-1)*.13, (j % 2)*.18 - .08, 1.06), .02, .09, .2,
              ('drift', 'glass', 'mist')[(i + j) % 3], 5,
              (math.radians(12*(j-1)), 0, math.radians(18*(j-1))))
    jar(-.8, .3, .9, 'drift', .85, 'driftdeep')
    book(.78, -.28, .9, 'driftdeep', .32, .24, .1)                 # blank find ledger
    stool(-.4, -.72, 'drift'); cushion(.55, -.72, 'mist')

def nimbus_coppercoil_pack():
    for sx in (-1, 1):                                             # pack rack posts
        L((sx*.85, .28, 0), (sx*.85, .28, 1.85), .045, .04, 'darkwood', 5)
    L((-.92, .28, 1.85), (.92, .28, 1.85), .034, .034, 'wood', 5)
    B((-.42, .1, .62), (.68, .5, 1.1), 'owlbrown')                 # wayfarer pack
    B((-.42, -.18, .95), (.56, .08, .5), 'canvas')                 # pack flap
    L((-.75, .05, 1.28), (-.1, .05, 1.28), .14, .14, 'driftdeep', 7)  # bedroll on top
    ring((-.42, -.2, .62), .2, .035, 'copper', (math.pi/2, 0, 0), maj=9)  # copper coil
    perch(.55, -.05, 1.45)                                         # coppercoil perch
    ring((.55, -.05, 1.56), .26, .08, 'feather', maj=9)
    for i, (dx, dy) in enumerate(((-.1, 0), (.1, .04))):
        S((.55+dx, -.05+dy, 1.62), (.1, .09, .12), 'copper' if i else 'cream', 0)
    cushion(.05, -.68, 'owlbrown'); lantern(-.84, -.45, .55, .8, 'ember', 'darkwood')

PROPS = [
 ('aether_sail_pattern_frame', aether_sail_pattern_frame, 'Sail pattern frame with two return arrows, neither crossed out (aether_windhouse)'),
 ('aether_kite_silk_rack', aether_kite_silk_rack, 'Three shelves of kite-silk bolts tied with rope (aether_windhouse)'),
 ('aether_wind_vane_bench', aether_wind_vane_bench, 'Sailwright bench with wind vanes all turned home (aether_windhouse)'),
 ('aether_spoolfin_perch', aether_spoolfin_perch, 'Spoolfin perch nest, feather jar and spare mini-sail (aether_windhouse)'),
 ('starweft_lens_cradle', starweft_lens_cradle, 'Spare lens in a cradle tilted down beneath the branch (starweft_lens)'),
 ('starweft_star_chart_desk', starweft_star_chart_desk, 'Night chart desk with star beads and a blank next page (starweft_lens)'),
 ('starweft_skydew_still', starweft_skydew_still, 'Sky-dew condenser still with copper coil and filling jars (starweft_lens)'),
 ('starweft_starpip_perch', starweft_starpip_perch, 'Starpip perch nest under hanging star ornaments (starweft_lens)'),
 ('nimbus_upside_down_map_board', nimbus_upside_down_map_board, 'Map board hung upside down with route string and compass rose (nimbus_camp)'),
 ('nimbus_camp_log_stand', nimbus_camp_log_stand, 'Camp log stand with kettle and guest mugs for finders (nimbus_camp)'),
 ('nimbus_driftglass_sorter', nimbus_driftglass_sorter, 'Driftglass sorting trays with glass shards (nimbus_camp)'),
 ('nimbus_coppercoil_pack', nimbus_coppercoil_pack, 'Wayfarer pack rack with bedroll, copper coil and coppercoil perch (nimbus_camp)'),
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
kit, mat = 'hinterland_interiors_b2', 'HinterlandInteriorsB2Vertex'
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
    dict(kit=kit, generator='tools/build_hinterland_interiors_b2.py',
         tri_budget=TRI_BUDGET, props=rows), indent=2) + '\n')
print('DONE', len(all_rows), 'avg_bytes', sum(r['bytes'] for r in rows)//len(rows),
      'avg_tris', sum(r['tris'] for r in rows)//len(rows), flush=True)

if sheet_path:
    clear(); sheet_path.parent.mkdir(parents=True, exist_ok=True)
    for i, row in enumerate(all_rows):
        bpy.ops.import_scene.gltf(filepath=str(ROOT / 'art/models' / row['kit'] / (row['id'] + '.glb')))
        for ob in bpy.context.selected_objects:
            if ob.parent is None:
                ob.location = ((i % 4) * 3.6 - 5.4, -(i // 4) * 4.6 + 4.6, 0)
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
    cam = bpy.data.cameras.new('c'); cam.type = 'ORTHO'; cam.ortho_scale = 16.5
    co = bpy.data.objects.new('c', cam); co.location = (0, -26, 15)
    co.rotation_euler = (math.radians(62), 0, 0); sc.collection.objects.link(co); sc.camera = co
    sc.render.engine = 'CYCLES'; sc.cycles.samples = 8; sc.cycles.device = 'CPU'
    sc.render.resolution_x = 1900; sc.render.resolution_y = 1425
    sc.render.filepath = str(sheet_path); bpy.ops.render.render(write_still=True)
    print('SHEET', sheet_path, flush=True)
