"""Fogwood wave 2 + Chimecross story kit. Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_fogwood_wave2_chimecross.py -- [--sheet /abs/sheet.png]
Writes art/models/fogwood_wave2/ and art/models/chimecross_story/ (+MANIFEST.json each).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE vertex-colour material.
Lore: Quiet Chorus moss quiet-bell, Court of Listeners sender-less letter post (ring-of-ears
seal), Veiled Chime shrine, Wick workbench; Chimecross garden wall, Rain Bell, inn mailbox.
No asset settles an open mystery; Chorlings are never caged (dewberry bush is a shared meal).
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
PAL = dict(bark='605474', darkbark='463d57', leaf='7a96c4', leaf2='9c84c8', leaf3='6caab2',
           stone='706c8c', darkstone='525a7e', glow='bef0ff', glow2='c8ffeb', violet='9660dc',
           fleck='c4a8ff', moss='4f8a72', moss2='3d6e5c', wood='5f4430', palewood='8a7a94',
           cream='e8e2d2', brass='c9a86a', paper='dfe9f2', reed='9db8a8',
           # Chimecross anchors: biome ground 47763a/6c9440 fleck f4b6d0
           grass='47763a', grass2='6c9440', blossom='f4b6d0', blossom2='e88bb4', hedge='3f6b34',
           hedge2='558544', warmwood='7a5230', darkwood='5a3d24', plaster='efe3c8',
           roof='b45a48', gold='e0b45c', silver='c8d4dc', water='5aa8b8', dry='b89a68',
           dry2='9a7d50', berry='7a4a9c', red='c44a4a', teal='3f8a7a')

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

def bell(cx, cy, top, r, h, col='brass'):
    C((cx, cy, top-h*0.18), r*0.45, r*0.3, h*0.36, col, 8)
    C((cx, cy, top-h*0.62), r, r*0.45, h*0.62, col, 10)
    ring((cx, cy, top-h*0.93), r*0.98, r*0.1, col, maj=10, mnr=3)
    S((cx, cy, top-h*1.02), (r*0.24,)*3, 'darkbark')

# ---------------- Fogwood wave 2 ----------------
def wick_lantern_workbench():
    for x in (-0.75, 0.75):
        for y in (-0.3, 0.3): L((x, y, 0), (x*0.92, y*0.9, 0.82), .06, .05, 'bark', 6)
    B((0, 0, .88), (1.8, .8, .12), 'palewood'); B((0, .32, 1.12), (1.8, .08, .42), 'darkbark')
    B((0, .3, 1.62), (1.9, .3, .08), 'bark', (0.25, 0, 0))
    # lanterns in repair: paper globes, one open frame
    for x, col in ((-0.55, 'paper'), (0.0, 'glow'), (0.55, 'fleck')):
        S((x, -0.05, 1.12), (.17, .15, .19), col, 1)
        ring((x, -0.05, 1.3), .1, .016, 'brass', maj=8, mnr=3)
    for x in (-0.3, 0.3):  # tools / spools
        C((x, -0.28, 1.0), .05, .05, .12, 'brass', 6)
    L((-0.7, -0.3, .96), (-0.35, -0.32, .96), .02, .012, 'cream', 4)  # wick cord
    S((0.85, -0.35, .08), (.18, .14, .09), 'moss'); S((-0.9, .3, .07), (.15, .12, .08), 'moss2')

def veiled_chime_shrine():
    C((0, 0, .12), .85, .7, .24, 'darkstone', 8); C((0, 0, .32), .62, .5, .18, 'stone', 8)
    for x in (-0.55, 0.55):
        L((x, .1, .3), (x*0.9, .05, 2.0), .07, .055, 'bark', 7)
        S((x*0.9, .05, 2.06), (.07,)*3, 'brass')
    L((-0.62, .05, 1.95), (0.62, .05, 1.95), .045, .045, 'darkbark', 6)
    bell(0, -.06, 1.92, .38, .68, 'gold')
    # veil: translucent-read pale drapes either side of the bell (vertex colour only)
    for sx in (-1, 1):
        poly([(sx*.18, -.16, 1.9), (sx*.58, -.1, 1.9), (sx*.66, -.14, .75), (sx*.3, -.2, .6)], 'paper')
        poly([(sx*.2, .18, 1.9), (sx*.55, .14, 1.9), (sx*.6, .18, .9), (sx*.32, .2, .78)], 'leaf')
    for i in range(5):  # offering echo shards
        a = -0.9 + i*0.45
        C((0.72*math.sin(a), -0.55*math.cos(a), .22), .07, .005, .34, 'violet' if i % 2 else 'fleck', 5, (0.15, 0, 0))
    S((0, -0.62, .1), (.2, .14, .09), 'moss')

def footprint_stones():
    # "Footsteps That Return": paired stepping stones, one set glowing faintly
    for i in range(6):
        x = -0.85 + i*0.34; y = (0.18 if i % 2 else -0.18)
        C((x, y, .06), .21, .17, .12, 'stone' if i % 2 else 'darkstone', 7)
        S((x, y-0.02, .13), (.11, .15, .035), 'glow' if i >= 3 else 'moss', 0)
        for dx in (-0.07, 0, 0.07):
            S((x+dx, y-0.16, .1), (.03, .04, .025), 'glow2' if i >= 3 else 'moss2', 0)
    S((-1.05, .35, .06), (.16, .12, .07), 'moss2'); S((1.05, -.35, .06), (.16, .12, .07), 'moss')

def mushroom_ring():
    for i in range(11):
        a = i*math.tau/11; r = .78 + (0.08 if i % 3 == 0 else 0)
        x, y = r*math.cos(a), r*math.sin(a)*0.85; h = rnd(.22, .42)
        L((x, y, 0), (x, y, h), .045, .035, 'cream', 6)
        S((x, y, h+.06), (.16, .16, .09), 'violet' if i % 2 else 'leaf2', 1)
        S((x+.05, y-.04, h+.13), (.035, .035, .02), 'glow')
    C((0, 0, .04), .5, .42, .08, 'moss2', 8)
    for i in range(6):
        a = rnd(0, math.tau); S((.35*math.cos(a), .3*math.sin(a), .1), (.04,)*3, 'glow2')

def spiderweb_arch():
    for sx in (-1, 1):
        L((sx*1.05, 0, 0), (sx*0.95, 0, 1.5), .09, .06, 'bark', 7)
        L((sx*0.95, 0, 1.5), (sx*0.35, 0, 2.35), .06, .04, 'bark', 6)
        S((sx*1.15, .2, .08), (.2, .15, .09), 'moss')
    L((-0.35, 0, 2.35), (0.35, 0, 2.42), .04, .04, 'darkbark', 6)
    cx, cz = 0.0, 1.85  # web in arch opening, dew beads
    for i in range(8):
        a = i*math.tau/8
        L((cx, 0, cz), (cx+0.62*math.cos(a), 0, cz+0.55*math.sin(a)), .007, .007, 'cream', 4)
    for rr in (0.22, 0.4, 0.58):
        pts = [(cx+rr*math.cos(i*math.tau/8), 0, cz+rr*0.88*math.sin(i*math.tau/8)) for i in range(9)]
        for a, b in zip(pts, pts[1:]): L(a, b, .006, .006, 'paper', 4)
    for _ in range(10):
        a = rnd(0, math.tau); rr = rnd(.15, .58)
        S((cx+rr*math.cos(a), -.02, cz+rr*.88*math.sin(a)), (.025,)*3, 'glow')
    S((0.3, -.05, 1.45), (.05, .04, .07), 'violet')  # tiny weaver, cozy not scary

def drowned_signpost():
    L((0, 0, 0), (0.08, 0, 1.7), .07, .055, 'bark', 7)
    for z, sx, col in ((1.5, 1, 'palewood'), (1.18, -1, 'bark'), (0.86, 1, 'darkbark')):
        B((sx*0.42, 0, z), (0.85, .06, .2), col, (0, 0, sx*0.06))
        C((sx*0.88, 0, z), .1, .005, .18, col, 4, (0, sx*math.pi/2, 0))
    ring((0, 0, .18), .42, .05, 'water', maj=12, mnr=4)  # drowned base ring
    C((0, 0, .05), .45, .4, .08, 'darkstone', 8)
    for i in range(7):  # algae strands hanging
        x = rnd(-.5, .5); L((x, -.05, rnd(.8, 1.45)), (x, -.06, rnd(.35, .7)), .015, .005, 'moss', 4)
    S((0.35, -0.3, .07), (.15, .12, .07), 'moss2')

def fog_brazier():
    C((0, 0, .1), .5, .42, .2, 'darkstone', 8)
    for i in range(3):
        a = i*math.tau/3
        L((.38*math.cos(a), .38*math.sin(a), .1), (.3*math.cos(a), .3*math.sin(a), .75), .04, .03, 'darkbark', 6)
    C((0, 0, .92), .55, .3, .36, 'stone', 10)
    ring((0, 0, 1.1), .55, .045, 'brass', maj=12, mnr=4)
    # pale fog-flame: stacked glow cones (not fire-orange; Fogwood hush)
    C((0, 0, 1.32), .3, .02, .5, 'glow', 8); C((0.12, .05, 1.24), .18, .02, .36, 'glow2', 7)
    C((-0.13, -.04, 1.2), .15, .02, .3, 'fleck', 7)
    for i in range(5):
        a = rnd(0, math.tau); S((.3*math.cos(a), .3*math.sin(a), rnd(1.5, 1.85)), (.035,)*3, 'glow')

def quiet_bell_moss():
    # Quiet Chorus clue: moss-wrapped bell, clapper bound, sound swallowed
    L((-0.5, 0, 0), (-0.45, 0, 1.55), .06, .05, 'bark', 7)
    L((0.5, 0, 0), (0.45, 0, 1.55), .06, .05, 'bark', 7)
    L((-0.55, 0, 1.5), (0.55, 0, 1.5), .045, .045, 'darkbark', 6)
    bell(0, 0, 1.46, .3, .55, 'brass')
    for i in range(9):  # moss wrapping over bell skirt
        a = i*math.tau/9
        S((.27*math.cos(a), .27*math.sin(a), rnd(.82, 1.05)), (.13, .12, .11), 'moss' if i % 2 else 'moss2', 1)
    S((0, 0, 1.32), (.2, .18, .14), 'moss', 1)
    ring((0, 0, .78), .2, .035, 'moss2', maj=10, mnr=4)  # bound clapper wrap
    S((-0.6, .25, .07), (.17, .13, .08), 'moss2'); S((0.62, -.2, .06), (.15, .11, .07), 'moss')

def senderless_letter_post():
    # Court of Listeners clue: letters with no sender, ring-of-small-ears seal
    L((0, 0, 0), (0, 0, 1.45), .06, .05, 'darkbark', 7)
    B((0, 0, 1.62), (.72, .5, .55), 'bark'); B((0, -.27, 1.66), (.6, .04, .34), 'darkbark')
    B((0, 0, 1.98), (.84, .62, .1), 'darkstone', (0.18, 0, 0))
    # cream letters poking from slot, blank faces
    for x, rz in ((-0.18, .15), (0.05, -.1), (0.24, .25)):
        B((x, -.3, 1.5), (.22, .03, .3), 'paper', (0, 0, rz))
    # ring-of-ears seal: torus + small ear bumps, on front
    ring((0, -.31, 1.82), .13, .028, 'brass', rot=(math.pi/2, 0, 0), maj=12, mnr=4)
    for i in range(8):
        a = i*math.tau/8
        S((.15*math.cos(a), -.32, 1.82+.15*math.sin(a)), (.035, .025, .05), 'brass')
    S((0.4, -0.3, .07), (.16, .12, .08), 'moss'); B((-0.35, -0.35, .04), (.3, .22, .05), 'paper', (0, 0, .4))

# ---------------- Chimecross story kit ----------------
def garden_wall_gate():
    # heart of story: tended wall + hedge, gate ajar (never a cage, gate opens)
    for sx in (-1, 1):
        B((sx*1.25, 0, .75), (1.3, .45, 1.5), 'plaster')
        B((sx*1.25, 0, 1.58), (1.4, .55, .16), 'roof')
        C((sx*0.62, 0, .85), .16, .13, 1.7, 'stone', 8)
        S((sx*0.62, 0, 1.8), (.15, .15, .15), 'gold', 1)
        for i in range(4):
            S((sx*(0.95+i*0.28), -.24, rnd(.5, 1.25)), (.2, .12, .2), 'hedge' if i % 2 else 'hedge2', 1)
    # gate door swung open toward camera-left
    B((-0.18, -0.38, .62), (.95, .07, 1.15), 'warmwood', (0, 0, 0.55))
    B((-0.18, -0.42, .95), (.9, .04, .12), 'darkwood', (0, 0, 0.55))
    B((-0.18, -0.42, .32), (.9, .04, .12), 'darkwood', (0, 0, 0.55))
    ring((0.12, -.62, .65), .09, .02, 'brass', rot=(math.pi/2, 0, 0), maj=10, mnr=3)
    for x in (-1.6, -0.9, 0.9, 1.6): S((x, -.38, .12), (.13, .1, .12), 'blossom')

def garden_wall_segment():
    B((0, 0, .7), (2.4, .42, 1.4), 'plaster'); B((0, 0, 1.48), (2.55, .52, .16), 'roof')
    for i in range(7):
        x = -1.05 + i*0.35
        S((x, -.24, rnd(.45, 1.2)), (.22, .13, .24), 'hedge' if i % 2 else 'hedge2', 1)
        if i % 2 == 0: S((x+.08, -.34, rnd(.7, 1.3)), (.07, .05, .07), 'blossom')
    for x in (-0.8, 0, 0.8): B((x, -.23, .28), (.3, .03, .18), 'stone')  # tended stone footings
    S((-1.25, .25, .08), (.16, .12, .09), 'grass2'); S((1.25, -.3, .08), (.16, .12, .09), 'grass')

def rain_bell_shrine():
    C((0, 0, .12), .9, .76, .24, 'darkstone', 8); C((0, 0, .34), .64, .52, .2, 'stone', 8)
    for x in (-0.62, 0.62):
        L((x, .08, .45), (x, .05, 2.35), .08, .065, 'warmwood', 7)
    L((-0.78, .05, 2.3), (0.78, .05, 2.3), .06, .06, 'darkwood', 6)
    B((0, .05, 2.52), (1.85, .75, .1), 'roof', (0.22, 0, 0))
    bell(0, 0, 2.26, .42, .78, 'gold')  # local Rain Bell, NOT the Great Bell
    ring((0, -.44, 1.72), .2, .03, 'silver', rot=(math.pi/2, 0, 0), maj=12, mnr=4)  # resonance mark
    for i in range(6):  # rain beads / sluice runnel at base
        S((rnd(-.5, .5), -.62, .12), (.05, .05, .07), 'water')
    B((0, -.68, .06), (.9, .3, .1), 'water')
    for x in (-0.85, 0.85): S((x, -.45, .14), (.15, .12, .14), 'blossom')

def inn_mailbox():
    L((0, 0, 0), (0, 0, 1.05), .055, .045, 'darkwood', 7)
    B((0, 0, 1.28), (.78, .5, .5), 'warmwood')
    B((0, 0, 1.6), (.92, .64, .1), 'roof', (0.2, 0, 0))
    B((0, -.27, 1.3), (.58, .04, .34), 'darkwood')
    ring((0.18, -.3, 1.3), .07, .018, 'brass', rot=(math.pi/2, 0, 0), maj=10, mnr=3)
    B((-0.12, -.3, 1.52), (.34, .03, .07), 'cream')  # Wren's letters slot, letter waiting
    B((-0.12, -.32, 1.44), (.28, .02, .16), 'paper', (0, 0, .08))
    # tiny lantern on side hook: every chapter ends with a light on
    L((0.39, 0, 1.45), (0.62, 0, 1.45), .025, .02, 'darkwood', 5)
    S((0.62, 0, 1.22), (.11, .1, .14), 'gold', 1)
    S((-0.35, -0.3, .09), (.14, .11, .09), 'blossom'); S((0.38, .28, .08), (.15, .12, .08), 'grass2')

def chime_lantern_post():
    C((0, 0, .09), .3, .24, .18, 'stone', 8)
    L((0, 0, .1), (0, 0, 2.2), .06, .045, 'darkwood', 7)
    L((0, 0, 2.15), (0.55, 0, 2.3), .035, .028, 'darkwood', 6)
    S((0.55, 0, 1.95), (.18, .16, .22), 'gold', 1)
    ring((0.55, 0, 2.14), .11, .018, 'brass', maj=8, mnr=3)
    bell(-0.32, 0, 2.05, .13, .26, 'silver')  # little chime bell opposite lantern
    L((0, 0, 2.05), (-0.32, 0, 2.08), .025, .02, 'darkwood', 5)
    for i in range(4): S((rnd(-.25, .25), rnd(-.25, .25), .1), (.08, .07, .08), 'blossom' if i % 2 else 'grass2')

def sluice_gate():
    for x in (-0.85, 0.85):
        B((x, 0, .85), (.28, .4, 1.7), 'stone'); B((x, 0, 1.78), (.36, .48, .14), 'plaster')
    B((0, 0, 1.62), (1.95, .34, .22), 'warmwood')
    for i in range(5):  # sluice boards, one raised
        x = -0.6 + i*0.3; z = 0.95 if i == 2 else 0.62
        B((x, 0, z), (.26, .1, 1.15), 'warmwood' if i % 2 else 'darkwood')
    ring((0, -.28, 1.95), .3, .045, 'brass', rot=(math.pi/2, 0, 0), maj=12, mnr=4)  # hand wheel
    for a in (0, math.pi/2):
        L((-.28*math.cos(a), -.28, 1.95-.28*math.sin(a)), (.28*math.cos(a), -.28, 1.95+.28*math.sin(a)), .03, .03, 'darkwood', 5)
    B((0, -.55, .07), (1.5, .7, .12), 'water')  # water finding its road
    S((-1.05, -.4, .1), (.16, .13, .1), 'grass2'); S((1.05, .35, .1), (.16, .13, .1), 'hedge2')

def dewberry_bush():
    L((0, 0, 0), (0.05, 0, .45), .07, .05, 'darkwood', 6)
    for x, y, z, r in ((0, 0, .85, .55), (-.45, .1, .65, .4), (.45, -.05, .7, .42), (0, .3, 1.05, .38), (-.2, -.3, .6, .34)):
        S((x, y, z), (r, r*.9, r*.85), 'hedge' if x <= 0 else 'hedge2', 1)
    for _ in range(14):  # dewberries: shared meal, never a leash
        a = rnd(0, math.tau); rr = rnd(.35, .62)
        S((rr*math.cos(a), rr*math.sin(a)*.8-.08, rnd(.55, 1.15)), (.055,)*3, 'berry')
    for _ in range(6): S((rnd(-.5, .5), rnd(-.4, .2), rnd(.7, 1.25)), (.04,)*3, 'blossom')

def route_map_table():
    for x in (-0.7, 0.7):
        for y in (-0.3, 0.3): L((x, y, 0), (x, y, .8), .05, .045, 'darkwood', 6)
    B((0, 0, .86), (1.7, .85, .1), 'warmwood')
    B((0, 0, .93), (1.35, .62, .03), 'cream', (0, 0, .04))  # Sedge's route map, unrolled
    pts = [(-.55, -.18), (-.25, .08), (.05, -.1), (.35, .14), (.58, -.05)]
    for a, b in zip(pts, pts[1:]):
        L((a[0], a[1], .96), (b[0], b[1], .96), .018, .018, 'red', 4)
    for x, y in pts: S((x, y, .97), (.035, .035, .025), 'teal')
    C((0.62, -0.28, 1.02), .09, .07, .18, 'brass', 8)  # lantern, half-full oil
    S((0.62, -0.28, 1.16), (.06, .06, .08), 'gold')
    B((-0.62, 0.28, .96), (.3, .22, .06), 'paper', (0, 0, -.2))  # letter / ledger leaf
    S((-0.85, -0.4, .08), (.14, .11, .08), 'grass2')

def cracked_earth_mound():
    C((0, 0, .16), .85, .62, .32, 'dry', 9)
    C((0.25, .15, .34), .5, .34, .24, 'dry2', 8)
    for i in range(7):  # cracked plates, drought before rain returns
        a = i*math.tau/7
        B((.55*math.cos(a), .45*math.sin(a), .3), (.34, .26, .06), 'dry' if i % 2 else 'dry2',
          (rnd(-.18, .18), rnd(-.18, .18), a))
    for x, y in ((-0.5, -0.3), (0.45, -0.42), (0.1, 0.5)):  # hopeful green shoots
        L((x, y, .28), (x+.05, y, .55), .018, .006, 'grass2', 4)
        S((x+.06, y, .58), (.05, .04, .06), 'blossom')
    S((-0.85, .3, .07), (.15, .12, .08), 'dry2')

FOG = [('wick_lantern_workbench', wick_lantern_workbench, 'Wick lantern-mending workbench with paper lanterns in repair'),
       ('veiled_chime_shrine', veiled_chime_shrine, 'Veiled Chime guardian shrine: silver bell under pale veils'),
       ('footprint_stones', footprint_stones, 'Footsteps That Return paired stones, later prints glowing'),
       ('mushroom_ring', mushroom_ring, 'Violet mushroom ring around a moss heart'),
       ('spiderweb_arch', spiderweb_arch, 'Root arch with dew-beaded web and tiny weaver'),
       ('drowned_signpost', drowned_signpost, 'Trail signpost standing in its own drowned ring, algae strands'),
       ('fog_brazier', fog_brazier, 'Stone brazier with pale fog-flame, not fire'),
       ('quiet_bell_moss', quiet_bell_moss, 'Quiet Chorus clue: moss-wrapped bell, bound clapper'),
       ('senderless_letter_post', senderless_letter_post, 'Court of Listeners clue: sender-less letters, ring-of-ears seal')]
CHIME = [('garden_wall_gate', garden_wall_gate, 'Garden wall and hedge with gate swung open, blossom at foot'),
         ('garden_wall_segment', garden_wall_segment, 'Tended plaster garden wall segment under hedge and blossom'),
         ('rain_bell_shrine', rain_bell_shrine, 'Local Rain Bell shrine with silver resonance mark and runnel'),
         ('inn_mailbox', inn_mailbox, 'Inn mailbox with waiting letter and side lantern'),
         ('chime_lantern_post', chime_lantern_post, 'Lantern post with little silver chime bell'),
         ('sluice_gate', sluice_gate, 'Stone sluice gate, one board raised, water finding its road'),
         ('dewberry_bush', dewberry_bush, 'Dewberry bush: shared meal for Chorlings, never a leash'),
         ('route_map_table', route_map_table, 'Route map table with red road line, lantern and letter'),
         ('cracked_earth_mound', cracked_earth_mound, 'Drought-cracked earth plates with hopeful green shoots')]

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
for kit, props, mat in (('fogwood_wave2', FOG, 'FogwoodWave2Vertex'),
                        ('chimecross_story', CHIME, 'ChimecrossStoryVertex')):
    out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
    rows = []
    for name, fn, desc in props:
        clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
        assert row['tris'] < TRI_BUDGET, (name, row['tris'])
        assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
        rows.append(row); all_rows.append(row)
        print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
    (out / 'MANIFEST.json').write_text(json.dumps(
        dict(kit=kit, generator='tools/build_fogwood_wave2_chimecross.py',
             tri_budget=TRI_BUDGET, props=rows), indent=2) + '\n')
print('DONE', len(all_rows), flush=True)

if sheet_path:
    clear(); sheet_path.parent.mkdir(parents=True, exist_ok=True)
    for i, row in enumerate(all_rows):
        bpy.ops.import_scene.gltf(filepath=str(ROOT / 'art/models' / row['kit'] / (row['id'] + '.glb')))
        for ob in bpy.context.selected_objects:
            if ob.parent is None:
                ob.location = ((i % 6) * 4.6 - 11.5, -(i // 6) * 6.2 + 6.2, 0)
    bpy.ops.mesh.primitive_plane_add(size=70, location=(0, 0, -.01))
    pl = bpy.context.object; pm = bpy.data.materials.new('g'); pm.use_nodes = True
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.2, .24, .3, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.5, .55, .68, 1); sc.world = w
    sun = bpy.data.lights.new('s', 'SUN'); sun.energy = 3.5
    so = bpy.data.objects.new('s', sun); so.rotation_euler = (math.radians(50), 0, math.radians(-30))
    sc.collection.objects.link(so)
    cam = bpy.data.cameras.new('c'); cam.type = 'ORTHO'; cam.ortho_scale = 34
    co = bpy.data.objects.new('c', cam); co.location = (0, -26, 15)
    co.rotation_euler = (math.radians(62), 0, 0); sc.collection.objects.link(co); sc.camera = co
    sc.render.engine = 'CYCLES'; sc.cycles.samples = 16; sc.cycles.device = 'CPU'
    sc.render.resolution_x = 1800; sc.render.resolution_y = 1000
    sc.render.filepath = str(sheet_path); bpy.ops.render.render(write_still=True)
    print('SHEET', sheet_path, flush=True)
