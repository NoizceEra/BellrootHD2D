"""Weeping Roots batch 2 kit: 12 cozy rain/root/mushroom village props
complementing weeping_roots_story (chorling rain perch, drip basin
cluster, morel shelter, mushroom umbrella cluster, old root doorframe,
rain barrel set, rain chain post, root bench moss, root lantern post,
sap pool rim, wet root arch) without duplicating those kinds. Rain,
roots, moss, mushrooms, puddles, ferns. Chorlings prominent and never
caged (chorling_rain_swing is open, no door, no bars). NEVER
visual-answer open mysteries: no Bell maker/crack, no energy source,
no XII, no Listener, no wall builder, no Chorling origins; the bark
message board is blank. Cozy storybook, never grim, no species-coded
villains. Every chapter ends on a light: lit lanterns throughout.
Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_weeping_roots_batch2.py -- [--sheet /abs/sheet.png]
Writes art/models/weeping_roots_batch2/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE
vertex-colour material. Palette: wet bark, moss, fern, mushroom
red/cream/teal, rain blue, puddle, lantern amber, stone.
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
random.seed(121864)
PAL = dict(wood='7a5c40', wood2='9a7a54', darkwood='4e3a28', bark='5c4632',
           wetbark='463528', pale='e0c9a0', cream='fff3d0', amber='ffb84e',
           amber2='ffe6a8', brass='b08a4c', brass2='d9b06a',
           moss='5e9a4e', moss2='7ab85e', deepmoss='3e7a44', fern='2e8a5e',
           fern2='4eae74', leaf='3e8a5e', leaf2='5eae7a',
           capred='c94a4a', capred2='e06a5a', capteal='2e8a8a',
           capgold='e0a83e', stem='f0e2c8', spore='a8e0c8', spore2='d8f4e4',
           rain='7ab8d9', rain2='a8d4ec', puddle='5e9ac4', puddle2='8ac4e0',
           stone='8a948e', stone2='6a7a72', rope='c8a878', dark='33291f',
           soil='4a3628', cushion='b85e6a', teal='2e7a7a', white='fff8ec',
           book='7a4a7e', book2='2e7a7a', rose='d98a7a')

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

def C(p, r1, r2, h, c, n=6, rot=(0, 0, 0)):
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

def ring(p, r, t, c, rot=(0, 0, 0), maj=6, mnr=3):
    bpy.ops.mesh.primitive_torus_add(location=p, rotation=rot, major_radius=r, minor_radius=t,
                                     major_segments=maj, minor_segments=mnr)
    return paint(bpy.context.object, c)

# ---------------- shared helpers ----------------
def ground(w=2.8, d=2.0):
    for z, r, cc, h in ((.05, w/2, 'deepmoss', .1), (.115, w/2-.3, 'moss', .05)):
        o = C((0, 0, z), r, r-.08, h, cc, 6)
        o.scale = (1, d/w, 1)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

def fern(x, y, s=1.0, z0=0.0):
    for i in range(4):
        a = i*math.tau/4 + .4
        L((x, y, z0+.12*s), (x+.34*s*math.cos(a), y+.26*s*math.sin(a), z0+.42*s),
          .05*s, .012, 'fern' if i % 2 else 'fern2', 4)

def mushroom(x, y, s=1.0, cap='capred', z0=.1):
    C((x, y, z0+.22*s), .11*s, .08*s, .44*s, 'stem', 6)
    C((x, y, z0+.52*s), .34*s, .1*s, .26*s, cap, 6)
    S((x+.13*s, y-.16*s, z0+.58*s), (.05*s,)*3, 'cream', 0)
    S((x-.16*s, y-.1*s, z0+.55*s), (.04*s,)*3, 'cream', 0)

def lantern(x, y, z, s=1.0):
    """Lit lantern; z is glass centre. Every chapter ends on a light."""
    C((x, y, z+.27*s), .18*s, .08*s, .15*s, 'brass', 6)
    S((x, y, z), (.15*s, .13*s, .18*s), 'amber', 0)
    S((x, y-.03*s, z), (.09*s, .08*s, .12*s), 'amber2', 0)
    C((x, y, z-.23*s), .13*s, .1*s, .09*s, 'brass', 6)
    for sx in (-1, 1):
        B((x+sx*.14*s, y, z), (.03*s, .03*s, .4*s), 'brass2')

def lantern_on_ground(x, y, s=.9):
    C((x, y, .15), .23, .17, .12, 'stone2', 6)
    lantern(x, y, .48*s+.08, s)

def puddle(x, y, r, c='puddle'):
    o = C((x, y, .15), r, r-.03, .035, c, 6)
    o.scale = (1, .72, 1)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    o = C((x-.12*r, y-.1*r, .172), r*.45, r*.42, .02, 'puddle2', 6)
    o.scale = (1, .7, 1)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

def drip_beads(x, y, z, n=3, s=1.0):
    for i in range(n):
        C((x, y, z-i*.22*s), .012, .045*s, .13*s, 'rain2', 4)

# ---------------- Weeping Roots batch 2 kit ----------------
def root_hollow_reading_nook():
    ground(3.0, 2.1)
    # big hollow root arch framing a cosy seat with books
    for sx in (-1, 1):
        L((sx*1.05, .35, .05), (sx*.95, .35, 1.5), .17, .13, 'wetbark', 6)
        L((sx*1.05, .35, .3), (sx*1.42, .1, .08), .09, .05, 'bark', 5)
        L((sx*.95, .35, 1.48), (sx*.5, .3, 2.02), .12, .09, 'bark', 6)
        L((sx*.5, .3, 2.02), (sx*.05, .28, 2.16), .09, .075, 'wood', 6)
        S((sx*.95, .18, 1.1), (.16, .1, .3), 'moss', 0)             # moss pads
    S((0, .28, 2.22), (.55, .34, .24), 'moss', 0)                   # moss cap
    S((-.5, .3, 2.08), (.34, .26, .18), 'moss2', 0)
    mushroom(-1.28, -.35, .8, 'capteal')
    mushroom(1.3, -.3, .65, 'capred')
    B((0, .12, .42), (1.5, .75, .14), 'wood2')                      # seat slab
    B((0, .12, .56), (1.38, .66, .14), 'cushion')
    B((-.42, .3, .74), (.5, .3, .26), 'teal', (.25, 0, .05))        # back cushions
    B((.42, .3, .74), (.5, .3, .26), 'capgold', (.25, 0, -.05))
    for sx in (-1, 1):
        B((sx*.62, .12, .2), (.14, .6, .32), 'darkwood')
    for i, (dx, c) in enumerate(((-.15, 'book'), (0, 'book2'), (.15, 'capred'))):
        B((.52+dx, -.18, .72), (.13, .3, .2), c, (0, 0, .06*(i-1)))  # books upright
    B((-.5, -.2, .68), (.42, .32, .05), 'cream', (0, 0, .15))       # open book
    B((-.5, -.2, .655), (.46, .36, .03), 'book', (0, 0, .15))
    lantern(.92, -.55, .62, .9)
    C((.92, -.55, .16), .2, .15, .13, 'stone2', 6)
    puddle(-.75, -.68, .34)
    fern(1.25, .62, .85)

def drip_curtain_arch():
    ground(3.0, 2.1)
    for sx in (-1, 1):
        L((sx*1.1, .3, .05), (sx*1.0, .3, 1.65), .11, .085, 'wetbark', 6)
        C((sx*1.1, .3, .15), .3, .23, .22, 'stone2', 6)
        L((sx*1.0, .3, 1.62), (sx*.52, .28, 2.14), .075, .055, 'bark', 6)
        L((sx*.52, .28, 2.14), (sx*.05, .26, 2.28), .055, .045, 'wood', 6)
        S((sx*1.02, .16, 1.25), (.13, .09, .26), 'moss', 0)
    S((0, .28, 2.32), (.6, .34, .22), 'moss', 0)
    S((-.62, .3, 2.16), (.36, .27, .18), 'fern2', 0)
    S((.64, .3, 2.14), (.34, .26, .17), 'moss2', 0)
    # curtain of drip strands hanging from the arch (walk-through sides)
    for i, x in enumerate((-.78, -.5, .5, .78)):
        top = 2.02 - abs(x)*.18
        L((x, .18, top), (x, .18, top-.62), .013, .011, 'rain', 4)
        drip_beads(x, .18, top-.2, 3, .9)
    for x in (-.24, .24):                                           # shorter centre drips
        L((x, .2, 2.18), (x, .2, 1.86), .013, .011, 'rain', 4)
        drip_beads(x, .2, 2.02, 2, .9)
    puddle(-.62, -.15, .42); puddle(.62, -.15, .42); puddle(0, -.62, .36)
    mushroom(-1.3, -.55, .7, 'capgold')
    lantern_on_ground(1.3, -.58, .88)
    fern(-1.28, .66, .8); fern(1.3, .64, .75)

def puddle_mirror_stones():
    ground(3.0, 2.1)
    # three still puddles ringed with flat mirror-polished stones
    for cx, cy, r in ((-.72, -.28, .52), (.68, .32, .46), (.55, -.62, .34)):
        puddle(cx, cy, r)
        for i in range(6):
            a = i*math.tau/6 + cx
            x, y = cx+(r+.13)*math.cos(a), cy+(r*.72+.1)*math.sin(a)
            B((x, y, .17), (.28, .22, .11), 'stone' if i % 2 else 'stone2', (0, 0, a))
        S((cx+.1, cy-.08, .2), (.05, .04, .09), 'rain2', 0)         # drip ripple drop
    for x, y in ((-.72, -.28), (.68, .32)):                         # reflected light glints
        B((x-.14, y+.1, .185), (.2, .06, .015), 'amber2', (0, 0, .4))
    mushroom(-1.25, .55, .95, 'capred')
    mushroom(-.95, .72, .6, 'capteal')
    fern(1.28, -.68, .85); fern(-1.3, -.72, .75)
    lantern_on_ground(.05, .72, .88)

def moss_lantern_row():
    ground(3.1, 2.0)
    # low mossy stone wall with three lit lanterns in a row
    B((0, .42, .3), (2.7, .42, .42), 'stone2')
    B((0, .42, .56), (2.8, .5, .1), 'stone')
    for i in range(3):
        S((-1.05+i*1.05, .24, .52), (.38, .17, .12), 'moss' if i % 2 else 'moss2', 0)
    for x in (-.92, 0, .92):
        C((x, .42, .66), .2, .15, .1, 'darkwood', 6)
        lantern(x, .42, 1.02, .95)
        S((x+.22, .3, .68), (.11, .09, .07), 'moss2', 0)
    for x, c in ((-.46, 'capred'), (.46, 'capteal')):               # mushrooms at wall foot
        mushroom(x, -.05, .62, c)
    puddle(-.95, -.62, .4); puddle(.95, -.62, .4)
    fern(-1.38, .68, .8); fern(1.4, .66, .8)
    for i in range(3):
        B((-.5+i*.5, -.38, .16), (.26, .2, .09), 'stone', (0, 0, .3*i))  # stepping stones

def leaf_canopy_bench():
    ground(3.0, 2.1)
    # bench sheltered by two giant leaves on root stems
    for sx in (-1, 1):
        L((sx*.95, .48, .05), (sx*.88, .42, 1.72), .07, .05, 'fern', 6)
        C((sx*.95, .48, .14), .26, .19, .2, 'stone2', 6)
        o = S((sx*.46, .3, 1.98), (.78, .52, .13), 'leaf' if sx < 0 else 'fern2', 0)
        o.rotation_euler = (.32, sx*-.28, sx*.12)
        L((sx*.88, .42, 1.7), (sx*.1, .18, 1.92), .03, .02, 'fern', 4)  # leaf rib
        drip_beads(sx*.95, -.05, 1.66, 3, .85)                      # drips off leaf tips
    B((0, -.05, .5), (1.9, .72, .12), 'wood2')                      # bench seat
    B((0, -.05, .62), (1.78, .62, .12), 'moss2')                    # moss cushion
    B((0, .34, .92), (1.9, .1, .5), 'wood')                         # backrest
    B((-.48, -.08, .76), (.52, .44, .14), 'cushion', (0, 0, .05))
    B((.48, -.08, .76), (.52, .44, .14), 'teal', (0, 0, -.05))
    for sx in (-1, 1):
        B((sx*.82, -.05, .24), (.13, .6, .42), 'darkwood')
    mushroom(-1.3, -.5, .75, 'capred')
    lantern_on_ground(1.3, -.55, .88)
    puddle(0, -.78, .44)
    fern(-1.28, .62, .8)

def root_bridge_mini_span():
    ground(3.1, 2.1)
    # little arched root bridge over a rain stream strip
    o = B((0, 0, .15), (.85, 2.0, .05), 'puddle')                   # stream
    B((-.14, 0, .185), (.16, 1.7, .015), 'puddle2')
    for i in range(5):                                              # deck planks, arched
        x = -.96+i*.48
        z = .52 + .3*(1-(x/1.15)**2)
        B((x, 0, z), (.44, 1.15, .09), 'wood2' if i % 2 else 'wood',
          (0, -x*.3, 0))
    for sy in (-.52, .52):                                          # root handrails
        pts = [(-1.25, sy, .62), (-.62, sy, .98), (0, sy, 1.12),
               (.62, sy, .98), (1.25, sy, .62)]
        for a, b in zip(pts, pts[1:]):
            L(a, b, .045, .04, 'bark', 5)
        for x, z in ((-1.2, .6), (0, 1.08), (1.2, .6)):
            L((x, sy, .1), (x, sy, z), .05, .042, 'wetbark', 5)
    for sx in (-1, 1):                                              # root abutments
        S((sx*1.32, 0, .3), (.34, .62, .3), 'wetbark', 0)
        S((sx*1.32, -.4, .52), (.2, .24, .16), 'moss', 0)
        mushroom(sx*1.35, .72, .6, 'capteal' if sx < 0 else 'capgold')
    lantern(-1.28, -.72, .78, .85)
    C((-1.28, -.72, .16), .19, .14, .13, 'stone2', 6)
    fern(1.35, -.72, .8)

def spore_lamp_cluster():
    ground(2.9, 2.1)
    # glowing spore mushrooms as lamps around a mossy stump table
    C((0, .18, .36), .5, .42, .6, 'bark', 6)
    C((0, .18, .68), .44, .44, .06, 'pale', 6)
    S((0, .18, .76), (.4, .34, .1), 'moss', 0)
    for x, y, s, cap in ((-.85, -.3, 1.25, 'capteal'), (.88, -.25, 1.1, 'capred'),
                         (-.62, .62, .9, 'capgold'), (.66, .66, .8, 'capteal')):
        mushroom(x, y, s, cap)
        S((x, y-.2*s, .42*s+.18), (.13*s, .1*s, .15*s), 'spore', 0)  # glow under cap
        S((x, y-.24*s, .42*s+.18), (.07*s, .06*s, .09*s), 'spore2', 0)
    for i in range(3):                                              # drifting spores
        x = -.55+i*.55; z = 1.25+.22*((i*37) % 3)/2
        S((x, -.35, z), (.045,)*3, 'spore2', 0)
    C((-.24, .05, .86), .13, .1, .17, 'teal', 6)                    # mug on stump
    S((-.24, .05, .96), (.09, .08, .04), 'amber2', 0)
    B((.3, .22, .8), (.4, .3, .05), 'cream', (0, 0, -.12))          # open book
    lantern_on_ground(1.25, .6, .82)
    puddle(-1.05, -.72, .36)
    fern(1.28, -.68, .8)

def bark_message_board():
    ground(2.9, 2.1)
    # blank bark message board under a leaf awning (no writing)
    for sx in (-1, 1):
        L((sx*.92, .32, .05), (sx*.92, .32, 2.0), .065, .052, 'wetbark', 6)
        C((sx*.92, .32, .15), .27, .2, .24, 'stone2', 6)
    B((0, .3, 1.42), (1.95, .09, 1.05), 'bark')                     # board slab
    B((0, .24, 1.42), (1.78, .04, .9), 'pale')                      # blank face
    B((0, .3, 2.02), (2.1, .12, .12), 'darkwood')
    o = S((0, .12, 2.22), (1.15, .55, .14), 'leaf', 0)              # leaf awning
    o.rotation_euler = (.38, 0, 0)
    L((0, .34, 2.14), (0, -.28, 2.02), .03, .02, 'fern', 4)
    drip_beads(-1.02, -.3, 1.94, 3, .85); drip_beads(1.02, -.3, 1.94, 3, .85)
    for i, (x, z, c) in enumerate(((-.55, 1.62, 'cream'), (.05, 1.7, 'rose'),
                                   (.58, 1.58, 'spore2'), (-.3, 1.18, 'amber2'),
                                   (.38, 1.2, 'cream'))):           # blank pinned notes
        B((x, .2, z), (.34, .025, .42), c, (0, 0, .07*(i-2)))
        S((x, .17, z+.17), (.035,)*3, 'capred', 0)                  # pin
    B((0, -.08, .62), (1.5, .5, .1), 'wood2')                       # shelf
    for sx in (-1, 1):
        B((sx*.66, -.08, .32), (.1, .42, .52), 'darkwood')
    C((-.45, -.12, .82), .12, .09, .24, 'teal', 6)                  # ink pot
    L((-.45, -.12, .92), (-.3, -.2, 1.14), .016, .01, 'cream', 4)   # quill
    B((.42, -.1, .74), (.5, .36, .07), 'cream', (0, 0, .06))        # paper stack
    lantern_on_ground(-1.25, -.58, .88)
    mushroom(1.24, -.5, .7, 'capred')
    puddle(.7, -.74, .36)

def rain_gauge_totem():
    ground(2.8, 2.0)
    # carved post with a glass rain gauge, funnel and tally pegs
    L((0, .3, .05), (0, .3, 2.15), .09, .07, 'wetbark', 6)
    C((0, .3, .16), .38, .28, .28, 'stone2', 6)
    S((0, .16, 1.55), (.14, .08, .3), 'moss', 0)
    C((0, .3, 2.32), .42, .14, .28, 'capred', 6)                    # mushroom cap top
    S((.16, .08, 2.4), (.06,)*3, 'cream', 0)
    C((-.42, .05, 1.78), .3, .07, .3, 'brass', 6)                   # funnel
    L((-.42, .05, 1.66), (-.42, .05, 1.44), .035, .03, 'brass2', 5)
    C((-.42, .05, 1.05), .17, .15, .78, 'rain2', 6)                 # gauge glass
    C((-.42, .05, .82), .145, .13, .34, 'puddle', 6)                # collected rain
    for i in range(4):                                              # measure ticks
        B((-.42, -.13, .78+i*.2), (.16-.04*(i % 2), .02, .03), 'cream')
    B((-.42, .05, .62), (.42, .4, .07), 'darkwood')                 # gauge shelf
    L((-.2, .22, 1.9), (-.42, .12, 1.9), .03, .026, 'wood', 5)      # bracket
    for i in range(4):                                              # tally pegs right
        x = .34; z = 1.72-i*.3
        L((.06, .24, z), (x, .18, z), .028, .024, 'wood2', 5)
        S((x+.05, .17, z), (.06, .055, .06),
          ('capgold', 'capteal', 'rose', 'spore')[i], 0)
    B((.55, -.35, .42), (.7, .55, .5), 'wood')                      # crate of jars
    for dx in (-.16, .16):
        C((.55+dx, -.35, .78), .11, .09, .24, 'rain2', 6)
        C((.55+dx, -.35, .72), .09, .08, .12, 'puddle', 6)
    mushroom(-1.05, -.45, .8, 'capteal')
    lantern_on_ground(1.18, .55, .86)
    puddle(-.55, -.72, .4)
    fern(1.22, -.62, .8)

def fern_planter_row():
    ground(3.1, 2.0)
    # hollow log planters in a row, ferns and mushrooms spilling out
    for x in (-.95, 0, .95):
        C((x, .15, .34), .42, .42, .85, 'bark', 6, rot=(0, math.pi/2, 0))
        C((x, .15, .52), .36, .36, .7, 'soil', 6, rot=(0, math.pi/2, 0))
        S((x-.42, .15, .34), (.05, .34, .34), 'pale', 0)            # log end rings
        S((x+.42, .15, .34), (.05, .34, .34), 'pale', 0)
        fern(x-.18, .15, 1.35, z0=.55)
        fern(x+.24, .2, 1.0, z0=.55)
        S((x, -.2, .56), (.36, .17, .2), 'moss', 0)                 # moss spill
    mushroom(-.48, -.55, .62, 'capred')
    mushroom(.5, -.58, .55, 'capgold')
    for i in range(4):
        B((-1.05+i*.7, -.72, .16), (.27, .21, .09), 'stone', (0, 0, .25*i))
    lantern_on_ground(-1.42, .62, .82)
    lantern_on_ground(1.42, .62, .82)
    puddle(0, -.78, .38)

def root_cellar_hatch():
    ground(3.0, 2.1)
    # root-framed cellar hatch in a mossy mound, jars beside it
    S((0, .62, .42), (1.25, .62, .42), 'deepmoss', 0)               # mound
    S((-.7, .68, .55), (.55, .4, .3), 'moss', 0)
    S((.72, .66, .52), (.5, .38, .28), 'moss2', 0)
    for sx in (-1, 1):                                              # root frame
        L((sx*.78, -.05, .1), (sx*.62, .1, 1.02), .09, .07, 'wetbark', 6)
        L((sx*.62, .1, 1.0), (sx*.08, .16, 1.22), .07, .055, 'bark', 6)
    B((0, .02, .62), (1.15, .09, 1.05), 'wood', (-.32, 0, 0))       # hatch door, ajar tilt
    for i in range(3):
        B((-.36+i*.36, -.06, .62), (.07, .05, 1.0), 'darkwood', (-.32, 0, 0))
    ring((.34, -.2, .78), .11, .028, 'brass', rot=(math.pi/2-.32, 0, 0), maj=6, mnr=3)
    B((0, -.32, .2), (1.3, .55, .12), 'stone2')                     # stone step
    B((0, -.5, .1), (1.5, .4, .08), 'stone')
    for i, (x, c) in enumerate(((-1.15, 'capgold'), (-.88, 'teal'), (1.08, 'capred'))):           # preserve jars
        C((x, -.45, .32), .16, .12, .36, c, 6)
        C((x, -.45, .53), .13, .15, .07, 'pale', 6)
    mushroom(1.3, .45, .85, 'capteal')
    mushroom(-1.32, .5, .65, 'capgold')
    lantern(.95, -.68, .6, .88)
    C((.95, -.68, .15), .19, .14, .12, 'stone2', 6)
    puddle(-.7, -.78, .36)
    fern(-1.3, -.65, .8)

def chorling_rain_swing():
    ground(3.0, 2.2)
    # open Chorling rain swing, NEVER caged: wet root arch, open swing
    # perch under a leaf umbrella, nest bowl with warm song-light.
    for sx in (-1, 1):
        L((sx*1.05, .35, .05), (sx*.96, .35, 1.55), .075, .058, 'wetbark', 6)
        C((sx*1.05, .35, .14), .28, .21, .24, 'stone2', 6)
        L((sx*.96, .35, 1.52), (sx*.48, .3, 2.06), .055, .042, 'bark', 6)
        L((sx*.48, .3, 2.06), (sx*.05, .28, 2.2), .042, .034, 'wood', 6)
        S((sx*.98, .2, 1.05), (.12, .09, .24), 'moss', 0)
    o = S((0, .26, 2.36), (.95, .55, .16), 'leaf', 0)               # leaf umbrella
    o.rotation_euler = (.3, 0, .06)
    L((0, .34, 2.28), (0, -.3, 2.14), .03, .02, 'fern', 4)
    drip_beads(-.88, -.18, 2.14, 3, .85); drip_beads(.9, -.16, 2.16, 3, .85)
    L((-1.36, -.05, 1.3), (-.98, .3, 1.24), .038, .026, 'wood2', 6)  # side perch
    C((-1.32, -.07, 1.34), .19, .125, .12, 'rose', 6)               # nest bowl
    ring((-1.32, -.07, 1.42), .17, .042, 'capgold', maj=7, mnr=3)
    S((-1.32, -.07, 1.46), (.1, .085, .07), 'amber', 0)             # song-light
    S((-1.32, -.11, 1.48), (.055, .05, .045), 'amber2', 0)
    for sx in (-1, 1):                                              # open swing perch
        L((sx*.26, .24, 2.1), (sx*.26, .24, 1.4), .013, .013, 'rope', 4)
    L((-.36, .24, 1.38), (.36, .24, 1.38), .033, .028, 'wood2', 6)
    S((0, .24, 1.48), (.26, .19, .1), 'moss2', 0)
    mushroom(.95, -.55, .8, 'capred')
    mushroom(-.72, -.68, .6, 'capteal')
    puddle(.25, -.72, .42)
    lantern_on_ground(1.3, .6, .85)
    fern(-1.24, .66, .85); fern(1.26, -.68, .75)

PROPS = [('root_hollow_reading_nook', root_hollow_reading_nook, 'Root hollow reading nook: moss-capped hollow root arch over a cushion seat with upright books and an open book, mushrooms, puddle and lit lantern'),
         ('drip_curtain_arch', drip_curtain_arch, 'Drip curtain arch: mossy root arch hung with rain drip strands and beads at the sides, puddles beneath, mushroom, fern and lit lantern'),
         ('puddle_mirror_stones', puddle_mirror_stones, 'Puddle mirror stones: three still puddles ringed with flat polished stones and amber light glints, mushrooms, ferns and lit lantern'),
         ('moss_lantern_row', moss_lantern_row, 'Moss lantern row: low mossy stone wall with three lit lanterns in a row, mushrooms at its foot, stepping stones and puddles'),
         ('leaf_canopy_bench', leaf_canopy_bench, 'Leaf canopy bench: moss-cushioned bench sheltered by two giant leaves dripping rain at their tips, mushroom, puddle and lit lantern'),
         ('root_bridge_mini_span', root_bridge_mini_span, 'Root bridge mini span: arched plank deck with root handrails over a rain stream strip, root abutments, mushrooms, fern and lit lantern'),
         ('spore_lamp_cluster', spore_lamp_cluster, 'Spore lamp cluster: glowing spore mushrooms around a mossy stump table with mug and open book, drifting spores, puddle and lit lantern'),
         ('bark_message_board', bark_message_board, 'Bark message board: blank bark board with blank pinned notes under a dripping leaf awning, shelf with ink pot, quill and paper stack, mushroom, puddle and lit lantern'),
         ('rain_gauge_totem', rain_gauge_totem, 'Rain gauge totem: mushroom-capped carved post with brass funnel, glass rain gauge with measure ticks, coloured tally pegs, crate of rain jars, mushroom, puddle and lit lantern'),
         ('fern_planter_row', fern_planter_row, 'Fern planter row: three hollow log planters with ferns and moss spilling out, mushrooms, stepping stones, puddle and lit lanterns'),
         ('root_cellar_hatch', root_cellar_hatch, 'Root cellar hatch: root-framed wooden hatch door in a mossy mound with brass ring handle, stone steps, preserve jars, mushrooms, puddle and lit lantern'),
         ('chorling_rain_swing', chorling_rain_swing, 'Chorling rain swing: open wet root arch with open swing perch under a dripping leaf umbrella and nest bowl with warm song-light for Chorlings (never caged, no door, no bars), mushrooms, puddle and lit lantern')]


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
kit, mat = 'weeping_roots_batch2', 'WeepingRootsBatch2Vertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_weeping_roots_batch2.py',
         tri_budget=TRI_BUDGET, props=rows), indent=2) + '\n')
print('DONE', len(all_rows), 'avg_tris', sum(r['tris'] for r in rows)/len(rows), flush=True)

if sheet_path:
    clear(); sheet_path.parent.mkdir(parents=True, exist_ok=True)
    for i, row in enumerate(all_rows):
        bpy.ops.import_scene.gltf(filepath=str(ROOT / 'art/models' / row['kit'] / (row['id'] + '.glb')))
        for ob in bpy.context.selected_objects:
            if ob.parent is None:
                ob.location = ((i % 4) * 5.6 - 8.4, -(i // 4) * 7.2 + 7.2, 0)
    bpy.ops.mesh.primitive_plane_add(size=80, location=(0, 0, -.01))
    pl = bpy.context.object; pm = bpy.data.materials.new('g'); pm.use_nodes = True
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.32, .3, .34, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.4, .42, .48, 1); sc.world = w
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
