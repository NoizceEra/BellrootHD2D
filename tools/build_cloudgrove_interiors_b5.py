"""Cloudgrove interiors batch 5: 2 area-specific owl/sky props per
room (aether_windhouse Aetherfern Windhouse, starweft_lens
Starweft Lens Tower, nimbus_camp Nimbus Wayfarer's Camp, perch
Perch Inn, kitefen Kitefen Atelier, zephyr Zephyr Observatory),
distinct from the hinterland_b2 / cloudgrove / thin-room props
already in these rooms; placed in-room by
scripts/cloudgrove_b5_interior_props.gd in the same slice. Lean
by design (quality ratchet): chunky silhouettes, low segment
counts, target <650 tris/prop; packs to the
tools/pack_kit_glbs.py format in-script (quantized normals/
COLOR_0, no UVs). Blank labels/maps/charts/pages only (no text/
numerals), weather fixed per region, no player weather bells.
Run: blender --background --factory-startup --python tools/build_cloudgrove_interiors_b5.py -- [--sheet /abs/sheet.png]
Writes art/models/cloudgrove_interiors_b5/ (+MANIFEST.json). Z up, -Y faces
game camera, pivot base centre, metres, interior scale (<=2.2m tall),
one mesh + ONE vertex-colour material (COLOR_0 only).
"""
import bpy, bmesh, math, json, sys, random, struct
from pathlib import Path
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[1]
args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
sheet_path = None
if "--sheet" in args:
    i = args.index("--sheet"); sheet_path = Path(args[i + 1])
TRI_BUDGET = 1500
random.seed(12241)
PAL = dict(darkwood='4a3620', wood='9a7a52', palewood='c8a878', rope='c8a878',
           paper='fff8e6', cream='f5e6c4', brass='b08a4c', iron='4a4f58',
           stone='8a8f96', stonedark='5c6068', gold='e8b84e', gold2='ffe2a0',
           marsh='a7dd77', marshdeep='4a8a5e', reed='7ab87a', lily='5ec98a',
           amber='f4bf71', amberdeep='c96a3a', feather='8a6a42', feather2='c9a86a',
           glass='9ee7ff', glassdeep='3a8ab8', frost='e8f4f8', mist='c8e8f4',
           ember='ff905f', emberdeep='c94a2a', coal='2e2a30', tonic='e87a3a',
           star='c8b4ff', stardeep='5a4a9a', night='2a3558', moon='f2e8c9',
           root='ded5f4', rootdeep='6a5a8a', shard='9a7ae8', glow='ffe9b0',
           court='916b52', courtgold='efca85', exchange='b88b55',
           exchangegold='ead2a3', saffron='e0a83c', foundry='5f9294',
           foundrygold='e8bc78', conservatory='75975d',
           conservatorygold='e2c2d0', leaf='7ab87a', leafdeep='4a8a5e',
           petal='e2a8c8', petalgold='f2d492', soil='5a4632',
           embassy='8076a6', embassygold='d9bcdd', bannerblue='849cba',
           freight='aa7846', freightgold='edcb7b',
           hearth='688d77', hearthgold='efcf8e', guildhall='557f8b',
           guildhallgold='e8d9a8', archive='8b729e', archivegold='e6d3f2',
           copper='b87333', lapis='3a5a9a', lapisdeep='24365e', sky='9fdfe8',
           kite='3aa8a0', kitedeep='2a6a7a', violet='8a7ae8',
           owl='8a6a4a', owlpale='e8dcc0', lens='bfe8ff',
           shell='e8d9b8', shelldeep='b89a6a', turtle='6a9a72',
           turtledeep='3f6a4e', dye='3a8a9a', dyedeep='2a5a7a',
           sail='f0e6cc', ink='2e3a5a', silver='c8d4dc')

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

def L(a, b, r1, r2, c, n=5):
    a, b = Vector(a), Vector(b); d = b - a
    o = C((a+b)/2, r1, r2, d.length, c, n)
    o.rotation_euler = d.to_track_quat('Z', 'Y').to_euler()
    return o

def ring(p, r, t, c, rot=(0, 0, 0), maj=9, mnr=2):
    bpy.ops.mesh.primitive_torus_add(location=p, rotation=rot, major_radius=r, minor_radius=t,
                                     major_segments=maj, minor_segments=mnr)
    return paint(bpy.context.object, c)

# ---- shared lean helpers ----
def lantern(x, y, z, s=1.0, glow='glow', cap='darkwood'):
    C((x, y, z+.22*s), .15*s, .07*s, .13*s, cap, 6)
    S((x, y, z), (.13*s, .11*s, .16*s), glow, 0)
    C((x, y, z-.2*s), .11*s, .09*s, .08*s, cap, 6)

def feather(x, y, z, h=.45, c='feather2', lean=0.0):
    L((x, y, z), (x+lean, y, z+h), .013, .007, 'feather', 4)
    S((x+lean*.6, y, z+h*.62), (.05, .016, h*.34), c, 0)

def jar(x, y, z, c, s=1.0, lid='gold'):
    C((x, y, z+.13*s), .085*s, .072*s, .26*s, c, 6)
    C((x, y, z+.28*s), .088*s, .088*s, .045*s, lid, 6)

def book(x, y, z, c, w=.32, d=.24, yaw=0.0):
    B((x, y, z+.03), (w, d, .06), c, (0, 0, yaw))
    B((x, y, z+.035), (w*.9, d*.88, .045), 'paper', (0, 0, yaw))

def cushion(x, y, z, c, s=.3):
    S((x, y, z), (s, s*.9, s*.4), c, 0)

def stool(x, y, c):
    C((x, y, .45), .26, .26, .08, 'wood', 7)
    C((x, y, .51), .23, .23, .05, c, 7)
    for i in range(3):
        a = i*math.tau/3 + .4
        L((x+.16*math.cos(a), y+.16*math.sin(a), .42),
          (x+.21*math.cos(a), y+.21*math.sin(a), 0), .03, .026, 'darkwood', 5)

def frame(w=2.1, h=2.0, c='darkwood'):
    for sx in (-1, 1):
        L((sx*w/2, .28, 0), (sx*w/2, .28, h), .045, .04, c, 5)
        L((sx*w/2, -.42, 0), (sx*w/2, .28, h*.55), .03, .026, 'wood', 5)
    L((-w/2-.08, .28, h+.03), (w/2+.08, .28, h+.03), .038, .038, c, 5)

def bench(w=2.2, top='wood', front='darkwood'):
    B((0, .05, .86), (w, .9, .09), top)
    for sx in (-1, 1):
        B((sx*(w/2-.14), .05, .42), (.12, .78, .84), front)
    B((0, -.34, .46), (w-.3, .04, .6), front)


# ---- extra frog helpers ----
def kettle(x, y, z, s=1.0, c='copper'):
    S((x, y, z+.22*s), (.24*s, .22*s, .2*s), c, 0)
    C((x, y, z+.42*s), .1*s, .13*s, .08*s, 'darkwood', 7)
    S((x, y, z+.5*s), (.05*s,)*3, 'gold', 0)
    L((x+.18*s, y, z+.28*s), (x+.38*s, y, z+.44*s), .045*s, .028*s, c, 5)   # spout
    ring((x-.05*s, y, z+.5*s), .17*s, .022*s, 'iron', rot=(0, math.radians(90), 0), maj=7)

def lilypad(x, y, z, s=1.0, c='lily'):
    C((x, y, z), .3*s, .34*s, .045*s, c, 9)
    C((x+.1*s, y-.05*s, z+.07*s), .02*s, .09*s, .13*s, 'petal', 6)          # lily bud
    S((x+.1*s, y-.05*s, z+.15*s), (.045*s,)*3, 'gold', 0)

def reed(x, y, z, h=.8, lean=0.0):
    L((x, y, z), (x+lean, y, z+h), .02, .013, 'reed', 5)
    C((x+lean, y, z+h+.09), .045, .03, .2, 'feather', 6)                   # cattail head

def quilt_panel(x, y, z, w, h, cols):
    B((x, y, z), (w, .045, h), cols[0])
    for i, c in enumerate(cols[1:]):
        B((x-w/2+w*(i+.5)/len(cols[1:]), y-.035, z), (w/len(cols[1:])-.03, .03, h*.82), c)

def crock(x, y, z, s=1.0, c='amberdeep'):
    C((x, y, z+.3*s), .3*s, .24*s, .6*s, c, 8)
    C((x, y, z+.63*s), .26*s, .26*s, .07*s, 'cream', 8)                     # cloth lid
    ring((x, y, z+.58*s), .27*s, .02*s, 'rope', maj=8)
    S((x, y, z+.7*s), (.07*s,)*3, 'lily', 0)

def basket(x, y, z, s=1.0, fill='amber'):
    C((x, y, z+.2*s), .24*s, .34*s, .4*s, 'palewood', 7)
    ring((x, y, z+.4*s), .34*s, .025*s, 'darkwood', maj=8)
    for dx, dy in ((-.13, 0), (.12, .06)):
        S((x+dx*s, y+dy*s, z+.44*s), (.13*s, .12*s, .1*s), fill, 0)

def gear(x, y, z, r=.3, c='brass'):
    C((x, y, z), r, r, .09, c, 10, (math.radians(90), 0, 0))
    for i in range(6):
        a = i*math.tau/6
        B((x+(r+.05)*math.cos(a), y, z+(r+.05)*math.sin(a)), (.13, .09, .13), c, (0, -a, 0))
    C((x, y-.03, z), .09, .09, .12, 'darkwood', 7, (math.radians(90), 0, 0))


# ---- extra turtle helpers ----
def shell_dome(x, y, z, s=1.0, c='shell'):
    S((x, y, z+.1*s), (.3*s, .24*s, .16*s), c, 0)
    for i in (-1, 0, 1):
        B((x+i*.13*s, y, z+.24*s), (.05*s, .34*s, .04*s), 'shelldeep')
    C((x, y, z+.02*s), .3*s, .32*s, .05*s, 'turtledeep', 8)

def scroll(x, y, z, length=.7, c='paper', yaw=0.0):
    dx, dy = math.cos(yaw)*length/2, math.sin(yaw)*length/2
    L((x-dx, y-dy, z), (x+dx, y+dy, z), .055, .055, c, 6)
    S((x-dx, y-dy, z), (.05,)*3, 'shelldeep', 0)
    S((x+dx, y+dy, z), (.05,)*3, 'shelldeep', 0)

def barrel(x, y, z, s=1.0, c='wood'):
    C((x, y, z+.3*s), .26*s, .23*s, .6*s, c, 8)
    ring((x, y, z+.14*s), .265*s, .022*s, 'iron', maj=8)
    ring((x, y, z+.48*s), .25*s, .022*s, 'iron', maj=8)
    C((x, y, z+.61*s), .22*s, .22*s, .04*s, 'palewood', 8)

def press_screw(x, y, z0, z1, c='brass'):
    C((x, y, (z0+z1)/2), .055, .055, z1-z0, c, 7)
    L((x-.24, y, z1), (x+.24, y, z1), .024, .024, 'darkwood', 5)
    S((x-.26, y, z1), (.045,)*3, 'shell', 0)
    S((x+.26, y, z1), (.045,)*3, 'shell', 0)


# ---- aether_windhouse: Aetherfern Windhouse (Cirrus, sailwright) ----
def aether_gust_threading_wheel():
    bench(2.0, 'wood', 'kitedeep')
    for sx in (-1, 1):                                                # wheel uprights
        L((sx*.62, .3, .9), (sx*.62, .3, 1.55), .04, .036, 'darkwood', 5)
    ring((0, .26, 1.55), .56, .045, 'palewood', rot=(math.radians(90), 0, 0), maj=10)
    ring((0, .26, 1.55), .38, .028, 'kite', rot=(math.radians(90), 0, 0), maj=9)
    for i in range(6):                                                # spokes
        a = i*math.tau/6 + .3
        L((0, .26, 1.55), (.54*math.cos(a), .26, 1.55+.54*math.sin(a)), .022, .018, 'darkwood', 4)
    S((0, .22, 1.55), (.09, .07, .09), 'brass', 0)                    # hub
    for i, x in enumerate((-.72, -.38, .55)):                         # thread spools
        C((x, -.28, 1.02), .11, .11, .24, ('sky', 'violet', 'amber')[i], 7)
        C((x, -.28, 1.16), .14, .14, .04, 'darkwood', 7)
    L((-.38, -.28, 1.1), (-.2, .1, 1.35), .008, .007, 'sky', 4)       # loose gust-thread
    L((.55, -.28, 1.1), (.3, .12, 1.3), .008, .007, 'amber', 4)
    feather(.88, .3, .9, .5, 'sky', .08)
    cushion(-.1, -.72, .14, 'kite', .27); reed(-.98, .36, 0, .8, -.05)

def aether_spar_bending_jig():
    bench(2.0, 'palewood', 'darkwood')
    pts = [(-.85, .1, 1.02), (-.45, .1, 1.3), (0, .1, 1.42), (.45, .1, 1.3), (.85, .1, 1.02)]
    for a, b in zip(pts, pts[1:]):                                    # spar bent in arc
        L(a, b, .045, .04, 'wood', 6)
    for x in (-.62, 0, .62):                                          # jig clamps + pegs
        B((x, .1, .98), (.16, .3, .18), 'iron')
        C((x, -.14, 1.06), .035, .035, .2, 'brass', 6, (math.radians(90), 0, 0))
    for i in range(3):                                                # spare straight spars
        L((.78+i*.1, .34, .9), (.9+i*.08, .4, 1.85), .028, .02, 'palewood', 5)
    for i, x in enumerate((-.7, -.42, -.15)):                         # shaving curls
        ring((x, -.38, .94), .07, .02, 'cream', rot=(math.radians(90), 0, .4*i), maj=7)
    jar(.35, -.35, .9, 'amber', .8, 'darkwood')                       # spar varnish
    cushion(.25, -.72, .14, 'violet', .26)

# ---- starweft_lens: Starweft Lens Tower (Vesper, sky observer) ----
def starweft_moonphase_dial_stand():
    bench(1.95, 'wood', 'stardeep')
    for sx in (-1, 1):
        L((sx*.55, .3, .9), (sx*.55, .3, 1.5), .04, .036, 'darkwood', 5)
    C((0, .3, 1.52), .62, .62, .07, 'night', 11, (math.radians(90), 0, 0))  # dial disc
    ring((0, .25, 1.52), .62, .035, 'gold', rot=(math.radians(90), 0, 0), maj=11)
    for i, x in enumerate((-.44, -.22, 0, .22, .44)):                 # moon phases, no numerals
        S((x, .22, 1.52), (.085, .04, .085), 'moon', 0)
        if i in (0, 4):
            S((x+.045, .2, 1.52), (.07, .035, .075), 'night', 0)
        if i in (1, 3):
            S((x+.06, .2, 1.52), (.05, .035, .07), 'night', 0)
    for i in range(5):                                                # star studs
        a = .5 + i*math.tau/5
        S((.5*math.cos(a), .22, 1.52+.5*math.sin(a)), (.035,)*3, 'gold2', 0)
    L((.68, -.2, .95), (.68, -.2, 1.25), .025, .022, 'brass', 5)       # crank
    L((.68, -.2, 1.25), (.82, -.2, 1.25), .02, .018, 'darkwood', 4)
    book(-.55, -.32, .9, 'stardeep', .5, .36, .08)                    # blank observation log
    jar(.45, .32, .9, 'sky', .75, 'gold')
    cushion(0, -.72, .14, 'star', .26)

def starweft_prism_spectroscope_bench():
    bench(2.0, 'wood', 'lapisdeep')
    C((-.55, .05, 1.22), .3, .3, .34, 'lens', 3, (math.radians(90), 0, math.radians(30)))  # prism
    B((-.55, .05, .98), (.5, .4, .12), 'darkwood')                    # prism mount
    L((-.95, -.35, 1.3), (-.68, -.05, 1.24), .02, .014, 'gold2', 4)   # incoming beam
    for i, c in enumerate(('ember', 'amber', 'marsh', 'sky', 'violet')):  # split spectrum
        L((-.42, -.02, 1.22), (.55, -.3+i*.14, 1.02+i*.1), .013, .009, c, 4)
    B((.68, 0, 1.18), (.08, .62, .62), 'paper')                       # blank spectrum screen
    B((.68, 0, .92), (.3, .5, .08), 'darkwood')
    for i, x in enumerate((-.85, -.2)):                               # skydew sample phials
        jar(x, .34, .9, ('glass', 'star')[i], .7, 'silver')
    feather(.2, -.42, .9, .42, 'owlpale', -.06)
    cushion(-.25, -.72, .14, 'lapis', .26); reed(.98, .36, 0, .8, .05)

# ---- nimbus_camp: Nimbus Wayfarer's Camp (Lark, cartographer) ----
def nimbus_altitude_barometer_post():
    B((0, .05, .18), (1.5, .8, .36), 'darkwood')                      # crate base
    B((-.35, -.3, .5), (.6, .45, .3), 'wood', (0, 0, .06))            # chart crate
    L((.25, .25, .3), (.25, .25, 2.0), .05, .042, 'darkwood', 6)      # post
    for i, (z, c) in enumerate(((1.72, 'cream'), (1.28, 'sky'))):     # gauge dials
        C((.25, .16, z), .24, .24, .06, c, 9, (math.radians(90), 0, 0))
        ring((.25, .13, z), .24, .028, 'brass', rot=(math.radians(90), 0, 0), maj=9)
        L((.25, .11, z), (.25+.15*math.cos(.8+i), .11, z+.15*math.sin(.8+i)), .014, .01, 'emberdeep', 4)
    B((.52, .25, 1.98), (.5, .04, .2), 'amber', (0, 0, -.18))         # altitude pennant
    L((-.05, .05, 1.85), (-.05, .05, 1.1), .008, .007, 'rope', 4)     # plumb line
    C((-.05, .05, 1.0), .02, .07, .18, 'brass', 6)                    # plumb bob
    L((-.05, .25, 1.85), (.25, .25, 1.85), .025, .022, 'darkwood', 4)
    scroll(-.55, -.15, .72, .65, 'cream', .1)                         # rolled route chart
    cushion(-.55, -.68, .14, 'amber', .26)

def nimbus_waypoint_pennant_rack():
    frame(1.95, 1.9, 'darkwood')
    L((-.88, .05, 1.62), (.88, .05, 1.62), .026, .026, 'palewood', 5)  # pennant rail
    for i, x in enumerate((-.66, -.33, 0, .33, .66)):                 # waypoint pennants
        L((x, .05, 1.62), (x, .05, 1.28), .016, .014, 'darkwood', 4)
        B((x+.13, .05, 1.44), (.3, .03, .2), ('ember', 'amber', 'kite', 'sky', 'violet')[i], (0, 0, -.12))
    B((0, .12, .62), (1.7, .5, .07), 'wood')                          # chart-tube shelf
    for i, x in enumerate((-.55, -.18, .2, .58)):                     # chart tubes
        C((x, .05, .92), .09, .09, .52, ('cream', 'sail', 'sky', 'paper')[i], 7)
        C((x, .05, 1.2), .095, .095, .05, 'copper', 7)
    basket(-.6, -.62, 0, .85, 'amber'); cushion(.55, -.66, .14, 'kite', .26)

# ---- perch: The Perch Inn ----
def perch_traveler_cloak_peg_rail():
    frame(1.95, 1.95, 'darkwood')
    L((-.9, .1, 1.7), (.9, .1, 1.7), .032, .032, 'wood', 5)           # peg rail
    for i, x in enumerate((-.6, 0, .6)):                              # traveler cloaks
        C((x, .12, 1.7), .03, .03, .22, 'brass', 5, (math.radians(90), 0, 0))
        S((x, .02, 1.08), (.3, .13, .58), ('lapis', 'emberdeep', 'kitedeep')[i], 0)
        S((x, .0, 1.62), (.17, .13, .16), ('lapisdeep', 'amberdeep', 'kite')[i], 0)  # hood
        B((x+.2, -.06, 1.25), (.1, .04, .55), ('amber', 'sky', 'violet')[i], (0, 0, .08))  # scarf
    C((.88, .05, 1.78), .2, .2, .04, 'feather', 8)                    # traveler hat
    S((.88, .05, 1.86), (.12, .11, .09), 'feather2', 0)
    for i, x in enumerate((-.45, -.15, .35)):                         # boot pairs below
        B((x, -.45, .14), (.13, .3, .28), 'darkwood')
        B((x+.18, -.45, .14), (.13, .3, .28), 'feather')
    cushion(.7, -.68, .14, 'owl', .26)

def perch_night_sky_tea_trolley():
    B((0, 0, .92), (1.9, .85, .08), 'wood')                           # trolley top
    B((0, 0, .42), (1.7, .7, .06), 'darkwood')                        # lower tier
    for sx in (-1, 1):
        for sy in (-1, 1):
            L((sx*.85, sy*.35, .45), (sx*.85, sy*.35, .9), .03, .028, 'darkwood', 5)
            ring((sx*.85, sy*.38, .2), .19, .035, 'iron', rot=(0, math.radians(90), 0), maj=7)
    L((-.95, 0, .92), (-1.02, 0, 1.18), .025, .022, 'brass', 4)       # push handle
    L((.95, 0, .92), (1.02, 0, 1.18), .025, .022, 'brass', 4)
    kettle(-.5, .05, .96, .95, 'copper')                              # night-sky tea kettle
    for i, x in enumerate((.05, .38)):                                # cups
        C((x, -.2, 1.02), .09, .07, .11, ('sky', 'violet')[i], 7)
        C((x, -.2, .97), .12, .12, .025, 'cream', 7)
    S((.68, .15, 1.12), (.2, .18, .16), 'lens', 0)                    # cake dome
    B((.68, .15, .97), (.48, .42, .04), 'gold')
    lantern(-.05, .28, 1.28, .8, 'gold2', 'stardeep')                 # star lantern
    for i, x in enumerate((-.42, .42)):                               # folded blankets, lower tier
        B((x, 0, .58), (.55, .5, .2), ('lapis', 'violet')[i])
    cushion(.3, -.78, .14, 'star', .25)

# ---- kitefen: Kitefen Atelier ----
def kitefen_wind_knot_tying_frame():
    frame(1.95, 1.95, 'darkwood')
    for z in (1.68, .72):
        L((-.85, .1, z), (.85, .1, z), .026, .026, 'palewood', 5)
    for i, x in enumerate((-.64, -.32, 0, .32, .64)):                 # knotted kite tails
        L((x, .08, 1.68), (x, .08, .78), .011, .009, 'cream', 4)
        for j, z in enumerate((1.42, 1.02)):
            S((x, .05, z), (.05, .04, .05), ('ember', 'amber', 'kite', 'sky', 'violet')[(i+j) % 5], 0)
            B((x+.1, .04, z-.08), (.16, .025, .07),
              ('amber', 'kite', 'sky', 'violet', 'ember')[(i+j) % 5], (0, 0, -.5))
    C((-.7, -.55, .24), .17, .17, .44, 'sky', 8)                      # tail-cord spool
    C((-.7, -.55, .48), .2, .2, .05, 'darkwood', 8)
    scroll(.62, -.6, .08, .6, 'cream', .15); cushion(.05, -.72, .14, 'kite', .25)

def kitefen_pigment_paint_pot_shelf():
    frame(1.95, 1.9, 'darkwood')
    for z in (.55, 1.18):
        B((0, .12, z), (1.9, .52, .07), 'wood')
    for r, z in enumerate((.59, 1.22)):                               # pigment pots
        for i, x in enumerate((-.62, -.21, .21, .62)):
            jar(x, .05, z, ('ember', 'amber', 'kite', 'sky', 'violet')[(i+r*2) % 5], .85, 'darkwood')
    for i, x in enumerate((-.5, 0, .5)):                              # painted kite diamonds
        B((x, .18, 1.68), (.42, .04, .42),
          ('sky', 'violet', 'amber')[i], (0, 0, math.radians(45)))
        L((x, .16, 1.42), (x, .16, 1.24), .01, .009, 'rope', 4)
    C((.82, -.5, .14), .11, .09, .28, 'shelldeep', 7)                 # brush pot
    feather(.78, -.5, .26, .42, 'ember', -.08); feather(.87, -.5, .26, .48, 'sky', .08)
    cushion(-.55, -.68, .14, 'violet', .26)

# ---- zephyr: Zephyr Observatory ----
def zephyr_orbital_orrery_table():
    C((0, 0, .78), .85, .75, .1, 'darkwood', 10)                      # round table top
    C((0, 0, .4), .16, .24, .72, 'wood', 8)
    C((0, 0, .05), .55, .62, .1, 'darkwood', 9)
    L((0, 0, .83), (0, 0, 1.32), .035, .03, 'brass', 6)
    S((0, 0, 1.42), (.19, .18, .19), 'gold', 0)                       # sun
    for i, (r, z, c, s) in enumerate(((.38, 1.24, 'sky', .09),
                                      (.58, 1.34, 'ember', .11),
                                      (.78, 1.18, 'violet', .13))):
        a = .6 + i*2.1
        x, y = r*math.cos(a), r*math.sin(a)*.7
        ring((0, 0, z-.06), r, .012, 'silver', maj=10)                # orbit ring
        L((0, 0, z-.06), (x, y, z), .016, .013, 'brass', 4)           # arm
        S((x, y, z+.08), (s, s*.92, s), c, 0)                         # planet
    L((.8, -.45, .72), (1.0, -.55, .55), .022, .018, 'brass', 4)      # crank
    S((1.02, -.56, .52), (.05,)*3, 'darkwood', 0)
    book(-.55, -.62, .02, 'lapisdeep', .46, .34, .1)                  # blank orbit log
    cushion(.45, -.8, .14, 'stardeep', .25)

def zephyr_meteor_sample_cabinet():
    frame(1.95, 1.95, 'darkwood')
    B((0, .22, 1.05), (1.8, .1, 1.7), 'lapisdeep')                    # cabinet back
    for z in (.62, 1.24):
        B((0, .05, z), (1.85, .55, .07), 'wood')
    for r, z in enumerate((.66, 1.28)):                               # meteor samples
        for i, x in enumerate((-.58, 0, .58)):
            S((x, .02, z+.14), (.17, .14, .15), ('coal', 'stonedark', 'night')[(i+r) % 3], 0)
            if r == 0:
                S((x+.07, -.08, z+.22), (.045,)*3, 'ember', 0)        # ember fleck
            S((x, -.02, z+.2), (.24, .2, .26), 'lens', 0)             # glass dome
            B((x, -.3, z+.02), (.3, .03, .1), 'cream')                # blank label
    for i, x in enumerate((-.45, .45)):                               # sample drawers
        B((x, -.18, .3), (.78, .3, .42), 'wood')
        S((x, -.36, .3), (.05,)*3, 'gold', 0)
    cushion(0, -.72, .14, 'lapis', .26); reed(.98, .36, 0, .8, .05)

PROPS = [
 ('aether_gust_threading_wheel', aether_gust_threading_wheel, 'Gust-thread threading wheel with spools over a sailwright bench (aether_windhouse)'),
 ('aether_spar_bending_jig', aether_spar_bending_jig, 'Spar bent in a clamped jig with spare spars and shavings (aether_windhouse)'),
 ('starweft_moonphase_dial_stand', starweft_moonphase_dial_stand, 'Moonphase dial with blank observation log and crank (starweft_lens)'),
 ('starweft_prism_spectroscope_bench', starweft_prism_spectroscope_bench, 'Prism spectroscope splitting a beam onto a blank screen (starweft_lens)'),
 ('nimbus_altitude_barometer_post', nimbus_altitude_barometer_post, 'Altitude barometer post with gauges, plumb bob and chart crate (nimbus_camp)'),
 ('nimbus_waypoint_pennant_rack', nimbus_waypoint_pennant_rack, 'Waypoint pennant rack over chart tubes (nimbus_camp)'),
 ('perch_traveler_cloak_peg_rail', perch_traveler_cloak_peg_rail, 'Traveler cloak peg rail with scarves, hat and boots (perch)'),
 ('perch_night_sky_tea_trolley', perch_night_sky_tea_trolley, 'Night-sky tea trolley with kettle, cups, cake dome and star lantern (perch)'),
 ('kitefen_wind_knot_tying_frame', kitefen_wind_knot_tying_frame, 'Wind-knot tying frame with knotted kite tails and cord spool (kitefen)'),
 ('kitefen_pigment_paint_pot_shelf', kitefen_pigment_paint_pot_shelf, 'Pigment paint-pot shelf under painted kite diamonds (kitefen)'),
 ('zephyr_orbital_orrery_table', zephyr_orbital_orrery_table, 'Orbital orrery table with sun, arms and planets (zephyr)'),
 ('zephyr_meteor_sample_cabinet', zephyr_meteor_sample_cabinet, 'Meteor sample cabinet with domed rocks and blank labels (zephyr)'),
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
kit, mat = 'cloudgrove_interiors_b5', 'CloudgroveB5Vertex'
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
    dict(kit=kit, generator='tools/build_cloudgrove_interiors_b5.py',
         tri_budget=TRI_BUDGET, props=rows), indent=2) + '\n')
print('DONE', len(all_rows), 'avg_bytes', sum(r['bytes'] for r in rows)//len(rows),
      'avg_tris', sum(r['tris'] for r in rows)//len(rows), flush=True)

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
    dict(kit=kit, generator='tools/build_cloudgrove_interiors_b5.py',
         tri_budget=TRI_BUDGET, props=rows), indent=2) + '\n')
print('PACKED avg_bytes', sum(r['bytes'] for r in rows)//len(rows), flush=True)

if sheet_path:
    clear(); sheet_path.parent.mkdir(parents=True, exist_ok=True)
    for i, row in enumerate(all_rows):
        bpy.ops.import_scene.gltf(filepath=str(ROOT / 'art/models' / row['kit'] / (row['id'] + '.glb')))
        for ob in bpy.context.selected_objects:
            if ob.parent is None:
                ob.location = ((i % 4) * 4.4 - 6.6, -(i // 4) * 5.6 + 5.6, 0)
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
