"""Willowmere batch 4 kit: Reedmarsh ferry-day / chain-of-whispers
set dressing (story bible digest, Ch II Willowmere). Frogs keep
the croak beat, turtles run the ferry tickets, owls lock letters
for the night run, small moss bells mark the Quiet Chorus, a
chalk hand marks the Hollow Hand, a ring of ears marks the Court
of Listeners, Chorlings ride an open lantern float, never caged;
lantern light ends every cluster. Lean by design (ratchet: kit
avg must not regress): fewer, larger primitives, avg <=750 tris. Procedural
low-poly GLBs, primitives only. NO open mystery answered: no Bell
maker/crack, no energy source, no XII, no Listener, no wall
builder, no Chorling origins. Letters/boards blank. Willowmere
decor rule: each prop is a self-contained replace/merge cluster.

Run: blender --background --factory-startup --python tools/build_willowmere_batch4.py -- [--sheet /abs/sheet.png]
Writes art/models/willowmere_batch4/ (+MANIFEST.json).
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
random.seed(121907)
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

# ---------------- Willowmere batch 4 kit ----------------
def owl(x, y, z, s=1.0):
    S((x, y, z+.3*s), (.28*s, .25*s, .36*s), 'weathered', 0)
    S((x, y-.06*s, z+.62*s), (.25*s, .22*s, .24*s), 'heron', 0)
    for sx in (-1, 1):
        C((x+sx*.15*s, y-.04*s, z+.85*s), .06*s, .01*s, .18*s, 'weathered', 5, (0, sx*.35, 0))
        S((x+sx*.1*s, y-.24*s, z+.64*s), (.07*s, .04*s, .085*s), 'cream', 0)
        S((x+sx*.28*s, y+.02*s, z+.3*s), (.1*s, .18*s, .28*s), 'slate', 0)
    C((x, y-.27*s, z+.5*s), .045*s, .01*s, .09*s, 'amber', 5, (math.pi/2.4, 0, 0))

def frog_croak_metronome_post():
    ground(3.0, 2.2, water=False)
    B((-.2, .1, .55), (.85, .6, 1.0), 'wood2')                   # metronome case
    B((-.2, -.22, .62), (.62, .05, .78), 'dark')
    L((-.2, -.28, .3), (.12, -.28, 1.28), .035, .025, 'brass2', 5)  # swinging arm
    S((.02, -.3, 1.02), (.1, .06, .13), 'amber', 0)             # bob weight
    for i in range(3):                                           # beat pegs
        S((-.48+i*.28, -.26, .22), (.055,)*3, 'cream', 0)
    frog(.75, -.55, .12, 1.05)
    frog(1.15, -.1, .12, .8)
    C((.85, .45, .3), .34, .28, .44, 'wood', 8)                 # drum barrel
    C((.85, .45, .54), .3, .3, .05, 'cream', 8)
    lantern_post(-1.35, -.55, 1.35, .9)
    reeds(1.45, .8)

def turtle_ferry_ticket_booth():
    ground(3.2, 2.2, water=False)
    B((0, .35, .95), (1.9, .75, 1.75), 'wood')                   # booth body
    B((0, -.05, 1.12), (1.35, .06, .72), 'dark')                 # ticket window
    B((0, -.18, .72), (1.7, .34, .09), 'wood2')                  # counter ledge
    for i, x in enumerate((-.45, 0, .45)):                       # blank tickets
        B((x, -.14, .82), (.3, .03, .2), 'paper' if i % 2 else 'lily2', (0, 0, .1*(i-1)))
    B((0, .28, 2.0), (2.25, 1.15, .1), 'reed2', (math.radians(14), 0, 0))  # roof
    B((0, -.3, 1.78), (1.1, .05, .3), 'cream')                   # blank sign
    turtle(-1.05, -.6, .12, .9)
    C((1.2, -.55, .32), .27, .22, .5, 'teal', 7)                 # fare bucket
    S((1.2, -.55, .62), (.12, .1, .07), 'brass2', 0)
    lantern_post(1.45, .5, 1.45, .9)
    reeds(-1.5, .85)

def owl_night_letter_locker():
    ground(3.0, 2.2, water=False)
    B((-.25, .3, .95), (1.5, .6, 1.8), 'slate')                  # locker bank
    for i in range(3):
        for j in range(2):
            x = -.72+i*.47; z = .55+j*.78
            B((x, -.02, z), (.38, .05, .64), 'teal' if (i+j) % 2 else 'sage')
            S((x+.12, -.07, z), (.04,)*3, 'brass2', 0)
    B((-.25, -.06, 1.62), (.9, .04, .12), 'dark')                # letter slot
    B((-.25, .25, 1.95), (1.8, .95, .1), 'darkwood', (math.radians(12), 0, 0))
    L((.85, .35, .08), (.85, .35, 1.55), .07, .055, 'bark', 6)   # perch post
    L((.45, .3, 1.55), (1.25, .3, 1.62), .045, .04, 'bark', 5)
    owl(.85, .28, 1.62, .9)
    B((.85, .02, 1.98), (.3, .04, .22), 'paper', (.3, 0, .08))   # blank letter
    lantern_post(-1.4, -.55, 1.35, .9)
    reeds(1.45, .8)

def moss_bell_rain_chain():
    ground(3.1, 2.2)
    for sx in (-1, 1):
        L((sx*1.05, .35, .1), (sx*1.05, .35, 2.05), .065, .052, 'bark', 6)
        C((sx*1.05, .35, .13), .29, .22, .2, 'stone2', 7)
    L((-1.15, .35, 2.02), (1.15, .35, 2.02), .04, .04, 'darkwood', 5)
    B((0, .42, 2.22), (2.0, .85, .08), 'moss2', (math.radians(16), 0, 0))  # mossy drip roof
    for i, x in enumerate((-.68, 0, .68)):                       # rain chains + bells
        L((x, .18, 1.98), (x, .18, 1.2), .016, .016, 'brass', 4)
        for j in range(3):
            S((x, .16, 1.82-j*.26), (.045, .04, .06), 'dew', 0)
        moss_bell(x, .14, .98, .92)
        C((x, .05, .2), .3, .24, .14, 'stone', 8)                # splash basin
        C((x, .05, .28), .24, .24, .04, 'water2', 8)
    frog(-1.25, -.65, .14, .85)
    lantern_post(1.42, -.55, 1.3, .88)
    lily_pad(-1.2, -.85, .14, .26)

def chalk_hand_ferry_sign():
    ground(3.0, 2.1, water=False)
    L((-.55, .25, .08), (-.55, .25, 2.15), .075, .06, 'darkwood', 6)
    C((-.55, .25, .12), .27, .21, .18, 'stone2', 7)
    B((.25, .2, 1.72), (1.85, .1, .62), 'slate')                 # ferry board
    B((.25, .13, 1.72), (1.68, .05, .47), 'dark')
    S((-.28, .08, 1.62), (.2, .06, .24), 'chalk', 0)             # chalk hand palm
    for dx, ln in ((-.44, .24), (-.3, .32), (-.16, .35), (-.03, .29)):
        L((dx, .08, 1.72), (dx, .08, 1.72+ln), .042, .034, 'chalk', 5)
    L((.02, .08, 1.64), (.24, .08, 1.82), .04, .032, 'chalk', 5)  # thumb
    B((.78, .08, 1.72), (.62, .04, .16), 'cream')                # blank arrow bar
    C((1.12, .08, 1.72), .14, .01, .3, 'cream', 5, (0, -math.pi/2, 0))
    B((.15, .2, .98), (1.25, .09, .42), 'wood2')                 # lower blank board
    C((.95, -.5, .26), .25, .2, .42, 'wood2', 7)                 # chalk bucket
    B((.9, -.5, .54), (.06, .06, .28), 'chalk', (0, .15, 0))
    B((1.02, -.5, .54), (.06, .06, .28), 'chalk', (0, -.12, 0))
    lantern_post(-1.35, -.55, 1.35, .9)
    reeds(1.45, .8)

def ear_ring_echo_bench():
    ground(3.1, 2.2, water=False)
    for sx in (-1, 1):
        L((sx*.95, .45, .08), (sx*.95, .45, 1.7), .06, .05, 'darkwood', 6)
        C((sx*.95, .45, .12), .27, .21, .18, 'stone2', 7)
    ring((0, .42, 1.72), .62, .075, 'brass', rot=(math.pi/2, 0, 0), maj=10, mnr=3)
    for i in range(6):                                           # ears around ring
        a = i*math.tau/6+.3
        S((.62*math.cos(a), .3, 1.72+.62*math.sin(a)), (.115, .055, .16), 'ear', 0)
    B((0, -.3, .46), (1.85, .58, .12), 'wood2')                  # echo bench
    B((0, -.3, .56), (1.7, .48, .1), 'sage')
    for sx in (-1, 1):
        L((sx*.78, -.3, .08), (sx*.78, -.3, .42), .05, .045, 'darkwood', 5)
        C((sx*1.3, -.55, .34), .24, .3, .52, 'teal', 7)          # echo jars
        C((sx*1.3, -.55, .62), .19, .19, .05, 'dark', 7)
    frog(0, -.32, .6, .8)                                        # listener on bench
    lantern_post(-1.45, -.5, 1.35, .9)
    reeds(1.5, .85)

def chorling_lantern_ferry_float():
    ground(3.3, 2.3)
    B((0, 0, .3), (2.2, 1.05, .24), 'wood2')                     # open float deck
    B((-1.28, 0, .38), (.55, .8, .2), 'reed2', (0, 0, .45))
    B((1.28, 0, .38), (.55, .8, .2), 'reed2', (0, 0, -.45))
    B((-.45, 0, .5), (.8, .7, .14), 'cushion')                   # open cushion nest
    B((.42, 0, .5), (.72, .7, .14), 'cushion2')
    # open lantern arch over the nest: no door, no bars, never caged
    ring((0, .3, 1.28), .78, .07, 'reed2', rot=(math.pi/2, 0, 0), maj=11, mnr=3)
    for i in range(5):
        a = math.radians(35+i*28)
        S((.78*math.cos(a), .18, 1.28+.78*math.sin(a)), (.055,)*3, 'amber', 0)
    for sx in (-1, 1):
        L((sx*.58, .3, .78), (sx*.72, .3, .4), .05, .045, 'bark', 5)
    C((-1.05, -.62, .48), .22, .17, .15, 'teal', 7)              # water dish
    C((1.05, -.62, .48), .22, .17, .15, 'lily', 7)               # berry dish
    for i in range(3):
        S((.98+.12*i, -.62, .6), (.055,)*3, 'berry', 0)
    L((1.35, .45, .4), (1.35, .45, 1.7), .045, .038, 'darkwood', 5)
    lantern(1.35, .4, 1.82, .95)
    lily_pad(-1.35, -.85, .14, .27)

def willow_shade_reading_nook():
    ground(3.2, 2.2, water=False)
    L((-.85, .45, .08), (-.7, .4, 1.85), .14, .1, 'bark', 7)     # willow trunk
    L((-.7, .4, 1.85), (.55, .25, 2.3), .07, .045, 'bark', 6)
    S((-.55, .45, 2.35), (.72, .5, .48), 'sage', 0)              # shade canopy
    S((.45, .35, 2.45), (.6, .44, .42), 'fog', 0)
    for i, x in enumerate((-.95, -.35, .3, .9)):                 # hanging strands
        L((x, .18, 2.25), (x+.08, .14, 1.45+.12*(i % 2)), .02, .012, 'moss2', 4)
    B((.25, -.25, .42), (1.55, .62, .14), 'wood2')               # reading bench
    B((.25, -.25, .54), (1.42, .52, .11), 'cushion')
    B((.25, .08, .78), (1.55, .12, .55), 'wood')                 # backrest
    for sx in (-1, 1):
        L((.25+sx*.66, -.25, .08), (.25+sx*.66, -.25, .4), .05, .045, 'darkwood', 5)
    B((-.05, -.48, .72), (.52, .36, .07), 'paper', (-.5, 0, .08))  # open blank book
    B((.62, -.48, .68), (.4, .3, .12), 'berry')                  # closed book
    C((1.25, -.55, .3), .24, .19, .46, 'teal', 7)                # tea flask crate
    lantern_post(1.45, .45, 1.4, .9)
    reeds(-1.5, .85)

def reed_umbrella_tea_table():
    ground(3.1, 2.2, water=False)
    C((0, 0, .72), .78, .72, .1, 'wood2', 9)                     # round tea table
    L((0, 0, .08), (0, 0, .7), .07, .06, 'darkwood', 6)
    C((0, 0, .12), .42, .34, .12, 'stone2', 8)
    L((0, .18, .75), (0, .18, 2.25), .04, .034, 'bark', 5)       # umbrella pole
    C((0, .18, 2.32), 1.12, .18, .42, 'reed', 9)                 # reed umbrella
    C((0, .18, 2.5), .72, .12, .3, 'reed2', 9)
    S((0, .18, 2.72), (.09,)*3, 'amber', 0)
    S((-.38, -.18, .92), (.2, .19, .17), 'slate', 0)             # kettle
    L((-.54, -.18, .94), (-.72, -.24, 1.06), .04, .022, 'slate', 5)
    for i, (x, y) in enumerate(((.3, -.3), (.55, .12), (-.05, .42))):
        C((x, y, .85), .095, .075, .14, ('teal', 'lily', 'sage')[i], 7)
    for sx in (-1, 1):                                           # stools
        C((sx*1.05, -.45, .42), .3, .26, .1, 'wood', 8)
        L((sx*1.05, -.45, .08), (sx*1.05, -.45, .4), .06, .05, 'darkwood', 5)
    frog(-1.05, -.48, .5, .8)
    lantern_post(1.45, -.55, 1.3, .88)
    reeds(-1.5, .85)

def lily_ferry_flag_rack():
    ground(3.1, 2.2)
    for sx in (-1, 1):
        L((sx*1.05, .3, .08), (sx*1.05, .3, 2.15), .06, .05, 'darkwood', 6)
        C((sx*1.05, .3, .12), .28, .22, .18, 'stone2', 7)
    L((-1.15, .3, 2.05), (1.15, .3, 2.05), .038, .038, 'darkwood', 5)
    L((-1.15, .3, 1.15), (1.15, .3, 1.15), .032, .032, 'darkwood', 5)
    for i, x in enumerate((-.78, -.26, .26, .78)):               # ferry flags, blank
        B((x, .24, 1.72), (.42, .04, .58), ('lily', 'teal', 'cushion2', 'sage')[i],
          (0, 0, .07*(i-1.5)))
        S((x, .2, 1.42), (.07, .05, .07), 'amber', 0)
    for i, x in enumerate((-.52, 0, .52)):                       # spare flag rolls
        L((x-.2, .22, .92), (x+.2, .22, .92), .07, .07, ('lily2', 'cream', 'fog')[i], 6)
    C((-1.25, -.6, .3), .27, .22, .46, 'wood2', 7)               # rope coil bucket
    ring((-1.25, -.6, .58), .18, .05, 'rope', maj=8, mnr=3)
    turtle(1.05, -.62, .12, .8)
    lantern_post(1.45, .55, 1.4, .9)
    lily_pad(-1.3, -.9, .14, .26)

def marsh_moth_lantern_garden():
    ground(3.2, 2.2, water=False)
    for i, (x, y, h) in enumerate(((-.95, .3, 1.25), (-.3, -.35, .95),
                                   (.4, .35, 1.45), (1.0, -.3, 1.05))):
        L((x, y, .08), (x, y, h), .04, .034, 'darkwood', 5)
        lantern(x, y-.04, h+.14, .82)
    for i, (x, y, z) in enumerate(((-.62, -.05, 1.55), (.08, .12, 1.85),
                                   (.72, -.02, 1.65), (-1.2, -.45, 1.15))):
        S((x, y, z), (.07, .06, .1), 'cream', 0)                 # moth body
        for sx in (-1, 1):
            S((x+sx*.13, y, z+.05), (.13, .05, .09), 'lily2' if i % 2 else 'amber2', 0)
    for x, y in ((-1.25, .7), (0, .8), (1.3, .65), (-.65, -.8), (.75, -.85)):
        S((x, y, .2), (.17, .14, .13), 'moss2', 0)               # moss mounds
        S((x, y-.08, .34), (.07, .06, .07), 'lily', 0)
    frog(.1, -.72, .12, .85)
    reeds(-1.5, .85); reeds(1.5, .85)

def turtle_sun_dial_garden():
    ground(3.1, 2.2, water=False)
    C((0, .1, .52), .72, .6, .34, 'stone', 9)                    # dial plinth
    C((0, .1, .74), .8, .8, .09, 'stone3', 10)                   # dial face
    C((0, .1, .8), .58, .58, .03, 'cream', 10)
    for i in range(6):                                           # hour markers
        a = i*math.tau/6
        S((.48*math.cos(a), .1+.4*math.sin(a), .84), (.055, .05, .04), 'brass', 0)
    B((0, .02, 1.02), (.07, .5, .42), 'brass', (math.radians(-32), 0, 0))  # gnomon
    turtle(-1.05, -.55, .12, .95)
    frog(1.1, -.6, .12, .85)
    for x, y in ((-1.3, .65), (1.3, .6), (-.75, -.85), (.8, -.9)):
        C((x, y, .16), .2, .16, .12, 'stone2', 7)                # stepping stones
        S((x, y-.05, .28), (.08, .07, .08), 'lily', 0)
    lantern_post(1.45, .35, 1.25, .88)
    reeds(-1.5, .85)

PROPS = [('frog_croak_metronome_post', frog_croak_metronome_post, 'Frog croak metronome post: wooden metronome with swinging brass arm keeping the choir beat, drum barrel, frogs and a lit lantern'),
         ('turtle_ferry_ticket_booth', turtle_ferry_ticket_booth, 'Turtle ferry ticket booth: reed-roof booth with blank tickets, fare bucket, turtle ticket seller and a lit lantern'),
         ('owl_night_letter_locker', owl_night_letter_locker, 'Owl night letter locker: six locker doors and a letter slot under a roof, owl messenger on a perch with a blank letter and a lit lantern'),
         ('moss_bell_rain_chain', moss_bell_rain_chain, 'Moss bell rain chain: mossy drip roof with three rain chains falling to small Quiet Chorus moss bells over splash basins, frog and a lit lantern'),
         ('chalk_hand_ferry_sign', chalk_hand_ferry_sign, 'Chalk hand ferry sign: slate ferry board bearing a cream chalk hand (Hollow Hand mark) and blank arrow, chalk bucket and a lit lantern'),
         ('ear_ring_echo_bench', ear_ring_echo_bench, 'Ear ring echo bench: brass ring of ears (Court of Listeners seal motif) over an echo bench with echo jars, frog listener and a lit lantern'),
         ('chorling_lantern_ferry_float', chorling_lantern_ferry_float, 'Chorling lantern ferry float: open float deck with cushion nest under an open lantern arch (open, never caged), berry and water dishes and a lit lantern'),
         ('willow_shade_reading_nook', willow_shade_reading_nook, 'Willow shade reading nook: willow canopy and hanging strands over a reading bench with blank open book, tea crate and a lit lantern'),
         ('reed_umbrella_tea_table', reed_umbrella_tea_table, 'Reed umbrella tea table: round tea table under a reed umbrella, kettle, three cups, stools, frog guest and a lit lantern'),
         ('lily_ferry_flag_rack', lily_ferry_flag_rack, 'Lily ferry flag rack: rack of four blank ferry flags and spare flag rolls, rope coil, turtle ferryman and a lit lantern'),
         ('marsh_moth_lantern_garden', marsh_moth_lantern_garden, 'Marsh moth lantern garden: four lit lanterns among moss mounds with moths circling the light and a frog'),
         ('turtle_sun_dial_garden', turtle_sun_dial_garden, 'Turtle sun dial garden: stone sun dial with brass gnomon and hour markers, turtle and frog gardeners, stepping stones and a lit lantern')]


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
kit, mat = 'willowmere_batch4', 'WillowmereBatch4Vertex'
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
    dict(kit=kit, generator='tools/build_willowmere_batch4.py',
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
