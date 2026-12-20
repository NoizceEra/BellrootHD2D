"""Rimeshelf batch 3 kit (lean): 12 cozy snow-day props complementing
rimeshelf_story and rimeshelf_batch2 without duplicating those kinds
(frost bell post, ice lantern, snow cairn, chime frame, sled bench,
snowshoe rack, wool line, kettle hearth, Chorling snow perch already
exist there). Lean batch: average <=850 tris. Cozy storybook, never
grim: a snow-figure pair, mittens drying, a frost-bell garland arch,
whisper jars (sounds stay in ice; plain sealed keepsake jars, no
claim about what is inside), an open owl whisper roost (chain of
whispers), a cocoa sled cart, an ice-skate bench, path-sand barrels,
an aurora lookout, an icicle-harvest ladder, a seed-bell feeder and
an open Chorling snow swing (never caged). Every chapter ends on a
light: lit lanterns throughout. NEVER visual-answer open mysteries:
no Bell maker/crack, no energy source, no XII, no Listener, no wall
builder, no Chorling origins. No species-coded villains.
Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_rimeshelf_batch3.py -- [--sheet /abs/sheet.png]
Writes art/models/rimeshelf_batch3/ (+MANIFEST.json).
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
random.seed(121900)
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

# ---------------- Rimeshelf batch 3 kit (lean) ----------------
def snow_figure_pair():
    ground(2.6, 1.9)
    # tall figure with scarf + carrot nose, small figure beside
    for x, s, scarf in ((-.38, 1.0, 'cushion'), (.52, .62, 'teal2')):
        S((x, .18, .42*s+.08), (.44*s, .4*s, .4*s), 'snow', 1)
        S((x, .18, .98*s+.08), (.32*s, .3*s, .3*s), 'snow', 1)
        S((x, .18, 1.42*s+.08), (.23*s, .21*s, .22*s), 'snow2', 1)
        C((x, -.08*s, 1.42*s+.08), .05*s, .008, .26*s, 'orange', 6, rot=(math.pi/2, 0, 0))
        for sx in (-1, 1):
            B((x+sx*.09*s, -.02*s, 1.5*s+.08), (.055*s, .04*s, .055*s), 'dark')
            L((x+sx*.3*s, .18, 1.05*s+.08), (x+sx*.72*s, .1, 1.38*s+.08), .028*s, .014*s, 'bark', 5)
        ring((x, .18, 1.24*s+.08), .2*s, .055*s, scarf, maj=7, mnr=3)
        B((x+.16*s, -.02*s, 1.02*s+.08), (.13*s, .04*s, .34*s), scarf, (0, 0, .12))
        for dz in (.9, 1.08):
            B((x, -.1*s, dz*s+.08), (.06*s, .04*s, .06*s), 'dark')
    C((-.38, .18, 1.72), .3, .3, .05, 'slate', 6)      # hat brim + top
    C((-.38, .18, 1.88), .19, .17, .28, 'slate', 6)
    ring((-.38, .18, 1.78), .19, .03, 'cushion', maj=7, mnr=3)
    for i, x in enumerate((-.95, -0.7, .95)):            # snowballs ready
        S((x, -.55, .24), (.15, .14, .14), 'snow', 0)
    lantern_on_snow(1.02, -.5, .85); pine_sprig(-1.08, .58, .9)

def mitten_drying_tree():
    ground(2.5, 1.8)
    L((0, .25, .05), (.05, .25, 1.75), .07, .05, 'bark', 6)
    C((0, .25, .14), .3, .23, .24, 'stone2', 6)
    snowcap(.05, .25, 1.82, .22)
    cols = ('cushion', 'teal2', 'gold2', 'heather2', 'rose', 'ceramic')
    branches = [((.05, .25, 1.55), (.78, .18, 1.78)), ((.05, .25, 1.35), (-.72, .18, 1.6)),
                ((.05, .25, 1.12), (.66, .18, 1.28)), ((.05, .25, .92), (-.6, .18, 1.08))]
    k = 0
    for bi, (a, b) in enumerate(branches):
        L(a, b, .04, .026, 'wood', 6)
        snowcap(b[0], b[1], b[2]+.05, .14)
        for t in ((.55, .92) if bi % 2 == 0 else (.92,)):  # mittens drying
            x = a[0] + (b[0]-a[0])*t; z = a[2] + (b[2]-a[2])*t
            c = cols[k % len(cols)]; k += 1
            L((x, .16, z), (x, .16, z-.14), .012, .012, 'rope', 4)
            S((x, .16, z-.3), (.11, .055, .16), c, 0)          # mitten body
            B((x+.1, .16, z-.34), (.09, .08, .15), c, (0, 0, -.4))  # thumb
            B((x, .16, z-.16), (.2, .09, .07), 'cream')         # cuff
    lantern_on_snow(.92, -.52, .85); pine_sprig(-1.0, .55, .85)
    S((-.72, -.58, .2), (.24, .2, .16), 'snow', 0)

def frost_bell_garland_arch():
    ground(3.0, 1.9)
    for sx in (-1, 1):
        L((sx*1.15, .25, .05), (sx*1.15, .25, 2.05), .06, .048, 'darkwood', 6)
        C((sx*1.15, .25, .14), .25, .19, .24, 'stone2', 6)
        snowcap(sx*1.15, .25, 2.12, .2)
        for z in (.7, 1.25):  # pine garland wraps on posts
            ring((sx*1.15, .25, z), .1, .045, 'pine', maj=7, mnr=3)
            B((sx*1.15-.1, .16, z), (.09, .08, .09), 'rose', (0, 0, .5))
    L((-1.28, .25, 2.02), (1.28, .25, 2.02), .05, .05, 'darkwood', 6)
    snowcap(0, .25, 2.08, .32)
    for i, x in enumerate((-.85, -.42, 0, .42, .85)):  # frost bells on garland
        z = 1.86 - .1*math.cos(x*1.6)
        L((x, .22, 2.0), (x, .22, z+.14), .012, .012, 'rope', 4)
        bell(x, .22, z, 1.0 if i % 2 else 1.25, 'ice2' if i % 2 else 'brass2')
    bunting((-1.15, .18, 1.62), (1.15, .18, 1.62), 4)
    for x in (-.45, 0, .45):
        C((x, -.38, .15), .3, .26, .1, 'stone3', 6)
        snowcap(x, -.38, .21, .2)
    lantern_on_snow(-1.28, -.55, .85); lantern_on_snow(1.28, -.55, .85)

def whisper_jar_shelf():
    ground(2.5, 1.8)
    for sx in (-1, 1):
        B((sx*.82, .3, .98), (.1, .34, 1.86), 'darkwood')
        C((sx*.82, .3, .12), .2, .15, .16, 'stone2', 6)
    for z in (.42, .98, 1.54):
        B((0, .3, z), (1.78, .4, .07), 'wood2')
    B((0, .3, 2.02), (1.9, .52, .08), 'slate', (math.radians(10), 0, 0))
    snowcap(0, .3, 2.1, .36)
    jars = ((-0.58, .46, 'ice2'), (-0.18, .46, 'heather2'), (.24, .46, 'ice'),
            (-0.42, 1.02, 'amber2'), (0.02, 1.02, 'teal2'), (.46, 1.02, 'rose2'),
            (-0.3, 1.58, 'snow'), (.18, 1.58, 'ice3'))
    for x, z, c in jars:  # sealed keepsake jars, plain coloured glass
        C((x, .28, z+.17), .14, .115, .3, c, 6)
        C((x, .28, z+.35), .12, .13, .06, 'wood', 6)
        S((x, .2, z+.18), (.07, .05, .09), 'snow', 0)
    bell(.68, .24, 1.72, .9)  # small frost bell hung at shelf end
    lantern_on_snow(.95, -.5, .85); pine_sprig(-1.02, .55, .85)

def owl_whisper_roost():
    ground(2.6, 1.9)
    L((-.15, .3, .05), (-.08, .3, 1.55), .075, .055, 'bark', 6)
    C((-.15, .3, .14), .32, .25, .24, 'stone2', 6)
    L((-.08, .3, 1.45), (.72, .22, 1.82), .045, .03, 'wood', 6)   # open roost branch
    L((-.08, .3, 1.22), (-.78, .24, 1.55), .04, .028, 'wood2', 6)
    snowcap(.72, .22, 1.88, .18); snowcap(-.78, .24, 1.6, .15)
    # two round owls waiting to pass a whisper along (chain of whispers)
    for x, z, c, belly in ((.38, 1.98, 'plum', 'cream'), (-.52, 1.68, 'slate', 'snow2')):
        S((x, .2, z), (.21, .18, .26), c, 1)
        S((x, .05, z-.05), (.15, .07, .18), belly, 0)
        for sx in (-1, 1):
            C((x+sx*.13, .2, z+.28), .05, .01, .14, c, 5)          # ear tufts
            S((x+sx*.08, .03, z+.1), (.055, .03, .055), 'amber2', 0)
            S((x+sx*.08, .01, z+.1), (.028, .02, .028), 'dark', 0)
            L((x+sx*.07, .18, z-.24), (x+sx*.07, .18, z-.32), .018, .014, 'gold', 4)
        C((x, .02, z+.02), .035, .008, .07, 'orange', 5, rot=(math.pi/2, 0, 0))
    C((.05, .14, 1.62), .13, .1, .09, 'pine', 6)  # wreath between them
    B((.05, .06, 1.55), (.08, .07, .08), 'rose', (0, 0, .5))
    lantern_on_snow(.95, -.52, .85); pine_sprig(-1.05, .58, .9)

def cocoa_sled_cart():
    ground(2.8, 2.0)
    for sx in (-1, 1):  # sled runners with curled fronts
        L((sx*.62, -.75, .16), (sx*.62, .62, .16), .04, .04, 'darkwood', 6)
        L((sx*.62, -.75, .16), (sx*.62, -1.0, .42), .04, .03, 'darkwood', 6)
        for y in (-.45, .35):
            L((sx*.62, y, .16), (sx*.62, y, .55), .035, .032, 'wood', 6)
    B((0, -.05, .62), (1.6, 1.15, .1), 'wood2')          # sled deck
    B((0, .42, .95), (1.5, .1, .6), 'teal')              # back board
    snowcap(0, .42, 1.28, .34)
    S((-.4, -.1, .92), (.26, .22, .24), 'copper', 0)     # cocoa urn
    C((-.4, -.1, 1.18), .11, .14, .09, 'copper2', 6)
    L((-.62, -.18, .95), (-.86, -.3, 1.1), .035, .02, 'copper', 6)
    ring((-.4, -.1, 1.3), .13, .02, 'darkwood', rot=(0, math.pi/2, 0), maj=7, mnr=3)
    for x, c in ((.18, 'cream'), (.52, 'rose2')):         # steaming mugs
        C((x, -.28, .76), .11, .085, .14, c, 6)
        C((x, -.28, .84), .095, .095, .025, 'russet', 6)
        L((x, -.28, .88), (x+.06, -.28, 1.1), .014, .008, 'snow', 4)
    C((.62, .18, .8), .17, .13, .24, 'ceramic', 6)       # marshmallow jar
    S((.62, .18, .95), (.11, .1, .07), 'cream', 0)
    bunting((-0.72, .36, 1.22), (.72, .36, 1.22), 4)
    lantern(.92, -.55, .62, .85)
    L((.92, -.55, .95), (.78, -.3, .72), .016, .016, 'darkwood', 5)
    pine_sprig(-1.12, .6, .85)

def ice_skate_bench():
    ground(2.7, 1.9)
    B((0, .18, .58), (1.9, .55, .1), 'wood2')
    snowcap(-.55, .18, .66, .3)
    for sx in (-1, 1):
        B((sx*.8, .18, .28), (.11, .48, .56), 'darkwood')
    B((0, .48, .95), (1.9, .08, .34), 'wood')            # backrest
    for sx in (-1, 1):
        B((sx*.82, .46, .78), (.09, .09, .5), 'darkwood')
    for i, x in enumerate((-.42, .05, .52)):             # skates lined up
        c = ('cushion', 'teal', 'plum')[i]
        B((x, -.02, .72), (.34, .13, .12), c, (0, 0, .06))       # boot
        B((x-.1, -.02, .84), (.15, .13, .16), c)
        B((x, -.02, .645), (.4, .03, .03), 'ice2')               # blade
        L((x+.2, -.02, .7), (x+.3, -.02, .92), .012, .012, 'cream', 4)  # lace
    C((-.78, -.5, .32), .3, .24, .42, 'rope', 6)         # basket of spare laces/socks
    S((-.78, -.5, .56), (.19, .16, .11), 'heather2', 0)
    lantern_on_snow(1.05, -.52, .85); pine_sprig(1.12, .6, .85)
    S((.55, -.62, .18), (.3, .24, .13), 'ice', 0)        # little ice patch

def path_sand_barrel_set():
    ground(2.6, 1.9)
    for x, y, s in ((-.55, .3, 1.0), (.38, .38, .82)):
        C((x, y, .42*s+.08), .42*s, .36*s, .84*s, 'wood', 7)     # barrel
        for z in (.3, .72):
            ring((x, y, z*s+.08), .42*s, .03*s, 'darkwood', maj=8, mnr=3)
        S((x, y, .86*s+.08), (.34*s, .3*s, .12*s), 'sand', 0)    # sand heap
    L((-.55, .1, .95), (-.2, -.25, 1.18), .025, .02, 'wood2', 5)  # scoop handle
    C((-.62, .14, .92), .13, .08, .1, 'brass', 6)                 # scoop cup
    B((.85, -.15, .5), (.09, .5, .85), 'darkwood', (0, 0, -.18))  # snow shovel leaning
    B((.72, -.15, .18), (.34, .44, .06), 'ceramic', (0, 0, -.18))
    for i, (x, y) in enumerate(((-.15, -.62), (.3, -.72), (.68, -.58))):
        C((x, y, .15), .26, .22, .09, 'stone3', 6)                # sanded stepping stones
        S((x, y, .2), (.16, .13, .04), 'sand', 0)
    lantern_on_snow(-1.02, -.52, .85); pine_sprig(1.05, .6, .85)

def aurora_lookout_stand():
    ground(2.7, 1.9)
    for sx in (-1, 1):
        for sy in (-1, 1):
            L((sx*.72, .1+sy*.42, .05), (sx*.6, .1+sy*.34, 1.05), .045, .04, 'darkwood', 6)
    B((0, .1, 1.12), (1.6, .95, .1), 'wood2')            # lookout deck
    snowcap(-.45, .1, 1.2, .3)
    for sx in (-1, 1):                                    # rail posts + rail
        L((sx*.72, -.32, 1.15), (sx*.72, -.32, 1.62), .032, .028, 'wood', 6)
    L((-.72, -.32, 1.58), (.72, -.32, 1.58), .028, .028, 'wood', 6)
    # brass telescope aimed up at the sky (plain watching, no claim)
    L((.28, .18, 1.18), (.28, .18, 1.62), .04, .035, 'darkwood', 6)
    L((.1, .3, 1.58), (.52, -.28, 2.02), .09, .065, 'brass', 6)
    L((.52, -.28, 2.02), (.6, -.4, 2.1), .07, .075, 'brass2', 6)
    ring((.3, .02, 1.8), .085, .02, 'copper', rot=(math.radians(52), 0, 0), maj=7, mnr=3)
    # blank star-chart board with dot stars only, nothing written
    B((-.52, -.05, 1.48), (.52, .05, .62), 'slate', (math.radians(-12), 0, 0))
    for dx, dz in ((-.14, .16), (.02, .2), (.14, .05), (-.05, -.08), (.1, -.16)):
        B((-.52+dx, -.09, 1.48+dz), (.05, .03, .05), 'amber2', (0, 0, .5))
    for i, (x, c) in enumerate(((-.55, 'aurora'), (0, 'aurora2'), (.55, 'aurora'))):
        B((x, .52, 2.05+.12*math.sin(i*2.1)), (.62, .04, .16), c, (0, 0, .18-.18*i))
    lantern_on_snow(1.05, -.55, .85); pine_sprig(-1.1, .6, .85)

def icicle_harvest_ladder():
    ground(2.6, 1.9)
    # ice ledge with hanging icicles, ladder leaning to it, bucket below
    B((.35, .48, 1.55), (1.7, .55, .5), 'ice3')
    B((.35, .42, 1.86), (1.8, .62, .16), 'snow')
    B((.95, .48, .75), (.55, .5, 1.5), 'ice')
    for i, x in enumerate((-.25, .12, .5, .85)):
        h = .55 + .18*((i*7) % 3)/2
        C((x, .3, 1.3-h/2), .008, .075, h, 'ice2', 6)
    for sx in (-1, 1):
        L((-.62+sx*.26, -.55, .06), (-.62+sx*.26, .28, 1.95), .04, .035, 'wood', 6)
    for i in range(5):
        t = .14 + i*.19
        y = -.55 + .83*t; z = .06 + 1.89*t
        L((-.88, y, z), (-.36, y, z), .026, .026, 'wood2', 5)
    snowcap(-.62, .28, 2.0, .3)
    C((.28, -.5, .34), .32, .25, .52, 'ceramic', 7)      # bucket of harvested icicles
    ring((.28, -.5, .62), .31, .03, 'darkwood', maj=8, mnr=3)
    for dx, tilt in ((-.12, -.2), (.05, .1), (.16, .28)):
        C((.28+dx, -.5, .88), .01, .055, .55, 'ice2', 6, rot=(0, tilt, 0))
    lantern_on_snow(1.05, -.55, .85); pine_sprig(-1.1, .6, .85)

def seed_bell_feeder_post():
    ground(2.5, 1.8)
    L((0, .28, .05), (0, .28, 1.95), .055, .045, 'darkwood', 6)
    C((0, .28, .13), .26, .2, .2, 'stone2', 6)
    L((-.62, .28, 1.88), (.62, .28, 1.88), .035, .035, 'wood', 6)  # crossbar
    snowcap(0, .28, 1.98, .34)
    for x in (-.45, 0, .45):  # seed bells hanging for winter birds
        L((x, .24, 1.88), (x, .24, 1.66), .011, .011, 'rope', 4)
        C((x, .24, 1.48), .17, .09, .34, 'seed', 6)
        ring((x, .24, 1.33), .16, .03, 'wood2', maj=7, mnr=3)
        L((x-.2, .2, 1.3), (x+.2, .2, 1.3), .018, .018, 'wood2', 5)  # perch dowel
    # two small round birds at the feeder
    for x, z, c in ((-.45, 1.42, 'ceramic'), (.45, 1.42, 'rose')):
        S((x+.14, .14, z), (.11, .1, .13), c, 0)
        S((x+.14, .06, z-.03), (.08, .045, .09), 'cream', 0)
        C((x+.14, -.02, z+.06), .025, .006, .06, 'orange', 5, rot=(math.pi/2, 0, 0))
        L((x+.14, .24, z-.05), (x+.2, .36, z-.18), .03, .012, c, 4)
    C((-.72, -.5, .3), .3, .24, .4, 'rope', 6)           # seed sack basket
    S((-.72, -.5, .53), (.2, .17, .1), 'seed', 0)
    lantern_on_snow(.95, -.52, .85); pine_sprig(-1.0, .58, .85)

def chorling_snow_swing():
    ground(2.7, 1.9)
    L((-.85, .3, .05), (-.7, .3, 1.95), .06, .048, 'bark', 6)   # open frame, never caged
    L((.85, .3, .05), (.7, .3, 1.95), .06, .048, 'bark', 6)
    L((-.78, .3, 1.92), (.78, .3, 1.92), .045, .045, 'wood', 6)
    snowcap(0, .3, 1.98, .34)
    for sx in (-1, 1):
        C((sx*.85, .3, .13), .24, .18, .2, 'stone2', 6)
        C((sx*.78, .3, 1.55), .12, .09, .15, 'pine', 6)
        B((sx*.78, .2, 1.48), (.08, .07, .08), 'rose', (0, 0, .5))
    for sx in (-1, 1):  # swing ropes + seat, open on every side
        L((sx*.34, .28, 1.9), (sx*.34, .1, 1.02), .014, .014, 'rope', 4)
    B((0, .1, .96), (.85, .34, .07), 'wood2')
    snowcap(-.18, .1, 1.02, .26)
    S((.16, .06, 1.14), (.13, .11, .15), 'amber', 0)     # warm song-light resting
    S((.16, .02, 1.17), (.075, .065, .09), 'amber2', 0)
    bell(-.62, .22, 1.68, .85, 'ice2')                   # frost bell on frame
    L((-.62, .26, 1.92), (-.62, .24, 1.82), .011, .011, 'rope', 4)
    lantern_on_snow(1.05, -.55, .85); pine_sprig(-1.12, .6, .85)
    S((-.6, -.6, .2), (.26, .22, .15), 'snow', 0)

PROPS = [('snow_figure_pair', snow_figure_pair, 'Snow-figure pair: tall snow figure in slate hat and cushion scarf with carrot nose and stick arms beside a small teal-scarfed figure, snowballs ready, lit lantern'),
         ('mitten_drying_tree', mitten_drying_tree, 'Mitten drying tree: bare branch tree with eight coloured mittens with cream cuffs hung to dry on its branches, snow caps, lit lantern'),
         ('frost_bell_garland_arch', frost_bell_garland_arch, 'Frost-bell garland arch: two darkwood posts with pine garland wraps and a crossbeam hung with five frost and brass bells, bunting, stepping stones, lit lanterns both sides (walk-under stays open)'),
         ('whisper_jar_shelf', whisper_jar_shelf, 'Whisper jar shelf: three-shelf darkwood stand under a snow-capped slate cap holding eight sealed keepsake jars of plain coloured glass (sounds stay in ice; no claim about contents), small frost bell, lit lantern'),
         ('owl_whisper_roost', owl_whisper_roost, 'Owl whisper roost: open branch roost with two round owls (plum and slate) facing the camera with a pine wreath between them, ready to pass a whisper along the chain, lit lantern'),
         ('cocoa_sled_cart', cocoa_sled_cart, 'Cocoa sled cart: sled with curled runners carrying a copper cocoa urn, two steaming mugs, marshmallow jar and bunting, lit lantern at the front'),
         ('ice_skate_bench', ice_skate_bench, 'Ice-skate bench: snow-dusted bench with backrest and three pairs of coloured skates lined up, basket of spare socks, little ice patch, lit lantern'),
         ('path_sand_barrel_set', path_sand_barrel_set, 'Path-sand barrel set: two wooden barrels heaped with sand, brass scoop, leaning snow shovel and sanded stepping stones, lit lantern'),
         ('aurora_lookout_stand', aurora_lookout_stand, 'Aurora lookout stand: raised wooden deck with rail, brass telescope aimed at the sky, blank star-chart board with dot stars only (nothing written) and aurora ribbons above, lit lantern'),
         ('icicle_harvest_ladder', icicle_harvest_ladder, 'Icicle harvest ladder: ladder leaning to a snow-capped ice ledge hung with icicles, bucket of harvested icicles below, lit lantern'),
         ('seed_bell_feeder_post', seed_bell_feeder_post, 'Seed-bell feeder post: crossbar post hung with three seed bells on perch dowels, two small round birds feeding, seed basket, lit lantern'),
         ('chorling_snow_swing', chorling_snow_swing, 'Chorling snow swing: open branch frame with a rope swing seat and warm song-light resting on it (never caged, no door, no bars), frost bell on the frame, lit lantern below')]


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
kit, mat = 'rimeshelf_batch3', 'RimeshelfBatch3Vertex'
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
    dict(kit=kit, generator='tools/build_rimeshelf_batch3.py',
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
