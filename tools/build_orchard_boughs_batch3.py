"""Orchard Boughs batch 3 kit (lean): 12 cozy harvest/festival props
complementing orchard_boughs_story/batch2 without duplicating those
kinds (streamer poles, bell post, windbent sapling, scarecrow,
blossom perch, wind chime, ladder cart, cider press, fruit crates,
grafting bench, harvest baskets, blossom archway, sapling nursery,
apple bobbing tub, beehive skeps, pruning post, weigh station,
sorting table, pie rack, wheelbarrow, cider barrel stand, Chorling
song swing, fox offering stump already exist there). Lean batch:
average <=850 tris. Cozy storybook, never grim, every chapter ends
on a light: a chapter-light lantern stand and lit lanterns
throughout; chain of whispers owl perch + fox trail post; Quiet
Chorus moss bells; open Chorling perch ring (never caged); harvest
festival arch, picnic blanket, fruit drying rack, seed packet
exchange, pollinator flower steps, ribbon dance pole, apple shade
hammock. NEVER visual-answer open mysteries: no Bell maker/crack,
no energy source, no XII, no Listener, no wall builder, no
Chorling origins. No species-coded villains. Blank boards/packets/
book pages, nothing written. Procedural low-poly GLBs, primitives
only.

Run: blender --background --factory-startup --python tools/build_orchard_boughs_batch3.py -- [--sheet /abs/sheet.png]
Writes art/models/orchard_boughs_batch3/ (+MANIFEST.json). Pack after build:
GLTFPACK=~/workspace/studio-tools/bin/gltfpack python3 tools/pack_kit_glbs.py art/models/orchard_boughs_batch3
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE
vertex-colour material.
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
random.seed(121904)
PAL = dict(wood='8a6a48', wood2='a8845c', darkwood='5f4630', bark='6e5138',
           pale='e8d3a8', cream='fff3d0', amber='ffb84e', amber2='ffe6a8',
           brass='b08a4c', brass2='d9b06a', copper='b87347', copper2='d99a6a',
           grass='5e8a4a', grass2='86b25e', moss='4a7a52', leaf='5e9448',
           gold='d9b84e', gold2='e8d078', sky='6ab4d9', sky2='c4e2ee',
           puddle='7ab8d9', puddle2='a8d4ec', stone='9a948a', stone2='7d7a72',
           stone3='b8b2a4', slate='5e6e7e', slate2='7e92a4', rope='c8a878',
           heather='9a6ab0', heather2='c09ad0', rose='d98a7a', rose2='eab09a',
           cushion='b85e6a', cushion2='e3c46a', teal='2e7a7a', teal2='3e9a94',
           dark='3a322a', russet='c96a3a', ceramic='7ab0c9', plum='7a4a7e',
           frog='6fae4e', frog2='9ac25e', cloud='eef2f4', cloud2='c9d4dc',
           orange='e08a3e', canvas='e8dcc0', canvas2='d9c8a0', soil='5a4632',
           red='c94e4e', violet='8a6ac9')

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
    bpy.ops.mesh.primitive_uv_sphere_add(segments=6+3*detail, ring_count=3+detail, radius=1, location=p)
    o = bpy.context.object; o.scale = s
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return paint(o, c)

def L(a, b, r1, r2, c, n=6):
    a, b = Vector(a), Vector(b); d = b - a
    o = C((a+b)/2, r1, r2, d.length, c, n)
    o.rotation_euler = d.to_track_quat('Z', 'Y').to_euler()
    return o

def ring(p, r, t, c, rot=(0, 0, 0), maj=6, mnr=3):
    bpy.ops.mesh.primitive_torus_add(location=p, rotation=rot, major_radius=r, minor_radius=t,
                                     major_segments=maj, minor_segments=mnr)
    return paint(bpy.context.object, c)

# ---------------- shared helpers (lean) ----------------
def ground(w=2.6, d=1.9):
    for z, r, cc, h in ((.05, w/2, 'grass', .1), (.115, w/2-.32, 'grass2', .05)):
        o = C((0, 0, z), r, r-.1, h, cc, 6)
        o.scale = (1, d/w, 1)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

def lantern(x, y, z, s=1.0):
    """Lean lit lantern; z is glass centre. Every chapter ends on a light."""
    C((x, y, z+.27*s), .19*s, .08*s, .15*s, 'brass', 6)
    S((x, y, z), (.15*s, .13*s, .18*s), 'amber', 0)
    B((x, y-.03*s, z), (.13*s, .11*s, .18*s), 'amber2', (0, 0, .5))
    C((x, y, z-.23*s), .13*s, .1*s, .09*s, 'brass', 6)
    for sx in (-1, 1):
        B((x+sx*.14*s, y, z), (.03*s, .03*s, .42*s), 'brass2')

def lantern_on_stone(x, y, s=.9):
    C((x, y, .13), .22, .17, .1, 'stone2', 6)
    lantern(x, y, .46*s+.06, s)

def tuft(x, y, s=1.0):
    for dx, h, c in ((0, .4, 'grass'), (.1, .32, 'gold2')):
        L((x+dx*s, y, .1), (x+(dx+.13)*s, y, (.1+h)*s), .032*s, .008*s, c, 4)

def heather(x, y, n=2):
    for i in range(n):
        a = i*2.1 + x
        fx, fy = x+.14*math.cos(a), y+.11*math.sin(a)
        B((fx, fy, .2), (.2, .18, .16), 'moss', (0, 0, a))
        B((fx, fy, .32), (.13, .12, .11), 'heather' if i % 2 else 'heather2', (0, 0, a+.6))

def puddle(x, y, rx=.42, ry=.3):
    o = C((x, y, .145), rx, rx, .03, 'puddle', 6)
    o.scale = (1, ry/rx, 1)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    ring((x-.08, y, .165), .13, .014, 'puddle2', maj=6, mnr=3)

def bunting(a, b, n=5):
    a, b = Vector(a), Vector(b)
    prev = None
    cols = ('rose', 'gold2', 'teal2', 'cream', 'heather2')
    for i in range(n+1):
        t = i/n
        p = a.lerp(b, t); p.z -= math.sin(t*math.pi)*.2
        if prev is not None:
            L(prev, p, .013, .013, 'rope', 4)
            mid = (Vector(prev)+p)/2
            C((mid.x, mid.y, mid.z-.1), .08, .012, .18, cols[i % len(cols)], 4,
              rot=(0, 0, math.pi/4))
        prev = tuple(p)

def sprout(x, y, z, s=1.0, c='leaf'):
    L((x, y, z), (x, y, z+.18*s), .018*s, .012*s, 'moss', 4)
    S((x, y, z+.24*s), (.13*s, .07*s, .07*s), c, 0)

PAL.update(dict(apple='c93a3a', apple2='e86a4e', blossom='f2b8c6', blossom2='f7d3dd',
                pear='b8c95e', plumfruit='7a4a8e', blanket='c95e5e', blanket2='f2e3c2',
                basket='c49a5e', honey='e8a83e', ribbon='e86a8a', ribbon2='6ab4d9',
                fox='d97a3e', fox2='f2e3c2', owl='8a6a9e', owl2='e8d3f2'))
random.seed(121902)

def apple(x, y, z, s=1.0, c='apple'):
    S((x, y, z), (.11*s, .1*s, .11*s), c, 0)
    B((x+.05*s, y, z+.13*s), (.09*s, .04*s, .04*s), 'leaf', (0, 0, .5))

def blossom_puff(x, y, z, s=1.0):
    S((x, y, z), (.2*s, .16*s, .16*s), 'blossom', 0)
    S((x+.13*s, y-.05*s, z+.08*s), (.13*s, .11*s, .11*s), 'blossom2', 0)
    S((x-.12*s, y+.04*s, z+.06*s), (.12*s, .1*s, .1*s), 'leaf', 0)

def basket(x, y, z, s=1.0, fruit='apple'):
    C((x, y, z+.16*s), .26*s, .2*s, .32*s, 'basket', 6)
    ring((x, y, z+.33*s), .26*s, .03*s, 'wood2', maj=6, mnr=3)
    for dx, dy in ((-.11, 0), (.11, .04), (0, -.1)):
        S((x+dx*s, y+dy*s, z+.4*s), (.1*s, .09*s, .1*s), fruit, 0)

# ---------------- Orchard Boughs batch 3 kit (lean) ----------------
def harvest_festival_arch():
    ground(3.0, 1.9)
    for sx in (-1, 1):  # orchard-wood feet, walk-under stays open
        C((sx*1.15, .2, .16), .3, .24, .28, 'stone2', 6)
        L((sx*1.15, .2, .2), (sx*1.05, .2, 1.85), .07, .055, 'bark', 6)
        S((sx*1.05, .2, 1.95), (.24, .19, .19), 'blossom', 0)
        lantern_on_stone(sx*1.3, -.55, .85)
    prev = None
    cols = ('apple', 'gold2', 'blossom', 'pear', 'apple2', 'blossom2')
    for i in range(9):  # fruit-and-blossom garland arc
        a = math.pi * i / 8
        p = (1.08*math.cos(a), .2, 1.8 + .55*math.sin(a))
        if prev is not None:
            L(prev, p, .035, .035, 'moss', 4)
        if i in (1, 3, 5, 7):
            apple(p[0], p[1]-.08, p[2]-.12, 1.35, cols[i % len(cols)])
        if i in (2, 4, 6):
            blossom_puff(p[0], p[1], p[2]+.02, .85)
        prev = p
    C((0, -.4, .15), .3, .26, .09, 'stone3', 6)
    basket(-.85, -.6, .08, .9)

def owl_whisper_perch():
    ground(2.6, 1.9)
    L((-.1, .3, .05), (-.02, .3, 1.6), .075, .055, 'bark', 6)
    C((-.1, .3, .14), .32, .25, .24, 'stone2', 6)
    L((-.02, .3, 1.5), (.78, .2, 1.85), .045, .03, 'wood', 6)   # open perch branch
    L((-.02, .3, 1.28), (-.8, .24, 1.58), .04, .028, 'wood2', 6)
    blossom_puff(.82, .2, 1.92, .9); blossom_puff(-.84, .24, 1.64, .8)
    for x, z, c, belly in ((.4, 2.02, 'owl', 'owl2'), (-.5, 1.72, 'slate', 'sky2')):
        S((x, .18, z), (.21, .18, .26), c, 0)                    # round owl, chain of whispers
        S((x, .03, z-.05), (.15, .07, .18), belly, 0)
        for sx in (-1, 1):
            C((x+sx*.13, .18, z+.28), .05, .01, .14, c, 5)
            S((x+sx*.08, .01, z+.1), (.055, .03, .055), 'amber2', 0)
            S((x+sx*.08, -.01, z+.1), (.028, .02, .028), 'dark', 0)
            L((x+sx*.07, .16, z-.24), (x+sx*.07, .16, z-.34), .018, .014, 'gold', 4)
        C((x, 0, z+.02), .035, .008, .07, 'orange', 5, rot=(math.pi/2, 0, 0))
    # little blank message leaf tied below, nothing written
    B((.05, .12, 1.28), (.16, .03, .2), 'cream', (0, 0, .3))
    lantern_on_stone(.98, -.55, .85); heather(-1.05, .58, 2)

def fox_whisper_trail_post():
    ground(2.7, 1.9)
    L((-.75, .35, .05), (-.75, .35, 1.55), .05, .042, 'darkwood', 6)  # trail post
    C((-.75, .35, .13), .24, .18, .2, 'stone2', 6)
    for z, c, yaw in ((1.32, 'wood2', .25), (1.05, 'wood', -.2)):  # blank direction boards
        B((-.75, .3, z), (.72, .05, .18), c, (0, 0, yaw))
    lantern(-.75, .05, 1.62, .85)
    # friendly fox sitting by the post, next link in the chain
    x, y = .35, -.05
    S((x, y, .42), (.3, .24, .36), 'fox', 0)
    S((x, y-.16, .38), (.2, .1, .26), 'fox2', 0)
    S((x, y-.04, .86), (.24, .2, .22), 'fox', 0)
    C((x, y-.24, .8), .09, .03, .2, 'fox2', 5, rot=(math.pi/2.3, 0, 0))
    S((x, y-.32, .76), (.04, .035, .04), 'dark', 0)
    for sx in (-1, 1):
        C((x+sx*.15, y, 1.12), .08, .015, .24, 'fox', 5)
        C((x+sx*.15, y-.03, 1.1), .045, .01, .16, 'dark', 5)
        S((x+sx*.1, y-.2, .92), (.04, .03, .04), 'dark', 0)
        S((x+sx*.2, y-.18, .14), (.1, .14, .09), 'fox', 0)
    L((x+.26, y+.12, .3), (x+.62, y+.3, .55), .11, .16, 'fox', 6)   # big tail
    S((x+.66, y+.32, .6), (.15, .13, .15), 'fox2', 0)
    for i, dx in enumerate((-.15, .12, .4)):  # paw-print trail stones leading away
        C((dx, -.68+.05*i, .14), .13, .11, .05, 'stone3', 6)
        B((dx, -.68+.05*i, .18), (.09, .1, .03), 'bark', (0, 0, .4))
    basket(-.95, -.6, .08, .85, 'apple2'); heather(1.05, .6, 2)

def moss_bell_quiet_corner():
    ground(2.7, 1.9)
    for sx in (-1, 1):  # low wooden frame, bells hang open and still
        L((sx*.9, .3, .05), (sx*.9, .3, 1.6), .05, .042, 'darkwood', 6)
        C((sx*.9, .3, .13), .22, .17, .2, 'stone2', 6)
    L((-1.0, .3, 1.58), (1.0, .3, 1.58), .04, .04, 'wood', 6)
    for x, s in ((-.55, 1.0), (0, 1.25), (.55, 1.0)):  # Quiet Chorus moss bells
        L((x, .3, 1.56), (x, .3, 1.34), .016, .016, 'rope', 4)
        C((x, .3, 1.12*s), .2*s, .09*s, .38*s, 'brass', 6)
        S((x, .22, 1.2*s), (.17*s, .12*s, .16*s), 'moss', 0)      # moss wrapping
        S((x+.1*s, .18, 1.02*s), (.1*s, .08*s, .1*s), 'grass2', 0)
        S((x, .3, .9*s), (.06*s, .06*s, .07*s), 'moss', 0)        # moss-wrapped clapper
    B((0, -.35, .3), (1.3, .5, .12), 'stone3')                    # quiet sitting stone
    B((-.3, -.38, .4), (.4, .34, .07), 'cushion')
    B((.32, -.38, .4), (.4, .34, .07), 'teal2')
    for x in (-1.05, 1.05):
        S((x, .55, .24), (.24, .2, .18), 'moss', 0)
    lantern_on_stone(1.08, -.58, .8); heather(-1.12, -.5, 2)

def chorling_open_perch_ring():
    ground(2.7, 1.9)
    L((0, .35, .05), (0, .35, 1.5), .055, .045, 'bark', 6)  # open perch, never caged
    C((0, .35, .13), .26, .2, .2, 'stone2', 6)
    ring((0, .3, 1.52), .42, .035, 'wood2', maj=7, mnr=3)    # open ring perch, no bars/door
    for a in (.6, 2.4, 4.2):
        L((0, .35, 1.42), (.42*math.cos(a), .3+.42*math.sin(a), 1.5), .016, .016, 'rope', 4)
    blossom_puff(-.48, .3, 1.58, .65); blossom_puff(.48, .3, 1.58, .65)
    S((.14, .12, 1.66), (.14, .12, .16), 'amber', 0)         # warm song-light resting
    S((.14, .06, 1.7), (.08, .07, .1), 'amber2', 0)
    C((-.55, -.5, .22), .3, .22, .3, 'ceramic', 6)           # dewberry bowl offered
    for dx, dy in ((-.12, 0), (.1, .06), (0, -.12)):
        S((-.55+dx, -.5+dy, .42), (.09, .08, .08), 'plumfruit', 0)
    B((.55, -.5, .24), (.55, .4, .1), 'cushion2')            # resting cushion
    B((.55, -.5, .31), (.42, .3, .06), 'cushion')
    lantern_on_stone(1.05, -.58, .85); heather(-1.1, .6, 2)

def chapter_light_lantern_stand():
    ground(2.5, 1.8)
    C((0, .25, .18), .42, .34, .3, 'stone2', 6)
    L((0, .25, .25), (0, .25, 1.95), .05, .042, 'darkwood', 6)
    L((-.5, .25, 1.82), (.5, .25, 1.82), .032, .032, 'wood', 5)
    lantern(0, .1, 2.12, 1.25)                               # the chapter-ends-on-light lantern
    lantern(-.5, .18, 1.55, .8); lantern(.5, .18, 1.55, .8)
    blossom_puff(-.62, .3, 1.9, .6); blossom_puff(.62, .3, 1.9, .6)
    for sx in (-1, 1):  # small fruit garland swags
        apple(sx*.35, .14, 1.72, .9, 'apple' if sx < 0 else 'pear')
    basket(-.8, -.55, .08, .9); basket(.8, -.55, .08, .9, 'plumfruit')
    C((0, -.62, .14), .26, .22, .08, 'stone3', 6)

def harvest_picnic_blanket():
    ground(2.9, 2.0)
    B((0, -.05, .16), (1.9, 1.3, .05), 'blanket')            # checked picnic blanket
    for dx in (-.6, 0, .6):
        B((dx, -.05, .19), (.28, 1.3, .02), 'blanket2')
    for dy in (-.4, .3):
        B((0, dy, .195), (1.9, .2, .02), 'blanket2')
    basket(-.62, -.3, .18, 1.0); basket(.62, .25, .18, .9, 'pear')
    C((.1, -.35, .3), .3, .3, .06, 'cream', 7)               # pie plate
    C((.1, -.35, .36), .26, .2, .1, 'gold2', 7)
    B((.1, -.35, .43), (.36, .07, .04), 'russet', (0, 0, .5))
    B((.1, -.35, .43), (.36, .07, .04), 'russet', (0, 0, -.5))
    for x, c in ((-.25, 'ceramic'), (.48, 'rose2')):   # mugs
        C((x, -.42, .28), .1, .08, .14, c, 6)
    C((-.15, .35, .34), .14, .11, .3, 'honey', 6)            # honey jar
    S((-.15, .35, .52), (.1, .09, .05), 'gold', 0)
    B((.55, -.28, .24), (.4, .3, .05), 'cream', (0, 0, -.35))  # blank-paged book
    B((.55, -.28, .21), (.44, .34, .03), 'teal', (0, 0, -.35))
    lantern_on_stone(-1.18, .62, .8); heather(1.2, .65, 2)

def fruit_garland_drying_rack():
    ground(2.8, 1.9)
    for sx in (-1, 1):
        L((sx*1.0, -.3, .05), (sx*1.0, .25, 1.7), .045, .038, 'darkwood', 6)
        L((sx*1.0, .75, .05), (sx*1.0, .25, 1.7), .045, .038, 'darkwood', 6)
    cols = ('apple', 'pear', 'apple2', 'plumfruit', 'gold2')
    for row, (y, z) in enumerate(((.02, 1.32), (.25, 1.62), (.48, 1.32))):
        L((-1.05, y, z), (1.05, y, z), .026, .026, 'wood2', 5)
        for i in range(4):  # fruit slices strung to dry in the wind
            x = -.66 + i*.44
            L((x, y, z), (x, y, z-.14), .01, .01, 'rope', 4)
            B((x, y-.02, z-.27), (.17, .035, .17), cols[(i+row) % len(cols)], (0, 0, math.pi/4))
            B((x, y-.045, z-.27), (.08, .04, .08), 'cream', (0, 0, math.pi/4))
    basket(-.75, -.62, .08, .95); basket(.75, -.62, .08, .95, 'pear')
    lantern_on_stone(1.12, -.55, .8); heather(-1.15, .62, 2)

def seed_packet_exchange_stand():
    ground(2.7, 1.9)
    B((0, .15, .72), (1.7, .7, .08), 'wood2')                # exchange counter
    for sx in (-1, 1):
        B((sx*.74, .15, .36), (.1, .55, .68), 'darkwood')
        L((sx*.85, .42, .05), (sx*.85, .42, 1.5), .04, .035, 'darkwood', 5)
    B((0, .42, 1.56), (1.95, .55, .06), 'blanket', (math.radians(-14), 0, 0))  # awning
    for dx in (-.6, 0, .6):
        B((dx, .4, 1.58), (.3, .56, .03), 'blanket2', (math.radians(-14), 0, 0))
    cols = ('rose2', 'gold2', 'teal2', 'cream', 'heather2', 'pear')
    for i in range(6):  # blank seed packets in a row, nothing written
        x = -.68 + i*.27
        B((x, .02, .92), (.2, .04, .3), cols[i], (math.radians(-12), 0, .06*((i % 3)-1)))
        S((x, -.01, .98), (.055, .03, .055), 'leaf', 0)
    for x, c in ((-.55, 'ceramic'), (.55, 'rose2')):         # seedling pots to swap
        C((x, -.32, .84), .13, .1, .18, c, 6)
        sprout(x, -.32, .92, .9)
    basket(-1.0, -.58, .08, .85, 'pear')
    lantern_on_stone(1.05, -.58, .8); heather(1.12, .6, 2)

def pollinator_flower_steps():
    ground(2.9, 2.0)
    for i in range(3):  # terraced flower steps for orchard pollinators
        B((0, -.55+i*.42, .22+i*.3), (2.2-i*.35, .5, .44+i*.1), 'wood')
        B((0, -.55+i*.42, .47+i*.35), (2.05-i*.35, .42, .07), 'soil')
    cols = ('blossom', 'gold2', 'heather2', 'rose2', 'cream')
    for i in range(3):
        for j, dx in enumerate((-.7, 0, .7)):
            x = dx * (1 - i*.14); y = -.55 + i*.42; z = .5 + i*.35
            sprout(x, y, z, .85)
            S((x, y-.04, z+.3), (.11, .09, .1), cols[(i+j) % len(cols)], 0)
    for x, z in ((-.55, 1.35), (.35, 1.15)):  # two round bees visiting
        S((x, -.15, z), (.13, .11, .11), 'gold2', 0)
        B((x, -.15, z), (.07, .12, .12), 'dark')
        S((x-.05, -.1, z+.12), (.1, .05, .03), 'sky2', 0)
        S((x+.06, -.1, z+.12), (.1, .05, .03), 'sky2', 0)
    C((1.15, -.62, .26), .18, .14, .36, 'honey', 6)          # honey pot
    S((1.15, -.62, .47), (.12, .11, .05), 'gold', 0)
    lantern_on_stone(-1.2, -.6, .8)

def ribbon_dance_pole():
    ground(2.7, 1.9)
    C((0, .25, .16), .4, .32, .28, 'stone2', 6)
    L((0, .25, .2), (0, .25, 2.25), .045, .038, 'wood2', 6)  # harvest dance pole
    blossom_puff(0, .25, 2.38, 1.0)
    lantern(0, .02, 2.02, .75)
    cols = ('ribbon', 'gold2', 'ribbon2', 'blossom', 'teal2', 'cream')
    for i in range(6):  # ribbons streaming in the orchard wind
        a = i * math.tau / 6
        x2, y2 = 1.05*math.cos(a), .25+.62*math.sin(a)
        mid = ((x2)*.55, .25+(y2-.25)*.55, 1.78)
        L((0, .25, 2.18), mid, .03, .024, cols[i], 4)
        L(mid, (x2, y2, 1.28), .024, .014, cols[i], 4)
        B((x2, y2, 1.2), (.09, .04, .16), cols[i], (0, 0, a))
    for i in range(6):  # stepping stones of the dance circle
        a = i * math.tau / 6 + .3
        C((1.08*math.cos(a), .25+.68*math.sin(a), .14), .2, .17, .07, 'stone3', 6)
    basket(-1.05, -.62, .08, .85); lantern_on_stone(1.08, -.6, .8)

def apple_shade_hammock():
    ground(3.0, 1.9)
    for sx in (-1, 1):  # two young orchard trees
        L((sx*1.2, .3, .05), (sx*1.12, .3, 1.55), .065, .05, 'bark', 6)
        C((sx*1.2, .3, .13), .26, .2, .2, 'stone2', 6)
        S((sx*1.1, .3, 1.85), (.42, .34, .36), 'leaf', 0)
        S((sx*.88, .18, 1.68), (.2, .16, .16), 'blossom', 0)
        apple(sx*1.28, .05, 1.6, .95); apple(sx*.95, .5, 1.95, .9, 'apple2')
    prev = None
    for i in range(7):  # sagging striped hammock, open and cozy
        t = i / 6; x = -1.05 + 2.1*t; z = 1.18 - .42*math.sin(t*math.pi)
        B((x, .12, z), (.34, .62, .045), 'blanket' if i % 2 else 'blanket2',
          (0, math.radians(24*math.cos(t*math.pi)), 0))
        if prev is not None:
            L(prev, (x, .12, z+.03), .014, .014, 'rope', 4)
        prev = (x, .12, z+.03)
    for sx in (-1, 1):
        L((sx*1.05, .12, 1.2), (sx*1.14, .3, 1.45), .016, .016, 'rope', 4)
    B((-.72, .1, .92), (.36, .34, .1), 'cushion2', (0, .3, 0))  # pillow
    basket(.75, -.62, .08, .9)
    lantern_on_stone(-1.25, -.6, .8); heather(1.28, .62, 2)

PROPS = [('harvest_festival_arch', harvest_festival_arch, 'Harvest festival arch: fruit-and-blossom garland arc between two orchard-wood posts with bunting, stepping stones, fruit baskets and lit lanterns, walk-under open'),
         ('owl_whisper_perch', owl_whisper_perch, 'Owl whisper perch: open branch perch with two round owls (plum and slate) and a blank message leaf, chain of whispers, lit lantern'),
         ('fox_whisper_trail_post', fox_whisper_trail_post, 'Fox whisper trail post: friendly sitting fox beside a blank-board trail post with lit lantern and paw-print trail stones, chain of whispers'),
         ('moss_bell_quiet_corner', moss_bell_quiet_corner, 'Moss bell quiet corner: three moss-wrapped bells with moss clappers hanging still in a low frame over cushion sitting stones (Quiet Chorus clue), lit lantern'),
         ('chorling_open_perch_ring', chorling_open_perch_ring, 'Chorling open perch ring: open ring perch on a post with warm song-light resting, dewberry bowl offered and resting cushion (never caged, no door, no bars), lit lantern'),
         ('chapter_light_lantern_stand', chapter_light_lantern_stand, 'Chapter-light lantern stand: tall stand with one large lit lantern and two small lit lanterns, blossom puffs, bunting swags and fruit baskets (every chapter ends on a light)'),
         ('harvest_picnic_blanket', harvest_picnic_blanket, 'Harvest picnic blanket: checked blanket with fruit baskets, lattice pie, mugs, honey jar and blank-paged book, lit lantern'),
         ('fruit_garland_drying_rack', fruit_garland_drying_rack, 'Fruit garland drying rack: A-frame rack with three strings of fruit slices drying in the orchard wind, fruit baskets, lit lantern'),
         ('seed_packet_exchange_stand', seed_packet_exchange_stand, 'Seed packet exchange stand: striped-awning counter with a row of blank seed packets and seedling pots to swap, lit lantern'),
         ('pollinator_flower_steps', pollinator_flower_steps, 'Pollinator flower steps: three terraced flower beds with two round visiting bees and a honey pot, lit lantern'),
         ('ribbon_dance_pole', ribbon_dance_pole, 'Ribbon dance pole: harvest dance pole with blossom crown, six wind-streamed ribbons, dance-circle stepping stones and lit lantern'),
         ('apple_shade_hammock', apple_shade_hammock, 'Apple shade hammock: striped hammock sagging between two young blossom apple trees with pillow, fruit basket and lit lantern')]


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
kit, mat = 'orchard_boughs_batch3', 'OrchardBoughsBatch3Vertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
avg = sum(r['tris'] for r in rows) / len(rows)
print('AVG_TRIS', round(avg, 1), flush=True)
assert avg <= 850, ('lean avg', avg)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_orchard_boughs_batch3.py',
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
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.3, .36, .34, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.38, .44, .5, 1); sc.world = w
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
