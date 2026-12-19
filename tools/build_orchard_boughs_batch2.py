"""Orchard Boughs batch 2 kit: 12 cozy orchard props complementing
orchard_boughs_story (chorling blossom perch, cider press, fruit crate
cluster, grafting bench, harvest basket cluster, harvest ladder cart,
kind scarecrow, orchard bell post, streamer pole set, wind chime post,
windbent sapling) without duplicating those kinds. Apple orchard,
harvest, cider, bees, grafting, harvest festival, foxes (chain of
whispers). Chorlings prominent and never caged (chorling_song_swing is
open, no door, no bars). NEVER visual-answer open mysteries: no Bell
maker/crack, no energy source, no XII, no Listener, no wall builder,
no Chorling origins. Every chapter ends on a light: lit lanterns
throughout. Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_orchard_boughs_batch2.py -- [--sheet /abs/sheet.png]
Writes art/models/orchard_boughs_batch2/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE
vertex-colour material. Palette: grass, leaf, blossom pink, apple
red/gold/green, wood, straw, honey, cider amber, cream, fox russet.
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
random.seed(121862)
PAL = dict(wood='8a6a48', wood2='a8845c', darkwood='5f4630', bark='6e5138',
           pale='e8d3a8', cream='fff3d0', amber='ffb84e', amber2='ffe6a8',
           brass='b08a4c', brass2='d9b06a', silver='c9d4dc',
           grass='6fae4e', grass2='8ac464', leaf='3e8a5e', leaf2='5eae7a',
           deepgreen='2e6a4a', blossom='f2b8c6', blossom2='fbe3ea',
           apple='c93a4a', apple2='e05a4a', gold='d9b84e', gold2='e8d078',
           greenapple='a8c64e', straw='e3c46a', honey='e8a83a',
           cider='c97a2e', teal='2e7a7a', teal2='3e9a94', rose='d98a7a',
           plum='7a4a7e', plum2='9a6ab0', stone='9a948a', stone2='7d7a72',
           rope='c8a878', dark='3a322a', russet='c96a3a', fox='d97a3a',
           cushion='b85e6a', soil='5a4030', water='7ab8d9', white='fff8ec')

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
    for z, r, cc, h in ((.05, w/2, 'grass', .1), (.115, w/2-.3, 'grass2', .05)):
        o = C((0, 0, z), r, r-.08, h, cc, 6)
        o.scale = (1, d/w, 1)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

def tuft(x, y, s=1.0):
    C((x, y, .2*s), .13*s, .02, .26*s, 'leaf2', 5)
    S((x+.08*s, y-.05*s, .3*s), (.045*s,)*3, 'blossom', 0)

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

def apple(x, y, z, s=1.0, c='apple'):
    S((x, y, z), (.11*s, .1*s, .105*s), c, 0)
    B((x, y, z+.13*s), (.025*s, .025*s, .09*s), 'bark', (0, .25, 0))

def apples_heap(cx, cy, z, n=6, spread=.3):
    cols = ('apple', 'gold', 'greenapple', 'apple2')
    for i in range(n):
        a = i*2.4
        r = spread*(0.35+0.6*((i*37) % 3)/2)
        S((cx+r*math.cos(a), cy+r*.7*math.sin(a), z+.05*((i*13) % 2)),
          (.11, .1, .105), cols[i % 4], 0)
    S((cx, cy, z+.14), (.115, .105, .11), 'apple', 0)
    B((cx, cy, z+.27), (.025, .025, .09), 'bark', (0, .25, 0))
    C((cx+.09, cy, z+.25), .06, .015, .12, 'leaf2', 4, rot=(0, 1.1, 0))

def bunting(a, b, n=4):
    a, b = Vector(a), Vector(b); prev = None
    cols = ('rose', 'gold2', 'teal2', 'blossom', 'cream')
    for i in range(n+1):
        t = i/n; p = a.lerp(b, t); p.z -= math.sin(t*math.pi)*.16
        if prev is not None:
            L(prev, p, .012, .012, 'rope', 4)
            mid = (Vector(prev)+p)/2
            C((mid.x, mid.y, mid.z-.1), .08, .012, .18, cols[i % len(cols)], 4,
              rot=(0, 0, math.pi/4))
        prev = tuple(p)

def blossom_puff(x, y, z, r, c='blossom'):
    S((x, y, z), (r, r*.8, r*.68), c, 0)

# ---------------- Orchard Boughs batch 2 kit ----------------
def beehive_skep_row():
    ground(3.0, 2.1)
    B((0, .25, .32), (2.5, .7, .09), 'wood2')                       # bench top
    for sx in (-1, 1):
        B((sx*1.05, .25, .16), (.12, .6, .26), 'darkwood')
    for i, x in enumerate((-.82, 0, .82)):                          # straw skeps
        for j, (z, r) in enumerate(((.55, .36), (.82, .3), (1.06, .21))):
            C((x, .25, z), r, r-.07, .3, 'straw' if j % 2 else 'gold2', 6)
        C((x, .25, 1.27), .13, .05, .16, 'straw', 6)                # cap
        B((x, -.1, .5), (.18, .06, .13), 'dark')                    # entrance
        B((x, -.14, .4), (.3, .14, .05), 'wood')                    # landing board
    for i in range(4):                                              # bees (tiny)
        x = -.75+i*.5; z = 1.45+.18*((i*37) % 3)/2
        B((x, -.28, z), (.09, .06, .06), 'gold', (0, 0, .4*i))
        B((x, -.28, z+.055), (.07, .1, .02), 'white')
    for sx, c in ((-.55, 'honey'), (.58, 'amber')):                 # honey pots
        C((sx, -.62, .3), .17, .12, .3, 'russet', 6)
        C((sx, -.62, .48), .13, .15, .07, c, 6)
        S((sx, -.62, .55), (.06, .05, .05), 'gold2', 0)
    tuft(-1.25, -.6); tuft(1.28, -.55, .85); tuft(1.15, .7, .8)
    lantern_on_ground(-1.28, .62, .85)

def blossom_archway():
    ground(3.0, 2.1)
    for sx in (-1, 1):
        L((sx*1.0, .3, .05), (sx*.94, .3, 1.6), .085, .065, 'bark', 6)
        C((sx*1.0, .3, .15), .3, .23, .22, 'stone2', 6)
        L((sx*.94, .3, 1.55), (sx*.5, .28, 2.12), .058, .042, 'wood', 6)
        L((sx*.5, .28, 2.12), (sx*.06, .26, 2.28), .042, .034, 'wood2', 6)
        L((sx*.94, .3, 1.15), (sx*1.3, .18, 1.6), .035, .024, 'wood', 5)
    for x, z, r, c in ((-.78, 1.98, .36, 'blossom'), (-.34, 2.3, .42, 'blossom2'),
                       (.14, 2.42, .44, 'blossom'), (.62, 2.24, .38, 'blossom2'),
                       (1.02, 1.86, .32, 'blossom'), (-1.18, 1.68, .28, 'leaf2'),
                       (1.28, 1.66, .26, 'leaf2')):
        blossom_puff(x, .3, z, r, c)
    for x, z in ((-.55, 2.05), (.35, 2.18), (.85, 1.95)):           # young fruit
        S((x, -.02, z), (.07, .065, .07), 'greenapple', 0)
    for i in range(3):                                              # fallen petals
        B((-.6+i*.6, -.55+.18*(i % 2), .16), (.2, .14, .025), 'blossom2', (0, 0, .5*i))
    bunting((-.94, .05, 1.72), (.94, .05, 1.72), 4)
    lantern_on_ground(-1.3, -.58, .9)
    lantern_on_ground(1.3, -.58, .9)
    tuft(0, .78, .9)

def cider_barrel_stand():
    ground(2.9, 2.1)
    for sx in (-1, 1):
        for sy in (-.32, .38):
            B((sx*1.0, sy, .3), (.1, .1, .52), 'darkwood')
    B((0, .03, .58), (2.25, .95, .09), 'wood2')                     # stand deck
    B((0, -.42, .34), (2.1, .06, .1), 'wood')
    for x in (-.58, .58):                                           # barrels
        C((x, .12, 1.06), .44, .44, .88, 'wood', 6)
        C((x, .12, 1.06), .475, .475, .3, 'wood2', 6)               # bulge
        for z in (.72, 1.4):
            C((x, .12, z), .455, .455, .07, 'dark', 6)              # hoops
        C((x, .12, 1.53), .4, .4, .06, 'pale', 6)                   # lid
        apple(x-.14, .02, 1.66, .9, 'apple')
        apple(x+.16, .2, 1.66, .85, 'gold')
    L((.58, -.32, .92), (.58, -.52, .92), .035, .028, 'brass', 5)   # tap
    B((.58, -.44, 1.02), (.16, .04, .04), 'brass2')
    C((.58, -.55, .68), .11, .085, .17, 'teal2', 6)                 # mug under tap
    S((.58, -.55, .78), (.08, .07, .035), 'amber2', 0)              # cider foam
    B((-.58, -.48, 1.02), (.72, .05, .3), 'pale', (0, 0, -.04))     # blank sign
    lantern(-1.18, -.35, 1.05, .9)
    L((-1.18, -.35, .55), (-1.18, -.35, .82), .03, .026, 'darkwood', 5)
    tuft(1.28, -.62, .85)

def pie_cooling_rack():
    ground(2.8, 2.0)
    for sx in (-1, 1):
        L((sx*.95, .32, .05), (sx*.95, .32, 1.78), .05, .042, 'darkwood', 6)
        L((sx*.95, -.35, .05), (sx*.95, -.35, 1.78), .05, .042, 'darkwood', 6)
        C((sx*.95, .32, .13), .22, .17, .18, 'stone2', 6)
    C((0, 0, 2.0), .98, .16, .3, 'russet', 6)                     # little roof
    B((0, -.48, 1.86), (1.9, .05, .14), 'cream')                    # valance
    pie_cols = ('gold', 'apple2', 'plum2', 'gold2')
    for i, z in enumerate((.52, 1.02, 1.48)):                       # shelves+pies
        B((0, 0, z), (2.0, .82, .06), 'wood2')
        for j, x in enumerate((-.55, .5)):
            if i == 2 and j == 1:
                continue
            c = pie_cols[(i*2+j) % 4]
            C((x, -.05, z+.1), .3, .24, .11, 'pale', 6)             # dish
            S((x, -.05, z+.18), (.27, .24, .09), c, 0)              # filling dome
            for k in (-1, 1):                                       # lattice
                B((x, -.05+k*.13, z+.26), (.46-abs(k)*.1, .055, .03), 'straw')
    B((.52, -.08, 1.62), (.5, .44, .05), 'teal2', (0, 0, .06))      # cloth
    lantern_on_ground(1.22, -.62, .88)
    tuft(-1.22, -.6, .9)

def pruning_tool_post():
    ground(2.8, 2.0)
    L((0, .3, .05), (0, .3, 2.0), .07, .055, 'darkwood', 6)
    C((0, .3, .16), .36, .27, .26, 'stone2', 6)
    L((-1.05, .3, 1.82), (1.05, .3, 1.82), .04, .04, 'darkwood', 6)
    C((0, .3, 2.14), .4, .12, .26, 'leaf', 6)                       # leafy cap
    blossom_puff(-.22, .3, 2.2, .24, 'blossom')
    blossom_puff(.26, .32, 2.16, .2, 'blossom2')
    # shears hanging left
    L((-.78, .24, 1.8), (-.78, .2, 1.58), .012, .012, 'rope', 4)
    B((-.84, .18, 1.38), (.05, .03, .42), 'silver', (0, .18, 0))
    B((-.72, .18, 1.38), (.05, .03, .42), 'silver', (0, -.18, 0))
    ring((-.86, .16, 1.12), .075, .02, 'russet', rot=(math.pi/2, 0, 0), maj=7, mnr=3)
    ring((-.7, .16, 1.12), .075, .02, 'russet', rot=(math.pi/2, 0, 0), maj=7, mnr=3)
    # saw centre-left
    B((-.28, .2, 1.42), (.72, .03, .18), 'silver', (0, 0, -.1))
    B((-.66, .2, 1.36), (.14, .06, .24), 'wood')
    for i in range(3):
        B((-.44+i*.16, .2, 1.31), (.06, .025, .06), 'silver', (0, 0, .6))
    # sickle + trowel right
    ring((.42, .18, 1.42), .17, .028, 'silver', rot=(math.pi/2, 0, .5), maj=7, mnr=3)
    L((.55, .2, 1.3), (.62, .2, 1.08), .03, .026, 'wood', 5)
    B((.82, .2, 1.34), (.13, .03, .3), 'silver', (0, 0, .15))
    L((.78, .2, 1.52), (.74, .2, 1.78), .028, .024, 'wood2', 5)
    for i, c in enumerate(('rose', 'gold2', 'teal2')):               # graft ribbons
        B((-.25+i*.25, .18, .95), (.07, .03, .34), c, (0, 0, .12*(i-1)))
    # watering can + apple bucket at foot
    C((-.78, -.45, .38), .26, .2, .42, 'teal', 6)
    L((-1.0, -.5, .5), (-1.32, -.62, .72), .045, .06, 'teal2', 6)
    ring((-.78, -.45, .66), .2, .025, 'teal2', rot=(0, math.pi/2, 0), maj=7, mnr=3)
    C((.8, -.48, .34), .3, .23, .4, 'wood', 6)
    apples_heap(.8, -.48, .58, 5, .17)
    lantern_on_ground(1.22, -.58, .85)
    tuft(-1.25, .55, .85)

def fox_offering_stump():
    ground(2.9, 2.1)
    C((-.25, .25, .42), .52, .44, .72, 'bark', 6)                   # stump
    C((-.25, .25, .8), .46, .46, .06, 'pale', 6)
    for i in range(3):                                              # roots
        a = .6+i*2.0
        L((-.25+.4*math.cos(a), .25+.32*math.sin(a), .22),
          (-.25+.78*math.cos(a), .25+.6*math.sin(a), .1), .07, .04, 'bark', 5)
    C((-.25, .18, .92), .3, .2, .13, 'teal', 6)                     # offering bowl
    apples_heap(-.25, .18, 1.02, 4, .15)
    C((.32, .42, .3), .14, .1, .26, 'russet', 6)                    # honey jar
    S((.32, .42, .46), (.09, .08, .05), 'honey', 0)
    # fox sitting beside stump (chain of whispers), friendly, alert
    fx, fy = .78, -.28
    S((fx, fy, .42), (.3, .26, .38), 'fox', 0)                      # body
    S((fx, fy-.2, .38), (.2, .12, .28), 'cream', 0)                 # chest
    S((fx, fy-.05, .92), (.24, .22, .22), 'fox', 0)                 # head
    C((fx, fy-.3, .84), .11, .03, .24, 'cream', 6, rot=(-math.pi/2, 0, 0))  # snout
    S((fx, fy-.43, .86), (.04,)*3, 'dark', 0)                       # nose
    for sx in (-1, 1):
        C((fx+sx*.15, fy+.02, 1.18), .09, .02, .24, 'fox', 5, rot=(0, sx*.25, 0))
        C((fx+sx*.15, fy-.03, 1.16), .05, .012, .16, 'dark', 4, rot=(0, sx*.25, 0))
        S((fx+sx*.1, fy-.24, .98), (.035,)*3, 'dark', 0)            # eyes
        B((fx+sx*.16, fy-.22, .16), (.11, .2, .3), 'fox')           # front legs
        B((fx+sx*.16, fy-.34, .09), (.12, .16, .07), 'dark')        # paws
    S((fx+.42, fy+.18, .3), (.34, .18, .2), 'fox', 0)               # tail
    S((fx+.72, fy+.24, .32), (.16, .12, .13), 'cream', 0)           # tail tip
    for x, y, c in ((-.95, -.5, 'apple2'), (-.78, -.62, 'gold')):   # mushrooms
        C((x, y, .22), .05, .04, .18, 'cream', 5)
        C((x, y, .36), .14, .05, .14, c, 6)
    lantern_on_ground(-1.22, .55, .88)
    tuft(.2, -.75, .9)

def apple_sorting_table():
    ground(3.0, 2.1)
    B((0, .05, .78), (2.5, 1.0, .09), 'wood2')                      # tabletop
    for sx in (-1, 1):
        for sy in (-.38, .48):
            B((sx*1.12, sy, .4), (.1, .1, .72), 'darkwood')
    B((0, -.44, .3), (2.3, .06, .1), 'wood')
    for i, (x, c) in enumerate(((-.82, 'apple'), (0, 'gold'), (.82, 'greenapple'))):
        B((x, -.05, .95), (.68, .62, .05), 'wood')                  # bin floor
        B((x, -.38, 1.08), (.68, .05, .3), 'wood2')                 # bin front
        B((x-.34, -.05, 1.08), (.05, .62, .3), 'wood')
        B((x+.34, -.05, 1.08), (.05, .62, .3), 'wood')
        for j in range(3):
            S((x-.2+.2*j, -.14+.1*(j % 2), 1.2), (.115, .105, .11), c, 0)
        S((x, -.05, 1.36), (.115, .105, .11), c, 0)
        B((x, -.42, 1.3), (.3, .03, .14), 'cream')                  # label
    C((-1.05, -.68, .32), .3, .23, .42, 'straw', 6)                 # basket
    apples_heap(-1.05, -.68, .56, 4, .16)
    S((1.08, -.66, .34), (.3, .26, .32), 'rope', 0)                 # sack
    C((1.08, -.66, .68), .13, .09, .14, 'wood2', 6)
    lantern(0, .52, 1.32, .85)
    L((0, .55, .82), (0, .55, 1.08), .028, .024, 'darkwood', 5)
    tuft(-1.3, .62, .8)

def windfall_wheelbarrow():
    ground(3.0, 2.1)
    # tray tilted toward camera-left, one big wheel, handles, heap
    B((-.1, 0, .72), (1.7, .95, .08), 'teal', (0, .1, 0))           # tray floor
    B((-.1, -.5, .9), (1.7, .06, .42), 'teal2', (.25, .1, 0))
    B((-.1, .5, .9), (1.7, .06, .42), 'teal2', (-.25, .1, 0))
    B((-.95, 0, .92), (.06, .95, .44), 'teal', (0, .35, 0))
    B((.78, 0, .98), (.06, .95, .4), 'teal', (0, -.2, 0))
    apples_heap(-.35, 0, .92, 5, .38)
    apples_heap(.42, .05, .98, 3, .24)
    for i in range(2):                                              # leaves in heap
        C((-.5+i*.45, -.3, 1.05), .09, .02, .16, 'leaf2', 4, rot=(.8, 0, i))
    ring((-1.3, 0, .44), .4, .055, 'darkwood', rot=(0, math.pi/2, 0), maj=7, mnr=3)
    C((-1.3, 0, .44), .09, .09, .12, 'brass', 6, rot=(0, math.pi/2, 0))
    for i in range(3):
        a = i*math.tau/3
        L((-1.3, 0, .44), (-1.3, .36*math.cos(a), .44+.36*math.sin(a)), .025, .02, 'wood2', 4)
    for sy in (-.34, .34):
        L((.55, sy, .66), (1.42, sy*1.15, .88), .04, .032, 'darkwood', 6)  # handles
        B((1.44, sy*1.15, .9), (.2, .07, .07), 'wood2')
        L((.72, sy, .62), (.82, sy, .08), .04, .034, 'darkwood', 5)  # legs
        L((-.85, sy, .68), (-1.3, sy*.4, .44), .035, .03, 'wood', 5)
    # rake leaning on tray
    L((1.25, -.72, .08), (.72, -.42, 1.35), .028, .024, 'wood2', 5)
    B((1.3, -.74, .14), (.5, .05, .07), 'wood', (0, 0, .5))
    for i in range(3):
        B((1.16+i*.13, -.8+i*.04, .07), (.035, .035, .13), 'wood')
    for i in range(3):                                              # windfalls
        apple(-.9+i*.55, -.78+.1*(i % 2), .22, .95, ('apple', 'gold', 'apple2')[i])
    lantern_on_ground(1.3, .68, .85)
    tuft(-1.32, .68, .85)

def apple_bobbing_tub():
    ground(3.0, 2.1)
    C((0, .05, .52), .78, .66, .84, 'wood', 6)                      # tub
    C((0, .05, .52), .82, .82, .26, 'wood2', 6)                     # bulge band
    for z in (.24, .82):
        C((0, .05, z), .8, .8, .07, 'dark', 6)                      # hoops
    C((0, .05, .96), .68, .68, .05, 'water', 6)                     # water
    for i in range(5):                                              # bobbing apples
        a = i*1.15+.3
        x, y = .42*math.cos(a), .05+.36*math.sin(a)
        S((x, y, 1.02), (.115, .105, .1), ('apple', 'gold', 'greenapple')[i % 3], 0)
        B((x, y, 1.14), (.025, .025, .08), 'bark', (0, .3, 0))
    for sx in (-1, 1):                                              # bunting posts
        L((sx*1.25, .45, .05), (sx*1.25, .45, 1.95), .045, .038, 'darkwood', 6)
        C((sx*1.25, .45, .14), .24, .18, .2, 'stone2', 6)
        S((sx*1.25, .45, 2.02), (.08,)*3, 'apple', 0)
    bunting((-1.25, .38, 1.92), (1.25, .38, 1.92), 4)
    B((-.95, -.62, .5), (.55, .4, .1), 'cream', (0, 0, .08))        # towel stack
    B((-.95, -.62, .62), (.5, .36, .1), 'teal2', (0, 0, -.05))
    B((-.95, -.62, .36), (.6, .44, .28), 'wood2')                   # stool under
    C((1.02, -.6, .36), .26, .2, .4, 'straw', 6)                    # basket
    apples_heap(1.02, -.6, .58, 3, .14)
    lantern_on_ground(-1.32, -.55, .88)
    lantern_on_ground(1.34, .62, .82)

def harvest_weigh_station():
    ground(2.9, 2.1)
    for sx in (-1, 1):
        L((sx*1.0, .3, .05), (sx*1.0, .3, 2.05), .055, .046, 'darkwood', 6)
        C((sx*1.0, .3, .15), .27, .2, .24, 'stone2', 6)
    L((-1.18, .3, 2.02), (1.18, .3, 2.02), .042, .042, 'darkwood', 6)
    B((0, .22, 2.18), (.84, .05, .3), 'pale')                       # blank sign
    S((-.28, .16, 2.2), (.08, .07, .08), 'apple', 0); S((.28, .16, 2.2), (.08, .07, .08), 'gold', 0)
    # hanging scale, left: chains + pan of apples
    for dx, dy in ((-.3, 0), (.3, 0), (0, -.28)):
        L((-.55, .28, 2.0), (-.55+dx, .18+dy, 1.28), .012, .012, 'dark', 4)
    C((-.55, .12, 1.22), .42, .3, .14, 'brass', 6)                  # pan
    apples_heap(-.55, .12, 1.34, 5, .2)
    # dial + weights, right
    ring((.58, .18, 1.62), .3, .045, 'brass', rot=(math.pi/2, 0, 0), maj=7, mnr=3)
    C((.58, .2, 1.62), .28, .28, .05, 'cream', 9, rot=(math.pi/2, 0, 0))
    B((.66, .13, 1.72), (.035, .03, .3), 'apple', (0, 0, -.7))      # needle
    S((.58, .12, 1.62), (.05,)*3, 'brass2', 0)
    L((.58, .28, 2.0), (.58, .24, 1.94), .014, .014, 'dark', 4)
    B((.62, .05, .62), (1.0, .72, .08), 'wood2')                    # weight bench
    for sx in (-1, 1):
        B((.62+sx*.42, .05, .32), (.09, .6, .56), 'darkwood')
    for i, (dx, h) in enumerate(((-.3, .34), (0, .26), (.3, .18))):
        C((.62+dx, .0, .66+h/2), .13-i*.02, .09-i*.015, h, 'stone2', 6)
    B((-.72, -.55, .38), (.78, .55, .5), 'wood')                    # crate
    apples_heap(-.72, -.55, .68, 4, .22)
    lantern_on_ground(1.28, -.62, .88)
    tuft(-1.28, .62, .85)

def sapling_nursery_row():
    ground(3.0, 2.1)
    for z in (.62, 1.05):                                           # back fence
        B((0, .68, z), (2.7, .05, .11), 'wood2')
    for x in (-1.25, 0, 1.25):
        B((x, .68, .62), (.09, .07, 1.1), 'darkwood')
    for i, x in enumerate((-.88, 0, .88)):                          # potted saplings
        C((x, .05, .36), .3, .22, .48, 'russet', 6)                 # pot
        C((x, .05, .62), .32, .32, .09, 'rose', 6)                  # rim
        L((x, .05, .66), (x+.06*(i-1), .05, 1.42), .04, .028, 'bark', 6)
        blossom_puff(x-.16, .05, 1.52, .3, 'leaf2')
        blossom_puff(x+.2, .08, 1.66, .34, 'leaf')
        blossom_puff(x+.02, -.06, 1.86, .3, 'blossom' if i == 1 else 'leaf2')
        S((x+.28, -.14, 1.5), (.065,)*3, 'greenapple', 0)
        B((x+.1, -.2, 1.08), (.06, .03, .3), ('rose', 'gold2', 'teal2')[i],
          (0, 0, .15))                                              # graft ribbon
        B((x-.18, -.3, .52), (.2, .03, .26), 'cream', (.3, 0, 0))   # label
    C((-1.28, -.62, .3), .2, .15, .34, 'teal', 6)                   # watering can
    L((-1.44, -.66, .4), (-1.66, -.74, .58), .035, .05, 'teal2', 5)
    ring((-1.28, -.62, .54), .15, .02, 'teal2', rot=(0, math.pi/2, 0), maj=7, mnr=3)
    C((1.3, -.6, .3), .24, .18, .36, 'straw', 6)                    # basket
    apples_heap(1.3, -.6, .5, 3, .13)
    lantern(-.48, -.78, .58, .8)
    C((-.48, -.78, .15), .19, .14, .11, 'stone2', 6)

def chorling_song_swing():
    ground(3.0, 2.2)
    # open Chorling swing in the orchard, NEVER caged: blossom branch
    # arch, open swing perch, nest bowl with warm song-light, bench.
    for sx in (-1, 1):
        L((sx*1.05, .35, .05), (sx*.96, .35, 1.55), .065, .052, 'bark', 6)
        C((sx*1.05, .35, .14), .28, .21, .24, 'stone2', 6)
        L((sx*.96, .35, 1.52), (sx*.48, .3, 2.06), .05, .038, 'wood', 6)
        L((sx*.48, .3, 2.06), (sx*.05, .28, 2.2), .038, .032, 'wood2', 6)
    for x, z, r, c in ((-.66, 2.14, .34, 'blossom'), (-.2, 2.34, .4, 'leaf2'),
                       (.3, 2.34, .38, 'blossom2'), (.7, 2.12, .3, 'leaf')):
        blossom_puff(x, .3, z, r, c)
    for x in (-.42, .48):
        S((x, .0, 2.06), (.07, .065, .07), 'apple', 0)
    L((-1.36, -.05, 1.36), (-.98, .3, 1.3), .038, .026, 'wood2', 6)  # side perch
    C((-1.32, -.07, 1.4), .19, .125, .12, 'rose', 6)                # nest bowl
    ring((-1.32, -.07, 1.48), .17, .042, 'gold2', maj=7, mnr=3)
    S((-1.32, -.07, 1.52), (.1, .085, .07), 'amber', 0)             # song-light
    S((-1.32, -.11, 1.54), (.055, .05, .045), 'amber2', 0)
    for sx in (-1, 1):                                              # open swing perch
        L((sx*.26, .24, 2.12), (sx*.26, .24, 1.42), .013, .013, 'rope', 4)
    L((-.36, .24, 1.4), (.36, .24, 1.4), .033, .028, 'wood2', 6)
    S((0, .24, 1.5), (.26, .19, .1), 'gold2', 0)
    B((0, -.45, .42), (1.35, .6, .12), 'wood2')                     # bench below
    B((0, -.45, .54), (1.24, .52, .12), 'teal2')
    B((-.34, -.45, .66), (.48, .4, .13), 'cushion', (0, 0, .06))
    B((.36, -.45, .65), (.44, .38, .12), 'gold2', (0, 0, -.05))
    for sx in (-1, 1):
        B((sx*.58, -.45, .2), (.1, .48, .34), 'darkwood')
    bunting((-.96, .14, 1.84), (.96, .14, 1.84), 3)
    for x in (-.78, .82):                                           # mini lanterns
        L((x, .22, 1.84), (x, .18, 1.66), .011, .011, 'rope', 4)
        C((x, .16, 1.6), .12, .05, .1, 'brass', 5)
        S((x, .16, 1.44), (.1, .09, .12), 'amber', 0)
        C((x, .16, 1.3), .09, .07, .06, 'brass', 5)
    tuft(-1.2, -.72, .9); tuft(1.24, -.68, .85)

PROPS = [('beehive_skep_row', beehive_skep_row, 'Beehive skep row: three straw skeps with dark entrances on a bench, five tiny bees, honey pots, flower tufts and a lit lantern'),
         ('blossom_archway', blossom_archway, 'Blossom archway: two orchard trunks arching into pink and white blossom puffs with young green fruit, fallen petals, bunting and lit lanterns at both feet'),
         ('cider_barrel_stand', cider_barrel_stand, 'Cider barrel stand: two hooped barrels on a wooden stand with apples on the lids, brass tap filling a mug with foaming cider, blank sign and lit lantern'),
         ('pie_cooling_rack', pie_cooling_rack, 'Pie cooling rack: roofed three-shelf rack with five lattice-topped pies cooling, steam wisps, folded cloth and a lit lantern'),
         ('pruning_tool_post', pruning_tool_post, 'Pruning tool post: leafy-capped post with hanging shears, saw, sickle and trowel, graft ribbons, watering can, apple bucket and lit lantern'),
         ('fox_offering_stump', fox_offering_stump, 'Fox offering stump: ringed tree stump with an offering bowl of apples and a honey jar, a friendly sitting fox with cream chest and tail tip beside it (chain of whispers), mushrooms and lit lantern'),
         ('apple_sorting_table', apple_sorting_table, 'Apple sorting table: three labelled bins of red, gold and green apples on a trestle table, basket and sack below, lit lantern behind'),
         ('windfall_wheelbarrow', windfall_wheelbarrow, 'Windfall wheelbarrow: teal wheelbarrow heaped with windfall apples and leaves, spoked wheel, leaning rake, fallen apples and lit lantern'),
         ('apple_bobbing_tub', apple_bobbing_tub, 'Apple bobbing tub: hooped harvest-festival tub of water with six bobbing apples and a ripple ring, bunting posts, towel stack, basket and lit lanterns'),
         ('harvest_weigh_station', harvest_weigh_station, 'Harvest weigh station: beam frame with hanging brass scale pan of apples, cream dial with red needle, stone weights on a bench, apple crate and lit lantern'),
         ('sapling_nursery_row', sapling_nursery_row, 'Sapling nursery row: three potted grafted saplings with coloured graft ribbons and labels before a fence, watering can, apple basket and lit lantern'),
         ('chorling_song_swing', chorling_song_swing, 'Chorling song swing: open blossom branch arch with open swing perch and nest bowl with warm song-light for Chorlings (never caged, no door, no bars), cushion bench below, bunting and mini lit lanterns')]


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
kit, mat = 'orchard_boughs_batch2', 'OrchardBoughsBatch2Vertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_orchard_boughs_batch2.py',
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
