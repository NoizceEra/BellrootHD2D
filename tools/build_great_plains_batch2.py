"""Great Plains batch 2 kit (lean): 12 cozy waystation/road props
complementing great_plains_story, plains_outerwatch and
eastern_waystation without duplicating those kinds. Lean batch:
average <=750 tris. Cozy storybook, never grim, chapter ends on a
light: a tall chapter lantern, lit lanterns throughout. Chain of
whispers whole: frog pond stones, turtle shade carrier, owl perch,
rat courier cart, salamander warm bench, fox picnic (frogs ->
turtles -> owls -> rats -> salamanders -> foxes). Cabal motifs
tastefully: moss bells on a roadside shrine frame (Quiet Chorus),
chalk hands on a road marker stone (Hollow Hand), ring-of-ears
milestone seal (Court of Listeners mark only, no Listener shown).
Chorling open wind ring is an open ring, never caged; its streamers
blow +X with the Windgrass wind. NEVER visual-answer open
mysteries: no Bell maker/crack, no energy source, no XII, no
Listener, no wall builder, no Chorling origins. No species-coded
villains. Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_great_plains_batch2.py -- [--sheet /abs/sheet.png]
Writes art/models/great_plains_batch2/ (+MANIFEST.json). Pack after build:
GLTFPACK=~/workspace/studio-tools/bin/gltfpack python3 tools/pack_kit_glbs.py art/models/great_plains_batch2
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
random.seed(12190502)
PAL = dict(wood='8a6a48', wood2='a8845c', darkwood='5f4630', bark='6e5138',
           pale='e8d3a8', cream='fff3d0', amber='ffb84e', amber2='ffe6a8',
           brass='b08a4c', brass2='d9b06a', copper='b87347', copper2='d99a6a',
           grass='668a43', grass2='8eaa58', moss='4a7a52', leaf='5e9448',
           gold='d9b84e', gold2='e8d078', wheat='d3b46c', wheat2='e8cc8a',
           puddle='7ab8d9', puddle2='a8d4ec', stone='9a948a', stone2='7d7a72',
           stone3='b8b2a4', slate='5e6e7e', slate2='7e92a4', rope='c8a878',
           heather='9a6ab0', heather2='c09ad0', rose='d98a7a', rose2='eab09a',
           cushion='b85e6a', cushion2='e3c46a', teal='2e7a7a', teal2='3e9a94',
           dark='3a322a', russet='c96a3a', ceramic='7ab0c9', plum='7a4a7e',
           frog='6fae4e', frog2='9ac25e', cloud='eef2f4', cloud2='c9d4dc',
           orange='e08a3e', canvas='e8dcc0', canvas2='d9c8a0', soil='5a4632',
           terra='c77745', terra2='e09a68', bread='d9a45c', red='c94e4e',
           violet='8a6ac9', owl='a8845c', owl2='e8d3a8')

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


PAL.update(wheat3='b89a4e', sal='e08a4e', sal2='f0b878')

def wheat(x, y, s=1.0):
    """Windgrass tuft leaning +X, the way the wind blows here."""
    for dx, h, c in ((0, .55, 'wheat'), (.14, .42, 'gold')):
        L((x+dx*s, y, .1), (x+(dx+.22)*s, y, (.1+h)*s), .03*s, .008*s, c, 4)
        C((x+(dx+.25)*s, y, (.2+h)*s), .05*s, .012*s, .18*s, 'wheat2', 4, rot=(0, -.35, 0))

def streamer(x, y, z, c, s=1.0):
    """Ribbon blowing +X (Windgrass wind), never against it."""
    L((x, y, z), (x+.68*s, y, z-.02*s), .05*s, .01*s, c, 4)

# ---------------- Great Plains batch 2 kit (lean) ----------------
def moss_bell_roadside_shrine():
    ground(2.7, 1.9)
    for sx in (-1, 1):  # shrine frame, Quiet Chorus moss bells kept soft
        L((sx*.95, .35, .05), (sx*.95, .35, 1.8), .05, .042, 'darkwood', 6)
        C((sx*.95, .35, .13), .22, .17, .2, 'stone2', 6)
        streamer(sx*.95, .3, 1.62, 'teal2' if sx < 0 else 'rose', .8)
    L((-1.05, .35, 1.82), (1.05, .35, 1.82), .045, .045, 'wood2', 6)
    for i, x in enumerate((-.6, 0, .6)):  # moss-wrapped quiet bells hanging
        L((x, .35, 1.82), (x, .35, 1.62), .016, .016, 'rope', 4)
        C((x, .35, 1.4), .23, .09, .42, 'moss' if i % 2 else 'grass', 7)
        ring((x, .35, 1.22), .21, .04, 'leaf', maj=7, mnr=3)
        S((x, .35, 1.14), (.065, .065, .085), 'brass2', 0)  # clapper
        S((x-.13, .22, 1.56), (.09, .07, .07), 'heather2', 0)  # moss flower
    B((0, .35, .62), (1.7, .5, .09), 'wood2')  # offering shelf
    for x, c in ((-.45, 'ceramic'), (.05, 'rose2'), (.55, 'gold2')):
        C((x, .32, .82), .15, .12, .28, c, 6)  # jars of roadside jam
    lantern_on_stone(-1.12, -.55, .85); wheat(1.05, .55); wheat(-1.05, .6, .85)

def chalk_hand_road_marker():
    ground(2.6, 1.9)
    B((0, .38, .78), (1.7, .36, 1.42), 'stone')  # plain road marker stone
    B((0, .38, 1.56), (1.86, .46, .14), 'stone3')  # cap
    B((0, .16, .3), (1.5, .1, .34), 'stone2')  # worn step at its foot
    # chalk hands pressed on the stone (Hollow Hand mark, plain chalk)
    for cx, cz, s in ((-.38, .92, 1.0), (.42, .68, .7)):
        B((cx, .17, cz), (.34*s, .05, .4*s), 'chalk', (0, 0, .12))
        for i, dx in enumerate((-.15, -.05, .05, .15)):
            h = (.34 - abs(i-1.5)*.05) * s
            B((cx+dx*s, .17, cz+.2*s+h/2), (.07*s, .05, h), 'chalk', (0, 0, dx*.8))
        B((cx+.24*s, .17, cz+.02), (.07*s, .05, .26*s), 'chalk', (0, 0, -.8))  # thumb
    for sx in (-1, 1):  # moss creeping up the marker feet
        S((sx*.78, .14, .26), (.27, .17, .25), 'moss', 0)
    lantern_on_stone(-1.08, -.52, .85); wheat(1.02, -.4); heather(.95, .6, 2)

def ring_of_ears_milestone():
    ground(2.5, 1.9)
    C((0, .3, .55), .42, .34, 1.05, 'stone', 7)  # milestone body
    C((0, .3, 1.14), .46, .4, .14, 'stone3', 7)
    # round seal sign on top: ring of small ears (Court mark only)
    C((0, .3, 1.72), .56, .56, .1, 'wood2', 8, rot=(math.pi/2, 0, 0))
    ring((0, .22, 1.72), .48, .042, 'brass2', rot=(math.pi/2, 0, 0), maj=8, mnr=3)
    for i in range(8):  # little ears around the ring, facing camera (-Y)
        a = i * math.tau / 8
        x, z = .35*math.cos(a), 1.72 + .35*math.sin(a)
        C((x, .2, z), .082, .02, .16, 'cream', 5, rot=(0, -a+math.pi/2, 0))
        C((x, .16, z), .038, .01, .095, 'rose2', 5, rot=(0, -a+math.pi/2, 0))
    S((0, .18, 1.72), (.105, .06, .105), 'gold2', 0)  # seal centre dot
    for sx in (-1, 1):  # blank direction boards below, nothing written
        B((sx*.62, .26, .98), (.66, .05, .3), 'cream', (0, 0, sx*-.06))
        B((sx*.62, .3, .98), (.74, .04, .38), 'wood', (0, 0, sx*-.06))
    lantern_on_stone(.98, -.55, .85); wheat(-1.0, .55); wheat(-.85, -.55, .85)

def plains_chapter_lantern():
    ground(2.6, 1.9)
    C((0, .2, .22), .52, .42, .4, 'stone2', 7)  # plinth
    C((0, .2, .5), .4, .34, .18, 'stone3', 7)
    L((0, .2, .55), (0, .2, 1.55), .055, .045, 'darkwood', 6)
    lantern(0, .2, 2.0, 1.9)  # the chapter lantern: ends on a light
    ring((0, .2, 2.68), .16, .035, 'brass2', maj=7, mnr=3)
    streamer(.08, .16, 2.58, 'gold2', .65)  # pennant blowing +X
    for sx in (-1, 1):  # small side lanterns answering it
        L((sx*.74, .2, .05), (sx*.74, .2, .95), .035, .03, 'darkwood', 5)
        lantern(sx*.74, .2, 1.18, .8)
        C((sx*.74, .2, .12), .2, .15, .18, 'stone2', 6)
    bunting((-.74, .14, 1.34), (.74, .14, 1.34), 4)
    for x in (-.45, 0, .45):
        C((x, -.55, .14), .28, .24, .08, 'stone3', 6)  # stepping stones
    wheat(-1.08, .6); wheat(1.08, .6, .9)

def frog_whisper_pond_stones():
    ground(2.8, 1.9)
    o = C((.3, .3, .15), .95, .9, .07, 'puddle', 7)  # roadside pond
    o.scale = (1, .66, 1); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    ring((.62, .14, .2), .18, .015, 'puddle2', maj=7, mnr=3)
    for x, y, r in ((-.55, -.3, .34), (-.05, -.42, .28), (.5, -.5, .24)):
        C((x, y, .2), r, r-.05, .18, 'stone3', 6)  # whisper stepping stones
    # round frog on the first stone, first link in the whisper chain
    x, y, z = -.55, -.3, .3
    S((x, y, z+.2), (.3, .26, .24), 'frog', 0)  # body
    S((x, y-.14, z+.14), (.19, .11, .16), 'cream', 0)  # belly
    for sx in (-1, 1):
        S((x+sx*.15, y-.1, z+.46), (.09, .08, .09), 'frog2', 0)  # eye bumps
        S((x+sx*.15, y-.17, z+.48), (.04, .03, .04), 'dark', 0)  # eyes
        S((x+sx*.28, y+.08, z+.1), (.13, .16, .11), 'frog', 0)  # folded legs
        S((x+sx*.17, y-.24, z+.04), (.1, .13, .05), 'frog2', 0)  # front feet
    S((x, y-.24, z+.26), (.13, .05, .05), 'frog2', 0)  # wide friendly mouth
    for x2 in (-1.08, 1.12):  # reeds at the pond edge
        L((x2, .6, .1), (x2+.08, .6, .8), .022, .008, 'moss', 4)
        S((x2+.09, .6, .86), (.04, .04, .085), 'bark', 0)
    lantern_on_stone(1.1, -.58, .85); wheat(-1.05, .62, .9)

def turtle_waystation_shade():
    ground(2.8, 1.9)
    # big friendly turtle carrying waystation shade + supplies (chain)
    S((0, .32, .52), (.95, .66, .46), 'shell', 0)
    S((0, .32, .7), (.72, .5, .35), 'shell2', 0)
    for dx, dy in ((-.38, .18), (.34, .48), (0, .08)):
        B((dx, dy, .94), (.34, .3, .05), 'moss', (0, 0, dx))  # shell patches
    S((-1.08, -.14, .5), (.33, .29, .28), 'frog2', 0)  # head, facing camera-left
    for sx in (-1, 1):
        S((-1.08+sx*.14, -.4, .6), (.045, .035, .045), 'dark', 0)  # eyes
        S((-1.12+sx*.11, -.38, .42), (.06, .03, .05), 'rose2', 0)  # cheeks
    for dx, dy in ((-.62, -.24), (.62, -.24), (-.62, .8), (.62, .8)):
        S((dx, dy, .17), (.2, .18, .16), 'frog2', 0)  # feet
    # striped shade blanket + supply packs strapped over the shell
    B((.1, .3, 1.06), (1.15, .85, .08), 'terra', (0, 0, .04))
    B((.1, .3, 1.11), (1.15, .3, .04), 'cream', (0, 0, .04))
    for dx, c in ((-.32, 'teal'), (.48, 'russet')):
        B((dx, .28, 1.3), (.44, .4, .36), c)  # supply packs
        B((dx, .05, 1.38), (.36, .04, .16), 'cream')  # blank labels
    lantern(.82, -.28, .62, .75)  # lantern hung at the shell edge
    L((.6, .1, .95), (.82, -.24, .86), .02, .016, 'darkwood', 4)
    lantern_on_stone(1.14, -.62, .85); wheat(-1.1, .66, .9); heather(1.05, .66, 2)

def owl_whisper_lookout_perch():
    ground(2.6, 1.9)
    L((0, .35, .05), (0, .35, 1.5), .055, .045, 'darkwood', 6)  # perch post
    C((0, .35, .14), .3, .24, .24, 'stone2', 6)
    L((-.62, .35, 1.52), (.62, .35, 1.52), .04, .04, 'bark', 6)  # perch bar
    for sx in (-1, 1):
        S((sx*.62, .35, 1.56), (.13, .11, .1), 'leaf', 0)
        streamer(sx*.55, .3, 1.42, 'gold2' if sx < 0 else 'teal2', .7)
    # round owl on the perch, whisper chain's high lookout
    x, y, z = -.18, .32, 1.56
    S((x, y, z+.34), (.3, .26, .38), 'owl', 0)  # body
    S((x, y-.15, z+.26), (.2, .12, .28), 'owl2', 0)  # belly
    S((x, y-.04, z+.78), (.27, .24, .25), 'owl', 0)  # head
    S((x, y-.2, z+.78), (.2, .08, .19), 'owl2', 0)  # face disc
    for sx in (-1, 1):
        C((x+sx*.17, y, z+1.04), .07, .012, .2, 'owl', 5, rot=(0, sx*.25, 0))  # ear tufts
        S((x+sx*.1, y-.27, z+.84), (.055, .03, .055), 'dark', 0)  # eyes
        S((x+sx*.3, y+.02, z+.36), (.11, .16, .3), 'bark', 0)  # folded wings
        S((x+sx*.13, y-.12, z+.02), (.09, .12, .05), 'gold', 0)  # feet on bar
    C((x, y-.3, z+.7), .055, .012, .12, 'orange', 5, rot=(math.pi/2, 0, 0))  # beak
    B((.42, .18, 1.28), (.34, .04, .26), 'cream', (0, 0, -.1))  # letter waiting below
    lantern_on_stone(.98, -.55, .85); wheat(-1.02, .58); wheat(-.9, -.55, .85)

def rat_courier_cart():
    ground(2.8, 1.9)
    # little handcart with parcels, whisper chain's road courier
    B((.35, .3, .62), (1.35, .8, .12), 'wood2')  # cart bed
    for sx in (-1, 1):
        B((.35+sx*.62, .3, .86), (.09, .8, .42), 'wood')  # side boards
        ring((.35+sx*.72, .3, .42), .34, .055, 'darkwood', rot=(0, math.pi/2, 0), maj=7, mnr=3)  # wheels
        S((.35+sx*.72, .3, .42), (.06, .09, .09), 'brass2', 0)  # hubs
        L((-.28, .3+sx*.28, .6), (-.95, .3+sx*.34, .34), .03, .026, 'darkwood', 5)  # handles
    for sx in (-1, 1):
        L((-.18, .3+sx*.3, .56), (-.3, .3+sx*.34, .05), .032, .028, 'darkwood', 5)  # rest legs
    B((.05, .3, .95), (.55, .55, .5), 'canvas2')  # parcels
    B((.68, .34, .9), (.45, .45, .42), 'terra2')
    B((.4, .26, 1.32), (.5, .5, .34), 'teal2')
    B((.4, -.02, 1.36), (.34, .04, .2), 'cream')  # blank parcel label
    lantern(1.08, -.18, .95, .7)
    L((.95, .05, .68), (1.08, -.14, 1.2), .02, .016, 'darkwood', 4)
    # rat courier between the handles, satchel on
    x, y = -.78, -.28
    S((x, y, .42), (.27, .24, .34), 'slate2', 0)  # body
    S((x, y-.15, .36), (.17, .1, .24), 'cream', 0)  # belly
    S((x, y-.04, .84), (.23, .21, .21), 'slate2', 0)  # head
    C((x, y-.28, .76), .09, .02, .22, 'pink', 5, rot=(math.pi/2, 0, 0))  # snout
    S((x, y-.4, .76), (.04, .035, .04), 'dark', 0)  # nose
    for sx in (-1, 1):
        S((x+sx*.16, y, 1.04), (.1, .05, .1), 'pink', 0)  # round ears
        S((x+sx*.09, y-.22, .9), (.038, .03, .038), 'dark', 0)  # eyes
        S((x+sx*.16, y-.18, .1), (.1, .14, .07), 'slate2', 0)  # feet
    L((x+.2, y+.16, .24), (x+.55, y+.3, .1), .032, .01, 'pink', 5)  # tail
    B((x+.24, y-.14, .5), (.12, .3, .3), 'russet')  # satchel
    B((x+.24, y-.14, .68), (.1, .24, .1), 'cream')  # letters in satchel
    wheat(-1.15, .62, .9); wheat(1.15, .62)

def salamander_warm_stone_bench():
    ground(2.7, 1.9)
    for i, x in enumerate((-.72, 0, .72)):  # warm stone bench slabs
        C((x, .3, .3), .44, .38, .42, 'stone' if i % 2 else 'stone3', 6)
        C((x, .3, .55), .46, .42, .1, 'terra2' if i == 1 else 'stone3', 6)
    # salamander basking along the bench, whisper chain's warm link
    x, y, z = -.1, .22, .62
    S((x, y, z+.16), (.52, .24, .2), 'sal', 0)  # long body
    S((x-.55, y-.06, z+.2), (.24, .2, .18), 'sal', 0)  # head
    for sx in (-1, 1):
        S((x-.62+sx*.11, y-.22, z+.3), (.042, .032, .042), 'dark', 0)  # eyes
        S((x-.68, y-.2, z+.12), (.1, .04, .04), 'sal2', 0)  # smile
        for dx in (-.32, .3):  # splayed legs
            L((x+dx, y+sx*.16, z+.08), (x+dx+sx*.08, y+sx*.38, z-.02), .055, .04, 'sal', 5)
            S((x+dx+sx*.08, y+sx*.42, z-.02), (.09, .1, .045), 'sal2', 0)  # toes
    for dx in (-.3, -.05, .2):  # sunny back spots
        S((x+dx, y, z+.34), (.09, .09, .05), 'gold2', 0)
    L((x+.48, y+.08, z+.12), (x+1.0, y+.3, z-.04), .09, .02, 'sal', 6)  # tail curl
    for dx, c in ((-.95, 'rose'), (.95, 'gold2')):  # mugs warming on the stones
        C((dx, -.42, .24), .13, .105, .19, 'cream' if dx < 0 else 'rose2', 6)
    lantern_on_stone(1.12, -.55, .85); wheat(-1.1, .62); heather(1.05, .62, 2)

def fox_roadside_picnic():
    ground(2.8, 1.9)
    B((.15, .05, .16), (1.9, 1.25, .07), 'cushion', (0, 0, .05))  # picnic blanket
    B((.15, .05, .2), (1.9, .34, .04), 'cream', (0, 0, .05))
    B((.72, .28, .44), (.62, .48, .42), 'wood2')  # picnic basket
    B((.72, .28, .7), (.68, .54, .1), 'wood')  # basket lid
    ring((.72, .28, .86), .24, .035, 'darkwood', rot=(0, math.pi/2, 0), maj=7, mnr=3)  # handle
    for dx, c in ((-.05, 'bread'), (.28, 'rose')):  # loaves + apples on the blanket
        S((dx, -.18, .3), (.17, .12, .1), c, 0)
    C((.05, .42, .34), .13, .1, .24, 'ceramic', 6)  # jug
    # round fox at the blanket edge, last link in the whisper chain
    x, y = -.82, -.18
    S((x, y, .42), (.3, .26, .36), 'fox', 0)  # body
    S((x, y-.16, .36), (.2, .12, .26), 'cream', 0)  # chest
    S((x, y-.05, .86), (.26, .24, .24), 'fox', 0)  # head
    C((x, y-.3, .78), .11, .03, .24, 'fox2', 6, rot=(math.pi/2, 0, 0))  # snout
    S((x, y-.42, .78), (.045, .04, .045), 'dark', 0)  # nose
    for sx in (-1, 1):
        C((x+sx*.15, y-.02, 1.12), .09, .015, .26, 'fox', 5, rot=(0, sx*.18, 0))  # ears
        S((x+sx*.1, y-.24, .92), (.04, .03, .04), 'dark', 0)  # eyes
        S((x+sx*.2, y-.2, .14), (.11, .14, .08), 'fox', 0)  # front paws
    L((x+.24, y+.14, .28), (x+.52, y-.02, .16), .13, .09, 'fox', 6)  # tail curl
    S((x+.55, y-.05, .16), (.13, .12, .11), 'cream', 0)  # tail tip
    lantern_on_stone(1.14, -.58, .85); wheat(-1.12, .62, .9); wheat(1.1, .62)

def chorling_open_wind_ring():
    ground(2.6, 1.9)
    for sx in (-1, 1):  # open branch posts; the ring is a perch, never a cage
        L((sx*.8, .3, .05), (sx*.62, .3, 1.5), .05, .04, 'bark', 6)
        C((sx*.8, .3, .13), .24, .18, .2, 'stone2', 6)
        S((sx*.62, .3, 1.56), (.16, .13, .12), 'leaf', 0)
    ring((0, .28, 1.42), .62, .055, 'wood2', rot=(math.pi/2, 0, 0), maj=8, mnr=3)  # open ring, no door/bars
    for i in range(5):  # ribbon ties where ring meets posts
        a = math.pi * (0.15 + i*0.175)
        B((.62*math.cos(a), .24, 1.42+.62*math.sin(a)), (.09, .06, .09),
          ('rose', 'gold2', 'teal2', 'cream', 'heather2')[i], (0, 0, a))
    streamer(.55, .24, 1.85, 'rose', .9)  # streamers blowing +X
    streamer(.62, .24, 1.45, 'teal2', .8)
    streamer(-.55, .24, 1.8, 'gold2', .7)
    S((0, .22, .98), (.16, .13, .19), 'amber', 0)  # warm song-light resting in ring
    S((0, .16, 1.02), (.09, .07, .11), 'amber2', 0)
    B((0, .28, .8), (.5, .3, .07), 'cushion')  # cushion on ring's lower arc
    lantern_on_stone(1.02, -.55, .85); wheat(-1.05, .58); wheat(-.95, -.55, .85)

def waystation_bread_oven():
    ground(2.7, 1.9)
    S((0, .38, .62), (.85, .55, .62), 'terra', 0)  # clay dome oven
    S((0, .38, .86), (.62, .42, .42), 'terra2', 0)
    C((0, -.08, .52), .34, .34, .3, 'dark', 7, rot=(math.pi/2, 0, 0))  # oven mouth
    ring((0, -.2, .52), .34, .055, 'stone3', rot=(math.pi/2, 0, 0), maj=7, mnr=3)
    S((0, -.16, .4), (.2, .08, .13), 'amber', 0)  # warm fire glow inside
    C((.42, .62, 1.42), .13, .16, .5, 'stone2', 6)  # chimney
    S((.46, .62, 1.76), (.16, .14, .13), 'cloud', 1)  # smoke puff
    S((.62, .62, 1.94), (.2, .17, .15), 'cloud2', 1)
    B((-.78, -.42, .34), (1.0, .55, .09), 'wood2')  # cooling table
    for sx in (-1, 1):
        B((-.78+sx*.4, -.42, .16), (.09, .45, .3), 'darkwood')
    for dx in (-.28, .02, .3):  # loaves cooling, ready for travellers
        S((-.78+dx, -.42, .47), (.15, .11, .09), 'bread', 0)
        B((-.78+dx, -.42, .55), (.16, .05, .03), 'cream', (0, 0, .4))
    for i, x in enumerate((.72, .95)):  # firewood stack
        L((x, -.5, .18+i*.16), (x, .05, .18+i*.16), .07, .06, 'bark', 6)
    lantern_on_stone(1.14, -.58, .85); wheat(-1.12, .62, .9)

PROPS = [('moss_bell_roadside_shrine', moss_bell_roadside_shrine, 'Moss bell roadside shrine: timber frame hung with three moss-wrapped quiet bells (Quiet Chorus), offering shelf with jam jars, streamers blowing +X, lit lantern'),
         ('chalk_hand_road_marker', chalk_hand_road_marker, 'Chalk hand road marker: plain stone road marker with two chalk hands pressed on it (Hollow Hand mark), cap stone, moss at the feet, lit lantern'),
         ('ring_of_ears_milestone', ring_of_ears_milestone, 'Ring-of-ears milestone: stone milestone topped with a round seal sign ringed by eight small ears (Court of Listeners mark only, no Listener shown), blank direction boards, lit lantern'),
         ('plains_chapter_lantern', plains_chapter_lantern, 'Plains chapter lantern: tall lit lantern on a stone plinth with two smaller answering lanterns, bunting, pennant blowing +X and stepping stones (chapter ends on a light)'),
         ('frog_whisper_pond_stones', frog_whisper_pond_stones, 'Frog whisper pond stones: round frog on stepping stones at a roadside pond, reeds, lit lantern (chain of whispers, first link)'),
         ('turtle_waystation_shade', turtle_waystation_shade, 'Turtle waystation shade: big friendly turtle carrying a striped shade blanket and supply packs, lantern hung at its shell edge (chain of whispers)'),
         ('owl_whisper_lookout_perch', owl_whisper_lookout_perch, 'Owl whisper lookout perch: round owl on a perch bar with a waiting letter below, streamers blowing +X, lit lantern (chain of whispers)'),
         ('rat_courier_cart', rat_courier_cart, 'Rat courier cart: little handcart stacked with blank-labelled parcels and a lantern, rat courier with satchel between the handles (chain of whispers)'),
         ('salamander_warm_stone_bench', salamander_warm_stone_bench, 'Salamander warm stone bench: salamander basking along warm stone slabs with sunny back spots, mugs warming beside it, lit lantern (chain of whispers)'),
         ('fox_roadside_picnic', fox_roadside_picnic, 'Fox roadside picnic: round fox at a striped picnic blanket with basket, loaves, apples and jug, lit lantern (chain of whispers, last link)'),
         ('chorling_open_wind_ring', chorling_open_wind_ring, 'Chorling open wind ring: open wooden ring on branch posts with cushion, warm song-light resting in it and streamers blowing +X (never caged, no door, no bars), lit lantern'),
         ('waystation_bread_oven', waystation_bread_oven, 'Waystation bread oven: clay dome oven with warm fire glow, chimney smoke, cooling table of loaves for travellers, firewood stack, lit lantern')]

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
kit, mat = 'great_plains_batch2', 'GreatPlainsBatch2Vertex'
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
assert avg <= 750, ('lean avg', avg)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_great_plains_batch2.py',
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
