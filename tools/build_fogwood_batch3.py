"""Fogwood batch 3 kit: 12 cozy Fogwood props (Chapter I) complementing
fogwood_wave1/wave2 without duplicating those kinds. Chain of whispers:
frogs prominent (frog choir stones, whisper reeds, puddle basin).
Quiet Chorus hinted only via moss bells on an arch -- no cabal member,
no seal, no answer. Chorlings prominent and never caged
(chorling_fog_perch is open, no door, no bars). NEVER visual-answer
open mysteries: no Bell maker/crack, no energy source, no XII, no
Listener, no wall builder, no Chorling origins; signpost boards blank.
Cozy storybook, never grim, no species-coded villains. Every chapter
ends on a light: lit lanterns / glow throughout. Procedural low-poly
GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_fogwood_batch3.py -- [--sheet /abs/sheet.png]
Writes art/models/fogwood_batch3/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE
vertex-colour material. Palette: wet bark, moss, sage, mist, frog
green, mushroom red/teal/gold, puddle blue, lantern amber, stone.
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
random.seed(121865)
PAL = dict(wood='7a5c40', wood2='9a7a54', darkwood='4e3a28', bark='5c4632',
           wetbark='463528', pale='e0c9a0', cream='fff3d0', amber='ffb84e',
           amber2='ffe6a8', brass='b08a4c', brass2='d9b06a',
           moss='5e9a4e', moss2='7ab85e', deepmoss='3e7a44', fern='2e8a5e',
           fern2='4eae74', leaf='3e8a5e', leaf2='5eae7a',
           capred='c94a4a', capred2='e06a5a', capteal='2e8a8a',
           capgold='e0a83e', stem='f0e2c8', spore='a8e0c8', spore2='d8f4e4',
           rain='7ab8d9', rain2='a8d4ec', puddle='5e9ac4', puddle2='8ac4e0',
           stone='8a948e', stone2='6a7a72', rope='c8a878', dark='33291f',
           soil='4a3628', cushion='b85e6a', teal='2e7a7a', white='fff8ec',
           book='7a4a7e', book2='2e7a7a', rose='d98a7a', mist='cfddd8',
           mist2='e8f0ec', frog='5ea84e', frog2='8ac46a', belly='e8f0c8',
           willow='a8b89a', sage='7a9a7e')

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

def C(p, r1, r2, h, c, n=6, rot=(0, 0, 0)):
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

def ring(p, r, t, c, rot=(0, 0, 0), maj=6, mnr=3):
    bpy.ops.mesh.primitive_torus_add(location=p, rotation=rot, major_radius=r, minor_radius=t,
                                     major_segments=maj, minor_segments=mnr)
    return paint(bpy.context.object, c)

# ---------------- shared helpers ----------------
def ground(w=2.8, d=2.0):
    for z, r, cc, h in ((.05, w/2, 'deepmoss', .1), (.115, w/2-.3, 'moss', .05)):
        o = C((0, 0, z), r, r-.08, h, cc, 6)
        o.scale = (1, d/w, 1)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

def fern(x, y, s=1.0, z0=0.0):
    for i in range(3):
        a = i*math.tau/3 + .4
        L((x, y, z0+.12*s), (x+.34*s*math.cos(a), y+.26*s*math.sin(a), z0+.42*s),
          .05*s, .012, 'fern' if i % 2 else 'fern2', 4)

def mushroom(x, y, s=1.0, cap='capred', z0=.1):
    C((x, y, z0+.22*s), .11*s, .08*s, .44*s, 'stem', 6)
    C((x, y, z0+.52*s), .34*s, .1*s, .26*s, cap, 6)
    S((x+.13*s, y-.16*s, z0+.58*s), (.05*s,)*3, 'cream', 0)

def lantern(x, y, z, s=1.0):
    """Lit lantern; z is glass centre. Every chapter ends on a light."""
    C((x, y, z+.27*s), .18*s, .08*s, .15*s, 'brass', 6)
    S((x, y, z), (.15*s, .13*s, .18*s), 'amber', 0)
    S((x, y-.03*s, z), (.09*s, .08*s, .12*s), 'amber2', 0)
    C((x, y, z-.23*s), .13*s, .1*s, .09*s, 'brass', 6)

def lantern_on_ground(x, y, s=.9):
    C((x, y, .15), .23, .17, .12, 'stone2', 6)
    lantern(x, y, .48*s+.08, s)

def puddle(x, y, r, c='puddle'):
    o = C((x, y, .15), r, r-.03, .035, c, 6)
    o.scale = (1, .72, 1)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    o = C((x-.12*r, y-.1*r, .172), r*.45, r*.42, .02, 'puddle2', 6)
    o.scale = (1, .7, 1)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

def drip_beads(x, y, z, n=3, s=1.0):
    for i in range(n):
        C((x, y, z-i*.22*s), .012, .045*s, .13*s, 'rain2', 4)

# ---------------- Fogwood batch 3 kit ----------------
def frog(x, y, z, s=1.0, c='frog'):
    """Chain-of-whispers frog, facing -Y (camera)."""
    S((x, y, z+.16*s), (.24*s, .2*s, .17*s), c, 0)                  # body
    S((x, y-.1*s, z+.1*s), (.17*s, .12*s, .11*s), 'belly', 0)       # belly
    for sx in (-1, 1):
        S((x+sx*.11*s, y-.13*s, z+.34*s), (.07*s,)*3, c, 0)         # eye bumps
        S((x+sx*.11*s, y-.19*s, z+.36*s), (.035*s,)*3, 'dark', 0)   # pupils
        S((x+sx*.26*s, y+.02*s, z+.07*s), (.11*s, .16*s, .07*s), c, 0)  # hind legs

def moss_bell(x, y, z, s=1.0):
    """Small moss-capped bell, Quiet Chorus hint only."""
    L((x, y, z+.34*s), (x, y, z+.16*s), .014*s, .014*s, 'rope', 4)
    C((x, y, z), .13*s, .055*s, .24*s, 'brass', 6)                  # bell body
    C((x, y, z+.13*s), .1*s, .05*s, .09*s, 'moss', 6)               # moss cap
    S((x, y, z-.15*s), (.045*s,)*3, 'brass2', 0)                    # clapper

def reed(x, y, h=1.0, tip='capgold'):
    L((x, y, .1), (x+.06, y, .1+h), .022, .013, 'fern', 4)
    C((x+.06, y, .16+h), .045, .03, .2, tip, 5)
    L((x, y, .1), (x-.24, y-.08, .55*h), .018, .008, 'fern2', 4)

def mist_ribbons(cx, cy, z, w=1.6, n=4):
    for i in range(n):
        x = cx - w/2 + w*i/max(n-1, 1)
        S((x, cy, z-.1*(i % 2)), (w/n*.62, .16, .075), 'mist' if i % 2 else 'sage', 0)

def moss_bell_arch():
    ground(3.0, 2.1)
    for sx in (-1, 1):
        L((sx*1.08, .3, .05), (sx*.98, .3, 1.7), .1, .075, 'wetbark', 6)
        C((sx*1.08, .3, .15), .3, .22, .24, 'stone2', 6)
        L((sx*.98, .3, 1.68), (sx*.5, .28, 2.18), .07, .052, 'bark', 6)
        L((sx*.5, .28, 2.18), (sx*.05, .26, 2.3), .052, .042, 'wood', 6)
        S((sx*1.0, .16, 1.2), (.13, .09, .28), 'moss', 0)
        fern(sx*1.3, .62, .8)
    S((0, .28, 2.36), (.62, .34, .22), 'moss', 0)
    S((-.66, .3, 2.2), (.36, .27, .18), 'moss2', 0)
    S((.68, .3, 2.18), (.34, .26, .17), 'sage', 0)
    for x, z, s in ((-.62, 1.78, .95), (0, 1.92, 1.15), (.62, 1.78, .95)):
        moss_bell(x, .22, z, s)
    mist_ribbons(0, -.12, .62, 1.7, 4)
    mushroom(-1.3, -.5, .72, 'capteal')
    mushroom(1.28, -.48, .6, 'capred')
    lantern_on_ground(-1.28, -.66, .85)
    puddle(.72, -.7, .38)
    for i in range(3):
        B((-.44+i*.44, -.42, .16), (.3, .24, .09), 'stone', (0, 0, .2*i))

def frog_choir_stones():
    ground(3.1, 2.2)
    o = C((0, 0, .15), 1.25, 1.18, .05, 'puddle', 6)                # pond
    o.scale = (1, .74, 1); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    o = C((-.3, -.18, .182), .62, .58, .02, 'puddle2', 6)
    o.scale = (1, .72, 1); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    for (x, y, s, c) in ((-.78, .22, 1.05, 'frog'), (0, -.42, 1.3, 'frog2'),
                         (.8, .2, .9, 'frog')):
        C((x, y, .22), .42*s, .36*s, .14, 'stone', 6)               # choir stone
        S((x-.2*s, y+.18*s, .3), (.16*s, .11*s, .06*s), 'moss2', 0)
        frog(x, y, .29, s, c)
    for x, y in ((-.45, .55), (.48, .58), (-1.18, -.35), (1.2, -.32)):
        S((x, y, .19), (.2, .15, .035), 'leaf2', 0)                 # lily pads
        S((x+.08, y-.06, .24), (.05, .045, .05), 'rose', 0) if x < 0 else None  # bud
    reed(-1.32, .62, 1.05); reed(1.34, .6, .9, 'capteal')
    mushroom(-1.34, -.68, .62, 'capgold')
    lantern_on_ground(1.32, -.7, .85)

def fog_lantern_buoy_post():
    ground(2.9, 2.1)
    o = C((0, -.1, .15), 1.15, 1.08, .05, 'puddle', 6)
    o.scale = (1, .72, 1); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    L((-.25, .3, .05), (-.25, .3, 2.15), .085, .065, 'wetbark', 6)  # post
    C((-.25, .3, .16), .36, .27, .28, 'stone2', 6)
    S((-.25, .16, 1.35), (.13, .08, .3), 'moss', 0)
    L((-.25, .3, 2.05), (.62, .22, 2.18), .045, .036, 'bark', 5)    # arm
    L((.62, .22, 2.18), (.62, .22, 1.82), .014, .014, 'rope', 4)
    lantern(.62, .22, 1.48, 1.15)
    ring((.62, -.35, .26), .34, .11, 'capred', maj=7, mnr=3)        # buoy ring
    ring((.62, -.35, .27), .34, .105, 'cream', rot=(0, 0, .45), maj=7, mnr=3)
    C((.62, -.35, .2), .2, .17, .08, 'wood2', 6)
    frog(.62, -.35, .3, .72, 'frog2')                               # frog lookout
    mist_ribbons(-.35, -.62, .5, 1.5, 4)
    reed(-1.25, .55, 1.0); reed(-1.05, .68, .8, 'capteal')
    mushroom(1.28, .55, .7, 'capteal')
    puddle(-.95, -.7, .36)

def hollow_log_reading_nook():
    ground(3.0, 2.2)
    # hollow log opening faces camera (-Y); seat inside, books, light
    C((0, .42, 1.02), .92, .92, 1.25, 'bark', 7, rot=(math.pi/2, 0, 0))
    C((0, -.22, 1.02), .74, .74, .07, 'dark', 7, rot=(math.pi/2, 0, 0))  # hollow mouth
    ring((0, -.26, 1.02), .8, .09, 'pale', rot=(math.pi/2, 0, 0), maj=8, mnr=3)   # cut rim
    S((0, .45, 1.92), (.85, .55, .24), 'moss', 0)                   # moss roof
    S((-.62, .4, 1.78), (.42, .36, .2), 'moss2', 0)
    S((.66, .42, 1.8), (.4, .34, .19), 'sage', 0)
    B((0, -.28, .46), (1.15, .8, .13), 'wood2')                     # seat slab
    B((0, -.28, .59), (1.02, .7, .13), 'cushion')
    B((-.3, -.02, .8), (.44, .24, .3), 'teal', (.3, 0, .04))
    B((.32, -.02, .8), (.44, .24, .3), 'capgold', (.3, 0, -.04))
    for sx in (-1, 1):
        B((sx*.48, -.28, .22), (.13, .62, .34), 'darkwood')
        L((sx*.88, .5, .12), (sx*1.32, .72, .06), .11, .06, 'wetbark', 5)  # roots
    B((-.42, -.62, .72), (.42, .32, .05), 'cream', (0, 0, .14))     # open book
    B((-.42, -.62, .685), (.46, .36, .03), 'book', (0, 0, .14))
    for i, c in enumerate(('book2', 'capred', 'capgold')):
        B((.44, -.6+i*.02, .68+i*.09), (.4, .3, .07), c, (0, 0, .08*i))
    mushroom(-1.3, -.5, .78, 'capred')
    lantern_on_ground(1.28, -.58, .9)
    fern(1.3, .62, .85); fern(-1.3, .6, .8)
    puddle(-.72, -.78, .34)

def spore_glow_cluster():
    ground(2.9, 2.1)
    C((0, .3, .3), .62, .5, .5, 'stone2', 6)                        # mossy rock
    S((0, .3, .58), (.55, .44, .16), 'moss', 0)
    for x, y, s, cap in ((-.88, -.32, 1.3, 'capteal'), (.9, -.28, 1.15, 'capteal'),
                         (-.55, .68, .85, 'capgold'), (.62, .7, .75, 'capred'),
                         (0, -.62, .8, 'capteal')):
        mushroom(x, y, s, cap)
        S((x, y-.22*s, .4*s+.16), (.14*s, .1*s, .15*s), 'spore', 0)
    for i in range(3):                                              # drifting spores
        S((-.85+i*.42, -.3+.12*(i % 2), 1.15+.2*((i*37) % 3)/2), (.045,)*3, 'spore2', 0)
    frog(.38, -.55, .14, .68, 'frog')
    mist_ribbons(0, .78, .42, 1.8, 4)
    lantern_on_ground(-1.3, .62, .82)
    puddle(1.05, -.72, .34)
    fern(1.3, .6, .8)

def mist_curtain_frame():
    ground(3.0, 2.1)
    for sx in (-1, 1):
        L((sx*1.12, .3, .05), (sx*1.12, .3, 2.15), .07, .055, 'wetbark', 6)
        C((sx*1.12, .3, .15), .29, .21, .24, 'stone2', 6)
        S((sx*1.12, .16, 1.45), (.11, .08, .26), 'moss', 0)
        fern(sx*1.34, .64, .8)
    L((-1.2, .3, 2.12), (1.2, .3, 2.12), .05, .05, 'bark', 6)       # top beam
    S((0, .3, 2.24), (.7, .3, .16), 'moss', 0)
    # hanging mist ribbons, parted in the middle to walk through
    for i, x in enumerate((-.92, -.62, -.34, .34, .62, .92)):
        h = 1.15 + .22*((i*29) % 3)/2
        B((x, .24, 2.08-h/2), (.24, .035, h), 'mist' if i % 2 else 'mist2',
          (0, .04*(i-2.5), 0))
        S((x, .2, 2.02-h), (.05, .04, .07), 'rain2', 0)             # dew drop
    moss_bell(-1.12, .12, 1.72, .8)
    lantern_on_ground(1.3, -.58, .88)
    mushroom(-1.3, -.52, .7, 'capgold')
    puddle(-.6, -.62, .4); puddle(.62, -.62, .4)
    frog(0, -.55, .14, .75, 'frog2')

def dew_web_gate():
    ground(3.0, 2.1)
    for sx in (-1, 1):
        L((sx*1.05, .3, .05), (sx*1.0, .3, 1.95), .075, .058, 'wetbark', 6)
        C((sx*1.05, .3, .15), .29, .21, .24, 'stone2', 6)
        S((sx*1.02, .17, 1.3), (.12, .08, .26), 'moss', 0)
    L((-1.0, .3, 1.92), (1.0, .3, 1.92), .045, .045, 'bark', 6)
    # dew web in the upper gate, open below to walk through
    cx, cy, cz = 0, .26, 1.52
    for r in (.24, .44, .64):
        ring((cx, cy, cz), r, .012, 'mist2', rot=(math.pi/2, 0, 0), maj=8, mnr=3)
    for i in range(6):
        a = i*math.tau/6 + .26
        L((cx, cy, cz), (cx+.68*math.cos(a), cy, cz+.68*math.sin(a)), .011, .011, 'mist', 4)
        S((cx+.5*math.cos(a), cy-.04, cz+.5*math.sin(a)), (.04,)*3, 'rain2', 0)
    S((cx, cy-.05, cz), (.055,)*3, 'amber2', 0)                     # light caught in dew
    for sx in (-1, 1):                                              # open gate leaves
        B((sx*1.28, -.18, .62), (.55, .05, .95), 'wood', (0, 0, sx*.5))
        B((sx*1.28, -.21, .62), (.48, .03, .12), 'darkwood', (0, 0, sx*.5))
    mushroom(-1.3, -.62, .66, 'capteal')
    lantern_on_ground(1.32, -.66, .85)
    puddle(0, -.68, .42)
    fern(-1.3, .64, .8); fern(1.3, .62, .8)

def toadstool_tea_table():
    ground(3.0, 2.1)
    C((0, .1, .5), .3, .22, .82, 'stem', 6)                         # table stem
    C((0, .1, .98), .88, .3, .3, 'capred', 7)                       # table cap
    C((0, .1, 1.1), .72, .62, .07, 'cream', 7)                      # table top cloth
    for x, y in ((-.4, -.28), (.35, -.34)):
        S((x, y, 1.16), (.07, .06, .03), 'white', 0)                # cap spots on cloth edge
    S((-.28, -.05, 1.28), (.2, .17, .16), 'teal', 0)                # teapot
    L((-.44, -.12, 1.3), (-.6, -.2, 1.42), .045, .028, 'teal', 5)   # spout
    ring((-.05, -.05, 1.32), .09, .025, 'teal', rot=(0, math.pi/2, 0), maj=6, mnr=3)
    C((-.28, -.05, 1.45), .07, .05, .06, 'capgold', 6)
    for x, y, c in ((.34, -.28, 'rose'), (.52, .18, 'capgold')):    # cups
        C((x, y, 1.2), .09, .065, .11, c, 6)
        S((x, y, 1.27), (.06, .05, .025), 'amber2', 0)
    for x, y, cap in ((-.95, -.42, 'capteal'), (.98, -.38, 'capgold'),
                      (0, .78, 'capteal')):                         # toadstool stools
        mushroom(x, y, .92, cap)
    frog(-.95, -.42, .62, .6, 'frog')                               # frog guest
    lantern_on_ground(-1.32, .58, .85)
    mushroom(1.3, .6, .68, 'capred')
    puddle(.85, -.78, .34)
    fern(-1.3, -.7, .78)

def whisper_reed_cluster():
    ground(3.0, 2.2)
    o = C((0, -.25, .15), 1.2, 1.12, .05, 'puddle', 6)
    o.scale = (1, .7, 1); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    for i, (x, y, h, tip) in enumerate(((-1.05, .45, 1.5, 'capgold'), (-.72, .62, 1.75, 'capteal'),
                                        (-.35, .5, 1.35, 'capgold'), (0, .66, 1.85, 'rose'),
                                        (.38, .52, 1.45, 'capgold'), (.74, .64, 1.7, 'capteal'),
                                        (1.08, .46, 1.3, 'capgold'))):
        reed(x, y, h, tip)
    for x, y in ((-.55, -.3), (.5, -.42), (.05, -.68)):
        S((x, y, .19), (.22, .16, .035), 'leaf2', 0)
    frog(-.55, -.3, .2, .82, 'frog')                                # whispering frogs
    frog(.5, -.42, .2, .68, 'frog2')
    for i in range(3):                                              # whisper motes rising
        S((-.3+i*.3, .1, 1.05+i*.28), (.04,)*3, 'spore2', 0)
    mist_ribbons(0, -.85, .42, 1.7, 4)
    mushroom(-1.32, -.62, .64, 'capred')
    lantern_on_ground(1.32, -.66, .85)

def old_signpost_moss():
    ground(2.9, 2.1)
    L((0, .3, .05), (0, .3, 2.2), .085, .065, 'wetbark', 6)
    C((0, .3, .16), .38, .28, .28, 'stone2', 6)
    S((0, .15, 1.5), (.14, .08, .34), 'moss', 0)
    S((.1, .18, .8), (.12, .08, .24), 'moss2', 0)
    C((0, .3, 2.34), .34, .12, .24, 'capteal', 6)                   # toadstool cap top
    S((.14, .12, 2.42), (.055,)*3, 'cream', 0)
    # three blank arrow boards (no writing, no mystery answered)
    for (x, z, rz, c) in ((-.52, 1.88, .1, 'wood2'), (.55, 1.56, -.08, 'wood'),
                          (-.48, 1.24, -.14, 'wood2')):
        B((x, .24, z), (1.05, .06, .26), c, (0, 0, rz))
        sx = -1 if x < 0 else 1
        C((x+sx*.6, .24, z+sx*rz*.6), .17, .01, .3, c, 4,
          rot=(0, sx*math.pi/2, 0))
        S((x-sx*.25, .18, z+.15), (.2, .08, .07), 'moss', 0)
    moss_bell(.34, .12, .92, .85)
    for i in range(4):
        B((-1.0+i*.62, -.62, .16), (.3, .24, .1), 'stone', (0, 0, .22*i))
    mushroom(-1.18, -.3, .8, 'capred')
    mushroom(1.16, -.42, .62, 'capgold')
    lantern_on_ground(1.24, .58, .86)
    puddle(-.75, -.78, .36)
    fern(-1.28, .62, .82)

def puddle_mirror_basin():
    ground(3.0, 2.1)
    C((0, .05, .34), .95, .8, .5, 'stone2', 7)                      # basin body
    ring((0, .05, .62), .88, .11, 'stone', maj=8, mnr=3)            # rim
    o = C((0, .05, .63), .8, .8, .04, 'puddle', 7)                  # mirror water
    o = C((-.2, -.12, .66), .42, .4, .02, 'puddle2', 6)
    o.scale = (1, .72, 1); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    B((-.28, .22, .67), (.34, .07, .015), 'amber2', (0, 0, .35))    # reflected light
    B((.3, -.3, .67), (.24, .06, .015), 'mist2', (0, 0, -.3))
    for i in range(6):                                              # moss between stones
        a = i*math.tau/6 + .3
        S((.92*math.cos(a), .05+.92*math.sin(a)*.8, .42), (.15, .11, .12),
          'moss' if i % 2 else 'moss2', 0)
    frog(.78, -.62, .6, .78, 'frog')                                # frog on rim edge
    reed(-1.18, .55, 1.1); reed(1.2, .6, .9, 'capteal')
    mushroom(-1.28, -.5, .72, 'capgold')
    lantern_on_ground(1.3, -.62, .88)
    puddle(-.7, -.78, .36)
    fern(-1.3, .68, .8)

def chorling_fog_perch():
    ground(3.0, 2.2)
    # open Chorling fog perch, NEVER caged: willow arch, open perch,
    # nest bowl with warm song-light, mist ribbons below.
    for sx in (-1, 1):
        L((sx*1.05, .35, .05), (sx*.96, .35, 1.55), .07, .052, 'wetbark', 6)
        C((sx*1.05, .35, .14), .28, .21, .24, 'stone2', 6)
        L((sx*.96, .35, 1.52), (sx*.48, .3, 2.08), .052, .04, 'bark', 6)
        L((sx*.48, .3, 2.08), (sx*.05, .28, 2.22), .04, .032, 'wood', 6)
        S((sx*.98, .2, 1.05), (.12, .09, .24), 'moss', 0)
        for i in range(3):                                          # willow strands
            x = sx*(.35+i*.3)
            L((x, .3, 2.14-abs(x)*.22), (x+sx*.06, .26, 1.55-abs(x)*.15),
              .016, .01, 'willow', 4)
    S((0, .3, 2.3), (.58, .32, .2), 'sage', 0)
    L((-1.34, -.02, 1.28), (-.98, .3, 1.22), .036, .025, 'wood2', 6)  # side perch
    C((-1.3, -.04, 1.32), .19, .125, .12, 'rose', 6)                # nest bowl
    ring((-1.3, -.04, 1.4), .17, .042, 'capgold', maj=7, mnr=3)
    S((-1.3, -.04, 1.44), (.1, .085, .07), 'amber', 0)              # song-light
    S((-1.3, -.08, 1.46), (.055, .05, .045), 'amber2', 0)
    L((-.4, .22, 1.42), (.4, .22, 1.42), .034, .03, 'wood2', 6)     # open perch bar
    for sx in (-1, 1):
        L((sx*.3, .24, 2.08), (sx*.3, .22, 1.44), .013, .013, 'rope', 4)
    S((0, .22, 1.52), (.26, .19, .1), 'moss2', 0)
    mist_ribbons(0, -.35, .55, 1.8, 4)
    mushroom(.95, -.58, .78, 'capteal')
    frog(-.72, -.68, .14, .7, 'frog2')
    puddle(.3, -.78, .4)
    lantern_on_ground(1.3, .6, .85)
    fern(-1.26, .66, .85)

PROPS = [('moss_bell_arch', moss_bell_arch, 'Moss bell arch: mossy root arch hung with three small moss-capped bells (Quiet Chorus hint only, no cabal member or seal), mist ribbons, stepping stones, mushrooms, puddle and lit lantern'),
         ('frog_choir_stones', frog_choir_stones, 'Frog choir stones: three chain-of-whispers frogs on mossy stones in a still pond with lily pads and buds, reeds, mushroom and lit lantern'),
         ('fog_lantern_buoy_post', fog_lantern_buoy_post, 'Fog lantern buoy post: mossy post with hanging lit lantern over pond water, red-and-cream buoy ring with a frog lookout, mist ribbons, reeds and mushroom'),
         ('hollow_log_reading_nook', hollow_log_reading_nook, 'Hollow log reading nook: moss-roofed hollow log opening with cushion seat, open book and book stack, roots, mushrooms, puddle and lit lantern'),
         ('spore_glow_cluster', spore_glow_cluster, 'Spore glow cluster: glowing teal spore mushrooms around a mossy rock with drifting spores, a frog, mist ribbons, puddle and lit lantern'),
         ('mist_curtain_frame', mist_curtain_frame, 'Mist curtain frame: mossy timber frame hung with parted pale mist ribbons and dew drops, small moss bell, a frog, mushrooms, puddles and lit lantern'),
         ('dew_web_gate', dew_web_gate, 'Dew web gate: open wooden gate leaves under a dew-beaded web catching warm light, mossy posts, mushrooms, puddle, ferns and lit lantern'),
         ('toadstool_tea_table', toadstool_tea_table, 'Toadstool tea table: red toadstool table with teapot and cups, toadstool stools with a frog guest, mushrooms, puddle and lit lantern'),
         ('whisper_reed_cluster', whisper_reed_cluster, 'Whisper reed cluster: tall reeds with coloured tips over pond water, two frogs on lily pads, rising whisper motes, mist ribbons, mushroom and lit lantern'),
         ('old_signpost_moss', old_signpost_moss, 'Old signpost moss: mossy signpost with three blank arrow boards under a toadstool cap, small moss bell, stepping stones, mushrooms, puddle and lit lantern'),
         ('puddle_mirror_basin', puddle_mirror_basin, 'Puddle mirror basin: stone basin of still mirror water with reflected light glints and moss between stones, frog on the rim, reeds, mushroom, puddle and lit lantern'),
         ('chorling_fog_perch', chorling_fog_perch, 'Chorling fog perch: open willow arch with open perch bar and nest bowl with warm song-light for Chorlings (never caged, no door, no bars), mist ribbons, frog, mushroom, puddle and lit lantern')]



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
kit, mat = 'fogwood_batch3', 'FogwoodBatch3Vertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_fogwood_batch3.py',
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
