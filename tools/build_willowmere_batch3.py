"""Willowmere batch 3 kit: Reedmarsh dusk / chain-of-whispers set
dressing (story bible digest, Ch II Willowmere). Turtles sort
tide-letters, frogs sing, owls carry letters overhead, small moss
bells mark the Quiet Chorus, a chalk hand marks the Hollow Hand, a
ring of ears marks the Court of Listeners, Chorlings rest in an
open ring, never caged; the dusk ferry lantern mast ends the set
on a light. Lean by design (ratchet: kit avg must not regress):
fewer, larger primitives, avg target <=850 tris. Procedural
low-poly GLBs, primitives only. NO open mystery answered: no Bell
maker/crack, no energy source, no XII, no Listener, no wall
builder, no Chorling origins. Letters/boards blank. Willowmere
decor rule: each prop is a self-contained replace/merge cluster.

Run: blender --background --factory-startup --python tools/build_willowmere_batch3.py -- [--sheet /abs/sheet.png]
Writes art/models/willowmere_batch3/ (+MANIFEST.json).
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
random.seed(121904)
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

def moss_bell(x, y, z, s=1.0):
    """Small local Quiet Chorus moss bell."""
    C((x, y, z), .17*s, .07*s, .3*s, 'brass', 8)
    S((x, y, z+.16*s), (.15*s, .14*s, .09*s), 'moss', 0)
    S((x, y, z-.19*s), (.05*s,)*3, 'darkwood', 0)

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

# ---------------- Willowmere batch 3 kit ----------------
def turtle_tide_letter_sorting_table():
    ground(3.2, 2.2, water=False)
    B((-.15, .15, .82), (2.0, .85, .1), 'wood2')                 # table top
    for sx in (-1, 1):
        for sy in (-1, 1):
            L((-.15+sx*.88, .15+sy*.32, .08), (-.15+sx*.88, .15+sy*.32, .8), .05, .045, 'darkwood', 5)
    B((-.15, .48, 1.22), (1.9, .1, .72), 'wood')                 # pigeonhole back
    for i, x in enumerate((-.78, -.15, .48)):                    # letter slots
        B((x, .4, 1.22), (.5, .16, .56), 'dark')
        B((x, .3, 1.18), (.38, .04, .42), 'paper' if i % 2 else 'cream', (0, 0, .08*(i-1)))
    for i in range(3):                                           # tide bottles
        x = -.85+i*.34
        C((x, -.12, 1.05), .09, .075, .34, 'teal', 6)
        B((x, -.2, 1.05), (.1, .02, .14), 'paper')
    B((.62, -.12, .92), (.52, .4, .1), 'reed2')                  # satchel
    B((.62, -.3, 1.0), (.16, .04, .14), 'brass')
    turtle(.95, -.55, .12, .95)
    lantern_post(-1.38, -.55, 1.45, .95)
    reeds(1.45, .75)

def frog_rain_barrel_choir():
    ground(3.1, 2.2, water=False)
    for i, (x, y, h) in enumerate(((-.85, .1, .95), (0, .35, 1.2), (.85, .1, .8))):
        C((x, y, h/2+.08), .42, .36, h, 'wood' if i % 2 else 'wood2', 8)
        C((x, y, h+.1), .37, .37, .06, 'water2', 8)
        C((x, y, h*.55), .44, .44, .07, 'darkwood', 8)
    frog(-.85, .05, 1.12, 1.0)
    frog(.85, .05, .98, .85)
    frog(0, -.72, .12, 1.05)
    L((-1.3, .75, 1.9), (0, .4, 1.55), .05, .04, 'bark', 5)      # gutter branch
    L((-1.3, .75, .1), (-1.3, .75, 1.9), .07, .055, 'bark', 6)
    S((-1.05, .62, 2.05), (.42, .34, .36), 'sage', 0)
    L((-.15, .38, 1.52), (-.15, .38, 1.32), .014, .014, 'dew', 4)  # drip
    S((-.15, .38, 1.26), (.045, .04, .07), 'dew', 0)
    lantern_post(1.42, -.6, 1.35, .9)
    lily_pad(-1.15, -.75, .14, .28)

def chalk_hand_waystone_board():
    ground(3.0, 2.1, water=False)
    for sx in (-1, 1):
        L((sx*.85, .25, .08), (sx*.85, .25, 1.95), .07, .06, 'darkwood', 6)
        C((sx*.85, .25, .12), .26, .2, .18, 'stone2', 7)
    B((0, .22, 1.35), (1.95, .12, 1.25), 'slate')                # board
    B((0, .14, 1.35), (1.78, .05, 1.08), 'dark')
    # chalk hand (Hollow Hand mark): palm + five fingers, cream
    S((-.15, .08, 1.16), (.32, .07, .38), 'chalk', 0)
    for i, (dx, ln) in enumerate(((-.38, .34), (-.2, .46), (0, .5), (.19, .42))):
        L((dx-.05, .08, 1.28), (dx-.05, .08, 1.28+ln), .06, .048, 'chalk', 5)
    L((.12, .08, 1.18), (.42, .08, 1.42), .055, .045, 'chalk', 5)  # thumb
    B((0, .1, 2.08), (2.15, .62, .09), 'reed2', (math.radians(18), 0, 0))  # roof
    C((1.15, -.45, .28), .27, .21, .44, 'wood2', 7)              # chalk bucket
    for i in range(3):
        B((1.04+i*.12, -.45, .58), (.06, .06, .3), 'chalk', (0, .18*(i-1), 0))
    S((-1.15, -.55, .16), (.3, .24, .16), 'stone', 0)
    lantern_post(-1.42, -.5, 1.3, .9)
    reeds(1.45, .8)

def ear_ring_listening_post():
    ground(3.0, 2.2, water=False)
    L((0, .35, .08), (0, .35, 1.15), .09, .07, 'darkwood', 6)
    C((0, .35, .13), .34, .27, .2, 'stone2', 8)
    ring((0, .3, 1.85), .72, .09, 'brass', rot=(math.pi/2, 0, 0), maj=11, mnr=3)
    for i in range(6):                                           # ears around ring
        a = i*math.tau/6+.3
        S((.72*math.cos(a), .18, 1.85+.72*math.sin(a)), (.13, .06, .18), 'ear', 0)
        S((.72*math.cos(a), .12, 1.85+.72*math.sin(a)), (.07, .04, .1), 'lily', 0)
    B((0, -.55, .48), (1.5, .5, .12), 'wood2')                   # listening bench
    B((0, -.55, .58), (1.36, .42, .1), 'cushion')
    for sx in (-1, 1):
        L((sx*.62, -.55, .08), (sx*.62, -.55, .44), .05, .045, 'darkwood', 5)
    B((1.15, -.35, .55), (.48, .34, .62), 'wood')                # letter box
    B((1.15, -.54, .72), (.3, .03, .06), 'dark')
    lantern_post(-1.35, -.55, 1.4, .92)
    reeds(1.45, .8)

def moss_bell_chime_stand():
    ground(3.1, 2.2)
    for sx in (-1, 1):
        L((sx*1.05, .3, .1), (sx*.72, .3, 2.0), .07, .055, 'bark', 6)
        C((sx*1.05, .3, .13), .3, .23, .2, 'stone2', 7)
    L((-.82, .3, 1.95), (.82, .3, 1.95), .045, .045, 'darkwood', 5)
    for i, (x, s) in enumerate(((-.55, .95), (0, 1.2), (.55, .95))):
        L((x, .28, 1.95), (x, .28, 1.72), .014, .014, 'rope', 4)
        moss_bell(x, .24, 1.42, s)
    S((0, .32, 2.12), (.5, .36, .3), 'moss', 0)
    frog(-.75, -.6, .14, .95)
    turtle(.8, -.62, .12, .8)
    lantern_post(1.4, -.55, 1.3, .9)
    lily_pad(-1.2, -.8, .14, .28)
    reeds(-1.5, .8)

def chorling_dusk_open_ring():
    ground(3.2, 2.2, water=False)
    # open ring, no door/bars: Chorlings come and go freely
    ring((0, .35, 1.55), .95, .1, 'reed2', rot=(math.pi/2, 0, 0), maj=12, mnr=3)
    for sx in (-1, 1):
        L((sx*.68, .35, .95), (sx*.82, .35, .1), .06, .05, 'bark', 5)
        C((sx*.82, .35, .12), .28, .22, .18, 'stone2', 7)
    for i in range(5):                                           # light dots on ring
        a = math.radians(35+i*28)
        S((.95*math.cos(a), .22, 1.55+.95*math.sin(a)), (.06,)*3, 'amber', 0)
    B((0, -.15, .3), (1.5, .85, .22), 'wood2')                   # cushion nest
    B((-.4, -.15, .46), (.66, .7, .12), 'cushion')
    B((.42, -.15, .46), (.66, .7, .12), 'cushion2')
    C((-1.15, -.7, .2), .26, .2, .18, 'teal', 7)                 # water dish
    C((-1.15, -.7, .3), .21, .21, .03, 'water2', 7)
    C((1.15, -.7, .2), .26, .2, .18, 'lily', 7)                  # berry dish
    for i in range(4):
        a = i*1.6
        S((1.15+.1*math.cos(a), -.7+.08*math.sin(a), .33), (.06,)*3, 'berry', 0)
    lantern_post(-1.45, -.45, 1.35, .9)
    lantern_post(1.45, -.45, 1.35, .9)

def three_reflections_mirror_stones():
    ground(3.3, 2.3)
    for i, (x, y) in enumerate(((-.95, -.35), (.95, -.35), (0, .62))):
        C((x, y, .17), .62, .55, .1, 'mirror', 9)                # mirror pool
        C((x, y, .23), .42, .38, .04, 'water2', 8)
        S((x-.15, y-.12, .27), (.2, .13, .03), 'cream', 0)       # reflected light
    C((0, -.05, .32), .4, .32, .42, 'stone', 8)                  # centre stone
    L((0, -.05, .5), (0, -.05, 1.2), .04, .035, 'darkwood', 5)
    moss_bell(0, -.08, 1.02, 1.05)
    frog(-.95, -.38, .26, .85)
    turtle(.95, -.4, .24, .75)
    for x in (-1.45, 1.45):
        S((x, -.8, .2), (.08, .07, .09), 'amber', 0)
    reeds(-1.5, .85); reeds(1.5, .85)

def dusk_ferry_lantern_mast():
    ground(3.3, 2.2)
    for i in range(4):                                           # dock planks
        B((-1.15+i*.55, .45, .32), (.5, .95, .09), 'wood2' if i % 2 else 'wood')
    for x in (-1.25, .45):
        L((x, .45, .05), (x, .45, .34), .07, .06, 'darkwood', 6)
    L((.95, .35, .1), (.95, .35, 2.55), .08, .06, 'bark', 7)     # mast
    L((.95, .35, 2.5), (.15, .35, 2.5), .04, .04, 'darkwood', 5)
    L((.3, .35, 2.5), (.3, .35, 2.28), .014, .014, 'rope', 4)
    lantern(.3, .3, 1.92, 1.25)                                  # ends on a light
    L((.95, .35, 2.45), (-.55, -.55, .5), .02, .02, 'rope', 4)   # stay rope
    B((1.22, .35, 2.32), (.5, .03, .3), 'lily', (0, 0, -.12))    # dusk flag
    # little ferry boat with a turtle ferryman
    B((-.55, -.62, .34), (1.7, .62, .3), 'teal')
    B((-1.48, -.62, .42), (.5, .5, .24), 'wood2', (0, 0, .5))
    B((.38, -.62, .42), (.5, .5, .24), 'wood2', (0, 0, -.5))
    B((-.55, -.62, .52), (1.5, .48, .08), 'reed2')
    turtle(-.55, -.62, .56, .8)
    frog(-1.25, .42, .38, .85)
    lily_pad(1.25, -.85, .14, .28)

def owl_letter_perch_stand():
    ground(3.0, 2.2, water=False)
    L((-.35, .4, .08), (-.2, .35, 1.9), .13, .09, 'bark', 7)
    L((-.2, .35, 1.9), (.85, .15, 2.15), .07, .045, 'bark', 6)   # perch branch
    L((-.35, .4, .1), (-1.05, -.15, .26), .09, .06, 'bark', 6)
    S((-.45, .5, 2.2), (.55, .42, .45), 'sage', 0)
    # owl messenger on the branch
    S((.45, .18, 2.42), (.3, .27, .38), 'weathered', 0)
    S((.45, .1, 2.78), (.27, .24, .26), 'heron', 0)
    for sx in (-1, 1):
        C((.45+sx*.17, .12, 3.02), .07, .01, .2, 'weathered', 5, (0, sx*.35, 0))
        S((.45+sx*.11, -.1, 2.8), (.075, .04, .09), 'cream', 0)
        S((.45+sx*.3, .2, 2.42), (.11, .2, .3), 'slate', 0)      # wings
    C((.45, -.13, 2.66), .05, .01, .1, 'amber', 5, (math.pi/2.4, 0, 0))
    B((.45, -.16, 2.3), (.34, .04, .26), 'paper', (.3, 0, .1))   # blank letter
    B((.95, -.5, .62), (.55, .36, .72), 'wood2')                 # letter box
    B((.95, -.7, .82), (.36, .03, .06), 'dark')
    C((.95, -.5, 1.04), .4, .24, .13, 'slate', 7)
    lantern_post(-1.25, -.6, 1.35, .92)
    reeds(1.45, .8)

def willow_lily_tea_trolley():
    ground(3.1, 2.2, water=False)
    B((0, 0, .72), (1.9, .9, .12), 'wood2')                      # cart bed
    for sx in (-1, 1):                                           # disc wheels
        C((sx*.68, -.18, .42), .42, .42, .1, 'darkwood', 9, (math.pi/2, 0, 0))
        C((sx*.68, -.24, .42), .13, .13, .12, 'brass', 7, (math.pi/2, 0, 0))
        L((sx*1.0, .3, .72), (sx*1.3, .55, .95), .035, .03, 'wood', 5)  # handles
        L((sx*.82, .32, .78), (sx*.82, .32, 1.85), .04, .035, 'darkwood', 5)
    B((0, .18, 1.95), (2.05, 1.0, .09), 'lily2', (math.radians(10), 0, 0))  # canopy
    for i in range(4):
        S((-.75+i*.5, -.32, 1.82), (.13, .1, .1), 'lily', 0)
    S((-.45, -.05, 1.0), (.26, .24, .22), 'slate', 0)            # kettle
    L((-.66, -.05, 1.02), (-.88, -.12, 1.16), .045, .025, 'slate', 5)
    C((-.45, -.05, 1.22), .11, .14, .08, 'brass', 7)
    for i, x in enumerate((.15, .52, .86)):                      # cups
        C((x, -.18, .86), .1, .08, .15, ('teal', 'lily', 'sage')[i], 7)
    lily_pad(.55, .42, .8, .3)
    L((.82, -.1, 1.85), (.82, -.1, 1.66), .013, .013, 'rope', 4)
    lantern(.82, -.12, 1.38, .85)
    frog(-1.25, -.65, .12, .9)
    reeds(1.5, .85)

def marsh_berry_pie_stand():
    ground(3.1, 2.2, water=False)
    B((0, .05, .78), (2.0, .85, .12), 'wood2')                   # counter
    for sx in (-1, 1):
        for sy in (-1, 1):
            L((sx*.9, .05+sy*.33, .08), (sx*.9, .05+sy*.33, .76), .05, .045, 'darkwood', 5)
        L((sx*.95, .38, .08), (sx*.95, .38, 2.0), .05, .042, 'darkwood', 5)
    for i in range(4):                                           # striped awning
        B((-.78+i*.52, .12, 2.08), (.5, 1.05, .07), 'cushion' if i % 2 else 'cream',
          (math.radians(16), 0, 0))
    for i, x in enumerate((-.62, 0, .62)):                       # berry pies
        C((x, -.08, .92), .27, .22, .13, 'pale', 8)
        C((x, -.08, 1.0), .23, .23, .04, 'berry', 8)
        S((x, -.08, 1.06), (.07,)*3, 'lily', 0)
    B((1.25, -.55, .34), (.62, .5, .52), 'wood')                 # berry crate
    for i in range(4):
        S((1.12+.18*(i % 2), -.65+.2*(i//2), .66), (.09,)*3, 'berry', 0)
    B((0, -.42, .55), (.8, .04, .34), 'paper')                   # blank sign
    frog(-1.3, -.6, .12, .95)
    lantern_post(1.45, .55, 1.45, .9)
    reeds(-1.5, .85)

def turtle_shell_rain_shelter():
    ground(3.2, 2.2, water=False)
    # open-front shell shelter: a resting place, never an enclosure
    S((0, .38, .82), (1.15, .95, .82), 'shell', 0)
    S((0, .42, .95), (.88, .72, .62), 'shell2', 0)
    S((0, -.28, .62), (.58, .26, .44), 'dark', 0)                 # open doorway shade
    for i, (x, y, z) in enumerate(((-.55, .1, 1.28), (.3, .55, 1.42), (.72, .05, 1.05))):
        S((x, y, z), (.3, .26, .14), 'moss' if i % 2 else 'moss2', 0)
    B((-.42, -.55, .24), (.72, .55, .18), 'cushion')             # cushions at mouth
    B((.45, -.55, .24), (.72, .55, .18), 'cushion2')
    L((1.05, .3, 1.25), (1.35, -.25, .95), .035, .03, 'bark', 5)  # rain gutter
    C((1.38, -.35, .34), .3, .25, .56, 'wood2', 8)               # rain barrel
    C((1.38, -.35, .64), .26, .26, .05, 'water2', 8)
    frog(-1.15, -.7, .12, .95)
    lantern_post(-1.45, -.35, 1.35, .92)
    for i, x in enumerate((-.35, .35)):
        C((x, -1.0, .14), .32, .27, .1, 'stone3' if i else 'stone', 8)
    reeds(1.5, .85)

PROPS = [('turtle_tide_letter_sorting_table', turtle_tide_letter_sorting_table, 'Turtle tide-letter sorting table: pigeonhole table with blank tide-letters, tide bottles, satchel, turtle sorter and a lit lantern'),
         ('frog_rain_barrel_choir', frog_rain_barrel_choir, 'Frog rain barrel choir: three rain barrels under a willow gutter, frogs singing on the rims, a drip falling and a lit lantern'),
         ('chalk_hand_waystone_board', chalk_hand_waystone_board, 'Chalk hand waystone board: dark board bearing a cream chalk hand (Hollow Hand mark), chalk bucket and a lit lantern'),
         ('ear_ring_listening_post', ear_ring_listening_post, 'Ear ring listening post: brass ring of ears (Court of Listeners seal motif) over a listening bench, letter box and a lit lantern'),
         ('moss_bell_chime_stand', moss_bell_chime_stand, 'Moss bell chime stand: A-frame with three small Quiet Chorus moss bells, frog and turtle listeners and a lit lantern'),
         ('chorling_dusk_open_ring', chorling_dusk_open_ring, 'Chorling dusk open ring: open reed ring with light dots over a cushion nest (open, never caged), berry and water dishes and twin lit lanterns'),
         ('three_reflections_mirror_stones', three_reflections_mirror_stones, 'Three Reflections mirror stones: three mirror pools reflecting the light around a centre stone with a small Quiet Chorus moss bell, frog and turtle'),
         ('dusk_ferry_lantern_mast', dusk_ferry_lantern_mast, 'Dusk ferry lantern mast: dock and little ferry boat with a turtle ferryman, tall mast with a big lit lantern ending the day on a light'),
         ('owl_letter_perch_stand', owl_letter_perch_stand, 'Owl letter perch stand: owl messenger with a blank letter on a willow branch over a letter box and a lit lantern'),
         ('willow_lily_tea_trolley', willow_lily_tea_trolley, 'Willow lily tea trolley: wheeled tea cart with lily canopy, steaming kettle, three cups, hanging lit lantern and a frog customer'),
         ('marsh_berry_pie_stand', marsh_berry_pie_stand, 'Marsh berry pie stand: striped awning over three berry pies, berry crate, blank sign, frog baker and a lit lantern'),
         ('turtle_shell_rain_shelter', turtle_shell_rain_shelter, 'Turtle shell rain shelter: open-front mossy shell shelter with cushions at its mouth, rain gutter and barrel, frog guest and a lit lantern')]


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
kit, mat = 'willowmere_batch3', 'WillowmereBatch3Vertex'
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
assert avg <= 850, ('lean avg target', avg)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_willowmere_batch3.py',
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
