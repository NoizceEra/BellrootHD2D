"""Orchard Boughs story kit. Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_orchard_boughs_story.py -- [--sheet /abs/sheet.png]
Writes art/models/orchard_boughs_story/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE vertex-colour material.
Lore: Orchard Boughs -- wind, harvests that never rest, wind-bent orchard rows,
chimes and streamers reading the weather, cozy storybook; Chorlings never caged;
no open mystery is answered visually. Clusters baked into single meshes.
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
PAL = dict(gold='d8a83c', gold2='f0c85c', leaf='5c8a3c', leaf2='7aaa48', leaf3='a8c85c',
           apple='c43c34', apple2='e05c44', blossom='f2b8cc', blossom2='e88ab0', cream='f4ead2',
           wood='7a5230', darkwood='52361e', palewood='b08c5c', amber='f0a83c', amber2='ffcf7a',
           brass='b08a4c', iron='4c5258', stone='8a8a7c', darkstone='5f6458', sky='6cb4d8',
           teal='3f9a94', coral='f0805c', violet='9a7ac8', straw='e0c06c', straw2='c4a04c',
           cloth='e8dcc0', cloth2='c45c4c', greencloth='6e9a5c', cider='d88c2c', grass='7a9a48')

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

def apple(x, y, z, r=.09, col='apple'):
    S((x, y, z), (r, r*.92, r*.95), col, 0)
    L((x, y, z+r*.8), (x+.02, y, z+r*1.5), .012, .008, 'darkwood', 4)

def apples_mound(cx, cy, cz, n=5, spread=.3, r=.09):
    cols = ['apple', 'apple2', 'gold2', 'apple']
    for i in range(n):
        a = i*2.4; d = spread*(0.35+0.65*((i*37 % 10)/10))
        S((cx+d*math.cos(a), cy+d*math.sin(a)*.8, cz+(.05 if i % 3 == 0 else 0)), (r, r*.92, r*.95), cols[i % 4], 0)

def crate(cx, cy, cz, w=.85, d=.6, h=.42, rotz=0.0, fruit=True):
    # slatted crate, local build then rotate group pieces via cos/sin offsets (axis-aligned if rotz=0)
    cs, sn = math.cos(rotz), math.sin(rotz)
    def P(dx, dy, dz): return (cx+dx*cs-dy*sn, cy+dx*sn+dy*cs, cz+dz)
    B(P(0, 0, .04), (w, d, .07), 'palewood', (0, 0, rotz))
    for sy in (-1, 1):
        for i, zz in enumerate((.18, .4)):
            B(P(0, sy*(d/2-.03), zz*h/.5), (w, .055, .1), 'wood' if i % 2 else 'palewood', (0, 0, rotz))
    for sx in (-1, 1):
        for zz in (.28,):
            B(P(sx*(w/2-.03), 0, zz*h/.5), (.055, d, .11), 'wood', (0, 0, rotz))
        for sy in (-1, 1):
            B(P(sx*(w/2-.05), sy*(d/2-.05), h/2), (.09, .09, h), 'darkwood', (0, 0, rotz))
    if fruit:
        apples_mound(cx, cy, cz+h+.02, 5, w*.32, .095)

def basket(cx, cy, cz, r=.34, h=.42, fruit=True):
    C((cx, cy, cz+h/2), r*.72, r, h, 'straw2', 10)
    ring((cx, cy, cz+h), r*.98, .035, 'straw', maj=10, mnr=3)
    C((cx, cy, cz+h*.55), r*.9, r*.86, .07, 'wood', 10)
    # arched handle
    pts = [(cx-r*.9, cy, cz+h), (cx-r*.4, cy, cz+h+r*.95), (cx+r*.4, cy, cz+h+r*.95), (cx+r*.9, cy, cz+h)]
    for a, b in zip(pts, pts[1:]): L(a, b, .028, .028, 'wood', 5)
    if fruit: apples_mound(cx, cy, cz+h+.03, 5, r*.55, .09)

def lantern(cx, cy, cz, r=0.15):
    S((cx, cy, cz), (r, r*0.92, r*1.18), 'amber', 0)
    ring((cx, cy, cz+r*1.12), r*0.62, .018, 'brass', maj=6, mnr=3)
    ring((cx, cy, cz-r*1.12), r*0.62, .018, 'brass', maj=6, mnr=3)
    S((cx, cy, cz), (r*0.45, r*0.4, r*0.55), 'amber2', 0)

def bell(cx, cy, top, r, h, col='brass'):
    C((cx, cy, top-h*0.18), r*0.45, r*0.3, h*0.36, col, 8)
    C((cx, cy, top-h*0.62), r, r*0.45, h*0.62, col, 10)
    ring((cx, cy, top-h*0.93), r*0.98, r*0.1, col, maj=10, mnr=3)
    S((cx, cy, top-h*1.02), (r*0.24,)*3, 'darkwood')

def streamer(x, y, z, length, col, sway=.35):
    # ribbon flowing +X (downwind), wavy thin quad strip
    pts_top, pts_bot = [], []
    for i in range(5):
        t = i/4
        px = x + length*t; pz = z + math.sin(t*4.2)*.09 - t*.12; py = y + math.sin(t*3.0)*sway*.25
        pts_top.append((px, py, pz)); pts_bot.append((px, py, pz-.13))
    poly(pts_top + list(reversed(pts_bot)), col, thick=.02)

def blossom_cluster(cx, cy, cz, r=.3, n=6):
    for i in range(n):
        a = i*2.5
        S((cx+r*.7*math.cos(a), cy+r*.55*math.sin(a), cz+rnd(-.08, .12)),
          (r*.55, r*.48, r*.45), 'blossom' if i % 2 else 'blossom2', 0)
    S((cx, cy, cz+.05), (r*.6, r*.52, r*.5), 'blossom', 0)

def leaf_canopy(cx, cy, cz, r=.75, gold=False):
    cols = ['gold', 'gold2', 'leaf2'] if gold else ['leaf', 'leaf2', 'leaf3']
    S((cx, cy, cz), (r, r*.82, r*.72), cols[0], 1)
    S((cx+r*.62, cy-.1, cz-r*.18), (r*.62, r*.55, r*.5), cols[1], 0)
    S((cx-r*.58, cy+.08, cz-r*.12), (r*.58, r*.5, r*.48), cols[2], 0)
    S((cx+r*.15, cy, cz+r*.55), (r*.6, r*.52, r*.46), cols[1], 0)

# ---------------- Orchard Boughs story kit ----------------
def harvest_ladder_cart():
    # two-wheel cart, leaning harvest ladder, crates of apples -- harvest never rests
    B((0, 0, .62), (1.9, 1.0, .1), 'wood')
    for sy in (-1, 1):
        B((0, sy*.48, .85), (1.9, .07, .38), 'palewood')
        # big spoked wheel
        ring((-.15, sy*.62, .55), .5, .055, 'darkwood', rot=(math.pi/2, 0, 0), maj=12, mnr=3)
        for i in range(3):
            a = i*math.pi/3
            L((-.15-.45*math.cos(a), sy*.62, .55-.45*math.sin(a)),
              (-.15+.45*math.cos(a), sy*.62, .55+.45*math.sin(a)), .03, .03, 'wood', 5)
        S((-.15, sy*.64, .55), (.11, .07, .11), 'brass', 0)
        L((.85, sy*.4, .6), (1.55, sy*.34, .18), .04, .035, 'darkwood', 6)  # handles down
    crate(-.55, 0, .68, .8, .8, .4)
    basket(.45, -.18, .68, .3, .38)
    # ladder leaning up-left off the cart
    for sy in (-1, 1):
        L((-.75, sy*.3, .68), (-1.65, sy*.3, 2.45), .045, .04, 'palewood', 6)
    for i in range(6):
        t = i/5; x = -.82-t*.78; z = .92+t*1.42
        L((x, -.3, z), (x, .3, z), .032, .032, 'wood', 5)
    apple(-1.62, 0, 2.52, .1)
    lantern(.82, .42, 1.25, .12)
    L((.82, .42, .68), (.82, .42, 1.42), .028, .024, 'darkwood', 5)

def wind_chime_post():
    # chime post: brass tubes + blossom discs that sing the wind's direction
    C((0, 0, .12), .42, .34, .24, 'darkstone', 9)
    L((0, .1, .1), (.06, .1, 2.3), .06, .048, 'darkwood', 7)
    L((-0.75, .1, 2.22), (.85, .1, 2.34), .04, .035, 'wood', 6)
    L((.06, .1, 2.3), (.06, .1, 2.52), .035, .03, 'darkwood', 5)
    apple(.06, .1, 2.62, .1)
    # hanging chime tubes, staggered lengths
    for i, x in enumerate((-.62, -.36, -.1, .18, .46, .72)):
        top = 2.24 + (x+.75)*.075; ln = .55 + .16*((i*2) % 3)
        L((x, .1, top), (x, .1, top-.14), .008, .008, 'cream', 4)
        C((x, .1, top-.14-ln/2), .045, .045, ln, 'brass' if i % 2 else 'gold', 7)
        S((x, .1, top-.2-ln), (.055, .05, .055), 'blossom2' if i % 2 else 'apple', 0)
    # central wooden clapper disc + streamer tail downwind
    C((.05, .02, 1.72), .16, .16, .05, 'palewood', 10, (math.pi/2, 0, 0))
    streamer(.05, -.05, 1.6, .95, 'coral')
    streamer(.05, .16, 1.48, .8, 'sky')
    basket(-.55, -.5, 0, .3, .38)
    S((.62, -.55, .1), (.24, .18, .11), 'grass', 0)
    apple(.62, -.55, .26, .085); apple(.45, -.68, .09, .08)

def cider_press():
    # screw cider press: frame, slatted basket of pomace, juice spout, barrel
    B((0, 0, .09), (1.7, 1.05, .16), 'darkwood')
    for sx in (-1, 1):
        L((sx*.68, .28, .15), (sx*.68, .28, 1.95), .07, .06, 'wood', 7)
        L((sx*.68, -.28, .15), (sx*.68, -.28, .55), .055, .05, 'wood', 6)
    B((0, .28, 1.98), (1.6, .16, .18), 'darkwood')
    # big screw + cross handle with knobs
    L((0, .28, 1.15), (0, .28, 2.25), .085, .085, 'palewood', 8)
    for i in range(4):
        ring((0, .28, 1.32+i*.2), .1, .028, 'wood', maj=9, mnr=3)
    L((-.72, .28, 2.18), (.72, .28, 2.18), .04, .04, 'darkwood', 6)
    S((-.78, .28, 2.18), (.085,)*3, 'apple', 0); S((.78, .28, 2.18), (.085,)*3, 'apple', 0)
    # press plate + slatted pomace basket
    C((0, .1, 1.08), .52, .52, .12, 'darkwood', 12)
    for i in range(10):
        a = i*math.tau/10
        B((.48*math.cos(a), .1+.48*math.sin(a), .62), (.13, .06, .72),
          'palewood' if i % 2 else 'wood', (0, 0, a+math.pi/2))
    ring((0, .1, .95), .52, .035, 'iron', maj=14, mnr=3)
    ring((0, .1, .32), .52, .035, 'iron', maj=14, mnr=3)
    apples_mound(0, .1, 1.0, 5, .3, .09)
    # juice channel + spout to a cider barrel with amber stream
    B((0, -.42, .3), (.3, .55, .07), 'palewood', (.18, 0, 0))
    L((.1, -.6, .36), (.55, -.7, .66), .016, .012, 'cider', 5)
    C((.62, -.72, .34), .34, .29, .68, 'wood', 11)
    ring((.62, -.72, .58), .335, .03, 'iron', maj=12, mnr=3)
    ring((.62, -.72, .14), .335, .03, 'iron', maj=12, mnr=3)
    C((.62, -.72, .69), .28, .28, .04, 'cider', 11)
    crate(-1.05, -.45, 0, .7, .55, .38)
    lantern(.95, .45, .95, .12)
    L((.95, .45, 0), (.95, .45, 1.12), .03, .026, 'darkwood', 5)

def fruit_crate_cluster():
    # baked stack-of-crates cluster (single mesh, no stacking at placement time)
    crate(-.55, .25, 0, .95, .7, .45)
    crate(.62, .3, 0, .9, .68, .45, rotz=.12)
    crate(-.45, .22, .47, .88, .66, .42, rotz=-.08)
    crate(.15, -.62, 0, .95, .7, .45, rotz=.05)
    crate(.72, -.55, .45, .72, .55, .38, rotz=-.15, fruit=False)
    # hand truck leaning by the crates
    for sx in (-1, 1):
        L((-1.25+sx*.22, -.55, .12), (-1.05+sx*.22, -.55, 1.35), .035, .032, 'iron', 6)
    for z in (.45, .85, 1.22):
        x = -1.25 + (z-.12)/1.23*.2
        L((x-.22, -.55, z), (x+.22, -.55, z), .028, .028, 'iron', 5)
    B((-1.27, -.68, .06), (.55, .3, .05), 'iron')
    for sx in (-1, 1):
        ring((-1.27+sx*.26, -.5, .21), .16, .04, 'darkwood', rot=(0, math.pi/2, 0), maj=8, mnr=3)
    # chalk tally board: harvest counts, kept honestly
    B((1.3, .62, .75), (.62, .07, 1.05), 'darkwood', (-.08, 0, 0))
    B((1.3, .57, .78), (.5, .04, .9), 'cream', (-.08, 0, 0))
    for i in range(4):
        B((1.22, .54, 1.05-i*.18), (.26, .03, .035), 'apple' if i % 2 else 'teal', (-.08, 0, 0))
    S((-.15, -1.15, .09), (.3, .2, .1), 'grass', 0)
    apple(-.3, -1.1, .22, .085); apple(.05, -1.25, .09, .08, 'gold2')

def streamer_pole_set():
    # three streamer poles, ribbons all streaming the same downwind way
    cols = [('coral', 'gold2'), ('sky', 'blossom'), ('teal', 'violet')]
    for i, (x, y, h) in enumerate(((-1.05, .35, 2.5), (0, 0, 2.95), (1.05, .35, 2.35))):
        C((x, y, .1), .3, .24, .2, 'darkstone', 8)
        L((x, y, .08), (x+.1, y, h), .045, .035, 'darkwood', 6)
        S((x+.1, y, h+.07), (.07,)*3, 'brass', 0)
        streamer(x+.1, y, h-.12, 1.25, cols[i][0])
        streamer(x+.1, y+.06, h-.42, 1.0, cols[i][1], sway=.5)
        streamer(x+.1, y-.06, h-.72, .8, cols[i][0], sway=.3)
        # small pennant flags below
        for j in range(3):
            z = h-1.05-j*.3
            poly([(x+.08, y, z), (x+.55, y, z-.09), (x+.08, y, z-.2)], cols[(i+j) % 3][0], thick=.02)
    # garland rope between poles with blossom puffs
    for (x1, y1, z1), (x2, y2, z2) in (((-.95, .35, 2.15), (.1, 0, 2.6)), ((.1, 0, 2.6), (1.15, .35, 2.0))):
        pts = [(x1+(x2-x1)*t, y1+(y2-y1)*t, z1+(z2-z1)*t-math.sin(t*math.pi)*.32) for t in (0, .25, .5, .75, 1)]
        for a, b in zip(pts, pts[1:]): L(a, b, .016, .016, 'cream', 4)
        for p in pts[1:-1]: S(p, (.075, .065, .075), 'blossom', 0)
    basket(0, -.75, 0, .32, .4)
    S((-1.0, -.6, .09), (.26, .19, .1), 'grass', 0); S((1.05, -.55, .09), (.24, .18, .1), 'leaf3', 0)

def grafting_bench():
    # grafter's bench: sapling pots, twine, wax pot, labelled grafts -- patience work
    for x in (-.85, .85):
        for y in (-.32, .32): L((x, y, 0), (x, y, .82), .055, .05, 'darkwood', 6)
    B((0, 0, .9), (2.0, .95, .1), 'wood')
    B((0, .4, 1.12), (2.0, .07, .36), 'palewood')
    B((0, 0, .32), (1.8, .8, .07), 'palewood')
    crate(-.45, 0, .36, .75, .6, .36, fruit=False)
    # potted saplings on top, one blossom one gold-leaf (two grafts, one bench)
    for x, kind in ((-.72, 'blossom'), (-.28, 'gold'), (.18, 'leaf')):
        C((x, .12, 1.1), .17, .13, .3, 'cloth2' if kind != 'gold' else 'teal', 9)
        ring((x, .12, 1.24), .165, .028, 'cream', maj=10, mnr=3)
        L((x, .12, 1.22), (x+.06, .12, 1.72), .032, .024, 'wood', 6)
        ring((x+.03, .12, 1.46), .05, .022, 'cream', maj=7, mnr=3)  # graft wrap
        if kind == 'blossom': blossom_cluster(x+.1, .1, 1.92, .3, 5)
        elif kind == 'gold': leaf_canopy(x+.1, .1, 1.95, .36, gold=True)
        else: leaf_canopy(x+.1, .1, 1.92, .34)
        B((x+.14, -.06, 1.3), (.16, .03, .2), 'cream', (0, 0, .15))  # label tag
    # twine ball, wax pot, shears, cuttings jar
    S((.62, -.22, 1.05), (.13, .12, .12), 'straw', 0)
    C((.88, .18, 1.05), .12, .1, .2, 'iron', 9)
    C((.88, .18, 1.16), .1, .1, .03, 'amber', 9)
    L((.45, -.38, .98), (.72, -.3, .98), .022, .008, 'iron', 5)
    L((.45, -.28, .98), (.72, -.38, .98), .022, .008, 'iron', 5)
    ring((.42, -.4, .98), .05, .016, 'apple', rot=(math.pi/2, 0, 0), maj=6, mnr=3)
    ring((.42, -.26, .98), .05, .016, 'apple', rot=(math.pi/2, 0, 0), maj=6, mnr=3)
    C((.68, .34, 1.12), .1, .085, .34, 'sky', 9)
    for dx in (-.04, .03):
        L((.68+dx, .34, 1.28), (.7+dx*2, .32, 1.62), .016, .012, 'leaf2', 5)
        S((.7+dx*2, .32, 1.68), (.07, .06, .08), 'leaf3', 0)
    lantern(-.95, -.45, .75, .12)
    L((-.95, -.45, 0), (-.95, -.45, .9), .03, .026, 'darkwood', 5)

def orchard_bell_post():
    # harvest bell: rung at shift-change in orchards that never rest
    for sx in (-1, 1):
        L((sx*.62, .22, 0), (sx*.55, .22, 2.15), .07, .06, 'darkwood', 7)
        C((sx*.62, .22, .14), .24, .19, .28, 'darkstone', 8)
        L((sx*.6, .22, .5), (sx*.15, .22, 1.15), .04, .035, 'wood', 5)  # brace
    L((-.78, .22, 2.12), (.78, .22, 2.12), .06, .06, 'wood', 6)
    # wind-bent shingle roof, leaning with the prevailing wind
    B((.08, .22, 2.42), (1.95, .85, .09), 'straw2', (.16, -.07, 0))
    B((.12, .22, 2.54), (1.7, .7, .08), 'straw', (.16, -.07, 0))
    bell(0, .14, 2.08, .36, .66, 'brass')
    L((.32, .02, 1.5), (.4, -.12, .7), .016, .016, 'cream', 4)
    S((.4, -.12, .63), (.055, .05, .1), 'wood', 0)
    # wind vane apple on top
    L((.1, .22, 2.56), (.1, .22, 2.92), .022, .018, 'iron', 5)
    poly([(.1, .22, 2.9), (.62, .22, 2.8), (.1, .22, 2.7)], 'apple', thick=.025)
    apple(-.18, .22, 2.82, .09)
    lantern(-.62, -.18, 1.5, .13); lantern(.62, -.18, 1.5, .13)
    crate(-.85, -.55, 0, .72, .55, .4)
    basket(.9, -.5, 0, .3, .38)
    S((0, -.75, .08), (.34, .2, .09), 'grass', 0)

def kind_scarecrow():
    # a kind scarecrow: birds perch on him, he minds not at all
    L((0, .15, 0), (0, .15, 2.0), .055, .048, 'darkwood', 7)
    L((-1.0, .15, 1.72), (1.05, .15, 1.86), .04, .04, 'wood', 6)  # arms, wind-tilted
    C((0, .12, .14), .4, .32, .28, 'darkstone', 9)
    # patched coat body
    C((0, .1, 1.18), .42, .3, 1.05, 'greencloth', 9)
    B((.2, -.24, 1.05), (.24, .06, .3), 'cloth2', (0, 0, .12))  # patch
    B((-.22, -.22, 1.42), (.2, .06, .22), 'sky', (0, 0, -.1))
    ring((0, .1, 1.48), .34, .045, 'straw2', maj=10, mnr=3)  # rope belt
    # straw hands + feet tufts
    for sx, z in ((-1, 1.72), (1, 1.86)):
        for dz in (-.09, 0, .09):
            L((sx*.98, .15, z), (sx*1.28, .1, z+dz), .02, .006, 'straw', 4)
    for sx in (-1, 1):
        L((sx*.16, .1, .68), (sx*.2, .08, .18), .09, .07, 'cloth', 7)
        for dz in (0, .07):
            L((sx*.2, .08, .2), (sx*.24, -.02, .03+dz), .018, .006, 'straw', 4)
    # pumpkin head, gentle carved smile (dark crescent), straw hat
    S((0, .1, 2.02), (.34, .3, .32), 'coral', 1)
    for i in range(5):
        a = -0.9+i*.45
        S((.3*math.sin(a), .1-.27*math.cos(a)*.9, 2.02), (.05, .06, .28), 'cider', 0)
    S((-.12, -.19, 2.1), (.045, .03, .06), 'darkwood', 0)
    S((.12, -.19, 2.1), (.045, .03, .06), 'darkwood', 0)
    for i in range(5):  # smile arc
        a = math.pi*(0.15+0.7*i/4)
        S((.15*math.cos(a), -.2, 1.9+.07*math.sin(a)), (.035, .025, .035), 'darkwood', 0)
    C((.05, .1, 2.34), .52, .5, .06, 'straw', 12, (0, .1, 0))
    C((.05, .1, 2.5), .3, .2, .28, 'straw2', 10, (0, .1, 0))
    ring((.05, .1, 2.4), .3, .035, 'apple', maj=10, mnr=3)
    # a small bird perched on his arm, unafraid; apples offered at his feet
    S((.82, .08, 2.0), (.13, .1, .11), 'sky', 0)
    S((.95, .06, 2.1), (.08, .07, .075), 'sky', 0)
    C((1.06, .06, 2.08), .01, .035, .1, 'amber', 5, (0, -math.pi/2, 0))
    poly([(.72, .1, 2.02), (.48, .12, 2.14), (.7, .12, 1.92)], 'teal', thick=.02)
    basket(-.7, -.55, 0, .3, .36)
    apple(.62, -.5, .09, .09); apple(.82, -.38, .09, .085, 'gold2')
    streamer(-.98, .12, 1.62, .7, 'blossom')

def harvest_basket_cluster():
    # baskets waiting for the next picking round, one tipped with apples spilled
    basket(-.62, .28, 0, .42, .5)
    basket(.45, .42, 0, .38, .46)
    basket(-.05, -.55, 0, .46, .52)
    basket(.95, -.35, 0, .3, .38, fruit=False)
    # tipped basket, apples rolling downwind (+X)
    C((-1.05, -.6, .3), .26, .36, .44, 'straw2', 10, (0, math.pi/2.3, 0))
    ring((-1.22, -.6, .42), .35, .032, 'straw', rot=(0, math.pi/2.3, 0), maj=9, mnr=3)
    for x, y, col in ((-.72, -.62, 'apple'), (-.42, -.5, 'gold2'), (-.12, -.78, 'apple2'),
                      (.2, -.95, 'apple'), (.55, -1.02, 'gold2')):
        apple(x, y, .09, .09, col)
    # folded picking cloth + wooden tally tags
    B((.35, .95, .07), (.8, .55, .12), 'cloth', (0, 0, .18))
    B((.35, .95, .15), (.66, .42, .06), 'blossom', (0, 0, .18))
    for i, x in enumerate((-.8, -.5)):
        B((x, .95, .22), (.14, .04, .3), 'cream', (.25, 0, i*.15))
    S((1.05, .55, .09), (.26, .19, .1), 'grass', 0)
    lantern(-1.15, .75, .6, .12)
    L((-1.15, .75, 0), (-1.15, .75, .76), .03, .026, 'darkwood', 5)

def windbent_sapling():
    # the orchard's signature: trunk and canopy all leaning downwind (+X)
    C((0, 0, .07), .85, .75, .14, 'grass', 12)
    S((-.35, -.4, .12), (.3, .22, .12), 'leaf3', 0); S((.55, .45, .11), (.28, .2, .11), 'grass', 0)
    # curved trunk segments
    pts = [(0, 0, .05), (.08, 0, .7), (.3, 0, 1.3), (.68, 0, 1.8), (1.05, 0, 2.12)]
    for a, b in zip(pts, pts[1:]): L(a, b, .13, .085, 'wood', 7)
    for sx, sy in ((-1, .3), (1, -.4), (.2, 1)):  # roots
        L((0, 0, .18), (sx*.5, sy*.5, .02), .07, .03, 'darkwood', 5)
    # branches streaming +X
    for a, b in (((.3, 0, 1.3), (1.15, -.45, 1.95)), ((.5, 0, 1.58), (1.5, .3, 2.2)),
                 ((.68, 0, 1.8), (1.35, -.15, 2.55)), ((.18, 0, 1.05), (-.55, .35, 1.6))):
        L(a, b, .055, .03, 'wood', 6)
    leaf_canopy(1.25, -.1, 2.45, .8)
    leaf_canopy(1.75, .35, 2.15, .55, gold=True)
    leaf_canopy(-.62, .38, 1.78, .42)
    blossom_cluster(.95, -.62, 2.05, .34, 6)
    for x, y, z in ((1.0, -.55, 2.1), (1.55, -.35, 2.3), (1.85, .15, 1.95), (.8, .25, 2.6), (1.35, .55, 2.5)):
        apple(x, y, z, .09)
    # fallen apples + a streamer tied to a low branch, reading the wind
    apple(.95, -.75, .1, .09); apple(1.3, -.55, .1, .085, 'gold2'); apple(-.7, -.55, .1, .085)
    streamer(-.5, .35, 1.62, .85, 'coral')
    basket(.15, -.85, 0, .3, .38)

def chorling_blossom_perch():
    # open blossom bough perch -- a home offered to Chorlings, never a cage
    C((0, 0, .07), .9, .8, .14, 'grass', 12)
    pts = [(-.55, .25, .05), (-.42, .2, .85), (-.15, .12, 1.5), (.35, .05, 1.95), (.95, 0, 2.12)]
    for a, b in zip(pts, pts[1:]): L(a, b, .11, .06, 'wood', 7)
    for a, b in (((-.15, .12, 1.5), (-.85, -.2, 2.05)), ((.35, .05, 1.95), (.75, -.5, 2.4)),
                 ((-.42, .2, .85), (-1.0, .45, 1.35))):
        L(a, b, .05, .028, 'wood', 6)
    blossom_cluster(1.05, -.05, 2.3, .5, 6)
    blossom_cluster(-.95, -.25, 2.2, .42, 5)
    blossom_cluster(-1.05, .5, 1.5, .36, 5)
    leaf_canopy(.55, .35, 2.5, .45)
    # the open perch: a flat woven nest-pad on the bough, open to the sky
    C((.42, -.08, 2.02), .42, .34, .14, 'straw2', 11)
    ring((.42, -.08, 2.1), .42, .04, 'straw', maj=12, mnr=3)
    C((.42, -.08, 2.11), .33, .33, .05, 'blossom', 11)
    # soft glow motes + dewberries shared, small lantern below (light left on)
    for x, y, z in ((.15, -.5, 2.35), (.75, -.45, 2.55), (-.35, -.35, 2.3), (.42, -.6, 1.9)):
        S((x, y, z), (.04,)*3, 'amber2', 0)
    for x, y, z in ((.28, -.28, 2.18), (.58, -.3, 2.17), (.42, -.42, 2.16)):
        S((x, y, z), (.05,)*3, 'apple2', 0)
    lantern(-.15, -.35, 1.28, .13)
    L((-.15, .12, 1.5), (-.15, -.35, 1.46), .014, .014, 'cream', 4)
    streamer(.95, 0, 2.05, .8, 'sky')
    basket(.75, -.8, 0, .3, .38)
    S((-.85, -.75, .1), (.3, .22, .11), 'leaf3', 0)
    for x, y in ((-.6, -.6), (-.95, -.85), (.15, -1.0)):
        S((x, y, .17), (.07, .06, .06), 'blossom', 0)

PROPS = [('harvest_ladder_cart', harvest_ladder_cart, 'Two-wheel harvest cart with leaning ladder, apple crate and basket'),
         ('wind_chime_post', wind_chime_post, 'Wind chime post with brass tubes, clapper disc and streamer tails'),
         ('cider_press', cider_press, 'Screw cider press with pomace basket, juice spout and cider barrel'),
         ('fruit_crate_cluster', fruit_crate_cluster, 'Baked fruit crate cluster with hand truck and chalk tally board'),
         ('streamer_pole_set', streamer_pole_set, 'Three streamer poles, ribbons streaming downwind, blossom garland'),
         ('grafting_bench', grafting_bench, "Grafter's bench with potted grafts, twine, wax pot and shears"),
         ('orchard_bell_post', orchard_bell_post, 'Orchard harvest bell post with wind vane and lanterns'),
         ('kind_scarecrow', kind_scarecrow, 'Kind pumpkin-headed scarecrow with a bird perched unafraid'),
         ('harvest_basket_cluster', harvest_basket_cluster, 'Harvest baskets, one tipped with apples spilled downwind'),
         ('windbent_sapling', windbent_sapling, 'Wind-bent orchard sapling, canopy and apples leaning downwind'),
         ('chorling_blossom_perch', chorling_blossom_perch, 'Open blossom bough perch for Chorlings, never caged')]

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
kit, mat = 'orchard_boughs_story', 'OrchardBoughsStoryVertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_orchard_boughs_story.py',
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
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.3, .42, .18, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.72, .8, .68, 1); sc.world = w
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
