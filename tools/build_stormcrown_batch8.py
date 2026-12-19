"""Storm Crown batch 8 kit (lean): 12 cozy dawn-after-storm props
complementing stormcrown_story/batch2/batch3/batch4/batch5/batch6/batch7
without duplicating those kinds. Lean batch: average <=700 tris target
(ratchet: leaner than kit average). Answering lanterns at dawn
after the storm: whisper chain in new forms (frog lantern raft,
turtle lantern cart, rat bakery cart, fox scarf line, owl letter
desk, salamander brick kiln), cabal motifs (moss bell answering
chime stand Quiet Chorus, chalk hand waystone pair Hollow Hand,
ring-of-ears listening bench Court of Listeners mark only),
Chorling open answering-lantern perch (never caged), answering
lantern beacon and sunrise sundial (chapter ends on a light). Cozy, never grim, no species-coded
villains. NEVER visual-answer open mysteries: no Bell
maker/crack, no energy source, no XII, no Listener, no wall
builder, no Chorling origins. Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_stormcrown_batch8.py -- [--sheet /abs/sheet.png]
Writes art/models/stormcrown_batch8/ (+MANIFEST.json). Pack after build:
GLTFPACK=~/workspace/studio-tools/bin/gltfpack python3 tools/pack_kit_glbs.py art/models/stormcrown_batch8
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
random.seed(121908)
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


PAL.update(chalk='f4f1e6', shell='6e8a52', shell2='8aa868', pink='e8a8a8',
           fox='d97a3e', fox2='f0c9a0')

# ---------------- Storm Crown batch 8 kit (lean, answering lanterns) ----------------
def answering_lantern_beacon():
    ground(2.6, 1.9)
    C((0, .3, .22), .52, .42, .4, 'stone2', 7)
    L((0, .3, .3), (0, .3, 2.35), .06, .045, 'darkwood', 6)
    for z, s in ((2.18, 1.15), (1.62, .9), (1.12, .75)):
        lantern(0, .18, z, s)  # lanterns answering each other up the post
    for sx in (-1, 1):
        L((0, .3, 1.95), (sx*.78, .3, 1.78), .03, .025, 'wood2', 5)
        lantern(sx*.82, .22, 1.48, .7)
    heather(-1.02, .6, 2); heather(1.02, .6, 2); puddle(.62, -.6, .36, .24)

def frog_lantern_raft():
    ground(2.7, 1.9)
    puddle(0, -.15, .95, .55)
    for i, dx in enumerate((-.42, -.14, .14, .42)):  # little raft planks
        B((dx, .05, .22), (.24, 1.05, .07), 'wood' if i % 2 else 'wood2')
    L((.62, .42, .2), (.62, .42, 1.15), .035, .03, 'darkwood', 5)
    lantern(.62, .34, .92, .85)
    x, y, z = -.28, -.05, .48  # round frog riding the dawn puddle
    S((x, y, z), (.34, .28, .27), 'frog', 1)
    S((x, y-.17, z-.08), (.22, .12, .18), 'cream', 0)
    for sx in (-1, 1):
        S((x+sx*.15, y-.1, z+.26), (.09, .08, .09), 'frog2', 0)
        S((x+sx*.15, y-.17, z+.28), (.045, .03, .045), 'dark', 0)
        S((x+sx*.3, y-.12, z-.2), (.13, .16, .09), 'frog', 0)
    L((-.95, -.55, .18), (-.55, -.35, .3), .025, .02, 'wood2', 5)  # punt pole resting
    heather(-1.08, .62, 2); tuft(1.05, .55, .9)

def turtle_answering_lantern_cart():
    ground(2.8, 1.9)
    x, y = -.72, -.25  # turtle pulling the morning lantern cart
    S((x, y, .42), (.5, .38, .3), 'shell', 1)
    S((x, y, .56), (.36, .27, .2), 'shell2', 1)
    S((x-.55, y-.1, .36), (.21, .18, .17), 'frog2', 1)
    for sx in (-1, 1):
        S((x-.63, y-.26, .44), (.04, .03, .04), 'dark', 0)
        S((x-.3, y-.28, .15), (.12, .11, .09), 'frog2', 0) if sx < 0 else S((x+.32, y-.28, .15), (.12, .11, .09), 'frog2', 0)
    sprout(x+.08, y, .74, .85)
    B((.55, .15, .52), (1.05, .72, .1), 'wood2')  # cart bed
    for sx in (-1, 1):
        ring((.55+sx*.34, -.28, .3), .27, .05, 'darkwood', rot=(math.pi/2, 0, 0), maj=6, mnr=3)
        L((-.25, -.05+sx*.18, .42), (.18, .0+sx*.2, .48), .025, .025, 'rope', 4)  # harness ropes
    lantern(.3, .12, .92, .85); lantern(.82, .12, .92, .85)
    B((.56, .3, .72), (.34, .3, .28), 'canvas')
    heather(1.12, .62, 2); puddle(-.55, -.68, .34, .22)

def rat_morning_bakery_cart():
    ground(2.7, 1.9)
    B((-.25, .3, .62), (1.25, .62, .72), 'wood')
    B((-.25, .3, 1.02), (1.35, .72, .08), 'wood2')
    for sx in (-1, 1):
        ring((-.25+sx*.42, -.08, .3), .28, .05, 'darkwood', rot=(math.pi/2, 0, 0), maj=6, mnr=3)
        L((-.25+sx*.55, .45, 1.0), (-.25+sx*.55, .45, 1.62), .03, .026, 'darkwood', 5)
    B((-.25, .42, 1.72), (1.5, .8, .07), 'rose', (0.22, 0, 0))  # striped awning, plain
    B((-.25, .3, 1.79), (1.5, .26, .075), 'cream', (0.22, 0, 0))
    for i, dx in enumerate((-.62, -.3, .02)):  # round morning buns
        S((dx, -.02, 1.16), (.15, .13, .1), 'gold2' if i % 2 else 'pale', 0)
    lantern(.72, -.35, .62, .8)
    x, y, z = .78, .32, .5  # little rat baker beside the cart
    S((x, y, z), (.3, .27, .34), 'slate2', 1)
    S((x, y-.05, z+.42), (.23, .2, .2), 'slate2', 1)
    C((x, y-.28, z+.36), .07, .015, .18, 'pink', 5, rot=(math.pi/2, 0, 0))
    for sx in (-1, 1):
        S((x+sx*.13, y, z+.6), (.075, .04, .075), 'pink', 0)
        S((x+sx*.08, y-.2, z+.48), (.035, .03, .035), 'dark', 0)
    B((x, y-.2, z+.02), (.34, .05, .4), 'cream')  # apron
    heather(-1.12, .62, 2)

def fox_sunrise_scarf_line():
    ground(2.7, 1.9)
    for sx in (-1, 1):
        L((sx*1.02, .35, .05), (sx*1.02, .35, 1.72), .045, .038, 'darkwood', 6)
        C((sx*1.02, .35, .14), .24, .19, .22, 'stone2', 6)
    L((-1.02, .32, 1.68), (1.02, .32, 1.68), .016, .016, 'rope', 4)
    for i, (dx, c) in enumerate(((-.72, 'rose'), (-.36, 'teal2'), (0, 'gold2'), (.36, 'heather2'))):
        B((dx, .3, 1.32), (.26, .04, .62), c, (0, 0, .06 if i % 2 else -.06))  # scarves drying at sunrise
        B((dx, .3, 1.04), (.26, .045, .1), 'cream')
    x, y = .72, -.38  # round fox under the line
    S((x, y, .4), (.3, .26, .35), 'fox', 0)
    S((x, y-.16, .34), (.19, .11, .25), 'cream', 0)
    S((x, y-.05, .84), (.26, .24, .24), 'fox', 0)
    C((x, y-.3, .76), .11, .03, .24, 'fox2', 6, rot=(math.pi/2, 0, 0))
    for sx in (-1, 1):
        C((x+sx*.15, y-.02, 1.1), .09, .015, .26, 'fox', 5, rot=(0, sx*.18, 0))
        S((x+sx*.1, y-.24, .9), (.04, .03, .04), 'dark', 0)
        S((x+sx*.2, y-.2, .13), (.11, .14, .08), 'fox', 0)
    L((x+.26, y+.12, .28), (x+.52, y-.02, .16), .12, .08, 'fox', 6)
    S((x+.55, y-.05, .16), (.12, .11, .1), 'cream', 0)
    lantern_on_stone(-1.05, -.55, .85); heather(-.55, .68, 2)

def owl_dawn_letter_desk():
    ground(2.6, 1.9)
    B((0, .28, .78), (1.3, .62, .08), 'wood2', (0.28, 0, 0))  # sloped sorting desk
    for sx in (-1, 1):
        B((sx*.55, .3, .36), (.09, .5, .68), 'darkwood')
    for i, dx in enumerate((-.42, -.14, .14, .42)):  # blank letters in a row
        B((dx, .12, .95), (.24, .03, .3), 'cream', (0.28, 0, .08 if i % 2 else -.08))
    B((-.78, -.3, .3), (.5, .42, .44), 'wood')  # letter crate
    B((-.78, -.34, .58), (.4, .3, .05), 'cream', (0, 0, .18))
    x, y, z = .68, .42, 1.18  # round owl sorting at dawn
    L((.68, .5, .05), (.68, .5, .82), .04, .035, 'bark', 6)
    S((x, y, z), (.3, .26, .36), 'bark', 1)
    S((x, y-.16, z-.06), (.2, .11, .26), 'cream', 0)
    for sx in (-1, 1):
        S((x+sx*.13, y-.2, z+.16), (.1, .05, .1), 'cream', 0)
        S((x+sx*.13, y-.25, z+.16), (.045, .03, .045), 'dark', 0)
        C((x+sx*.17, y, z+.42), .07, .012, .2, 'bark', 5, rot=(0, sx*.25, 0))
        S((x+sx*.3, y+.02, z-.02), (.1, .14, .26), 'wood', 0)
    C((x, y-.27, z+.05), .05, .012, .12, 'gold', 5, rot=(math.pi/2, 0, 0))
    lantern_on_stone(-1.02, -.58, .85); heather(1.08, .62, 2)

def salamander_warm_brick_kiln():
    ground(2.7, 1.9)
    C((-.35, .35, .5), .58, .46, .92, 'russet', 7)  # little brick kiln, cozy warm
    C((-.35, .35, 1.02), .4, .3, .18, 'stone2', 7)
    C((-.35, -.12, .42), .26, .26, .3, 'dark', 7, rot=(math.pi/2, 0, 0))  # kiln mouth
    S((-.35, -.24, .42), (.17, .08, .15), 'amber', 0)  # warm glow inside
    L((-.05, .5, .95), (.12, .55, 1.45), .09, .07, 'stone2', 6)  # chimney
    S((.16, .55, 1.58), (.14, .12, .11), 'cloud', 0)
    for i, dx in enumerate((-.85, -.6, -.1)):  # spare bricks
        B((dx, -.42, .18), (.3, .2, .14), 'russet' if i % 2 else 'rose2', (0, 0, .15*i))
    x, y, z = .72, -.28, .3  # salamander warming by the kiln
    S((x, y, z), (.46, .22, .16), 'orange', 1)
    S((x-.48, y-.04, z+.02), (.22, .19, .15), 'orange', 1)
    for sx in (-1, 1):
        S((x-.55, y-.18, z+.09), (.04, .03, .04), 'dark', 0)
        S((x-.26, y+sx*.24, z-.09), (.11, .09, .06), 'russet', 0)
        S((x+.28, y+sx*.24, z-.09), (.11, .09, .06), 'russet', 0)
    for dx in (-.2, .05, .28):
        S((x+dx, y, z+.15), (.06, .05, .045), 'gold2', 0)
    L((x+.4, y+.04, z), (x+.82, y+.24, z-.1), .08, .018, 'orange', 6)
    lantern_on_stone(1.08, -.62, .8); heather(-1.1, .62, 2)

def moss_bell_answering_chime_stand():
    ground(2.7, 1.9)
    for sx in (-1, 1):  # A-frame stand
        L((sx*1.0, .05, .05), (sx*.82, .4, 1.78), .045, .038, 'darkwood', 6)
        L((sx*1.0, .72, .05), (sx*.82, .4, 1.78), .045, .038, 'darkwood', 6)
        C((sx*1.0, .38, .12), .22, .17, .18, 'stone2', 6)
    L((-.9, .4, 1.78), (.9, .4, 1.78), .04, .04, 'wood2', 6)
    for i, x in enumerate((-.66, -.33, 0, .33, .66)):  # five moss bells answering (Quiet Chorus)
        drop = .3 + .12*abs(i-2)
        L((x, .4, 1.78), (x, .4, 1.78-drop), .013, .013, 'rope', 4)
        bz = 1.62-drop
        C((x, .38, bz), .17, .075, .32, 'moss' if i % 2 else 'grass', 6)
        ring((x, .38, bz-.17), .16, .032, 'leaf', maj=6, mnr=3)
        S((x, .38, bz-.24), (.05, .05, .07), 'brass2', 0)
    lantern(0, .1, .62, .9)
    heather(-1.12, .68, 1); heather(1.12, .68, 1); puddle(.6, -.62, .34, .22)

def chalk_hand_waystone_pair():
    ground(2.6, 1.9)
    for sx in (-1, 1):  # two waystones facing the path, one chalk hand each (Hollow Hand)
        cx = sx*.72
        C((cx, .3, .2), .36, .3, .34, 'stone2', 6)
        B((cx, .28, .78), (.5, .36, .82), 'slate', (0, 0, sx*.05))
        C((cx, .28, 1.26), .27, .16, .18, 'stone', 6)
        S((cx, .28, 1.4), (.13, .11, .1), 'moss', 0)
        cz = .8
        B((cx, .08, cz), (.26, .05, .3), 'chalk', (0, 0, sx*.12))
        for i, dx in enumerate((-.11, -.04, .04, .11)):
            h = .26 - abs(i-1.5)*.04
            B((cx+dx, .08, cz+.15+h/2), (.055, .05, h), 'chalk', (0, 0, dx*.8))
        B((cx+sx*.19, .08, cz+.02), (.055, .05, .2), 'chalk', (0, 0, -sx*.8))
    for dx in (-.3, 0, .3):
        C((dx, -.3, .13), .26, .22, .07, 'stone3', 6)  # stepping stones between
    lantern_on_stone(0, -.62, .8); heather(-1.12, .62, 2); heather(1.12, .62, 2)

def ring_of_ears_listening_bench():
    ground(2.7, 1.9)
    B((0, .18, .5), (1.5, .48, .09), 'wood2')  # bench seat
    for sx in (-1, 1):
        B((sx*.62, .2, .25), (.1, .4, .44), 'darkwood')
        L((sx*.62, .48, .5), (sx*.62, .52, 1.35), .04, .034, 'darkwood', 6)
    ring((0, .5, 1.42), .52, .05, 'wood2', rot=(math.pi/2, 0, 0), maj=9, mnr=3)  # seal ring as bench back
    for i in range(8):  # little ears around the ring (Court of Listeners mark only)
        a = i * math.tau / 8 + .2
        x, z = .47*math.cos(a), 1.42 + .47*math.sin(a)
        C((x, .42, z), .075, .017, .15, 'cream', 5, rot=(0, -a+math.pi/2, 0))
        C((x, .39, z), .035, .009, .09, 'rose2', 5, rot=(0, -a+math.pi/2, 0))
    B((-.4, .12, .62), (.44, .36, .12), 'cushion')
    B((.42, .12, .62), (.44, .36, .12), 'cushion2')
    lantern_on_stone(-1.05, -.55, .85); heather(1.08, .62, 2); puddle(.62, -.62, .34, .22)

def chorling_answering_lantern_perch():
    ground(2.6, 1.9)
    C((0, .32, .28), .48, .4, .48, 'bark', 7)  # broad stump
    C((0, .32, .55), .42, .42, .08, 'pale', 7)
    B((0, .3, .66), (.56, .36, .08), 'cushion2')  # cushion on the stump
    for sx in (-1, 1):  # open arc over the perch, never caged: no door, no bars
        L((sx*.78, .35, .05), (sx*.78, .35, 1.95), .045, .038, 'darkwood', 6)
        C((sx*.78, .35, .13), .23, .18, .2, 'stone2', 6)
    L((-.86, .35, 1.98), (.86, .35, 1.98), .04, .04, 'wood2', 6)
    lantern(0, .26, 1.58, 1.0)  # answering lanterns over the open perch
    for sx in (-1, 1):
        lantern(sx*.55, .26, 1.68, .72)
    S((0, .22, .95), (.16, .13, .19), 'amber', 0)  # warm song-light resting open
    S((0, .16, 1.0), (.095, .07, .11), 'amber2', 0)
    bunting((-.78, .2, 1.86), (.78, .2, 1.86), 4)
    heather(-1.05, .62, 2); heather(1.05, .62, 2); puddle(-.6, -.62, .34, .22)

def sunrise_sundial_lantern():
    ground(2.6, 1.9)
    C((0, .28, .3), .55, .45, .54, 'stone', 8)  # round sundial pedestal
    C((0, .28, .62), .62, .58, .1, 'stone3', 8)  # dial plate
    ring((0, .28, .68), .55, .035, 'brass', maj=9, mnr=3)
    for i in range(8):  # plain hour stones around the dial
        a = i * math.tau / 8
        S((.46*math.cos(a), .28+.36*math.sin(a), .7), (.055, .05, .045), 'gold2' if i == 2 else 'slate2', 0)
    B((0, .34, .92), (.05, .4, .52), 'copper', (0.5, 0, 0))  # gnomon catching first light
    S((0, .28, .72), (.09, .08, .07), 'amber', 0)
    lantern_on_stone(.92, -.5, .9)
    for sx, c in ((-1, 'rose'), (1, 'gold2')):
        sprout(sx*.95, .55, .12, 1.0); S((sx*.95, .53, .48), (.11, .09, .1), c, 0)
    heather(-1.05, -.5, 2); puddle(-.55, -.66, .32, .2)

PROPS = [('answering_lantern_beacon', answering_lantern_beacon, 'Answering lantern beacon: tall post with five lit lanterns answering each other up its height and bunting, dawn after the storm'),
         ('frog_lantern_raft', frog_lantern_raft, 'Frog lantern raft: round frog riding a plank raft on a dawn puddle with a lit lantern, whisper chain first voice'),
         ('turtle_answering_lantern_cart', turtle_answering_lantern_cart, 'Turtle answering lantern cart: turtle pulling a small cart of two lit lanterns at dawn, whisper chain steady link'),
         ('rat_morning_bakery_cart', rat_morning_bakery_cart, 'Rat morning bakery cart: little rat baker in an apron beside a bun cart with striped awning, whisper chain carrier, lit lantern'),
         ('fox_sunrise_scarf_line', fox_sunrise_scarf_line, 'Fox sunrise scarf line: round fox under a line of colourful scarves drying at sunrise, whisper chain runner, lit lantern'),
         ('owl_dawn_letter_desk', owl_dawn_letter_desk, 'Owl dawn letter desk: round owl sorting blank letters at a sloped desk, whisper chain night watch, lit lantern'),
         ('salamander_warm_brick_kiln', salamander_warm_brick_kiln, 'Salamander warm brick kiln: orange salamander warming beside a little brick kiln with a glowing mouth, whisper chain warm link, lit lantern'),
         ('moss_bell_answering_chime_stand', moss_bell_answering_chime_stand, 'Moss bell answering chime stand: five moss-wrapped quiet bells at answering heights on an A-frame (Quiet Chorus), lit lantern'),
         ('chalk_hand_waystone_pair', chalk_hand_waystone_pair, 'Chalk hand waystone pair: two waystones each bearing one chalk hand over stepping stones (Hollow Hand mark), lit lantern'),
         ('ring_of_ears_listening_bench', ring_of_ears_listening_bench, 'Ring-of-ears listening bench: cushioned bench whose back is a standing seal ring of eight small ears (Court of Listeners mark only), lit lantern'),
         ('chorling_answering_lantern_perch', chorling_answering_lantern_perch, 'Chorling answering lantern perch: open arc of three lit lanterns over a cushioned stump perch with warm song-light resting open (never caged, no door, no bars)'),
         ('sunrise_sundial_lantern', sunrise_sundial_lantern, 'Sunrise sundial lantern: round stone sundial with brass ring, hour stones and copper gnomon at first light, lit lantern')]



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
kit, mat = 'stormcrown_batch8', 'StormCrownBatch8Vertex'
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
assert avg <= 700, ('lean avg', avg)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_stormcrown_batch8.py',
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
