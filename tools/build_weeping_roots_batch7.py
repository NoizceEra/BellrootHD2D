"""Weeping Roots batch 7 kit (lean): 12 cozy rain-soaked rootside props
complementing weeping_roots_story/batch2/batch3/batch4/batch5/batch6
without duplicating those kinds. Lean batch: average <=750 tris.
Rain-soaked rootside depth: root arch drip chimes, rain mirror
stone circle, moss bell post pair (Quiet Chorus hint, no reveal),
salamander ember rain shelf (whisper chain warm link), root gutter
barrel row, root bridge plank span, dripping fern crowns, hollow
log rain shelter, stepping root discs, lantern root cradle
(chapter ends on a light), open Chorling rain bough perch (never
caged), blank root waymarker. Cozy storybook, never grim, no
species-coded villains. NEVER visual-answer open mysteries: no Bell
maker/crack, no energy source, no XII, no Listener, no wall
builder, no Chorling origins. Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_weeping_roots_batch7.py -- [--sheet /abs/sheet.png]
Writes art/models/weeping_roots_batch7/ (+MANIFEST.json). Pack after build:
GLTFPACK=~/workspace/studio-tools/bin/gltfpack python3 tools/pack_kit_glbs.py art/models/weeping_roots_batch7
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
random.seed(121907)
PAL = dict(wood='8a6a48', wood2='a8845c', darkwood='5f4630', bark='6e5138',
           pale='e8d3a8', cream='fff3d0', amber='ffb84e', amber2='ffe6a8',
           brass='b08a4c', brass2='d9b06a', copper='b87347', copper2='d99a6a',
           grass='3e6e52', grass2='55855e', moss='4a7a52', leaf='5e9448',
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


def drip_chain(x, y, z_top, n=3):
    """Rain chain: thin cord with lean droplet beads ending over a basin."""
    L((x, y, z_top), (x, y, z_top-.62), .012, .012, 'brass2', 4)
    for i in range(n):
        C((x, y, z_top-.16-i*.2), .045, .012, .13, 'puddle2', 5)

def glowcap(x, y, s=1.0, c='teal2'):
    C((x, y, .22*s), .05*s, .04*s, .3*s, 'cream', 5)
    C((x, y, .44*s), .17*s, .05*s, .18*s, c, 6)

PAL.update(chalk='f4f1e6', shell='6e8a52', shell2='8aa868', pink='e8a8a8',
           fox='d97a3e', fox2='f0c9a0')

# ---------------- Weeping Roots batch 7 kit (lean, rain-soaked rootside) ----------------
def root_arch_drip_chimes():
    ground(3.2, 1.9)
    for sx in (-1, 1):  # root posts arching in, walk-under stays open
        C((sx*1.25, .3, .22), .34, .27, .4, 'stone2', 7)
        L((sx*1.25, .3, .4), (sx*1.05, .3, 1.55), .07, .05, 'bark', 6)
        L((sx*1.05, .3, 1.55), (sx*.45, .3, 1.92), .05, .04, 'bark', 6)
        S((sx*1.12, .22, 1.3), (.16, .12, .15), 'moss', 0)
    L((-.5, .3, 1.94), (.5, .3, 1.94), .04, .04, 'wood2', 6)
    for i, x in enumerate((-.62, -.21, .21, .62)):  # brass drip chimes
        L((x, .28, 1.9), (x, .28, 1.68), .012, .012, 'rope', 4)
        C((x, .28, 1.5), .055, .045, .36 - abs(i-1.5)*.05, 'brass2' if i % 2 else 'copper2', 6)
        C((x, .28, 1.24), .04, .01, .13, 'puddle2', 5)  # droplet falling off
    for x in (-.4, 0, .4):
        C((x, -.2, .14), .3, .26, .08, 'stone3', 6)
    lantern_on_stone(-1.35, -.55, .85); tuft(1.4, .62, .9); glowcap(1.35, -.5, .75)

def rain_mirror_stone_circle():
    ground(2.7, 1.9)
    C((0, .15, .16), .78, .72, .1, 'puddle', 8)  # still rain mirror
    C((-.15, .05, .22), .42, .42, .03, 'puddle2', 7)
    ring((.18, .28, .23), .2, .016, 'puddle2', maj=7, mnr=3)
    for i in range(7):  # ring of wet stones
        a = i * math.tau / 7 + .2
        x, y = .95*math.cos(a), .15 + .68*math.sin(a)
        C((x, y, .2), .17, .13, .22, 'stone3' if i % 2 else 'stone', 6)
        if i % 3 == 0:
            S((x, y, .34), (.12, .1, .07), 'moss', 0)
    sprout(-.95, .62, .12, 1.0); sprout(.9, -.45, .12, .9)
    lantern_on_stone(1.08, -.58, .85); tuft(-1.1, -.55, .9)

def moss_bell_post_pair():
    ground(2.7, 1.9)
    for sx in (-1, 1):  # two posts, one moss bell each (Quiet Chorus hint)
        L((sx*.68, .35, .05), (sx*.68, .35, 1.85), .055, .045, 'darkwood', 6)
        C((sx*.68, .35, .16), .24, .19, .24, 'stone2', 6)
        L((sx*.68, .35, 1.85), (sx*.38, .3, 1.85), .035, .035, 'wood2', 5)
        L((sx*.42, .3, 1.85), (sx*.42, .3, 1.62), .013, .013, 'rope', 4)
        C((sx*.42, .28, 1.36), .25, .1, .46, 'moss' if sx < 0 else 'grass', 7)
        ring((sx*.42, .28, 1.16), .23, .04, 'leaf', maj=7, mnr=3)
        S((sx*.42, .28, 1.08), (.06, .06, .08), 'brass2', 0)
        S((sx*.68, .28, 1.55), (.14, .11, .13), 'moss', 0)
    bunting((-.68, .3, 1.8), (.68, .3, 1.8), 4)
    drip_chain(0, .25, 1.62, 3)
    C((0, .25, .18), .26, .2, .16, 'ceramic', 6)  # shared drip basin
    lantern_on_stone(-1.05, -.55, .85); tuft(1.08, .62, .9)

def salamander_ember_rain_shelf():
    ground(2.7, 1.9)
    B((0, .3, .3), (1.9, .8, .34), 'stone2')  # low stone shelf
    B((0, .26, .52), (1.65, .68, .12), 'stone3')
    for x in (-.6, -.2, .2, .6):  # warm ember stones along the front edge
        S((x, -.14, .34), (.11, .09, .09), 'amber' if x < 0 else 'orange', 0)
    x, y, z = -.08, .22, .72  # salamander warming itself in the rain
    S((x, y, z), (.5, .23, .16), 'russet', 0)
    S((x+.52, y-.04, z+.03), (.23, .19, .15), 'russet', 0)
    for sx in (-1, 1):
        S((x+.6, y-.18, z+.1), (.04, .03, .04), 'dark', 0)
        S((x-.28, y+sx*.25, z-.09), (.11, .1, .07), 'orange', 0)
        S((x+.3, y+sx*.25, z-.09), (.11, .1, .07), 'orange', 0)
    for dx in (-.22, .02, .26):
        S((x+dx, y, z+.15), (.06, .05, .045), 'gold2', 0)
    L((x-.44, y+.04, z), (x-.92, y+.26, z-.14), .085, .018, 'russet', 6)
    for sx in (-1, 1):  # fern shade over the shelf
        L((sx*.85, .55, .5), (sx*.5, .4, 1.05), .025, .008, 'leaf', 4)
    puddle(.72, -.62, .34, .22)
    lantern_on_stone(-1.08, -.55, .85); glowcap(1.02, .55, .8, 'violet')

def root_gutter_barrel_row():
    ground(2.8, 1.9)
    for sx in (-1, 1):
        L((sx*1.0, .5, .05), (sx*1.0, .5, 1.6), .05, .042, 'bark', 6)
    L((-1.1, .5, 1.62), (1.1, .5, 1.5), .09, .07, 'darkwood', 6)  # hollow root gutter
    S((-.9, .42, 1.66), (.18, .13, .1), 'moss', 0)
    for i, x in enumerate((-.68, 0, .68)):  # three rain barrels under the gutter
        C((x, .05, .42), .3, .34, .78, 'wood' if i % 2 else 'wood2', 7)
        ring((x, .05, .68), .325, .03, 'brass', maj=7, mnr=3)
        ring((x, .05, .24), .315, .03, 'brass', maj=7, mnr=3)
        C((x, .05, .83), .28, .28, .04, 'puddle', 7)
        drip_chain(x, .32, 1.5, 2)
    B((1.02, -.42, .28), (.42, .36, .5), 'wood')  # crate of blank labels
    B((1.02, -.46, .56), (.32, .26, .05), 'cream', (0, 0, .15))
    lantern_on_stone(-1.12, -.55, .85); tuft(1.15, .62, .9)

def root_bridge_plank_span():
    ground(2.9, 1.9)
    C((0, .1, .13), 1.15, 1.15, .05, 'puddle', 8)  # rain pool under the span
    for sx in (-1, 1):  # root rails
        L((sx*1.2, .48, .3), (sx*1.2, -.35, .3), .05, .05, 'bark', 6)
        L((sx*1.2, .48, .78), (sx*1.2, -.35, .78), .035, .035, 'wood2', 5)
        for y in (.42, -.3):
            L((sx*1.2, y, .1), (sx*1.2, y, .82), .04, .035, 'darkwood', 5)
            S((sx*1.2, y, .9), (.11, .1, .1), 'moss', 0)
    for i in range(5):  # planks across
        y = .42 - i * .2
        B((0, y, .34 + .07*math.sin(i*1.2)), (2.2, .12, .07), 'wood2' if i % 2 else 'wood', (0, 0, .02*(i-2)))
    lantern_on_stone(-1.25, -.62, .85); tuft(1.3, .62, .9); glowcap(1.25, -.55, .75)

def dripping_fern_crown_cluster():
    ground(2.7, 1.9)
    for cx, cy, s in ((-.62, .3, 1.0), (.25, .45, 1.2), (.85, -.15, .85)):
        C((cx, cy, .3*s), .2*s, .15*s, .5*s, 'bark', 6)  # fern trunklet
        for i in range(4):  # frond crown
            a = i * math.tau / 4 + cx + .4
            tip = (cx + .62*s*math.cos(a), cy + .46*s*math.sin(a), (.92 - .22*abs(math.sin(a)))*s)
            L((cx, cy, .58*s), tip, .028*s, .008*s, 'leaf' if i % 2 else 'grass2', 4)
            S(tip, (.2*s, .13*s, .07*s), 'leaf', 0)
            C((tip[0], tip[1], tip[2]-.16*s), .035, .008, .12, 'puddle2', 5)  # drip off frond
    puddle(-.55, -.6, .38, .24)
    lantern_on_stone(1.08, -.58, .85); glowcap(-1.05, .55, .85)

def hollow_log_rain_shelter():
    ground(2.9, 1.9)
    L((-.95, .35, .62), (.95, .35, .62), .58, .52, 'bark', 8)  # great hollow log
    C((-.98, .35, .62), .55, .55, .07, 'pale', 8, rot=(0, math.pi/2, 0))
    C((.98, .35, .62), .49, .49, .07, 'pale', 8, rot=(0, math.pi/2, 0))
    C((0, -.18, .55), .4, .4, .3, 'darkwood', 8, rot=(math.pi/2, 0, 0))  # shelter mouth
    B((0, -.3, .3), (.62, .34, .12), 'cushion')  # dry cushion inside the mouth
    B((.18, -.32, .42), (.3, .24, .1), 'cushion2', (0, 0, .2))
    for x in (-.55, .15, .7):
        S((x, .22, 1.14), (.32, .2, .13), 'moss', 0)
    for z in (.32, .92):  # bark ridges so the log reads round from the front
        L((-.9, -.16, z), (.9, -.16, z), .035, .035, 'darkwood', 5)
    for i in range(3):
        a = -.5 + i*.5
        L((-.7, .55, 1.05), (-.7+math.sin(a)*.7, .4, 1.5-abs(a)*.2), .024, .008, 'leaf', 4)
    drip_chain(.82, -.05, 1.05, 3)
    C((.82, -.05, .16), .2, .15, .12, 'ceramic', 6)
    lantern_on_stone(-1.15, -.55, .85); tuft(1.2, .62, .9)

def stepping_root_disc_path():
    ground(2.8, 1.9)
    for i in range(5):  # root discs stepping through the wet
        x, y = -1.0 + i*.5, .45 - i*.24
        C((x, y, .17 + .02*i), .3, .26, .14, 'bark', 7)
        C((x, y, .26 + .02*i), .24, .24, .05, 'pale', 7)
        if i % 2 == 0:
            S((x+.14, y-.1, .3 + .02*i), (.11, .09, .06), 'moss', 0)
    puddle(-.75, -.55, .36, .22); puddle(.55, .55, .34, .22)
    glowcap(-1.15, .6, .85); glowcap(1.15, -.5, .8, 'violet')
    lantern_on_stone(1.12, .55, .85); tuft(-1.15, -.5, .9)

def lantern_root_cradle():
    ground(2.6, 1.9)
    C((0, .3, .26), .48, .4, .44, 'bark', 7)  # root stump base
    C((0, .3, .5), .42, .42, .07, 'pale', 7)
    for sx in (-1, 1):  # cradle arms curving up around the light
        L((sx*.34, .3, .5), (sx*.5, .26, 1.05), .045, .035, 'bark', 5)
        L((sx*.5, .26, 1.05), (sx*.3, .24, 1.48), .035, .025, 'bark', 5)
        S((sx*.5, .2, 1.12), (.13, .1, .11), 'leaf', 0)
    lantern(0, .22, 1.02, 1.45)  # the cradled chapter light
    ring((0, .24, 1.52), .3, .03, 'wood2', rot=(math.pi/2, 0, 0), maj=7, mnr=3)
    drip_chain(-.62, .1, 1.2, 3)
    C((-.62, .1, .16), .19, .14, .12, 'ceramic', 6)
    lantern_on_stone(1.0, -.55, .85); tuft(-1.05, .6, .9); glowcap(.95, .55, .75)

def chorling_rain_bough_perch():
    ground(2.6, 1.9)
    L((-.55, .4, .05), (-.3, .38, 1.5), .07, .05, 'bark', 6)  # leaning bough
    L((-.3, .38, 1.5), (.75, .34, 1.72), .045, .03, 'bark', 6)  # open perch bough, never caged
    L((.1, .36, 1.62), (.35, .3, 1.95), .03, .018, 'bark', 5)
    for x, z in ((-.3, 1.62), (.35, 2.0), (.78, 1.8)):
        S((x, .3, z), (.17, .13, .13), 'leaf', 0)
    B((.28, .3, 1.68), (.56, .34, .08), 'cushion2')  # perch cushion, open on every side
    S((.28, .22, 1.92), (.15, .12, .18), 'amber', 0)  # warm song-light resting by it
    S((.28, .16, 1.97), (.09, .06, .11), 'amber2', 0)
    for x in (-.05, .62):  # droplet beads along the bough
        C((x, .3, 1.42), .04, .01, .14, 'puddle2', 5)
    C((-.55, .4, .18), .3, .24, .28, 'stone2', 6)
    lantern_on_stone(-1.0, -.55, .85); glowcap(.95, .55, .85); puddle(.45, -.62, .34, .22)

def blank_root_waymarker():
    ground(2.6, 1.9)
    L((0, .35, .05), (.06, .35, 1.7), .07, .05, 'bark', 6)  # root post
    B((0, .22, 1.32), (.95, .07, .42), 'wood2', (0, 0, .04))  # blank board, nothing written
    B((0, .2, .92), (.78, .07, .34), 'wood', (0, 0, -.05))  # second blank board
    S((.06, .3, 1.78), (.16, .13, .12), 'moss', 0)
    for sx in (-1, 1):
        C((sx*.42, .3, .18), .22, .17, .26, 'stone3', 6)
        heather(sx*.85, .55, 2)
    drip_chain(.48, .18, 1.28, 3)
    lantern_on_stone(-.95, -.55, .9); tuft(.95, -.5, .9); puddle(-.35, -.66, .32, .2)

PROPS = [('root_arch_drip_chimes', root_arch_drip_chimes, 'Root arch drip chimes: walk-under root arch hung with four brass rain chimes and falling droplets over stepping stones, lit lantern'),
         ('rain_mirror_stone_circle', rain_mirror_stone_circle, 'Rain mirror stone circle: still puddle mirror ringed by seven wet mossy stones with rain rings, lit lantern'),
         ('moss_bell_post_pair', moss_bell_post_pair, 'Moss bell post pair: two posts each holding a moss-wrapped quiet bell over a shared drip basin (Quiet Chorus hint, no reveal), lit lantern'),
         ('salamander_ember_rain_shelf', salamander_ember_rain_shelf, 'Salamander ember rain shelf: russet salamander warming on a stone shelf lined with ember stones under fern shade, whisper chain warm link, lit lantern'),
         ('root_gutter_barrel_row', root_gutter_barrel_row, 'Root gutter barrel row: three rain barrels filling under a hollow root gutter with drip chains and a crate of blank labels, lit lantern'),
         ('root_bridge_plank_span', root_bridge_plank_span, 'Root bridge plank span: plank span with root rails crossing a rain pool, moss on the posts, lit lantern'),
         ('dripping_fern_crown_cluster', dripping_fern_crown_cluster, 'Dripping fern crown cluster: three fern crowns shedding droplets over a puddle, lit lantern'),
         ('hollow_log_rain_shelter', hollow_log_rain_shelter, 'Hollow log rain shelter: great mossy hollow log with a dry cushion in its mouth and a rain chain dripping into a basin, lit lantern'),
         ('stepping_root_disc_path', stepping_root_disc_path, 'Stepping root disc path: five pale root discs stepping between puddles and glowcaps, lit lantern'),
         ('lantern_root_cradle', lantern_root_cradle, 'Lantern root cradle: root arms cradling a big lit lantern over a stump with a drip basin (chapter ends on a light), lit lantern'),
         ('chorling_rain_bough_perch', chorling_rain_bough_perch, 'Chorling rain bough perch: open leaning bough perch with cushion and warm song-light, droplet beads (never caged, no door, no bars), lit lantern'),
         ('blank_root_waymarker', blank_root_waymarker, 'Blank root waymarker: root post with two blank boards, moss cap and rain chain, nothing written, lit lantern')]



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
kit, mat = 'weeping_roots_batch7', 'WeepingRootsBatch7Vertex'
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
    dict(kit=kit, generator='tools/build_weeping_roots_batch7.py',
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
