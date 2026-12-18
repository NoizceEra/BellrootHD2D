"""Lebellia Charter kit: Chapter III civic/calendar set dressing for Talla's
one-calendar petition + council hearing in Lebellia (capital, 12 wards;
owls run Lebellia, rat tunnels carry all news). Procedural low-poly GLBs,
primitives only.

Run: blender --background --factory-startup --python tools/build_lebellia_charter.py -- [--sheet /abs/sheet.png]
Writes art/models/lebellia_charter/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE
vertex-colour material. Cozy storybook civic palette: warm stone, slate,
brass, cream parchment, teal banners, lantern amber. Blank petitions,
notices, seals and calendar pegs only -- NO numerals, text or labels, and
no open mystery (Bell maker/crack, energy source, XII, Listener, wall
builder, Chorling origins) is answered visually. Chorling perch is open,
never caged.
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
random.seed(1218)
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

# ---------------- Lebellia Charter kit ----------------
def petition_desk():
    plinth(2.4, 1.5)
    table(0, .05, w=2.1, d=.95, h=.84)
    paper_stack(-.55, -.05, .9, n=6)
    paper_stack(.18, .12, .9, n=4, w=.44, d=.34, rotz=.2)
    scroll(.68, -.18, .95, .58, .05)
    # ink pot + quill
    C((.62, .22, .94), .075, .06, .12, 'ink', 8)
    L((.62, .22, .98), (.82, .3, 1.3), .012, .006, 'paper', 4)
    S((.86, .32, 1.36), (.05, .02, .14), 'paper', 0)
    # petition drop slot box at front, blank brass plate
    B((-1.0, -.42, .42), (.42, .34, .72), 'slate')
    B((-1.0, -.6, .68), (.3, .03, .05), 'ink')
    B((-1.0, -.6, .45), (.24, .03, .16), 'brass')
    C((-1.0, -.42, .82), .24, .16, .1, 'slate2', 4, (0, 0, math.pi/4))
    banner(0, .58, 2.05, w=.62, h=.8)
    for sx in (-1, 1):
        L((sx*.78, .58, .1), (sx*.78, .58, 2.05), .04, .035, 'darkwood', 6)
    # stool tucked in front
    C((.35, -.72, .52), .3, .27, .09, 'wood', 10)
    for a in (.6, 2.5, 4.4):
        L((.35+.2*math.cos(a), -.72+.2*math.sin(a), .5), (.35+.27*math.cos(a), -.72+.27*math.sin(a), .02), .035, .03, 'darkwood', 5)

def one_calendar_wall_board():
    plinth(2.5, 1.0)
    for sx in (-1, 1):
        B((sx*1.05, .18, 1.15), (.16, .18, 2.3), 'darkwood')
        B((sx*1.05, .18, .12), (.3, .5, .24), 'stone2')
        S((sx*1.05, .18, 2.38), (.11,)*3, 'brass', 0)
        L((sx*1.05, .18, .5), (sx*.72, -.32, .05), .04, .035, 'darkwood', 5)  # braces
    B((0, .18, 1.62), (2.3, .12, 1.55), 'slate')            # board
    B((0, .1, 1.62), (2.08, .05, 1.33), 'cream')            # blank face
    B((0, .16, 2.48), (2.5, .22, .16), 'darkwood')          # header beam
    B((0, .16, .78), (2.5, .2, .14), 'darkwood')
    # grid of blank pegs (coloured day-pegs, no numerals/labels) + a few
    # pegs moved to the lower rail -- the one-calendar argument in miniature
    cols, rows = 6, 3
    peg_cols = ['teal', 'amber', 'red', 'moss', 'brass']
    for r in range(rows):
        for cix in range(cols):
            x = -.8 + cix*.32; z = 2.08 - r*.4
            B((x, .03, z), (.07, .03, .07), 'ink')  # hole
            if (r*cols+cix) % 5 != 3:
                L((x, .05, z), (x, -.14, z), .034, .03, peg_cols[(r+cix) % 5], 5)
                B((x, -.17, z), (.085, .06, .085), peg_cols[(r+cix) % 5])
    for i in range(4):  # spare pegs in the tray
        L((-.6+i*.4, -.08, .88), (-.6+i*.4, -.3, .88), .03, .026, peg_cols[i], 6)
        S((-.6+i*.4, -.33, .88), (.048,)*3, peg_cols[i], 0)
    B((0, -.16, .82), (1.7, .3, .05), 'wood')               # peg tray
    small_bell(0, .05, 2.72, .8)                            # civic bell on header

def council_hearing_bench_row():
    plinth(3.1, 1.5)
    bench(0, -.28, w=2.9, cushion='cushion')
    # raised second row behind
    B((0, .48, .24), (3.0, .62, .48), 'stone')
    bench(0, .5, w=2.9, cushion='teal', z0=.48)
    # shift second bench up onto the riser visually via taller legs is
    # faked by the riser block; add end caps + a centre aisle marker lantern
    for sx in (-1, 1):
        B((sx*1.52, .1, .45), (.14, 1.25, .9), 'slate')
        C((sx*1.52, .1, .98), .14, .09, .16, 'brass', 8)
    lantern(0, -.72, .62, .8)
    L((0, -.72, .05), (0, -.72, .38), .04, .035, 'darkwood', 6)
    C((0, -.72, .06), .16, .13, .12, 'stone2', 8)

def speakers_lectern_bell():
    plinth(1.5, 1.4)
    B((0, .1, .16), (.85, .75, .2), 'stone2')
    C((0, .1, .68), .3, .2, .85, 'slate', 8)                # tapered column
    ring((0, .1, .42), .32, .04, 'brass', maj=12, mnr=3)
    ring((0, .1, .95), .24, .035, 'brass', maj=12, mnr=3)
    # sloped reading desk facing -Y (speaker stands behind, +Y side)
    B((0, -.02, 1.28), (1.05, .72, .08), 'wood', (math.radians(-24), 0, 0))
    B((0, -.3, 1.13), (1.05, .07, .12), 'darkwood')         # lip
    B((-.2, -.06, 1.36), (.44, .52, .025), 'paper', (math.radians(-24), 0, .06))   # blank speech pages
    B((.24, -.04, 1.37), (.4, .48, .025), 'parchment', (math.radians(-24), 0, -.05))
    # small bell on a side arm -- called to order, rung by hand
    L((.42, .1, 1.05), (.78, -.1, 1.32), .03, .026, 'darkwood', 5)
    small_bell(.8, -.12, 1.18, .95)
    # water mug + spare scroll on the base step
    mug(-.52, -.42, .26, 'teal')
    scroll(.45, -.48, .32, .55, .05, rotz=.3)
    banner(0, .52, 2.2, w=.55, h=.75, c='red')
    for sx in (-1, 1):
        L((sx*.62, .52, .1), (sx*.62, .52, 2.2), .038, .033, 'darkwood', 6)

def charter_scroll_case_rack():
    plinth(2.3, 1.1)
    for sx in (-1, 1):
        B((sx*.95, .12, 1.05), (.14, .55, 2.1), 'darkwood')
        S((sx*.95, .12, 2.16), (.09,)*3, 'brass', 0)
    B((0, .34, 1.05), (2.0, .08, 2.0), 'slate')             # back panel
    B((0, .12, 2.12), (2.15, .6, .12), 'wood')              # top
    B((-0.55, .12, 2.3), (1.3, .68, .07), 'teal', (0, math.radians(-22), 0))
    B((0.55, .12, 2.3), (1.3, .68, .07), 'teal2', (0, math.radians(22), 0))
    L((-1.1, .12, 2.54), (1.1, .12, 2.54), .04, .04, 'brass', 6)
    case_cols = ['teal', 'red', 'cushion', 'moss', 'slate2', 'brass']
    for shelf in range(3):
        z = .42 + shelf*.58
        B((0, .08, z), (1.95, .52, .07), 'wood')
        for i in range(5):
            x = -.76 + i*.38
            if (shelf*5+i) % 7 == 4:
                continue  # one case out being read
            # upright scroll case: tube + cap + blank brass tag
            C((x, .02, z+.26), .105, .105, .44, case_cols[(shelf+i) % 6], 9)
            C((x, .02, z+.5), .12, .09, .07, 'brass', 9)
            B((x, -.1, z+.3), (.1, .02, .14), 'cream')
    # the missing case, open on a low stand in front, scroll half out
    B((-.55, -.62, .3), (.5, .4, .55), 'stone2')
    C((-.55, -.62, .78), .11, .11, .42, 'teal', 9, (math.radians(18), 0, 0))
    C((-.55, -.7, 1.05), .075, .075, .3, 'parchment', 8, (math.radians(18), 0, 0))
    scroll(.5, -.66, .16, .66, .055, rotz=-.25)

def queue_rope_posts_lantern():
    plinth(3.0, 1.1)
    xs = [-1.25, 0, 1.25]
    for x in xs:
        C((x, .1, .07), .24, .19, .14, 'stone2', 10)
        C((x, .1, .55), .055, .045, .85, 'brass', 8)
        ring((x, .1, .82), .075, .022, 'brass', maj=10, mnr=3)
        S((x, .1, 1.04), (.09,)*3, 'gold', 0)
    # sagging ropes between posts (segmented catenary-ish)
    for a, b in ((-1.25, 0), (0, 1.25)):
        pts = []
        for i in range(7):
            t = i/6
            pts.append((a+(b-a)*t, .1, .95-.34*math.sin(math.pi*t)))
        for i in range(6):
            L(pts[i], pts[i+1], .035, .035, 'teal' if a < 0 else 'red', 6)
        for i in range(1, 6, 2):  # tassel beads
            S((pts[i][0], .1, pts[i][2]-.07), (.04,)*3, 'amber', 0)
    # lantern hanging from the middle post arm
    L((0, .1, 1.0), (0, -.42, 1.28), .03, .026, 'darkwood', 5)
    L((0, -.42, 1.28), (0, -.42, 1.14), .014, .014, 'iron', 4)
    lantern(0, -.42, .82, .9)
    # blank queue tokens in a bowl by the first post
    C((-1.25, -.48, .16), .26, .15, .2, 'wood', 10)
    for i in range(5):
        a = i*1.7
        C((-1.25+.11*math.cos(a), -.48+.11*math.sin(a), .28), .055, .055, .025,
          ['teal', 'amber', 'red', 'moss', 'brass'][i], 8)

def clerks_stamp_table():
    plinth(2.3, 1.4)
    table(0, .05, w=2.0, d=.9, h=.82)
    # row of stamp presses with blank seals
    for i, c in enumerate(('teal', 'red', 'cushion')):
        x = -.68 + i*.5
        B((x, .18, .92), (.34, .3, .09), 'darkwood')
        C((x, .18, 1.06), .11, .13, .16, c, 9)              # blank seal die
        L((x, .18, 1.12), (x, .18, 1.34), .035, .03, 'wood', 6)
        S((x, .18, 1.4), (.075,)*3, c, 0)                  # handle knob
        C((x+.2, -.18, .9), .09, .09, .03, 'wax', 9)        # blank wax seal disc
    # stamped blank petitions fanned in front
    for i in range(3):
        B((-.45+i*.42, -.28, .9+i*.012), (.4, .3, .016), 'paper', (0, 0, -.18+i*.18))
        C((-.45+i*.42+.1, -.34, .925+i*.012), .055, .055, .02, 'wax', 8)
    # wax pot over a tiny warmer + ribbon spool
    C((.78, .22, .94), .11, .09, .14, 'iron', 9)
    C((.78, .22, 1.02), .09, .09, .025, 'wax', 9)
    S((.78, .22, .86), (.05, .05, .07), 'amber', 0)
    C((.82, -.22, .98), .09, .09, .2, 'red', 9)
    C((.82, -.22, 1.1), .12, .12, .03, 'wood', 9)
    C((.82, -.22, .87), .12, .12, .03, 'wood', 9)
    # clerk's stool + hanging blank seal tags
    C((-.3, -.78, .5), .29, .26, .09, 'wood', 10)
    for a in (.4, 2.4, 4.4):
        L((-.3+.19*math.cos(a), -.78+.19*math.sin(a), .48), (-.3+.26*math.cos(a), -.78+.26*math.sin(a), .02), .034, .03, 'darkwood', 5)

def public_notice_board():
    plinth(2.4, 1.1)
    for sx in (-1, 1):
        B((sx*.98, .15, 1.05), (.15, .16, 2.1), 'darkwood')
        B((sx*.98, .15, .1), (.32, .52, .2), 'stone2')
        L((sx*.98, .15, .55), (sx*.66, -.34, .05), .038, .033, 'darkwood', 5)
    B((0, .15, 1.55), (2.15, .1, 1.35), 'wood')             # board
    B((0, .08, 1.55), (1.95, .04, 1.16), 'darkwood')       # inner face
    # little pitched roof
    B((-0.58, .12, 2.36), (1.35, .62, .07), 'teal', (0, math.radians(-24), 0))
    B((0.58, .12, 2.36), (1.35, .62, .07), 'teal2', (0, math.radians(24), 0))
    L((-1.15, .12, 2.52), (1.15, .12, 2.52), .045, .045, 'brass', 6)
    # blank notices pinned at friendly angles, coloured pins, no text
    notices = [(-.68, 1.82, .5, .62, .06), (-.05, 1.9, .44, .52, -.08), (.62, 1.8, .52, .66, .1),
               (-.6, 1.18, .46, .5, -.12), (.08, 1.14, .56, .44, .05), (.7, 1.16, .4, .48, -.06)]
    pin_cols = ['red', 'teal', 'amber', 'moss', 'cushion', 'brass']
    for i, (x, z, w, h, rz) in enumerate(notices):
        B((x, .04, z), (w, .025, h), 'paper' if i % 2 == 0 else 'parchment', (0, 0, rz))
        S((x, .01, z+h/2-.06), (.04,)*3, pin_cols[i], 0)
        B((x, .02, z-h/2+.07), (w*.7, .015, .05), 'teal2' if i % 2 == 0 else 'amber')  # blank footer band
    # one notice fallen on the plinth + a fresh stack to pin
    B((-.7, -.38, .16), (.44, .34, .02), 'paper', (0, 0, .4))
    paper_stack(.72, -.4, .15, n=4, w=.42, d=.32)

def waiting_bench_mugs():
    plinth(2.7, 1.4)
    bench(-.25, .18, w=2.2, cushion='teal')
    # side table with mugs + teapot for petitioners who wait
    C((1.15, -.1, .62), .34, .3, .07, 'wood', 11)
    C((1.15, -.1, .32), .07, .1, .55, 'darkwood', 8)
    C((1.15, -.1, .06), .24, .2, .12, 'stone2', 9)
    mug(1.02, -.24, .66, 'red'); mug(1.3, -.02, .66, 'teal'); mug(1.08, .08, .66, 'amber')
    S((1.32, -.3, .78), (.14, .12, .12), 'slate2', 1)       # teapot
    L((1.42, -.3, .8), (1.56, -.36, .92), .03, .015, 'slate2', 5)
    ring((1.2, -.3, .82), .07, .018, 'slate2', rot=(0, math.pi/2, 0), maj=8, mnr=3)
    C((1.32, -.3, .92), .05, .035, .05, 'brass', 7)
    # satchel + rolled petition left on the bench, hat on the end post
    B((-.95, .12, .72), (.42, .26, .3), 'red')
    B((-.95, -.02, .82), (.44, .04, .18), 'darkwood')
    ring((-.95, .12, .92), .11, .025, 'darkwood', rot=(math.pi/2, 0, 0), maj=9, mnr=3)
    scroll(-.25, .05, .68, .5, .045, rotz=.15)
    C((.86, .42, 1.42), .24, .24, .035, 'moss', 11)         # hat brim
    C((.86, .42, 1.52), .15, .12, .16, 'moss', 10)
    # small potted plant to soften the wait
    C((-1.25, -.45, .22), .17, .12, .26, 'red', 9)
    for i in range(5):
        a = i*1.35
        L((-1.25, -.45, .35), (-1.25+.22*math.cos(a), -.45+.22*math.sin(a), .62+.08*math.sin(a*2)), .02, .01, 'moss', 4)
        S((-1.25+.26*math.cos(a), -.45+.26*math.sin(a), .66+.08*math.sin(a*2)), (.09, .07, .11), 'moss2', 0)

def calendar_keeper_peg_counter():
    plinth(1.9, 1.2)
    table(0, .05, w=1.65, d=.8, h=.78)
    # abacus-like peg counter frame: rods with sliding blank beads (no numerals)
    for sx in (-1, 1):
        B((sx*.68, .12, 1.28), (.09, .09, .95), 'darkwood')
        S((sx*.68, .12, 1.8), (.07,)*3, 'brass', 0)
    B((0, .12, 1.72), (1.45, .08, .1), 'wood')
    B((0, .12, .86), (1.45, .08, .1), 'wood')
    bead_cols = ['teal', 'amber', 'red', 'moss', 'cushion']
    for r in range(4):
        z = 1.56 - r*.2
        L((-.68, .12, z), (.68, .12, z), .016, .016, 'brass', 5)
        n_left = 2 + r  # beads slid to one side: counted, unlabelled
        for i in range(7):
            x = -.55 + i*.13 if i < n_left else .08 + (i-n_left)*.13
            S((x, .12, z), (.055, .045, .07), bead_cols[(r+i) % 5], 0)
    # loose pegs + a blank tally slate leaning at the front
    for i in range(4):
        L((-.55+i*.22, -.32, .86), (-.42+i*.22, -.42, .86), .028, .024, bead_cols[i], 6)
        S((-.4+i*.22, -.43, .86), (.045,)*3, bead_cols[i], 0)
    B((.58, -.3, 1.0), (.42, .04, .52), 'slate', (math.radians(-14), 0, .08))
    B((.58, -.33, 1.0), (.34, .02, .42), 'cream', (math.radians(-14), 0, .08))
    mug(-.68, -.28, .83, 'teal')

def hearing_room_lantern_stand():
    plinth(1.4, 1.4)
    C((0, 0, .14), .42, .34, .2, 'stone2', 10)
    C((0, 0, 1.0), .07, .05, 1.6, 'darkwood', 8)
    ring((0, 0, .55), .11, .03, 'brass', maj=10, mnr=3)
    ring((0, 0, 1.45), .09, .026, 'brass', maj=10, mnr=3)
    for i in range(3):  # tripod feet
        a = i*math.tau/3 + .5
        L((0, 0, .42), (.48*math.cos(a), .48*math.sin(a), .04), .04, .032, 'darkwood', 5)
        S((.5*math.cos(a), .5*math.sin(a), .06), (.06,)*3, 'brass', 0)
    # three arms with lanterns (every chapter ends on a light)
    for i, a in enumerate((-.9, .35, 2.4)):
        tip = (.62*math.cos(a), .62*math.sin(a), 2.02)
        L((0, 0, 1.78), tip, .032, .026, 'darkwood', 5)
        L(tip, (tip[0], tip[1], tip[2]-.14), .014, .014, 'iron', 4)
        lantern(tip[0], tip[1], tip[2]-.48, .92)
    small_bell(0, 0, 2.14, .85)                             # civic bell crowning the stand
    # brazier bowl at the base with warm coals
    C((.52, -.52, .3), .3, .16, .24, 'iron', 10)
    for sx in (-1, 1):
        L((.52+sx*.14, -.52, .2), (.52+sx*.2, -.52, .02), .03, .026, 'iron', 5)
    for i in range(6):
        a = i*1.15
        S((.52+.13*math.cos(a), -.52+.13*math.sin(a), .44), (.07,)*3,
          'amber' if i % 2 == 0 else 'red', 0)
    S((.52, -.52, .56), (.09, .08, .16), 'amber2', 0)       # gentle flame blob

def chorling_perch_council_door():
    plinth(2.0, 1.3)
    # council door frame behind: posts, lintel, half-open teal door
    for sx in (-1, 1):
        B((sx*.72, .42, 1.1), (.18, .2, 2.2), 'stone')
        B((sx*.72, .42, .14), (.34, .4, .28), 'stone2')
        S((sx*.72, .42, 2.28), (.1,)*3, 'brass', 0)
    B((0, .42, 2.24), (1.75, .24, .2), 'darkwood')
    B((0, .42, 2.42), (1.5, .18, .14), 'teal')
    small_bell(0, .3, 2.02, .75)                            # door bell
    # door ajar (rotated on its hinge side), warm light gap behind
    B((-.22, .5, 1.05), (.95, .07, 1.95), 'teal', (0, 0, 0))
    B((.48, .56, 1.05), (.34, .05, 1.95), 'amber2')         # lit interior sliver
    for z in (.55, 1.05, 1.55):
        B((-.22, .45, z), (.85, .04, .1), 'darkwood')
    S((.18, .42, 1.05), (.06,)*3, 'brass', 0)               # knob
    # OPEN perch in front of the door: branch on a post, swing perch,
    # dewberry dish, little nest cushion -- never caged, no bars anywhere
    L((-.55, -.35, .05), (-.55, -.35, 1.25), .055, .045, 'darkwood', 7)
    C((-.55, -.35, .07), .22, .17, .14, 'stone2', 9)
    L((-.98, -.35, 1.3), (.55, -.35, 1.44), .055, .04, 'wood', 6)   # branch
    L((-.7, -.35, 1.36), (-.85, -.5, 1.58), .028, .018, 'wood', 5)
    for x, y, z, c in ((-.88, -.52, 1.64, 'moss2'), (-.72, -.44, 1.56, 'moss'), (-.2, -.42, 1.5, 'moss2')):
        S((x, y, z), (.13, .1, .12), c, 0)
    # swing perch hanging open from the branch
    for sx in (-1, 1):
        L((.28+sx*.22, -.35, 1.4), (.28+sx*.22, -.35, .92), .014, .014, 'rope', 4)
    L((.02, -.35, .9), (.54, -.35, .9), .035, .03, 'wood', 6)
    S((.28, -.35, .99), (.2, .15, .09), 'cushion2', 0)     # nest cushion on swing
    # dewberry dish + water dish on the plinth
    C((.55, -.55, .18), .24, .14, .16, 'teal', 10)
    for i in range(5):
        a = i*1.4
        S((.55+.1*math.cos(a), -.55+.1*math.sin(a), .3), (.055,)*3, 'cushion', 0)
    S((.55, -.55, .34), (.06,)*3, 'cushion2', 0)
    C((-.15, -.62, .16), .2, .12, .14, 'slate2', 10)
    C((-.15, -.62, .24), .16, .16, .02, 'teal2', 10)
    lantern(.82, -.3, .78, .85)
    L((.82, -.3, .05), (.82, -.3, .5), .038, .033, 'darkwood', 6)

PROPS = [('petition_desk', petition_desk, 'Petition desk with stacked blank petitions, scroll, ink pot, drop-slot box and teal banner'),
         ('one_calendar_wall_board', one_calendar_wall_board, 'One-calendar wall board with blank coloured day-pegs (no numerals) and civic bell'),
         ('council_hearing_bench_row', council_hearing_bench_row, 'Two-tier council hearing bench rows with cushions and aisle lantern'),
         ('speakers_lectern_bell', speakers_lectern_bell, "Speaker's lectern with blank speech pages, hand bell on a side arm and red banner"),
         ('charter_scroll_case_rack', charter_scroll_case_rack, 'Charter scroll case rack with coloured cases, one case out being read'),
         ('queue_rope_posts_lantern', queue_rope_posts_lantern, 'Queue rope posts with sagging teal/red ropes, hanging lantern and blank tokens'),
         ('clerks_stamp_table', clerks_stamp_table, "Clerk's stamp table with blank seal presses, wax discs and stamped blank petitions"),
         ('public_notice_board', public_notice_board, 'Public notice board with roof and blank pinned notices (no text)'),
         ('waiting_bench_mugs', waiting_bench_mugs, 'Waiting bench with cushions, side table of mugs and teapot, satchel and hat'),
         ('calendar_keeper_peg_counter', calendar_keeper_peg_counter, "Calendar-keeper's peg counter: bead frame with no numerals, loose pegs, blank slate"),
         ('hearing_room_lantern_stand', hearing_room_lantern_stand, 'Hearing-room lantern stand with three lanterns, civic bell and warm brazier'),
         ('chorling_perch_council_door', chorling_perch_council_door, 'Open Chorling perch (branch, swing, dewberry dish) by the half-open council door, never caged')]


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
kit, mat = 'lebellia_charter', 'LebelliaCharterVertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_lebellia_charter.py',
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
    sc.render.engine = 'CYCLES'; sc.cycles.samples = 16; sc.cycles.device = 'CPU'
    sc.render.resolution_x = 1900; sc.render.resolution_y = 1425
    sc.render.filepath = str(sheet_path); bpy.ops.render.render(write_still=True)
    print('SHEET', sheet_path, flush=True)
