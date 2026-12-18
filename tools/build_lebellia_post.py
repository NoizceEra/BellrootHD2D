"""Lebellia rat post-tunnels story kit. Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_lebellia_post.py -- [--sheet /abs/sheet.png]
Writes art/models/lebellia_post/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE vertex-colour material.
Lore: Ch. III The Charter -- Lebellia capital, rats carry all news through the post
tunnels; sender-less letters with a ring-of-small-ears seal (Court of Listeners clue,
a small oddity -- the Listener is never shown or answered); charter stones, council
hearing, archive and its missing ledger leaf, Wayfarer Gate, twelve wards. Cozy
storybook, never grim; Chorlings never caged; no open mystery answered visually.
Distinct from draft PR #44 (Lebellia civic wave: archive stand / bloom cart / root
lantern) -- this kit stays in the post-tunnel / charter lane with distinct ids.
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
# Lebellia anchors: warm limestone + slate, plum/burgundy civic banners, brass,
# parchment, tunnel browns, lantern amber (every chapter ends on a light)
PAL = dict(lime='d8c8a8', lime2='b8a888', slate='5c6a7a', slate2='424e5c',
           plum='7a3c58', plum2='9c5478', burg='8c3c44', teal='3f7a72', teal2='5c9a8c',
           brass='b08a4c', brass2='d8b45c', amber='f0a83c', amber2='ffcf7a',
           paper='f8f2dc', cream='f0e4c8', parchment='e4d0a4', ink='3c3c4c',
           wood='6b4a30', darkwood='4c3420', palewood='a8885c',
           sack='b49c72', sack2='96805c', rope='c8b088', stone='9a958c', darkstone='6e6a62',
           moss='5c8a52', leaf='6eaa58', red='c45c4c', wax='a83c4c', iron='4c5258',
           cobble='8a8578', tunnel='5c4a3c', glow='ffe0a0', berry='7a5c9c', pink='f0b8c8')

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

def bell(cx, cy, top, r, h, col='brass'):
    C((cx, cy, top-h*0.18), r*0.45, r*0.3, h*0.36, col, 8)
    C((cx, cy, top-h*0.62), r, r*0.45, h*0.62, col, 10)
    ring((cx, cy, top-h*0.93), r*0.98, r*0.1, col, maj=10, mnr=3)
    S((cx, cy, top-h*1.02), (r*0.24,)*3, 'darkwood')

def cobbles(cx, cy, r=1.0):
    C((cx, cy, .04), r, r*0.94, .08, 'cobble', 12)
    for i in range(7):
        a = i*math.tau/7 + .3
        S((cx+r*.72*math.cos(a), cy+r*.72*math.sin(a), .09), (.16, .13, .045), 'stone' if i % 2 else 'lime2', 0)

def envelope(cx, cy, cz, w=.34, tilt=0.0, col='paper', seal=None):
    # flat letter facing camera (-Y), slight tilt; optional wax seal dot
    B((cx, cy, cz), (w, .025, w*.62), col, (tilt, 0, rnd(-.06, .06)))
    B((cx, cy-.018, cz+w*.1), (w*.86, .012, .03), 'parchment', (tilt, 0, 0))  # flap line
    if seal:
        C((cx, cy-.035, cz-w*.12), .045, .045, .025, seal, 8, (math.pi/2, 0, 0))

def ear_ring_seal(cx, cy, cz, r=.11):
    # Court of Listeners clue: a wax seal ringed with small ears. A small oddity
    # on one letter -- it answers nothing about the Listener.
    C((cx, cy, cz), r, r, .03, 'wax', 12, (math.pi/2, 0, 0))
    for i in range(8):
        a = i*math.tau/8
        ex, ez = cx + r*.78*math.cos(a), cz + r*.78*math.sin(a)
        # tiny ear: small cone pointing outward in the seal plane
        C((ex, cy-.02, ez), .028, .008, .07, 'cream', 5, (0, math.pi/2 - a, 0))
    S((cx, cy-.025, cz), (.035, .02, .035), 'brass2', 0)

def sack(cx, cy, s=1.0, col='sack'):
    S((cx, cy, .34*s), (.42*s, .38*s, .36*s), col, 1)
    C((cx, cy, .72*s), .2*s, .26*s, .22*s, col, 9)
    ring((cx, cy, .8*s), .21*s, .035*s, 'rope', maj=9, mnr=3)
    C((cx, cy, .92*s), .24*s, .13*s, .2*s, 'sack2' if col == 'sack' else 'sack', 8)
    B((cx, cy-.4*s, .42*s), (.3*s, .03, .2*s), 'parchment')  # route tag
    B((cx, cy-.42*s, .42*s), (.2*s, .012, .04*s), 'burg')

def parcel(cx, cy, cz, s=1.0, col='parchment'):
    B((cx, cy, cz), (.44*s, .36*s, .3*s), col, (0, 0, rnd(-.08, .08)))
    B((cx, cy, cz+.16*s), (.46*s, .07*s, .03), 'rope')
    B((cx, cy, cz+.16*s), (.07*s, .38*s, .03), 'rope')
    B((cx+.08*s, cy-.19*s, cz+.04*s), (.16*s, .015, .11*s), 'paper')

def books_row(cx, cy, cz, n=6, w=1.1):
    cols = ['plum', 'teal', 'burg', 'slate', 'brass', 'plum2', 'teal2']
    for i in range(n):
        x = cx - w/2 + (i+.5)*w/n
        h = rnd(.34, .46)
        B((x, cy, cz+h/2), (w/n-.025, .24, h), cols[i % len(cols)], (0, rnd(-.03, .03), 0))
        B((x, cy-.13, cz+h*.72), (w/n-.05, .015, .045), 'brass2')

# ---------------- Lebellia post-tunnel story kit ----------------
def post_sorting_table():
    cobbles(0, 0, 1.25)
    for x in (-0.82, 0.82):
        for y in (-0.3, 0.3): L((x, y, .06), (x, y, .82), .055, .05, 'darkwood', 6)
    B((0, 0, .88), (1.95, .88, .1), 'wood')
    B((0, -0.4, .78), (1.95, .06, .16), 'plum')  # civic trim, camera side
    # pigeonhole sorting rack along the back: 4x2 slots, letters in most
    B((0, .36, 1.32), (1.8, .09, .86), 'darkwood')
    for i in range(5):
        B((-0.8+i*.4, .3, 1.32), (.05, .16, .8), 'wood')
    B((0, .3, 1.32), (1.76, .16, .05), 'wood')
    for i in range(4):
        for j, z in enumerate((1.14, 1.52)):
            if (i, j) != (2, 1):
                envelope(-0.6+i*.4, .26, z, .3, tilt=-.12,
                         col='paper' if (i+j) % 2 else 'cream',
                         seal='wax' if (i, j) == (0, 0) else None)
    # sorted stacks + string-tied bundle on the tabletop
    for x, n in ((-0.62, 3), (-0.18, 2)):
        for k in range(n):
            B((x+rnd(-.02, .02), -0.12, .96+k*.045), (.42, .3, .04), 'paper' if k % 2 else 'cream', (0, 0, rnd(-.1, .1)))
    parcel(0.42, -0.1, 1.08, .85)
    C((0.78, -0.24, .99), .07, .055, .12, 'wax', 8)  # sealing-wax pot
    L((0.78, -.24, 1.04), (0.95, -.38, 1.16), .014, .006, 'brass', 4)  # stamp handle
    sack(-0.55, 0.55, .8); sack(0.62, 0.58, .68, 'sack2')
    lantern(0.95, 0.28, 1.55, .13)
    L((0.9, .36, .93), (0.95, .3, 1.74), .03, .024, 'darkwood', 5)

def mail_sack_cluster():
    cobbles(0, 0, 1.3)
    # low tunnel-mouth arch behind: the post goes down, the news comes up
    for i in range(7):
        a = math.pi * (i/6)
        x, z = 1.05*math.cos(a), .25 + 1.15*math.sin(a)
        B((x, .62, z), (.52, .34, .44), 'lime' if i % 2 else 'lime2', (0, 0, a-math.pi/2))
    C((0, .66, .68), .62, .62, .12, 'tunnel', 12, (math.pi/2, 0, 0))  # dark tunnel mouth
    sack(-0.62, -0.25, 1.05); sack(0.45, -0.4, .92, 'sack2'); sack(0.78, 0.28, .78)
    sack(-0.15, 0.32, .66, 'sack2')
    # letters poking from the biggest sack, one sealed in wax
    envelope(-0.72, -0.5, 1.12, .34, tilt=-.25, seal='wax')
    envelope(-0.48, -0.52, 1.06, .3, tilt=-.35, col='cream')
    parcel(-0.85, 0.35, .22, .9)
    lantern(0.15, -0.72, .5, .14)
    L((0.15, -.72, .06), (0.15, -.72, .72), .03, .026, 'darkwood', 5)
    S((-0.35, -0.75, .1), (.2, .15, .08), 'moss', 0)

def senderless_letter_rack():
    cobbles(0, 0, 1.15)
    for x in (-0.85, 0.85):
        L((x, .18, .05), (x, .18, 2.0), .06, .05, 'darkwood', 7)
        C((x, .18, .14), .2, .16, .2, 'darkstone', 8)
    B((0, .22, 2.06), (1.95, .1, .14), 'wood')
    B((0, .14, 2.06), (1.2, .04, .09), 'plum')
    # three sloped shelves of letters; every one arrived, none says from whom
    for j, z in enumerate((0.62, 1.12, 1.62)):
        B((0, .05, z), (1.8, .42, .06), 'palewood', (.28, 0, 0))
        for i in range(4):
            x = -0.66 + i*.44
            if (i, j) == (1, 1):
                continue  # the gap where the odd one was taken down and read
            envelope(x, -.06, z+.22, .36, tilt=-.28,
                     col='cream' if (i+j) % 2 else 'paper',
                     seal='teal' if (i, j) == (3, 0) else None)
    # the sender-less one, held front and centre on its own little ledge:
    # blank where a sender's name belongs, ring-of-small-ears seal below
    B((0, -.28, .3), (.7, .3, .07), 'darkwood', (.2, 0, 0))
    L((-0.3, -.2, .06), (-0.3, -.26, .3), .035, .03, 'darkwood', 5)
    L((0.3, -.2, .06), (0.3, -.26, .3), .035, .03, 'darkwood', 5)
    B((0, -.34, .62), (.62, .03, .44), 'paper', (-.18, 0, 0))
    B((0, -.365, .74), (.4, .012, .05), 'parchment')  # blank sender line, never filled
    ear_ring_seal(0, -.37, .5, .115)
    lantern(-1.0, -0.35, .78, .13)
    L((-1.0, -.35, .06), (-1.0, -.35, 1.0), .03, .026, 'darkwood', 5)
    sack(0.95, -0.3, .62)

def tunnel_lantern_post():
    cobbles(0, 0, 1.0)
    C((0, .15, .22), .42, .34, .36, 'lime2', 9)
    C((0, .15, .48), .3, .36, .18, 'lime', 9)
    L((0, .15, .4), (0, .15, 2.35), .07, .055, 'slate2', 8)
    ring((0, .15, 1.0), .11, .03, 'brass', maj=9, mnr=3)
    ring((0, .15, 1.85), .1, .028, 'brass', maj=9, mnr=3)
    # curved arms: big lantern toward the tunnel mouth, small one to the street
    L((0, .15, 2.3), (0.55, .1, 2.48), .04, .032, 'slate2', 6)
    L((0.55, .1, 2.48), (0.62, .08, 2.3), .014, .014, 'rope', 4)
    lantern(0.62, .08, 2.02, .21)
    L((0, .15, 1.62), (-0.48, .05, 1.74), .032, .026, 'slate2', 6)
    lantern(-0.48, .05, 1.5, .13)
    # route board with painted tunnel dots (wards by colour, no names needed)
    B((-0.34, -0.02, 1.08), (.62, .05, .4), 'darkwood', (0, 0, .03))
    for i, col in enumerate(('plum', 'teal', 'burg', 'brass2')):
        S((-0.52+i*.13, -.06, 1.14), (.04, .025, .04), col, 0)
    B((-0.34, -.055, .98), (.44, .015, .035), 'cream')
    # tunnel-mouth stones + a waiting sack at the foot
    for x, z in ((-0.72, .18), (0.72, .18), (-0.55, .5), (0.55, .5)):
        S((x, .48, z), (.24, .18, .2), 'lime' if x < 0 else 'lime2', 0)
    sack(-0.68, -0.42, .66)
    S((0.62, -0.5, .09), (.18, .14, .08), 'moss', 0)

def charter_stone_pair():
    cobbles(0, 0, 1.45)
    # the two charter stones: what was agreed, kept where everyone can read it
    for sx, h, col in ((-0.62, 2.15, 'lime'), (0.62, 1.95, 'lime2')):
        B((sx, .22, h/2), (.72, .34, h), col, (0, sx*.03, 0))
        C((sx, .22, h+.14), .5, .08, .3, 'slate', 4, (0, 0, math.pi/4))
        C((sx, .22, .16), .48, .4, .26, 'darkstone', 8)
        # carved charter lines on the camera face
        for k in range(5):
            B((sx, .03, h-.42-k*.3), (.5-(k % 2)*.12, .02, .05), 'slate2')
        ring((sx, .02, h-.18), .09, .022, 'brass', rot=(math.pi/2, 0, 0), maj=9, mnr=3)
    # lintel scroll between them, seal ribbons hanging
    L((-0.62, -.02, 2.02), (0.62, -.02, 1.86), .1, .1, 'parchment', 8)
    for x in (-0.3, 0.05, 0.38):
        B((x, -.12, 1.72-abs(x)*.12), (.11, .03, .38), 'plum' if x else 'burg')
        C((x, -.14, 1.5-abs(x)*.12), .065, .065, .035, 'wax', 8, (math.pi/2, 0, 0))
    # open charter copy on a lectern in front, for anyone to check
    L((0, -.55, .06), (0, -.5, .92), .055, .045, 'darkwood', 6)
    B((0, -.55, .98), (.78, .5, .06), 'wood', (.42, 0, 0))
    B((-0.19, -.62, 1.06), (.36, .44, .025), 'paper', (.42, 0, .04))
    B((0.19, -.62, 1.06), (.36, .44, .025), 'cream', (.42, 0, -.04))
    for k in range(3):
        B((-0.19, -.66, 1.14-k*.13), (.26, .015, .03), 'ink', (.42, 0, 0))
        B((0.19, -.66, 1.14-k*.13), (.22, .015, .03), 'plum', (.42, 0, 0))
    lantern(-1.15, -0.45, .62, .14); lantern(1.15, -0.45, .62, .14)
    L((-1.15, -.45, .06), (-1.15, -.45, .84), .03, .026, 'darkwood', 5)
    L((1.15, -.45, .06), (1.15, -.45, .84), .03, .026, 'darkwood', 5)
    S((-1.05, .35, .1), (.22, .16, .09), 'moss', 0); S((1.08, .3, .09), (.19, .15, .08), 'leaf', 0)

def council_bench_cluster():
    cobbles(0, 0, 1.6)
    # hearing benches in a shallow arc facing the petition table (baked cluster)
    for i, (x, y, a) in enumerate(((-1.05, -0.55, .5), (0, -0.85, 0), (1.05, -0.55, -.5))):
        ca, sa = math.cos(a), math.sin(a)
        B((x, y, .46), (1.15, .4, .09), 'wood', (0, 0, a))
        B((x+sa*.22, y+ca*.22, .78), (1.15, .07, .5), 'darkwood', (0, 0, a))
        for dx in (-0.45, 0.45):
            L((x+dx*ca, y-dx*sa, .06), (x+dx*ca, y-dx*sa, .44), .045, .04, 'darkwood', 6)
        B((x, y, .54), (1.0, .32, .07), 'plum' if i == 1 else 'teal', (0, 0, a))  # cushions
    # petition table: the one-calendar petition, two calendars side by side
    for x in (-0.55, 0.55):
        L((x, .45, .06), (x, .45, .8), .05, .045, 'darkwood', 6)
    B((0, .45, .86), (1.5, .62, .09), 'wood')
    B((0, .72, 1.12), (1.5, .07, .44), 'plum')
    for x, col in ((-0.36, 'teal'), (0.36, 'burg')):
        B((x, .38, .94), (.56, .42, .035), 'paper', (0, 0, rnd(-.05, .05)))
        for r in range(3):
            for cix in range(4):
                B((x-.18+cix*.12, .27+r*.11, .965), (.07, .06, .012), col if (r+cix) % 3 == 0 else 'parchment')
    C((0, .62, .97), .06, .05, .13, 'wax', 8)
    lantern(-0.85, 0.55, 1.28, .13); lantern(0.85, 0.55, 1.28, .13)
    L((-0.85, .55, .9), (-0.85, .55, 1.48), .028, .024, 'darkwood', 5)
    L((0.85, .55, .9), (0.85, .55, 1.48), .028, .024, 'darkwood', 5)
    # banner poles behind: twelve wards, one hearing, nobody shouting
    for sx in (-1.35, 1.35):
        L((sx, .75, .05), (sx, .75, 2.2), .04, .034, 'slate2', 6)
        poly([(sx, .72, 2.18), (sx-sx*.42, .72, 2.02), (sx, .72, 1.62)], 'plum' if sx < 0 else 'teal', thick=.03)
        S((sx, .75, 2.26), (.055,)*3, 'brass2', 0)

def archive_ledger_shelf():
    cobbles(0, 0, 1.3)
    for x in (-0.9, 0.9):
        B((x, .25, 1.15), (.1, .5, 2.3), 'darkwood')
    B((0, .25, 2.36), (1.95, .55, .12), 'wood')
    C((0, .25, 2.56), .62, .1, .3, 'slate', 4, (0, 0, math.pi/4))
    B((0, .48, 1.15), (1.8, .06, 2.25), 'darkwood')  # back board
    for j, z in enumerate((0.32, 0.92, 1.52)):
        B((0, .22, z), (1.8, .48, .07), 'wood')
        if j == 1:
            # the missing ledger: a gap, one loose leaf left behind (Sedge's survey)
            books_row(-0.48, .2, z+.04, n=4, w=.78)
            books_row(0.62, .2, z+.04, n=3, w=.55)
            B((0.08, -.02, z+.3), (.34, .02, .44), 'glow', (-.15, 0, .08))
            B((0.08, -.04, z+.34), (.24, .012, .035), 'ink', (-.15, 0, .08))
            B((0.08, -.04, z+.24), (.2, .012, .035), 'teal', (-.15, 0, .08))
        else:
            books_row(0, .2, z+.04, n=7, w=1.55)
    B((0, .22, 2.12), (1.8, .48, .07), 'wood')
    for i in range(3):  # scroll tubes on the top shelf
        C((-0.55+i*.5, .18, 2.27), .075, .075, .5, 'parchment' if i % 2 else 'cream', 8, (0, math.pi/2, 0))
        ring((-0.55+i*.5, .18, 2.27), .08, .018, 'burg', rot=(0, math.pi/2, 0), maj=8, mnr=3)
    # rolling ladder leaning in, archivist's lantern at its foot
    for dx in (-0.22, 0.22):
        L((0.62+dx, -.62, .05), (0.62+dx, -.08, 2.05), .035, .03, 'palewood', 6)
    for k in range(5):
        t = k/4
        L((0.4, -.62+t*.54, .3+t*1.6), (0.84, -.62+t*.54, .3+t*1.6), .026, .026, 'wood', 5)
    lantern(-0.95, -0.5, .55, .14)
    L((-0.95, -.5, .06), (-0.95, -.5, .76), .03, .026, 'darkwood', 5)
    parcel(-0.55, -0.62, .2, .8, 'cream')

def wayfarer_gate_dressing():
    cobbles(0, 0, 1.7)
    # Wayfarer Gate dressing: pillars, beam, banners -- the road in is a welcome
    for sx in (-1.25, 1.25):
        B((sx, .2, .95), (.55, .55, 1.9), 'lime' if sx < 0 else 'lime2')
        B((sx, .2, 1.98), (.7, .68, .18), 'slate')
        C((sx, .2, .14), .46, .4, .24, 'darkstone', 8)
        B((sx, -.1, 1.25), (.4, .04, .7), 'plum' if sx < 0 else 'teal')  # hanging banner
        S((sx, -.14, 1.32), (.09, .03, .09), 'brass2', 0)
        poly([(sx-.2, -.1, .92), (sx+.2, -.1, .92), (sx, -.1, .66)],
             'plum' if sx < 0 else 'teal', thick=.035)
        lantern(sx-sx*.42, -.15, 1.72, .14)
    B((0, .2, 2.22), (3.1, .5, .26), 'wood')
    B((0, .2, 2.44), (3.3, .66, .12), 'slate2', (.16, 0, 0))
    # civic bell hung centre (a local bell, not the Great Bell) + welcome board
    bell(0, .05, 2.1, .24, .44, 'brass')
    B((0, -.12, 1.48), (1.1, .05, .3), 'darkwood')
    for i, col in enumerate(('plum', 'teal', 'burg', 'brass2', 'plum2')):
        S((-0.4+i*.2, -.16, 1.48), (.05, .025, .05), col, 0)
    for x in (-0.7, 0.7):  # bunting swags to the pillars
        L((0, -.05, 2.05), (x, -.08, 1.86), .014, .014, 'rope', 4)
        L((x, -.08, 1.86), (x*1.7, -.05, 2.0), .014, .014, 'rope', 4)
        for t in (.3, .55, .8):
            bx = x*t*1.4
            poly([(bx-.09, -.09, 1.98-abs(t-.55)*.2), (bx+.09, -.09, 1.98-abs(t-.55)*.2),
                  (bx, -.09, 1.76-abs(t-.55)*.2)], 'burg' if t < .5 else 'teal2', thick=.025)
    sack(-1.7, -0.5, .7); parcel(1.72, -0.45, .24, .95)
    S((-1.6, .55, .1), (.22, .16, .09), 'moss', 0); S((1.65, .5, .09), (.2, .15, .08), 'leaf', 0)

def twelve_wards_signpost():
    cobbles(0, 0, 1.05)
    C((0, 0, .18), .4, .33, .3, 'lime2', 9)
    L((0, 0, .2), (0, 0, 2.5), .075, .058, 'darkwood', 8)
    ring((0, 0, .62), .12, .032, 'brass', maj=9, mnr=3)
    # twelve ward boards, three tiers of four, each ward its own colour dot
    cols = ['plum', 'teal', 'burg', 'brass2', 'plum2', 'teal2', 'slate', 'red',
            'leaf', 'berry', 'amber', 'pink']
    for tier, z in enumerate((2.18, 1.72, 1.26)):
        for k in range(4):
            a = tier*.5 + k*math.pi/2 + .35
            dx, dy = math.cos(a), math.sin(a)
            cx, cy = dx*.52, dy*.52
            B((cx, cy, z), (.95, .055, .2), 'palewood' if (tier+k) % 2 else 'wood', (0, 0, a))
            C((dx*1.05, dy*1.05, z), .1, .012, .18, 'palewood' if (tier+k) % 2 else 'wood',
              4, (0, math.pi/2, 0))
            # re-aim the tip along the board direction
            tip = bpy.context.object
            tip.rotation_euler = Vector((dx, dy, 0)).to_track_quat('Z', 'Y').to_euler()
            S((cx+dx*.18-dy*.05, cy+dy*.18+dx*.05, z), (.055, .055, .055), cols[tier*4+k], 0)
    # brass ring crest + a lantern for late arrivals
    ring((0, 0, 2.68), .17, .035, 'brass', rot=(math.pi/2, 0, 0), maj=11, mnr=3)
    S((0, 0, 2.68), (.06,)*3, 'amber2', 0)
    L((0, 0, .98), (0.5, -.3, 1.06), .028, .024, 'darkwood', 5)
    lantern(0.5, -.3, .84, .13)
    sack(-0.72, -0.45, .6)
    S((0.68, 0.42, .09), (.19, .15, .08), 'moss', 0)

def parcel_scale_counter():
    cobbles(0, 0, 1.3)
    for x in (-0.8, 0.8):
        B((x, .1, .42), (.12, .72, .84), 'darkwood')
    B((0, .1, .9), (1.95, .85, .1), 'wood')
    B((0, -0.3, .62), (1.7, .05, .5), 'plum')
    for i, col in enumerate(('brass2', 'teal2', 'pink')):
        S((-0.4+i*.4, -.34, .62), (.06, .025, .06), col, 0)
    # balance scale: honest weights for honest parcels
    L((-0.42, .05, .95), (-0.42, .05, 1.72), .04, .032, 'brass', 7)
    C((-0.42, .05, .99), .17, .13, .1, 'brass', 9)
    L((-1.02, .05, 1.66), (0.18, .05, 1.74), .026, .026, 'brass', 6)
    S((-0.42, .05, 1.78), (.055,)*3, 'brass2', 0)
    for px, pz in ((-0.95, 1.66), (0.12, 1.74)):
        for dx in (-0.13, 0.13):
            L((px, .05, pz), (px+dx, .05, pz-.3), .008, .008, 'rope', 4)
        C((px, .05, pz-.36), .25, .14, .1, 'brass', 10)
    parcel(-0.95, .05, 1.42, .62)  # parcel on the low pan
    for i, s in enumerate((.09, .07, .05)):  # brass weights on the high pan
        C((0.05+i*.09, .05, 1.44), s, s*.7, .12, 'iron', 8)
    parcel(0.55, -0.08, 1.12, 1.0)
    parcel(0.62, 0.32, 1.08, .75, 'cream')
    B((0.18, -0.28, .98), (.44, .3, .04), 'paper', (0, 0, .12))  # waybill ledger
    B((0.18, -0.28, 1.01), (.34, .035, .012), 'teal', (0, 0, .12))
    sack(1.0, -0.55, .72); sack(-1.05, -0.5, .6, 'sack2')
    lantern(0.92, 0.42, 1.5, .13)
    L((0.92, .42, .95), (0.92, .42, 1.68), .028, .024, 'darkwood', 5)

def chorling_tunnel_lamp_perch():
    cobbles(0, 0, 1.05)
    # Chorlings are tunnel-lamps to the rats: an open perch by a warm lamp,
    # a home offered -- never a cage, no bars anywhere
    C((-0.35, .2, .2), .4, .33, .34, 'lime2', 9)
    L((-0.35, .2, .3), (-0.3, .15, 1.55), .06, .045, 'darkwood', 7)
    L((-0.3, .15, 1.5), (0.28, .02, 1.78), .04, .03, 'darkwood', 6)  # open curving branch
    L((0.28, .02, 1.78), (0.62, -.05, 1.66), .03, .02, 'wood', 6)
    # wide open perch dish with cushion + dewberries (shared meal, not a leash)
    C((0.05, -.05, 1.62), .42, .3, .14, 'teal', 11)
    ring((0.05, -.05, 1.7), .42, .04, 'teal2', maj=12, mnr=3)
    S((0.05, -.05, 1.72), (.3, .27, .09), 'plum2', 1)
    for x, y in ((-0.12, -0.22), (0.2, -0.26), (0.28, 0.08)):
        S((x, y, 1.8), (.05,)*3, 'berry', 0)
        S((x+.04, y+.03, 1.86), (.03, .02, .04), 'leaf', 0)
    # the tunnel lamp itself, warm beside the perch
    L((-0.32, .16, 1.32), (-0.72, -.12, 1.44), .032, .026, 'slate2', 6)
    lantern(-0.72, -.12, 1.18, .19)
    # song motes drifting up, free to come and go
    for x, y, z in ((-0.15, -0.35, 2.05), (0.42, -0.3, 2.2), (0.1, -0.5, 2.42), (-0.55, -0.4, 1.85)):
        S((x, y, z), (.04,)*3, 'glow', 0)
    # flower garland + letter waiting below, in case the song carries news
    for i in range(5):
        a = i*math.tau/5
        S((0.62+0.14*math.cos(a), -0.55+0.12*math.sin(a), .22), (.1, .08, .08), 'pink', 0)
    S((0.62, -0.55, .26), (.06, .05, .06), 'amber2', 0)
    envelope(-0.62, -0.62, .34, .36, tilt=-.3, seal='teal')
    S((0.75, 0.35, .09), (.19, .15, .08), 'moss', 0)
    S((-0.85, 0.45, .08), (.16, .13, .07), 'leaf', 0)

PROPS = [('post_sorting_table', post_sorting_table, 'Rat post sorting table with pigeonholes, letter stacks and wax pot'),
         ('mail_sack_cluster', mail_sack_cluster, 'Mail sacks and parcels at a post-tunnel mouth, letters poking out'),
         ('senderless_letter_rack', senderless_letter_rack, 'Rack of sender-less letters; one held front with ring-of-small-ears seal'),
         ('tunnel_lantern_post', tunnel_lantern_post, 'Tunnel lantern post with route board and waiting mail sack'),
         ('charter_stone_pair', charter_stone_pair, 'Twin charter stones with scroll, seal ribbons and reading lectern'),
         ('council_bench_cluster', council_bench_cluster, 'Council hearing benches and one-calendar petition table'),
         ('archive_ledger_shelf', archive_ledger_shelf, 'Archive ledger shelf with missing-ledger gap, loose leaf and ladder'),
         ('wayfarer_gate_dressing', wayfarer_gate_dressing, 'Wayfarer Gate dressing: pillars, banners, civic bell, bunting'),
         ('twelve_wards_signpost', twelve_wards_signpost, 'Twelve-wards signpost, three tiers of four colour-dotted boards'),
         ('parcel_scale_counter', parcel_scale_counter, 'Parcel counter with balance scale, honest weights and waybills'),
         ('chorling_tunnel_lamp_perch', chorling_tunnel_lamp_perch, 'Open tunnel-lamp perch for a Chorling, dewberries, never caged')]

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
kit, mat = 'lebellia_post', 'LebelliaPostVertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_lebellia_post.py',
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
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.3, .28, .24, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.72, .68, .62, 1); sc.world = w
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
