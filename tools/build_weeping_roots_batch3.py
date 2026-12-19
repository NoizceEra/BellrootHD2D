"""Weeping Roots batch 3 kit: root-hollow set dressing (story bible
digest: Weeping Roots, rain, wet roots, Morel, rain chains, drip
basins; chain of whispers rats -> salamanders; Quiet Chorus moss
bells; Chorlings prominent and never caged; cozy storybook, ends on
a light). Root arch tea nook, salamander basking stones, open rat
post burrow mouth, hollow-root lantern row, small moss bell root
shrine, dew pool basin, root cushion bench, open Chorling root
perch swing, whisper reed hollow, blank bark signpost, glowcap root
cluster, root bridge plank gate swung open. NO open mystery
answered: no Bell maker/crack, no energy source, no XII, no
Listener, no wall builder, no Chorling origins. Letters and the
signpost boards are blank. Moss bells are small local bells only.
Lean kit by design (quality ratchet): avg <=850 tris, each <1500.
Procedural low-poly GLBs, primitives only, no textures.

Run: blender --background --factory-startup --python tools/build_weeping_roots_batch3.py -- [--sheet /abs/sheet.png]
Writes art/models/weeping_roots_batch3/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh +
ONE vertex-colour material. Palette: deep teal-green, wet bark,
moss, lantern amber, glowcap violet/teal, cream, cushion rose/gold.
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
random.seed(121822)
PAL = dict(bark='5a4230', bark2='75563c', darkwood='42301f', wood='8a6a48',
           wood2='a8845c', moss='4e7a44', moss2='6f9a54', sage='7ea08a',
           deep='2e5648', fern='3f7a52', fern2='5e9a62', water='2e6a72',
           water2='4e9296', dew='9fd8e0', amber='ffb84e', amber2='ffe6a8',
           brass='b08a4c', cream='fff3d0', paper='fff8e6', stone='8d9a92',
           stone2='6a7a72', stone3='b4bcb0', violet='8a6ac4', violet2='b49ae0',
           teal='3ea89a', rose='b85e6a', gold='e3c46a', rope='c8a878',
           rat='8a7a72', rat2='b8a89a', sal='c47a4e', sal2='e0a468',
           dark='2c2620', sack='a8906a')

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

def C(p, r1, r2, h, c, n=8, rot=(0, 0, 0)):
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

def ring(p, r, t, c, rot=(0, 0, 0), maj=9, mnr=3):
    bpy.ops.mesh.primitive_torus_add(location=p, rotation=rot, major_radius=r, minor_radius=t,
                                     major_segments=maj, minor_segments=mnr)
    return paint(bpy.context.object, c)

# ---------------- shared lean helpers ----------------
def ground(w=3.0, d=2.1, wet=True):
    """Root-hollow clearing: deep moss disc with a wet inner disc."""
    for z, r, cc, h in ((.05, w/2, 'deep', .1), (.11, w/2-.3, 'water' if wet else 'moss', .05)):
        o = C((0, 0, z), r, r-.07, h, cc, 10)
        o.scale = (1, d/w, 1)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

def fern(x, y, s=1.0):
    for i in range(4):
        a = i*1.65 + x
        L((x, y, .1), (x+.34*s*math.cos(a), y+.26*s*math.sin(a), .1+.42*s),
          .03*s, .008*s, 'fern' if i % 2 else 'fern2', 4)

def lantern(x, y, z, s=1.0):
    C((x, y, z+.26*s), .19*s, .08*s, .15*s, 'brass', 7)
    S((x, y, z), (.16*s, .14*s, .19*s), 'amber', 0)
    C((x, y, z-.24*s), .13*s, .1*s, .09*s, 'brass', 7)

def moss_bell(x, y, z, s=1.0):
    """Small local Quiet Chorus moss bell: brass bell, moss cap."""
    C((x, y, z), .16*s, .07*s, .28*s, 'brass', 8)
    S((x, y, z+.16*s), (.14*s, .13*s, .08*s), 'moss', 0)
    S((x, y, z-.18*s), (.05*s,)*3, 'darkwood', 0)

def salamander(x, y, z, s=1.0, flip=1):
    S((x, y, z+.11*s), (.3*s, .15*s, .11*s), 'sal', 0)
    S((x+flip*.34*s, y, z+.13*s), (.15*s, .13*s, .1*s), 'sal2', 0)
    L((x-flip*.26*s, y, z+.09*s), (x-flip*.62*s, y+.12*s, z+.05*s), .07*s, .015*s, 'sal', 5)
    S((x, y, z+.21*s), (.08*s, .08*s, .04*s), 'gold', 0)

def rat(x, y, z, s=1.0):
    S((x, y, z+.16*s), (.2*s, .26*s, .17*s), 'rat', 0)
    S((x, y-.3*s, z+.2*s), (.13*s, .15*s, .12*s), 'rat2', 0)
    for sx in (-1, 1):
        S((x+sx*.11*s, y-.34*s, z+.34*s), (.07*s, .03*s, .08*s), 'rose', 0)
    L((x+.1*s, y+.24*s, z+.06*s), (x+.42*s, y+.5*s, z+.04*s), .03*s, .01*s, 'rose', 4)

def glowcap(x, y, z, s=1.0, c='violet'):
    L((x, y, z), (x+.05*s, y, z+.42*s), .07*s, .05*s, 'cream', 6)
    C((x+.05*s, y, z+.5*s), .24*s, .06*s, .18*s, c, 8)
    S((x+.05*s, y-.1*s, z+.42*s), (.09*s, .07*s, .06*s), 'amber2', 0)

# ---------------- Weeping Roots batch 3 kit ----------------
def root_arch_tea_nook():
    ground(3.2, 2.2, wet=False)
    # tea under a wet root arch: kettle, cups, cushions, lantern
    for sx in (-1, 1):
        L((sx*1.2, .35, .1), (sx*1.0, .3, 1.9), .15, .1, 'bark', 7)
        L((sx*1.2, .35, .1), (sx*.7, -.35, .25), .09, .06, 'bark2', 6)
        S((sx*.95, .32, 2.05), (.42, .34, .36), 'moss', 0)
    L((-1.0, .3, 1.95), (0, .3, 2.35), .09, .08, 'bark', 6)
    L((0, .3, 2.35), (1.0, .3, 1.95), .08, .09, 'bark', 6)
    for i, x in enumerate((-.55, 0, .55)):                       # drip strands
        L((x, .18, 2.15), (x, .18, 1.85), .012, .012, 'rope', 4)
        S((x, .18, 1.78), (.045, .04, .06), 'dew', 0)
    C((0, -.15, .42), .62, .52, .1, 'wood2', 9)                  # tea table
    C((0, -.15, .2), .2, .3, .36, 'darkwood', 8)
    S((-.25, -.2, .62), (.17, .15, .14), 'stone2', 0)            # kettle
    L((-.4, -.22, .66), (-.56, -.28, .76), .035, .02, 'stone2', 5)
    S((-.6, -.3, .9), (.06,)*3, 'cream', 0)                      # steam
    for (x, y, c) in ((.3, -.38, 'rose'), (.42, .05, 'teal')):
        C((x, y, .53), .08, .065, .12, c, 7)
    for (x, c) in ((-0.85, 'rose'), (0.85, 'gold')):             # cushions
        C((x, -.35, .18), .36, .4, .24, c, 8)
    lantern(1.32, -.62, .78, .9)
    L((1.32, -.62, .06), (1.32, -.62, .45), .04, .035, 'darkwood', 5)
    fern(-1.42, .7, .9); fern(1.45, .75, .8)

def salamander_basking_stones():
    ground(3.2, 2.2)
    # chain of whispers: salamanders basking on warm flat stones
    # by a drip pool, small moss bell, lit lantern, blank note stone
    for (x, y, r, h) in ((-0.85, -.2, .72, .3), (.7, .3, .82, .38), (.1, -.72, .5, .22)):
        C((x, y, h/2+.08), r, r-.13, h, 'stone', 9)
        C((x, y, h+.1), r-.15, r-.22, .06, 'stone3', 9)
    salamander(-.85, -.2, .44, 1.05, 1)
    salamander(.7, .32, .54, 1.25, -1)
    salamander(.1, -.72, .34, .65, 1)
    L((-1.38, .72, .08), (-1.38, .72, 1.25), .04, .035, 'darkwood', 5)
    L((-1.38, .72, 1.22), (-1.02, .72, 1.22), .03, .03, 'darkwood', 5)
    moss_bell(-1.05, .68, .92, .95)
    lantern(1.38, -.68, .68, .85)
    L((1.38, -.68, .06), (1.38, -.68, .38), .035, .03, 'darkwood', 5)
    B((-.25, .78, .3), (.5, .05, .38), 'paper', (math.radians(-14), 0, .15))
    fern(1.45, .8, .85); fern(-1.5, -.75, .8)

def rat_post_burrow_mouth():
    ground(3.2, 2.2, wet=False)
    # chain of whispers: open rat post burrow mouth (no door, no
    # bars), post sacks, blank letters, rat courier, lit lantern
    S((0, .45, .72), (1.25, .72, .7), 'deep', 0)                # burrow mound
    S((0, .28, .95), (.95, .55, .5), 'moss', 0)
    S((0, -.18, .6), (.5, .3, .5), 'dark', 0)                 # open mouth
    ring((0, -.34, .62), .48, .08, 'bark2', rot=(math.pi/2, 0, 0), maj=10, mnr=3)
    for sx in (-1, 1):                                           # root frame
        L((sx*.72, -.25, .08), (sx*.58, -.3, 1.25), .09, .07, 'bark', 6)
    L((-.58, -.3, 1.22), (.58, -.3, 1.22), .06, .06, 'bark', 6)
    for (x, y, s) in ((-1.05, -.45, 1.0), (-.72, -.68, .8)):     # post sacks
        S((x, y, .36*s), (.3*s, .26*s, .34*s), 'sack', 0)
        ring((x, y, .58*s), .13*s, .035, 'rope', maj=7, mnr=3)
        B((x, y-.27*s, .34*s), (.2*s, .03, .24*s), 'paper')      # blank label
    rat(.78, -.55, .1, 1.0)
    B((.78, -.42, .52), (.3, .2, .08), 'sack')                   # courier satchel
    B((.35, -.85, .22), (.42, .03, .3), 'paper', (0, 0, .3))     # blank letter
    lantern(1.38, .35, .92, .9)
    L((1.38, .35, .06), (1.38, .35, .58), .04, .035, 'darkwood', 5)
    fern(-1.45, .75, .9); fern(1.42, -.75, .75)

def hollow_root_lantern_row():
    ground(3.5, 2.0, wet=False)
    # three hollow root stumps of rising height, each holding a lit
    # lantern in its hollow, festoon dots, stepping stones
    tops = []
    for i, x in enumerate((-1.3, 0, 1.3)):
        h = .95 + .38*i; y = .3 - .14*i
        C((x, y, h/2+.06), .34, .27, h, 'bark', 8)
        C((x, y, h+.1), .29, .24, .1, 'bark2', 8)
        S((x, y-.24, h*.55), (.17, .1, .22), 'dark', 0)          # hollow
        lantern(x, y-.3, h*.55, .8)
        S((x+.16, y+.12, h+.16), (.2, .16, .1), 'moss2', 0)
        tops.append((x, y, h+.22))
    for i in range(2):
        a, b = Vector(tops[i]), Vector(tops[i+1])
        for k in range(1, 4):
            t = k/4; p = a.lerp(b, t); p.z -= .26*math.sin(math.pi*t)
            S((p.x, p.y-.06, p.z), (.05, .045, .06), 'amber', 0)
    for i, x in enumerate((-1.0, -.35, .35, 1.0)):
        C((x, -.78+.1*(i % 2), .13), .32, .27, .11, 'stone3' if i % 2 else 'stone', 8)
    fern(-1.58, .72, .85); fern(1.58, .6, .8)

def moss_bell_root_shrine():
    ground(3.0, 2.1, wet=False)
    # small local Quiet Chorus shrine: three moss bells on a root
    # frame, offering stones, cushion, lit lantern. Local bells only.
    for sx in (-1, 1):
        C((sx*1.02, .3, .14), .3, .24, .24, 'stone2', 8)
        L((sx*1.02, .3, .2), (sx*.92, .3, 2.0), .09, .07, 'bark', 7)
        S((sx*.92, .32, 2.12), (.3, .26, .28), 'moss', 0)
    L((-.92, .3, 1.98), (.92, .3, 1.98), .045, .045, 'darkwood', 6)
    for x, s in ((-0.55, .9), (0, 1.15), (0.55, .9)):
        L((x, .28, 1.98), (x, .28, 1.78), .013, .013, 'rope', 4)
        moss_bell(x, .24, 1.48, s)
    C((0, -.25, .22), .55, .45, .3, 'stone', 9)                  # offering stone
    C((0, -.25, .4), .42, .36, .08, 'stone3', 9)
    for i, x in enumerate((-.22, 0, .22)):                       # dewberry offering
        S((x, -.3, .5), (.07,)*3, 'rose' if i % 2 else 'violet2', 0)
    C((-.95, -.62, .17), .34, .38, .22, 'gold', 8)               # cushion
    lantern(1.3, -.6, .72, .9)
    L((1.3, -.6, .06), (1.3, -.6, .4), .04, .035, 'darkwood', 5)
    fern(-1.4, .72, .85); fern(1.42, .75, .8)

def dew_pool_basin():
    ground(3.1, 2.2)
    # dew pool in a root-rimmed stone basin: still water, dew drops
    # on fern tips, salamander visitor, lit lantern
    ring((0, 0, .3), .92, .17, 'stone2', maj=12, mnr=3)
    C((0, 0, .2), .88, .78, .3, 'stone', 10)
    C((0, 0, .38), .78, .78, .05, 'water2', 10)
    C((-.2, -.15, .42), .4, .4, .03, 'dew', 9)
    for i in range(5):                                           # root rim arcs
        a = i*math.tau/5 + .4
        L((1.08*math.cos(a), .82*math.sin(a), .1),
          (.95*math.cos(a+.5), .72*math.sin(a+.5), .42), .07, .05, 'bark2', 5)
    for (x, y) in ((-1.25, .55), (1.28, .5), (-1.2, -.7)):
        fern(x, y, 1.0)
        S((x+.2, y-.15, .55), (.05, .045, .07), 'dew', 0)
    salamander(.95, -.72, .1, .8, -1)
    lantern(-1.38, -.15, .78, .85)
    L((-1.38, -.15, .06), (-1.38, -.15, .46), .04, .035, 'darkwood', 5)
    for x, y in ((-.55, -.85), (.45, -.88)):
        S((x, y, .15), (.06, .05, .06), 'amber', 0)

def root_cushion_bench():
    ground(3.2, 2.2, wet=False)
    # cushioned bench grown from roots under a moss canopy, blank
    # book, mug, Chorling light dots, lit lantern
    for sx in (-1, 1):
        L((sx*1.2, .5, .14), (sx*1.0, .32, 1.45), .15, .1, 'bark', 7)
        L((sx*1.2, .5, .12), (sx*.68, -.3, .26), .09, .06, 'bark2', 6)
        S((sx*1.0, .34, 1.68), (.46, .36, .42), 'moss', 0)
    S((0, .38, 1.95), (.64, .42, .46), 'moss2', 0)
    for i in range(5):                                           # drip strands
        x = -.8+i*.4
        L((x, .02, 1.7), (x+.05, -.02, 1.28), .016, .007, 'fern2', 4)
    B((0, .08, .52), (2.0, .58, .13), 'wood2')                   # seat
    B((-.5, .06, .63), (.86, .48, .1), 'rose')
    B((.52, .06, .63), (.86, .48, .1), 'gold')
    B((0, .38, .92), (2.0, .12, .48), 'wood')                    # backrest
    B((-.5, -.18, .72), (.42, .32, .045), 'paper', (0, 0, .25))  # blank book
    C((.68, -.16, .76), .08, .065, .16, 'teal', 7)               # mug
    lantern(1.4, -.58, .74, .9)
    L((1.4, -.58, .06), (1.4, -.58, .42), .04, .035, 'darkwood', 5)
    for x in (-.85, -.25, .35):
        S((x, -.72, .15), (.055, .05, .055), 'amber', 0)
    fern(-1.48, .78, .8)

def chorling_root_perch_swing():
    ground(3.2, 2.2, wet=False)
    # open Chorling root perch swing: root arch, wide cushion swing
    # and a perch bar above it (open, never caged), berry + water
    # dishes, light dots, twin lit lanterns
    for sx in (-1, 1):
        C((sx*1.18, .3, .15), .32, .25, .25, 'stone2', 8)
        L((sx*1.18, .3, .2), (sx*1.05, .3, 2.2), .1, .08, 'bark', 7)
        S((sx*1.0, .34, 2.38), (.4, .32, .36), 'moss', 0)
    L((-1.05, .3, 2.18), (1.05, .3, 2.18), .05, .05, 'darkwood', 6)   # perch bar
    L((-1.05, .3, 1.82), (1.05, .3, 1.82), .04, .04, 'darkwood', 6)   # swing bar
    for sx in (-1, 1):
        L((sx*.58, .3, 1.82), (sx*.55, -.08, .9), .024, .024, 'rope', 5)
    B((0, -.08, .84), (1.28, .54, .1), 'wood2')                  # swing seat
    B((0, -.08, .94), (1.16, .45, .1), 'rose')
    B((-.32, .14, 1.1), (.46, .1, .32), 'gold')
    B((.34, .14, 1.1), (.46, .1, .32), 'sage')
    for i in range(4):
        z = 1.1+i*.24
        S((-.56, .08, z), (.042,)*3, 'amber', 0)
        S((.56, .08, z), (.042,)*3, 'amber2', 0)
    C((-.92, -.72, .18), .24, .19, .15, 'teal', 8)               # water dish
    C((-.92, -.72, .27), .19, .19, .03, 'water2', 8)
    C((.92, -.72, .18), .24, .19, .15, 'rose', 8)                # berry dish
    for i in range(4):
        a = i*1.6
        S((.92+.1*math.cos(a), -.72+.08*math.sin(a), .3), (.055,)*3, 'violet2', 0)
    for sx in (-1, 1):
        lantern(sx*1.42, -.55, .8, .85)
        L((sx*1.42, -.55, .06), (sx*1.42, -.55, .46), .04, .035, 'darkwood', 5)

def whisper_reed_hollow():
    ground(3.1, 2.2)
    # whisper reed hollow: hollow log among tall reeds where the
    # chain of whispers passes, salamander + rat listeners, light
    L((-1.05, .35, .42), (1.0, .5, .5), .34, .3, 'bark', 8)      # hollow log
    ring((-1.08, .34, .42), .3, .08, 'bark2', rot=(0, math.pi/2, 0), maj=9, mnr=3)
    S((-1.12, .34, .42), (.08, .24, .24), 'dark', 0)             # hollow mouth
    S((-.2, .42, .82), (.55, .34, .16), 'moss', 0)
    for i in range(7):                                           # whisper reeds
        x = -1.3+i*.43; h = 1.15+.3*((i*37) % 3)/2
        L((x, .78, .08), (x+.14, .72, .08+h), .026, .008,
          'fern' if i % 2 else 'sage', 4)
        if i % 2 == 0:
            S((x+.14, .72, .16+h), (.045, .045, .1), 'gold', 0)
    salamander(-.55, -.55, .1, .95, 1)
    rat(.62, -.6, .08, .85)
    for i, x in enumerate((-.9, -.3, .35, .95)):                 # light dots
        S((x, -.15, .62+.14*(i % 2)), (.05, .045, .055), 'amber', 0)
    lantern(1.35, -.35, .72, .85)
    L((1.35, -.35, .06), (1.35, -.35, .4), .04, .035, 'darkwood', 5)
    fern(-1.45, -.7, .8)

def bark_signpost_blank():
    ground(2.9, 2.0, wet=False)
    # blank bark signpost at a root-path fork: three blank boards,
    # moss cap, lit lantern, stepping stones, fern, salamander
    C((0, .25, .16), .36, .29, .28, 'stone2', 8)
    L((0, .25, .2), (0, .25, 2.3), .09, .07, 'bark', 7)
    S((0, .27, 2.42), (.24, .2, .16), 'moss', 0)
    for (z, dx, c) in ((1.95, .62, 'wood2'), (1.55, -.58, 'wood'), (1.15, .52, 'bark2')):
        B((dx*.72, .18, z), (1.15, .07, .3), c, (0, 0, .04 if dx > 0 else -.04))
        B((dx*.78, .13, z), (.82, .03, .2), 'paper')             # blank board face
    ring((0, .25, .78), .11, .03, 'rope', maj=8, mnr=3)
    lantern(-.62, -.35, .92, .9)
    L((-.62, -.35, .06), (-.62, -.35, .58), .04, .035, 'darkwood', 5)
    for i, (x, y) in enumerate(((-.85, -.82), (0, -.92), (.85, -.82))):
        C((x, y, .12), .34, .28, .11, 'stone3' if i % 2 else 'stone', 8)
    salamander(.78, .55, .1, .75, -1)
    fern(-1.25, .7, .9); fern(1.28, .72, .85)

def glowcap_root_cluster():
    ground(3.0, 2.1, wet=False)
    # glowcap mushrooms clustered on a fallen root, spore light
    # dots, small moss bell, lit lantern at the root end
    L((-1.25, .3, .3), (1.15, .45, .38), .26, .22, 'bark', 8)    # fallen root
    S((-.3, .38, .6), (.6, .34, .14), 'moss', 0)
    for (x, y, z, s, c) in ((-0.95, .1, .42, 1.15, 'violet'), (-0.35, -.05, .5, .9, 'teal'),
                            (0.3, .05, .52, 1.3, 'violet2'), (0.88, .12, .46, .8, 'teal'),
                            (-0.62, -.55, .1, .7, 'violet2'), (0.62, -.58, .1, .65, 'violet')):
        glowcap(x, y, z, s, c)
    for i, x in enumerate((-.8, -.15, .5, 1.05)):                # spore dots
        S((x, -.35, .85+.18*(i % 2)), (.05, .045, .055), 'amber2', 0)
    L((1.32, .55, .06), (1.32, .55, 1.3), .04, .035, 'darkwood', 5)
    moss_bell(1.32, .5, 1.02, .9)
    lantern(-1.38, -.62, .7, .85)
    L((-1.38, -.62, .06), (-1.38, -.62, .38), .04, .035, 'darkwood', 5)
    fern(-1.42, .78, .8); fern(1.45, -.7, .75)

def root_bridge_plank_gate():
    ground(3.3, 2.1, wet=False)
    # root bridge plank gate swung OPEN between root posts over a
    # drip channel: plank leaf, rope hinges, twin lit lanterns
    for sx in (-1, 1):
        C((sx*1.3, .25, .16), .34, .27, .28, 'stone2', 8)
        L((sx*1.3, .25, .2), (sx*1.22, .25, 2.1), .1, .08, 'bark', 7)
        S((sx*1.22, .27, 2.24), (.2, .17, .17), 'moss', 0)
        ring((sx*1.27, .25, 1.72), .11, .03, 'rope', maj=8, mnr=3)
    # open plank leaf angled toward camera-left from the left post
    for j in range(3):
        z = .55+j*.5
        B((-.72, -.18, z), (1.25, .07, .34), 'wood2' if j % 2 else 'wood', (0, 0, 0))
    # rotate leaf group visually via diagonal braces instead of a
    # true hinge swing: braces read as the swung-open gate
    L((-1.28, .1, .42), (-.15, -.42, 1.72), .035, .035, 'darkwood', 5)
    L((-1.28, .1, 1.72), (-.15, -.42, .42), .035, .035, 'darkwood', 5)
    for x in (-1.15, -.72, -.3):
        B((x, -.3, 1.05), (.16, .05, 1.3), 'bark2')
    C((.45, -.35, .14), .5, .42, .14, 'water', 9)                # drip channel
    C((.45, -.35, .22), .38, .38, .04, 'water2', 9)
    for sx in (-1, 1):
        lantern(sx*1.48, -.55, .92, .85)
        L((sx*1.48, -.55, .06), (sx*1.48, -.55, .56), .04, .035, 'darkwood', 5)
    fern(-1.55, .8, .8); fern(1.55, .8, .8)

PROPS = [('root_arch_tea_nook', root_arch_tea_nook, 'Root arch tea nook: tea table with kettle and cups under a wet root arch with drip strands, cushions and a lit lantern'),
         ('salamander_basking_stones', salamander_basking_stones, 'Salamander basking stones: three salamanders basking on warm flat stones by a drip pool, small moss bell, blank note stone and a lit lantern'),
         ('rat_post_burrow_mouth', rat_post_burrow_mouth, 'Rat post burrow mouth: open root-framed burrow mouth (no door, no bars), post sacks with blank labels, rat courier with satchel, blank letter and a lit lantern'),
         ('hollow_root_lantern_row', hollow_root_lantern_row, 'Hollow root lantern row: three hollow root stumps of rising height each holding a lit lantern in its hollow, festoon light dots and stepping stones'),
         ('moss_bell_root_shrine', moss_bell_root_shrine, 'Moss bell root shrine: three small local Quiet Chorus moss bells on a root frame, offering stone with dewberries, cushion and a lit lantern'),
         ('dew_pool_basin', dew_pool_basin, 'Dew pool basin: root-rimmed stone basin of still dew water, dew-beaded ferns, salamander visitor and a lit lantern'),
         ('root_cushion_bench', root_cushion_bench, 'Root cushion bench: cushioned bench grown from roots under a moss canopy, blank book, mug, Chorling light dots and a lit lantern'),
         ('chorling_root_perch_swing', chorling_root_perch_swing, 'Chorling root perch swing: root arch with a perch bar and wide cushion swing (open, never caged), berry and water dishes, light dots and twin lit lanterns'),
         ('whisper_reed_hollow', whisper_reed_hollow, 'Whisper reed hollow: hollow log among tall whisper reeds, salamander and rat listeners, light dots and a lit lantern'),
         ('bark_signpost_blank', bark_signpost_blank, 'Bark signpost: root-path signpost with three blank boards, moss cap, lit lantern, stepping stones and a salamander'),
         ('glowcap_root_cluster', glowcap_root_cluster, 'Glowcap root cluster: violet and teal glowcap mushrooms on a fallen root, spore light dots, small moss bell and a lit lantern'),
         ('root_bridge_plank_gate', root_bridge_plank_gate, 'Root bridge plank gate: plank gate swung open between root posts over a drip channel, rope hinges and twin lit lanterns')]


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
kit, mat = 'weeping_roots_batch3', 'WeepingRootsBatch3Vertex'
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
assert avg <= 850, ('lean avg', avg)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_weeping_roots_batch3.py',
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
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.16, .26, .22, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.3, .4, .36, 1); sc.world = w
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
