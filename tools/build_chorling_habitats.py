"""Chorling habitats kit. Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_chorling_habitats.py -- [--sheet /abs/sheet.png]
Writes art/models/chorling_habitats/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE vertex-colour material.
Lore: nine Chorlings (Drizzlet rain, Puffernote wind, Mossbell growth, Hushcap quiet,
Cindersong fire, Knockroot root, Thundersnoot storm, Glimmermoth light, Lilychime
water-lily) are songs that grew bodies; they hum, they are never caged or owned.
Every prop here is an OPEN resting/perch/feeding spot offered, never an enclosure,
leash or cage. Dewberry is a shared meal. No Chorling origin or other open mystery
is answered visually. Cozy storybook throughout.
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
random.seed(2113)
PAL = dict(moss='5c8a52', moss2='7aa864', deepmoss='3f6b3a', fleck='d8f0a0',
           wood='6b4a30', darkwood='4c3420', palewood='a8885c', bark='5c4230',
           stone='8a8f88', darkstone='5c625e', cream='f0e8d0', brass='b08a4c',
           water='4c9ac4', water2='8ccce8', rain='6cb4dc', reed='a8a85c', reed2='7a8a48',
           reedgold='d8b45c', amber='f0a83c', amber2='ffcf7a', ember='e86a30',
           ember2='ffb84c', ash='9a938c', lily='4c8a48', lily2='6eaa58',
           pink='f0b8c8', pink2='e088a8', berry='7a4a9c', berry2='a86cc4',
           teal='3f8a7a', sky='a8cce8', cloud='f4f0e4', storm='6a6f8c',
           copper='b4703c', iron='4c5258', red='c45c4c', leaf='5c9a4c',
           leaf2='86c468', cushion='c46a7a', cushion2='e098a8', cloth='7a9ab4', clay='b47a58')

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
def drizzlet_rain_basin():
    # wide shallow stone basin that catches rain; open rim perch, drips from a leaf spout
    moss_patch(0, 0, .95)
    C((0, 0, .18), .62, .5, .28, 'darkstone', 10)
    C((0, 0, .42), .8, .6, .26, 'stone', 12)
    ring((0, 0, .56), .78, .06, 'darkstone', maj=14, mnr=4)
    C((0, 0, .54), .7, .7, .05, 'water', 14)
    C((0, 0, .58), .48, .48, .03, 'water2', 12)
    for r in (.2, .38):  # rain rings on the surface
        ring((-.12, -.08, .6), r, .012, 'cloud', maj=12, mnr=3)
    # curved stem with a big leaf spout dripping into the basin
    L((.72, .42, 0), (.78, .4, .95), .04, .03, 'reed2', 6)
    L((.78, .4, .95), (.42, .22, 1.28), .03, .022, 'reed2', 6)
    S((.3, .14, 1.34), (.46, .34, .06), 'leaf', 1)
    S((.22, .08, 1.4), (.32, .24, .05), 'leaf2', 0)
    for x, y, z in ((.08, -.02, 1.12), (.08, -.02, .9), (-.3, -.45, 1.05), (.5, -.4, .95)):
        S((x, y, z), (.035, .03, .07), 'rain', 0)  # falling drops
    # perch pebbles on the rim + small splash stones
    for a in (0.6, 2.4, 4.2):
        S((.78*math.cos(a), .78*math.sin(a), .66), (.11, .09, .07), 'stone', 0)
    reeds(-.9, .45, 5, .9); reeds(.95, -.4, 4, .75)
    S((-.62, -.62, .1), (.2, .15, .09), 'moss2', 0)

def puffernote_wind_perch():
    # tall open perch post; wind ribbons stream sideways, a small pinwheel spins free
    moss_patch(0, 0, .7)
    C((0, 0, .12), .34, .27, .24, 'darkstone', 8)
    L((0, .1, .1), (.05, .1, 1.95), .06, .045, 'darkwood', 7)
    # horizontal perch bar with rounded ends, open to the sky
    L((-.62, .02, 1.92), (.66, .02, 1.98), .045, .045, 'palewood', 7)
    S((-.66, .02, 1.92), (.07,)*3, 'reedgold', 0); S((.7, .02, 1.98), (.07,)*3, 'reedgold', 0)
    L((.05, .1, 1.55), (-.4, .04, 1.9), .028, .024, 'wood', 5)  # brace
    # wind ribbons tied to the bar, streaming +X in three colours
    for i, (z, col) in enumerate(((1.86, 'sky'), (1.7, 'pink'), (1.54, 'reedgold'))):
        pts = [(-.45+i*.18, -.06, z), (-.05+i*.18, -.1, z+.09), (.38+i*.15, -.08, z-.04), (.78, -.12, z+.08)]
        for a, b in zip(pts, pts[1:]):
            L(a, b, .035, .028, col, 4)
        poly([(pts[-1][0], pts[-1][1], pts[-1][2]+.07), (pts[-1][0]+.3, pts[-1][1], pts[-1][2]),
              (pts[-1][0], pts[-1][1], pts[-1][2]-.07)], col, thick=.02)
    # pinwheel on a side arm, facing camera
    L((.05, .1, 1.3), (.52, -.18, 1.42), .026, .022, 'wood', 5)
    for i in range(4):
        a = i*math.tau/4 + .4
        poly([(.56, -.22, 1.44), (.56+.34*math.cos(a), -.22, 1.44+.34*math.sin(a)),
              (.56+.2*math.cos(a+.7), -.22, 1.44+.2*math.sin(a+.7))],
             'cloud' if i % 2 else 'sky', thick=.025)
    S((.56, -.26, 1.44), (.06, .05, .06), 'amber', 0)
    reeds(-.65, -.45, 5, .8); reeds(.7, .5, 4, .7)
    berries(-.45, -.55, .14, 5)

def mossbell_moss_cradle():
    # a soft moss cradle in a hollow log, sprouts and a tiny moss bell beside it
    moss_patch(0, 0, .95)
    # hollow log lying open-side up: two bark walls + end rings, top fully open
    L((-.75, .28, .3), (.75, .28, .3), .3, .3, 'bark', 9)
    L((-.75, -.3, .22), (.75, -.3, .22), .22, .22, 'bark', 8)
    B((0, 0, .14), (1.55, .62, .2), 'darkwood')
    for sx in (-.78, .78):
        ring((sx, 0, .36), .28, .05, 'palewood', rot=(0, math.pi/2, 0), maj=10, mnr=4)
        S((sx, 0, .36), (.05, .19, .19), 'wood', 0)
    # moss cushion filling the cradle, dimpled in the middle
    S((0, 0, .42), (.68, .34, .2), 'moss', 1)
    S((0, 0, .52), (.46, .24, .13), 'moss2', 1)
    S((0, 0, .56), (.28, .15, .07), 'deepmoss', 0)
    # sprouts + tiny flowers growing out of the moss (growth, still growing)
    for x, y, h in ((-.5, -.18, .34), (-.28, .2, .26), (.42, -.2, .38), (.58, .16, .28), (.12, -.26, .24)):
        L((x, y, .5), (x+rnd(-.05,.05), y, .5+h), .018, .01, 'leaf', 5)
        S((x, y, .56+h), (.09, .06, .045), 'leaf2', 0)
        S((x+.06, y, .52+h), (.07, .05, .04), 'leaf', 0)
    for x, y in ((-.38, .05), (.3, .12), (.62, -.08)):
        S((x, y, .62), (.05, .045, .05), 'pink', 0)
        S((x, y, .67), (.025,)*3, 'amber2', 0)
    # small moss bell on a twig arch at the back -- a quiet clue, not an answer
    L((-.55, .42, .1), (-.5, .42, 1.15), .03, .024, 'darkwood', 5)
    L((.55, .42, .1), (.5, .42, 1.15), .03, .024, 'darkwood', 5)
    L((-.5, .42, 1.15), (0, .42, 1.32), .024, .02, 'darkwood', 5)
    L((0, .42, 1.32), (.5, .42, 1.15), .02, .024, 'darkwood', 5)
    C((0, .42, 1.14), .07, .05, .1, 'brass', 8)
    C((0, .42, 1.0), .15, .07, .18, 'brass', 9)
    S((0, .42, 1.02), (.15, .13, .09), 'moss', 0)  # moss wrapping the bell
    S((0, .42, .88), (.04,)*3, 'darkwood', 0)

def hushcap_quiet_nook():
    # soft moss ring under a broad mushroom cap; still, shaded, open all round
    moss_patch(0, 0, .9)
    ring((0, 0, .16), .52, .17, 'moss', maj=12, mnr=5)  # the soft ring itself
    ring((0, 0, .24), .5, .12, 'moss2', maj=12, mnr=5)
    S((0, 0, .18), (.42, .42, .12), 'deepmoss', 1)  # dimpled centre cushion
    S((0, 0, .26), (.28, .28, .08), 'moss2', 0)
    # one broad mushroom cap on a stem at the back, shade without walls
    L((.1, .48, .05), (.14, .5, .95), .13, .1, 'cream', 8)
    C((.14, .5, 1.12), .78, .18, .34, 'teal', 11)
    C((.14, .5, 1.3), .5, .1, .2, 'moss2', 9)
    for x, y, z, r in ((-.25, .32, 1.22, .09), (.45, .38, 1.18, .07), (.1, .18, 1.3, .06), (-.05, .62, 1.28, .05)):
        S((x, y, z), (r, r*.8, .03), 'cream', 0)  # cap spots
    # two small mushrooms + still dew beads, nothing moving
    for x, y, h, r in ((-.72, -.35, .3, .22), (.78, -.28, .22, .16)):
        L((x, y, .02), (x, y, h), .06, .05, 'cream', 6)
        C((x, y, h+.09), r, .05, .18, 'teal' if x < 0 else 'moss2', 8)
    for i in range(7):
        a = i*math.tau/7
        S((.52*math.cos(a), .52*math.sin(a), .38), (.032,)*3, 'fleck', 0)
    for x, y in ((-.45, -.62), (.5, -.6), (-.8, .25)):
        S((x, y, .1), (.16, .12, .07), 'moss', 0)

def cindersong_ember_hearth():
    # safe stone-ring hearth: warm embers banked low, a perch stone beside, kettle-warm
    moss_patch(0, 0, .85)
    C((0, 0, .07), .68, .62, .14, 'ash', 11)
    for i in range(10):  # ring of hearth stones, gap at front for coming and going
        a = i*math.tau/10 + .31
        if abs(math.sin(a)+1) < .35 and math.cos(a) > -.4:
            continue
        S((.62*math.cos(a), .62*math.sin(a), .2), (.17, .14, .15),
          'darkstone' if i % 2 else 'stone', 0)
    # banked embers + low friendly flames, kept small and safe
    for i in range(8):
        a = i*math.tau/8
        S((.3*math.cos(a), .3*math.sin(a), .18), (.11, .1, .08),
          'ember' if i % 2 else 'ash', 0)
    S((0, 0, .24), (.26, .24, .14), 'ember', 1)
    for x, y, h, col in ((0, 0, .52, 'ember2'), (-.16, .08, .38, 'amber'), (.17, -.06, .42, 'ember'),
                         (.05, .16, .3, 'amber2'), (-.08, -.16, .34, 'amber')):
        C((x, y, .3+h/2), .11, .015, h, col, 7)
    # two logs either side of the embers
    L((-.42, -.3, .16), (-.05, .28, .2), .07, .06, 'bark', 7)
    L((.42, -.28, .16), (.08, .3, .2), .07, .06, 'darkwood', 7)
    S((-.45, -.33, .16), (.05, .07, .07), 'palewood', 0)
    # flat perch stone warmed beside the fire + a tiny kettle resting nearby
    C((.85, -.45, .16), .34, .3, .32, 'stone', 9)
    S((.85, -.45, .36), (.3, .27, .07), 'darkstone', 0)
    S((-.85, -.5, .22), (.2, .17, .16), 'iron', 1)
    L((-.98, -.58, .3), (-1.18, -.72, .46), .04, .02, 'iron', 6)
    ring((-.85, -.5, .44), .13, .02, 'darkwood', rot=(0, math.pi/2, 0), maj=9, mnr=3)
    for x, z, r in ((-1.18, .58, .05), (-1.24, .74, .065)):  # steam curls
        S((x, -.74, z), (r, r*.8, r), 'cloud', 0)
    berries(.75, .55, .12, 5)

def knockroot_root_drum():
    # a hollow root drum: big root arch with a taut skin top to knock and hum against
    moss_patch(0, 0, .9)
    # three great roots arching up and meeting -- open underneath, a doorway not a box
    for sx, sy in ((-1, .25), (1, .25), (0, .75)):
        L((sx*.85, sy, .05), (sx*.55, sy*.7, .62), .16, .12, 'bark', 7)
        L((sx*.55, sy*.7, .62), (sx*.14, .18, 1.02), .12, .09, 'bark', 7)
        S((sx*.85, sy, .1), (.2, .16, .11), 'darkwood', 0)
    ring((0, .16, 1.04), .3, .07, 'darkwood', maj=10, mnr=4)  # root crown ring
    # drum skin stretched across the crown, knockable from above
    C((0, .16, 1.08), .3, .3, .05, 'cream', 11)
    C((0, .16, 1.12), .19, .19, .03, 'palewood', 9)
    S((0, .16, 1.15), (.07, .07, .03), 'reedgold', 0)
    for i in range(6):  # lacing pegs round the skin
        a = i*math.tau/6
        S((.32*math.cos(a), .16+.32*math.sin(a), 1.02), (.04,)*3, 'brass', 0)
    # smaller side root drums at knocking height
    for x, y, h, r in ((-.78, -.5, .42, .26), (.8, -.45, .3, .2)):
        C((x, y, h/2), r, r*.85, h, 'bark', 8)
        C((x, y, h+.03), r*.92, r*.92, .05, 'cream', 9)
        ring((x, y, h-.04), r*.95, .03, 'reedgold', maj=9, mnr=3)
    # two soft knockers resting on the moss, offered not required
    for x, y, a in ((-.35, -.72, .5), (.42, -.75, -.4)):
        L((x, y, .1), (x+.3*math.sin(a), y-.22, .12), .025, .02, 'palewood', 5)
        S((x, y, .14), (.075, .07, .07), 'cushion', 0)
    leaf_canopy(0, .35, 1.42, .5)
    for x, y in ((-.55, .62), (.6, .6)):
        S((x, y, .12), (.18, .13, .09), 'moss2', 0)

def thundersnoot_storm_post():
    # storm perch post with a small copper lightning rod and a bell that rings itself
    moss_patch(0, 0, .7)
    C((0, 0, .14), .36, .29, .28, 'darkstone', 8)
    L((0, .12, .1), (-.04, .12, 2.0), .065, .05, 'darkwood', 7)
    # perch bar high and open, storm-watching seat
    L((-.58, .04, 1.78), (.6, .04, 1.84), .042, .042, 'palewood', 7)
    S((-.62, .04, 1.78), (.065,)*3, 'copper', 0); S((.64, .04, 1.84), (.065,)*3, 'copper', 0)
    # copper lightning rod rising past the perch, ball tip, grounding wire down the post
    L((.3, .2, 1.55), (.34, .2, 2.62), .022, .012, 'copper', 6)
    S((.34, .2, 2.68), (.065,)*3, 'amber2', 0)
    L((.3, .2, 1.55), (.14, .16, .9), .012, .012, 'copper', 4)
    L((.14, .16, .9), (.2, .1, .12), .012, .012, 'copper', 4)
    C((.22, .08, .08), .12, .1, .16, 'copper', 7)  # earth plate
    # little storm bell under a cap, free to ring in the wind
    L((-.04, .12, 1.5), (-.52, -.05, 1.58), .028, .024, 'wood', 5)
    C((-.55, -.08, 1.66), .2, .05, .16, 'storm', 8)
    C((-.55, -.08, 1.44), .06, .045, .09, 'brass', 7)
    C((-.55, -.08, 1.3), .14, .06, .18, 'brass', 9)
    S((-.55, -.08, 1.18), (.04,)*3, 'darkwood', 0)
    # storm-grey cloud puff caught on the post top + rain beads
    S((-.18, .18, 2.14), (.3, .24, .17), 'storm', 1)
    S((.12, .2, 2.22), (.24, .2, .15), 'cloud', 1)
    for x, y, z in ((-.4, -.1, 1.95), (-.25, -.16, 1.7), (.45, -.2, 1.5)):
        S((x, y, z), (.03, .026, .06), 'rain', 0)
    # zigzag storm mark painted on a board at the foot (weather sign, not a switch)
    B((.48, -.42, .42), (.34, .05, .5), 'darkwood', (0, 0, -.06))
    poly([(.52, -.46, .62), (.42, -.46, .42), (.52, -.46, .44), (.44, -.46, .24),
          (.6, -.46, .46), (.5, -.46, .46)], 'amber2', thick=.02)
    reeds(-.7, -.45, 4, .75); reeds(.75, .5, 4, .65)

def glimmermoth_lantern_perch():
    # a lantern perch for a light Chorling: warm glow, moths welcome, perch open
    moss_patch(0, 0, .75)
    C((0, 0, .12), .32, .26, .24, 'darkstone', 8)
    L((0, .15, .1), (.03, .15, 1.9), .058, .045, 'darkwood', 7)
    L((.03, .15, 1.86), (.58, .05, 2.0), .036, .03, 'darkwood', 6)
    L((.58, .05, 2.0), (.58, .05, 1.82), .012, .012, 'reedgold', 4)
    lantern(.58, .05, 1.56, .21)
    # perch bar on the other side, at lantern height, for sitting in the glow
    L((-.68, .02, 1.62), (.02, .08, 1.68), .04, .04, 'palewood', 7)
    S((-.72, .02, 1.62), (.06,)*3, 'amber', 0)
    L((.0, .12, 1.3), (-.45, .05, 1.6), .024, .02, 'wood', 5)
    # second small lantern low, lighting the path in
    L((0, .15, .95), (-.4, -.12, 1.02), .026, .022, 'wood', 5)
    lantern(-.42, -.14, .8, .13)
    # glimmermoths: pale wings around the big lantern, drawn to the light
    for x, y, z, a in ((.28, -.3, 1.78, .5), (.86, -.22, 1.36, -.6), (.5, -.42, 1.2, .2), (-.62, -.4, 1.0, -.3)):
        S((x, y, z), (.035, .03, .05), 'cream', 0)
        S((x-.09, y, z+.04), (.1, .045, .02), 'cloud', 0)
        S((x+.09, y, z+.04), (.1, .045, .02), 'amber2', 0)
    for x, y, z in ((.2, -.35, 1.35), (.88, -.3, 1.7), (-.3, -.45, 1.45), (.45, -.5, .95)):
        S((x, y, z), (.035,)*3, 'fleck', 0)  # glow motes
    berries(.55, -.6, .13, 5)
    reeds(-.75, .45, 4, .8)

def lilychime_lily_pad_ring():
    # a ring of lily pads on still water with a raised centre pad; come and go freely
    C((0, 0, .05), 1.05, .95, .1, 'water', 14)
    C((0, 0, .1), .88, .82, .04, 'water2', 14)
    for i in range(7):
        a = i*math.tau/7 + .2
        x, y = .72*math.cos(a), .72*math.sin(a)
        S((x, y, .16), (.34, .3, .05), 'lily' if i % 2 else 'lily2', 1)
        S((x, y, .2), (.2, .17, .035), 'lily2' if i % 2 else 'lily', 0)
    # raised centre pad on a curving stem -- the singing seat
    L((0, .08, .1), (.06, .02, .78), .04, .032, 'reed2', 6)
    S((.08, 0, .86), (.46, .4, .07), 'lily2', 1)
    S((.08, 0, .94), (.32, .27, .05), 'lily', 1)
    # open lily flowers between the pads
    for cx, cy, col in ((-.55, -.55, 'pink'), (.62, -.5, 'pink2'), (.1, .78, 'pink')):
        for i in range(5):
            a = i*math.tau/5
            S((cx+.13*math.cos(a), cy+.11*math.sin(a), .26), (.11, .08, .09), col, 0)
        S((cx, cy, .3), (.07, .06, .06), 'amber2', 0)
    # tiny chime bells on reed stems at the ring's edge, rung by ripples
    for x, y in ((-.95, .3), (.98, .35)):
        L((x, y, 0), (x*.92, y, 1.05), .026, .02, 'reed2', 5)
        C((x*.92, y, .92), .045, .035, .07, 'brass', 7)
        C((x*.92, y, .82), .1, .045, .13, 'brass', 8)
        S((x*.92, y, .73), (.03,)*3, 'darkwood', 0)
    berries(-.3, -.35, .24, 4, .045)
    reeds(-1.05, -.55, 4, .85); reeds(1.05, -.5, 4, .8)

def dewberry_feeding_bowl():
    # a shared-meal bowl on a low stump table: dewberries heaped, room for everyone
    moss_patch(0, 0, .9)
    C((0, 0, .22), .42, .48, .44, 'bark', 9)  # stump table
    ring((0, 0, .45), .42, .035, 'palewood', maj=11, mnr=3)
    S((0, 0, .46), (.34, .34, .04), 'wood', 0)
    # wide open bowl, heaped with dewberries
    C((0, 0, .56), .52, .34, .2, 'clay' if 'clay' in PAL else 'cushion', 12)
    ring((0, 0, .67), .52, .045, 'palewood', maj=14, mnr=4)
    S((0, 0, .68), (.44, .44, .13), 'berry', 1)
    for i in range(10):
        a = i*math.tau/10; r = .16 + .2*(i % 3)/2
        S((r*math.cos(a), r*math.sin(a), .76+rnd(0, .07)), (.075,)*3,
          'berry2' if i % 2 else 'berry', 0)
    S((0, 0, .88), (.08,)*3, 'berry2', 0)
    for i in range(5):  # mint leaves tucked in the heap
        a = i*math.tau/5 + .5
        S((.34*math.cos(a), .34*math.sin(a), .74), (.1, .06, .03), 'leaf2', 0)
    # small side bowls + a water cup, places set all round (shared, not served-to-one)
    for x, y in ((-.78, -.42), (.8, -.38), (-.15, -.85)):
        C((x, y, .14), .24, .15, .16, 'teal' if x < 0 else 'cushion', 9)
        ring((x, y, .23), .24, .03, 'cream', maj=10, mnr=3)
        berries(x, y, .27, 3, .05)
    C((.72, .42, .13), .15, .11, .2, 'cream', 8)  # water cup
    C((.72, .42, .24), .13, .13, .03, 'water2', 8)
    # berry sprig leaning on the stump, freshly picked
    L((-.55, .35, .05), (-.3, .18, .62), .02, .014, 'leaf', 5)
    berries(-.28, .16, .6, 6, .05)
    S((-.42, .28, .42), (.12, .07, .04), 'leaf', 0)
    lantern(.95, .55, .5, .12)
    L((.95, .55, .05), (.95, .55, .66), .028, .024, 'darkwood', 5)

def chorling_song_stones():
    # a ring of small humming stones, each a different note-height; sit in the middle and hum
    moss_patch(0, 0, 1.0)
    S((0, 0, .12), (.4, .4, .1), 'moss2', 1)  # centre cushion of moss
    S((0, 0, .2), (.26, .26, .07), 'deepmoss', 0)
    cols = ['rain', 'sky', 'leaf2', 'cream', 'amber', 'ember', 'berry2', 'teal', 'pink']
    for i in range(9):  # nine stones, nine notes, gap at the front to walk in
        a = i*math.tau/10 + math.tau/20 + .31
        x, y = .78*math.cos(a), .78*math.sin(a)
        h = .42 + .3*abs(math.sin(i*1.7))
        C((x, y, h/2), .17, .12, h, 'stone' if i % 2 else 'darkstone', 7,
          (rnd(-.05, .05), rnd(-.05, .05), 0))
        S((x, y-.08, h+.02), (.1, .07, .06), cols[i], 0)  # coloured note-cap
        S((x, y, .06), (.19, .16, .07), 'moss', 0)
    # faint hum rings rising from the tallest stones
    for x, y, z, r in ((-.55, .55, 1.0, .2), (.6, .5, 1.12, .26), (0, .8, 1.25, .32)):
        ring((x, y, z), r, .014, 'fleck', maj=11, mnr=3)
    berries(-.95, -.55, .12, 5); berries(.98, -.5, .12, 5)
    for x, y in ((-.7, -.75), (.75, -.72)):
        S((x, y, .09), (.15, .11, .07), 'moss2', 0)

def chorling_travel_cushion():
    # an open cushion on a pack frame for riding along -- a seat offered, never a cage:
    # no bars, no lid, no strap over the sitter; step on, step off, any time
    moss_patch(0, 0, .8)
    # wooden pack frame: two side rails + cross slats, like a little open palanquin base
    for sx in (-.42, .42):
        B((sx, 0, .34), (.09, 1.15, .09), 'wood')
        for sy in (-.45, .45):
            L((sx, sy, .02), (sx, sy, .36), .04, .036, 'darkwood', 6)
    for sy in (-.48, -.16, .16, .48):
        B((0, sy, .4), (.95, .2, .06), 'palewood')
    # rolled blanket under the cushion, travelling colours
    L((-.34, .52, .5), (.34, .52, .5), .11, .11, 'cloth', 8)
    ring((-.2, .52, .5), .115, .02, 'reedgold', rot=(0, math.pi/2, 0), maj=8, mnr=3)
    ring((.2, .52, .5), .115, .02, 'reedgold', rot=(0, math.pi/2, 0), maj=8, mnr=3)
    # the open cushion itself: plump, dimpled, low back bolster only at the rear
    S((0, -.02, .56), (.44, .42, .17), 'cushion', 1)
    S((0, -.02, .66), (.34, .32, .11), 'cushion2', 1)
    S((0, -.02, .7), (.2, .19, .06), 'cushion', 0)
    L((-.36, .38, .62), (.36, .38, .62), .13, .13, 'cushion2', 8)  # rear bolster
    S((-.4, .38, .62), (.09,)*3, 'amber', 0); S((.4, .38, .62), (.09,)*3, 'amber', 0)
    for i in range(4):  # cushion buttons
        a = i*math.tau/4 + .78
        S((.18*math.cos(a), -.02+.17*math.sin(a), .72), (.03,)*3, 'cream', 0)
    # little lantern + dewberry pouch hung on the frame corners for the road
    lantern(-.55, -.55, .62, .12)
    L((-.42, -.48, .4), (-.55, -.55, .8), .02, .017, 'darkwood', 5)
    S((.55, -.5, .42), (.15, .13, .17), 'teal', 0)  # pouch
    C((.55, -.5, .58), .1, .13, .08, 'reedgold', 8)
    berries(.55, -.5, .62, 4, .04)
    # shoulder straps coiled loose on the ground beside the frame (for the carrier)
    ring((-.72, .35, .07), .2, .035, 'bark', maj=10, mnr=4)
    ring((-.72, .35, .14), .16, .03, 'wood', maj=10, mnr=4)
    reeds(.85, .55, 4, .7)

PROPS = [('drizzlet_rain_basin', drizzlet_rain_basin, 'Drizzlet rain basin: stone bowl catching rain under a leaf spout, open rim perch'),
         ('puffernote_wind_perch', puffernote_wind_perch, 'Puffernote wind perch: open bar with streaming ribbons and a free pinwheel'),
         ('mossbell_moss_cradle', mossbell_moss_cradle, 'Mossbell moss cradle in a hollow log with sprouts and a moss-wrapped bell'),
         ('hushcap_quiet_nook', hushcap_quiet_nook, 'Hushcap quiet nook: soft moss ring under a broad mushroom cap, still and open'),
         ('cindersong_ember_hearth', cindersong_ember_hearth, 'Cindersong ember hearth: safe stone ring, banked embers, warm perch stone'),
         ('knockroot_root_drum', knockroot_root_drum, 'Knockroot root drum: root arch with a knockable skin top and side drums'),
         ('thundersnoot_storm_post', thundersnoot_storm_post, 'Thundersnoot storm post: open perch, copper lightning rod, wind-rung bell'),
         ('glimmermoth_lantern_perch', glimmermoth_lantern_perch, 'Glimmermoth lantern perch: warm lantern, glow-side perch bar, moths welcome'),
         ('lilychime_lily_pad_ring', lilychime_lily_pad_ring, 'Lilychime lily pad ring: pads on still water, raised centre seat, chime bells'),
         ('dewberry_feeding_bowl', dewberry_feeding_bowl, 'Dewberry feeding bowl: shared-meal bowl on a stump, places set all round'),
         ('chorling_song_stones', chorling_song_stones, 'Chorling song stones: ring of nine note-capped humming stones, open gap to enter'),
         ('chorling_travel_cushion', chorling_travel_cushion, 'Chorling travel cushion: open cushion on a pack frame, a seat offered never a cage')]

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
kit, mat = 'chorling_habitats', 'ChorlingHabitatsVertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_chorling_habitats.py',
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
