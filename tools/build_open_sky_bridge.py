"""Open Sky Bridge kit: Chapter V finale -- long ancient-tech bridge
defence in waves, other trees/floating realms visible, the three cabals
join as ALLIES (Quiet Chorus moss bell, Hollow Hand chalk hand, Court
of Listeners ring-of-ears seal, as friendly standards), Chorlings as
small lights, chapter ends on a light. Defence is cozy: lanterns,
bells, planter barricades, standards -- no gore, no weapons-of-war,
no species villains, Chorlings never caged. Ancient tech is shown
unexplained: blank inlay, no maker marks, no text, and NO open mystery
is answered (Bell maker/crack, energy source, XII, Listener, wall
builder, Chorling origins). Distinct from plains_outerwatch's narrower
ancient bridge segment: this is the wider finale deck + ally standards.
Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_open_sky_bridge.py -- [--sheet /abs/sheet.png]
Writes art/models/open_sky_bridge/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE
vertex-colour material. Palette: sky blue/cream dawn, ancient stone,
brass, moss, chalk white, amber lantern.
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
random.seed(5012)
PAL = dict(sky='7ab8d8', sky2='a8d8ec', dawn='ffd9a0', cream='fff3d0',
           canvas='f0dfb8', paper='fff8e6', stone='a89a80', stone2='8d8272',
           stone3='c4b89e', stone4='6e6558', brass='b08a4c', brass2='d9b06a',
           amber='ffb84e', amber2='ffe6a8', moss='5c9a4c', moss2='9ad67a',
           mossdark='3e6e3a', chalk='f7f5ee', slate='4a4f66', plum='7a5a8a',
           root='6e4a2f', root2='8a6238', bark='5c4028', rope='c8a878',
           soil='7a6248', pink='e88ab0', coral='e07a5a', gold='e3c46a',
           leaf='6ab86a', cloud='eef6fb', cloud2='d8eaf4', silhouette='5a8aa8',
           silhouette2='7aa8c0', russet='c96a3a')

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
def plinth(w=2.6, d=1.9, c='stone2'):
    for z, r, cc, h in ((.05, w/2, c, .1), (.115, w/2-.28, 'stone', .05), (.14, w/2-.5, 'stone3', .03)):
        o = C((0, 0, z), r, r-.1, h, cc, 10)
        o.scale = (1, d/w, 1)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

def cloud_base(w=3.0, d=2.0):
    # soft dawn cloud the silhouette pieces rest on (horizon dressing)
    S((0, 0, .22), (w/2, d/2, .2), 'cloud', 0)
    S((-w*.28, -.15, .22), (w*.3, d*.34, .22), 'cloud2', 0)
    S((w*.3, .12, .24), (w*.32, d*.36, .24), 'cloud', 0)
    S((0, -.35, .28), (w*.34, d*.3, .2), 'dawn', 0)

def lantern(x, y, z, s=1.0, glow='amber'):
    # open-frame answering lantern: brass cap/foot, glowing core, no cage bars across the light
    C((x, y, z+.04*s), .15*s, .12*s, .08*s, 'brass', 7)
    C((x, y, z+.24*s), .115*s, .09*s, .34*s, glow, 7)
    C((x, y, z+.45*s), .16*s, .05*s, .12*s, 'brass2', 7)
    S((x, y, z+.55*s), (.045*s,)*3, 'brass', 0)
    for dx, dy in ((-.13, -.13), (.13, -.13)):
        L((x+dx*s, y+dy*s, z+.05*s), (x+dx*s, y+dy*s, z+.42*s), .016*s, .016*s, 'brass', 4)

def bell(x, y, z, s=1.0, c='brass2'):
    C((x, y, z+.16*s), .19*s, .09*s, .3*s, c, 9)          # bell skirt/body
    S((x, y, z+.33*s), (.1*s, .1*s, .08*s), c, 0)         # crown
    if s >= .5:
        S((x, y, z+.02*s), (.055*s,)*3, 'stone4', 0)      # clapper
    if s >= .7:
        ring((x, y, z+.06*s), .185*s, .025*s, 'brass', maj=8, mnr=2)

def moss_clump(x, y, z, s=1.0):
    S((x, y, z), (.16*s, .12*s, .1*s), 'moss', 0)
    S((x+.11*s, y-.05*s, z+.05*s), (.11*s, .09*s, .08*s), 'moss2', 0)

def flower(x, y, z, c, s=1.0):
    L((x, y, z), (x, y, z+.22*s), .016*s, .012*s, 'mossdark', 4)
    S((x, y, z+.27*s), (.075*s, .075*s, .06*s), c, 0)
    S((x, y-.05*s, z+.29*s), (.035*s,)*3, 'amber2', 0)

def standard_frame(banner_c, trim_c):
    # shared ally-standard frame: stone foot, pole, crossbar, hanging banner facing -Y
    plinth(2.2, 1.6)
    C((0, .15, .32), .42, .3, .38, 'stone2', 9)
    C((0, .15, .55), .3, .24, .14, 'stone3', 9)
    L((0, .15, .45), (0, .15, 3.05), .055, .042, 'bark', 7)
    L((-0.85, .15, 2.82), (0.85, .15, 2.82), .04, .04, 'root2', 6)
    S((-0.88, .15, 2.82), (.07,)*3, 'brass2', 0)
    S((0.88, .15, 2.82), (.07,)*3, 'brass2', 0)
    S((0, .15, 3.16), (.09, .09, .12), 'amber', 0)        # dawn finial light
    B((0, .1, 1.95), (1.3, .07, 1.62), banner_c)           # banner cloth
    B((0, .06, 2.72), (1.34, .06, .12), trim_c)           # top trim
    B((0, .06, 1.2), (1.34, .06, .1), trim_c)             # bottom trim
    for sx in (-1, 1):                                    # side trims + hanging loops
        B((sx*.63, .06, 1.95), (.08, .06, 1.62), trim_c)
        ring((sx*.45, .1, 2.8), .07, .018, 'rope', rot=(0, math.pi/2, 0), maj=8, mnr=3)
    for i in range(5):                                    # fringe tassels
        x = -.52 + i*.26
        C((x, .08, 1.05), .055, .01, .2, trim_c, 5)
    moss_clump(-.55, -.35, .22, .9); moss_clump(.6, -.3, .2, .8)
    lantern(-.95, -.45, .14, .8); lantern(.95, -.45, .14, .8)

# ---------------- Open Sky Bridge kit ----------------
def ancient_bridge_deck_wide():
    # WIDE finale deck segment (distinct from plains_outerwatch's narrow
    # arch segment): broad stone slab, blank brass inlay, kerbs, tapered
    # underside. No maker marks, no text -- ancient tech unexplained.
    B((0, 0, .62), (4.3, 2.7, .34), 'stone2')              # main slab
    B((0, 0, .82), (4.34, 2.74, .1), 'stone')              # deck surface
    for i in range(4):                                     # deck tiles, alternating
        for j in range(2):
            B((-1.58+i*1.05, -.62+j*1.24, .885), (.96, 1.12, .045),
              'stone3' if (i+j) % 2 == 0 else 'stone')
    for sx in (-1, 1):                                     # blank brass inlay rails
        B((0, sx*.98, .92), (4.1, .09, .035), 'brass')
        B((0, sx*.32, .92), (4.1, .05, .03), 'brass2')
    for x in (-1.55, 0, 1.55):                             # blank inlay discs (no marks)
        C((x, 0, .92), .24, .24, .035, 'brass', 12)
        C((x, 0, .945), .15, .15, .03, 'brass2', 12)
        C((x, 0, .96), .06, .06, .03, 'amber', 8)
    for sy in (-1, 1):                                     # kerbs with gaps for standards
        for x in (-1.85, -1.05, 1.05, 1.85):
            B((x, sy*1.28, 1.02), (.68, .2, .3), 'stone3')
            S((x, sy*1.28, 1.2), (.09, .08, .06), 'moss2', 0)
    C((0, 0, .28), 1.5, .55, .56, 'stone4', 4, (0, 0, math.pi/4))  # tapered underside keel
    # scale keel to deck footprint
    keel = bpy.context.object; keel.scale = (1.45, .92, 1)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    for sx in (-1, 1):                                     # underside brass ribs, blank
        B((sx*1.4, 0, .42), (.16, 2.2, .5), 'stone4', (0, sx*.18, 0))
        B((sx*2.05, 0, .6), (.14, 2.4, .34), 'brass')
    moss_clump(-1.95, -1.15, .95, .8); moss_clump(1.95, 1.15, .95, .8)
    lantern(-1.95, -1.05, .9, .7); lantern(1.95, 1.05, .9, .7)

def bridge_pylon_answering_lantern():
    plinth(2.4, 1.9)
    C((0, .1, .45), .62, .48, .62, 'stone2', 9)
    C((0, .1, 1.45), .46, .34, 1.5, 'stone', 9)            # tapered pylon shaft
    C((0, .1, 2.32), .4, .3, .28, 'stone3', 9)
    for z in (.85, 1.5, 2.12):                             # blank brass bands
        ring((0, .1, z), .44-(z-.85)*.07, .04, 'brass', maj=11, mnr=3)
    B((0, -.32, 1.55), (.44, .1, .9), 'stone3')            # blank front panel, no marks
    C((0, -.39, 1.85), .13, .13, .05, 'brass2', 10, (math.pi/2, 0, 0))
    C((0, -.41, 1.85), .06, .06, .04, 'amber', 8, (math.pi/2, 0, 0))
    L((0, .1, 2.45), (0, -.55, 2.95), .05, .04, 'bark', 6) # lantern arm toward camera
    L((0, -.55, 2.95), (0, -.55, 2.62), .018, .018, 'rope', 4)
    lantern(0, -.55, 2.02, 1.15)                           # the answering lantern
    bell(.55, -.35, 2.28, .65)                             # small bell beside it
    L((0, .1, 2.45), (.55, -.35, 2.72), .035, .028, 'root2', 5)
    L((-.2, .1, 2.48), (-.62, .12, 2.48), .03, .026, 'root2', 5)  # banner arm
    B((-.62, .12, 1.95), (.3, .05, 1.1), 'sky')            # dawn banner strip
    B((-.62, .09, 1.42), (.32, .05, .14), 'cream')
    moss_clump(-.6, -.5, .24, 1.0); moss_clump(.65, -.42, .22, .85)
    S((0, -.55, 1.82), (.05,)*3, 'amber2', 0)              # answering light mote
    S((.3, -.7, 1.6), (.035,)*3, 'amber', 0)

def bridge_rail_lantern_post():
    plinth(2.9, 1.7)
    for sx in (-1, 1):                                     # rail runs both ways (tiles)
        L((sx*.18, .25, 1.18), (sx*1.42, .25, 1.18), .045, .04, 'root2', 6)
        L((sx*.18, .25, .78), (sx*1.42, .25, .78), .035, .03, 'bark', 6)
        for x in (.55, 1.05, 1.4):
            L((sx*x, .25, .14), (sx*x, .25, 1.18), .04, .035, 'bark', 6)
            S((sx*x, .25, 1.24), (.055,)*3, 'brass2', 0)
    C((0, .1, .4), .4, .3, .52, 'stone2', 9)               # post foot
    L((0, .1, .55), (0, .1, 1.85), .065, .05, 'bark', 7)
    ring((0, .1, 1.1), .1, .03, 'brass', maj=9, mnr=3)
    moss_clump(-.12, -.08, 1.32, .7)
    L((0, .1, 1.85), (0, -.42, 2.18), .042, .034, 'root2', 6)  # curved arm
    L((0, -.42, 2.18), (0, -.42, 1.95), .016, .016, 'rope', 4)
    lantern(0, -.42, 1.42, 1.0)
    bell(-.42, -.2, 1.62, .55)
    L((0, .1, 1.78), (-.42, -.2, 1.95), .03, .024, 'root2', 5)
    for x, c in ((-.95, 'pink'), (-.7, 'gold'), (.78, 'coral'), (1.08, 'pink')):
        flower(x, -.42, .14, c, .95)
    moss_clump(-1.2, -.5, .2, .85); moss_clump(1.25, -.48, .2, .85)

def ally_standard_quiet_chorus():
    # Quiet Chorus as ALLY: moss-wrapped bell banner, friendly, cozy.
    standard_frame('mossdark', 'moss2')
    bell(0, -.08, 1.78, 1.55)                             # big brass bell emblem
    for x, y, z in ((-.42, -.06, 2.28), (.42, -.06, 2.3), (-.48, -.06, 1.72),
                    (.48, -.06, 1.7), (0, -.1, 2.48), (-.3, -.08, 1.42), (.32, -.08, 1.44)):
        S((x, y, z), (.15, .1, .11), 'moss2' if x else 'moss', 0)  # moss wrapping the bell
    for sx in (-1, 1):                                     # small side bells
        bell(sx*.48, -.06, 2.02, .5)
    ring((0, -.04, 2.02), .52, .035, 'brass2', rot=(math.pi/2, 0, 0), maj=11, mnr=2)

def ally_standard_hollow_hand():
    # Hollow Hand as ALLY: friendly chalk hand raised in greeting on a
    # slate banner, chalk dust dots. No menace, no species coding.
    standard_frame('slate', 'chalk')
    S((0, -.05, 1.88), (.34, .09, .4), 'chalk', 0)         # palm
    fingers = [(-.27, 2.34, .3), (-.1, 2.48, .38), (.09, 2.5, .4), (.27, 2.38, .32)]
    for x, z, ln in fingers:                               # four fingers up
        L((x, -.07, 2.12), (x*1.08, -.07, z), .075, .06, 'chalk', 7)
        S((x*1.08, -.07, z), (.065, .05, .075), 'chalk', 0)
    L((-.3, -.07, 1.82), (-.52, -.07, 2.02), .07, .055, 'chalk', 7)  # thumb out
    S((-.54, -.07, 2.04), (.06, .05, .07), 'chalk', 0)
    S((0, -.13, 1.85), (.16, .04, .2), 'cloud2', 0)        # soft palm shading
    for x, z in ((-.48, 1.45), (-.2, 1.35), (.15, 1.42), (.45, 1.5), (.5, 2.35), (-.52, 2.5)):
        S((x, -.08, z), (.035, .025, .035), 'chalk', 0)    # chalk dust
    bell(0, -.1, 1.28, .45)                                # small ally bell below hand

def ally_standard_court_listeners():
    # Court of Listeners as ALLY: ring of small ears around a BLANK
    # centre (nothing shown inside the ring), cream/sky banner.
    standard_frame('cream', 'sky')
    ring((0, -.05, 2.05), .44, .045, 'brass', rot=(math.pi/2, 0, 0), maj=12, mnr=2)
    C((0, -.02, 2.05), .34, .34, .04, 'paper', 14, (math.pi/2, 0, 0))  # blank centre
    for i in range(8):                                     # ring of small ears
        a = i*math.tau/8 + .2
        x, z = .44*math.cos(a), 2.05+.44*math.sin(a)
        S((x, -.09, z), (.09, .05, .13), 'canvas', 0)       # ear outer
        S((x, -.13, z), (.05, .03, .08), 'pink', 0)        # ear inner
    bell(0, -.08, 1.3, .55)
    S((-.45, -.1, 1.45), (.05,)*3, 'amber', 0); S((.45, -.1, 1.45), (.05,)*3, 'amber', 0)

def planter_barricade():
    # Cozy defence: a flower planter barricade -- blocks a lane with
    # blooms and lanterns, no spikes, no weapons look.
    plinth(3.4, 1.9)
    B((0, 0, .52), (3.0, .85, .68), 'root2')               # planter body
    B((0, 0, .9), (3.12, .97, .12), 'bark')                # rim
    B((0, 0, .95), (2.9, .8, .08), 'soil')
    for sx in (-1, 1):
        B((sx*1.42, 0, .52), (.18, .95, .78), 'stone2')    # stone end caps
        lantern(sx*1.42, -.18, .98, .75)
    for i in range(6):                                     # front plank stripes
        B((-1.22+i*.49, -.45, .52), (.4, .05, .6), 'root' if i % 2 else 'root2')
    cols = ['pink', 'gold', 'coral', 'sky2', 'pink', 'gold', 'coral']
    for i, c in enumerate(cols):
        x = -1.26 + i*.42
        S((x, .08 if i % 2 else -.14, 1.08), (.2, .17, .15), 'leaf' if i % 2 else 'moss', 0)
        flower(x, -.18 if i % 2 else .16, .98, c, 1.15)
        flower(x+.16, .22 if i % 2 else -.26, .98, cols[(i+3) % 7], .85)
    for x in (-.85, 0, .85):                               # little ally pennants in the blooms
        L((x, .3, .95), (x, .3, 1.62), .02, .016, 'bark', 4)
        B((x+.16, .3, 1.5), (.34, .03, .18), 'sky' if x == 0 else ('moss' if x < 0 else 'slate'))
    moss_clump(-1.05, -.68, .2, .9); moss_clump(1.1, -.66, .2, .9)

def bell_defence_chime_frame():
    # Defence by sound: frame of small bells + ribbons, rung to answer
    # waves. Friendly, musical, no weapon look.
    plinth(3.1, 1.8)
    for sx in (-1, 1):
        C((sx*1.3, .12, .3), .34, .25, .36, 'stone2', 9)
        L((sx*1.3, .12, .4), (sx*1.22, .12, 2.35), .06, .048, 'bark', 7)
        S((sx*1.24, -.08, 1.55), (.13, .1, .1), 'moss2', 0)
        lantern(sx*1.3, -.5, .14, .8)
    L((-1.45, .12, 2.38), (1.45, .12, 2.38), .05, .05, 'root2', 7)   # top beam
    L((-1.3, .12, 2.05), (1.3, .12, 2.05), .032, .032, 'bark', 6)    # lower rail
    for sx in (-1, 1):
        S((sx*1.48, .12, 2.38), (.075,)*3, 'brass2', 0)
    sizes = [.62, .85, 1.05, .85, .62]
    for i, s in enumerate(sizes):                          # bell row, biggest centre
        x = -1.0 + i*.5
        L((x, .12, 2.36), (x, .02, 2.36-.28*s), .015, .015, 'rope', 4)
        bell(x, .02, 2.36-.72*s, s)
        B((x+.14*s, -.02, 2.2-.5*s), (.07, .025, .34*s), 'sky' if i % 2 else 'dawn',
          (0, 0, .18 if i % 2 else -.18))                  # ribbons
    for i in range(4):                                     # small chimes on lower rail
        x = -.75 + i*.5
        bell(x, .02, 1.68, .38, 'brass')
    B((0, -.42, .48), (1.9, .42, .1), 'root2')             # bench for the ringer
    for sx in (-1, 1):
        B((sx*.8, -.42, .26), (.12, .34, .36), 'stone2')
    B((-.45, -.42, .58), (.62, .34, .1), 'sky')
    B((.45, -.42, .58), (.62, .34, .1), 'cream')

def horizon_other_tree_cluster():
    # Other trees on the horizon: three distant silhouette trees with
    # tiny answering lights, resting on dawn cloud. Background dressing.
    cloud_base(3.6, 2.1)
    trees = [(-1.15, .35, 1.55, 'silhouette'), (0, .5, 2.15, 'silhouette2'), (1.2, .3, 1.35, 'silhouette')]
    for x, y, h, c in trees:
        C((x, y, .3+h*.32), .3, .13, h*.64, 'stone4', 8)   # trunk
        for dx, dz, r in ((0, 1.0, .62), (-.42, .82, .42), (.42, .86, .45), (0, 1.28, .4)):
            S((x+dx*h*.55, y, .3+h*dz), (r*h*.62, r*h*.42, r*h*.55), c, 0)
        for dx, dz in ((-.3, .95), (.25, 1.1), (0, .78)):  # tiny lights in canopy
            S((x+dx*h*.6, y-.3*h*.5, .3+h*dz), (.05,)*3, 'amber2', 0)
    for x, z in ((-1.7, 1.5), (1.75, 1.25), (.7, 2.6)):    # distant motes
        S((x, -.2, z), (.04,)*3, 'amber', 0)

def floating_realm_islet():
    # A floating realm islet silhouette: grass cap, tapered rock,
    # tiny tree + lantern house, cloud puffs below. Unexplained, cozy.
    S((-.55, .1, .27), (.75, .55, .24), 'cloud', 0)
    S((.6, -.05, .275), (.8, .6, .26), 'cloud2', 0)
    S((0, -.45, .29), (.7, .45, .2), 'cloud', 0)
    C((0, 0, 1.05), .28, 1.25, 1.5, 'stone2', 10)          # inverted rock (wide top)
    C((0, 0, .62), .12, .55, .8, 'stone4', 9)
    S((-.45, -.55, 1.35), (.3, .22, .28), 'stone', 0)
    S((.55, -.45, 1.5), (.26, .2, .24), 'stone3', 0)
    C((0, 0, 1.86), 1.32, 1.18, .2, 'leaf', 12)            # grass cap
    C((0, 0, 1.98), 1.05, .95, .1, 'moss2', 12)
    L((-.55, .25, 1.95), (-.6, .25, 2.75), .07, .045, 'bark', 7)  # tiny tree
    S((-.6, .25, 3.0), (.48, .38, .42), 'moss', 0)
    S((-.95, .15, 2.78), (.3, .24, .28), 'leaf', 0)
    S((-.28, .2, 2.85), (.28, .22, .26), 'moss2', 0)
    B((.52, .28, 2.28), (.62, .55, .55), 'cream')          # lantern house
    C((.52, .28, 2.72), .52, .08, .36, 'russet', 4, (0, 0, math.pi/4))
    B((.52, -.02, 2.28), (.2, .05, .3), 'amber')           # lit window facing camera
    B((.3, -.02, 2.18), (.14, .05, .34), 'root')
    lantern(.95, -.55, 1.98, .7)
    for x, y in ((-.95, -.6), (-.15, -.85), (.35, -.8)):
        flower(x, y, 1.95, 'pink' if x < 0 else 'gold', .8)
    S((1.25, -.3, 1.55), (.045,)*3, 'amber2', 0)           # drifting light
    S((-1.3, -.2, 1.3), (.04,)*3, 'amber', 0)

def dawn_light_beacon():
    # The chapter ends on a light: stepped stone beacon, brass ring,
    # great dawn orb with soft rays, ally pennants below.
    plinth(3.0, 2.2)
    C((0, .1, .42), .95, .78, .56, 'stone2', 11)
    C((0, .1, .82), .72, .56, .34, 'stone', 11)
    C((0, .1, 1.12), .5, .4, .3, 'stone3', 10)
    ring((0, .1, .68), .82, .045, 'brass', maj=13, mnr=3)
    for sx in (-1, 1):                                     # side lanterns + bells
        lantern(sx*1.18, -.45, .14, .9)
        bell(sx*.82, -.3, .95, .55)
        L((sx*.5, .05, 1.25), (sx*.82, -.3, 1.32), .03, .024, 'root2', 5)
    L((0, .1, 1.22), (0, .1, 1.62), .07, .055, 'brass', 7) # orb stem
    ring((0, .1, 2.18), .62, .05, 'brass2', rot=(math.pi/2, 0, 0), maj=12, mnr=2)  # halo ring
    S((0, .02, 2.18), (.46, .4, .46), 'amber2', 0)         # dawn orb
    S((0, -.22, 2.18), (.3, .18, .3), 'dawn', 0)
    S((0, -.36, 2.18), (.16, .1, .16), 'paper', 0)
    for i in range(8):                                     # soft dawn rays
        a = i*math.tau/8 + .39
        x, z = .78*math.cos(a), 2.18+.78*math.sin(a)
        B((x, .06, z), (.3, .05, .1), 'dawn', (0, -a, 0))
    cols = ['moss', 'slate', 'sky', 'cream']               # ally pennants, all together
    for i, c in enumerate(cols):
        x = -.66 + i*.44
        B((x, -.62, .78), (.34, .04, .44), c)
        C((x, -.62, .48), .09, .01, .18, c, 4)
    L((-.95, -.62, 1.02), (.95, -.62, 1.02), .022, .022, 'rope', 5)
    moss_clump(-.95, .45, .24, .9); moss_clump(1.0, .4, .22, .85)
    for x, z in ((-.85, 2.75), (.9, 2.9), (0, 3.25)):
        S((x, -.3, z), (.045,)*3, 'amber2', 0)

def chorling_open_perch_lights():
    # OPEN Chorling perch with small lights (Chorlings as lights,
    # never caged): branch arch, swing, nest, berry dish, light motes.
    plinth(3.0, 2.1)
    for sx in (-1, 1):
        C((sx*1.05, .25, .3), .34, .25, .36, 'stone2', 9)
        L((sx*1.05, .25, .4), (sx*.95, .2, 1.95), .06, .045, 'bark', 7)
    L((-.95, .2, 1.92), (0, .05, 2.3), .045, .038, 'root2', 6)   # arch branch
    L((0, .05, 2.3), (.95, .2, 1.92), .038, .045, 'root2', 6)
    L((-.5, .1, 2.12), (-.85, -.3, 2.45), .028, .018, 'root2', 5)
    L((.45, .1, 2.14), (.8, -.28, 2.42), .028, .018, 'root2', 5)
    for x, y, z, c in ((-.88, -.34, 2.5, 'moss2'), (.83, -.32, 2.47, 'moss'), (0, -.12, 2.42, 'leaf')):
        S((x, y, z), (.16, .12, .14), c, 0)
    for sx in (-1, 1):                                     # open swing
        L((sx*.28, .02, 2.2), (sx*.28, .02, 1.55), .014, .014, 'rope', 4)
    L((-.42, .02, 1.52), (.42, .02, 1.52), .035, .03, 'root2', 6)
    S((0, .02, 1.6), (.24, .17, .1), 'amber', 0)           # swing cushion
    C((-.85, -.55, .42), .36, .3, .6, 'bark', 9)           # nest stump
    C((-.85, -.55, .74), .4, .28, .16, 'canvas', 10)
    ring((-.85, -.55, .84), .35, .08, 'dawn', maj=11, mnr=3)
    C((.85, -.6, .3), .3, .18, .2, 'sky', 10)              # berry dish
    for i in range(5):
        a = i*1.4
        S((.85+.12*math.cos(a), -.6+.12*math.sin(a), .45), (.06,)*3, 'coral', 0)
    lantern(1.25, -.35, .14, .8)
    bell(-1.28, -.3, .95, .5)
    L((-1.02, .15, 1.7), (-1.28, -.3, 1.35), .026, .02, 'root2', 5)
    # Chorling small lights drifting around the open perch
    for x, y, z, s in ((-.55, -.45, 1.95, .07), (.55, -.5, 2.05, .06), (0, -.6, 1.15, .065),
                       (-1.15, -.65, 1.5, .05), (1.2, -.7, 1.7, .055), (.25, -.35, 2.65, .05)):
        S((x, y, z), (s,)*3, 'amber2', 0)
        S((x, y-.05, z), (s*.55,)*3, 'paper', 0)
    moss_clump(-.35, -.75, .2, .85); moss_clump(.4, -.78, .2, .8)
    flower(-.15, -.85, .14, 'pink', .9); flower(.18, -.88, .14, 'gold', .9)

PROPS = [('ancient_bridge_deck_wide', ancient_bridge_deck_wide, 'Ancient bridge deck segment, wide finale span: broad stone slab with alternating deck tiles, blank brass inlay rails and discs (no maker marks), kerbs, tapered underside keel, corner lanterns'),
         ('bridge_pylon_answering_lantern', bridge_pylon_answering_lantern, 'Bridge pylon with answering lantern: tapered stone pylon with blank brass bands and front panel, hanging amber lantern, small bell, dawn banner strip, answering light motes'),
         ('bridge_rail_lantern_post', bridge_rail_lantern_post, 'Bridge rail lantern post: rail runs both ways for tiling, stone-footed post with curved arm, hanging lantern, small bell and flowers at the base'),
         ('ally_standard_quiet_chorus', ally_standard_quiet_chorus, 'Ally standard, Quiet Chorus: moss-dark banner with a big brass bell emblem wrapped in moss clumps, brass ring, side bells, fringe, lanterns at the foot'),
         ('ally_standard_hollow_hand', ally_standard_hollow_hand, 'Ally standard, Hollow Hand: slate banner with a friendly chalk hand raised in greeting, chalk dust dots, small ally bell below, lanterns at the foot'),
         ('ally_standard_court_listeners', ally_standard_court_listeners, 'Ally standard, Court of Listeners: cream banner with a brass ring of eight small ears around a blank centre, ally bells and light below, lanterns at the foot'),
         ('planter_barricade', planter_barricade, 'Planter barricade: cozy flower-filled planter blocking a lane, stone end caps with lanterns, ally pennants among the blooms, no spikes'),
         ('bell_defence_chime_frame', bell_defence_chime_frame, 'Bell defence chime frame: timber frame with a row of five bells (biggest centre), ribbons, small chimes, bench for the ringer, lanterns'),
         ('horizon_other_tree_cluster', horizon_other_tree_cluster, 'Horizon other-tree silhouette cluster: three distant blue-green silhouette trees with tiny answering lights resting on dawn cloud, background dressing'),
         ('floating_realm_islet', floating_realm_islet, 'Floating realm islet silhouette: grass cap and tapered rock over cloud puffs, tiny tree, lantern house with lit window, flowers and drifting lights'),
         ('dawn_light_beacon', dawn_light_beacon, 'Dawn light beacon: stepped stone beacon with brass halo ring and great dawn orb, soft rays, side bells and lanterns, ally pennants below -- the chapter ends on a light'),
         ('chorling_open_perch_lights', chorling_open_perch_lights, 'Open Chorling perch with small lights: branch arch, swing cushion, nest bowl, berry dish, bell and lantern, Chorling light motes drifting around, never caged')]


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
kit, mat = 'open_sky_bridge', 'OpenSkyBridgeVertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_open_sky_bridge.py',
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
