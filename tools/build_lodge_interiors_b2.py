"""Lodge interiors batch 2: 2 area-specific props per lodge
(lodge_marsh/lodge_amber/lodge_glass/lodge_ember/lodge_star/
lodge_root), thinnest interior set at 2 bespoke GLBs each after
willowmere b2 (#271), tied to each lodge keeper trade (Reedmarsh
plank/stew, Amber vane/chime, Glasswater brewing/vial, Emberdeep
kiln/tonic, Starfall chart/orrery, Last Lantern lantern/shard)
with guest-facing second props; placed in-room by
scripts/lodge_b2_interior_props.gd in same slice. Lean avg
<=850 tris/prop target ~600. Blank labels only, lantern motif,
weather fixed per region, no player weather bells, Chorling
perch open (never caged), no frog ally props.
Run: blender --background --factory-startup --python tools/build_lodge_interiors_b2.py -- [--sheet /abs/sheet.png]
Writes art/models/lodge_interiors_b2/ (+MANIFEST.json). Z up, -Y
faces game camera, pivot base centre, metres, <=2.2m tall, one
mesh + ONE vertex-colour material (COLOR_0 only).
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
random.seed(12245)
PAL = dict(reed='7a9a4e', reeddeep='4a6e34', reedpale='c9d49a',
           marsh='3e7a6e', marshdeep='2a5548', teal='5ea89a',
           shell='f2e4c8', shellpink='e8b8a8', shelldeep='c98a72',
           lily='e8a8c0', lilypale='f5d4e2', leaf='4a8a5e',
           leaf2='7ab87a', peat='5a4632', darkwood='4a3620',
           wood='9a7a52', palewood='c8a878', rope='c8a878',
           amber='ffb84e', glow='ffe9b0', gold='e8b84e',
           heron='8aa8b8', herondeep='5a7a8e', feather='c9d4dc',
           egg='fdf6ec', clay='b8704e', cream='f5ead2',
           paper='fff8e6', iron='4a4f58', stone='8a8f96',
           water='7fb8c9', seed='e8d28a', sprout='9ad47a')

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
def lantern(x, y, z, s=1.0, glow='glow', cap='reeddeep'):
    C((x, y, z+.22*s), .15*s, .07*s, .13*s, cap, 6)
    S((x, y, z), (.13*s, .11*s, .16*s), glow, 0)
    C((x, y, z-.2*s), .11*s, .09*s, .08*s, cap, 6)

def jar(x, y, z, c, s=1.0, lid='shelldeep'):
    C((x, y, z+.13*s), .085*s, .072*s, .26*s, c, 7)
    C((x, y, z+.28*s), .088*s, .088*s, .045*s, lid, 7)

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

def bench(w=2.2, top='wood', front='marsh'):
    B((0, .05, .86), (w, .9, .09), top)
    for sx in (-1, 1):
        B((sx*(w/2-.14), .05, .42), (.12, .78, .84), front)
    B((0, -.34, .46), (w-.3, .04, .6), front)

def basket(x, y, z, s=1.0, c='rope'):
    C((x, y, z), .3*s, .2*s, .34*s, c, 8)
    ring((x, y, z+.18*s), .3*s, .028*s, 'darkwood', maj=9)

def reed_bundle(x, y, z, h=1.1, c='reed'):
    for dx, dy in ((-.06, 0), (.06, .03), (0, -.06)):
        L((x+dx, y+dy, z), (x+dx*1.8, y+dy*1.8, z+h), .022, .012, c, 4)
    ring((x, y, z+h*.32), .085, .02, 'rope', maj=8)

def lily(x, y, z, s=1.0, c='lily'):
    C((x, y, z), .16*s, .05*s, .1*s, c, 7)
    S((x, y, z+.06*s), (.06*s, .06*s, .05*s), 'glow', 0)


PAL.update(dict(amberdeep='b8722e', resin='e89a3e', honey='f5c86e',
  glass='a8d8dc', glassdeep='4e8a96', mist='dceef0', aqua='6ec8c0',
  ember='e86a3e', emberdeep='8a3a28', coal='3a3438', ash='b8b0a8',
  glaze='c85a4e', star='8a9ad8', stardeep='3e4a7a', night='2e3a5e',
  meteor='7a7a8e', silver='d8dce8', root='6e4e32', rootdeep='3e2c1e',
  lantern='ffb84e', quilt='c86a7a', quilt2='7a9ac8', moss='6e9a5e'))
# ---- lodge_marsh: Reedmarsh Lodge, plank + stew keeper ----
def marsh_wader_drying_rack():
    frame(1.95, 1.9, 'darkwood')
    L((-0.9, 0.28, 1.45), (0.9, 0.28, 1.45), .028, .028, 'palewood', 5)
    for i, x in enumerate((-.62, 0, .62)):  # guest wader boots hung to dry
        for sx in (-1, 1):
            L((x+sx*.11, .2, 1.44), (x+sx*.11, .14, .82), .075, .065,
              ('marsh', 'reeddeep', 'marshdeep')[i], 6)
            B((x+sx*.11, .02, .78), (.15, .34, .1), 'peat')
        ring((x, .18, 1.42), .16, .022, 'rope', maj=8)
    B((0, .1, .42), (1.95, .55, .07), 'wood')
    for i, x in enumerate((-.6, -.2, .2, .6)):
        jar(x, .1, .46, ('reed', 'lily', 'seed', 'teal')[i], .9, 'darkwood')
    basket(-.78, -.5, .2, .85, 'reed'); cushion(.55, -.68, .14, 'marsh', .27)

def marsh_lily_tea_cart():
    B((0, .05, .82), (1.95, .85, .09), 'palewood')
    B((0, .05, .38), (1.8, .72, .07), 'marsh')
    for sx in (-1, 1):
        for sy in (-1, 1):
            L((sx*.85, sy*.32, .78), (sx*.85, sy*.32, .18), .035, .03, 'darkwood', 5)
        ring((sx*.85, .42, .21), .17, .04, 'darkwood', rot=(0, math.radians(90), 0), maj=9)
        ring((sx*.85, -.32, .21), .17, .04, 'darkwood', rot=(0, math.radians(90), 0), maj=9)
    L((.98, .05, .82), (1.12, .05, 1.05), .028, .024, 'wood', 5)
    C((-.5, .08, 1.12), .32, .24, .5, 'clay', 8)
    C((-.5, .08, 1.42), .26, .18, .09, 'reeddeep', 8)
    S((-.5, .08, 1.5), (.065,)*3, 'amber', 0)
    for i, x in enumerate((.18, .48, .78)):
        C((x, -.16, .92), .085, .06, .11, ('shell', 'shellpink', 'shell')[i], 7)
    lily(.45, .3, .92, .95); lily(-.85, -.28, .9, .8, 'lilypale')
    jar(-.55, .05, .42, 'peat', 1.0, 'reeddeep'); jar(.1, .05, .42, 'lily', .95, 'darkwood')
    basket(.68, .05, .58, .8, 'reed')

# ---- lodge_amber: Amber Lodge, vane + chime keeper ----
def amber_resin_lamp_stand():
    for sx in (-1, 1):
        L((sx*.78, .28, 0), (sx*.68, .2, 1.0), .045, .04, 'darkwood', 5)
        L((sx*.78, -.4, 0), (sx*.68, .2, 1.0), .03, .026, 'wood', 5)
    B((0, .08, 1.02), (1.65, .78, .08), 'wood')
    for i, x in enumerate((-.55, 0, .55)):  # resin lamps
        C((x, .08, 1.16), .17, .12, .2, 'amberdeep', 7)
        S((x, .08, 1.38), (.13, .11, .17), ('glow', 'honey', 'amber')[i], 0)
        C((x, .08, 1.58), .14, .06, .12, 'darkwood', 6)
    for i, x in enumerate((-.6, -.2, .2, .6)):
        S((x, -.32, .55), (.11, .09, .13), ('resin', 'honey', 'amber', 'resin')[i], 0)
    B((0, -.05, .42), (1.7, .6, .07), 'amberdeep')
    jar(-.72, -.5, 0, 'resin', 1.0, 'darkwood'); cushion(.6, -.68, .14, 'honey', .26)

def amber_travel_cloak_stand():
    frame(1.9, 1.95, 'darkwood')
    for i, x in enumerate((-.6, 0, .6)):  # guest travel cloaks, amber clasps
        C((x, .16, 1.28), .3, .1, 1.15, ('amberdeep', 'quilt', 'reeddeep')[i], 7)
        S((x, .02, 1.78), (.09, .06, .09), 'honey', 0)
        L((x, .28, 1.95), (x, .2, 1.86), .014, .012, 'rope', 4)
    B((0, .1, .42), (1.9, .55, .07), 'wood')
    for i, x in enumerate((-.62, 0, .62)):  # boot pairs below
        for sx in (-1, 1):
            B((x+sx*.12, -.02, .56), (.16, .36, .12), 'peat')
            L((x+sx*.12, .1, .6), (x+sx*.12, .1, .82), .07, .06, 'darkwood', 6)
    basket(-.8, -.55, .2, .8, 'rope'); cushion(.62, -.68, .14, 'amber', .26)

# ---- lodge_glass: Glasswater Lodge, brewing + vial keeper ----
def glass_stillwater_filter_stand():
    frame(1.9, 1.95, 'glassdeep')
    C((-.45, .15, 1.55), .34, .24, .55, 'glass', 8)   # upper filter vessel
    C((-.45, .15, 1.86), .27, .2, .1, 'glassdeep', 8)
    S((-.45, .15, 1.5), (.24, .2, .16), 'aqua', 0)
    L((-.45, .15, 1.28), (-.45, .05, 1.02), .035, .028, 'silver', 5)
    C((-.45, .02, .78), .3, .22, .46, 'mist', 8)      # lower stillwater jar
    S((-.45, .02, .82), (.2, .17, .13), 'water', 0)
    B((0, .1, .46), (1.9, .55, .07), 'palewood')
    for i, x in enumerate((.25, .58, .85)):
        jar(x, .1, .5, ('aqua', 'glass', 'mist')[i], 1.0, 'glassdeep')
    for i, x in enumerate((.3, .62)):
        C((x, .12, 1.25), .11, .08, .42, ('glass', 'aqua')[i], 7)
        S((x, .12, 1.5), (.07, .06, .09), 'glow', 0)
    cushion(-.55, -.68, .14, 'glass', .27); basket(.72, -.55, .2, .8, 'rope')

def glass_mist_vial_warmer():
    bench(1.95, 'palewood', 'glassdeep')
    C((-.5, .08, 1.06), .36, .28, .32, 'iron', 8)     # warmer basin
    S((-.5, .08, 1.24), (.28, .23, .08), 'mist', 0)
    for dx, dy in ((-.16, .05), (.14, -.08), (0, .16)):
        C((-.5+dx, .08+dy, 1.36), .085, .065, .3, 'glass', 7)
        S((-.5+dx, .08+dy, 1.54), (.055, .05, .07), 'aqua', 0)
    lantern(.55, .25, 1.28, .9, 'mist', 'glassdeep')
    L((.55, .25, .9), (.55, .25, 1.06), .026, .024, 'darkwood', 5)
    for i, x in enumerate((.3, .62, .88)):
        jar(x, -.22, .9, ('glass', 'aqua', 'mist')[i], .85, 'silver')
    stool(-.35, -.85, 'glass'); cushion(.55, -.85, .15, 'mist', .26)

# ---- lodge_ember: Emberdeep Lodge, kiln + tonic keeper ----
def ember_coal_scupper_stand():
    for sx in (-1, 1):
        L((sx*.8, .28, 0), (sx*.7, .2, .95), .048, .042, 'iron', 5)
        L((sx*.8, -.42, 0), (sx*.7, .2, .95), .032, .028, 'darkwood', 5)
    C((0, .08, 1.12), .72, .5, .42, 'emberdeep', 8)   # coal scupper
    ring((0, .08, 1.34), .7, .045, 'iron', maj=11)
    for i, (dx, dy) in enumerate(((-.35, .05), (-.1, -.18), (.18, .14), (.42, -.05), (0, .28))):
        S((dx, .08+dy, 1.38), (.15, .13, .11), ('coal', 'ember', 'coal', 'ash', 'ember')[i], 0)
    L((.62, -.2, 1.25), (.95, -.55, .75), .03, .024, 'wood', 5)  # shovel
    B((1.0, -.62, .62), (.3, .34, .05), 'iron', (0.5, 0, -0.4))
    B((0, -.05, .4), (1.75, .65, .07), 'darkwood')
    for i, x in enumerate((-.6, -.2, .2, .6)):
        S((x, -.05, .55), (.14, .12, .1), ('coal', 'ash', 'ember', 'coal')[i], 0)
    cushion(-.65, -.75, .14, 'ember', .26)

def ember_ash_glaze_shelf():
    frame(1.95, 1.9, 'emberdeep')
    for z in (.48, 1.08):
        B((0, .14, z), (1.95, .52, .07), 'wood')
    for r, z in enumerate((.52, 1.12)):
        for i, x in enumerate((-.68, -.23, .23, .68)):  # glazed kiln ware
            C((x, .14, z+.13), .14, .1, .26,
              ('glaze', 'ash', 'ember', 'clay', 'ash', 'glaze', 'honey', 'emberdeep')[(r*4+i)], 7)
            C((x, .14, z+.28), .11, .13, .05, 'cream', 7)
    lantern(0, -.5, .58, .85, 'amber', 'emberdeep')
    L((0, -.5, 0), (0, -.5, .38), .026, .024, 'iron', 5)
    jar(-.8, -.45, 0, 'ash', 1.0, 'emberdeep'); cushion(.62, -.68, .14, 'glaze', .26)

# ---- lodge_star: Starfall Lodge, chart + orrery keeper ----
def star_meteor_shard_case():
    bench(1.95, 'darkwood', 'stardeep')
    B((-.4, .05, .98), (1.05, .68, .1), 'night')       # display case base
    for i, (dx, dy, h) in enumerate(((-.3, .08, .5), (0, -.1, .68), (.3, .1, .42))):
        C((-.4+dx, .05+dy, 1.03+h/2), .16, .03, h,
          ('meteor', 'star', 'silver')[i], 6, (0.12*(i-1), 0.1, 0))
        S((-.4+dx, .05+dy, 1.08), (.13, .11, .06), 'glow', 0)
    for sx in (-1, 1):
        L((-.4+sx*.52, .38, .95), (-.4+sx*.52, .38, 1.85), .03, .026, 'silver', 5)
    L((-.98, .38, 1.88), (.18, .38, 1.88), .028, .028, 'silver', 5)
    B((.62, .28, .94), (.55, .4, .06), 'stardeep')     # blank star chart
    B((.62, .28, .98), (.5, .35, .04), 'paper')
    for dx, dy in ((-.15, .08), (.05, -.06), (.16, .1)):
        S((.62+dx, .28+dy, 1.02), (.035,)*3, 'star', 0)
    jar(.78, -.25, .9, 'star', .9, 'night')
    stool(-.35, -.85, 'star'); cushion(.55, -.85, .15, 'night', .26)

def star_night_watch_perch():
    for sx in (-1, 1):  # open Chorling night-watch perch, never caged
        L((sx*.85, .3, 0), (sx*.85, .3, 1.85), .045, .04, 'stardeep', 5)
        L((sx*.85, -.45, 0), (sx*.85, .3, 1.0), .03, .026, 'darkwood', 5)
    L((-1.0, .3, 1.88), (1.0, .3, 1.88), .04, .04, 'silver', 5)
    L((-.62, .3, 1.3), (.62, .3, 1.3), .032, .032, 'palewood', 5)
    basket(0, .3, 1.02, 1.05, 'stardeep')
    cushion(0, .3, 1.22, 'night', .24)
    for sx in (-1, 1):
        L((sx*.85, .3, 1.85), (sx*.85, .05, 1.62), .012, .012, 'rope', 4)
        lantern(sx*.85, .02, 1.42, .8, 'mist', 'stardeep')
        S((sx*.45, .3, 1.95), (.06,)*3, 'glow', 0)     # star beads
    B((0, -.15, .05), (2.1, .95, .1), 'night')
    B((0, -.15, .11), (1.8, .7, .03), 'stardeep')
    cushion(-.5, -.72, .14, 'star', .26)

# ---- lodge_root: Last Lantern Lodge, lantern + shard keeper ----
def root_guest_lantern_shelf():
    frame(1.95, 1.9, 'rootdeep')
    for z in (.48, 1.08):
        B((0, .14, z), (1.95, .52, .07), 'root')
    for r, z in enumerate((.72, 1.32)):
        for i, x in enumerate((-.68, -.23, .23, .68)):  # guest lanterns ready
            lantern(x, .12, z, .82, ('glow', 'amber', 'honey', 'glow')[(i+r) % 4],
                    ('rootdeep', 'moss', 'emberdeep', 'darkwood')[(i+r) % 4])
    jar(-.8, -.45, 0, 'lantern', 1.0, 'rootdeep')
    basket(.75, -.5, .2, .85, 'root'); cushion(0, -.72, .14, 'moss', .28)

def root_rootheart_quilt_rack():
    frame(1.9, 1.95, 'rootdeep')
    L((-0.9, 0.28, 1.5), (0.9, 0.28, 1.5), .028, .028, 'root', 5)
    for i, x in enumerate((-.58, 0, .58)):  # guest quilts, root-heart patches
        B((x, .18, 1.02), (.5, .07, .95), ('quilt', 'quilt2', 'moss')[i])
        B((x, .13, 1.1), (.3, .04, .34), ('cream', 'honey', 'quilt')[i])
        S((x, .1, 1.1), (.09, .04, .11), 'lantern', 0)
        B((x, .18, .58), (.5, .07, .1), ('quilt2', 'quilt', 'cream')[i])
    B((0, .1, .4), (1.9, .55, .07), 'root')
    for i, x in enumerate((-.6, -.2, .2, .6)):
        cushion(x, .08, .55, ('quilt', 'moss', 'quilt2', 'honey')[i], .2)
    lantern(-.82, -.5, .55, .85, 'glow', 'rootdeep')
    L((-.82, -.5, 0), (-.82, -.5, .34), .026, .024, 'rootdeep', 5)
    cushion(.6, -.68, .14, 'quilt', .26)

PROPS = [
 ('marsh_wader_drying_rack', marsh_wader_drying_rack, 'Guest wader drying rack with reed jars (lodge_marsh)'),
 ('marsh_lily_tea_cart', marsh_lily_tea_cart, 'Lily tea cart with peat urn and shell cups (lodge_marsh)'),
 ('amber_resin_lamp_stand', amber_resin_lamp_stand, 'Resin lamp stand with amber lumps (lodge_amber)'),
 ('amber_travel_cloak_stand', amber_travel_cloak_stand, 'Guest travel cloak stand with amber clasps and boots (lodge_amber)'),
 ('glass_stillwater_filter_stand', glass_stillwater_filter_stand, 'Stillwater filter stand with glass vessels (lodge_glass)'),
 ('glass_mist_vial_warmer', glass_mist_vial_warmer, 'Mist vial warmer bench with glass vials (lodge_glass)'),
 ('ember_coal_scupper_stand', ember_coal_scupper_stand, 'Coal scupper stand with shovel and embers (lodge_ember)'),
 ('ember_ash_glaze_shelf', ember_ash_glaze_shelf, 'Ash-glaze kiln ware shelf (lodge_ember)'),
 ('star_meteor_shard_case', star_meteor_shard_case, 'Meteor shard display case with blank star chart (lodge_star)'),
 ('star_night_watch_perch', star_night_watch_perch, 'Open Chorling night-watch perch with star lanterns (lodge_star)'),
 ('root_guest_lantern_shelf', root_guest_lantern_shelf, 'Guest lantern shelf, lanterns ready (lodge_root)'),
 ('root_rootheart_quilt_rack', root_rootheart_quilt_rack, 'Root-heart guest quilt rack with cushions (lodge_root)'),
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
kit, mat = 'lodge_interiors_b2', 'LodgeB2Vertex'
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
    dict(kit=kit, generator='tools/build_lodge_interiors_b2.py',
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
