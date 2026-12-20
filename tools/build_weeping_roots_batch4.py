"""Weeping Roots batch 4 kit (lean): 12 cozy rain-root props
complementing weeping_roots_story/batch2/batch3 without duplicating
those kinds (rain chain/basin, morel shelter, wet arch, lantern post,
sap pool, mushroom umbrellas, root bench, rain barrels, Chorling rain
perch/swing/perch-swing, doorframe, reading nook, drip curtain, puddle
mirrors, moss lantern row, leaf bench, root bridge, spore lamps,
message board, rain gauge, fern planters, cellar hatch, tea nook,
salamander basking stones, rat burrow mouth, hollow lantern row, moss
bell shrine, dew basin, cushion bench, whisper reed hollow, blank
signpost, glowcap cluster, plank gate already exist there). Lean
batch: average <=850 tris. Cozy storybook, never grim, every chapter
ends on a light: a chapter-light root stand and lit lanterns
throughout; chain of whispers turtle tide-letter nook, rat post
sorting table, salamander steam bath; Quiet Chorus moss bell bower;
Hollow Hand chalk-hand board; Court of Listeners ring-of-ears seal
stone; open Chorling berry ring perch (never caged). NEVER
visual-answer open mysteries: no Bell maker/crack, no energy source,
no XII, no Listener, no wall builder, no Chorling origins. No
species-coded villains. Blank letters/boards, nothing written.
Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_weeping_roots_batch4.py -- [--sheet /abs/sheet.png]
Writes art/models/weeping_roots_batch4/ (+MANIFEST.json). Pack after build:
GLTFPACK=~/workspace/studio-tools/bin/gltfpack python3 tools/pack_kit_glbs.py art/models/weeping_roots_batch4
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
           sala='e08a4e', sala2='f2c46a', berry='7a4a8e', berry2='a86ab8')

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

# ---------------- Weeping Roots batch 4 kit (lean) ----------------
def turtle_tide_letter_nook():
    ground(2.9, 2.0)
    # friendly turtle resting by the roots, tide-letter bottle beside
    x, y = -.35, -.05
    S((x, y, .4), (.56, .44, .3), 'turtle', 0)
    S((x, y+.02, .52), (.48, .38, .3), 'shell', 0)
    S((x, y-.02, .66), (.36, .28, .2), 'shell2', 0)
    for dx, dy in ((-.2, -.12), (.18, .1), (0, -.24)):
        B((x+dx, y+dy, .72), (.22, .18, .11), 'moss', (0, 0, .4))
    S((x+.3, y-.52, .44), (.24, .2, .21), 'turtle2', 0)      # head, chain of whispers
    B((x+.18, y-.7, .52), (.07, .05, .07), 'dark', (0, 0, .5))
    B((x+.42, y-.7, .52), (.07, .05, .07), 'dark', (0, 0, .5))
    B((x+.3, y-.68, .36), (.14, .06, .08), 'pink', (0, 0, .4))
    for dx, dy in ((-.42, -.34), (.38, -.36), (-.42, .3), (.38, .3)):
        B((x+dx, y+dy, .16), (.26, .22, .17), 'turtle', (0, 0, .3))
    C((.78, -.45, .34), .11, .09, .42, 'sky2', 6)             # blank tide-letter bottle
    C((.78, -.45, .6), .05, .07, .12, 'ceramic', 6)
    B((.78, -.52, .34), (.1, .03, .2), 'cream')               # blank letter inside
    root_post(-1.15, .55, 1.35, .12)
    L((-1.03, .55, 1.3), (-.45, .4, 1.62), .04, .03, 'wetbark', 5)
    lantern(-.42, .32, 1.28, .85)
    mushroom(1.05, .5, .9, 'teal2'); fern(-1.05, -.55, .9); puddle(.45, .55, .36, .26)
    lantern_on_stone(1.12, -.6, .8)

def rat_post_sorting_table():
    ground(2.9, 2.0)
    B((0, .18, .78), (1.8, .72, .08), 'wood2')                # sorting table
    for sx in (-1, 1):
        B((sx*.78, .18, .4), (.1, .58, .72), 'darkwood')
        root_post(sx*.95, .55, 1.5, -sx*.08)
    L((-.95, .55, 1.52), (.95, .55, 1.52), .035, .035, 'wetbark', 5)
    for i, dx in enumerate((-.55, -.18, .2, .58)):            # blank letters pegged to dry
        L((dx, .55, 1.5), (dx, .5, 1.34), .012, .012, 'rope', 4)
        B((dx, .48, 1.2), (.26, .035, .3), 'cream' if i % 2 else 'canvas', (0, 0, .08*((i % 3)-1)))
    for dx, c in ((-.55, 'rose2'), (0, 'gold2'), (.55, 'teal2')):  # sorted blank piles
        B((dx, .05, .88), (.42, .34, .07), 'cream', (0, 0, .12))
        B((dx, .05, .94), (.3, .24, .04), c, (0, 0, -.1))
    # rat courier with satchel, next link in the chain
    x, y = .95, -.45
    S((x, y, .34), (.26, .22, .3), 'rat', 0)
    S((x, y-.12, .32), (.17, .09, .22), 'rat2', 0)
    S((x, y-.04, .72), (.2, .17, .19), 'rat', 0)
    C((x, y-.22, .66), .08, .025, .18, 'rat2', 5, rot=(math.pi/2.3, 0, 0))
    S((x, y-.3, .62), (.035, .03, .035), 'pink', 0)
    for sx in (-1, 1):
        B((x+sx*.15, y+.02, .9), (.15, .07, .15), 'rat', (0, 0, .5))
        B((x+sx*.15, y-.03, .9), (.09, .04, .09), 'pink', (0, 0, .5))
        B((x+sx*.08, y-.18, .78), (.06, .04, .06), 'dark', (0, 0, .5))
    B((x-.26, y-.05, .42), (.12, .2, .26), 'cushion')         # post satchel
    L((x+.2, y+.14, .16), (x+.55, y+.34, .1), .035, .015, 'pink', 4)
    lantern_on_stone(-1.12, -.6, .85); mushroom(-1.05, .55, .8, 'heather')

def salamander_steam_bath():
    ground(2.9, 2.0)
    C((0, .05, .2), .95, .8, .26, 'stone2', 7)                # warm stone bath rim
    o = C((0, .05, .32), .8, .8, .06, 'puddle', 7)
    o.scale = (1, .78, 1); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    for a in (.4, 2.2, 3.6, 5.4):
        B((.92*math.cos(a), .05+.72*math.sin(a), .3), (.34, .26, .22), 'moss', (0, 0, a))
    # salamander soaking happily, tail curled over the rim
    x, y = -.15, -.08
    S((x, y, .46), (.42, .2, .16), 'sala', 0)
    S((x+.48, y-.06, .5), (.2, .16, .15), 'sala', 0)
    for sx in (-1, 1):
        B((x+.58, y-.16*sx-.02, .58), (.06, .05, .06), 'dark', (0, 0, .5))
        B((x+.3*sx, y-.24, .4), (.22, .15, .11), 'sala2', (0, 0, .3))
    for dx in (-.28, -.05, .18):
        B((x+dx, y+.04, .6), (.12, .1, .08), 'sala2', (0, 0, .5))
    L((x-.4, y+.08, .44), (x-.78, y+.3, .52), .07, .03, 'sala', 5)
    for dx, z, s in ((-.5, .85, .16), (.05, 1.05, .2), (.55, .9, .15)):  # steam curls
        S((dx, .25, z), (s, s*.7, s*.8), 'cloud', 0)
        S((dx+.12, .22, z+.16), (s*.7, s*.5, s*.6), 'cloud2', 0)
    B((.95, -.5, .3), (.5, .36, .1), 'cushion2')              # folded towel
    B((.95, -.5, .38), (.4, .28, .06), 'teal2')
    mushroom(-1.1, .55, 1.0, 'orange'); fern(1.12, .55, .9)
    lantern_on_stone(-1.15, -.6, .85)

def moss_bell_root_bower():
    ground(3.0, 2.0)
    for sx in (-1, 1):  # root feet, walk-under stays open
        root_post(sx*1.15, .25, 1.8, -sx*.18)
        fern(sx*1.25, -.5, .8)
    prev = None
    for i in range(7):  # bent root arc
        a = math.pi * i / 6
        p = (1.05*math.cos(a), .25, 1.78 + .5*math.sin(a))
        if prev is not None:
            L(prev, p, .045, .045, 'wetbark', 5)
        if i in (1, 3, 5):
            B((p[0], p[1], p[2]+.08), (.34, .24, .2), 'moss', (0, 0, .4))
        prev = p
    for dx, s in ((-.55, .9), (0, 1.1), (.55, .9)):           # Quiet Chorus moss bells
        L((dx, .25, 2.18-abs(dx)*.35), (dx, .22, 1.82-abs(dx)*.2), .015, .015, 'rope', 4)
        moss_bell(dx, .22, 1.58-abs(dx)*.2, s)
    B((0, -.42, .28), (1.25, .48, .12), 'stone3')             # quiet sitting stone
    B((-.3, -.45, .38), (.4, .34, .07), 'cushion')
    B((.32, -.45, .38), (.4, .34, .07), 'teal2')
    berries(-.85, -.55, .22, .9)
    lantern_on_stone(1.15, -.6, .8); mushroom(-1.2, .6, .8, 'violet')

def chalk_hand_root_board():
    ground(2.7, 2.0)
    for sx in (-1, 1):
        root_post(sx*.85, .35, 1.65, -sx*.06)
    B((0, .32, 1.18), (1.7, .09, 1.05), 'slate')              # Hollow Hand chalk board
    B((0, .27, 1.18), (1.54, .04, .9), 'slate2')
    for hx, hz, s in ((-.42, 1.28, 1.0), (.38, 1.05, .8)):    # chalk handprints, a clue only
        B((hx, .23, hz), (.3*s, .035, .34*s), 'chalk')
        for f, dx in enumerate((-.13, -.05, .04, .13)):
            B((hx+dx*s, .23, hz+.3*s), (.055*s, .035, .26*s), 'chalk',
              (0, math.radians((f-1.5)*9), 0))
        B((hx-.2*s, .23, hz+.02), (.06*s, .035, .2*s), 'chalk', (0, math.radians(38), 0))
    B((0, .18, .58), (1.5, .22, .07), 'wood2')                # chalk ledge
    for dx in (-.4, -.28, .45):
        L((dx, .14, .63), (dx+.14, .14, .63), .025, .025, 'chalk', 5)
    C((.62, .16, .68), .09, .07, .12, 'ceramic', 6)
    lantern(-.85, .02, 1.82, .8)
    mushroom(1.05, -.5, .9, 'teal2'); fern(-1.1, -.55, .9); puddle(.35, -.62, .36, .24)

def ring_of_ears_seal_stone():
    ground(2.8, 2.0)
    C((0, .3, .55), .62, .72, 1.0, 'stone2', 7)               # seal stone plinth
    C((0, .3, 1.08), .68, .6, .12, 'stone3', 7)
    ring((0, .22, 1.62), .48, .05, 'brass', rot=(math.pi/2, 0, 0), maj=8, mnr=3)
    for i in range(8):  # Court of Listeners ring of small ears, a seal only
        a = i * math.tau / 8
        ex, ez = .48*math.cos(a), 1.62 + .48*math.sin(a)
        C((ex, .16, ez), .13, .13, .07, 'rose2', 5, rot=(math.pi/2, 0, a))
        C((ex, .11, ez), .07, .07, .05, 'pink', 5, rot=(math.pi/2, 0, a))
    S((0, .18, 1.62), (.16, .08, .16), 'amber', 0)            # warm centre, nothing answered
    S((0, .12, 1.66), (.09, .06, .09), 'amber2', 0)
    for sx in (-1, 1):
        root_post(sx*1.05, .45, 1.15, -sx*.1)
    B((0, -.5, .26), (1.15, .42, .1), 'stone3')
    B((0, -.52, .34), (.42, .32, .06), 'cushion2')
    berries(-.85, -.55, .2, .9)
    lantern_on_stone(1.08, -.58, .85); mushroom(-1.12, .55, .8, 'violet')

def chorling_berry_ring_perch():
    ground(2.8, 2.0)
    root_post(0, .35, 1.55, .05)                              # open perch, never caged
    ring((0, .3, 1.72), .44, .04, 'wood2', rot=(math.pi/2, 0, 0), maj=8, mnr=3)  # open ring, no bars/door
    for sx in (-1, 1):
        L((0, .35, 1.5), (sx*.42, .3, 1.66), .015, .015, 'rope', 4)
    B((-.46, .3, 1.78), (.3, .22, .22), 'moss2', (0, 0, .4))
    B((.46, .3, 1.78), (.3, .22, .22), 'moss', (0, 0, -.4))
    S((.1, .16, 1.62), (.16, .13, .18), 'amber', 0)           # warm song-light resting
    S((.1, .09, 1.66), (.09, .07, .1), 'amber2', 0)
    C((-.6, -.5, .22), .3, .22, .3, 'ceramic', 6)             # dewberry bowl offered
    berries(-.6, -.5, .42, 1.1)
    B((.58, -.5, .24), (.55, .4, .1), 'cushion2')             # resting cushion
    B((.58, -.5, .31), (.42, .3, .06), 'cushion')
    mushroom(-1.1, .55, .9, 'heather'); fern(1.12, .55, .9)
    lantern_on_stone(1.08, -.6, .85)

def chapter_light_root_stand():
    ground(2.6, 1.9)
    C((0, .25, .18), .42, .34, .3, 'stone2', 6)
    L((0, .25, .25), (0, .25, 1.95), .06, .045, 'wetbark', 6)
    B((0, .25, 1.15), (.3, .22, .34), 'moss', (0, 0, .4))
    L((-.52, .25, 1.8), (.52, .25, 1.8), .032, .032, 'wetbark', 5)
    lantern(0, .08, 2.14, 1.3)                                # chapter-ends-on-light lantern
    lantern(-.52, .16, 1.54, .8); lantern(.52, .16, 1.54, .8)
    mushroom(-.72, -.45, 1.0, 'violet'); mushroom(.72, -.45, .9, 'teal2')
    berries(-.35, -.62, .2, .9); berries(.38, -.62, .2, .9)
    C((0, -.62, .14), .26, .22, .08, 'stone3', 6)
    fern(-1.05, .55, .9); fern(1.05, .55, .9)

def whisper_listening_bench():
    ground(2.9, 2.0)
    # hollow root bench where a whisper can be heard out, kindly
    L((-1.05, .45, .1), (-.95, .45, 1.5), .09, .06, 'wetbark', 6)
    L((1.05, .45, .1), (.95, .45, 1.5), .09, .06, 'wetbark', 6)
    L((-.95, .45, 1.48), (.95, .45, 1.48), .05, .05, 'wetbark', 5)
    B((0, .45, 1.64), (.9, .44, .24), 'moss', (0, 0, .15))
    B((-.72, .42, 1.56), (.46, .34, .2), 'moss2', (0, 0, -.3))
    B((.72, .42, 1.56), (.46, .34, .2), 'fern', (0, 0, .3))
    B((0, .05, .5), (1.75, .62, .1), 'wood2')                 # bench seat
    for sx in (-1, 1):
        B((sx*.72, .05, .25), (.12, .5, .46), 'darkwood')
    B((-.42, .02, .6), (.55, .44, .09), 'cushion')
    B((.42, .02, .6), (.55, .44, .09), 'teal2')
    C((.05, -.18, .66), .09, .07, .13, 'ceramic', 6)          # waiting mug
    B((-.05, .28, .62), (.4, .3, .05), 'cream', (0, 0, .3))   # blank-paged book
    for dx in (-.6, 0, .6):  # drip strands off the moss canopy
        L((dx, .28, 1.42), (dx, .28, 1.05), .012, .012, 'puddle2', 4)
        B((dx, .28, .98), (.07, .06, .1), 'puddle', (0, 0, .6))
    lantern_on_stone(-1.15, -.6, .85); mushroom(1.12, -.55, .9, 'orange')
    puddle(.45, -.68, .34, .22)

def drip_harp_root_frame():
    ground(2.9, 2.0)
    for sx in (-1, 1):  # root frame feet, walk-through open
        root_post(sx*1.1, .3, 1.85, -sx*.12)
    L((-1.12, .3, 1.88), (1.12, .3, 1.88), .04, .04, 'wetbark', 5)
    B((0, .3, 2.0), (.68, .4, .26), 'moss', (0, 0, .2))
    cols = ('puddle2', 'glow', 'sky2', 'amber2', 'teal2', 'puddle2', 'glow')
    for i in range(7):  # rain-drip harp strings of falling beads
        x = -.84 + i*.28
        L((x, .26, 1.84), (x, .26, .55), .01, .01, 'rope', 4)
        for j, z in enumerate((1.5, 1.12, .78)):
            B((x, .24, z - .06*((i+j) % 3)), (.08, .07, .11), cols[(i+j) % len(cols)], (0, 0, .6))
    C((0, -.05, .2), .85, .72, .22, 'stone2', 7)              # drip basin below
    o = C((0, -.05, .3), .7, .7, .05, 'puddle', 7)
    o.scale = (1, .7, 1); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    ring((-.25, -.1, .34), .16, .015, 'puddle2', maj=6, mnr=3)
    ring((.3, .02, .34), .12, .015, 'puddle2', maj=6, mnr=3)
    mushroom(-1.18, -.55, .9, 'violet'); fern(1.18, -.55, .9)
    lantern_on_stone(1.15, .62, .8)

def glowcap_market_stall():
    ground(3.0, 2.0)
    B((0, .1, .78), (1.85, .75, .08), 'wood2')                # market counter
    for sx in (-1, 1):
        B((sx*.8, .1, .4), (.1, .6, .72), 'darkwood')
        root_post(sx*.98, .5, 1.65, -sx*.06)
    B((0, .42, 1.78), (2.15, .7, .07), 'violet', (math.radians(-13), 0, 0))  # glowcap awning
    B((0, .4, 1.82), (1.7, .5, .05), 'heather2', (math.radians(-13), 0, 0))
    for dx in (-.8, -.4, 0, .4, .8):
        B((dx, .18, 1.62), (.11, .08, .08), 'glow', (0, 0, .5))
    for dx, cap in ((-.58, 'violet'), (0, 'teal2'), (.58, 'orange')):  # glowcap baskets
        C((dx, -.05, .96), .24, .18, .26, 'canvas2', 6)
        for mx in (-.09, .09):
            C((dx+mx, -.08, 1.18), .055, .045, .2, 'cream', 5)
            C((dx+mx, -.08, 1.34), .15, .05, .13, cap, 6)
            B((dx+mx+.04, -.14, 1.38), (.06, .05, .04), 'glow', (0, 0, .5))
    berries(-.85, -.55, .2, 1.0)
    C((.85, -.55, .3), .16, .13, .4, 'amber', 6)              # honey jar
    B((.85, -.55, .53), (.18, .16, .07), 'gold', (0, 0, .4))
    lantern_on_stone(-1.18, -.6, .85); fern(1.2, .6, .9)

def dewberry_root_trellis():
    ground(2.8, 2.0)
    for sx in (-1, 1):
        root_post(sx*.95, .35, 1.8, -sx*.1)
    for z in (.75, 1.2, 1.65):  # trellis crossbars
        L((-.98, .35, z), (.98, .35, z), .028, .028, 'wood', 5)
    prev = None
    for i in range(9):  # berry vine winding up the trellis
        t = i / 8
        p = (-.85 + 1.7*t, .24, .45 + 1.35*t + .18*math.sin(t*math.tau))
        if prev is not None:
            L(prev, p, .025, .02, 'fern', 4)
        if i % 2 == 0:
            B((p[0], p[1]-.05, p[2]+.06), (.26, .16, .18), 'leaf', (0, 0, .5))
            berries(p[0]+.1, p[1]-.12, p[2]-.08, .85)
        prev = p
    C((-.65, -.5, .24), .28, .21, .34, 'ceramic', 6)          # harvest bowl
    berries(-.65, -.5, .46, 1.05)
    B((.55, -.5, .26), (.55, .4, .1), 'cushion2')
    B((.55, -.5, .33), (.42, .3, .06), 'rose2')
    mushroom(1.1, .55, .9, 'teal2'); fern(-1.12, .55, .9)
    lantern_on_stone(1.08, -.6, .85)

PROPS = [('turtle_tide_letter_nook', turtle_tide_letter_nook, 'Turtle tide-letter nook: friendly moss-backed turtle resting by the roots with a blank tide-letter bottle, root lantern branch, mushroom, fern and puddle (chain of whispers), lit lantern'),
         ('rat_post_sorting_table', rat_post_sorting_table, 'Rat post sorting table: root-frame table with blank letters pegged to dry and sorted blank piles, rat courier with post satchel (chain of whispers), lit lantern'),
         ('salamander_steam_bath', salamander_steam_bath, 'Salamander steam bath: salamander soaking in a warm stone bath with steam curls, folded towel, mushroom and fern (chain of whispers), lit lantern'),
         ('moss_bell_root_bower', moss_bell_root_bower, 'Moss bell root bower: bent root arch with three moss-wrapped bells hanging still over cushion sitting stones (Quiet Chorus clue, walk-under open), lit lantern'),
         ('chalk_hand_root_board', chalk_hand_root_board, 'Chalk hand root board: slate board between root posts with two chalk handprints and chalk ledge (Hollow Hand clue only), lit lantern'),
         ('ring_of_ears_seal_stone', ring_of_ears_seal_stone, 'Ring of ears seal stone: brass ring of eight small ears over a warm centre on a stone plinth between root posts (Court of Listeners seal only), lit lantern'),
         ('chorling_berry_ring_perch', chorling_berry_ring_perch, 'Chorling berry ring perch: open ring perch on a root post with warm song-light resting, dewberry bowl offered and resting cushion (never caged, no door, no bars), lit lantern'),
         ('chapter_light_root_stand', chapter_light_root_stand, 'Chapter-light root stand: tall root stand with one large lit lantern and two small lit lanterns, mushrooms and dewberries (every chapter ends on a light)'),
         ('whisper_listening_bench', whisper_listening_bench, 'Whisper listening bench: cushioned bench under a moss root canopy with drip strands, waiting mug and blank-paged book, lit lantern'),
         ('drip_harp_root_frame', drip_harp_root_frame, 'Drip harp root frame: root frame strung with rain-drip bead strings over a rippling drip basin (walk-through open), lit lantern'),
         ('glowcap_market_stall', glowcap_market_stall, 'Glowcap market stall: violet glowcap-awning stall with glowcap baskets, dewberries and honey jar, lit lantern'),
         ('dewberry_root_trellis', dewberry_root_trellis, 'Dewberry root trellis: berry vine winding up a root trellis with harvest bowl and resting cushion, lit lantern')]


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
kit, mat = 'weeping_roots_batch4', 'WeepingRootsBatch4Vertex'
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
    dict(kit=kit, generator='tools/build_weeping_roots_batch4.py',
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
