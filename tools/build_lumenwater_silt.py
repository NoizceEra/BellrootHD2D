"""Lumenwater Silt kit: Chapter IV Lumenwater / Silt Accord / the
two-schools energy argument (story #37 next). Channel, accord table,
two facing lecterns (brass/root vs stone/moss, even-handed), lumen
jar rack, silt sample shelves, small waterwheel, bench row, lumen
pool, silt buckets, root pipe valve, blank two-column argument board
and an open Chorling perch over a lumen basin. The argument is NEVER
settled visually: no energy-source explanation, blank boards/labels/
books/scrolls only, both schools given equal weight, cozy storybook,
Chorling perch open and never caged. Procedural low-poly GLBs,
primitives only.

Run: blender --background --factory-startup --python tools/build_lumenwater_silt.py -- [--sheet /abs/sheet.png]
Writes art/models/lumenwater_silt/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE
vertex-colour material. Palette: teal lumen glow, silt ochres, stone,
root brown, brass, moss, cream.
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
random.seed(3704)
PAL = dict(root='6e4a2f', root2='8a6238', darkroot='4a3220', bark='5c4028',
           brass='b08a4c', brass2='d9b06a', amber='ffb84e', amber2='ffe6a8',
           cream='fff3d0', canvas='f0dfb8', paper='fff8e6', teal='2e7a7a',
           teal2='4aa8a0', lumen='7fe8d8', lumen2='c8fff2', moss='5c9a4c',
           moss2='9ad67a', russet='c96a3a', russet2='e08a52', plum='8a5a7a',
           stone='a89a80', stone2='8d8272', stone3='c4b89e', iron='4a4f58',
           rope='c8a878', soil='7a6248', silt='c9a86a', silt2='a8824e',
           silt3='e0c88f', clay='b0764f', blanket='a85a4c', blanket2='e3c46a')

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

def ring(p, r, t, c, rot=(0, 0, 0), maj=12, mnr=3):
    bpy.ops.mesh.primitive_torus_add(location=p, rotation=rot, major_radius=r, minor_radius=t,
                                     major_segments=maj, minor_segments=mnr)
    return paint(bpy.context.object, c)

# ---------------- shared helpers ----------------
def ground(w=2.8, d=2.0, c='silt2'):
    for z, r, cc, h in ((.05, w/2, c, .1), (.115, w/2-.3, 'silt', .05), (.14, w/2-.55, 'silt3', .03)):
        o = C((0, 0, z), r, r-.1, h, cc, 10)
        o.scale = (1, d/w, 1)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

def lumen_jar(x, y, z, s=1.0, glow='lumen'):
    C((x, y, z+.05*s), .145*s, .135*s, .1*s, 'teal', 6)
    C((x, y, z+.21*s), .13*s, .105*s, .28*s, glow, 6)
    C((x, y, z+.38*s), .1*s, .12*s, .08*s, 'brass', 6)

def silt_jar(x, y, z, s=1.0):
    # jar of layered silt (layers are the body), BLANK label facing -Y
    for i, c in enumerate(('soil', 'clay', 'silt3')):
        C((x, y, z+(.07+i*.11)*s), .135*s, .125*s, .11*s, c, 6)
    C((x, y, z+.02*s), .14*s, .13*s, .04*s, 'teal', 6)        # glass foot rim
    B((x, y-.13*s, z+.2*s), (.15*s, .02, .18*s), 'paper')     # blank label
    C((x, y, z+.4*s), .1*s, .12*s, .08*s, 'canvas', 6)

def blank_book(x, y, z, c, rotz=0.0, tilt=0.0, roty=0.0):
    if roty:  # lectern book: spine along Y, pages facing up/inward
        B((x, y, z), (.36, .48, .07), c, (0, roty, 0))
        B((x, y, z+.015), (.33, .44, .05), 'paper', (0, roty, 0))
        B((x, y, z+.05), (.3, .03, .02), 'stone2', (0, roty, 0))
        return
    B((x, y, z), (.46, .34, .07), c, (tilt, 0, rotz))
    B((x, y-.01, z+.012), (.42, .31, .05), 'paper', (tilt, 0, rotz))
    B((x, y, z+.045), (.03, .31, .02), 'stone2', (tilt, 0, rotz))  # centre fold, no writing

def mug(x, y, z, c):
    C((x, y, z+.08), .08, .065, .16, c, 7)
    ring((x+.095, y, z+.08), .05, .015, c, rot=(0, math.pi/2, 0), maj=7, mnr=3)

def reeds(x, y, z0=.12, n=3):
    for i in range(n):
        dx = (i-(n-1)/2)*.11
        L((x+dx, y, z0), (x+dx*1.6, y+.03, z0+.62), .018, .008, 'moss', 4)
        C((x+dx*1.6, y+.03, z0+.72), .035, .02, .2, 'silt2', 6)

def stones_row(y, xs, z=.22):
    for i, x in enumerate(xs):
        S((x, y, z), (.2, .16, .15), 'stone' if i % 2 == 0 else 'stone2', 0)
        if i % 2 == 0:
            S((x+.05, y-.08, z+.13), (.1, .07, .06), 'moss2', 0)

# ---------------- Lumenwater Silt kit ----------------
def lumenwater_channel_segment():
    ground(3.6, 2.2)
    # straight stone channel running left-right, glowing teal water
    # strip, root banks both sides; tiles with neighbours.
    B((0, 0, .22), (3.4, 1.15, .28), 'stone2')                # channel bed block
    B((0, 0, .34), (3.4, .78, .1), 'stone')                   # inner bed
    B((0, 0, .42), (3.44, .62, .07), 'teal')                  # water body
    B((0, 0, .47), (3.44, .44, .035), 'lumen')                # glowing strip
    for i, x in enumerate((-1.3, -.45, .45, 1.3)):            # bright ripple dashes
        B((x, -.1 if i % 2 else .12, .5), (.5, .09, .02), 'lumen2')
    for sy in (-1, 1):                                        # stone kerbs
        for i in range(5):
            x = -1.36 + i*.68
            B((x, sy*.52, .48), (.62, .24, .3), 'stone' if i % 2 == 0 else 'stone3',
              (0, 0, .04 if i % 2 else -.04))
        L((-1.7, sy*.78, .3), (1.7, sy*.78, .36), .09, .075, 'bark', 7)   # root bank rail
        L((-1.6, sy*.95, .18), (1.6, sy*.95, .22), .07, .06, 'root', 6)
    stones_row(-.95, (-1.45, -.7, .75, 1.45))
    stones_row(.95, (-1.1, .1, 1.15))
    reeds(-1.5, .68); reeds(1.5, -.68); reeds(.2, .72, n=2)
    for x in (-.9, .9):                                       # lumen motes over water
        S((x, 0, .72), (.05,)*3, 'lumen', 0)
        S((x+.25, -.15, .92), (.035,)*3, 'lumen2', 0)

def silt_accord_table():
    ground(3.5, 2.3)
    # long accord table: two facing benches, blank accord scroll open
    # in the middle, lumen jar centre, mugs both sides -- even-handed.
    B((0, 0, .9), (3.0, 1.15, .12), 'root2')
    B((0, 0, .83), (3.1, 1.25, .05), 'darkroot')
    for sx in (-1, 1):
        for sy in (-1, 1):
            L((sx*1.35, sy*.42, .1), (sx*1.4, sy*.45, .86), .065, .055, 'bark', 6)
    B((0, 0, .32), (2.7, .09, .09), 'root')
    for sy in (-1, 1):
        B((0, sy*1.0, .52), (2.7, .34, .09), 'root2')         # facing benches
        for sx in (-1, 1):
            B((sx*1.15, sy*1.0, .3), (.11, .28, .42), 'darkroot')
        B((-.45, sy*1.0, .6), (1.15, .3, .06), 'blanket' if sy < 0 else 'teal')
        B((.65, sy*1.0, .6), (.8, .3, .06), 'teal' if sy < 0 else 'blanket')
    # blank accord scroll: wide paper sheet + rolled ends, no writing
    B((0, 0, .99), (1.7, .78, .035), 'paper')
    for sx in (-1, 1):
        C((sx*.92, 0, 1.02), .075, .075, .86, 'canvas', 8, (math.pi/2, 0, 0))
        S((sx*.92, -.47, 1.02), (.055,)*3, 'brass', 0)
        S((sx*.92, .47, 1.02), (.055,)*3, 'brass', 0)
    lumen_jar(0, 0, 1.0, .95)                                 # lumen jar centre, on the scroll's middle
    for sx in (-1, 1):                                        # equal place settings
        blank_book(sx*1.22, -.28, 1.0, 'russet' if sx < 0 else 'moss')
        blank_book(sx*1.22, .32, 1.0, 'moss' if sx < 0 else 'russet')
        mug(sx*.55, -.42, .96, 'teal'); mug(sx*.55, .42, .96, 'plum')
    S((-1.42, .05, 1.05), (.09, .08, .08), 'russet2', 0)

def two_schools_lectern_pair():
    ground(3.4, 2.1)
    # two lecterns facing each other across a lumen strip: left
    # brass/root, right stone/moss -- same height, same blank book,
    # neither raised above the other.
    B((0, 0, .16), (.72, 1.05, .06), 'stone2')                # channel bed between
    B((0, 0, .2), (.52, .95, .04), 'lumen')                   # glowing strip
    for sx in (-1, 1):
        B((sx*.36, 0, .22), (.12, 1.05, .14), 'stone')        # kerbs
    for sx in (-1, 1):
        x = sx*.95
        if sx < 0:  # brass + root school
            C((x, 0, .28), .42, .34, .3, 'root2', 9)
            L((x, 0, .4), (x, 0, 1.25), .09, .07, 'bark', 7)
            ring((x, 0, .85), .13, .035, 'brass', maj=10, mnr=3)
            ring((x, 0, 1.18), .12, .03, 'brass2', maj=10, mnr=3)
            B((x, 0, 1.42), (.6, .78, .08), 'brass', (0, math.radians(18*sx), 0))
            B((x, -.3, 1.3), (.78, .07, .12), 'brass2')
            blank_book(x, 0, 1.52, 'russet', roty=math.radians(18*sx))
            lumen_jar(x-.45, -.55, .14, .8)
        else:       # stone + moss school
            C((x, 0, .28), .42, .34, .3, 'stone2', 9)
            C((x, 0, .82), .2, .16, .85, 'stone', 8)
            ring((x, 0, .85), .21, .04, 'moss', maj=10, mnr=3)
            S((x+.14, -.12, 1.05), (.12, .09, .1), 'moss2', 0)
            B((x, 0, 1.42), (.6, .78, .08), 'stone3', (0, math.radians(18*sx), 0))
            B((x, -.3, 1.3), (.78, .07, .12), 'moss')
            blank_book(x, 0, 1.52, 'moss', roty=math.radians(18*sx))
            lumen_jar(x+.45, -.55, .14, .8)
        B((x, .62, .3), (.6, .3, .36), 'root2' if sx < 0 else 'stone2')  # equal step stools
    S((0, 0, .62), (.06,)*3, 'lumen', 0)
    S((0, -.3, .85), (.04,)*3, 'lumen2', 0)

def lumen_jar_rack():
    ground(3.0, 1.8)
    # three-tier rack of glowing lumen jars, brass rails, root frame
    for sx in (-1, 1):
        for sy in (-1, 1):
            L((sx*1.25, sy*.38, .08), (sx*1.25, sy*.38, 2.15), .06, .05, 'bark', 6)
        L((sx*1.25, -.38, 2.1), (sx*1.25, .38, 2.1), .04, .035, 'root2', 5)
    L((-1.35, 0, 2.2), (1.35, 0, 2.2), .045, .04, 'root2', 6)
    glows = ['lumen', 'lumen2', 'amber2']
    for lvl, z in enumerate((.32, 1.02, 1.72)):
        B((0, 0, z), (2.65, .85, .09), 'root2')
        B((0, -.46, z+.14), (2.65, .05, .05), 'brass')        # front brass rail
        for i in range(3):
            x = -.82 + i*.82
            lumen_jar(x, .05, z+.05, 1.05, glows[(lvl+i) % 3])
    for sx in (-1, 1):                                        # hanging jar at each end
        L((sx*1.32, 0, 2.2), (sx*1.32, 0, 1.95), .014, .014, 'rope', 4)
        lumen_jar(sx*1.32, 0, 1.42, .75)
    B((-.85, -.68, .3), (.55, .4, .32), 'canvas'); B((.85, -.68, .3), (.55, .4, .32), 'silt')  # empty jar crates

def silt_sample_shelves():
    ground(3.1, 1.9)
    # shelves of silt-layer jars with blank labels, core-sample tubes,
    # a blank ledger -- samples kept, conclusions not written down.
    for sx in (-1, 1):
        L((sx*1.32, .32, .05), (sx*1.32, .32, 2.3), .07, .055, 'bark', 7)
        L((sx*1.32, -.34, .05), (sx*1.32, -.34, 2.3), .055, .045, 'root', 6)
        S((sx*1.32, .32, 2.38), (.08,)*3, 'moss2', 0)
    for lvl, z in enumerate((.35, 1.08, 1.81)):
        B((0, 0, z), (2.75, .82, .1), 'root2')
        for i in range(3):
            x = -.85 + i*.85
            if (lvl, i) == (1, 2):
                blank_book(x, .05, z+.1, 'plum')
            elif (lvl, i) == (2, 0):
                lumen_jar(x, .05, z+.05, 1.05)
            else:
                silt_jar(x, .08, z+.05, 1.18)
    B((0, 0, 2.42), (2.75, .82, .09), 'darkroot')
    for i in range(3):                                        # core tubes lying on top
        x = -.7 + i*.7
        C((x, 0, 2.56), .09, .09, .62, 'teal2', 8, (0, math.pi/2, 0))
        C((x-.14, 0, 2.56), .07, .07, .26, 'silt', 8, (0, math.pi/2, 0))
        C((x+.16, 0, 2.56), .07, .07, .2, 'clay', 8, (0, math.pi/2, 0))
    B((-1.05, -.68, .3), (.55, .4, .34), 'canvas')            # sample sack
    B((1.05, -.68, .28), (.5, .38, .3), 'silt')

def underroot_waterwheel_small():
    ground(3.2, 2.2)
    # small waterwheel in a stone channel frame, lumen drips falling
    # from the paddles into the glowing strip below.
    B((0, 0, .24), (3.0, 1.1, .3), 'stone2')
    B((0, 0, .42), (3.04, .66, .08), 'teal')
    B((0, 0, .48), (3.04, .46, .035), 'lumen')
    for sy in (-1, 1):
        B((0, sy*.55, .5), (3.0, .22, .34), 'stone')
        for sx in (-1, 1):                                    # A-frame posts
            L((sx*.62, sy*.42, .4), (0, sy*.42, 1.62), .055, .045, 'bark', 6)
    L((0, -.55, 1.62), (0, .55, 1.62), .06, .06, 'darkroot', 7)   # axle
    ring((0, 0, 1.62), .82, .055, 'root2', rot=(math.pi/2, 0, 0), maj=14, mnr=3)
    ring((0, -.3, 1.62), .82, .04, 'root', rot=(math.pi/2, 0, 0), maj=14, mnr=3)
    ring((0, .3, 1.62), .82, .04, 'root', rot=(math.pi/2, 0, 0), maj=14, mnr=3)
    for i in range(8):                                        # spokes + paddles
        a = i*math.tau/8 + .2
        ex, ez = .82*math.cos(a), 1.62+.82*math.sin(a)
        L((0, 0, 1.62), (ex, 0, ez), .035, .03, 'root2', 5)
        B((ex, 0, ez), (.34, .62, .07), 'bark', (0, -a+math.pi/2, 0))
        B((ex*.96, 0, ez-.02), (.3, .5, .03), 'teal2', (0, -a+math.pi/2, 0))  # wet paddle face
    C((0, -.52, 1.62), .13, .13, .1, 'brass', 9, (math.pi/2, 0, 0))
    for x, z in ((-.72, 1.15), (-.55, .85), (.68, 1.3), (.8, .95)):  # lumen drips
        S((x, -.2, z), (.045, .04, .07), 'lumen', 0)
    reeds(-1.35, .7); reeds(1.35, -.7)
    lumen_jar(1.28, .62, .14, .8)

def accord_bench_row():
    ground(3.5, 1.9)
    # gently curved bench row for accord listeners: five seat slabs
    # on an arc, cushions alternating both schools' colours equally.
    cols = ['blanket', 'teal', 'blanket2', 'teal', 'blanket']
    for i in range(5):
        a = math.radians(-38 + i*19)
        x, y = 1.85*math.sin(a), .95 - 1.85*math.cos(a) + .55
        B((x, y, .55), (.78, .42, .1), 'root2', (0, 0, -a))
        B((x, y, .64), (.7, .36, .08), cols[i], (0, 0, -a))
        for dx in (-.28, .28):
            lx = x + dx*math.cos(a); ly = y - dx*math.sin(a)
            B((lx, ly, .3), (.12, .34, .44), 'stone2', (0, 0, -a))
        bx, by = x + .26*math.sin(a), y + .26*math.cos(a)
        B((bx, by, .92), (.78, .09, .5), 'root', (math.radians(-8), 0, -a))  # backrest
    for sx in (-1, 1):                                        # end lumen jars on stone plinths
        C((sx*1.55, -.55, .3), .26, .2, .42, 'stone', 8)
        lumen_jar(sx*1.55, -.55, .52, .85)
    mug(-.4, -.62, .14, 'russet'); mug(.45, -.62, .14, 'moss')
    blank_book(0, -.68, .2, 'plum')

def lumen_pool_rim():
    ground(3.3, 2.6, 'stone2')
    # round stone-rimmed lumen pool, glowing surface, stepping
    # stones across, reeds and jars at the edge.
    C((0, 0, .3), 1.32, 1.18, .42, 'stone2', 14)
    C((0, 0, .48), 1.16, 1.05, .16, 'stone', 14)
    C((0, 0, .54), 1.02, 1.02, .06, 'teal', 14)
    C((0, 0, .58), .86, .86, .035, 'lumen', 14)
    C((-.25, .15, .6), .4, .4, .02, 'lumen2', 12)
    for i in range(10):                                       # rim boulders
        a = i*math.tau/10 + .3
        x, y = 1.28*math.cos(a), 1.28*math.sin(a)
        S((x, y, .52), (.24, .2, .18), 'stone3' if i % 2 else 'stone', 0)
        if i % 3 == 0:
            S((x, y, .68), (.11, .09, .07), 'moss2', 0)
    for x, y in ((-.55, -.3), (0, .05), (.55, .38)):          # stepping stones
        C((x, y, .62), .26, .22, .1, 'stone3', 9)
        S((x+.08, y-.06, .69), (.09, .07, .05), 'moss2', 0)
    reeds(-1.15, .75); reeds(1.2, -.6); reeds(.95, .85, n=2)
    lumen_jar(-1.35, -.75, .14, .85); lumen_jar(1.38, .55, .14, .7)
    for x, y, z in ((-.4, -.2, .95), (.3, .3, 1.15), (.65, -.45, .85)):
        S((x, y, z), (.045,)*3, 'lumen', 0)

def silt_bucket_row():
    ground(3.2, 1.9)
    # row of buckets heaped with layered silt, shovel stuck in one,
    # sieve and sample jars beside -- work paused mid-argument.
    layers = [('silt3', 'clay'), ('silt', 'soil'), ('clay', 'silt3'), ('soil', 'silt')]
    for i in range(4):
        x = -1.17 + i*.78
        C((x, .05, .42), .3, .24, .58, 'root2' if i % 2 == 0 else 'teal', 10)
        ring((x, .05, .58), .285, .028, 'brass' if i % 2 == 0 else 'rope', maj=9, mnr=3)
        C((x, .05, .72), .26, .26, .05, layers[i][0], 10)     # silt surface layer
        S((x, .05, .8), (.2, .18, .13), layers[i][1], 0)      # heaped silt
        L((x-.27, .05, .72), (x, .05, 1.02), .016, .014, 'iron', 4)   # handle
        L((x+.27, .05, .72), (x, .05, 1.02), .016, .014, 'iron', 4)
    L((.39, .05, .85), (.78, -.35, 1.55), .032, .028, 'root2', 5)     # shovel handle
    B((.84, -.4, 1.66), (.07, .3, .07), 'darkroot', (math.radians(30), 0, -.5))
    B((.3, .12, .78), (.26, .2, .05), 'iron', (math.radians(-24), 0, .4))  # blade in silt
    ring((-1.35, -.68, .3), .3, .045, 'root2', rot=(math.radians(72), 0, 0), maj=11, mnr=3)  # sieve
    C((-1.35, -.72, .3), .26, .26, .02, 'canvas', 11, (math.radians(72), 0, 0))
    silt_jar(.95, -.7, .14, .9); silt_jar(1.38, -.62, .14, .75)
    S((-.55, -.72, .22), (.3, .22, .16), 'silt', 0)           # spilled silt pile
    S((-.2, -.8, .18), (.18, .14, .1), 'clay', 0)

def root_pipe_valve():
    ground(3.0, 2.0)
    # fat root pipe arcing over a lumen drip basin, brass valve wheel
    # mid-turn, gauges blank -- flow tended, source unexplained.
    L((-1.35, .25, .1), (-1.35, .25, 1.5), .17, .15, 'bark', 9)
    L((-1.35, .25, 1.5), (-.4, .25, 1.95), .15, .13, 'root', 9)
    L((-.4, .25, 1.95), (.55, .25, 1.95), .13, .12, 'root2', 9)
    L((.55, .25, 1.95), (1.15, .1, 1.45), .12, .1, 'root', 8)
    L((1.15, .1, 1.45), (1.15, .05, .95), .1, .085, 'bark', 8)  # downspout
    for x, z in ((-1.35, .8), (-.85, 1.78), (.1, 1.95), (1.15, 1.2)):
        ring((x, .25 if x < 1 else .08, z), .165 if x < -1 else .14, .035, 'brass',
             rot=(0, math.pi/2, 0) if z > 1.7 else (0, 0, 0), maj=11, mnr=3)
    # valve wheel on the front of the horizontal run
    L((.1, .25, 1.95), (.1, -.18, 1.95), .05, .045, 'brass', 7)
    ring((.1, -.26, 1.95), .34, .045, 'russet', rot=(math.pi/2, 0, 0), maj=13, mnr=3)
    for i in range(4):
        a = i*math.pi/2 + .4
        L((.1, -.26, 1.95), (.1+.32*math.cos(a), -.26, 1.95+.32*math.sin(a)), .028, .024, 'russet2', 5)
    S((.1, -.28, 1.95), (.08, .06, .08), 'brass2', 0)
    # blank gauge: brass rim, cream face, needle, no markings
    L((-.62, .2, 1.9), (-.62, -.12, 2.12), .03, .026, 'brass', 5)
    C((-.62, -.16, 2.16), .19, .19, .07, 'brass', 11, (math.pi/2, 0, 0))
    C((-.62, -.2, 2.16), .155, .155, .03, 'cream', 11, (math.pi/2, 0, 0))
    B((-.56, -.23, 2.22), (.025, .02, .15), 'iron', (0, math.radians(-32), 0))
    # drip basin under the downspout
    C((1.15, .02, .34), .48, .34, .42, 'stone2', 11)
    C((1.15, .02, .56), .4, .4, .05, 'teal', 11)
    C((1.15, .02, .59), .3, .3, .03, 'lumen', 11)
    for z in (.78, .68):
        S((1.15, .02, z), (.04, .035, .06), 'lumen', 0)
    C((-1.35, .25, .16), .34, .28, .24, 'stone', 9)
    S((-1.1, -.55, .24), (.2, .16, .14), 'moss2', 0)
    lumen_jar(-.75, -.68, .14, .85)
    reeds(1.5, -.55, n=2)

def blank_argument_board():
    ground(3.2, 1.8)
    # board split into two BLANK columns with a centre divider,
    # chalk stubs and erasers on both sides equally, nothing written.
    for sx in (-1, 1):
        L((sx*1.15, .3, .05), (sx*1.15, .3, 2.45), .065, .052, 'bark', 7)
        C((sx*1.15, .3, .14), .26, .2, .24, 'stone2', 8)
        S((sx*1.15, .3, 2.52), (.075,)*3, 'brass', 0)
    B((0, .3, 1.55), (2.5, .1, 1.7), 'root2')                 # board frame
    B((-.63, .24, 1.58), (1.14, .05, 1.46), 'teal')           # left blank column
    B((.63, .24, 1.58), (1.14, .05, 1.46), 'moss')            # right blank column, equal size
    B((0, .22, 1.58), (.09, .07, 1.5), 'brass')               # centre divider
    B((0, .3, 2.46), (2.7, .4, .08), 'teal2', (math.radians(10), 0, 0))  # little roof
    B((0, .08, .72), (2.5, .3, .07), 'darkroot')              # chalk ledge
    for sx in (-1, 1):                                        # equal chalk + eraser both sides
        for i in range(2):
            C((sx*(.45+i*.22), .05, .8), .028, .028, .16, 'cream', 6,
              (math.pi/2, 0, math.radians(90)))               # chalk stubs lying down
        B((sx*1.0, .06, .82), (.26, .14, .09), 'blanket')     # eraser
        B((sx*1.0, .06, .78), (.27, .15, .03), 'canvas')
        mug(sx*1.32, -.5, .14, 'teal' if sx < 0 else 'moss')
    B((0, -.55, .5), (1.7, .34, .09), 'root2')                # bench in front
    for sx in (-1, 1):
        B((sx*.7, -.55, .28), (.11, .28, .4), 'darkroot')
    blank_book(-.45, -.55, .58, 'russet'); blank_book(.45, -.55, .58, 'moss')

def chorling_open_perch_lumen():
    ground(3.0, 2.2)
    # OPEN Chorling perch over a lumen basin: branch, swing, nest
    # bowl, berry dish, glowing water below. No cage, no bars.
    C((.35, .15, .3), .85, .7, .42, 'stone2', 13)             # basin rim
    C((.35, .15, .5), .72, .64, .12, 'stone', 13)
    C((.35, .15, .55), .62, .62, .05, 'teal', 13)
    C((.35, .15, .58), .5, .5, .03, 'lumen', 13)
    C((.2, .05, .6), .26, .26, .02, 'lumen2', 11)
    for i in range(7):
        a = i*math.tau/7 + .4
        S((.35+.82*math.cos(a), .15+.82*math.sin(a), .52), (.17, .14, .13),
          'stone3' if i % 2 else 'stone', 0)
    L((-.95, -.25, .05), (-.95, -.25, 1.65), .06, .048, 'bark', 7)   # perch post
    C((-.95, -.25, .13), .27, .21, .22, 'stone2', 9)
    L((-.95, -.25, 1.6), (.55, -.1, 1.88), .055, .036, 'root2', 6)   # branch over basin
    L((-.55, -.2, 1.72), (-.85, -.55, 2.02), .03, .02, 'root2', 5)
    L((.1, -.14, 1.82), (.32, -.48, 2.08), .028, .018, 'root2', 5)
    for x, y, z, c in ((-.87, -.58, 2.08, 'moss2'), (-.3, -.42, 1.86, 'moss'), (.34, -.5, 2.14, 'moss2')):
        S((x, y, z), (.13, .1, .12), c, 0)
    ring((-.95, -.25, 1.0), .085, .026, 'rope', maj=9, mnr=3)
    for sx in (-1, 1):                                        # open swing over the glow
        L((.05+sx*.22, -.13, 1.8), (.05+sx*.22, -.13, 1.28), .014, .014, 'rope', 4)
    L((-.22, -.13, 1.26), (.32, -.13, 1.26), .035, .03, 'root2', 6)
    S((.05, -.13, 1.34), (.2, .15, .09), 'amber', 0)          # swing cushion
    C((-1.05, .62, .3), .3, .34, .5, 'bark', 9)               # nest stump
    C((-1.05, .62, .56), .34, .24, .14, 'blanket', 10)
    ring((-1.05, .62, .64), .3, .07, 'blanket2', maj=11, mnr=3)
    C((-.35, -.8, .22), .25, .15, .16, 'teal', 10)            # berry dish
    for i in range(5):
        a = i*1.4
        S((-.35+.1*math.cos(a), -.8+.1*math.sin(a), .34), (.055,)*3, 'russet2', 0)
    lumen_jar(1.25, -.7, .14, .85)
    reeds(-1.35, .25, n=2); reeds(1.3, .7, n=2)
    S((.35, .15, .92), (.045,)*3, 'lumen', 0)

PROPS = [('lumenwater_channel_segment', lumenwater_channel_segment, 'Lumenwater channel segment: stone channel with glowing teal water strip and ripple dashes, stone kerbs, root banks, reeds and boulders'),
         ('silt_accord_table', silt_accord_table, 'Silt Accord table: long table with two facing benches and cushions, blank accord scroll open under a central lumen jar, equal blank books and mugs both sides'),
         ('two_schools_lectern_pair', two_schools_lectern_pair, 'Two-schools lectern pair facing across a lumen strip: brass/root lectern vs stone/moss lectern, same height, same blank books, neither raised above the other'),
         ('lumen_jar_rack', lumen_jar_rack, 'Lumen jar rack: three root shelves of glowing lumen jars behind brass rails, hanging jars at both ends, empty jar crates below'),
         ('silt_sample_shelves', silt_sample_shelves, 'Silt sample shelves: layered-silt jars with blank labels, core-sample tubes on top, blank ledger, sample sack'),
         ('underroot_waterwheel_small', underroot_waterwheel_small, 'Small Underroot waterwheel in a stone channel frame: eight wet paddles, brass axle cap, lumen drips falling into the glowing strip'),
         ('accord_bench_row', accord_bench_row, 'Accord bench row: five curved seat slabs with backrests and alternating cushions, lumen jars on stone plinths at both ends'),
         ('lumen_pool_rim', lumen_pool_rim, 'Lumen pool rim: round stone-rimmed pool with glowing surface, rim boulders, stepping stones across, reeds and lumen jars'),
         ('silt_bucket_row', silt_bucket_row, 'Silt bucket row: four buckets heaped with layered silt, shovel stuck in one, sieve, sample jars and spilled silt piles'),
         ('root_pipe_valve', root_pipe_valve, 'Root pipe valve: fat root pipe arcing over a lumen drip basin, russet brass valve wheel mid-turn, blank gauge with needle and no markings'),
         ('blank_argument_board', blank_argument_board, 'Blank argument board: two equal blank columns split by a brass divider, chalk stubs and erasers on both sides equally, nothing written, bench in front'),
         ('chorling_open_perch_lumen', chorling_open_perch_lumen, 'Open Chorling perch over a lumen basin: branch, swing cushion, nest bowl, berry dish, reeds and lumen jar, never caged')]


def clear():
    bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)
    for m in list(bpy.data.meshes): bpy.data.meshes.remove(m)
    for m in list(bpy.data.materials): bpy.data.materials.remove(m)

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
kit, mat = 'lumenwater_silt', 'LumenwaterSiltVertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_lumenwater_silt.py',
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
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.3, .28, .22, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.4, .38, .32, 1); sc.world = w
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
