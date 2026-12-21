"""Wren Epilogue kit: Epilogue -- Wren reads the hero's letter at the
mended crossing and lights a second lantern (story bible digest,
epilogue beat). Twin lantern post (one lit, second ready), mended
crossing rail with fresh pale planks and rope lashings, Wren's
letter-reading desk, picture-book frame stand, hero letter tray,
small local crossing bell, low garden wall with open mended gate,
dewberry bowl table, companion-swap bench, open Chorling carry-home
perch, dawn horizon marker and Wren's garden bench. Cozy storybook,
ends on a light, Chorlings never caged, gate OPEN and wall low.
Letters, pages, envelopes and seals are BLANK -- nothing written,
no picture shown. NO open mystery answered: no Bell maker/crack,
no energy source, no XII, no Listener, no wall builder, no
Chorling origins. The crossing bell is a small local bell only,
not the Great Bell. Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_wren_epilogue.py -- [--sheet /abs/sheet.png]
Writes art/models/wren_epilogue/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE
vertex-colour material. Palette: Chimecross dusk garden green/hedge,
weathered + fresh pale mended wood, cream paper, lantern amber,
cool unlit glass, dewberry purple, stone, brass, dawn rose/gold.
"""
import bpy, bmesh, math, json, sys, random, struct
from pathlib import Path
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[1]
args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
sheet_path = None
if "--sheet" in args:
    i = args.index("--sheet"); sheet_path = Path(args[i + 1])
TRI_BUDGET = 1200  # QA 2026-12-21 landmark diet lock (was 1500)
random.seed(121818)
PAL = dict(wood='8a6a48', wood2='a8845c', darkwood='5f4630', bark='6e5138',
           weathered='9a8a72', pale='e8d3a8', pale2='f2e2bc', cream='fff3d0',
           paper='fff8e6', amber='ffb84e', amber2='ffe6a8', brass='b08a4c',
           brass2='d9b06a', grass='6f9e4a', grass2='9ac25e', hedge='4a7a3e',
           hedge2='5e9448', gold='d9b84e', gold2='e8d078', sky='6ab4d9',
           sky2='c4e2ee', unlit='b8c8cc', unlit2='d8e4e2', stone='a89a80',
           stone2='8d8272', stone3='c2b49a', rope='c8a878', berry='6a4a9e',
           berry2='8a6ac0', leaf='5e9448', rose='d98a7a', rose2='eab09a',
           cushion='b85e6a', cushion2='e3c46a', teal='2e7a7a', dark='3a322a',
           wax='c95e4e', russet='c96a3a', dawn='f2a65e', dawn2='ffd9a0', ceramic='7ab0c9')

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

def C(p, r1, r2, h, c, n=7, rot=(0, 0, 0), cap='top'):
    # QA 2026-12-21 landmark tri diet: strip the underside cap the
    # fixed above-camera (2.5D) never sees; sideways-rotated cones
    # keep both caps (ends face the camera). cap='none' (via L)
    # strips both buried/jointed ends.
    n = min(n, 8)  # segment cap: hero discs/barrels 9-12 -> 8 (octagon read kept)
    bpy.ops.mesh.primitive_cone_add(vertices=n, radius1=r1, radius2=r2, depth=h, location=p, rotation=rot)
    o = bpy.context.object
    if cap != 'both' and rot[0] == 0 and rot[1] == 0:
        bm = bmesh.new(); bm.from_mesh(o.data)
        drop = [f for f in bm.faces if abs(f.normal.z) > 0.99
                and (cap == 'none' or f.calc_center_median().z < 0)]
        bmesh.ops.delete(bm, geom=drop, context='FACES_ONLY')
        bm.to_mesh(o.data); bm.free()
    return paint(o, c)

def S(p, s, c, detail=0):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=detail, radius=1, location=p)
    o = bpy.context.object; o.scale = s
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return paint(o, c)

def L(a, b, r1, r2, c, n=5):
    a, b = Vector(a), Vector(b); d = b - a
    o = C((a+b)/2, r1, r2, d.length, c, n, cap='none')
    o.rotation_euler = d.to_track_quat('Z', 'Y').to_euler()
    return o

def ring(p, r, t, c, rot=(0, 0, 0), maj=10, mnr=3):
    bpy.ops.mesh.primitive_torus_add(location=p, rotation=rot, major_radius=r, minor_radius=t,
                                     major_segments=min(maj, 10), minor_segments=mnr)
    return paint(bpy.context.object, c)

# ---------------- shared epilogue helpers ----------------
def ground(w=2.8, d=2.0):
    """Tidy Chimecross garden clearing disc, greener in the middle."""
    for z, r, cc, h in ((.05, w/2, 'grass', .1), (.115, w/2-.34, 'grass2', .05),
                        (.145, w/2-.62, 'gold2', .03)):
        o = C((0, 0, z), r, r-.1, h, cc, 10)
        o.scale = (1, d/w, 1)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

def tuft(x, y, s=1.0):
    for dx, dy, h, c in ((0, 0, .42, 'grass'), (.1, .06, .36, 'grass2'),
                         (-.09, .05, .32, 'hedge2'), (.05, -.09, .3, 'gold2')):
        L((x+dx*s, y+dy*s, .1), (x+(dx+.14)*s, y+dy*s, (.1+h)*s), .034*s, .008*s, c, 4)

def flowers(x, y, n=4):
    for i in range(n):
        a = i*1.9 + x
        fx, fy = x+.16*math.cos(a), y+.13*math.sin(a)
        L((fx, fy, .1), (fx+.04, fy, .34), .016, .012, 'leaf', 4)
        S((fx+.04, fy, .38), (.055, .05, .05), ('rose', 'gold2', 'cream', 'rose2')[i % 4], 0)

def lantern(x, y, z, s=1.0, lit=True):
    """Lantern; z is glass centre. Lit = warm amber, unlit = cool pale
    glass, ready and waiting (the second lantern, before the moment)."""
    C((x, y, z+.3*s), .2*s, .09*s, .17*s, 'brass', 8)
    S((x, y, z+.42*s), (.055*s,)*3, 'brass2', 0)
    S((x, y, z), (.17*s, .15*s, .2*s), 'amber' if lit else 'unlit', 0)
    S((x, y, z), (.1*s, .09*s, .13*s), 'amber2' if lit else 'unlit2', 0)
    C((x, y, z-.26*s), .15*s, .11*s, .1*s, 'brass', 8)
    for sx in (-1, 1):
        L((x+sx*.16*s, y, z-.22*s), (x+sx*.16*s, y, z+.24*s), .016*s, .016*s, 'brass2', 4)

def streamer(x, y, z, ln=0.8, c='rose2', s=1.0):
    """Cloth streamer in the dawn breeze, blowing +X."""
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

def blank_envelope(x, y, z, rz=0.0, s=1.0):
    """Blank envelope: cream rectangle, flap lines, blank wax seal.
    Nothing written, no mark on the seal."""
    B((x, y, z), (.46*s, .03, .3*s), 'paper', (0, 0, rz))
    B((x, y-.02, z+.1*s), (.46*s, .012, .03), 'cream', (0, 0, rz))
    C((x, y-.03, z), .055*s, .055*s, .025, 'wax', 8, (math.pi/2, 0, 0))

# ---------------- Wren Epilogue kit ----------------
def second_lantern_post():
    ground(2.9, 2.0)
    # HERO: tall post at the mended crossing, twin lanterns -- one lit
    # amber, the second cool and unlit-ready beside it, waiting for
    # Wren's hand. The epilogue ends on this light.
    C((0, .1, .2), .6, .47, .36, 'stone2', 10)
    C((0, .1, .42), .47, .39, .14, 'stone3', 10)
    for i in range(6):
        a = i*math.tau/6 + .4
        S((.74*math.cos(a), .1+.58*math.sin(a), .2), (.16, .13, .12),
          'stone' if i % 2 else 'stone3', 0)
    L((0, .1, .3), (0, .1, 2.85), .09, .068, 'darkwood', 8)
    ring((0, .1, 1.15), .105, .03, 'rope', maj=9, mnr=3)
    ring((0, .1, 2.35), .09, .026, 'brass', maj=9, mnr=3)
    L((-0.78, .1, 2.72), (.78, .1, 2.72), .045, .045, 'darkwood', 6)   # twin crossarm
    L((0, .1, 2.3), (-.62, .1, 2.68), .03, .024, 'wood', 5)
    L((0, .1, 2.3), (.62, .1, 2.68), .03, .024, 'wood', 5)
    S((0, .1, 2.95), (.09,)*3, 'brass2', 0)                            # finial
    B((0, .1, 3.06), (.5, .34, .05), 'pale', (math.radians(8), 0, 0))  # little mended cap
    for sx, lit in ((-1, True), (1, False)):
        L((sx*.68, .1, 2.72), (sx*.68, .1, 2.52), .015, .015, 'rope', 4)
        lantern(sx*.68, -.02, 2.12, 1.25, lit=lit)
    streamer(0, .04, 2.62, .8, 'rose2', .9)
    # small warm lights dotted at the base, left by Chorlings
    for x, y in ((-.55, -.5), (-.2, -.66), (.2, -.68), (.55, -.52)):
        S((x, y, .22), (.065, .055, .065), 'amber', 0)
        S((x, y, .22), (.038,)*3, 'amber2', 0)
    B((-.92, .45, .3), (.66, .38, .34), 'stone')               # sitting stone
    flowers(1.05, -.55); flowers(-1.1, .55, 3)
    tuft(-1.2, -.65); tuft(1.25, .6, .9)

def mended_crossing_rail():
    ground(3.4, 1.9)
    # repaired crossing rail: weathered old rails, fresh PALE mending
    # planks spliced in, rope lashings at every joint. Mended, loved.
    for x in (-1.35, -.45, .45, 1.35):
        L((x, .25, .05), (x, .25, 1.18), .07, .06, 'bark', 7)
        C((x, .25, .13), .25, .19, .22, 'stone2', 8)
    # top + mid rails: old weathered, with pale fresh splices
    B((-.92, .25, 1.08), (1.85, .09, .13), 'weathered')
    B((.92, .25, 1.08), (1.85, .09, .13), 'pale')              # fresh top rail half
    B((-.92, .25, .62), (1.85, .08, .11), 'wood')
    B((.92, .25, .62), (1.85, .08, .11), 'weathered')
    B((.45, .17, .85), (.16, .04, .62), 'pale2')               # pale splice board
    B((-.45, .17, .85), (.14, .04, .55), 'pale')
    for x in (-1.35, -.45, .45, 1.35):                         # rope lashings
        for z in (1.08, .62):
            ring((x, .25, z), .1, .04, 'rope', rot=(0, math.pi/2, 0), maj=7, mnr=3)
    # diagonal brace, fresh pale, and a leaning spare plank
    L((-1.3, .32, .2), (-.5, .32, 1.02), .04, .034, 'pale', 6)
    B((1.55, -.35, .58), (.14, .05, 1.05), 'pale2', (math.radians(-18), 0, .12))
    # lantern hung on the rail, lit; ribbon tied at the mend
    L((.45, .18, 1.08), (.45, -.05, .92), .014, .014, 'rope', 4)
    lantern(.45, -.08, .62, .9, lit=True)
    streamer(-.45, .16, 1.14, .65, 'rose2', .85)
    flowers(-1.45, -.6, 3); flowers(1.15, -.68, 3)
    tuft(-.1, -.72, .9); tuft(1.5, .62, .85)

def wren_letter_reading_desk():
    ground(2.9, 2.1)
    # Wren's small reading desk at the crossing: the hero's letter
    # BLANK on the slope, spectacles, teacup, candle lantern lit.
    B((0, .1, .92), (1.7, .85, .09), 'wood2', (math.radians(-14), 0, 0))  # sloped top
    B((0, -.32, .78), (1.7, .07, .1), 'darkwood')              # letter ledge
    for sx in (-1, 1):
        B((sx*.72, -.28, .42), (.11, .11, .84), 'darkwood')
        B((sx*.72, .48, .5), (.11, .11, 1.0), 'darkwood')
        B((sx*.72, .1, .22), (.09, .8, .09), 'wood')
    B((0, .1, .3), (1.4, .7, .07), 'wood')                     # lower shelf
    B((-.35, .12, .42), (.8, .5, .14), 'teal')                 # closed blank book
    B((-.35, .12, .5), (.72, .44, .04), 'paper')
    # the letter: big blank sheet on the slope, second sheet beneath
    B((-.18, .02, 1.02), (.78, .02, .62), 'cream', (math.radians(-14), 0, .03))
    B((-.16, -.015, 1.04), (.7, .02, .55), 'paper', (math.radians(-14), 0, -.02))
    # spectacles resting on the desk edge: two brass rings + bridge
    for sx in (-1, 1):
        ring((.48+sx*.13, -.3, .86), .1, .018, 'brass', rot=(math.radians(76), 0, 0), maj=10, mnr=3)
    L((.4, -.31, .9), (.56, -.31, .9), .014, .014, 'brass', 4)
    L((.66, -.3, .88), (.82, -.16, .86), .012, .012, 'brass', 4)   # temple arm
    mug(.68, .32, .98, 'ceramic')                              # teacup on desk corner
    # candle lantern, lit, on a little stand beside the desk
    L((-1.05, -.35, .1), (-1.05, -.35, .78), .04, .033, 'darkwood', 6)
    C((-1.05, -.35, .13), .24, .18, .2, 'stone2', 8)
    lantern(-1.05, -.35, 1.08, .95, lit=True)
    # stool with cushion in front
    C((.05, -.78, .5), .34, .3, .12, 'cushion', 10)
    for i in range(3):
        a = i*math.tau/3 + .5
        L((.05+.24*math.cos(a), -.78+.2*math.sin(a), .08),
          (.05+.18*math.cos(a), -.78+.15*math.sin(a), .46), .035, .03, 'darkwood', 5)
    flowers(1.15, -.6, 3); tuft(-1.25, .6, .85); tuft(1.25, .62, .8)

def picture_book_frame_stand():
    ground(2.7, 2.0)
    # easel stand holding a framed picture-book page -- BLANK, no
    # image shown. The story is the reader's to remember.
    for sx in (-1, 1):
        L((sx*.62, -.15, .08), (sx*.3, .28, 2.15), .05, .04, 'wood2', 6)   # easel legs
        L((sx*.62, .55, .08), (sx*.3, .28, 2.15), .045, .036, 'wood', 6)   # back legs
        C((sx*.62, -.15, .12), .2, .15, .18, 'stone3', 8)
    L((0, .42, .08), (0, .3, 1.1), .04, .033, 'darkwood', 6)   # rear prop
    B((0, .1, .78), (1.5, .12, .1), 'darkwood')                # book ledge
    B((0, .16, 2.02), (1.3, .09, .1), 'darkwood')              # top bar
    # framed blank page, tilted back a little
    B((0, .08, 1.42), (1.28, .07, 1.18), 'brass2', (math.radians(9), 0, 0))
    B((0, .03, 1.42), (1.08, .04, .98), 'paper', (math.radians(9), 0, 0))
    B((0, .005, 1.42), (.88, .02, .78), 'cream', (math.radians(9), 0, 0))  # blank inner page
    for sx in (-1, 1):                                         # corner studs
        for z in (.95, 1.9):
            S((sx*.58, .0, z), (.05,)*3, 'brass', 0)
    # closed blank picture book + open blank spread on the ledge
    B((-.48, -.12, .9), (.55, .4, .09), 'rose', (0, 0, .08))
    B((-.48, -.12, .96), (.48, .34, .03), 'paper', (0, 0, .08))
    B((.42, -.1, .88), (.62, .42, .05), 'paper', (math.radians(-8), 0, -.05))
    L((.42, -.32, .9), (.42, .1, .93), .016, .016, 'cream', 4)  # centre fold
    lantern(1.05, -.55, .42, .9, lit=True)
    C((1.05, -.55, .13), .23, .18, .1, 'stone2', 9)
    flowers(-1.1, -.6); tuft(1.2, .62, .85); tuft(-1.25, .55, .8)

def hero_letter_tray():
    ground(2.7, 2.0)
    # letter tray stand: tiers of BLANK envelopes, blank wax seals,
    # one hero envelope propped upright on top. Nothing written.
    L((0, .25, .08), (0, .25, 1.55), .06, .048, 'darkwood', 7)
    C((0, .25, .14), .34, .26, .24, 'stone2', 9)
    for i in range(3):
        a = i*math.tau/3 + .6
        L((.4*math.cos(a), .25+.34*math.sin(a), .1), (0, .25, .5), .032, .026, 'wood', 5)
    for tier, (z, w) in enumerate(((.62, 1.35), (1.05, 1.15), (1.44, .92))):
        B((0, .1, z), (w, .62, .07), 'wood2' if tier % 2 else 'wood')
        B((0, -.22, z+.1), (w, .05, .22), 'darkwood')          # tray lip
        for sx in (-1, 1):
            B((sx*(w/2-.03), .1, z+.09), (.05, .62, .2), 'wood')
        n = 3 - (tier == 2)
        for j in range(n):
            x = (j-(n-1)/2)*.42
            blank_envelope(x, -.05, z+.2, rz=(.09 if j % 2 else -.07), s=.95)
    # hero envelope upright on the top tier, blank seal facing camera
    B((0, .18, 1.78), (.62, .04, .44), 'paper', (math.radians(10), 0, .02))
    B((0, .14, 1.9), (.62, .02, .05), 'cream', (math.radians(10), 0, .02))
    C((0, .12, 1.76), .07, .07, .03, 'wax', 9, (math.pi/2, 0, 0))  # blank seal
    S((0, .25, 2.08), (.07,)*3, 'brass2', 0)
    streamer(0, .2, 1.98, .62, 'rose2', .85)
    lantern(-1.02, -.5, .42, .9, lit=True)
    C((-1.02, -.5, .13), .23, .18, .1, 'stone3', 9)
    mug(.95, -.55, .14, 'ceramic')
    flowers(1.12, .45, 3); tuft(-1.2, .6, .85)

def crossing_bell_post():
    ground(2.7, 2.0)
    # small LOCAL crossing bell on a post with rope -- a neighbour's
    # hand bell for the crossing, not the Great Bell. Brass, friendly.
    for sx in (-1, 1):
        L((sx*.62, .2, .05), (sx*.55, .2, 2.0), .065, .052, 'bark', 7)
        C((sx*.62, .2, .13), .26, .2, .22, 'stone2', 8)
    L((-.72, .2, 2.02), (.72, .2, 2.02), .05, .05, 'darkwood', 6)   # crossbeam
    B((0, .2, 2.16), (1.65, .55, .06), 'pale', (math.radians(10), 0, 0))  # mended cap roof
    B((0, .2, 2.2), (1.7, .09, .07), 'darkwood')
    L((-.55, .2, 1.55), (.55, .2, 1.55), .035, .035, 'wood', 5)    # lower brace bar
    # the bell: brass dome, flared skirt, clapper, hanging by rope
    L((0, .2, 2.0), (0, .2, 1.86), .02, .02, 'rope', 4)
    S((0, .2, 1.82), (.09, .08, .07), 'brass2', 0)             # crown loop knob
    C((0, .2, 1.58), .34, .16, .42, 'brass', 11)               # bell body
    C((0, .2, 1.36), .42, .34, .14, 'brass2', 11)              # flared skirt
    ring((0, .2, 1.3), .41, .035, 'brass', maj=12, mnr=3)      # rim
    S((0, .2, 1.22), (.09, .08, .1), 'darkwood', 0)            # clapper
    ring((0, .2, 1.62), .27, .025, 'brass2', maj=12, mnr=3)    # waist band
    # pull rope down the side with a wooden handle + knot
    L((.3, .05, 1.45), (.52, -.12, .75), .018, .018, 'rope', 4)
    S((.52, -.12, .72), (.05,)*3, 'rope', 0)
    L((.52, -.12, .7), (.52, -.12, .42), .035, .03, 'wood2', 6)     # handle
    streamer(-.62, .14, 1.95, .68, 'gold2', .9)
    lantern(.95, -.5, .42, .9, lit=True)
    C((.95, -.5, .13), .23, .18, .1, 'stone3', 9)
    B((-.85, -.55, .3), (.62, .36, .34), 'stone')              # sitting stone
    flowers(-1.12, .5, 3); tuft(1.2, .62, .85)

def garden_wall_mended_gate():
    ground(3.5, 2.0)
    # low friendly garden wall with hedge on top and an OPEN mended
    # gate -- the garden wall as welcome, never a barrier.
    for sx in (-1, 1):
        cx = sx*1.18
        B((cx, .3, .42), (1.55, .42, .62), 'stone')            # low wall run
        B((cx, .3, .76), (1.62, .5, .09), 'stone3')            # cap stones
        for i in range(3):                                     # stone joints
            B((cx-.5+i*.5, .07, .42), (.05, .03, .5), 'stone2')
        B((cx, .3, .24), (1.55, .44, .05), 'stone2')
        # hedge puffs along the top
        for i in range(3):
            S((cx-.5+i*.5, .32, 1.02), (.34, .3, .26),
              'hedge' if i % 2 else 'hedge2', 0)
        # gate posts with ball finials
        B((sx*.42, .3, .62), (.2, .34, 1.05), 'stone3')
        S((sx*.42, .3, 1.26), (.15, .14, .15), 'stone', 0)
        ring((sx*.42, .1, .95), .09, .026, 'brass', rot=(math.pi/2, 0, 0), maj=8, mnr=3)
    # the mended gate, swung OPEN toward camera-left, pale fresh slats
    gx, gy = -.42, .3
    ang = math.radians(52)
    for i in range(4):                                         # gate slats
        t = .16 + i*.21
        x, y = gx + t*math.cos(ang)*-1, gy - t*math.sin(ang)
        B((x, y, .58), (.15, .045, .82), 'pale' if i % 2 else 'wood2', (0, 0, -ang))
    for z in (.32, .84):                                       # gate rails
        mx, my = gx - .42*math.cos(ang), gy - .42*math.sin(ang)
        B((mx, my, z), (.88, .05, .11), 'pale2', (0, 0, -ang))
    # stepping stones through the opening + lantern by the gate
    for i, (x, y) in enumerate(((0, -.15), (.06, -.62), (-.04, -1.02))):
        C((x, y, .15), .3-i*.03, .26-i*.03, .06, 'stone3', 9)
    lantern(.78, -.45, .46, .95, lit=True)
    C((.78, -.45, .14), .24, .18, .12, 'stone2', 9)
    flowers(-1.5, -.55); flowers(1.55, -.5, 3)
    tuft(-1.65, .65, .85); tuft(1.68, .62, .8)

def dewberry_bowl_table():
    ground(2.9, 2.2)
    # round table with a heaped bowl of dewberries, two stools,
    # mugs and a lit lantern -- a neighbourly pause at the crossing.
    C((0, 0, .86), .78, .72, .09, 'wood2', 12)                 # round top
    ring((0, 0, .82), .74, .035, 'darkwood', maj=13, mnr=3)
    C((0, 0, .45), .13, .17, .78, 'darkwood', 8)               # pedestal
    C((0, 0, .14), .42, .34, .14, 'wood', 10)
    # the dewberry bowl, heaped purple with leaves
    C((-.12, -.05, 1.0), .4, .22, .2, 'ceramic', 11)
    ring((-.12, -.05, 1.1), .39, .04, 'sky2', maj=12, mnr=3)
    for i in range(9):
        a = i*2.4; r = .1 + .16*((i*37) % 3)/2
        S((-.12+r*math.cos(a), -.05+r*math.sin(a)*.8, 1.16+.05*((i*53) % 2)),
          (.085, .08, .08), 'berry' if i % 2 else 'berry2', 0)
    S((-.12, -.05, 1.26), (.1, .09, .09), 'berry2', 0)
    for i in range(3):
        a = i*2.1 + .4
        S((-.12+.3*math.cos(a), -.05+.24*math.sin(a), 1.14), (.11, .07, .045), 'leaf', 0)
    mug(.48, -.38, .9, 'rose'); mug(.55, .3, .9, 'ceramic')
    lantern(-.62, .42, 1.18, .8, lit=True)                     # lantern on the table
    B((.18, .55, .94), (.5, .34, .05), 'paper', (0, 0, .15))   # blank letter, resting
    for sx, c in ((-1, 'cushion'), (1, 'teal')):               # two stools
        C((sx*1.12, -.15, .52), .36, .31, .13, c, 10)
        C((sx*1.12, -.15, .44), .32, .3, .06, 'wood2', 10)
        for i in range(3):
            a = i*math.tau/3 + sx
            L((sx*1.12+.26*math.cos(a), -.15+.22*math.sin(a), .08),
              (sx*1.12+.2*math.cos(a), -.15+.17*math.sin(a), .42), .035, .03, 'darkwood', 5)
    flowers(-1.25, .65, 3); tuft(1.3, .7, .85); tuft(-.5, -.85, .8)

def companion_swap_bench():
    ground(3.4, 2.0)
    # long bench with cloak hooks and a lantern: the inn/lantern
    # companion-swap spot, where friends wait and trade places kindly.
    for i in range(3):
        B((0, -.24+i*.24, .6), (2.7, .21, .08), 'wood2' if i % 2 else 'wood')
    B((0, .38, 1.02), (2.7, .08, .34), 'wood')                 # backrest
    B((0, .38, .78), (2.7, .07, .16), 'wood2')
    for sx in (-1, 1):
        L((sx*1.18, -.3, .08), (sx*1.22, -.3, .58), .06, .05, 'bark', 6)
        L((sx*1.18, .36, .08), (sx*1.22, .38, 1.2), .06, .05, 'bark', 6)
        B((sx*1.2, .02, .3), (.09, .78, .09), 'darkwood')
    B((0, -.05, .24), (2.4, .09, .09), 'darkwood')
    # hook rail above the bench on two posts, cloaks + satchel hung
    for sx in (-1, 1):
        L((sx*1.28, .5, .08), (sx*1.28, .5, 2.05), .055, .045, 'darkwood', 6)
        C((sx*1.28, .5, .13), .24, .18, .2, 'stone2', 8)
    L((-1.38, .5, 2.02), (1.38, .5, 2.02), .042, .042, 'darkwood', 6)
    for i, (x, c) in enumerate(((-.95, 'teal'), (-.32, 'rose'), (.32, 'gold'), (.95, 'sky'))):
        ring((x, .42, 1.94), .07, .02, 'brass', rot=(math.pi/2.4, 0, 0), maj=8, mnr=3)  # hook
        if i % 2 == 0:                                         # hanging cloak
            C((x, .42, 1.52), .3, .13, .78, c, 8)
            S((x, .42, 1.92), (.13, .11, .1), c, 0)
        else:                                                  # satchel
            B((x, .4, 1.58), (.42, .2, .46), c)
            B((x, .28, 1.68), (.36, .04, .2), 'cream')
            L((x-.14, .42, 1.8), (x+.14, .42, 1.8), .02, .02, 'rope', 4)
    # cushions, blank book, mug, lantern at the bench end
    B((-.75, .05, .7), (.72, .5, .12), 'cushion')
    B((.55, .08, .7), (.66, .46, .12), 'cushion2')
    B((.05, -.18, .7), (.48, .34, .07), 'paper', (0, 0, -.1))
    mug(-1.05, -.2, .64, 'ceramic')
    L((1.45, -.45, .1), (1.45, -.45, .72), .038, .032, 'darkwood', 5)
    lantern(1.45, -.45, 1.0, .95, lit=True)
    C((1.45, -.45, .13), .23, .18, .1, 'stone3', 9)
    streamer(-1.28, .46, 1.98, .66, 'rose2', .85)
    flowers(-1.5, -.65, 3); tuft(1.55, .65, .85)

def chorling_carry_home_perch():
    ground(3.2, 2.1)
    # open perch arch with small hanging lanterns: Chorlings carry
    # the promise home. NEVER caged -- open arch, swing, nest bowls.
    for sx in (-1, 1):
        L((sx*1.12, .25, .05), (sx*1.02, .25, 1.68), .07, .055, 'bark', 7)
        C((sx*1.12, .25, .15), .3, .23, .26, 'stone2', 8)
        L((sx*1.02, .25, 1.64), (sx*.52, .22, 2.24), .052, .04, 'wood', 6)
        L((sx*.52, .22, 2.24), (sx*.06, .2, 2.4), .04, .034, 'wood2', 6)
        L((sx*1.04, .2, 1.22), (sx*1.46, -.05, 1.4), .04, .028, 'wood2', 6)  # side perch
        C((sx*1.38, -.02, 1.44), .2, .13, .12, 'rose', 9)      # nest bowl
        ring((sx*1.38, -.02, 1.52), .18, .045, 'gold2', maj=8, mnr=3)
    # small hanging lanterns along the arch, all lit
    for i, t in enumerate((.12, .32, .5, .68, .88)):
        x = -1.02 + 2.04*t
        z = 1.78 + .66*math.sin(t*math.pi)
        L((x, .14, z), (x, .1, z-.2), .012, .012, 'rope', 4)
        C((x, .08, z-.28), .13, .06, .11, 'brass', 7)          # mini lantern cap
        S((x, .08, z-.44), (.11, .1, .13), 'amber', 0)         # lit glass
        S((x, .05, z-.44), (.06, .055, .08), 'amber2', 0)
        C((x, .08, z-.6), .1, .075, .07, 'brass', 7)
    # open swing perch in the middle
    for sx in (-1, 1):
        L((sx*.24, .18, 2.34), (sx*.24, .18, 1.62), .014, .014, 'rope', 4)
    L((-.32, .18, 1.6), (.32, .18, 1.6), .035, .03, 'wood2', 6)
    S((0, .18, 1.69), (.22, .16, .09), 'amber', 0)             # warm cushion
    # berry + water dishes below
    C((-.72, -.65, .22), .25, .15, .16, 'teal', 10)
    for i in range(5):
        a = i*1.4
        S((-.72+.1*math.cos(a), -.65+.1*math.sin(a), .34), (.055,)*3, 'berry2', 0)
    C((.68, -.68, .2), .21, .13, .14, 'stone', 10)
    C((.68, -.68, .28), .17, .17, .02, 'sky', 10)
    streamer(0, .18, 2.46, .78, 'rose2', .9)
    tuft(1.5, .65, .9); tuft(-1.5, .6, .8)

def dawn_horizon_marker():
    ground(3.0, 2.0)
    # horizon marker stones with a BLANK sun-disc carving (plain disc,
    # no face, no glyph), streamer pole, streamers blowing +X at dawn.
    layers = [(.9, .3, 5), (.72, .6, 5), (.54, .88, 4), (.38, 1.14, 3)]
    for li, (r, z, n) in enumerate(layers):
        for i in range(n):
            a = i*math.tau/n + li*.55
            S((-.35+r*.7*math.cos(a), .15+r*.58*math.sin(a), z), (r*.42, r*.36, .19),
              ('stone', 'stone2', 'stone3')[(i+li) % 3], 0)
        S((-.35, .15, z+.02), (r*.55, r*.46, .21), ('stone2', 'stone', 'stone3')[li % 3], 0)
    # standing marker stone with blank sun disc + ray ticks
    B((.62, .2, .72), (.62, .16, 1.3), 'stone3', (math.radians(-6), 0, .03))
    C((.62, .1, 1.0), .24, .24, .06, 'dawn', 12, (math.pi/2, 0, 0))     # blank sun disc
    C((.62, .06, 1.0), .15, .15, .04, 'dawn2', 11, (math.pi/2, 0, 0))
    for i in range(8):                                         # plain ray ticks
        a = i*math.tau/8
        L((.62+.3*math.cos(a), .08, 1.0+.3*math.sin(a)),
          (.62+.42*math.cos(a), .08, 1.0+.42*math.sin(a)), .022, .016, 'gold', 4)
    B((.62, .1, .42), (.44, .04, .3), 'cream')                 # blank marker plate
    # streamer pole beside the stones
    L((1.25, .45, .05), (1.32, .45, 2.5), .05, .04, 'bark', 7)
    C((1.25, .45, .14), .27, .21, .24, 'stone2', 8)
    S((1.32, .45, 2.56), (.07,)*3, 'brass2', 0)
    streamer(1.31, .42, 2.38, .95, 'dawn')
    streamer(1.3, .42, 2.08, .8, 'rose2', .92)
    streamer(1.29, .42, 1.8, .66, 'gold2', .85)
    lantern(-1.25, -.55, .42, .9, lit=True)
    C((-1.25, -.55, .13), .23, .18, .1, 'stone3', 9)
    flowers(.1, -.75, 3); tuft(-1.35, .65, .9); tuft(1.45, -.6, .8)

def wren_garden_bench():
    ground(3.1, 2.1)
    # Wren's garden bench: cushion, watering can, potted seedlings,
    # blank letter resting, lit lantern -- home, tended, at dawn.
    for i in range(3):
        B((0, -.22+i*.23, .58), (2.3, .2, .08), 'wood2' if i % 2 else 'wood')
    for z in (.92, 1.16):
        B((0, .36, z), (2.3, .07, .17), 'wood' if z < 1 else 'wood2')
    for sx in (-1, 1):
        L((sx*1.0, -.28, .08), (sx*1.04, -.28, .56), .058, .048, 'bark', 6)
        L((sx*1.0, .34, .08), (sx*1.04, .36, 1.3), .058, .048, 'bark', 6)
        B((sx*1.02, .02, .3), (.09, .72, .09), 'darkwood')
        B((sx*1.06, -.02, .82), (.08, .62, .07), 'wood2')      # armrest
        L((sx*1.06, -.28, .56), (sx*1.06, -.28, .8), .035, .03, 'darkwood', 5)
    B((-.45, .02, .68), (.95, .52, .13), 'cushion')            # seat cushion
    B((-.45, .26, .92), (.9, .13, .42), 'cushion2')            # back cushion
    B((.55, -.12, .68), (.56, .4, .06), 'paper', (0, 0, .1))   # blank letter resting
    mug(.95, .12, .62, 'ceramic')
    # watering can on the ground by the bench
    C((1.32, -.62, .32), .27, .23, .46, 'teal', 10)
    C((1.32, -.62, .57), .18, .18, .05, 'sky2', 10)
    L((1.12, -.68, .42), (.78, -.82, .62), .045, .07, 'teal', 6)     # spout
    C((.74, -.84, .64), .1, .06, .09, 'brass2', 8, (0, math.radians(50), 0))  # rose head
    ring((1.52, -.62, .42), .17, .028, 'teal', rot=(0, math.pi/2, 0), maj=9, mnr=3)
    # potted seedlings in a row, green and hopeful
    for i, x in enumerate((-.95, -.5, -.05)):
        C((x, -.78, .26), .2, .14, .34, 'rose' if i % 2 else 'russet', 9)
        ring((x, -.78, .42), .19, .035, 'cream', maj=7, mnr=3)
        C((x, -.78, .45), .16, .16, .04, 'darkwood', 9)        # soil
        for j in range(2):
            a = j*2.6 + i
            L((x, -.78, .46), (x+.13*math.cos(a), -.78+.11*math.sin(a), .72), .02, .012, 'leaf', 4)
            S((x+.15*math.cos(a), -.78+.13*math.sin(a), .76), (.09, .06, .05), 'grass2', 0)
    lantern(-1.38, -.5, .46, .95, lit=True)
    C((-1.38, -.5, .14), .24, .18, .12, 'stone2', 9)
    tuft(-1.45, .65, .85)

PROPS = [('second_lantern_post', second_lantern_post, "Second lantern post (hero): tall crossing post with twin lanterns on a crossarm -- one lit amber, the second cool pale and unlit-ready beside it, waiting for Wren to light it; dotted small lights at the stone base"),
         ('mended_crossing_rail', mended_crossing_rail, 'Mended crossing rail: weathered old rails spliced with fresh pale mending planks, rope lashings at every joint, pale diagonal brace, spare plank leaning, lit lantern hung on the rail'),
         ('wren_letter_reading_desk', wren_letter_reading_desk, "Wren's letter-reading desk: sloped desk with the hero's blank letter sheet, brass spectacles, teacup, closed blank book below, cushioned stool and a lit candle lantern on a stand beside it"),
         ('picture_book_frame_stand', picture_book_frame_stand, 'Picture-book frame stand: wooden easel holding a brass-framed blank picture-book page (no image shown), closed blank book and open blank spread on the ledge, lit lantern beside it'),
         ('hero_letter_tray', hero_letter_tray, 'Hero letter tray stand: three tiers of blank envelopes with blank wax seals, one hero envelope propped upright on top with a blank seal, streamer and lit lantern beside it'),
         ('crossing_bell_post', crossing_bell_post, 'Crossing bell post: small local brass crossing bell (not the Great Bell) under a pale mended cap roof, rope pull with wooden handle, streamer and lit lantern beside it'),
         ('garden_wall_mended_gate', garden_wall_mended_gate, 'Garden wall mended gate: low friendly stone wall runs with hedge puffs on top, ball-finial gate posts and a pale mended gate swung open, stepping stones through the opening, lit lantern by the gate'),
         ('dewberry_bowl_table', dewberry_bowl_table, 'Dewberry bowl table: round pedestal table with a heaped bowl of purple dewberries and leaves, two cushioned stools, mugs, blank letter resting and a lit lantern on the table'),
         ('companion_swap_bench', companion_swap_bench, 'Companion-swap bench: long bench with cushions under a hook rail hung with cloaks and satchels, blank book, mug and a lit lantern at the bench end'),
         ('chorling_carry_home_perch', chorling_carry_home_perch, 'Chorling carry-home perch: open arch with five small lit hanging lanterns, side perch branches with nest bowls, open swing cushion, berry and water dishes, never caged'),
         ('dawn_horizon_marker', dawn_horizon_marker, 'Dawn horizon marker: stacked marker stones, standing stone with a blank sun-disc carving and plain ray ticks, blank marker plate, streamer pole with dawn streamers blowing east, lit lantern at its foot'),
         ('wren_garden_bench', wren_garden_bench, "Wren's garden bench: cushioned bench with armrests, blank letter resting, mug, teal watering can and a row of potted seedlings, lit lantern beside it")]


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
kit, mat = 'wren_epilogue', 'WrenEpilogueVertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_wren_epilogue.py',
         tri_budget=TRI_BUDGET, props=rows), indent=2) + '\n')
print('DONE', len(all_rows), flush=True)

# Pack to tools/pack_kit_glbs.py format (quantized int8 normals,
# ubyte COLOR_0, no UVs) so reruns stay lean without gltfpack.
def pack_glb(path):
    d = path.read_bytes()
    clen, = struct.unpack_from('<I', d, 12)
    g = json.loads(d[20:20+clen])
    blen, = struct.unpack_from('<I', d, 20+clen)
    buf = d[28+clen:28+clen+blen]
    prim = g['meshes'][0]['primitives'][0]
    def acc(name):
        a = g['accessors'][prim['attributes'][name]] if name != 'indices' else g['accessors'][prim['indices']]
        bv = g['bufferViews'][a['bufferView']]
        off = bv.get('byteOffset', 0) + a.get('byteOffset', 0)
        return a, buf[off:off+bv['byteLength']]
    pa, pos = acc('POSITION'); na, nrm = acc('NORMAL')
    ca, col = acc('COLOR_0'); ia, idx = acc('indices')
    n = pa['count']
    nf = struct.unpack('<%df' % (n*3), nrm[:n*12])
    nq = bytearray()
    for i in range(n):
        for v in nf[i*3:i*3+3]:
            nq.append(max(-127, min(127, round(v*127))) & 0xff)
        nq.append(0)
    cf = struct.unpack('<%df' % (n*3), col[:n*12])
    cq = bytearray()
    for i in range(n):
        for v in cf[i*3:i*3+3]:
            cq.append(max(0, min(255, round(v*255))))
        cq.append(255)
    parts = [(pos[:n*12], 34962, 12), (bytes(nq), 34962, 4),
             (bytes(cq), 34962, 4), (idx, 34963, None)]
    newbuf = bytearray(); views = []
    for data, target, stride in parts:
        view = {'buffer': 0, 'byteOffset': len(newbuf),
                'byteLength': len(data), 'target': target}
        if stride: view['byteStride'] = stride
        views.append(view); newbuf += data
        while len(newbuf) % 4: newbuf.append(0)
    g['bufferViews'] = views
    g['accessors'] = [
        {'bufferView': 0, 'byteOffset': 0, 'componentType': 5126,
         'count': n, 'type': 'VEC3', 'min': pa['min'], 'max': pa['max']},
        {'bufferView': 1, 'byteOffset': 0, 'componentType': 5120,
         'count': n, 'type': 'VEC3', 'normalized': True},
        {'bufferView': 2, 'byteOffset': 0, 'componentType': 5121,
         'count': n, 'type': 'VEC4', 'normalized': True},
        {'bufferView': 3, 'byteOffset': 0, 'componentType': ia['componentType'],
         'count': ia['count'], 'type': 'SCALAR'}]
    prim['attributes'] = {'POSITION': 0, 'NORMAL': 1, 'COLOR_0': 2}
    prim['indices'] = 3
    g['buffers'] = [{'byteLength': len(newbuf)}]
    js = json.dumps(g, separators=(',', ':')).encode()
    js += b' ' * ((4 - len(js) % 4) % 4)
    path.write_bytes(struct.pack('<III', 0x46546C67, 2,
                     12+8+len(js)+8+len(newbuf))
                     + struct.pack('<II', len(js), 0x4E4F534A) + js
                     + struct.pack('<II', len(newbuf), 0x004E4942)
                     + bytes(newbuf))
    return path.stat().st_size


for row in rows:
    row['bytes'] = pack_glb(out / (row['id'] + '.glb'))
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_wren_epilogue.py',
         tri_budget=TRI_BUDGET, props=rows), indent=2) + '\n')
print('PACKED avg_bytes', sum(r['bytes'] for r in rows)//len(rows),
      'avg_tris', sum(r['tris'] for r in rows)//len(rows), flush=True)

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
