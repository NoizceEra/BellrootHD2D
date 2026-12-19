"""Hinterland interiors batch 3: 2 more resident-trade props per
batch-1 hinterland room (bramble_cabin/clover_pavilion/
oldroot_shrine/moonreed_hut/shellsong_vault/tideglass_lodge),
thinnest interior set at 2 bespoke GLBs each after lodge b2
(#280), tied to each resident (Alder woodland keeper, Pippa seed
gardener, Sedge wayside keeper, Nerin reedweaver, Tallow shell
archivist, Mallow marsh host) and room chorling; placed in-room
by scripts/hinterland_b3_interior_props.gd in same slice. Lean
avg <=850 tris/prop target ~550. Blank labels/charts only,
weather fixed per region, no player weather bells, Chorling
perch open (never caged), no frog ally props.
Run: blender --background --factory-startup --python tools/build_hinterland_interiors_b3.py -- [--sheet /abs/sheet.png]
Writes art/models/hinterland_interiors_b3/ (+MANIFEST.json). Z up,
-Y faces game camera, pivot base centre, metres, <=2.2m tall,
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
random.seed(12283)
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



PAL.update(dict(bramble='5e7a3e', brambledeep='38502a', berry='7a3e6e',
  bark='6e4e32', barkdeep='453020', clover='4e9a5e', cloverdeep='2e6e3e',
  petal='f2c8d8', plum='9a5e8e', root='6e4e32', rootdeep='3e2c1e',
  candle='f5ead2', flame='ffb84e', moon='d8e2f0', reedblue='5e8a9a',
  tide='3e7a8a', shell='f2e4c8', shellpink='e8b8a8', shelldeep='c98a72',
  ink='2e3a4e', glass='a8d8dc', glassdeep='4e8a96', mist='dceef0',
  silver='d8dce8', ribbon='c86a7a', ribbon2='7a9ac8', hammock='e8d8b8', moss='6e9a5e'))

# ---- bramble_cabin: Alder, Woodland keeper (wickbun) ----
def bramble_trail_marker_rack():
    frame(1.95, 1.9, 'barkdeep')
    L((-0.9, 0.28, 1.45), (0.9, 0.28, 1.45), .028, .028, 'palewood', 5)
    for i, x in enumerate((-.62, 0, .62)):  # blank trail markers ready to plant
        L((x, .2, 1.44), (x, .16, .7), .04, .035, 'bark', 5)
        B((x+.14, .14, 1.24), (.34, .05, .2), ('bramble', 'berry', 'seed')[i])
        S((x, .12, 1.5), (.07, .05, .07), 'berry', 0)
    B((0, .1, .42), (1.95, .55, .07), 'wood')
    for i, x in enumerate((-.6, -.2, .2, .6)):  # seed pods for the tally gift
        S((x, .08, .56), (.12, .1, .13), ('seed', 'bramble', 'berry', 'seed')[i], 0)
        L((x, .08, .66), (x+.03, .08, .8), .014, .01, 'brambledeep', 4)
    basket(-.78, -.5, .2, .85, 'bark'); cushion(.55, -.68, .14, 'bramble', .27)

def bramble_wickbun_bark_perch():
    for sx in (-1, 1):  # open bark perch for the wickbun, never caged
        L((sx*.82, .3, 0), (sx*.82, .3, 1.8), .05, .042, 'barkdeep', 5)
        L((sx*.82, -.45, 0), (sx*.82, .3, .95), .032, .028, 'bark', 5)
    L((-1.0, .3, 1.84), (1.0, .3, 1.84), .042, .042, 'bark', 5)
    L((-.6, .3, 1.28), (.6, .3, 1.28), .032, .032, 'palewood', 5)
    basket(0, .3, .98, 1.05, 'bark'); cushion(0, .3, 1.18, 'moss', .24)
    for sx in (-1, 1):  # curled bark sheets + berry sprigs
        B((sx*.55, .34, 1.62), (.4, .05, .34), 'bark', (0.25, 0, sx*0.3))
        S((sx*.82, .02, 1.5), (.09, .07, .11), 'berry', 0)
        lantern(sx*.82, -.02, 1.28, .75, 'glow', 'brambledeep')
    B((0, -.15, .05), (2.05, .95, .1), 'barkdeep')
    B((0, -.15, .11), (1.75, .7, .03), 'bramble')
    cushion(-.5, -.72, .14, 'bramble', .26)

# ---- clover_pavilion: Pippa, Seed gardener (plumslug) ----
def clover_missing_season_wreath():
    frame(1.9, 1.95, 'cloverdeep')
    # season wreath with one gap: the missing season, left empty
    for i in range(9):
        if i == 4:
            continue
        a = i * math.tau / 9 + .35
        x, z = .58*math.cos(a), 1.28 + .58*math.sin(a)
        S((x, .24, z), (.17, .1, .17), ('clover', 'petal', 'seed', 'clover')[i % 4], 0)
    ring((0, .27, 1.28), .58, .03, 'cloverdeep', rot=(math.radians(90), 0, 0), maj=11)
    B((0, .1, .42), (1.9, .55, .07), 'palewood')
    for i, x in enumerate((-.62, 0, .62)):
        jar(x, .1, .46, ('clover', 'petal', 'seed')[i], .95, 'cloverdeep')
    basket(-.78, -.5, .2, .85, 'reed'); cushion(.55, -.68, .14, 'petal', .27)

def clover_seedling_mist_bench():
    bench(1.95, 'palewood', 'cloverdeep')
    for i, x in enumerate((-.66, -.22, .22, .66)):  # seedling trays
        B((x, .12, .96), (.36, .5, .12), 'bark')
        for dx in (-.1, .1):
            S((x+dx, .08, 1.1), (.09, .08, .1), ('sprout', 'clover')[i % 2], 0)
            L((x+dx, .08, 1.02), (x+dx, .08, 1.12), .012, .01, 'cloverdeep', 4)
    C((-.72, -.3, 1.06), .17, .12, .3, 'glassdeep', 7)  # misting can
    L((-.72, -.3, 1.2), (-.48, -.42, 1.34), .03, .02, 'silver', 5)
    S((-.44, -.44, 1.36), (.07, .06, .05), 'mist', 0)
    jar(.72, -.28, .9, 'petal', .9, 'cloverdeep')
    stool(-.35, -.85, 'clover'); cushion(.55, -.85, .15, 'petal', .26)

# ---- oldroot_shrine: Sedge, Wayside keeper (pebblebeak) ----
def oldroot_waystone_perch_shelf():
    frame(1.95, 1.9, 'rootdeep')
    for z in (.48, 1.08):
        B((0, .14, z), (1.95, .52, .07), 'root')
    for r, z in enumerate((.52, 1.12)):  # blank traveller waystones
        for i, x in enumerate((-.68, -.23, .23, .68)):
            C((x, .14, z+.16), .15, .1, .32,
              ('stone', 'moss', 'bark', 'stone', 'bark', 'stone', 'moss', 'stone')[r*4+i], 6)
            S((x, .05, z+.3), (.05, .04, .05), 'glow', 0)
    L((-.85, -.3, 1.62), (.85, -.3, 1.62), .034, .034, 'palewood', 5)  # pebblebeak perch
    for sx in (-1, 1):
        L((sx*.85, -.3, 0), (sx*.85, -.3, 1.62), .04, .036, 'rootdeep', 5)
    basket(.7, -.62, .2, .8, 'root'); cushion(-.55, -.68, .14, 'moss', .27)

def oldroot_root_candle_stand():
    for sx in (-1, 1):
        L((sx*.8, .28, 0), (sx*.68, .18, .95), .05, .042, 'rootdeep', 5)
        L((sx*.8, -.42, 0), (sx*.68, .18, .95), .032, .028, 'root', 5)
    B((0, .06, .98), (1.8, .8, .08), 'bark')
    for i, (x, h) in enumerate(((-.62, .5), (-.3, .72), (0, .58), (.3, .8), (.62, .46))):
        C((x, .06, 1.02+h/2), .085, .07, h, 'candle', 7)  # root candles
        S((x, .06, 1.1+h), (.05, .045, .09), 'flame', 0)
        C((x, .06, 1.04), .13, .13, .04, 'root', 7)
    B((0, -.05, .4), (1.75, .65, .07), 'rootdeep')
    for i, x in enumerate((-.55, 0, .55)):
        C((x, -.05, .52), .16, .1, .16, ('moss', 'stone', 'bark')[i], 7)  # offering bowls
    cushion(-.62, -.72, .14, 'moss', .26); jar(.72, -.55, 0, 'candle', .95, 'rootdeep')

# ---- moonreed_hut: Nerin, Reedweaver (siltwhisk) ----
def moonreed_highwater_mark_post():
    L((-.55, .25, 0), (-.55, .25, 1.9), .07, .06, 'darkwood', 6)  # doorway tide post
    for i, z in enumerate((.45, .85, 1.25, 1.65)):  # blank high-water marks
        B((-.55, .14, z), (.34, .05, .09), ('tide', 'moon', 'reedblue', 'glow')[i])
    S((-.55, .25, 1.97), (.11, .09, .11), 'moon', 0)
    frame(1.9, 1.9, 'reeddeep')
    L((-.05, .28, 1.5), (.92, .28, 1.5), .028, .028, 'palewood', 5)
    for i, x in enumerate((.18, .52, .86)):  # dyed reed skeins to weave
        for dx in (-.07, .07):
            L((x+dx, .2, 1.48), (x+dx*1.6, .14, .78), .032, .026,
              ('reedblue', 'tide', 'moon')[i], 5)
        ring((x, .18, 1.44), .13, .02, 'rope', maj=8)
    B((.25, .1, .42), (1.5, .55, .07), 'wood')
    basket(-.72, -.52, .2, .85, 'reed'); cushion(.6, -.68, .14, 'reedblue', .27)

def moonreed_woven_mat_rack():
    frame(1.95, 1.9, 'darkwood')
    for i, x in enumerate((-.62, 0, .62)):  # rolled woven mats, tide stripes
        C((x, .16, 1.05), .17, .17, 1.25, ('reed', 'reedblue', 'moon')[i], 8)
        for z in (.82, 1.28):
            ring((x, .16, z), .175, .02, ('tide', 'glow')[i % 2], maj=8)
        L((x, .28, 1.9), (x, .2, 1.7), .014, .012, 'rope', 4)
    B((0, .1, .4), (1.95, .55, .07), 'wood')
    for i, x in enumerate((-.55, 0, .55)):
        C((x, .08, .52), .17, .11, .16, ('tide', 'moon', 'reedblue')[i], 7)
    cushion(-.55, -.68, .14, 'moon', .27); cushion(.6, -.68, .14, 'tide', .25)

# ---- shellsong_vault: Tallow, Shell archivist (thimblecrab) ----
def shellsong_undated_drawing_easel():
    for sx in (-1, 1):
        L((sx*.72, .3, 0), (sx*.6, .22, 1.9), .042, .036, 'shelldeep', 5)
        L((sx*.72, -.45, 0), (sx*.6, .22, 1.05), .03, .026, 'darkwood', 5)
    B((0, .2, 1.32), (1.35, .06, 1.0), 'shell')  # the undated guest drawing
    B((0, .16, 1.32), (1.18, .04, .84), 'paper')
    ring((0, .12, 1.42), .3, .035, 'shellpink', rot=(math.radians(90), 0, 0), maj=10)
    S((0, .1, 1.42), (.16, .06, .16), 'shellpink', 0)  # drawn nest, no date
    B((0, .14, .78), (1.45, .3, .07), 'shelldeep')
    for i, x in enumerate((-.5, -.17, .17, .5)):
        C((x, .02, .92), .09, .06, .16, ('shellpink', 'shell', 'tide', 'shell')[i], 7)
    basket(-.75, -.55, .2, .8, 'rope'); cushion(.6, -.68, .14, 'shellpink', .26)

def shellsong_thimblecrab_shell_perch():
    for sx in (-1, 1):  # open shell perch for the thimblecrab, never caged
        L((sx*.82, .3, 0), (sx*.82, .3, 1.78), .045, .04, 'shelldeep', 5)
        L((sx*.82, -.45, 0), (sx*.82, .3, .95), .032, .028, 'darkwood', 5)
    L((-1.0, .3, 1.82), (1.0, .3, 1.82), .04, .04, 'palewood', 5)
    C((0, .28, 1.12), .52, .2, .42, 'shellpink', 9)  # great shell bowl
    ring((0, .28, 1.34), .52, .04, 'shell', maj=11)
    cushion(0, .28, 1.3, 'mist', .26)
    for sx in (-1, 1):
        for i in range(3):
            S((sx*(.35+i*.22), -.05, .62-i*.16), (.12, .09, .1),
              ('shell', 'shellpink', 'tide')[i], 0)  # shell steps up
        lantern(sx*.82, -.02, 1.3, .75, 'glow', 'shelldeep')
    B((0, -.15, .05), (2.05, .95, .1), 'shelldeep')
    B((0, -.15, .11), (1.75, .7, .03), 'shell')
    cushion(-.5, -.72, .14, 'shellpink', .26)

# ---- tideglass_lodge: Mallow, Marsh host (inknewt) ----
def tideglass_journey_ribbon_rack():
    frame(1.95, 1.9, 'glassdeep')
    L((-0.9, .28, 1.52), (0.9, .28, 1.52), .028, .028, 'palewood', 5)
    for i, x in enumerate((-.68, -.34, 0, .34, .68)):  # journey ribbons, not years
        B((x, .2, 1.08), (.16, .04, .82), ('ribbon', 'ribbon2', 'glass', 'ribbon', 'mist')[i])
        S((x, .16, 1.52), (.06, .05, .06), 'glow', 0)
        B((x, .17, .72), (.2, .04, .1), ('glass', 'ribbon', 'ribbon2', 'mist', 'ribbon')[i])
    B((0, .1, .42), (1.95, .55, .07), 'wood')
    for i, x in enumerate((-.55, 0, .55)):
        C((x, .08, .54), .17, .11, .16, ('glass', 'mist', 'ribbon')[i], 7)
    basket(-.78, -.52, .2, .85, 'reed'); cushion(.55, -.68, .14, 'glass', .27)

def tideglass_guest_hammock_frame():
    for sx in (-1, 1):  # stilt-retreat guest hammock
        L((sx*.92, .32, 0), (sx*.92, .32, 1.55), .05, .044, 'darkwood', 5)
        L((sx*.92, -.48, 0), (sx*.92, .32, .9), .034, .03, 'wood', 5)
        S((sx*.92, .32, 1.6), (.08, .07, .08), 'glass', 0)
    for i in range(5):  # sagging woven bed
        x = -.72 + i*.36
        z = .92 - .22*(1 - (x/.85)**2)
        B((x, -.02, z), (.38, .78, .06), ('hammock', 'glass', 'hammock', 'mist', 'hammock')[i],
          (0, (0.35 if i < 2 else -0.35 if i > 2 else 0), 0))
    cushion(-.62, -.02, .98, 'ribbon', .24)
    B((.45, -.02, .82), (.55, .6, .05), 'ribbon2')  # folded guest quilt
    lantern(.92, -.15, 1.15, .8, 'glow', 'glassdeep')
    B((0, -.1, .05), (2.1, 1.0, .1), 'glassdeep')
    B((0, -.1, .11), (1.8, .75, .03), 'mist')
    cushion(-.55, -.75, .14, 'mist', .26)

PROPS = [
 ('bramble_trail_marker_rack', bramble_trail_marker_rack, 'Blank trail marker rack with seed pods (bramble_cabin)'),
 ('bramble_wickbun_bark_perch', bramble_wickbun_bark_perch, 'Open wickbun bark perch with berry sprigs (bramble_cabin)'),
 ('clover_missing_season_wreath', clover_missing_season_wreath, 'Season wreath with one gap left empty (clover_pavilion)'),
 ('clover_seedling_mist_bench', clover_seedling_mist_bench, 'Seedling tray bench with misting can (clover_pavilion)'),
 ('oldroot_waystone_perch_shelf', oldroot_waystone_perch_shelf, 'Blank traveller waystone shelf with pebblebeak perch (oldroot_shrine)'),
 ('oldroot_root_candle_stand', oldroot_root_candle_stand, 'Root candle stand with offering bowls (oldroot_shrine)'),
 ('moonreed_highwater_mark_post', moonreed_highwater_mark_post, 'High-water mark post with dyed reed skeins (moonreed_hut)'),
 ('moonreed_woven_mat_rack', moonreed_woven_mat_rack, 'Rolled woven mat rack with tide stripes (moonreed_hut)'),
 ('shellsong_undated_drawing_easel', shellsong_undated_drawing_easel, 'Undated guest drawing easel, shell nest sketch (shellsong_vault)'),
 ('shellsong_thimblecrab_shell_perch', shellsong_thimblecrab_shell_perch, 'Open thimblecrab great-shell perch (shellsong_vault)'),
 ('tideglass_journey_ribbon_rack', tideglass_journey_ribbon_rack, 'Journey ribbon rack, journeys not years (tideglass_lodge)'),
 ('tideglass_guest_hammock_frame', tideglass_guest_hammock_frame, 'Stilt-retreat guest hammock frame (tideglass_lodge)'),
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
kit, mat = 'hinterland_interiors_b3', 'HinterlandB3Vertex'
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
    dict(kit=kit, generator='tools/build_hinterland_interiors_b3.py',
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
    dict(kit=kit, generator='tools/build_hinterland_interiors_b3.py',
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
