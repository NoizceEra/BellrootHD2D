"""Four Bells Homecoming kit batch 1: Chapter V finale / homecoming
celebration props. Weather is fixed per region -- there are NO player
weather bells here; the four small bells are plain homecoming bells on
stands, blank, with no numerals or text. Procedural low-poly GLBs,
primitives only.
Run: blender --background --factory-startup --python tools/build_four_bells_homecoming.py -- [--sheet /abs/sheet.png]
Writes art/models/four_bells_homecoming/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE
vertex-colour material. Cozy dawn storybook palette, never grim.
Blank banners/plaques only. Chorling perches open, never caged.
No open mystery (Bell maker/crack, XII, Listener, Chorling origins)
is answered visually. Every chapter ends on a light: lanterns throughout.
"""
import bpy, bmesh, math, json, sys, random, struct
from pathlib import Path
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[1]
args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
sheet_path = None
if "--sheet" in args:
    i = args.index("--sheet"); sheet_path = Path(args[i + 1])
TRI_BUDGET = 1350  # QA 2026-12-21 landmark diet lock (was 1500)
random.seed(1225)
PAL = dict(stone='b8b0a0', stone2='98907e', stone3='76705f', cobble='9a948a',
           slate='5a7a8c', slate2='47626f', brass='b08a4c', gold='f2c14e',
           cream='fff3d0', canvas='f0dfb8', paper='fff8e6', wood='8a6238',
           darkwood='5c4028', teal='2e7a7a', teal2='4aa8a0', sky='7fb8c9',
           puddle='8fc3d4', russet='c96a3a', russet2='e08a52', amber='ffb84e',
           amber2='ffe6a8', grass='6a9a4c', grass2='94c25e', moss='5c9a4c',
           moss2='9ad67a', wheat='e3c46a', wheat2='f2dd96', iron='4a4f58',
           soil='7a6248', berry='6a4a8a', berry2='9a6ab8', jam='8a3a5c',
           pepper_r='c94a3a', pepper_g='5c9a4c', pepper_y='f2a03a',
           pumpkin='e07a2e', pumpkin2='c95e22', bread='d9a05a',
           crust='b87a3e', pink='f2a8c0', lavender='b8a8e0', white='fdf6ec',
           red='b84a3c', rope='c8a878', straw='e8cf8a', leaf='4a7a3c',
           rose='e88aa8', peach='f6c39a', lilac='c9b8e8', sage='a8c69a',
           dawn='ffd9a0', plum='7a4a6a', mint='9ad6c2', blush='f6d7d0')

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

def ring(p, r, t, c, rot=(0, 0, 0), maj=10, mnr=3):
    bpy.ops.mesh.primitive_torus_add(location=p, rotation=rot, major_radius=r, minor_radius=t,
                                     major_segments=min(maj, 10), minor_segments=mnr)
    return paint(bpy.context.object, c)

# ---------------- shared market helpers ----------------
def ground(w=2.6, d=1.9):
    # wet cobble pad with a mossy inner patch; pivot stays at z=0
    for z, r, cc in ((.05, w/2, 'cobble'), (.11, w/2-.32, 'moss')):
        o = C((0, 0, z), r, r-.12, .1 if z < .1 else .05, cc, 10)
        o.scale = (1, d/w, 1)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    for i, (x, y) in enumerate(((-w/2+.35, -d/2+.3), (w/2-.4, -d/2+.42))):
        S((x, y, .1), (.16, .13, .06), 'stone2' if i % 2 else 'stone', 0)

def lantern(x, y, z, s=1.0):
    C((x, y, z+.3*s), .2*s, .09*s, .17*s, 'iron', 6)
    S((x, y, z+.3*s), (.06*s,)*3, 'brass', 0)
    S((x, y, z), (.17*s, .15*s, .2*s), 'amber', 0)
    C((x, y, z-.27*s), .15*s, .11*s, .1*s, 'iron', 6)
    for sx in (-1, 1):
        L((x+sx*.16*s, y, z-.24*s), (x+sx*.16*s, y, z+.24*s), .018*s, .018*s, 'brass', 4)
        L((x, y+sx*.14*s, z-.24*s), (x, y+sx*.14*s, z+.24*s), .018*s, .018*s, 'brass', 4)

def crate(x, y, z, w=.62, fill=None, rotz=0.0):
    # slatted crate; fill = colour of round produce mounded inside
    B((x, y, z+.17), (w, w*.72, .34), 'wood', (0, 0, rotz))
    B((x, y-w*.37, z+.18), (w+.04, .04, .1), 'darkwood', (0, 0, rotz))
    B((x, y, z+.35), (w+.05, w*.76, .05), 'darkwood', (0, 0, rotz))
    if fill:
        for i, (dx, dy) in enumerate(((-.16, -.08), (.02, .1), (.18, -.06), (-.05, -.14))):
            S((x+dx*w/.62, y+dy, z+.42), (.1, .095, .09), fill if i % 2 == 0 else 'grass2', 0)

def barrel(x, y, z, r=.34, h=.78):
    C((x, y, z+h/2), r*.88, r*.88, h, 'wood', 10)
    C((x, y, z+h/2), r, r, h*.44, 'darkwood', 10)
    ring((x, y, z+h*.82), r*.93, .028, 'iron', maj=10, mnr=2)
    ring((x, y, z+h*.18), r*.93, .028, 'iron', maj=10, mnr=2)

def jar(x, y, z, c='jam', s=1.0):
    C((x, y, z+.13*s), .085*s, .075*s, .26*s, c, 6)
    C((x, y, z+.28*s), .09*s, .09*s, .045*s, 'canvas', 6)      # cloth lid
    B((x, y-.082*s, z+.13*s), (.1*s, .015, .12*s), 'paper')    # blank label

def loaf(x, y, z, rotz=0.0, s=1.0):
    S((x, y, z+.09*s), (.21*s, .12*s, .1*s), 'bread', 0)
    for dx in (-.09, 0, .09):
        B((x+dx*s, y, z+.175*s), (.035, .13*s, .03), 'crust', (0, 0, rotz))

def flower_pot(x, y, z, c='pink', s=1.0):
    C((x, y, z+.13*s), .13*s, .17*s, .26*s, 'russet', 6)
    ring((x, y, z+.27*s), .17*s, .028*s, 'russet2', maj=7, mnr=2)
    S((x, y, z+.38*s), (.19*s, .17*s, .15*s), 'leaf', 0)
    for i, (dx, dy, dz) in enumerate(((-.12, -.08, .46), (.08, -.06, .54))):
        S((x+dx*s, y+dy*s, z+dz*s), (.07*s,)*3, c if i % 2 == 0 else 'cream', 0)

def pennants(pts, cols=('russet', 'amber', 'teal2', 'cream', 'pink')):
    for i in range(len(pts)-1):
        L(pts[i], pts[i+1], .015, .015, 'rope', 4)
    for i in range(1, len(pts)-1):
        x, y, z = pts[i]
        B((x, y, z-.13), (.19, .025, .23), cols[i % len(cols)], (0, 0, .06 if i % 2 else -.06))

def sack(x, y, z, c='canvas', s=1.0):
    S((x, y, z+.24*s), (.26*s, .23*s, .27*s), c, 0)
    C((x, y, z+.52*s), .1*s, .14*s, .14*s, c, 7)
    ring((x, y, z+.47*s), .12*s, .022*s, 'rope', maj=8, mnr=2)

# ---------------- Four Bells Homecoming helpers ----------------
def bell(x, y, z, s=1.0, c='brass'):
    # plain small homecoming bell: crown, flared skirt, clapper. Blank.
    S((x, y, z+.34*s), (.09*s, .09*s, .08*s), c, 0)
    C((x, y, z+.16*s), .2*s, .1*s, .3*s, c, 8)
    ring((x, y, z+.02*s), .2*s, .032*s, 'gold', maj=8, mnr=2)
    S((x, y, z-.06*s), (.055*s,)*3, 'darkwood', 0)
    L((x, y, z+.4*s), (x, y, z+.52*s), .025*s, .025*s, 'rope', 4)

def ribbon_tail(x, y, z, c, n=3, dx=0.0):
    for k in range(n):
        B((x+dx*k, y, z-.16*k), (.13-.02*k, .025, .2), c if k % 2 == 0 else 'cream',
          (0, math.radians(6*k), math.radians(5 if k % 2 else -5)))

def garland(pts, cols=('rose', 'amber', 'lilac', 'cream', 'mint')):
    for i in range(len(pts)-1):
        L(pts[i], pts[i+1], .016, .016, 'leaf', 4)
    for i in range(1, len(pts)-1):
        x, y, z = pts[i]
        S((x, y-.03, z-.05), (.075, .07, .075), cols[i % len(cols)], 0)

def sag_pts(x0, x1, y, z, sag, n=8):
    return [(x0+(x1-x0)*i/n, y, z-sag*math.sin(i/n*math.pi)) for i in range(n+1)]

# ---------------- Four Bells Homecoming kit ----------------
def chorus_risers_ribbons():
    ground(3.4, 2.2)
    for i, (y, z, w) in enumerate(((.62, .95, 2.7), (.12, .62, 2.95), (-.42, .3, 3.15))):
        B((0, y, z), (w, .55, .14), 'wood' if i % 2 == 0 else 'darkwood')
        B((0, y-.29, z-.12), (w, .05, .3), ('teal', 'russet', 'plum')[i])
        for sx in (-1, 1):
            B((sx*(w/2-.18), y, z/2), (.14, .45, z), 'darkwood')
        for j, x in enumerate((-.95, -.32, .32, .95)):
            if abs(x) < w/2-.3:
                B((x, y, z+.13), (.46, .38, .16), ('rose', 'amber', 'lilac', 'mint')[(j+i) % 4])
    for sx in (-1, 1):
        L((sx*1.55, .72, .05), (sx*1.55, .72, 2.45), .06, .05, 'darkwood', 7)
        C((sx*1.55, .72, .13), .26, .2, .24, 'stone2', 8)
        S((sx*1.55, .72, 2.52), (.08,)*3, 'brass', 0)
        ribbon_tail(sx*1.55, .58, 2.35, 'rose' if sx < 0 else 'teal2')
    pennants(sag_pts(-1.55, 1.55, .6, 2.42, .42, 8), ('rose', 'amber', 'lilac', 'cream', 'mint'))
    garland(sag_pts(-1.55, 1.55, .48, 2.18, .34, 8))
    lantern(0, .45, 1.72, .9)
    L((0, .55, 2.05), (0, .45, 2.02), .015, .015, 'iron', 4)
    flower_pot(-1.45, -.72, .1, 'rose', .95)
    flower_pot(1.45, -.72, .1, 'lilac', .95)

def four_bell_stands_blank():
    ground(3.5, 2.1)
    cols = ('brass', 'gold', 'brass', 'gold')
    for i, x in enumerate((-1.32, -.45, .45, 1.32)):
        y = .18 if i in (1, 2) else -.02
        h = 1.55 if i in (1, 2) else 1.28
        for sx in (-1, 1):
            L((x+sx*.24, y, .08), (x+sx*.2, y, h), .045, .038, 'darkwood', 6)
        B((x, y, h+.06), (.62, .16, .1), 'wood')
        B((x, y, .32), (.56, .3, .08), 'darkwood')
        C((x, y, .14), .34, .27, .16, 'stone2', 8)
        bell(x, y-.02, h-.52, 1.05, cols[i])
        B((x, y-.2, .78), (.3, .03, .36), 'cream')       # blank plaque, nothing on it
        ribbon_tail(x+.28, y-.12, h-.05, ('rose', 'teal2', 'amber', 'lilac')[i], 2)
    garland(sag_pts(-1.32, 1.32, -.28, 1.72, .3, 7))
    lantern(0, -.68, .72, .95)
    L((0, -.68, .08), (0, -.68, .42), .036, .032, 'darkwood', 6)

def homecoming_garland_arch():
    ground(3.4, 2.0)
    for sx in (-1, 1):
        L((sx*1.3, .12, .05), (sx*1.22, .12, 2.55), .08, .064, 'darkwood', 7)
        C((sx*1.33, .12, .15), .32, .24, .28, 'stone2', 8)
        L((sx*1.27, .12, .6), (sx*.8, .12, 1.35), .042, .036, 'wood', 5)
        ribbon_tail(sx*1.22, -.06, 2.42, 'rose' if sx < 0 else 'amber', 4)
    for i in range(7):
        t = i/6; x = -1.22 + t*2.44; z = 2.52 + .42*math.sin(t*math.pi)
        ang = math.atan2(.42*math.pi*math.cos(t*math.pi)/2.44, 1)
        B((x, .12, z), (.44, .19, .17), 'wood' if i % 2 == 0 else 'darkwood', (0, -ang, 0))
    garland(sag_pts(-1.22, 0, -.1, 2.5, .46, 7))
    garland(sag_pts(0, 1.22, -.1, 2.5, .46, 7), ('lilac', 'cream', 'rose', 'mint', 'amber'))
    pennants(sag_pts(-1.22, 1.22, -.22, 2.28, .38, 8), ('rose', 'cream', 'teal2', 'amber'))
    lantern(0, -.14, 2.02, 1.0)
    L((0, .08, 2.86), (0, -.14, 2.38), .016, .016, 'iron', 4)
    for sx in (-1, 1):
        B((sx*1.3, -.58, .3), (.64, .5, .42), 'russet')
        B((sx*1.3, -.58, .53), (.58, .44, .06), 'soil')
        S((sx*1.3, -.58, .84), (.31, .27, .31), 'leaf', 0)
        for j, (dx, dz) in enumerate(((-.2, .72), (.17, .96), (0, 1.06))):
            S((sx*1.3+dx, -.82, dz), (.075,)*3, ('rose', 'amber', 'lilac')[j], 0)
    for x in (-.55, 0, .55):
        C((x, -.72, .12), .3, .34, .08, 'stone', 9)

def blank_banner_poles():
    ground(3.5, 2.0)
    specs = [(-1.35, 2.35, 'teal'), (0, 2.8, 'russet'), (1.35, 2.35, 'plum')]
    for x, h, c in specs:
        L((x, .18, .05), (x, .18, h), .058, .046, 'darkwood', 7)
        C((x, .18, .14), .28, .21, .26, 'stone2', 8)
        B((x, .18, h-.08), (.78, .09, .09), 'wood')
        S((x, .18, h+.1), (.075,)*3, 'brass', 0)
        # blank banner: plain cloth, plain stripe, nothing written
        B((x, .1, h-.72), (.62, .035, 1.12), c)
        B((x, .075, h-.72), (.44, .02, .9), 'cream')
        B((x, .06, h-1.2), (.44, .02, .14), 'amber')
        for sx in (-1, 1):
            L((x+sx*.3, .12, h-.12), (x+sx*.3, .12, h-.2), .014, .014, 'rope', 4)
        ribbon_tail(x+.4, .05, h-.2, 'rose', 3)
        if x == 0:
            flower_pot(x, -.58, .1, 'lilac', .9)
    pennants(sag_pts(-1.35, 0, -.05, 2.28, .3, 6))
    pennants(sag_pts(0, 1.35, -.05, 2.28, .3, 6), ('amber', 'mint', 'rose', 'cream'))
    lantern(-.68, -.42, .78, .85); lantern(.68, -.42, .78, .85)
    for x in (-.68, .68):
        L((x, -.42, .08), (x, -.42, .48), .034, .03, 'darkwood', 6)

def feast_long_table():
    ground(3.6, 2.2)
    B((0, .05, .86), (3.0, 1.0, .11), 'wood')
    B((0, .05, .93), (2.7, .42, .035), 'cream')          # plain runner
    B((0, .05, .945), (2.7, .14, .02), 'rose')
    for sx in (-1, 1):
        B((sx*1.32, .05, .44), (.13, .85, .86), 'darkwood')
        B((0, .05+sx*.78, .48), (2.8, .34, .09), 'wood')  # benches
        for bx in (-1.2, 1.2):
            B((bx, .05+sx*.78, .24), (.12, .3, .46), 'darkwood')
        B((sx*1.05, .05+sx*.78, .58), (.58, .3, .13), 'lilac' if sx < 0 else 'mint')
    for i, x in enumerate((-1.15, -.58, 0, .58, 1.15)):
        C((x, -.3, .97), .17, .13, .045, 'cream', 9)      # plates
        S((x, -.3, 1.03), (.1, .09, .06), ('pumpkin', 'berry2', 'grass2', 'bread', 'pepper_r')[i], 0)
        C((x+.2, .34, 1.0), .055, .045, .13, 'teal2', 6)  # cups
    loaf(-.85, .28, .95, s=.95); loaf(.85, .3, .95, s=.85)
    jar(-.28, .36, .95, 'jam', .95); jar(.3, .36, .95, 'berry', .95)
    C((0, .02, 1.02), .3, .38, .2, 'wood', 9)             # fruit bowl
    for i in range(6):
        a = i*1.1
        S((.18*math.cos(a), .02+.16*math.sin(a), 1.16), (.08,)*3,
          ('pepper_r', 'amber', 'berry2')[i % 3], 0)
    lantern(-1.42, .05, 1.32, .8); lantern(1.42, .05, 1.32, .8)
    for sx in (-1, 1):
        L((sx*1.42, .05, .92), (sx*1.42, .05, 1.06), .03, .028, 'darkwood', 5)
    garland(sag_pts(-1.45, 1.45, -.52, .92, .18, 7))

def lantern_choir_perch():
    ground(2.9, 2.0)
    # OPEN perch ringed with lanterns -- never caged, sky on every side
    B((0, .32, .3), (1.6, .66, .42), 'teal')
    B((0, .32, .53), (1.5, .58, .06), 'soil')
    for i, x in enumerate((-.58, -.18, .22, .58)):
        S((x, .3, .72), (.16, .14, .15), 'leaf' if i % 2 else 'sage', 0)
        S((x+.07, .17, .85), (.055,)*3, ('rose', 'amber', 'lilac', 'cream')[i], 0)
    L((-.5, .05, .45), (-.5, .05, 1.7), .055, .046, 'darkwood', 7)
    L((.62, .28, .45), (.62, .28, 2.15), .048, .04, 'darkwood', 6)
    L((-1.0, -.14, 1.76), (.72, -.14, 1.96), .052, .038, 'wood', 6)
    L((-.72, -.14, 1.8), (-.98, -.2, 2.06), .026, .017, 'wood', 5)
    S((-.55, -.16, 1.9), (.24, .2, .1), 'rose', 0)
    ring((-.55, -.16, 1.84), .24, .045, 'straw', maj=10, mnr=2)
    for sx in (-1, 1):
        L((.2+sx*.24, -.14, 1.88), (.2+sx*.24, -.14, 1.3), .014, .014, 'rope', 4)
    L((-.08, -.14, 1.28), (.48, -.14, 1.28), .034, .03, 'wood', 6)
    S((.2, -.14, 1.37), (.21, .16, .09), 'lilac', 0)
    for x, y, z, s in ((-.98, -.42, 1.28, .8), (.78, -.36, 1.5, .85), (.62, .02, 2.42, .75)):
        lantern(x, y, z, s)
    L((-.98, -.42, .08), (-.98, -.42, 1.0), .034, .03, 'darkwood', 6)
    L((.78, -.36, .08), (.78, -.36, 1.2), .034, .03, 'darkwood', 6)
    C((.72, -.74, .2), .26, .15, .18, 'plum', 10)
    for i in range(5):
        a = i*1.4
        S((.72+.11*math.cos(a), -.74+.11*math.sin(a), .34), (.058,)*3,
          'berry' if i % 2 else 'berry2', 0)
    C((-.18, -.8, .18), .22, .13, .16, 'slate', 10)
    C((-.18, -.8, .27), .18, .18, .02, 'puddle', 10)
    pennants(sag_pts(-.5, .62, -.3, 2.08, .2, 6), ('rose', 'amber', 'mint', 'cream'))

def bell_polishing_bench():
    ground(3.1, 2.0)
    B((0, .12, .84), (2.5, .95, .11), 'wood')
    B((0, -.34, .52), (2.5, .06, .52), 'teal')
    B((0, -.37, .52), (2.2, .03, .34), 'mint')
    for sx in (-1, 1):
        B((sx*1.12, .12, .42), (.13, .8, .82), 'darkwood')
    B((0, .42, 1.22), (2.3, .4, .08), 'wood')             # back shelf
    for sx in (-1, 1):
        B((sx*1.05, .42, 1.02), (.1, .36, .42), 'darkwood')
    for i, x in enumerate((-.82, -.28, .28, .82)):
        bell(x, .4, 1.28, .78, 'brass' if i % 2 == 0 else 'gold')
    bell(-.72, -.08, .92, 1.15, 'gold')                   # the one being polished
    S((-.38, -.28, .94), (.2, .15, .07), 'cream', 0)      # polishing cloths
    S((.05, -.3, .94), (.18, .14, .07), 'rose', 0)
    jar(.52, -.18, .9, 'amber', 1.0); jar(.82, -.22, .9, 'teal2', .9)
    for i, x in enumerate((.28, .42)):                    # little brushes
        L((x, -.42, .94), (x+.16, -.3, .96), .025, .022, 'darkwood', 5)
        B((x+.2, -.28, .96), (.1, .07, .06), 'straw')
    C((-1.02, -.18, .98), .16, .12, .16, 'slate', 9)      # water bowl
    C((-1.02, -.18, 1.06), .13, .13, .02, 'puddle', 9)
    C((.35, -.82, .42), .34, .34, .09, 'wood', 10)        # stool
    for i in range(3):
        a = i*math.tau/3
        L((.35+.24*math.cos(a), -.82+.24*math.sin(a), .4),
          (.35+.3*math.cos(a), -.82+.3*math.sin(a), .08), .035, .03, 'darkwood', 5)
    crate(-1.28, -.72, .1, .58, 'grass2', .12)
    lantern(1.3, -.6, .78, .85)
    L((1.3, -.6, .08), (1.3, -.6, .5), .034, .03, 'darkwood', 6)
    ribbon_tail(-1.22, -.2, 1.35, 'amber', 3)

def root_heart_planter():
    ground(3.0, 2.1)
    C((0, .1, .34), .95, .78, .55, 'russet', 11)          # big round planter
    ring((0, .1, .64), .92, .07, 'russet2', maj=12, mnr=2)
    C((0, .1, .62), .82, .82, .07, 'soil', 11)
    # two roots curving up and meeting in a heart-ish arch over a sprout
    for sx in (-1, 1):
        pts = [(sx*.55, .1, .6), (sx*.78, .08, 1.15), (sx*.72, .06, 1.72),
               (sx*.42, .05, 2.18), (sx*.1, .05, 2.34)]
        for i in range(len(pts)-1):
            L(pts[i], pts[i+1], .11-.018*i, .095-.018*i, 'darkwood', 7)
        L((sx*.72, .06, 1.72), (sx*1.02, -.08, 2.02), .045, .028, 'wood', 5)
        S((sx*1.06, -.12, 2.08), (.17, .14, .16), 'moss2', 0)
        S((sx*.72, -.06, 1.86), (.14, .11, .13), 'sage', 0)
        for j, (dx, dz) in enumerate(((0, 0), (.14, .12))):
            S((sx*(1.02+dx), -.24, 2.02+dz), (.06,)*3, ('rose', 'amber')[j], 0)
    S((0, .05, 2.38), (.13, .11, .12), 'rose', 0)
    L((0, .08, .62), (0, .08, 1.35), .05, .035, 'leaf', 6)   # central sprout
    for sx in (-1, 1):
        S((sx*.24, .02, 1.28), (.24, .1, .13), 'grass2', 0)
        S((sx*.16, .0, 1.5), (.17, .09, .11), 'moss2', 0)
    S((0, .02, 1.66), (.15, .13, .15), 'amber', 0)        # dawn bud, unopened
    for i in range(8):
        a = i*math.tau/8 + .2
        x, y = .66*math.cos(a), .1+.6*math.sin(a)
        S((x, y, .78), (.13, .11, .11), 'leaf' if i % 2 else 'sage', 0)
        if i % 2 == 0:
            S((x, y-.08, .92), (.06,)*3, ('rose', 'lilac', 'cream', 'amber')[i//2], 0)
    lantern(-1.18, -.62, .72, .85); lantern(1.18, -.62, .72, .85)
    for sx in (-1, 1):
        L((sx*1.18, -.62, .08), (sx*1.18, -.62, .44), .034, .03, 'darkwood', 6)
    for x in (-.5, .5):
        S((x, -.88, .18), (.2, .15, .1), 'stone', 0)

def memory_ribbon_tree():
    ground(3.1, 2.1)
    C((0, .18, .2), .62, .5, .34, 'stone2', 10)
    L((0, .18, .3), (.06, .14, 1.55), .17, .11, 'darkwood', 8)
    branches = [(-.95, -.05, 2.25), (-.5, .3, 2.6), (.15, .05, 2.85),
                (.75, .28, 2.55), (1.05, -.08, 2.1)]
    for bx, by, bz in branches:
        L((.06, .14, 1.5), (bx, by, bz), .075, .038, 'wood', 6)
        S((bx, by, bz+.14), (.34, .3, .3), 'sage', 0)
        S((bx+.16, by-.14, bz+.3), (.22, .19, .2), 'moss2', 0)
    S((0, .1, 2.95), (.42, .36, .36), 'leaf', 0)
    # blank memory ribbons tied along the branches -- plain cloth, no words
    cols = ('rose', 'amber', 'lilac', 'mint', 'cream', 'teal2')
    ties = [(-.8, -.18, 2.1), (-.42, .12, 2.42), (.08, -.12, 2.62),
            (.62, .1, 2.38), (.92, -.2, 1.98), (-.2, -.16, 2.3), (.38, -.14, 2.5)]
    for i, (x, y, z) in enumerate(ties):
        S((x, y, z), (.06,)*3, cols[i % 6], 0)
        ribbon_tail(x, y-.04, z-.08, cols[i % 6], 3, dx=.03 if i % 2 else -.03)
    lantern(-1.05, -.55, 1.05, .8); lantern(1.08, -.5, .92, .8)
    L((-1.05, -.55, .08), (-1.05, -.55, .76), .034, .03, 'darkwood', 6)
    L((1.08, -.5, .08), (1.08, -.5, .64), .034, .03, 'darkwood', 6)
    B((0, -.62, .42), (1.25, .38, .1), 'wood')            # bench under the tree
    for sx in (-1, 1):
        B((sx*.5, -.62, .2), (.12, .32, .4), 'darkwood')
    S((-.3, -.62, .54), (.26, .16, .08), 'lilac', 0)
    flower_pot(-.95, -.78, .1, 'rose', .85)

def welcome_stepping_stones():
    ground(3.3, 2.3)
    path = [(-1.15, -.78, .52), (-.58, -.32, .58), (-.05, .08, .64),
            (.52, .42, .58), (1.08, .72, .5)]
    for i, (x, y, r) in enumerate(path):
        o = C((x, y, .1+i*.015), r, r-.06, .14, 'stone' if i % 2 == 0 else 'stone2', 9)
        o.scale = (1, .78, 1)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
        ring((x, y, .18+i*.015), r*.62, .022, 'moss2', maj=10, mnr=2)
        S((x+r*.55, y-.18, .2), (.07,)*3, ('rose', 'amber', 'lilac', 'mint', 'cream')[i], 0)
    for sx, x, y in ((-1, -1.42, -.35), (1, 1.42, .25)):
        L((x, y, .05), (x, y, 1.65), .05, .042, 'darkwood', 6)
        lantern(x, y-.28, 1.42, .85)
        L((x, y, 1.62), (x, y-.28, 1.68), .015, .015, 'iron', 4)
        ribbon_tail(x, y-.12, 1.55, 'rose' if sx < 0 else 'amber', 3)
    garland(sag_pts(-1.42, 1.42, -.62, 1.18, .26, 7))
    for i, (x, y) in enumerate(((-1.3, .55), (.15, -.82), (.95, -.62))):
        S((x, y, .3), (.24, .2, .2), 'leaf' if i % 2 else 'sage', 0)
        S((x+.1, y-.14, .46), (.065,)*3, ('rose', 'lilac', 'amber', 'cream', 'mint')[i], 0)
        S((x-.14, y-.1, .4), (.055,)*3, 'cream', 0)
    B((.95, .92, .5), (.62, .05, .44), 'cream', (0, 0, -.08))   # blank welcome board
    B((.95, .95, .5), (.7, .04, .52), 'wood', (0, 0, -.08))
    L((.95, .98, .08), (.95, .98, .3), .04, .036, 'darkwood', 5)

def chorling_chorus_perch():
    ground(3.2, 2.1)
    # OPEN multi-level chorus perch -- branches at three heights, never caged
    B((0, .42, .28), (1.9, .6, .4), 'plum')
    B((0, .42, .5), (1.8, .54, .06), 'soil')
    for i, x in enumerate((-.72, -.26, .24, .7)):
        S((x, .4, .68), (.16, .14, .15), 'sage' if i % 2 else 'leaf', 0)
        S((x+.07, .27, .81), (.055,)*3, ('rose', 'amber', 'lilac', 'mint')[i], 0)
    for x, h in ((-1.05, 2.2), (0, 2.55), (1.05, 2.2)):
        L((x, .3, .42), (x, .3, h), .052, .042, 'darkwood', 7)
        S((x, .3, h+.08), (.07,)*3, 'brass', 0)
    levels = [(-1.25, 1.25, 1.05, -.18), (-1.3, 1.3, 1.62, -.05), (-1.15, 1.15, 2.18, .12)]
    for x0, x1, z, y in levels:
        L((x0, y, z), (x1, y, z+.12), .05, .042, 'wood', 6)
        L((x0+.2, y, z+.02), (x0-.05, y-.16, z+.3), .026, .017, 'wood', 5)
        S((x0-.08, y-.18, z+.36), (.13, .1, .11), 'moss2', 0)
    for x, y, z, c in ((-.7, -.16, 1.2, 'rose'), (.55, -.14, 1.24, 'mint'),
                       (-.35, -.03, 1.8, 'lilac'), (.8, -.01, 1.86, 'amber'),
                       (0, .14, 2.42, 'cream')):
        S((x, y, z), (.23, .19, .1), c, 0)
        B((x, y, z-.07), (.44, .36, .07), 'straw')
    for sx in (-1, 1):                                    # open swing, lowest level
        L((-.05+sx*.22, -.18, 1.08), (-.05+sx*.22, -.18, .62), .013, .013, 'rope', 4)
    L((-.32, -.18, .6), (.22, -.18, .6), .032, .028, 'wood', 6)
    S((-.05, -.18, .69), (.2, .15, .09), 'rose', 0)
    C((1.02, -.68, .2), .26, .15, .18, 'teal', 10)
    for i in range(5):
        a = i*1.4
        S((1.02+.11*math.cos(a), -.68+.11*math.sin(a), .34), (.058,)*3,
          'berry' if i % 2 else 'berry2', 0)
    C((.35, -.82, .18), .22, .13, .16, 'slate', 10)
    C((.35, -.82, .27), .18, .18, .02, 'puddle', 10)
    pennants(sag_pts(-1.05, 1.05, -.28, 2.32, .3, 8), ('rose', 'lilac', 'amber', 'mint'))
    lantern(-1.32, -.62, .78, .85)
    L((-1.32, -.62, .08), (-1.32, -.62, .5), .034, .03, 'darkwood', 6)

def dawn_lantern_ring():
    ground(3.4, 2.4)
    ring((0, 0, .16), 1.28, .07, 'stone2', maj=12, mnr=2)
    ring((0, 0, .2), .92, .05, 'moss', maj=11, mnr=2)
    C((0, 0, .3), .52, .42, .42, 'russet', 10)            # central planter
    C((0, 0, .52), .44, .44, .06, 'soil', 10)
    L((0, 0, .5), (0, 0, 1.25), .045, .032, 'leaf', 6)
    for sx in (-1, 1):
        S((sx*.22, -.02, 1.18), (.22, .1, .12), 'grass2', 0)
    S((0, -.02, 1.48), (.17, .15, .18), 'dawn', 0)        # dawn bud catching first light
    S((0, -.02, 1.66), (.1, .09, .11), 'amber2', 0)
    for i in range(6):
        a = i*math.tau/6 + .26
        x, y = .34*math.cos(a), .34*math.sin(a)
        S((x, y, .68), (.11, .1, .1), 'sage' if i % 2 else 'leaf', 0)
    for i in range(6):                                    # the lantern ring itself
        a = i*math.tau/6 + .26
        x, y = 1.28*math.cos(a), 1.02*math.sin(a)
        L((x, y, .1), (x, y, .62), .032, .028, 'darkwood', 5)
        lantern(x, y, .88, .72)
    for i in range(6):
        a = i*math.tau/6 + .78
        B((1.28*math.cos(a), 1.02*math.sin(a), .2), (.3, .24, .16),
          'stone' if i % 2 else 'stone2', (0, 0, a))

PROPS = [('chorus_risers_ribbons', chorus_risers_ribbons, 'Three-tier chorus risers with cushions, ribbon poles, pennant and flower garlands, centre lantern and flower pots'),
         ('four_bell_stands_blank', four_bell_stands_blank, 'Four plain small homecoming bells on wooden stands with blank plaques (no numerals, no text), flower garland, ribbons and a lantern'),
         ('homecoming_garland_arch', homecoming_garland_arch, 'Homecoming arch with flower garland swags, pennants, centre lantern, ribbon tails and flower planters at the feet'),
         ('blank_banner_poles', blank_banner_poles, 'Three banner poles with plain blank banners (nothing written), pennant strings, ribbons, lanterns and flower pots'),
         ('feast_long_table', feast_long_table, 'Feast long table with benches, plain runner, plates, loaves, jam jars, fruit bowl, end lanterns and a flower garland'),
         ('lantern_choir_perch', lantern_choir_perch, 'Open Chorling choir perch (branch, swing, nest cushion, berry and water dishes) ringed with lanterns, never caged'),
         ('bell_polishing_bench', bell_polishing_bench, 'Bell-polishing bench: shelf of small plain bells, one being polished, cloths, polish jars, brushes, water bowl and stool'),
         ('root_heart_planter', root_heart_planter, 'Round planter where two roots curve into a heart-ish arch over a dawn-bud sprout, with flowers and lanterns'),
         ('memory_ribbon_tree', memory_ribbon_tree, 'Memory ribbon tree: blank plain ribbons tied along the branches (no words), bench beneath, lanterns and a flower pot'),
         ('welcome_stepping_stones', welcome_stepping_stones, 'Welcome stepping-stone path with moss rings, lantern posts, flower garland, blank welcome board and blooms'),
         ('chorling_chorus_perch', chorling_chorus_perch, 'Open three-level Chorling chorus perch with nest cushions, swing, berry and water dishes and pennants, never caged'),
         ('dawn_lantern_ring', dawn_lantern_ring, 'Dawn lantern ring: six lanterns around a central dawn-bud planter and stones')]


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
kit, mat = 'four_bells_homecoming', 'FourBellsHomecomingVertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_four_bells_homecoming.py',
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
    dict(kit=kit, generator='tools/build_four_bells_homecoming.py',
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
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.5, .56, .44, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.7, .78, .84, 1); sc.world = w
    sun = bpy.data.lights.new('s', 'SUN'); sun.energy = 3.5
    so = bpy.data.objects.new('s', sun); so.rotation_euler = (math.radians(50), 0, math.radians(-30))
    sc.collection.objects.link(so)
    cam = bpy.data.cameras.new('c'); cam.type = 'ORTHO'; cam.ortho_scale = 24.5
    co = bpy.data.objects.new('c', cam); co.location = (0, -28, 16)
    co.rotation_euler = (math.radians(62), 0, 0); sc.collection.objects.link(co); sc.camera = co
    sc.render.engine = 'CYCLES'; sc.cycles.samples = 8; sc.cycles.device = 'CPU'  # low-sample sheet; Workbench needs libEGL (absent)
    sc.render.resolution_x = 1900; sc.render.resolution_y = 1425
    sc.render.filepath = str(sheet_path); bpy.ops.render.render(write_still=True)
    print('SHEET', sheet_path, flush=True)
