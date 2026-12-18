"""Great Plains story kit. Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_great_plains_story.py -- [--sheet /abs/sheet.png]
Writes art/models/great_plains_story/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE vertex-colour material.
Lore: Great Plains outside the Tree, fixed wind (grass/ribbons lean one way), foxes show
the Great Beyond (other trees on the horizon), Outer Watch posts, eastern waystation with
Sedge's lantern still lit + note (lantern/note only, no figure, no reveal), ancient-tech
bridge for the finale defence, Chorlings carry the promise home as small lights and are
never caged, every chapter ends on a light. Cozy storybook; no open mystery answered.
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
random.seed(2417)
# Great Plains anchors: windgrass gold-green, dry earth, big-sky blue, lantern amber
PAL = dict(grass='7a9a44', grass2='a8b85c', grassgold='d8c06a', seedhead='e8d88c',
           earth='9a7a52', earth2='b89a6a', dust='cbb287', sky='8fc3d8', sky2='c4e2ea',
           amber='f0a83c', amber2='ffcf7a', cream='f0e8d0', paper='f8f2dc',
           wood='6b4a30', darkwood='4c3420', palewood='a8885c', thatch='c8a85c', thatch2='a88848',
           stone='8a8d84', darkstone='5f645c', pale='cfd4c4', ancient='9fc4bd', ancient2='6f9a94',
           brass='b08a4c', iron='4c5258', red='c45c4c', rust='d87a4c', fox='e08a44', fox2='b85f2e',
           teal='3f8a7a', horizon='6f97a0', horizon2='547e8a', leaf='5f8a5c', leaf2='7aa86e',
           cloth='b8c8c0', sack='c8b088', berry='7a5aa8', fleck='fff0b0')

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

def lantern(cx, cy, cz, r=0.16):
    S((cx, cy, cz), (r, r*0.92, r*1.18), 'amber', 1)
    ring((cx, cy, cz+r*1.12), r*0.62, .018, 'brass', maj=7, mnr=3)
    ring((cx, cy, cz-r*1.12), r*0.62, .018, 'brass', maj=7, mnr=3)
    S((cx, cy, cz), (r*0.45, r*0.4, r*0.55), 'amber2', 0)

def windgrass(cx, cy, n=6, h=0.85, spread=0.22):
    # fixed wind: every blade leans the same way, toward +X (east, the way on)
    for i in range(n):
        x = cx + rnd(-spread, spread); y = cy + rnd(-spread, spread)
        hh = h * rnd(0.75, 1.15)
        L((x, y, 0), (x+hh*0.38, y, hh), .022, .007, 'grass' if i % 2 else 'grass2', 5)
        if i % 2 == 0:
            L((x+hh*0.38, y, hh), (x+hh*0.52, y, hh+0.14), .032, .01, 'seedhead', 5)

def stones(cx, cy, n=4, r=0.14):
    for i in range(n):
        a = i*math.tau/max(n, 1) + rnd(-.3, .3)
        S((cx+r*1.6*math.cos(a), cy+r*1.3*math.sin(a), r*0.45),
          (r*rnd(.8, 1.2), r*.85, r*.6), 'stone' if i % 2 else 'darkstone', 0)

def ground_disc(r=0.95, col='grass2'):
    C((0, 0, .05), r, r*0.92, .1, col, 12)
    C((0, 0, .11), r*0.78, r*0.72, .04, 'dust', 12)

# ---------------- Great Plains story kit ----------------
def outer_watch_post():
    # Outer Watch: raised lookout over the plains, lantern lit, banner in the fixed wind
    ground_disc(1.05)
    for dx in (-0.55, 0.55):
        for dy in (-0.45, 0.45):
            L((dx*1.25, dy*1.25, .05), (dx, dy, 1.7), .06, .05, 'darkwood', 6)
    B((0, 0, 1.76), (1.5, 1.2, .12), 'wood')
    for i in range(4):  # deck planks
        B((-0.56+i*0.37, 0, 1.84), (.32, 1.14, .05), 'palewood' if i % 2 else 'wood')
    for dx in (-0.68, 0.68):  # railing posts + rails (front rail low, camera side)
        for dy in (-0.52, 0.52):
            L((dx, dy, 1.82), (dx, dy, 2.35), .035, .03, 'darkwood', 5)
    L((-0.68, .52, 2.32), (0.68, .52, 2.32), .03, .03, 'wood', 5)
    L((-0.68, -.52, 2.08), (0.68, -.52, 2.08), .028, .028, 'wood', 5)
    L((-0.68, -.52, 2.32), (-0.68, .52, 2.32), .03, .03, 'wood', 5)
    L((0.68, -.52, 2.32), (0.68, .52, 2.32), .03, .03, 'wood', 5)
    # ladder up the camera-left side
    L((-0.95, -.3, .05), (-0.72, -.3, 1.78), .035, .03, 'darkwood', 5)
    L((-0.95, .18, .05), (-0.72, .18, 1.78), .035, .03, 'darkwood', 5)
    for i in range(5):
        z = .35+i*.34; x = -0.95+(z/1.78)*0.23
        L((x, -.3, z), (x, .18, z), .022, .022, 'palewood', 5)
    # roof on back posts, thatch, tilted with the wind
    for dx in (-0.62, 0.62):
        L((dx, .48, 1.82), (dx, .48, 3.0), .04, .035, 'darkwood', 5)
    B((0, .18, 3.08), (1.7, 1.25, .1), 'thatch', (0.34, -0.06, 0))
    B((0, .24, 3.18), (1.5, .95, .07), 'thatch2', (0.34, -0.06, 0))
    L((-0.85, -.38, 2.88), (0.85, -.38, 2.88), .04, .04, 'darkwood', 6)
    # watch lantern hung at the front corner + supply crate + bedroll
    L((0.68, -.52, 2.32), (0.68, -.52, 2.14), .012, .012, 'brass', 4)
    lantern(0.68, -.52, 1.94, .15)
    B((-0.42, .3, 2.02), (.42, .36, .34), 'palewood')
    B((-0.42, .3, 2.02), (.46, .1, .38), 'darkwood')
    L((0.35, .38, 1.95), (0.35, -.05, 1.95), .11, .11, 'teal', 7)
    # banner streaming east (+X) in the fixed wind
    L((0, .48, 3.0), (0, .48, 3.55), .028, .02, 'darkwood', 5)
    poly([(0, .46, 3.52), (0.85, .46, 3.38), (0.62, .46, 3.28), (0, .46, 3.22)], 'red', thick=.035)
    S((0.3, .44, 3.38), (.07, .03, .07), 'amber2', 0)
    windgrass(-0.95, -0.7, 5, .8); windgrass(1.0, 0.65, 5, .75); windgrass(0.9, -0.75, 4, .7)
    stones(0.75, 0.1, 3, .12)

def waystation_lantern_shrine():
    # Sedge's lantern, still lit, and the note left with it. Lantern and note only:
    # no figure, no reveal -- someone is alive and gone east, and the light stays on.
    ground_disc(1.0)
    C((0, .1, .22), .58, .48, .3, 'darkstone', 10)
    C((0, .1, .5), .46, .4, .28, 'stone', 10)
    B((0, .1, .72), (1.0, .8, .14), 'pale')
    # little shrine house: two posts, back board, pitched thatch roof
    for dx in (-0.4, 0.4):
        L((dx, .32, .78), (dx, .32, 1.85), .045, .04, 'darkwood', 6)
        L((dx, -.18, .78), (dx, -.18, 1.62), .04, .035, 'darkwood', 6)
    B((0, .36, 1.3), (.92, .07, 1.05), 'wood')
    B((-0.3, .05, 1.98), (.85, 1.0, .09), 'thatch', (0.12, -0.5, 0))
    B((0.3, .05, 1.98), (.85, 1.0, .09), 'thatch2', (0.12, 0.5, 0))
    L((0, .05, 2.22), (0, .05, 2.3), .05, .03, 'darkwood', 6)
    # THE lantern, lit, centre stage
    L((0, .05, 1.92), (0, .05, 1.68), .014, .014, 'brass', 4)
    lantern(0, .02, 1.42, .24)
    # the note, pinned open beside the lantern, writing lines suggested not readable
    B((0.42, .3, 1.28), (.34, .04, .46), 'paper', (0, 0, -0.06))
    for i in range(4):
        B((0.42, .27, 1.42-i*.1), (.24-i*.02, .02, .028), 'teal', (0, 0, -0.06))
    S((0.42, .26, 1.52), (.035,)*3, 'red', 0)
    # small offerings left by travellers: cup, berries, a second tiny unlit lantern
    C((-0.38, -.28, .86), .09, .07, .13, 'cream', 8)
    for x, y in ((-0.2, -.34), (-0.1, -.3), (-0.16, -.42)):
        S((x, y, .83), (.045,)*3, 'berry', 0)
    lantern(0.42, -.32, .92, .09)
    # path stones leading east, away
    for i in range(3):
        S((0.55+i*.42, -.55-i*.12, .07), (.2, .15, .06), 'stone' if i % 2 else 'pale', 0)
    windgrass(-0.9, -0.55, 5, .85); windgrass(-0.85, 0.6, 4, .7); windgrass(0.95, 0.55, 4, .75)

def windgrass_tuft_cluster():
    # the plains' fixed wind made visible: every blade leans east, seed heads gold
    ground_disc(1.1, 'grass')
    for cx, cy, n, h in ((-0.55, 0.3, 7, 1.0), (0.35, 0.45, 6, .9), (-0.15, -0.35, 7, 1.05),
                         (0.7, -0.25, 5, .8), (-0.8, -0.3, 5, .75), (0.05, 0.05, 6, 1.15)):
        windgrass(cx, cy, n, h, .2)
    for x, y in ((-0.4, -0.65), (0.55, 0.7), (0.85, 0.25)):  # pale plain flowers
        L((x, y, 0), (x+.12, y, .42), .016, .01, 'grass', 4)
        S((x+.14, y, .47), (.07, .06, .06), 'cream', 0)
        S((x+.14, y-.04, .47), (.035,)*3, 'amber', 0)
    stones(0.15, -0.75, 3, .11)
    S((-0.7, 0.65, .08), (.2, .15, .09), 'earth2', 0)

def ancient_bridge_segment():
    # one span of the ancient-tech bridge: pale old stone + quiet teal inlay, no maker shown
    # deck slabs
    for i in range(5):
        x = -1.44+i*0.72
        B((x, 0, 1.02), (.68, 1.5, .16), 'pale' if i % 2 else 'stone')
        B((x, 0, 1.13), (.6, .5, .05), 'ancient' if i % 2 else 'ancient2')
    # side beams + rails
    for sy in (-0.72, 0.72):
        B((0, sy, .88), (3.6, .16, .22), 'darkstone')
        L((-1.75, sy, 1.62), (1.75, sy, 1.62), .05, .05, 'ancient2', 6)
        for x in (-1.7, -0.85, 0, 0.85, 1.7):
            L((x, sy, 1.1), (x, sy, 1.62), .045, .04, 'stone', 6)
            S((x, sy, 1.7), (.07, .06, .07), 'brass', 0)
    # arch under the span + pier feet in the dust
    pts = [(-1.7, 0, .1), (-1.15, 0, .62), (-0.5, 0, .84), (0.2, 0, .88), (0.9, 0, .74), (1.55, 0, .35), (1.8, 0, .08)]
    for a, b in zip(pts, pts[1:]):
        L(a, b, .14, .14, 'stone', 7)
    for x in (-1.65, 1.65):
        C((x, 0, .3), .42, .34, .6, 'darkstone', 8)
        B((x, 0, .66), (.7, 1.3, .18), 'stone')
    # end pylons with inlay rings (old craft, unexplained and unlabelled)
    for x in (-1.82, 1.82):
        B((x, 0, 1.15), (.3, 1.15, 1.5), 'pale')
        ring((x, -.6, 1.45), .2, .04, 'ancient', rot=(math.pi/2, 0, 0), maj=10, mnr=4)
        S((x, -.62, 1.45), (.07, .04, .07), 'amber2', 0)
        C((x, 0, 2.02), .3, .08, .28, 'ancient2', 4, (0, 0, math.pi/4))
    windgrass(-1.5, -0.95, 4, .7); windgrass(1.45, 0.95, 4, .65)

def horizon_tree_silhouette():
    # the Great Beyond: another great tree far away, blue with distance, smaller kin beside
    C((0, .15, .06), 1.55, 1.4, .12, 'horizon2', 12)
    C((0, .15, .14), 1.3, 1.18, .05, 'grass', 12)
    # main distant tree
    L((0, .3, .1), (0.06, .3, 1.5), .3, .2, 'horizon2', 8)
    L((0.06, .3, 1.3), (-0.75, .32, 2.1), .13, .07, 'horizon2', 6)
    L((0.06, .3, 1.45), (0.85, .3, 2.25), .13, .07, 'horizon2', 6)
    L((0.06, .3, 1.5), (0.1, .3, 2.6), .15, .08, 'horizon2', 6)
    for x, y, z, r, col in ((0, .3, 3.0, 1.05, 'horizon'), (-0.95, .32, 2.45, .68, 'horizon2'),
                            (1.0, .3, 2.6, .72, 'horizon'), (-0.45, .28, 3.35, .6, 'leaf'),
                            (0.55, .3, 3.4, .62, 'horizon'), (0.05, .26, 3.75, .55, 'leaf2')):
        S((x, y, z), (r, r*.72, r*.78), col, 1)
    # tiny lit windows in the far canopy: someone lives there too (a light, not an answer)
    for x, z in ((-0.5, 2.9), (0.35, 3.2), (0.85, 2.55), (-0.95, 2.4)):
        S((x, -.28, z), (.055, .04, .055), 'amber2', 0)
    # smaller companion tree
    L((-1.55, -.25, .1), (-1.5, -.25, .95), .14, .1, 'horizon2', 7)
    S((-1.5, -.25, 1.45), (.62, .46, .52), 'horizon', 1)
    S((-1.85, -.25, 1.2), (.4, .32, .36), 'leaf', 0)
    S((-1.5, -.62, 1.35), (.045, .035, .045), 'amber2', 0)
    windgrass(1.35, -0.55, 5, .75); windgrass(-0.6, -0.8, 4, .65)
    S((1.15, -0.15, .1), (.28, .2, .12), 'earth2', 0)

def fox_scout_cairn():
    # fox scout cairn: stacked waystones, an orange pennant, and a small fox keeping watch
    ground_disc(0.95)
    # cairn of stacked stones
    layers = [(.52, .2), (.42, .48), (.32, .74), (.22, .97)]
    for i, (r, z) in enumerate(layers):
        S((-0.35, .25, z), (r, r*.85, .2), 'stone' if i % 2 else 'darkstone', 1)
        S((-0.35+r*.7, .1, z-.05), (r*.45, r*.4, .14), 'pale', 0)
    L((-0.35, .25, 1.05), (-0.35, .25, 1.72), .028, .02, 'darkwood', 5)
    poly([(-0.35, .23, 1.7), (0.45, .23, 1.56), (0.28, .23, 1.44), (-0.35, .23, 1.38)], 'fox', thick=.035)
    S((-0.05, .21, 1.54), (.06, .03, .06), 'cream', 0)
    # sitting fox, facing camera-east, tail curled round (a friend, not a villain)
    fx, fy = 0.48, -0.28
    C((fx, fy, .34), .3, .17, .62, 'fox', 9)
    S((fx, fy-.14, .3), (.2, .12, .26), 'cream', 0)
    S((fx, fy, .82), (.24, .21, .22), 'fox', 1)
    C((fx, fy-.24, .74), .11, .045, .22, 'cream', 7, (math.pi/2.3, 0, 0))
    S((fx, fy-.36, .7), (.045,)*3, 'darkwood', 0)
    for sx in (-1, 1):
        C((fx+sx*.15, fy+.02, 1.08), .09, .015, .26, 'fox2', 5, (0, sx*0.22, 0))
        S((fx+sx*.1, fy-.19, .88), (.04, .03, .04), 'darkwood', 0)
        L((fx+sx*.17, fy-.12, .3), (fx+sx*.19, fy-.3, .06), .055, .045, 'fox2', 6)
        S((fx+sx*.19, fy-.34, .06), (.08, .1, .05), 'darkwood', 0)
    # big tail curled around the side, cream tip
    for x, y, z, r, col in ((fx+.34, fy+.18, .22, .17, 'fox'), (fx+.42, fy-.08, .18, .16, 'fox'),
                            (fx+.34, fy-.34, .16, .14, 'fox2'), (fx+.18, fy-.46, .14, .11, 'cream')):
        S((x, y, z), (r, r*.9, r*.8), col, 0)
    # scout satchel + paw-print stones trailing east
    B((fx-.38, fy+.05, .22), (.3, .14, .36), 'teal', (0, 0, .15))
    B((fx-.38, fy-.04, .3), (.26, .04, .16), 'amber')
    for i in range(3):
        S((-0.05+i*.34, -0.72-i*.08, .06), (.09, .07, .035), 'darkstone', 0)
    lantern(-0.72, -0.45, .4, .12)
    L((-0.72, -.45, .08), (-0.72, -.45, .58), .028, .024, 'darkwood', 5)
    windgrass(0.05, 0.75, 5, .8); windgrass(-0.95, 0.15, 4, .65)

def wind_ribbon_pole():
    # ribbons stream in the fixed wind so travellers can read it at a glance
    ground_disc(0.9)
    stones(0, 0, 5, .16)
    L((0, 0, .05), (0.06, 0, 2.9), .055, .04, 'darkwood', 7)
    for z in (0.7, 1.45, 2.2):
        ring((z*0.02, 0, z), .085, .026, 'brass', maj=8, mnr=3)
    S((0.06, 0, 2.98), (.08,)*3, 'amber2', 0)
    # three ribbons, all streaming east (+X), wavy segmented strips
    for z0, col, ln in ((2.78, 'red', 1.5), (2.42, 'amber', 1.25), (2.06, 'teal', 1.05)):
        pts = [(0.05, 0, z0)]
        for i in range(1, 5):
            pts.append((0.05+ln*i/4, 0, z0 - i*0.055 + (0.07 if i % 2 else -0.02)))
        for a, b in zip(pts, pts[1:]):
            mx, mz = (a[0]+b[0])/2, (a[2]+b[2])/2
            ang = math.atan2(b[2]-a[2], b[0]-a[0])
            seg = math.hypot(b[0]-a[0], b[2]-a[2])
            B((mx, 0, mz), (seg+0.03, .035, .17), col, (0, -ang, 0))
        S((pts[-1][0]+.05, 0, pts[-1][2]), (.05, .035, .05), 'cream', 0)
    # small wind bells low on the pole
    for sx in (-1, 1):
        L((0.02, 0, 1.62), (sx*0.34, -.05, 1.66), .022, .018, 'darkwood', 5)
        C((sx*0.34, -.05, 1.5), .09, .045, .16, 'brass', 8)
        S((sx*0.34, -.05, 1.4), (.035,)*3, 'darkwood', 0)
    lantern(-0.42, -0.35, .42, .12)
    L((-0.42, -.35, .08), (-0.42, -.35, .6), .028, .024, 'darkwood', 5)
    windgrass(0.75, 0.5, 6, .9); windgrass(-0.8, 0.45, 5, .75); windgrass(0.6, -0.65, 4, .7)

def road_home_signpost():
    # the road home: east to the waystation, west home to the Tree, lantern for both
    ground_disc(0.95)
    L((0, 0, .05), (0.03, 0, 2.15), .065, .05, 'darkwood', 7)
    C((0, 0, .14), .34, .27, .22, 'darkstone', 8)
    # east board (waystation) with lantern dot; west board (home) with tree dot
    B((0.5, 0, 1.82), (1.0, .07, .26), 'palewood', (0, 0, -0.03))
    C((1.06, 0, 1.8), .13, .01, .24, 'palewood', 4, (0, math.pi/2, 0))
    S((0.28, -.06, 1.82), (.075, .03, .075), 'amber', 0)
    B((0.62, -.06, 1.82), (.42, .03, .05), 'darkwood')
    B((-0.5, 0, 1.42), (1.0, .07, .26), 'wood', (0, 0, 0.03))
    C((-1.06, 0, 1.44), .13, .01, .24, 'wood', 4, (0, -math.pi/2, 0))
    S((-0.28, -.06, 1.5), (.09, .03, .09), 'leaf', 0)
    B((-0.28, -.06, 1.36), (.035, .03, .12), 'darkwood')
    B((-0.64, -.06, 1.42), (.36, .03, .05), 'cream')
    # small board down to the bridge road
    B((0.38, 0, 1.05), (.76, .06, .2), 'ancient', (0, 0, -0.05))
    S((0.2, -.05, 1.05), (.06, .025, .06), 'ancient2', 0)
    # lantern hung under the east board: a light for whoever comes next
    L((0.82, 0, 1.68), (0.82, -.08, 1.5), .012, .012, 'brass', 4)
    lantern(0.82, -.1, 1.3, .14)
    S((0.03, 0, 2.24), (.09, .08, .1), 'amber2', 0)
    ring((0.03, 0, 2.14), .07, .02, 'brass', maj=7, mnr=3)
    # worn path stones both ways
    for i, sx in enumerate((1, 1, -1, -1)):
        S((sx*(0.5+(i % 2)*.45), -0.62-(i % 2)*.1, .06), (.2, .14, .055), 'stone' if i % 2 else 'pale', 0)
    windgrass(-0.85, 0.5, 5, .85); windgrass(0.9, 0.55, 5, .8); windgrass(-0.7, -0.6, 4, .65)

def bridge_lantern_pair():
    # twin lanterns guarding the bridge approach: the finale defence ends on a light
    B((0, 0, .09), (2.3, 1.15, .18), 'stone')
    B((0, 0, .21), (2.0, .85, .07), 'pale')
    for sx in (-1, 1):
        x = sx*0.88
        C((x, 0, .42), .3, .24, .36, 'darkstone', 8)
        B((x, 0, .95), (.34, .4, .78), 'pale')
        B((x, -.22, .95), (.2, .04, .5), 'ancient')
        ring((x, -.25, 1.12), .11, .028, 'ancient2', rot=(math.pi/2, 0, 0), maj=9, mnr=3)
        C((x, 0, 1.48), .34, .1, .3, 'ancient2', 4, (0, 0, math.pi/4))
        lantern(x, -.32, 1.28, .17)
        L((x, -.1, 1.52), (x, -.32, 1.5), .02, .016, 'darkwood', 5)
        S((x, 0, 1.7), (.06,)*3, 'brass', 0)
    # rope of small lights strung between the pair, sagging gently
    pts = [(-0.88, -.18, 1.62), (-0.45, -.24, 1.44), (0, -.26, 1.38), (0.45, -.24, 1.44), (0.88, -.18, 1.62)]
    for a, b in zip(pts, pts[1:]):
        L(a, b, .014, .014, 'darkwood', 4)
    for x, y, z in pts[1:-1]:
        S((x, y, z-.09), (.055, .05, .07), 'amber', 0)
    windgrass(-1.25, 0.55, 4, .7); windgrass(1.25, 0.55, 4, .7)
    stones(0, 0.75, 3, .1)

def waystation_supply_cache():
    # waystation stores left for the next traveller: crates, sacks, barrel, tarp shade
    ground_disc(1.15)
    for dx in (-0.85, 0.85):
        for dy in (-0.5, 0.55):
            L((dx, dy, .05), (dx*0.92, dy, 1.75), .045, .038, 'darkwood', 6)
    B((0, 0.02, 1.86), (2.05, 1.35, .08), 'cloth', (0.22, -0.05, 0))
    for tx in (-0.62, 0.0, 0.62):
        B((tx, 0.0, 1.93), (.34, 1.28, .045), 'teal', (0.22, -0.05, 0))
    # crates, one open with bread-rounds and apples
    B((-0.55, -0.15, .38), (.72, .62, .62), 'palewood')
    B((-0.55, -0.15, .38), (.78, .14, .66), 'darkwood')
    B((-0.55, -0.15, .38), (.14, .68, .66), 'wood')
    B((0.28, 0.28, .3), (.6, .52, .48), 'wood')
    B((0.28, 0.28, .56), (.66, .58, .07), 'darkwood')
    B((-0.5, 0.42, .78), (.56, .44, .3), 'palewood', (0, 0, .18))
    for x, y in ((-0.68, -0.28), (-0.42, -0.05), (-0.6, 0.05)):
        S((x, y, .74), (.11, .1, .07), 'thatch', 0)
    for x, y in ((-0.35, -0.32), (-0.3, -0.12)):
        S((x, y, .75), (.06,)*3, 'red', 0)
    # grain sacks + water barrel
    for x, y, col in ((0.72, -0.35, 'sack'), (0.45, -0.52, 'thatch2')):
        S((x, y, .32), (.3, .26, .34), col, 1)
        C((x, y, .68), .12, .16, .14, 'darkwood', 7)
    C((0.95, 0.35, .42), .3, .3, .78, 'wood', 10)
    ring((0.95, 0.35, .68), .31, .03, 'iron', maj=12, mnr=3)
    ring((0.95, 0.35, .2), .31, .03, 'iron', maj=12, mnr=3)
    C((0.95, 0.35, .83), .26, .26, .04, 'sky', 10)
    # note board: take what you need, leave what you can (lines, not readable text)
    B((-0.95, -0.42, .95), (.44, .05, .56), 'paper', (0, 0, .05))
    B((-0.95, -0.38, 1.26), (.5, .04, .09), 'darkwood')
    for i in range(3):
        B((-0.95, -0.46, 1.08-i*.14), (.32-i*.04, .02, .035), 'teal')
    lantern(0.85, -0.55, 1.25, .13)
    L((0.8, -.5, 1.72), (0.85, -.55, 1.44), .012, .012, 'brass', 4)
    windgrass(-1.15, 0.6, 4, .7); windgrass(1.2, -0.6, 4, .65)

def chorling_road_friend_perch():
    # an open roadside perch for a Chorling friend: offered, never caged, small lights near
    ground_disc(0.95)
    # curving branch rising from a root mound, open to the sky on every side
    S((0, .25, .2), (.5, .42, .2), 'earth2', 1)
    L((0, .25, .1), (-0.12, .22, .85), .11, .085, 'darkwood', 7)
    L((-0.12, .22, .85), (0.05, .18, 1.5), .08, .06, 'wood', 7)
    L((0.05, .18, 1.5), (0.55, .12, 1.78), .055, .04, 'wood', 6)
    L((-0.05, .2, 1.2), (-0.62, .14, 1.55), .045, .03, 'wood', 6)
    # soft open nest-cup on the main fork (a cushion, not a cage: no bars, no roof)
    C((0.08, .1, 1.58), .34, .24, .16, 'thatch', 10)
    ring((0.08, .1, 1.66), .33, .05, 'grassgold', maj=12, mnr=4)
    S((0.08, .08, 1.66), (.26, .22, .08), 'cloth', 1)
    S((-0.05, .02, 1.72), (.07, .06, .06), 'berry', 0)
    S((0.2, .16, 1.72), (.06,)*3, 'red', 0)
    # leaf tufts at branch ends
    for x, y, z, r in ((0.62, .1, 1.92, .3), (-0.7, .12, 1.68, .26), (0.15, .2, 1.95, .24)):
        S((x, y, z), (r, r*.8, r*.75), 'leaf', 1)
        S((x+.12, y-.08, z+.1), (r*.6, r*.5, r*.5), 'leaf2', 0)
    # small lights carried home: glow motes drifting east on the fixed wind
    for x, y, z in ((-0.45, -.3, 1.25), (0.0, -.42, 1.55), (0.5, -.35, 1.8), (0.95, -.28, 2.0), (-0.75, -.2, .95)):
        S((x, y, z), (.045,)*3, 'fleck', 0)
    # berry sprig + water cup left out for a friend
    for x, y, z in ((-0.55, -0.45, .3), (-0.45, -0.55, .24), (-0.62, -0.58, .2)):
        S((x, y, z), (.055,)*3, 'berry', 0)
    L((-0.55, -.45, .05), (-0.55, -.45, .3), .02, .014, 'grass', 4)
    C((0.55, -0.5, .14), .16, .12, .2, 'stone', 8)
    C((0.55, -0.5, .25), .13, .13, .03, 'sky2', 8)
    lantern(-0.78, 0.45, .45, .11)
    L((-0.78, .45, .08), (-0.78, .45, .62), .026, .022, 'darkwood', 5)
    windgrass(0.85, 0.5, 5, .8); windgrass(-0.9, -0.35, 4, .65)

PROPS = [('outer_watch_post', outer_watch_post, 'Outer Watch lookout post with lit lantern and east-streaming banner'),
         ('waystation_lantern_shrine', waystation_lantern_shrine, "Sedge's lantern still lit at the eastern waystation, note pinned beside it"),
         ('windgrass_tuft_cluster', windgrass_tuft_cluster, 'Windgrass tufts all leaning east in the fixed wind, gold seed heads'),
         ('ancient_bridge_segment', ancient_bridge_segment, 'Ancient-tech bridge span: pale stone, teal inlay, arch and pylons'),
         ('horizon_tree_silhouette', horizon_tree_silhouette, 'Great Beyond: a far great tree blue with distance, tiny lit windows'),
         ('fox_scout_cairn', fox_scout_cairn, 'Fox scout cairn with orange pennant and a sitting fox keeping watch'),
         ('wind_ribbon_pole', wind_ribbon_pole, 'Wind ribbon pole: three ribbons streaming east, small wind bells'),
         ('road_home_signpost', road_home_signpost, 'Road-home signpost: east to waystation, west home, lantern for both'),
         ('bridge_lantern_pair', bridge_lantern_pair, 'Twin bridge-approach lanterns strung with small lights'),
         ('waystation_supply_cache', waystation_supply_cache, 'Waystation supply cache under a tarp: crates, sacks, barrel, note board'),
         ('chorling_road_friend_perch', chorling_road_friend_perch, 'Open Chorling road-friend perch with nest cushion and glow motes, never caged')]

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
kit, mat = 'great_plains_story', 'GreatPlainsStoryVertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_great_plains_story.py',
         tri_budget=TRI_BUDGET, props=rows), indent=2) + '\n')
print('DONE', len(all_rows), flush=True)

if sheet_path:
    clear(); sheet_path.parent.mkdir(parents=True, exist_ok=True)
    for i, row in enumerate(all_rows):
        bpy.ops.import_scene.gltf(filepath=str(ROOT / 'art/models' / row['kit'] / (row['id'] + '.glb')))
        for ob in bpy.context.selected_objects:
            if ob.parent is None:
                ob.location = ((i % 4) * 5.2 - 7.8, -(i // 4) * 7.6 + 7.6, 0)
    bpy.ops.mesh.primitive_plane_add(size=80, location=(0, 0, -.01))
    pl = bpy.context.object; pm = bpy.data.materials.new('g'); pm.use_nodes = True
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.42, .5, .22, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.66, .8, .86, 1); sc.world = w
    sun = bpy.data.lights.new('s', 'SUN'); sun.energy = 3.5
    so = bpy.data.objects.new('s', sun); so.rotation_euler = (math.radians(50), 0, math.radians(-30))
    sc.collection.objects.link(so)
    cam = bpy.data.cameras.new('c'); cam.type = 'ORTHO'; cam.ortho_scale = 24.0
    co = bpy.data.objects.new('c', cam); co.location = (0, -28, 16)
    co.rotation_euler = (math.radians(62), 0, 0); sc.collection.objects.link(co); sc.camera = co
    sc.render.engine = 'CYCLES'; sc.cycles.samples = 16; sc.cycles.device = 'CPU'
    sc.render.resolution_x = 1800; sc.render.resolution_y = 1350
    sc.render.filepath = str(sheet_path); bpy.ops.render.render(write_still=True)
    print('SHEET', sheet_path, flush=True)
