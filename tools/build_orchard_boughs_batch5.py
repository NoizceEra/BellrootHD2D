"""Orchard Boughs batch 5 kit (lean): 12 cozy wind-and-harvest props
complementing orchard_boughs_story/batch2/batch3/batch4 without
duplicating those kinds. Lean batch: average <=700 tris. The
orchard wind made visible: chimes and streamers blowing downwind
(+X), wind-bent trees, windbreak fences; harvests that never rest
(windfall benches, sorting table, baskets, crates); whisper chain
in new forms (frog, turtle, owl, rat, salamander, fox); cabal
motifs (moss bells Quiet Chorus, chalk hand Hollow Hand,
ring-of-ears gate with blank centre, Court of Listeners mark
only); Chorling open wind song ring (never caged); chapter-light
lantern pole (chapter ends on a light). Cozy, never grim, no species-coded
villains. NEVER visual-answer open mysteries: no Bell
maker/crack, no energy source, no XII, no Listener, no wall
builder, no Chorling origins. Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_orchard_boughs_batch5.py -- [--sheet /abs/sheet.png]
Writes art/models/orchard_boughs_batch5/ (+MANIFEST.json). Pack after build:
GLTFPACK=~/workspace/studio-tools/bin/gltfpack python3 tools/pack_kit_glbs.py art/models/orchard_boughs_batch5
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
random.seed(121910)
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
    for z, r, cc, h in ((.05, w/2, 'grass', .1),):
        o = C((0, 0, z), r, r-.1, h, cc, 6)
        o.scale = (1, d/w, 1)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

def lantern(x, y, z, s=1.0):
    """Lean lit lantern; z is glass centre. Every chapter ends on a light."""
    C((x, y, z+.27*s), .19*s, .08*s, .15*s, 'brass', 6)
    S((x, y, z), (.15*s, .13*s, .18*s), 'amber', 0)
    C((x, y, z-.23*s), .13*s, .1*s, .09*s, 'brass', 6)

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

# ---------------- Orchard Boughs batch 5 kit (lean, wind + harvest) ----------------
PAL.update(apple='c94e4e', apple2='e08a3e', blossom='f4b6d0', blossom2='f9d3e4',
           pear='c9d46a', goldleaf='d9b84e')

def apples(x, y, z, n=3, s=1.0):
    cols = ('apple', 'apple2', 'pear', 'gold2')
    for i in range(n):
        a = i * 2.2 + x
        C((x + .13*s*math.cos(a), y + .1*s*math.sin(a), z + .05*s*(i % 2)),
          .085*s, .055*s, .16*s, cols[i % len(cols)], 5)

def streamers(x, y, z, n=3, ln=.85):
    """Ribbons streaming downwind (+X): the orchard wind made visible."""
    cols = ('rose', 'gold2', 'teal2', 'blossom', 'cream')
    for i in range(n):
        zz = z - i * .16
        prev = (x, y, zz)
        for j in range(2):
            p = (x + ln*(j+1)/2, y + .04*math.sin(j*2+i), zz - .09*(j+1) + .05*math.sin(j*2.4+i*1.7))
            L(prev, p, .035, .026, cols[(i+j) % len(cols)], 3)
            prev = p

def chimes(x, y, z, s=1.0):
    """Hanging wind-chime tubes under a little bar, leaning downwind."""
    L((x-.22*s, y, z), (x+.22*s, y, z), .025*s, .025*s, 'darkwood', 4)
    for i, dx in enumerate((-.14, 0, .14)):
        h = (.42 - abs(i-1)*.09) * s
        L((x+dx*s, y, z), (x+(dx+.07)*s, y, z-h), .032*s, .032*s,
          'brass2' if i % 2 else 'copper2', 4)
    B((x+.05*s, y, z-.52*s), (.13*s, .03*s, .18*s), 'rose', (0, 0, .3))  # wind sail

def windbent_tree(x, y, h=1.9, canopy='leaf'):
    """Trunk leaning and canopy combed downwind (+X)."""
    L((x, y, .05), (x+.34, y, h*.62), .13, .08, 'bark', 6)
    L((x+.34, y, h*.62), (x+.78, y, h*.88), .06, .035, 'bark', 5)
    S((x+.72, y, h), (.62, .44, .42), canopy, 0)
    S((x+1.08, y-.08, h-.22), (.4, .32, .3), 'grass2', 0)
    S((x+.38, y+.1, h+.24), (.36, .3, .28), 'grass2', 0)
    apples(x+.72, y-.4, h-.18, 3, .9)

def crate(x, y, z=0.0, fruit=True):
    B((x, y, z+.2), (.56, .44, .4), 'wood')
    B((x, y-.2, z+.34), (.6, .05, .1), 'wood2')
    B((x, y+.2, z+.34), (.6, .05, .1), 'wood2')
    if fruit:
        apples(x, y, z+.46, 4, 1.0)

def wind_chime_harvest_arch():
    ground(3.0, 1.9)
    for sx in (-1, 1):  # arch feet, walk-under stays open
        C((sx*1.02, .3, .2), .3, .24, .36, 'stone2', 6)
        L((sx*1.02, .3, .36), (sx*1.02, .3, 1.92), .055, .045, 'darkwood', 6)
        S((sx*1.02, .22, 1.6), (.16, .12, .15), 'blossom', 0)
    L((-1.1, .3, 1.96), (1.1, .3, 1.96), .045, .045, 'wood2', 6)
    chimes(-.55, .22, 1.92, 1.0); chimes(.45, .22, 1.92, .85)
    streamers(1.02, .24, 1.86, 3, .8)  # ribbons blowing +X off the arch
    crate(-.72, -.35); crate(.78, -.4)
    lantern_on_stone(-1.18, -.62, .85); heather(1.2, .66, 0)

def frog_windfall_pool_bench():
    ground(2.7, 1.9)
    B((-.25, .32, .42), (1.45, .48, .09), 'wood2')  # low bench
    B((-.25, .54, .72), (1.45, .08, .3), 'wood')
    for sx in (-1, 1):
        B((-.25+sx*.58, .32, .2), (.1, .4, .36), 'darkwood')
    x, y, z = -.55, .2, .68  # round frog, whisper chain first voice
    S((x, y, z), (.32, .27, .26), 'frog', 0)
    S((x, y-.16, z-.07), (.21, .11, .17), 'cream', 0)
    for sx in (-1, 1):
        S((x+sx*.14, y-.09, z+.24), (.085, .075, .085), 'frog2', 0)
        S((x+sx*.14, y-.16, z+.26), (.042, .03, .042), 'dark', 0)
        S((x+sx*.28, y-.1, z-.18), (.12, .15, .085), 'frog', 0)
    apples(.18, .22, .52, 3, 1.0)  # windfalls gathered on the bench
    puddle(.72, -.5, .42, .27)
    apples(.55, -.62, .16, 2, .9)
    lantern_on_stone(-1.08, -.55, .8); tuft(1.05, .6, .9)

def turtle_harvest_basket_rest():
    ground(2.55, 1.7)
    x, y = -.42, -.15  # turtle resting by the harvest, steady whisper link
    S((x, y, .42), (.5, .42, .34), 'shell', 0)
    S((x, y, .58), (.36, .3, .22), 'shell2', 0)
    B((x-.05, y+.05, .74), (.26, .22, .05), 'moss', (0, 0, .3))
    S((x-.3, y-.48, .38), (.24, .22, .2), 'frog2', 0)
    for sx in (-1, 1):
        S((x-.3+sx*.11, y-.66, .46), (.045, .03, .045), 'dark', 0)
    S((x-.32, y-.32, .15), (.13, .12, .1), 'frog2', 0)
    S((x+.34, y-.32, .15), (.13, .12, .1), 'frog2', 0)
    sprout(x+.08, y, .72, .9)
    C((.62, .3, .3), .4, .3, .52, 'rope', 7)  # harvest basket brimming
    ring((.62, .3, .58), .38, .04, 'wood2', maj=7, mnr=3)
    apples(.62, .3, .66, 5, 1.15)
    L((.8, .5, .05), (.8, .5, 1.35), .035, .03, 'darkwood', 5)
    streamers(.8, .46, 1.3, 2, .42)
    lantern_on_stone(-1.08, -.6, .85); heather(.35, .68, 0)

def owl_wind_vane_perch():
    ground(2.6, 1.9)
    L((-.3, .35, .05), (-.3, .35, 1.72), .055, .045, 'darkwood', 6)
    C((-.3, .35, .16), .3, .24, .28, 'stone2', 6)
    L((-.95, .35, 1.78), (.45, .35, 1.78), .04, .04, 'bark', 6)  # perch bar
    # wind vane arrow above, pointing downwind (+X) with a leaf tail
    L((-.3, .35, 1.78), (-.3, .35, 2.18), .028, .024, 'brass', 5)
    L((-.72, .32, 2.14), (.18, .32, 2.14), .026, .026, 'brass2', 5)
    C((.3, .32, 2.14), .09, .014, .24, 'gold', 5, rot=(0, math.pi/2, 0))
    B((-.82, .32, 2.14), (.2, .03, .26), 'leaf', (0, 0, .15))
    x, y, z = -.3, .27, 2.0  # round owl watching the wind, night-watch link
    # owl sits beside vane post on the bar, slightly forward
    x, y, z = .12, .26, 2.08
    S((x, y, z), (.29, .25, .35), 'bark', 0)
    S((x, y-.15, z-.06), (.19, .11, .25), 'cream', 0)
    for sx in (-1, 1):
        S((x+sx*.12, y-.19, z+.15), (.095, .05, .095), 'cream', 0)
        S((x+sx*.12, y-.24, z+.15), (.042, .03, .042), 'dark', 0)
        C((x+sx*.16, y, z+.4), .065, .012, .19, 'bark', 5, rot=(0, sx*.25, 0))
        S((x+sx*.29, y+.02, z-.02), (.1, .14, .25), 'wood', 0)
    C((x, y-.26, z+.04), .048, .012, .11, 'gold', 5, rot=(math.pi/2, 0, 0))
    streamers(-.3, .28, 1.68, 2, .75)
    crate(.62, -.4)
    lantern_on_stone(-1.0, -.55, .85); heather(.95, .62, 0)

def moss_bell_windbreak_row():
    ground(2.5, 1.85)
    for i, x in enumerate((-.95, 0, .95)):  # windbreak fence posts
        L((x, .42, .05), (x, .42, 1.5), .05, .042, 'darkwood', 6)
        S((x, .38, 1.52), (.15, .12, .13), 'blossom' if i % 2 else 'blossom2', 0)
    for z in (.62, 1.12):
        L((-1.05, .44, z), (1.05, .44, z), .032, .032, 'wood2', 5)
    for i, x in enumerate((-.48, .48)):  # moss bells on the rails (Quiet Chorus)
        L((x, .34, 1.12), (x, .3, .96), .014, .014, 'rope', 4)
        C((x, .28, .74), .24, .1, .44, 'moss' if i % 2 else 'grass', 7)
        ring((x, .28, .55), .22, .04, 'leaf', maj=7, mnr=3)
        S((x, .28, .47), (.06, .06, .08), 'brass2', 0)
    windbent_tree(-.62, -.05, 1.3, 'grass2')  # sapling sheltered behind
    apples(.55, -.5, .16, 3, 1.0)
    lantern_on_stone(1.12, -.55, .85); tuft(-1.15, .6, .9)

def chalk_hand_windbreak_fence():
    ground(2.55, 1.8)
    for i in range(5):  # close fence planks, windbreak against the gusts
        x = -.96 + i * .48
        B((x, .42, .72), (.42, .07, 1.36), 'slate' if i == 2 else 'wood')
        C((x, .42, 1.46), .2, .05, .16, 'wood2', 4, rot=(0, 0, math.pi/4))
    for z in (.45, 1.05):
        B((0, .48, z), (2.3, .05, .09), 'darkwood')
    # one chalk hand pressed on the centre plank (Hollow Hand mark)
    cx, cz = 0, .78
    B((cx, .36, cz), (.3, .05, .36), 'chalk', (0, 0, .1))
    for i, dx in enumerate((-.13, -.045, .045, .13)):
        h = .3 - abs(i-1.5)*.05
        B((cx+dx, .36, cz+.18+h/2), (.06, .05, h), 'chalk', (0, 0, dx*.8))
    B((cx+.21, .36, cz+.02), (.06, .05, .22), 'chalk', (0, 0, -.8))
    streamers(.8, .36, 1.4, 2, .45)
    crate(-.7, -.42); apples(.45, -.5, .16, 2, 1.0)
    lantern_on_stone(1.12, -.58, .85); heather(-1.18, .62, 0)

def ring_of_ears_harvest_gate():
    ground(2.9, 1.9)
    for sx in (-1, 1):
        C((sx*.88, .35, .2), .3, .24, .36, 'stone2', 6)
        L((sx*.88, .35, .36), (sx*.88, .35, 1.8), .055, .045, 'darkwood', 6)
    L((-.95, .35, 1.84), (.95, .35, 1.84), .04, .04, 'wood2', 6)
    ring((0, .3, 1.24), .44, .045, 'wood2', rot=(math.pi/2, 0, 0), maj=9, mnr=3)
    for i in range(8):  # little ears, centre left blank (Court seal mark only)
        a = i * math.tau / 8 + .2
        x, z = .4*math.cos(a), 1.24 + .4*math.sin(a)
        C((x, .22, z), .07, .016, .14, 'cream', 5, rot=(0, -a+math.pi/2, 0))
        C((x, .19, z), .033, .008, .085, 'rose2', 5, rot=(0, -a+math.pi/2, 0))
    apples(-.88, .1, 1.62, 3, .9); apples(.88, .1, 1.62, 3, .9)  # harvest garlands
    streamers(.88, .28, 1.76, 2, .7)
    for x in (-.4, 0, .4):
        C((x, -.3, .13), .28, .24, .07, 'stone3', 6)  # stepping stones through
    lantern_on_stone(-1.12, -.58, .85); heather(1.15, .62, 0)

def rat_windfall_sorting_bench():
    ground(2.8, 1.9)
    B((0, .3, .5), (1.7, .62, .09), 'wood2')  # sorting table, low
    for sx in (-1, 1):
        for sy in (-1, 1):
            B((sx*.72, .3+sy*.22, .24), (.09, .09, .44), 'darkwood')
    # sorted windfall piles: red, gold, green
    for x, c in ((-.55, 'apple'), (-.05, 'gold2'), (.45, 'pear')):
        for dx, dz in ((-.1, 0), (.1, 0), (0, .13)):
            S((x+dx, .22, .62+dz), (.095, .09, .095), c, 0)
    x, y, z = .62, .18, .78  # little rat sorter, whisper chain carrier
    S((x, y, z), (.4, .3, .3), 'slate', 0)
    S((x-.4, y-.04, z+.07), (.24, .21, .21), 'slate', 0)
    C((x-.54, y-.06, z), .07, .014, .2, 'pink', 5, rot=(0, math.pi/2, 0))
    for sx in (-1, 1):
        S((x-.32, y+sx*.12, z+.2), (.085, .04, .085), 'pink', 0)
    S((x-.46, y-.16, z+.11), (.04, .03, .04), 'dark', 0)
    L((x+.2, y+.06, z-.04), (x+.42, y+.2, z-.3), .028, .01, 'pink', 5)
    S((-.85, -.45, .3), (.3, .26, .3), 'canvas', 0)  # sack of unsorted windfalls
    ring((-.85, -.45, .55), .13, .035, 'rope', maj=7, mnr=3)
    lantern_on_stone(1.08, -.55, .8); tuft(-1.1, .62, .9)

def salamander_cider_warmth_stone():
    ground(2.7, 1.9)
    C((-.2, .28, .24), .8, .68, .4, 'stone3', 7)  # sun-warmed flat stone
    C((-.2, .28, .48), .64, .58, .1, 'pale', 7)
    x, y, z = -.25, .14, .66  # salamander basking, warm whisper link
    S((x, y, z), (.5, .23, .16), 'orange', 0)
    S((x-.52, y-.04, z+.02), (.23, .19, .15), 'orange', 0)
    for sx in (-1, 1):
        S((x-.58, y-.19, z+.09), (.038, .03, .038), 'dark', 0)
        S((x-.28, y+sx*.25, z-.09), (.11, .1, .07), 'russet', 0)
        S((x+.3, y+sx*.25, z-.09), (.11, .1, .07), 'russet', 0)
    for dx in (-.24, 0, .24):
        S((x+dx, y, z+.15), (.065, .055, .048), 'gold2', 0)
    L((x+.42, y+.04, z), (x+.9, y+.28, z-.14), .085, .02, 'orange', 6)
    C((.78, -.32, .32), .3, .26, .56, 'wood', 7)  # cider barrel
    ring((.78, -.32, .48), .29, .03, 'brass', maj=7, mnr=3)
    ring((.78, -.32, .18), .28, .03, 'brass', maj=7, mnr=3)
    C((.78, -.32, .66), .11, .085, .14, 'ceramic', 6)  # mug on top
    apples(.35, -.62, .16, 3, 1.0)
    lantern_on_stone(-1.08, -.55, .85); heather(.95, .62, 0)

def fox_streamer_trail_shrine():
    ground(2.7, 1.9)
    for i, (dx, dz, r) in enumerate(((-.62, .18, .34), (-.62, .58, .27), (-.62, .9, .2))):
        C((dx, .4, dz), r, r-.04, .36, 'stone3' if i % 2 else 'stone', 6)
    S((-.62, .4, 1.12), (.14, .12, .11), 'moss', 0)
    B((-.62, .08, .42), (.3, .04, .22), 'cream', (0, 0, .12))  # blank letter left
    L((.18, .5, .05), (.18, .5, 1.62), .04, .034, 'darkwood', 6)  # streamer pole
    streamers(.18, .44, 1.56, 3, .85)
    chimes(.18, .42, 1.18, .8)
    x, y = .62, -.38  # round fox on the trail, whisper chain runner
    S((x, y, .4), (.3, .26, .35), 'fox', 0)
    S((x, y-.16, .34), (.19, .11, .25), 'cream', 0)
    S((x, y-.05, .84), (.26, .24, .24), 'fox', 0)
    C((x, y-.3, .76), .11, .03, .24, 'fox2', 6, rot=(math.pi/2, 0, 0))
    B((x-.02, y-.38, .62), (.3, .03, .2), 'cream', (0, 0, .12))
    for sx in (-1, 1):
        C((x+sx*.15, y-.02, 1.1), .09, .015, .26, 'fox', 5, rot=(0, sx*.18, 0))
        S((x+sx*.1, y-.24, .9), (.04, .03, .04), 'dark', 0)
        S((x+sx*.2, y-.2, .13), (.11, .14, .08), 'fox', 0)
    L((x+.26, y+.12, .28), (x+.55, y-.02, .16), .12, .08, 'fox', 6)
    S((x+.58, y-.05, .16), (.12, .11, .1), 'cream', 0)
    lantern_on_stone(-1.08, -.55, .85); tuft(.05, .68, .9)

def chorling_wind_song_ring():
    ground(2.7, 1.9)
    C((-.25, .32, .3), .48, .4, .52, 'bark', 7)  # broad stump
    C((-.25, .32, .59), .42, .42, .08, 'pale', 7)
    ring((-.25, .28, 1.5), .58, .052, 'gold2', rot=(math.pi/2, 0, 0), maj=8, mnr=3)  # open ring, never caged
    ring((-.25, .28, 1.5), .44, .033, 'brass2', rot=(math.pi/2, 0, 0), maj=8, mnr=3)
    for sx in (-1, 1):
        L((-.25+sx*.36, .32, .6), (-.25+sx*.5, .32, 1.24), .034, .028, 'bark', 5)
        S((-.25+sx*.53, .32, 1.3), (.14, .11, .11), 'blossom', 0)
    S((-.25, .2, 1.1), (.16, .13, .19), 'amber', 0)  # warm song-light resting in ring
    S((-.25, .14, 1.15), (.095, .07, .11), 'amber2', 0)
    B((-.25, .3, .88), (.5, .3, .07), 'cushion2')
    streamers(.32, .24, 1.92, 3, .8)  # ribbons streaming +X from ring top
    chimes(.72, .3, 1.5, .8)
    L((.72, .34, .05), (.72, .34, 1.52), .034, .03, 'darkwood', 5)
    apples(-.85, -.5, .16, 3, 1.0)
    lantern_on_stone(1.05, -.58, .85); heather(-1.05, .6, 0)

def chapter_light_wind_lantern_pole():
    ground(2.9, 1.9)
    windbent_tree(-.78, .42, 1.75, 'goldleaf')  # golden wind-bent tree
    L((.42, .3, .05), (.62, .3, 2.05), .055, .042, 'darkwood', 6)  # pole leaning with wind
    C((.42, .3, .16), .3, .24, .28, 'stone2', 6)
    L((.62, .3, 2.05), (1.02, .26, 2.14), .034, .03, 'wood2', 5)  # arm downwind
    lantern(.98, .2, 1.66, 1.5)  # the chapter light, big and lit
    L((1.0, .26, 2.12), (.99, .24, 2.02), .014, .014, 'rope', 4)
    streamers(.6, .24, 1.92, 2, .7)
    chimes(.3, .22, 1.55, .8)
    crate(-.15, -.48)
    lantern_on_stone(-1.15, -.6, .8); heather(1.18, .64, 0)

PROPS = [('wind_chime_harvest_arch', wind_chime_harvest_arch, 'Wind chime harvest arch: walk-under arch with hanging chime tubes, ribbons streaming downwind (+X) and apple crates at its feet, lit lantern'),
         ('frog_windfall_pool_bench', frog_windfall_pool_bench, 'Frog windfall pool bench: round frog on a low bench with gathered windfall apples beside a puddle, whisper chain first voice, lit lantern'),
         ('turtle_harvest_basket_rest', turtle_harvest_basket_rest, 'Turtle harvest basket rest: turtle resting beside a brimming harvest basket and streamer pole, whisper chain steady link, lit lantern'),
         ('owl_wind_vane_perch', owl_wind_vane_perch, 'Owl wind vane perch: round owl on a perch bar under a brass wind vane pointing downwind, whisper chain night watch, lit lantern'),
         ('moss_bell_windbreak_row', moss_bell_windbreak_row, 'Moss bell windbreak row: blossom-topped windbreak fence with two moss-wrapped quiet bells (Quiet Chorus) sheltering a wind-bent sapling, lit lantern'),
         ('chalk_hand_windbreak_fence', chalk_hand_windbreak_fence, 'Chalk hand windbreak fence: close-plank windbreak fence bearing one chalk hand on the centre plank (Hollow Hand mark), streamers and apple crate, lit lantern'),
         ('ring_of_ears_harvest_gate', ring_of_ears_harvest_gate, 'Ring-of-ears harvest gate: gate posts with a standing seal ring of eight small ears, centre blank (Court of Listeners mark only), harvest garlands, lit lantern'),
         ('rat_windfall_sorting_bench', rat_windfall_sorting_bench, 'Rat windfall sorting bench: little rat sorting windfall apples into red, gold and green piles on a low table, whisper chain carrier, lit lantern'),
         ('salamander_cider_warmth_stone', salamander_cider_warmth_stone, 'Salamander cider warmth stone: orange salamander basking on a sun-warmed stone beside a cider barrel and mug, whisper chain warm link, lit lantern'),
         ('fox_streamer_trail_shrine', fox_streamer_trail_shrine, 'Fox streamer trail shrine: round fox with a blank letter by a stone trail shrine, streamer pole and chimes blowing downwind, whisper chain runner, lit lantern'),
         ('chorling_wind_song_ring', chorling_wind_song_ring, 'Chorling wind song ring: open golden ring on a broad stump with cushion and warm song-light, ribbons streaming downwind (never caged, no door, no bars), lit lantern'),
         ('chapter_light_wind_lantern_pole', chapter_light_wind_lantern_pole, 'Chapter light wind lantern pole: wind-leaning pole carrying a big lit lantern downwind beside a golden wind-bent tree (chapter ends on a light)')]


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
kit, mat = 'orchard_boughs_batch5', 'OrchardBoughsBatch5Vertex'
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
    dict(kit=kit, generator='tools/build_orchard_boughs_batch5.py',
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
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.3, .36, .34, 0)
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
