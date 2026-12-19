"""Underroot batch 3 kit (lean): 12 cozy lumen/brass root-cellar props
complementing underroot_story/underroot_brass/underroot_batch2
without duplicating those kinds. Lean batch: average <=800 tris.
Root-cellar depth: lumen lantern steps, brass pipe chimes, moss
bell niche (Quiet Chorus hint, no reveal), ring-of-ears arch
(Court of Listeners clue), chalk hand ladder (Hollow Hand clue),
lumen bottle crates, preserve bins, brass cistern, chapter-light
lantern stand, tool peg rack, salamander kettle (whisper chain
warm link), open Chorling swing perch (never caged). Cozy
storybook, never grim, no species-coded villains. NEVER
visual-answer open mysteries: no Bell maker/crack, no energy
source, no XII, no Listener, no wall builder, no Chorling
origins. Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_underroot_batch3.py -- [--sheet /abs/sheet.png]
Writes art/models/underroot_batch3/ (+MANIFEST.json). Pack after build:
GLTFPACK=~/workspace/studio-tools/bin/gltfpack python3 tools/pack_kit_glbs.py art/models/underroot_batch3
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
random.seed(121913)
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
    for z, r, cc, h in ((.05, w/2, 'soil', .1), (.115, w/2-.32, 'stone2', .05)):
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

# ---------------- Underroot batch 3 kit (lean, lumen/brass root-cellar) ----------------
def lumen_cellar_lantern_steps():
    ground(2.7, 1.9)
    for i in range(3):  # stone steps descending toward camera, cellar mouth behind
        B((-.25, .42 - i*.36, .52 - i*.18), (1.5, .34, .17), 'stone' if i % 2 else 'stone3')
    B((-.25, .62, .78), (1.7, .18, 1.05), 'darkwood')  # cellar mouth frame back
    B((-.25, .5, .72), (1.3, .1, .8), 'dark')
    for sx in (-1, 1):
        L((-.25+sx*.82, .55, .1), (-.25+sx*.82, .55, 1.42), .05, .04, 'bark', 5)
        S((-.25+sx*.82, .48, 1.5), (.13, .1, .1), 'moss', 0)
    L((-.25, .52, 1.42), (.57, .52, 1.42), .035, .035, 'wood2', 5)
    for sx in (-1, 1):  # step stringers so the descent reads
        L((-.25+sx*.78, .55, .62), (-.25+sx*.78, -.35, .12), .045, .04, 'darkwood', 5)
    lantern(.35, .42, 1.05, .95)  # lit lantern hung over the steps
    for i, x in enumerate((-.72, -.25, .22)):  # lumen glow stones on step edges
        S((x, -.3, .22), (.12, .09, .09), 'teal2' if i % 2 else 'amber', 0)
    lantern_on_stone(1.05, -.55, .85); glowcap(-1.1, .55, .8)

def brass_pipe_chime_rack():
    ground(2.7, 1.9)
    for sx in (-1, 1):
        L((sx*.85, .35, .05), (sx*.85, .35, 1.78), .05, .04, 'darkwood', 5)
        C((sx*.85, .35, .16), .2, .16, .22, 'stone2', 6)
    L((-.92, .35, 1.78), (.92, .35, 1.78), .04, .04, 'brass', 5)
    for i, x in enumerate((-.64, -.32, 0, .32, .64)):  # graduated brass pipes
        h = .95 - abs(i-2)*.14
        C((x, .3, 1.72 - h/2), .075, .075, h, 'brass2' if i % 2 else 'copper2', 6)
        ring((x, .3, 1.72 - h + .06), .08, .018, 'brass', maj=6, mnr=3)
        L((x, .35, 1.78), (x, .32, 1.72), .011, .011, 'rope', 4)
    B((0, .38, .3), (1.7, .5, .42), 'wood')  # low root bench under pipes
    B((0, .34, .54), (1.5, .4, .08), 'cushion2')
    S((-.55, .2, .68), (.16, .12, .1), 'moss', 0)
    lantern_on_stone(-1.08, -.55, .85); tuft(1.1, .6, .9)

def moss_bell_cellar_niche():
    ground(2.6, 1.9)
    B((0, .45, .85), (1.65, .42, 1.7), 'stone2')  # cellar wall block
    B((0, .28, .92), (.95, .3, 1.15), 'dark')  # niche hollow (front)
    C((0, .32, 1.66), .34, .34, .3, 'stone', 7, rot=(math.pi/2, 0, 0))  # arch cap
    L((0, .18, 1.48), (0, .18, 1.3), .013, .013, 'rope', 4)
    C((0, .16, 1.02), .3, .12, .52, 'moss', 7)  # moss-wrapped quiet bell
    ring((0, .16, .8), .28, .045, 'leaf', maj=7, mnr=3)
    S((0, .16, .7), (.07, .07, .09), 'brass2', 0)
    for sx in (-1, 1):
        S((sx*.72, .22, 1.55), (.18, .13, .14), 'moss', 0)
        C((sx*.68, -.18, .2), .2, .16, .3, 'ceramic', 6)  # drip pots
        S((sx*.68, -.18, .38), (.13, .11, .06), 'puddle2', 0)
    lantern_on_stone(-1.02, -.55, .85); glowcap(1.0, .55, .8)

def ring_of_ears_cellar_arch():
    ground(2.9, 1.9)
    for sx in (-1, 1):  # walk-under arch, open centre
        C((sx*1.05, .3, .24), .3, .24, .4, 'stone2', 6)
        L((sx*1.05, .3, .4), (sx*.82, .3, 1.5), .06, .045, 'bark', 5)
        L((sx*.82, .3, 1.5), (sx*.35, .3, 1.86), .045, .035, 'bark', 5)
    L((-.4, .3, 1.88), (.4, .3, 1.88), .035, .035, 'wood2', 5)
    ring((0, .18, 1.45), .42, .045, 'brass', rot=(math.pi/2, 0, 0), maj=8, mnr=3)
    for i in range(8):  # eight small ear shapes around the ring (clue only)
        a = i * math.tau / 8
        x, z = .42*math.cos(a), 1.45 + .42*math.sin(a)
        S((x, .12, z), (.09, .05, .13), 'rose2' if i % 2 else 'cream', 0)
    for x in (-.4, 0, .4):
        C((x, -.25, .14), .3, .26, .08, 'stone3', 6)
    lantern_on_stone(-1.25, -.55, .85); tuft(1.28, .6, .9)

def chalk_hand_cellar_ladder():
    ground(2.6, 1.9)
    B((.25, .5, .9), (1.55, .3, 1.8), 'stone2')  # cellar wall
    for sx in (-1, 1):  # ladder rails leaning on wall
        L((-.55+sx*.3, -.28, .05), (-.55+sx*.3, .32, 1.72), .04, .035, 'wood2', 5)
    for i in range(5):
        t = i / 4
        L((-.85, -.24 + t*.52, .32 + t*1.28), (-.25, -.24 + t*.52, .32 + t*1.28), .028, .028, 'wood', 5)
    # chalk hand print on wall (clue only): palm + fingers, flat white
    S((.62, .32, 1.12), (.17, .05, .2), 'chalk', 0)
    for dx, h in ((-.14, .2), (-.05, .26), (.05, .24), (.14, .17)):
        B((.62+dx, .32, 1.38 + h/2), (.055, .045, h), 'chalk', (0, dx*1.4, 0))
    B((.82, .32, 1.06), (.16, .045, .055), 'chalk', (0, -.7, 0))  # thumb
    C((.68, -.3, .24), .22, .18, .42, 'ceramic', 6)  # chalk bucket
    C((.68, -.3, .47), .19, .19, .05, 'chalk', 6)
    lantern_on_stone(-1.05, -.6, .85); glowcap(1.05, .55, .75)

def lumen_bottle_cellar_crates():
    ground(2.7, 1.9)
    for cx, cz, rot in ((-.55, .28, .06), (.42, .28, -.05), (-.08, .86, .03)):
        B((cx, .28, cz), (.88, .62, .52), 'wood', (0, 0, rot))
        B((cx, -.02, cz), (.8, .06, .4), 'darkwood', (0, 0, rot))  # crate front slat shadow
        for dx in (-.24, 0, .24):  # glowing lumen bottles in crate
            C((cx+dx, .22, cz+.38), .09, .07, .26, 'teal2' if dx else 'amber', 6)
            C((cx+dx, .22, cz+.56), .035, .045, .12, 'teal' if dx else 'amber2', 5)
    S((.85, -.35, .22), (.2, .16, .18), 'moss', 0)
    lantern_on_stone(-1.1, -.58, .85); tuft(1.12, .6, .9)

def root_cellar_preserve_bins():
    ground(2.8, 1.9)
    B((0, .42, .62), (2.0, .55, 1.05), 'wood')  # bin unit
    B((0, .4, 1.2), (2.1, .6, .12), 'darkwood')
    for i, x in enumerate((-.64, 0, .64)):  # three open bins of preserves
        B((x, .08, .78), (.54, .18, .62), 'dark')
        cols = ('orange', 'rose', 'gold2')
        for dx, dz in ((-.13, .92), (.12, .98), (0, .8)):
            S((x+dx, .02, dz), (.13, .1, .12), cols[i], 0)
        L((x, .02, 1.02), (x+.08, -.02, 1.22), .02, .01, 'leaf', 4)  # root-veg tops
    for x in (-.7, -.25, .25, .7):  # preserve jars on top shelf
        C((x, .42, 1.44), .11, .11, .3, 'ceramic' if x < 0 else 'rose2', 6)
        C((x, .42, 1.62), .12, .12, .06, 'brass', 6)
    lantern_on_stone(-1.15, -.58, .85); glowcap(1.15, .55, .8, 'violet')

def brass_lumen_cistern():
    ground(2.7, 1.9)
    C((-.15, .3, .78), .62, .55, 1.35, 'copper', 8)  # cistern tank
    C((-.15, .3, 1.52), .55, .34, .24, 'copper2', 8)
    for z in (.42, .92, 1.32):
        ring((-.15, .3, z), .6 - z*.05, .035, 'brass', maj=8, mnr=3)
    C((-.15, -.28, .62), .07, .07, .3, 'brass2', 6, rot=(math.pi/2, 0, 0))  # tap pipe
    ring((-.15, -.42, .82), .14, .03, 'red', rot=(0, 0, 0), maj=6, mnr=3)  # valve wheel
    C((-.15, -.42, .3), .24, .19, .34, 'wood2', 6)  # bucket under tap
    C((-.15, -.42, .48), .17, .17, .04, 'teal2', 6)  # lumen water surface
    L((.48, .42, .1), (.48, .42, 1.55), .05, .04, 'brass', 5)  # feed pipe
    L((.48, .42, 1.55), (.18, .36, 1.6), .04, .04, 'brass', 5)
    S((.62, -.3, .2), (.18, .14, .15), 'moss', 0)
    lantern_on_stone(-1.1, -.58, .85); tuft(1.1, .6, .9)

def chapter_light_brass_lantern_stand():
    ground(2.6, 1.9)
    C((0, .3, .22), .42, .34, .36, 'stone2', 7)
    L((0, .3, .35), (0, .3, 1.55), .05, .04, 'brass', 6)
    ring((0, .3, .95), .3, .03, 'brass2', maj=7, mnr=3)
    for sx in (-1, 1):  # curving brass arms
        L((0, .3, 1.3), (sx*.42, .26, 1.62), .03, .022, 'brass2', 5)
        lantern(sx*.48, .2, 1.38, .8)
    lantern(0, .18, 1.92, 1.35)  # the big chapter light
    ring((0, .22, 2.34), .24, .028, 'brass', rot=(math.pi/2, 0, 0), maj=7, mnr=3)
    for x in (-.55, .55):
        S((x, -.35, .18), (.13, .1, .11), 'amber2', 0)
    lantern_on_stone(-1.0, -.58, .85); glowcap(1.0, .55, .8)

def root_cellar_tool_peg_rack():
    ground(2.7, 1.9)
    for sx in (-1, 1):
        L((sx*.92, .42, .05), (sx*.92, .42, 1.72), .05, .04, 'darkwood', 5)
    B((0, .44, 1.05), (1.95, .14, 1.25), 'wood')  # peg board
    B((0, .36, 1.05), (1.8, .05, 1.1), 'wood2')
    # hanging tools: spade, trowel, coiled rope, shears (plain shapes)
    L((-.66, .3, 1.42), (-.66, .3, .95), .03, .03, 'wood2', 5)
    C((-.66, .28, .78), .13, .03, .32, 'slate2', 5)
    L((-.22, .3, 1.42), (-.22, .3, 1.1), .025, .025, 'copper2', 5)
    C((-.22, .28, .95), .09, .02, .24, 'brass2', 5)
    ring((.28, .26, 1.12), .2, .045, 'rope', rot=(math.pi/2, 0, 0), maj=7, mnr=3)
    ring((.28, .26, 1.12), .12, .04, 'rope', rot=(math.pi/2, 0, 0), maj=6, mnr=3)
    L((.68, .3, 1.4), (.6, .3, .95), .022, .012, 'slate2', 4)
    L((.68, .3, 1.4), (.78, .3, .95), .022, .012, 'slate2', 4)
    B((0, .3, .28), (1.7, .5, .4), 'wood')  # low crate under rack
    S((-.45, .18, .55), (.16, .12, .1), 'moss', 0)
    lantern_on_stone(-1.1, -.58, .85); tuft(1.12, .6, .9)

def salamander_warm_cellar_kettle():
    ground(2.7, 1.9)
    C((.15, .3, .3), .55, .45, .42, 'stone2', 7)  # hearth stones
    for x, z in ((-.18, .52), (.15, .58), (.45, .5)):
        S((x, .05, z), (.12, .09, .1), 'orange', 0)  # warm ember stones
    C((.15, .28, .82), .34, .26, .42, 'copper', 7)  # kettle body
    C((.15, .28, 1.08), .2, .12, .14, 'copper2', 6)
    L((.44, .24, .82), (.72, .16, 1.02), .06, .03, 'copper2', 5)  # spout
    ring((.15, .28, 1.22), .2, .028, 'darkwood', rot=(0, 0, 0), maj=6, mnr=3)
    x, y, z = -.62, -.05, .34  # salamander warming by the kettle
    S((x, y, z), (.42, .2, .14), 'russet', 0)
    S((x+.42, y-.03, z+.02), (.19, .16, .13), 'russet', 0)
    for sx in (-1, 1):
        S((x+.5, y-.15, z+.08), (.035, .03, .035), 'dark', 0)
        S((x-.2, y+sx*.22, z-.08), (.1, .09, .06), 'orange', 0)
        S((x+.24, y+sx*.22, z-.08), (.1, .09, .06), 'orange', 0)
    for dx in (-.16, .06, .24):
        S((x+dx, y, z+.13), (.055, .045, .04), 'gold2', 0)
    L((x-.36, y+.03, z), (x-.78, y+.22, z-.1), .07, .015, 'russet', 5)
    lantern_on_stone(1.08, -.55, .85); glowcap(-1.08, .55, .8)

def chorling_cellar_swing_perch():
    ground(2.7, 1.9)
    for sx in (-1, 1):  # open A-frame, never caged: no door, no bars
        L((sx*.95, .42, .05), (sx*.55, .38, 1.85), .055, .04, 'bark', 5)
        L((sx*.95, -.05, .05), (sx*.55, .38, 1.85), .045, .035, 'bark', 5)
        C((sx*.95, .2, .15), .22, .17, .22, 'stone2', 6)
    L((-.62, .38, 1.88), (.62, .38, 1.88), .04, .04, 'wood2', 5)
    for sx in (-1, 1):  # swing ropes + open perch seat
        L((sx*.34, .36, 1.88), (sx*.34, .3, 1.02), .014, .014, 'rope', 4)
    B((0, .3, .96), (.85, .42, .09), 'wood2')
    B((0, .28, 1.05), (.68, .34, .1), 'cushion')
    S((0, .18, 1.32), (.15, .12, .18), 'amber', 0)  # warm song-light resting by it
    S((0, .12, 1.38), (.09, .06, .11), 'amber2', 0)
    S((-.62, .3, 1.98), (.16, .12, .12), 'leaf', 0)
    S((.62, .3, 1.98), (.16, .12, .12), 'moss', 0)
    lantern_on_stone(-1.1, -.58, .85); glowcap(1.1, .55, .85)

PROPS = [('lumen_cellar_lantern_steps', lumen_cellar_lantern_steps, 'Lumen cellar lantern steps: stone steps to a root cellar mouth under a hung lit lantern, lumen glow stones on the edges, lit lantern'),
         ('brass_pipe_chime_rack', brass_pipe_chime_rack, 'Brass pipe chime rack: five graduated brass/copper pipes hung over a cushioned root bench, lit lantern'),
         ('moss_bell_cellar_niche', moss_bell_cellar_niche, 'Moss bell cellar niche: moss-wrapped quiet bell in a stone cellar niche over drip pots (Quiet Chorus hint, no reveal), lit lantern'),
         ('ring_of_ears_cellar_arch', ring_of_ears_cellar_arch, 'Ring of ears cellar arch: walk-under root arch carrying a brass ring of eight small ear shapes over stepping stones (Court of Listeners clue, no reveal), lit lantern'),
         ('chalk_hand_cellar_ladder', chalk_hand_cellar_ladder, 'Chalk hand cellar ladder: ladder against a cellar wall with one chalk hand print and chalk bucket (Hollow Hand clue, no reveal), lit lantern'),
         ('lumen_bottle_cellar_crates', lumen_bottle_cellar_crates, 'Lumen bottle cellar crates: stacked crates of glowing teal and amber lumen bottles, lit lantern'),
         ('root_cellar_preserve_bins', root_cellar_preserve_bins, 'Root cellar preserve bins: three open bins of root vegetables and fruit under a shelf of preserve jars, lit lantern'),
         ('brass_lumen_cistern', brass_lumen_cistern, 'Brass lumen cistern: copper cistern with brass bands, red valve wheel, tap and bucket of lumen water, lit lantern'),
         ('chapter_light_brass_lantern_stand', chapter_light_brass_lantern_stand, 'Chapter light brass lantern stand: tall brass stand cradling one big lit lantern between two smaller lanterns (chapter ends on a light), lit lantern'),
         ('root_cellar_tool_peg_rack', root_cellar_tool_peg_rack, 'Root cellar tool peg rack: peg board with spade, trowel, coiled rope and shears over a low crate, lit lantern'),
         ('salamander_warm_cellar_kettle', salamander_warm_cellar_kettle, 'Salamander warm cellar kettle: russet salamander warming beside a copper kettle on ember stones, whisper chain warm link, lit lantern'),
         ('chorling_cellar_swing_perch', chorling_cellar_swing_perch, 'Chorling cellar swing perch: open A-frame swing perch with cushion and warm song-light (never caged, no door, no bars), lit lantern')]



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
kit, mat = 'underroot_batch3', 'UnderrootBatch3Vertex'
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
    dict(kit=kit, generator='tools/build_underroot_batch3.py',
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
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.32, .28, .24, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.42, .36, .3, 1); sc.world = w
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
