"""Cloudgrove interiors kit batch 2: guild / reeve / netmender rooms
(coordination queue in docs/AGENT_COORDINATION.md). Owl guild charter
and meeting furniture, reeve skyway toll/route/lantern office props,
netmender workshop props, and an OPEN sky Chorling perch (never caged).
Blank charters/ledgers/boards/cards only (no text, numerals, seals with
marks, or settled routes), no mystery answers, cozy, lantern motif.
Run: blender --background --factory-startup --python tools/build_cloudgrove_interiors_b2.py -- [--sheet /abs/sheet.png]
Writes art/models/cloudgrove_interiors_b2/ (+MANIFEST.json). Z up, -Y faces
game camera, pivot base centre, metres, interior scale (<=2.2m tall),
one mesh + ONE vertex-colour material (COLOR_0 only).
Pattern: tools/build_cloudgrove_interiors.py (batch 1).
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
random.seed(1219)
PAL = dict(sky='7fb8e0', skydeep='3a6ea8', lapis='2a4a9a', lapis2='4a6ec9',
           cloud='fdf6ec', cloud2='e8eef8', cream='f5ead2', gold='e8b84e',
           gold2='ffe2a0', amber='ffb84e', feather='8a6a42',
           feather2='c9a86a', darkwood='4a3620', wood='9a7a52',
           silk='2e9a92', silk2='5ec9bc', silkpink='e88ab0',
           violet='7a5ea8', moon='f2e8c9', brass='b08a4c', iron='4a4f58',
           paper='fff8e6', leaf='4a8a5e', leaf2='7ab87a', silver='c9d4dc',
           silver2='e8f0f4', glass='a8d8e8', night='2a3558', russet='c96a3a',
           wax='a83a3a', rope='c8a878', rope2='a8885e', dew='9ad4e8',
           berry='7a4a6a', berry2='9a5a7a', white='fdf6ec')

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

# ---- shared cloudgrove helpers (batch 1 pattern) ----
def lantern(x, y, z, s=1.0, glow='gold2'):
    C((x, y, z+.26*s), .17*s, .08*s, .15*s, 'lapis', 6)
    S((x, y, z), (.15*s, .13*s, .18*s), glow, 0)
    C((x, y, z-.24*s), .13*s, .1*s, .09*s, 'darkwood', 6)
    for sx in (-1, 1):
        L((x+sx*.14*s, y, z-.2*s), (x+sx*.14*s, y, z+.2*s), .016*s, .016*s, 'brass', 4)

def feather(x, y, z, h=.5, c='feather2', lean=0.0):
    L((x, y, z), (x+lean, y, z+h), .014, .008, 'feather', 4)
    S((x+lean*.6, y, z+h*.62), (.055, .018, h*.36), c, 0)

def cushion(x, y, z, c='silk', s=.3):
    S((x, y, z), (s, s*.92, s*.42), c, 0)
    ring((x, y, z), s*.9, .022, 'gold', maj=10, mnr=2)

def stool(x, y, z, c='lapis2'):
    C((x, y, z+.44), .27, .27, .08, 'wood', 9)
    C((x, y, z+.5), .24, .24, .05, c, 9)
    for i in range(3):
        a = i*math.tau/3 + .4
        L((x+.17*math.cos(a), y+.17*math.sin(a), z+.42),
          (x+.22*math.cos(a), y+.22*math.sin(a), z), .032, .028, 'darkwood', 5)

def ink_pot(x, y, z, c='lapis'):
    C((x, y, z+.055), .06, .05, .11, c, 7)
    C((x, y, z+.115), .042, .042, .015, 'night', 7)

def quill(x, y, z, yaw=0.0, c='cloud'):
    # feather quill lying flat: shaft + flattened vane, tip toward -Y rotated by yaw
    dx, dy = math.sin(yaw), -math.cos(yaw)
    L((x, y, z), (x+dx*.34, y+dy*.34, z+.015), .011, .006, 'feather2', 4)
    S((x+dx*.22, y+dy*.22, z+.02), (.05, .16, .018), c, 0).rotation_euler = (0, 0, -yaw)

def open_book(x, y, z, cover='lapis', w=.62, d=.44, yaw=0.0):
    B((x, y, z+.015), (w+.05, d+.04, .03), cover, (0, 0, yaw))
    for sx in (-1, 1):
        px = x + sx*(w/4)*math.cos(yaw); py = y + sx*(w/4)*math.sin(yaw)
        B((px, py, z+.045), (w/2, d, .025), 'paper', (0, sx*.06, yaw))

def scroll_tube(x, y, z, c='silk', r=.055, ln=.46, rot=(0, math.radians(90), 0)):
    C((x, y, z), r, r, ln, 'paper', 6, rot)
    ring((x, y, z), r+.008, .014, c, (0, math.radians(90), 0), maj=7, mnr=2)

# ---- guild room ----
def guild_charter_table():
    # round guild charter table: blank charter scroll, quills, blank wax stamps
    C((0, 0, .07), .62, .5, .14, 'lapis', 12)                   # foot disc
    C((0, 0, .48), .2, .3, .72, 'darkwood', 10)                 # pedestal
    ring((0, 0, .82), .34, .045, 'gold', maj=12, mnr=2)
    C((0, 0, .92), 1.02, 1.02, .09, 'wood', 16)                 # round top
    C((0, 0, .975), .94, .94, .025, 'cloud2', 16)               # pale inlay disc
    ring((0, 0, .99), .94, .02, 'gold', maj=16, mnr=2)
    # blank charter: unrolled sheet + rolled ends, nothing written
    B((-.08, .02, 1.005), (.92, .58, .018), 'paper', (0, 0, .08))
    C((-.56, .06, 1.04), .045, .045, .58, 'cream', 8, (math.radians(90), 0, .08))
    C((.4, -.02, 1.04), .04, .04, .58, 'cream', 8, (math.radians(90), 0, .08))
    ring((-.56, .06, 1.04), .052, .013, 'silk', (0, math.radians(90), 0), maj=8, mnr=2)
    # wax seal stamps (blank faces) + wax discs not yet stamped
    for i, (x, y) in enumerate(((.62, -.42), (.78, -.18))):
        C((x, y, 1.02), .075, .075, .035, 'brass', 9)
        L((x, y, 1.04), (x, y, 1.16), .022, .028, 'darkwood', 6)
        S((x, y, 1.19), (.045, .045, .05), 'feather2', 0)
    C((.55, -.62, 1.0), .09, .09, .025, 'wax', 9)               # blank wax disc
    C((.72, -.58, 1.0), .065, .065, .025, 'wax', 8)
    ink_pot(-.68, -.45, .99); ink_pot(-.82, -.28, .99, 'violet')
    quill(-.35, -.55, 1.0, .5); quill(.18, .52, 1.0, 2.6, 'gold2')
    feather(0, .68, .99, .3, 'gold', .08)                       # crest feather in stand
    C((0, .68, 1.02), .07, .055, .07, 'lapis', 8)
    cushion(-.95, -.85, .15, 'lapis2', .3)
    cushion(.95, -.85, .15, 'silk', .3)
    lantern(1.25, .55, .72, .8)
    L((1.25, .55, 0), (1.25, .55, .5), .028, .025, 'darkwood', 5)

def guild_banner_stand():
    # twin banner poles, blank cream banners, small bell finials
    B((0, 0, .06), (2.1, .5, .12), 'lapis')                     # shared base plinth
    B((0, -.18, .14), (2.1, .06, .05), 'gold')
    for sx in (-1, 1):
        x = sx*.82
        L((x, .05, .1), (x, .05, 2.02), .04, .032, 'darkwood', 7)
        C((x, .05, .2), .17, .13, .18, 'lapis2', 8)             # pole foot cup
        # small bell finial (fixed guild bell, blank)
        C((x, .05, 2.1), .09, .045, .13, 'gold', 9)
        ring((x, .05, 2.04), .095, .02, 'brass', maj=9, mnr=2)
        S((x, .05, 2.0), (.03, .03, .035), 'iron', 0)
        # crossbar + blank cream banner with gold hem and feather mark (abstract)
        L((x-.34, .05, 1.92), (x+.34, .05, 1.92), .022, .022, 'brass', 5)
        B((x, .02, 1.42), (.58, .035, .94), 'cream')
        B((x, -.005, 1.42), (.46, .015, .8), 'cloud2')
        B((x, .02, .98), (.58, .035, .08), 'gold')              # hem
        feather(x, -.03, 1.28, .44, 'lapis2' if sx < 0 else 'silk')
        for dx in (-.24, .24):                                  # hanging cords
            L((x+dx, .05, 1.92), (x+dx, .03, 1.9), .01, .01, 'rope', 4)
    # low perch rail between the poles + cushions: guild owls gather here
    L((-.82, -.32, .62), (.82, -.32, .62), .042, .042, 'feather', 7)
    for sx in (-1, 1):
        L((sx*.82, .05, .45), (sx*.82, -.32, .62), .026, .026, 'darkwood', 5)
    cushion(-.4, -.62, .15, 'violet', .29)
    cushion(.42, -.62, .15, 'sky', .29)
    lantern(0, -.05, .55, .75)                                  # lantern between banners
    L((0, -.05, 0), (0, -.05, .34), .026, .024, 'darkwood', 5)

def guild_feather_ledger_desk():
    # ledger desk, feather inlay, blank open ledger, ink pots
    B((0, .1, .44), (2.0, .68, .82), 'wood')
    B((0, -.26, .46), (1.86, .04, .68), 'lapis')                # lapis front
    for i, x in enumerate((-.66, -.22, .22, .66)):              # feather inlay row
        feather(x, -.3, .24, .44, 'gold' if i % 2 else 'feather2')
    B((0, .08, .9), (2.16, .84, .09), 'cloud2')                 # pale top
    B((0, -.32, .92), (2.16, .05, .05), 'gold')
    open_book(-.3, .02, .95, 'violet', .72, .5, .06)            # blank open ledger
    ink_pot(.42, -.18, .95); ink_pot(.62, .02, .95, 'silk'); ink_pot(.42, .22, .95, 'wax')
    quill(.05, -.3, .96, -.7)
    # stacked blank ledgers + scroll tubes at the back corner
    B((.82, .3, .98), (.42, .32, .07), 'lapis', (0, 0, .12))
    B((.82, .3, 1.05), (.38, .29, .06), 'silk', (0, 0, -.06))
    B((.82, .3, 1.115), (.34, .26, .055), 'russet', (0, 0, .2))
    scroll_tube(-.85, .32, 1.0, 'gold', .05, .44)
    scroll_tube(-.85, .32, 1.1, 'violet', .045, .4)
    # perch stool + hanging lantern from slim side post
    stool(-.15, -.85, 0, 'lapis2')
    L((1.18, .35, 0), (1.18, .35, 1.95), .032, .028, 'darkwood', 6)
    L((1.18, .35, 1.95), (.78, .2, 1.95), .024, .024, 'darkwood', 5)
    L((.82, .22, 1.95), (.82, .22, 1.8), .011, .011, 'rope', 4)
    lantern(.82, .22, 1.54, .8)
    feather(-1.0, -.42, 0, .34, 'gold2', -.1)                   # dropped feather

def guild_meeting_perch_ring():
    # ring of owl perches around a low dais, cushions between
    C((0, 0, .1), 1.05, 1.18, .2, 'lapis', 12)                  # low dais
    C((0, 0, .23), .92, .92, .07, 'lapis2', 12)
    ring((0, 0, .27), .9, .028, 'gold', maj=12, mnr=2)
    C((0, 0, .3), .42, .42, .05, 'cloud2', 10)                  # pale centre disc
    S((0, 0, .36), (.1, .1, .05), 'moon', 0)                    # blank centre stone
    cols = ('silk', 'violet', 'sky', 'silkpink', 'lapis2', 'silk2')
    for i in range(6):
        a = i*math.tau/6 + .26
        x, y = 1.28*math.cos(a), 1.28*math.sin(a)
        # perch: post + horizontal grip bar (tangent) + foot cup
        L((x, y, 0), (x, y, .98), .04, .034, 'darkwood', 5)
        C((x, y, .06), .16, .12, .12, 'lapis', 7)
        tx, ty = -math.sin(a), math.cos(a)
        L((x-tx*.3, y-ty*.3, 1.02), (x+tx*.3, y+ty*.3, 1.02), .042, .042, 'feather', 6)
        for s in (-1, 1):
            C((x+s*tx*.32, y+s*ty*.32, 1.02), .055, .05, .06, 'brass', 5,
              (math.radians(90), 0, -a))
        if i % 2 == 0:
            feather(x, y, 1.06, .2, 'gold', .05*math.cos(a))
        # cushion on the dais edge facing each perch (plain, no trim ring)
        S((.68*math.cos(a+.52), .68*math.sin(a+.52), .34), (.24, .22, .1), cols[i], 0)
    lantern(0, -1.55, .58, .8)
    L((0, -1.55, 0), (0, -1.55, .37), .028, .025, 'darkwood', 5)

# ---- reeve (skyway office) room ----
def reeve_skyway_toll_desk():
    # toll desk, coin tray, blank toll board, lantern
    B((0, .12, .46), (2.05, .66, .86), 'wood')
    B((0, -.23, .48), (1.9, .04, .7), 'skydeep')                # sky-blue front
    for i, x in enumerate((-.62, 0, .62)):                      # route-ring inlay (abstract)
        ring((x, -.27, .52), .13, .022, 'gold' if i == 1 else 'silver',
             (math.radians(90), 0, 0), maj=10, mnr=2)
    B((0, .1, .94), (2.2, .82, .09), 'cloud2')
    B((0, -.3, .96), (2.2, .05, .05), 'brass')
    # coin tray with blank coins (no faces stamped)
    B((-.55, -.08, 1.01), (.72, .44, .05), 'brass')
    B((-.55, -.08, 1.04), (.64, .37, .03), 'darkwood')
    coin_cols = ('gold', 'silver', 'gold2', 'silver2', 'gold', 'brass')
    for i, (dx, dy) in enumerate(((-.18, -.09), (.02, -.11), (.2, -.07),
                                  (-.1, .09), (.12, .1), (-.24, .07))):
        C((-.55+dx, -.08+dy, 1.07), .062, .062, .022, coin_cols[i], 9)
    C((-.38, .02, 1.09), .062, .062, .022, 'gold', 9)           # one stacked coin
    # blank toll board on posts behind the desk (nothing written on it)
    for sx in (-1, 1):
        L((sx*.72, .42, .9), (sx*.72, .42, 2.0), .032, .028, 'darkwood', 6)
    B((0, .44, 1.68), (1.7, .05, .62), 'lapis')
    B((0, .4, 1.68), (1.54, .02, .48), 'cream')                 # blank board face
    B((0, .44, 2.02), (1.78, .07, .07), 'gold')
    feather(0, .38, 1.5, .34, 'skydeep')
    # lantern on the desk corner + blank toll ledger + quill
    lantern(.88, -.18, 1.28, .78, 'amber')
    C((.88, -.18, 1.0), .13, .1, .05, 'darkwood', 8)
    open_book(.35, .22, .99, 'skydeep', .52, .38, -.12)
    ink_pot(.72, .3, .99)
    stool(-.3, -.85, 0, 'sky')
    # rope queue barrier at the front corner
    L((-1.25, -.7, 0), (-1.25, -.7, .82), .03, .027, 'brass', 6)
    S((-1.25, -.7, .86), (.05,)*3, 'gold', 0)
    L((-1.25, -.7, .78), (-.72, -.42, .66), .018, .018, 'silk', 5)
    L((-.72, -.42, .66), (-.2, -.36, .8), .018, .018, 'silk', 5)

def reeve_route_board():
    # route board stand, blank route cards pegged, loose string lines
    # (cards blank, strings settle no route)
    for sx in (-1, 1):
        L((sx*.95, .3, 0), (sx*.95, .18, 2.02), .045, .038, 'darkwood', 6)
        L((sx*.95, -.42, 0), (sx*.95, .18, 1.1), .032, .028, 'wood', 5)   # A-legs
        B((sx*.95, -.05, .06), (.2, .85, .12), 'lapis')
    B((0, .2, 1.32), (2.05, .06, 1.34), 'skydeep')              # board
    B((0, .16, 1.32), (1.9, .02, 1.2), 'cloud2')                # pale face
    B((0, .2, 2.03), (2.14, .09, .08), 'gold')
    feather(0, .12, 1.86, .18, 'gold')
    card_cols = ('cream', 'paper', 'cloud2')
    pegs = []
    for r, z in enumerate((1.72, 1.32, .92)):
        for c, x in enumerate((-.62, 0, .62)):
            B((x, .12, z), (.46, .025, .32), card_cols[(r+c) % 3],
              (0, 0, .04*((r*3+c) % 3 - 1)))                    # blank route card
            B((x, .1, z+.1), (.34, .012, .05), 'sky' if (r+c) % 2 else 'silk2')
            S((x, .08, z+.17), (.032, .032, .032), 'brass', 0)  # peg
            pegs.append((x, .07, z+.17))
    # loose string lines draped between pegs (abstract, no route settled)
    for a, b in ((0, 4), (4, 8), (2, 4), (6, 4)):
        pa, pb = pegs[a], pegs[b]
        mid = ((pa[0]+pb[0])/2, .04, (pa[2]+pb[2])/2 - .12)     # sagging drape
        L(pa, mid, .009, .009, 'russet', 4)
        L(mid, pb, .009, .009, 'russet', 4)
    # spare blank cards + peg pot on a low side shelf
    B((1.28, -.25, .5), (.55, .45, .06), 'wood')
    for sx in (-1, 1):
        B((1.28+sx*.21, -.25, .25), (.06, .38, .5), 'darkwood')
    B((1.2, -.3, .56), (.4, .3, .05), 'cream', (0, 0, .15))
    B((1.22, -.28, .6), (.38, .28, .04), 'paper', (0, 0, -.08))
    C((1.48, -.12, .6), .075, .065, .15, 'lapis2', 8)           # peg pot
    lantern(-1.3, -.45, .62, .8, 'amber')
    L((-1.3, -.45, 0), (-1.3, -.45, .41), .028, .025, 'darkwood', 5)

def reeve_lantern_rack():
    # rack of skyway lanterns, some lit amber, some dark glass
    for sx in (-1, 1):
        L((sx*1.05, .18, 0), (sx*1.05, .18, 1.96), .05, .042, 'darkwood', 6)
        L((sx*1.05, -.4, 0), (sx*1.05, .18, 1.15), .03, .027, 'wood', 5)
        B((sx*1.05, -.08, .06), (.22, .8, .12), 'lapis')
    for z in (1.94, 1.28):
        L((-1.12, .18, z), (1.12, .18, z), .034, .034, 'darkwood', 6)  # rails
    # top row: three lit amber; lower row: two lit, one dark, staggered
    spots = [(-.68, 1.6, 'amber'), (0, 1.6, 'amber'), (.68, 1.6, 'gold2'),
             (-.45, .94, 'glass'), (.22, .94, 'amber'), (.85, .94, 'amber')]
    for x, z, glow in spots:
        rail_z = 1.94 if z > 1.3 else 1.28
        L((x, .18, rail_z), (x, .1, z+.3), .011, .011, 'rope', 4)
        lantern(x, .08, z, .92, glow)
    # spare lantern + oil jar (blank label) on the floor
    lantern(-.95, -.55, .3, .85, 'glass')
    C((-1.25, -.2, .14), .09, .08, .28, 'brass', 8)
    B((-1.25, -.29, .14), (.1, .014, .13), 'paper')             # blank label
    feather(0, .18, 1.9, .14, 'gold')
    cushion(.75, -.65, .15, 'skydeep', .28)

def reeve_pigeonhole_cabinet():
    # document pigeonholes with blank scrolls
    for sx in (-1, 1):
        B((sx*.88, .1, 1.02), (.09, .46, 2.04), 'darkwood')     # sides
    B((0, .3, 1.02), (1.84, .05, 2.04), 'lapis')                # back
    B((0, .1, 2.08), (1.96, .54, .09), 'cloud2')                # cap
    B((0, -.16, 2.08), (1.96, .05, .05), 'gold')
    feather(0, -.2, 1.98, .16, 'gold')
    B((0, .1, .08), (1.84, .48, .16), 'lapis2')                 # plinth
    for x in (-.44, 0, .44):                                    # vertical dividers
        B((x, .08, 1.1), (.045, .42, 1.8), 'wood')
    for z in (.62, 1.1, 1.58):                                  # shelves (4 rows)
        B((0, .08, z), (1.76, .44, .05), 'wood')
    B((0, .08, .18), (1.76, .44, .05), 'wood')
    # blank scrolls / folded packets in the holes (fronts toward -Y)
    tie_cols = ('silk', 'gold', 'violet', 'sky', 'russet', 'silk2')
    filled = {(0, 0), (0, 2), (0, 3), (1, 1), (1, 3), (2, 0), (2, 2),
              (3, 1), (3, 2), (3, 3)}
    k = 0
    for r, z in enumerate((.42, .9, 1.38, 1.82)):
        for c, x in enumerate((-.66, -.22, .22, .66)):
            if (r, c) not in filled:
                B((x, -.12, z-.14), (.3, .02, .09), 'cream')    # blank hole label
                continue
            if (r + c) % 3 == 2:                                # folded packet stack
                B((x, -.02, z-.1), (.34, .3, .09), 'cream')
                B((x, -.02, z), (.32, .28, .08), 'paper')
                B((x, -.18, z-.05), (.36, .015, .05), tie_cols[k % 6])
            else:                                               # scroll bundle
                scroll_tube(x-.08, -.02, z-.06, tie_cols[k % 6], .062, .4,
                            (math.radians(90), 0, 0))
                scroll_tube(x+.1, .02, z+.06, tie_cols[(k+2) % 6], .055, .36,
                            (math.radians(90), 0, 0))
            k += 1
    lantern(-1.22, -.35, .62, .85, 'amber')
    L((-1.22, -.35, 0), (-1.22, -.35, .41), .03, .027, 'darkwood', 5)
    cushion(1.2, -.5, .15, 'lapis2', .28)
    scroll_tube(1.2, -.5, .32, 'gold', .055, .46)

# ---- netmender workshop ----
def netmender_net_frame():
    # large net-mending frame with knotted net grid
    for sx in (-1, 1):
        L((sx*1.05, .22, 0), (sx*1.05, .22, 2.08), .055, .046, 'darkwood', 7)
        L((sx*1.05, -.45, 0), (sx*1.05, .22, 1.2), .034, .03, 'wood', 5)  # braces
        B((sx*1.05, -.1, .06), (.24, .9, .12), 'silk')          # teal feet
        S((sx*1.05, .22, 2.12), (.055,)*3, 'brass', 0)
    L((-1.12, .22, 2.02), (1.12, .22, 2.02), .04, .04, 'darkwood', 6)   # top rail
    L((-1.12, .22, .42), (1.12, .22, .42), .036, .036, 'darkwood', 6)   # bottom rail
    # knotted net grid stretched between the rails (slight sag rows)
    xs = [-.9 + i*.3 for i in range(7)]
    zs = [.62, .94, 1.26, 1.58, 1.86]
    for x in xs:
        L((x, .2, .46), (x, .2, 1.98), .011, .011, 'rope', 4)
    for z in zs:
        L((-.98, .2, z), (0, .16, z-.05), .011, .011, 'rope2', 4)
        L((0, .16, z-.05), (.98, .2, z), .011, .011, 'rope2', 4)
    for x in xs[::2]:                                           # knots (sparse)
        for z in zs[::2]:
            S((x, .18, z), (.026, .026, .026), 'rope2', 0)
    # cork floats along the top edge + lead weights along the bottom
    for x in (-.75, -.25, .25, .75):
        S((x, .2, 1.96), (.055, .05, .07), 'russet', 0)
        C((x+.12, .2, .5), .035, .028, .09, 'iron', 6)
    # mending shuttle + twine ball at the frame foot
    S((-.55, -.55, .09), (.2, .05, .045), 'wood', 0)
    C((-.32, -.55, .09), .012, .04, .14, 'wood', 6, (0, math.radians(90), 0))
    C((-.78, -.55, .09), .04, .012, .14, 'wood', 6, (0, math.radians(90), 0))
    S((.45, -.6, .13), (.14, .13, .13), 'rope', 0)              # twine ball
    ring((.45, -.6, .13), .135, .018, 'rope2', (math.radians(70), .4, 0), maj=9, mnr=2)
    L((.45, -.6, .24), (.2, -.1, .6), .009, .009, 'rope', 4)    # loose twine to net
    lantern(1.3, -.5, .62, .82)
    L((1.3, -.5, 0), (1.3, -.5, .41), .028, .025, 'darkwood', 5)

def netmender_rope_spool_rack():
    # rope spool rack, coils, hooks
    for sx in (-1, 1):
        L((sx*.98, .16, 0), (sx*.98, .16, 1.98), .05, .042, 'darkwood', 6)
        B((sx*.98, -.02, .06), (.22, .72, .12), 'silk')
    spool_cols = ('rope', 'silk2', 'rope2', 'sky', 'silkpink', 'rope',
                  'gold2', 'silk', 'rope2')
    for ri, z in enumerate((1.68, 1.14, .6)):
        L((-1.04, -.02, z), (1.04, -.02, z), .03, .03, 'wood', 6)  # axle rail
        B((0, .08, z-.34), (1.95, .22, .05), 'wood')             # shelf under row (behind spools)
        for i, x in enumerate((-.62, 0, .62)):                   # big rope spools
            c = spool_cols[ri*3+i]
            C((x, -.02, z-.02), .175, .175, .34, c, 7, (math.radians(90), 0, 0))  # axis faces camera
            for dy in (-.19, .19):                               # flanges
                C((x, -.02+dy, z-.02), .19, .19, .04, 'wood', 7,
                  (math.radians(90), 0, 0))
    # hanging coils + hooks on the front of the top rail
    for i, x in enumerate((-.85, -.3, .3, .85)):
        L((x, .16, 1.98), (x, -.08, 1.86), .014, .014, 'iron', 4)   # hook arm
        L((x, -.08, 1.86), (x, -.08, 1.76), .012, .01, 'iron', 4)
        if i % 2 == 0:
            ring((x, -.1, 1.58), .16, .045, 'rope' if i == 0 else 'silk2',
                 (math.radians(90), 0, 0), maj=9, mnr=2)       # rope coil
            ring((x, -.1, 1.58), .11, .04, 'rope2', (math.radians(90), 0, 0),
                 maj=8, mnr=2)
    # loose coil + cut rope lengths on the floor
    ring((-.8, -.68, .07), .26, .07, 'rope', maj=10, mnr=2)
    ring((-.8, -.68, .18), .2, .06, 'rope2', maj=9, mnr=2)
    L((-.55, -.7, .06), (.05, -.85, .05), .026, .026, 'rope', 5)
    lantern(1.28, -.5, .6, .8)
    L((1.28, -.5, 0), (1.28, -.5, .39), .028, .025, 'darkwood', 5)
    feather(0, .16, 1.92, .14, 'silk2')

def netmender_mending_bench():
    # work bench, shuttle tools, folded net, stool
    B((0, .08, .84), (2.15, .85, .09), 'wood')
    for sx in (-1, 1):
        B((sx*.98, .08, .4), (.1, .74, .8), 'darkwood')
    B((0, -.3, .42), (1.85, .04, .56), 'silk')                   # teal front
    for i, x in enumerate((-.6, 0, .6)):                         # net-grid inlay
        B((x, -.33, .42), (.36, .02, .4), 'silk2' if i == 1 else 'sky')
        for dz in (-.12, 0, .12):
            B((x, -.345, .42+dz), (.36, .012, .025), 'rope')
    # folded net stack on the bench (layered, grid cords on top)
    for i, (c, dz) in enumerate((('rope', 0), ('rope2', .09), ('rope', .18))):
        B((-.58, .12, .93+dz), (.78-i*.06, .52-i*.04, .085), c, (0, 0, .05*(i-1)))
    for dx in (-.24, -.08, .08, .24):
        L((-.58+dx, -.1, 1.18), (-.58+dx, .34, 1.18), .01, .01, 'rope2', 4)
    for dy in (-.12, .04, .2):
        L((-.92, .12+dy, 1.18), (-.24, .12+dy, 1.18), .01, .01, 'rope2', 4)
    for dx in (-.24, .08):                                       # cork floats on fold
        S((-.58+dx, -.08, 1.2), (.045, .04, .055), 'russet', 0)
    # shuttle tools + twine + shears on the right of the bench
    for i, (x, y, yaw) in enumerate(((.42, -.12, .3), (.68, .14, -.5))):
        dx, dy = math.cos(yaw), math.sin(yaw)
        S((x, y, .92), (.19, .045, .04), 'feather2' if i else 'wood', 0).rotation_euler = (0, 0, yaw)
        C((x+dx*.24, y+dy*.24, .92), .01, .035, .12, 'wood', 6,
          (0, math.radians(90), -yaw))
    S((.88, -.22, 1.0), (.12, .11, .12), 'rope', 0)              # twine ball
    ring((.88, -.22, 1.0), .115, .016, 'rope2', (math.radians(60), .3, 0), maj=9, mnr=2)
    L((.3, .3, .9), (.55, .12, .9), .015, .008, 'silver', 4)     # shears
    L((.3, .12, .9), (.55, .3, .9), .015, .008, 'silver', 4)
    ring((.27, .32, .9), .042, .012, 'iron', maj=7, mnr=2)
    ring((.27, .1, .9), .042, .012, 'iron', maj=7, mnr=2)
    # basket of net scraps under the bench + stool + lantern
    C((.55, -.62, .22), .32, .24, .44, 'feather', 9)
    ring((.55, -.62, .45), .32, .03, 'feather2', maj=10, mnr=2)
    S((.48, -.62, .5), (.2, .18, .1), 'rope', 0)
    S((.66, -.55, .52), (.15, .14, .09), 'silk2', 0)
    stool(-.35, -.85, 0, 'silk')
    lantern(-1.22, -.4, .68, .82)
    L((-1.22, -.4, 0), (-1.22, -.4, .46), .028, .025, 'darkwood', 5)

def sky_chorling_perch_open():
    # open sky perch arch with hanging dewberry bowl — NEVER caged:
    # open arch, free perch bar, no bars, no door, Chorlings come and go
    # two leaning posts meeting in an open arch
    L((-.85, .18, 0), (-.62, .1, 1.55), .05, .04, 'darkwood', 7)
    L((.85, .18, 0), (.62, .1, 1.55), .05, .04, 'darkwood', 7)
    L((-.62, .1, 1.55), (-.28, .05, 1.98), .04, .034, 'darkwood', 6)
    L((.62, .1, 1.55), (.28, .05, 1.98), .04, .034, 'darkwood', 6)
    L((-.3, .05, 2.0), (.3, .05, 2.0), .034, .034, 'darkwood', 6)  # arch crown
    for sx in (-1, 1):
        C((sx*.88, .18, .07), .24, .18, .14, 'lapis', 9)        # foot cups
        feather(sx*.3, .05, 1.94, .16, 'gold' if sx < 0 else 'silk2', sx*.12)
    # free perch bar across the arch (open both sides)
    L((-.72, -.05, 1.42), (.72, -.05, 1.42), .045, .045, 'feather', 7)
    for sx in (-1, 1):
        L((sx*.72, -.05, 1.42), (sx*.66, .1, 1.5), .024, .024, 'rope', 4)
        C((sx*.74, -.05, 1.42), .058, .052, .06, 'brass', 6, (0, math.radians(90), 0))
    # open nest cushion on a low side ledge (no walls, no lid)
    B((-.62, -.28, .52), (.62, .5, .06), 'wood')
    L((-.85, -.05, .1), (-.8, -.4, .5), .026, .024, 'darkwood', 5)
    ring((-.62, -.28, .6), .27, .06, 'feather', maj=10, mnr=3)
    S((-.62, -.28, .6), (.23, .21, .09), 'silk2', 0)
    feather(-.78, -.15, .64, .24, 'gold2', -.12)
    # hanging dewberry bowl from the arch crown (open bowl, berries)
    L((.32, .02, 2.0), (.32, -.12, 1.62), .011, .011, 'rope', 4)
    L((.32, -.12, 1.62), (.18, -.2, 1.44), .009, .009, 'rope', 4)
    L((.32, -.12, 1.62), (.46, -.2, 1.44), .009, .009, 'rope', 4)
    C((.32, -.18, 1.36), .21, .1, .16, 'brass', 10)              # open bowl
    ring((.32, -.18, 1.45), .21, .022, 'gold', maj=11, mnr=2)
    for i, (dx, dy) in enumerate(((-.1, 0), (0, -.07), (.1, .02), (-.04, .08), (.06, -.02))):
        S((.32+dx, -.18+dy, 1.48), (.052, .052, .052),
          'berry' if i % 2 else 'berry2', 0)                     # dewberries
        S((.32+dx+.02, -.2+dy, 1.52), (.02, .02, .02), 'dew', 0)
    # dew cup + small lantern + soft rug: a welcome, not an enclosure
    C((.68, -.45, .3), .14, .09, .12, 'dew', 9)
    L((.68, -.45, 0), (.68, -.45, .26), .026, .024, 'darkwood', 5)
    lantern(-.15, -.72, .52, .78, 'gold2')
    L((-.15, -.72, 0), (-.15, -.72, .32), .026, .024, 'darkwood', 5)
    C((0, -.25, .03), .85, .85, .05, 'sky', 14)                  # sky rug disc
    ring((0, -.25, .06), .8, .02, 'gold', maj=14, mnr=2)

PROPS = [
 ('guild_charter_table', guild_charter_table, 'Round guild charter table with blank charter scroll, feather quills and blank wax seal stamps (guild)'),
 ('guild_banner_stand', guild_banner_stand, 'Twin banner poles with blank cream banners, small bell finials and perch rail (guild)'),
 ('guild_feather_ledger_desk', guild_feather_ledger_desk, 'Ledger desk with feather inlay, blank open ledger and ink pots (guild)'),
 ('guild_meeting_perch_ring', guild_meeting_perch_ring, 'Ring of owl perches around a low dais with cushions (guild)'),
 ('reeve_skyway_toll_desk', reeve_skyway_toll_desk, 'Skyway toll desk with coin tray, blank toll board and lantern (reeve)'),
 ('reeve_route_board', reeve_route_board, 'Route board stand with blank route cards pegged and loose string lines, no route settled (reeve)'),
 ('reeve_lantern_rack', reeve_lantern_rack, 'Rack of skyway lanterns, some lit amber, some dark glass (reeve)'),
 ('reeve_pigeonhole_cabinet', reeve_pigeonhole_cabinet, 'Document pigeonhole cabinet with blank scrolls and packets (reeve)'),
 ('netmender_net_frame', netmender_net_frame, 'Large net-mending frame with knotted net grid, cork floats and shuttle (netmender)'),
 ('netmender_rope_spool_rack', netmender_rope_spool_rack, 'Rope spool rack with coils and hooks (netmender)'),
 ('netmender_mending_bench', netmender_mending_bench, 'Mending work bench with shuttle tools, folded net and stool (netmender)'),
 ('sky_chorling_perch_open', sky_chorling_perch_open, 'Open sky perch arch with hanging dewberry bowl, never caged (guild/reeve shared)'),
]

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
kit, mat = 'cloudgrove_interiors_b2', 'CloudgroveInteriorsB2Vertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert row['size_m'][1] <= 2.2, ('height', name, row['size_m'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_cloudgrove_interiors_b2.py',
         tri_budget=TRI_BUDGET, props=rows), indent=2) + '\n')
print('DONE', len(all_rows), flush=True)

if sheet_path:
    clear(); sheet_path.parent.mkdir(parents=True, exist_ok=True)
    for i, row in enumerate(all_rows):
        bpy.ops.import_scene.gltf(filepath=str(ROOT / 'art/models' / row['kit'] / (row['id'] + '.glb')))
        gx, gy = (i % 4) * 4.4 - 6.6, -(i // 4) * 5.6 + 5.6
        for ob in bpy.context.selected_objects:
            if ob.parent is None:
                ob.location = (gx, gy, 0)
        # label (sheet only, never exported)
        td = bpy.data.curves.new('label', 'FONT')
        td.body = row['id']; td.size = .3; td.align_x = 'CENTER'
        td.extrude = .01
        to = bpy.data.objects.new('label', td)
        to.location = (gx, gy - 1.5, .02)
        to.rotation_euler = (math.radians(28), 0, 0)
        lm = bpy.data.materials.new('labelmat'); lm.use_nodes = True
        lm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.05, .08, .14, 1)
        td.materials.append(lm)
        bpy.context.scene.collection.objects.link(to)
    bpy.ops.mesh.primitive_plane_add(size=60, location=(0, 0, -.01))
    pl = bpy.context.object; pm = bpy.data.materials.new('g'); pm.use_nodes = True
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.42, .5, .58, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.7, .8, .88, 1); sc.world = w
    sun = bpy.data.lights.new('s', 'SUN'); sun.energy = 3.5
    so = bpy.data.objects.new('s', sun); so.rotation_euler = (math.radians(50), 0, math.radians(-30))
    sc.collection.objects.link(so)
    cam = bpy.data.cameras.new('c'); cam.type = 'ORTHO'; cam.ortho_scale = 19.5
    co = bpy.data.objects.new('c', cam); co.location = (0, -26, 15)
    co.rotation_euler = (math.radians(62), 0, 0); sc.collection.objects.link(co); sc.camera = co
    sc.render.engine = 'CYCLES'; sc.cycles.samples = 8; sc.cycles.device = 'CPU'
    sc.render.resolution_x = 1900; sc.render.resolution_y = 1425
    sc.render.filepath = str(sheet_path); bpy.ops.render.render(write_still=True)
    print('SHEET', sheet_path, flush=True)
