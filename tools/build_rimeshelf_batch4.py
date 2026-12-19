"""Rimeshelf batch 4 kit (lean): 12 NEW cozy snow props complementing
rimeshelf_story/batch2/batch3 without duplicating those kinds.
Themes: snow/ice shelf, whisper chain (owl postbox, fox den),
three cabals as hints only (moss bells Quiet Chorus, chalk hands
Hollow Hand, ring-of-ears Court of Listeners), Chorlings on an
open ice ring (never caged), chapter-light lantern, warm-against-
cold cozy. NEVER visual-answer mysteries: Bell maker/crack, energy
source, XII, Listener, wall builder, Chorling origins. No
species-coded villains, cozy never grim. Lean: avg <=850 tris.
Procedural low-poly GLBs, primitives only.
Run: blender --background --factory-startup --python tools/build_rimeshelf_batch4.py -- [--sheet /abs/sheet.png]
Writes art/models/rimeshelf_batch4/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh +
ONE vertex-colour material.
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
random.seed(121903)
PAL = dict(wood='8a6a48', wood2='a8845c', darkwood='5f4630', bark='6e5138',
           pale='e8d3a8', cream='fff3d0', amber='ffb84e', amber2='ffe6a8',
           brass='b08a4c', brass2='d9b06a', copper='b87347', copper2='d99a6a',
           pine='3e6e5e', pine2='5e8a72', moss='4a7a52', gold='d9b84e',
           gold2='e8d078', ice='9cd0f0', ice2='c8e8f8', ice3='6ab4d9',
           snow='f4f8fc', snow2='dceaf4', stone='9a948a', stone2='7d7a72',
           stone3='b8b2a4', slate='5e6e7e', rope='c8a878', rose='d98a7a',
           rose2='eab09a', cushion='b85e6a', teal='2e7a7a', teal2='3e9a94',
           dark='3a322a', russet='c96a3a', ceramic='7ab0c9', plum='7a4a7e',
           heather='9a6ab0', heather2='c09ad0', orange='e08a3e',
           aurora='6ae0b0', aurora2='9a7ae0', sand='d9c08a', seed='c9a45e')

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
    # Lean sphere: 6x3 UV sphere (24 tris) instead of ico (80).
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
    for z, r, cc, h in ((.05, w/2, 'snow2', .1), (.115, w/2-.3, 'snow', .05)):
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

def lantern_on_snow(x, y, s=.9):
    C((x, y, .13), .22, .17, .1, 'stone2', 6)
    lantern(x, y, .46*s+.06, s)

def snowcap(x, y, z, r=.3):
    o = C((x, y, z), r, r*.5, r*.65, 'snow', 6)
    o.scale = (1, .8, 1)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

def pine_sprig(x, y, s=1.0):
    L((x, y, .08), (x+.03*s, y, .42*s), .03*s, .02*s, 'bark', 5)
    C((x+.03*s, y, .52*s), .24*s, .05*s, .42*s, 'pine', 6)
    snowcap(x+.03*s, y, .66*s, .15*s)

def bell(x, y, z, s=1.0, c='brass2'):
    C((x, y, z), .13*s, .07*s, .2*s, c, 6)
    ring((x, y, z-.11*s), .12*s, .025*s, 'brass', maj=7, mnr=3)
    B((x, y, z-.15*s), (.07*s, .07*s, .07*s), 'dark', (0, 0, .5))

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

# ---------------- Rimeshelf batch 4 kit (lean, compact) ----------------
def fox_snow_den_nook():
    ground(2.4, 1.8)
    # snow den mound with dark open mouth, friendly fox sitting out front
    S((.25, .38, .62), (.78, .5, .55), 'snow', 1)
    S((.25, .02, .42), (.34, .18, .34), 'dark', 0)          # den mouth
    ring((.25, -.08, .46), .36, .07, 'snow2', rot=(math.pi/2, 0, 0), maj=7, mnr=3)
    snowcap(.25, .38, 1.14, .4)
    x = -.62  # sitting fox, chain of whispers
    S((x, -.18, .38), (.26, .22, .34), 'russet', 1)
    S((x, -.3, .34), (.17, .09, .24), 'cream', 0)
    S((x, -.2, .82), (.2, .18, .19), 'russet', 1)
    C((x, -.42, .76), .09, .015, .24, 'cream', 6, rot=(math.pi/2, 0, 0))
    B((x, -.52, .78), (.06, .05, .06), 'dark')
    for sx in (-1, 1):
        C((x+sx*.13, -.16, 1.06), .08, .012, .24, 'russet', 5)
        B((x+sx*.08, -.36, .88), (.055, .04, .055), 'dark')
        L((x+sx*.14, -.3, .3), (x+sx*.16, -.42, .1), .045, .04, 'russet', 5)
    L((x-.2, -.05, .22), (x-.48, -.38, .16), .11, .07, 'russet', 6)  # tail
    S((x-.5, -.4, .16), (.12, .1, .1), 'cream', 0)
    lantern_on_snow(.92, -.52, .85); pine_sprig(-1.0, .55, .85)

def moss_bell_snow_shelf():
    ground(2.4, 1.8)
    # stepped ice shelf holding moss bells (Quiet Chorus hint only)
    for i, (w, z) in enumerate(((1.7, .22), (1.35, .58), (1.0, .94))):
        B((0, .3, z), (w, .62, .34), 'ice' if i % 2 else 'ice3')
        B((0, .26, z+.19), (w+.06, .66, .06), 'snow')
    for x, z, s in ((-.55, .46, 1.25), (.08, .82, 1.5), (.6, .46, 1.25), (-.3, 1.18, 1.1)):
        C((x, -.02, z), .17*s, .11*s, .1, 'moss', 6)         # moss cushion
        bell(x, -.06, z+.22*s, s, 'brass2')
        C((x, -.06, z+.46*s), .11*s, .05*s, .11*s, 'moss', 6)  # moss cap on bell
    for x in (-.8, .82):
        C((x, .05, .3), .09, .02, .5, 'pine', 6)
        snowcap(x, .05, .52, .14)
    lantern_on_snow(.95, -.52, .85); pine_sprig(-1.0, .58, .85)

def chalk_hand_snow_wall():
    ground(2.5, 1.8)
    # low stone wall, white chalk handprints (Hollow Hand hint only)
    for row, z in enumerate((.28, .62, .96)):
        for i in range(4):
            x = -.84 + i*.56 + (.14 if row % 2 else 0)
            B((x, .3, z), (.52, .34, .32), ('stone', 'stone3', 'stone2')[(i+row) % 3])
    B((0, .3, 1.18), (2.3, .44, .1), 'snow')
    for x, z in ((-.62, .66), (-.05, .98), (.55, .62)):      # chalk hands: palm + fingers
        B((x, .11, z), (.17, .04, .2), 'cream')
        for f in range(4):
            B((x-.075+f*.05, .11, z+.17), (.035, .035, .14), 'cream', (0, 0, -.15+f*.1))
        B((x+.13, .11, z-.02), (.035, .035, .11), 'cream', (0, 0, -.7))
    C((-.95, -.15, .22), .2, .15, .3, 'stone2', 6)
    B((.92, -.2, .3), (.09, .09, .55), 'darkwood', (0, 0, -.15))  # chalk stick bundle post
    for dx in (-.05, .05):
        L((.92+dx, -.26, .55), (.98+dx, -.26, .78), .022, .018, 'cream', 5)
    lantern_on_snow(-1.02, -.52, .85); pine_sprig(1.05, .6, .8)

def ring_of_ears_snow_post():
    ground(2.3, 1.8)
    # post with a ring of small ear shapes (Court of Listeners hint only)
    L((0, .28, .05), (0, .28, 1.72), .06, .05, 'darkwood', 6)
    C((0, .28, .13), .27, .2, .2, 'stone2', 6)
    snowcap(0, .28, 1.8, .3)
    ring((0, .1, 1.28), .44, .045, 'brass', rot=(math.pi/2, 0, 0), maj=9, mnr=3)
    for i in range(8):  # small ears around the ring, facing camera
        a = i * math.pi / 4
        x, z = .44*math.cos(a), 1.28 + .44*math.sin(a)
        S((x, .02, z), (.085, .04, .12), 'rose2', 0)
        S((x, -.015, z), (.045, .025, .07), 'rose', 0)
    B((0, .12, .72), (.62, .3, .44), 'teal')                 # blank post box
    B((0, -.02, .8), (.44, .05, .07), 'dark')                # letter slot, nothing written
    B((0, .12, .98), (.7, .38, .07), 'slate')
    snowcap(0, .12, 1.04, .3)
    lantern_on_snow(.92, -.52, .85); pine_sprig(-.98, .58, .85)

def chorling_ice_ring_perch():
    ground(2.4, 1.8)
    # open ice ring on a post, two warm song-lights resting, never caged
    L((0, .3, .05), (0, .3, 1.05), .055, .045, 'bark', 6)
    C((0, .3, .13), .27, .2, .2, 'stone2', 6)
    ring((0, .18, 1.42), .52, .06, 'ice2', rot=(math.pi/2, 0, 0), maj=9, mnr=3)
    ring((0, .24, 1.42), .52, .03, 'ice3', rot=(math.pi/2, 0, 0), maj=9, mnr=3)
    L((-.52, .18, .92), (.52, .18, .92), .03, .03, 'wood2', 5)  # open perch bar
    for x, c in ((-.26, 'amber'), (.26, 'heather2')):        # Chorling song-lights
        S((x, .12, 1.1), (.14, .12, .16), c, 0)
        S((x, .04, 1.13), (.08, .06, .1), 'amber2', 0)
        for sx in (-1, 1):
            C((x+sx*.1, .14, 1.3), .04, .008, .13, c, 5)    # ear tufts
            B((x+sx*.05, .0, 1.14), (.04, .03, .04), 'dark')
    bell(.62, .2, 1.72, .8, 'ice2')
    L((.4, .26, 1.86), (.62, .22, 1.86), .012, .012, 'rope', 4)
    snowcap(0, .3, 1.98, .3)
    lantern_on_snow(.95, -.52, .85); pine_sprig(-1.0, .58, .85)

def snow_chapter_lantern():
    ground(2.3, 1.8)
    # chapter-light: one big warm lantern cradled in ice blocks
    for x, z, s in ((-.55, .3, 1), (.55, .3, 1), (-.38, .78, .8), (.38, .78, .8)):
        B((x, .32, z), (.5*s, .5, .55*s), 'ice3' if x < 0 else 'ice')
        snowcap(x, .3, z+.3*s, .24*s)
    B((0, .34, .18), (1.5, .55, .22), 'stone2')
    lantern(0, .05, .92, 1.9)
    S((0, -.16, .92), (.24, .12, .3), 'amber', 1)            # big warm glass face
    S((0, -.24, .95), (.13, .06, .17), 'amber2', 0)
    ring((0, .05, 1.62), .2, .035, 'brass', maj=7, mnr=3)
    for x in (-.72, -.36, .36, .72):                          # small candles in snow
        C((x, -.45, .22), .09, .07, .24, 'cream', 6)
        S((x, -.45, .4), (.045, .04, .07), 'amber', 0)
    pine_sprig(-.98, .58, .85); pine_sprig(.98, .58, .8)

def owl_snow_postbox():
    ground(2.4, 1.8)
    # owl on a snow postbox, blank letter ready (chain of whispers)
    B((-.2, .28, .62), (.85, .5, 1.05), 'plum')
    B((-.2, .28, 1.2), (.95, .58, .09), 'slate', (math.radians(8), 0, 0))
    snowcap(-.2, .28, 1.28, .36)
    B((-.2, .0, .88), (.52, .05, .08), 'dark')               # slot, nothing written
    B((-.2, -.06, .72), (.4, .03, .26), 'cream', (math.radians(-14), 0, 0))  # blank letter
    C((-.2, -.09, .74), .06, .06, .03, 'cushion', 6, rot=(math.pi/2, 0, 0))  # plain seal dot
    L((.62, .3, .05), (.62, .3, 1.32), .05, .04, 'bark', 6)
    L((.62, .3, 1.28), (.18, .22, 1.5), .04, .03, 'wood', 6)
    x, z = .42, 1.68                                          # round owl
    S((x, .2, z), (.21, .18, .26), 'slate', 1)
    S((x, .05, z-.05), (.15, .07, .18), 'snow2', 0)
    for sx in (-1, 1):
        C((x+sx*.13, .2, z+.28), .05, .01, .14, 'slate', 5)
        S((x+sx*.08, .03, z+.1), (.055, .03, .055), 'amber2', 0)
        S((x+sx*.08, .01, z+.1), (.028, .02, .028), 'dark', 0)
    C((x, .02, z+.02), .035, .008, .07, 'orange', 5, rot=(math.pi/2, 0, 0))
    lantern_on_snow(-.95, -.52, .85); pine_sprig(1.0, .6, .8)

def ice_shelf_stair_steps():
    ground(2.5, 1.9)
    # stepped ice shelf with rope rail and lantern at the top
    for i in range(4):
        top = .35 + i*.4
        B((-.75+i*.5, .32, top/2), (.55, .7, top), ('ice3', 'ice', 'ice3', 'ice2')[i])
        B((-.75+i*.5, .28, top+.03), (.6, .74, .07), 'snow')
    for i in range(4):
        x = -.75+i*.5
        L((x, -.12, .38+i*.4), (x, -.12, .95+i*.4), .03, .026, 'darkwood', 5)
    L((-.75, -.12, .95), (.75, -.12, 2.15), .022, .022, 'rope', 5)
    lantern(.78, .15, 1.95, .9)
    L((.78, .15, 1.55), (.78, .15, 1.72), .03, .03, 'darkwood', 5)
    for x in (-.95, -.55):
        S((x, -.55, .2), (.16, .14, .13), 'snow', 0)
    pine_sprig(-1.05, .62, .8)

def snow_soup_tripod():
    ground(2.4, 1.8)
    # warm soup pot over a small fire, snow all around (low, south row)
    for a in (0, 2.1, 4.2):
        L((.52*math.cos(a), .15+.4*math.sin(a), .06), (0, .15, 1.28), .035, .028, 'darkwood', 5)
    L((0, .15, 1.28), (0, .15, .98), .014, .014, 'dark', 4)
    S((0, .15, .72), (.34, .3, .26), 'copper', 1)
    C((0, .15, .94), .3, .34, .09, 'copper2', 7)
    S((0, .15, .99), (.26, .23, .07), 'amber2', 0)          # soup surface
    L((.18, .1, 1.0), (.42, -.05, 1.28), .02, .016, 'wood2', 5)  # ladle
    for dx in (-.14, .1):                                     # steam curls
        L((dx, .12, 1.05), (dx+.08, .12, 1.32), .016, .008, 'snow', 4)
    for i in range(6):                                        # fire stones + glow
        a = i*math.pi/3
        S((.42*math.cos(a), .15+.36*math.sin(a), .16), (.13, .11, .1), 'stone2', 0)
    S((0, .15, .24), (.2, .17, .13), 'amber', 0)
    C((-.78, -.42, .3), .24, .19, .42, 'wood', 6)             # firewood basket
    for dx, tilt in ((-.08, -.3), (.07, .25)):
        L((-.78+dx, -.42, .45), (-.78+dx*2, -.42, .78), .045, .04, 'bark', 5)
    lantern_on_snow(.95, -.52, .8); pine_sprig(-1.0, .58, .8)

def pinecone_wreath_stand():
    ground(2.3, 1.8)
    # winter wreath of pine + pinecones on a stand, bell at centre
    L((0, .3, .05), (0, .3, .72), .05, .042, 'darkwood', 6)
    C((0, .3, .12), .26, .19, .18, 'stone2', 6)
    L((-.4, .3, .1), (.4, .3, .1), .035, .035, 'darkwood', 5)
    ring((0, .16, 1.28), .52, .13, 'pine', rot=(math.pi/2, 0, 0), maj=9, mnr=4)
    ring((0, .1, 1.28), .52, .07, 'pine2', rot=(math.pi/2, 0, 0), maj=9, mnr=3)
    for i in range(8):
        a = i*math.pi/4 + .4
        x, z = .52*math.cos(a), 1.28+.52*math.sin(a)
        C((x, .02, z), .075, .03, .17, 'bark', 6, rot=(math.pi/2, 0, 0))  # pinecone
        B((x*.82, .0, 1.28+(z-1.28)*.82), (.08, .06, .08), 'rose', (0, 0, .5))
    bell(0, .08, 1.28, 1.2, 'brass2')
    snowcap(0, .2, 1.88, .34)
    bunting((-.52, .12, .82), (.52, .12, .82), 4)
    lantern_on_snow(.92, -.52, .85); pine_sprig(-.98, .58, .8)

def frozen_bubble_twigs():
    ground(2.3, 1.8)
    # frozen soap bubbles caught on twigs, catching lantern light (low)
    C((0, .3, .2), .42, .34, .32, 'ice3', 7)
    B((0, .3, .4), (.8, .6, .08), 'snow')
    twigs = [((-.1, .3, .4), (-.62, .22, 1.05)), ((0, .3, .4), (.05, .24, 1.3)),
             ((.1, .3, .4), (.64, .22, 1.0)), ((0, .34, .4), (-.3, .4, .85))]
    for a, b in twigs:
        L(a, b, .028, .016, 'bark', 5)
        S(b, (.17, .15, .17), 'ice2', 1)                      # bubble orb
        S((b[0]-.05, b[1]-.1, b[2]+.06), (.06, .04, .06), 'snow', 0)  # glint
    for x, z in ((-.38, .72), (.36, .78)):
        S((x, .16, z), (.11, .1, .11), 'heather2', 0)
    C((-.72, -.42, .34), .2, .15, .5, 'ceramic', 6)           # bubble jar
    S((-.72, -.42, .66), (.13, .12, .13), 'ice2', 0)
    lantern_on_snow(.92, -.52, .85); pine_sprig(-1.0, .58, .8)

def hot_spring_steam_rocks():
    ground(2.4, 1.8)
    # warm spring pool ringed with rocks, steam in cold air (low, south)
    C((0, .18, .16), .78, .7, .22, 'stone2', 8)
    C((0, .18, .28), .64, .64, .06, 'teal2', 8)
    C((-.18, .1, .32), .3, .3, .04, 'ice2', 7)
    for i in range(7):
        a = i*2*math.pi/7 + .3
        x, y = .82*math.cos(a), .18+.62*math.sin(a)
        S((x, y, .3), (.2, .17, .18), ('stone', 'stone3')[i % 2], 0)
        if i % 2 == 0:
            snowcap(x, y, .46, .15)
    for dx, dz in ((-.3, .75), (0, .95), (.3, .8)):           # steam puffs
        S((dx, .18, dz), (.2, .16, .16), 'snow', 0)
        S((dx+.12, .18, dz+.24), (.14, .12, .12), 'snow2', 0)
    B((.82, -.42, .32), (.5, .36, .08), 'wood2')              # towel bench plank
    B((.82, -.42, .42), (.42, .3, .07), 'rose2')
    for sx in (-1, 1):
        B((.82+sx*.18, -.42, .15), (.07, .3, .3), 'darkwood')
    lantern_on_snow(-.95, -.52, .8); pine_sprig(1.0, .6, .8)

PROPS = [('fox_snow_den_nook', fox_snow_den_nook, 'Fox snow den nook: friendly sitting fox (chain of whispers) beside a snow den mound with open mouth, lit lantern'),
         ('moss_bell_snow_shelf', moss_bell_snow_shelf, 'Moss bell snow shelf: stepped ice shelf holding four moss-capped bells (Quiet Chorus hint only), lit lantern'),
         ('chalk_hand_snow_wall', chalk_hand_snow_wall, 'Chalk hand snow wall: low stone wall with three white chalk handprints (Hollow Hand hint only), chalk sticks, lit lantern'),
         ('ring_of_ears_snow_post', ring_of_ears_snow_post, 'Ring-of-ears snow post: brass ring of eight small ear shapes over a blank teal post box (Court of Listeners hint only, nothing written), lit lantern'),
         ('chorling_ice_ring_perch', chorling_ice_ring_perch, 'Chorling ice ring perch: open ice ring on a post with two warm song-lights resting on an open perch bar (never caged, no door, no bars), frost bell, lit lantern'),
         ('snow_chapter_lantern', snow_chapter_lantern, 'Snow chapter lantern: one big warm lantern cradled in ice blocks with small candles in the snow (every chapter ends on a light)'),
         ('owl_snow_postbox', owl_snow_postbox, 'Owl snow postbox: round owl on a branch over a plum post box with a blank sealed letter (chain of whispers, nothing written), lit lantern'),
         ('ice_shelf_stair_steps', ice_shelf_stair_steps, 'Ice shelf stair steps: four snow-topped ice steps with rope rail and a lit lantern at the top'),
         ('snow_soup_tripod', snow_soup_tripod, 'Snow soup tripod: copper soup pot steaming over a small stone-ring fire with firewood basket, lit lantern'),
         ('pinecone_wreath_stand', pinecone_wreath_stand, 'Pinecone wreath stand: pine wreath with pinecones and berries on a stand, brass bell at centre, bunting, lit lantern'),
         ('frozen_bubble_twigs', frozen_bubble_twigs, 'Frozen bubble twigs: frozen bubble orbs caught on bare twigs over an ice block, bubble jar, lit lantern'),
         ('hot_spring_steam_rocks', hot_spring_steam_rocks, 'Hot spring steam rocks: warm teal spring pool ringed with snow-capped rocks, steam puffs, towel bench, lit lantern')]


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
kit, mat = 'rimeshelf_batch4', 'RimeshelfBatch4Vertex'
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
    dict(kit=kit, generator='tools/build_rimeshelf_batch4.py',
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
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.3, .34, .42, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.36, .42, .52, 1); sc.world = w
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
