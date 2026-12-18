"""Witness regions kit (Chapter II optional witness regions). Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_witness_regions.py -- [--sheet /abs/sheet.png]
Writes art/models/witness_regions/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE vertex-colour material.
Lore: Chapter II's five optional witness regions -- Amber Fields (dormant seed or
stone, left open), Glasswater Shore (reflections with wrong details), Emberdeep
(craft that survived the forgotten drought), Starfall Heights (fallen star
objects, NO maker marks and no origin answered), Silent Root (a moss-muffled
bell; no sound claim made). Cozy storybook, never grim, no species-coded
villains, Chorlings never caged (none depicted), weather fixed per region.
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
random.seed(4217)
PAL = dict(moss='5c8a52', moss2='7aa864', deepmoss='3f6b3a', fleck='d8f0a0',
           wood='6b4a30', darkwood='4c3420', palewood='a8885c', bark='5c4230',
           stone='8a8f88', darkstone='5c625e', cream='f0e8d0', brass='b08a4c',
           water='4c9ac4', water2='8ccce8', rain='6cb4dc', reed='a8a85c', reed2='7a8a48',
           reedgold='d8b45c', amber='f0a83c', amber2='ffcf7a', ember='e86a30',
           ember2='ffb84c', ash='9a938c', lily='4c8a48', lily2='6eaa58',
           pink='f0b8c8', pink2='e088a8', berry='7a4a9c', berry2='a86cc4',
           teal='3f8a7a', sky='a8cce8', cloud='f4f0e4', storm='6a6f8c',
           copper='b4703c', iron='4c5258', red='c45c4c', leaf='5c9a4c',
           leaf2='86c468', cushion='c46a7a', cushion2='e098a8', cloth='7a9ab4', clay='b47a58', glass='bfe3ea', glass2='e2f4f6', star='f6e7b8')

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

def C(p, r1, r2, h, c, n=8, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cone_add(vertices=n, radius1=r1, radius2=r2, depth=h, location=p, rotation=rot)
    return paint(bpy.context.object, c)

def S(p, s, c, detail=0):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=detail, radius=1, location=p)
    o = bpy.context.object; o.scale = s
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return paint(o, c)

def L(a, b, r1, r2, c, n=6):
    a, b = Vector(a), Vector(b); d = b - a
    o = C((a+b)/2, r1, r2, d.length, c, n)
    o.rotation_euler = d.to_track_quat('Z', 'Y').to_euler()
    return o

def ring(p, r, t, c, rot=(0, 0, 0), maj=12, mnr=4):
    bpy.ops.mesh.primitive_torus_add(location=p, rotation=rot, major_radius=r, minor_radius=t,
                                     major_segments=maj, minor_segments=mnr)
    return paint(bpy.context.object, c)

def poly(verts, c, thick=0.0):
    me = bpy.data.meshes.new('poly'); o = bpy.data.objects.new('poly', me)
    bpy.context.collection.objects.link(o)
    n = len(verts)
    me.from_pydata([tuple(v) for v in verts] + ([(v[0], v[1]+thick, v[2]) for v in verts] if thick else []),
                   [], [tuple(range(n))] + ([tuple(range(2*n-1, n-1, -1))] if thick else []) +
                   ([(i, (i+1) % n, n+(i+1) % n, n+i) for i in range(n)] if thick else []))
    me.update()
    if not thick:
        bm = bmesh.new(); bm.from_mesh(me); bm.faces.ensure_lookup_table()
        vs = [v.co.copy() for v in bm.faces[0].verts]
        nv = [bm.verts.new(v) for v in reversed(vs)]; bm.faces.new(nv)
        bm.to_mesh(me); bm.free()
    return paint(o, c)

def rnd(a, b): return random.uniform(a, b)

def reeds(cx, cy, n=5, h=0.9, spread=0.18):
    for i in range(n):
        x = cx + rnd(-spread, spread); y = cy + rnd(-spread, spread)
        hh = h * rnd(0.75, 1.15); lean = rnd(-0.12, 0.12)
        L((x, y, 0), (x+lean, y, hh), .022, .008, 'reed2' if i % 2 else 'reed', 5)
        if i % 2 == 0:
            C((x+lean, y, hh+0.09), .035, .012, .2, 'reedgold', 6)

def lantern(cx, cy, cz, r=0.16):
    S((cx, cy, cz), (r, r*0.92, r*1.18), 'amber', 1)
    ring((cx, cy, cz+r*1.12), r*0.62, .018, 'brass', maj=7, mnr=3)
    ring((cx, cy, cz-r*1.12), r*0.62, .018, 'brass', maj=7, mnr=3)
    S((cx, cy, cz), (r*0.45, r*0.4, r*0.55), 'amber2', 0)

def moss_patch(cx, cy, r=0.7):
    C((cx, cy, .04), r, r*.92, .08, 'moss', 10)
    C((cx, cy, .09), r*.72, r*.66, .05, 'moss2', 9)

def berries(cx, cy, cz, n=6, r=.055):
    for i in range(n):
        a = i*math.tau/n + rnd(-.2, .2)
        S((cx+rnd(.02,.16)*math.cos(a), cy+rnd(.02,.16)*math.sin(a), cz+rnd(0,.05)),
          (r,)*3, 'berry' if i % 2 else 'berry2', 0)

def leaf_canopy(cx, cy, cz, r=.5):
    # open leaf shade: a few broad leaves overhead, sides fully open
    for i in range(5):
        a = i*math.tau/5
        S((cx+r*.55*math.cos(a), cy+r*.5*math.sin(a), cz+rnd(-.03,.06)),
          (r*.62, r*.4, .05), 'leaf' if i % 2 else 'leaf2', 0)

# ---------------- Chorling habitats ----------------

# ---------------- Witness regions (Chapter II optional) ----------------
def ground(cx, cy, r, c, c2):
    C((cx, cy, .04), r, r*.92, .08, c, 10)
    C((cx, cy, .09), r*.72, r*.66, .05, c2, 9)

def wheat(cx, cy, n=6, h=1.0, spread=.16):
    for i in range(n):
        x = cx + rnd(-spread, spread); y = cy + rnd(-spread, spread)
        hh = h * rnd(.8, 1.15); lean = rnd(-.1, .1)
        L((x, y, 0), (x+lean, y, hh), .02, .008, 'reedgold', 5)
        C((x+lean, y, hh+.14), .045, .01, .3, 'amber2' if i % 2 else 'amber', 6)

def amber_seed_shrine():
    # Amber Fields: a dormant seed (or stone -- left open) cradled on a shrine
    ground(0, 0, .95, 'reedgold', 'amber2')
    C((0, .05, .14), .62, .52, .28, 'stone', 10)
    C((0, .05, .36), .5, .42, .18, 'darkstone', 10)
    B((0, -.62, .09), (.8, .34, .18), 'stone')          # front step
    B((0, -.5, .22), (.62, .26, .14), 'darkstone')
    for sx in (-.58, .58):                              # shrine posts + lintel
        L((sx, .32, .1), (sx*.92, .32, 1.62), .07, .055, 'darkwood', 7)
        S((sx, .32, .12), (.13, .11, .1), 'stone', 0)
    L((-.62, .32, 1.66), (.62, .32, 1.66), .055, .055, 'wood', 7)
    B((0, .32, 1.8), (1.05, .12, .16), 'darkwood')
    for sx in (-.42, 0, .42):                           # hanging grain tassels
        L((sx, .26, 1.72), (sx, .24, 1.44), .014, .01, 'reedgold', 4)
        C((sx, .24, 1.36), .04, .01, .16, 'amber', 6)
    S((0, .02, .52), (.34, .3, .1), 'cushion', 0)       # cushion
    ring((0, .02, .56), .3, .035, 'reedgold', maj=11, mnr=3)
    S((0, .02, .88), (.27, .24, .36), 'amber', 1)       # the great seed/stone
    C((0, .02, 1.28), .13, .02, .22, 'amber2', 8)
    S((-.1, -.16, .95), (.09, .06, .14), 'amber2', 0)   # warm facet highlight
    S((.13, -.13, .72), (.07, .05, .1), 'reedgold', 0)
    wheat(-.85, -.3, 6, .95); wheat(.88, -.25, 6, 1.05); wheat(-.8, .5, 4, .8)
    for sx in (-.62, .62):                              # offering bowls of grain
        C((sx, -.52, .12), .2, .13, .16, 'clay', 9)
        S((sx, -.52, .22), (.16, .15, .07), 'amber2', 0)
    lantern(-.95, .55, .42, .12); L((-.95, .55, .02), (-.95, .55, .58), .026, .022, 'darkwood', 5)

def amber_grain_sheaf_cluster():
    # Amber Fields: bound sheaves waiting, harvest paused mid-gesture
    ground(0, 0, .95, 'reedgold', 'amber2')
    def sheaf(cx, cy, h, lean):
        for i in range(5):
            a = i*math.tau/5
            x, y = cx+.09*math.cos(a), cy+.09*math.sin(a)
            L((cx, cy, .05), (x+lean, y, h), .022, .01, 'reedgold', 4)
            C((x+lean, y, h+.13), .05, .012, .28, 'amber2' if i % 2 else 'amber', 5)
        C((cx+lean*.25, cy, h*.32), .17, .2, .34, 'reedgold', 8)
        ring((cx+lean*.25, cy, h*.32), .19, .03, 'red', maj=9, mnr=3)   # twine band
        ring((cx+lean*.12, cy, h*.16), .15, .026, 'bark', maj=9, mnr=3)
    sheaf(-.42, .18, 1.25, -.08); sheaf(.38, .3, 1.4, .07); sheaf(.02, -.28, 1.1, .02)
    # one sheaf lying down, ready to carry
    for i in range(4):
        y = -.78 + i*.09
        L((-.55, y, .12), (.35, y, .2), .02, .01, 'reedgold', 5)
        C((.48, y, .22), .045, .01, .26, 'amber', 6, (0, math.pi/2.3, 0))
    ring((-.15, -.64, .2), .15, .028, 'red', rot=(0, math.pi/2, 0), maj=9, mnr=3)
    wheat(-.9, -.45, 4, .85); wheat(.92, -.4, 4, .9)
    C((.82, .55, .2), .3, .22, .4, 'clay', 9)           # grain sack-pot
    S((.82, .55, .42), (.24, .22, .08), 'amber2', 0)
    ring((.82, .55, .4), .27, .03, 'bark', maj=10, mnr=3)

def glasswater_glass_reed_cluster():
    # Glasswater Shore: reeds of pale glass over mirror water
    C((0, 0, .05), 1.0, .9, .1, 'water', 14)
    C((0, 0, .1), .82, .76, .04, 'glass2', 14)
    for i in range(9):
        a = i*math.tau/9 + rnd(-.15, .15); r = rnd(.15, .68)
        x, y = r*math.cos(a), r*math.sin(a); h = rnd(.85, 1.65)
        lean = rnd(-.09, .09)
        L((x, y, .06), (x+lean, y, h), .028, .012, 'glass' if i % 2 else 'glass2', 6)
        C((x+lean, y, h+.16), .055, .012, .34, 'cloud' if i % 3 else 'glass2', 7)
        S((x+lean, y, h-.02), (.05, .045, .07), 'glass2', 0)   # glass bead joint
        S((x, y, .14), (.09, .08, .05), 'stone', 0)
    for x, y in ((-.55, -.5), (.5, -.62), (.72, .35), (-.7, .3)):  # shore pebbles
        S((x, y, .12), (.16, .12, .07), 'stone' if x < 0 else 'darkstone', 0)
    for r in (.3, .52):                                  # still ripple rings
        ring((.1, -.15, .14), r, .012, 'cloud', maj=13, mnr=3)
    S((-.25, -.3, .16), (.14, .11, .04), 'lily2', 0)
    S((-.25, -.3, .22), (.05, .045, .05), 'pink', 0)

def glasswater_mirror_pool_rim():
    # Glasswater Shore: a mirror pool whose reflection holds small wrong details
    ground(0, 0, 1.02, 'moss', 'moss2')
    C((0, 0, .16), .88, .78, .24, 'darkstone', 13)
    ring((0, 0, .3), .82, .07, 'stone', maj=15, mnr=4)
    C((0, 0, .3), .76, .76, .05, 'glass2', 15)           # mirror surface
    C((0, 0, .33), .58, .58, .03, 'cloud', 13)
    # reflected shapes that do not match anything above: a pale star, a moon
    S((-.3, -.3, .35), (.09, .12, .025), 'amber2', 0)  # reflected star, flattened
    S((.34, .18, .35), (.14, .12, .025), 'amber2', 0)
    S((.42, .22, .36), (.11, .1, .025), 'cloud', 0)      # crescent bite
    S((.05, -.42, .35), (.09, .07, .02), 'pink', 0)      # a flower that isn't there
    for i in range(7):                                   # rim stones, gap at front
        a = i*math.tau/8 + .7
        if math.sin(a) < -.75: continue
        S((.88*math.cos(a), .88*math.sin(a), .34), (.15, .12, .11),
          'stone' if i % 2 else 'darkstone', 0)
    B((0, -.95, .1), (.66, .36, .2), 'stone')            # kneeling step
    B((0, -.82, .24), (.5, .26, .12), 'darkstone')
    reeds(-.95, .45, 5, .95); reeds(.98, .4, 4, .8)
    S((-.68, -.62, .12), (.18, .13, .08), 'moss2', 0)
    lantern(.92, -.55, .4, .11); L((.92, -.55, .02), (.92, -.55, .55), .024, .02, 'darkwood', 5)

def glasswater_reflection_buoy():
    # Glasswater Shore: a moored buoy carrying a small mirror to the water
    C((0, 0, .05), .95, .86, .1, 'water', 14)
    C((0, 0, .1), .78, .72, .04, 'glass2', 14)
    for r in (.42, .66):
        ring((0, 0, .14), r, .013, 'cloud', maj=14, mnr=3)
    C((0, 0, .3), .42, .3, .34, 'red', 11)               # float hull
    ring((0, 0, .42), .42, .045, 'cream', maj=12, mnr=4)
    C((0, 0, .52), .3, .34, .14, 'darkwood', 10)
    L((0, .08, .55), (0, .08, 1.55), .045, .036, 'darkwood', 7)   # mast
    L((-.34, .02, 1.32), (.34, .02, 1.32), .03, .03, 'wood', 6)   # crossbar
    # the mirror: brass ring + pale face tilted toward the water/camera
    ring((0, -.16, 1.02), .3, .04, 'brass', rot=(math.radians(52), 0, 0), maj=13, mnr=4)
    C((0, -.13, 1.02), .28, .28, .035, 'glass2', 13, (math.radians(52), 0, 0))
    S((-.09, -.28, 1.1), (.08, .03, .1), 'cloud', 0)     # reflected glint
    L((0, .02, 1.32), (0, -.1, 1.2), .016, .014, 'bark', 4)
    lantern(.34, -.02, 1.08, .12)                        # harbour light
    L((.34, .02, 1.32), (.34, -.02, 1.24), .012, .012, 'bark', 4)
    poly([(-.34, -.02, 1.32), (-.62, -.06, 1.18), (-.34, -.02, 1.04)], 'teal', thick=.02)  # pennant
    ring((.55, -.55, .16), .2, .04, 'bark', maj=10, mnr=4)        # mooring rope coil
    L((.3, -.3, .3), (.5, -.5, .18), .02, .018, 'bark', 5)
    S((-.62, -.55, .14), (.15, .11, .07), 'stone', 0)
    reeds(-.85, .5, 4, .8)

def emberdeep_forge_heart():
    # Emberdeep: the forge-heart that kept craft alive through the drought
    ground(0, 0, .98, 'ash', 'darkstone')
    C((0, .18, .5), .72, .55, 1.0, 'darkstone', 11)      # forge body
    C((0, .18, 1.08), .56, .42, .24, 'stone', 10)
    C((0, .3, 1.45), .24, .3, .55, 'darkstone', 9)       # chimney
    ring((0, .3, 1.74), .27, .04, 'stone', maj=10, mnr=3)
    S((.1, .3, 1.95), (.13, .11, .12), 'cloud', 0)       # friendly smoke puffs
    S((.24, .32, 2.16), (.17, .14, .14), 'cloud', 1)
    # arched mouth: dark opening, banked heart-glow inside
    S((0, -.42, .52), (.36, .2, .42), 'iron', 1)
    S((0, -.5, .42), (.28, .14, .3), 'ember', 1)
    S((0, -.56, .4), (.17, .09, .18), 'ember2', 0)
    for sx in (-.42, .42):                               # arch stones
        S((sx, -.4, .3), (.15, .13, .24), 'stone', 0)
        S((sx*.8, -.42, .78), (.13, .11, .15), 'darkstone', 0)
    S((0, -.44, .94), (.16, .12, .13), 'stone', 0)       # keystone
    B((0, -.62, .1), (.95, .4, .2), 'stone')             # hearth step
    for i in range(6):                                   # coals spilling warm
        a = i*math.tau/6
        S((.3*math.cos(a), -.62+.12*math.sin(a), .24), (.08, .07, .06),
          'ember' if i % 2 else 'iron', 0)
    # anvil in front, work waiting
    C((.72, -.55, .22), .24, .28, .44, 'bark', 8)
    B((.72, -.55, .52), (.52, .24, .16), 'iron')
    C((1.02, -.55, .52), .02, .11, .3, 'iron', 7, (0, math.pi/2, 0))
    B((.72, -.55, .64), (.3, .16, .07), 'copper')        # warm workpiece
    for x, y in ((-.78, -.5), (-.62, -.68), (-.9, -.68)):  # coal pile
        S((x, y, .14), (.15, .13, .11), 'iron', 0)
    S((-.76, -.58, .3), (.12, .1, .09), 'ember', 0)
    lantern(-.95, .45, .45, .11); L((-.95, .45, .02), (-.95, .45, .6), .024, .02, 'darkwood', 5)

def emberdeep_bellows_workbench():
    # Emberdeep: bellows and bench, craft tools laid out with care
    ground(0, 0, .95, 'ash', 'stone')
    B((0, .05, .78), (1.7, .8, .12), 'wood')             # bench top
    B((0, .05, .68), (1.55, .68, .08), 'darkwood')
    for sx in (-.72, .72):
        for sy in (-.28, .38):
            L((sx, sy, .02), (sx, sy, .68), .05, .045, 'darkwood', 6)
    B((0, .05, .22), (1.4, .6, .07), 'palewood')         # lower shelf
    # bellows on the bench: two boards, cloth heart, nozzle, handles
    B((-.38, .02, .98), (.78, .5, .07), 'palewood', (0, .1, 0))
    B((-.38, .02, 1.2), (.78, .5, .07), 'wood', (0, -.16, 0))
    S((-.42, .02, 1.09), (.34, .22, .11), 'cushion', 1)  # cloth belly
    C((.14, .02, 1.06), .035, .1, .34, 'iron', 7, (0, math.pi/2, 0))  # nozzle
    L((-.78, -.14, .98), (-1.02, -.2, .94), .028, .024, 'darkwood', 5)
    L((-.78, .18, 1.24), (-1.02, .24, 1.34), .028, .024, 'darkwood', 5)
    ring((-.38, .02, 1.3), .09, .02, 'brass', rot=(math.pi/2, 0, 0), maj=8, mnr=3)
    # tools: hammer, tongs, ingots, a small finished bell blank
    L((.42, -.22, .88), (.72, -.3, .88), .026, .022, 'palewood', 5)
    B((.78, -.32, .9), (.2, .13, .13), 'iron')
    L((.4, .28, .87), (.78, .2, .87), .016, .01, 'iron', 4)
    L((.4, .36, .87), (.78, .28, .87), .016, .01, 'iron', 4)
    for i, sx in enumerate((.18, .42, .66)):
        B((sx, -.02, .9+i*.001), (.2, .11, .09), 'copper' if i % 2 else 'brass', (0, 0, rnd(-.2, .2)))
    C((-.05, -.3, .94), .05, .04, .08, 'brass', 7)
    C((-.05, -.3, .86), .11, .05, .12, 'brass', 8)
    # stool + quench bucket + shelf pots
    C((.55, -.78, .3), .3, .26, .1, 'wood', 9)
    for a in (.5, 2.6, 4.7):
        L((.55+.2*math.cos(a), -.78+.2*math.sin(a), .02), (.55+.16*math.cos(a), -.78+.16*math.sin(a), .28), .032, .028, 'darkwood', 5)
    C((-.72, -.68, .24), .26, .2, .48, 'iron', 9)        # quench bucket
    C((-.72, -.68, .5), .23, .23, .04, 'water', 9)
    ring((-.72, -.68, .52), .25, .025, 'darkwood', maj=10, mnr=3)
    S((-.72, -.68, .68), (.09, .07, .1), 'cloud', 0)     # steam
    for sx in (-.45, -.1, .3):
        C((sx, .05, .36), .13, .1, .2, 'clay', 8)
    lantern(.92, .5, 1.05, .12); L((.92, .5, .02), (.92, .5, 1.22), .026, .022, 'darkwood', 5)

def emberdeep_ember_basket_cluster():
    # Emberdeep: baskets of banked embers carried like hearths
    ground(0, 0, .95, 'ash', 'darkstone')
    def basket(cx, cy, r, h):
        C((cx, cy, h/2), r*.78, r, h, 'bark', 10)
        for t in (.3, .68):
            ring((cx, cy, h*t), r*(.82+.18*t), .028, 'palewood', maj=9, mnr=3)
        ring((cx, cy, h+.02), r, .04, 'wood', maj=10, mnr=4)
        S((cx, cy, h+.05), (r*.85, r*.85, .11), 'ember', 1)
        for i in range(6):
            a = i*math.tau/6 + cx
            S((cx+r*.5*math.cos(a), cy+r*.5*math.sin(a), h+.14), (.07, .06, .06),
              'ember2' if i % 2 else 'iron', 0)
        # carry handle, open arc
        L((cx-r, cy, h), (cx-r*.4, cy, h+.42), .024, .02, 'darkwood', 5)
        L((cx-r*.4, cy, h+.42), (cx+r*.4, cy, h+.42), .02, .02, 'darkwood', 5)
        L((cx+r*.4, cy, h+.42), (cx+r, cy, h), .02, .024, 'darkwood', 5)
    basket(-.45, .15, .42, .52); basket(.52, .32, .34, .42); basket(.12, -.55, .38, .46)
    # shovel resting, ash scoop
    L((-.85, -.55, .06), (-.45, -.3, .55), .026, .022, 'palewood', 5)
    B((-.92, -.62, .1), (.24, .3, .05), 'iron', (.5, 0, .6))
    S((-.88, -.6, .16), (.09, .08, .05), 'ember', 0)
    for x, y in ((-.9, .55), (.95, -.35), (-.2, .82)):
        S((x, y, .12), (.16, .13, .09), 'darkstone', 0)
    S((.85, .68, .2), (.12, .1, .1), 'ember', 0)

def starfall_fallen_star_shard():
    # Starfall Heights: a fallen star object. No maker marks, no answer --
    # just a bright thing the hills keep, ringed with care.
    ground(0, 0, 1.0, 'moss', 'moss2')
    C((0, 0, .1), .72, .6, .16, 'darkstone', 12)         # shallow crater bowl
    C((0, 0, .17), .56, .5, .06, 'stone', 11)
    for i in range(9):                                   # crater rim stones
        a = i*math.tau/9 + .2
        S((.78*math.cos(a), .78*math.sin(a), .16), (.16, .13, .12),
          'stone' if i % 2 else 'darkstone', 0)
    # main shard: tall tilted crystal, plain facets, nothing inscribed
    C((-.05, .1, .85), .3, .03, 1.5, 'star', 6, (math.radians(14), math.radians(-10), 0))
    C((-.05, .1, .5), .34, .2, .7, 'glass', 6, (math.radians(14), math.radians(-10), 0))
    C((.38, -.12, .5), .18, .02, .85, 'glass2', 6, (math.radians(-18), math.radians(16), 0))
    C((-.42, -.2, .38), .14, .02, .6, 'star', 6, (math.radians(10), math.radians(22), 0))
    S((.05, -.28, .3), (.13, .11, .16), 'amber2', 0)     # warm heart facet
    for x, y, z in ((-.55, -.45, .95), (.55, -.4, 1.15), (.3, .35, 1.5), (-.35, .3, 1.3)):
        S((x, y, z), (.045,)*3, 'fleck', 0)              # sparkle motes
        poly([(x, y-.03, z+.14), (x+.05, y-.03, z), (x, y-.03, z-.14), (x-.05, y-.03, z)], 'amber2', thick=.015)
    for x, y in ((-.85, -.55), (.88, -.5), (.8, .55)):
        S((x, y, .12), (.17, .13, .09), 'moss2', 0)
    reeds(-.95, .45, 4, .7); reeds(.98, .3, 3, .6)

def starfall_observatory_telescope():
    # Starfall Heights: a hilltop telescope and star chart, watching kindly
    ground(0, 0, .95, 'moss', 'moss2')
    C((0, .1, .1), .5, .44, .2, 'darkstone', 10)
    for a in (2.6, 3.7, 5.9):                            # tripod legs
        L((.62*math.cos(a), .1+.62*math.sin(a), .02), (0, .1, .95), .04, .032, 'darkwood', 6)
    S((0, .1, 1.0), (.13, .12, .12), 'brass', 0)         # mount hub
    # brass tube angled up toward the sky, front toward camera-left sky
    L((.42, -.28, .82), (-.5, .38, 1.78), .13, .17, 'brass', 9)
    L((-.5, .38, 1.78), (-.62, .46, 1.92), .19, .2, 'copper', 9)   # front rim
    C((-.66, .48, 1.96), .16, .16, .04, 'glass2', 9, (math.radians(48), math.radians(38), 0))
    L((.42, -.28, .82), (.58, -.4, .7), .05, .035, 'darkwood', 7)   # eyepiece
    ring((-.05, .08, 1.38), .17, .028, 'copper', rot=(math.radians(48), math.radians(38), 0), maj=10, mnr=3)
    S((.18, -.12, 1.02), (.06,)*3, 'amber2', 0)          # finder knob glow
    # star chart board on an easel: dots and lines, no writing
    B((.78, -.42, .72), (.62, .06, .8), 'darkwood', (0, 0, -.04))
    B((.78, -.47, .74), (.52, .03, .68), 'cream', (0, 0, -.04))
    for x, z in ((.6, .95), (.78, 1.02), (.95, .88), (.68, .68), (.9, .6), (.58, .5)):
        S((x, -.5, z), (.035, .02, .035), 'storm', 0)
    L((.6, -.5, .95), (.78, -.5, 1.02), .008, .008, 'storm', 4)
    L((.78, -.5, 1.02), (.95, -.5, .88), .008, .008, 'storm', 4)
    L((.68, -.5, .68), (.9, -.5, .6), .008, .008, 'storm', 4)
    for sx in (.55, 1.0):
        L((sx, -.3, .02), (sx, -.38, .78), .03, .026, 'wood', 5)
    C((-.72, -.6, .26), .3, .26, .1, 'wood', 9)          # stool
    for a in (.4, 2.5, 4.6):
        L((-.72+.2*math.cos(a), -.6+.2*math.sin(a), .02), (-.72+.16*math.cos(a), -.6+.16*math.sin(a), .24), .03, .026, 'darkwood', 5)
    lantern(-.95, .45, .5, .12); L((-.95, .45, .02), (-.95, .45, .66), .026, .022, 'darkwood', 5)
    for x, y, z in ((.5, .6, 1.7), (-.8, .2, 2.05), (.15, .75, 2.2)):
        poly([(x, y, z+.12), (x+.045, y, z), (x, y, z-.12), (x-.045, y, z)], 'amber2', thick=.015)

def silent_root_hushed_bell_frame():
    # Silent Root: a bell in a root frame, thickly moss-muffled. It may move;
    # this prop makes no sound claim either way.
    moss_patch(0, 0, 1.0)
    for sx in (-1, 1):                                   # root uprights curving in
        L((sx*.82, .28, .02), (sx*.7, .26, .95), .15, .11, 'bark', 7)
        L((sx*.7, .26, .95), (sx*.34, .24, 1.62), .11, .08, 'bark', 7)
        S((sx*.85, .28, .12), (.22, .17, .12), 'darkwood', 0)
        L((sx*.82, .28, .1), (sx*1.02, -.25, .04), .07, .04, 'bark', 6)  # root toe
    L((-.4, .24, 1.66), (.4, .24, 1.66), .075, .075, 'darkwood', 7)      # cross root
    leaf_canopy(0, .3, 1.8, .55)
    L((0, .24, 1.66), (0, .2, 1.42), .025, .022, 'bark', 5)              # hanger
    C((0, .2, 1.34), .09, .07, .12, 'brass', 8)                          # crown
    C((0, .2, 1.05), .34, .13, .48, 'brass', 11)                         # bell body
    ring((0, .2, .82), .34, .045, 'copper', maj=12, mnr=4)               # lip
    # thick moss muffling wrapped over the bell, clapper a soft moss ball
    S((-.18, .02, 1.14), (.17, .13, .2), 'moss', 1)
    S((.19, .04, .98), (.16, .12, .17), 'moss2', 1)
    S((0, -.02, .88), (.24, .15, .12), 'deepmoss', 1)
    S((0, .2, .7), (.11, .1, .11), 'moss', 0)                            # muffled clapper
    for x, y, z in ((-.3, -.05, 1.28), (.3, -.02, 1.2), (-.05, -.14, 1.02)):
        S((x, y, z), (.09, .07, .09), 'moss2', 0)
    # cushion pads below, fallen leaves, still dew -- everything hushed
    S((0, -.35, .14), (.5, .36, .13), 'cushion', 1)
    S((0, -.35, .24), (.36, .26, .09), 'cushion2', 1)
    for x, y in ((-.7, -.6), (.68, -.62), (-.45, -.85), (.5, -.88)):
        S((x, y, .09), (.15, .11, .05), 'leaf' if x < 0 else 'leaf2', 0)
    for i in range(6):
        a = i*math.tau/6
        S((.55*math.cos(a), -.1+.45*math.sin(a), .3), (.03,)*3, 'fleck', 0)
    reeds(-1.0, .55, 3, .65); reeds(1.02, .5, 3, .6)

def silent_root_listening_bench():
    # Silent Root: a bench for sitting quietly between the roots
    moss_patch(0, 0, 1.0)
    for sx in (-1, 1):                                   # root ends of the bench
        L((sx*.78, .3, .02), (sx*.72, .26, .78), .14, .1, 'bark', 7)
        L((sx*.72, .26, .78), (sx*.5, .22, 1.28), .1, .07, 'bark', 7)
        S((sx*.8, .3, .12), (.2, .16, .11), 'darkwood', 0)
        L((sx*.78, .3, .08), (sx*.98, -.3, .04), .06, .035, 'bark', 6)
    B((0, -.05, .48), (1.55, .55, .11), 'wood')          # seat
    B((0, -.05, .56), (1.42, .46, .06), 'palewood')
    S((-.36, -.08, .64), (.36, .24, .1), 'cushion', 1)   # two cushions
    S((.38, -.08, .64), (.36, .24, .1), 'teal', 1)
    L((-.62, .24, .92), (.62, .24, .92), .06, .06, 'darkwood', 7)   # back rail
    L((-.62, .26, 1.24), (.62, .26, 1.24), .055, .055, 'bark', 7)
    for sx in (-.35, 0, .35):
        L((sx, .25, .6), (sx, .25, 1.22), .032, .028, 'wood', 5)
    leaf_canopy(0, .35, 1.46, .6)
    # a closed book + cup left on the seat, a lantern lit beside
    B((.05, -.32, .62), (.3, .22, .06), 'red', (0, 0, .3))
    B((.05, -.33, .66), (.26, .18, .03), 'cream', (0, 0, .3))
    C((-.72, -.55, .14), .13, .1, .2, 'cream', 8)
    C((-.72, -.55, .25), .11, .11, .03, 'amber2', 8)
    lantern(.95, -.45, .42, .12); L((.95, -.45, .02), (.95, -.45, .58), .026, .022, 'darkwood', 5)
    for x, y in ((-.6, -.8), (.55, -.85), (0, -.95)):
        S((x, y, .08), (.15, .11, .05), 'leaf2' if x else 'leaf', 0)
    berries(-.95, .5, .12, 4)

PROPS = [('amber_seed_shrine', amber_seed_shrine, 'Amber Fields seed shrine: dormant seed-or-stone cradled under a grain-tassel lintel, question left open'),
         ('amber_grain_sheaf_cluster', amber_grain_sheaf_cluster, 'Amber Fields grain sheaf cluster: bound sheaves and one lying ready to carry'),
         ('glasswater_glass_reed_cluster', glasswater_glass_reed_cluster, 'Glasswater Shore glass reed cluster: pale glass reeds over mirror water'),
         ('glasswater_mirror_pool_rim', glasswater_mirror_pool_rim, 'Glasswater Shore mirror pool rim: still mirror holding small wrong reflections'),
         ('glasswater_reflection_buoy', glasswater_reflection_buoy, 'Glasswater Shore reflection buoy: moored buoy carrying a small mirror and harbour light'),
         ('emberdeep_forge_heart', emberdeep_forge_heart, 'Emberdeep forge heart: stone forge with banked heart-glow, anvil and coal pile'),
         ('emberdeep_bellows_workbench', emberdeep_bellows_workbench, 'Emberdeep bellows workbench: bellows, tools, ingots and quench bucket laid out with care'),
         ('emberdeep_ember_basket_cluster', emberdeep_ember_basket_cluster, 'Emberdeep ember basket cluster: baskets of banked embers carried like hearths'),
         ('starfall_fallen_star_shard', starfall_fallen_star_shard, 'Starfall Heights fallen star shard: bright plain crystal in a tended crater, no maker marks'),
         ('starfall_observatory_telescope', starfall_observatory_telescope, 'Starfall Heights observatory telescope: brass telescope, star chart easel and stool'),
         ('silent_root_hushed_bell_frame', silent_root_hushed_bell_frame, 'Silent Root hushed bell frame: moss-muffled bell in a root arch, no sound claim made'),
         ('silent_root_listening_bench', silent_root_listening_bench, 'Silent Root listening bench: cushioned bench between roots, book, cup and lantern')]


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
kit, mat = 'witness_regions', 'WitnessRegionsVertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_witness_regions.py',
         tri_budget=TRI_BUDGET, props=rows), indent=2) + '\n')
print('DONE', len(all_rows), flush=True)

if sheet_path:
    clear(); sheet_path.parent.mkdir(parents=True, exist_ok=True)
    for i, row in enumerate(all_rows):
        bpy.ops.import_scene.gltf(filepath=str(ROOT / 'art/models' / row['kit'] / (row['id'] + '.glb')))
        for ob in bpy.context.selected_objects:
            if ob.parent is None:
                ob.location = ((i % 4) * 4.8 - 7.2, -(i // 4) * 6.0 + 6.0, 0)
    bpy.ops.mesh.primitive_plane_add(size=70, location=(0, 0, -.01))
    pl = bpy.context.object; pm = bpy.data.materials.new('g'); pm.use_nodes = True
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.16, .26, .14, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.62, .72, .6, 1); sc.world = w
    sun = bpy.data.lights.new('s', 'SUN'); sun.energy = 3.5
    so = bpy.data.objects.new('s', sun); so.rotation_euler = (math.radians(50), 0, math.radians(-30))
    sc.collection.objects.link(so)
    cam = bpy.data.cameras.new('c'); cam.type = 'ORTHO'; cam.ortho_scale = 20.5
    co = bpy.data.objects.new('c', cam); co.location = (0, -26, 15)
    co.rotation_euler = (math.radians(62), 0, 0); sc.collection.objects.link(co); sc.camera = co
    sc.render.engine = 'CYCLES'; sc.cycles.samples = 16; sc.cycles.device = 'CPU'
    sc.render.resolution_x = 1800; sc.render.resolution_y = 1350
    sc.render.filepath = str(sheet_path); bpy.ops.render.render(write_still=True)
    print('SHEET', sheet_path, flush=True)
