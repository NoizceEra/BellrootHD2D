"""Underroot story kit. Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_underroot_story.py -- [--sheet /abs/sheet.png]
Writes art/models/underroot_story/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE vertex-colour material.
Lore: lower roots, brass + root moisture/heat, warm lamps nobody lit, Hushbell,
Lumenwater glow, Brass Archive, Lantern Vault ("a route is a promise"), Rootside
Refuge, salamanders tend ancient machines, Hollow Hand chalk hand on a dark switch
(small clue), cream-and-gold flower. Cozy, never grim; Chorlings never caged.
No open mystery is answered visually: no energy source, Bell maker/crack, numerals,
Listener, wall builder, or Chorling origins are shown.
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
# Underroot anchors: deep root brown, damp stone, brass, warm lamp amber,
# Lumenwater teal glow, cream + gold flower, chalk white, salamander ember.
PAL = dict(root='5c3d28', darkroot='3d281a', root2='7a5233', bark='6b4630',
           stone='5e5a52', darkstone='3c3833', damp='4a5548', moss='5c7a48', moss2='7a9a58',
           brass='b08a4c', brass2='d8b45c', copper='a86a48', iron='454a50',
           amber='f0a83c', amber2='ffcf7a', warm='ffd98c', ember='e07840',
           lumen='3fc4b4', lumen2='8ce8d8', deepwater='2c7a7c',
           cream='f4ead2', paper='f8f2dc', chalk='f2f0e6', gold='e8bc4c',
           leaf='4c7a44', leaf2='6e9a54', soil='3a2a1e', clay='b47a58',
           rust='a85c44', teal='3f8a7a', plum='7a5c7c', red='c45c4c', rope='c8a878')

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
    S((cx, cy, top-h*1.02), (r*0.24,)*3, 'darkroot')

def lantern(cx, cy, cz, r=0.16, col='amber'):
    # warm lamp nobody lit: amber glass, brass caps, bright heart
    S((cx, cy, cz), (r, r*0.92, r*1.18), col, 0)
    C((cx, cy, cz+r*1.16), r*0.68, r*0.4, r*0.28, 'brass', 7)
    C((cx, cy, cz-r*1.16), r*0.4, r*0.68, r*0.28, 'brass', 7)
    C((cx, cy-r*0.95, cz), r*0.34, r*0.34, r*0.5, 'amber2', 6, (math.pi/2, 0, 0))  # bright heart facing camera

def plinth(r=0.85, col='darkstone'):
    C((0, 0, .05), r, r*0.92, .1, col, 12)
    C((0, 0, .12), r*0.86, r*0.8, .05, 'stone', 12)

def roots(cx, cy, n=4, spread=0.55):
    for i in range(n):
        a = i * math.tau / n + rnd(-.2, .2)
        L((cx, cy, .28), (cx+spread*math.cos(a), cy+spread*math.sin(a), .06), .07, .03, 'darkroot', 6)

def moss_patches(n=3, r=0.6):
    for i in range(n):
        a = rnd(0, math.tau)
        B((r*math.cos(a), r*math.sin(a), .135), (.3, .24, .045), 'damp' if i % 2 else 'moss', (0, 0, a))

def scroll(cx, cy, cz, length=0.5, col='paper', rotz=0.0):
    d = Vector((math.cos(rotz), math.sin(rotz), 0)) * (length/2)
    L((cx-d.x, cy-d.y, cz), (cx+d.x, cy+d.y, cz), .055, .055, col, 8)
    ring((cx, cy, cz), .06, .014, 'red', rot=(0, math.pi/2, rotz), maj=7, mnr=3)

def book(cx, cy, cz, h, col, lean=0.0):
    B((cx, cy, cz+h/2), (.13, .3, h), col, (0, lean, 0))
    B((cx+.07, cy, cz+h/2), (.02, .26, h*.82), 'paper', (0, lean, 0))  # page edge; coloured spine faces camera

def flower(cx, cy, cz, s=1.0):
    # cream-and-gold flower: cream petals around a gold heart
    for i in range(6):
        a = i * math.tau / 6
        B((cx+.14*s*math.cos(a), cy+.12*s*math.sin(a), cz), (.22*s, .13*s, .05*s), 'cream', (0, 0, a))
    S((cx, cy, cz+.03*s), (.075*s, .07*s, .06*s), 'gold', 0)

def gear(cx, cy, cz, r=0.16):
    ring((cx, cy, cz), r, .035, 'brass', rot=(math.pi/2, 0, 0), maj=8, mnr=4)
    for i in range(4):
        a = i * math.pi / 4
        B((cx, cy, cz), (r*1.9, .05, .06), 'brass2', (0, 0, a))
    S((cx, cy-.03, cz), (.05, .04, .05), 'iron', 0)

# ---------------- Underroot story kit ----------------
def hushbell_lantern_post():
    # Hushbell post: a small brass bell kept quiet beside a warm lamp on a root post
    plinth(0.8)
    roots(0, 0.1, 4, 0.6)
    L((0, .12, .1), (-.06, .12, 1.15), .085, .07, 'root', 7)
    L((-.06, .12, 1.15), (.02, .12, 2.15), .07, .055, 'bark', 7)
    ring((-.03, .12, .95), .1, .025, 'brass', maj=8, mnr=3)
    ring((0, .12, 1.7), .09, .022, 'copper', maj=8, mnr=3)
    L((.02, .12, 2.08), (.68, .12, 2.24), .045, .035, 'darkroot', 6)
    L((.02, .12, 2.08), (-.6, .12, 2.2), .045, .035, 'darkroot', 6)
    # lantern right, hushbell left wrapped in moss cloth so it whispers
    L((.68, .12, 2.24), (.68, .12, 2.02), .014, .014, 'rope', 4)
    lantern(.68, .1, 1.78, .19)
    L((-.6, .12, 2.2), (-.6, .12, 2.02), .014, .014, 'rope', 4)
    bell(-.6, .12, 2.0, .2, .42, 'brass')
    S((-.6, .12, 1.72), (.17, .15, .1), 'moss', 0)  # moss muffle under the bell mouth
    # damp root shelf with a waiting cup + Lumenwater drip beads
    B((0, -.18, .72), (.72, .4, .07), 'root2')
    C((-.18, -.2, .82), .07, .055, .13, 'clay', 8)
    C((.16, -.18, .8), .09, .07, .1, 'brass', 8)
    for x, z in ((.34, 1.5), (.42, 1.15), (-.36, 1.32)):
        S((x, -.05, z), (.035,)*3, 'lumen2', 0)
    moss_patches(3, .62)

def chalk_hand_switch():
    # Hollow Hand clue: one small chalk hand pressed on a dark brass switch panel.
    # A clue only -- who left it, and what the switch wakes, stays unanswered.
    plinth(0.85)
    roots(0, 0.25, 3, 0.62)
    # dark stone/root housing, front face toward -Y
    B((0, .18, 1.0), (1.05, .5, 1.75), 'darkstone')
    B((0, -.1, 1.02), (.92, .08, 1.58), 'darkroot')
    B((0, .18, 1.95), (1.2, .62, .14), 'root')
    for x in (-.42, .42):
        for z in (.42, 1.62):
            S((x, -.16, z), (.045, .03, .045), 'brass2', 0)  # corner rivets
    # big brass switch lever, thrown up, wooden knob
    C((.22, -.2, 1.18), .17, .17, .1, 'brass', 10, (math.pi/2, 0, 0))
    L((.22, -.26, 1.18), (.38, -.34, 1.62), .04, .032, 'copper', 6)
    S((.4, -.35, 1.68), (.085, .08, .085), 'root2', 0)
    # two plain indicator lamps (no numerals, no labels): one warm, one dark
    S((.24, -.17, .72), (.07, .04, .07), 'amber', 0)
    S((-.02, -.17, .72), (.07, .04, .07), 'iron', 0)
    ring((.24, -.16, .72), .085, .018, 'brass', rot=(math.pi/2, 0, 0), maj=8, mnr=3)
    # THE chalk hand: flattened palm + five fingers, pressed left of the lever
    S((-.28, -.16, 1.18), (.13, .035, .16), 'chalk', 1)
    for dx, dz, ln in ((-0.11, .2, .17), (-0.045, .26, .22), (0.03, .27, .23), (0.1, .23, .19)):
        L((-.28+dx, -.17, 1.3), (-.28+dx*1.25, -.17, 1.3+ln), .032, .024, 'chalk', 5)
    L((-.4, -.17, 1.14), (-.52, -.17, 1.28), .03, .022, 'chalk', 5)  # thumb
    # chalk dust smudge trailing down, and a stub of chalk left on the ledge
    S((-.3, -.15, .88), (.09, .025, .14), 'chalk', 0)
    B((0, -.28, .3), (1.0, .34, .08), 'root2')
    L((-.3, -.32, .38), (-.12, -.36, .38), .028, .028, 'chalk', 6)
    lantern(.62, -.3, .52, .12)
    L((.62, -.3, .12), (.62, -.3, .68), .03, .026, 'darkroot', 5)
    moss_patches(2, .68)

def brass_archive_shelf():
    # Brass Archive: root-and-brass shelves of scrolls and unlabelled ledgers
    plinth(1.05)
    for x in (-.82, .82):
        L((x, .28, .1), (x, .28, 2.1), .06, .05, 'darkroot', 6)
        L((x, -.32, .1), (x, -.32, 2.1), .06, .05, 'darkroot', 6)
        ring((x, -.32, 1.95), .075, .02, 'brass', maj=7, mnr=3)
    B((0, 0, 2.16), (1.9, .82, .1), 'root')
    B((0, .36, 1.15), (1.72, .06, 2.0), 'darkroot')  # back board
    shelf_cols = [('teal', 'rust', 'plum', 'clay'), ('rust', 'teal', 'clay', 'plum'), ('plum', 'clay', 'teal', 'rust')]
    for si, z in enumerate((.32, .98, 1.64)):
        B((0, 0, z), (1.78, .72, .07), 'root2')
        B((0, -.37, z+.02), (1.78, .04, .11), 'brass')  # brass shelf lip
        x = -.68
        for ci in range(4):
            book(x, -.05, z+.04, .44 + (ci % 2)*.07, shelf_cols[si][ci], lean=.1 if ci == 3 else 0)
            x += .19
        # scroll bundle lying beside the books
        scroll(.42, -.08, z+.13, .52, 'paper', .12)
        scroll(.44, -.08, z+.24, .46, 'cream', -.08)
        C((.72, .12, z+.16), .09, .075, .24, 'brass', 8)  # brass scroll pot
    # top: warm lamp + a rolled route map tied with rope (no markings shown)
    lantern(-.55, -.05, 2.42, .15)
    scroll(.35, 0, 2.3, .8, 'cream', .3)
    moss_patches(2, .85)

def lantern_vault_cluster():
    # Lantern Vault: a root arch of kept lanterns -- "a route is a promise"
    plinth(1.25, 'stone')
    # stepping-stone route leading through, toward camera
    for i, (x, y) in enumerate(((0, -.95), (.14, -.55), (-.1, -.15), (.06, .28), (0, .68))):
        C((x, y, .15), .3, .26, .07, 'stone' if i % 2 else 'darkstone', 8)
    for sx in (-1, 1):
        L((sx*1.0, .35, .1), (sx*.92, .35, 1.5), .1, .08, 'root', 7)
        L((sx*.92, .35, 1.5), (sx*.62, .35, 2.25), .08, .06, 'bark', 7)
        roots(sx*1.0, .35, 3, .42)
    pts = [(-.62, .35, 2.25), (-.3, .35, 2.52), (0, .35, 2.6), (.3, .35, 2.52), (.62, .35, 2.25)]
    for a, b in zip(pts, pts[1:]):
        L(a, b, .06, .06, 'root2', 6)
    # hanging lanterns along the arch, each one kept lit for the next traveller
    for x, z, r in ((-0.62, 1.92, .15), (-0.3, 2.14, .13), (0, 2.2, .17), (0.3, 2.14, .13), (0.62, 1.92, .15)):
        L((x, .35, z+r*1.5), (x, .3, z+r*1.15), .012, .012, 'rope', 4)
        lantern(x, .28, z, r)
    # standing lanterns flanking the route
    for x, y, h in ((-0.78, -0.62, .95), (0.82, -0.5, 1.15), (-0.85, 0.55, .8)):
        L((x, y, .1), (x, y, h), .04, .032, 'darkroot', 6)
        lantern(x, y, h+.2, .14)
    for x, y, z in ((-0.4, -0.3, .5), (0.45, 0.05, .7), (0.1, -0.75, .42)):
        S((x, y, z), (.038,)*3, 'warm', 0)  # glow motes
    moss_patches(3, 1.0)

def refuge_warm_lamp_set():
    # Rootside Refuge: low table, cushions, mugs and warm lamps nobody lit
    C((0, 0, .05), 1.25, 1.18, .1, 'darkstone', 12)
    C((0, 0, .13), 1.05, 1.0, .06, 'rust', 12)  # woven rug disc
    C((0, 0, .18), .82, .78, .05, 'clay', 12)
    # low root table
    for x in (-.5, .5):
        for y in (-.28, .28):
            L((x, y, .18), (x, y, .58), .045, .04, 'darkroot', 6)
    B((0, 0, .64), (1.35, .8, .09), 'root2')
    # three warm lamps on the table, already glowing
    lantern(-.42, .12, .88, .15)
    lantern(.05, -.18, .84, .12)
    lantern(.48, .14, .9, .16)
    # mugs + a small shared loaf and berries
    for x, y in ((-0.18, .22), (.28, -.02)):
        C((x, y, .75), .065, .055, .12, 'clay', 8)
        C((x, y, .82), .055, .055, .025, 'amber', 8)
    S((-.05, .28, .74), (.17, .11, .08), 'clay', 0)
    for x, y in ((0.34, 0.3), (0.42, 0.22), (-0.55, -0.18)):
        S((x, y, .72), (.045,)*3, 'plum', 0)
    # cushions around, one folded blanket
    for x, y, col in ((-0.95, -0.35, 'teal'), (0.95, -0.3, 'plum'), (-0.85, 0.5, 'moss'), (0.9, 0.45, 'rust')):
        C((x, y, .28), .34, .38, .22, col, 9)
        C((x, y, .42), .26, .3, .08, 'cream', 9)
    B((0, .78, .3), (.8, .34, .16), 'teal', (0, 0, .15))
    B((0, .78, .42), (.7, .3, .1), 'cream', (0, 0, .15))
    # root backrest arch with hanging warm lamp
    L((-1.05, .72, .1), (-.95, .72, 1.55), .06, .05, 'root', 6)
    L((1.05, .72, .1), (.95, .72, 1.55), .06, .05, 'root', 6)
    L((-.95, .72, 1.55), (0, .72, 1.78), .05, .045, 'bark', 6)
    L((0, .72, 1.78), (.95, .72, 1.55), .045, .05, 'bark', 6)
    L((0, .72, 1.78), (0, .66, 1.58), .012, .012, 'rope', 4)
    lantern(0, .64, 1.38, .14)

def lumenwater_basin():
    # Lumenwater basin: glowing water gathered in damp stone under a root spout.
    # The glow is shown; where its light comes from is not.
    plinth(1.0)
    C((0, 0, .3), .62, .48, .42, 'darkstone', 10)
    C((0, 0, .62), .86, .6, .3, 'stone', 12)
    ring((0, 0, .78), .84, .06, 'damp', maj=14, mnr=4)
    C((0, 0, .76), .74, .74, .07, 'lumen', 14)  # glowing surface
    C((0, 0, .8), .5, .5, .04, 'lumen2', 12)
    for i in range(7):  # bright beads where the glow gathers at the rim
        a = i * math.tau / 7
        S((.8*math.cos(a), .8*math.sin(a), .86), (.045,)*3, 'lumen2', 0)
    # root spout arching over, dripping
    L((-0.85, .42, .1), (-.78, .42, 1.35), .075, .06, 'root', 7)
    L((-.78, .42, 1.35), (-.3, .3, 1.72), .06, .05, 'bark', 7)
    L((-.3, .3, 1.72), (.05, .18, 1.62), .05, .04, 'root2', 7)
    ring((.08, .16, 1.58), .07, .02, 'brass', rot=(0, .9, 0), maj=8, mnr=3)
    for z, r in ((1.42, .035), (1.18, .045), (.96, .055)):
        S((.1, .14, z), (r, r*.9, r*1.5), 'lumen2', 0)  # falling drops
    S((.1, .14, .84), (.16, .14, .03), 'lumen2', 0)  # ripple
    # overflow channel of glow running toward camera, brass cups waiting
    B((.28, -.82, .16), (.3, .62, .06), 'lumen', (0, 0, -.18))
    for x, y in ((-0.62, -0.62), (0.72, -0.48)):
        C((x, y, .2), .11, .085, .16, 'brass', 9)
        C((x, y, .29), .09, .09, .03, 'lumen', 9)
    for x, y, z in ((-0.45, -0.2, 1.1), (0.5, 0.3, 1.25), (0.25, -0.55, .95)):
        S((x, y, z), (.04,)*3, 'lumen2', 0)
    moss_patches(4, .82)

def root_lift_platform():
    # Root lift: a round platform slung between root posts, brass pulleys and rope.
    # What hauls it is left to the salamanders and the dark.
    plinth(1.1)
    for x, y in ((-0.85, .3), (0.85, .3), (0, .78)):
        L((x, y, .1), (x*.92, y, 2.35), .085, .065, 'root', 7)
        roots(x, y, 3, .4)
        ring((x*.95, y, 2.28), .11, .03, 'brass', rot=(math.pi/2, 0, 0), maj=9, mnr=4)  # pulley
    L((-0.78, .3, 2.42), (0.78, .3, 2.42), .055, .055, 'darkroot', 6)
    L((0, .78, 2.42), (0, .3, 2.42), .05, .05, 'darkroot', 6)
    # platform deck, slung low and ready
    C((0, 0, .52), .88, .8, .12, 'root2', 12)
    C((0, 0, .6), .78, .74, .05, 'bark', 12)
    for i in range(8):  # deck planks hinted by radial strips
        a = i * math.tau / 8
        B((.42*math.cos(a), .42*math.sin(a), .64), (.62, .09, .03), 'root', (0, 0, a))
    ring((0, 0, 1.02), .84, .035, 'brass', maj=14, mnr=4)  # safety rail ring, open gate implied
    for i in range(6):
        a = i * math.tau / 6 + .3
        if abs(a - 4.71) < .4:
            continue  # gap toward camera: the way on and off
        L((.84*math.cos(a), .84*math.sin(a), .6), (.84*math.cos(a), .84*math.sin(a), 1.02), .028, .028, 'copper', 5)
    for x, y in ((-0.78, .3), (0.78, .3), (0, .72)):  # hoist ropes
        L((x, y, 2.28), (x*.82, y*.8, .62), .018, .018, 'rope', 4)
    # counterweight stones + lever + warm lamp on the deck
    for i, z in enumerate((1.35, 1.62, 1.89)):
        S((1.02, .52, z), (.17, .15, .14), 'stone' if i % 2 else 'darkstone', 0)
    L((0.78, .3, 2.28), (1.02, .52, 2.02), .016, .016, 'rope', 4)
    L((-0.55, -.45, .62), (-0.42, -.5, 1.05), .032, .026, 'copper', 6)
    S((-0.41, -.5, 1.1), (.06,)*3, 'root2', 0)
    lantern(.55, -.42, .92, .13)
    L((.55, -.42, .6), (.55, -.42, 1.08), .028, .024, 'darkroot', 5)
    scroll(-.15, .25, .7, .55, 'cream', .5)  # route note left on deck

def silt_accord_table():
    # Silt Accord table: two seats, one shared silt map with no labels, two cups.
    plinth(1.05)
    for x in (-.62, .62):
        for y in (-.34, .34):
            L((x, y, .1), (x, y, .78), .055, .048, 'darkroot', 6)
    C((0, 0, .86), .95, .88, .12, 'root2', 12)  # round table
    ring((0, 0, .93), .93, .035, 'brass', maj=14, mnr=4)
    # silt map: pale silt disc with teal water shapes and root-brown banks, unlabelled
    C((0, 0, .95), .66, .66, .035, 'cream', 14)
    S((-.22, .1, .98), (.3, .16, .025), 'deepwater', 0)
    S((.28, -.18, .98), (.26, .14, .025), 'lumen', 0)
    S((.05, .34, .98), (.34, .1, .025), 'clay', 0)
    S((-.38, -.3, .98), (.2, .12, .025), 'moss2', 0)
    for x, y in ((-0.22, 0.1), (0.28, -0.18)):  # brass pins where both sides agreed
        S((x, y, 1.04), (.04, .04, .05), 'brass2', 0)
    # two cups, one scroll each side, warm lamp at the centre edge
    for x in (-.78, .78):
        C((x, -.28, .99), .07, .055, .13, 'clay', 8)
        scroll(x*.72, .42, .99, .44, 'paper', .2 if x < 0 else -.2)
    lantern(0, .62, 1.16, .13)
    L((0, .62, .92), (0, .62, 1.3), .026, .022, 'darkroot', 5)
    # two stools facing each other across the table
    for x, col in ((-1.18, 'teal'), (1.18, 'rust')):
        C((x, 0, .42), .34, .3, .14, 'root', 9)
        C((x, 0, .54), .3, .33, .12, col, 9)
        for dx, dy in ((-0.18, -0.18), (0.18, -0.18), (-0.18, 0.18), (0.18, 0.18)):
            L((x+dx, dy, .1), (x+dx, dy, .42), .04, .035, 'darkroot', 5)
    moss_patches(2, .9)

def cream_gold_flower_planter():
    # Cream-and-gold flowers kept in a root planter where the warm lamps reach
    plinth(0.95)
    C((0, 0, .32), .72, .55, .46, 'darkroot', 10)
    ring((0, 0, .56), .7, .055, 'brass', maj=12, mnr=4)
    C((0, 0, .56), .62, .58, .08, 'soil', 12)
    roots(0, 0, 5, .78)
    spots = [(0, 0, 1.32, 1.25), (-0.38, -0.18, 1.05, 1.0), (0.4, -0.14, 1.12, 1.05),
             (-0.3, 0.3, 0.95, 0.9), (0.34, 0.32, 1.0, 0.95), (0.02, -0.42, 0.88, 0.85)]
    for x, y, z, s in spots:
        L((x*.55, y*.55, .58), (x, y, z-.06), .03, .02, 'leaf', 5)
        flower(x, y, z, s)
        # leaves along the stem
        B((x*.8-.14, y*.8, (z+.58)/2), (.28, .11, .04), 'leaf2', (0, .3, .5))
        B((x*.8+.14, y*.8, (z+.58)/2+.12), (.24, .1, .04), 'leaf', (0, -.3, -.5))
    # buds not yet open, gold-tipped
    for x, y, z in ((-0.55, 0.12, 0.82), (0.56, 0.1, 0.9), (-0.12, -0.55, 0.74)):
        L((x*.6, y*.6, .58), (x, y, z), .022, .016, 'leaf', 5)
        S((x, y, z+.07), (.07, .06, .1), 'cream', 0)
        S((x, y, z+.15), (.04, .035, .05), 'gold', 0)
    lantern(.78, -.45, .5, .12)
    L((.78, -.45, .1), (.78, -.45, .64), .028, .024, 'darkroot', 5)
    moss_patches(3, .8)

def salamander_workbench():
    # Salamander workbench: ancient-machine parts tended with small tools and lamplight.
    # The machines' workings are not explained by their spare parts.
    plinth(1.1)
    for x in (-.78, .78):
        for y in (-.34, .34):
            L((x, y, .1), (x, y, .82), .06, .052, 'darkroot', 6)
    B((0, 0, .9), (1.85, .9, .11), 'root2')
    B((0, .42, 1.32), (1.85, .07, .78), 'darkroot')  # back board
    B((0, .36, 1.52), (1.7, .3, .06), 'root')  # back shelf
    gear(-.55, .3, 1.78, .17)
    gear(-.12, .3, 1.74, .12)
    C((.38, .32, 1.66), .09, .075, .22, 'brass', 8)  # oil pot
    scroll(.72, .32, 1.6, .4, 'cream', .15)
    # parts on the bench: gear, brass pipe bends, rings, a warm lamp
    gear(-.62, -.12, 1.12, .15)
    L((-.2, .18, 1.02), (.28, .18, 1.02), .055, .055, 'copper', 8)
    L((.28, .18, 1.02), (.28, -.12, 1.02), .055, .05, 'copper', 8)
    ring((.28, -.2, 1.02), .09, .028, 'brass', maj=9, mnr=4)
    for x in (-.05, .12):
        ring((x, -.3, 1.0), .06, .02, 'brass2', maj=8, mnr=3)
    lantern(.72, -.22, 1.2, .14)
    # small tools: hammer and wrench-ish bar with ring end
    L((-.42, -.34, .99), (-.12, -.26, .99), .026, .022, 'root2', 5)
    B((-.46, -.36, 1.02), (.16, .09, .09), 'iron', (0, 0, .25))
    L((.02, .32, .99), (.34, .24, .99), .02, .018, 'iron', 5)
    ring((.4, .22, .99), .055, .018, 'iron', maj=8, mnr=3)
    # the salamander themself, ember-orange, curled tail, watching the work
    S((.44, .12, 1.08), (.27, .17, .14), 'ember', 1)  # body
    S((.18, .02, 1.12), (.13, .11, .1), 'ember', 0)  # head toward camera-left
    S((.13, -.06, 1.18), (.035,)*3, 'darkroot', 0)
    S((.21, -.06, 1.18), (.035,)*3, 'darkroot', 0)
    for x, y in ((0.42, 0.1), (0.55, 0.22), (0.62, 0.12)):
        S((x, y, 1.16), (.035, .03, .025), 'gold', 0)  # spots
    L((.66, .24, 1.04), (.86, .36, 1.0), .045, .02, 'ember', 6)  # tail
    L((.86, .36, 1.0), (.8, .5, 1.08), .02, .008, 'ember', 5)
    for x, y in ((0.36, 0.04), (0.58, 0.04)):
        L((x, y, 1.02), (x-.04, y-.1, .97), .03, .022, 'ember', 5)  # front feet
    # stool + bucket of damp moss for cooling hot parts
    C((-0.55, -.78, .4), .32, .28, .13, 'root', 9)
    L((-0.55, -.78, .1), (-0.55, -.78, .4), .06, .05, 'darkroot', 6)
    C((0.68, -.72, .26), .24, .19, .34, 'copper', 9)
    S((0.68, -.72, .45), (.19, .17, .07), 'moss2', 0)
    moss_patches(2, .95)

def chorling_warm_note_perch():
    # Open warm-note perch: a root branch, a cushion, notes left where a Chorling
    # may read them or not. Open to the dark in every direction -- never a cage.
    plinth(0.95)
    roots(0, .2, 4, .68)
    L((0, .28, .1), (-.08, .28, 1.1), .09, .07, 'root', 7)
    L((-.08, .28, 1.1), (.05, .22, 1.85), .07, .05, 'bark', 7)
    # open perch branch sweeping toward camera
    L((-.02, .26, 1.45), (-.62, -.12, 1.58), .055, .04, 'root2', 6)
    L((-.02, .26, 1.45), (.66, -.08, 1.66), .055, .04, 'root2', 6)
    # cushion nest on the branch, open above
    C((-.42, -.05, 1.62), .34, .28, .14, 'plum', 10)
    C((-.42, -.05, 1.72), .27, .3, .08, 'cream', 10)
    # warm lamp hanging from the high branch
    L((.05, .22, 1.85), (.5, .05, 1.98), .04, .03, 'darkroot', 6)
    L((.5, .05, 1.98), (.5, .02, 1.82), .012, .012, 'rope', 4)
    lantern(.5, 0, 1.58, .15)
    # notes pinned along the trunk, blank side out -- their words are not ours to show
    for x, z, rz in ((-0.2, 1.05, .12), (0.16, 0.88, -.1), (-0.14, 0.66, -.06)):
        B((x, .14, z), (.3, .03, .4), 'paper', (0, 0, rz))
        S((x, .11, z+.17), (.035, .025, .035), 'brass2', 0)  # pin
    # a note + pencil waiting on a small ledge, berries shared nearby
    B((.42, -.18, .78), (.62, .42, .07), 'root2')
    B((.36, -.22, .84), (.36, .28, .025), 'paper', (0, 0, .18))
    L((.52, -.34, .86), (.66, -.26, .86), .016, .012, 'gold', 5)
    C((.62, -.02, .9), .09, .075, .13, 'clay', 8)
    for x, y in ((0.58, -0.05), (0.66, 0.02), (0.62, -0.1)):
        S((x, y, .99), (.04,)*3, 'plum', 0)
    flower(-.68, -.42, .62, .8)
    L((-.68, -.42, .14), (-.68, -.42, .56), .026, .02, 'leaf', 5)
    for x, y, z in ((-0.6, -0.3, 1.95), (0.15, -0.45, 1.3), (0.72, -0.3, 1.15)):
        S((x, y, z), (.038,)*3, 'warm', 0)
    moss_patches(3, .78)

PROPS = [('hushbell_lantern_post', hushbell_lantern_post, 'Hushbell post: moss-muffled brass bell beside a warm lamp on a root post'),
         ('chalk_hand_switch', chalk_hand_switch, 'Dark brass switch panel with one small Hollow Hand chalk hand (clue only)'),
         ('brass_archive_shelf', brass_archive_shelf, 'Brass Archive root-and-brass shelves of scrolls and unlabelled ledgers'),
         ('lantern_vault_cluster', lantern_vault_cluster, 'Lantern Vault root arch of kept lanterns over a stepping-stone route'),
         ('refuge_warm_lamp_set', refuge_warm_lamp_set, 'Rootside Refuge low table, cushions, mugs and warm lamps nobody lit'),
         ('lumenwater_basin', lumenwater_basin, 'Lumenwater basin glowing under a dripping root spout'),
         ('root_lift_platform', root_lift_platform, 'Root lift platform slung between root posts with brass pulleys and rope'),
         ('silt_accord_table', silt_accord_table, 'Silt Accord round table with unlabelled silt map, two seats and two cups'),
         ('cream_gold_flower_planter', cream_gold_flower_planter, 'Cream-and-gold flowers in a brass-ringed root planter'),
         ('salamander_workbench', salamander_workbench, 'Salamander workbench with ancient-machine parts, small tools and lamplight'),
         ('chorling_warm_note_perch', chorling_warm_note_perch, 'Open Chorling warm-note perch with cushion, lamp and pinned notes, never caged')]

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
kit, mat = 'underroot_story', 'UnderrootStoryVertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_underroot_story.py',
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
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.13, .1, .07, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.32, .3, .3, 1); sc.world = w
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
