"""Weeping Roots batch 5 kit (lean): 12 cozy rain-root props
complementing weeping_roots_story/batch2/batch3/batch4 without
duplicating those kinds. Lean batch: average <=800 tris, packed
average <=40 KB, pulling kit averages down (ratchet: draw calls /
kit size weakest). Cozy storybook, never grim, every chapter ends
on a light: a chapter-light rain lantern tree and lit lanterns
throughout; chain of whispers frog rain steps, owl roost post,
turtle shelter bench, fox fern nook; Quiet Chorus moss-bell rain
chain frame; Hollow Hand chalk-hand rain shelter; Court of
Listeners ring-of-ears rain shrine; open Chorling dew ring stand
(never caged, no door, no bars). NEVER visual-answer open
mysteries: no Bell maker/crack, no energy source, no XII, no
Listener, no wall builder, no Chorling origins. No species-coded
villains. Blank books/letters, nothing written.
Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_weeping_roots_batch5.py -- [--sheet /abs/sheet.png]
Writes art/models/weeping_roots_batch5/ (+MANIFEST.json). Pack after build:
GLTFPACK=~/workspace/studio-tools/bin/gltfpack python3 tools/pack_kit_glbs.py art/models/weeping_roots_batch5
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
           wetbark='4e3b2c', pale='e8d3a8', cream='fff3d0', amber='ffb84e',
           amber2='ffe6a8', brass='b08a4c', brass2='d9b06a', copper='b87347',
           grass='5e8a4a', grass2='86b25e', moss='4a7a52', moss2='6fae6a',
           leaf='5e9448', fern='3e8a5e', gold='d9b84e', gold2='e8d078',
           sky='6ab4d9', sky2='c4e2ee', puddle='5ea8c9', puddle2='a8d4ec',
           stone='9a948a', stone2='7d7a72', stone3='b8b2a4', slate='5e6e7e',
           slate2='7e92a4', rope='c8a878', heather='9a6ab0', heather2='c09ad0',
           rose='d98a7a', rose2='eab09a', cushion='b85e6a', cushion2='e3c46a',
           teal='2e7a7a', teal2='3e9a94', dark='3a322a', russet='c96a3a',
           ceramic='7ab0c9', plum='7a4a7e', cloud='eef2f4', cloud2='c9d4dc',
           orange='e08a3e', canvas='e8dcc0', canvas2='d9c8a0', soil='5a4632',
           violet='8a6ac9', glow='7affd8', chalk='f4f6f0',
           turtle='5e8a5e', turtle2='a8c98a', shell='7a6a4a', shell2='9a8a5e',
           rat='9a8a7a', rat2='e8d8c8', pink='e8a8b8',
           sala='e08a4e', sala2='f2c46a', berry='7a4a8e', berry2='a86ab8', frog='6ab04e', frog2='c4e2a8',
           owl='8a6a52', owl2='e8d8b8', fox='d97a3e', fox2='fff0dc')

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
def ground(w=2.7, d=2.0):
    for z, r, cc, h in ((.05, w/2, 'teal', .1), (.115, w/2-.32, 'moss', .05)):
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

def puddle(x, y, rx=.42, ry=.3):
    o = C((x, y, .145), rx, rx, .03, 'puddle', 6)
    o.scale = (1, ry/rx, 1)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    ring((x-.08, y, .165), .13, .014, 'puddle2', maj=6, mnr=3)

def mushroom(x, y, s=1.0, cap='violet'):
    C((x, y, .1+.16*s), .09*s, .07*s, .32*s, 'cream', 6)
    C((x, y, .1+.4*s), .24*s, .08*s, .2*s, cap, 6)
    B((x+.07*s, y-.08*s, .1+.46*s), (.09*s, .07*s, .06*s), 'glow', (0, 0, .5))

def fern(x, y, s=1.0):
    for a in (-.7, 0, .7):
        L((x, y, .1), (x+.34*s*math.sin(a), y-.08*s, .1+.5*s), .035*s, .01*s, 'fern', 4)
        B((x+.38*s*math.sin(a), y-.09*s, .14+.5*s), (.26*s, .1*s, .12*s), 'leaf', (0, 0, a))

def root_post(x, y, h, lean=0.0):
    L((x, y, .05), (x+lean, y, h), .075, .05, 'wetbark', 6)
    C((x, y, .14), .3, .23, .24, 'stone2', 6)
    B((x+lean, y, h+.06), (.36, .28, .24), 'moss', (0, 0, .4))

def moss_bell(x, y, z, s=1.0):
    """Quiet Chorus moss bell hanging still; z is bell centre."""
    C((x, y, z), .2*s, .09*s, .38*s, 'brass', 6)
    B((x-.06*s, y+.05*s, z+.14*s), (.26*s, .14*s, .2*s), 'moss', (0, 0, .4))
    B((x+.16*s, y-.04*s, z-.08*s), (.14*s, .11*s, .15*s), 'moss2', (0, 0, -.3))
    B((x, y, z-.24*s), (.1*s, .1*s, .12*s), 'moss', (0, 0, .5))

def berries(x, y, z, s=1.0):
    for dx, dy, c in ((-.1, 0, 'berry'), (.1, .05, 'berry2'), (0, -.1, 'berry')):
        B((x+dx*s, y+dy*s, z), (.15*s, .14*s, .14*s), c, (0, 0, .6))
    B((x, y+.06*s, z+.07*s), (.18*s, .08*s, .06*s), 'leaf', (0, 0, .4))

# ---------------- Weeping Roots batch 5 kit (lean) ----------------
def frog_whisper_rain_steps():
    ground(2.8, 2.0)
    for i, (dx, z) in enumerate(((-.75, .22), (-.25, .42), (.28, .62))):  # wet stone steps
        C((dx, .3, z), .42, .36, .24, 'stone2' if i % 2 else 'stone3', 6)
        B((dx, .05, z+.1), (.4, .3, .1), 'moss', (0, 0, .4))
    # friendly frog at the top step, first link in the chain
    x, y, z = .28, .18, .78
    S((x, y, z+.18), (.34, .28, .26), 'frog', 0)
    S((x, y-.16, z+.1), (.24, .14, .18), 'frog2', 0)
    for sx in (-1, 1):
        S((x+sx*.16, y-.14, z+.44), (.11, .1, .11), 'frog', 0)
        B((x+sx*.16, y-.22, z+.46), (.07, .05, .07), 'dark', (0, 0, .5))
        B((x+sx*.36, y-.05, z-.02), (.3, .2, .14), 'frog', (0, 0, sx*.5))
        B((x+sx*.2, y-.3, z-.04), (.18, .22, .1), 'frog2', (0, 0, .3))
    B((x, y-.3, z+.16), (.2, .05, .07), 'pink', (0, 0, .2))
    puddle(-.55, -.55, .5, .34)
    for dx, dy in ((-.8, -.5), (-.35, -.68)):  # lily pads
        o = C((dx, dy, .17), .17, .17, .03, 'leaf', 6)
        B((dx+.05, dy-.04, .22), (.1, .09, .08), 'rose2', (0, 0, .5))
    mushroom(1.05, .55, .9, 'teal2'); fern(-1.1, .55, .9)
    lantern_on_stone(1.05, -.6, .85)

def owl_whisper_roost_post():
    ground(2.7, 2.0)
    root_post(0, .3, 1.5, .05)
    L((-.62, .3, 1.48), (.62, .3, 1.48), .04, .04, 'wetbark', 5)  # roost bar
    B((0, .3, 1.62), (.5, .34, .2), 'moss', (0, 0, .3))
    # round owl listening on the bar, chain of whispers
    x, y, z = -.18, .22, 1.52
    S((x, y, z+.3), (.3, .26, .36), 'owl', 0)
    S((x, y-.16, z+.24), (.21, .12, .26), 'owl2', 0)
    S((x, y-.1, z+.68), (.26, .22, .24), 'owl', 0)
    for sx in (-1, 1):
        C((x+sx*.18, y-.04, z+.94), .09, .02, .2, 'owl', 5, rot=(0, sx*.35, 0))  # ear tufts
        S((x+sx*.11, y-.28, z+.72), (.1, .06, .1), 'cream', 0)
        B((x+sx*.11, y-.33, z+.72), (.06, .04, .06), 'dark', (0, 0, .5))
        B((x+sx*.3, y-.02, z+.34), (.14, .24, .4), 'darkwood', (0, 0, sx*.2))  # folded wings
        B((x+sx*.12, y-.14, z-.02), (.16, .2, .08), 'gold', (0, 0, .3))
    C((x, y-.32, z+.6), .06, .015, .12, 'gold', 5, rot=(math.pi/2.2, 0, 0))
    C((.5, .18, 1.18), .09, .09, .34, 'ceramic', 6)           # blank letter tube
    B((.5, .18, 1.38), (.13, .12, .07), 'cushion', (0, 0, .4))
    L((.62, .3, 1.48), (.5, .2, 1.36), .014, .014, 'rope', 4)
    lantern(.62, .1, 1.06, .75)
    mushroom(-1.0, -.55, .9, 'violet'); fern(1.05, .55, .9); puddle(-.45, -.62, .34, .24)

def moss_bell_rain_chain_frame():
    ground(3.0, 2.0)
    for sx in (-1, 1):  # frame feet, walk-through stays open
        root_post(sx*1.12, .3, 1.85, -sx*.1)
        fern(sx*1.22, -.5, .8)
    L((-1.14, .3, 1.88), (1.14, .3, 1.88), .04, .04, 'wetbark', 5)
    B((0, .3, 2.0), (.7, .4, .26), 'moss', (0, 0, .2))
    for dx in (-.62, .62):  # Quiet Chorus moss bells, hanging still
        L((dx, .3, 1.86), (dx, .28, 1.66), .015, .015, 'rope', 4)
        moss_bell(dx, .28, 1.42, .95)
    for i in range(5):  # rain chain of little cups between the bells
        z = 1.78 - i*.27
        L((0, .28, z+.14), (0, .28, z), .012, .012, 'rope', 4)
        C((0, .28, z-.05), .11, .05, .12, 'copper' if i % 2 else 'brass', 6)
    C((0, -.02, .2), .62, .52, .24, 'stone2', 7)              # drip basin below
    o = C((0, -.02, .31), .5, .5, .05, 'puddle', 7)
    o.scale = (1, .72, 1); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    ring((-.12, -.06, .35), .14, .015, 'puddle2', maj=6, mnr=3)
    berries(-.85, -.58, .2, .9)
    lantern_on_stone(1.12, -.6, .8); mushroom(-1.18, .6, .8, 'teal2')

def chalk_hand_rain_shelter():
    ground(2.9, 2.0)
    for sx in (-1, 1):
        root_post(sx*.98, .45, 1.7, -sx*.05)
    B((0, .32, 1.86), (2.3, .85, .07), 'fern', (math.radians(-14), 0, 0))  # leaf lean-to roof
    B((0, .3, 1.9), (1.8, .6, .05), 'leaf', (math.radians(-14), 0, 0))
    B((-.32, .42, 1.05), (1.25, .08, 1.05), 'slate')          # Hollow Hand chalk slate
    B((-.32, .37, 1.05), (1.1, .04, .9), 'slate2')
    hx, hz = -.32, 1.02  # one chalk handprint, a clue only
    B((hx, .33, hz), (.32, .035, .36), 'chalk')
    for f, dx in enumerate((-.14, -.05, .04, .14)):
        B((hx+dx, .33, hz+.32), (.06, .035, .28), 'chalk', (0, math.radians((f-1.5)*9), 0))
    B((hx-.22, .33, hz+.02), (.06, .035, .22), 'chalk', (0, math.radians(38), 0))
    B((.72, .05, .48), (.78, .5, .09), 'wood2')               # dry bench under the roof
    for sx in (-1, 1):
        B((.72+sx*.3, .05, .24), (.09, .42, .42), 'darkwood')
    B((.72, .02, .57), (.55, .4, .08), 'cushion2')
    lantern(.98, .12, 1.5, .8)
    mushroom(-1.15, -.55, .9, 'orange'); puddle(-.3, -.65, .4, .26); fern(1.18, .6, .85)

def ring_of_ears_rain_shrine():
    ground(2.7, 2.0)
    C((0, .38, .42), .55, .65, .78, 'stone2', 7)              # shrine stone
    B((0, .3, .86), (.85, .5, .14), 'stone3', (0, 0, .1))
    B((-.2, .18, .98), (.4, .3, .18), 'moss', (0, 0, .4))
    ring((0, .3, 1.52), .42, .045, 'brass', rot=(math.pi/2, 0, 0), maj=8, mnr=3)
    for i in range(8):  # Court of Listeners ring of small ears, a seal only
        a = i * math.tau / 8
        ex, ez = .42*math.cos(a), 1.52 + .42*math.sin(a)
        C((ex, .23, ez), .115, .115, .07, 'rose2', 5, rot=(math.pi/2, 0, a))
        C((ex, .18, ez), .06, .06, .05, 'pink', 5, rot=(math.pi/2, 0, a))
    S((0, .24, 1.52), (.15, .08, .15), 'amber', 0)            # warm centre, nothing answered
    S((0, .18, 1.56), (.085, .06, .085), 'amber2', 0)
    L((0, .3, 1.06), (0, .3, .92), .03, .03, 'wetbark', 5)
    C((0, -.48, .2), .52, .44, .24, 'stone2', 7)              # rain basin in front
    o = C((0, -.48, .31), .42, .42, .05, 'puddle', 7)
    o.scale = (1, .75, 1); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    ring((.1, -.52, .35), .12, .015, 'puddle2', maj=6, mnr=3)
    berries(-.88, -.5, .2, .9); berries(.88, -.5, .2, .9)
    lantern_on_stone(-1.05, .5, .85); mushroom(1.08, .55, .85, 'violet')

def chorling_dew_ring_stand():
    ground(2.7, 2.0)
    root_post(-.55, .35, 1.45, .08)                           # open stand, never caged
    root_post(.55, .35, 1.45, -.08)
    ring((0, .3, 1.68), .46, .04, 'wood2', rot=(math.pi/2, 0, 0), maj=8, mnr=3)  # open ring, no bars/door
    for sx in (-1, 1):
        L((sx*.55, .35, 1.42), (sx*.4, .3, 1.6), .015, .015, 'rope', 4)
        B((sx*.48, .3, 1.82), (.3, .22, .2), 'moss2' if sx < 0 else 'moss', (0, 0, sx*.4))
    for dx, dz in ((-.3, 1.98), (0, 2.08), (.3, 1.98)):       # dew drops on the ring
        B((dx, .24, dz), (.09, .08, .13), 'puddle2', (0, 0, .6))
    S((-.08, .16, 1.6), (.16, .13, .18), 'amber', 0)          # warm song-light resting
    S((-.08, .09, 1.64), (.09, .07, .1), 'amber2', 0)
    B((0, -.45, .26), (1.05, .52, .1), 'stone3')              # resting cushion stone
    B((-.26, -.47, .35), (.44, .38, .08), 'cushion')
    B((.28, -.47, .35), (.44, .38, .08), 'teal2')
    C((.95, -.5, .22), .26, .2, .3, 'ceramic', 6)             # dew bowl offered
    B((.95, -.5, .4), (.3, .26, .07), 'puddle2', (0, 0, .4))
    mushroom(-1.08, .55, .9, 'heather'); fern(1.12, .55, .9)
    lantern_on_stone(-1.05, -.6, .85)

def chapter_light_rain_lantern_tree():
    ground(2.8, 2.0)
    C((0, .3, .18), .44, .36, .3, 'stone2', 6)
    L((0, .3, .25), (.08, .3, 1.7), .07, .05, 'wetbark', 6)   # root trunk
    L((.05, .3, 1.35), (-.72, .28, 1.95), .04, .025, 'wetbark', 5)
    L((.08, .3, 1.55), (.78, .28, 2.05), .04, .025, 'wetbark', 5)
    B((-.55, .28, 2.02), (.62, .44, .3), 'moss', (0, 0, .3))
    B((.6, .28, 2.14), (.66, .46, .32), 'moss2', (0, 0, -.25))
    B((0, .3, 2.22), (.6, .42, .3), 'fern', (0, 0, .15))
    lantern(0, .08, 1.78, 1.25)                               # chapter-ends-on-light lantern
    lantern(-.72, .14, 1.6, .75); lantern(.78, .14, 1.7, .75)
    for i in range(4):  # rain chain cups down the trunk
        z = 1.3 - i*.26
        C((.42, .18, z), .1, .05, .11, 'copper' if i % 2 else 'brass', 6)
    mushroom(-.85, -.5, .95, 'violet'); mushroom(.88, -.5, .85, 'teal2')
    berries(-.35, -.65, .2, .9); puddle(.45, -.62, .34, .24)

def turtle_rain_shelter_bench():
    ground(2.9, 2.0)
    B((0, .02, .5), (1.7, .6, .1), 'wood2')                   # bench seat
    for sx in (-1, 1):
        B((sx*.7, .02, .25), (.12, .48, .46), 'darkwood')
        root_post(sx*.92, .45, 1.35, -sx*.08)
    S((0, .42, 1.52), (.95, .42, .34), 'shell', 0)            # turtle-shell canopy
    S((0, .4, 1.66), (.78, .34, .26), 'shell2', 0)
    for dx in (-.45, 0, .45):
        B((dx, .3, 1.78), (.34, .26, .14), 'moss', (0, 0, .4))
    B((-.42, -.02, .6), (.55, .44, .09), 'cushion')
    B((.42, -.02, .6), (.55, .44, .09), 'teal2')
    # small turtle neighbour resting beside the bench
    x, y = 1.02, -.48
    S((x, y, .3), (.34, .28, .22), 'turtle', 0)
    S((x, y+.02, .42), (.28, .22, .2), 'shell', 0)
    S((x-.05, y-.34, .34), (.16, .14, .15), 'turtle2', 0)
    B((x-.14, y-.46, .4), (.06, .04, .06), 'dark', (0, 0, .5))
    B((x+.04, y-.46, .4), (.06, .04, .06), 'dark', (0, 0, .5))
    for dx, dy in ((-.28, -.2), (.26, -.2)):
        B((x+dx, y+dy, .14), (.2, .18, .14), 'turtle', (0, 0, .3))
    C((-.05, -.28, .66), .09, .07, .13, 'ceramic', 6)         # waiting mug
    lantern_on_stone(-1.12, -.6, .85); fern(-1.15, .6, .9); puddle(.35, -.7, .32, .2)

def fox_whisper_fern_nook():
    ground(2.8, 2.0)
    for dx, dy, s in ((-.85, .5, 1.1), (0, .62, 1.25), (.85, .5, 1.1), (-1.1, -.1, .9), (1.12, -.1, .9)):
        fern(dx, dy, s)
    B((0, .42, .5), (1.1, .5, .34), 'moss', (0, 0, .15))      # fern nook mound
    # fox curled up listening, last link in the chain
    x, y = -.1, -.12
    S((x, y, .36), (.46, .36, .3), 'fox', 0)
    S((x+.42, y-.18, .44), (.24, .2, .22), 'fox', 0)
    C((x+.58, y-.34, .4), .1, .03, .22, 'fox2', 5, rot=(math.pi/2.3, 0, -.3))
    S((x+.66, y-.44, .36), (.04, .035, .04), 'dark', 0)
    for sx in (-1, 1):
        C((x+.42+sx*.14, y-.1, .72), .1, .02, .26, 'fox', 5, rot=(0, sx*.3, 0))
        B((x+.42+sx*.14, y-.16, .66), (.07, .04, .12), 'dark', (0, 0, .4))
        B((x+.34+sx*.12, y-.36, .52), (.06, .04, .06), 'dark', (0, 0, .5))
    L((x-.42, y+.1, .3), (x-.75, y-.3, .24), .11, .06, 'fox', 5)  # bushy tail
    B((x-.78, y-.34, .24), (.2, .18, .16), 'fox2', (0, 0, .5))
    for dx in (-.25, .1):
        B((x+dx, y-.38, .18), (.24, .18, .13), 'fox', (0, 0, .3))
    berries(.78, -.58, .2, .95)
    mushroom(-1.05, -.6, .85, 'orange')
    lantern_on_stone(1.08, -.62, .85)

def rain_chain_drip_basin():
    ground(2.8, 2.0)
    root_post(-.95, .4, 1.9, .14)                             # bent root spout post
    L((-.82, .4, 1.88), (.15, .3, 2.02), .04, .03, 'wetbark', 5)
    B((-.7, .38, 1.98), (.5, .36, .26), 'moss', (0, 0, .3))
    for i in range(6):  # chain of rain cups pouring to the basin
        z = 1.86 - i*.24
        L((.15, .3, z+.12), (.15, .3, z), .012, .012, 'rope', 4)
        C((.15, .3, z-.05), .13 - i*.008, .06, .13, 'copper' if i % 2 else 'brass', 6)
        B((.15, .24, z+.03), (.12, .1, .05), 'puddle2', (0, 0, .4))
    C((.15, .05, .22), .78, .66, .3, 'stone2', 7)             # drip basin
    o = C((.15, .05, .36), .64, .64, .06, 'puddle', 7)
    o.scale = (1, .74, 1); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    ring((.15, .02, .41), .2, .016, 'puddle2', maj=6, mnr=3)
    ring((.15, .02, .41), .11, .014, 'sky2', maj=6, mnr=3)
    for a in (.5, 2.4, 4.2, 5.6):
        B((.15+.8*math.cos(a), .05+.62*math.sin(a), .3), (.3, .24, .2), 'moss', (0, 0, a))
    mushroom(1.08, .55, .9, 'teal2'); fern(-1.15, -.55, .9)
    lantern_on_stone(1.05, -.6, .85)

def root_tea_rain_cart():
    ground(2.9, 2.0)
    B((0, .05, .72), (1.7, .7, .09), 'wood2')                 # cart bed
    B((0, -.34, .6), (1.7, .07, .34), 'darkwood')
    for sx in (-1, 1):
        ring((sx*.62, -.42, .34), .3, .05, 'darkwood', rot=(0, math.pi/2, 0), maj=7, mnr=3)  # wheels
        B((sx*.62, -.42, .34), (.09, .09, .09), 'brass', (0, 0, .5))
        root_post(sx*.88, .42, 1.6, -sx*.05)
        L((sx*.8, -.2, .66), (sx*1.05, -.55, .3), .03, .025, 'wood', 5)  # handles
    B((0, .34, 1.72), (2.0, .72, .07), 'teal', (math.radians(-13), 0, 0))  # rain awning
    B((0, .32, 1.76), (1.6, .5, .05), 'teal2', (math.radians(-13), 0, 0))
    S((-.45, .02, .98), (.24, .2, .22), 'copper', 0)          # kettle
    C((-.45, .02, 1.22), .07, .05, .1, 'brass', 6)
    L((-.62, -.08, 1.02), (-.8, -.2, 1.14), .035, .02, 'copper', 5)
    for dx in (-.02, .3, .62):  # waiting cups
        C((dx, -.12, .85), .09, .07, .13, 'ceramic', 6)
        B((dx, -.12, .93), (.11, .1, .04), 'amber2', (0, 0, .4))
    C((.62, .22, .94), .15, .12, .36, 'amber', 6)             # honey jar
    B((.62, .22, 1.15), (.17, .15, .07), 'gold', (0, 0, .4))
    lantern(-.88, .12, 1.38, .8)
    berries(-.85, -.62, .2, .9); mushroom(1.12, .6, .85, 'violet'); fern(1.15, -.6, .85)

def glowcap_rain_library():
    ground(2.9, 2.0)
    for sx in (-1, 1):
        root_post(sx*.92, .45, 1.55, -sx*.05)
    B((0, .42, 1.78), (2.15, .78, .08), 'violet', (math.radians(-12), 0, 0))  # glowcap roof
    B((0, .4, 1.82), (1.7, .55, .05), 'heather2', (math.radians(-12), 0, 0))
    for dx in (-.75, -.38, 0, .38, .75):
        B((dx, .18, 1.62), (.11, .08, .08), 'glow', (0, 0, .5))
    B((0, .38, .85), (1.55, .12, 1.15), 'darkwood')           # bookcase back
    book_cols = ('cushion', 'teal2', 'gold2', 'heather', 'rose2', 'ceramic', 'leaf', 'plum')
    for shelf, z in enumerate((.52, .92, 1.3)):
        B((0, .3, z-.14), (1.5, .3, .06), 'wood2')
        for i in range(6):  # blank books, nothing written
            bx = -.6 + i*.24
            B((bx, .28, z+.02), (.15, .2, .3), book_cols[(i+shelf*3) % len(book_cols)],
              (0, math.radians(6) if i == 5 else 0, 0))
    B((-.5, -.48, .26), (.62, .46, .1), 'cushion2')           # reading cushion
    B((-.5, -.5, .34), (.5, .36, .07), 'cushion')
    B((.45, -.48, .3), (.5, .38, .06), 'cream', (0, 0, .35))  # open blank book
    B((.45, -.5, .35), (.36, .26, .04), 'canvas', (0, 0, .35))
    lantern_on_stone(1.08, -.6, .85); mushroom(-1.12, -.55, .9, 'teal2'); fern(1.18, .6, .9)

PROPS = [('frog_whisper_rain_steps', frog_whisper_rain_steps, 'Frog whisper rain steps: friendly frog on wet mossy stone steps above a lily puddle (chain of whispers), lit lantern'),
         ('owl_whisper_roost_post', owl_whisper_roost_post, 'Owl whisper roost post: round owl listening on a root roost bar with blank letter tube (chain of whispers), lit lantern'),
         ('moss_bell_rain_chain_frame', moss_bell_rain_chain_frame, 'Moss bell rain chain frame: root frame with two moss-wrapped bells and a rain chain of cups over a drip basin (Quiet Chorus clue, walk-through open), lit lantern'),
         ('chalk_hand_rain_shelter', chalk_hand_rain_shelter, 'Chalk hand rain shelter: leaf lean-to over a slate with one chalk handprint and a dry bench (Hollow Hand clue only), lit lantern'),
         ('ring_of_ears_rain_shrine', ring_of_ears_rain_shrine, 'Ring of ears rain shrine: brass ring of eight small ears over a warm centre on a mossy shrine stone with rain basin (Court of Listeners seal only), lit lantern'),
         ('chorling_dew_ring_stand', chorling_dew_ring_stand, 'Chorling dew ring stand: open dew-drop ring stand with warm song-light resting, cushion stones and dew bowl offered (never caged, no door, no bars), lit lantern'),
         ('chapter_light_rain_lantern_tree', chapter_light_rain_lantern_tree, 'Chapter-light rain lantern tree: mossy root tree with one large lit lantern, two small lit lanterns and rain chain cups (every chapter ends on a light)'),
         ('turtle_rain_shelter_bench', turtle_rain_shelter_bench, 'Turtle rain shelter bench: cushioned bench under a turtle-shell canopy with a small turtle neighbour resting beside it (chain of whispers), lit lantern'),
         ('fox_whisper_fern_nook', fox_whisper_fern_nook, 'Fox whisper fern nook: fox curled up listening in a fern nook with dewberries (chain of whispers), lit lantern'),
         ('rain_chain_drip_basin', rain_chain_drip_basin, 'Rain chain drip basin: bent root spout with a chain of rain cups pouring into a rippling stone drip basin, lit lantern'),
         ('root_tea_rain_cart', root_tea_rain_cart, 'Root tea rain cart: wheeled tea cart under a rain awning with kettle, waiting cups and honey jar, lit lantern'),
         ('glowcap_rain_library', glowcap_rain_library, 'Glowcap rain library: bookcase of blank books under a glowcap roof with reading cushion and open blank book, lit lantern')]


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
kit, mat = 'weeping_roots_batch5', 'WeepingRootsBatch5Vertex'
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
assert avg <= 800, ('lean avg', avg)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_weeping_roots_batch5.py',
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
