"""Lantern & local-bell family kit. Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_lantern_bell_family.py -- [--sheet /abs/sheet.png]
Writes art/models/lantern_bell_family/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE vertex-colour material.
Lore: cross-cutting family -- every chapter ends on a light, so lanterns for roads,
porches, water and hands; LOCAL bells only (village/hand/wind-chime), never the
Great Bell, its maker or its crack. Cabal clues are small oddities only: Quiet Chorus
moss-wrapped clapper, Hollow Hand chalk hand mark, Court of Listeners ring-of-ears
seal on a sender-less post box. Cozy storybook, never grim; no mystery answered.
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
random.seed(1218)
PAL = dict(amber='f0a83c', amber2='ffcf7a', glow='ffe8a8', brass='b08a4c', brass2='d8b45c',
           copper='b4704c', wood='6b4a30', darkwood='4c3420', palewood='a8885c',
           stone='7a8a7c', darkstone='55665a', cream='f0e8d0', paper='f8f2dc',
           iron='4c5258', darkiron='343a40', red='c45c4c', deepred='9c4038',
           teal='3f8a7a', water='4c9a9c', water2='7ac4bc', moss='5c8a52', moss2='7aaa62',
           chalk='f4f2ea', slate='3c4448', pink='f0b8c8', skin='e8b898', leaf='4c8a48',
           rope='c8a85c', ribbon='c45c6c', glass='8cc8a8')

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

def bell(cx, cy, top, r, h, col='brass', clapper='darkwood'):
    """Local bell hanging with its crown at z=top."""
    S((cx, cy, top), (r*0.28,)*3, col, 0)
    C((cx, cy, top-h*0.22), r*0.48, r*0.3, h*0.4, col, 8)
    C((cx, cy, top-h*0.66), r, r*0.48, h*0.6, col, 8)
    ring((cx, cy, top-h*0.95), r*0.98, r*0.11, 'brass2' if col == 'brass' else col, maj=8, mnr=3)
    L((cx, cy, top-h*0.8), (cx, cy, top-h*1.08), r*0.09, r*0.09, 'iron', 5)
    S((cx, cy, top-h*1.14), (r*0.26,)*3, clapper, 0)

def lantern_globe(cx, cy, cz, r=0.16):
    S((cx, cy, cz), (r, r*0.92, r*1.18), 'amber', 1)
    ring((cx, cy, cz+r*1.12), r*0.62, .018, 'brass', maj=7, mnr=3)
    ring((cx, cy, cz-r*1.12), r*0.62, .018, 'brass', maj=7, mnr=3)
    S((cx, cy-r*0.45, cz), (r*0.42, r*0.3, r*0.55), 'glow', 0)

def lantern_box(cx, cy, cz, w=0.34, h=0.46, frame='darkiron'):
    """Framed glass lantern centred at cz; amber core reads as lit."""
    B((cx, cy, cz), (w*0.8, w*0.8, h*0.78), 'amber')
    B((cx, cy-w*0.34, cz), (w*0.5, .03, h*0.5), 'glow')
    for dx in (-1, 1):
        for dy in (-1, 1):
            B((cx+dx*w/2, cy+dy*w/2, cz), (.045, .045, h), frame)
    B((cx, cy, cz+h/2), (w+0.09, w+0.09, .05), frame)
    C((cx, cy, cz+h/2+0.1), w*0.72, .03, .16, frame, 4, (0, 0, math.pi/4))
    S((cx, cy, cz+h/2+0.22), (.04,)*3, 'brass', 0)
    B((cx, cy, cz-h/2), (w+0.07, w+0.07, .05), frame)
    # mullion cross on the camera face
    B((cx, cy-w/2-0.012, cz), (.035, .025, h*0.9), frame)
    B((cx, cy-w/2-0.012, cz), (w*0.9, .025, .035), frame)

def stones(cx, cy, n=4, spread=0.4):
    for i in range(n):
        x = cx + rnd(-spread, spread); y = cy + rnd(-spread*0.7, spread*0.7)
        r = rnd(.09, .17)
        S((x, y, r*0.45), (r, r*0.8, r*0.55), 'stone' if i % 2 else 'darkstone', 0)

def grass(cx, cy, n=5, h=0.42):
    for i in range(n):
        x = cx + rnd(-.28, .28); y = cy + rnd(-.2, .2)
        L((x, y, 0), (x+rnd(-.09, .09), y, h*rnd(.7, 1.15)), .02, .006,
          'leaf' if i % 2 else 'moss2', 5)

# ---------------- Lantern & local-bell family ----------------
def roadside_lantern_post_tall():
    C((0, 0, .16), .42, .32, .32, 'darkstone', 8)
    C((0, 0, .4), .3, .24, .2, 'stone', 8)
    L((0, 0, .3), (0, 0, 3.05), .07, .052, 'darkwood', 7)
    ring((0, 0, 1.05), .1, .03, 'brass', maj=8, mnr=3)
    ring((0, 0, 2.35), .09, .028, 'rope', maj=8, mnr=3)
    # curved arm toward camera-left, lantern hung over the road edge
    L((0, 0, 3.0), (-0.34, -0.1, 3.24), .045, .038, 'darkwood', 6)
    L((-0.34, -0.1, 3.24), (-0.68, -0.18, 3.3), .038, .03, 'darkwood', 6)
    L((-0.68, -0.18, 3.3), (-0.68, -0.18, 3.02), .014, .014, 'iron', 4)
    lantern_box(-0.68, -0.18, 2.72, .38, .52)
    # small waymark board + second low globe for walkers
    B((0.3, -0.05, 1.72), (.62, .06, .2), 'palewood', (0, 0, -.04))
    S((0.14, -0.1, 1.72), (.05, .03, .05), 'amber', 0)
    L((0, 0, 1.32), (0.4, -0.16, 1.4), .03, .025, 'darkwood', 5)
    lantern_globe(0.42, -0.18, 1.14, .13)
    stones(0.1, 0.25, 4, .45); grass(-0.5, 0.3, 5); grass(0.55, -0.35, 4, .36)

def hanging_porch_lantern():
    # porch corner: post, beam, bracket, chain -- lantern hung where guests arrive
    B((0.42, 0.18, 1.25), (.16, .16, 2.5), 'wood')
    C((0.42, 0.18, .12), .3, .24, .24, 'darkstone', 8)
    B((-0.1, 0.18, 2.56), (1.35, .15, .15), 'darkwood')
    B((-0.1, 0.18, 2.72), (1.5, .55, .07), 'deepred', (0.16, 0, 0))  # porch roof lip
    L((0.42, .18, 1.95), (-0.28, .18, 2.5), .035, .03, 'darkwood', 6)  # brace
    for i in range(3):  # chain links
        ring((-0.52, 0.05, 2.42-i*0.11), .045, .014, 'iron',
             rot=(0, math.pi/2, 0) if i % 2 else (math.pi/2, 0, 0), maj=7, mnr=3)
    lantern_box(-0.52, 0.05, 1.82, .4, .56, 'brass')
    # welcome mat + potted herb under the light
    B((-0.35, -0.25, .035), (1.05, .62, .07), 'rope')
    B((-0.35, -0.25, .075), (.85, .44, .02), 'red')
    C((0.42, -0.42, .2), .24, .17, .4, 'copper', 9)
    for i in range(6):
        a = i*math.tau/6
        L((0.42, -0.42, .38), (0.42+.2*math.cos(a), -0.42+.16*math.sin(a), .72), .022, .008, 'leaf', 5)
        S((0.42+.2*math.cos(a), -0.42+.16*math.sin(a), .74), (.05,)*3, 'pink' if i % 2 else 'amber2', 0)
    stones(-0.75, 0.35, 3, .3)

def floating_water_lantern():
    # paper lantern afloat: water disc is the base, wish ribbon trailing
    C((0, 0, .05), .95, .86, .1, 'water', 14)
    C((0, 0, .11), .72, .66, .05, 'water2', 14)
    ring((0, 0, .15), .52, .028, 'cream', maj=14, mnr=3)
    ring((0, 0, .14), .78, .022, 'water2', maj=14, mnr=3)
    # wooden float raft
    for i in range(4):
        B((-0.3+i*0.2, 0, .19), (.17, .78, .07), 'palewood' if i % 2 else 'wood')
    S((0, 0, .62), (.3, .28, .36), 'red', 1)
    S((0, -0.16, .62), (.16, .12, .2), 'amber2', 0)
    ring((0, 0, .94), .19, .022, 'brass', maj=8, mnr=3)
    ring((0, 0, .3), .19, .022, 'brass', maj=8, mnr=3)
    ring((0, 0, .62), .305, .016, 'deepred', maj=10, mnr=3)
    C((0, 0, .3), .2, .26, .12, 'brass', 9)
    # folded paper boat + wish ribbon on the water
    poly([(-0.72, -0.42, .16), (-0.38, -0.42, .16), (-0.55, -0.42, .36)], 'paper', thick=.16)
    B((0.55, -0.5, .17), (.5, .09, .025), 'ribbon', (0, 0, .5))
    B((0.78, -0.34, .17), (.34, .09, .025), 'ribbon', (0, 0, -.3))
    for x, y in ((-0.62, 0.45), (0.66, 0.42), (0.3, -0.72)):
        S((x, y, .15), (.19, .16, .035), 'leaf', 0)
    S((0.66, 0.42, .22), (.07, .06, .07), 'pink', 0)
    for x, y, z in ((-0.45, -0.2, .75), (0.5, -0.3, .95), (0.12, 0.5, 1.1)):
        S((x, y, z), (.04,)*3, 'glow', 0)

def hand_carry_lantern():
    # a traveller's lantern set down on a flat stone, handle up, ready to lift
    C((0, 0, .09), .55, .46, .18, 'stone', 9)
    C((0.05, 0.02, .2), .42, .36, .08, 'darkstone', 9)
    lantern_box(0, 0, .62, .44, .62, 'darkiron')
    # carry handle: arched iron bail over the cap
    pts = [(-0.26, 0, .95), (-0.24, 0, 1.24), (0, 0, 1.38), (0.24, 0, 1.24), (0.26, 0, .95)]
    for a, b in zip(pts, pts[1:]):
        L(a, b, .028, .028, 'iron', 6)
    ring((0, 0, 1.42), .07, .02, 'brass', rot=(math.pi/2, 0, 0), maj=8, mnr=3)
    # spare candle + matchbox beside it, small story of care
    C((0.48, -0.3, .3), .055, .06, .24, 'cream', 8)
    S((0.48, -0.3, .46), (.035, .03, .06), 'amber2', 0)
    B((-0.48, -0.32, .27), (.24, .16, .07), 'red', (0, 0, .3))
    B((-0.48, -0.32, .315), (.18, .1, .02), 'cream', (0, 0, .3))
    grass(-0.6, 0.4, 4, .34); grass(0.65, 0.35, 4, .3); stones(0, 0.55, 3, .5)

def lantern_arch_gate():
    # two stone-footed posts, curved arch, three lanterns -- a road kept lit
    for sx in (-1, 1):
        C((sx*1.35, 0, .22), .4, .32, .44, 'darkstone', 8)
        L((sx*1.35, 0, .35), (sx*1.28, 0, 2.55), .085, .07, 'darkwood', 7)
        ring((sx*1.31, 0, 1.5), .12, .032, 'rope', maj=8, mnr=3)
        lantern_globe(sx*1.28, -0.34, 1.95, .15)
        L((sx*1.3, 0, 2.18), (sx*1.28, -0.34, 2.18), .028, .024, 'darkwood', 5)
        grass(sx*1.7, 0.35, 4, .4); stones(sx*1.05, -0.45, 3, .3)
    pts = [(-1.28, 0, 2.55), (-0.85, 0, 3.0), (0, 0, 3.22), (0.85, 0, 3.0), (1.28, 0, 2.55)]
    for a, b in zip(pts, pts[1:]):
        L(a, b, .07, .07, 'wood', 7)
        L((a[0], .16, a[2]-.14), (b[0], .16, b[2]-.14), .045, .045, 'darkwood', 6)
    for x, z in ((-0.85, 3.0), (0.85, 3.0)):
        L((x, 0, z), (x, -0.05, z-0.3), .014, .014, 'iron', 4)
        lantern_globe(x, -0.05, z-0.52, .17)
    L((0, 0, 3.22), (0, -0.05, 2.86), .016, .016, 'iron', 4)
    lantern_box(0, -0.05, 2.5, .4, .56, 'brass')
    # ribbon streamers tied to the arch
    for x, z, c in ((-0.45, 3.14, 'ribbon'), (0.45, 3.14, 'teal'), (-1.1, 2.78, 'amber2'), (1.1, 2.78, 'ribbon')):
        B((x, -0.06, z-0.22), (.09, .03, .44), c, (0.12, 0, rnd(-.15, .15)))

def bell_post_small():
    # village bell on a wooden frame: ring for market, ring for supper
    for x in (-0.62, 0.62):
        L((x, 0.15, 0), (x, 0.15, 2.15), .07, .06, 'darkwood', 7)
        C((x, 0.15, .14), .26, .2, .28, 'darkstone', 8)
        L((x, .15, 1.15), (x*0.25, .15, 2.05), .035, .03, 'wood', 6)  # brace
    L((-0.8, .15, 2.12), (0.8, .15, 2.12), .06, .06, 'wood', 6)
    B((0, .15, 2.34), (1.9, .7, .09), 'deepred', (0.22, 0, 0))
    B((0, .15, 2.44), (1.9, .2, .07), 'darkwood', (0.22, 0, 0))
    bell(0, 0.1, 2.06, .38, .68, 'brass')
    L((0.34, -0.02, 1.5), (0.4, -0.14, 0.68), .018, .018, 'rope', 4)
    S((0.4, -0.14, .6), (.06, .055, .1), 'wood', 0)
    # notice board + lantern at the foot: village news under the bell
    B((-0.62, -0.28, 0.95), (.55, .06, .7), 'palewood')
    B((-0.62, -0.325, 1.05), (.4, .03, .42), 'paper')
    for i in range(3):
        B((-0.62, -0.345, 1.16-i*0.13), (.3, .015, .035), 'teal')
    lantern_globe(0.68, -0.4, 0.42, .13)
    L((0.68, -.4, .05), (0.68, -.4, .62), .03, .026, 'darkwood', 5)
    grass(-0.95, 0.4, 4); grass(0.95, 0.45, 4, .38); stones(0, -0.6, 3, .6)

def hand_bell_set():
    # three hand bells on a stand, sized for three different hands
    B((0, 0, .07), (1.5, .62, .14), 'wood')
    B((0, 0, .17), (1.34, .5, .07), 'darkwood')
    for x in (-0.62, 0.62):
        L((x, .18, .14), (x, .18, 1.32), .045, .04, 'darkwood', 6)
    L((-0.72, .18, 1.3), (0.72, .18, 1.3), .04, .04, 'wood', 6)
    for x, r, h, col in ((-0.46, .2, .4, 'brass'), (0.0, .26, .52, 'copper'), (0.46, .17, .34, 'brass2')):
        L((x, .18, 1.3), (x, .02, 1.22), .016, .016, 'rope', 4)
        bell(x, 0.0, 1.2, r, h, col)
        # wooden handle knob above each bell
        C((x, 0.0, 1.32), .035, .05, .18, 'darkwood', 7)
    # felt pads + a fourth tiny bell resting on the base
    for x in (-0.46, 0.0, 0.46):
        C((x, -0.12, .23), .17, .17, .045, 'deepred', 10)
    bell(0.62, -0.18, 0.52, .11, .24, 'brass')
    B((-0.58, -0.2, .26), (.3, .2, .04), 'paper', (0, 0, .15))  # tuning note card

def wind_chime_bells():
    # porch wind chime: driftwood bar, five small bells, glass drops
    L((-0.55, 0.1, 0), (-0.5, 0.1, 2.3), .05, .042, 'darkwood', 6)
    C((-0.55, 0.1, .12), .28, .22, .24, 'darkstone', 8)
    L((-0.52, .1, 2.26), (0.62, .02, 2.34), .04, .034, 'palewood', 6)
    L((-0.52, .1, 1.8), (0.1, .05, 2.3), .028, .024, 'darkwood', 5)
    cols = ['brass', 'copper', 'brass2', 'brass', 'copper']
    for i, x in enumerate((-0.3, -0.02, 0.26, 0.5, 0.68)):
        top = 2.3 - (i % 3) * 0.22 - (0.12 if i == 4 else 0)
        L((x, 0.04, 2.32), (x, 0.02, top+0.06), .01, .01, 'rope', 4)
        bell(x, 0.0, top, .105 - (i % 2)*0.018, .24, cols[i])
        S((x, -0.02, top-0.42), (.045, .04, .075), 'glass' if i % 2 else 'amber2', 0)
        L((x, 0.0, top-0.3), (x, -0.02, top-0.36), .008, .008, 'rope', 4)
    # sail tag that catches the breeze
    B((0.18, -0.04, 1.28), (.3, .03, .42), 'paper', (0.1, 0, .12))
    S((0.18, -0.07, 1.36), (.07, .03, .07), 'ribbon', 0)
    L((0.18, 0.0, 1.52), (0.18, 0.02, 2.3), .01, .01, 'rope', 4)
    lantern_globe(-0.55, -0.32, 0.5, .12)
    grass(0.5, 0.4, 5, .38); stones(-0.1, -0.5, 3, .5)

def moss_quiet_bell_post():
    # Quiet Chorus clue, small oddity: a local bell whose clapper is moss-wrapped,
    # so it speaks softly. A clue only -- nothing about the Chorus is answered.
    for x in (-0.5, 0.5):
        L((x, 0.12, 0), (x*0.92, 0.12, 1.85), .06, .05, 'darkwood', 7)
        C((x, 0.12, .13), .24, .19, .26, 'darkstone', 8)
        S((x, -0.05, 0.55), (.16, .1, .24), 'moss', 0)
        S((x*0.95, -0.02, 1.25), (.13, .09, .18), 'moss2', 0)
    L((-0.62, .12, 1.82), (0.62, .12, 1.82), .05, .05, 'wood', 6)
    for x in (-0.42, -0.14, 0.18, 0.45):  # moss tufts along the beam
        S((x, 0.02, 1.9), (.13, .1, .08), 'moss' if x < 0 else 'moss2', 0)
    bell(0, 0.06, 1.78, .3, .54, 'brass', clapper='moss')
    # the oddity: a fat cushion of moss bound around the clapper
    S((0, 0.06, 1.12), (.22, .19, .2), 'moss', 1)
    S((0.1, -0.05, 1.2), (.1, .09, .1), 'moss2', 0)
    S((-0.1, 0.14, 1.08), (.09, .08, .09), 'moss2', 0)
    ring((0, 0.06, 1.16), .16, .022, 'rope', maj=9, mnr=3)
    # hushed dusk lanterns low, glow-motes, ferns
    lantern_globe(-0.72, -0.42, 0.36, .12)
    lantern_globe(0.74, -0.38, 0.3, .1)
    for x, y, z in ((-0.35, -0.3, 1.0), (0.4, -0.25, 1.35), (0.05, -0.5, 0.8)):
        S((x, y, z), (.038,)*3, 'glow', 0)
    grass(-0.8, 0.35, 6, .5); grass(0.85, 0.3, 5, .45); stones(0, -0.62, 3, .55)

def chalk_hand_switch_post():
    # Hollow Hand clue, small oddity: a chalk hand mark on an ordinary switch post.
    # Mark only -- no machine, no answer about who left it or why.
    C((0, 0.1, .15), .4, .31, .3, 'darkstone', 8)
    B((0, 0.1, 1.05), (.3, .3, 1.85), 'wood')
    B((0, 0.1, 2.02), (.44, .44, .12), 'darkwood')
    C((0, 0.1, 2.2), .34, .05, .26, 'deepred', 4, (0, 0, math.pi/4))
    # slate switch plate on the camera face with a lever
    B((0, -0.075, 1.28), (.52, .07, .78), 'slate')
    ring((0.14, -0.14, 1.28), .09, .028, 'brass', rot=(math.pi/2, 0, 0), maj=9, mnr=3)
    L((0.14, -0.14, 1.28), (0.3, -0.3, 1.58), .032, .026, 'iron', 6)
    S((0.32, -0.32, 1.62), (.075,)*3, 'red', 0)
    for dx, dz in ((-0.2, 1.58), (0.2, 1.58), (-0.2, 0.98), (0.2, 0.98)):
        S((dx, -0.12, dz), (.032, .025, .032), 'brass2', 0)
    # the chalk hand, pressed flat left of the lever: palm + five fingers, chalk white
    S((-0.13, -0.125, 1.22), (.1, .028, .115), 'chalk', 1)
    for dx, dz, ln in ((-0.2, 1.42, .17), (-0.145, 1.46, .2), (-0.09, 1.46, .19),
                       (-0.04, 1.42, .15), (-0.245, 1.28, .12)):
        L((-0.13+ (dx+0.13)*0.4, -0.125, 1.3), (dx, -0.125, dz), .026, .02, 'chalk', 6)
        S((dx, -0.125, dz), (.028, .024, .028), 'chalk', 0)
    # chalk smudge trail + a stub of chalk left on the base, as if just used
    S((0.05, -0.13, 0.92), (.09, .02, .05), 'chalk', 0)
    L((-0.3, -0.42, .34), (-0.14, -0.46, .34), .032, .028, 'chalk', 7)
    lantern_globe(0.55, -0.4, 0.42, .12)
    L((0.55, -.4, .05), (0.55, -.4, .6), .03, .026, 'darkwood', 5)
    grass(-0.6, 0.35, 5, .4); stones(0.45, 0.4, 3, .35)

def ear_ring_seal_postbox():
    # Court of Listeners clue, small oddity: a sender-less post box sealed with a
    # ring of small ears. Who collects the letters is not answered here.
    C((0, 0.12, .13), .42, .33, .26, 'darkstone', 8)
    L((-0.3, 0.12, .2), (-0.3, 0.12, 0.85), .05, .045, 'darkwood', 6)
    L((0.3, 0.12, .2), (0.3, 0.12, 0.85), .05, .045, 'darkwood', 6)
    B((0, 0.05, 1.28), (.95, .62, .92), 'deepred')
    B((0, 0.05, 1.78), (1.05, .72, .1), 'darkwood')
    C((0, 0.05, 1.94), .62, .06, .24, 'deepred', 4, (0, 0, math.pi/4))
    # letter slot with a letter half-posted, no sender name anywhere
    B((0, -0.275, 1.58), (.62, .05, .09), 'darkiron')
    B((-0.08, -0.36, 1.5), (.44, .03, .3), 'paper', (0.35, 0, .06))
    B((0.3, -0.29, 1.58), (.1, .04, .14), 'brass')
    # the seal: a ring of eight small ears around a brass disc on the door
    C((0, -0.28, 1.08), .3, .3, .05, 'brass', 14, (math.pi/2, 0, 0))
    C((0, -0.3, 1.08), .24, .24, .05, 'cream', 14, (math.pi/2, 0, 0))
    for i in range(8):
        a = i*math.tau/8
        ex, ez = 0.165*math.cos(a), 1.08+0.165*math.sin(a)
        S((ex, -0.335, ez), (.062, .03, .085), 'skin', 1)
        S((ex*0.92, -0.36, ez), (.038, .022, .055), 'ribbon', 0)
    S((0, -0.345, 1.08), (.05, .03, .05), 'brass2', 0)
    # parcels waiting at the foot, tied with string, also sender-less
    B((-0.62, -0.42, .22), (.5, .42, .44), 'palewood', (0, 0, .08))
    B((-0.62, -0.42, .45), (.52, .08, .04), 'rope', (0, 0, .08))
    B((0.58, -0.45, .16), (.4, .34, .32), 'paper', (0, 0, -.1))
    B((0.58, -0.45, .33), (.42, .07, .035), 'ribbon', (0, 0, -.1))
    lantern_globe(0.72, 0.3, 0.4, .11)
    grass(-0.85, 0.35, 4, .38); stones(0.15, -0.68, 3, .5)

def picture_book_page_frame():
    # standing storybook frame, page blank: the next chapter has not been written yet
    for sx in (-1, 1):
        L((sx*0.72, 0.3, 0), (sx*0.62, 0.08, 2.15), .05, .042, 'darkwood', 6)
        L((sx*0.72, -0.35, 0), (sx*0.62, 0.02, 1.15), .04, .035, 'wood', 6)
        C((sx*0.72, 0.05, .1), .24, .19, .2, 'darkstone', 8)
    B((0, 0.06, 2.18), (1.5, .09, .13), 'darkwood')
    B((0, 0.02, 0.62), (1.5, .09, .13), 'darkwood')
    # gilt frame + blank cream page, slightly bowed toward the reader
    B((0, 0.04, 1.4), (1.34, .07, 1.5), 'brass2')
    B((0, -0.005, 1.4), (1.16, .05, 1.32), 'paper')
    B((0, -0.04, 1.4), (.035, .03, 1.32), 'cream')  # centre fold shadow line
    # faint first sketch only: a small lantern doodle, page otherwise blank
    S((-0.28, -0.045, 1.72), (.09, .025, .11), 'amber2', 0)
    ring((-0.28, -0.05, 1.86), .045, .014, 'brass', rot=(math.pi/2, 0, 0), maj=7, mnr=3)
    for i in range(3):  # three unwritten lines, very pale
        B((0.18, -0.04, 1.78-i*0.22), (.55-i*0.1, .02, .035), 'cream')
    # quill + inkpot on the ledge, lantern lit for whoever writes next
    B((0, -0.16, 0.56), (1.3, .3, .06), 'wood')
    C((0.42, -0.18, 0.66), .07, .055, .13, 'iron', 8)
    L((0.42, -0.18, 0.72), (0.66, -0.3, 0.94), .013, .004, 'cream', 4)
    lantern_globe(-0.48, -0.2, 0.82, .13)
    # fallen blank pages at the foot
    B((-0.4, -0.62, .04), (.52, .4, .03), 'paper', (0, 0, .35))
    B((0.35, -0.7, .04), (.48, .36, .03), 'cream', (0, 0, -.25))
    grass(-0.95, 0.3, 4, .36); grass(0.98, 0.35, 4, .34); stones(0.7, -0.5, 3, .3)

PROPS = [('roadside_lantern_post_tall', roadside_lantern_post_tall, 'Tall roadside lantern post, arm-hung framed lantern over the road edge'),
         ('hanging_porch_lantern', hanging_porch_lantern, 'Porch-corner lantern on a chain over a welcome mat and herb pot'),
         ('floating_water_lantern', floating_water_lantern, 'Paper water lantern afloat on a raft with paper boat and wish ribbon'),
         ('hand_carry_lantern', hand_carry_lantern, "Traveller's carry lantern set on a stone, bail handle up, candle beside"),
         ('lantern_arch_gate', lantern_arch_gate, 'Lantern arch gate: two posts, curved arch, three lanterns and ribbons'),
         ('bell_post_small', bell_post_small, 'Small village bell on a wooden frame with notice board and pull rope'),
         ('hand_bell_set', hand_bell_set, 'Three hand bells of three sizes on a stand with felt pads'),
         ('wind_chime_bells', wind_chime_bells, 'Wind-chime of five small bells and glass drops under a driftwood bar'),
         ('moss_quiet_bell_post', moss_quiet_bell_post, 'Quiet Chorus clue: local bell with a moss-wrapped clapper, hushed'),
         ('chalk_hand_switch_post', chalk_hand_switch_post, 'Hollow Hand clue: chalk hand mark pressed on an ordinary switch post'),
         ('ear_ring_seal_postbox', ear_ring_seal_postbox, 'Court of Listeners clue: sender-less post box with ring-of-ears seal'),
         ('picture_book_page_frame', picture_book_page_frame, 'Standing picture-book frame, page blank but for a lantern doodle')]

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
kit, mat = 'lantern_bell_family', 'LanternBellFamilyVertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_lantern_bell_family.py',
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
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.2, .24, .18, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.66, .7, .64, 1); sc.world = w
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
