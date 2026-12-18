"""Rimeshelf batch 2 kit: 12 cozy snow/ice props complementing the
rimeshelf_story kit (frozen peal shrine, frost bell post, snow cairn,
ice sound shard, hoarwen marker, frozen pool rim, rime pine sapling,
snowdrift mound, ice lantern, glacier waystone) without duplicating
those kinds. Cozy storybook, never grim: snow as somewhere villagers
sled, fish, dry wool blankets, warm kettles and hang chimes.
Chorlings prominent and never caged (chorling_snow_perch is open, no
door, no bars). Frozen Peal appears only as a hint (a small silver
bell + echo rings on frozen_peal_echo_stone). NEVER visual-answer
open mysteries: no Bell maker/crack, no energy source, no XII, no
Listener, no wall builder, no Chorling origins. Every chapter ends
on a light: lit lanterns throughout. Procedural low-poly GLBs,
primitives only.

Run: blender --background --factory-startup --python tools/build_rimeshelf_batch2.py -- [--sheet /abs/sheet.png]
Writes art/models/rimeshelf_batch2/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE
vertex-colour material. Palette: snow, ice blue, pine, darkwood,
lantern amber, wool rose/teal/gold/plum, silver, brass, berry red.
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
random.seed(121861)
PAL = dict(wood='8a6a48', wood2='a8845c', darkwood='5f4630', bark='6e5138',
           pale='e8d3a8', cream='fff3d0', amber='ffb84e', amber2='ffe6a8',
           brass='b08a4c', brass2='d9b06a', silver='c9d4dc', silver2='eef4f8',
           snow='ffffff', snow2='e8f0f8', snowsh='c9dcee', ice='a8d8ec',
           ice2='7ab8d9', deepice='4a8ab0', pine='2e6a4a', pine2='3e8a5e',
           pine3='5eae7a', berry='c93a4a', rose='d98a7a', teal='2e7a7a',
           teal2='3e9a94', gold='d9b84e', gold2='e8d078', plum='7a4a7e',
           plum2='9a6ab0', stone='9a948a', stone2='7d7a72', stone3='b8b2a4',
           slate='5e6e7e', rope='c8a878', dark='3a322a', russet='c96a3a',
           cushion='b85e6a', cushion2='e3c46a', frog='6fae4e')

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

def L(a, b, r1, r2, c, n=6):
    a, b = Vector(a), Vector(b); d = b - a
    o = C((a+b)/2, r1, r2, d.length, c, n)
    o.rotation_euler = d.to_track_quat('Z', 'Y').to_euler()
    return o

def ring(p, r, t, c, rot=(0, 0, 0), maj=7, mnr=3):
    bpy.ops.mesh.primitive_torus_add(location=p, rotation=rot, major_radius=r, minor_radius=t,
                                     major_segments=maj, minor_segments=mnr)
    return paint(bpy.context.object, c)

# ---------------- shared helpers ----------------
def ground(w=2.6, d=1.9):
    for z, r, cc, h in ((.05, w/2, 'snow2', .1), (.115, w/2-.3, 'snow', .05)):
        o = C((0, 0, z), r, r-.08, h, cc, 7)
        o.scale = (1, d/w, 1)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

def drift(x, y, s=1.0):
    S((x, y, .15*s), (.46*s, .32*s, .16*s), 'snow', 0)

def icicles(x0, x1, y, z, n=5, ln=.3):
    for i in range(n):
        x = x0 + (x1-x0)*(i/(n-1) if n > 1 else .5)
        h = ln*(.7+.5*((i*37) % 3)/2)
        C((x, y, z-h/2), .012, .045, h, 'ice', 5)

def lantern(x, y, z, s=1.0):
    """Lit lantern; z is glass centre. Every chapter ends on a light."""
    C((x, y, z+.29*s), .19*s, .085*s, .16*s, 'brass', 6)
    C((x, y, z+.4*s), .13*s, .04*s, .1*s, 'snow', 6)          # snow cap
    S((x, y, z), (.16*s, .14*s, .19*s), 'amber', 0)
    S((x, y-.03*s, z), (.095*s, .085*s, .125*s), 'amber2', 0)
    C((x, y, z-.25*s), .14*s, .105*s, .1*s, 'brass', 6)
    for sx in (-1, 1):
        B((x+sx*.15*s, y, z+.01*s), (.03*s, .03*s, .44*s), 'brass2')

def lantern_on_snow(x, y, s=.95):
    C((x, y, .14), .24, .18, .12, 'stone2', 7)
    lantern(x, y, .46*s+.1, s)

def pine(x, y, s=1.0, snow=True):
    L((x, y, .05), (x, y, .55*s), .07*s, .05*s, 'bark', 6)
    for i, (z, r) in enumerate(((.62, .52), (1.0, .4), (1.34, .27))):
        C((x, y, z*s), r*s, .06*s, .62*s, 'pine' if i % 2 else 'pine2', 6)
        if snow and i > 0:
            C((x, y, (z+.16)*s), r*.72*s, .05*s, .3*s, 'snow', 6)
    S((x, y, 1.72*s), (.09*s, .09*s, .11*s), 'snow', 0)
    for dx, dy in ((.3, -.18),):
        S((x+dx*s, y+dy*s, .78*s), (.05*s,)*3, 'berry', 0)

def bunting(a, b, n=5):
    a, b = Vector(a), Vector(b)
    prev = None
    cols = ('rose', 'gold2', 'teal2', 'cream', 'plum2')
    for i in range(n+1):
        t = i/n
        p = a.lerp(b, t); p.z -= math.sin(t*math.pi)*.2
        if prev is not None:
            L(prev, p, .013, .013, 'rope', 4)
            mid = (Vector(prev)+p)/2
            C((mid.x, mid.y, mid.z-.11), .085, .012, .2, cols[i % len(cols)], 4,
              rot=(0, 0, math.pi/4))
        prev = tuple(p)

# ---------------- Rimeshelf batch 2 kit ----------------
def snow_lantern_post():
    ground(2.6, 1.9)
    C((0, .25, .17), .42, .32, .28, 'stone2', 7)
    S((0, .25, .3), (.34, .28, .1), 'snow', 0)
    L((0, .25, .2), (0, .25, 2.1), .07, .055, 'darkwood', 7)
    ring((0, .25, 1.1), .09, .027, 'rope', maj=7, mnr=3)
    L((0, .25, 1.95), (.72, .12, 1.95), .04, .034, 'darkwood', 6)   # arm
    L((0, .25, 1.5), (.6, .14, 1.93), .026, .02, 'wood', 5)         # brace
    L((.66, .12, 1.95), (.66, .12, 1.78), .013, .013, 'rope', 4)
    lantern(.66, .12, 1.42, 1.25)                                   # hero light
    C((0, .25, 2.24), .34, .1, .26, 'pine', 7)                      # cap
    C((0, .25, 2.36), .26, .06, .18, 'snow', 7)
    icicles(-.24, .24, .02, 2.12, 4, .24)
    for sx in (-1, 1):                                              # sign planks
        B((sx*.3, .14, 1.62), (.56, .05, .16), 'pale', (0, 0, sx*.06))
    drift(-.85, -.5, 1.0)
    pine(-1.0, .58, .72)
    lantern_on_snow(.98, -.55, .85)

def ice_chime_frame():
    ground(2.9, 2.0)
    for sx in (-1, 1):
        L((sx*1.05, .3, .06), (sx*1.05, .3, 1.98), .055, .046, 'darkwood', 7)
        C((sx*1.05, .3, .14), .26, .19, .22, 'stone2', 7)
        S((sx*1.05, .3, .26), (.2, .16, .07), 'snow', 0)
        L((sx*1.05, .3, 1.4), (sx*.72, .3, 1.9), .03, .024, 'wood', 5)
    L((-1.22, .3, 1.96), (1.22, .3, 1.96), .045, .045, 'darkwood', 6)
    B((0, .3, 2.03), (2.5, .24, .1), 'snow')                        # snow on beam
    cols = ('ice', 'silver', 'ice2', 'silver2', 'ice', 'deepice', 'ice')
    for i, c in enumerate(cols):                                    # ice chime shards
        x = -.9 + i*.3
        ln = .55 + .16*((i*37) % 3)/2 + (.12 if i == 3 else 0)
        L((x, .22, 1.94), (x, .22, 1.86), .011, .011, 'rope', 4)
        C((x, .22, 1.86-ln/2), .014, .06, ln, c, 5)                 # pointed shard
    L((0, .12, 1.86), (0, .04, 1.2), .011, .011, 'rope', 4)         # striker
    S((0, .02, 1.12), (.075, .07, .075), 'wood2', 0)
    icicles(-1.1, 1.1, .12, 1.94, 4, .2)
    drift(-.9, -.55, .9); drift(.95, -.5, .8)
    lantern_on_snow(1.18, -.58, .88)
    pine(-1.22, .66, .62)

def frozen_peal_echo_stone():
    ground(2.8, 2.1)
    # hint only: a small plain silver bell resting in a snow ring on a
    # standing stone, still echo rings in ice around it. Nothing about
    # who made any bell, or why it rings.
    C((0, .32, .18), .55, .44, .3, 'stone2', 7)
    B((0, .32, .82), (.46, .36, 1.0), 'stone', (0, 0, .04))
    B((0, .32, 1.36), (.56, .44, .12), 'stone3')
    S((0, .32, 1.46), (.3, .24, .1), 'snow', 0)
    C((0, .18, 1.66), .2, .09, .3, 'silver', 7)                     # small bell
    C((0, .18, 1.53), .23, .2, .07, 'silver2', 7)
    S((0, .18, 1.86), (.055,)*3, 'brass2', 0)
    S((0, .18, 1.48), (.05, .045, .06), 'brass', 0)                 # clapper bead
    for i, r in enumerate((.42, .62, .82)):                         # echo rings
        ring((0, .05, 1.68), r, .022, 'ice' if i % 2 else 'ice2',
             rot=(math.pi/2, 0, 0), maj=9, mnr=3)
    for i in range(4):                                              # note-beads in snow
        a = i*1.26 + .4
        x, y = .95*math.cos(a), -.15+.55*math.sin(a)
        S((x, y, .2), (.07, .06, .07), 'amber2' if i % 2 else 'ice', 0)
    drift(-1.0, .55, .95); drift(1.05, .5, .85)
    lantern_on_snow(-1.05, -.6, .9)
    pine(1.15, -.55, .66)

def sled_bench():
    ground(3.0, 2.1)
    # a sled parked as a bench: curved runners, slat seat, cushion,
    # folded blanket, rope pull, lit lantern on the back slats.
    for sy in (-.34, .34):
        L((-1.05, sy, .14), (.95, sy, .14), .045, .045, 'darkwood', 6)
        L((.95, sy, .14), (1.28, sy, .52), .042, .03, 'darkwood', 6)  # runner curl
        L((1.28, sy, .52), (1.18, sy, .78), .03, .022, 'wood', 5)
        for x in (-.8, 0, .8):
            L((x, sy, .16), (x, sy, .5), .04, .036, 'wood', 5)
    for i in range(5):                                              # seat slats
        B((-.88+i*.44, 0, .56), (.36, .92, .07), 'wood2' if i % 2 else 'wood')
    B((-.25, 0, .66), (1.25, .78, .12), 'cushion')                  # cushion
    B((.62, 0, .68), (.55, .7, .16), 'teal2')                       # folded blanket
    B((.62, 0, .78), (.57, .72, .05), 'gold2')
    for sx in (-1, 1):                                              # back posts
        L((-1.0, sx*.36, .5), (-1.12, sx*.36, 1.25), .04, .034, 'darkwood', 6)
    for z in (.88, 1.16):
        B((-1.1, 0, z), (.06, .84, .16), 'wood2')
    S((-1.1, 0, 1.3), (.12, .42, .08), 'snow', 0)
    L((1.2, -.2, .7), (1.45, -.45, .3), .014, .014, 'rope', 4)       # pull rope
    L((1.2, .2, .7), (1.45, -.45, .3), .014, .014, 'rope', 4)
    ring((1.48, -.48, .26), .09, .02, 'wood2', rot=(math.pi/2, 0, 0), maj=7, mnr=3)
    lantern_on_snow(-1.25, -.72, .88)
    drift(.9, .68, .9)
    pine(-1.28, .7, .6)

def snowshoe_rack():
    ground(2.8, 2.0)
    for sx in (-1, 1):
        L((sx*.95, .35, .06), (sx*.95, .35, 1.62), .05, .042, 'darkwood', 7)
        C((sx*.95, .35, .14), .24, .18, .2, 'stone2', 7)
        L((sx*.95, -.3, .06), (sx*.95, .3, .5), .04, .034, 'wood', 5)  # foot brace
    for z in (.62, 1.42):
        L((-1.08, .35, z), (1.08, .35, z), .038, .038, 'darkwood', 6)
    B((0, .35, 1.49), (2.24, .22, .09), 'snow')                     # snow on rail
    for i, x in enumerate((-.66, -.22, .22, .66)):                  # snowshoes
        c = ('russet', 'teal', 'plum', 'pine2')[i]
        ring((x, .18, 1.02), .19, .028, 'wood2', rot=(math.pi/2, 0, 0), maj=8, mnr=3)
        L((x, .18, 1.2), (x, .18, 1.42), .024, .018, 'wood2', 4)  # tail tip
        for dz in (-.14, .02, .18):                                 # webbing bars
            B((x, .16, .95+dz), (.3-abs(dz)*.35, .025, .03), c)
        B((x, .13, .95), (.2, .04, .16), 'dark')                    # binding
        L((x, .3, 1.42), (x, .2, 1.36), .012, .012, 'rope', 4)
    for sx in (-1, 1):                                              # poles leaning
        L((sx*1.18, -.25, .08), (sx*.98, .28, 1.5), .022, .018, 'wood2', 5)
        S((sx*.97, .29, 1.54), (.04,)*3, 'berry', 0)
    drift(-.85, -.6, .9)
    lantern_on_snow(1.15, -.62, .88)

def icicle_arch_small():
    ground(3.0, 2.1)
    # a friendly little arch of ice blocks to walk under, icicle
    # fringe, snow cap, bunting and lanterns at both feet.
    for sx in (-1, 1):
        for i, z in enumerate((.32, .82, 1.3)):
            B((sx*.92, .2, z), (.44-i*.04, .5, .46), 'ice' if i % 2 else 'ice2',
              (0, 0, sx*(.05 if i % 2 else -.04)))
        S((sx*.92, .2, 1.58), (.26, .28, .1), 'snow', 0)
        C((sx*.92, .2, .12), .36, .28, .18, 'stone2', 7)
    for i in range(5):                                              # arch voussoirs
        a = math.radians(25 + i*32.5)
        x, z = .92*math.cos(a), 1.52 + .78*math.sin(a)
        B((x, .2, z), (.42, .48, .4), 'ice2' if i % 2 else 'ice', (0, 0, a-math.pi/2))
    S((0, .2, 2.42), (.34, .3, .13), 'snow', 0)                     # keystone snow
    S((0, -.08, 2.3), (.09, .07, .09), 'amber', 0)                  # warm bead
    icicles(-.8, .8, -.02, 2.05, 5, .34)
    bunting((-.92, -.12, 1.62), (.92, -.12, 1.62), 5)
    lantern_on_snow(-1.28, -.55, .9)
    lantern_on_snow(1.28, -.55, .9)
    drift(0, .72, 1.0)

def frost_kettle_hearth():
    ground(2.8, 2.1)
    # outdoor hearth: stone ring, log fire with amber flame cones,
    # tripod + hanging kettle with steam puffs, mugs on a stump,
    # snow kept politely back. Warmth, plainly.
    for i in range(7):
        a = i*math.tau/7
        B((.58*math.cos(a), .05+.5*math.sin(a), .2), (.3, .26, .26),
          'stone' if i % 2 else 'stone3', (0, 0, a))
    for i in range(3):                                              # logs
        a = i*2.1
        L((.3*math.cos(a), .05+.26*math.sin(a), .18),
          (-.28*math.cos(a), .05-.24*math.sin(a), .3), .055, .048, 'bark', 6)
    C((0, .05, .5), .24, .05, .52, 'russet', 7)                     # flames
    C((.1, -.02, .58), .15, .03, .5, 'amber', 6)
    C((-.1, .1, .54), .12, .025, .42, 'amber2', 6)
    for i in range(3):                                              # tripod
        a = i*math.tau/3 + .5
        L((.85*math.cos(a), .05+.72*math.sin(a), .06), (0, .05, 1.78), .04, .032, 'darkwood', 6)
    L((0, .05, 1.78), (0, .05, 1.42), .014, .014, 'dark', 4)
    S((0, .05, 1.14), (.3, .27, .26), 'slate', 0)                   # kettle
    C((0, .05, 1.38), .16, .2, .09, 'stone2', 7)
    S((0, .05, 1.46), (.05,)*3, 'brass2', 0)
    L((.26, .02, 1.2), (.48, -.06, 1.38), .045, .028, 'slate', 6)    # spout
    ring((0, .05, 1.34), .24, .022, 'dark', rot=(0, math.pi/2, 0), maj=8, mnr=3)
    for i, (dx, z, r) in enumerate(((.5, 1.62, .09), (.58, 1.84, .12), (.52, 2.08, .15))):
        S((dx, -.06, z), (r, r*.8, r*.7), 'snow2', 0)               # steam
    C((1.05, -.55, .3), .3, .26, .48, 'bark', 7)                    # stump table
    C((1.05, -.55, .56), .29, .29, .05, 'pale', 7)
    for dx, c in ((-.12, 'berry'), (.13, 'teal2')):                 # mugs
        C((1.05+dx, -.58, .66), .07, .06, .13, c, 7)
        S((1.05+dx, -.58, .74), (.05, .045, .03), 'cream', 0)
    drift(-1.05, -.6, .95); drift(-1.1, .6, .8)
    lantern_on_snow(1.18, .58, .85)

def pine_snow_cluster():
    ground(3.0, 2.2)
    pine(-.75, .35, 1.25)
    pine(.55, .5, 1.0)
    pine(.95, -.25, .72)
    pine(-.25, -.5, .55)
    for x, y in ((-.75, .35), (.55, .5), (.95, -.25)):              # snow skirts
        C((x, y, .15), .55, .42, .12, 'snow', 7)
    for i in range(4):                                              # fallen cones
        a = i*1.13
        x, y = .75*math.cos(a), -.05+.5*math.sin(a)
        C((x, y, .17), .06, .025, .14, 'bark', 6, rot=(math.pi/2, 0, a))
    bunting((-.75, .1, 1.72), (.55, .28, 1.42), 3)                  # festive string
    lantern_on_snow(-1.25, -.68, .9)
    drift(1.2, .68, .85)

def ice_fishing_hole():
    ground(2.9, 2.2)
    # frozen pond disc with a dark fishing hole, ice rim chunks,
    # bucket with two little fish, rod resting on a fork, stool,
    # lantern. Patient, cozy, nobody falls in.
    o = C((-.25, .05, .14), 1.05, 1.0, .06, 'ice', 8)
    o.scale = (1, .78, 1); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    o = C((-.25, .05, .17), .8, .78, .03, 'ice2', 8)
    o.scale = (1, .78, 1); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    C((-.35, -.05, .19), .34, .34, .035, 'deepice', 8)              # the hole
    ring((-.35, -.05, .2), .36, .035, 'snow', maj=8, mnr=3)
    for i in range(5):                                              # ice chunks
        a = i*1.4 + .3
        B((-.35+.52*math.cos(a), -.05+.42*math.sin(a), .22), (.17, .14, .12),
          'ice' if i % 2 else 'snow2', (0, 0, a))
    L((.15, -.35, .14), (.15, -.35, .62), .035, .028, 'darkwood', 5)  # rod fork
    L((.15, -.35, .6), (.02, -.42, .78), .02, .016, 'wood', 4)
    L((.15, -.35, .6), (.28, -.42, .78), .02, .016, 'wood', 4)
    L((.95, -.7, .3), (-.3, -.12, .95), .02, .01, 'wood2', 5)       # rod
    L((-.3, -.12, .95), (-.35, -.05, .24), .008, .008, 'cream', 4)  # line
    S((-.35, -.05, .26), (.035,)*3, 'berry', 0)                     # bobber
    C((.95, .35, .38), .34, .27, .52, 'teal', 7)                    # bucket
    ring((.95, .35, .66), .33, .03, 'teal2', maj=7, mnr=3)
    ring((.95, .35, .72), .3, .018, 'rope', rot=(0, math.pi/2, 0), maj=8, mnr=3)
    for dx, c in ((-.1, 'silver'), (.12, 'ice2')):                  # little fish
        S((.95+dx, .32, .7), (.16, .06, .07), c, 0)
        C((.78+dx, .32, .72), .07, .015, .13, c, 4, rot=(0, math.pi/2, 0))
        S((1.06+dx, .27, .72), (.025,)*3, 'dark', 0)
    C((.75, -.72, .44), .3, .26, .11, 'cushion2', 7)                # stool
    for i in range(3):
        a = i*math.tau/3 + .4
        L((.75+.21*math.cos(a), -.72+.17*math.sin(a), .07),
          (.75+.15*math.cos(a), -.72+.12*math.sin(a), .4), .032, .026, 'darkwood', 5)
    lantern_on_snow(-1.22, -.72, .88)
    drift(-1.15, .68, .9)

def wool_blanket_line():
    ground(3.1, 2.0)
    for sx in (-1, 1):
        L((sx*1.3, .3, .06), (sx*1.3, .3, 1.92), .052, .044, 'darkwood', 7)
        C((sx*1.3, .3, .14), .25, .18, .2, 'stone2', 7)
        L((sx*1.3, .3, 1.78), (sx*1.02, .3, 1.9), .026, .02, 'wood', 5)
        S((sx*1.3, .3, 1.98), (.09, .08, .07), 'snow', 0)
    # two sagging lines
    for z0 in (1.86, 1.28):
        prev = None
        for i in range(6):
            t = i/5
            p = (-1.3+2.6*t, .3, z0 - math.sin(t*math.pi)*.14)
            if prev: L(prev, p, .012, .012, 'rope', 4)
            prev = p
    blankets = ((-.88, 'rose', 'cream'), (-.28, 'teal2', 'gold2'), (.34, 'plum2', 'cream'))
    for x, c, stripe in blankets:                                   # blankets, top line
        B((x, .28, 1.32), (.52, .05, .78), c, (0, 0, .03))
        B((x, .25, 1.06), (.53, .03, .12), stripe)
        B((x, .25, 1.56), (.53, .03, .1), stripe)
        S((x, .28, 1.74), (.27, .07, .06), 'snow', 0)               # snow on fold
        for dx in (-.2, .2):
            B((x+dx, .24, 1.76), (.05, .04, .1), 'pale')           # pegs
    for x, c in ((.92, 'gold'), (-1.05, 'berry')):                  # scarves, low line
        B((x, .26, .92), (.24, .045, .6), c, (0, 0, -.04))
        for dx in (-.07, 0, .07):
            L((x+dx, .26, .62), (x+dx, .26, .48), .014, .01, c, 4)  # fringe
    for x, c in ((.68, 'teal'), (1.12, 'rose')):                    # mittens
        for sx in (-1, 1):
            B((x+sx*.09, .25, 1.08), (.15, .05, .24), c, (0, 0, sx*.12))
            B((x+sx*.17, .24, 1.05), (.06, .04, .1), c, (0, 0, sx*.5))
    drift(-.9, -.55, .95); drift(.95, -.5, .85)
    lantern_on_snow(0, -.68, .9)

def rime_crystal_cluster():
    ground(2.7, 2.0)
    C((0, .15, .2), .72, .56, .3, 'stone2', 7)                      # rocky base
    S((0, .15, .36), (.5, .4, .12), 'snow', 0)
    crystals = ((0, .15, 1.5, .2, 'ice'), (-.42, .3, 1.05, .15, 'ice2'),
                (.44, .32, .9, .14, 'ice'), (-.3, -.18, .72, .12, 'silver2'),
                (.34, -.16, .62, .11, 'deepice'), (.05, .48, .8, .12, 'ice2'))
    for x, y, h, r, c in crystals:
        tilt = x*.35
        C((x, y, .3+h/2), r, .02, h, c, 6, rot=(0, tilt, 0))       # crystal spike
        C((x, y, .3+h*.32), r*.72, r*.4, h*.4, 'snow2', 6, rot=(0, tilt, 0))
        if h > 1.0:
            S((x+math.sin(tilt)*h*.5, y, .32+h), (.045,)*3, 'amber2', 0)  # sparkle bead
    for i in range(5):                                              # small shards
        a = i*1.35 + .5
        x, y = .85*math.cos(a), .05+.55*math.sin(a)
        C((x, y, .34), .09, .015, .42, 'ice' if i % 2 else 'ice2', 5,
          rot=(0, .3*math.cos(a), 0))
    ring((0, .05, .16), .95, .025, 'ice2', maj=9, mnr=3)            # frost ring
    drift(-1.05, -.55, .85); drift(1.08, .55, .8)
    lantern_on_snow(1.12, -.6, .88)
    pine(-1.18, .62, .6)

def chorling_snow_perch():
    ground(3.0, 2.2)
    # open Chorling perch in the snow, NEVER caged: branch arch with
    # snow puffs, open swing perch, nest bowl with warm song-light,
    # side perch, cushion bench below, mini lanterns, bunting.
    for sx in (-1, 1):
        L((sx*1.05, .35, .05), (sx*.96, .35, 1.55), .065, .052, 'bark', 7)
        C((sx*1.05, .35, .14), .28, .21, .24, 'stone2', 7)
        S((sx*1.05, .35, .27), (.21, .17, .07), 'snow', 0)
        L((sx*.96, .35, 1.52), (sx*.48, .3, 2.06), .05, .038, 'wood', 6)
        L((sx*.48, .3, 2.06), (sx*.05, .28, 2.2), .038, .032, 'wood2', 6)
    for x, z, r, c in ((-.62, 2.18, .32, 'snow'), (-.18, 2.34, .4, 'snow'),
                       (.3, 2.34, .38, 'snow2'), (.68, 2.16, .28, 'snow')):
        S((x, .3, z), (r, r*.78, r*.6), c, 0)                       # snow puffs
    for x in (-.4, .45):                                            # berry sprigs
        S((x, .02, 2.1), (.05,)*3, 'berry', 0)
        S((x+.09, .02, 2.02), (.04,)*3, 'berry', 0)
    L((-1.36, -.05, 1.36), (-.98, .3, 1.3), .038, .026, 'wood2', 6)  # side perch
    C((-1.32, -.07, 1.4), .19, .125, .12, 'rose', 7)                # nest bowl
    ring((-1.32, -.07, 1.48), .17, .042, 'gold2', maj=7, mnr=3)
    S((-1.32, -.07, 1.52), (.1, .085, .07), 'amber', 0)             # song-light
    S((-1.32, -.11, 1.54), (.055, .05, .045), 'amber2', 0)
    for sx in (-1, 1):                                              # open swing perch
        L((sx*.24, .26, 2.12), (sx*.24, .26, 1.54), .013, .013, 'rope', 4)
    L((-.32, .26, 1.52), (.32, .26, 1.52), .033, .028, 'wood2', 6)
    S((0, .26, 1.6), (.21, .16, .085), 'cushion2', 0)
    B((0, -.45, .42), (1.35, .6, .12), 'wood2')                     # bench below
    B((0, -.45, .54), (1.24, .52, .12), 'teal2')
    B((-.34, -.45, .66), (.48, .4, .13), 'cushion', (0, 0, .06))
    B((.36, -.45, .65), (.44, .38, .12), 'cushion2', (0, 0, -.05))
    for sx in (-1, 1):
        B((sx*.58, -.45, .2), (.1, .48, .34), 'darkwood')
    bunting((-.96, .18, 1.86), (.96, .18, 1.86), 4)
    for x in (-.78, .82):                                           # mini lanterns
        L((x, .24, 1.86), (x, .2, 1.66), .011, .011, 'rope', 4)
        C((x, .18, 1.6), .12, .05, .1, 'brass', 5)
        S((x, .18, 1.44), (.1, .09, .12), 'amber', 0)
        C((x, .18, 1.3), .09, .07, .06, 'brass', 5)
    drift(-1.15, -.7, .85); drift(1.2, -.65, .8)
    pine(1.28, .68, .58)

PROPS = [('snow_lantern_post', snow_lantern_post, 'Snow lantern post: darkwood trail post with a pine-and-snow cap, icicle fringe, blank sign planks and one big lit lantern hanging from its arm, snowdrift and small pine beside it'),
         ('ice_chime_frame', ice_chime_frame, 'Ice chime frame: two posts under a snow-topped beam with seven hanging ice chime shards in ice blue and silver, brass beads, striker on a cord, icicle fringe and a lit lantern'),
         ('frozen_peal_echo_stone', frozen_peal_echo_stone, 'Frozen Peal echo stone (hint only): standing stone with a small plain silver bell resting in snow, still ice echo rings around it, note-beads in the snow and a lit lantern; answers nothing about the bell'),
         ('sled_bench', sled_bench, 'Sled bench: parked sled with curled runners and slat seat used as a bench, rose cushion, folded teal blanket, back slats with snow, pull rope and a lit lantern'),
         ('snowshoe_rack', snowshoe_rack, 'Snowshoe rack: snow-topped rack holding four webbed snowshoes in russet, teal, plum and pine, two leaning poles with brass baskets, snowdrift and lit lantern'),
         ('icicle_arch_small', icicle_arch_small, 'Icicle arch small: friendly walk-under arch of ice blocks with snow cap, icicle fringe, warm amber bead at the keystone, bunting and lit lanterns at both feet'),
         ('frost_kettle_hearth', frost_kettle_hearth, 'Frost kettle hearth: stone-ring outdoor hearth with log fire, tripod and hanging kettle with steam puffs, mugs on a stump table, snow kept back and a lit lantern'),
         ('pine_snow_cluster', pine_snow_cluster, 'Pine snow cluster: four snow-laden pines of graded heights with berry sprigs and snow skirts, fallen cones, festive bunting between the tall pair and a lit lantern'),
         ('ice_fishing_hole', ice_fishing_hole, 'Ice fishing hole: frozen pond disc with a dark fishing hole and snow rim, ice chunks, rod on a fork with bobber, bucket with two little fish, stool and lit lantern'),
         ('wool_blanket_line', wool_blanket_line, 'Wool blanket line: two sagging lines between posts with three striped wool blankets under snow folds, scarves with fringe, mittens, snowdrifts and a lit lantern'),
         ('rime_crystal_cluster', rime_crystal_cluster, 'Rime crystal cluster: rocky snow base sprouting tall ice crystal spikes with frost bands and amber sparkle beads, small shards and a frost ring, lit lantern beside it'),
         ('chorling_snow_perch', chorling_snow_perch, 'Chorling snow perch: open branch arch with snow puffs and berry sprigs, open swing perch and nest bowl with warm song-light for Chorlings (never caged, no door, no bars), cushion bench below, bunting and mini lit lanterns')]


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
kit, mat = 'rimeshelf_batch2', 'RimeshelfBatch2Vertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_rimeshelf_batch2.py',
         tri_budget=TRI_BUDGET, props=rows), indent=2) + '\n')
print('DONE', len(all_rows), 'avg_tris', sum(r['tris'] for r in rows)/len(rows), flush=True)

if sheet_path:
    clear(); sheet_path.parent.mkdir(parents=True, exist_ok=True)
    for i, row in enumerate(all_rows):
        bpy.ops.import_scene.gltf(filepath=str(ROOT / 'art/models' / row['kit'] / (row['id'] + '.glb')))
        for ob in bpy.context.selected_objects:
            if ob.parent is None:
                ob.location = ((i % 4) * 5.6 - 8.4, -(i // 4) * 7.2 + 7.2, 0)
    bpy.ops.mesh.primitive_plane_add(size=80, location=(0, 0, -.01))
    pl = bpy.context.object; pm = bpy.data.materials.new('g'); pm.use_nodes = True
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.32, .3, .34, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.4, .42, .48, 1); sc.world = w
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
