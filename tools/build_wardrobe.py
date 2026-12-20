"""Wardrobe kit (Chimecross/Lebellia dressing rooms & market stalls). Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_wardrobe.py -- [--sheet /abs/sheet.png]
Writes art/models/wardrobe/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE vertex-colour material.
Lore: cozy garments and gear on stands/racks for dressing rooms and market
stalls -- bell-trim cloaks, wide-brim hats, scarves, boots, gloves, aprons,
festival sashes, rain capes, mittens, belts and shawls, plus an open
Chorling-sized tiny cloak perch-stand (open perch, never caged). Cozy
storybook, never grim, no species-coded villains, no mystery answered.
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
random.seed(7311)
PAL = dict(moss='5c8a52', moss2='7aa864', fleck='d8f0a0',
           wood='6b4a30', darkwood='4c3420', palewood='a8885c', bark='5c4230',
           stone='8a8f88', cream='f0e8d0', brass='b08a4c', copper='b4703c',
           red='c45c4c', rust='b45a38', plum='7a4a6c', berry='7a4a9c',
           teal='3f8a7a', sky='7aa8c4', rain='5c8ab4', rain2='8cc0dc',
           mustard='d8a83c', amber='f0a83c', amber2='ffcf7a', pink='f0b8c8',
           pink2='e088a8', cushion='c46a7a', cushion2='e098a8', leaf='5c9a4c',
           leaf2='86c468', leather='8a5c38', leather2='6b4226', clay='b47a58',
           sage='9ab48a', lilac='b49ac4', denim='5c6e9c', wine='8c3f4c',
           straw='e0c078', cloud='f4f0e4', charcoal='4c5258')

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

def rug(c='cushion', c2='cream', r=.95):
    C((0, 0, .035), r, r*.94, .07, c, 12)
    C((0, 0, .075), r*.78, r*.74, .03, c2, 11)
    C((0, 0, .09), r*.55, r*.52, .02, c, 10)

def hanger(cx, cy, cz, w=.26):
    L((cx, cy, cz), (cx, cy, cz+.1), .012, .01, 'darkwood', 4)
    L((cx-w, cy, cz-.12), (cx, cy, cz), .014, .014, 'palewood', 4)
    L((cx, cy, cz), (cx+w, cy, cz-.12), .014, .014, 'palewood', 4)

def cloak(cx, cy, top, col, trim, w=.34, h=1.05, bells=True):
    # trapezoid cloak body, hood, clasp, bell trim along the hem
    poly([(cx-w*.55, cy, top), (cx+w*.55, cy, top), (cx+w, cy, top-h),
          (cx+w*.4, cy, top-h-.06), (cx, cy, top-h), (cx-w*.4, cy, top-h-.06),
          (cx-w, cy, top-h)], col, thick=.07)
    S((cx, cy+.02, top+.1), (w*.52, .13, .17), col, 1)          # hood
    S((cx, cy-.09, top+.08), (w*.34, .07, .12), 'cream', 0)     # hood lining
    S((cx, cy-.06, top-.06), (.045, .03, .045), 'brass', 0)     # clasp
    L((cx, cy-.05, top-.1), (cx, cy-.05, top-h+.08), .012, .012, trim, 4)  # front seam
    if bells:
        for i in range(5):
            x = cx - w*.8 + i*w*.4
            S((x, cy-.04, top-h-.02), (.035, .03, .04), 'brass', 0)

def hat(cx, cy, cz, col, band, r=.3, tilt=0.0):
    C((cx, cy, cz), r, r*.92, .045, col, 11, (tilt, 0, 0))       # wide brim
    S((cx, cy, cz+.09), (r*.55, r*.52, .13), col, 1)            # crown
    ring((cx, cy, cz+.035), r*.56, .028, band, maj=10, mnr=3)    # hat band
    S((cx+r*.5, cy-.06, cz+.07), (.05, .04, .05), band, 0)      # band knot/flower

def scarf(cx, cy, top, col, stripe, h=.85, w=.11):
    poly([(cx-w, cy, top), (cx+w, cy, top), (cx+w*.85, cy, top-h),
          (cx-w*.85, cy, top-h)], col, thick=.035)
    for t in (.25, .55, .82):
        B((cx, cy-.01, top-h*t), (w*1.85, .045, .07), stripe)
    for i in range(4):                                            # fringe
        x = cx - w*.7 + i*w*.47
        L((x, cy, top-h), (x, cy, top-h-.09), .008, .006, stripe, 3)

def boot(cx, cy, cz, col, cuff):
    B((cx, cy+.04, cz+.22), (.17, .2, .44), col)                  # leg
    B((cx, cy-.14, cz+.07), (.18, .52, .14), col)                # foot
    B((cx, cy-.38, cz+.07), (.17, .16, .13), col)                # toe
    B((cx, cy+.08, cz+.03), (.17, .1, .07), 'leather2')          # heel
    ring((cx, cy+.04, cz+.45), .115, .032, cuff, maj=7, mnr=3)    # cuff
    B((cx, cy-.12, cz+.3), (.19, .03, .06), 'brass')             # strap buckle band
    B((cx, cy-.16, cz+.015), (.19, .56, .03), 'leather2')        # sole

def glove(cx, cy, cz, col, cuff, flip=1):
    S((cx, cy, cz), (.11, .06, .17), col, 1)                     # palm
    for i in range(3):
        L((cx+(i-1)*.065, cy, cz+.14), (cx+(i-1)*.075, cy, cz+.3), .026, .02, col, 5)
    L((cx+flip*.1, cy, cz+.02), (cx+flip*.18, cy, cz+.14), .028, .02, col, 5)  # thumb
    C((cx, cy, cz-.19), .12, .1, .1, cuff, 8)                    # cuff

def mitten(cx, cy, cz, col, cuff, rotz=0.0):
    S((cx, cy, cz), (.13, .07, .18), col, 1)
    S((cx+.13, cy, cz-.02), (.06, .05, .09), col, 0)             # thumb blob
    B((cx, cy, cz-.2), (.24, .12, .09), cuff, (0, 0, rotz))

def apron(cx, cy, top, col, trim):
    poly([(cx-.13, cy, top), (cx+.13, cy, top), (cx+.3, cy, top-.95),
          (cx-.3, cy, top-.95)], col, thick=.04)                  # skirt
    B((cx, cy-.01, top-.02), (.3, .05, .34), col)                # bib
    L((cx-.12, cy, top+.14), (cx-.12, cy, top+.34), .014, .012, trim, 4)
    L((cx+.12, cy, top+.14), (cx+.12, cy, top+.34), .014, .012, trim, 4)
    B((cx, cy-.045, top-.62), (.3, .03, .22), trim)              # pocket
    B((cx, cy-.04, top-.36), (.56, .03, .06), trim)              # waist tie band
    S((cx+.2, cy-.05, top-.78), (.05, .025, .05), 'pink', 0)     # stitched flower

def sash(cx, cy, top, col, trim, lean=.18):
    poly([(cx-.09, cy, top), (cx+.09, cy, top), (cx+.09+lean, cy, top-.95),
          (cx-.09+lean, cy, top-.95)], col, thick=.035)
    B((cx+lean*.5, cy-.015, top-.48), (.2, .04, .09), trim, (0, 0, -math.atan2(lean, .95)))
    for i in range(4):
        x = cx + lean - .06 + i*.04
        L((x, cy, top-.95), (x, cy, top-1.06), .008, .006, 'brass', 3)  # tassels
    S((cx, cy-.04, top-.05), (.05, .03, .05), 'brass', 0)        # medallion

# ---------------- Wardrobe kit ----------------
def cloak_rack_bell_trim():
    rug('plum', 'cream')
    for sx in (-.72, .72):
        L((sx, .18, .05), (sx, .18, 1.78), .05, .042, 'darkwood', 7)
        L((sx, -.28, .05), (sx, .5, .05), .04, .04, 'darkwood', 5)   # feet
        S((sx, .18, 1.84), (.07,)*3, 'brass', 0)
    L((-.78, .18, 1.72), (.78, .18, 1.72), .035, .035, 'wood', 6)    # rail
    for cx, col, trim in ((-.48, 'teal', 'amber2'), (0, 'wine', 'cream'), (.48, 'denim', 'pink')):
        hanger(cx, .1, 1.66, .2)
        cloak(cx, .06, 1.5, col, trim, w=.3, h=1.02)
    B((0, -.62, .14), (.7, .34, .2), 'palewood')                      # folded spare cloaks crate
    B((-.16, -.62, .3), (.34, .28, .13), 'sage')
    B((.18, -.62, .3), (.3, .26, .13), 'mustard')

def hat_stand_wide_brim():
    rug('sage', 'cream', .85)
    L((0, .1, .05), (0, .1, 1.85), .05, .04, 'darkwood', 7)
    C((0, .1, .09), .42, .34, .12, 'wood', 10)
    S((0, .1, 1.92), (.08,)*3, 'brass', 0)
    spots = [(-.42, -.08, 1.62, 'straw', 'red'), (.44, -.05, 1.5, 'teal', 'amber2'),
             (-.46, .02, 1.08, 'plum', 'pink'), (.46, .05, .96, 'mustard', 'teal'),
             (0, -.32, 1.86, 'wine', 'cream')]
    for x, y, z, col, band in spots:
        L((0, .1, z-.18), (x, y, z-.04), .026, .02, 'palewood', 5)    # peg arm
        hat(x, y, z, col, band, r=.29 if z > 1.2 else .26)
    hat(-.55, -.62, .16, 'sky', 'cream', r=.3)                        # one resting on rug
    S((.62, -.6, .14), (.16, .13, .1), 'pink', 0)                    # hatbox
    C((.62, -.6, .3), .2, .2, .12, 'cushion', 10)
    ring((.62, -.6, .37), .2, .025, 'cream', maj=10, mnr=3)

def scarf_carousel():
    rug('sky', 'cream', .9)
    L((0, .05, .05), (0, .05, 1.8), .045, .038, 'darkwood', 7)
    C((0, .05, .1), .4, .32, .14, 'wood', 10)
    ring((0, .05, 1.68), .52, .032, 'brass', maj=14, mnr=4)          # carousel ring
    ring((0, .05, 1.16), .4, .026, 'palewood', maj=12, mnr=3)
    for i in range(4):
        a = i*math.tau/4 + .4
        L((0, .05, 1.8), (.52*math.cos(a), .05+.52*math.sin(a), 1.68), .018, .014, 'darkwood', 4)
    S((0, .05, 1.88), (.07,)*3, 'amber', 0)
    cols = [('red', 'cream'), ('teal', 'amber2'), ('mustard', 'wine'), ('lilac', 'cream'),
            ('sage', 'pink'), ('denim', 'sky')]
    for i, (col, stripe) in enumerate(cols):
        a = i*math.tau/6 + .25
        x, y = .52*math.cos(a), .05+.52*math.sin(a)
        scarf(x, y, 1.64, col, stripe, h=.78 if i % 2 else .92)
    S((-.68, -.62, .16), (.17, .14, .12), 'pink', 1)                 # yarn balls
    S((-.42, -.72, .14), (.14, .12, .1), 'teal', 1)
    L((-.68, -.62, .24), (-.2, -.8, .06), .01, .008, 'pink2', 3)

def boot_pair_display():
    rug('leather', 'cream')
    for tier, (z, y) in enumerate(((.32, -.32), (.78, .28))):        # two display tiers
        B((0, y, z), (1.6, .52, .09), 'wood')
        B((0, y-.26, z+.02), (1.6, .05, .08), 'darkwood')            # front lip
    for sx in (-.72, .72):
        L((sx, .45, .05), (sx, .45, .82), .045, .04, 'darkwood', 6)
        L((sx, -.45, .05), (sx, -.45, .36), .045, .04, 'darkwood', 6)
    pairs = [(-.52, -.32, .37, 'leather', 'cream'), (0, -.32, .37, 'wine', 'mustard'),
             (.52, -.32, .37, 'teal', 'cream'), (-.38, .28, .83, 'mustard', 'leather2'),
             (.38, .28, .83, 'plum', 'pink')]
    for cx, cy, cz, col, cuff in pairs:
        boot(cx-.13, cy, cz, col, cuff); boot(cx+.13, cy, cz, col, cuff)
    S((.82, -.72, .12), (.14, .11, .08), 'sage', 0)                  # polishing cloth bundle

def glove_tree():
    rug('mustard', 'cream', .85)
    L((0, .12, .05), (0, .12, .95), .07, .055, 'bark', 7)            # little tree trunk
    C((0, .12, .12), .34, .27, .16, 'clay', 10)                      # pot
    ring((0, .12, .21), .33, .03, 'leather', maj=10, mnr=3)
    spots = [(-.5, -.05, 1.28, 'red', 'cream', -1), (.5, -.02, 1.38, 'teal', 'amber2', 1),
             (-.42, .02, .86, 'mustard', 'wine', -1), (.44, .06, .8, 'lilac', 'cream', 1),
             (0, -.18, 1.62, 'sage', 'pink', 1)]
    for x, y, z, col, cuff, flip in spots:
        L((0, .12, z-.42), (x, y, z-.24), .032, .022, 'bark', 5)      # branch
        S((x*.55, .05, z-.18), (.13, .09, .05), 'leaf' if x < 0 else 'leaf2', 0)
        glove(x, y, z, col, cuff, flip)
    S((-.62, -.6, .13), (.15, .12, .09), 'pink', 1)                  # spare mitten pair
    S((-.36, -.68, .13), (.15, .12, .09), 'pink2', 1)

def apron_rail():
    rug('cream', 'sage')
    for sx in (-.74, .74):
        L((sx, .2, .05), (sx, .2, 1.72), .048, .04, 'darkwood', 7)
        L((sx, -.3, .05), (sx, .52, .05), .038, .038, 'darkwood', 5)
        S((sx, .2, 1.78), (.065,)*3, 'palewood', 0)
    L((-.8, .2, 1.66), (.8, .2, 1.66), .032, .032, 'wood', 6)
    for cx, col, trim in ((-.48, 'cream', 'red'), (0, 'sage', 'cream'), (.48, 'sky', 'mustard')):
        apron(cx, .12, 1.28, col, trim)
    C((.72, -.58, .22), .24, .19, .4, 'clay', 9)                     # utensil crock
    L((.66, -.58, .4), (.58, -.62, .78), .018, .014, 'palewood', 4)   # spoon handle
    S((.57, -.63, .84), (.055, .035, .08), 'palewood', 0)
    L((.8, -.56, .4), (.9, -.6, .72), .016, .012, 'darkwood', 4)
    B((-.62, -.62, .13), (.52, .34, .18), 'palewood')                # folded linens
    B((-.62, -.62, .28), (.44, .28, .12), 'pink')

def festival_sash_stand():
    rug('wine', 'mustard')
    for sx in (-.66, .66):
        L((sx, .22, .05), (sx, .22, 1.8), .046, .04, 'darkwood', 7)
        L((sx, -.28, .05), (sx, .5, .05), .038, .038, 'darkwood', 5)
    L((-.72, .22, 1.74), (.72, .22, 1.74), .034, .034, 'wood', 6)
    for i in range(7):                                                # bunting across the top
        x = -.6 + i*.2
        poly([(x-.09, .14, 1.7), (x+.09, .14, 1.7), (x, .14, 1.5)],
             ['red', 'mustard', 'teal', 'pink'][i % 4], thick=.02)
    for cx, col, trim, lean in ((-.46, 'red', 'mustard', .16), (-.15, 'teal', 'amber2', -.12),
                                (.16, 'mustard', 'wine', .14), (.47, 'plum', 'pink', -.16)):
        sash(cx, .1, 1.62, col, trim, lean)
    C((0, -.66, .2), .3, .24, .34, 'bark', 9)                        # ribbon basket
    for i, col in enumerate(('red', 'teal', 'mustard')):
        ring((-.14+i*.14, -.66, .42), .09, .035, col, rot=(math.pi/2.4, 0, 0), maj=9, mnr=3)

def rain_cape_stand():
    rug('rain', 'cloud')
    L((0, .18, .05), (0, .18, 1.82), .05, .042, 'darkwood', 7)
    C((0, .18, .09), .44, .36, .12, 'stone', 10)
    for i in range(3):
        a = i*math.tau/3 - math.pi/2
        x, y = .5*math.cos(a), .18+.5*math.sin(a)
        L((0, .18, 1.68), (x, y, 1.6), .026, .02, 'palewood', 5)      # peg arm
    cloak(-.5, -.02, 1.44, 'rain', 'rain2', w=.34, h=.95, bells=False)
    cloak(.5, -.02, 1.44, 'mustard', 'cream', w=.34, h=.95, bells=False)
    cloak(0, -.34, 1.5, 'teal', 'rain2', w=.36, h=1.0, bells=False)
    for x, y, z in ((-.62, -.2, 1.1), (.6, -.18, .9), (-.18, -.52, 1.15), (.2, -.5, .8)):
        S((x, y, z), (.035, .025, .055), 'rain2', 0)                  # rain beads on capes
    # umbrella leaning beside, closed and dripping politely
    L((.78, -.5, .06), (.62, -.38, 1.15), .02, .016, 'darkwood', 5)
    C((.66, -.4, .78), .05, .16, .72, 'red', 8, (math.radians(9), math.radians(8), 0))
    ring((.8, -.52, .16), .07, .018, 'brass', rot=(0, math.pi/2, 0), maj=8, mnr=3)
    C((-.78, -.62, .16), .22, .17, .28, 'clay', 9)                   # drip bucket
    C((-.78, -.62, .31), .19, .19, .03, 'rain2', 9)

def mitten_basket():
    rug('pink', 'cream', .9)
    C((0, .05, .34), .52, .64, .62, 'bark', 11)                      # big basket
    for t in (.3, .62):
        ring((0, .05, .62*t+.06), .55+.08*t, .032, 'palewood', maj=11, mnr=3)
    ring((0, .05, .68), .64, .045, 'wood', maj=12, mnr=4)
    L((-.64, .05, .62), (-.3, .05, 1.12), .028, .024, 'darkwood', 5)  # handle arc
    L((-.3, .05, 1.12), (.3, .05, 1.12), .024, .024, 'darkwood', 5)
    L((.3, .05, 1.12), (.64, .05, .62), .024, .028, 'darkwood', 5)
    S((0, .05, .66), (.5, .46, .16), 'cream', 1)                     # soft pile
    spots = [(-.34, -.22, .86, 'red', 'cream'), (.05, -.3, .92, 'teal', 'mustard'),
             (.4, -.16, .84, 'mustard', 'wine'), (-.18, .18, .94, 'lilac', 'cream'),
             (.28, .22, .9, 'sage', 'pink')]
    for x, y, z, col, cuff in spots:
        mitten(x, y, z, col, cuff)
    mitten(-.72, -.58, .24, 'sky', 'cream'); mitten(.74, -.55, .24, 'pink2', 'cream')
    S((.68, .55, .15), (.16, .13, .11), 'mustard', 1)                # yarn ball
    L((.68, .55, .24), (.95, .2, .05), .01, .008, 'mustard', 3)

def belt_coil_display():
    rug('leather2', 'cream')
    B((0, .05, .72), (1.55, .66, .1), 'wood')                        # display table
    for sx in (-.66, .66):
        for sy in (-.2, .3):
            L((sx, sy, .05), (sx, sy, .68), .045, .04, 'darkwood', 6)
    B((0, .05, .24), (1.35, .5, .07), 'palewood')                    # lower shelf
    coils = [(-.52, -.08, 'leather'), (-.16, .16, 'leather2'), (.22, -.1, 'wine'), (.56, .14, 'teal')]
    for cx, cy, col in coils:
        ring((cx, cy, .83), .16, .045, col, maj=9, mnr=3)           # coiled belt
        ring((cx, cy, .9), .13, .04, col, maj=8, mnr=3)
        B((cx, cy-.17, .86), (.13, .04, .1), 'brass')                # buckle
    for cx, col in ((-.42, 'leather'), (0, 'mustard'), (.42, 'plum')):
        # hanging belts over the table front edge
        poly([(cx-.07, -.3, .76), (cx+.07, -.3, .76), (cx+.07, -.32, .18),
              (cx-.07, -.32, .18)], col, thick=.03)
        B((cx, -.34, .62), (.15, .03, .12), 'brass')
        for i in range(3):
            S((cx, -.35, .44-i*.11), (.018, .012, .018), 'charcoal', 0)  # belt holes
    for cx, col in ((-.4, 'sage'), (.05, 'pink'), (.48, 'sky')):     # folded straps below
        ring((cx, .05, .34), .14, .04, col, maj=8, mnr=3)

def shawl_frame():
    rug('lilac', 'cream')
    for sx in (-.7, .7):                                             # A-frame sides
        L((sx, -.42, .05), (sx, .18, 1.62), .045, .038, 'darkwood', 6)
        L((sx, .55, .05), (sx, .18, 1.62), .045, .038, 'darkwood', 6)
        S((sx, .18, 1.66), (.06,)*3, 'brass', 0)
    L((-.76, .18, 1.58), (.76, .18, 1.58), .034, .034, 'wood', 6)    # top bar
    L((-.72, -.18, .72), (.72, -.18, .72), .026, .026, 'palewood', 5)  # lower bar
    shawls = [(-.46, 'pink', 'cream'), (0, 'teal', 'amber2'), (.46, 'mustard', 'wine')]
    for cx, col, trim in shawls:
        # triangular shawl draped over the top bar, point down the front
        poly([(cx-.34, .1, 1.56), (cx+.34, .1, 1.56), (cx, .02, .64)], col, thick=.04)
        poly([(cx-.3, .1, 1.56), (cx+.3, .1, 1.56), (cx+.24, .16, 1.1), (cx-.24, .16, 1.1)], trim, thick=.03)
        for i in range(5):                                            # fringe along the point
            t = i/4
            x = cx - .24 + t*.48; z = 1.02 - .24*(1-abs(t-.5)*2)
            L((x, .04, z), (x, .04, z-.1), .008, .006, trim, 3)
        S((cx, .05, 1.34), (.05, .03, .05), 'brass', 0)              # shawl pin
    B((0, -.68, .13), (.66, .34, .18), 'palewood')                   # folded shawls crate
    B((-.15, -.68, .29), (.32, .27, .12), 'sage')
    B((.17, -.68, .29), (.3, .25, .12), 'lilac')

def chorling_cloak_perch():
    # Open perch-stand for a Chorling: a branch to land on and tiny cloaks on
    # pegs beside it. Fully open on every side -- never a cage.
    rug('moss', 'cream', .8)
    C((-.18, .18, .1), .3, .24, .16, 'clay', 10)                     # pot base
    L((-.18, .18, .12), (-.2, .16, .95), .055, .04, 'bark', 7)       # little tree
    L((-.2, .16, .8), (-.62, .05, 1.18), .035, .024, 'bark', 5)      # perch branches
    L((-.2, .16, .95), (.28, .1, 1.3), .035, .024, 'bark', 5)
    L((-.62, .05, 1.18), (.28, .1, 1.3), .022, .022, 'palewood', 5)   # the open perch bar
    for x, y, z in ((-.55, .02, 1.28), (-.05, .05, 1.34), (.22, .08, 1.38)):
        S((x, y, z), (.14, .09, .05), 'leaf' if x < 0 else 'leaf2', 0)  # leaves
    S((-.18, .02, .52), (.3, .24, .1), 'cushion', 1)                 # open cushion nest below
    S((-.18, .02, .6), (.22, .17, .07), 'cushion2', 1)
    # tiny cloak peg rail beside the perch
    L((.58, .22, .05), (.58, .22, 1.05), .04, .034, 'darkwood', 6)
    L((.3, .22, .98), (.86, .22, .98), .028, .028, 'wood', 5)
    L((.4, -.1, .05), (.76, .45, .05), .032, .032, 'darkwood', 5)
    for cx, col, trim in ((.42, 'red', 'amber2'), (.62, 'teal', 'cream'), (.8, 'mustard', 'pink')):
        cloak(cx, .14, .9, col, trim, w=.13, h=.42)
    for x in (-.45, .05):                                             # tiny bell charms on perch
        L((x, .08, 1.22), (x, .06, 1.08), .008, .007, 'bark', 3)
        C((x, .06, 1.02), .035, .02, .07, 'brass', 7)
    S((.55, -.62, .14), (.18, .14, .1), 'pink', 1)                   # tiny folded blanket
    B((.55, -.62, .26), (.3, .24, .07), 'sky')

PROPS = [('cloak_rack_bell_trim', cloak_rack_bell_trim, 'Cloak rack with three bell-trim cloaks on hangers, folded spares in a crate'),
         ('hat_stand_wide_brim', hat_stand_wide_brim, 'Hat stand with five wide-brim hats on peg arms, one resting on the rug, hatbox beside'),
         ('scarf_carousel', scarf_carousel, 'Scarf carousel: brass ring of six striped scarves with fringe, yarn balls below'),
         ('boot_pair_display', boot_pair_display, 'Two-tier boot display with five pairs of cuffed boots'),
         ('glove_tree', glove_tree, 'Glove tree: potted little tree with five gloves on its branches'),
         ('apron_rail', apron_rail, 'Apron rail with three pocket aprons, utensil crock and folded linens'),
         ('festival_sash_stand', festival_sash_stand, 'Festival sash stand: four tasseled sashes under bunting, ribbon basket below'),
         ('rain_cape_stand', rain_cape_stand, 'Rain cape stand with three hooded capes, closed umbrella and drip bucket'),
         ('mitten_basket', mitten_basket, 'Mitten basket: handled basket heaped with five mittens, spares and yarn beside'),
         ('belt_coil_display', belt_coil_display, 'Belt display table: four coiled belts with buckles, three hanging over the edge'),
         ('shawl_frame', shawl_frame, 'Shawl A-frame with three fringed triangular shawls and a crate of folded shawls'),
         ('chorling_cloak_perch', chorling_cloak_perch, 'Chorling cloak perch: open branch perch and cushion nest beside a rail of three tiny cloaks, never caged')]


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
kit, mat = 'wardrobe', 'WardrobeVertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_wardrobe.py',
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
