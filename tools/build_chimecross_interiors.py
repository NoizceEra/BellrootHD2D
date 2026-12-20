"""Chimecross interiors kit. Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_chimecross_interiors.py -- [--sheet /abs/sheet.png]
Writes art/models/chimecross_interiors/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE vertex-colour material.
Lore: Chapter I Chimecross inn + Wren's house interiors; cozy storybook, every
chapter ends on a light (hearth, lanterns, lit windows). Chorling cushion nest
is an open home offered, NEVER a cage. Route-map scroll and picture-book pages
carry no readable text. No open mystery is answered visually.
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
# Chimecross interior anchors: warm wood, cream plaster, hearth amber, quilt teal/red, rain blue-grey
PAL = dict(wood='7a5230', darkwood='4e3420', palewood='b08a5c', plank='96683e',
           cream='f2e6cc', paper='faf3de', plaster='e8d8b8', amber='f2a83c', amber2='ffd27a',
           flame='f2782c', flame2='ffc84c', ember='d84c28', red='b84a3e', red2='d4705c',
           teal='3e7a72', teal2='5c9a8c', sage='7a9a62', herb='4e7a42', herb2='6e9a52',
           lavender='8a72b0', stone='8a7f72', darkstone='5e554c', iron='3e4248', brass='c09a4e',
           clay='b47a58', rain='7a94a8', rain2='a8c0cc', glass='9ab8c4', night='4e6a80',
           pink='e8a8b8', gold='d8b45c', white='f8f4ea', soot='2e2a28')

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

def lantern(cx, cy, cz, r=0.14):
    S((cx, cy, cz), (r, r*0.92, r*1.18), 'amber', 1)
    ring((cx, cy, cz+r*1.12), r*0.62, .016, 'brass', maj=6, mnr=3)
    ring((cx, cy, cz-r*1.12), r*0.62, .016, 'brass', maj=6, mnr=3)
    S((cx, cy, cz), (r*0.45, r*0.4, r*0.55), 'amber2', 0)

def lantern_small(cx, cy, cz, r=0.16):
    S((cx, cy, cz), (r, r*0.92, r*1.18), 'amber', 0)
    ring((cx, cy, cz+r*1.12), r*0.62, .016, 'brass', maj=6, mnr=3)
    S((cx, cy, cz), (r*0.45, r*0.4, r*0.55), 'amber2', 0)

def candle(cx, cy, base, h=0.22):
    C((cx, cy, base+h/2), .035, .03, h, 'cream', 7)
    C((cx, cy, base+h+0.045), .028, .004, .09, 'flame2', 6)
    C((cx, cy, base+0.012), .07, .055, .025, 'brass', 8)

def mug(cx, cy, base, col='teal'):
    C((cx, cy, base+0.055), .055, .048, .11, col, 8)
    C((cx, cy, base+0.105), .046, .046, .015, 'amber', 8)
    ring((cx+0.065, cy, base+0.055), .035, .011, col, rot=(0, math.pi/2, 0), maj=7, mnr=3)

def jar(cx, cy, base, h, col):
    r = 0.34*h
    C((cx, cy, base+h*0.42), r, r*0.9, h*0.84, col, 6)
    C((cx, cy, base+h*0.92), r*0.72, r*0.6, h*0.16, 'darkwood', 6)

def book(cx, cy, cz, w, d, t, col, yaw=0.0):
    B((cx, cy, cz), (w, d, t), col, (0, 0, yaw))
    B((cx+0.012, cy, cz), (w-0.03, d-0.025, t*0.72), 'paper', (0, 0, yaw))

def cushion(cx, cy, cz, sx, sy, sz, col, yaw=0.0):
    o = S((cx, cy, cz), (sx, sy, sz), col, 1)
    if yaw: o.rotation_euler = (0, 0, yaw)
    S((cx, cy, cz+sz*0.82), (.035, .035, .02), 'gold', 0)

# ---------------- Chimecross interiors kit ----------------
def inn_hearth_fireplace():
    B((0, 0.1, 0.05), (2.3, 1.0, 0.1), 'darkstone')            # hearth slab
    B((0, 0.38, 1.05), (2.1, 0.42, 2.1), 'stone')               # chimney breast
    B((0, 0.34, 2.18), (1.5, 0.4, 0.22), 'darkstone')
    for sx in (-1, 1):                                          # stone pillars
        B((sx*0.82, 0.02, 0.72), (0.46, 0.62, 1.44), 'stone')
        for i, z in enumerate((0.3, 0.72, 1.14)):
            B((sx*0.82, -0.31, z), (0.38, 0.04, 0.3), 'darkstone' if i % 2 else 'plaster')
    B((0, 0.02, 1.5), (2.14, 0.66, 0.24), 'stone')             # lintel
    B((0, -0.06, 1.68), (2.34, 0.8, 0.1), 'darkwood')          # mantel shelf
    B((0, 0.16, 0.72), (1.18, 0.4, 1.3), 'soot')               # firebox
    B((0, 0.3, 0.72), (1.0, 0.06, 1.14), 'ember')               # glowing back
    for a, b in (((-0.42, -0.12, 0.2), (0.34, 0.08, 0.26)), ((0.4, -0.14, 0.22), (-0.3, 0.1, 0.32)),
                 ((-0.3, -0.02, 0.36), (0.36, -0.06, 0.4))):    # logs
        L(a, b, .075, .065, 'darkwood', 7)
    for x, h, col in ((-0.3, 0.62, 'flame'), (0.0, 0.88, 'flame2'), (0.3, 0.58, 'flame'),
                      (-0.13, 0.5, 'amber'), (0.16, 0.46, 'amber2')):
        C((x, -0.02, 0.3+h/2), 0.16, 0.015, h, col, 7)
    for x in (-0.45, -0.18, 0.12, 0.44):
        S((x, -0.18, 0.16), (.07, .06, .05), 'ember', 0)
    candle(-0.88, -0.1, 1.73, 0.26); candle(0.88, -0.1, 1.73, 0.2)
    B((0, 0.16, 1.98), (0.62, 0.05, 0.46), 'darkwood')          # mantel picture
    B((0, 0.13, 1.98), (0.5, 0.03, 0.35), 'rain2')
    S((-0.1, 0.1, 2.06), (.09, .02, .09), 'amber2', 0)          # painted sun, a light
    S((0.12, 0.1, 1.9), (.2, .02, .08), 'sage', 0)
    for i in range(7):                                          # garland
        x = -0.9 + i*0.3
        S((x, -0.42, 1.6-0.07*math.sin(i*math.pi/6)), (.07, .05, .06), 'herb' if i % 2 else 'red2', 0)
    # log basket beside hearth
    C((1.32, -0.18, 0.24), 0.34, 0.42, 0.48, 'clay', 9)
    for dx, dz in ((-0.14, 0.62), (0.1, 0.7), (0.0, 0.55)):
        L((1.32+dx, -0.18, 0.4), (1.32+dx*1.6, -0.24, dz+0.28), .06, .05, 'wood', 6)

def inn_long_table_benches():
    for i, y in enumerate((-0.34, 0.0, 0.34)):
        B((0, y, 0.78), (3.1, 0.32, 0.09), 'plank' if i % 2 else 'wood')
    B((0, 0, 0.845), (2.5, 0.34, 0.025), 'red')                 # runner
    B((0, 0, 0.855), (2.5, 0.1, 0.012), 'gold')
    for x in (-1.35, 1.35):
        for y in (-0.36, 0.36):
            B((x, y, 0.37), (0.13, 0.13, 0.74), 'darkwood')
        B((x, 0, 0.18), (0.1, 0.85, 0.09), 'darkwood')
    for sy in (-1, 1):                                          # benches
        B((0, sy*0.86, 0.46), (2.7, 0.34, 0.08), 'palewood')
        for x in (-1.15, 0, 1.15):
            B((x, sy*0.86, 0.21), (0.11, 0.28, 0.42), 'darkwood')
        cushion(-0.8, sy*0.86, 0.54, .34, .16, .06, 'teal' if sy < 0 else 'red2')
        cushion(0.75, sy*0.86, 0.54, .34, .16, .06, 'gold' if sy < 0 else 'teal2')
    lantern(0, 0, 1.06, 0.15)
    L((0, 0, 0.86), (0, 0, 0.92), .03, .025, 'darkwood', 6)
    for x, col in ((-1.15, 'teal'), (-0.55, 'red2'), (0.55, 'sage'), (1.15, 'clay')):
        mug(x, -0.3 if x < 0 else 0.3, 0.83, col)
        C((x+0.22, 0.28 if x < 0 else -0.28, 0.85), .13, .1, .04, 'cream', 9)   # plate
        S((x+0.22, 0.28 if x < 0 else -0.28, 0.89), (.09, .08, .045), 'gold', 0)
    for x in (-0.82, 0.82):                                     # bread loaves
        S((x, 0, 0.9), (.2, .11, .09), 'clay', 1)
        for dx in (-0.08, 0.0, 0.08):
            B((x+dx, 0, 0.975), (.025, .1, .02), 'cream', (0, 0, 0.5))
    jar(-1.45, 0.28, 0.83, 0.34, 'teal2'); jar(1.45, -0.28, 0.83, 0.3, 'red')

def inn_counter_shelves():
    B((0, -0.28, 0.52), (2.7, 0.62, 1.04), 'wood')              # counter body
    for i in range(4):
        B((-1.0+i*0.67, -0.6, 0.55), (0.52, 0.04, 0.78), 'darkwood' if i % 2 else 'plank')
    B((0, -0.28, 1.09), (2.9, 0.78, 0.09), 'palewood')          # counter top
    B((0, 0.42, 0.06), (2.7, 0.3, 0.12), 'darkwood')
    for x in (-1.28, 1.28):
        B((x, 0.42, 1.18), (0.1, 0.34, 2.36), 'darkwood')       # shelf uprights
    B((0, 0.56, 1.55), (2.66, 0.05, 2.3), 'plaster')            # back panel
    jar_cols = ['teal', 'clay', 'sage', 'red2', 'gold', 'teal2']
    for si, z in enumerate((1.42, 1.86, 2.3)):
        B((0, 0.42, z), (2.66, 0.36, 0.07), 'wood')
        for i in range(6):
            x = -1.05 + i*0.42
            if (i + si) % 3 == 2:
                book(x, 0.42, z+0.16, 0.2, 0.26, 0.3, jar_cols[(i+si) % 6])
            else:
                jar(x, 0.42, z+0.035, 0.3, jar_cols[(i+2*si) % 6])
    B((0, 0.42, 2.52), (2.8, 0.42, 0.09), 'darkwood')
    # counter dressing: service bell, open ledger (blank lines), candle, mugs
    C((-0.95, -0.3, 1.18), .11, .05, .1, 'brass', 9)
    S((-0.95, -0.3, 1.26), (.035,)*3, 'darkwood', 0)
    B((-0.2, -0.3, 1.16), (.56, .42, .035), 'paper', (0, .05, .08))
    B((0.34, -0.3, 1.16), (.56, .42, .035), 'cream', (0, -.05, .08))
    candle(0.95, -0.42, 1.14, 0.2)
    mug(1.2, -0.12, 1.14, 'teal'); mug(-1.25, -0.45, 1.14, 'red2')
    lantern(-1.28, -0.05, 2.18, 0.12); lantern(1.28, -0.05, 2.18, 0.12)

def inn_bed_quilt():
    B((0, 0, 0.03), (3.0, 1.9, 0.05), 'teal')                   # rug
    B((0, 0, 0.045), (2.7, 1.6, 0.02), 'red')
    for x, h in ((-1.25, 1.32), (1.25, 0.92)):                  # head / foot boards
        B((x, 0, h/2), (0.1, 1.44, h), 'darkwood')
        for y in (-0.68, 0.68):
            L((x, y, 0), (x, y, h+0.14), .055, .045, 'wood', 7)
            S((x, y, h+0.2), (.075,)*3, 'brass', 0)
    B((0, 0, 0.34), (2.5, 1.4, 0.22), 'wood')                   # frame
    B((0, 0, 0.56), (2.42, 1.34, 0.24), 'cream')                # mattress
    quilt = ['teal', 'red2', 'gold', 'sage', 'pink', 'teal2']
    for i in range(4):                                          # patchwork top
        for j in range(3):
            B((-0.28+i*0.52, -0.44+j*0.44, 0.7), (0.5, 0.42, 0.05), quilt[(i+2*j) % 6])
    for i in range(4):                                          # quilt drape, camera side
        B((-0.28+i*0.52, -0.69, 0.5), (0.5, 0.04, 0.42), quilt[(i+1) % 6])
    cushion(-0.88, -0.34, 0.76, .34, .26, .13, 'white')
    cushion(-0.88, 0.34, 0.76, .34, .26, .13, 'cream')
    B((1.02, 0, 0.74), (0.42, 1.3, 0.09), 'red')                # folded blanket
    B((1.02, 0, 0.8), (0.42, 0.3, 0.03), 'gold')
    for y in (-0.95, -0.72):                                    # slippers
        S((0.55, y, 0.09), (.17, .08, .06), 'pink', 0)
        S((0.42, y, 0.13), (.07, .07, .07), 'red2', 0)
    lantern(-1.25, -0.95, 0.42, 0.13)                           # bedside light on floor
    L((-1.25, -0.95, 0.05), (-1.25, -0.95, 0.3), .03, .025, 'darkwood', 6)

def wren_desk_drawer():
    B((0, 0, 0.8), (2.0, 0.95, 0.09), 'wood')                   # desktop
    for x in (-0.88, 0.88):
        B((x, 0, 0.38), (0.12, 0.85, 0.76), 'darkwood')
    B((0, 0.4, 0.42), (1.7, 0.07, 0.72), 'plank')               # back panel
    B((-0.45, -0.44, 0.62), (0.78, 0.05, 0.26), 'darkwood')     # closed drawer front
    S((-0.45, -0.49, 0.62), (.04,)*3, 'brass', 0)
    # open drawer pulled toward camera (+x side): box, front, knob
    B((0.45, -0.62, 0.5), (0.78, 0.62, 0.04), 'palewood')       # drawer bottom
    for x in (0.09, 0.81):
        B((x, -0.62, 0.6), (0.04, 0.62, 0.22), 'palewood')
    B((0.45, -0.95, 0.62), (0.82, 0.06, 0.3), 'darkwood')       # drawer front
    S((0.45, -1.0, 0.62), (.045,)*3, 'brass', 0)
    B((0.45, -0.35, 0.6), (0.74, 0.04, 0.2), 'palewood')
    # route-map scroll inside: rolled scroll + unrolled sheet, route line only, NO text
    L((0.18, -0.78, 0.65), (0.72, -0.78, 0.65), .055, .055, 'paper', 8)
    ring((0.45, -0.78, 0.65), .058, .014, 'red', rot=(0, math.pi/2, 0), maj=8, mnr=3)
    B((0.45, -0.52, 0.545), (0.62, 0.34, 0.018), 'cream')
    pts = [(0.2, -0.62), (0.34, -0.5), (0.46, -0.58), (0.6, -0.44)]
    for a, b in zip(pts, pts[1:]):
        L((a[0], a[1], 0.56), (b[0], b[1], 0.56), .012, .012, 'teal', 4)
    for x, y in pts:
        S((x, y, 0.565), (.025, .025, .012), 'red', 0)
    # desktop: books, ink + quill, lantern, mug, spectacles-ish rings
    book(-0.72, 0.18, 0.89, 0.42, 0.55, 0.09, 'teal', 0.12)
    book(-0.7, 0.16, 0.97, 0.36, 0.48, 0.08, 'red', -0.06)
    B((0.05, -0.05, 0.865), (0.6, 0.44, 0.02), 'paper', (0, 0, -0.08))
    C((0.52, 0.22, 0.9), .06, .048, .11, 'iron', 8)
    L((0.52, 0.22, 0.94), (0.78, 0.02, 1.1), .011, .004, 'white', 4)
    lantern(0.82, 0.3, 1.06, 0.13)
    mug(-0.25, -0.32, 0.85, 'sage')
    ring((-0.05, 0.3, 0.87), .055, .01, 'brass', maj=8, mnr=3)
    ring((0.09, 0.3, 0.87), .055, .01, 'brass', maj=8, mnr=3)
    # stool tucked at side
    C((-1.3, -0.25, 0.5), .3, .27, .09, 'palewood', 10)
    for dx, dy in ((-0.2, -0.2), (0.2, -0.2), (-0.2, 0.2), (0.2, 0.2)):
        L((-1.3+dx, -0.25+dy, 0), (-1.3+dx*0.85, -0.25+dy*0.85, 0.48), .035, .03, 'darkwood', 6)
    cushion(-1.3, -0.25, 0.58, .27, .27, .07, 'red2')

def inn_mailbox_cubby_wall():
    B((0, 0.16, 1.12), (2.5, 0.1, 2.24), 'plaster')             # back wall panel
    for x in (-1.22, 1.22):
        B((x, 0, 1.12), (0.1, 0.44, 2.24), 'darkwood')
    B((0, 0, 2.3), (2.62, 0.5, 0.12), 'darkwood')               # crown
    B((0, -0.05, 0.42), (2.62, 0.62, 0.09), 'palewood')         # ledge
    B((0, 0.02, 0.2), (2.5, 0.44, 0.4), 'wood')                 # base cabinet
    for i in range(5):                                          # vertical dividers
        B((-1.14+i*0.57, 0.02, 1.42), (0.05, 0.36, 1.66), 'wood')
    for z in (0.62, 1.16, 1.7, 2.24):                           # shelves
        B((0, 0.02, z), (2.38, 0.36, 0.05), 'wood')
    cols = ['paper', 'cream', 'pink', 'rain2', 'gold']
    for i in range(4):
        for j in range(3):
            x = -0.855 + i*0.57; z = 0.89 + j*0.54
            B((x, -0.17, z-0.2), (0.3, 0.02, 0.09), 'brass')    # blank label plate
            k = (i + 2*j) % 4
            if k == 0:                                          # envelopes
                for e in range(3):
                    B((x-0.1+e*0.1, -0.08, z), (0.2, 0.025, 0.3), cols[(i+e) % 5], (0, 0, rnd(-0.08, 0.08)))
            elif k == 1:                                          # scrolls
                for e in range(2):
                    L((x-0.12, -0.12, z-0.08+e*0.16), (x+0.14, -0.12, z-0.08+e*0.16), .045, .045, 'paper', 7)
                    ring((x, -0.12, z-0.08+e*0.16), .047, .011, 'red', rot=(0, math.pi/2, 0), maj=7, mnr=3)
            elif k == 2:                                          # parcel
                B((x, -0.02, z), (0.34, 0.26, 0.3), 'clay')
                B((x, -0.16, z), (0.36, 0.02, 0.06), 'darkwood')
                B((x, -0.16, z), (0.06, 0.02, 0.32), 'darkwood')
            else:                                                 # waiting empty, one letter
                B((x+0.05, -0.1, z-0.05), (0.24, 0.025, 0.2), 'cream', (0.15, 0, 0.1))
    for i in range(4):                                          # key hooks under ledge
        x = -0.85 + i*0.57
        ring((x, -0.3, 0.3), .05, .012, 'brass', rot=(math.pi/2, 0, 0), maj=7, mnr=3)
        L((x, -0.32, 0.26), (x, -0.32, 0.12), .014, .014, 'brass', 4)
        B((x+0.03, -0.32, 0.13), (0.05, 0.015, 0.035), 'brass')
    lantern(1.45, -0.2, 0.62, 0.13)
    L((1.45, -0.2, 0.05), (1.45, -0.2, 0.46), .03, .025, 'darkwood', 6)

def kettle_stove():
    for dx, dy in ((-0.34, -0.3), (0.34, -0.3), (-0.34, 0.3), (0.34, 0.3)):
        L((dx, dy, 0), (dx*0.9, dy*0.9, 0.34), .045, .038, 'iron', 6)
    C((0, 0, 0.78), 0.52, 0.46, 0.88, 'iron', 12)               # stove body
    ring((0, 0, 1.24), 0.47, 0.045, 'darkstone', maj=14, mnr=4)
    C((0, 0, 1.27), 0.44, 0.44, 0.05, 'soot', 12)               # hot plate
    for r in (0.3, 0.18):
        ring((0, 0, 1.31), r, 0.022, 'ember', maj=12, mnr=3)
    C((0, -0.5, 0.8), 0.3, 0.3, 0.07, 'darkstone', 12, (math.pi/2, 0, 0))  # door
    C((0, -0.545, 0.8), 0.21, 0.21, 0.03, 'soot', 10, (math.pi/2, 0, 0))
    for dx in (-0.1, 0, 0.1):                                   # fire slits, a light
        B((dx, -0.565, 0.8), (0.045, 0.02, 0.26), 'amber')
    S((0.36, -0.5, 0.8), (.045,)*3, 'brass', 0)
    L((0, 0.38, 1.2), (0, 0.52, 2.3), .11, .1, 'iron', 9)       # chimney pipe
    ring((0, 0.47, 1.85), .115, .025, 'darkstone', rot=(0.12, 0, 0), maj=10, mnr=3)
    # kettle on top
    S((-0.05, -0.05, 1.52), (.32, .29, .24), 'clay', 1)
    C((-0.05, -0.05, 1.74), .15, .09, .11, 'clay', 9)
    S((-0.05, -0.05, 1.84), (.055,)*3, 'darkwood', 0)
    L((-0.32, -0.12, 1.56), (-0.6, -0.3, 1.82), .065, .032, 'clay', 7)   # spout
    ring((0.04, -0.05, 1.82), .22, .026, 'darkwood', rot=(0, math.pi/2, 0), maj=12, mnr=4)
    for x, z, r in ((-0.62, 1.98, .06), (-0.7, 2.16, .08), (-0.62, 2.36, .1)):
        S((x, -0.32, z), (r, r*0.8, r), 'rain2', 1)             # steam
    mug(0.42, -0.34, 1.3, 'teal')
    # wood pile + ash bucket
    for i, (x, z) in enumerate(((0.78, 0.12), (0.95, 0.12), (0.86, 0.3))):
        L((x, -0.42, z), (x, 0.05, z), .085, .075, 'wood' if i % 2 else 'darkwood', 7)
        C((x, -0.44, z), .07, .07, 0.03, 'palewood', 8, (math.pi/2, 0, 0))
    C((-0.82, -0.35, 0.2), 0.24, 0.3, 0.4, 'iron', 9)
    ring((-0.82, -0.35, 0.48), 0.26, 0.02, 'brass', rot=(0, math.pi/2, 0), maj=10, mnr=3)

def hanging_herb_rack():
    for x in (-1.0, 1.0):
        L((x, 0.18, 0), (x, 0.18, 2.05), .055, .045, 'darkwood', 7)
        B((x, 0.18, 0.05), (0.34, 0.6, 0.1), 'darkwood')        # feet
    L((-1.12, 0.18, 2.0), (1.12, 0.18, 2.0), .045, .045, 'wood', 7)
    L((-1.0, 0.18, 1.28), (1.0, 0.18, 1.28), .035, .035, 'wood', 6)
    bundles = [(-0.82, 'herb'), (-0.5, 'lavender'), (-0.18, 'herb2'), (0.14, 'gold'),
               (0.46, 'herb'), (0.78, 'pink')]
    for x, col in bundles:
        L((x, 0.18, 2.0), (x, 0.1, 1.78), .01, .01, 'cream', 4)
        C((x, 0.08, 1.52), 0.03, 0.15, 0.52, col, 6)            # inverted bundle
        C((x, 0.08, 1.34), 0.13, 0.02, 0.24, 'herb2' if col != 'herb2' else 'herb', 6)
        ring((x, 0.1, 1.76), .05, .016, 'red', maj=7, mnr=3)
        S((x-0.09, 0.0, 1.42), (.05, .04, .09), col, 0)
    for x in (-0.66, -0.02, 0.62):                              # garlic braids, lower bar
        L((x, 0.18, 1.28), (x, 0.12, 1.14), .009, .009, 'cream', 4)
        for i in range(3):
            S((x + (0.045 if i % 2 else -0.045), 0.1, 1.06-i*0.15), (.055, .05, .065), 'white', 0)
    B((0, -0.05, 0.42), (2.1, 0.55, 0.08), 'palewood')          # low shelf
    for x in (-0.9, 0.9):
        B((x, -0.05, 0.2), (0.09, 0.45, 0.4), 'darkwood')
    jar(-0.72, -0.08, 0.46, 0.42, 'sage'); jar(-0.38, -0.02, 0.46, 0.34, 'clay')
    jar(0.55, -0.05, 0.46, 0.38, 'teal2')
    C((0.05, -0.12, 0.6), 0.26, 0.32, 0.28, 'clay', 9)          # basket
    for dx, col in ((-0.12, 'herb'), (0.02, 'lavender'), (0.14, 'gold')):
        S((0.05+dx, -0.12, 0.78), (.11, .09, .08), col, 0)
    candle(0.92, -0.18, 0.46, 0.24)

def picture_book_stand():
    C((0, 0.05, 0.07), 0.52, 0.44, 0.14, 'darkwood', 10)        # base
    L((0, 0.12, 0.1), (0, 0.02, 1.02), .07, .055, 'wood', 8)    # column
    ring((0, 0.06, 0.55), .11, .03, 'brass', maj=9, mnr=3)
    tilt = 0.62  # page normal faces camera/up                                                # lectern slope toward camera
    B((0, -0.02, 1.18), (1.15, 0.78, 0.06), 'darkwood', (tilt, 0, 0))
    B((0, -0.34, 0.94), (1.15, 0.09, 0.09), 'wood')             # lip
    # open picture book: teal cover, BLANK cream pages (no text, no pictures)
    B((0, -0.045, 1.22), (1.02, 0.68, 0.035), 'teal', (tilt, 0, 0))
    B((-0.25, -0.065, 1.235), (0.47, 0.6, 0.03), 'paper', (tilt, 0.05, 0))
    B((0.25, -0.065, 1.235), (0.47, 0.6, 0.03), 'cream', (tilt, -0.05, 0))
    B((0, -0.075, 1.24), (0.035, 0.6, 0.035), 'plaster', (tilt, 0, 0))  # spine shadow
    # side stack of picture books + candle lantern
    book(-0.85, -0.3, 0.06, 0.5, 0.62, 0.1, 'red', 0.15)
    book(-0.83, -0.3, 0.16, 0.44, 0.55, 0.09, 'gold', -0.08)
    book(-0.85, -0.3, 0.25, 0.38, 0.48, 0.08, 'teal2', 0.2)
    lantern(0.85, -0.32, 0.34, 0.14)
    L((0.85, -0.32, 0.03), (0.85, -0.32, 0.2), .03, .025, 'darkwood', 6)
    cushion(0.15, -0.85, 0.14, .42, .34, .13, 'red2')           # floor cushion for readers
    cushion(-0.45, -0.8, 0.12, .34, .28, .11, 'teal')

def chorling_cushion_nest():
    # open cushion nest: a home offered, never a cage -- no bars, no lid, sky open
    C((0, 0, 0.05), 1.0, 0.92, 0.1, 'teal', 14)                 # round rug
    C((0, 0, 0.09), 0.84, 0.8, 0.04, 'gold', 14)
    cushion(0, 0.05, 0.3, .78, .7, .26, 'red2')
    ring((0, 0.05, 0.48), 0.58, 0.13, 'clay', maj=16, mnr=5)    # woven nest rim
    for i in range(10):                                         # rim tufts
        a = i*math.tau/10
        S((0.58*math.cos(a), 0.05+0.58*math.sin(a), 0.56), (.11, .1, .09),
          'gold' if i % 2 else 'sage', 0)
    cushion(0, 0.08, 0.5, .46, .42, .16, 'teal2')               # inner cushion
    cushion(-0.18, 0.32, 0.62, .3, .2, .18, 'red2', 0.4)       # back pillow
    B((0.42, -0.42, 0.42), (0.5, 0.4, 0.07), 'pink', (0.25, 0, 0.3))   # draped blanket
    B((0.42, -0.58, 0.26), (0.5, 0.05, 0.34), 'pink', (0, 0, 0.3))
    # dewberry bowl + shared snack, glow motes, tiny lantern: song nearby
    C((-0.85, -0.55, 0.12), 0.2, 0.14, 0.14, 'teal', 9)
    for dx, dy in ((-0.08, 0), (0.06, -0.05), (0.0, 0.08), (0.1, 0.05)):
        S((-0.85+dx, -0.55+dy, 0.22), (.05,)*3, 'lavender', 0)
    lantern(0.92, -0.5, 0.3, 0.12)
    L((0.92, -0.5, 0.03), (0.92, -0.5, 0.18), .026, .022, 'darkwood', 6)
    for x, y, z in ((-0.5, -0.3, 0.95), (0.45, -0.15, 1.15), (0.05, -0.55, 1.35), (-0.25, 0.35, 1.25)):
        S((x, y, z), (.04,)*3, 'amber2', 0)
    poly([(-0.62, 0.45, 0.62), (-0.38, 0.5, 0.78), (-0.55, 0.42, 0.5)], 'white', thick=0.02)  # shed feather

def inn_lantern_chandelier():
    # pivot at lowest lantern base; coordinator hangs it by raising placement z
    ring((0, 0, 0.78), 0.92, 0.07, 'darkwood', maj=16, mnr=4)   # wagon wheel
    for i in range(6):
        a = i*math.tau/6
        x, y = 0.92*math.cos(a), 0.92*math.sin(a)
        L((0, 0, 0.78), (x, y, 0.78), .032, .032, 'wood', 5)    # spokes
        L((x, y, 0.78), (x, y, 0.62), .014, .014, 'brass', 4)
        lantern_small(x, y, 0.42, 0.16)                               # lantern bottom ~0.21
        C((x, y, 0.16), 0.02, 0.09, 0.14, 'gold', 7)            # drop finial to ~0.09
    lantern_small(0, 0, 0.34, 0.19)                                   # centre lantern, lowest light
    C((0, 0, 0.08), 0.02, 0.1, 0.16, 'brass', 7)                # finial touches ~0
    L((0, 0, 0.55), (0, 0, 1.5), .04, .035, 'darkwood', 7)      # stem
    for i in range(3):                                          # chains to hook
        a = i*math.tau/3 + 0.5
        L((0.85*math.cos(a), 0.85*math.sin(a), 0.82), (0, 0, 1.72), .016, .016, 'iron', 4)
    for z in (1.62, 1.82, 2.02, 2.22):                          # chain links
        ring((0, 0, z), .075, .02, 'iron', rot=(0, math.pi/2 if z > 1.9 else 0, 0), maj=6, mnr=3)
    ring((0, 0, 2.42), .11, .028, 'brass', rot=(math.pi/2, 0, 0), maj=9, mnr=3)  # ceiling hook ring
    for i in range(6):                                          # hanging beads
        a = i*math.tau/6 + 0.26
        x, y = 0.92*math.cos(a), 0.92*math.sin(a)
        L((x, y, 0.74), (x, y, 0.6), .007, .007, 'cream', 3)
        S((x, y, 0.56), (.035, .035, .05), 'amber2' if i % 2 else 'rain2', 0)

def rain_window_seat():
    B((0, 0.34, 1.5), (2.3, 0.12, 2.5), 'plaster')               # wall panel
    B((0, 0.26, 1.78), (1.7, 0.06, 1.78), 'glass')              # rainy glass
    S((-0.45, 0.2, 1.35), (.55, .03, .3), 'night', 1)           # far hill silhouette on glass
    S((0.5, 0.2, 1.28), (.5, .03, .24), 'rain', 1)
    S((0.42, 0.19, 2.28), (.17, .03, .17), 'amber2', 1)         # low sun through rain: a light
    for x in (-0.88, 0.88):
        B((x, 0.22, 1.78), (0.12, 0.14, 1.95), 'darkwood')      # frame sides
    B((0, 0.22, 2.72), (1.9, 0.14, 0.14), 'darkwood')
    B((0, 0.22, 0.86), (1.9, 0.14, 0.12), 'darkwood')
    B((0, 0.2, 1.78), (0.07, 0.1, 1.8), 'wood')                 # muntins
    B((0, 0.2, 1.78), (1.7, 0.1, 0.07), 'wood')
    B((0, 0.08, 0.8), (2.05, 0.42, 0.09), 'palewood')           # sill
    for i in range(16):                                         # rain droplets + streaks
        x = rnd(-0.78, 0.78); z = rnd(1.0, 2.55)
        S((x, 0.17, z), (.028, .016, .04), 'rain2', 0)
        if i % 3 == 0:
            B((x, 0.175, z-0.14), (0.018, 0.012, 0.22), 'rain2')
    for sx in (-1, 1):                                          # curtains
        for i in range(3):
            B((sx*(1.02-i*0.07), 0.14, 1.85), (0.13, 0.09, 1.85-i*0.12), 'red' if i % 2 else 'red2',
              (0, sx*0.06, 0))
        ring((sx*0.94, 0.1, 1.25), .09, .022, 'gold', rot=(math.pi/2, 0, 0), maj=8, mnr=3)
    L((-1.18, 0.16, 2.82), (1.18, 0.16, 2.82), .035, .035, 'brass', 7)  # curtain rod
    # window seat bench with cushion, pillows, book, mug
    B((0, -0.18, 0.25), (2.1, 0.72, 0.5), 'wood')
    for i in range(3):
        B((-0.68+i*0.68, -0.56, 0.3), (0.54, 0.04, 0.36), 'darkwood' if i % 2 else 'plank')
    cushion(0, -0.18, 0.62, 1.0, .34, .13, 'teal')
    cushion(-0.72, 0.02, 0.82, .3, .16, .3, 'gold', 0.2)
    cushion(0.72, 0.02, 0.82, .3, .16, .3, 'red2', -0.2)
    book(-0.15, -0.32, 0.76, 0.42, 0.55, 0.08, 'teal2', 0.35)
    mug(0.38, -0.38, 0.72, 'clay')
    C((-0.78, 0.02, 0.94), 0.13, 0.1, 0.18, 'clay', 8)          # plant on sill
    for dx, dz in ((-0.08, 1.14), (0.0, 1.24), (0.09, 1.12)):
        S((-0.78+dx, 0.02, dz), (.09, .08, .11), 'herb2', 0)
    candle(0.82, 0.0, 0.85, 0.2)

PROPS = [('inn_hearth_fireplace', inn_hearth_fireplace, 'Inn hearth fireplace with fire, mantel candles and log basket'),
         ('inn_long_table_benches', inn_long_table_benches, 'Inn long table with benches, runner, mugs, bread and lantern'),
         ('inn_counter_shelves', inn_counter_shelves, 'Inn counter with stocked shelves, service bell and ledger'),
         ('inn_bed_quilt', inn_bed_quilt, 'Inn bed with patchwork quilt, pillows, rug and slippers'),
         ('wren_desk_drawer', wren_desk_drawer, "Wren's desk, drawer open with route-map scroll inside, no readable text"),
         ('inn_mailbox_cubby_wall', inn_mailbox_cubby_wall, 'Inn mailbox cubby wall with letters, scrolls, parcels and keys'),
         ('kettle_stove', kettle_stove, 'Cast-iron kettle stove with steaming kettle, fire slits and wood pile'),
         ('hanging_herb_rack', hanging_herb_rack, 'Hanging herb rack with bundles, garlic braids and jars'),
         ('picture_book_stand', picture_book_stand, 'Picture-book stand with open blank pages, book stack and cushions'),
         ('chorling_cushion_nest', chorling_cushion_nest, 'Chorling cushion nest, open home offered, never a cage'),
         ('inn_lantern_chandelier', inn_lantern_chandelier, 'Inn lantern chandelier, wagon wheel with seven amber lanterns'),
         ('rain_window_seat', rain_window_seat, 'Rain window seat with droplets, curtains, cushion, book and candle')]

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
    m.node_tree.links.new(v.outputs['Color'], bs.inputs['Color'] if 'Color' in bs.inputs else bs.inputs['Base Color'])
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
    size = path.stat().st_size
    return dict(id=name, tris=len(me.loop_triangles), meshes=1, materials=[mat_name],
                size_m=[round(mx[0]-mn[0], 3), round(mx[2]-mn[2], 3), round(mx[1]-mn[1], 3)],
                aabb_min_godot=[round(mn[0], 3), round(mn[2], 3), round(-mx[1], 3)],
                bytes=size, bytes_before_purify=size)

all_rows = []
kit, mat = 'chimecross_interiors', 'ChimecrossInteriorsVertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
if '--sheet-only' in args:  # re-render sheet from existing (pruned) GLBs, no regeneration
    all_rows = json.loads((out / 'MANIFEST.json').read_text())['props']
    for r in all_rows: r.setdefault('kit', kit)
for name, fn, desc in ([] if '--sheet-only' in args else PROPS):
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
if '--sheet-only' not in args:
    (out / 'MANIFEST.json').write_text(json.dumps(
        dict(kit=kit, generator='tools/build_chimecross_interiors.py',
             tri_budget=TRI_BUDGET, props=rows), indent=2) + '\n')
print('DONE', len(all_rows), flush=True)

if sheet_path:
    clear(); sheet_path.parent.mkdir(parents=True, exist_ok=True)
    label_mat = bpy.data.materials.new('label'); label_mat.use_nodes = True
    label_mat.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.12, .08, .05, 1)
    for i, row in enumerate(all_rows):
        gx, gy = (i % 4) * 4.9 - 7.35, -(i // 4) * 7.4 + 7.4
        bpy.ops.import_scene.gltf(filepath=str(ROOT / 'art/models' / row['kit'] / (row['id'] + '.glb')))
        for ob in bpy.context.selected_objects:
            if ob.parent is None:
                ob.location = (gx, gy, 0)
        cu = bpy.data.curves.new('label', 'FONT')
        cu.body = row['id']; cu.size = 0.4; cu.align_x = 'CENTER'; cu.extrude = 0.01
        to = bpy.data.objects.new('label_' + row['id'], cu)
        to.location = (gx, gy - 2.35, 0.28)
        to.rotation_euler = (math.radians(62), 0, 0)
        cu.materials.append(label_mat)
        bpy.context.collection.objects.link(to)
    bpy.ops.mesh.primitive_plane_add(size=80, location=(0, 0, -.01))
    pl = bpy.context.object; pm = bpy.data.materials.new('g'); pm.use_nodes = True
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.42, .3, .2, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.88, .8, .68, 1); sc.world = w
    sun = bpy.data.lights.new('s', 'SUN'); sun.energy = 3.5
    so = bpy.data.objects.new('s', sun); so.rotation_euler = (math.radians(50), 0, math.radians(-30))
    sc.collection.objects.link(so)
    cam = bpy.data.cameras.new('c'); cam.type = 'ORTHO'; cam.ortho_scale = 21.5
    co = bpy.data.objects.new('c', cam); co.location = (0, -28, 16)
    co.rotation_euler = (math.radians(62), 0, 0); sc.collection.objects.link(co); sc.camera = co
    sc.render.engine = 'CYCLES'; sc.cycles.samples = 8; sc.cycles.device = 'CPU'
    sc.render.resolution_x = 1800; sc.render.resolution_y = 1350
    sc.render.filepath = str(sheet_path); bpy.ops.render.render(write_still=True)
    print('SHEET', sheet_path, flush=True)
