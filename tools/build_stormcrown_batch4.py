"""Storm Crown batch 4 kit (lean): 12 cozy after-storm props complementing
stormcrown_story/batch2/batch3 without duplicating those kinds (drying
rack, cloud perch, dawn marker, kite bench/spool, puddle stones/basin,
rain chime/gauge, storm lantern/shutter/flag gate/jar shelf, thunder
drum/tea cart, umbrella stand, wind sock/ribbon fence, anemometer,
barometer kiosk, boot wash, Chorling rain perch, cloud wool cart,
hailstone table already exist there). Lean batch: average <=850 tris.
Cozy storybook, never grim, chapter ends on a light: a rainbow prism
arch (light after storm), an open owl whisper roost and frog whisper
stones (chain of whispers), a salamander warm-stone nook, storm-story
circle stools, canvas sail shade, rain-barrel planter row, bell-rope
drying frame (plain rope), cloud-seed nursery beds (plain plants),
kite-tail repair table, open Chorling storm swing (never caged) and
lantern-lit lookout steps. Lit lanterns throughout. NEVER
visual-answer open mysteries: no Bell maker/crack, no energy source,
no XII, no Listener, no wall builder, no Chorling origins. No
species-coded villains. Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_stormcrown_batch4.py -- [--sheet /abs/sheet.png]
Writes art/models/stormcrown_batch4/ (+MANIFEST.json). Pack after build:
GLTFPACK=~/workspace/studio-tools/bin/gltfpack python3 tools/pack_kit_glbs.py art/models/stormcrown_batch4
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

# ---------------- Storm Crown batch 4 kit (lean) ----------------
def rainbow_prism_arch():
    ground(3.0, 1.9)
    for sx in (-1, 1):  # stone feet, walk-under stays open
        C((sx*1.15, .25, .16), .3, .24, .28, 'stone2', 6)
        B((sx*1.15, .25, .42), (.34, .34, .3), 'stone3', (0, 0, .3))
        lantern_on_stone(sx*1.28, -.55, .85)
    cols = ('red', 'orange', 'gold2', 'leaf', 'sky', 'violet')
    for ci, c in enumerate(cols):  # rainbow bands: light after the storm
        r = 1.18 - ci*.11
        prev = None
        for i in range(7):
            a = math.pi * i / 6
            p = (r*math.cos(a), .25, .45 + r*math.sin(a)*.92)
            if prev is not None:
                L(prev, p, .052, .052, c, 4)
            prev = p
    for sx in (-1, 1):  # glass prisms on the feet catching the light
        C((sx*1.15, .12, .72), .13, .02, .3, 'sky2', 4, rot=(0, 0, math.pi/4))
        B((sx*.92, -.05, .55), (.16, .03, .05), 'amber2', (0, 0, sx*.5))
    for x in (-.45, 0, .45):
        C((x, -.35, .15), .3, .26, .09, 'stone3', 6)
    puddle(.75, -.62, .36, .24); heather(-1.05, .6, 2)

def storm_owl_whisper_roost():
    ground(2.6, 1.9)
    L((-.15, .3, .05), (-.08, .3, 1.55), .075, .055, 'bark', 6)
    C((-.15, .3, .14), .32, .25, .24, 'stone2', 6)
    L((-.08, .3, 1.45), (.72, .22, 1.82), .045, .03, 'wood', 6)   # open roost branch
    L((-.08, .3, 1.22), (-.78, .24, 1.55), .04, .028, 'wood2', 6)
    for x, z in ((.72, 1.86), (-.78, 1.59)):  # leaf tufts at branch ends
        S((x, .24, z), (.17, .14, .13), 'leaf', 0)
    # two round owls waiting to pass a whisper along (chain of whispers)
    for x, z, c, belly in ((.38, 1.98, 'plum', 'cream'), (-.52, 1.68, 'slate', 'sky2')):
        S((x, .2, z), (.21, .18, .26), c, 0)
        S((x, .05, z-.05), (.15, .07, .18), belly, 0)
        for sx in (-1, 1):
            C((x+sx*.13, .2, z+.28), .05, .01, .14, c, 5)
            S((x+sx*.08, .03, z+.1), (.055, .03, .055), 'amber2', 0)
            S((x+sx*.08, .01, z+.1), (.028, .02, .028), 'dark', 0)
            L((x+sx*.07, .18, z-.24), (x+sx*.07, .18, z-.32), .018, .014, 'gold', 4)
        C((x, .02, z+.02), .035, .008, .07, 'orange', 5, rot=(math.pi/2, 0, 0))
    lantern_on_stone(.95, -.52, .85); heather(-1.05, .58, 2); puddle(-.55, -.62, .38, .25)

def salamander_warm_stone_nook():
    ground(2.6, 1.9)
    # sun-warmed flat stones in a sheltered nook (plain warm rock, no claim)
    for x, y, r, c in ((-.45, .3, .55, 'stone3'), (.42, .38, .48, 'stone'), (0, -.05, .5, 'stone3')):
        o = C((x, y, .24), r, r-.08, .28, c, 6)
        o.scale = (1, .78, 1); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    S((0, -.18, .4), (.26, .18, .05), 'amber2', 0)  # warm patch in the light
    # two round salamanders basking, friendly neighbours in the chain
    for x, y, z, c, spot in ((-.42, .28, .46, 'orange', 'dark'), (.45, .36, .44, 'russet', 'gold2')):
        S((x, y, z), (.36, .2, .16), c, 0)                    # body
        S((x-.3, y-.05, z+.02), (.15, .13, .11), c, 0)        # head
        L((x+.28, y+.05, z), (x+.62, y+.22, z-.04), .07, .015, c, 5)  # tail curl
        for dx, dy in ((-.18, -.16), (.16, -.16), (-.18, .16), (.16, .16)):
            S((x+dx, y+dy, z-.08), (.09, .09, .06), c, 0)     # feet
        for dx in (-.12, .05, .2):
            B((x+dx, y-.02, z+.12), (.07, .07, .04), spot, (0, 0, .5))
        for sx in (-1, 1):
            S((x-.38, y-.05+sx*.07, z+.08), (.035, .03, .035), 'dark', 0)
    for sx in (-1, 1):  # low windbreak stones + fern shade
        B((sx*.95, .55, .35), (.4, .3, .55), 'stone2', (0, 0, sx*.3))
    tuft(-1.0, -.35, 1.0); tuft(1.02, -.3, .9)
    lantern_on_stone(.98, -.58, .85); puddle(-.75, -.62, .36, .24)

def storm_story_circle_stools():
    ground(2.8, 2.0)
    C((0, .1, .16), .34, .28, .2, 'stone2', 6)  # centre storytelling stone
    lantern(0, .1, .62, .95)
    cols = ('cushion', 'teal2', 'gold2', 'heather2', 'rose', 'ceramic')
    for i in range(6):  # ring of stump stools with cushion tops
        a = i*math.tau/6 + .3
        x, y = .95*math.cos(a), .1+.72*math.sin(a)
        C((x, y, .3), .26, .23, .44, 'bark', 6)
        C((x, y, .55), .28, .28, .09, cols[i], 6)
        B((x, y-.2, .55), (.08, .05, .08), 'cream', (0, 0, .5))
    # open story book left on one stool, blank pages, nothing written
    B((.62, -.62, .64), (.34, .24, .04), 'cream', (0, 0, -.4))
    B((.62, -.62, .615), (.38, .28, .03), 'plum', (0, 0, -.4))
    C((-.95, -.68, .3), .24, .19, .36, 'ceramic', 6)  # mug pot
    S((-.95, -.68, .5), (.15, .13, .07), 'cream', 0)
    heather(-1.15, .65, 2); tuft(1.18, .6, .9)

def canvas_sail_shade():
    ground(2.9, 2.0)
    for x, y, z in ((-.95, .45, 1.9), (.95, .45, 2.15), (-.95, -.55, 1.55), (.95, -.55, 1.75)):
        L((x, y, .05), (x, y, z), .045, .038, 'darkwood', 6)
        C((x, y, .12), .2, .15, .18, 'stone2', 6)
        S((x, y, z+.05), (.06, .06, .06), 'brass2', 0)
    # billowing canvas sail shade, striped panels
    for i, c in enumerate(('canvas', 'teal2', 'canvas', 'rose2', 'canvas')):
        x = -.76 + i*.38
        B((x, -.05, 1.68+.05*math.sin(i*1.4)), (.42, 1.35, .05), c,
          (math.radians(-16), 0, .03*math.sin(i*2.0)))
    L((-1.0, -.68, 1.5), (1.0, -.68, 1.5), .028, .028, 'darkwood', 5)  # sail front bar
    L((-1.0, .58, 1.86), (1.0, .58, 1.86), .028, .028, 'darkwood', 5)
    for sx in (-1, 1):  # guy ropes
        L((sx*.95, -.55, 1.7), (sx*1.25, -.85, .08), .012, .012, 'rope', 4)
    B((0, .05, .5), (1.5, .7, .09), 'wood2')  # low bench table under shade
    for sx in (-1, 1):
        B((sx*.62, .05, .26), (.1, .55, .42), 'darkwood')
    for x, c in ((-.35, 'cream'), (.05, 'rose2')):  # mugs in the shade
        C((x, -.05, .62), .1, .08, .13, c, 6)
    C((.45, .12, .66), .16, .12, .2, 'ceramic', 6)  # jug
    lantern(.62, -.28, .78, .8)
    heather(-1.18, .7, 2); puddle(1.05, -.72, .34, .22)

def rain_barrel_planter_row():
    ground(2.9, 1.9)
    for i, x in enumerate((-.85, 0, .85)):  # barrels planted with flowers
        C((x, .25, .42), .4, .34, .72, 'wood2', 6)
        for z in (.24, .62):
            ring((x, .25, z), .4, .028, 'darkwood', maj=6, mnr=3)
        S((x, .25, .82), (.34, .3, .13), 'soil', 0)
        for dx, c in ((-.18, 'rose'), (.16, 'gold2')):
            sprout(x+dx, .22, .86, .9)
            S((x+dx, .18, 1.16), (.13, .11, .12), c, 0)
        L((x+.34, .05, .3), (x+.52, -.2, .14), .028, .02, 'brass', 5)  # tap spout
    B((0, -.45, .32), (2.2, .16, .1), 'wood2')  # watering channel plank
    for x in (-.7, 0, .7):
        puddle(x, -.68, .3, .18)
    C((1.18, -.45, .28), .2, .15, .4, 'teal', 6)  # watering can
    L((1.05, -.55, .42), (.82, -.72, .3), .03, .018, 'teal2', 5)
    lantern_on_stone(-1.22, -.55, .85); heather(1.2, .62, 2)

def bell_rope_drying_frame():
    ground(2.7, 1.9)
    for sx in (-1, 1):  # A-frame ends, plain rope drying after rain
        L((sx*.95, -.35, .05), (sx*.95, .25, 1.85), .045, .038, 'darkwood', 6)
        L((sx*.95, .8, .05), (sx*.95, .25, 1.85), .045, .038, 'darkwood', 6)
        C((sx*.95, .25, 1.9), .09, .09, .07, 'wood', 6)
    for y, z in ((.02, 1.45), (.25, 1.82), (.48, 1.45)):  # drying bars
        L((-1.0, y, z), (1.0, y, z), .03, .03, 'wood2', 6)
    cols = ('rope', 'cream', 'rope', 'gold2', 'rope')
    for i, x in enumerate((-.68, -.34, 0, .34, .68)):  # coiled plain ropes hung to dry
        ring((x, .22, 1.38), .27, .065, cols[i], rot=(math.pi/2, 0, 0), maj=6, mnr=3)
        C((x, .22, 1.38), .15, .15, .08, cols[i], 6, rot=(math.pi/2, 0, 0))
        L((x, .24, 1.8), (x, .24, 1.62), .014, .014, 'darkwood', 4)
    for x in (-.5, .5):  # loose rope ends on the side bars
        L((x, .0, 1.45), (x+.08, -.05, .95), .03, .022, 'rope', 5)
        S((x+.08, -.05, .9), (.055, .05, .07), 'rope', 0)
    C((-.72, -.62, .3), .3, .24, .44, 'ceramic', 6)  # basket of spare rope
    ring((-.72, -.62, .55), .2, .05, 'rope', maj=6, mnr=3)
    lantern_on_stone(1.05, -.58, .85); heather(-1.12, .68, 2)

def cloud_seed_nursery_beds():
    ground(2.9, 2.0)
    for bx in (-.72, .72):  # raised nursery beds, plain young plants
        B((bx, .15, .3), (1.25, .95, .42), 'wood')
        B((bx, .15, .53), (1.12, .82, .08), 'soil')
        for dx in (-.32, .32):
            for dy in (-.22, .22):
                sprout(bx+dx, .15+dy, .56, 1.0)
        for sx in (-1, 1):  # little blank marker stakes, nothing written
            B((bx+sx*.5, -.28, .68), (.05, .04, .34), 'pale')
            B((bx+sx*.5, -.3, .86), (.16, .03, .1), 'cream')
    for x in (-1.05, 0, 1.05):  # cloud-soft shade puffs on stakes (plain cotton wool)
        L((x, .68, .05), (x, .68, 1.35), .03, .026, 'darkwood', 5)
        S((x, .68, 1.42), (.42, .24, .15), 'cloud', 0)
        S((x+.24, .68, 1.34), (.28, .18, .12), 'cloud2', 0)
    C((0, -.68, .3), .26, .2, .44, 'teal', 6)  # watering can between beds
    L((-.12, -.78, .44), (-.4, -.95, .3), .03, .018, 'teal2', 5)
    lantern_on_stone(1.22, -.62, .85); heather(-1.25, -.55, 2)

def kite_tail_repair_table():
    ground(2.8, 1.9)
    B((0, .15, .78), (1.9, .85, .09), 'wood2')  # work table
    for sx in (-1, 1):
        for sy in (-1, 1):
            B((sx*.82, .15+sy*.32, .38), (.1, .1, .72), 'darkwood')
    # kite laid flat for tail repair, distinct from mending/spool benches
    kite = C((-.42, .12, .88), .5, .5, .035, 'teal2', 4, rot=(0, 0, .5))
    kite.scale = (1, .62, 1); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    B((-.42, .12, .9), (.2, .2, .03), 'gold2', (0, 0, .5))
    prev = (-.05, .3, .86)
    cols = ('rose', 'gold2', 'heather2', 'cream', 'teal2')
    for i in range(5):  # tail string with bows being re-tied
        p = (.18+i*.19, .3-.13*i, .86-.02*i)
        L(prev, p, .011, .011, 'cream', 4)
        B((p[0], p[1], p[2]+.03), (.13, .05, .09), cols[i], (0, 0, .6))
        prev = p
    for i, (x, c) in enumerate(((.62, 'rose'), (.85, 'gold2'))):  # spare bow bundles
        C((x, -.18, .9), .11, .09, .14, c, 6)
    C((-.82, -.22, .9), .12, .1, .15, 'ceramic', 6)  # glue pot
    L((-.82, -.22, .98), (-.68, -.3, 1.14), .016, .01, 'wood2', 4)  # brush
    bunting((-.95, .55, 1.35), (.95, .55, 1.35), 4)
    for sx in (-1, 1):
        L((sx*.95, .55, .05), (sx*.95, .55, 1.38), .035, .03, 'darkwood', 5)
    lantern_on_stone(-1.12, -.58, .85); heather(1.15, .62, 2)

def chorling_storm_swing():
    ground(2.7, 1.9)
    L((-.85, .3, .05), (-.7, .3, 1.95), .06, .048, 'bark', 6)   # open frame, never caged
    L((.85, .3, .05), (.7, .3, 1.95), .06, .048, 'bark', 6)
    L((-.78, .3, 1.92), (.78, .3, 1.92), .045, .045, 'wood', 6)
    for sx in (-1, 1):
        C((sx*.85, .3, .13), .24, .18, .2, 'stone2', 6)
        S((sx*.78, .3, 1.98), (.16, .13, .12), 'leaf', 0)
        B((sx*.78, .2, 1.9), (.08, .07, .08), 'rose', (0, 0, .5))
    for sx in (-1, 1):  # swing ropes + seat, open on every side
        L((sx*.34, .28, 1.9), (sx*.34, .08, 1.02), .014, .014, 'rope', 4)
    B((0, .08, .96), (.85, .34, .07), 'wood2')
    B((0, .08, 1.01), (.6, .26, .05), 'cushion')
    S((.16, .04, 1.16), (.13, .11, .15), 'amber', 0)     # warm song-light resting
    S((.16, 0, 1.19), (.075, .065, .09), 'amber2', 0)
    bunting((-.7, .24, 1.78), (.7, .24, 1.78), 4)
    lantern_on_stone(1.05, -.55, .85); heather(-1.12, .6, 2); puddle(-.6, -.62, .38, .25)

def lantern_lookout_steps():
    ground(2.7, 2.0)
    for i in range(4):  # stone steps rising away from camera to lookout
        B((0, -.62+i*.34, .15+i*.3), (1.15-i*.06, .38, .3), 'stone3' if i % 2 else 'stone')
        B((0, -.62+i*.34, .32+i*.3), (1.2-i*.06, .42, .05), 'wood2')
    B((0, .85, 1.42), (1.35, .62, .12), 'wood2')  # top platform deck (back, +Y)
    for sx in (-1, 1):
        L((sx*.6, .85, .05), (sx*.6, .85, 1.4), .045, .04, 'darkwood', 6)
        L((sx*.62, .62, 1.45), (sx*.62, 1.08, 1.45), .028, .028, 'wood', 5)
        L((sx*.62, 1.08, 1.45), (sx*.62, 1.08, 1.85), .028, .026, 'wood', 5)
    L((-.62, 1.08, 1.82), (.62, 1.08, 1.82), .028, .028, 'wood', 5)  # back rail
    lantern(-.45, .85, 1.78, .9); lantern(.45, .85, 1.78, .9)
    # plain brass spyglass resting on the rail, sky-watching only
    L((.08, .95, 1.86), (.38, 1.18, 2.0), .055, .04, 'brass', 6)
    L((.38, 1.18, 2.0), (.44, 1.22, 2.03), .045, .05, 'brass2', 6)
    lantern_on_stone(-.95, -.62, .8)  # step lantern lighting the way up
    heather(-1.1, .5, 2); tuft(1.12, -.55, .9)

def frog_whisper_stones():
    ground(2.7, 1.9)
    o = C((0, .1, .15), 1.05, 1.0, .07, 'puddle', 7)  # shallow whisper pond
    o.scale = (1, .68, 1); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    ring((-.3, .0, .2), .2, .016, 'puddle2', maj=7, mnr=3)
    ring((.42, .25, .2), .15, .014, 'puddle2', maj=6, mnr=3)
    for x, y, r in ((-.62, .32, .34), (.05, -.28, .4), (.68, .38, .32)):  # flat stones
        C((x, y, .24), r, r-.06, .2, 'stone3', 6)
    # three round frogs passing a whisper along (chain of whispers starts here)
    for x, y, z, c in ((-.62, .32, .48, 'frog'), (.05, -.28, .52, 'frog2'), (.68, .38, .46, 'frog')):
        S((x, y, z), (.24, .2, .18), c, 0)
        S((x, y-.13, z-.05), (.16, .08, .12), 'cream', 0)
        for sx in (-1, 1):
            S((x+sx*.11, y-.06, z+.17), (.07, .06, .07), c, 0)
            S((x+sx*.11, y-.11, z+.18), (.038, .03, .038), 'dark', 0)
            S((x+sx*.22, y+.1, z-.1), (.11, .13, .08), c, 0)
        B((x, y-.19, z+.02), (.14, .03, .035), 'dark')
    for x in (-1.02, 1.05):  # reeds
        L((x, .55, .1), (x+.06, .55, .8), .022, .008, 'moss', 4)
        S((x+.07, .55, .86), (.04, .04, .08), 'bark', 0)
    S((-.35, -.45, .2), (.2, .16, .04), 'leaf', 0)  # lily pad
    B((-.35, -.45, .26), (.09, .08, .08), 'rose2', (0, 0, .5))
    lantern_on_stone(1.08, -.58, .85); heather(-1.12, -.5, 2)

PROPS = [('rainbow_prism_arch', rainbow_prism_arch, 'Rainbow prism arch: six rainbow bands on stone feet with glass prisms catching the light, stepping stones and lit lanterns both sides, walk-under open (light after the storm)'),
         ('storm_owl_whisper_roost', storm_owl_whisper_roost, 'Storm owl whisper roost: open branch roost with two round owls (plum and slate) facing the camera, ready to pass a whisper along the chain, lit lantern'),
         ('salamander_warm_stone_nook', salamander_warm_stone_nook, 'Salamander warm-stone nook: sun-warmed flat stones in a windbreak nook with two round basking salamanders (plain warm rock, no energy claim), lit lantern'),
         ('storm_story_circle_stools', storm_story_circle_stools, 'Storm-story circle stools: ring of six cushion-topped stump stools around a lit lantern stone, open blank-paged story book and mug pot'),
         ('canvas_sail_shade', canvas_sail_shade, 'Canvas sail shade: striped canvas sail on four posts with guy ropes over a bench table with mugs, jug and lit lantern'),
         ('rain_barrel_planter_row', rain_barrel_planter_row, 'Rain-barrel planter row: three wooden barrels planted with flowers, brass taps, watering channel, puddles, watering can and lit lantern'),
         ('bell_rope_drying_frame', bell_rope_drying_frame, 'Bell-rope drying frame: A-frame drying bars hung with five coils of plain rope drying after rain, loose rope ends, spare-rope basket, lit lantern'),
         ('cloud_seed_nursery_beds', cloud_seed_nursery_beds, 'Cloud-seed nursery beds: two raised beds of plain young sprouts with blank marker stakes, cotton-wool cloud shade puffs on stakes, watering can, lit lantern'),
         ('kite_tail_repair_table', kite_tail_repair_table, 'Kite-tail repair table: work table with a kite laid flat while its bow tail is re-tied, spare bow bundles, glue pot and brush, bunting, lit lantern'),
         ('chorling_storm_swing', chorling_storm_swing, 'Chorling storm swing: open branch frame with cushioned rope swing seat and warm song-light resting on it (never caged, no door, no bars), bunting, lit lantern below'),
         ('lantern_lookout_steps', lantern_lookout_steps, 'Lantern lookout steps: four stone steps up to a railed wooden lookout platform with two lit lanterns and a plain brass spyglass resting on the rail'),
         ('frog_whisper_stones', frog_whisper_stones, 'Frog whisper stones: shallow pond with three round frogs on flat stones passing a whisper along the chain, reeds, lily pad, lit lantern')]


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
kit, mat = 'stormcrown_batch4', 'StormCrownBatch4Vertex'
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
    dict(kit=kit, generator='tools/build_stormcrown_batch4.py',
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
