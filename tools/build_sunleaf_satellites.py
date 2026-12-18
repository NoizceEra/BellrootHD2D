"""Sunleaf + lodge satellites interiors kit: area-specific props for
sunleaf_tailor, reedwatch_house, amber_seedbank (3 each) and the three
rootways bramble_rootway, sky_rootway, fen_rootway (1 signature prop
each) - clears the interior queue in docs/AGENT_COORDINATION.md.
Blank patterns/logs/labels only (no text/numerals), cozy, lantern motif.
Weather fixed per region; no player weather bells.
Run: blender --background --factory-startup --python tools/build_sunleaf_satellites.py -- [--sheet /abs/sheet.png]
Writes art/models/sunleaf_satellites/ (+MANIFEST.json). Z up, -Y faces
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
random.seed(12183)
PAL = dict(sky='7fb8e0', skydeep='3a6ea8', lapis='2a4a9a', lapis2='4a6ec9',
           cloud='fdf6ec', cloud2='e8eef8', gold='e8b84e', gold2='ffe2a0',
           feather='8a6a42', feather2='c9a86a', darkwood='4a3620',
           wood='9a7a52', silk='2e9a92', silk2='5ec9bc', silkpink='e88ab0',
           violet='7a5ea8', moon='f2e8c9', brass='b08a4c', iron='4a4f58',
           paper='fff8e6', leaf='4a8a5e', leaf2='7ab87a', silver='c9d4dc',
           silver2='e8f0f4', glass='a8d8e8', night='2a3558', russet='c96a3a',
           rope='c8a878', dew='9ad4e8', berry='7a4a6a', white='fdf6ec', cream='f5e6c4', twine='b8a888', cork='d8a868')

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

# ---- sunleaf_tailor ----
def sunleaf_cutting_table():
    # sunleaf_tailor: wide cutting table, sun-gold cloth, pattern pieces
    B((0, .05, .88), (2.3, .95, .09), 'wood')
    for sx in (-1, 1):
        B((sx*1.02, .05, .44), (.11, .8, .88), 'darkwood')
    B((0, -.36, .48), (1.95, .04, .62), 'leaf')                 # moss-green front
    for i, x in enumerate((-.68, 0, .68)):                      # sun inlay discs
        C((x, -.4, .52), .16, .16, .03, 'gold' if i != 1 else 'gold2', 10, (math.radians(90), 0, 0))
        feather(x, -.42, .3, .2, 'leaf2')
    B((-.35, .02, .95), (1.35, .72, .035), 'gold2', (0, 0, .05))   # cloth spread
    B((-.35, .02, .975), (1.1, .52, .02), 'silkpink', (0, 0, -.04))
    for i, (x, y, yaw) in enumerate(((-.75, -.12, .2), (-.3, .16, -.15), (.12, -.14, .1))):
        B((x, y, 1.0), (.42, .3, .015), 'paper', (0, 0, yaw))   # blank pattern pieces
    # shears: two blades + ring handles
    L((.62, -.2, .96), (.92, .02, .96), .022, .008, 'silver', 4)
    L((.62, .08, .96), (.92, -.14, .96), .022, .008, 'silver2', 4)
    ring((.56, -.24, .96), .055, .014, 'brass', maj=8, mnr=2)
    ring((.56, .12, .96), .055, .014, 'brass', maj=8, mnr=2)
    for i, c in enumerate(('silk', 'violet', 'russet', 'sky')):  # thread spools
        x = .78 + (i % 2) * .22; y = .24 - (i // 2) * .24
        C((x, y, 1.0), .055, .055, .13, c, 8)
        C((x, y, 1.08), .07, .07, .025, 'wood', 8)
    # measuring ribbon draped off front edge (blank ticks as studs)
    B((-.95, -.44, .68), (.09, .02, .5), 'cream')
    for k in range(4):
        B((-.95, -.46, .86 - k * .12), (.05, .012, .02), 'russet')
    lantern(1.25, -.55, .62, .8, 'gold2')
    L((1.25, -.55, 0), (1.25, -.55, .38), .028, .025, 'darkwood', 5)
    stool(-.55, -.85, 0, 'leaf'); cushion(.45, -.85, .16, 'gold', .3)

def sunleaf_pattern_wall():
    # sunleaf_tailor: leaning pattern board, oldest beside newest (blank)
    for sx in (-1, 1):
        L((sx*1.0, .3, 0), (sx*1.0, .3, 2.05), .045, .038, 'darkwood', 6)
        L((sx*1.0, -.42, 0), (sx*1.0, .3, 1.15), .03, .026, 'wood', 5)
    L((-1.08, .3, 2.07), (1.08, .3, 2.07), .035, .035, 'darkwood', 6)
    B((0, .26, 1.28), (2.05, .05, 1.42), 'leaf')                # moss board
    B((0, .22, 1.28), (1.9, .03, 1.28), 'cream')
    cols = ('gold2', 'silk2', 'silkpink', 'sky', 'violet', 'russet')
    for i in range(6):                                          # pinned patterns
        x = -.72 + (i % 3) * .72; z = 1.62 - (i // 3) * .68
        B((x, .19, z), (.52, .02, .52), cols[i], (0, 0, (i % 2 - .5) * .12))
        B((x, .17, z), (.4, .015, .4), 'paper', (0, 0, (i % 2 - .5) * .2))
        S((x, .15, z + .24), (.035,) * 3, 'gold', 0)            # pin
        feather(x - .14, .16, z - .16, .26, 'feather2', .06)
    # hanging finished cloaks on pegs below board
    for i, x in enumerate((-.66, 0, .66)):
        S((x, .18, .52), (.05,) * 3, 'brass', 0)
        C((x, .14, .28), .3, .1, .5, cols[i * 2], 8)            # cloak cone
        ring((x, .14, .5), .12, .025, 'gold', maj=8, mnr=2)
    jar(-1.25, -.35, 0, 'gold', .9); jar(1.25, -.3, 0, 'leaf', .85)

def sunleaf_dress_forms():
    # sunleaf_tailor: three dress forms in keeper colours + bolt basket
    for i, (x, c, trim) in enumerate(((-.85, 'silk', 'gold'), (0, 'gold2', 'leaf'), (.85, 'violet', 'silver2'))):
        L((x, .1, 0), (x, .1, .78), .035, .03, 'darkwood', 6)
        for k in range(3):
            a = k * math.tau / 3 + i
            L((x, .1, .06), (x + .26 * math.cos(a), .1 + .26 * math.sin(a), 0), .022, .018, 'darkwood', 4)
        C((x, .1, 1.12), .3, .17, .72, c, 10)                   # skirt/robe
        S((x, .1, 1.52), (.2, .16, .24), c, 0)                  # torso
        ring((x, .1, 1.34), .2, .03, trim, maj=10, mnr=2)       # sash
        C((x, .1, 1.78), .07, .09, .1, 'wood', 7)               # neck cap
        feather(x + .12, .02, 1.42, .3, trim, .14)              # shoulder feather
        B((x, -.16, 1.02), (.2, .02, .26), 'paper')             # blank tag
    C((1.35, -.55, .26), .32, .24, .52, 'feather', 9)           # bolt basket
    ring((1.35, -.55, .52), .32, .03, 'feather2', maj=10, mnr=2)
    for i, c in enumerate(('sky', 'silkpink', 'leaf2')):
        L((1.22 + i * .13, -.55, .45), (1.16 + i * .16, -.62, 1.05), .07, .07, c, 7)
    cushion(-1.35, -.5, .16, 'silk2', .3)
    lantern(-1.35, .35, .6, .75, 'gold2')
    L((-1.35, .35, 0), (-1.35, .35, .36), .026, .024, 'darkwood', 5)

# ---- reedwatch_house: marsh bellhouse, rising-water bells ----
def reedwatch_water_bells():
    # reedwatch_house: four bells, three for rising water, fourth waiting
    for sx in (-1, 1):
        L((sx*1.05, .3, 0), (sx*1.05, .3, 2.05), .05, .042, 'darkwood', 6)
        L((sx*1.05, -.42, 0), (sx*1.05, .3, 1.1), .032, .028, 'wood', 5)
    L((-1.14, .3, 2.08), (1.14, .3, 2.08), .04, .04, 'darkwood', 6)
    for i, x in enumerate((-.78, -.26, .26, .78)):
        z = 1.62 - (0.14 if i == 3 else 0)          # fourth bell hangs lower, waiting
        L((x, .3, 2.05), (x, .3, z + .28), .012, .012, 'rope', 4)
        C((x, .3, z + .18), .09, .13, .14, 'brass', 8)
        C((x, .3, z), .21, .1, .3, 'gold' if i < 3 else 'silver', 10)
        ring((x, .3, z - .15), .21, .028, 'brass', maj=11, mnr=2)
        S((x, .3, z - .2), (.05,) * 3, 'iron', 0)
        B((x, .05, z - .34), (.17, .02, .13), 'paper')   # blank tag
    # water gauge post with blank level bands (no numerals)
    L((1.35, -.35, 0), (1.35, -.35, 1.5), .04, .035, 'wood', 6)
    for k, c in enumerate(('silk2', 'sky', 'lapis2', 'russet')):
        B((1.35, -.4, .35 + k * .3), (.16, .03, .14), c)
    ring((-1.32, -.4, .13), .19, .055, 'rope', maj=10, mnr=3)
    lantern(-1.32, .25, .6, .8, 'silk2')
    L((-1.32, .25, 0), (-1.32, .25, .36), .027, .025, 'darkwood', 5)

def reedwatch_reed_screen():
    # reedwatch_house: woven reed screen, lily cushion, frog-green palette
    for sx in (-1, 1):
        L((sx*1.1, .25, 0), (sx*1.1, .25, 1.9), .04, .035, 'darkwood', 6)
    L((-1.16, .25, 1.92), (1.16, .25, 1.92), .032, .032, 'darkwood', 6)
    L((-1.1, .25, .18), (1.1, .25, .18), .028, .028, 'wood', 5)
    for i in range(11):                              # vertical reeds
        x = -1.0 + i * .2
        L((x, .25, .18), (x + (i % 3 - 1) * .03, .25, 1.88), .022, .016,
          'leaf' if i % 2 else 'leaf2', 5)
        if i % 3 == 0:
            C((x, .25, 1.72), .045, .03, .24, 'feather', 6)   # reed head
    for z in (.55, 1.05, 1.55):                      # woven bands
        B((0, .21, z), (2.05, .03, .09), 'twine')
    for i, x in enumerate((-.6, 0, .6)):             # lily pads pinned on screen
        C((x, .17, 1.28), .17, .17, .03, 'leaf', 9, (math.radians(90), 0, 0))
        S((x, .14, 1.32), (.06, .04, .06), 'silkpink', 0)
    cushion(-.55, -.55, .18, 'leaf2', .36)
    cushion(.35, -.6, .18, 'silk2', .32)
    jar(1.05, -.55, 0, 'leaf', .9); mug(-1.1, -.5, 0, 'silk2')
    B((0, -.62, .04), (1.6, .42, .035), 'leaf')
    B((0, -.62, .065), (1.25, .28, .02), 'cream')

def reedwatch_keeper_desk():
    # reedwatch_house: keeper desk, blank water log, lantern, mended boots
    B((0, .05, .84), (1.9, .8, .09), 'wood')
    for sx in (-1, 1):
        B((sx*.82, .05, .42), (.12, .68, .84), 'darkwood')
    B((0, -.32, .46), (1.55, .04, .55), 'leaf')
    for i, x in enumerate((-.48, 0, .48)):
        B((x, -.35, .48), (.4, .02, .38), 'leaf2')
        S((x, -.38, .48), (.038,) * 3, 'brass', 0)
    book(-.42, -.02, .89, 'leaf', .6, .44, .07, -.06)   # blank water log
    feather(.02, -.26, .9, .34, 'feather2', .22)
    jar(-.82, .26, .89, 'night', .72)
    # tide staff leaning on desk with blank bands
    L((.95, -.3, 0), (.78, .12, 1.62), .03, .024, 'wood', 6)
    for k, c in enumerate(('silk2', 'sky', 'gold')):
        ring((.9 - k * .05, -.18 + k * .13, .5 + k * .42), .045, .016, c, maj=7, mnr=2)
    lantern(.55, .18, 1.18, .85, 'silk2')
    L((.55, .18, .89), (.55, .18, .96), .05, .06, 'darkwood', 6)
    for sx in (-1, 1):                               # mended wading boots
        x = sx * .28 - .55
        C((x, -.62, .24), .11, .13, .48, 'leaf', 8)
        B((x, -.74, .05), (.17, .34, .09), 'darkwood')
        B((x, -.72, .3), (.14, .02, .16), 'gold2')   # patch
    stool(.35, -.8, 0, 'leaf2')

# ---- amber_seedbank: greenhouse seed vault ----
def amber_seed_vault():
    # amber_seedbank: amber-glass seed vault cabinet, blank labels
    B((0, .24, 1.0), (1.6, .44, 2.0), 'darkwood')
    B((0, 0, 1.98), (1.72, .56, .1), 'gold')
    for r in range(3):
        z = .48 + r * .52
        B((0, -.01, z), (1.42, .03, .42), 'night')
        for i in range(4):
            x = -.54 + i * .36
            C((x, -.06, z), .11, .095, .3, ('gold2', 'gold', 'russet', 'cream')[(i + r) % 4], 8)
            C((x, -.06, z + .17), .115, .115, .045, 'brass', 8)
            B((x, -.16, z), (.13, .015, .15), 'paper')       # blank label
            S((x, -.06, z - .02), (.055, .05, .08), 'leaf2', 0)  # seed glow
    for sx in (-1, 1):
        L((sx*.86, -.15, 0), (sx*.86, -.15, 1.95), .035, .03, 'wood', 5)
    feather(0, .1, 2.03, .16, 'gold')
    jar(-1.15, -.4, 0, 'gold', .9); jar(1.15, -.35, 0, 'leaf', .85)
    cushion(0, -.75, .16, 'gold2', .32)

def amber_germination_trays():
    # amber_seedbank: germination trays under amber glass domes
    B((0, .05, .78), (2.2, .85, .09), 'wood')
    for sx in (-1, 1):
        B((sx*1.0, .05, .39), (.11, .72, .78), 'darkwood')
    B((0, -.34, .42), (1.85, .04, .55), 'gold')
    for i, x in enumerate((-.7, 0, .7)):
        B((x, .05, .86), (.58, .55, .07), 'darkwood')        # tray
        B((x, .05, .91), (.5, .47, .04), 'night')            # soil
        S((x, .05, 1.08), (.27, .25, .3), 'gold2', 1)        # amber dome
        ring((x, .05, .93), .27, .025, 'brass', maj=12, mnr=2)
        for k in range(3):
            dx = -.14 + k * .14
            L((x + dx, .05, .93), (x + dx, .05, 1.1), .012, .009, 'leaf', 4)
            S((x + dx, .05, 1.16), (.07, .05, .06), 'leaf2', 0)
        B((x, -.3, .9), (.24, .02, .13), 'paper')            # blank label
    C((-1.25, -.5, .17), .16, .13, .34, 'silk', 9)           # watering can
    L((-1.12, -.5, .28), (-.78, -.56, .44), .038, .024, 'silk', 6)
    lantern(1.28, -.5, .6, .8, 'gold2')
    L((1.28, -.5, 0), (1.28, -.5, .36), .027, .025, 'darkwood', 5)
    stool(-.4, -.85, 0, 'gold')

def amber_seed_sorting():
    # amber_seedbank: sorting table, seed bowls, balance scale, sacks
    B((0, .08, .84), (2.1, .85, .09), 'wood')
    for sx in (-1, 1):
        B((sx*.95, .08, .42), (.11, .72, .84), 'darkwood')
    B((0, -.32, .46), (1.8, .04, .56), 'russet')
    for i, (x, y, c) in enumerate(((-.75, -.12, 'gold2'), (-.38, .22, 'leaf2'),
                                   (.05, -.15, 'cream'), (.42, .2, 'silkpink'))):
        C((x, y, .95), .17, .11, .13, 'brass', 10)           # sorting bowl
        S((x, y, 1.03), (.13, .12, .06), c, 0)               # seeds
    # balance scale
    L((.82, .18, .89), (.82, .18, 1.5), .026, .022, 'brass', 6)
    L((.48, .18, 1.5), (1.16, .18, 1.5), .018, .018, 'brass', 5)
    for sx in (-1, 1):
        x = .82 + sx * .32
        L((x, .18, 1.5), (x, .18, 1.28), .009, .009, 'iron', 4)
        C((x, .18, 1.24), .14, .09, .07, 'gold', 9)
    S((.5, .18, 1.3), (.09, .08, .05), 'gold2', 0)
    book(-.7, .3, .89, 'russet', .42, .3, .06, .1)           # blank ledger
    for i, (x, c) in enumerate(((-1.3, 'twine'), (1.32, 'leaf'))):  # seed sacks
        S((x, -.45, .36), (.3, .27, .34), c, 0)
        ring((x, -.45, .58), .16, .04, 'rope', maj=9, mnr=2)
        B((x, -.72, .34), (.22, .02, .16), 'paper')
    mug(.15, -.62, 0, 'gold')

# ---- rootways: one signature prop each ----
def bramble_seedroot_arch():
    # bramble_rootway: seedroot arch, root-worn cache, fallen-branch bench
    for sx in (-1, 1):
        L((sx*1.0, .3, 0), (sx*.82, .3, 1.55), .09, .065, 'darkwood', 7)
        L((sx*1.15, -.25, 0), (sx*.9, .22, 1.1), .05, .038, 'wood', 6)
        for k in range(3):                                   # root toes
            a = k * .7 - .7
            L((sx*1.0, .3, .12), (sx*1.0 + .38 * math.sin(a) * sx, .3 - .38 * math.cos(a), 0),
              .04, .025, 'darkwood', 5)
    # arching root over the top (segmented curve)
    pts = [(-.82, .3, 1.55), (-.45, .3, 1.95), (0, .3, 2.08), (.45, .3, 1.95), (.82, .3, 1.55)]
    for i in range(4):
        L(pts[i], pts[i + 1], .06, .055, 'darkwood', 7)
    for i, x in enumerate((-.5, -.15, .2, .55)):             # hanging seed pods
        z = 1.98 - abs(x) * .25
        L((x, .28, z), (x, .28, z - .22), .01, .01, 'twine', 4)
        C((x, .28, z - .34), .07, .1, .24, ('gold2', 'leaf2', 'cream', 'gold')[i], 7)
    # root-worn cache chest at arch foot
    B((0, -.15, .26), (.85, .5, .44), 'wood')
    B((0, -.15, .52), (.92, .56, .1), 'darkwood')
    B((0, -.42, .38), (.2, .03, .24), 'brass')
    S((0, -.45, .38), (.05,) * 3, 'gold', 0)
    for sx in (-1, 1):
        B((sx*.3, -.42, .3), (.07, .02, .4), 'iron')
    # fallen-branch bench (forest keeps its branches; this one is lent)
    L((-1.35, -.65, .34), (-.45, -.75, .38), .09, .075, 'feather', 7)
    cushion(-.9, -.7, .5, 'leaf2', .3)
    lantern(1.3, -.55, .58, .8, 'gold2')
    L((1.3, -.55, 0), (1.3, -.55, .34), .027, .025, 'darkwood', 5)
    jar(1.28, .15, 0, 'leaf', .85)

def sky_root_gallery_rail():
    # sky_rootway: suspended root gallery rail, opposing survey arrows (blank)
    L((-1.25, .35, 1.72), (1.25, .35, 1.72), .055, .05, 'darkwood', 7)  # sideways root
    L((-1.25, .35, 1.6), (1.25, .35, 1.84), .035, .03, 'wood', 6)
    for x in (-1.05, -.35, .35, 1.05):                       # hanging roots to floor
        L((x, .35, 1.7), (x + .08, .3, 0), .04, .055, 'darkwood', 6)
    L((-1.2, -.3, .82), (1.2, -.3, .82), .04, .04, 'feather', 7)   # gallery perch rail
    for x in (-1.05, 0, 1.05):
        L((x, -.3, 0), (x, -.3, .82), .032, .03, 'darkwood', 5)
    # opposing carved survey arrows on a post (abstract, blank)
    L((0, .05, 0), (0, .05, 1.55), .045, .04, 'wood', 6)
    B((-.3, .05, 1.38), (.62, .04, .16), 'sky')
    C((-.68, .05, 1.38), .02, .11, .2, 'sky', 6, (0, math.radians(-90), 0))
    B((.3, .05, 1.12), (.62, .04, .16), 'gold2')
    C((.68, .05, 1.12), .02, .11, .2, 'gold2', 6, (0, math.radians(90), 0))
    B((0, -.02, .82), (.3, .03, .2), 'paper')                # blank plaque
    for i, x in enumerate((-.8, -.25, .3, .85)):             # sky-dew globes on rail
        S((x, -.3, .95), (.075,) * 3, 'dew', 0)
        feather(x + .12, -.34, .82, .26, 'feather2', .1)
    cushion(-.65, -.75, .17, 'sky', .32)
    cushion(.55, -.78, .17, 'cloud2', .3)
    lantern(1.38, -.6, .62, .8, 'dew')
    L((1.38, -.6, 0), (1.38, -.6, .38), .027, .025, 'darkwood', 5)

def fen_tide_cellar_shelf():
    # fen_rootway: dry shelf above tide line, two blank flood accounts
    for sx in (-1, 1):
        L((sx*1.05, .28, 0), (sx*1.05, .28, 2.0), .05, .042, 'darkwood', 6)
    for z in (.62, 1.18, 1.74):
        B((0, .18, z), (2.2, .55, .07), 'wood')              # dry shelves
    B((0, -.12, .3), (2.2, .04, .16), 'silk2')               # tide-line band
    for i, x in enumerate((-.72, -.24, .24, .72)):           # sealed jars, top shelf
        jar(x, .18, 1.78, ('silk', 'sky', 'leaf', 'violet')[i], .95)
    # two flood accounts: paired blank ledgers on middle shelf, undated
    book(-.48, .1, 1.22, 'lapis', .55, .4, .09, .05)
    book(.42, .1, 1.22, 'russet', .55, .4, .09, -.05)
    feather(-.05, -.08, 1.24, .3, 'gold', .15)
    for i, x in enumerate((-.8, -.45, .55, .85)):            # bundles, low shelf
        C((x, .18, .82), .15, .12, .34, ('twine', 'leaf2', 'cream', 'silk2')[i], 8)
        ring((x, .18, .82), .15, .025, 'rope', maj=9, mnr=2)
    # tide staff + lantern + boots below the dry line
    L((1.32, -.3, 0), (1.18, .1, 1.58), .03, .024, 'wood', 6)
    for k, c in enumerate(('silk2', 'gold', 'russet')):
        ring((1.3 - k * .045, -.22 + k * .12, .45 + k * .4), .045, .016, c, maj=7, mnr=2)
    lantern(-1.32, -.45, .6, .8, 'gold2')
    L((-1.32, -.45, 0), (-1.32, -.45, .36), .027, .025, 'darkwood', 5)
    for sx in (-1, 1):
        x = sx * .26
        C((x, -.62, .22), .105, .125, .44, 'silk', 8)
        B((x, -.74, .05), (.16, .32, .09), 'darkwood')
    cushion(.75, -.7, .17, 'silk2', .3)

PROPS = [
 ('sunleaf_cutting_table', sunleaf_cutting_table, 'Cutting table with sun-gold cloth, blank pattern pieces, shears, thread spools and measuring ribbon (sunleaf_tailor)'),
 ('sunleaf_pattern_wall', sunleaf_pattern_wall, 'Pattern board with oldest beside newest blank patterns pinned over moss, finished cloaks on pegs (sunleaf_tailor)'),
 ('sunleaf_dress_forms', sunleaf_dress_forms, 'Three dress forms in keeper colours with sashes, blank tags and a cloth-bolt basket (sunleaf_tailor)'),
 ('reedwatch_water_bells', reedwatch_water_bells, 'Four rising-water bells (fourth hangs lower, waiting), blank tags and a water gauge post (reedwatch_house)'),
 ('reedwatch_reed_screen', reedwatch_reed_screen, 'Woven reed screen with reed heads, lily pads, cushions and frog-green rug (reedwatch_house)'),
 ('reedwatch_keeper_desk', reedwatch_keeper_desk, 'Keeper desk with blank water log, tide staff, lantern and mended wading boots (reedwatch_house)'),
 ('amber_seed_vault', amber_seed_vault, 'Amber-glass seed vault cabinet with blank labels and glowing seed jars (amber_seedbank)'),
 ('amber_germination_trays', amber_germination_trays, 'Germination trays under amber glass domes with seedlings and blank labels (amber_seedbank)'),
 ('amber_seed_sorting', amber_seed_sorting, 'Seed sorting table with bowls, balance scale, blank ledger and seed sacks (amber_seedbank)'),
 ('bramble_seedroot_arch', bramble_seedroot_arch, 'Seedroot arch with hanging seed pods, root-worn cache chest and fallen-branch bench (bramble_rootway)'),
 ('sky_root_gallery_rail', sky_root_gallery_rail, 'Suspended root gallery rail with opposing blank survey arrows and sky-dew globes (sky_rootway)'),
 ('fen_tide_cellar_shelf', fen_tide_cellar_shelf, 'Dry shelf above the tide line with sealed jars, two undated blank flood ledgers and tide staff (fen_rootway)'),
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
kit, mat = 'sunleaf_satellites', 'SunleafSatellitesVertex'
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
    dict(kit=kit, generator='tools/build_sunleaf_satellites.py',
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
