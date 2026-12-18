"""Weeping Roots story kit. Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_weeping_roots_story.py -- [--sheet /abs/sheet.png]
Writes art/models/weeping_roots_story/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE vertex-colour material.
Lore: rain, wet roots, Morel, rain chains, drip basins, older things under the village,
cozy never grim, Chorling perch open (never caged), old root door stays closed --
no open mystery is answered visually.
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
random.seed(2718)
PAL = dict(bark='4a3423', bark2='65452c', bark3='7d5a38', wetbark='38271c',
           moss='4f7d43', moss2='6da356', teal='2f7a6e', teal2='4aa08c',
           rain='6d8a9c', rain2='93b3c4', puddle='54788c', drop='b9d6e2',
           amber='f0a83c', amber2='ffcf7a', cream='f0e4c8', paper='f8f0da',
           violet='7a5aa8', violet2='9a7cc4', lilac='c4aede', brass='b08a4c',
           stone='6d7a72', darkstone='48544c', clay='a87050', iron='454e54',
           sap='c46a14', sap2='e89420', leaf='3f7a3a', red='b85448')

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
    S((cx, cy, cz), (r, r*0.92, r*1.18), 'amber', 0)
    ring((cx, cy, cz+r*1.12), r*0.62, .018, 'brass', maj=6, mnr=3)
    ring((cx, cy, cz-r*1.12), r*0.62, .018, 'brass', maj=6, mnr=3)
    S((cx, cy, cz), (r*0.45, r*0.4, r*0.55), 'amber2', 0)

def puddle(cx=0, cy=0, r=0.9):
    C((cx, cy, .035), r, r*.92, .07, 'puddle', 12)
    C((cx, cy, .075), r*.78, r*.78, .02, 'rain2', 12)

def drops(cx, cy, top, n=3, spread=.3):
    for i in range(n):
        x = cx + (i-(n-1)/2)*spread
        S((x, cy, top-rnd(.05,.3)), (.035, .03, .07), 'drop', 0)

def mushroom(cx, cy, h, capr, cap='violet', stem='cream'):
    C((cx, cy, h*.42), capr*.34, capr*.26, h*.84, stem, 7)
    S((cx, cy, h), (capr, capr*.92, capr*.52), cap, 0)
    for dx, dy in ((-.45,-.3),(.4,-.35)):
        S((cx+dx*capr, cy+dy*capr, h+capr*.38), (capr*.16,)*2+(capr*.08,), 'cream', 0)
    C((cx, cy, h*.66), capr*.3, capr*.2, .07, 'lilac', 7)

def root_foot(cx, cy, n=4, r=.55):
    for i in range(n):
        a = i*math.tau/n + .4
        L((cx, cy, .34), (cx+r*math.cos(a), cy+r*math.sin(a), .04), .09, .035, 'wetbark', 6)
        if i % 2 == 0:
            S((cx+r*.72*math.cos(a), cy+r*.72*math.sin(a), .1), (.14,.11,.07), 'moss', 0)

def fern(cx, cy, h=.55):
    for i in range(5):
        a = i*math.tau/5
        L((cx, cy, .05), (cx+.34*math.cos(a), cy+.34*math.sin(a), h), .03, .008, 'leaf' if i % 2 else 'moss2', 4)

def chain(cx, cy, top, bot):
    z = top
    i = 0
    while z > bot:
        # elongated link beads, alternating orientation (reads as chain, cheap)
        S((cx, cy, z), (.06, .028, .075) if i % 2 else (.028, .06, .075),
          'brass' if i % 2 else 'iron', 0)
        z -= .13; i += 1

# ---------------- Weeping Roots story kit ----------------
def rain_chain_post():
    puddle(0.25, 0, .95)
    L((-0.45, .15, 0), (-0.4, .15, 2.3), .09, .065, 'wetbark', 7)
    root_foot(-0.45, .15, 3, .45)
    L((-0.42, .15, 2.22), (0.45, .1, 2.42), .055, .04, 'bark2', 6)
    # copper funnel catching roof-rain, chain guiding it down (rain chains)
    C((0.45, .1, 2.52), .3, .1, .26, 'clay', 10)
    ring((0.45, .1, 2.64), .3, .03, 'brass', maj=10, mnr=3)
    chain(0.45, .1, 2.34, .78)
    drops(0.45, -.12, 2.1, 3, .16)
    # drip basin below the chain
    C((0.45, .1, .3), .5, .34, .55, 'darkstone', 10)
    ring((0.45, .1, .58), .48, .05, 'stone', maj=12, mnr=4)
    C((0.45, .1, .56), .42, .42, .05, 'rain2', 12)
    S((0.45, .1, .62), (.14,.11,.03), 'drop', 0)
    lantern(-0.42, -.28, 1.72, .13)
    L((-0.42, .12, 1.92), (-0.42, -.28, 1.92), .028, .024, 'bark', 5)
    mushroom(-0.85, -.45, .42, .24, 'violet')
    mushroom(0.95, -.4, .3, .17, 'teal2')
    fern(-0.9, .45, .5)

def drip_basin_cluster():
    puddle(0, .1, 1.15)
    basins = [(-0.62, .28, .62, .78), (0.58, .34, .5, .58), (0.02, -.48, .72, .42)]
    for cx, cy, r, h in basins:
        C((cx, cy, h*.45), r*.72, r*.55, h*.9, 'darkstone', 9)
        C((cx, cy, h), r, r*.68, .24, 'stone', 11)
        ring((cx, cy, h+.12), r*.97, .045, 'moss', maj=10, mnr=3)
        C((cx, cy, h+.17), r*.84, r*.84, .04, 'drop', 12)
        S((cx-r*.3, cy-r*.2, h+.21), (.12,.09,.025), 'rain2', 0)
    # root spouts leaning over each basin, dripping
    for cx, cy, r, h in basins:
        L((cx+r*.9, cy+.45, 0), (cx+r*.55, cy+.3, h+.85), .07, .045, 'wetbark', 6)
        L((cx+r*.55, cy+.3, h+.85), (cx, cy, h+.72), .04, .025, 'bark2', 6)
        drops(cx, cy-.05, h+.68, 3, .14)
        S((cx+r*.55, cy+.3, h+.9), (.13,.1,.08), 'moss2', 0)
    mushroom(-1.05, -.55, .38, .22, 'violet2')
    mushroom(1.0, -.5, .3, .18, 'violet')
    fern(1.05, .55, .55); fern(-1.1, .6, .45)
    lantern(0.02, -.48, .95, .11)

def morel_shelter():
    # Morel's shelter: a great morel cap over a cream stem-house, window lit
    puddle(0, -.2, 1.05)
    C((0, .12, .72), .68, .5, 1.44, 'cream', 11)
    ring((0, .12, .18), .66, .06, 'bark3', maj=12, mnr=3)
    # cap: tall honeycombed morel dome
    C((0, .12, 2.02), 1.02, .28, 1.35, 'bark3', 12)
    S((0, .12, 2.72), (.3,.28,.24), 'bark2', 1)
    for i in range(14):
        a = i*math.tau/14; zz = 1.62 + (i % 3)*.34; rr = 1.02 - (zz-1.35)*.5
        S((rr*math.cos(a)*.92, .12+rr*math.sin(a)*.92, zz), (.15,.13,.19),
          'bark2' if i % 2 else 'sap', 0)
    ring((0, .12, 1.38), 1.0, .07, 'moss', maj=14, mnr=4)
    # arched door + round amber window, front (-Y)
    B((-.3, -.52, .58), (.44, .08, 1.05), 'bark', (0,0,.02))
    S((-.3, -.55, 1.12), (.24,.06,.16), 'bark', 0)
    S((-.14, -.6, .62), (.045,)*3, 'brass', 0)
    ring((.36, -.5, .98), .2, .045, 'bark2', rot=(math.pi/2,0,0), maj=10, mnr=3)
    C((.36, -.52, .98), .18, .18, .05, 'amber', 10, (math.pi/2,0,0))
    B((.36, -.56, .98), (.04,.03,.34), 'bark')
    lantern(-.78, -.62, .78, .13)
    L((-.78,-.62,.05), (-.78,-.62,.98), .04,.032,'wetbark',6)
    mushroom(.85, -.5, .5, .3, 'violet')
    mushroom(-1.0, .35, .36, .2, 'teal2')
    root_foot(0, .12, 4, .95)
    fern(.95, .5, .5)
    drops(0, -.95, 1.5, 4, .45)

def wet_root_arch():
    puddle(0, 0, 1.2)
    for sx in (-1, 1):
        pts = [(sx*1.15, .1, 0), (sx*1.08, .05, .8), (sx*.98, 0, 1.6), (sx*.82, 0, 2.25)]
        for a, b in zip(pts, pts[1:]):
            L(a, b, .17, .13, 'wetbark', 7)
        root_foot(sx*1.15, .1, 3, .5)
        S((sx*1.02, -.16, 1.15), (.2,.1,.3), 'moss', 0)
        S((sx*.9, -.14, 1.95), (.15,.08,.2), 'moss2', 0)
        mushroom(sx*1.45, -.45, .4, .23, 'violet' if sx < 0 else 'teal2')
        fern(sx*1.5, .45, .55)
    arch = [(-.82,0,2.25), (-.45,0,2.62), (0,0,2.74), (.45,0,2.62), (.82,0,2.25)]
    for a, b in zip(arch, arch[1:]):
        L(a, b, .13, .11, 'bark', 7)
        L((a[0], .18, a[2]-.16), (b[0], .18, b[2]-.16), .07, .06, 'bark2', 6)
    for x, z in ((-.45,2.62),(0,2.74),(.45,2.62)):
        S((x, -.12, z+.05), (.18,.1,.1), 'moss2', 0)
    lantern(0, -.18, 2.18, .17)
    chain(0, -.18, 2.66, 2.42)
    drops(-.5, -.2, 2.5, 2, .9)
    for x in (-.55, .55):
        S((x, -.55, .1), (.22,.16,.09), 'darkstone', 0)

def root_lantern_post():
    puddle(.1, -.1, .85)
    pts = [(0,.15,0), (-.1,.12,.7), (.06,.1,1.4), (-.04,.08,2.05)]
    for a, b in zip(pts, pts[1:]):
        L(a, b, .13, .095, 'wetbark', 7)
    root_foot(0, .15, 5, .62)
    L((-.04,.08,2.0), (.62,.02,2.3), .07, .04, 'bark2', 6)
    L((.62,.02,2.3), (.72,-.05,2.12), .035, .025, 'bark', 5)
    chain(.72, -.05, 2.1, 1.95)
    lantern(.72, -.05, 1.68, .2)
    L((.02,.1,1.35), (-.5,-.02,1.5), .045, .03, 'bark2', 5)
    lantern(-.55, -.05, 1.26, .12)
    for x, y, z in ((-.12,-.08,.55),(.1,-.05,1.15),(-.08,-.04,1.8)):
        S((x,y,z), (.15,.08,.2), 'moss', 0)
    mushroom(.55, -.55, .44, .26, 'violet')
    mushroom(-.62, -.4, .3, .18, 'violet2')
    mushroom(.2, .55, .26, .15, 'teal2')
    fern(-.75, .4, .5)
    drops(.72, -.3, 1.95, 2, .18)

def sap_pool_rim():
    C((0,0,.06), 1.05, .95, .12, 'darkstone', 12)
    # gnarled root rim ringed with moss
    for i in range(10):
        a = i*math.tau/10
        x, y = .88*math.cos(a), .78*math.sin(a)
        S((x, y, .22), (.26,.22,.18), 'wetbark' if i % 2 else 'bark2', 0)
        if i % 2 == 0:
            S((x*.96, y*.96, .38), (.15,.12,.08), 'moss2', 0)
    C((0,0,.2), .8, .8, .08, 'sap', 14)
    C((-.15,-.1,.26), .5, .5, .04, 'sap2', 12)
    S((.3,.22,.3), (.14,.11,.05), 'amber2', 0)
    S((-.42,.3,.29), (.1,.08,.04), 'amber2', 0)
    # root spout dripping sap into the pool
    L((.95,.55,0), (.72,.4,1.05), .09, .055, 'wetbark', 6)
    L((.72,.4,1.05), (.3,.18,.92), .05, .03, 'bark2', 6)
    S((.28,.16,.78), (.05,.045,.1), 'sap2', 0)
    S((.28,.16,.58), (.04,.035,.08), 'sap', 0)
    lantern(-.95, -.55, .62, .13)
    L((-.95,-.55,.05), (-.95,-.55,.82), .04,.032,'bark',6)
    mushroom(1.05, -.5, .4, .24, 'violet')
    mushroom(-.55, .75, .3, .18, 'teal2')
    fern(-1.1, .35, .5)

def mushroom_umbrella_cluster():
    puddle(0, -.15, 1.15)
    mushroom(-.62, .3, 1.9, .78, 'violet')
    mushroom(.68, .42, 1.5, .6, 'teal2')
    mushroom(.05, -.62, .95, .46, 'violet2')
    # stone seat sheltered under the big cap, cup waiting out the rain
    C((-.35, -.35, .28), .48, .55, .5, 'stone', 9)
    S((-.35, -.35, .56), (.44,.38,.1), 'moss', 0)
    C((-.1, -.5, .68), .09, .07, .13, 'cream', 8)
    C((-.1, -.5, .75), .075, .075, .03, 'amber', 8)
    lantern(.62, -.42, .5, .13)
    L((.62,-.42,.05), (.62,-.42,.68), .035,.028,'bark',5)
    drops(-.62, -.55, 1.75, 4, .4)
    drops(.68, -.2, 1.35, 3, .32)
    fern(-1.15, -.5, .55); fern(1.2, .1, .5)
    mushroom(-1.1, .55, .34, .2, 'violet2')

def root_bench_moss():
    puddle(0, -.55, .95)
    # seat: two fat wet roots side by side, moss cushions on top
    for y in (-.18, .16):
        L((-1.0, y, .52), (1.0, y, .52), .17, .17, 'wetbark', 8)
    for x in (-.62, 0, .62):
        S((x, -.02, .68), (.3,.3,.11), 'moss2' if x else 'moss', 0)
    # backrest roots rising behind
    for x in (-.85, -.3, .3, .85):
        L((x, .32, .4), (x*.92, .42, 1.25), .07, .045, 'bark', 6)
    L((-1.0, .4, 1.18), (1.0, .4, 1.18), .085, .085, 'bark2', 7)
    L((-1.0, .36, .85), (1.0, .36, .85), .06, .06, 'bark', 6)
    for x in (-.55, .15, .7):
        S((x, .3, 1.24), (.17,.09,.09), 'moss2', 0)
    for x in (-.8, .8):
        root_foot(x, 0, 3, .42)
        L((x, 0, .1), (x, 0, .5), .11, .1, 'wetbark', 6)
    mushroom(1.15, -.45, .42, .25, 'violet')
    mushroom(-1.18, -.35, .32, .19, 'teal2')
    lantern(-1.05, .35, 1.02, .12)
    chain(-1.05, .35, 1.32, 1.2)
    L((-1.0,.4,1.18), (-1.05,.35,1.34), .03,.025,'bark',5)
    fern(1.2, .45, .5)
    drops(0, .2, 1.1, 4, .55)

def rain_barrel_set():
    puddle(0, -.3, 1.1)
    barrels = [(-.68, .25, .46, 1.05, 'bark2'), (.42, .38, .54, 1.3, 'bark'), (.78, -.42, .38, .82, 'bark3')]
    for cx, cy, r, h, col in barrels:
        C((cx, cy, h/2), r*.88, r*.96, h, col, 11)
        S((cx, cy, h*.52), (r*1.02, r*.98, h*.3), col, 0)
        for z in (h*.22, h*.78):
            ring((cx, cy, z), r*.99, .032, 'iron', maj=9, mnr=3)
        C((cx, cy, h+.02), r*.86, r*.86, .05, 'rain2', 12)  # rainwater surface
        S((cx-r*.35, cy-r*.3, h+.07), (.11,.09,.025), 'drop', 0)
    # funnel + chain feeding the tall barrel
    L((.42,.38,1.3), (.42,.38,2.05), .05,.04,'wetbark',6)
    L((.42,.38,2.0), (-.05,.2,2.22), .04,.03,'bark2',5)
    C((-.12,.18,2.3), .34,.11,.28,'clay',10)
    ring((-.12,.18,2.43), .34,.032,'brass', maj=10, mnr=3)
    chain(-.12, .18, 2.12, 1.45)
    C((-.12,.18,1.32), .2,.14,.18,'darkstone',8)  # splash cup on barrel edge line
    # dipper + bucket at the front
    C((-.55,-.62,.24), .26,.2,.46,'clay',9)
    ring((-.55,-.62,.48), .25,.028,'iron', maj=10, mnr=3)
    C((-.55,-.62,.5), .22,.22,.04,'drop',10)
    L((-.2,-.75,.12), (.25,-.85,.12), .035,.03,'bark3',5)
    C((.36,-.87,.14), .13,.1,.16,'cream',8)
    mushroom(-1.15, -.45, .36, .21, 'violet')
    fern(1.2, .5, .5)
    drops(-.12, -.05, 2.0, 3, .18)

def chorling_rain_perch():
    # open perch under a leaf canopy -- offered, never caged, sky on every side
    puddle(0, 0, .95)
    pts = [(-.55,.35,0), (-.48,.3,.8), (-.3,.22,1.5), (.05,.12,1.95)]
    for a, b in zip(pts, pts[1:]):
        L(a, b, .11, .07, 'wetbark', 7)
    root_foot(-.55, .35, 4, .5)
    # perch branch, bare and open
    L((.05,.12,1.95), (.85,-.05,2.02), .055, .035, 'bark2', 6)
    L((.35,.05,1.98), (.55,-.35,2.12), .032, .02, 'bark3', 5)
    # leaf canopy above, offset so the perch stays open to the sky
    for dx, dy, dz, r, col in ((-.25,.25,2.55,.62,'leaf'), (.35,.35,2.68,.5,'moss2'),
                               (-.7,.1,2.4,.44,'moss'), (.05,-.05,2.82,.42,'teal2')):
        S((dx, dy, dz), (r, r*.85, r*.34), col, 1)
    L((.05,.12,1.95), (-.05,.2,2.5), .045,.03,'bark',5)
    # nest bowl on the branch fork, berries beside it
    C((.18,.02,2.02), .24,.13,.16,'bark3',9)
    ring((.18,.02,2.1), .23,.035,'moss2', maj=9, mnr=3)
    for x, y in ((.5,-.18),(.62,-.28),(.42,-.3)):
        S((x,y,2.1), (.05,)*3, 'violet2', 0)
    lantern(.85, -.05, 1.66, .13)
    chain(.85, -.05, 1.98, 1.86)
    mushroom(-.95, -.5, .44, .26, 'violet')
    mushroom(.8, .55, .32, .19, 'teal2')
    fern(-1.05, .3, .55); fern(.95, -.55, .45)
    drops(.2, -.45, 2.45, 4, .4)

def old_root_doorframe():
    # older things under the village: a root door, closed, no reveal
    puddle(0, -.75, .9)
    for sx in (-1, 1):
        pts = [(sx*.95,.25,0), (sx*.9,.2,.9), (sx*.82,.15,1.75), (sx*.66,.12,2.35)]
        for a, b in zip(pts, pts[1:]):
            L(a, b, .18, .13, 'wetbark', 7)
        root_foot(sx*.95, .25, 3, .52)
        S((sx*.86, -.05, 1.3), (.18,.09,.28), 'moss', 0)
        mushroom(sx*1.35, -.4, .4, .23, 'violet' if sx > 0 else 'teal2')
    arch = [(-.66,.12,2.35), (-.34,.1,2.68), (0,.1,2.8), (.34,.1,2.68), (.66,.12,2.35)]
    for a, b in zip(arch, arch[1:]):
        L(a, b, .14, .12, 'bark', 7)
    S((0, -.02, 2.86), (.24,.12,.12), 'moss2', 0)
    # the closed door itself: vertical root planks, iron bands, ring handle
    for i, x in enumerate((-.52,-.27,0,.27,.52)):
        h = 2.3 - abs(x)*.55
        B((x, .18, h/2), (.24, .1, h), 'bark2' if i % 2 else 'bark', (0,0,rnd(-.015,.015)))
    for z in (.55, 1.25, 1.9):
        B((0, .1, z), (1.28, .06, .13), 'iron')
        for x in (-.5, 0, .5):
            S((x, .06, z), (.04,)*3, 'brass', 0)
    ring((.42, .02, 1.08), .11, .022, 'brass', rot=(math.pi/2,0,0), maj=9, mnr=3)
    S((.42, .05, 1.22), (.05,)*3, 'iron', 0)
    # stone step, lantern left burning beside it -- welcome, not warning
    B((0, -.35, .09), (1.5, .7, .18), 'stone')
    S((-.45,-.5,.2), (.2,.14,.05), 'moss', 0)
    lantern(-1.25, -.55, .72, .15)
    L((-1.25,-.55,.05), (-1.25,-.55,.95), .045,.036,'wetbark',6)
    fern(1.35, .4, .55)
    drops(0, -.15, 2.6, 4, .4)

PROPS = [('rain_chain_post', rain_chain_post, 'Rain-chain post: funnel, brass chain and drip basin guiding roof-rain down'),
         ('drip_basin_cluster', drip_basin_cluster, 'Three moss-rimmed drip basins under root spouts'),
         ('morel_shelter', morel_shelter, "Morel's shelter: honeycombed morel cap over a cream stem-house, window lit"),
         ('wet_root_arch', wet_root_arch, 'Wet root arch with moss, hanging lantern and mushrooms'),
         ('root_lantern_post', root_lantern_post, 'Gnarled root lantern post with two amber lanterns'),
         ('sap_pool_rim', sap_pool_rim, 'Sap pool in a gnarled root rim, sap dripping from a root spout'),
         ('mushroom_umbrella_cluster', mushroom_umbrella_cluster, 'Mushroom umbrellas sheltering a moss stone seat and a waiting cup'),
         ('root_bench_moss', root_bench_moss, 'Root bench with moss cushions under the dripping backrest roots'),
         ('rain_barrel_set', rain_barrel_set, 'Rain barrels with funnel and chain, dipper and bucket'),
         ('chorling_rain_perch', chorling_rain_perch, 'Open Chorling rain perch under a leaf canopy, nest and berries, never caged'),
         ('old_root_doorframe', old_root_doorframe, 'Old root doorframe, door closed and lantern lit beside it, no reveal')]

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
kit, mat = 'weeping_roots_story', 'WeepingRootsStoryVertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_weeping_roots_story.py',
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
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.13, .2, .13, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.55, .65, .66, 1); sc.world = w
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
