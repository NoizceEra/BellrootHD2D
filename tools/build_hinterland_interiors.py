"""Hinterland interiors enrichment kit, batch 1: 2 area-specific props
per thin hinterland room (bramble_cabin/clover_pavilion/oldroot_shrine
Chimecross trio + moonreed_hut/shellsong_vault/tideglass_lodge
Willowmere trio), tied to each resident in
scripts/hinterland_residents.gd (Alder keeper, Pippa seed gardener,
Sedge wayside keeper, Nerin reedweaver, Tallow shell archivist,
Mallow marsh host). Hinterland rooms were audited thin (one clue
pedestal, docs/AGENT_COORDINATION.md interior queue); placed in-room
by scripts/hinterland_interior_props.gd in the same slice. Cloudgrove
trio (aether_windhouse/starweft_lens/nimbus_camp) is batch 2.
Lean by design (quality ratchet: kit avg bytes regressed on main):
chunky silhouettes, low segment counts, ~650 tris/prop target.
Blank labels/charts only (no text/numerals), lantern motif, weather
fixed per region, no player weather bells.
Run: blender --background --factory-startup --python tools/build_hinterland_interiors.py -- [--sheet /abs/sheet.png]
Writes art/models/hinterland_interiors/ (+MANIFEST.json). Z up, -Y faces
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
           berry='b84a6a', moss='7ab87a', mossdeep='3f7a52', clover='8ad86a',
           cloverdeep='3a8a4a', petal='f4a8c8', moonreed='b8cce8',
           reeddeep='4a7a6a', tide='5ab8c8', tidedeep='2a6a7a',
           tideglass='9ee7d8', shellpink='f4c8b8', shelldeep='a86a5a')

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

# ---- bramble_cabin: Alder, woodland keeper (seed tally, wickbun) ----
def bramble_seed_tally_board():
    frame(2.1, 1.95)
    B((0, .24, 1.28), (1.7, .06, 1.25), 'palewood')            # tally board
    for r in range(3):                                          # blank tally rows
        for i in range(4):
            B((-.6 + i * .4, .2, 1.62 - r * .34), (.07, .03, .22),
              'berry' if (i + r) % 3 == 0 else 'darkwood', (0, 0, (i - 1.5) * .06))
    for i, x in enumerate((-.62, 0, .62)):                       # seed pouches below
        S((x, -.18, .34), (.27, .22, .34), ('moss', 'berry', 'clover')[i], 0)
        C((x, -.18, .68), .09, .12, .12, 'rope', 6)
    C((.92, -.5, .24), .3, .23, .48, 'feather', 8)              # bark basket
    for i in range(3):
        L((.82 + i * .1, -.5, .44), (.78 + i * .13, -.52, .86), .035, .03, 'darkwood', 5)
    cushion(-.85, -.68, .14, 'moss', .29)
    lantern(1.3, -.3, .55, .8, 'glow', 'mossdeep')
    L((1.3, -.3, 0), (1.3, -.3, .34), .026, .024, 'darkwood', 5)

def bramble_keeper_tool_wall():
    frame(2.15, 2.0)
    for i, x in enumerate((-.78, -.26, .26)):                    # keeper tools
        L((x, .22, 1.86), (x, .22, 1.18), .028, .024, 'wood', 5)
        B((x, .22, 1.05), (.2, .04, .3), 'iron' if i != 1 else 'berry')
    # wickbun nest shelf on the right: woven ring + warm eggs
    B((.82, .05, .92), (.78, .62, .07), 'wood')
    ring((.82, .02, 1.08), .27, .09, 'feather', maj=9)
    for i, (dx, dy) in enumerate(((-.12, 0), (.12, .05), (0, -.13))):
        S((.82 + dx, .02 + dy, 1.12), (.11, .1, .13), 'cream' if i != 1 else 'berry', 0)
    for i, x in enumerate((-.7, -.15, .4)):                      # firewood stack
        L((x - .28, -.48, .16 + (i == 1) * .26), (x + .28, -.48, .16 + (i == 1) * .26),
          .14, .13, 'darkwood' if i != 1 else 'feather', 7)
    cushion(.85, -.7, .14, 'berry', .28)
    lantern(-1.3, -.3, .55, .8, 'glow', 'darkwood')
    L((-1.3, -.3, 0), (-1.3, -.3, .34), .026, .024, 'darkwood', 5)

# ---- clover_pavilion: Pippa, seed gardener (missing season) ----
def clover_seed_sorting_table():
    bench(2.25, 'palewood', 'cloverdeep')
    for i, x in enumerate((-.72, -.24, .24, .72)):               # sorting trays
        B((x, .02, .94), (.4, .52, .06), 'wood')
        S((x, .02, .99), (.15, .19, .05),
          ('clover', 'petal', 'gold', 'moss')[i], 0)             # seed mounds
    for i, x in enumerate((-.5, .05, .6)):                       # seed jars, back row
        jar(x, .3, .9, ('petal', 'clover', 'cream')[i], .8, 'cloverdeep')
    book(-.92, -.3, .9, 'cloverdeep', .34, .25, .1)              # blank season ledger
    stool(-.4, -.85, 'petal'); cushion(.55, -.85, .15, 'clover', .29)

def clover_petal_planters():
    for sx in (-1, 1):
        L((sx * 1.02, .28, 0), (sx * 1.02, .28, 1.9), .045, .04, 'darkwood', 5)
    for z in (.5, 1.08, 1.66):
        B((0, .16, z), (2.15, .52, .07), 'wood')
    for r, z in enumerate((.54, 1.12, 1.7)):                     # petal-tent seedlings
        for i, x in enumerate((-.66, 0, .66)):
            C((x, .14, z + .11), .17, .13, .22, 'berry' if (i + r) % 2 else 'feather', 7)
            C((x, .14, z + .34), .02, .16, .26,
              ('clover', 'petal', 'moss')[(i + r) % 3], 6)       # sprout cone
    cushion(-.8, -.62, .14, 'petal', .29)
    lantern(1.3, -.3, .55, .8, 'petal', 'cloverdeep')
    L((1.3, -.3, 0), (1.3, -.3, .34), .026, .024, 'darkwood', 5)

# ---- oldroot_shrine: Sedge, wayside keeper (root calendar) ----
def oldroot_calendar_ring():
    for sx in (-1, 1):                                           # root posts
        L((sx * .95, .3, 0), (sx * .82, .3, 1.95), .07, .05, 'darkwood', 6)
        L((sx * .95, .3, .5), (sx * 1.25, -.35, 0), .04, .03, 'feather', 5)
    ring((0, .3, 1.32), .72, .07, 'mossdeep', (math.pi / 2, 0, 0), maj=12)
    ring((0, .3, 1.32), .5, .045, 'palewood', (math.pi / 2, 0, .4), maj=11)
    for i in range(8):                                           # season beads, one gap
        if i == 5:
            continue                                             # the missing season
        a = i * math.tau / 8
        S((.72 * math.cos(a), .3, 1.32 + .72 * math.sin(a)), (.09,) * 3,
          ('clover', 'gold', 'berry', 'mist')[i % 4], 0)
    S((0, .3, 1.32), (.16, .1, .16), 'gold', 0)                  # root-heart hub
    B((0, -.15, .05), (1.7, .6, .1), 'stone')                    # shrine step
    for i, x in enumerate((-.55, .55)):
        jar(x, -.15, .1, 'moss', .75, 'gold')
    cushion(-.95, -.7, .14, 'mossdeep', .28)

def oldroot_offering_shelf():
    B((0, .3, 1.0), (1.95, .14, 2.0), 'mossdeep')                # mossy back
    for sx in (-1, 1):
        B((sx * .97, .12, 1.0), (.1, .5, 2.0), 'darkwood')
    B((0, .12, 2.04), (2.05, .55, .1), 'darkwood')
    for z in (.6, 1.16, 1.7):
        B((0, .1, z), (1.9, .44, .06), 'palewood')
    for r, z in enumerate((.63, 1.19, 1.73)):                    # travellers' offerings
        for i, x in enumerate((-.62, 0, .62)):
            c = ('cream', 'berry', 'gold', 'mist', 'clover')[(i + r * 2) % 5]
            if (i + r) % 2:
                jar(x, .08, z, c, .85, 'darkwood')
            else:
                S((x, .08, z + .13), (.15, .13, .15), c, 0)
    B((0, -.5, .03), (1.6, .55, .05), 'moss')                    # moss mat
    cushion(-.55, -.78, .15, 'moss', .3); cushion(.6, -.78, .15, 'cream', .29)

# ---- moonreed_hut: Nerin, reedweaver (high-water thread) ----
def moonreed_loom_frame():
    frame(2.2, 2.05, 'reeddeep')
    B((0, .26, 1.52), (1.85, .05, .5), 'moonreed')               # woven reed cloth
    for i in range(5):                                           # tide stripes in cloth
        B((-.72 + i * .36, .23, 1.52), (.14, .03, .46),
          'tide' if i % 2 else 'cream')
    B((0, .26, 1.14), (1.85, .05, .22), 'tide')
    for i, x in enumerate((-.66, -.22, .22, .66)):               # warp threads
        L((x, .26, 1.78), (x, .26, .62), .012, .012, 'cream', 4)
    for i, x in enumerate((-.7, 0, .7)):                         # reed bundles below
        C((x, -.3, .3), .2, .15, .6, 'reed' if i != 1 else 'moonreed', 7)
        ring((x, -.3, .42), .19, .02, 'tide', maj=8)
    cushion(-.95, -.72, .14, 'moonreed', .29)
    lantern(1.32, -.3, .55, .8, 'mist', 'reeddeep')
    L((1.32, -.3, 0), (1.32, -.3, .34), .026, .024, 'darkwood', 5)

def moonreed_tide_thread_rack():
    frame(2.1, 1.95, 'darkwood')
    for r, z in enumerate((1.62, 1.14, .66)):                    # thread rows = tide marks
        L((-1.0, .26, z), (1.0, .26, z), .025, .025, 'wood', 5)
        for i, x in enumerate((-.72, -.24, .24, .72)):
            C((x, .26, z - .16), .1, .085, .24,
              ('tide', 'cream', 'moonreed', 'shellpink')[(i + r) % 4], 6)
    B((0, -.35, .04), (1.8, .6, .07), 'reed')                    # reed mat
    stool(-.55, -.8, 'tide'); cushion(.6, -.8, .15, 'moonreed', .29)

# ---- shellsong_vault: Tallow, shell archivist (undated guest) ----
def shellsong_tablet_shelf():
    B((0, .3, 1.0), (2.0, .14, 2.0), 'shelldeep')                # shell-dome back
    for sx in (-1, 1):
        B((sx * 1.0, .12, 1.0), (.1, .5, 2.0), 'darkwood')
    C((0, .18, 2.0), .55, .2, .2, 'shellpink', 8)              # shell crest
    for z in (.58, 1.14, 1.68):
        B((0, .1, z), (1.95, .44, .06), 'palewood')
    for r, z in enumerate((.61, 1.17, 1.71)):                    # blank shell tablets
        for i, x in enumerate((-.66, -.22, .22, .66)):
            B((x, .1, z + .17), (.3, .05, .34),
              ('cream', 'shellpink', 'mist')[(i + r) % 3], (0, 0, (i - 1.5) * .05))
    cushion(-.55, -.78, .15, 'shellpink', .3); cushion(.6, -.78, .15, 'cream', .29)

def shellsong_listening_shells():
    bench(2.2, 'palewood', 'shelldeep')
    for i, x in enumerate((-.7, 0, .7)):                         # listening shells on stands
        L((x, .12, .9), (x, .12, 1.22), .03, .026, 'brass', 5)
        S((x, .05, 1.42), (.26, .2, .3),
          ('shellpink', 'cream', 'mist')[i], 0)
        C((x, -.1, 1.3), .16, .05, .24, 'shelldeep', 7, (math.radians(55), 0, 0))
    book(.85, -.28, .9, 'shelldeep', .36, .27, -.12)             # blank guest archive
    jar(-.95, -.25, .9, 'mist', .85, 'shellpink')
    stool(-.35, -.85, 'shellpink'); cushion(.6, -.85, .15, 'mist', .29)

# ---- tideglass_lodge: Mallow, marsh host (guestbook, journeys) ----
def tideglass_guestbook_stand():
    bench(2.2, 'wood', 'tidedeep')
    B((-.35, .05, 1.02), (.85, .55, .07), 'cream', (math.radians(-18), 0, .04))
    B((-.35, .02, 1.0), (.92, .6, .05), 'tidedeep', (math.radians(-18), 0, .04))
    L((-.35, .28, .9), (-.35, .28, 1.18), .035, .03, 'darkwood', 5)
    for i in range(3):                                           # blank journey strokes
        B((-.55 + i * .2, -.06, 1.08), (.1, .02, .3), 'tide',
          (math.radians(-18), 0, (i - 1) * .15))
    jar(.55, .22, .9, 'tideglass', .95, 'gold')                  # tideglass jar
    C((.55, .22, 1.32), .05, .01, .14, 'mist', 6)
    for i, x in enumerate((.88, .88)):                           # guest mugs
        C((x, -.18 + i * .34, .97), .09, .07, .14, 'cream' if i else 'tide', 7)
    stool(-.35, -.85, 'tide'); cushion(.6, -.85, .15, 'tidedeep', .29)

def tideglass_host_tea_shelf():
    for sx in (-1, 1):                                           # stilt posts
        L((sx * 1.0, .28, 0), (sx * 1.0, .28, 1.92), .05, .045, 'darkwood', 6)
        L((sx * 1.0, -.4, 0), (sx * 1.0, .28, .8), .035, .03, 'wood', 5)
    for z in (.55, 1.12, 1.68):
        B((0, .16, z), (2.12, .52, .07), 'wood')
    for i, x in enumerate((-.62, 0, .62)):                       # marsh tea jars
        jar(x, .16, 1.72, ('tide', 'mist', 'tideglass')[i], .95, 'gold')
    S((-.45, .1, 1.32), (.26, .22, .24), 'tidedeep', 0)          # kettle
    C((-.45, .1, 1.56), .12, .09, .1, 'brass', 7)
    for i, x in enumerate((.18, .52, .86)):                      # guest cups
        C((x, .05, 1.22), .1, .075, .15, ('cream', 'tide', 'shellpink')[i], 7)
    for i, x in enumerate((-.6, 0, .6)):                         # folded guest quilts
        B((x, .14, .72), (.5, .42, .26), ('tide', 'cream', 'tidedeep')[i])
    cushion(-.8, -.62, .14, 'tide', .29)
    lantern(1.3, -.3, .55, .8, 'mist', 'tidedeep')
    L((1.3, -.3, 0), (1.3, -.3, .34), .026, .024, 'darkwood', 5)

PROPS = [
 ('bramble_seed_tally_board', bramble_seed_tally_board, 'Seed tally board with blank tally rows, seed pouches and bark basket (bramble_cabin)'),
 ('bramble_keeper_tool_wall', bramble_keeper_tool_wall, 'Keeper tool wall with wickbun nest shelf and firewood stack (bramble_cabin)'),
 ('clover_seed_sorting_table', clover_seed_sorting_table, 'Seed sorting trays, seed jars and blank season ledger (clover_pavilion)'),
 ('clover_petal_planters', clover_petal_planters, 'Three shelves of petal-tent seedlings in bark pots (clover_pavilion)'),
 ('oldroot_calendar_ring', oldroot_calendar_ring, 'Root calendar rings with season beads and one missing-season gap (oldroot_shrine)'),
 ('oldroot_offering_shelf', oldroot_offering_shelf, 'Moss-backed shelf of travellers offerings over a moss mat (oldroot_shrine)'),
 ('moonreed_loom_frame', moonreed_loom_frame, 'Reed loom with tide-striped woven cloth, warp threads and reed bundles (moonreed_hut)'),
 ('moonreed_tide_thread_rack', moonreed_tide_thread_rack, 'Thread spool rack in tide-mark rows over a reed mat (moonreed_hut)'),
 ('shellsong_tablet_shelf', shellsong_tablet_shelf, 'Shell-crested shelf of blank shell tablets (shellsong_vault)'),
 ('shellsong_listening_shells', shellsong_listening_shells, 'Listening shells on brass stands with blank guest archive (shellsong_vault)'),
 ('tideglass_guestbook_stand', tideglass_guestbook_stand, 'Guestbook stand with blank journey strokes, tideglass jar and guest mugs (tideglass_lodge)'),
 ('tideglass_host_tea_shelf', tideglass_host_tea_shelf, 'Stilt-post host shelf: marsh tea jars, kettle, guest cups and folded quilts (tideglass_lodge)'),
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
kit, mat = 'hinterland_interiors', 'HinterlandInteriorsVertex'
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
    dict(kit=kit, generator='tools/build_hinterland_interiors.py',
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
