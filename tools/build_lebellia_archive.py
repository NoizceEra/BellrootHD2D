"""Lebellia Archive kit: Chapter III III-06 Luma ledger-leaf set dressing
for the Lebellia archive (capital, 12 wards; owls run Lebellia). The
Missing Ledger leaf is shown only as a plain sealed blank leaf in a case
-- no readable survey content, and no open mystery (Bell maker/crack,
energy source, XII, Listener, wall builder, Chorling origins) is answered
visually. Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_lebellia_archive.py -- [--sheet /abs/sheet.png]
Writes art/models/lebellia_archive/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE
vertex-colour material. Cozy storybook archive palette: warm stone, slate,
brass, cream parchment, teal, lantern amber. Blank pages, tags and plaques
only -- NO numerals, text or labels. Chorling perch is open, never caged.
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
random.seed(1808)
PAL = dict(stone='b8b0a0', stone2='9a9484', slate='5a6b7a', slate2='7a8b9a',
           brass='b08a4c', gold='f2c14e', cream='fff3d0', parchment='f2e2b8',
           paper='fff8e6', wood='8a6238', darkwood='5c4028', teal='2e7a7a',
           teal2='4aa8a0', red='b84a3c', amber='ffb84e', amber2='ffe6a8',
           moss='5c9a4c', moss2='9ad67a', ink='3a3f4a', wax='c0392b',
           cushion='7a5a8a', cushion2='a87ab8', rope='c8a878', iron='4a4f58')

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

# ---------------- shared civic helpers ----------------
def plinth(w=2.0, d=1.3, c='stone', c2='stone2'):
    B((0, 0, .05), (w, d, .1), c)
    B((0, 0, .12), (w-.18, d-.18, .05), c2)

def table(x=0, y=0, w=1.9, d=.85, h=.82, top='wood', leg='darkwood'):
    B((x, y, h), (w, d, .09), top)
    B((x, y, h-.09), (w-.15, d-.15, .08), leg)          # apron
    for sx in (-1, 1):
        for sy in (-1, 1):
            B((x+sx*(w/2-.12), y+sy*(d/2-.12), h/2-.03), (.11, .11, h-.06), leg)
            B((x+sx*(w/2-.12), y+sy*(d/2-.12), .04), (.17, .17, .08), leg)
    B((x, y+d/2-.12, .28), (w-.24, .06, .07), leg)       # stretcher

def paper_stack(x, y, z, n=5, w=.52, d=.38, rotz=0.0):
    for i in range(n):
        B((x+random.uniform(-.015, .015), y+random.uniform(-.012, .012), z+i*.022),
          (w, d, .018), 'paper' if i % 2 == 0 else 'parchment', (0, 0, rotz+random.uniform(-.06, .06)))
    # top blank petition, slightly askew, with a folded corner block
    B((x, y, z+n*.022+.012), (w*.96, d*.96, .014), 'paper', (0, 0, rotz+.14))
    B((x+w*.36, y-d*.36, z+n*.022+.03), (.12, .1, .012), 'parchment', (.5, 0, rotz+.14))

def scroll(x, y, z, length=.62, r=.055, c='parchment', rotz=0.0):
    # horizontal scroll lying along X (rotated by rotz in plan)
    dx, dy = math.cos(rotz), math.sin(rotz)
    L((x-dx*length/2, y-dy*length/2, z), (x+dx*length/2, y+dy*length/2, z), r, r, c, 8)
    for s in (-1, 1):
        S((x+s*dx*length/2, y+s*dy*length/2, z), (r*.85,)*3, 'wood', 0)
    ring((x, y, z), r+.012, .016, 'red', rot=(0, math.pi/2, rotz), maj=8, mnr=3)

def lantern(x, y, z, s=1.0):
    C((x, y, z+.3*s), .2*s, .09*s, .17*s, 'iron', 8)
    S((x, y, z+.3*s), (.06*s,)*3, 'brass', 0)
    S((x, y, z), (.17*s, .15*s, .2*s), 'amber', 1)
    S((x, y, z), (.1*s, .09*s, .13*s), 'amber2', 0)
    C((x, y, z-.27*s), .15*s, .11*s, .1*s, 'iron', 8)
    for sx in (-1, 1):
        L((x+sx*.16*s, y, z-.24*s), (x+sx*.16*s, y, z+.24*s), .018*s, .018*s, 'brass', 4)
        L((x, y+sx*.14*s, z-.24*s), (x, y+sx*.14*s, z+.24*s), .018*s, .018*s, 'brass', 4)

def small_bell(x, y, z, s=1.0):
    S((x, y, z), (.17*s, .15*s, .2*s), 'gold', 1)
    C((x, y, z-.17*s), .2*s, .13*s, .13*s, 'gold', 10)
    ring((x, y, z-.23*s), .18*s, .028*s, 'brass', maj=10, mnr=3)
    S((x, y, z-.29*s), (.055*s,)*3, 'darkwood', 0)
    L((x, y, z+.18*s), (x, y, z+.3*s), .03*s, .024*s, 'darkwood', 5)
    S((x, y, z+.33*s), (.05*s,)*3, 'darkwood', 0)

def bench(x=0, y=0, w=2.3, seat='wood', frame='darkwood', cushion=None, back=True, z0=0.0):
    B((x, y, .5+z0), (w, .52, .1), seat)
    if cushion:
        for i in range(3):
            B((x-w/3+i*w/3, y-.02, .58+z0), (w/3-.1, .44, .07), cushion if i % 2 == 0 else 'cushion2')
    for sx in (-1, 1):
        B((x+sx*(w/2-.14), y-.16, .25+z0), (.12, .12, .5), frame)
        B((x+sx*(w/2-.14), y+.18, .25+z0), (.12, .12, .5), frame)
        B((x+sx*(w/2-.14), y, .05+z0), (.2, .6, .1), frame)
        if back:
            B((x+sx*(w/2-.14), y+.24, .85+z0), (.11, .1, .85), frame)
            S((x+sx*(w/2-.14), y+.24, 1.32+z0), (.08,)*3, 'brass', 0)
    if back:
        B((x, y+.24, 1.18+z0), (w, .09, .2), seat)
        B((x, y+.24, .84+z0), (w-.1, .07, .14), frame)
        for i in range(5):
            B((x-w/2+.35+i*(w-.7)/4, y+.24, 1.0+z0), (.07, .06, .34), frame)

def mug(x, y, z, c):
    C((x, y, z+.09), .085, .07, .18, c, 9)
    C((x, y, z+.185), .07, .07, .015, 'cream', 9)
    ring((x+.1, y, z+.09), .055, .016, c, rot=(0, math.pi/2, 0), maj=8, mnr=3)

def banner(x, y, z, w=.5, h=.85, c='teal'):
    L((x-w/2-.06, y, z), (x+w/2+.06, y, z), .028, .028, 'darkwood', 5)
    B((x, y, z-h/2-.03), (w, .035, h), c)
    B((x, y-.025, z-h/2-.03), (w*.62, .02, h*.66), 'teal2' if c == 'teal' else 'amber2')
    # blank brass disc emblem (no symbol/text)
    C((x, y-.05, z-h/2-.03), .11, .11, .03, 'brass', 10, (math.pi/2, 0, 0))
    for sx in (-1, 1):
        S((x+sx*(w/2+.06), y, z), (.045,)*3, 'brass', 0)


# ---------------- Lebellia Archive kit ----------------
BOOK = ['teal', 'red', 'cushion', 'moss', 'slate2', 'brass', 'amber', 'teal2']

def book_row(x0, y, z, n, seed=0, h=.42, bands=True):
    x = x0
    for i in range(n):
        w = .075 + ((i + seed) % 3) * .018
        hh = h * (0.88 + ((i * 7 + seed) % 4) * .07)
        if (i + seed) % 9 == 5:  # leaning book
            B((x + w/2, y, z + hh/2), (w, .26, hh), BOOK[(i + seed) % 8], (0, math.radians(13), 0))
        else:
            B((x + w/2, y, z + hh/2), (w, .26, hh), BOOK[(i + seed) % 8])
            if bands:
                B((x + w/2, y - .135, z + hh * .78), (w * .7, .015, .045), 'cream')  # blank spine band
        x += w + .012
    return x

def archive_ledger_shelf():
    plinth(2.5, 1.0)
    for sx in (-1, 1):
        B((sx * 1.08, .14, 1.25), (.15, .5, 2.5), 'darkwood')
        S((sx * 1.08, .14, 2.56), (.09,) * 3, 'brass', 0)
    B((0, .36, 1.25), (2.3, .07, 2.4), 'slate')               # back
    B((0, .14, 2.52), (2.42, .58, .13), 'wood')               # cornice
    B((-0.6, .14, 2.68), (1.45, .66, .07), 'teal', (0, math.radians(-20), 0))
    B((0.6, .14, 2.68), (1.45, .66, .07), 'teal2', (0, math.radians(20), 0))
    L((-1.2, .14, 2.86), (1.2, .14, 2.86), .04, .04, 'brass', 6)
    for shelf in range(4):
        z = .28 + shelf * .56
        B((0, .12, z), (2.05, .46, .07), 'wood')
        if shelf == 1:
            book_row(-.95, .12, z + .04, 7, seed=2)
            paper_stack(.55, .1, z + .05, n=4, w=.5, d=.34)   # ledgers lying flat
            B((.55, .1, z + .2), (.54, .38, .07), 'red')
        elif shelf == 3:
            book_row(-.95, .12, z + .04, 6, seed=5, h=.36)
            lantern(.68, .05, z + .3, .72)                    # shelf lantern, chapter light
        else:
            book_row(-.95, .12, z + .04, 11, seed=shelf * 3)
    L((-1.08, -.18, 2.28), (1.08, -.18, 2.28), .032, .032, 'brass', 6)  # ladder rail

def rolling_ladder():
    plinth(1.5, 1.5)
    # leaning rails (top toward +Y shelf, feet toward camera)
    for sx in (-1, 1):
        L((sx * .42, -.52, .14), (sx * .42, .34, 2.5), .055, .05, 'wood', 6)
        L((sx * .42, -.52, .14), (sx * .42, -.62, .14), .04, .04, 'darkwood', 5)
        # wheel at foot + roller hook at top
        ring((sx * .42, -.56, .16), .11, .04, 'darkwood', rot=(0, math.pi/2, 0), maj=10, mnr=3)
        S((sx * .42, -.56, .16), (.055,) * 3, 'brass', 0)
        L((sx * .42, .34, 2.5), (sx * .42, .55, 2.62), .035, .03, 'brass', 5)
        ring((sx * .42, .58, 2.56), .09, .03, 'brass', rot=(0, math.pi/2, 0), maj=9, mnr=3)
    for i in range(7):  # flat treads following the lean
        t = i / 6
        y = -.44 + t * .72; z = .42 + t * 1.86
        B((0, y, z), (.8, .24, .055), 'wood' if i % 2 == 0 else 'darkwood')
        B((0, y - .1, z + .035), (.8, .04, .02), 'brass')
    # a ledger + mug left on a tread, ribbon bookmark
    B((-.18, .02, 1.62), (.4, .3, .09), 'teal', (0, 0, .12))
    B((-.18, .02, 1.675), (.36, .26, .02), 'paper', (0, 0, .12))
    B((-.05, -.16, 1.5), (.05, .02, .28), 'red')
    mug(.26, -.34, .78, 'amber')

def luma_reading_desk_lamp():
    plinth(2.4, 1.6)
    table(0, .12, w=2.05, d=.92, h=.84)
    # open blank ledger on a sloped rest (pages blank -- no survey content)
    B((-.28, .02, .98), (.95, .62, .06), 'darkwood', (math.radians(-16), 0, 0))
    B((-.52, -.02, 1.06), (.44, .56, .03), 'paper', (math.radians(-16), math.radians(7), 0))
    B((-.04, -.02, 1.06), (.44, .56, .03), 'cream', (math.radians(-16), math.radians(-7), 0))
    B((-.28, -.3, .94), (.95, .06, .1), 'brass')              # rest lip
    B((-.28, -.06, .9), (.05, .5, .02), 'red', (math.radians(-16), 0, 0))  # ribbon
    # brass reading lamp with amber shade, arched arm
    C((.72, .3, .93), .17, .13, .09, 'brass', 10)
    L((.72, .3, .97), (.72, .3, 1.55), .032, .028, 'brass', 6)
    L((.72, .3, 1.55), (.38, .02, 1.78), .028, .024, 'brass', 6)
    S((.72, .3, 1.55), (.055,) * 3, 'gold', 0)
    C((.34, -.02, 1.7), .24, .1, .24, 'teal', 10, (math.radians(28), 0, 0))
    S((.3, -.1, 1.6), (.11, .1, .12), 'amber2', 1)
    # ink pot, quill, stacked ledgers, mug
    C((.62, -.24, .94), .075, .06, .12, 'ink', 8)
    L((.62, -.24, .98), (.84, -.14, 1.28), .012, .006, 'paper', 4)
    S((.88, -.12, 1.34), (.05, .02, .14), 'paper', 0)
    B((.78, .34, .93), (.42, .32, .1), 'cushion')
    B((.78, .34, 1.03), (.38, .28, .09), 'moss', (0, 0, .1))
    mug(-.88, -.26, .89, 'red')
    # cushioned chair tucked in front
    B((-.28, -.72, .52), (.62, .55, .1), 'wood')
    B((-.28, -.72, .6), (.54, .46, .07), 'cushion')
    for sx in (-1, 1):
        B((-.28 + sx * .26, -.92, .26), (.09, .09, .52), 'darkwood')
        B((-.28 + sx * .26, -.52, .26), (.09, .09, .52), 'darkwood')
        B((-.28 + sx * .26, -1.0, .85), (.09, .09, 1.05), 'darkwood')
    B((-.28, -1.0, 1.28), (.62, .08, .2), 'wood')
    B((-.28, -1.0, .92), (.54, .06, .14), 'darkwood')

def ledger_leaf_display_case():
    plinth(1.7, 1.4)
    B((0, .05, .18), (1.05, .8, .22), 'stone2')
    C((0, .05, .58), .42, .32, .6, 'slate', 8)                # pedestal column
    ring((0, .05, .42), .36, .04, 'brass', maj=12, mnr=3)
    B((0, .05, .94), (1.25, .9, .12), 'darkwood')             # case base
    # sloped sealed case: pale glass-green frame, blank sealed leaf inside.
    # The leaf is plain and unreadable -- no survey content is shown.
    tilt = math.radians(26)  # back edge raised toward +Y
    B((0, .02, 1.22), (1.05, .72, .05), 'cream', (tilt, 0, 0))         # sealed leaf, blank
    B((0, .0, 1.27), (.09, .74, .02), 'red', (tilt, 0, 0))              # seal ribbons over the leaf
    B((0, .0, 1.27), (1.07, .09, .02), 'red', (tilt, 0, 0))
    B((0, -.06, 1.27), (1.12, .1, .025), 'teal2', (tilt, 0, 0))          # glass glint strip only; leaf stays visible
    for sx in (-1, 1):  # brass frame rails over the glass edges
        B((sx * .56, -.02, 1.3), (.07, .82, .07), 'brass', (tilt, 0, 0))
        S((sx * .56, -.36, 1.04), (.06,) * 3, 'gold', 0)
        S((sx * .56, .32, 1.44), (.06,) * 3, 'gold', 0)
    B((0, -.38, 1.02), (1.18, .08, .08), 'brass')
    B((0, .34, 1.44), (1.18, .08, .08), 'brass')
    # blank wax seal + ribbon on the case front (sealed, unopened)
    C((0, -.44, .98), .11, .11, .04, 'wax', 10, (math.pi/2, 0, 0))
    B((-.16, -.44, .9), (.06, .03, .22), 'red', (0, 0, .25))
    B((.16, -.44, .9), (.06, .03, .22), 'red', (0, 0, -.25))
    B((0, -.46, .72), (.5, .03, .16), 'brass')                # blank plaque, no text
    lantern(-.68, -.5, .62, .8)
    L((-.68, -.5, .05), (-.68, -.5, .34), .038, .033, 'darkwood', 6)
    paper_stack(.68, -.52, .15, n=3, w=.44, d=.32)            # catalogue cards, blank

def map_tube_rack():
    plinth(2.1, 1.2)
    for sx in (-1, 1):
        B((sx * .88, .1, .75), (.13, .6, 1.5), 'darkwood')
        S((sx * .88, .1, 1.56), (.085,) * 3, 'brass', 0)
    B((0, .34, .75), (1.85, .07, 1.4), 'slate')
    for z in (.32, .92, 1.42):
        B((0, .08, z), (1.85, .52, .07), 'wood')
    tube_cols = ['teal', 'red', 'cushion', 'moss', 'amber', 'slate2']
    for row, z in enumerate((.36, .96)):
        for i in range(5):
            x = -.68 + i * .34
            if (row * 5 + i) % 6 == 4:
                continue  # one tube out being read
            lean = math.radians(9 if i % 2 == 0 else -7)
            C((x, .02, z + .28), .095, .095, .52, tube_cols[(row + i) % 6], 9, (0, lean, 0))
            C((x - math.sin(lean) * .28, .02, z + .56), .11, .085, .07, 'brass', 9, (0, lean, 0))
            B((x, -.09, z + .3), (.09, .02, .13), 'cream')    # blank tag
    # unrolled blank map sheet on the top shelf, weighted corners
    B((-.25, .02, 1.5), (1.05, .58, .025), 'parchment', (0, 0, .05))
    B((-.25, -.02, 1.52), (.8, .4, .015), 'paper', (0, 0, .05))
    for dx, dy in ((-.68, -.22), (.18, -.22), (-.68, .26), (.18, .26)):
        S((dx, dy, 1.56), (.055,) * 3, 'brass', 0)
    scroll(.66, -.05, 1.52, .5, .05, rotz=.2)
    # the missing tube leaning at the side, map half out (blank)
    C((1.0, -.38, .42), .1, .1, .8, 'teal', 9, (math.radians(14), 0, math.radians(-10)))
    C((1.08, -.48, .86), .07, .07, .3, 'parchment', 8, (math.radians(14), 0, math.radians(-10)))

def ink_quill_side_table():
    plinth(1.4, 1.3)
    C((0, 0, .8), .52, .47, .08, 'wood', 12)                  # round top
    ring((0, 0, .76), .5, .03, 'brass', maj=14, mnr=3)
    C((0, 0, .42), .09, .13, .68, 'darkwood', 8)
    C((0, 0, .08), .34, .27, .14, 'stone2', 10)
    for i in range(3):
        a = i * math.tau / 3 + .4
        L((0, 0, .3), (.4 * math.cos(a), .4 * math.sin(a), .04), .035, .03, 'darkwood', 5)
    # ink pots in a brass tray, quills in a jar
    C((-.2, -.14, .87), .3, .24, .05, 'brass', 11)
    for dx, dy, c in ((-.32, -.22, 'ink'), (-.1, -.26, 'teal'), (-.2, -.02, 'red')):
        C((dx, dy, .95), .07, .058, .11, c, 8)
        C((dx, dy, 1.01), .055, .055, .018, 'cream', 8)
    C((.3, .18, .97), .11, .09, .24, 'slate2', 9)             # quill jar
    for i, a in enumerate((-.5, -.15, .25, .6)):
        tip = (.3 + .3 * math.sin(a), .18 - .08 * i, 1.55 + .06 * math.cos(a * 3))
        L((.3, .18, 1.05), tip, .013, .006, 'paper', 4)
        S((tip[0], tip[1], tip[2] + .08), (.055, .02, .16), 'paper' if i % 2 == 0 else 'cream', 0)
    paper_stack(.18, -.3, .85, n=4, w=.42, d=.3, rotz=-.15)   # blank leaves
    # sand shaker + pen rest + wax stick
    C((-.42, .24, .93), .065, .055, .16, 'brass', 8)
    S((-.42, .24, 1.04), (.05,) * 3, 'gold', 0)
    L((.02, .38, .88), (.34, .3, .88), .02, .016, 'darkwood', 5)
    L((-.05, .34, .87), (.22, .28, .87), .028, .028, 'wax', 6)
    # lower shelf with a ledger
    C((0, 0, .3), .36, .33, .05, 'wood', 11)
    B((.05, 0, .38), (.44, .32, .1), 'moss', (0, 0, .2))

def archive_step_stool():
    plinth(1.6, 1.4)
    # three broad steps rising to +Y, carpet runners
    for i in range(3):
        z = .22 + i * .3; y = -.42 + i * .34
        B((0, y, z / 2 + .06), (1.15, .42, z), 'wood' if i % 2 == 0 else 'darkwood')
        B((0, y - .05, z + .09), (1.0, .3, .035), 'red' if i % 2 == 0 else 'teal')
        B((0, y - .21, z - .04), (1.15, .04, .07), 'brass')   # nosing strip
    for sx in (-1, 1):  # side cheeks + hand rail
        B((sx * .62, .05, .5), (.09, 1.15, .95), 'darkwood')
        L((sx * .62, -.55, .78), (sx * .62, .48, 1.34), .04, .036, 'wood', 6)
        S((sx * .62, -.55, .81), (.07,) * 3, 'brass', 0)
        S((sx * .62, .48, 1.37), (.07,) * 3, 'brass', 0)
        L((sx * .62, -.5, .12), (sx * .62, -.55, .78), .035, .032, 'darkwood', 5)
        L((sx * .62, .42, 1.0), (sx * .62, .48, 1.34), .035, .032, 'darkwood', 5)
    # ledger + spectacles-ish brass rings left on the top step
    B((-.22, .34, 1.0), (.46, .34, .1), 'cushion', (0, 0, -.1))
    B((-.22, .34, 1.06), (.42, .3, .025), 'paper', (0, 0, -.1))
    ring((.3, .22, 1.0), .075, .014, 'brass', rot=(math.pi/2, 0, 0), maj=10, mnr=3)
    ring((.47, .22, 1.0), .075, .014, 'brass', rot=(math.pi/2, 0, 0), maj=10, mnr=3)
    L((.37, .22, 1.0), (.4, .22, 1.0), .012, .012, 'brass', 4)
    mug(.42, -.52, .42, 'teal')

def ward_record_pigeonholes():
    plinth(2.4, 1.1)
    for sx in (-1, 1):
        B((sx * 1.02, .14, 1.1), (.14, .52, 2.2), 'darkwood')
        S((sx * 1.02, .14, 2.26), (.09,) * 3, 'brass', 0)
    B((0, .36, 1.1), (2.15, .07, 2.1), 'slate')
    B((0, .14, 2.24), (2.3, .58, .12), 'wood')
    # 12 ward cubbies (3 rows x 4): rolled records, letter bundles, blank tags.
    # Cubbies are unlabelled -- no ward names or numerals anywhere.
    for r in range(3):
        z0 = .34 + r * .62
        B((0, .12, z0), (2.0, .48, .07), 'wood')
        for cix in range(4):
            x = -.75 + cix * .5
            if cix:
                B((x - .25, .12, z0 + .31), (.06, .44, .56), 'darkwood')
            kind = (r * 4 + cix) % 3
            if kind == 0:  # scroll ends facing camera
                for dx, dz in ((-.11, .18), (.11, .18), (0, .38)):
                    L((x + dx, -.02, z0 + dz), (x + dx, .3, z0 + dz), .075, .075, 'parchment', 6)
                    C((x + dx, -.04, z0 + dz), .05, .05, .03, BOOK[(r + cix) % 8], 6, (math.pi/2, 0, 0))
            elif kind == 1:  # tied letter bundle
                B((x, .1, z0 + .2), (.36, .3, .3), 'paper')
                B((x, .1, z0 + .2), (.38, .32, .05), 'red')
                B((x, -.07, z0 + .2), (.06, .02, .32), 'red')
            else:  # upright ward ledgers
                book_row(x - .16, .12, z0 + .04, 3, seed=r + cix, h=.4, bands=False)
            B((x, -.13, z0 + .5), (.16, .02, .09), 'cream')    # blank cubby tag
    B((0, .12, 2.16), (2.0, .48, .07), 'wood')
    # sorting tray + a bundle waiting below
    B((-.55, -.52, .2), (.85, .45, .07), 'wood')
    for sx in (-1, 1):
        B((-.55 + sx * .4, -.52, .3), (.06, .45, .24), 'darkwood')
    paper_stack(-.55, -.52, .26, n=3, w=.55, d=.34)
    scroll(.55, -.55, .2, .6, .055, rotz=.3)
    L((.88, -.5, .05), (.88, -.5, .55), .036, .032, 'darkwood', 6)
    C((.88, -.5, .78), .16, .08, .14, 'iron', 8)
    S((.88, -.5, .62), (.13, .12, .15), 'amber', 0)
    C((.88, -.5, .48), .12, .09, .08, 'iron', 8)

def reading_bench_cushions():
    plinth(2.8, 1.5)
    bench(0, .15, w=2.5, cushion='cushion')
    # folded blanket over one end, open blank book + mug on the seat
    B((-1.05, .05, .72), (.55, .62, .09), 'teal')
    B((-1.05, -.24, .5), (.55, .05, .42), 'teal2')
    B((-1.05, .05, .78), (.48, .54, .04), 'amber')
    B((.28, -.02, .66), (.3, .42, .03), 'paper', (0, math.radians(6), .15))
    B((.58, -.02, .66), (.3, .42, .03), 'cream', (0, math.radians(-6), .15))
    B((.43, -.02, .63), (.64, .46, .03), 'red', (0, 0, .15))
    mug(.95, -.05, .62, 'moss')
    # floor cushions + low book stack in front
    for x, c in ((-.75, 'teal'), (.05, 'amber')):
        B((x, -.72, .16), (.72, .6, .2), c, (0, 0, .08))
        B((x, -.72, .28), (.6, .48, .06), 'cream' if c == 'teal' else 'teal2', (0, 0, .08))
        S((x, -.72, .33), (.06,) * 3, 'brass', 0)
    B((.85, -.7, .14), (.5, .38, .1), 'slate2')
    B((.85, -.7, .24), (.46, .34, .09), 'cushion', (0, 0, .12))
    B((.85, -.7, .33), (.42, .3, .08), 'moss', (0, 0, -.08))
    # potted plant at the end
    C((1.32, .35, .24), .19, .13, .3, 'red', 9)
    for i in range(5):
        a = i * 1.35
        L((1.32, .35, .38), (1.32 + .24 * math.cos(a), .35 + .24 * math.sin(a), .68 + .08 * math.sin(a * 2)), .02, .01, 'moss', 4)
        S((1.32 + .28 * math.cos(a), .35 + .28 * math.sin(a), .72 + .08 * math.sin(a * 2)), (.1, .08, .12), 'moss2', 0)

def brass_archive_core_stand():
    plinth(1.6, 1.6)
    C((0, 0, .16), .48, .38, .22, 'stone2', 10)
    C((0, 0, .62), .16, .11, .72, 'slate', 8)
    ring((0, 0, .4), .2, .035, 'brass', maj=12, mnr=3)
    ring((0, 0, .9), .15, .03, 'brass', maj=12, mnr=3)
    for i in range(3):  # tripod feet
        a = i * math.tau / 3 + .5
        L((0, 0, .45), (.55 * math.cos(a), .55 * math.sin(a), .05), .04, .032, 'brass', 5)
        S((.57 * math.cos(a), .57 * math.sin(a), .07), (.065,) * 3, 'gold', 0)
    # plain open cradle: three curved arms + a plain brass ring, holding a
    # plain unmarked core sphere. Nothing about it answers any mystery.
    for i in range(3):
        a = i * math.tau / 3 + .5
        L((0, 0, .95), (.42 * math.cos(a), .42 * math.sin(a), 1.3), .035, .03, 'brass', 5)
        L((.42 * math.cos(a), .42 * math.sin(a), 1.3), (.3 * math.cos(a), .3 * math.sin(a), 1.62), .03, .026, 'brass', 5)
        S((.3 * math.cos(a), .3 * math.sin(a), 1.64), (.055,) * 3, 'gold', 0)
    ring((0, 0, 1.32), .44, .04, 'brass', maj=16, mnr=3)
    ring((0, 0, 1.32), .44, .028, 'gold', rot=(math.pi/2, 0, .5), maj=16, mnr=3)
    S((0, 0, 1.42), (.34, .32, .34), 'amber2', 1)             # plain warm core, unmarked
    S((0, 0, 1.42), (.22, .2, .22), 'amber', 1)
    # small blank plaque + catalogue cards at the base
    B((0, -.5, .3), (.52, .04, .2), 'brass', (math.radians(-18), 0, 0))
    paper_stack(.58, -.55, .15, n=3, w=.4, d=.3, rotz=.2)
    lantern(-.62, -.52, .6, .78)
    L((-.62, -.52, .05), (-.62, -.52, .32), .036, .032, 'darkwood', 6)

def quiet_reading_lantern_stand():
    plinth(1.5, 1.5)
    C((0, 0, .13), .4, .32, .18, 'stone2', 10)
    C((0, 0, .95), .065, .05, 1.55, 'darkwood', 8)
    ring((0, 0, .5), .105, .028, 'brass', maj=10, mnr=3)
    ring((0, 0, 1.35), .085, .024, 'brass', maj=10, mnr=3)
    for i in range(3):
        a = i * math.tau / 3 + .9
        L((0, 0, .4), (.46 * math.cos(a), .46 * math.sin(a), .04), .038, .03, 'darkwood', 5)
        S((.48 * math.cos(a), .48 * math.sin(a), .06), (.058,) * 3, 'brass', 0)
    # single shaded reading lantern on a curved arm (quiet light)
    L((0, 0, 1.68), (.18, -.3, 1.92), .032, .027, 'darkwood', 5)
    L((.18, -.3, 1.92), (.34, -.52, 1.98), .027, .023, 'darkwood', 5)
    L((.34, -.52, 1.98), (.34, -.52, 1.84), .014, .014, 'iron', 4)
    C((.34, -.52, 1.76), .3, .12, .26, 'teal', 10)            # shade
    S((.34, -.52, 1.6), (.15, .14, .16), 'amber', 1)
    S((.34, -.52, 1.6), (.09, .085, .11), 'amber2', 0)
    ring((.34, -.52, 1.5), .17, .025, 'brass', maj=12, mnr=3)
    # counterweight bell + book rest shelf on the post
    L((0, 0, 1.68), (-.3, .22, 1.86), .028, .024, 'darkwood', 5)
    small_bell(-.34, .26, 1.66, .8)
    B((.3, .28, .92), (.62, .42, .06), 'wood', (0, 0, -.35))
    B((.3, .28, 1.0), (.44, .32, .09), 'red', (0, 0, -.25))
    B((.3, .28, 1.06), (.4, .28, .02), 'paper', (0, 0, -.25))
    mug(-.42, -.48, .15, 'cushion')

def chorling_perch_archive_window():
    plinth(2.3, 1.4)
    # archive window frame behind: stone posts, arched teal lintel, warm panes,
    # curtains tied back. The perch is OPEN in front -- never caged, no bars.
    for sx in (-1, 1):
        B((sx * .85, .42, 1.2), (.2, .22, 2.4), 'stone')
        B((sx * .85, .42, .15), (.38, .44, .3), 'stone2')
        S((sx * .85, .42, 2.48), (.11,) * 3, 'brass', 0)
    B((0, .42, 2.42), (1.95, .26, .22), 'darkwood')
    B((0, .42, 2.62), (1.6, .2, .16), 'teal')
    B((0, .48, 1.35), (1.55, .08, 1.95), 'amber2')            # warm lit window
    B((0, .42, 1.35), (.09, .1, 1.95), 'darkwood')            # mullions (window frame, not cage)
    B((0, .42, 1.35), (1.55, .1, .09), 'darkwood')
    B((0, .36, .38), (1.9, .3, .14), 'wood')                  # sill
    for sx in (-1, 1):  # tied-back curtains
        B((sx * .68, .34, 1.85), (.3, .1, 1.0), 'cushion')
        B((sx * .6, .32, 1.2), (.2, .09, .55), 'cushion2')
        ring((sx * .64, .3, 1.42), .09, .022, 'gold', rot=(math.pi/2, 0, 0), maj=9, mnr=3)
    # books + plant on the sill
    book_row(-.72, .34, .46, 4, seed=1, h=.34)
    C((.62, .34, .56), .13, .09, .2, 'red', 8)
    S((.62, .34, .82), (.17, .14, .18), 'moss2', 0)
    # OPEN perch: branch on a post + swing + nest cushion + dishes
    L((-.6, -.32, .05), (-.6, -.32, 1.3), .055, .045, 'darkwood', 7)
    C((-.6, -.32, .07), .23, .18, .14, 'stone2', 9)
    L((-.95, -.32, 1.34), (.6, -.32, 1.48), .055, .04, 'wood', 6)
    L((-.72, -.32, 1.4), (-.9, -.48, 1.64), .028, .018, 'wood', 5)
    for x, y, z, c in ((-.92, -.5, 1.7, 'moss2'), (-.74, -.42, 1.6, 'moss'), (-.18, -.4, 1.54, 'moss2'), (.42, -.4, 1.58, 'moss')):
        S((x, y, z), (.13, .1, .12), c, 0)
    for sx in (-1, 1):  # open swing perch
        L((.3 + sx * .22, -.32, 1.44), (.3 + sx * .22, -.32, .94), .014, .014, 'rope', 4)
    L((.04, -.32, .92), (.56, -.32, .92), .035, .03, 'wood', 6)
    S((.3, -.32, 1.01), (.2, .15, .09), 'cushion2', 0)
    C((.62, -.58, .18), .24, .14, .16, 'teal', 10)           # dewberry dish
    for i in range(5):
        a = i * 1.4
        S((.62 + .1 * math.cos(a), -.58 + .1 * math.sin(a), .3), (.055,) * 3, 'cushion', 0)
    S((.62, -.58, .34), (.06,) * 3, 'cushion2', 0)
    C((-.12, -.64, .16), .2, .12, .14, 'slate2', 10)          # water dish
    C((-.12, -.64, .24), .16, .16, .02, 'teal2', 10)
    lantern(.92, -.34, .8, .85)
    L((.92, -.34, .05), (.92, -.34, .52), .038, .033, 'darkwood', 6)

PROPS = [('archive_ledger_shelf', archive_ledger_shelf, 'Tall archive ledger shelf with coloured ledger spines (blank bands), flat ledgers, shelf lantern and ladder rail'),
         ('rolling_ladder', rolling_ladder, 'Rolling archive ladder with treads, brass wheels and top rollers, ledger left on a tread'),
         ('luma_reading_desk_lamp', luma_reading_desk_lamp, "Luma's reading desk: open blank ledger on a sloped rest, brass lamp, ink pot and cushioned chair"),
         ('ledger_leaf_display_case', ledger_leaf_display_case, 'Sealed ledger-leaf display case on a pedestal: plain blank leaf under a tinted cover, wax seal and blank plaque (no readable content)'),
         ('map_tube_rack', map_tube_rack, 'Map tube rack with coloured tubes and blank tags, blank map sheet weighted on top'),
         ('ink_quill_side_table', ink_quill_side_table, 'Round ink-and-quill side table with ink pots, quill jar, blank leaves and a ledger below'),
         ('archive_step_stool', archive_step_stool, 'Three-step archive stool with carpet runners, hand rails, ledger and brass spectacles'),
         ('ward_record_pigeonholes', ward_record_pigeonholes, 'Ward record pigeonholes: 12 unlabelled cubbies with scrolls, letter bundles and ward ledgers'),
         ('reading_bench_cushions', reading_bench_cushions, 'Reading bench with cushions, folded blanket, open blank book, floor cushions and book stack'),
         ('brass_archive_core_stand', brass_archive_core_stand, 'Plain brass archive core stand: open cradle ring holding a plain unmarked warm core, blank plaque'),
         ('quiet_reading_lantern_stand', quiet_reading_lantern_stand, 'Quiet reading lantern stand with teal shade, counterweight hand bell and book rest'),
         ('chorling_perch_archive_window', chorling_perch_archive_window, 'Open Chorling perch (branch, swing, dewberry dish) by the warm archive window, never caged')]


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
kit, mat = 'lebellia_archive', 'LebelliaArchiveVertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_lebellia_archive.py',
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
    sc.render.engine = 'CYCLES'; sc.cycles.samples = 8; sc.cycles.device = 'CPU'  # low-sample sheet; Workbench needs libEGL (absent)
    sc.render.resolution_x = 1900; sc.render.resolution_y = 1425
    sc.render.filepath = str(sheet_path); bpy.ops.render.render(write_still=True)
    print('SHEET', sheet_path, flush=True)
