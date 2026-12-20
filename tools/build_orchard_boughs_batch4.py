"""Orchard Boughs batch 4 kit (lean): 12 cozy orchard props
complementing orchard_boughs_story/batch2/batch3 without duplicating
those kinds (batch3 already has the owl perch, fox post, moss-bell
corner, open Chorling ring and chapter-light stand; this batch adds
the missing whisper-chain neighbours and new cabal-motif variants).
Lean batch: average <=750 tris (ratchet: kit average must fall).
Cozy storybook, never grim, chapter ends on a light: a lantern
tree and lit lanterns throughout. Whisper chain: frog pond stone,
turtle sun stone, rat message post, salamander warm stone. Cabal
motifs tastefully: moss-bell arch (Quiet Chorus), chalk-hand
gatepost (Hollow Hand), ring-of-ears post (Court of Listeners mark
only, no Listener shown). Chorling blossom ring perch is an open
ring, never caged. NEVER visual-answer open mysteries: no Bell
maker/crack, no energy source, no XII, no Listener, no wall
builder, no Chorling origins. No species-coded villains.
Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_orchard_boughs_batch4.py -- [--sheet /abs/sheet.png]
Writes art/models/orchard_boughs_batch4/ (+MANIFEST.json). Pack after build:
GLTFPACK=~/workspace/studio-tools/bin/gltfpack python3 tools/pack_kit_glbs.py art/models/orchard_boughs_batch4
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
           brass='b08a4c', brass2='d9b06a', grass='6e9a44', grass2='93bc5c',
           moss='4a7a52', leaf='5e9448', leaf2='86b25e', gold='d9b84e',
           gold2='e8d078', blossom='f2b8c6', blossom2='f8d4de', rose='d98a7a',
           apple='c94e4e', pear='b8c95e', plum='7a4a7e', stone='9a948a',
           stone2='7d7a72', stone3='b8b2a4', rope='c8a878', teal='2e7a7a',
           teal2='3e9a94', dark='3a322a', russet='c96a3a', ceramic='7ab0c9',
           frog='6fae4e', frog2='9ac25e', shell='6e8a52', shell2='8aa868',
           pink='e8a8a8', chalk='f4f1e6', slate2='7e92a4', puddle='7ab8d9',
           puddle2='a8d4ec', soil='5a4632', cushion='b85e6a', orange='e08a3e',
           salam='e08a3e', salam2='f2c14e')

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

def ring(p, r, t, c, rot=(0, 0, 0), maj=8, mnr=3):
    bpy.ops.mesh.primitive_torus_add(location=p, rotation=rot, major_radius=r, minor_radius=t,
                                     major_segments=maj, minor_segments=mnr)
    return paint(bpy.context.object, c)

# ---------------- shared helpers (lean) ----------------
def ground(w=2.4, d=1.8):
    for z, r, cc, h in ((.05, w/2, 'grass', .1), (.115, w/2-.3, 'grass2', .05)):
        o = C((0, 0, z), r, r-.1, h, cc, 6)
        o.scale = (1, d/w, 1)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

def lantern(x, y, z, s=1.0):
    """Lean lit lantern; z is glass centre. Every chapter ends on a light."""
    C((x, y, z+.24*s), .17*s, .07*s, .13*s, 'brass', 6)
    S((x, y, z), (.14*s, .12*s, .17*s), 'amber', 0)
    C((x, y, z-.2*s), .12*s, .09*s, .08*s, 'brass', 6)

def lantern_on_stone(x, y, s=.85):
    C((x, y, .12), .2, .15, .1, 'stone2', 6)
    lantern(x, y, .44*s+.04, s)

def blossom_puff(x, y, z, s=1.0):
    S((x, y, z), (.3*s, .24*s, .24*s), 'blossom', 0)
    S((x+.18*s, y-.06*s, z+.14*s), (.2*s, .16*s, .16*s), 'blossom2', 0)
    S((x-.2*s, y+.04*s, z+.1*s), (.18*s, .15*s, .15*s), 'leaf2', 0)

def fruit(x, y, z, c='apple', s=1.0):
    S((x, y, z), (.09*s, .09*s, .1*s), c, 0)
    L((x, y, z+.08*s), (x+.02*s, y, z+.16*s), .012*s, .008*s, 'bark', 4)

def bunting(a, b, n=4):
    a, b = Vector(a), Vector(b)
    prev = None
    cols = ('rose', 'gold2', 'teal2', 'blossom')
    for i in range(n+1):
        t = i/n
        p = a.lerp(b, t); p.z -= math.sin(t*math.pi)*.16
        if prev is not None:
            L(prev, p, .012, .012, 'rope', 4)
            mid = (Vector(prev)+p)/2
            C((mid.x, mid.y, mid.z-.09), .07, .01, .16, cols[i % len(cols)], 4,
              rot=(0, 0, math.pi/4))
        prev = tuple(p)

def chalk_hand(cx, cy, cz, s=1.0):
    """Plain chalk hand pressed flat, facing camera (-Y). Hollow Hand mark."""
    B((cx, cy, cz), (.32*s, .045, .38*s), 'chalk', (0, 0, .1))
    for i, dx in enumerate((-.14, -.045, .045, .14)):
        h = (.32 - abs(i-1.5)*.05) * s
        B((cx+dx*s, cy, cz+.19*s+h/2), (.065*s, .045, h), 'chalk', (0, 0, dx*.8))
    B((cx+.22*s, cy, cz+.02), (.065*s, .045, .24*s), 'chalk', (0, 0, -.8))  # thumb

# ---------------- Orchard Boughs batch 4 kit (lean) ----------------
def quiet_chorus_moss_bell_arch():
    ground(2.4, 1.8)
    for sx in (-1, 1):  # arch posts, walk-under stays open
        L((sx*.85, .3, .05), (sx*.78, .3, 1.85), .055, .045, 'bark', 6)
        C((sx*.85, .3, .14), .24, .18, .22, 'stone2', 6)
        blossom_puff(sx*.78, .3, 1.95, .8)
    L((-0.85, .3, 1.88), (.85, .3, 1.88), .045, .045, 'wood2', 6)  # arch beam
    for i, x in enumerate((-.52, 0, .52)):  # moss-wrapped quiet bells hanging soft
        L((x, .3, 1.88), (x, .3, 1.62), .014, .014, 'rope', 4)
        C((x, .3, 1.42), .21, .09, .38, 'moss' if i % 2 else 'grass', 7)
        ring((x, .3, 1.26), .19, .04, 'leaf', maj=7, mnr=3)
        S((x, .3, 1.18), (.06, .06, .08), 'brass2', 0)  # clapper
    lantern_on_stone(-1.0, -.55, .85)
    fruit(.75, -.5, .2); fruit(.95, -.35, .2, 'pear')

def hollow_hand_chalk_gatepost():
    ground(2.4, 1.8)
    B((0, .35, .95), (.62, .3, 1.8), 'stone3')  # plain gatepost stone
    B((0, .35, 1.92), (.78, .4, .16), 'stone2')  # cap
    C((0, .35, .14), .48, .38, .22, 'stone2', 7)  # foot
    chalk_hand(0, .18, 1.15, 1.05)  # one chalk hand, plain chalk
    chalk_hand(-.02, .18, .55, .62)  # a smaller hand below it
    for sx in (-1, 1):  # moss + blossom at the foot
        S((sx*.42, .12, .26), (.24, .16, .22), 'moss', 0)
    blossom_puff(.55, .45, .45, .7)
    lantern_on_stone(-.85, -.55, .85)

def listeners_ring_ear_post():
    ground(2.4, 1.8)
    L((0, .3, .05), (0, .3, 1.45), .055, .045, 'darkwood', 6)
    C((0, .3, .14), .32, .25, .24, 'stone2', 6)
    # round seal sign: ring of small ears (Court of Listeners mark only)
    C((0, .3, 1.78), .54, .54, .09, 'wood2', 8, rot=(math.pi/2, 0, 0))
    ring((0, .23, 1.78), .46, .04, 'brass2', rot=(math.pi/2, 0, 0), maj=8, mnr=3)
    for i in range(8):  # little ears around the ring, facing camera (-Y)
        a = i * math.tau / 8
        x, z = .33*math.cos(a), 1.78 + .33*math.sin(a)
        C((x, .21, z), .08, .018, .16, 'cream', 5, rot=(0, -a+math.pi/2, 0))
        C((x, .17, z), .038, .01, .09, 'pink', 5, rot=(0, -a+math.pi/2, 0))
    S((0, .19, 1.78), (.1, .05, .1), 'gold2', 0)  # seal centre dot
    B((0, .24, .95), (.72, .05, .42), 'cream')  # blank notice board, nothing written
    B((0, .28, .95), (.8, .04, .5), 'wood')
    lantern_on_stone(.85, -.55, .85); blossom_puff(-.8, .55, .4, .7)

def chapter_light_lantern_tree():
    ground(2.4, 1.8)
    L((0, .3, .05), (.08, .3, 1.25), .09, .06, 'bark', 6)  # small orchard tree
    for sx, zz in ((-1, 1.55), (1, 1.7), (0, 2.0)):
        L((.08, .3, 1.2), (sx*.62, .3, zz), .04, .028, 'bark', 5)
    blossom_puff(-.62, .3, 1.75, 1.0); blossom_puff(.62, .3, 1.9, 1.0)
    blossom_puff(0, .32, 2.2, 1.1)
    lantern(0, .05, 1.35, 1.5)  # the chapter lantern, ends on a light
    lantern(-.62, .08, 1.15, .8); lantern(.62, .08, 1.3, .8)  # answering lights
    for x, c in ((-.4, 'apple'), (.35, 'pear'), (.55, 'apple')):
        fruit(x, .05, 1.62 if x < 0 else 1.78, c)
    C((0, .3, .13), .36, .28, .2, 'stone2', 7)
    fruit(-.7, -.5, .2); fruit(-.5, -.62, .2, 'pear')

def chorling_blossom_ring_perch():
    ground(2.4, 1.8)
    for sx in (-1, 1):  # open branch posts; the ring is a perch, never a cage
        L((sx*.72, .3, .05), (sx*.55, .3, 1.4), .05, .04, 'bark', 6)
        C((sx*.72, .3, .13), .22, .17, .2, 'stone2', 6)
        blossom_puff(sx*.55, .3, 1.52, .75)
    ring((0, .28, 1.3), .56, .05, 'wood2', rot=(math.pi/2, 0, 0), maj=8, mnr=3)  # open ring, no door/bars
    for i in range(4):  # ribbon ties where ring meets posts
        a = math.pi * (0.2 + i*0.2)
        B((.56*math.cos(a), .24, 1.3+.56*math.sin(a)), (.08, .055, .08),
          ('rose', 'gold2', 'teal2', 'blossom')[i], (0, 0, a))
    S((0, .22, .9), (.15, .12, .17), 'amber', 0)  # warm song-light resting in ring
    B((0, .28, .74), (.44, .26, .07), 'cushion')  # cushion on ring's lower arc
    bunting((-.55, .22, 1.42), (.55, .22, 1.42), 4)
    lantern_on_stone(.92, -.55, .85)

def blossom_tea_stall():
    ground(2.4, 1.8)
    for sx in (-1, 1):
        L((sx*.85, .4, .05), (sx*.85, .4, 1.7), .045, .04, 'darkwood', 6)
        C((sx*.85, .4, .12), .2, .15, .18, 'stone2', 6)
    B((0, .38, 1.82), (2.0, .95, .09), 'blossom', (math.radians(10), 0, 0))  # blossom-pink awning
    B((0, .3, .82), (1.7, .62, .08), 'wood2')  # counter
    B((0, .38, .42), (1.55, .5, .72), 'wood')  # stall body
    C((-.45, .18, 1.02), .17, .13, .3, 'ceramic', 6)  # teapot body
    L((-.6, .12, 1.06), (-.78, .02, 1.18), .035, .018, 'ceramic', 5)  # spout
    S((-.45, .18, 1.2), (.06, .06, .05), 'brass2', 0)  # lid knob
    for x, c in ((.05, 'cream'), (.38, 'rose'), (.68, 'gold2')):  # waiting cups
        C((x, .14, .95), .1, .075, .14, c, 6)
    for x in (-.6, 0, .6):  # blossom garland under the awning
        S((x, -.02, 1.62), (.14, .1, .12), 'blossom2', 0)
    lantern(.85, .05, 1.35, .75)
    fruit(-.85, -.5, .2, 'pear')

def frog_whisper_pond_stone():
    ground(2.4, 1.8)
    o = C((-.15, .15, .16), .78, .72, .14, 'puddle', 7)  # little whisper pond basin
    o.scale = (1, .72, 1); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    ring((-.35, .02, .24), .17, .015, 'puddle2', maj=6, mnr=3)
    S((.42, -.28, .3), (.34, .28, .24), 'stone3', 0)  # flat sitting stone
    # round frog on the stone, first link in the whisper chain
    x, y = .42, -.28
    S((x, y, .62), (.3, .26, .27), 'frog', 0)  # body
    S((x, y-.17, .54), (.2, .12, .19), 'cream', 0)  # belly
    for sx in (-1, 1):
        S((x+sx*.15, y-.12, .88), (.1, .09, .1), 'frog2', 0)  # eye bumps
        S((x+sx*.15, y-.2, .9), (.045, .04, .045), 'dark', 0)  # eyes
        S((x+sx*.3, y-.14, .44), (.13, .16, .09), 'frog', 0)  # feet
    S((-.55, .35, .3), (.22, .18, .06), 'leaf', 0)  # lily pad
    fruit(-.55, .35, .42, 'blossom2', .8)  # lily flower (fruit helper, blossom colour)
    for dx in (-.85, .85):  # reeds
        L((dx, .55, .1), (dx+.05, .55, .72), .02, .008, 'moss', 4)
        S((dx+.06, .55, .78), (.04, .04, .08), 'bark', 0)
    lantern_on_stone(.95, -.6, .8)

def turtle_whisper_sun_stone():
    ground(2.4, 1.8)
    S((0, .3, .3), (.85, .6, .26), 'stone3', 0)  # broad sun-warmed stone
    # friendly turtle basking on top, whisper chain's slow steady link
    S((-.05, .28, .72), (.62, .46, .34), 'shell', 1)
    S((-.05, .28, .86), (.46, .33, .24), 'shell2', 1)
    for dx, dy in ((-.28, .15), (.22, .4), (-.02, .08)):
        B((dx, dy, 1.04), (.26, .24, .045), 'moss', (0, 0, dx))
    S((-.78, -.08, .64), (.26, .23, .22), 'frog2', 1)  # head, facing camera-left
    for sx in (-1, 1):
        S((-.78+sx*.11, -.27, .74), (.045, .04, .045), 'dark', 0)
    for dx, dy in ((-.45, -.08), (.38, -.08), (-.45, .62), (.38, .62)):
        S((dx, dy, .48), (.14, .13, .11), 'frog2', 0)  # feet
    blossom_puff(.78, .5, .5, .7)
    lantern_on_stone(.92, -.58, .8)
    fruit(-.85, -.55, .2)

def rat_whisper_message_post():
    ground(2.4, 1.8)
    L((-.35, .3, .05), (-.35, .3, 1.35), .05, .042, 'darkwood', 6)  # message post
    C((-.35, .3, .13), .26, .2, .2, 'stone2', 6)
    B((-.35, .28, 1.28), (.78, .42, .55), 'teal')  # message box
    B((-.35, .26, 1.6), (.9, .5, .1), 'darkwood', (math.radians(6), 0, 0))  # lid
    B((-.35, .05, 1.38), (.5, .04, .08), 'dark')  # letter slot
    B((-.5, .0, 1.48), (.34, .025, .24), 'cream', (math.radians(-14), 0, .1))  # letter going in
    # little rat postie beside the post, whisper chain's letter carrier
    x, y = .48, -.32
    S((x, y, .5), (.42, .3, .33), 'slate2', 1)  # body
    S((x-.38, y-.06, .68), (.23, .2, .2), 'slate2', 1)  # head
    C((x-.62, y-.08, .6), .1, .02, .26, 'pink', 5, rot=(0, math.pi/2, 0))  # snout
    for sx in (-1, 1):
        S((x-.4, y+sx*.15, .88), (.11, .05, .11), 'pink', 0)  # round ears
    S((x-.52, y-.22, .74), (.048, .04, .048), 'dark', 0)  # eye
    L((x+.26, y+.1, .32), (x+.58, y+.32, .16), .032, .011, 'pink', 5)  # tail
    B((x+.05, y-.27, .48), (.34, .1, .3), 'russet')  # satchel
    B((x+.05, y-.33, .6), (.26, .025, .16), 'cream')  # letters in satchel
    lantern_on_stone(-.95, -.58, .8)
    blossom_puff(.8, .55, .42, .65)

def salamander_whisper_warm_stone():
    ground(2.4, 1.8)
    S((0, .3, .28), (.8, .55, .24), 'stone3', 0)  # warm flat stone
    S((-.55, .55, .34), (.34, .26, .2), 'stone2', 0)
    # friendly salamander basking, whisper chain's warm-stone link
    x, y = .05, .12
    S((x, y, .58), (.48, .22, .16), 'salam', 0)  # long body
    S((x-.48, y-.04, .56), (.2, .17, .14), 'salam', 0)  # head
    for sx in (-1, 1):
        S((x-.58, y-.14, .62), (.04, .035, .04), 'dark', 0) if sx < 0 else None
        for dx in (-.28, .3):  # four little legs
            L((x+dx, y+sx*.16, .52), (x+dx+.06, y+sx*.34, .42), .045, .035, 'salam', 5)
            S((x+dx+.07, y+sx*.36, .42), (.07, .07, .045), 'salam2', 0)  # feet
    L((x+.42, y+.05, .55), (x+.85, y+.28, .44), .09, .02, 'salam', 6)  # curling tail
    for dx, dy in ((-.25, .02), (.05, -.06), (.32, .08)):  # sunny spots
        S((x+dx, y+dy, .72), (.09, .08, .045), 'salam2', 0)
    blossom_puff(-.8, -.35, .4, .65)
    lantern_on_stone(.95, -.58, .8)

def blossom_sundial():
    ground(2.4, 1.8)
    C((0, .25, .3), .42, .34, .52, 'stone2', 7)  # pedestal
    C((0, .25, .62), .62, .62, .1, 'stone3', 8)  # dial plate
    ring((0, .25, .68), .5, .03, 'brass2', maj=8, mnr=3)
    for i in range(8):  # hour blossoms around the dial (no numerals)
        a = i * math.tau / 8
        S((.5*math.cos(a), .25+.5*math.sin(a), .7), (.07, .07, .05),
          'blossom' if i % 2 else 'gold2', 0)
    B((0, .18, .92), (.05, .5, .5), 'brass', (math.radians(-32), 0, 0))  # gnomon
    S((0, .25, .72), (.09, .09, .07), 'amber', 0)  # warm centre
    for sx in (-1, 1):  # stepping stones
        C((sx*.55, -.55, .13), .26, .22, .08, 'stone3', 6)
    blossom_puff(-.85, .55, .45, .7)
    lantern_on_stone(.92, -.55, .8)

def orchard_rain_barrel():
    ground(2.4, 1.8)
    C((-.2, .3, .55), .48, .42, .95, 'wood', 8)  # rain barrel
    for z in (.28, .82):
        ring((-.2, .3, z), .47, .035, 'darkwood', maj=8, mnr=3)  # barrel hoops
    o = C((-.2, .3, 1.04), .42, .42, .05, 'puddle', 8)  # rainwater surface
    ring((-.3, .22, 1.08), .14, .014, 'puddle2', maj=6, mnr=3)
    L((.28, .3, .18), (.28, .3, 1.5), .04, .036, 'darkwood', 6)  # downspout post
    L((.28, .3, 1.5), (-.1, .3, 1.28), .035, .03, 'copper' if 'copper' in PAL else 'brass', 6)  # spout
    C((.62, -.25, .26), .24, .18, .42, 'ceramic', 6)  # watering can body
    L((.8, -.3, .36), (1.0, -.42, .52), .035, .02, 'ceramic', 5)  # can spout
    ring((.62, -.25, .52), .13, .025, 'brass2', rot=(0, math.pi/2, 0), maj=6, mnr=3)  # handle
    for x, c in ((-.85, 'blossom'), (-.6, 'gold2')):  # flowers drinking nearby
        L((x, -.45, .1), (x, -.45, .42), .018, .012, 'moss', 4)
        S((x, -.47, .5), (.11, .09, .1), c, 0)
    lantern_on_stone(.95, -.62, .8)

PROPS = [('quiet_chorus_moss_bell_arch', quiet_chorus_moss_bell_arch, 'Quiet Chorus moss bell arch: wooden arch with three moss-wrapped quiet bells hanging soft over an open walk-under, blossom puffs, lit lantern'),
         ('hollow_hand_chalk_gatepost', hollow_hand_chalk_gatepost, 'Hollow Hand chalk gatepost: plain stone gatepost with two chalk hands pressed on it (Hollow Hand mark), moss and blossom at the foot, lit lantern'),
         ('listeners_ring_ear_post', listeners_ring_ear_post, 'Listeners ring-of-ears post: round wooden seal sign with a ring of eight small ears (Court of Listeners mark only, no Listener shown), blank notice board, lit lantern'),
         ('chapter_light_lantern_tree', chapter_light_lantern_tree, 'Chapter light lantern tree: small blossom orchard tree carrying a tall lit chapter lantern with two smaller answering lanterns and hanging fruit (chapter ends on a light)'),
         ('chorling_blossom_ring_perch', chorling_blossom_ring_perch, 'Chorling blossom ring perch: open wooden ring on blossom branch posts with cushion and warm song-light resting in it (never caged, no door, no bars), bunting, lit lantern'),
         ('blossom_tea_stall', blossom_tea_stall, 'Blossom tea stall: blossom-pink awning over a counter with teapot and waiting cups, blossom garland, hanging lit lantern'),
         ('frog_whisper_pond_stone', frog_whisper_pond_stone, 'Frog whisper pond stone: round frog sitting on a flat stone beside a little whisper pond basin with lily pad and reeds, lit lantern'),
         ('turtle_whisper_sun_stone', turtle_whisper_sun_stone, 'Turtle whisper sun stone: friendly turtle basking on a broad sun-warmed stone, blossom puff, lit lantern'),
         ('rat_whisper_message_post', rat_whisper_message_post, 'Rat whisper message post: teal message box on a post with a letter going in, little rat postie with satchel beside it (whisper chain letter carrier), lit lantern'),
         ('salamander_whisper_warm_stone', salamander_whisper_warm_stone, 'Salamander whisper warm stone: friendly spotted salamander basking on a warm flat stone with curling tail, blossom puff, lit lantern'),
         ('blossom_sundial', blossom_sundial, 'Blossom sundial: stone pedestal dial ringed with hour blossoms instead of numerals, brass gnomon, stepping stones, lit lantern'),
         ('orchard_rain_barrel', orchard_rain_barrel, 'Orchard rain barrel: hooped wooden rain barrel with rainwater surface and downspout, watering can and flowers nearby, lit lantern')]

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
kit, mat = 'orchard_boughs_batch4', 'OrchardBoughsBatch4Vertex'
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
    dict(kit=kit, generator='tools/build_orchard_boughs_batch4.py',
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
