"""Storm Crown batch 5 kit (lean): 12 cozy storm-keeper props
complementing stormcrown_story/batch2/batch3/batch4 without
duplicating those kinds. Lean batch: average <=850 tris. Cozy
storybook, never grim, chapter ends on a light: a tall chapter
lantern, lit lanterns throughout. Whisper chain + cabal motifs
tastefully: fox whisper den and turtle rain shelter and rat post
box (chain of whispers), moss bells on a shelf (Quiet Chorus),
chalk hands on a storm wall (Hollow Hand), ring-of-ears seal post
(Court of Listeners mark only, no Listener shown). Chorling storm
ring perch is an open ring, never caged. NEVER visual-answer open
mysteries: no Bell maker/crack, no energy source, no XII, no
Listener, no wall builder, no Chorling origins. No species-coded
villains. Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_stormcrown_batch5.py -- [--sheet /abs/sheet.png]
Writes art/models/stormcrown_batch5/ (+MANIFEST.json). Pack after build:
GLTFPACK=~/workspace/studio-tools/bin/gltfpack python3 tools/pack_kit_glbs.py art/models/stormcrown_batch5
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
random.seed(121905)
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

# ---------------- Storm Crown batch 5 kit (lean) ----------------
def moss_bell_storm_shelf():
    ground(2.7, 1.9)
    for sx in (-1, 1):  # shelf frame, Quiet Chorus moss bells kept soft
        L((sx*.95, .35, .05), (sx*.95, .35, 1.75), .05, .042, 'darkwood', 6)
        C((sx*.95, .35, .13), .22, .17, .2, 'stone2', 6)
    for z in (.75, 1.42):
        B((0, .35, z), (2.1, .5, .08), 'wood2')
    for i, x in enumerate((-.62, 0, .62)):  # moss-wrapped quiet bells, top shelf
        C((x, .3, 1.68), .24, .1, .42, 'moss' if i % 2 else 'grass', 7)
        ring((x, .3, 1.5), .22, .045, 'leaf', maj=7, mnr=3)
        S((x, .3, 1.42), (.07, .07, .09), 'brass2', 0)  # clapper
        S((x-.12, .18, 1.82), (.1, .08, .08), 'heather2', 0)  # moss flower
    for x, c in ((-.45, 'ceramic'), (.1, 'rose2'), (.6, 'gold2')):  # lower shelf jars
        C((x, .32, .95), .16, .13, .3, c, 6)
        C((x, .32, 1.13), .14, .14, .06, 'wood', 6)
    bunting((-.95, .28, 1.72), (.95, .28, 1.72), 4)
    lantern_on_stone(-1.12, -.55, .85); heather(1.12, .6, 2); puddle(.55, -.62, .36, .24)

def chalk_hand_storm_wall():
    ground(2.8, 1.9)
    B((0, .42, .85), (2.2, .34, 1.55), 'slate')  # storm wall, plain stone
    B((0, .42, 1.68), (2.35, .44, .14), 'stone3')  # cap stones
    for x in (-.7, 0, .7):
        B((x, .22, .45), (.5, .06, .5), 'slate2', (0, 0, .06))
    # chalk hands pressed on the wall (Hollow Hand mark, plain chalk)
    for cx, cz, s in ((-.45, 1.05, 1.0), (.5, .82, .72)):
        B((cx, .2, cz), (.34*s, .05, .4*s), 'chalk', (0, 0, .12))
        for i, dx in enumerate((-.15, -.05, .05, .15)):
            h = (.34 - abs(i-1.5)*.05) * s
            B((cx+dx*s, .2, cz+.2*s+h/2), (.07*s, .05, h), 'chalk', (0, 0, dx*.8))
        B((cx+.24*s, .2, cz+.02), (.07*s, .05, .26*s), 'chalk', (0, 0, -.8))  # thumb
    for sx in (-1, 1):  # moss creeping up the wall feet
        S((sx*.95, .18, .3), (.3, .18, .28), 'moss', 0)
    lantern_on_stone(-1.15, -.52, .85); heather(1.15, -.45, 2); puddle(.45, -.65, .38, .24)

def ring_of_ears_storm_post():
    ground(2.5, 1.9)
    L((0, .3, .05), (0, .3, 1.55), .06, .05, 'darkwood', 6)
    C((0, .3, .15), .34, .27, .26, 'stone2', 6)
    # round seal sign: ring of small ears (Court of Listeners mark only)
    C((0, .3, 1.85), .58, .58, .1, 'wood2', 8, rot=(math.pi/2, 0, 0))
    ring((0, .22, 1.85), .5, .045, 'brass2', rot=(math.pi/2, 0, 0), maj=8, mnr=3)
    for i in range(8):  # little ears around the ring, facing camera (-Y)
        a = i * math.tau / 8
        x, z = .36*math.cos(a), 1.85 + .36*math.sin(a)
        C((x, .2, z), .085, .02, .17, 'cream', 5, rot=(0, -a+math.pi/2, 0))
        C((x, .16, z), .04, .01, .1, 'rose2', 5, rot=(0, -a+math.pi/2, 0))
    S((0, .18, 1.85), (.11, .06, .11), 'gold2', 0)  # seal centre dot
    for sx in (-1, 1):  # blank notice boards below, nothing written
        B((sx*.55, .24, 1.05), (.62, .05, .45), 'cream', (0, 0, sx*.05))
        B((sx*.55, .27, 1.05), (.7, .04, .53), 'wood', (0, 0, sx*.05))
    lantern_on_stone(.95, -.55, .85); heather(-.98, .58, 2); puddle(-.55, -.62, .36, .24)

def storm_chapter_lantern():
    ground(2.6, 1.9)
    C((0, .2, .22), .52, .42, .4, 'stone2', 7)  # plinth
    C((0, .2, .5), .4, .34, .18, 'stone3', 7)
    L((0, .2, .55), (0, .2, 1.5), .055, .045, 'darkwood', 6)
    lantern(0, .2, 1.95, 1.9)  # the chapter lantern: ends on a light
    ring((0, .2, 2.62), .16, .035, 'brass2', maj=7, mnr=3)
    for sx in (-1, 1):  # small side lanterns answering it
        L((sx*.72, .2, .05), (sx*.72, .2, .95), .035, .03, 'darkwood', 5)
        lantern(sx*.72, .2, 1.18, .8)
        C((sx*.72, .2, .12), .2, .15, .18, 'stone2', 6)
    bunting((-.72, .14, 1.32), (.72, .14, 1.32), 4)
    for x in (-.45, 0, .45):
        C((x, -.55, .14), .28, .24, .08, 'stone3', 6)  # stepping stones
    heather(-1.05, .62, 2); heather(1.05, .62, 2); puddle(.8, -.62, .34, .22)

def fox_whisper_den_nook():
    ground(2.8, 1.9)
    S((-.25, .45, .55), (1.05, .62, .55), 'grass', 0)  # earth mound den
    S((-.25, .5, .72), (.8, .48, .4), 'grass2', 0)
    C((-.25, -.05, .52), .42, .42, .3, 'dark', 7, rot=(math.pi/2, 0, 0))  # open den mouth
    ring((-.25, -.16, .52), .42, .06, 'bark', rot=(math.pi/2, 0, 0), maj=7, mnr=3)
    # round fox sitting out front, next link in the whisper chain
    x, y = .72, -.25
    S((x, y, .42), (.3, .26, .36), 'fox', 0)  # body
    S((x, y-.16, .36), (.2, .12, .26), 'cream', 0)  # chest
    S((x, y-.05, .86), (.26, .24, .24), 'fox', 0)  # head
    C((x, y-.3, .78), .11, .03, .24, 'fox2', 6, rot=(math.pi/2, 0, 0))  # snout
    S((x, y-.42, .78), (.045, .04, .045), 'dark', 0)  # nose
    for sx in (-1, 1):
        C((x+sx*.15, y-.02, 1.12), .09, .015, .26, 'fox', 5, rot=(0, sx*.18, 0))  # ears
        S((x+sx*.1, y-.24, .92), (.04, .03, .04), 'dark', 0)  # eyes
        S((x+sx*.2, y-.2, .14), (.11, .14, .08), 'fox', 0)  # front paws
    L((x+.26, y+.12, .3), (x+.55, y-.05, .18), .13, .09, 'fox', 6)  # tail curl
    S((x+.58, y-.08, .17), (.13, .12, .11), 'cream', 0)  # tail tip
    lantern_on_stone(-1.12, -.55, .85); heather(.95, .62, 2); tuft(-1.05, .55, .9)

def turtle_rain_shelter():
    ground(2.8, 1.9)
    # big friendly turtle: shell is the rain shelter roof (whisper chain)
    S((0, .3, .55), (.95, .68, .48), 'shell', 0)
    S((0, .3, .72), (.72, .5, .36), 'shell2', 0)
    for dx, dy in ((-.4, .15), (.35, .45), (0, .05)):
        B((dx, dy, .98), (.36, .32, .05), 'moss', (0, 0, dx))
    S((-1.0, -.02, .48), (.3, .27, .26), 'frog2', 0)  # head, facing camera-left
    for sx in (-1, 1):
        S((-1.0+sx*.13, -.26, .58), (.045, .035, .045), 'dark', 0)
    for dx, dy in ((-.65, -.25), (.65, -.25), (-.65, .8), (.65, .8)):
        S((dx, dy, .18), (.2, .18, .16), 'frog2', 0)  # feet
    # broad leaf canopy held over the shell edge, dripping clear of stools
    L((.55, .55, .9), (.72, .62, 1.55), .035, .028, 'moss', 5)
    leaf = C((.72, .5, 1.62), .72, .1, .22, 'leaf', 7)
    leaf.scale = (1, .72, 1); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    for sx in (-1, 1):  # two stools tucked in the dry lee of the shell
        C((sx*.42, -.48, .28), .26, .23, .42, 'bark', 6)
        C((sx*.42, -.48, .52), .28, .28, .09, 'cushion' if sx < 0 else 'teal2', 6)
    lantern_on_stone(1.12, -.55, .85); puddle(-.75, -.68, .36, .22); heather(-1.12, .68, 2)

def rat_post_storm_box():
    ground(2.6, 1.9)
    for sx in (-1, 1):
        L((sx*.55, .3, .05), (sx*.55, .3, .85), .045, .04, 'darkwood', 6)
    B((0, .3, 1.18), (1.35, .62, .72), 'teal')  # post box body
    B((0, .28, 1.6), (1.5, .72, .12), 'darkwood', (math.radians(6), 0, 0))  # lid roof
    B((0, -.03, 1.32), (.78, .05, .1), 'dark')  # letter slot
    B((-.2, -.08, 1.42), (.44, .03, .3), 'cream', (math.radians(-14), 0, .1))  # letter going in
    B((.42, -.05, .95), (.4, .04, .3), 'cream', (0, 0, -.08))  # letter waiting
    ring((0, -.05, 1.05), .11, .03, 'brass2', rot=(math.pi/2, 0, 0), maj=7, mnr=3)  # ring handle
    # little rat postie on top, whisper chain's letter carrier
    x, y, z = -.38, .12, 1.84
    S((x, y, z), (.38, .25, .25), 'slate2', 0)
    S((x-.38, y-.05, z+.06), (.2, .17, .17), 'slate2', 0)
    C((x-.58, y-.07, z+.02), .085, .018, .22, 'pink', 5, rot=(0, math.pi/2, 0))  # snout
    for sx in (-1, 1):
        S((x-.4, y+sx*.13, z+.22), (.09, .045, .09), 'pink', 0)  # round ears
        S((x-.52, y-.16, z+.12), (.04, .035, .04), 'dark', 0) if sx < 0 else None
    L((x+.28, y+.08, z-.05), (x+.62, y+.3, z-.28), .035, .012, 'pink', 5)  # tail
    B((x+.02, y-.2, z-.08), (.3, .1, .26), 'russet')  # satchel
    B((x+.02, y-.26, z+.02), (.24, .03, .14), 'cream')  # letters in satchel
    lantern_on_stone(1.02, -.55, .85); heather(-1.05, .6, 2); puddle(.5, -.65, .36, .24)

def chorling_storm_ring_perch():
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
    S((0, .22, .98), (.16, .13, .19), 'amber', 0)  # warm song-light resting in ring
    S((0, .16, 1.02), (.09, .07, .11), 'amber2', 0)
    B((0, .28, .8), (.5, .3, .07), 'cushion')  # cushion on ring's lower arc
    bunting((-.62, .22, 1.5), (.62, .22, 1.5), 4)
    lantern_on_stone(1.02, -.55, .85); heather(-1.05, .58, 2); puddle(-.55, -.62, .38, .25)

def thunder_soup_tripod():
    ground(2.7, 1.9)
    for i in range(3):  # tripod over a cozy soup pot (plain cooking fire)
        a = i * math.tau / 3 + .5
        L((.62*math.cos(a), .25+.5*math.sin(a), .05), (0, .25, 1.55), .04, .034, 'darkwood', 6)
    ring((0, .25, 1.5), .12, .03, 'brass2', maj=7, mnr=3)
    L((0, .25, 1.5), (0, .25, 1.18), .016, .016, 'dark', 4)  # chain
    C((0, .25, .92), .46, .36, .5, 'slate', 7)  # pot
    C((0, .25, 1.18), .42, .42, .06, 'orange', 7)  # soup surface
    for dx, c in ((-.18, 'rose'), (.15, 'leaf'), (.02, 'gold2')):
        S((dx, .18, 1.24), (.09, .08, .05), c, 0)  # soup vegetables
    L((.3, .1, 1.2), (.58, -.08, 1.5), .022, .016, 'wood2', 5)  # ladle
    S((.6, -.1, 1.52), (.08, .07, .05), 'brass2', 0)
    for dx, dz, s in ((-.15, 1.45, .16), (.12, 1.68, .2), (-.05, 1.92, .24)):
        S((dx, .22, dz), (s, s*.8, s*.75), 'cloud', 1)  # steam puffs
    for i, x in enumerate((-.42, 0, .42)):  # fire logs + warm glow stones
        L((x-.2, .05, .16), (x+.2, .42, .16), .07, .06, 'bark', 6)
    S((0, .22, .3), (.3, .24, .16), 'amber', 0)
    for sx in (-1, 1):  # mugs waiting
        C((sx*.85, -.42, .22), .14, .11, .2, 'cream' if sx < 0 else 'rose2', 6)
    lantern_on_stone(1.1, -.55, .85); heather(-1.12, .6, 2)

def wind_harp_frame():
    ground(2.7, 1.9)
    for sx in (-1, 1):
        L((sx*.9, .35, .05), (sx*.9, .35, 1.9), .05, .042, 'darkwood', 6)
        C((sx*.9, .35, .13), .22, .17, .2, 'stone2', 6)
        S((sx*.9, .35, 1.97), (.07, .07, .07), 'brass2', 0)
    L((-0.95, .35, 1.88), (.95, .35, 1.88), .04, .04, 'wood2', 6)  # top bar
    L((-0.95, .35, .62), (.95, .35, .62), .035, .035, 'wood2', 6)  # lower bar
    cols = ('brass2', 'copper2', 'brass', 'copper', 'brass2')
    for i, x in enumerate((-.64, -.32, 0, .32, .64)):  # harp strings + chime tubes
        L((x, .33, 1.86), (x, .33, .64), .009, .009, 'cream', 4)
        h = .52 - abs(i-2)*.07
        C((x, .3, 1.86-h/2-.06), .055, .055, h, cols[i], 6)
        S((x, .3, .58), (.05, .05, .06), 'wood', 0)  # striker bead
    for sx in (-1, 1):  # wind ribbons on the posts
        L((sx*.9, .3, 1.7), (sx*1.18, .18, 1.45), .035, .012, 'teal2' if sx < 0 else 'rose', 4)
    B((0, -.3, .3), (1.1, .45, .09), 'wood2')  # listening bench
    for sx in (-1, 1):
        B((sx*.42, -.3, .14), (.1, .36, .24), 'darkwood')
    lantern_on_stone(-1.12, -.55, .85); heather(1.12, .6, 2); puddle(.6, -.68, .34, .22)

def puddle_boat_dock():
    ground(2.8, 1.9)
    o = C((.25, .25, .15), 1.0, .95, .07, 'puddle', 7)  # big friendly puddle
    o.scale = (1, .68, 1); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    ring((.55, .1, .2), .2, .016, 'puddle2', maj=7, mnr=3)
    ring((-.05, .45, .2), .14, .014, 'puddle2', maj=6, mnr=3)
    for i in range(4):  # tiny dock planks reaching over the water
        B((-0.95+i*.34, -.28, .3), (.3, .62, .07), 'wood2' if i % 2 else 'wood', (0, 0, .04*i))
    for x in (-1.02, -.05):
        L((x, -.5, .05), (x, -.5, .34), .04, .036, 'darkwood', 6)
    # paper boat with a flag, ready to sail the puddle
    boat = C((.42, .18, .34), .44, .08, .28, 'cream', 4, rot=(0, 0, math.pi/4))
    boat.scale = (1.35, .62, 1); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    L((.42, .18, .42), (.42, .18, .95), .018, .014, 'wood2', 4)  # mast
    C((.6, .18, .8), .17, .02, .32, 'rose', 4, rot=(0, math.pi/2, 0))  # flag sail
    lantern(.42, .02, .6, .6)  # boat lantern, light aboard
    for x in (-1.08, 1.12):  # reeds
        L((x, .62, .1), (x+.06, .62, .78), .022, .008, 'moss', 4)
        S((x+.07, .62, .84), (.04, .04, .08), 'bark', 0)
    lantern_on_stone(-1.12, -.6, .85); heather(1.12, -.5, 2)

def pinwheel_storm_garden():
    ground(2.7, 1.9)
    cols = (('rose', 'gold2'), ('teal2', 'cream'), ('heather2', 'sky2'))
    for i, (x, z, s) in enumerate(((-.72, 1.25, 1.0), (0, 1.62, 1.2), (.72, 1.18, .9))):
        L((x, .4, .05), (x, .4, z), .032, .028, 'darkwood', 5)
        C((x, .4, .12), .18, .14, .16, 'stone2', 6)
        for k in range(4):  # pinwheel blades facing camera (-Y)
            a = k * math.pi/2 + i*.5
            bx, bz = x + .26*s*math.cos(a), z + .26*s*math.sin(a)
            B((bx, .3, bz), (.3*s, .04, .17*s), cols[i][k % 2], (0, -a+.6, 0))
        S((x, .26, z), (.07*s, .06, .07*s), 'brass2', 0)  # hub
    for x, c in ((-.95, 'rose'), (-.35, 'gold2'), (.35, 'heather2'), (.95, 'rose2')):
        sprout(x, -.35, .12, 1.0)
        S((x, -.38, .48), (.12, .1, .11), c, 0)  # garden flowers
    B((0, -.62, .18), (2.2, .14, .2), 'wood')  # low garden edge
    lantern_on_stone(-1.12, -.55, .85); heather(1.12, .6, 2); puddle(.65, -.7, .34, .2)

PROPS = [('moss_bell_storm_shelf', moss_bell_storm_shelf, 'Moss bell storm shelf: two shelves of moss-wrapped quiet bells (Quiet Chorus) with clappers and moss flowers, storage jars below, bunting, lit lantern'),
         ('chalk_hand_storm_wall', chalk_hand_storm_wall, 'Chalk hand storm wall: plain slate storm wall with two chalk hands pressed on it (Hollow Hand mark), cap stones, moss at the feet, lit lantern'),
         ('ring_of_ears_storm_post', ring_of_ears_storm_post, 'Ring-of-ears storm post: round wooden seal sign with a ring of eight small ears (Court of Listeners mark only, no Listener shown), blank notice boards, lit lantern'),
         ('storm_chapter_lantern', storm_chapter_lantern, 'Storm chapter lantern: tall lit lantern on a stone plinth with two smaller answering lanterns, bunting and stepping stones (chapter ends on a light)'),
         ('fox_whisper_den_nook', fox_whisper_den_nook, 'Fox whisper den nook: grass earth mound with open den mouth and a round fox sitting out front ready to pass a whisper along, lit lantern'),
         ('turtle_rain_shelter', turtle_rain_shelter, 'Turtle rain shelter: big friendly turtle whose shell shelters two cushion stools, broad leaf canopy overhead, lit lantern'),
         ('rat_post_storm_box', rat_post_storm_box, 'Rat post storm box: teal post box with letter slot and waiting letters, little rat postie with satchel on top (whisper chain letter carrier), lit lantern'),
         ('chorling_storm_ring_perch', chorling_storm_ring_perch, 'Chorling storm ring perch: open wooden ring on branch posts with cushion and warm song-light resting in it (never caged, no door, no bars), bunting, lit lantern'),
         ('thunder_soup_tripod', thunder_soup_tripod, 'Thunder soup tripod: tripod soup pot over a cozy log fire with steam puffs, ladle, waiting mugs, lit lantern'),
         ('wind_harp_frame', wind_harp_frame, 'Wind harp frame: wooden frame strung with five brass and copper chime tubes, wind ribbons, listening bench, lit lantern'),
         ('puddle_boat_dock', puddle_boat_dock, 'Puddle boat dock: tiny plank dock over a big puddle with a paper boat flying a flag and carrying a small lit lantern, reeds'),
         ('pinwheel_storm_garden', pinwheel_storm_garden, 'Pinwheel storm garden: three colourful pinwheels on posts over a flower bed with low garden edge, lit lantern')]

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
kit, mat = 'stormcrown_batch5', 'StormCrownBatch5Vertex'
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
    dict(kit=kit, generator='tools/build_stormcrown_batch5.py',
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
