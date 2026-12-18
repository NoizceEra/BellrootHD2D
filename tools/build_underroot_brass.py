"""Underroot Brass kit: Chapter IV set dressing (Brass Archive, Lantern
Vault, Hushbell, Rootside Refuge, Lumenwater, chalk-hand switch).
Brass + root moisture/heat, warm lamps nobody lit, cozy never grim.
Chorling perch is OPEN, never caged. Cores are plain brass/resonant and
unlabelled -- no open mystery (energy source, XII, Listener, Bell
maker/crack, wall builder, Chorling origins) is answered visually.
Chalk hand is a small Hollow Hand oddity. Blank plaques only, no text.
Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python-exit-code 1 --python tools/build_underroot_brass.py -- [--sheet /abs/sheet.png]
Writes art/models/underroot_brass/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE
vertex-colour material.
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
random.seed(4118)
PAL = dict(stone='a89a86', stone2='877a68', slate='55636e', slate2='7a8b9a',
           brass='b08a4c', brass2='8f6f38', gold='f2c14e', copper='b87347',
           verd='4f9a8a', cream='fff3d0', parchment='f2e2b8', paper='fff8e6',
           wood='8a6238', darkwood='5c4028', root='6e4a30', root2='4e3423',
           teal='2e7a7a', teal2='4aa8a0', glow='9fe8d8', red='b84a3c',
           amber='ffb84e', amber2='ffe6a8', moss='5c9a4c', moss2='9ad67a',
           chalk='f7f3e8', iron='4a4f58', cushion='7a5a8a', cushion2='a87ab8',
           rope='c8a878', soil='4a3626')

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

def ring(p, r, t, c, rot=(0, 0, 0), maj=14, mnr=3):
    bpy.ops.mesh.primitive_torus_add(location=p, rotation=rot, major_radius=r, minor_radius=t,
                                     major_segments=maj, minor_segments=mnr)
    return paint(bpy.context.object, c)

def plinth(w=2.0, d=1.3, c='stone', c2='stone2'):
    B((0, 0, .05), (w, d, .1), c)
    B((0, 0, .12), (w-.18, d-.18, .05), c2)
    for sx in (-1, 1):  # mossy damp corners
        S((sx*(w/2-.12), -d/2+.1, .13), (.14, .1, .05), 'moss', 0)

def lantern(x, y, z, s=1.0):
    C((x, y, z+.3*s), .2*s, .09*s, .17*s, 'brass2', 8)
    S((x, y, z+.3*s), (.06*s,)*3, 'gold', 0)
    S((x, y, z), (.17*s, .15*s, .2*s), 'amber', 1)
    S((x, y, z), (.1*s, .09*s, .13*s), 'amber2', 0)
    C((x, y, z-.27*s), .15*s, .11*s, .1*s, 'brass2', 8)
    for sx in (-1, 1):
        L((x+sx*.16*s, y, z-.24*s), (x+sx*.16*s, y, z+.24*s), .018*s, .018*s, 'brass', 4)
        L((x, y+sx*.14*s, z-.24*s), (x, y+sx*.14*s, z+.24*s), .018*s, .018*s, 'brass', 4)

def small_bell(x, y, z, s=1.0, cloth=False):
    S((x, y, z), (.17*s, .15*s, .2*s), 'gold', 1)
    C((x, y, z-.17*s), .2*s, .13*s, .13*s, 'gold', 10)
    ring((x, y, z-.23*s), .18*s, .028*s, 'brass', maj=10, mnr=3)
    if cloth:  # hush wrap: soft band muffling the bell mouth
        ring((x, y, z-.2*s), .185*s, .05*s, 'teal', maj=10, mnr=3)
        B((x+.16*s, y-.05*s, z-.34*s), (.1*s, .04*s, .22*s), 'teal2', (0, 0, .2))
    S((x, y, z-.29*s), (.055*s,)*3, 'darkwood', 0)
    L((x, y, z+.18*s), (x, y, z+.3*s), .03*s, .024*s, 'darkwood', 5)
    S((x, y, z+.33*s), (.05*s,)*3, 'darkwood', 0)

def mug(x, y, z, c):
    C((x, y, z+.09), .085, .07, .18, c, 9)
    C((x, y, z+.185), .07, .07, .015, 'cream', 9)
    ring((x+.1, y, z+.09), .055, .016, c, rot=(0, math.pi/2, 0), maj=8, mnr=3)

def root_run(x0, y0, x1, y1, z=.12, r=.07):
    mx, my = (x0+x1)/2, (y0+y1)/2
    L((x0, y0, z), (mx, my, z+.05), r, r*.8, 'root', 6)
    L((mx, my, z+.05), (x1, y1, z), r*.8, r*.5, 'root2', 6)
    S((mx, my, z+.08), (r*1.1, r, r*.7), 'moss', 0)

def pipe(a, b, r=.055, c='copper'):
    L(a, b, r, r, c, 8)
    S(a, (r*1.35,)*3, 'brass', 0); S(b, (r*1.35,)*3, 'brass', 0)

BOOK = ['teal', 'red', 'cushion', 'moss', 'slate2', 'brass', 'amber', 'verd']
def book_row(x0, y, z, n, seed=0, h=.4):
    x = x0
    for i in range(n):
        w = .075 + ((i + seed) % 3) * .018
        hh = h * (0.88 + ((i * 7 + seed) % 4) * .07)
        B((x + w/2, y, z + hh/2), (w, .26, hh), BOOK[(i + seed) % 8])
        B((x + w/2, y - .135, z + hh * .78), (w * .7, .015, .045), 'cream')
        x += w + .012
    return x

# ---------------- Underroot Brass kit ----------------
def brass_archive_core_cradle():
    plinth(2.0, 1.6)
    B((0, .08, .42), (1.35, .95, .56), 'darkwood')            # archive cabinet base
    for i in range(3):  # blank drawers, brass pulls, no labels
        x = -.42 + i*.42
        B((x, -.42, .42), (.36, .04, .42), 'wood')
        ring((x, -.46, .42), .055, .014, 'brass', rot=(math.pi/2, 0, 0), maj=8, mnr=3)
    B((0, .08, .74), (1.5, 1.05, .08), 'brass2')
    # open cradle arms + rings holding a plain unmarked brass core
    for sx in (-1, 1):
        L((sx*.58, .08, .76), (sx*.66, .08, 1.35), .045, .04, 'brass', 6)
        L((sx*.66, .08, 1.35), (sx*.4, .08, 1.78), .04, .034, 'brass', 6)
        S((sx*.4, .08, 1.8), (.06,)*3, 'gold', 0)
        pipe((sx*.5, .35, .78), (sx*.62, .35, 1.2), .04)
    ring((0, .08, 1.42), .5, .045, 'brass', maj=16, mnr=3)
    ring((0, .08, 1.42), .5, .03, 'copper', rot=(math.pi/2, 0, .4), maj=16, mnr=3)
    S((0, .08, 1.5), (.36, .34, .36), 'gold', 1)              # plain core, unmarked
    S((0, .08, 1.5), (.24, .22, .24), 'amber2', 1)
    root_run(-.9, -.6, -.35, -.2); root_run(.9, -.55, .4, -.15)
    lantern(-.82, -.55, .62, .8); L((-.82, -.55, .05), (-.82, -.55, .34), .036, .032, 'darkwood', 6)
    B((.72, -.58, .2), (.44, .34, .12), 'teal', (0, 0, .15))  # ledger left nearby
    B((.72, -.58, .27), (.4, .3, .025), 'paper', (0, 0, .15))

def brass_archive_shelf_arch():
    plinth(2.5, 1.1)
    for sx in (-1, 1):
        B((sx*1.05, .16, 1.2), (.16, .52, 2.4), 'darkwood')
        S((sx*1.05, .16, 2.46), (.09,)*3, 'brass', 0)
    B((0, .38, 1.2), (2.2, .07, 2.3), 'slate')
    # brass arch over the top (segmented arc)
    for i in range(7):
        a0 = math.pi * i/7; a1 = math.pi * (i+1)/7
        L((1.05*math.cos(a0), -.05, 2.35+.55*math.sin(a0)),
          (1.05*math.cos(a1), -.05, 2.35+.55*math.sin(a1)), .045, .045, 'brass', 6)
    S((0, -.05, 2.98), (.09,)*3, 'gold', 0)
    lantern(0, -.05, 2.55, .75)                               # lamp nobody lit, in the arch
    L((0, -.05, 2.9), (0, -.05, 2.82), .016, .016, 'iron', 4)
    for shelf in range(3):
        z = .32 + shelf*.62
        B((0, .14, z), (2.0, .48, .07), 'wood')
        if shelf == 1:
            book_row(-.92, .14, z+.04, 7, seed=3)
            for i in range(3):  # scroll tubes
                C((.55+i*.24, .08, z+.26), .085, .085, .44, BOOK[i*2], 8, (0, math.radians(6 if i%2 else -6), 0))
                C((.55+i*.24, .08, z+.5), .1, .08, .06, 'brass', 8)
        elif shelf == 2:
            book_row(-.92, .14, z+.04, 6, seed=6, h=.36)
            S((.62, .1, z+.22), (.2, .17, .2), 'verd', 0)     # verdigris pot
            S((.62, .1, z+.48), (.16, .13, .15), 'moss2', 0)
        else:
            book_row(-.92, .14, z+.04, 10, seed=1)
    root_run(-1.1, -.45, -.5, -.1, r=.06); root_run(1.1, -.4, .55, -.05, r=.06)

def lantern_vault_lantern_row():
    plinth(3.0, 1.2)
    for sx in (-1, 1):
        C((sx*1.3, .15, 1.15), .17, .13, 2.3, 'stone', 8)
        C((sx*1.3, .15, .18), .26, .2, .3, 'stone2', 8)
        ring((sx*1.3, .15, 1.9), .17, .035, 'brass', maj=12, mnr=3)
        S((sx*1.3, .15, 2.42), (.1,)*3, 'gold', 0)
    B((0, .15, 2.38), (2.95, .3, .18), 'darkwood')            # vault beam
    B((0, .15, 2.52), (2.6, .22, .1), 'brass2')
    for i, x in enumerate((-.99, -.33, .33, .99)):            # four warm lanterns
        drop = .34 + (i % 2)*.18
        L((x, .15, 2.3), (x, -.05, 2.3-drop), .016, .016, 'iron', 4)
        lantern(x, -.05, 1.95-drop, .92)
    B((0, -.35, .22), (1.7, .5, .16), 'wood')                 # low bench beneath
    for sx in (-1, 1):
        B((sx*.7, -.35, .1), (.14, .44, .2), 'darkwood')
    B((-.4, -.35, .34), (.6, .42, .07), 'cushion')
    mug(.45, -.35, .3, 'teal')
    root_run(-1.35, -.5, -.7, -.15); root_run(1.35, -.5, .7, -.15)

def lantern_vault_promise_plinth():
    plinth(1.7, 1.5)
    C((0, .05, .3), .52, .42, .34, 'stone2', 10)
    C((0, .05, .78), .3, .23, .64, 'stone', 8)
    ring((0, .05, .55), .34, .04, 'brass', maj=12, mnr=3)
    B((0, .05, 1.16), (1.05, .8, .12), 'darkwood')
    B((0, -.38, .92), (.56, .04, .24), 'brass', (math.radians(-14), 0, 0))  # BLANK plaque
    # a folded blanket + small lantern left on top: a promise kept warm
    B((-.22, .08, 1.3), (.62, .55, .14), 'teal')
    B((-.22, .08, 1.4), (.54, .47, .07), 'amber')
    B((-.22, -.22, 1.18), (.62, .05, .3), 'teal2')
    lantern(.42, .05, 1.62, .85)
    L((.42, .05, 1.22), (.42, .05, 1.36), .03, .026, 'darkwood', 5)
    for i in range(4):  # cream-gold flowers at the foot
        a = i*1.7+.4; x, y = .62*math.cos(a), -.45+.18*math.sin(a)
        L((x, y, .12), (x, y, .34), .016, .012, 'moss', 4)
        S((x, y, .4), (.07, .06, .06), 'cream', 0); S((x, y, .44), (.035,)*3, 'gold', 0)
    root_run(-.75, -.6, -.3, -.25, r=.055)

def hushbell_lantern_post():
    plinth(1.4, 1.4)
    C((0, .1, .14), .34, .27, .24, 'stone2', 9)
    C((0, .1, 1.2), .075, .06, 2.05, 'darkwood', 8)
    ring((0, .1, .7), .11, .028, 'brass', maj=10, mnr=3)
    ring((0, .1, 1.7), .095, .024, 'brass', maj=10, mnr=3)
    # cross arm: hushed bell one side, warm lantern the other
    L((-.62, .1, 2.18), (.62, .1, 2.18), .04, .04, 'darkwood', 6)
    L((0, .1, 2.28), (0, .1, 2.42), .035, .028, 'brass', 5)
    S((0, .1, 2.48), (.07,)*3, 'gold', 0)
    L((-.55, .1, 2.18), (-.55, .1, 2.02), .016, .016, 'rope', 4)
    small_bell(-.55, .1, 1.78, 1.05, cloth=True)              # Hushbell, muffled soft
    L((.55, .1, 2.18), (.55, .1, 2.0), .016, .016, 'iron', 4)
    lantern(.55, .1, 1.72, .95)
    B((0, -.28, .5), (.5, .05, .34), 'wood', (math.radians(-10), 0, 0))  # blank notice board
    B((0, -.31, .5), (.4, .02, .24), 'parchment', (math.radians(-10), 0, 0))
    root_run(-.6, -.55, -.15, -.1); root_run(.62, -.5, .2, -.05, r=.055)
    S((.42, -.5, .18), (.16, .12, .1), 'moss2', 0)

def refuge_warm_lamp_table():
    plinth(2.6, 1.7)
    B((0, .1, .84), (2.05, .95, .09), 'wood')
    B((0, .1, .75), (1.9, .8, .08), 'darkwood')
    for sx in (-1, 1):
        for sy in (-1, 1):
            B((sx*.88, .1+sy*.36, .4), (.12, .12, .8), 'darkwood')
    # warm lamp nobody lit, centre of the table
    C((0, .18, .94), .19, .14, .1, 'brass', 10)
    L((0, .18, .98), (0, .18, 1.42), .032, .028, 'brass', 6)
    C((0, .18, 1.56), .32, .13, .28, 'amber', 10)
    S((0, .18, 1.42), (.15, .14, .15), 'amber2', 1)
    ring((0, .18, 1.4), .24, .025, 'brass', maj=12, mnr=3)
    mug(-.62, -.12, .89, 'red'); mug(.66, -.08, .89, 'teal')
    C((-.35, .38, .96), .16, .12, .14, 'copper', 9)          # kettle-ish pot
    L((-.35, .38, 1.04), (-.18, .3, 1.12), .025, .018, 'copper', 5)
    B((.5, .4, .94), (.5, .36, .08), 'cushion', (0, 0, -.12)) # blank book
    B((.5, .4, .99), (.46, .32, .02), 'paper', (0, 0, -.12))
    for sx in (-1, 1):  # stools with cushions
        C((sx*.62, -.68, .42), .3, .26, .08, 'wood', 10)
        B((sx*.62, -.68, .5), (.46, .42, .07), 'teal' if sx < 0 else 'amber')
        C((sx*.62, -.68, .2), .07, .1, .38, 'darkwood', 7)
    B((-1.05, .45, .3), (.5, .5, .45), 'red')                 # folded blankets crate-side
    B((-1.05, .45, .58), (.44, .44, .12), 'teal2')
    root_run(1.15, -.7, .6, -.3, r=.055)

def lumenwater_glow_basin():
    plinth(2.2, 1.9)
    C((0, 0, .32), .85, .68, .5, 'stone', 12)
    ring((0, 0, .58), .8, .07, 'stone2', maj=16, mnr=3)
    ring((0, 0, .62), .72, .035, 'brass', maj=16, mnr=3)
    C((0, 0, .6), .7, .7, .04, 'teal2', 14)                   # lumenwater surface
    C((0, 0, .63), .48, .48, .03, 'glow', 12)
    for i in range(5):  # soft glow motes above the water
        a = i*1.35+.5
        S((.42*math.cos(a), .42*math.sin(a), .82+.1*math.sin(a*2)), (.055,)*3, 'glow', 0)
    # brass spout on a root arch, dripping in
    L((-.75, .55, .1), (-.7, .5, 1.35), .09, .07, 'root', 7)
    L((-.7, .5, 1.35), (-.15, .18, 1.55), .065, .05, 'root2', 6)
    pipe((-.15, .18, 1.55), (0, .05, 1.28), .045)
    C((0, .05, 1.2), .09, .05, .14, 'brass', 8)
    L((0, .05, 1.12), (0, .05, .68), .014, .02, 'glow', 5)    # thin bright drip
    for i in range(3):  # lily-ish pads
        a = i*2.2+.8
        C((.45*math.cos(a), .45*math.sin(a), .66), .14, .12, .025, 'moss', 8)
    S((.45, -.2, .72), (.06, .05, .05), 'cream', 0)
    lantern(.88, -.62, .6, .8); L((.88, -.62, .05), (.88, -.62, .32), .036, .032, 'darkwood', 6)
    root_run(-.95, -.7, -.45, -.3); root_run(.95, .55, .5, .25, r=.055)

def chalk_hand_switch_panel():
    plinth(1.5, 1.1)
    for sx in (-1, 1):
        B((sx*.48, .18, .55), (.13, .13, 1.1), 'darkwood')
        B((sx*.48, .18, .06), (.26, .4, .12), 'stone2')
    B((0, .12, 1.35), (1.25, .16, 1.15), 'slate')             # panel
    B((0, .02, 1.35), (1.12, .04, 1.02), 'brass2')            # brass face plate
    for sx in (-1, 1):
        for sz in (-1, 1):
            S((sx*.52, -.02, 1.35+sz*.46), (.045,)*3, 'gold', 0)  # rivets
    # lever switch, thrown down
    C((.34, -.04, 1.28), .13, .13, .07, 'iron', 10, (math.pi/2, 0, 0))
    L((.34, -.08, 1.28), (.5, -.22, .95), .032, .026, 'brass', 6)
    S((.52, -.24, .9), (.075,)*3, 'red', 0)
    # small chalk hand print beside the lever (Hollow Hand oddity, palm + fingers)
    S((-.28, -.015, 1.32), (.13, .025, .15), 'chalk', 0)
    for i, (dx, dz, ln) in enumerate(((-.11, .16, .16), (-.04, .2, .2), (.03, .2, .19), (.1, .16, .15))):
        L((-.28+dx, -.02, 1.44), (-.28+dx*1.25, -.02, 1.44+ln), .028, .022, 'chalk', 5)
    L((-.4, -.02, 1.3), (-.52, -.02, 1.42), .028, .022, 'chalk', 5)  # thumb
    # blank gauge + pipes running down into the roots
    C((.36, -.03, 1.68), .11, .11, .05, 'cream', 10, (math.pi/2, 0, 0))
    ring((.36, -.05, 1.68), .11, .02, 'brass', rot=(math.pi/2, 0, 0), maj=10, mnr=3)
    pipe((-.45, .2, .85), (-.45, .2, .15), .045)
    pipe((.45, .2, .85), (.6, .3, .15), .045)
    lantern(-.62, -.48, .58, .75); L((-.62, -.48, .05), (-.62, -.48, .3), .034, .03, 'darkwood', 6)
    root_run(.65, -.5, .25, -.1, r=.055)

def root_pipe_valve_wheel():
    plinth(2.0, 1.5)
    # thick root trunk with brass pipe banded along it
    L((-.75, .3, .05), (-.55, .22, 1.9), .24, .17, 'root', 8)
    L((-.55, .22, 1.9), (-.2, .3, 2.45), .16, .09, 'root2', 7)
    L((-.75, .3, .14), (-1.0, -.35, .12), .13, .06, 'root2', 6)
    L((-.7, .28, .38), (-.15, -.55, .12), .11, .05, 'root', 6)
    S((-.62, .05, 1.15), (.17, .12, .2), 'moss', 0)
    pipe((-.28, .05, .15), (-.28, .05, 1.75), .075)
    pipe((-.28, .05, 1.75), (.55, .05, 1.75), .065)
    pipe((.55, .05, 1.75), (.55, .05, .2), .065)
    for z in (.55, 1.1, 1.6):
        ring((-.28, .05, z), .095, .028, 'brass', maj=10, mnr=3)
    # big valve wheel facing camera
    ring((.18, -.32, 1.05), .42, .05, 'red', rot=(math.pi/2, 0, 0), maj=16, mnr=3)
    for i in range(3):
        a = i*math.tau/3+.3
        L((.18, -.32, 1.05), (.18+.4*math.cos(a), -.32, 1.05+.4*math.sin(a)), .032, .028, 'brass2', 5)
        S((.18+.42*math.cos(a), -.32, 1.05+.42*math.sin(a)), (.055,)*3, 'gold', 0)
    C((.18, -.3, 1.05), .1, .1, .16, 'brass', 9, (math.pi/2, 0, 0))
    pipe((.18, -.2, 1.05), (.18, .05, 1.05), .05)
    C((.72, -.25, .62), .1, .1, .05, 'cream', 10, (math.pi/2, 0, 0))  # blank gauge
    ring((.72, -.27, .62), .1, .02, 'brass', rot=(math.pi/2, 0, 0), maj=10, mnr=3)
    pipe((.55, .05, .62), (.72, -.18, .62), .035)
    lantern(.85, -.6, .6, .8); L((.85, -.6, .05), (.85, -.6, .32), .036, .032, 'darkwood', 6)

def salamander_machine_bench():
    plinth(2.7, 1.6)
    B((-.15, .15, .86), (2.2, .95, .1), 'wood')
    B((-.15, .15, .76), (2.05, .8, .08), 'darkwood')
    for sx in (-1, 1):
        for sy in (-1, 1):
            B((-.15+sx*.95, .15+sy*.36, .4), (.13, .13, .8), 'darkwood')
    # small brass machine on the bench: box, pipes, plain warm core window
    B((-.72, .3, 1.18), (.78, .6, .55), 'brass2')
    B((-.72, -.02, 1.18), (.6, .04, .38), 'slate')
    S((-.72, -.06, 1.2), (.15, .05, .15), 'amber2', 1)        # plain warm glow, unlabelled
    ring((-.72, -.07, 1.2), .17, .025, 'brass', rot=(math.pi/2, 0, 0), maj=12, mnr=3)
    pipe((-.95, .45, 1.46), (-.95, .45, 1.85), .045)
    pipe((-.5, .45, 1.46), (-.5, .45, 1.72), .04, 'brass')
    C((-.95, .45, 1.92), .1, .06, .14, 'copper', 8)
    ring((-.38, -.05, 1.32), .11, .03, 'red', rot=(math.pi/2, 0, 0), maj=10, mnr=3)  # small wheel
    # tools laid out: wrench-ish bar, hammer, gear discs
    L((.25, -.18, .94), (.62, -.3, .94), .028, .022, 'iron', 5)
    ring((.68, -.32, .94), .07, .022, 'iron', maj=8, mnr=3)
    L((.15, .42, .94), (.5, .3, .94), .026, .022, 'wood', 5)
    B((.56, .28, .96), (.16, .1, .09), 'iron')
    for i, (x, y) in enumerate(((.72, .45), (.9, .28))):
        C((x, y, .95), .11-i*.025, .11-i*.025, .05, 'brass' if i == 0 else 'copper', 9)
        C((x, y, .96), .04, .04, .06, 'darkwood', 7)
    # warm heat stones in a tray (salamander comfort) + mug
    B((.35, -.42, .2), (.8, .45, .08), 'stone2')
    for i in range(4):
        S((.08+i*.18, -.42, .3), (.085, .07, .06), 'amber' if i % 2 else 'copper', 0)
    mug(.92, -.25, .91, 'amber')
    # stool + hanging lamp
    C((.45, -.78, .44), .3, .26, .08, 'wood', 10)
    C((.45, -.78, .22), .07, .1, .4, 'darkwood', 7)
    L((-1.15, .5, .1), (-1.15, .5, 2.0), .045, .04, 'darkwood', 6)
    L((-1.15, .5, 2.0), (-.55, .05, 2.15), .035, .03, 'darkwood', 5)
    lantern(-.5, .02, 1.82, .85)
    root_run(1.2, -.65, .7, -.25, r=.055)

def cream_gold_flower_planter():
    plinth(1.8, 1.3)
    C((0, 0, .34), .62, .46, .52, 'brass2', 12)               # brass planter
    ring((0, 0, .6), .6, .05, 'brass', maj=16, mnr=3)
    ring((0, 0, .22), .52, .035, 'copper', maj=14, mnr=3)
    C((0, 0, .62), .55, .55, .05, 'soil', 12)
    for i in range(3):
        a = i*math.tau/3+.6
        L((.35*math.cos(a), .35*math.sin(a), .18), (.55*math.cos(a), .55*math.sin(a), .03), .04, .032, 'brass', 5)
    # plain cream-and-gold flowers (no text, no numerals, nothing explained)
    spots = [(0, 0, 1.25), (-.32, -.15, 1.05), (.34, -.12, 1.1), (-.2, .28, 1.0),
             (.24, .3, 1.02)]
    for x, y, z in spots:
        L((x*.6, y*.6, .62), (x, y, z-.08), .02, .014, 'moss', 5)
        S((x-.09, y, z-.28), (.11, .05, .05), 'moss2', 0)
        for j in range(5):
            a = j*math.tau/5
            S((x+.11*math.cos(a), y+.11*math.sin(a), z), (.075, .06, .04), 'cream', 0)
        S((x, y, z+.03), (.055,)*3, 'gold', 0)
    lantern(-.78, -.5, .58, .75); L((-.78, -.5, .05), (-.78, -.5, .3), .034, .03, 'darkwood', 6)
    root_run(.8, -.55, .35, -.2, r=.05)

def chorling_perch_brass_arch():
    plinth(2.4, 1.5)
    # OPEN brass arch -- a perch frame, never a cage: no bars, no door
    for sx in (-1, 1):
        C((sx*.95, .3, .16), .24, .19, .26, 'stone2', 9)
        L((sx*.95, .3, .25), (sx*.95, .3, 1.85), .05, .045, 'brass', 7)
        ring((sx*.95, .3, .8), .085, .024, 'copper', maj=10, mnr=3)
    for i in range(7):
        a0 = math.pi*i/7; a1 = math.pi*(i+1)/7
        L((.95*math.cos(a0), .3, 1.85+.62*math.sin(a0)),
          (.95*math.cos(a1), .3, 1.85+.62*math.sin(a1)), .045, .045, 'brass', 6)
    S((0, .3, 2.55), (.08,)*3, 'gold', 0)
    lantern(0, .3, 2.12, .8)                                  # warm light in the arch
    L((0, .3, 2.47), (0, .3, 2.4), .015, .015, 'iron', 4)
    # branch perch + open swing + nest cushion
    L((-.85, -.25, 1.3), (.7, -.25, 1.44), .055, .04, 'wood', 6)
    L((-.7, -.25, 1.36), (-.88, -.42, 1.6), .028, .018, 'wood', 5)
    L((-.85, -.25, 1.3), (-.9, -.25, .05), .045, .055, 'darkwood', 6)
    for x, y, z, c in ((-.9, -.45, 1.66, 'moss2'), (-.3, -.38, 1.48, 'moss'), (.5, -.38, 1.56, 'moss2')):
        S((x, y, z), (.13, .1, .12), c, 0)
    for sx in (-1, 1):
        L((.32+sx*.22, -.25, 1.4), (.32+sx*.22, -.25, .92), .014, .014, 'rope', 4)
    L((.06, -.25, .9), (.58, -.25, .9), .035, .03, 'wood', 6)
    S((.32, -.25, .99), (.2, .15, .09), 'cushion2', 0)
    C((.72, -.6, .18), .24, .14, .16, 'teal', 10)             # berry dish
    for i in range(5):
        a = i*1.4
        S((.72+.1*math.cos(a), -.6+.1*math.sin(a), .3), (.055,)*3, 'cushion', 0)
    C((-.25, -.65, .16), .2, .12, .14, 'slate2', 10)          # water dish
    C((-.25, -.65, .24), .16, .16, .02, 'glow', 10)
    root_run(.95, -.55, .5, -.15, r=.055)

PROPS = [('brass_archive_core_cradle', brass_archive_core_cradle, 'Brass Archive cradle: blank archive drawers under open brass arms and rings holding a plain unmarked brass core'),
         ('brass_archive_shelf_arch', brass_archive_shelf_arch, 'Brass Archive shelf under a brass arch with a warm lantern, blank-banded ledgers and scroll tubes'),
         ('lantern_vault_lantern_row', lantern_vault_lantern_row, 'Lantern Vault row: four warm lanterns hanging from a stone-and-timber vault beam over a bench'),
         ('lantern_vault_promise_plinth', lantern_vault_promise_plinth, 'Lantern Vault promise plinth with BLANK plaque, folded blanket, warm lantern and cream-gold flowers'),
         ('hushbell_lantern_post', hushbell_lantern_post, 'Hushbell post: cloth-muffled small bell and warm lantern on a cross arm, blank notice board'),
         ('refuge_warm_lamp_table', refuge_warm_lamp_table, 'Rootside Refuge table with a warm lamp nobody lit, mugs, kettle, blank book and cushioned stools'),
         ('lumenwater_glow_basin', lumenwater_glow_basin, 'Lumenwater glow basin: stone basin of bright teal water, root-arch brass spout, glow motes and pads'),
         ('chalk_hand_switch_panel', chalk_hand_switch_panel, 'Chalk-hand switch panel: brass face plate, thrown lever, blank gauge and a small chalk hand print'),
         ('root_pipe_valve_wheel', root_pipe_valve_wheel, 'Root pipe valve wheel: copper pipes banded along a living root, big red valve wheel, blank gauge'),
         ('salamander_machine_bench', salamander_machine_bench, 'Salamander machine bench: small brass machine with plain warm glow, tools, heat stones and hanging lantern'),
         ('cream_gold_flower_planter', cream_gold_flower_planter, 'Cream-and-gold flower planter in a brass pot, plain flowers with no text or numerals'),
         ('chorling_perch_brass_arch', chorling_perch_brass_arch, 'Open Chorling perch under a brass arch: branch, swing, nest cushion and dishes, never caged')]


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
kit, mat = 'underroot_brass', 'UnderrootBrassVertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_underroot_brass.py',
         tri_budget=TRI_BUDGET, props=rows), indent=2) + '\n')
print('DONE', len(all_rows), flush=True)

if sheet_path:
    clear(); sheet_path.parent.mkdir(parents=True, exist_ok=True)
    for i, row in enumerate(all_rows):
        bpy.ops.import_scene.gltf(filepath=str(ROOT / 'art/models' / row['kit'] / (row['id'] + '.glb')))
        for ob in bpy.context.selected_objects:
            if ob.parent is None:
                ob.location = ((i % 4) * 5.2 - 7.8, -(i // 4) * 6.4 + 6.4, 0)
    bpy.ops.mesh.primitive_plane_add(size=80, location=(0, 0, -.01))
    pl = bpy.context.object; pm = bpy.data.materials.new('g'); pm.use_nodes = True
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.55, .52, .45, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.72, .76, .78, 1); sc.world = w
    sun = bpy.data.lights.new('s', 'SUN'); sun.energy = 3.5
    so = bpy.data.objects.new('s', sun); so.rotation_euler = (math.radians(50), 0, math.radians(-30))
    sc.collection.objects.link(so)
    cam = bpy.data.cameras.new('c'); cam.type = 'ORTHO'; cam.ortho_scale = 22.5
    co = bpy.data.objects.new('c', cam); co.location = (0, -28, 16)
    co.rotation_euler = (math.radians(62), 0, 0); sc.collection.objects.link(co); sc.camera = co
    sc.render.engine = 'CYCLES'; sc.cycles.samples = 8; sc.cycles.device = 'CPU'
    sc.render.resolution_x = 1900; sc.render.resolution_y = 1425
    sc.render.filepath = str(sheet_path); bpy.ops.render.render(write_still=True)
    print('SHEET', sheet_path, flush=True)
