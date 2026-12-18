"""Cloudgrove interiors kit batch 1: area-specific interior props for the
owl sky/academy rooms perch, dewdrift, cloudbell, kitefen, zephyr,
driftglass, moonweave_reading, silverwind_herbarium, throne (Skyhall).
Weather is fixed per region; NO player weather bells (the cloudbell prop
is a fixed building bell in its bellhouse frame). Blank plaques/labels/
charts only (no text/numerals), no mystery answers, cozy, lantern motif.
Run: blender --background --factory-startup --python tools/build_cloudgrove_interiors.py -- [--sheet /abs/sheet.png]
Writes art/models/cloudgrove_interiors/ (+MANIFEST.json). Z up, -Y faces
game camera, pivot base centre, metres, interior scale (<=2.2m tall),
one mesh + ONE vertex-colour material (COLOR_0 only).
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
PAL = dict(sky='7fb8e0', skydeep='3a6ea8', lapis='2a4a9a', lapis2='4a6ec9',
           cloud='fdf6ec', cloud2='e8eef8', gold='e8b84e', gold2='ffe2a0',
           feather='8a6a42', feather2='c9a86a', darkwood='4a3620',
           wood='9a7a52', silk='2e9a92', silk2='5ec9bc', silkpink='e88ab0',
           violet='7a5ea8', moon='f2e8c9', brass='b08a4c', iron='4a4f58',
           paper='fff8e6', leaf='4a8a5e', leaf2='7ab87a', silver='c9d4dc',
           silver2='e8f0f4', glass='a8d8e8', night='2a3558', russet='c96a3a',
           rope='c8a878', dew='9ad4e8', berry='7a4a6a', white='fdf6ec')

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

def ring(p, r, t, c, rot=(0, 0, 0), maj=12, mnr=3):
    bpy.ops.mesh.primitive_torus_add(location=p, rotation=rot, major_radius=r, minor_radius=t,
                                     major_segments=maj, minor_segments=mnr)
    return paint(bpy.context.object, c)

# ---- shared cloudgrove helpers ----
def lantern(x, y, z, s=1.0, glow='gold2'):
    C((x, y, z+.26*s), .17*s, .08*s, .15*s, 'lapis', 6)
    S((x, y, z), (.15*s, .13*s, .18*s), glow, 0)
    C((x, y, z-.24*s), .13*s, .1*s, .09*s, 'darkwood', 6)
    for sx in (-1, 1):
        L((x+sx*.14*s, y, z-.2*s), (x+sx*.14*s, y, z+.2*s), .016*s, .016*s, 'brass', 4)

def feather(x, y, z, h=.5, c='feather2', lean=0.0):
    L((x, y, z), (x+lean, y, z+h), .014, .008, 'feather', 4)
    S((x+lean*.6, y, z+h*.62), (.055, .018, h*.36), c, 0)

def mug(x, y, z, c='sky'):
    C((x, y, z+.06), .055, .048, .12, c, 7)
    ring((x+.07, y, z+.06), .04, .012, c, (0, math.radians(90), 0), maj=7, mnr=2)

def book(x, y, z, c='lapis', w=.3, d=.22, t=.05, yaw=0.0):
    B((x, y, z+t/2), (w, d, t), c, (0, 0, yaw))
    B((x, y, z+t/2), (w*.92, d*.9, t*1.04), 'paper', (0, 0, yaw))

def scroll(x, y, z, c='silk', r=.06, ln=.5, rot=(math.radians(90), 0, 0)):
    C((x, y, z), r, r, ln, 'paper', 7, rot)
    ring((x, y, z), r+.008, .014, c, maj=8, mnr=2)

def cushion(x, y, z, c='silk', s=.3):
    S((x, y, z), (s, s*.92, s*.42), c, 0)
    ring((x, y, z), s*.9, .022, 'gold', maj=10, mnr=2)

def stool(x, y, z, c='lapis2'):
    C((x, y, z+.44), .27, .27, .08, 'wood', 9)
    C((x, y, z+.5), .24, .24, .05, c, 9)
    for i in range(3):
        a = i*math.tau/3 + .4
        L((x+.17*math.cos(a), y+.17*math.sin(a), z+.42),
          (x+.22*math.cos(a), y+.22*math.sin(a), z), .032, .028, 'darkwood', 5)

def jar(x, y, z, c='lapis2', s=1.0):
    C((x, y, z+.12*s), .08*s, .07*s, .24*s, c, 7)
    C((x, y, z+.26*s), .085*s, .085*s, .04*s, 'gold', 7)
    B((x, y-.075*s, z+.12*s), (.09*s, .014, .11*s), 'paper')  # blank label

# ---- 12 props ----
def perch_inn_counter():
    # perch (Perch Inn): counter with perch-rail front owls can grip
    B((0, .12, .5), (2.2, .6, .92), 'wood')
    B((0, -.19, .52), (2.05, .04, .78), 'lapis')                # lapis front
    for i, x in enumerate((-.75, -.25, .25, .75)):              # feather inlay
        feather(x, -.23, .3, .42, 'gold' if i % 2 else 'feather2')
    L((-1.05, -.46, .72), (1.05, -.46, .72), .055, .055, 'feather', 7)  # perch rail
    for sx in (-1, 1):
        L((sx*.95, -.2, .5), (sx*.95, -.46, .72), .03, .03, 'darkwood', 5)
        C((sx*1.0, -.46, .72), .065, .06, .07, 'brass', 6, (0, math.radians(90), 0))
    B((0, .1, 1.0), (2.36, .78, .09), 'cloud2')                 # cloud-white top
    B((0, -.3, 1.02), (2.36, .05, .05), 'gold')
    B((-.35, -.02, 1.08), (.56, .38, .035), 'paper', (0, 0, .07))  # blank ledger
    B((-.35, -.02, 1.065), (.6, .42, .02), 'lapis', (0, 0, .07))
    mug(.45, -.12, 1.05, 'sky'); mug(.68, .05, 1.05, 'silk'); mug(.3, .18, 1.05, 'silkpink')
    jar(-.88, .2, 1.05, 'violet', .9)
    # hanging lanterns from a slim arch over the counter
    for sx in (-1, 1):
        L((sx*1.08, .28, 0), (sx*1.08, .28, 1.95), .035, .03, 'darkwood', 6)
    L((-1.08, .28, 1.95), (1.08, .28, 1.95), .03, .03, 'darkwood', 6)
    for x in (-.55, .55):
        L((x, .28, 1.95), (x, .28, 1.78), .012, .012, 'rope', 4)
        lantern(x, .28, 1.5, .8)
    feather(0, .28, 1.95, .24, 'gold')                          # crest feather
    stool(-.7, -.85, 0, 'sky'); stool(.55, -.85, 0, 'silk')

def perch_roost_bunk():
    # perch: roost bunk, perch bar, feather quilt, nest cushion
    for sx in (-1, 1):
        for sy in (-1, 1):
            L((sx*1.0, sy*.42, 0), (sx*1.0, sy*.42, 1.55), .05, .042, 'darkwood', 6)
    B((0, 0, .42), (2.1, .95, .14), 'wood')                     # lower bunk base
    B((0, 0, .56), (1.98, .88, .14), 'cloud')                   # mattress
    B((.3, 0, .66), (1.3, .9, .08), 'sky')                      # sky quilt
    for i, x in enumerate((-.05, .3, .65)):                     # feather stripes
        B((x, 0, .71), (.18, .86, .025), ('feather2', 'gold2', 'silk2')[i])
    # nest cushion: ring of twigs + soft centre at head end
    ring((-.72, 0, .68), .3, .07, 'feather', maj=10, mnr=3)
    S((-.72, 0, .68), (.26, .24, .1), 'cloud2', 0)
    feather(-.85, .18, .72, .3, 'gold', -.12); feather(-.6, -.2, .72, .26, 'feather2', .1)
    # upper perch bar + hanging nest basket
    L((-1.0, -.1, 1.5), (1.0, -.1, 1.5), .04, .04, 'feather', 7)
    L((-1.0, .42, 1.5), (1.0, .42, 1.5), .03, .03, 'darkwood', 6)
    for x in (-.6, 0, .6):
        L((x, -.1, 1.5), (x, .42, 1.5), .02, .02, 'rope', 4)
    C((.68, .16, 1.08), .3, .22, .34, 'feather2', 9)            # hanging nest
    ring((.68, .16, 1.26), .3, .03, 'feather', maj=10, mnr=2)
    S((.68, .16, 1.28), (.24, .22, .09), 'silk2', 0)
    for dx in (-.18, .18):
        L((.68+dx, .16, 1.24), (.68, .16, 1.5), .013, .013, 'rope', 4)
    lantern(-1.0, -.62, .95, .8)
    L((-1.0, -.62, 0), (-1.0, -.62, .72), .028, .025, 'darkwood', 5)
    B((.35, -.78, .05), (1.2, .42, .04), 'lapis2')              # bedside rug
    B((.35, -.78, .08), (.9, .3, .02), 'sky')
    jar(1.22, -.55, 0, 'sky', .9)

def dewdrift_nursery_tray():
    # dewdrift (Dewdrift Conservatory): suspended seedling trays, dew globes
    for sx in (-1, 1):
        L((sx*1.05, .3, 0), (sx*1.05, .3, 2.0), .045, .038, 'darkwood', 6)
        L((sx*1.05, -.35, 0), (sx*1.05, .3, 2.0), .032, .028, 'wood', 5)
    L((-1.12, .3, 2.02), (1.12, .3, 2.02), .035, .035, 'darkwood', 6)
    trays = [(-.55, 1.52), (.55, 1.52), (0, .92)]
    for tx, tz in trays:
        B((tx, .05, tz), (.95, .55, .07), 'wood')               # tray
        B((tx, .05, tz+.06), (.88, .48, .05), 'night')          # soil
        for dx in (-.4, .4):
            L((tx+dx, .05, tz+.04), (tx+dx*.4, .3, 2.0), .012, .012, 'rope', 4)
        for i, dx in enumerate((-.3, 0, .3)):                   # seedlings
            for dy in (-.13, .13):
                L((tx+dx, .05+dy, tz+.08), (tx+dx, .05+dy, tz+.24), .014, .01, 'leaf', 4)
                S((tx+dx, .05+dy, tz+.3), (.09, .06, .07), 'leaf2' if i % 2 else 'leaf', 0)
                if (i + (dy > 0)) % 2 == 0:
                    S((tx+dx, .05+dy, tz+.4), (.035,)*3, 'dew', 0)  # dew globe
        B((tx, -.26, tz+.02), (.3, .02, .14), 'paper')          # blank tray label
    # watering can + dew jar on the floor
    C((-.95, -.55, .18), .17, .14, .36, 'silk', 9)
    L((-.82, -.55, .3), (-.45, -.62, .48), .04, .025, 'silk', 6)  # spout
    C((-.42, -.63, .5), .07, .05, .06, 'gold', 7, (0, math.radians(50), 0))
    ring((-1.12, -.55, .34), .13, .02, 'silk', (0, math.radians(90), 0), maj=8, mnr=2)
    jar(.95, -.5, 0, 'dew'); jar(1.18, -.28, 0, 'leaf', .85)
    lantern(0, -.62, .6, .8, 'dew')
    L((0, -.62, 0), (0, -.62, .38), .028, .025, 'darkwood', 5)

def cloudbell_bell_frame():
    # cloudbell (Cloudbell Bellhouse): fixed building bell in timber frame
    for sx in (-1, 1):
        L((sx*.85, .25, 0), (sx*.72, .1, 2.02), .07, .06, 'darkwood', 7)
        L((sx*.85, -.45, 0), (sx*.72, -.05, 1.2), .045, .04, 'wood', 6)
        B((sx*.85, -.1, .07), (.34, .85, .14), 'lapis')         # foot blocks
    L((-.85, .08, 2.06), (.85, .08, 2.06), .06, .06, 'darkwood', 7)  # head beam
    L((-.8, .05, 1.25), (.8, .05, 1.25), .035, .035, 'wood', 6)
    for sx in (-1, 1):
        L((sx*.72, .08, 2.0), (0, .08, 1.62), .03, .026, 'wood', 5)  # braces
    # the bell: flared bronze body, crown, clapper (building bell, fixed)
    C((0, .05, 1.86), .13, .17, .16, 'brass', 9)
    C((0, .05, 1.58), .42, .2, .48, 'gold', 11)
    ring((0, .05, 1.36), .43, .045, 'brass', maj=12, mnr=3)
    ring((0, .05, 1.66), .31, .028, 'lapis', maj=11, mnr=2)
    S((0, .05, 1.3), (.09, .09, .11), 'iron', 0)                # clapper
    L((.3, .05, 1.32), (.78, -.3, .25), .022, .022, 'rope', 5)  # bell rope
    ring((.82, -.36, .16), .17, .05, 'rope', maj=9, mnr=3)      # rope coil
    ring((.82, -.36, .3), .14, .045, 'feather2', maj=9, mnr=3)
    # tuning mallets + blank tone tablets on a side bench
    B((-.95, -.5, .42), (.85, .45, .07), 'wood')
    for sx in (-1, 1):
        B((-.95+sx*.34, -.5, .2), (.07, .38, .4), 'darkwood')
    for i, dx in enumerate((-.22, .05)):
        L((-.95+dx, -.62, .48), (-.95+dx+.18, -.4, .5), .02, .017, 'feather', 5)
        S((-.95+dx+.2, -.38, .52), (.07, .07, .07), ('cloud', 'silk2')[i], 0)
    B((-.72, -.55, .56), (.2, .03, .24), 'silver2', (-.2, 0, 0))  # blank tone tablet
    lantern(1.15, .35, .85, .85)
    L((1.15, .35, 0), (1.15, .35, .62), .03, .027, 'darkwood', 5)
    feather(0, .08, 2.0, .1, 'gold')                          # crest (<=2.2m)

def kitefen_kite_workbench():
    # kitefen (Kitefen Atelier): workbench, diamond kite frame + silk
    B((0, .08, .86), (2.1, .85, .09), 'wood')
    for sx in (-1, 1):
        B((sx*.95, .08, .42), (.1, .75, .84), 'darkwood')
    B((0, -.3, .45), (1.8, .04, .6), 'silk')                    # silk-teal front
    for i, x in enumerate((-.6, 0, .6)):
        B((x, -.33, .45), (.34, .02, .42), ('silk2', 'sky', 'silkpink')[i])
    # diamond kite on a leaning stand behind the bench
    kx, ky, kz = -.45, .32, 1.52
    pts = [(kx, ky, kz+.62), (kx+.5, ky, kz), (kx, ky, kz-.68), (kx-.5, ky, kz)]
    for i in range(4):
        L(pts[i], pts[(i+1) % 4], .024, .024, 'feather', 5)
    L(pts[0], pts[2], .02, .02, 'feather', 5)
    L(pts[3], pts[1], .02, .02, 'feather', 5)
    # silk panels: flattened cones filling two quadrants
    S((kx+.22, ky-.02, kz+.28), (.27, .02, .34), 'silk2', 0)
    S((kx-.22, ky-.02, kz-.3), (.27, .02, .36), 'silkpink', 0)
    S((kx, ky-.04, kz), (.09, .04, .09), 'gold', 0)
    L((kx, ky+.05, kz-.68), (kx, .45, .9), .028, .024, 'darkwood', 5)  # stand leg
    # kite tail with bows trailing to the bench edge
    tail = [(kx, ky-.05, kz-.68), (kx+.3, -.1, .95), (kx+.62, -.38, .92)]
    for i in range(2):
        L(tail[i], tail[i+1], .012, .012, 'rope', 4)
    for tx, ty, tz in ((kx+.16, -.02, 1.0), (kx+.46, -.26, .94)):
        S((tx-.07, ty, tz), (.07, .025, .045), 'gold', 0)
        S((tx+.07, ty, tz), (.07, .025, .045), 'sky', 0)
    # spools, shears, silk offcuts on top
    for i, (x, y, c) in enumerate(((.55, .3, 'silkpink'), (.78, .12, 'sky'), (.6, -.15, 'gold'))):
        C((x, y, .99), .075, .075, .17, c, 8)
        C((x, y, 1.09), .09, .09, .03, 'wood', 8)
        C((x, y, .9), .09, .09, .03, 'wood', 8)
    L((.15, -.25, .93), (.42, -.05, .93), .016, .008, 'silver', 4)   # shears
    L((.15, -.05, .93), (.42, -.25, .93), .016, .008, 'silver', 4)
    ring((.12, -.28, .93), .045, .013, 'iron', maj=7, mnr=2)
    ring((.12, -.02, .93), .045, .013, 'iron', maj=7, mnr=2)
    B((-.05, .28, .92), (.5, .34, .025), 'silk2', (0, 0, .15))  # silk offcut
    B((.02, .3, .94), (.4, .26, .02), 'sky', (0, 0, -.1))
    lantern(1.18, -.45, .75, .8)
    L((1.18, -.45, 0), (1.18, -.45, .53), .028, .025, 'darkwood', 5)
    stool(.35, -.85, 0, 'silk')

def kitefen_silk_rack():
    # kitefen: silk bolt/spool rack with hanging kite tails
    for sx in (-1, 1):
        L((sx*.95, .15, 0), (sx*.95, .15, 1.95), .05, .042, 'darkwood', 6)
        B((sx*.95, .0, .06), (.22, .7, .12), 'lapis')
    silk_cols = ('silk2', 'silkpink', 'sky', 'violet', 'gold2', 'silk')
    for ri, z in enumerate((1.72, 1.22, .72)):
        L((-1.0, .15, z), (1.0, .15, z), .032, .032, 'wood', 6)  # rail
        for i, x in enumerate((-.62, 0, .62)):                   # silk bolts
            c = silk_cols[(ri*3+i) % 6]
            C((x, .15, z-.05), .11, .11, .52, c, 9, (0, math.radians(90), 0))
            B((x-.1, .02, z-.34), (.34, .02, .42), c)            # draped end
            B((x-.1, .0, z-.34), (.26, .015, .34), 'cloud2')
    # spool shelf at base
    B((0, -.12, .3), (1.9, .4, .06), 'wood')
    for i, x in enumerate((-.75, -.45, -.15, .15, .45, .75)):
        C((x, -.12, .42), .06, .06, .16, silk_cols[i], 7)
        C((x, -.12, .51), .072, .072, .025, 'darkwood', 7)
    # hanging kite tails from the top rail ends
    for sx in (-1, 1):
        x = sx*1.12
        L((x, -.05, 1.95), (x+sx*.08, -.12, 1.0), .011, .011, 'rope', 4)
        for k in range(4):
            z = 1.78 - k*.22
            S((x+sx*.02*k-.07, -.08, z), (.07, .025, .045), silk_cols[k % 6], 0)
            S((x+sx*.02*k+.07, -.08, z), (.07, .025, .045), silk_cols[(k+3) % 6], 0)
    lantern(0, -.62, .55, .8)
    L((0, -.62, 0), (0, -.62, .34), .028, .025, 'darkwood', 5)

def zephyr_star_chart_table():
    # zephyr (Zephyr Observatory): chart table, blank star discs, astrolabe
    C((0, .05, .42), .62, .48, .84, 'lapis', 10)                # pedestal
    ring((0, .05, .86), .66, .05, 'gold', maj=12, mnr=2)
    C((0, .05, .92), .92, .92, .08, 'night', 14)                # chart top
    ring((0, .05, .97), .8, .025, 'gold', maj=14, mnr=2)
    ring((0, .05, .97), .52, .02, 'silver', maj=12, mnr=2)
    ring((0, .05, .97), .26, .018, 'gold2', maj=10, mnr=2)
    for i in range(9):                                          # blank star studs
        a = i*2.4; r = .3 + .45*((i*37) % 10)/10
        S((r*math.cos(a), .05+r*math.sin(a), .98), (.035, .035, .025),
          'gold2' if i % 2 else 'silver2', 0)
    S((0, .05, 1.0), (.09, .09, .05), 'moon', 0)                # centre moon disc
    # astrolabe: tilted brass rings on a stand
    ax, ay, az = .95, -.35, 1.18
    L((ax, ay, 0), (ax, ay, .92), .035, .03, 'darkwood', 6)
    C((ax, ay, .06), .24, .18, .12, 'lapis', 9)
    ring((ax, ay, az), .3, .028, 'brass', (math.radians(65), 0, .3), maj=12, mnr=3)
    ring((ax, ay, az), .24, .022, 'gold', (math.radians(20), .5, 0), maj=11, mnr=2)
    ring((ax, ay, az), .17, .018, 'silver', (math.radians(90), 0, .8), maj=10, mnr=2)
    S((ax, ay, az), (.06,)*3, 'gold2', 0)
    # blank chart discs leaning on a side rack
    B((-.95, .3, .5), (.07, .5, 1.0), 'darkwood', (0, 0, .12))
    for i, (dx, c) in enumerate(((0, 'night'), (.16, 'lapis2'), (.32, 'violet'))):
        C((-.82+dx, .18, .42), .34-i*.04, .34-i*.04, .035, c, 12,
          (math.radians(78), 0, 0))
        ring((-.82+dx, .1, .42), .3-i*.04, .02, 'gold', (math.radians(78), 0, 0), maj=12, mnr=2)
    lantern(-.55, -.72, .68, .85, 'moon')
    L((-.55, -.72, 0), (-.55, -.72, .46), .028, .025, 'darkwood', 5)
    stool(.45, -.85, 0, 'violet')
    book(-.25, -.55, .96, 'violet', .34, .26, .06, .3)

def zephyr_lens_telescope():
    # zephyr: brass/wood telescope on tripod, lens discs, stool
    # tube angled up toward +Y (sky), eyepiece low at front
    a = Vector((-.15, -.55, .95)); b = Vector((.25, .55, 1.85))
    L(a, b, .14, .19, 'wood', 10)
    mid1 = a.lerp(b, .35); mid2 = a.lerp(b, .7)
    ring(tuple(mid1), .165, .03, 'brass', maj=10, mnr=2)
    bpy.context.object.rotation_euler = (b-a).to_track_quat('Z', 'Y').to_euler()
    ring(tuple(mid2), .185, .03, 'brass', maj=10, mnr=2)
    bpy.context.object.rotation_euler = (b-a).to_track_quat('Z', 'Y').to_euler()
    # objective lens disc at the sky end
    C(tuple(b), .17, .17, .04, 'glass', 11)
    bpy.context.object.rotation_euler = (b-a).to_track_quat('Z', 'Y').to_euler()
    C(tuple(a), .06, .045, .16, 'brass', 7)                     # eyepiece
    bpy.context.object.rotation_euler = (b-a).to_track_quat('Z', 'Y').to_euler()
    # finder scope on top
    L(tuple(a.lerp(b, .45)+Vector((0, 0, .2))), tuple(a.lerp(b, .85)+Vector((0, 0, .2))),
      .045, .055, 'brass', 7)
    # mount + tripod
    S((.05, 0, 1.28), (.13, .13, .13), 'iron', 0)
    for i in range(3):
        ang = i*math.tau/3 + .6
        L((.05, 0, 1.24), (.05+.62*math.cos(ang), .62*math.sin(ang), 0),
          .04, .03, 'darkwood', 6)
    ring((.05, 0, .55), .34, .022, 'brass', maj=10, mnr=2)      # spreader ring
    # lens disc case + spare lenses on a low stand
    B((-.95, -.35, .5), (.6, .42, .06), 'wood')
    for sx in (-1, 1):
        B((-.95+sx*.24, -.35, .25), (.06, .36, .5), 'darkwood')
    for i, (dx, c) in enumerate(((-.16, 'glass'), (0, 'dew'), (.16, 'silver2'))):
        C((-.95+dx, -.42, .68), .13, .13, .03, c, 10, (math.radians(75), 0, 0))
        ring((-.95+dx, -.45, .68), .13, .018, 'brass', (math.radians(75), 0, 0), maj=10, mnr=2)
    book(-.95, -.18, .54, 'lapis', .36, .26, .06, -.15)         # blank observing log
    stool(.75, -.7, 0, 'sky')
    lantern(.95, .45, .7, .8, 'moon')
    L((.95, .45, 0), (.95, .45, .48), .028, .025, 'darkwood', 5)

def driftglass_route_shelf():
    # driftglass (Driftglass Archive): route-shard glass panes, ledgers
    for sx in (-1, 1):
        B((sx*.88, .08, 1.0), (.09, .44, 2.0), 'darkwood')
    B((0, .27, 1.0), (1.84, .05, 2.0), 'lapis')                 # lapis back
    B((0, .08, 2.05), (1.96, .52, .09), 'cloud2')
    feather(0, -.18, 1.98, .2, 'gold')
    glass_cols = ('glass', 'dew', 'silver2', 'sky')
    for si, z in enumerate((.14, .66, 1.18, 1.66)):
        B((0, .08, z), (1.84, .46, .06), 'wood')
        if si % 2 == 0:                                         # route-shard panes
            for i, x in enumerate((-.64, -.22, .2, .62)):
                B((x, .0, z+.24), (.34, .03, .42), glass_cols[(i+si) % 4],
                  (-.12, 0, .06*(i-1.5)))
                B((x, -.03, z+.24), (.38, .015, .05), 'brass', (-.12, 0, .06*(i-1.5)))
                S((x+.08, -.04, z+.3), (.03, .015, .03), 'gold2', 0)  # blank route stud
        else:                                                   # ledgers + scroll tubes
            for i, x in enumerate((-.66, -.44, -.22)):
                book(x, .02, z+.04, ('lapis', 'violet', 'silk')[i], .17, .3, .34)
                B((x, -.15, z+.22), (.1, .014, .16), 'paper')   # blank spine label
            for i, x in enumerate((.18, .44, .7)):
                scroll(x, .02, z+.13, ('gold', 'silk', 'violet')[i], .07, .44)
    lantern(-1.15, -.3, .6, .85)
    L((-1.15, -.3, 0), (-1.15, -.3, .38), .03, .027, 'darkwood', 5)
    cushion(1.15, -.45, .16, 'violet', .3)
    book(1.15, -.45, .3, 'lapis2', .34, .26, .06, .4)

def moonweave_reading_nook():
    # moonweave_reading: crescent reading nook, cushions, book stand
    # crescent back: arc of night-blue panels with moon studs
    for i in range(7):
        a = math.radians(-75 + i*25)
        x, y = 1.05*math.sin(a), .55 - .55*math.cos(a) + .35
        B((x, y, .95), (.5, .07, 1.9), 'night', (0, 0, -a))
        S((x, y-.06, 1.55), (.045, .025, .045), 'gold2', 0)
        S((x, y-.06, 1.15), (.035, .02, .035), 'silver2', 0)
    # crescent moon crest (two offset discs read as crescent from front)
    C((0, .32, 1.97), .2, .2, .05, 'moon', 12, (math.radians(90), 0, 0))
    C((.09, .28, 2.01), .16, .16, .05, 'night', 12, (math.radians(90), 0, 0))
    # low reading platform + cushions
    C((0, -.05, .14), .95, .85, .28, 'lapis', 12)
    C((0, -.05, .3), .88, .88, .06, 'violet', 12)
    cushion(-.45, .18, .42, 'silk', .32)
    cushion(.42, .2, .42, 'silkpink', .3)
    cushion(0, -.42, .4, 'sky', .28)
    # book stand with open blank book
    L((0, -.05, .33), (0, -.05, .78), .035, .03, 'darkwood', 6)
    B((-.17, -.08, .86), (.34, .03, .44), 'paper', (-.5, 0, .18))
    B((.17, -.08, .86), (.34, .03, .44), 'paper', (-.5, 0, -.18))
    B((0, -.02, .8), (.7, .04, .06), 'gold', (-.5, 0, 0))
    # moon lanterns on slim posts
    for sx in (-1, 1):
        L((sx*1.18, -.5, 0), (sx*1.18, -.5, 1.15), .028, .024, 'darkwood', 5)
        lantern(sx*1.18, -.5, 1.32, .9, 'moon')
    book(-.85, -.62, 0, 'violet', .36, .27, .07, .3)
    book(-.82, -.6, .07, 'lapis', .32, .24, .06, -.1)
    scroll(.85, -.6, .07, 'gold', .06, .5, (0, math.radians(90), 0))

def silverwind_herbarium_baskets():
    # silverwind_herbarium: suspended root baskets, silver herbs, drying rack
    for sx in (-1, 1):
        L((sx*1.1, .32, 0), (sx*1.1, .32, 2.02), .045, .038, 'darkwood', 6)
        L((sx*1.1, -.3, 0), (sx*1.1, .32, 2.02), .03, .026, 'wood', 5)
    L((-1.18, .32, 2.04), (1.18, .32, 2.04), .035, .035, 'darkwood', 6)
    baskets = [(-.72, 1.38), (0, 1.58), (.72, 1.38), (0, .8)]
    for bx, bz in baskets:
        C((bx, .05, bz), .3, .2, .36, 'feather', 8)             # root basket
        ring((bx, .05, bz+.18), .3, .03, 'feather2', maj=8, mnr=2)
        for dx in (-.22, .22):
            L((bx+dx, .05, bz+.16), (bx, .32, 2.02), .011, .011, 'rope', 4)
        for i in range(3):                                      # silver herb sprigs
            a = i*2.1 + bx
            hx, hy = bx+.14*math.cos(a), .05+.12*math.sin(a)
            L((hx, hy, bz+.16), (hx+.05*math.cos(a), hy, bz+.4), .012, .008, 'silver', 4)
            C((hx+.06*math.cos(a), hy, bz+.48), .055, .02, .18,
              'silver2' if i % 2 else 'leaf2', 6)
        B((bx, -.27, bz+.02), (.2, .015, .13), 'paper')         # blank label
    # drying rack with hanging herb bundles at front
    for sx in (-1, 1):
        L((sx*.8, -.62, 0), (sx*.8, -.62, .95), .032, .028, 'wood', 5)
    L((-.85, -.62, .97), (.85, -.62, .97), .028, .028, 'wood', 6)
    for i, x in enumerate((-.55, -.18, .18, .55)):
        L((x, -.62, .97), (x, -.62, .82), .01, .01, 'rope', 4)
        C((x, -.62, .62), .05, .13, .4, ('silver', 'leaf', 'silver2', 'leaf2')[i], 7)
        ring((x, -.62, .8), .055, .016, 'rope', maj=7, mnr=2)
    jar(-1.15, -.45, 0, 'silver', .9)
    lantern(0, -.95, .5, .75, 'silver2')
    L((0, -.95, 0), (0, -.95, .3), .026, .024, 'darkwood', 5)

def skyhall_windscript_dais():
    # throne (The Skyhall): low dais, windscript banner poles, feather crest
    C((0, .1, .14), 1.15, 1.3, .28, 'lapis', 12)                # dais steps
    C((0, .1, .36), .92, 1.05, .18, 'lapis2', 12)
    C((0, .1, .47), .8, .8, .05, 'cloud2', 12)
    ring((0, .1, .5), .78, .03, 'gold', maj=14, mnr=2)
    # high-backed sky seat (perch throne) at back of dais
    B((0, .42, .72), (.72, .55, .16), 'wood')                   # seat
    cushion(0, .38, .84, 'violet', .3)
    B((0, .68, 1.25), (.78, .09, 1.35), 'lapis')                # tall back
    B((0, .62, 1.25), (.62, .04, 1.18), 'night')
    for i, dx in enumerate((-.24, -.12, 0, .12, .24)):          # feather crest fan
        feather(dx, .6, 1.78, .34-abs(dx)*.5, 'gold' if i % 2 else 'feather2', dx*1.2)
    S((0, .56, 1.5), (.09, .04, .09), 'moon', 0)
    for sx in (-1, 1):                                          # armrests = perch rails
        L((sx*.42, .12, 1.02), (sx*.42, .62, 1.02), .04, .04, 'feather', 6)
        L((sx*.42, .14, .5), (sx*.42, .14, 1.0), .032, .03, 'darkwood', 5)
    # windscript banner poles flanking (abstract stroke banners, blank)
    for sx in (-1, 1):
        x = sx*1.25
        L((x, .35, 0), (x, .35, 2.1), .04, .033, 'darkwood', 6)
        C((x, .35, .07), .2, .15, .14, 'lapis', 8)
        S((x, .35, 2.14), (.055,)*3, 'gold', 0)
        B((x-sx*.22, .35, 1.62), (.4, .03, .85), 'cloud')       # banner cloth
        for k in range(3):                                      # windscript strokes (abstract)
            z = 1.88 - k*.24
            L((x-sx*.22-.12, .32, z), (x-sx*.22+.1, .32, z+.07), .016, .012, 'lapis2', 4)
            L((x-sx*.22+.02, .32, z-.09), (x-sx*.22-.08, .32, z-.02), .014, .01, 'silk', 4)
        B((x-sx*.22, .35, 1.16), (.4, .03, .09), 'gold')        # banner hem
        lantern(x, -.25, .72, .85)
        L((x, -.25, 0), (x, -.25, .5), .03, .027, 'darkwood', 5)
    # offering bowls at dais foot
    for sx in (-1, 1):
        C((sx*.55, -.85, .1), .2, .12, .2, 'brass', 9)
        S((sx*.55, -.85, .22), (.14, .13, .07), 'feather2', 0)

PROPS = [
 ('perch_inn_counter', perch_inn_counter, 'Perch Inn counter with perch-rail front, feather inlay, hanging lanterns, blank ledger and mugs (perch)'),
 ('perch_roost_bunk', perch_roost_bunk, 'Roost bunk with perch bar, feather-striped sky quilt, nest cushion and hanging nest basket (perch)'),
 ('dewdrift_nursery_tray', dewdrift_nursery_tray, 'Suspended seedling nursery trays with dew globes, watering can and dew jars (dewdrift)'),
 ('cloudbell_bell_frame', cloudbell_bell_frame, 'Bellhouse timber frame with fixed building bell, rope coil, tuning mallets and blank tone tablet (cloudbell)'),
 ('kitefen_kite_workbench', kitefen_kite_workbench, 'Kite workbench with diamond kite frame and silk panels, tail bows, spools and shears (kitefen)'),
 ('kitefen_silk_rack', kitefen_silk_rack, 'Silk bolt and spool rack with draped silk ends and hanging kite tails (kitefen)'),
 ('zephyr_star_chart_table', zephyr_star_chart_table, 'Star chart table with blank chart rings and star studs, brass astrolabe and chart discs (zephyr)'),
 ('zephyr_lens_telescope', zephyr_lens_telescope, 'Brass-banded telescope on tripod with finder scope, lens disc stand and blank log (zephyr)'),
 ('driftglass_route_shelf', driftglass_route_shelf, 'Archive shelf of route-shard glass panes, blank-labelled ledgers and scroll tubes (driftglass)'),
 ('moonweave_reading_nook', moonweave_reading_nook, 'Crescent reading nook with moon crest, cushions, book stand and moon lanterns (moonweave_reading)'),
 ('silverwind_herbarium_baskets', silverwind_herbarium_baskets, 'Suspended root baskets of silver herbs with blank labels and a drying rack (silverwind_herbarium)'),
 ('skyhall_windscript_dais', skyhall_windscript_dais, 'Skyhall dais with perch seat, feather crest fan and windscript banner poles (throne)'),
]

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
kit, mat = 'cloudgrove_interiors', 'CloudgroveInteriorsVertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert row['size_m'][1] <= 2.2, ('height', name, row['size_m'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_cloudgrove_interiors.py',
         tri_budget=TRI_BUDGET, props=rows), indent=2) + '\n')
print('DONE', len(all_rows), flush=True)

if sheet_path:
    clear(); sheet_path.parent.mkdir(parents=True, exist_ok=True)
    for i, row in enumerate(all_rows):
        bpy.ops.import_scene.gltf(filepath=str(ROOT / 'art/models' / row['kit'] / (row['id'] + '.glb')))
        for ob in bpy.context.selected_objects:
            if ob.parent is None:
                ob.location = ((i % 4) * 4.4 - 6.6, -(i // 4) * 5.6 + 5.6, 0)
    bpy.ops.mesh.primitive_plane_add(size=60, location=(0, 0, -.01))
    pl = bpy.context.object; pm = bpy.data.materials.new('g'); pm.use_nodes = True
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.42, .5, .58, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.7, .8, .88, 1); sc.world = w
    sun = bpy.data.lights.new('s', 'SUN'); sun.energy = 3.5
    so = bpy.data.objects.new('s', sun); so.rotation_euler = (math.radians(50), 0, math.radians(-30))
    sc.collection.objects.link(so)
    cam = bpy.data.cameras.new('c'); cam.type = 'ORTHO'; cam.ortho_scale = 19.5
    co = bpy.data.objects.new('c', cam); co.location = (0, -26, 15)
    co.rotation_euler = (math.radians(62), 0, 0); sc.collection.objects.link(co); sc.camera = co
    sc.render.engine = 'CYCLES'; sc.cycles.samples = 8; sc.cycles.device = 'CPU'
    sc.render.resolution_x = 1900; sc.render.resolution_y = 1425
    sc.render.filepath = str(sheet_path); bpy.ops.render.render(write_still=True)
    print('SHEET', sheet_path, flush=True)
