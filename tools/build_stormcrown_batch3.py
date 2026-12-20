"""Storm Crown batch 3 kit (lean): 12 cozy storm-keeper props for the
Storm Crown region, complementing stormcrown_story and
stormcrown_batch2 without duplicating those kinds (rain gauge,
kite mending, rain chimes, wind sock, lightning rods and cloud
perch already exist there). Lean batch: average <=850 tris.
Cozy storybook, never grim: storm jars on a shelf, a puddle mirror
basin, wind cups, a kite spool, an open Chorling rain perch (never
caged), boot washing, a blank barometer dial, a flag gate, cloud
wool, hailstone sorting, wind ribbons and a thunder tea cart.
Every chapter ends on a light: lit lanterns throughout. NEVER
visual-answer open mysteries: no Bell maker/crack, no energy
source (jars/copper are plain decoration, no charge claim), no XII,
no Listener, no wall builder, no Chorling origins. No
species-coded villains. Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_stormcrown_batch3.py -- [--sheet /abs/sheet.png]
Writes art/models/stormcrown_batch3/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE
vertex-colour material. Palette shared with batch 2.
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
random.seed(121863)
PAL = dict(wood='8a6a48', wood2='a8845c', darkwood='5f4630', bark='6e5138',
           pale='e8d3a8', cream='fff3d0', amber='ffb84e', amber2='ffe6a8',
           brass='b08a4c', brass2='d9b06a', copper='b87347', copper2='d99a6a',
           grass='5e8a4a', grass2='86b25e', moss='4a7a52', gold='d9b84e',
           gold2='e8d078', sky='6ab4d9', sky2='c4e2ee', puddle='7ab8d9',
           puddle2='a8d4ec', stone='9a948a', stone2='7d7a72', stone3='b8b2a4',
           slate='5e6e7e', slate2='7e92a4', rope='c8a878', heather='9a6ab0',
           heather2='c09ad0', leaf='5e9448', rose='d98a7a', rose2='eab09a',
           cushion='b85e6a', cushion2='e3c46a', teal='2e7a7a', teal2='3e9a94',
           dark='3a322a', russet='c96a3a', ceramic='7ab0c9', plum='7a4a7e',
           frog='6fae4e', frog2='9ac25e', white='ffffff', cloud='eef2f4',
           cloud2='c9d4dc', orange='e08a3e')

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
    for z, r, cc, h in ((.05, w/2, 'grass', .1), (.115, w/2-.32, 'grass2', .05)):
        o = C((0, 0, z), r, r-.1, h, cc, 7)
        o.scale = (1, d/w, 1)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

def tuft(x, y, s=1.0):
    for dx, dy, h, c in ((0, 0, .4, 'grass'), (.1, .05, .32, 'gold2')):
        L((x+dx*s, y+dy*s, .1), (x+(dx+.13)*s, y+dy*s, (.1+h)*s), .032*s, .008*s, c, 4)

def heather(x, y, n=3):
    for i in range(n):
        a = i*2.1 + x
        fx, fy = x+.14*math.cos(a), y+.11*math.sin(a)
        B((fx, fy, .2), (.2, .18, .16), 'moss', (0, 0, a))
        B((fx, fy, .32), (.13, .12, .11), 'heather' if i % 2 else 'heather2', (0, 0, a+.6))

def puddle(x, y, rx=.42, ry=.3):
    o = C((x, y, .145), rx, rx, .03, 'puddle', 7)
    o.scale = (1, ry/rx, 1)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    ring((x-.08, y, .165), .13, .014, 'puddle2', maj=6, mnr=3)

def lantern(x, y, z, s=1.0):
    """Lit lantern; z is glass centre. Every chapter ends on a light."""
    C((x, y, z+.29*s), .19*s, .085*s, .16*s, 'brass', 6)
    B((x, y, z+.4*s), (.09*s, .09*s, .09*s), 'brass2', (0, 0, .6))
    S((x, y, z), (.16*s, .14*s, .19*s), 'amber', 0)
    S((x, y-.03*s, z), (.095*s, .085*s, .125*s), 'amber2', 0)
    C((x, y, z-.25*s), .14*s, .105*s, .1*s, 'brass', 6)
    for sx in (-1, 1):
        B((x+sx*.15*s, y, z+.01*s), (.03*s, .03*s, .44*s), 'brass2')

def lantern_on_stone(x, y, s=.95):
    C((x, y, .13), .23, .18, .1, 'stone2', 7)
    lantern(x, y, .44*s+.08, s)

def bunting(a, b, n=5):
    """Festive flag string sagging between two points."""
    a, b = Vector(a), Vector(b)
    prev = None
    cols = ('rose', 'gold2', 'teal2', 'cream', 'heather2')
    for i in range(n+1):
        t = i/n
        p = a.lerp(b, t); p.z -= math.sin(t*math.pi)*.22
        if prev is not None:
            L(prev, p, .013, .013, 'rope', 4)
            mid = (Vector(prev)+p)/2
            C((mid.x, mid.y, mid.z-.11), .085, .012, .2, cols[i % len(cols)], 4,
              rot=(0, 0, math.pi/4))
        prev = tuple(p)

# ---------------- Storm Crown batch 3 kit (lean) ----------------
def storm_jar_shelf():
    ground(2.5, 1.8)
    for sx in (-1, 1):
        B((sx*.82, .3, .98), (.1, .34, 1.86), 'darkwood')
        C((sx*.82, .3, .12), .2, .15, .16, 'stone2', 7)
    for z in (.42, .98, 1.54):
        B((0, .3, z), (1.78, .4, .07), 'wood2')
    B((0, .3, 2.04), (1.9, .52, .08), 'slate', (math.radians(10), 0, 0))
    jars = ((-0.58, .46, 'sky2'), (-0.18, .46, 'heather2'), (.24, .46, 'puddle2'),
            (-0.42, 1.02, 'amber2'), (0.02, 1.02, 'teal2'), (.46, 1.02, 'rose2'),
            (-0.3, 1.58, 'cloud'), (.18, 1.58, 'sky'))
    for x, z, c in jars:  # sealed keepsake jars, plain coloured glass, no charge claim
        C((x, .28, z+.17), .14, .115, .3, c, 7)
        C((x, .28, z+.35), .12, .13, .06, 'cork' if False else 'wood', 7)
        S((x, .2, z+.18), (.07, .05, .09), 'cloud', 0)
    lantern_on_stone(.92, -.48, .85); puddle(-.7, -.6, .38, .25); heather(-1.0, .55, 2)

def puddle_mirror_basin():
    ground(2.6, 1.9)
    C((0, .15, .3), .78, .62, .5, 'stone', 8)
    ring((0, .15, .57), .72, .07, 'stone3', maj=8, mnr=3)
    o = C((0, .15, .56), .66, .66, .04, 'puddle', 8)
    S((-.18, .02, .6), (.2, .15, .025), 'cloud', 0)   # sky reflection
    S((.24, .26, .6), (.14, .1, .025), 'amber2', 0)   # light reflection
    ring((.1, .1, .6), .16, .014, 'puddle2', maj=7, mnr=3)
    for i in range(5):  # rim stones + reeds
        a = i*math.tau/5 + .5
        B((.92*math.cos(a), .15+.7*math.sin(a), .16), (.26, .2, .18), 'stone3', (0, 0, a))
    for x in (-.95, .98):
        L((x, .55, .1), (x+.07, .55, .72), .022, .008, 'moss', 4)
        S((x+.08, .55, .78), (.04, .04, .07), 'bark', 0)
    lantern_on_stone(-1.0, -.55, .85); heather(1.05, -.55, 2); tuft(1.1, .6, .8)

def anemometer_cup_post():
    ground(2.5, 1.8)
    C((0, .25, .15), .38, .3, .24, 'stone2', 7)
    L((0, .25, .2), (0, .25, 2.3), .06, .045, 'darkwood', 7)
    ring((0, .25, 1.2), .085, .026, 'copper', maj=7, mnr=3)
    S((0, .25, 2.38), (.09,)*3, 'brass2', 0)
    for i in range(3):  # three wind cups on arms
        a = i*math.tau/3 + .4
        ex, ey = .52*math.cos(a), .25+.4*math.sin(a)
        L((0, .25, 2.38), (ex, ey, 2.38), .02, .016, 'brass', 5)
        C((ex, ey, 2.38), .17, .05, .24, ('copper', 'teal2', 'rose')[i], 7,
          rot=(math.pi/2, 0, -a))
    C((0, .25, 1.78), .2, .2, .07, 'cream', 8)  # blank tally dial, ticks only
    for i in range(4):
        a = i*math.pi/2
        B((.15*math.cos(a), .03, 1.78+.15*math.sin(a)), (.03, .02, .07), 'brass2')
    L((0, .02, 1.78), (.11, .0, 1.9), .014, .008, 'dark', 4)
    lantern_on_stone(.88, -.5, .85); puddle(-.65, -.6, .4, .26); heather(-1.0, .55, 2)

def kite_spool_bench():
    ground(2.8, 2.0)
    B((0, .15, .58), (1.9, .55, .1), 'wood2')
    for sx in (-1, 1):
        B((sx*.8, .15, .28), (.11, .48, .56), 'darkwood')
    # one big string spool on a frame, string running up to a small kite
    for sx in (-1, 1):
        L((-.45+sx*.34, .12, .6), (-.45+sx*.34, .12, 1.22), .035, .03, 'darkwood', 6)
    C((-.45, .12, .95), .3, .3, .5, 'cream', 8, rot=(0, math.pi/2, 0))
    for dx in (-.28, .28):
        C((-.45+dx, .12, .95), .38, .38, .05, 'wood', 8, rot=(0, math.pi/2, 0))
    for dx in (-.14, 0, .14):
        ring((-.45+dx, .12, .95), .305, .018, 'rope', rot=(0, math.pi/2, 0), maj=8, mnr=3)
    L((-.45, .05, 1.22), (.72, -.1, 2.15), .011, .011, 'cream', 4)
    kite = C((.85, -.08, 2.3), .42, .42, .04, 'rose', 4, rot=(math.radians(18), 0, .3))
    kite.scale = (1, .55, 1); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    B((.78, -.14, 2.32), (.18, .03, .16), 'gold2', (0, 0, .3))
    for i, (x, c) in enumerate(((.45, 'teal2'), (.78, 'gold2'))):  # spare spools
        C((x, .2, .74), .11, .11, .18, c, 7)
        C((x, .2, .85), .14, .14, .03, 'wood2', 7)
    lantern_on_stone(-1.12, -.55, .85); heather(1.18, .6, 2); tuft(-1.2, .62, .8)

def chorling_rain_perch():
    ground(2.6, 1.9)
    L((-.1, .3, .05), (-.05, .3, 1.5), .07, .052, 'bark', 7)  # open branch, never caged
    L((-.05, .3, 1.42), (.62, .22, 1.78), .045, .03, 'wood', 6)
    L((-.05, .3, 1.2), (-.68, .24, 1.52), .04, .028, 'wood2', 6)
    C((-.1, .3, .14), .3, .23, .24, 'stone2', 7)
    C((.35, .2, 2.02), .62, .1, .3, 'teal2', 7)   # leaf-umbrella canopy over perch
    C((.35, .2, 1.97), .64, .56, .07, 'teal', 7)
    L((.62, .22, 1.78), (.4, .2, 1.92), .02, .016, 'wood', 5)
    for sx in (-1, 1):  # open swing perch under canopy
        L((.35+sx*.2, .2, 1.88), (.35+sx*.2, .2, 1.42), .012, .012, 'rope', 4)
    L((.08, .2, 1.4), (.62, .2, 1.4), .03, .026, 'wood2', 6)
    C((-.68, .22, 1.58), .2, .13, .13, 'rose', 7)  # nest bowl, open
    ring((-.68, .22, 1.66), .18, .04, 'gold2', maj=7, mnr=3)
    S((-.68, .22, 1.7), (.1, .085, .07), 'amber', 0)  # warm song-light
    S((-.68, .18, 1.72), (.055, .05, .045), 'amber2', 0)
    for x, z in ((-.45, 1.62), (.78, 1.86)):  # rain beads dripping off canopy/branch
        L((x, .18, z), (x, .18, z-.24), .01, .01, 'puddle2', 4)
        S((x, .18, z-.3), (.04, .04, .055), 'puddle2', 0)
    lantern_on_stone(.95, -.55, .85); puddle(-.55, -.62, .42, .27); heather(-1.05, .6, 2)

def boot_wash_trough():
    ground(2.7, 1.9)
    B((0, .25, .42), (1.7, .62, .5), 'wood')       # trough
    B((0, .25, .66), (1.56, .5, .06), 'puddle')   # wash water
    for sy in (-1, 1):
        B((0, .25+sy*.32, .7), (1.78, .09, .07), 'darkwood')
    for sx in (-1, 1):
        B((sx*.85, .25, .7), (.09, .62, .07), 'darkwood')
    for sx in (-1, 1):
        B((sx*.72, .25, .14), (.12, .56, .28), 'darkwood')
    L((-.62, .48, .68), (-.62, .48, 1.28), .035, .03, 'copper', 6)  # hand pump
    L((-.62, .48, 1.24), (-.3, .3, 1.18), .028, .022, 'copper2', 6)
    L((-.62, .48, 1.28), (-.95, .6, 1.05), .02, .016, 'darkwood', 5)  # pump handle
    S((-.98, .62, 1.02), (.055,)*3, 'wood2', 0)
    L((-.3, .3, 1.14), (-.3, .28, .78), .012, .012, 'puddle2', 4)  # water stream
    for i, x in enumerate((.35, .68)):  # scrub brushes on rim
        B((x, -.02, .76), (.3, .1, .05), 'wood2', (0, 0, .15*i))
        B((x, -.02, .72), (.28, .08, .04), 'gold2', (0, 0, .15*i))
    for sx in (-1, 1):  # clean boots beside
        B((1.05+sx*.16, -.45, .2), (.18, .23, .34), 'teal')
        B((1.05+sx*.16, -.6, .13), (.18, .19, .13), 'teal')
        B((1.05+sx*.16, -.45, .39), (.2, .25, .06), 'cream')
    lantern_on_stone(-1.05, -.52, .85); puddle(.2, -.68, .46, .28); heather(1.12, .62, 2)

def barometer_kiosk():
    ground(2.5, 1.8)
    for sx in (-1, 1):
        L((sx*.55, .3, .06), (sx*.55, .3, 1.7), .05, .042, 'darkwood', 7)
        C((sx*.55, .3, .13), .21, .16, .18, 'stone2', 7)
    B((0, .3, 1.12), (1.3, .12, 1.15), 'wood2')   # kiosk board
    B((0, .22, 1.12), (1.14, .04, .99), 'cream')
    C((0, .3, 1.94), .78, .28, .28, 'slate', 7)     # little roof
    C((-0.28, .14, 1.22), .3, .3, .06, 'brass', 8, rot=(math.pi/2, 0, 0))  # dial rim
    C((-0.28, .11, 1.22), .26, .26, .05, 'cream', 8, rot=(math.pi/2, 0, 0))
    for i in range(6):  # dial ticks, nothing written
        a = i*math.tau/6
        B((-0.28+.2*math.cos(a), .07, 1.22+.2*math.sin(a)), (.035, .02, .07), 'brass2', (0, 0, a))
    L((-0.28, .06, 1.22), (-0.13, .06, 1.37), .015, .008, 'dark', 4)  # needle
    S((-0.28, .05, 1.22), (.04, .03, .04), 'russet', 0)
    C((.38, .16, .95), .09, .075, .62, 'sky2', 7)  # glass tube beside dial
    C((.38, .16, .8), .075, .065, .3, 'puddle', 7)
    C((.38, .16, 1.3), .11, .1, .06, 'brass', 7)
    bunting((-0.55, .18, 1.66), (.55, .18, 1.66), 4)
    lantern_on_stone(.92, -.5, .85); puddle(-.7, -.6, .38, .25); heather(-1.0, .55, 2)

def storm_flag_gate():
    ground(3.0, 2.0)
    for sx in (-1, 1):
        L((sx*1.15, .25, .06), (sx*1.15, .25, 2.15), .055, .045, 'darkwood', 7)
        C((sx*1.15, .25, .14), .24, .18, .22, 'stone2', 7)
        S((sx*1.15, .25, 2.24), (.07,)*3, 'brass2', 0)
        C((sx*.92, .25, 1.86), .13, .02, .46, 'teal2' if sx < 0 else 'rose', 4,
          rot=(0, sx*math.pi/2, 0))  # pennant flags
    bunting((-1.15, .22, 2.08), (1.15, .22, 2.08), 6)
    bunting((-1.15, .22, 1.62), (1.15, .22, 1.62), 5)
    for i, x in enumerate((-.5, 0, .5)):  # stepping path under gate
        C((x, -.35, .15), .3, .26, .1, 'stone3', 7)
    lantern_on_stone(-1.25, -.55, .85); lantern_on_stone(1.25, -.55, .85)
    puddle(0, .62, .42, .26); heather(-1.3, .62, 2); tuft(1.32, .65, .8)

def cloud_wool_cart():
    ground(2.8, 2.0)
    B((0, .15, .72), (1.7, .85, .12), 'wood2')    # cart bed
    for sy in (-1, 1):
        B((0, .15+sy*.44, .95), (1.7, .06, .4), 'wood')
    for sx in (-1, 1):
        B((sx*.86, .15, .95), (.06, .85, .4), 'wood')
        ring((sx*.62, -.38, .42), .34, .055, 'darkwood', rot=(math.pi/2, 0, 0), maj=8, mnr=3)
        C((sx*.62, -.38, .42), .09, .09, .1, 'brass', 7, rot=(math.pi/2, 0, 0))
        L((sx*.62-.3, -.4, .42), (sx*.62+.3, -.4, .42), .025, .025, 'wood2', 5)
        L((sx*.62, -.4, .14), (sx*.62, -.4, .7), .025, .025, 'wood2', 5)
        L((sx*.75, -.2, .68), (sx*1.25, -.75, .3), .032, .026, 'darkwood', 6)  # handles
    for x, z, r, c in ((-.5, 1.22, .34, 'cloud'), (0, 1.36, .4, 'cloud'),
                       (.5, 1.22, .33, 'cloud2'), (-.25, 1.5, .3, 'cloud2'),
                       (.28, 1.52, .28, 'cloud')):  # cloud-wool puffs heaped in cart
        S((x, .15, z), (r, r*.8, r*.66), c, 0)
    L((-.7, -.32, .9), (-.7, -.32, 1.5), .025, .02, 'darkwood', 6)  # lantern pole
    lantern(-.7, -.32, 1.62, .8)
    puddle(.75, -.68, .4, .26); heather(-1.2, .62, 2); tuft(1.22, .65, .8)

def hailstone_sorting_table():
    ground(2.7, 1.9)
    B((0, .1, .86), (1.9, .8, .09), 'wood2')
    for sx in (-1, 1):
        for sy in (-1, 1):
            B((sx*.82, .1+sy*.3, .42), (.1, .1, .84), 'darkwood')
    for i, (x, c) in enumerate(((-.58, 'sky2'), (0, 'puddle2'), (.58, 'cloud'))):
        C((x, .12, .98), .34, .27, .14, 'ceramic' if i != 1 else 'teal', 8)  # sorting bowls
        for j in range(4):  # pale hailstones, sorted by size
            a = j*1.7 + i
            S((x+.14*math.cos(a), .12+.11*math.sin(a), 1.08), (.07+.02*i,)*3, c, 0)
    B((-.72, -.28, .93), (.34, .2, .04), 'pale', (0, 0, .2))  # blank tally slate
    L((.55, -.3, .93), (.85, -.42, .93), .018, .012, 'wood', 4)  # scoop handle
    C((.48, -.27, .95), .1, .06, .07, 'brass', 7)
    C((.72, -.68, .34), .3, .24, .5, 'rope', 7)   # basket of sorted stones
    S((.72, -.68, .62), (.2, .17, .12), 'sky2', 0)
    lantern_on_stone(-1.08, -.55, .85); heather(1.15, .6, 2); puddle(-.3, -.7, .4, .25)

def wind_ribbon_fence():
    ground(3.0, 1.9)
    for i, x in enumerate((-1.2, -.4, .4, 1.2)):
        L((x, .35, .06), (x, .35, 1.35), .045, .038, 'darkwood', 7)
        C((x, .35, .12), .2, .15, .18, 'stone2', 7)
        S((x, .35, 1.42), (.06,)*3, 'brass2', 0)
    for z in (.62, 1.12):
        L((-1.32, .35, z), (1.32, .35, z), .028, .028, 'wood', 6)
    cols = ('rose', 'gold2', 'teal2', 'heather2', 'sky', 'orange')
    for i in range(6):  # ribbons streaming sideways in the wind
        x = -1.05 + i*.42; z = 1.12 if i % 2 else .62
        for j in range(3):
            B((x+.16+j*.17, .3, z-.04-j*.05), (.2, .025, .09), cols[i],
              (0, math.radians(-8-j*7), math.radians(-6-j*6)))
        S((x, .3, z), (.045, .04, .045), 'brass2', 0)
    lantern_on_stone(0, -.6, .85); puddle(-.95, -.62, .42, .26); heather(1.3, .65, 2); tuft(-1.35, .62, .8)

def thunder_tea_cart():
    ground(2.8, 2.0)
    B((0, .1, .78), (1.8, .8, .1), 'wood2')       # cart top
    B((0, .1, .45), (1.6, .66, .55), 'teal')      # cart body
    for sx in (-1, 1):
        ring((sx*.66, -.36, .36), .3, .05, 'darkwood', rot=(math.pi/2, 0, 0), maj=8, mnr=3)
        C((sx*.66, -.36, .36), .08, .08, .1, 'brass', 7, rot=(math.pi/2, 0, 0))
        L((sx*.66-.26, -.38, .36), (sx*.66+.26, -.38, .36), .022, .022, 'wood2', 5)
        L((sx*.66, -.38, .12), (sx*.66, -.38, .6), .022, .022, 'wood2', 5)
        L((sx*.78, .42, .8), (sx*.78, .42, 1.92), .035, .03, 'darkwood', 6)  # canopy posts
    B((0, .18, 2.0), (2.0, 1.05, .07), 'rose', (math.radians(12), 0, 0))  # canopy
    B((0, -.32, 1.88), (2.0, .08, .16), 'rose2', (math.radians(12), 0, 0))
    for x in (-.66, 0, .66):
        B((x, .18, 2.045), (.34, 1.06, .03), 'cream', (math.radians(12), 0, 0))
    S((-.42, .12, 1.02), (.24, .2, .2), 'copper', 0)   # kettle
    C((-.42, .12, 1.24), .1, .13, .08, 'copper2', 7)
    L((-.6, .05, 1.05), (-.82, -.05, 1.2), .035, .02, 'copper', 6)  # spout
    ring((-.42, .12, 1.32), .13, .02, 'darkwood', rot=(0, math.pi/2, 0), maj=7, mnr=3)
    for x, c in ((.18, 'cream'), (.52, 'sky2')):  # cups with steam curls
        C((x, -.05, .9), .11, .08, .12, c, 7)
        C((x, -.05, .97), .095, .095, .025, 'amber2', 7)
        L((x, -.05, 1.0), (x+.06, -.05, 1.22), .014, .008, 'cloud', 4)
    C((.72, .32, .92), .16, .12, .2, 'ceramic', 7)  # teapot jar
    bunting((-0.78, .38, 1.86), (.78, .38, 1.86), 5)
    lantern(.95, -.5, .62, .85)  # cart lantern, chapter ends on a light
    L((.95, -.5, .95), (.82, -.2, .85), .016, .016, 'darkwood', 5)
    puddle(-.85, -.65, .4, .26); heather(1.2, .62, 2); tuft(-1.22, .6, .8)

PROPS = [('storm_jar_shelf', storm_jar_shelf, 'Storm jar shelf: three-shelf darkwood stand under a slate cap holding eight sealed keepsake jars of plain coloured glass with cloud puffs inside (no charge or energy claim), lit lantern and drip puddle beside it'),
         ('puddle_mirror_basin', puddle_mirror_basin, 'Puddle mirror basin: round stone basin of still puddle water reflecting a cloud puff and amber light, ripple ring, rim stones, reeds and a lit lantern'),
         ('anemometer_cup_post', anemometer_cup_post, 'Anemometer cup post: darkwood post with three coloured wind cups on brass arms, blank tally dial with ticks only (nothing written), lit lantern and puddle'),
         ('kite_spool_bench', kite_spool_bench, 'Kite spool bench: bench with one big cream string spool in a frame, string running up to a small rose kite aloft, two spare spools and a lit lantern'),
         ('chorling_rain_perch', chorling_rain_perch, 'Chorling rain perch: open branch with a teal leaf-umbrella canopy over an open swing perch and nest bowl with warm song-light (never caged, no door, no bars), rain beads dripping, lit lantern below'),
         ('boot_wash_trough', boot_wash_trough, 'Boot wash trough: wooden trough of wash water with a copper hand pump streaming in, scrub brushes on the rim, clean teal boots beside it, lit lantern and puddle'),
         ('barometer_kiosk', barometer_kiosk, 'Barometer kiosk: roofed board with a brass-rimmed blank dial (ticks and needle only, nothing written), glass tube beside it, bunting, lit lantern and puddle'),
         ('storm_flag_gate', storm_flag_gate, 'Storm flag gate: two darkwood posts with teal and rose pennants and double bunting strings over a stepping-stone path, lit lanterns both sides'),
         ('cloud_wool_cart', cloud_wool_cart, 'Cloud wool cart: wooden hand cart heaped with soft cloud-wool puffs, spoked wheels, handles and a lit lantern on a pole'),
         ('hailstone_sorting_table', hailstone_sorting_table, 'Hailstone sorting table: work table with three bowls of pale hailstones sorted by size, blank tally slate, brass scoop, basket of sorted stones and a lit lantern'),
         ('wind_ribbon_fence', wind_ribbon_fence, 'Wind ribbon fence: four-post fence with six coloured ribbons streaming sideways in the wind, lit lantern and puddle in front'),
         ('thunder_tea_cart', thunder_tea_cart, 'Thunder tea cart: teal tea cart under a rose canopy with a copper kettle, two steaming cups, teapot jar, bunting and a lit cart lantern (the chapter ends on a light)')]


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
kit, mat = 'stormcrown_batch3', 'StormCrownBatch3Vertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_stormcrown_batch3.py',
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
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.32, .26, .2, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.42, .36, .3, 1); sc.world = w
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
