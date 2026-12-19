"""Weeping Roots batch 6 kit (lean): 12 cozy rain/root props
complementing weeping_roots_story/batch2/batch3/batch4/batch5
without duplicating those kinds. Lean batch: average <=700 tris,
packed average <=40KB target. Rain over older things under the
village: whisper chain in new forms (frog puddle chorus log, owl
root roost ladder, salamander warm root slab, fox fern letter
hollow, rat rain post bench, turtle moss herb spiral), cabal
motifs (moss bell rain steps Quiet Chorus, chalk hand root cairn
Hollow Hand, ring-of-ears drip well Court of Listeners mark
only, blank centre), Chorling open rain song ring (never caged),
chapter-light drip arch (chapter ends on a light), Morel's spore
tea stand. Cozy storybook, never grim, no species-coded
villains. NEVER visual-answer open mysteries: no Bell
maker/crack, no energy source, no XII, no Listener, no wall
builder, no Chorling origins. Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_weeping_roots_batch6.py -- [--sheet /abs/sheet.png]
Writes art/models/weeping_roots_batch6/ (+MANIFEST.json). Pack after build:
GLTFPACK=~/workspace/studio-tools/bin/gltfpack python3 tools/pack_kit_glbs.py art/models/weeping_roots_batch6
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
random.seed(121906)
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

# ---------------- Weeping Roots batch 6 kit (lean, rain and roots) ----------------
def frog_puddle_chorus_log():
    ground(2.7, 1.9)
    L((-0.95, .3, .34), (.95, .3, .34), .3, .26, 'bark', 7)  # fallen log in the rain
    C((-.97, .3, .34), .28, .28, .06, 'pale', 7, rot=(0, math.pi/2, 0))
    C((.97, .3, .34), .25, .25, .06, 'pale', 7, rot=(0, math.pi/2, 0))
    for x in (-.55, .1, .62):  # moss along the log
        S((x, .18, .6), (.3, .18, .12), 'moss', 0)
    # round frog on the log, whisper chain's first voice in the rain
    x, y, z = -.15, .12, .72
    S((x, y, z), (.34, .28, .27), 'frog', 1)
    S((x, y-.17, z-.08), (.22, .12, .18), 'cream', 0)
    for sx in (-1, 1):
        S((x+sx*.15, y-.1, z+.26), (.09, .08, .09), 'frog2', 0)
        S((x+sx*.15, y-.17, z+.28), (.045, .03, .045), 'dark', 0)
        S((x+sx*.3, y-.12, z-.2), (.13, .16, .09), 'frog', 0)
    sprout(.55, .05, .66, 1.0)
    puddle(-.7, -.55, .4, .26)
    lantern_on_stone(1.05, -.55, .85); tuft(-1.1, .62, .9); glowcap(-.95,-.5,.8)

def owl_root_roost_ladder():
    ground(2.6, 1.9)
    for sx in (-1, 1):  # ladder rails leaning to a roost bar
        L((sx*.34, -.35, .05), (sx*.34, .42, 1.7), .04, .035, 'darkwood', 6)
    for i in range(4):
        t = i / 3
        L((-.34, -.35+.77*t, .3+1.25*t), (.34, -.35+.77*t, .3+1.25*t), .028, .028, 'wood2', 5)
    L((-.72, .42, 1.78), (.72, .42, 1.78), .045, .045, 'bark', 6)  # roost bar
    for sx in (-1, 1):
        S((sx*.72, .42, 1.86), (.15, .12, .12), 'leaf', 0)
    # round owl on the bar, whisper chain's night watch coming off shift
    x, y, z = 0, .34, 2.14
    S((x, y, z), (.3, .26, .36), 'bark', 1)
    S((x, y-.16, z-.06), (.2, .11, .26), 'cream', 0)
    for sx in (-1, 1):
        S((x+sx*.13, y-.2, z+.16), (.1, .05, .1), 'cream', 0)
        S((x+sx*.13, y-.25, z+.16), (.045, .03, .045), 'dark', 0)
        C((x+sx*.17, y, z+.42), .07, .012, .2, 'bark', 5, rot=(0, sx*.25, 0))
        S((x+sx*.3, y+.02, z-.02), (.1, .14, .26), 'wood', 0)
    C((x, y-.27, z+.05), .05, .012, .12, 'gold', 5, rot=(math.pi/2, 0, 0))
    B((.62, -.3, .3), (.5, .4, .34), 'wood')  # crate of blank notes
    B((.62, -.34, .52), (.4, .3, .05), 'cream', (0, 0, .2))
    lantern_on_stone(-1.0, -.55, .85); tuft(1.05, .6, .9)

def salamander_warm_root_slab():
    ground(2.7, 1.9)
    C((0, .25, .22), .85, .72, .36, 'stone3', 7)  # flat warm slab
    C((0, .25, .44), .68, .62, .1, 'pale', 7)
    # salamander stretched in the first sun, whisper chain's warm link
    x, y, z = -.05, .1, .62
    S((x, y, z), (.52, .24, .17), 'orange', 0)
    S((x-.55, y-.05, z+.02), (.24, .2, .16), 'orange', 0)
    for sx in (-1, 1):
        S((x-.62, y-.2, z+.1), (.04, .03, .04), 'dark', 0)
        S((x-.3, y+sx*.26, z-.1), (.12, .1, .07), 'russet', 0)
        S((x+.32, y+sx*.26, z-.1), (.12, .1, .07), 'russet', 0)
    for dx in (-.25, 0, .25):
        S((x+dx, y, z+.16), (.07, .06, .05), 'gold2', 0)  # sunny spots
    L((x+.45, y+.05, z), (x+.95, y+.3, z-.12), .09, .02, 'orange', 6)
    for sx, c in ((-1, 'rose'), (1, 'gold2')):
        sprout(sx*.95, -.35, .12, 1.0); S((sx*.95, -.37, .48), (.11, .09, .1), c, 0)
    for sx in (-1, 1):  # old roots arching over the warm slab
        L((sx*.95, .55, .1), (sx*.45, .45, .75), .07, .05, 'bark', 5)
    puddle(.72, -.62, .34, .22)
    lantern_on_stone(-1.08, -.55, .85); tuft(1.05, .62, .9); glowcap(1.0,-.45,.7,'violet')

def fox_fern_letter_hollow():
    ground(2.6, 1.9)
    C((-.45, .35, .42), .46, .38, .78, 'bark', 7)  # hollow stump cache
    C((-.45, .35, .85), .4, .4, .08, 'pale', 7)
    C((-.45, -.02, .48), .24, .24, .3, 'darkwood', 7, rot=(math.pi/2, 0, 0))  # cache mouth
    B((-.45, -.16, .5), (.34, .04, .24), 'cream', (0, 0, .15))  # blank letter waiting
    B((-.45, -.17, .34), (.3, .04, .2), 'cream', (0, 0, -.1))
    # round fox delivering in the rain, whisper chain's runner
    x, y = .58, -.3
    S((x, y, .4), (.3, .26, .35), 'fox', 0)
    S((x, y-.16, .34), (.19, .11, .25), 'cream', 0)
    S((x, y-.05, .84), (.26, .24, .24), 'fox', 0)
    C((x, y-.3, .76), .11, .03, .24, 'fox2', 6, rot=(math.pi/2, 0, 0))
    B((x-.02, y-.38, .62), (.3, .03, .2), 'cream', (0, 0, .12))  # letter in mouth
    for sx in (-1, 1):
        C((x+sx*.15, y-.02, 1.1), .09, .015, .26, 'fox', 5, rot=(0, sx*.18, 0))
        S((x+sx*.1, y-.24, .9), (.04, .03, .04), 'dark', 0)
        S((x+sx*.2, y-.2, .13), (.11, .14, .08), 'fox', 0)
    L((x+.26, y+.12, .28), (x+.55, y-.02, .16), .12, .08, 'fox', 6)
    S((x+.58, y-.05, .16), (.12, .11, .1), 'cream', 0)
    for i in range(3):  # fern fronds over the hollow
        a = -.5 + i*.5
        L((-.45, .5, .8), (-.45+math.sin(a)*.7, .35, 1.25-abs(a)*.2), .025, .008, 'leaf', 4)
    lantern_on_stone(-1.05, -.55, .85); tuft(.95, .62, .9)

def rat_rain_post_bench():
    ground(2.7, 1.9)
    B((0, .3, .48), (1.5, .5, .09), 'wood2')  # bench seat
    B((0, .52, .85), (1.5, .08, .34), 'wood')  # bench back
    for sx in (-1, 1):
        B((sx*.62, .3, .24), (.1, .42, .42), 'darkwood')
    S((-.48, .28, .78), (.3, .26, .3), 'canvas', 0)  # post sack
    ring((-.48, .28, 1.02), .13, .035, 'rope', maj=7, mnr=3)
    B((-.48, .0, .8), (.3, .04, .22), 'cream', (0, 0, .2))  # blank letter poking out
    # little rat resting on the bench after the rain round
    x, y, z = .42, .18, .78
    S((x, y, z), (.44, .3, .3), 'slate2', 1)
    S((x-.42, y-.04, z+.07), (.23, .2, .2), 'slate2', 1)
    C((x-.5, y-.06, z+.01), .07, .015, .19, 'pink', 5, rot=(0, math.pi/2, 0))
    for sx in (-1, 1):
        S((x-.34, y+sx*.11, z+.19), (.075, .04, .075), 'pink', 0)
    S((x-.44, y-.14, z+.1), (.035, .03, .035), 'dark', 0)
    L((x+.24, y+.07, z-.04), (x+.52, y+.24, z-.24), .03, .01, 'pink', 5)
    drip_chain(-.78, .45, 1.05, 3)
    C((-.78, .45, .18), .2, .15, .12, 'ceramic', 6)  # drip basin
    lantern_on_stone(1.08, -.55, .85); tuft(-1.1, .62, .9); puddle(-.4, -.68, .34, .22)

def turtle_moss_herb_spiral():
    ground(2.8, 1.9)
    for i in range(6):  # herb spiral of little stones
        a = i * .85
        r = .28 + i * .11
        x, y = -.45 + r*math.cos(a), .25 + r*math.sin(a)*.7
        C((x, y, .16+i*.03), .15, .12, .14+i*.05, 'stone3', 6)
        if i % 2 == 0:
            sprout(x, y, .26+i*.05, .8)
    # turtle ambling past the herbs, whisper chain's steady link
    x, y = .72, -.3
    S((x, y, .42), (.52, .4, .3), 'shell', 1)
    S((x, y, .56), (.38, .28, .2), 'shell2', 1)
    B((x-.05, y+.05, .72), (.26, .22, .05), 'moss', (0, 0, .3))
    S((x-.58, y-.12, .36), (.22, .19, .18), 'frog2', 1)
    for sx in (-1, 1):
        S((x-.66, y-.28, .44), (.04, .03, .04), 'dark', 0)
        S((x-.32, y-.3, .16), (.13, .12, .1), 'frog2', 0) if sx < 0 else S((x+.34, y-.3, .16), (.13, .12, .1), 'frog2', 0)
    sprout(x+.1, y, .74, .9)
    lantern_on_stone(-1.12, -.55, .85); glowcap(1.12, .55, .9); tuft(1.0,-.5,.8)

def moss_bell_rain_steps():
    ground(2.7, 1.9)
    for i, (w, z) in enumerate(((1.7, .16), (1.35, .42), (1.0, .68))):  # shrine steps
        B((0, .38-i*.16, z), (w, .62, .26), 'stone3' if i % 2 else 'stone')
    for sx in (-1, 1):
        L((sx*.72, .42, .05), (sx*.72, .42, 1.95), .05, .042, 'darkwood', 6)
        S((sx*.72, .36, 1.7), (.15, .12, .14), 'moss', 0)
    L((-.8, .42, 1.9), (.8, .42, 1.9), .04, .04, 'wood2', 6)
    for i, x in enumerate((-.45, 0, .45)):  # moss bells over the steps (Quiet Chorus)
        L((x, .4, 1.9), (x, .4, 1.66), .014, .014, 'rope', 4)
        C((x, .38, 1.42), .24, .1, .44, 'moss' if i % 2 else 'grass', 7)
        ring((x, .38, 1.23), .22, .04, 'leaf', maj=7, mnr=3)
        S((x, .38, 1.15), (.06, .06, .08), 'brass2', 0)
    for x in (-.22, .22):
        drip_chain(x, .3, 1.85, 3)
    for x, c in ((-.55, 'rose'), (0, 'gold2'), (.55, 'heather2')):
        S((x, -.28, .2), (.13, .11, .1), c, 0)  # rain flowers left on the path
    lantern_on_stone(-1.08, -.55, .85); tuft(1.08, .62, .9)

def chalk_hand_root_cairn():
    ground(2.6, 1.9)
    C((0, .3, .3), .5, .42, .5, 'stone2', 7)  # milestone base
    B((0, .28, .95), (.62, .42, .95), 'slate')  # upright milestone, dark so chalk reads
    C((0, .28, 1.5), .34, .2, .22, 'stone', 6)  # rounded cap
    S((0, .28, 1.66), (.15, .13, .12), 'moss', 0)
    # one chalk hand pressed on the face (Hollow Hand mark, plain chalk)
    cx, cz, s = 0, .92, 1.0
    B((cx, .05, cz), (.32*s, .05, .38*s), 'chalk', (0, 0, .1))
    for i, dx in enumerate((-.14, -.05, .05, .14)):
        h = (.32 - abs(i-1.5)*.05) * s
        B((cx+dx*s, .05, cz+.19*s+h/2), (.065*s, .05, h), 'chalk', (0, 0, dx*.8))
    B((cx+.23*s, .05, cz+.02), (.065*s, .05, .24*s), 'chalk', (0, 0, -.8))
    L((-.55, .45, .12), (.4, -.05, .3), .06, .04, 'bark', 5)  # old root over the cairn base
    for sx in (-1, 1):
        C((sx*.72, -.15, .2), .24, .19, .28, 'stone3', 6)
        heather(sx*.95, .6, 2)
    lantern_on_stone(-1.0, -.58, .85); puddle(.62, -.62, .34, .22)

def ring_of_ears_drip_well():
    ground(2.7, 1.9)
    C((0, .28, .34), .62, .55, .6, 'stone', 7)  # round well wall
    C((0, .28, .66), .5, .5, .06, 'puddle', 7)  # rain water inside
    ring((0, .28, .68), .58, .05, 'stone3', maj=7, mnr=3)
    for sx in (-1, 1):
        L((sx*.78, .35, .05), (sx*.78, .35, 1.8), .05, .042, 'darkwood', 6)
    L((-.86, .35, 1.76), (.86, .35, 1.76), .04, .04, 'wood2', 6)
    ring((0, .3, 1.28), .42, .045, 'wood2', rot=(math.pi/2, 0, 0), maj=9, mnr=3)  # seal ring over well
    for i in range(8):  # little ears around the ring (Court of Listeners mark only)
        a = i * math.tau / 8 + .2
        x, z = .38*math.cos(a), 1.28 + .38*math.sin(a)
        C((x, .22, z), .07, .016, .14, 'cream', 5, rot=(0, -a+math.pi/2, 0))
        C((x, .19, z), .033, .008, .085, 'rose2', 5, rot=(0, -a+math.pi/2, 0))
    drip_chain(0, .3, 1.72, 3)  # rain chain dripping into the well, blank centre
    C((.62, -.3, .24), .2, .15, .34, 'wood', 6)  # bucket beside the well
    ring((.62, -.3, .44), .17, .025, 'brass', rot=(math.pi/2, 0, 0), maj=7, mnr=3)
    lantern_on_stone(-1.05, -.55, .85); tuft(1.08, .62, .9)

def chorling_rain_song_ring():
    ground(2.6, 1.9)
    C((0, .3, .3), .5, .42, .52, 'bark', 7)  # broad stump
    C((0, .3, .59), .44, .44, .08, 'pale', 7)
    ring((0, .26, 1.52), .6, .055, 'teal2', rot=(math.pi/2, 0, 0), maj=8, mnr=3)  # open rain ring, never caged
    ring((0, .26, 1.52), .46, .035, 'puddle2', rot=(math.pi/2, 0, 0), maj=8, mnr=3)
    for i in range(6):  # droplet beads on the open ring
        a = i * math.tau / 6 + .3
        x, z = .72*math.cos(a), 1.52 + .72*math.sin(a)
        C((x, .26, z), .055, .012, .2, 'puddle', 5, rot=(0, -a+math.pi/2, 0))
    for sx in (-1, 1):
        L((sx*.38, .3, .6), (sx*.52, .3, 1.28), .035, .03, 'bark', 5)
        S((sx*.55, .3, 1.34), (.14, .11, .11), 'leaf', 0)
    S((0, .2, 1.12), (.17, .14, .2), 'amber', 0)  # warm song-light resting in ring
    S((0, .14, 1.17), (.1, .07, .12), 'amber2', 0)
    B((0, .28, .9), (.52, .32, .07), 'cushion2')
    lantern_on_stone(1.0, -.55, .85); glowcap(-1.02, .5, .85); puddle(-.6, -.66, .34, .22)

def chapter_light_drip_arch():
    ground(3.4, 1.9)
    for sx in (-1, 1):  # arch feet, walk-under stays open
        C((sx*1.35, .3, .24), .36, .29, .42, 'stone2', 7)
        L((sx*1.35, .3, .42), (sx*1.35, .3, 1.85), .055, .045, 'darkwood', 6)
        S((sx*1.35, .24, 1.55), (.15, .12, .14), 'moss', 0)
        drip_chain(sx*1.18, .18, 1.8, 3)
    L((-1.42, .3, 1.88), (1.42, .3, 1.88), .045, .045, 'wood2', 6)  # arch beam
    lantern(0, .24, 1.42, 1.25)  # the chapter light, hanging centre
    L((0, .28, 1.88), (0, .26, 1.78), .014, .014, 'rope', 4)
    for sx in (-1, 1):
        lantern(sx*.68, .24, 1.52, .8)
    for x in (-.45, 0, .45):
        C((x, -.25, .14), .3, .26, .08, 'stone3', 6)  # stepping stones through
    tuft(-1.45, .68, .9); tuft(1.45, .68, .9); glowcap(-1.4,-.5,.75)

def morel_spore_tea_stand():
    ground(2.8, 1.9)
    C((0, .38, .85), .34, .46, 1.6, 'cream', 7)  # morel stem the stand grows from
    C((0, .38, 1.82), .95, .3, .55, 'russet', 8)  # morel cap canopy, rain shedding off
    ring((0, .38, 1.58), .88, .06, 'orange', maj=8, mnr=3)
    for i in range(5):  # pale spore spots on the cap
        a = i * 1.26
        S((.55*math.cos(a), .38+.45*math.sin(a), 1.98-abs(math.sin(a))*.12), (.11, .09, .06), 'cream', 0)
    B((0, -.18, .62), (1.5, .5, .09), 'wood2')  # tea counter
    for sx in (-1, 1):
        B((sx*.62, -.18, .3), (.1, .42, .55), 'darkwood')
    S((-.42, -.2, .85), (.2, .17, .18), 'teal', 0)  # teapot
    C((-.62, -.28, .88), .05, .02, .18, 'teal2', 5, rot=(0, .9, 0))
    ring((-.42, -.2, 1.05), .1, .025, 'brass', rot=(math.pi/2, 0, 0), maj=6, mnr=3)
    for x, c in ((.05, 'rose'), (.38, 'ceramic')):  # two cups waiting
        C((x, -.28, .74), .09, .06, .12, c, 6)
    B((.68, -.15, .82), (.34, .3, .3), 'canvas')  # sack of dried spores/herbs
    drip_chain(.82, .1, 1.55, 3)  # rain chain off the cap edge
    C((.82, .1, .16), .2, .15, .12, 'ceramic', 6)  # drip basin under it
    lantern_on_stone(-1.08, -.55, .85); glowcap(1.05, .6, .8, 'violet'); tuft(-1.1, .6, .9)

PROPS = [('frog_puddle_chorus_log', frog_puddle_chorus_log, 'Frog puddle chorus log: round frog on a mossy fallen log by a puddle in the rain, whisper chain first voice, lit lantern'),
         ('owl_root_roost_ladder', owl_root_roost_ladder, 'Owl root roost ladder: round owl on a root roost bar over a ladder and crate of blank notes, whisper chain night watch, lit lantern'),
         ('salamander_warm_root_slab', salamander_warm_root_slab, 'Salamander warm root slab: orange salamander stretched on a flat warm stone slab under old root arcs, whisper chain warm link, lit lantern'),
         ('fox_fern_letter_hollow', fox_fern_letter_hollow, 'Fox fern letter hollow: round fox with a blank letter at a fern-shaded hollow stump, whisper chain runner, lit lantern'),
         ('rat_rain_post_bench', rat_rain_post_bench, 'Rat rain post bench: little rat resting on a bench beside a post sack of blank letters and a rain-chain drip basin, whisper chain carrier, lit lantern'),
         ('turtle_moss_herb_spiral', turtle_moss_herb_spiral, 'Turtle moss herb spiral: turtle ambling past a spiral of mossy herb stones, whisper chain steady link, lit lantern'),
         ('moss_bell_rain_steps', moss_bell_rain_steps, 'Moss bell rain steps: three moss-wrapped quiet bells over stone steps with rain chains between (Quiet Chorus), lit lantern'),
         ('chalk_hand_root_cairn', chalk_hand_root_cairn, 'Chalk hand root cairn: upright root-wrapped cairn stone bearing one chalk hand (Hollow Hand mark), moss cap, lit lantern'),
         ('ring_of_ears_drip_well', ring_of_ears_drip_well, 'Ring-of-ears drip well: round well with a standing seal ring of eight small ears and a rain chain dripping into its blank centre (Court of Listeners mark only), lit lantern'),
         ('chorling_rain_song_ring', chorling_rain_song_ring, 'Chorling rain song ring: open teal rain ring on a broad stump with cushion and warm song-light resting in it (never caged, no door, no bars), lit lantern'),
         ('chapter_light_drip_arch', chapter_light_drip_arch, 'Chapter-light drip arch: walk-under wooden arch with a big lit lantern hanging centre, rain chains at the feet and stepping stones through (chapter ends on a light)'),
         ('morel_spore_tea_stand', morel_spore_tea_stand, 'Morel spore tea stand: tea counter under a big morel cap canopy with teapot, cups, herb sack and a rain chain dripping into a basin, lit lantern')]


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
kit, mat = 'weeping_roots_batch6', 'WeepingRootsBatch6Vertex'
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
    dict(kit=kit, generator='tools/build_weeping_roots_batch6.py',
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
