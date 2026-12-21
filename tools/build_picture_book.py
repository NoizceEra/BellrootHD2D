"""Picture Book kit: cross-cutting backlog #44 picture-book pages
(Ch V / epilogue: Wren's picture-book; six narrated picture-book
pages per chapter, story bible digest). Open book on a stand with
blank pages and simple cozy motifs (frog, lantern, tree, bell),
closed book stack, page-turning lectern, story circle rug, cushion
ring seat, lantern reading post, bookmark ribbon stand, inkwell and
quill desk, picture frame easel, open Chorling story perch,
dewberry snack bowl table and a garden-wall story gate miniature.
Pages are blank or carry only simple cozy motifs -- NEVER draw or
answer open mysteries: no Bell maker/crack, no energy source, no
XII, no Listener, no wall builder, no Chorling origins. Chorlings
never caged: the perch is open, no door, no bars. Cozy storybook,
every chapter ends on a light (lit lanterns throughout).
Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_picture_book.py -- [--sheet /abs/sheet.png]
Writes art/models/picture_book/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE
vertex-colour material. Palette: cream pages, teal/rose/russet/gold/
sky book covers, warm wood, lantern amber, dewberry purple, hedge
green, brass, stone.
"""
import bpy, bmesh, math, json, sys, random, struct
from pathlib import Path
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[1]
args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
sheet_path = None
if "--sheet" in args:
    i = args.index("--sheet"); sheet_path = Path(args[i + 1])
TRI_BUDGET = 1150  # QA 2026-12-21 landmark diet lock (was 1500)
random.seed(121844)
PAL = dict(wood='8a6a48', wood2='a8845c', darkwood='5f4630', bark='6e5138',
           pale='e8d3a8', cream='fff3d0', paper='fff8e6', amber='ffb84e',
           amber2='ffe6a8', brass='b08a4c', brass2='d9b06a', grass='6f9e4a',
           grass2='9ac25e', hedge='4a7a3e', hedge2='5e9448', gold='d9b84e',
           gold2='e8d078', sky='6ab4d9', sky2='c4e2ee', stone='a89a80',
           stone2='8d8272', stone3='c2b49a', rope='c8a878', berry='6a4a9e',
           berry2='8a6ac0', leaf='5e9448', rose='d98a7a', rose2='eab09a',
           cushion='b85e6a', cushion2='e3c46a', teal='2e7a7a', teal2='3e9a94',
           dark='3a322a', russet='c96a3a', ceramic='7ab0c9', plum='7a4a7e',
           frog='6fae4e', frog2='9ac25e', ink='2e3450', white='ffffff')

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

def C(p, r1, r2, h, c, n=7, rot=(0, 0, 0), cap='top'):
    # QA 2026-12-21 landmark tri diet: strip the underside cap the
    # fixed above-camera (2.5D) never sees; sideways-rotated cones
    # keep both caps (ends face the camera). cap='none' (via L)
    # strips both buried/jointed ends.
    n = min(n, 8)  # segment cap: hero discs/barrels 9-12 -> 8 (octagon read kept)
    bpy.ops.mesh.primitive_cone_add(vertices=n, radius1=r1, radius2=r2, depth=h, location=p, rotation=rot)
    o = bpy.context.object
    if cap != 'both' and rot[0] == 0 and rot[1] == 0:
        bm = bmesh.new(); bm.from_mesh(o.data)
        drop = [f for f in bm.faces if abs(f.normal.z) > 0.99
                and (cap == 'none' or f.calc_center_median().z < 0)]
        bmesh.ops.delete(bm, geom=drop, context='FACES_ONLY')
        bm.to_mesh(o.data); bm.free()
    return paint(o, c)

def S(p, s, c, detail=0):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=detail, radius=1, location=p)
    o = bpy.context.object; o.scale = s
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return paint(o, c)

def L(a, b, r1, r2, c, n=5):
    a, b = Vector(a), Vector(b); d = b - a
    o = C((a+b)/2, r1, r2, d.length, c, n, cap='none')
    o.rotation_euler = d.to_track_quat('Z', 'Y').to_euler()
    return o

def ring(p, r, t, c, rot=(0, 0, 0), maj=8, mnr=3):
    bpy.ops.mesh.primitive_torus_add(location=p, rotation=rot, major_radius=r, minor_radius=t,
                                     major_segments=min(maj, 10), minor_segments=mnr)
    return paint(bpy.context.object, c)

# ---------------- shared helpers ----------------
def ground(w=2.6, d=1.9):
    for z, r, cc, h in ((.05, w/2, 'grass', .1), (.115, w/2-.32, 'grass2', .05)):
        o = C((0, 0, z), r, r-.1, h, cc, 9)
        o.scale = (1, d/w, 1)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

def tuft(x, y, s=1.0):
    for dx, dy, h, c in ((0, 0, .4, 'grass'), (.1, .05, .32, 'gold2')):
        L((x+dx*s, y+dy*s, .1), (x+(dx+.13)*s, y+dy*s, (.1+h)*s), .032*s, .008*s, c, 4)

def flowers(x, y, n=2):
    for i in range(n):
        a = i*2.1 + x
        fx, fy = x+.15*math.cos(a), y+.12*math.sin(a)
        L((fx, fy, .1), (fx+.03, fy, .32), .015, .011, 'leaf', 4)
        S((fx+.03, fy, .36), (.052, .048, .048), ('rose', 'gold2', 'cream')[i % 3], 0)

def lantern(x, y, z, s=1.0):
    """Lit lantern; z is glass centre. Every chapter ends on a light."""
    C((x, y, z+.29*s), .19*s, .085*s, .16*s, 'brass', 6)
    S((x, y, z+.4*s), (.052*s,)*3, 'brass2', 0)
    S((x, y, z), (.16*s, .14*s, .19*s), 'amber', 0)
    S((x, y-.03*s, z), (.095*s, .085*s, .125*s), 'amber2', 0)
    C((x, y, z-.25*s), .14*s, .105*s, .1*s, 'brass', 6)
    for sx in (-1, 1):
        B((x+sx*.15*s, y, z+.01*s), (.03*s, .03*s, .44*s), 'brass2')

def mug(x, y, z, c):
    C((x, y, z+.08), .08, .065, .16, c, 7)
    C((x, y, z+.165), .065, .065, .015, 'cream', 7)
    ring((x+.095, y, z+.08), .05, .015, c, rot=(0, math.pi/2, 0), maj=7, mnr=3)

def closed_book(x, y, z, w, d, t, cover, rz=0.0, emblem=None):
    """Closed book lying flat; z is centre. Blank cover, optional
    simple flat emblem disc on top (blank centre)."""
    B((x, y, z), (w, d, t), cover, (0, 0, rz))
    B((x+.02, y, z), (w-.07, d-.05, t*.62), 'paper', (0, 0, rz))   # page block
    B((x-w/2+.035, y, z), (.07, d, t*1.04), cover, (0, 0, rz))     # spine
    if emblem:
        C((x, y, z+t/2+.012), .11, .11, .024, emblem, 9)
        C((x, y, z+t/2+.02), .065, .065, .02, 'cream', 9)

def frog_motif(x, y, z, s=1.0):
    """Flat simple frog picture on a page (front face, -Y)."""
    S((x, y, z), (.17*s, .03, .14*s), 'frog', 0)
    S((x, y-.015, z-.05*s), (.11*s, .025, .08*s), 'cream', 0)      # belly
    for sx in (-1, 1):
        S((x+sx*.1*s, y-.01, z+.15*s), (.055*s, .03, .055*s), 'frog2', 0)
        S((x+sx*.1*s, y-.035, z+.16*s), (.028*s, .02, .028*s), 'dark', 0)
        S((x+sx*.19*s, y-.01, z-.12*s), (.07*s, .025, .045*s), 'frog', 0)  # feet
    S((x-.13*s, y-.02, z+.02*s), (.04*s, .02, .035*s), 'rose2', 0)  # cheeks
    S((x+.13*s, y-.02, z+.02*s), (.04*s, .02, .035*s), 'rose2', 0)

def lantern_motif(x, y, z, s=1.0):
    S((x, y, z), (.12*s, .03, .15*s), 'amber', 0)
    S((x, y-.02, z), (.07*s, .025, .09*s), 'amber2', 0)
    B((x, y, z+.19*s), (.2*s, .035, .07*s), 'brass')
    B((x, y, z-.19*s), (.16*s, .035, .06*s), 'brass')
    L((x, y, z+.22*s), (x, y, z+.32*s), .014*s, .014*s, 'rope', 4)

def tree_motif(x, y, z, s=1.0):
    B((x, y, z-.18*s), (.09*s, .035, .34*s), 'bark')
    L((x, y, z-.05*s), (x-.16*s, y, z+.12*s), .03*s, .02*s, 'bark', 4)
    L((x, y, z-.02*s), (x+.16*s, y, z+.14*s), .03*s, .02*s, 'bark', 4)
    for dx, dz, r, c in ((0, .3, .24, 'hedge2'), (-.2, .14, .17, 'hedge'),
                         (.2, .16, .18, 'grass2'), (0, .12, .19, 'leaf')):
        S((x+dx*s, y, z+dz*s), (r*s, .035, r*.9*s), c, 0)
    for dx, dz in ((-.12, .22), (.14, .3), (.05, .08)):
        S((x+dx*s, y-.03, z+dz*s), (.035*s, .02, .035*s), 'rose', 0)  # blossom dots

def open_book_upright(x, y, z, w=1.3, h=0.95, cover='teal', motifs=(None, None)):
    """Open book facing camera (-Y), spine vertical, pages swung a
    little. z is page centre. Motifs: None/'frog'/'lantern'/'tree'."""
    pw = w/2
    for sx, motif in ((-1, motifs[0]), (1, motifs[1])):
        ang = sx*math.radians(14)
        cx = x + sx*pw*.48
        cy = y + .055
        B((cx, cy+.035, z), (pw+.07, .035, h+.07), cover, (0, 0, ang))       # cover
        B((cx, cy, z), (pw, .045, h), 'paper', (0, 0, ang))                 # page
        B((cx, cy-.028, z), (pw-.14, .015, h-.16), 'cream', (0, 0, ang))    # inner page
        if motif:
            mx = cx - math.sin(ang)*0  # motif centred on page, front face
            my = cy - .055
            {'frog': frog_motif, 'lantern': lantern_motif,
             'tree': tree_motif}[motif](mx, my, z, 1.05)
    B((x, y+.07, z), (.09, .09, h+.08), cover)                              # spine
    # ribbon bookmark hanging from the spine foot
    B((x+.05, y-.02, z-h/2-.14), (.07, .02, .3), 'cushion', (0, 0, .1))
    B((x+.09, y-.02, z-h/2-.3), (.07, .02, .08), 'gold2', (0, 0, .1))

# ---------------- Picture Book kit ----------------
def open_picture_book_stand():
    ground(2.7, 2.0)
    # HERO: big open picture book on a wooden stand -- frog picture
    # on the left page, lantern picture on the right, both simple
    # cozy motifs. Nothing else is drawn; no mystery answered.
    for sx in (-1, 1):
        L((sx*.58, -.18, .08), (sx*.34, .24, 1.32), .05, .04, 'wood2', 6)
        L((sx*.58, .5, .08), (sx*.34, .24, 1.32), .045, .036, 'wood', 6)
        C((sx*.58, -.18, .12), .19, .145, .18, 'stone3', 8)
    B((0, .02, .72), (1.42, .13, .1), 'darkwood')              # book ledge
    B((0, .3, .42), (1.1, .08, .08), 'wood')                   # stretcher
    open_book_upright(0, .06, 1.28, w=1.34, h=1.0, cover='teal',
                      motifs=('frog', 'lantern'))
    lantern(1.02, -.52, .44, .95)
    C((1.02, -.52, .13), .23, .18, .1, 'stone2', 9)
    closed_book(-1.0, -.5, .2, .62, .46, .11, 'rose', rz=.25)
    flowers(-1.12, .55); tuft(1.18, .6, .85)

def closed_picture_book_stack():
    ground(2.5, 1.9)
    # stack of four closed picture books, varied covers, blank-centre
    # emblem on top, ribbon spilling out, spectacles resting on top.
    specs = [(.95, .7, .15, 'plum', .06), (.88, .65, .14, 'teal', -.1),
             (.8, .6, .13, 'russet', .14), (.72, .54, .12, 'sky', -.05)]
    z = .14
    for w, d, t, c, rz in specs:
        closed_book(-.15, .05, z+t/2, w, d, t, c, rz=rz)
        z += t
    C((-.15, .05, z+.015), .13, .13, .03, 'gold', 9)          # emblem ring
    C((-.15, .05, z+.025), .08, .08, .025, 'cream', 9)        # blank centre
    B((.28, -.28, z-.18), (.08, .02, .42), 'cushion', (math.radians(24), 0, -.2))  # ribbon
    for sx in (-1, 1):                                         # spectacles
        ring((-.15+sx*.15, -.42, z+.06), .1, .017, 'brass',
             rot=(math.radians(80), 0, 0), maj=8, mnr=3)
    L((-.23, -.44, z+.1), (-.07, -.44, z+.1), .013, .013, 'brass', 4)
    lantern(.85, -.48, .44, .95)
    C((.85, -.48, .13), .23, .18, .1, 'stone3', 9)
    mug(.78, .45, .14, 'ceramic')
    flowers(-1.0, -.6); tuft(1.05, .62, .85)

def page_turning_lectern():
    ground(2.6, 2.0)
    # tall lectern, open book with one page caught mid-turn (three
    # curved segments), tassel cord, lit lantern on the side arm.
    C((0, .15, .16), .42, .33, .26, 'stone2', 9)
    L((0, .15, .2), (0, .15, 1.18), .075, .06, 'darkwood', 8)
    ring((0, .15, .68), .095, .028, 'brass', maj=9, mnr=3)
    B((0, .05, 1.24), (1.3, .1, .09), 'darkwood')              # ledge
    for sx in (-1, 1):
        L((sx*.52, .2, .92), (sx*.52, .12, 1.22), .032, .026, 'wood', 5)
    open_book_upright(-.08, .1, 1.78, w=1.16, h=.88, cover='russet',
                      motifs=(None, 'tree'))
    # page mid-turn: three cream segments arcing over the spine
    for i, (dx, dy, dz, rz) in enumerate(((.1, -.06, .1, -.5), (.3, -.2, .22, -1.0),
                                          (.48, -.24, .05, -1.45))):
        B((-.08+dx, .02+dy, 1.82+dz), (.42, .018, .78), 'paper' if i % 2 else 'cream',
          (0, 0, rz))
    L((.42, .12, 1.2), (.5, .02, .82), .016, .016, 'gold', 4)  # tassel cord
    C((.5, .02, .72), .055, .02, .18, 'gold2', 7)
    L((0, .15, 1.05), (.78, -.1, 1.18), .032, .026, 'darkwood', 5)  # side arm
    L((.78, -.1, 1.18), (.78, -.1, 1.02), .014, .014, 'rope', 4)
    lantern(.78, -.1, .66, .9)
    flowers(-1.05, -.6); tuft(1.12, .6, .85)

def story_circle_rug():
    ground(3.2, 2.4)
    # round story rug in woven rings, cushions around it, open book
    # on a low stand in the middle, two small lit lanterns.
    for r, c, z in ((1.28, 'teal', .16), (1.08, 'cream', .185), (.86, 'rose', .21),
                    (.62, 'gold2', .235), (.4, 'teal2', .26)):
        C((0, 0, z), r, r, .05, c, 9)
    for i in range(6):                                         # cushion ring
        a = i*math.tau/6 + .3
        x, y = 1.42*math.cos(a), 1.05*math.sin(a)
        B((x, y, .24), (.52, .44, .16), ('cushion', 'cushion2', 'teal2')[i % 3],
          (0, 0, -a+math.pi/2))
    B((0, .12, .42), (.7, .1, .08), 'darkwood')                # low stand ledge
    for sx in (-1, 1):
        L((sx*.3, .3, .14), (sx*.3, .16, .44), .035, .028, 'wood', 5)
        L((sx*.3, -.08, .14), (sx*.3, .1, .44), .035, .028, 'wood2', 5)
    open_book_upright(0, .08, .78, w=.92, h=.66, cover='plum',
                      motifs=('lantern', None))
    lantern(-1.32, -.72, .4, .85); lantern(1.32, -.72, .4, .85)
    tuft(-1.45, .78, .8); flowers(1.45, .8)

def cushion_ring_seat():
    ground(3.1, 2.3)
    # circular padded bench in segments around a low round table
    # with an open book and a basket of closed books beside it.
    for i in range(8):
        a = i*math.tau/8
        x, y = 1.18*math.cos(a), .9*math.sin(a)
        B((x, y, .27), (.72, .36, .22), 'wood' if i % 2 else 'wood2', (0, 0, -a+math.pi/2))
        B((x, y, .43), (.68, .34, .12), ('cushion', 'teal2', 'cushion2', 'rose')[i % 4],
          (0, 0, -a+math.pi/2))
    C((0, 0, .52), .52, .47, .08, 'wood2', 9)                 # low table
    C((0, 0, .3), .1, .14, .4, 'darkwood', 8)
    B((-.05, .02, .62), (.66, .48, .05), 'paper', (0, 0, .12))  # open spread flat
    B((-.05, .02, .65), (.58, .42, .02), 'cream', (0, 0, .12))
    L((-.05, -.2, .66), (-.05, .24, .66), .014, .014, 'cream', 4)
    mug(.34, -.3, .56, 'rose')
    # book basket
    C((1.28, .62, .3), .34, .26, .38, 'rope', 9)
    ring((1.28, .62, .5), .33, .04, 'wood2', maj=9, mnr=3)
    closed_book(1.22, .6, .56, .5, .38, .09, 'teal', rz=.3)
    closed_book(1.36, .66, .64, .44, .34, .08, 'gold', rz=-.2)
    lantern(-1.3, .68, .42, .9)
    C((-1.3, .68, .13), .22, .17, .1, 'stone3', 9)
    flowers(-1.35, -.75)

def lantern_reading_post():
    ground(2.5, 1.9)
    # reading post: lit lantern on a curved arm over a small shelf
    # holding an open book, blank hanging sign, cushion stool below.
    C((-.35, .2, .16), .4, .31, .26, 'stone2', 9)
    L((-.35, .2, .2), (-.35, .2, 2.3), .07, .055, 'darkwood', 8)
    ring((-.35, .2, 1.2), .09, .027, 'rope', maj=9, mnr=3)
    L((-.35, .2, 2.24), (.28, .05, 2.42), .04, .033, 'darkwood', 6)   # arm
    L((-.35, .2, 1.86), (.14, .08, 2.36), .028, .022, 'wood', 5)
    L((.28, .05, 2.42), (.28, .05, 2.24), .014, .014, 'rope', 4)
    lantern(.28, .05, 1.88, 1.05)
    S((-.35, .2, 2.42), (.075,)*3, 'brass2', 0)
    B((.18, .1, 1.02), (1.05, .55, .08), 'wood2')              # reading shelf
    for sx in (-1, 1):
        L((-.35, .2, .72), (.18+sx*.42, .1, .98), .03, .024, 'wood', 5)
    open_book_upright(.3, .16, 1.38, w=.88, h=.62, cover='sky',
                      motifs=('frog', None))
    # blank hanging sign under the arm
    for sx in (-1, 1):
        L((-.35+sx*.22, .12, 2.1), (-.35+sx*.22, .12, 1.94), .011, .011, 'rope', 4)
    B((-.35, .12, 1.76), (.58, .04, .36), 'pale')
    B((-.35, .09, 1.76), (.46, .02, .26), 'cream')             # blank sign face
    C((.42, -.62, .48), .34, .3, .13, 'cushion2', 9)          # stool
    for i in range(3):
        a = i*math.tau/3 + .4
        L((.42+.24*math.cos(a), -.62+.2*math.sin(a), .08),
          (.42+.18*math.cos(a), -.62+.15*math.sin(a), .43), .034, .028, 'darkwood', 5)
    flowers(-1.05, -.6); tuft(1.08, .62, .85)

def bookmark_ribbon_stand():
    ground(2.5, 1.9)
    # stand hung with bookmark ribbons in many colours, tassels and
    # blank tags, a closed book at its foot, lit lantern beside it.
    for sx in (-1, 1):
        L((sx*.72, .25, .08), (sx*.72, .25, 1.78), .05, .042, 'darkwood', 7)
        C((sx*.72, .25, .13), .24, .18, .2, 'stone2', 8)
    L((-.82, .25, 1.74), (.82, .25, 1.74), .04, .04, 'darkwood', 6)
    L((-.82, .25, 1.06), (.82, .25, 1.06), .032, .032, 'wood', 6)
    cols = ('cushion', 'teal2', 'gold', 'plum', 'sky', 'russet', 'rose')
    for i, c in enumerate(cols):
        x = -.63 + i*.21
        ln = .62 + .16*((i*37) % 3)/2
        B((x, .16, 1.74-ln/2), (.11, .022, ln), c, (math.radians(4), 0, .04*((i % 3)-1)))
        C((x, .13, 1.74-ln-.07), .045, .016, .15, 'gold2', 6)  # tassel
        if i % 2 == 0:                                         # blank tag
            B((x+.09, .13, 1.5), (.13, .018, .18), 'cream', (0, 0, .18))
    for i, c in enumerate(('teal', 'cushion2', 'rose')):        # short ribbons, lower bar
        x = -.42 + i*.42
        B((x, .17, .84), (.11, .022, .44), c, (math.radians(4), 0, -.05))
        C((x, .14, .55), .042, .015, .14, 'gold2', 6)
    closed_book(-.45, -.45, .2, .66, .48, .12, 'teal', rz=.2, emblem='gold')
    lantern(.85, -.5, .44, .95)
    C((.85, -.5, .13), .23, .18, .1, 'stone3', 9)
    flowers(-1.05, .55); tuft(1.1, .62, .8)

def inkwell_quill_desk():
    ground(2.8, 2.0)
    # writing desk: blank page on the slope, inkwell, quill resting
    # in it, second quill and blank sheets, lit candle lantern.
    B((0, .1, .9), (1.66, .82, .09), 'wood2', (math.radians(-13), 0, 0))
    B((0, -.3, .76), (1.66, .07, .1), 'darkwood')
    for sx in (-1, 1):
        B((sx*.7, -.26, .4), (.11, .11, .8), 'darkwood')
        B((sx*.7, .46, .48), (.11, .11, .96), 'darkwood')
        B((sx*.7, .1, .2), (.09, .76, .09), 'wood')
    B((0, .1, .28), (1.36, .66, .07), 'wood')
    closed_book(-.3, .12, .4, .72, .5, .12, 'plum', rz=.05)
    B((-.22, .0, 1.0), (.74, .02, .58), 'cream', (math.radians(-13), 0, .03))  # blank page
    B((-.2, -.03, 1.02), (.66, .02, .52), 'paper', (math.radians(-13), 0, -.02))
    # inkwell with quill
    C((.55, .28, 1.02), .11, .085, .14, 'ink', 9)
    C((.55, .28, 1.1), .075, .075, .025, 'dark', 9)
    ring((.55, .28, .97), .105, .02, 'brass', maj=9, mnr=3)
    L((.55, .28, 1.08), (.86, .42, 1.52), .016, .01, 'cream', 4)       # quill shaft
    for i in range(2):                                                 # feather barbs
        t = .45 + i*.2
        fx, fy, fz = .55+.31*t, .28+.14*t, 1.08+.44*t
        S((fx+.07, fy, fz), (.11-.02*i, .02, .07-.012*i), 'white', 0)
        S((fx-.05, fy, fz+.02), (.08-.015*i, .02, .055-.01*i), 'sky2', 0)
    mug(.66, -.22, .82, 'ceramic')
    L((-1.02, -.34, .1), (-1.02, -.34, .74), .04, .033, 'darkwood', 6)
    C((-1.02, -.34, .13), .23, .18, .2, 'stone2', 8)
    lantern(-1.02, -.34, 1.04, .92)
    C((.1, -.76, .48), .33, .29, .12, 'teal2', 9)             # stool
    for i in range(3):
        a = i*math.tau/3 + .5
        L((.1+.23*math.cos(a), -.76+.19*math.sin(a), .08),
          (.1+.17*math.cos(a), -.76+.14*math.sin(a), .44), .034, .028, 'darkwood', 5)
    flowers(1.12, -.58); tuft(-1.22, .6, .85)

def picture_frame_easel():
    ground(2.6, 2.0)
    # easel holding a framed picture-book page with a simple tree
    # picture; paint pots and a brush jar at its foot, lit lantern.
    for sx in (-1, 1):
        L((sx*.6, -.16, .08), (sx*.28, .26, 2.0), .048, .038, 'wood2', 6)
        L((sx*.6, .52, .08), (sx*.28, .26, 2.0), .043, .034, 'wood', 6)
        C((sx*.6, -.16, .12), .19, .145, .18, 'stone3', 8)
    B((0, .08, .74), (1.44, .12, .1), 'darkwood')              # ledge
    B((0, .15, 1.9), (1.24, .09, .1), 'darkwood')
    B((0, .07, 1.34), (1.22, .07, 1.12), 'brass2', (math.radians(8), 0, 0))   # frame
    B((0, .02, 1.34), (1.02, .04, .92), 'paper', (math.radians(8), 0, 0))     # page
    tree_motif(0, -.03, 1.3, 1.25)
    S((.34, -.03, 1.66), (.09, .03, .09), 'gold2', 0)          # plain sun dot
    for i, (x, c) in enumerate(((-.52, 'rose'), (-.3, 'sky'), (-.08, 'gold'))):
        C((x, -.42, .24), .1, .08, .16, 'ceramic', 8)          # paint pots
        C((x, -.42, .33), .082, .082, .025, c, 8)
    C((.42, -.42, .28), .11, .09, .24, 'teal', 8)              # brush jar
    for i, dx in enumerate((-.04, .05)):
        L((.42+dx, -.42, .38), (.42+dx*2.4, -.46, .78), .014, .011, 'wood2', 4)
        C((.42+dx*2.4, -.46, .82), .028, .012, .09, ('rose', 'sky', 'gold')[i], 5)
    lantern(1.0, -.52, .44, .92)
    C((1.0, -.52, .13), .22, .17, .1, 'stone2', 9)
    flowers(-1.08, -.58); tuft(1.15, .6, .85)

def chorling_story_perch():
    ground(2.9, 2.1)
    # open story perch: branch arch with nest bowl and small lit
    # hanging lanterns over an open picture book -- Chorlings listen
    # freely, never caged: no door, no bars, open perches only.
    for sx in (-1, 1):
        L((sx*1.0, .3, .05), (sx*.92, .3, 1.5), .065, .052, 'bark', 7)
        C((sx*1.0, .3, .14), .28, .21, .24, 'stone2', 8)
        L((sx*.92, .3, 1.48), (sx*.45, .26, 2.02), .05, .038, 'wood', 6)
        L((sx*.45, .26, 2.02), (sx*.05, .24, 2.16), .038, .032, 'wood2', 6)
    L((-1.28, -.02, 1.34), (-.94, .26, 1.28), .038, .026, 'wood2', 6)  # side perch
    C((-1.24, -.04, 1.38), .19, .125, .12, 'rose', 9)          # nest bowl
    ring((-1.24, -.04, 1.46), .17, .042, 'gold2', maj=8, mnr=3)
    S((-1.24, -.04, 1.5), (.1, .085, .07), 'amber', 0)         # warm song-light resting
    S((-1.24, -.08, 1.52), (.055, .05, .045), 'amber2', 0)
    for i, t in enumerate((.18, .5, .82)):                     # mini lanterns on arch
        x = -.92 + 1.84*t
        z = 1.62 + .56*math.sin(t*math.pi)
        L((x, .2, z), (x, .16, z-.18), .011, .011, 'rope', 4)
        C((x, .14, z-.25), .12, .055, .1, 'brass', 7)
        S((x, .14, z-.4), (.1, .09, .12), 'amber', 0)
        C((x, .14, z-.55), .09, .068, .065, 'brass', 7)
    # open swing perch in the middle
    for sx in (-1, 1):
        L((sx*.22, .22, 2.1), (sx*.22, .22, 1.52), .013, .013, 'rope', 4)
    L((-.3, .22, 1.5), (.3, .22, 1.5), .033, .028, 'wood2', 6)
    S((0, .22, 1.58), (.2, .15, .085), 'cushion2', 0)
    # open book on a low stand below, frog page facing up-front
    B((0, -.32, .4), (.78, .1, .08), 'darkwood')
    for sx in (-1, 1):
        L((sx*.32, -.14, .12), (sx*.32, -.3, .42), .034, .027, 'wood', 5)
        L((sx*.32, -.56, .12), (sx*.32, -.36, .42), .034, .027, 'wood2', 5)
    open_book_upright(0, -.3, .74, w=.94, h=.62, cover='teal2',
                      motifs=('frog', None))
    C((.78, -.62, .2), .23, .14, .15, 'teal', 9)              # berry dish
    for i in range(5):
        a = i*1.4
        S((.78+.09*math.cos(a), -.62+.09*math.sin(a), .31), (.052,)*3, 'berry2', 0)
    tuft(1.32, .62, .85); flowers(-1.35, .6)

def dewberry_snack_bowl_table():
    ground(2.7, 2.1)
    # small round story-time table: heaped dewberry bowl, mugs, an
    # open blank book, two stools and a lit lantern on the table.
    C((0, 0, .84), .74, .68, .09, 'wood2', 9)
    ring((0, 0, .8), .7, .033, 'darkwood', maj=9, mnr=3)
    C((0, 0, .44), .12, .16, .74, 'darkwood', 8)
    C((0, 0, .14), .4, .32, .14, 'wood', 9)
    C((-.3, -.18, .98), .36, .2, .19, 'ceramic', 9)           # dewberry bowl
    ring((-.3, -.18, 1.08), .35, .038, 'sky2', maj=9, mnr=3)
    for i in range(8):
        a = i*2.4; r = .09 + .14*((i*37) % 3)/2
        S((-.3+r*math.cos(a), -.18+r*math.sin(a)*.8, 1.13+.045*((i*53) % 2)),
          (.08, .075, .075), 'berry' if i % 2 else 'berry2', 0)
    S((-.3, -.18, 1.22), (.095, .085, .085), 'berry2', 0)
    for i in range(3):
        a = i*2.1 + .4
        S((-.3+.27*math.cos(a), -.18+.21*math.sin(a), 1.11), (.1, .065, .042), 'leaf', 0)
    B((.34, .22, .92), (.62, .44, .05), 'paper', (0, 0, -.14))  # open blank spread
    B((.34, .22, .95), (.54, .38, .02), 'cream', (0, 0, -.14))
    L((.34, .03, .96), (.34, .41, .96), .013, .013, 'cream', 4)
    mug(.48, -.42, .88, 'rose')
    lantern(-.58, .42, 1.14, .78)
    for sx, c in ((-1, 'cushion'), (1, 'teal2')):
        C((sx*1.05, -.2, .5), .34, .29, .13, c, 9)
        C((sx*1.05, -.2, .42), .3, .28, .06, 'wood2', 9)
        for i in range(3):
            a = i*math.tau/3 + sx
            L((sx*1.05+.24*math.cos(a), -.2+.2*math.sin(a), .08),
              (sx*1.05+.18*math.cos(a), -.2+.15*math.sin(a), .4), .034, .028, 'darkwood', 5)
    flowers(-1.18, .62); tuft(1.22, .66, .85)

def garden_wall_story_gate_miniature():
    ground(2.7, 2.0)
    # tabletop miniature of the garden wall and its open gate, as it
    # appears in the picture book: low wall, hedge puffs, tiny open
    # gate, tiny lantern and tree on a wooden plinth. A model, a
    # story prop -- it says nothing about who built the real wall.
    B((0, .05, .3), (2.2, 1.25, .34), 'wood2')                 # plinth
    B((0, .05, .5), (2.3, 1.35, .08), 'darkwood')
    B((0, .05, .57), (2.05, 1.12, .07), 'grass2')              # model lawn
    for sx in (-1, 1):
        cx = sx*.68
        B((cx, .28, .82), (.92, .24, .42), 'stone')            # miniature wall
        B((cx, .28, 1.05), (.98, .3, .07), 'stone3')
        for i in range(3):
            S((cx-.3+i*.3, .3, 1.2), (.2, .18, .16), 'hedge' if i % 2 else 'hedge2', 0)
        B((sx*.24, .28, .88), (.13, .22, .62), 'stone3')       # gate post
        S((sx*.24, .28, 1.27), (.09, .085, .09), 'stone', 0)
    # tiny gate swung open
    ang = math.radians(50)
    for i in range(3):
        t = .1 + i*.13
        B((-.24 - t*math.cos(ang), .28 - t*math.sin(ang), .86),
          (.09, .03, .48), 'pale' if i % 2 else 'wood2', (0, 0, -ang))
    for z in (.7, 1.02):
        B((-.24-.2*math.cos(ang), .28-.2*math.sin(ang), z),
          (.52, .032, .07), 'pale', (0, 0, -ang))
    for i, (x, y) in enumerate(((0, -.05), (.04, -.34))):      # tiny stepping stones
        C((x, y, .62), .15-i*.02, .13-i*.02, .04, 'stone3', 8)
    # tiny tree + tiny lit lantern on the model
    L((.82, -.28, .6), (.82, -.28, 1.12), .045, .035, 'bark', 6)
    S((.82, -.28, 1.32), (.3, .27, .28), 'hedge2', 0)
    S((.62, -.3, 1.16), (.2, .18, .18), 'hedge', 0)
    S((1.0, -.26, 1.18), (.19, .17, .17), 'grass2', 0)
    lantern(-.82, -.32, .86, .62)
    C((-.82, -.32, .62), .14, .11, .07, 'stone2', 8)
    # real-scale closed book + mug beside the plinth for scale
    closed_book(-1.02, -.62, .19, .6, .44, .11, 'plum', rz=.3)
    mug(1.05, -.6, .14, 'ceramic')
    flowers(1.15, .62); tuft(-1.2, .6, .8)

PROPS = [('open_picture_book_stand', open_picture_book_stand, "Open picture book on a wooden stand (hero): teal cover, simple frog picture on the left page and lantern picture on the right, ribbon bookmark, closed book and lit lantern beside it"),
         ('closed_picture_book_stack', closed_picture_book_stack, 'Closed picture book stack: four books in plum, teal, russet and sky covers, blank-centre gold emblem on top, ribbon spilling out, spectacles resting on top, lit lantern and mug beside it'),
         ('page_turning_lectern', page_turning_lectern, 'Page-turning lectern: tall stone-based lectern with a russet open book (tree picture page), one cream page caught mid-turn in three curved segments, gold tassel and a lit lantern on the side arm'),
         ('story_circle_rug', story_circle_rug, 'Story circle rug: round woven rug in teal, cream, rose and gold rings, six cushions around it, open plum picture book on a low stand in the middle, two lit lanterns'),
         ('cushion_ring_seat', cushion_ring_seat, 'Cushion ring seat: circular padded bench in eight coloured segments around a low round table with an open blank spread and mug, basket of closed books and a lit lantern beside it'),
         ('lantern_reading_post', lantern_reading_post, 'Lantern reading post: tall post with a lit lantern on a curved arm over a reading shelf holding an open sky-blue book (frog page), blank hanging sign and a cushioned stool below'),
         ('bookmark_ribbon_stand', bookmark_ribbon_stand, 'Bookmark ribbon stand: two bars hung with coloured bookmark ribbons, gold tassels and blank tags, closed teal book with blank-centre emblem at its foot, lit lantern beside it'),
         ('inkwell_quill_desk', inkwell_quill_desk, 'Inkwell and quill desk: sloped writing desk with a blank page, inkwell with a white quill resting in it, closed plum book below, mug, cushioned stool and lit candle lantern beside it'),
         ('picture_frame_easel', picture_frame_easel, 'Picture frame easel: wooden easel holding a brass-framed picture-book page with a simple tree picture and plain sun dot, paint pots and brush jar at its foot, lit lantern beside it'),
         ('chorling_story_perch', chorling_story_perch, 'Chorling story perch: open branch arch with nest bowl, warm song-light resting, three small lit hanging lanterns and an open swing perch over an open picture book, berry dish below, never caged'),
         ('dewberry_snack_bowl_table', dewberry_snack_bowl_table, 'Dewberry snack bowl table: round pedestal table with a heaped bowl of purple dewberries, open blank spread, mug, two cushioned stools and a lit lantern on the table'),
         ('garden_wall_story_gate_miniature', garden_wall_story_gate_miniature, 'Garden-wall story gate miniature: tabletop model on a wooden plinth of the low garden wall with hedge puffs, tiny gate swung open, stepping stones, tiny tree and lit lantern, closed book and mug beside it for scale')]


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
    for old in list(bpy.data.materials):
        if old.name.startswith(mat_name): bpy.data.materials.remove(old)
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
kit, mat = 'picture_book', 'PictureBookVertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_picture_book.py',
         tri_budget=TRI_BUDGET, props=rows), indent=2) + '\n')
print('DONE', len(all_rows), flush=True)

# Pack to tools/pack_kit_glbs.py format (quantized int8 normals,
# ubyte COLOR_0, no UVs) so reruns stay lean without gltfpack.
def pack_glb(path):
    d = path.read_bytes()
    clen, = struct.unpack_from('<I', d, 12)
    g = json.loads(d[20:20+clen])
    blen, = struct.unpack_from('<I', d, 20+clen)
    buf = d[28+clen:28+clen+blen]
    prim = g['meshes'][0]['primitives'][0]
    def acc(name):
        a = g['accessors'][prim['attributes'][name]] if name != 'indices' else g['accessors'][prim['indices']]
        bv = g['bufferViews'][a['bufferView']]
        off = bv.get('byteOffset', 0) + a.get('byteOffset', 0)
        return a, buf[off:off+bv['byteLength']]
    pa, pos = acc('POSITION'); na, nrm = acc('NORMAL')
    ca, col = acc('COLOR_0'); ia, idx = acc('indices')
    n = pa['count']
    nf = struct.unpack('<%df' % (n*3), nrm[:n*12])
    nq = bytearray()
    for i in range(n):
        for v in nf[i*3:i*3+3]:
            nq.append(max(-127, min(127, round(v*127))) & 0xff)
        nq.append(0)
    cf = struct.unpack('<%df' % (n*3), col[:n*12])
    cq = bytearray()
    for i in range(n):
        for v in cf[i*3:i*3+3]:
            cq.append(max(0, min(255, round(v*255))))
        cq.append(255)
    parts = [(pos[:n*12], 34962, 12), (bytes(nq), 34962, 4),
             (bytes(cq), 34962, 4), (idx, 34963, None)]
    newbuf = bytearray(); views = []
    for data, target, stride in parts:
        view = {'buffer': 0, 'byteOffset': len(newbuf),
                'byteLength': len(data), 'target': target}
        if stride: view['byteStride'] = stride
        views.append(view); newbuf += data
        while len(newbuf) % 4: newbuf.append(0)
    g['bufferViews'] = views
    g['accessors'] = [
        {'bufferView': 0, 'byteOffset': 0, 'componentType': 5126,
         'count': n, 'type': 'VEC3', 'min': pa['min'], 'max': pa['max']},
        {'bufferView': 1, 'byteOffset': 0, 'componentType': 5120,
         'count': n, 'type': 'VEC3', 'normalized': True},
        {'bufferView': 2, 'byteOffset': 0, 'componentType': 5121,
         'count': n, 'type': 'VEC4', 'normalized': True},
        {'bufferView': 3, 'byteOffset': 0, 'componentType': ia['componentType'],
         'count': ia['count'], 'type': 'SCALAR'}]
    prim['attributes'] = {'POSITION': 0, 'NORMAL': 1, 'COLOR_0': 2}
    prim['indices'] = 3
    g['buffers'] = [{'byteLength': len(newbuf)}]
    js = json.dumps(g, separators=(',', ':')).encode()
    js += b' ' * ((4 - len(js) % 4) % 4)
    path.write_bytes(struct.pack('<III', 0x46546C67, 2,
                     12+8+len(js)+8+len(newbuf))
                     + struct.pack('<II', len(js), 0x4E4F534A) + js
                     + struct.pack('<II', len(newbuf), 0x004E4942)
                     + bytes(newbuf))
    return path.stat().st_size


for row in rows:
    row['bytes'] = pack_glb(out / (row['id'] + '.glb'))
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_picture_book.py',
         tri_budget=TRI_BUDGET, props=rows), indent=2) + '\n')
print('PACKED avg_bytes', sum(r['bytes'] for r in rows)//len(rows),
      'avg_tris', sum(r['tris'] for r in rows)//len(rows), flush=True)

if sheet_path:
    clear(); sheet_path.parent.mkdir(parents=True, exist_ok=True)
    for i, row in enumerate(all_rows):
        bpy.ops.import_scene.gltf(filepath=str(ROOT / 'art/models' / row['kit'] / (row['id'] + '.glb')))
        for ob in bpy.context.selected_objects:
            if ob.parent is None:
                ob.location = ((i % 4) * 5.6 - 8.4, -(i // 4) * 7.2 + 7.2, 0)
    bpy.ops.mesh.primitive_plane_add(size=80, location=(0, 0, -.01))
    pl = bpy.context.object; pm = bpy.data.materials.new('g'); pm.use_nodes = True
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.32, .26, .2, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.42, .36, .3, 1); sc.world = w
    sun = bpy.data.lights.new('s', 'SUN'); sun.energy = 3.5
    so = bpy.data.objects.new('s', sun); so.rotation_euler = (math.radians(50), 0, math.radians(-30))
    sc.collection.objects.link(so)
    cam = bpy.data.cameras.new('c'); cam.type = 'ORTHO'; cam.ortho_scale = 24.5
    co = bpy.data.objects.new('c', cam); co.location = (0, -28, 16)
    co.rotation_euler = (math.radians(62), 0, 0); sc.collection.objects.link(co); sc.camera = co
    sc.render.engine = 'CYCLES'; sc.cycles.samples = 8; sc.cycles.device = 'CPU'
    sc.render.resolution_x = 1900; sc.render.resolution_y = 1425
    sc.render.filepath = str(sheet_path); bpy.ops.render.render(write_still=True)
    print('SHEET', sheet_path, flush=True)
