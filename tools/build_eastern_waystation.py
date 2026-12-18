"""Eastern Waystation kit: Chapter V The Open Sky (Great Plains) --
the eastern waystation where Sedge's lantern is still lit beside a
blank, unreadable note, and Chorlings carry the promise home as small
lights. Wind-bent lean-to shelter, Sedge's lit lantern shrine post,
blank note board under a small roof, traveller's bench with blanket,
kettle hearth, water trough, windgrass streamer poles (streamers all
fixed by the same wind, blowing +X), route cairn with blank marker
stones, supply crates and sacks, a friendly carved fox waymarker,
a small-lights Chorling carry-home perch arch and an open Chorling
perch. Cozy storybook, never grim, no species-coded villains,
Chorlings prominent and never caged. Sedge is alive somewhere east;
the note is blank and unreadable. NO open mystery is answered
visually: no Bell maker/crack, no energy source, no XII, no
Listener, no wall builder, no Chorling origins. Procedural low-poly
GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_eastern_waystation.py -- [--sheet /abs/sheet.png]
Writes art/models/eastern_waystation/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE
vertex-colour material. Palette: windgrass gold/green, weathered
wood, canvas cream, lantern amber, sky blue accents, stone.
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
random.seed(51218)
PAL = dict(wood='8a6a48', wood2='a8845c', darkwood='5f4630', bark='6e5138',
           weathered='9a8a72', canvas='f0dfb8', canvas2='e3cfa0', cream='fff3d0',
           paper='fff8e6', amber='ffb84e', amber2='ffe6a8', brass='b08a4c',
           brass2='d9b06a', grass='7aa84c', grass2='a8c95e', gold='d9b84e',
           gold2='e8d078', sky='6ab4d9', sky2='a8d8ec', deep='3e7aa8',
           stone='a89a80', stone2='8d8272', stone3='c2b49a', rope='c8a878',
           russet='c96a3a', russet2='e08a52', fox='d97a3a', foxcream='fff0d8',
           dark='3a322a', blanket='5e8ab0', blanket2='e3c46a', pillow='f2e2c8',
           ember='e8762e', sack='c9b088', sack2='b39a6e', teal='2e7a7a')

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

# ---------------- shared Eastern Waystation helpers ----------------
def ground(w=2.8, d=2.0):
    """Windgrass-gold clearing disc, greener toward the middle."""
    for z, r, cc, h in ((.05, w/2, 'gold', .1), (.115, w/2-.34, 'grass2', .05),
                        (.145, w/2-.62, 'gold2', .03)):
        o = C((0, 0, z), r, r-.1, h, cc, 10)
        o.scale = (1, d/w, 1)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

def grass_tuft(x, y, s=1.0):
    """Windgrass tuft, every blade bent the same way by the wind (+X)."""
    for dx, dy, h, c in ((0, 0, .5, 'grass'), (.1, .06, .42, 'gold'),
                         (-.09, .05, .38, 'grass2'), (.05, -.09, .34, 'gold2')):
        L((x+dx*s, y+dy*s, .1), (x+(dx+.22)*s, y+dy*s, (.1+h)*s), .035*s, .008*s, c, 4)

def lantern(x, y, z, s=1.0):
    """Lit amber lantern; z is glass centre. The waystation light."""
    C((x, y, z+.3*s), .2*s, .09*s, .17*s, 'brass', 8)
    S((x, y, z+.42*s), (.055*s,)*3, 'brass2', 0)
    S((x, y, z), (.17*s, .15*s, .2*s), 'amber', 0)
    S((x, y, z), (.1*s, .09*s, .13*s), 'amber2', 0)
    C((x, y, z-.26*s), .15*s, .11*s, .1*s, 'brass', 8)
    for sx in (-1, 1):
        L((x+sx*.16*s, y, z-.22*s), (x+sx*.16*s, y, z+.24*s), .016*s, .016*s, 'brass2', 4)

def streamer(x, y, z, ln=0.85, c='sky', s=1.0):
    """Cloth streamer fixed by the plains wind, always blowing +X,
    in three rippling segments."""
    pts = [(x, y, z), (x+ln*.36*s, y, z+.07*s), (x+ln*.7*s, y, z-.03*s),
           (x+ln*s, y, z+.06*s)]
    for i in range(3):
        a, b = Vector(pts[i]), Vector(pts[i+1])
        mid = (a+b)/2
        B((mid.x, mid.y, mid.z), ((b-a).length, .02*s, .13*s*(1-.18*i)), c,
          (0, math.atan2(-(b.z-a.z), b.x-a.x), 0))

def mug(x, y, z, c):
    C((x, y, z+.08), .08, .065, .16, c, 7)
    C((x, y, z+.165), .065, .065, .015, 'cream', 7)
    ring((x+.095, y, z+.08), .05, .015, c, rot=(0, math.pi/2, 0), maj=7, mnr=3)

def crate(x, y, z, w, c='wood2', rz=0.0):
    B((x, y, z), (w, w*.82, w*.78), c, (0, 0, rz))
    B((x, y-w*.42, z), (w*1.02, .04, w*.16), 'darkwood', (0, 0, rz))
    B((x, y-w*.42, z+w*.28), (w*1.02, .04, w*.12), 'wood', (0, 0, rz))
    B((x, y-w*.42, z-w*.28), (w*1.02, .04, w*.12), 'wood', (0, 0, rz))

def sack(x, y, z, s=1.0, c='sack'):
    S((x, y, z+.3*s), (.3*s, .26*s, .32*s), c, 0)
    C((x, y, z+.66*s), .1*s, .16*s, .16*s, c, 7)
    ring((x, y, z+.6*s), .11*s, .025*s, 'rope', maj=8, mnr=3)

# ---------------- Eastern Waystation kit ----------------
def waystation_shelter():
    ground(3.4, 2.3)
    # open lean-to, posts and roof all bent a little by the plains wind
    for sx, lean in ((-1, .12), (1, .22)):
        L((sx*1.3, -.55, .05), (sx*1.3+lean, -.55, 1.95), .075, .06, 'bark', 7)   # front posts
        L((sx*1.3, .62, .05), (sx*1.3+lean*.6, .62, 1.45), .075, .06, 'bark', 7)  # back posts
        C((sx*1.3, -.55, .14), .26, .2, .24, 'stone2', 8)
    # sloped canvas roof with weathered slats, sagging toward +X wind side
    B((.12, .02, 1.86), (3.05, 1.75, .07), 'canvas', (math.radians(17), math.radians(-3), 0))
    for i in range(5):
        x = -1.25 + i*.62
        B((x+.12, .0, 1.92), (.3, 1.8, .045), 'weathered' if i % 2 else 'wood2',
          (math.radians(17), math.radians(-3), 0))
    B((.12, -.72, 2.12), (3.1, .09, .12), 'darkwood', (0, math.radians(-3), 0))  # front beam
    # back windbreak of horizontal planks, gaps of sky between
    for i in range(4):
        B((0, .66, .42+i*.3), (2.7, .06, .24), 'wood' if i % 2 else 'weathered')
    B((-1.34, .05, .75), (0.06, 1.25, 1.1), 'canvas2')        # side canvas windbreak (west)
    # inside: bedroll, blanket, pack, small crate, lit lantern hanging
    B((-.55, -.02, .24), (1.7, .62, .16), 'blanket')
    B((-.55, -.02, .34), (1.55, .5, .07), 'blanket2')
    S((-1.15, -.02, .4), (.26, .2, .13), 'pillow', 0)
    B((.85, .35, .36), (.55, .42, .55), 'russet')             # traveller's pack
    B((.85, .12, .5), (.45, .06, .3), 'russet2')
    ring((.85, .35, .68), .16, .035, 'rope', rot=(math.pi/2, 0, 0), maj=9, mnr=3)
    crate(1.15, -.35, .34, .62)
    L((.45, -.72, 2.06), (.45, -.72, 1.82), .014, .014, 'rope', 4)
    lantern(.45, -.72, 1.48, .95)                             # lit, waiting
    streamer(-1.18, -.55, 1.9, .8, 'sky')
    grass_tuft(-1.55, -.8); grass_tuft(1.6, .75, .9); grass_tuft(1.45, -.85, .8)

def sedge_lantern_shrine_post():
    ground(2.7, 2.0)
    # HERO: Sedge's lantern, still lit on its shrine post at the
    # eastern waystation. Blank tag; nothing written, nothing answered.
    C((0, .1, .2), .62, .48, .36, 'stone2', 10)               # stone base
    C((0, .1, .42), .48, .4, .14, 'stone3', 10)
    for i in range(7):                                        # ring of small stones
        a = i*math.tau/7 + .3
        S((.78*math.cos(a), .1+.62*math.sin(a), .2), (.17, .14, .13),
          'stone' if i % 2 else 'stone3', 0)
    L((0, .1, .3), (.1, .1, 2.55), .09, .07, 'bark', 8)       # wind-bent post
    L((.08, .1, 2.5), (.72, -.05, 2.62), .05, .04, 'darkwood', 6)  # crossarm
    L((.08, .1, 2.12), (.55, -.02, 2.56), .032, .026, 'wood', 5)   # brace
    B((.02, .1, 2.78), (1.05, .62, .07), 'canvas', (math.radians(10), math.radians(-6), 0))  # little roof
    B((.02, .1, 2.84), (1.12, .1, .06), 'darkwood', (0, math.radians(-6), 0))
    L((.68, -.05, 2.6), (.68, -.05, 2.32), .015, .015, 'rope', 4)
    lantern(.68, -.05, 1.92, 1.35)                            # Sedge's lantern, STILL LIT
    # ribbons + streamers tied to the post, all blowing +X
    streamer(.06, .02, 2.28, .95, 'sky')
    streamer(.04, .0, 2.02, .8, 'cream', .9)
    streamer(.03, .02, 1.76, .7, 'gold2', .85)
    B((-.28, -.02, 1.32), (.42, .05, .56), 'wood2', (0, 0, .06))   # blank tag board
    B((-.28, -.06, 1.32), (.32, .02, .44), 'paper', (0, 0, .06))   # blank, unreadable
    # small warm lights dotted at the base, left by Chorlings
    for x, y in ((-.62, -.5), (-.3, -.68), (.15, -.72), (.55, -.6), (.85, -.35)):
        S((x, y, .22), (.07, .06, .07), 'amber', 0)
        S((x, y, .22), (.04,)*3, 'amber2', 0)
    B((-.85, .45, .3), (.72, .4, .34), 'stone')               # sitting stone
    mug(-.85, .45, .48, 'sky')
    grass_tuft(-1.15, -.7); grass_tuft(1.2, .6, .9); grass_tuft(-1.2, .55, .8)

def blank_note_board():
    ground(2.8, 1.9)
    # note board under a small roof: Sedge's note is blank and
    # unreadable; pinned notes blank too. Nothing written anywhere.
    for sx in (-1, 1):
        L((sx*1.0, .3, .05), (sx*1.0+.08, .3, 2.25), .065, .052, 'bark', 7)
        C((sx*1.0, .3, .14), .27, .21, .24, 'stone2', 8)
    B((.04, .3, 1.5), (2.25, .09, 1.55), 'wood')
    B((.04, .24, 1.5), (2.0, .04, 1.32), 'weathered')
    B((.04, .28, 2.42), (2.55, .7, .07), 'canvas', (math.radians(14), math.radians(-4), 0))  # small roof
    for i in range(4):
        B((-.85+i*.6, .28, 2.47), (.34, .72, .04), 'wood2' if i % 2 else 'weathered',
          (math.radians(14), math.radians(-4), 0))
    # the note itself: one big blank sheet, centre, pinned
    B((-.35, .2, 1.55), (.95, .02, 1.1), 'paper', (0, 0, .02))
    B((-.35, .17, 2.06), (.07, .04, .07), 'brass')
    B((-.35, .17, 1.04), (.07, .04, .07), 'brass')
    notes = [(.5, .42), (.88, .34), (.55, -.08), (.9, -.16), (.62, -.52)]
    for i, (dx, dz) in enumerate(notes):
        B((dx, .2, 1.5+dz), (.3, .02, .38), 'cream' if i % 2 else 'paper',
          (0, 0, .07 if i % 2 else -.05))
        B((dx, .17, 1.5+dz+.17), (.05, .04, .05), 'brass')
    streamer(1.08, .3, 2.2, .75, 'sky')
    L((-1.25, -.35, .1), (-1.25, -.35, .62), .036, .03, 'darkwood', 5)
    lantern(-1.25, -.35, .95, .85)                            # lit beside the board
    B((.25, -.55, .5), (1.7, .32, .09), 'wood2')              # bench below
    for sx in (-1, 1):
        B((sx*.7+.25, -.55, .28), (.11, .26, .4), 'darkwood')
    grass_tuft(1.3, -.7); grass_tuft(-1.35, .6, .85)

def traveller_bench_blanket():
    ground(3.0, 2.0)
    # traveller's bench: folded blanket draped over it, pillow, pack,
    # mug, lit lantern on the grass. Someone rests here often.
    for i in range(3):
        B((0, -.28+i*.28, .62), (2.5, .24, .08), 'wood2' if i % 2 else 'wood')
    for sx in (-1, 1):
        L((sx*1.05, -.32, .08), (sx*1.1, -.32, .6), .06, .05, 'bark', 6)
        L((sx*1.05, .32, .08), (sx*1.1, .32, .6), .06, .05, 'bark', 6)
        B((sx*1.08, 0, .3), (.09, .8, .09), 'darkwood')
    B((0, 0, .24), (2.2, .09, .09), 'darkwood')
    # blanket draped over the bench, hanging down the front
    B((-.35, 0, .72), (1.25, .78, .09), 'blanket')
    B((-.35, -.42, .52), (1.25, .06, .36), 'blanket')
    B((-.35, -.42, .38), (1.25, .06, .09), 'blanket2')
    B((-.35, 0, .78), (1.25, .2, .04), 'blanket2')
    S((-1.0, 0, .78), (.3, .24, .14), 'pillow', 0)
    mug(.62, -.15, .66, 'russet')
    B((.95, .18, .78), (.5, .36, .24), 'paper')               # blank book, closed
    B((.95, .18, .72), (.56, .42, .05), 'teal')
    # pack + bedroll leaning at the bench end
    B((1.45, -.3, .38), (.52, .4, .6), 'russet', (0, 0, -.1))
    C((1.45, -.3, .78), .17, .17, .55, 'blanket', 8, (math.pi/2, 0, 0))
    ring((1.45, -.3, .78), .18, .03, 'rope', rot=(0, math.pi/2, 0), maj=9, mnr=3)
    lantern(-1.35, -.6, .42, .9)                              # lit lantern on grass
    C((-1.35, -.6, .14), .24, .18, .1, 'stone3', 9)
    grass_tuft(1.5, .65); grass_tuft(-1.5, .6, .85); grass_tuft(.4, -.8, .75)

def kettle_hearth_ring():
    ground(2.8, 2.1)
    # kettle hearth: stone ring, low embers, tripod and kettle,
    # sitting stones with mugs. Cozy, tended, never grim.
    C((0, 0, .16), .72, .66, .1, 'dark', 11)                  # ash bed
    for i in range(10):
        a = i*math.tau/10 + .2
        S((.78*math.cos(a), .68*math.sin(a), .26), (.2, .17, .16),
          'stone' if i % 2 else 'stone2', 0)
    for i in range(5):                                        # logs teepeed
        a = i*math.tau/5 + .5
        L((.34*math.cos(a), .3*math.sin(a), .2), (.06*math.cos(a), .05*math.sin(a), .62),
          .05, .04, 'bark', 6)
    for x, y, z, s, c in ((0, 0, .34, .2, 'ember'), (-.14, .08, .3, .13, 'amber'),
                          (.15, -.06, .3, .12, 'amber'), (0, -.02, .48, .11, 'amber2')):
        S((x, y, z), (s, s*.85, s*.8), c, 0)                  # low warm embers
    for i in range(3):                                        # tripod
        a = i*math.tau/3 + .9
        L((.85*math.cos(a), .75*math.sin(a), .1), (.05*math.cos(a), .04*math.sin(a), 1.5),
          .04, .032, 'darkwood', 6)
    L((0, 0, 1.48), (0, 0, 1.16), .016, .016, 'dark', 4)      # chain
    S((0, 0, .92), (.3, .27, .26), 'brass', 0)                # kettle body
    C((0, 0, 1.18), .13, .09, .1, 'brass2', 8)
    S((0, 0, 1.27), (.055,)*3, 'darkwood', 0)
    L((.24, -.08, .95), (.48, -.2, 1.12), .055, .035, 'brass', 6)   # spout
    ring((0, 0, 1.12), .24, .028, 'dark', rot=(0, math.pi/2.4, 0), maj=10, mnr=3)  # handle
    for x, y, c in ((-1.15, -.55, 'sky'), (1.18, -.5, 'russet')):
        S((x, y, .3), (.42, .34, .26), 'stone3', 0)           # sitting stones
        mug(x, y, .52, c)
    B((.95, .62, .3), (.7, .4, .34), 'wood')                  # firewood stack
    for i in range(3):
        L((.68, .5+i*.13, .52), (1.22, .5+i*.13, .52), .06, .055, 'bark', 6)
    grass_tuft(-1.3, .65, .9); grass_tuft(1.35, .7, .8)

def water_trough_bucket():
    ground(3.0, 2.0)
    # water trough with sky-blue water, bucket and dipper, reeds
    B((-.15, 0, .52), (2.1, .78, .55), 'wood')
    B((-.15, 0, .82), (2.24, .9, .09), 'darkwood')            # rim
    B((-.15, 0, .875), (1.95, .62, .05), 'sky')                # water surface
    B((-.5, -.1, .91), (.7, .18, .02), 'sky2')               # sky shine
    for sx in (-1, 1):
        B((sx*.85-.15, -.3, .2), (.13, .13, .42), 'darkwood')
        B((sx*.85-.15, .3, .2), (.13, .13, .42), 'darkwood')
        B((sx*1.02-.15, 0, .52), (.07, .84, .6), 'wood2')     # end boards
    for i in range(3):                                        # iron bands
        B((-.85+i*.7, -.41, .52), (.07, .03, .56), 'dark')
    # bucket with water, dipper resting on the rim
    C((1.15, -.45, .34), .3, .24, .52, 'wood2', 10)
    ring((1.15, -.45, .56), .3, .035, 'brass', maj=11, mnr=3)
    C((1.15, -.45, .58), .26, .26, .03, 'sky', 10)
    ring((1.15, -.45, .78), .29, .024, 'rope', rot=(0, math.pi/2.5, 0), maj=10, mnr=3)
    L((.55, -.42, .9), (.95, -.5, .98), .03, .026, 'wood2', 5)     # dipper handle
    C((.48, -.4, .9), .11, .08, .12, 'brass', 8)
    C((.75, -.85, .15), .42, .46, .04, 'sky2', 10)            # spilled puddle
    for x, y in ((-1.35, .55), (-1.2, .7), (1.35, .6)):       # reeds, wind-bent +X
        for dx, h in ((0, .85), (.12, .68), (-.1, .58)):
            L((x+dx, y, .1), (x+dx+.24, y, .1+h), .028, .008, 'grass', 4)
        S((x+.24, y, .98), (.05, .04, .11), 'gold', 0)        # reed head
    grass_tuft(-1.45, -.7); grass_tuft(1.5, -.75, .85)

def windgrass_streamer_poles():
    ground(3.3, 1.9)
    # row of three streamer poles marking the route east; every
    # streamer fixed by the same wind, blowing +X
    for i, (x, h) in enumerate(((-1.25, 2.3), (0, 2.65), (1.25, 2.3))):
        L((x, .15, .05), (x+.14, .15, h), .055, .042, 'bark', 7)
        C((x, .15, .15), .3, .23, .26, 'stone2', 8)
        S((x+.14, .15, h+.06), (.075,)*3, 'brass2', 0)
        cols = ('sky', 'cream', 'gold2') if i != 1 else ('gold2', 'sky', 'cream')
        for j, c in enumerate(cols):
            streamer(x+.13, .12, h-.28-j*.34, .95-j*.12, c, 1.0-j*.08)
        grass_tuft(x-.25, -.35, 1.05)
        grass_tuft(x+.3, .55, .85)
    # windgrass seed heads leaning +X between the poles
    for x in (-.65, .62):
        for dx, h in ((0, .62), (.14, .5), (-.13, .44)):
            L((x+dx, -.55, .1), (x+dx+.26, -.55, .1+h), .03, .009, 'gold', 4)
            S((x+dx+.27, -.55, .14+h), (.045, .04, .1), 'gold2', 0)
    S((-1.55, .6, .2), (.2, .16, .13), 'stone3', 0)
    S((1.58, -.6, .2), (.18, .15, .12), 'stone', 0)

def route_cairn():
    ground(2.6, 2.0)
    # route cairn: stacked stones, flat BLANK marker stones facing
    # the road, small streamer on top blowing +X
    layers = [(.95, .3, 5), (.78, .62, 5), (.6, .92, 4), (.44, 1.2, 4), (.3, 1.46, 3)]
    for li, (r, z, n) in enumerate(layers):
        for i in range(n):
            a = i*math.tau/n + li*.55
            S((r*.72*math.cos(a), r*.6*math.sin(a), z), (r*.42, r*.36, .2),
              ('stone', 'stone2', 'stone3')[(i+li) % 3], 0)
        S((0, 0, z+.02), (r*.55, r*.46, .22), ('stone2', 'stone', 'stone3')[li % 3], 0)
    S((0, 0, 1.72), (.24, .2, .2), 'stone3', 0)               # cap stone
    # blank marker stones leaning at the front, nothing carved
    B((-.42, -.72, .42), (.52, .09, .72), 'stone3', (math.radians(-12), 0, .08))
    B((.38, -.78, .34), (.44, .09, .58), 'stone', (math.radians(-12), 0, -.06))
    B((.02, -.85, .26), (.36, .08, .44), 'cream', (math.radians(-12), 0, .03))
    L((0, 0, 1.8), (.06, 0, 2.25), .032, .026, 'darkwood', 6)
    streamer(.06, 0, 2.18, .8, 'sky')
    streamer(.05, 0, 1.98, .62, 'cream', .9)
    lantern(.95, -.55, .42, .85)                              # small lit lantern at foot
    C((.95, -.55, .13), .23, .18, .1, 'stone2', 9)
    grass_tuft(-1.1, -.6); grass_tuft(1.15, .6, .9); grass_tuft(-1.15, .55, .8)

def supply_crate_stack():
    ground(3.0, 2.1)
    # waystation supplies: crate stack, sacks, barrel, canvas tarp,
    # lit lantern on top. Left ready for whoever comes next.
    crate(-.75, .15, .42, .95)
    crate(.35, .2, .42, .95, 'wood', .06)
    crate(-.25, .18, 1.18, .9, 'wood2', -.08)
    crate(1.05, -.5, .36, .78, 'weathered', .18)
    sack(-1.25, -.55, .1, 1.0)
    sack(-.82, -.72, .1, .85, 'sack2')
    sack(.78, .62, .1, .95)
    # barrel with brass bands
    C((1.2, .45, .5), .36, .36, .92, 'wood', 11)
    C((1.2, .45, .97), .33, .33, .05, 'wood2', 11)
    for z in (.22, .52, .82):
        ring((1.2, .45, z), .37, .03, 'brass', maj=12, mnr=3)
    # canvas tarp draped over the top crate, wind-lifted corner +X
    B((-.25, .18, 1.68), (1.05, .85, .07), 'canvas', (0, math.radians(-5), -.08))
    B((.32, .18, 1.5), (.06, .8, .42), 'canvas2', (0, math.radians(-14), 0))
    lantern(-.25, .18, 2.02, .9)                              # lit on top of the stack
    ring((.35, -.62, .2), .26, .05, 'rope', maj=10, mnr=3)    # coiled rope
    ring((.35, -.62, .3), .19, .045, 'rope', maj=10, mnr=3)
    grass_tuft(-1.5, .7, .9); grass_tuft(1.55, -.75, .85)

def fox_waymarker_totem():
    ground(2.6, 2.0)
    # friendly carved fox waymarker (chain of whispers): ears up,
    # cream cheeks, tail curled round the post, BLANK tag below.
    # A neighbour's signpost, never a villain.
    C((0, .1, .18), .55, .43, .32, 'stone2', 10)
    L((0, .1, .25), (.07, .1, 1.55), .11, .09, 'bark', 8)
    ring((.03, .1, .75), .13, .035, 'rope', maj=9, mnr=3)
    # fox head, facing camera (-Y)
    S((.08, .05, 1.95), (.42, .36, .4), 'fox', 0)             # head
    S((.08, -.18, 1.82), (.3, .22, .26), 'foxcream', 0)       # cheeks / muzzle base
    C((.08, -.42, 1.78), .05, .17, .34, 'foxcream', 7, (math.pi/2, 0, 0))  # muzzle
    S((.08, -.58, 1.8), (.07, .06, .06), 'dark', 0)           # nose
    for sx in (-1, 1):
        C((.08+sx*.26, .08, 2.42), .16, .02, .42, 'fox', 6, (0, math.radians(sx*-14), 0))  # ears
        C((.08+sx*.26, .0, 2.4), .09, .015, .3, 'foxcream', 5, (0, math.radians(sx*-14), 0))
        S((.08+sx*.19, -.3, 2.05), (.06, .045, .075), 'dark', 0)   # friendly eyes
        S((.08+sx*.34, -.12, 1.78), (.14, .12, .2), 'fox', 0)      # cheek ruffs
    S((.08, -.05, 2.28), (.2, .16, .12), 'foxcream', 0)       # forehead blaze
    # tail curled around the post, cream tip
    L((.3, .3, 1.35), (.55, .05, .95), .13, .15, 'fox', 7)
    L((.55, .05, .95), (.42, -.3, .55), .15, .13, 'fox', 7)
    S((.4, -.36, .45), (.16, .14, .17), 'foxcream', 0)
    # blank tag board on the post, nothing written
    B((-.02, -.08, 1.08), (.62, .06, .5), 'wood2', (0, 0, .04))
    B((-.02, -.12, 1.08), (.5, .02, .38), 'paper', (0, 0, .04))
    streamer(.1, .05, 1.5, .7, 'sky', .9)
    lantern(-.85, -.5, .42, .85)
    C((-.85, -.5, .13), .23, .18, .1, 'stone3', 9)
    grass_tuft(1.05, -.65); grass_tuft(-1.1, .6, .85); grass_tuft(1.1, .65, .8)

def chorling_carry_home_arch():
    ground(3.2, 2.1)
    # small-lights carry-home arch: Chorlings carry the promise home
    # as dotted warm lights along an OPEN arch. Never caged, no door,
    # no bars -- a lit way through, perches either side.
    for sx in (-1, 1):
        L((sx*1.15, .25, .05), (sx*1.05, .25, 1.7), .07, .055, 'bark', 7)
        C((sx*1.15, .25, .15), .3, .23, .26, 'stone2', 8)
        L((sx*1.05, .25, 1.65), (sx*.55, .22, 2.25), .052, .04, 'wood', 6)
        L((sx*.55, .22, 2.25), (sx*.08, .2, 2.42), .04, .034, 'wood2', 6)
        # side perch branch with nest bowl
        L((sx*1.08, .2, 1.25), (sx*1.5, -.05, 1.42), .04, .028, 'wood2', 6)
        C((sx*1.42, -.02, 1.46), .2, .13, .12, 'russet', 9)
        ring((sx*1.42, -.02, 1.54), .18, .045, 'gold2', maj=10, mnr=3)
    # dotted warm small lights along the arch, carried-home bright
    for i in range(9):
        t = i/8
        x = -1.05 + 2.1*t
        z = 1.78 + .72*math.sin(t*math.pi)
        S((x, .08, z), (.08, .07, .08), 'amber', 0)
        if i % 2 == 0:
            S((x, .04, z), (.045,)*3, 'amber2', 0)
    streamer(0, .2, 2.48, .85, 'sky')
    # swing perch hanging open in the middle of the arch
    for sx in (-1, 1):
        L((sx*.24, .18, 2.38), (sx*.24, .18, 1.78), .014, .014, 'rope', 4)
    L((-.32, .18, 1.76), (.32, .18, 1.76), .035, .03, 'wood2', 6)
    S((0, .18, 1.85), (.22, .16, .09), 'amber', 0)            # warm cushion
    # berry + water dishes, lit lantern at one foot
    C((-.75, -.65, .22), .25, .15, .16, 'teal', 10)
    for i in range(5):
        a = i*1.4
        S((-.75+.1*math.cos(a), -.65+.1*math.sin(a), .34), (.055,)*3, 'russet2', 0)
    C((.7, -.68, .2), .21, .13, .14, 'stone', 10)
    C((.7, -.68, .28), .17, .17, .02, 'sky', 10)
    lantern(1.3, -.55, .42, .9)
    C((1.3, -.55, .13), .23, .18, .1, 'stone3', 9)
    grass_tuft(-1.5, -.7); grass_tuft(1.55, .7, .9); grass_tuft(-1.55, .65, .8)

def chorling_open_perch_waystation():
    ground(2.8, 2.0)
    # OPEN Chorling perch at the waystation: branch, swing, nest,
    # dishes, lit lantern, streamer blowing +X. Never caged.
    L((-.65, -.1, .05), (-.58, -.1, 1.6), .06, .048, 'bark', 7)
    C((-.65, -.1, .13), .28, .22, .22, 'stone2', 9)
    L((-.6, -.1, 1.55), (.45, -.18, 1.78), .055, .038, 'wood2', 6)
    L((-.35, -.13, 1.66), (-.6, -.42, 1.95), .03, .02, 'wood2', 5)
    L((.05, -.16, 1.74), (.25, -.48, 2.0), .028, .018, 'wood2', 5)
    for x, y, z, c in ((-.62, -.46, 2.0, 'grass2'), (-.2, -.38, 1.82, 'grass'),
                       (.28, -.52, 2.04, 'gold2')):
        S((x, y, z), (.13, .1, .12), c, 0)
    ring((-.62, -.1, 1.05), .085, .026, 'rope', maj=9, mnr=3)
    streamer(-.58, -.12, 1.52, .75, 'cream', .9)
    for sx in (-1, 1):                                        # open swing perch
        L((-.05+sx*.22, -.16, 1.7), (-.05+sx*.22, -.16, 1.18), .014, .014, 'rope', 4)
    L((-.32, -.16, 1.16), (.22, -.16, 1.16), .035, .03, 'wood2', 6)
    S((-.05, -.16, 1.25), (.2, .15, .09), 'amber', 0)
    C((-.95, .55, .3), .3, .34, .5, 'bark', 9)                # nest stump
    C((-.95, .55, .56), .34, .24, .14, 'russet', 10)
    ring((-.95, .55, .64), .3, .07, 'gold2', maj=11, mnr=3)
    C((.25, -.72, .22), .25, .15, .16, 'teal', 10)            # berry dish
    for i in range(5):
        a = i*1.4
        S((.25+.1*math.cos(a), -.72+.1*math.sin(a), .34), (.055,)*3, 'russet2', 0)
    C((-.45, -.78, .2), .21, .13, .14, 'stone', 10)           # water dish
    C((-.45, -.78, .28), .17, .17, .02, 'sky', 10)
    lantern(.68, -.62, .88, .9)                               # warm lamp, lit
    L((.68, -.62, .1), (.68, -.62, .6), .036, .03, 'darkwood', 5)
    # dotted small lights trailing from the perch toward home (+X)
    for i, (x, z) in enumerate(((.55, 1.9), (.85, 1.98), (1.15, 2.02))):
        S((x, -.3, z), (.06, .05, .06), 'amber', 0)
        S((x, -.33, z), (.034,)*3, 'amber2', 0)
    grass_tuft(1.2, .6, .9); grass_tuft(-1.25, -.65, .85)

PROPS = [('waystation_shelter', waystation_shelter, 'Open wind-bent lean-to shelter: sloped canvas roof with weathered slats, plank windbreak, bedroll and blanket, traveller pack, crate and a lit lantern hanging from the front beam'),
         ('sedge_lantern_shrine_post', sedge_lantern_shrine_post, "Sedge's lantern shrine post (hero): wind-bent post with little roof and crossarm, the lantern still lit amber, ribbons and streamers blowing east, blank tag board, dotted small lights at the stone base"),
         ('blank_note_board', blank_note_board, 'Blank note board under a small canvas roof: one big blank unreadable sheet pinned centre with smaller blank notes beside it, nothing written anywhere, lit lantern and bench below'),
         ('traveller_bench_blanket', traveller_bench_blanket, "Traveller's bench with a sky-blue blanket draped over it, pillow, mug, blank closed book, pack with bedroll and a lit lantern on the grass"),
         ('kettle_hearth_ring', kettle_hearth_ring, 'Kettle hearth ring: circle of stones, low warm embers under teepeed logs, tripod with a brass kettle, sitting stones with mugs and a firewood stack'),
         ('water_trough_bucket', water_trough_bucket, 'Water trough with sky-blue water and iron bands, bucket and dipper beside it, spilled puddle and wind-bent reeds'),
         ('windgrass_streamer_poles', windgrass_streamer_poles, 'Row of three route streamer poles with sky, cream and gold streamers all fixed by the same wind blowing east, windgrass seed heads leaning the same way'),
         ('route_cairn', route_cairn, 'Route cairn of stacked stones with flat blank marker stones leaning at the front (nothing carved), small streamers on top and a lit lantern at its foot'),
         ('supply_crate_stack', supply_crate_stack, 'Waystation supply stack: crates, tied sacks, banded barrel, canvas tarp with wind-lifted corner, coiled rope and a lit lantern on top'),
         ('fox_waymarker_totem', fox_waymarker_totem, 'Friendly carved fox waymarker totem: ears up, cream cheeks and forehead blaze, tail curled round the post with cream tip, blank tag board below, lit lantern at its foot'),
         ('chorling_carry_home_arch', chorling_carry_home_arch, 'Chorling carry-home perch arch: open arch dotted with warm small lights, side perch branches with nest bowls, open swing cushion in the middle, berry and water dishes, never caged'),
         ('chorling_open_perch_waystation', chorling_open_perch_waystation, 'Open Chorling perch at the waystation: branch, swing cushion, nest bowl, berry and water dishes, lit lantern, streamer blowing east and dotted small lights trailing toward home, never caged')]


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
kit, mat = 'eastern_waystation', 'EasternWaystationVertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_eastern_waystation.py',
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
