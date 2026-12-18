"""Storm Crown batch 2 kit: 12 cozy storm-weather props for the
Storm Crown region (lowest coverage; complements the existing
stormcrown_story kit -- thunder toll shrine, storm bell post,
lightning rod cluster, rain chain barrel, wind vane post etc. --
without duplicating those kinds; suggested rain-barrel-chain and
lightning-rod-garden were dropped as duplicates of rain_chain_barrel
and lightning_rod_cluster, replaced by rain_gauge_garden and
boot_and_cloak_drying_rack). Cozy storybook, never grim: storm
weather as something the village dresses for, mends kites in, drums
festively through and watches clouds from. Chorlings prominent and
never caged (cloud_watching_perch is open, no door, no bars).
Every chapter ends on a light: lit lanterns throughout, heroed by
dawn_after_storm_marker. NEVER visual-answer open mysteries: no
Bell maker/crack, no energy source (copper is plain decoration, no
charge claim), no XII, no Listener, no wall builder, no Chorling
origins. No species-coded villains. Procedural low-poly GLBs,
primitives only.

Run: blender --background --factory-startup --python tools/build_stormcrown_batch2.py -- [--sheet /abs/sheet.png]
Writes art/models/stormcrown_batch2/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE
vertex-colour material. Palette: slate, wet stone, copper, brass,
lantern amber, teal/rose/russet/gold storm fabrics, cream, heather,
moss grass, puddle blue.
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
random.seed(121860)
PAL = dict(wood='8a6a48', wood2='a8845c', darkwood='5f4630', bark='6e5138',
           pale='e8d3a8', cream='fff3d0', amber='ffb84e', amber2='ffe6a8',
           brass='b08a4c', brass2='d9b06a', copper='b87347', copper2='d99a6a',
           grass='5e8a4a', grass2='86b25e', moss='4a7a52', gold='d9b84e',
           gold2='e8d078', sky='6ab4d9', sky2='c4e2ee', puddle='7ab8d9',
           puddle2='a8d4ec', stone='9a948a', stone2='7d7a72', stone3='b8b2a4',
           slate='5e6e7e', slate2='7e92a4', rope='c8a878', heather='9a6ab0',
           heather2='c09ad0', leaf='5e9448', rose='d98a7a', rose2='eab09a',
           cushion='b85e6a', cushion2='e3c46a', teal='2e7a7a', teal2='3e9a94',
           dark='3a322a', russet='c96a3a', ceramic='7ab0c9', plum='7a4a7e',
           frog='6fae4e', frog2='9ac25e', white='ffffff', cloud='eef2f4',
           cloud2='c9d4dc', orange='e08a3e')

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

def L(a, b, r1, r2, c, n=6):
    a, b = Vector(a), Vector(b); d = b - a
    o = C((a+b)/2, r1, r2, d.length, c, n)
    o.rotation_euler = d.to_track_quat('Z', 'Y').to_euler()
    return o

def ring(p, r, t, c, rot=(0, 0, 0), maj=7, mnr=3):
    bpy.ops.mesh.primitive_torus_add(location=p, rotation=rot, major_radius=r, minor_radius=t,
                                     major_segments=maj, minor_segments=mnr)
    return paint(bpy.context.object, c)

# ---------------- shared helpers ----------------
def ground(w=2.6, d=1.9):
    for z, r, cc, h in ((.05, w/2, 'grass', .1), (.115, w/2-.32, 'grass2', .05)):
        o = C((0, 0, z), r, r-.1, h, cc, 7)
        o.scale = (1, d/w, 1)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

def tuft(x, y, s=1.0):
    for dx, dy, h, c in ((0, 0, .4, 'grass'), (.1, .05, .32, 'gold2')):
        L((x+dx*s, y+dy*s, .1), (x+(dx+.13)*s, y+dy*s, (.1+h)*s), .032*s, .008*s, c, 4)

def heather(x, y, n=3):
    for i in range(n):
        a = i*2.1 + x
        fx, fy = x+.14*math.cos(a), y+.11*math.sin(a)
        B((fx, fy, .2), (.2, .18, .16), 'moss', (0, 0, a))
        B((fx, fy, .32), (.13, .12, .11), 'heather' if i % 2 else 'heather2', (0, 0, a+.6))

def puddle(x, y, rx=.42, ry=.3):
    o = C((x, y, .145), rx, rx, .03, 'puddle', 7)
    o.scale = (1, ry/rx, 1)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    ring((x-.08, y, .165), .13, .014, 'puddle2', maj=6, mnr=3)

def lantern(x, y, z, s=1.0):
    """Lit lantern; z is glass centre. Every chapter ends on a light."""
    C((x, y, z+.29*s), .19*s, .085*s, .16*s, 'brass', 6)
    B((x, y, z+.4*s), (.09*s, .09*s, .09*s), 'brass2', (0, 0, .6))
    S((x, y, z), (.16*s, .14*s, .19*s), 'amber', 0)
    S((x, y-.03*s, z), (.095*s, .085*s, .125*s), 'amber2', 0)
    C((x, y, z-.25*s), .14*s, .105*s, .1*s, 'brass', 6)
    for sx in (-1, 1):
        B((x+sx*.15*s, y, z+.01*s), (.03*s, .03*s, .44*s), 'brass2')

def lantern_on_stone(x, y, s=.95):
    C((x, y, .13), .23, .18, .1, 'stone2', 7)
    lantern(x, y, .44*s+.08, s)

def bunting(a, b, n=5):
    """Festive flag string sagging between two points."""
    a, b = Vector(a), Vector(b)
    prev = None
    cols = ('rose', 'gold2', 'teal2', 'cream', 'heather2')
    for i in range(n+1):
        t = i/n
        p = a.lerp(b, t); p.z -= math.sin(t*math.pi)*.22
        if prev is not None:
            L(prev, p, .013, .013, 'rope', 4)
            mid = (Vector(prev)+p)/2
            C((mid.x, mid.y, mid.z-.11), .085, .012, .2, cols[i % len(cols)], 4,
              rot=(0, 0, math.pi/4))
        prev = tuple(p)

# ---------------- Storm Crown batch 2 kit ----------------
def rain_chime_post():
    ground(2.6, 1.9)
    # post with a rain cap, five hanging chime tubes in copper, brass
    # and ceramic, a striker bead on a cord, puddle catching drips.
    C((0, .25, .16), .4, .31, .26, 'stone2', 7)
    L((0, .25, .2), (0, .25, 2.05), .07, .055, 'darkwood', 7)
    ring((0, .25, 1.15), .09, .027, 'rope', maj=7, mnr=3)
    L((-.78, .25, 1.92), (.78, .25, 1.92), .04, .04, 'darkwood', 6)
    for sx in (-1, 1):
        L((0, .25, 1.55), (sx*.62, .25, 1.9), .028, .022, 'wood', 5)
    C((0, .25, 2.22), .62, .14, .3, 'slate', 7)               # rain cap
    S((0, .25, 2.42), (.07,)*3, 'copper2', 0)                # plain copper finial
    cols = ('copper', 'brass2', 'ceramic', 'copper2', 'teal2')
    for i, c in enumerate(cols):
        x = -.6 + i*.3
        ln = .52 + .14*((i*37) % 3)/2 + (.1 if i == 2 else 0)
        L((x, .18, 1.92), (x, .18, 1.86), .012, .012, 'rope', 4)
        C((x, .18, 1.86-ln/2), .052, .052, ln, c, 7)         # chime tube
        C((x, .18, 1.86-ln-.02), .06, .045, .05, 'brass', 7)
    L((0, .1, 1.86), (0, .02, 1.18), .012, .012, 'rope', 4)  # striker cord
    S((0, .0, 1.1), (.075, .07, .075), 'wood2', 0)
    puddle(-.55, -.55, .48, .32)
    lantern_on_stone(.92, -.5, .9)
    heather(-1.05, .55); tuft(1.1, .6, .85)

def storm_lantern_tripod():
    ground(2.7, 2.0)
    # three splayed legs under a wide rain hood, one big lit lantern
    # hanging in the middle -- a waymarker light for storm paths.
    for i in range(3):
        a = i*math.tau/3 + .5
        fx, fy = .92*math.cos(a), .72*math.sin(a)
        L((fx, fy, .06), (.12*math.cos(a), .1*math.sin(a), 2.02), .05, .04, 'darkwood', 6)
        C((fx, fy, .13), .21, .16, .18, 'stone2', 7)
    ring((0, 0, 1.06), .56, .03, 'rope', maj=7, mnr=3)        # leg brace ring
    C((0, 0, 2.2), .78, .2, .42, 'slate', 7)                  # rain hood
    C((0, 0, 2.02), .8, .72, .09, 'copper', 7)                # hood rim
    S((0, 0, 2.5), (.08,)*3, 'copper2', 0)
    L((0, 0, 2.0), (0, 0, 1.72), .016, .016, 'rope', 4)
    lantern(0, 0, 1.24, 1.45)                                 # hero light
    for i in range(3):                                        # drip chains off hood
        a = i*math.tau/3 + 1.1
        x, y = .72*math.cos(a), .72*math.sin(a)
        L((x, y, 2.0), (x, y, 1.66), .011, .011, 'copper2', 4)
        S((x, y, 1.6), (.045, .045, .06), 'puddle2', 0)       # rain bead
    puddle(.62, -.68, .4, .27)
    heather(-1.12, -.6); tuft(1.15, .62, .85)

def kite_mending_bench():
    ground(2.9, 2.1)
    # work bench with a diamond kite laid out for mending: cross
    # spars, patch squares, tail bows trailing off the edge, spool
    # of string, scissors-ish shears, stool and a lit lantern.
    B((0, .1, .92), (1.9, .85, .09), 'wood2')
    B((0, .1, .84), (1.94, .89, .05), 'darkwood')
    for sx in (-1, 1):
        for sy in (-1, 1):
            B((sx*.82, .1+sy*.32, .42), (.11, .11, .84), 'darkwood')
        B((sx*.82, .1, .22), (.09, .7, .09), 'wood')
    B((0, .1, .3), (1.6, .62, .06), 'wood')                   # low shelf
    C((-.45, .18, .48), .3, .24, .3, 'rope', 7)               # string basket
    S((-.45, .18, .66), (.17, .15, .13), 'cream', 0)
    # kite: flat 4-sided diamond, teal with rose patches
    kite = C((-.28, .12, 1.0), .62, .62, .035, 'teal2', 4)
    kite.scale = (1, .72, 1)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    L((-.28, -.32, 1.03), (-.28, .56, 1.03), .018, .018, 'pale', 4)   # spars
    L((-.9, .12, 1.03), (.34, .12, 1.03), .018, .018, 'pale', 4)
    B((-.5, .3, 1.03), (.24, .2, .025), 'rose', (0, 0, .3))   # patches
    B((-.08, -.08, 1.03), (.2, .17, .025), 'gold2', (0, 0, -.2))
    S((-.28, .12, 1.06), (.06, .055, .05), 'russet', 0)       # bridle knot
    # tail with bows trailing off the bench front
    pts = [(-.28, -.34, .98), (-.2, -.52, .78), (-.34, -.62, .55), (-.22, -.7, .34)]
    for i in range(len(pts)-1):
        L(pts[i], pts[i+1], .013, .013, 'rope', 4)
        mx, my, mz = pts[i+1]
        for sx in (-1, 1):
            C((mx+sx*.07, my, mz+.03), .055, .015, .13, 'rose' if i % 2 else 'gold2', 4,
              rot=(0, sx*1.1, 0))
    # spool + shears on the bench
    C((.68, .38, 1.03), .09, .09, .14, 'cream', 7)
    C((.68, .38, 1.12), .12, .12, .03, 'wood2', 7)
    C((.68, .38, .97), .12, .12, .03, 'wood2', 7)
    L((.62, -.14, .99), (.86, -.3, .99), .02, .008, 'slate2', 4)
    L((.62, -.3, .99), (.86, -.14, .99), .02, .008, 'slate2', 4)
    ring((.56, -.22, .99), .05, .014, 'brass', maj=7, mnr=3)
    C((.55, -.72, .48), .33, .29, .12, 'cushion2', 7)         # stool
    for i in range(3):
        a = i*math.tau/3 + .4
        L((.55+.23*math.cos(a), -.72+.19*math.sin(a), .08),
          (.55+.17*math.cos(a), -.72+.14*math.sin(a), .44), .034, .028, 'darkwood', 5)
    lantern_on_stone(-1.12, -.58, .9)
    heather(1.2, .66)

def wind_sock_mast():
    ground(2.6, 1.9)
    # tall mast with a striped wind sock streaming sideways, guy
    # ropes to stone anchors, a small pennant and a lit lantern.
    C((-.45, .2, .16), .4, .31, .26, 'stone2', 7)
    L((-.45, .2, .2), (-.45, .2, 2.72), .065, .048, 'darkwood', 7)
    ring((-.45, .2, 1.3), .085, .026, 'rope', maj=7, mnr=3)
    ring((-.45, .2, 2.42), .075, .024, 'copper', maj=7, mnr=3)
    L((-.45, .2, 2.56), (.05, .2, 2.56), .032, .028, 'wood2', 6)   # sock arm
    ring((.12, .2, 2.56), .24, .03, 'brass', rot=(0, math.pi/2, 0), maj=7, mnr=3)
    # sock: tapering striped segments streaming +X, drooping a little
    segs = ((.3, .225, 'orange'), (.62, .185, 'cream'), (.9, .145, 'orange'),
            (1.13, .105, 'cream'), (1.31, .07, 'orange'))
    for x, r, c in segs:
        z = 2.56 - (x-.3)*.16
        C((x, .2, z), r, r-.038, .34, c, 8, rot=(0, math.pi/2, 0))
    # pennant above the sock
    L((-.45, .2, 2.72), (-.45, .2, 2.98), .02, .014, 'wood2', 5)
    C((-.22, .2, 2.9), .11, .015, .42, 'teal2', 4, rot=(0, -math.pi/2, 0))
    for gx, gy in ((.75, -.62), (-1.05, -.55)):               # guy ropes
        L((-.45, .2, 2.3), (gx, gy, .18), .013, .013, 'rope', 4)
        C((gx, gy, .14), .19, .145, .2, 'stone3', 7)
    lantern_on_stone(-.95, .62, .88)
    puddle(.55, -.6, .42, .28)
    heather(1.05, .6); tuft(-1.12, -.62, .85)

def puddle_stepping_stones():
    ground(3.1, 2.3)
    # one wide friendly puddle crossed by flat stepping stones,
    # ripple rings, reeds at the edge, a small frog on a stone and
    # a lit lantern on the far bank. Storm weather, made crossable.
    o = C((0, 0, .14), 1.32, 1.32, .035, 'puddle', 7)
    o.scale = (1, .72, 1)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    o = C((-.2, .1, .16), .95, .95, .03, 'puddle2', 7)
    o.scale = (1, .7, 1)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    stones = ((-1.05, -.28, .34), (-.55, .12, .3), (0, -.18, .36),
              (.55, .14, .3), (1.05, -.24, .34))
    for i, (x, y, r) in enumerate(stones):
        C((x, y, .2), r, r-.05, .13, 'stone3' if i % 2 else 'stone', 7)
        ring((x, y, .175), r+.13, .016, 'sky2', maj=7, mnr=3)  # ripple
    # small frog sitting on the middle stone
    S((0, -.18, .36), (.15, .13, .12), 'frog', 0)
    S((0, -.27, .32), (.1, .06, .085), 'cream', 0)
    for sx in (-1, 1):
        S((sx*.085, -.22, .48), (.05, .045, .05), 'frog2', 0)
        S((sx*.085, -.26, .49), (.026, .02, .026), 'dark', 0)
        S((sx*.16, -.14, .28), (.07, .06, .045), 'frog', 0)
    for x, y in ((-1.32, .62), (1.3, .58), (-1.25, -.72)):    # reeds
        for dx, h in ((0, .62), (.11, .48), (-.1, .54)):
            L((x+dx, y, .1), (x+dx+.08, y, .1+h), .022, .008, 'moss', 4)
            S((x+dx+.09, y, .14+h), (.04, .04, .07), 'bark', 0)
    lantern_on_stone(1.28, -.68, .9)
    heather(-1.35, .05, 2)

def thunder_drum_stand():
    ground(2.9, 2.1)
    # festive thunder drum on a stand between two bunting posts --
    # drumming the storm in like a guest, not a weapon. Rope-laced
    # russet shell, cream heads, two padded mallets resting on top.
    for sx in (-1, 1):
        L((sx*1.18, .42, .06), (sx*1.18, .42, 2.02), .05, .042, 'darkwood', 7)
        C((sx*1.18, .42, .13), .24, .18, .2, 'stone2', 7)
        S((sx*1.18, .42, 2.1), (.065,)*3, 'brass2', 0)
    bunting((-1.18, .38, 1.98), (1.18, .38, 1.98), 6)
    for sx in (-1, 1):                                        # stand
        L((sx*.52, -.3, .06), (sx*.34, .05, .78), .045, .038, 'darkwood', 6)
        L((sx*.52, .42, .06), (sx*.34, .05, .78), .045, .038, 'darkwood', 6)
    L((-.44, .06, .42), (.44, .06, .42), .03, .03, 'wood', 6)
    C((0, .05, 1.08), .58, .54, .56, 'russet', 7)             # drum shell
    C((0, .05, 1.38), .56, .56, .05, 'cream', 7)              # top head
    C((0, .05, .79), .54, .54, .05, 'pale', 7)
    ring((0, .05, 1.34), .57, .035, 'darkwood', maj=7, mnr=3)
    ring((0, .05, .83), .56, .035, 'darkwood', maj=7, mnr=3)
    for i in range(8):                                        # rope lacing
        a1 = i*math.tau/8; a2 = a1 + math.tau/16
        L((.58*math.cos(a1), .05+.58*math.sin(a1), 1.32),
          (.57*math.cos(a2), .05+.57*math.sin(a2), .86), .016, .016, 'rope', 4)
    S((0, -.52, 1.08), (.13, .04, .16), 'gold2', 0)           # plain sun emblem
    for sx in (-1, 1):                                        # mallets on the head
        L((sx*.1, -.05, 1.44), (sx*.52, -.34, 1.44), .022, .018, 'wood2', 5)
        S((sx*.58, -.38, 1.46), (.085, .08, .08), 'cushion', 0)
    lantern_on_stone(-.95, -.62, .9)
    puddle(.85, -.62, .38, .26)
    heather(1.22, .72, 2); tuft(-1.28, .7, .8)

def cloud_watching_perch():
    ground(3.0, 2.2)
    # open cloud-watching perch: branch arch carrying soft cloud
    # puffs, an open swing perch and nest bowl for Chorlings (never
    # caged -- no door, no bars), a reclined cushion bench below and
    # small lit lanterns. Watch the storm clouds roll over, cozy.
    for sx in (-1, 1):
        L((sx*1.05, .35, .05), (sx*.96, .35, 1.55), .065, .052, 'bark', 7)
        C((sx*1.05, .35, .14), .28, .21, .24, 'stone2', 7)
        L((sx*.96, .35, 1.52), (sx*.48, .3, 2.06), .05, .038, 'wood', 6)
        L((sx*.48, .3, 2.06), (sx*.05, .28, 2.2), .038, .032, 'wood2', 6)
    for x, z, r, c in ((-.62, 2.18, .34, 'cloud'), (-.2, 2.34, .42, 'cloud'),
                       (.28, 2.36, .4, 'cloud2'), (.68, 2.16, .3, 'cloud'),
                       (0, 2.14, .36, 'cloud2')):             # cloud puffs on arch
        S((x, .3, z), (r, r*.78, r*.62), c, 0)
    L((-1.34, -.05, 1.36), (-.98, .3, 1.3), .038, .026, 'wood2', 6)  # side perch
    C((-1.3, -.07, 1.4), .19, .125, .12, 'rose', 7)           # nest bowl
    ring((-1.3, -.07, 1.48), .17, .042, 'gold2', maj=7, mnr=3)
    S((-1.3, -.07, 1.52), (.1, .085, .07), 'amber', 0)        # warm song-light
    S((-1.3, -.11, 1.54), (.055, .05, .045), 'amber2', 0)
    for sx in (-1, 1):                                        # open swing perch
        L((sx*.24, .26, 2.12), (sx*.24, .26, 1.54), .013, .013, 'rope', 4)
    L((-.32, .26, 1.52), (.32, .26, 1.52), .033, .028, 'wood2', 6)
    S((0, .26, 1.6), (.21, .16, .085), 'cushion2', 0)
    # reclined cushion bench below, tilted back for sky-watching
    B((0, -.42, .34), (1.35, .62, .16), 'wood2', (math.radians(-16), 0, 0))
    B((0, -.46, .44), (1.24, .54, .13), 'teal2', (math.radians(-16), 0, 0))
    B((-.34, -.34, .56), (.5, .4, .14), 'cushion', (math.radians(-16), 0, .06))
    B((.36, -.36, .55), (.46, .38, .13), 'cushion2', (math.radians(-16), 0, -.05))
    for sx in (-1, 1):
        B((sx*.58, -.62, .16), (.1, .1, .32), 'darkwood')
        B((sx*.58, -.2, .26), (.1, .1, .5), 'darkwood')
    for x in (-.78, .82):                                     # mini lanterns
        L((x, .24, 1.86), (x, .2, 1.7), .011, .011, 'rope', 4)
        C((x, .18, 1.63), .12, .055, .1, 'brass', 7)
        S((x, .18, 1.48), (.1, .09, .12), 'amber', 0)
        C((x, .18, 1.33), .09, .068, .065, 'brass', 7)
    puddle(.95, -.72, .36, .24)
    heather(-1.3, .68); tuft(1.32, .7, .85)

def rain_gauge_garden():
    ground(2.6, 1.9)
    # garden rain gauge: funnel into a pale-blue measuring tube with
    # brass measure ticks, a tipping bucket beside it, blank tally
    # board, heather bed and a lit lantern. Measuring the rain,
    # neighbourly and plain -- no claim about where weather comes from.
    C((-.35, .2, .16), .38, .3, .26, 'stone2', 7)
    L((-.35, .2, .2), (-.35, .2, 1.62), .06, .05, 'darkwood', 7)
    C((-.35, .2, 1.86), .13, .42, .34, 'copper', 7)           # funnel, wide mouth up
    ring((-.35, .2, 2.03), .41, .032, 'copper2', maj=7, mnr=3)
    C((-.35, .02, 1.18), .13, .11, .78, 'sky2', 7)            # measuring tube
    C((-.35, .02, .92), .115, .1, .3, 'puddle', 7)            # gathered rain
    C((-.35, .02, 1.6), .15, .13, .07, 'brass', 7)
    C((-.35, .02, .77), .14, .12, .07, 'brass', 7)
    for i in range(4):                                        # measure ticks
        B((-.16, -.02, .92+i*.17), (.13, .025, .03), 'brass2')
    L((-.35, .14, 1.66), (-.35, .05, 1.62), .02, .02, 'copper', 5)
    # tipping bucket on a pivot frame
    for sx in (-1, 1):
        L((.48+sx*.3, .3, .06), (.48+sx*.3, .3, .62), .04, .034, 'wood', 6)
    L((.14, .3, .6), (.82, .3, .6), .026, .026, 'wood2', 5)
    C((.48, .3, .82), .3, .2, .36, 'teal', 8, rot=(math.radians(14), 0, 0))
    ring((.48, .25, 1.0), .29, .03, 'teal2', rot=(math.radians(14), 0, 0), maj=7, mnr=3)
    # blank tally board (nothing written on it)
    L((.72, -.42, .06), (.72, -.42, .92), .04, .034, 'darkwood', 6)
    B((.72, -.42, 1.12), (.56, .05, .44), 'pale')
    B((.72, -.46, 1.12), (.44, .02, .33), 'cream')
    C((.72, -.42, 1.4), .34, .12, .14, 'slate', 7)
    lantern_on_stone(-.95, -.55, .9)
    puddle(.15, -.68, .4, .27)
    heather(1.05, .62); heather(-1.08, .55, 2); tuft(.95, -.7, .8)

def storm_shutter_lean_to():
    ground(3.0, 2.2)
    # lean-to shelter: plank back wall, slanted slate roof, storm
    # shutters swung open, bench and cushion inside, hanging lit
    # lantern, stacked firewood and a drip puddle at the eave.
    for i in range(5):                                        # back planks
        B((-.96+i*.48, .62, .95), (.44, .07, 1.66), 'wood' if i % 2 else 'wood2')
    B((0, .56, 1.62), (2.3, .08, .12), 'darkwood')
    B((0, .56, .34), (2.3, .08, .12), 'darkwood')
    for sx in (-1, 1):
        L((sx*1.08, -.42, .06), (sx*1.08, -.42, 1.5), .055, .047, 'darkwood', 7)
        C((sx*1.08, -.42, .13), .22, .17, .2, 'stone2', 7)
        # open storm shutter: slatted panel swung outward
        for j in range(4):
            B((sx*1.28, -.18+j*.02, .62+j*.3), (.5, .035, .24),
              'teal' if j % 2 else 'teal2', (0, 0, sx*.5))
    B((0, .08, 1.86), (2.5, 1.28, .09), 'slate', (math.radians(17), 0, 0))  # roof
    B((0, -.58, 1.66), (2.66, .1, .1), 'copper', (math.radians(17), 0, 0))  # eave
    for i in range(4):
        B((-.9+i*.6, .1, 1.92), (.12, 1.34, .05), 'slate2', (math.radians(17), 0, 0))
    B((-.25, .28, .52), (1.5, .5, .1), 'wood2')               # bench
    B((-.25, .28, .62), (1.4, .44, .11), 'cushion')
    B((-.72, .34, .76), (.44, .3, .16), 'cushion2', (0, 0, .08))
    for sx in (-1, 1):
        B((-.25+sx*.62, .28, .26), (.1, .42, .44), 'darkwood')
    L((.55, -.34, 1.62), (.55, -.34, 1.44), .013, .013, 'rope', 4)
    lantern(.55, -.34, 1.08, .95)                             # hanging light
    for i, (x, z) in enumerate(((.88, .24), (1.12, .24), (1.0, .44))):  # firewood
        C((x, .38, z), .13, .13, .62, 'bark', 7, rot=(math.pi/2, 0, 0))
        C((x, .06, z), .115, .115, .03, 'pale', 7, rot=(math.pi/2, 0, 0))
    puddle(-.7, -.78, .46, .28)
    heather(-1.32, .7, 2); tuft(1.34, -.72, .8)

def umbrella_stand_cluster():
    ground(2.6, 1.9)
    # umbrella stand by the door that isn't there: one open rose
    # umbrella, two folded ones leaning in a barrel stand, a pair of
    # boots underneath, drip puddle and a lit lantern.
    C((.25, .3, .42), .42, .34, .68, 'wood', 7)               # barrel stand
    ring((.25, .3, .72), .41, .035, 'darkwood', maj=7, mnr=3)
    ring((.25, .3, .2), .37, .03, 'brass', maj=7, mnr=3)
    # open umbrella rising from the stand
    L((.1, .22, .6), (-.08, .1, 1.78), .026, .02, 'darkwood', 6)
    C((-.1, .08, 1.86), .78, .1, .42, 'rose', 7)
    C((-.1, .08, 1.8), .8, .72, .08, 'rose2', 7)              # canopy hem
    S((-.1, .08, 2.12), (.055,)*3, 'brass2', 0)
    for i in range(4):                                        # canopy ribs
        a = i*math.tau/4 + .4
        L((-.1, .08, 2.02), (-.1+.74*math.cos(a), .08+.74*math.sin(a), 1.72),
          .013, .011, 'darkwood', 4)
        B((-.1+.78*math.cos(a), .08+.78*math.sin(a), 1.68), (.07, .07, .1), 'puddle2', (0, 0, a))
    # two folded umbrellas leaning in the stand
    for dx, c, tilt in ((.34, 'teal2', .16), (.52, 'gold2', .3)):
        L((.25+dx*.4, .34, .55), (.25+dx, .3, 1.62), .02, .016, 'darkwood', 5)
        C((.25+dx*.72, .32, 1.24), .13, .035, .85, c, 7, rot=(0, -tilt, 0))
        ring((.25+dx*.86, .31, 1.52), .055, .016, 'brass',
             rot=(0, math.pi/2-tilt, 0), maj=7, mnr=3)
    for sx in (-1, 1):                                        # boots
        B((-.62+sx*.17, -.5, .2), (.19, .24, .34), 'russet')
        B((-.62+sx*.17, -.66, .13), (.19, .2, .13), 'russet')
        B((-.62+sx*.17, -.5, .39), (.21, .26, .06), 'cream')  # boot cuff
    puddle(-.15, -.72, .5, .3)
    lantern_on_stone(1.02, -.52, .9)
    heather(-1.08, .6); tuft(1.12, .62, .85)

def boot_and_cloak_drying_rack():
    ground(2.9, 2.1)
    # drying rack after the rain: A-frame with two storm cloaks and
    # mittens hung to dry, boots up on pegs, drip puddle below and a
    # lit lantern. The storm, hung up and done with.
    for sx in (-1, 1):
        L((sx*1.05, -.34, .06), (sx*1.05, .3, 1.72), .05, .042, 'darkwood', 6)
        L((sx*1.05, .72, .06), (sx*1.05, .3, 1.72), .05, .042, 'darkwood', 6)
        C((sx*1.05, -.34, .13), .21, .16, .18, 'stone2', 7)
        C((sx*1.05, .72, .13), .21, .16, .18, 'stone3', 7)
    L((-1.16, .3, 1.68), (1.16, .3, 1.68), .04, .04, 'darkwood', 6)   # top bar
    L((-1.16, -.02, .92), (1.16, -.02, .92), .03, .03, 'wood', 6)     # low bar
    for x, c, c2 in ((-.62, 'teal', 'teal2'), (.28, 'russet', 'rose')):
        # cloak: flattened cone body, hood, clasp, hem band
        cloak = C((x, .28, 1.08), .42, .15, 1.06, c, 7)
        cloak.scale = (1, .52, 1)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
        S((x, .26, 1.68), (.19, .15, .17), c2, 0)             # hood
        S((x, .08, 1.5), (.05, .035, .05), 'brass2', 0)       # clasp
        hem = C((x, .28, .58), .43, .4, .09, c2, 7)
        hem.scale = (1, .52, 1)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
        L((x, .3, 1.68), (x, .28, 1.8), .014, .014, 'rope', 4)
    for x, c in ((-.12, 'gold2'), (.78, 'heather2')):         # mittens on the bar
        for sx in (-1, 1):
            L((x+sx*.09, .3, 1.68), (x+sx*.09, .28, 1.5), .011, .011, 'rope', 4)
            B((x+sx*.09, .26, 1.38), (.15, .1, .24), c, (0, 0, sx*.15))
            B((x+sx*.17, .24, 1.36), (.07, .06, .11), c, (0, 0, sx*.5))  # thumb
    for i, x in enumerate((-.78, -.42, .52, .88)):            # boots on low pegs
        L((x, -.02, .92), (x, -.16, .92), .02, .02, 'wood2', 5)
        B((x, -.2, .72), (.17, .2, .36), 'bark' if i % 2 else 'russet')
        B((x, -.2, .92), (.19, .22, .06), 'cream')
    puddle(-.25, -.62, .52, .3)
    lantern_on_stone(1.18, -.62, .88)
    heather(-1.28, .72, 2); tuft(1.3, .74, .8)

def dawn_after_storm_marker():
    ground(2.8, 2.1)
    # dawn-after-storm marker: a stone post with a big lit lantern
    # (the chapter ends on a light), a small rainbow arc of coloured
    # beads over it, plain gold sun disc rising behind, bunting,
    # flowers and a puddle catching the light. Hope, plainly.
    C((0, .3, .18), .52, .42, .3, 'stone2', 7)
    B((0, .3, .78), (.34, .3, .96), 'stone')
    B((0, .3, 1.3), (.44, .38, .1), 'stone3')
    for i in range(3):                                        # mossy steps
        C((-.55+i*.12, -.28-i*.2, .16), .3-i*.04, .26-i*.04, .12, 'stone3', 7)
    S((0, .55, 1.98), (.5, .1, .5), 'gold2', 0)               # plain sun disc
    S((0, .53, 1.98), (.36, .09, .36), 'amber2', 0)
    lantern(0, .05, 1.62, 1.35)                               # hero light
    L((0, .28, 1.32), (0, .12, 1.38), .03, .026, 'darkwood', 5)
    # rainbow bead arc over the marker
    cols = ('rose', 'orange', 'gold2', 'grass2', 'sky', 'heather2')
    for i, c in enumerate(cols):
        r = 1.02 - i*.09
        for j in range(5):
            a = math.radians(22 + j*34)
            B((r*math.cos(a), .42, .72 + r*math.sin(a)), (.11, .07, .11), c, (0, 0, a))
    for sx in (-1, 1):                                        # bunting posts
        L((sx*1.22, -.32, .06), (sx*1.22, -.32, 1.34), .042, .036, 'darkwood', 6)
        C((sx*1.22, -.32, .13), .2, .15, .18, 'stone3', 7)
    bunting((-1.22, -.32, 1.3), (0, -.18, 1.42), 4)
    bunting((0, -.18, 1.42), (1.22, -.32, 1.3), 4)
    puddle(.62, -.72, .44, .28)
    S((.62, -.72, .18), (.12, .09, .025), 'amber', 0)         # light in the puddle
    heather(-1.15, .62, 2); tuft(-1.25, -.7, .85)

PROPS = [('rain_chime_post', rain_chime_post, "Rain chime post: darkwood post under a slate rain cap with five hanging chime tubes in copper, brass and ceramic, striker bead on a cord, drip puddle and lit lantern beside it"),
         ('storm_lantern_tripod', storm_lantern_tripod, 'Storm lantern tripod: three splayed legs under a wide slate rain hood with copper rim, one big lit lantern hanging in the middle, rain beads on drip chains, puddle below'),
         ('kite_mending_bench', kite_mending_bench, 'Kite mending bench: work bench with a teal diamond kite laid out for mending, cross spars, rose and gold patches, bow tail trailing off the edge, string spool and shears, stool and lit lantern'),
         ('wind_sock_mast', wind_sock_mast, 'Wind sock mast: tall mast with an orange and cream striped wind sock streaming sideways, teal pennant, guy ropes to stone anchors, puddle and lit lantern'),
         ('puddle_stepping_stones', puddle_stepping_stones, 'Puddle stepping stones: one wide friendly puddle crossed by five flat stepping stones with ripple rings, reeds at the edge, a small frog sitting on the middle stone, lit lantern on the far bank'),
         ('thunder_drum_stand', thunder_drum_stand, 'Thunder drum stand: festive rope-laced russet drum with cream heads and a plain sun emblem on a stand between two bunting posts, two padded mallets resting on the head, lit lantern beside it'),
         ('cloud_watching_perch', cloud_watching_perch, 'Cloud watching perch: open branch arch carrying soft cloud puffs, open swing perch and nest bowl with warm song-light for Chorlings (never caged), reclined cushion bench below, small lit lanterns'),
         ('rain_gauge_garden', rain_gauge_garden, 'Rain gauge garden: copper funnel into a pale-blue measuring tube with brass ticks and gathered rain, tipping bucket on a pivot frame, blank tally board, heather bed and lit lantern'),
         ('storm_shutter_lean_to', storm_shutter_lean_to, 'Storm shutter lean-to: plank shelter with slanted slate roof and copper eave, teal storm shutters swung open, cushioned bench inside, hanging lit lantern, stacked firewood and drip puddle'),
         ('umbrella_stand_cluster', umbrella_stand_cluster, 'Umbrella stand cluster: barrel stand with one open rose umbrella and two folded umbrellas leaning in it, a pair of russet boots underneath, drip puddle and lit lantern'),
         ('boot_and_cloak_drying_rack', boot_and_cloak_drying_rack, 'Boot and cloak drying rack: A-frame rack with teal and russet storm cloaks and mittens hung to dry, boots up on pegs, drip puddle below and a lit lantern'),
         ('dawn_after_storm_marker', dawn_after_storm_marker, 'Dawn after storm marker: stone post with a big lit lantern (the chapter ends on a light), rainbow bead arc overhead, plain gold sun disc rising behind, bunting, flowers and a puddle catching the light')]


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
kit, mat = 'stormcrown_batch2', 'StormCrownBatch2Vertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_stormcrown_batch2.py',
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
