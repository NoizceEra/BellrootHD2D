"""Willowmere story kit. Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_willowmere_story.py -- [--sheet /abs/sheet.png]
Writes art/models/willowmere_story/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE vertex-colour material.
Lore: turtles, tide-letters, kettle moment, Quiet Chorus dusk choir at Three Reflections,
Lilychime perch (Chorlings never caged), cozy; no open mystery is answered visually.
Decor rule: replace/merge, no stacking -- clusters are baked into single meshes.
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
random.seed(1907)
# Willowmere anchors: marsh ground 4c6b38/6e8a46 fleck d8f0a0; fog green + lantern amber + reed gold
PAL = dict(marsh='4c6b38', marsh2='6e8a46', fleck='d8f0a0', fog='7fa88a', fog2='a8c8a0',
           amber='f0a83c', amber2='ffcf7a', reedgold='d8b45c', reed='a8a85c', reed2='7a8a48',
           wood='6b4a30', darkwood='4c3420', palewood='a8885c', thatch='c8a85c', thatch2='a88848',
           stone='7a8a7c', darkstone='55665a', cream='f0e8d0', paper='f8f2dc', brass='b08a4c',
           water='4c9a9c', water2='7ac4bc', glass='5ca88c', glass2='8cc8a8', lily='4c8a48',
           lily2='6eaa58', pink='f0b8c8', pink2='e088a8', shell='5c7a48', shell2='3f5c34',
           moss='5c8a52', clay='b47a58', iron='4c5258', red='c45c4c', teal='3f8a7a')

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
    S((cx, cy, top-h*1.02), (r*0.24,)*3, 'darkwood')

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

def planks(cx, cy, w=1.8, d=1.0, z=0.06):
    for i in range(5):
        y = cy - d/2 + (i+0.5)*d/5
        B((cx, y, z), (w, d/5-0.03, .1), 'palewood' if i % 2 else 'wood')

def bottle(cx, cy, base, h, col='glass'):
    r = 0.16 * h
    C((cx, cy, base+h*0.32), r, r*0.92, h*0.64, col, 10)
    C((cx, cy, base+h*0.72), r*0.92, r*0.38, h*0.18, col, 10)
    C((cx, cy, base+h*0.88), r*0.38, r*0.42, h*0.16, col, 8)
    # rolled tide-letter visible inside, cream
    C((cx, cy-r*0.35, base+h*0.34), r*0.42, r*0.42, h*0.5, 'paper', 7)
    ring((cx, cy-r*0.35, base+h*0.5), r*0.44, .015, 'red', maj=8, mnr=3)
    C((cx, cy, base+h*1.0), r*0.4, r*0.34, h*0.12, 'thatch2', 8)  # cork
    ring((cx, cy, base+h*0.94), r*0.5, .018, 'reedgold', maj=8, mnr=3)

# ---------------- Willowmere story kit ----------------
def tide_letter_bottle():
    # baked cluster: three tide-letter bottles resting in shallow water on a reed mat
    C((0, 0, .05), .85, .78, .1, 'water', 12)
    C((0, 0, .11), .68, .62, .05, 'reed', 10)
    bottle(-0.34, -0.08, .12, 1.05, 'glass')
    bottle(0.3, 0.14, .12, 0.82, 'glass2')
    bottle(0.08, -0.38, .12, 0.6, 'glass')
    # one bottle tipped on its side, letter half out -- a letter that arrived
    L((-0.75, 0.42, .24), (-0.25, 0.42, .24), .13, .11, 'glass2', 9)
    B((-0.12, 0.42, .2), (.34, .2, .03), 'paper', (0, 0, .2))
    reeds(0.72, -0.35, 5, .95); reeds(-0.78, -0.3, 4, .8)
    for x, y in ((-0.55, -0.55), (0.55, 0.5), (0.15, 0.62)):
        S((x, y, .13), (.16, .14, .035), 'lily', 0)
        S((x+.05, y-.03, .17), (.05, .05, .05), 'pink', 0)

def quay_desk():
    planks(0, 0, 2.0, 1.25, .06)
    for x in (-0.78, 0.78):
        for y in (-0.32, 0.32): L((x, y, .1), (x, y, .85), .055, .05, 'darkwood', 6)
    B((0, 0, .92), (1.85, .9, .1), 'wood')
    B((0, .38, 1.08), (1.85, .07, .28), 'darkwood')
    # open ledger: two cream pages, tide lines in teal
    B((-0.28, -0.05, 1.0), (.52, .6, .04), 'paper', (0, .06, .05))
    B((0.24, -0.05, 1.0), (.52, .6, .04), 'cream', (0, -.06, .05))
    for i in range(3):
        B((-0.28, -0.22+i*.16, 1.03), (.4, .035, .012), 'teal', (0, 0, .05))
        B((0.24, -0.22+i*.16, 1.03), (.36, .035, .012), 'reedgold', (0, 0, .05))
    bottle(-0.72, 0.18, .97, 0.55, 'glass')
    bottle(0.72, 0.22, .97, 0.42, 'glass2')
    C((0.62, -0.28, 1.03), .07, .055, .12, 'iron', 8)  # ink pot
    L((0.62, -0.28, 1.08), (0.82, -0.42, 1.22), .012, .004, 'cream', 4)  # quill
    # turtle-shell paperweight: domed shell, honest and slow
    S((-0.68, -0.3, 1.02), (.17, .14, .09), 'shell', 1)
    S((-0.68, -0.3, 1.1), (.1, .08, .05), 'shell2', 0)
    S((-0.5, -0.3, 1.0), (.05, .045, .045), 'fog', 0)
    lantern(0.0, 0.34, 1.32, .13)
    L((0, .38, 1.2), (0, .34, 1.48), .02, .015, 'darkwood', 5)

def kettle_landing_set():
    # the kettle moment: tea waiting at the landing, nobody in a hurry
    planks(0, 0, 2.1, 1.35, .06)
    C((0, 0.05, .28), .42, .36, .34, 'darkstone', 10)  # low hearth stone
    ring((0, 0.05, .46), .4, .04, 'stone', maj=12, mnr=4)
    for i in range(5):
        a = i*math.tau/5
        S((.22*math.cos(a), .05+.22*math.sin(a), .48), (.07, .06, .05), 'amber' if i % 2 else 'red', 0)
    # kettle: squat iron body, spout, handle, lid knob
    S((0, 0.05, .68), (.34, .3, .26), 'iron', 1)
    C((0, 0.05, .92), .16, .1, .12, 'iron', 9)
    S((0, 0.05, 1.02), (.06,)*3, 'wood', 0)
    L((-0.28, -0.05, .72), (-0.58, -0.22, .98), .07, .035, 'iron', 7)  # spout to camera-left
    ring((0.08, 0.05, .98), .24, .028, 'darkwood', rot=(0, math.pi/2, 0), maj=12, mnr=4)  # handle
    # steam curls, pale fog-green
    for x, z, r in ((-0.58, 1.14, .07), (-0.66, 1.34, .09), (-0.58, 1.56, .11)):
        S((x, -0.24, z), (r, r*.8, r), 'fog2', 1)
    # two cups + teapot-side cushion stools (baked, no stacking)
    for x in (-0.72, 0.72):
        C((x, -0.42, .2), .3, .34, .18, 'reedgold' if x < 0 else 'fog', 9)
        C((x, -0.42, .32), .11, .08, .12, 'cream', 8)
        C((x, -0.42, .39), .09, .09, .03, 'amber', 8)
    lantern(0.85, 0.42, .62, .15)
    L((0.85, .42, .1), (0.85, .42, .85), .035, .03, 'darkwood', 6)
    reeds(-0.95, 0.5, 4, .85)

def choir_stone():
    # Three Reflections: three mossy choir stones around a mirror pool, dusk lanterns low
    C((0, 0, .06), 1.05, .95, .12, 'water2', 14)
    C((0, 0, .13), .88, .82, .04, 'water', 14)
    for i, (x, y, h) in enumerate(((-0.72, 0.42, 1.65), (0.72, 0.42, 1.45), (0.0, 0.72, 1.9))):
        C((x, y, h/2), .34, .2, h, 'stone' if i % 2 else 'darkstone', 7, (rnd(-.05, .05), rnd(-.06, .06), 0))
        S((x, y-.18, h*.72), (.2, .1, .26), 'moss', 0)
        S((x+.12, y-.15, h*.38), (.14, .08, .18), 'marsh2', 0)
        # pale reflection hint in the pool, toward camera
        S((x*.55, -0.28, .16), (.16, .3, .025), 'fog2', 0)
        lantern(x*.82, y-0.55, .34, .11)
    for x, y in ((-0.45, -0.55), (0.5, -0.42), (0.05, -0.72)):
        S((x, y, .16), (.18, .15, .035), 'lily', 0)
    S((0.05, -0.72, .21), (.06, .06, .06), 'pink2', 0)
    reeds(-1.0, -0.15, 4, 1.0); reeds(1.0, -0.1, 4, .9)
    # quiet bell, moss-wrapped, hung low between stones -- hush, not silence imposed
    L((-0.72, .42, 1.5), (0.72, .42, 1.38), .025, .025, 'reedgold', 5)
    bell(0, .42, 1.42, .17, .34, 'brass')
    S((0, .42, 1.2), (.16, .14, .1), 'moss', 0)

def dew_basin():
    C((0, 0, .14), .62, .5, .28, 'darkstone', 10)
    C((0, 0, .42), .42, .52, .3, 'stone', 10)
    C((0, 0, .68), .78, .55, .28, 'stone', 12)
    ring((0, 0, .82), .76, .055, 'darkstone', maj=14, mnr=4)
    C((0, 0, .8), .68, .68, .06, 'water2', 14)
    for i in range(8):  # dew beads on the rim, fleck-bright
        a = i*math.tau/8
        S((.74*math.cos(a), .74*math.sin(a), .9), (.045,)*3, 'fleck', 0)
    for x, y in ((-0.35, -0.2), (0.3, 0.25), (0.42, -0.3)):
        S((x, y, .85), (.17, .14, .03), 'lily2', 0)
    S((0.42, -0.3, .92), (.07, .07, .07), 'pink', 0)
    # small reed arch over basin with hanging dew drops
    L((-0.7, .3, 0), (-0.55, .3, 1.55), .04, .03, 'reed2', 6)
    L((0.7, .3, 0), (0.55, .3, 1.55), .04, .03, 'reed2', 6)
    L((-0.55, .3, 1.55), (0, .3, 1.78), .03, .025, 'reed', 6)
    L((0, .3, 1.78), (0.55, .3, 1.55), .025, .03, 'reed', 6)
    for x in (-0.35, 0, 0.35):
        L((x, .3, 1.68-abs(x)*.3), (x, .3, 1.42-abs(x)*.2), .008, .008, 'cream', 4)
        S((x, .3, 1.36-abs(x)*.2), (.04, .035, .06), 'fleck', 0)
    reeds(-0.85, -0.4, 4, .8); reeds(0.85, -0.35, 4, .75)
    S((-0.55, -0.62, .08), (.18, .14, .09), 'moss', 0); S((0.6, -0.58, .07), (.15, .12, .08), 'marsh2', 0)

def cottage(cx, cy, s, wall, roofc):
    # stilt cottage, baked into the cluster; amber window = light on
    for dx in (-0.42, 0.42):
        for dy in (-0.32, 0.32):
            L((cx+dx*s, cy+dy*s, 0), (cx+dx*s, cy+dy*s, .85*s), .055*s, .05*s, 'darkwood', 6)
    B((cx, cy, .92*s), (1.15*s, .9*s, .12*s), 'wood')
    B((cx, cy, 1.42*s), (1.02*s, .8*s, .9*s), wall)
    C((cx, cy, 2.12*s), .88*s, .06*s, .62*s, roofc, 4, (0, 0, math.pi/4))
    B((cx-0.22*s, cy-0.42*s, 1.32*s), (.3*s, .05*s, .62*s), 'darkwood')  # door
    B((cx+0.26*s, cy-0.42*s, 1.52*s), (.3*s, .05*s, .3*s), 'amber')  # lit window
    B((cx+0.26*s, cy-0.45*s, 1.52*s), (.04*s, .03*s, .3*s), 'darkwood')
    S((cx-0.52*s, cy-0.45*s, 1.62*s), (.1*s, .09*s, .12*s), 'amber', 0)
    ring((cx-0.52*s, cy-0.45*s, 1.74*s), .06*s, .015*s, 'brass', maj=6, mnr=3)

def stilt_cottage_cluster():
    # Lilygate Row in miniature: three stilt cottages on one baked walkway (merge, no stacking)
    C((0, 0, .04), 1.9, 1.8, .08, 'water', 10)
    cottage(-1.05, 0.35, 1.0, 'cream', 'thatch')
    cottage(0.95, 0.5, 0.82, 'fog2', 'thatch2')
    cottage(0.05, -0.55, 0.68, 'paper', 'thatch')
    planks(0, 0.02, 2.6, .55, .78)
    for x in (-1.2, -0.4, 0.4, 1.2):
        L((x, .02, 0), (x, .02, .78), .045, .04, 'darkwood', 6)
    S((-0.45, -0.28, 1.25), (.12, .11, .14), 'amber', 0); S((0.55, -0.28, 1.18), (.11, .1, .13), 'amber', 0)
    L((-0.45, -.28, .8), (-0.45, -.28, 1.42), .03, .025, 'darkwood', 5)
    L((0.55, -.28, .8), (0.55, -.28, 1.35), .03, .025, 'darkwood', 5)
    reeds(-1.75, -0.5, 3, .9); reeds(1.75, -0.4, 3, .85); reeds(1.5, 0.85, 3, .8)
    for x, y in ((-1.45, -0.85), (1.35, -0.95), (-0.2, -1.25)):
        S((x, y, .1), (.2, .16, .035), 'lily', 0)
    S((-0.2, -1.25, .16), (.06, .06, .06), 'pink', 0)

def lantern_quay_post():
    planks(0, 0, 1.5, 1.05, .06)
    C((0, 0.18, .2), .3, .24, .22, 'darkstone', 8)
    L((0, .18, .15), (0, .18, 2.25), .065, .05, 'darkwood', 7)
    L((0, .18, 2.18), (0.62, .18, 2.34), .04, .032, 'darkwood', 6)
    L((0.62, .18, 2.34), (0.62, .18, 2.12), .012, .012, 'reedgold', 4)
    lantern(0.62, .18, 1.88, .2)
    # second smaller lantern low on the post, quay edge light
    L((0, .18, 1.25), (-0.42, .1, 1.32), .03, .025, 'darkwood', 5)
    lantern(-0.42, .1, 1.08, .13)
    ring((0, .18, .62), .13, .03, 'reedgold', maj=10, mnr=4)  # rope coil
    ring((0, .18, .5), .13, .03, 'reed', maj=10, mnr=4)
    reeds(0.68, -0.42, 5, .9); reeds(-0.7, 0.42, 4, .75)
    S((0.45, -0.45, .12), (.17, .14, .035), 'lily', 0)

def reedgate_arch():
    # Reedgate: bound reed-bundle pillars, woven arch, lanterns -- a road kept open
    for sx in (-1, 1):
        for dx, dy in ((0, 0), (.16, .1), (-.14, .12), (.05, -.16)):
            L((sx*1.05+dx, dy, 0), (sx*0.95+dx*.7, dy*.7, 2.05), .055, .04, 'reed' if dx else 'reed2', 6)
        for z in (0.55, 1.2, 1.85):
            ring((sx*(1.05-(z/2.05)*.1), 0, z), .24, .035, 'reedgold', maj=8, mnr=3)
        S((sx*1.2, -.35, .09), (.2, .15, .1), 'moss', 0)
        lantern(sx*0.78, -0.28, 1.55, .13)
    # arch: segmented reed curve
    pts = [(-0.95, 0, 2.05), (-0.6, 0, 2.42), (0, 0, 2.58), (0.6, 0, 2.42), (0.95, 0, 2.05)]
    for a, b in zip(pts, pts[1:]):
        L(a, b, .07, .07, 'reedgold', 7)
        L((a[0], .14, a[2]-.12), (b[0], .14, b[2]-.12), .045, .045, 'reed', 6)
    lantern(0, -0.05, 2.28, .16)
    for x in (-0.45, 0.45):  # hanging reed tassels
        L((x, 0, 2.48), (x, 0, 2.14), .02, .006, 'reedgold', 5)
        C((x, 0, 2.05), .045, .012, .2, 'thatch', 6)
    reeds(-1.45, 0.4, 4, .85); reeds(1.45, 0.4, 4, .85)

def lilygate_sign():
    L((0, 0, 0), (0.04, 0, 1.85), .06, .048, 'darkwood', 7)
    C((0, 0, .1), .34, .28, .2, 'darkstone', 8)
    # lily-pad crest on top, flower open
    S((0.04, 0, 1.98), (.42, .36, .07), 'lily', 1)
    S((0.2, -0.12, 2.06), (.13, .11, .09), 'pink', 1)
    S((0.2, -0.12, 2.13), (.06, .05, .05), 'amber2', 0)
    for z, sx, col in ((1.58, 1, 'palewood'), (1.24, -1, 'wood'), (0.92, 1, 'reedgold')):
        B((sx*0.44, 0, z), (0.88, .06, .22), col, (0, 0, sx*0.04))
        C((sx*0.92, 0, z), .11, .01, .2, col, 4, (0, sx*math.pi/2, 0))
        # painted lily dot on each board face
        S((sx*0.3, -.05, z), (.07, .03, .07), 'lily2', 0)
        S((sx*0.62, -.05, z), (.045, .03, .045), 'pink2', 0)
    lantern(-0.38, -0.22, 0.62, .12)
    L((0, 0, .78), (-0.38, -.22, .78), .025, .02, 'darkwood', 5)
    reeds(0.55, 0.35, 5, .85); reeds(-0.6, -0.35, 4, .7)
    S((0.42, -0.45, .08), (.18, .14, .08), 'moss', 0)

def ferry_bell_post():
    # turtle ferry landing bell: ring it, and someone slow and kind comes
    planks(0, -0.15, 1.7, 1.1, .06)
    for x in (-0.62, 0.62):
        L((x, .25, .1), (x, .25, 2.05), .065, .055, 'darkwood', 7)
        C((x, .25, .18), .2, .16, .2, 'darkstone', 8)
    L((-0.78, .25, 2.0), (0.78, .25, 2.0), .055, .055, 'wood', 6)
    B((0, .25, 2.22), (1.85, .62, .09), 'thatch', (0.2, 0, 0))
    bell(0, .18, 1.96, .34, .62, 'brass')
    L((0.3, .05, 1.45), (0.34, -.05, 0.72), .016, .016, 'reedgold', 4)  # pull rope
    S((0.34, -.05, .66), (.055, .05, .09), 'wood', 0)
    # turtle-shell motif stones at the foot of the dock
    for x in (-0.45, 0.45):
        S((x, -0.62, .14), (.24, .19, .13), 'shell', 1)
        S((x, -0.62, .24), (.14, .11, .07), 'shell2', 0)
    lantern(-0.62, -0.05, 1.55, .12)
    reeds(0.85, 0.45, 4, .8); reeds(-0.88, -0.5, 4, .7)

def waterline_marker():
    # the waterline disagreement, kept honestly: two remembered lines, both marked
    C((0, 0, .05), .8, .72, .1, 'water', 12)
    L((0, 0, 0), (0, 0, 2.0), .09, .07, 'darkwood', 8)
    C((0, 0, .16), .3, .24, .24, 'darkstone', 8)
    for i, z in enumerate((0.45, 0.8, 1.15, 1.5, 1.82)):
        ring((0, 0, z), .105, .028, 'cream' if i % 2 else 'reedgold', maj=8, mnr=3)
    # two amber marker pegs at different remembered heights, neither erased
    B((0.3, -0.06, 1.32), (.5, .07, .16), 'amber', (0, 0, .05))
    B((-0.3, -0.06, 1.02), (.5, .07, .16), 'amber2', (0, 0, -.05))
    S((0.52, -.1, 1.32), (.05, .04, .05), 'red', 0)
    S((-0.52, -.1, 1.02), (.05, .04, .05), 'teal', 0)
    # small flag at top, reed-gold
    poly([(0, 0, 2.02), (0.52, 0, 1.9), (0, 0, 1.76)], 'reedgold', thick=.03)
    S((0, 0, 2.06), (.06,)*3, 'brass', 0)
    reeds(0.62, 0.3, 5, .95); reeds(-0.65, -0.25, 4, .8)
    for x, y in ((-0.5, 0.45), (0.55, -0.5)):
        S((x, y, .12), (.18, .15, .035), 'lily', 0)
    lantern(0.42, -0.42, .42, .11)
    L((0.42, -.42, .08), (0.42, -.42, .58), .028, .024, 'darkwood', 5)

def chorling_lily_perch():
    # Lilychime's perch: open lily pads and a flower -- a home offered, never a cage
    C((0, 0, .05), 1.0, .9, .1, 'water', 14)
    for x, y, r, col in ((0, 0, .62, 'lily'), (-0.68, .32, .4, 'lily2'), (0.7, .28, .44, 'lily'),
                         (-0.55, -0.55, .36, 'lily2'), (0.62, -0.52, .38, 'lily')):
        S((x, y, .14), (r, r*.88, .055), col, 1 if r>0.5 else 0)
    # raised perch pad on a curving reed stem, open to the sky
    L((0, .1, .12), (0.08, .05, .95), .045, .035, 'reed2', 6)
    S((0.1, 0.02, 1.02), (.44, .38, .07), 'lily2', 1)
    S((0.1, 0.02, 1.1), (.3, .26, .05), 'lily', 1)
    # big open lily flower beside the perch
    for i in range(6):
        a = i*math.tau/6
        S((0.62+0.2*math.cos(a), -0.52+0.17*math.sin(a), .3), (.16, .1, .12), 'pink', 0)
    S((0.62, -0.52, .34), (.1, .09, .09), 'amber2', 0)
    for i in range(5):
        a = i*math.tau/5 + .4
        S((-0.55+0.14*math.cos(a), -0.55+0.12*math.sin(a), .26), (.11, .08, .09), 'pink2', 0)
    S((-0.55, -0.55, .3), (.07, .06, .06), 'amber', 0)
    # dewberries + glow motes: shared meal, song nearby
    for x, y, z in ((-0.25, -0.28, .24), (-0.12, -0.4, .22), (0.32, 0.42, .22)):
        S((x, y, z), (.055,)*3, 'teal', 0)
    for x, y, z in ((-0.4, -0.1, .85), (0.55, -0.15, 1.15), (0.15, -0.5, 1.45), (-0.2, 0.3, 1.3)):
        S((x, y, z), (.04,)*3, 'fleck', 0)
    reeds(-0.95, 0.55, 5, 1.0); reeds(0.98, 0.6, 4, .85)

PROPS = [('tide_letter_bottle', tide_letter_bottle, 'Tide-letter bottles in shallow water, one arrived and tipped open'),
         ('quay_desk', quay_desk, 'Quay desk with open tide ledger, bottles, ink and turtle-shell paperweight'),
         ('kettle_landing_set', kettle_landing_set, 'Kettle moment: steaming kettle, two cups and cushions at the landing'),
         ('choir_stone', choir_stone, 'Three Reflections choir stones around a mirror pool, moss quiet bell'),
         ('dew_basin', dew_basin, 'Dew-basin shrine with lily water and hanging dew drops'),
         ('stilt_cottage_cluster', stilt_cottage_cluster, 'Lilygate Row stilt cottages baked on one walkway, windows lit'),
         ('lantern_quay_post', lantern_quay_post, 'Lantern Quay post with two amber lanterns and rope coil'),
         ('reedgate_arch', reedgate_arch, 'Reedgate arch of bound reed bundles with lanterns'),
         ('lilygate_sign', lilygate_sign, 'Lilygate signpost with lily crest and painted boards'),
         ('ferry_bell_post', ferry_bell_post, 'Turtle ferry bell post with pull rope and shell stones'),
         ('waterline_marker', waterline_marker, 'Waterline marker keeping two remembered lines, neither erased'),
         ('chorling_lily_perch', chorling_lily_perch, 'Lilychime open lily perch with flowers and dewberries, never caged')]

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
kit, mat = 'willowmere_story', 'WillowmereStoryVertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_willowmere_story.py',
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
