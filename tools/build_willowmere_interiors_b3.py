"""Willowmere interiors batch 3: 2 area-specific props per turtle
room (willow_reedmarket Reedmarket Rest, willow_archive Willow
Archive, willow_row_reed Reedsmith Cottage, willow_row_heron
Heron House, willow_quay_hut Quay Keeper's Hut,
willow_sedge_kiosk Sedgewater Seed Kiosk), turtle reed/shell/
marsh identity, distinct from willowmere_interiors and
willowmere_interiors_b2 props already in these rooms; placed
in-room by scripts/willowmere_b3_interior_props.gd in the same
slice. Lean
by design (quality ratchet): chunky silhouettes, low segment
counts, target <600 tris/prop; packs to the
tools/pack_kit_glbs.py format in-script (quantized normals/
COLOR_0, no UVs). Blank labels/maps/charts/pages only (no text/
numerals), weather fixed per region, no player weather bells.
Run: blender --background --factory-startup --python tools/build_willowmere_interiors_b3.py -- [--sheet /abs/sheet.png]
Writes art/models/willowmere_interiors_b3/ (+MANIFEST.json). Z up, -Y faces
game camera, pivot base centre, metres, interior scale (<=2.2m tall),
one mesh + ONE vertex-colour material (COLOR_0 only).
"""
import bpy, bmesh, math, json, sys, random, struct
from pathlib import Path
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[1]
args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
sheet_path = None
if "--sheet" in args:
    i = args.index("--sheet"); sheet_path = Path(args[i + 1])
TRI_BUDGET = 1500
random.seed(12231)
PAL = dict(darkwood='4a3620', wood='9a7a52', palewood='c8a878', rope='c8a878',
           paper='fff8e6', cream='f5e6c4', brass='b08a4c', iron='4a4f58',
           stone='8a8f96', stonedark='5c6068', gold='e8b84e', gold2='ffe2a0',
           marsh='a7dd77', marshdeep='4a8a5e', reed='7ab87a', lily='5ec98a',
           amber='f4bf71', amberdeep='c96a3a', feather='8a6a42', feather2='c9a86a',
           glass='9ee7ff', glassdeep='3a8ab8', frost='e8f4f8', mist='c8e8f4',
           ember='ff905f', emberdeep='c94a2a', coal='2e2a30', tonic='e87a3a',
           star='c8b4ff', stardeep='5a4a9a', night='2a3558', moon='f2e8c9',
           root='ded5f4', rootdeep='6a5a8a', shard='9a7ae8', glow='ffe9b0',
           court='916b52', courtgold='efca85', exchange='b88b55',
           exchangegold='ead2a3', saffron='e0a83c', foundry='5f9294',
           foundrygold='e8bc78', conservatory='75975d',
           conservatorygold='e2c2d0', leaf='7ab87a', leafdeep='4a8a5e',
           petal='e2a8c8', petalgold='f2d492', soil='5a4632',
           embassy='8076a6', embassygold='d9bcdd', bannerblue='849cba',
           freight='aa7846', freightgold='edcb7b',
           hearth='688d77', hearthgold='efcf8e', guildhall='557f8b',
           guildhallgold='e8d9a8', archive='8b729e', archivegold='e6d3f2',
           copper='b87333', lapis='3a5a9a', lapisdeep='24365e', sky='9fdfe8',
           kite='3aa8a0', kitedeep='2a6a7a', violet='8a7ae8',
           owl='8a6a4a', owlpale='e8dcc0', lens='bfe8ff',
           shell='e8d9b8', shelldeep='b89a6a', turtle='6a9a72',
           turtledeep='3f6a4e', dye='3a8a9a', dyedeep='2a5a7a',
           sail='f0e6cc', ink='2e3a5a', silver='c8d4dc')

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

def C(p, r1, r2, h, c, n=7, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cone_add(vertices=n, radius1=r1, radius2=r2, depth=h, location=p, rotation=rot)
    return paint(bpy.context.object, c)

def S(p, s, c, detail=0):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=detail, radius=1, location=p)
    o = bpy.context.object; o.scale = s
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return paint(o, c)

def L(a, b, r1, r2, c, n=5):
    a, b = Vector(a), Vector(b); d = b - a
    o = C((a+b)/2, r1, r2, d.length, c, n)
    o.rotation_euler = d.to_track_quat('Z', 'Y').to_euler()
    return o

def ring(p, r, t, c, rot=(0, 0, 0), maj=9, mnr=2):
    bpy.ops.mesh.primitive_torus_add(location=p, rotation=rot, major_radius=r, minor_radius=t,
                                     major_segments=maj, minor_segments=mnr)
    return paint(bpy.context.object, c)

# ---- shared lean helpers ----
def lantern(x, y, z, s=1.0, glow='glow', cap='darkwood'):
    C((x, y, z+.22*s), .15*s, .07*s, .13*s, cap, 6)
    S((x, y, z), (.13*s, .11*s, .16*s), glow, 0)
    C((x, y, z-.2*s), .11*s, .09*s, .08*s, cap, 6)

def feather(x, y, z, h=.45, c='feather2', lean=0.0):
    L((x, y, z), (x+lean, y, z+h), .013, .007, 'feather', 4)
    S((x+lean*.6, y, z+h*.62), (.05, .016, h*.34), c, 0)

def jar(x, y, z, c, s=1.0, lid='gold'):
    C((x, y, z+.13*s), .085*s, .072*s, .26*s, c, 6)
    C((x, y, z+.28*s), .088*s, .088*s, .045*s, lid, 6)

def book(x, y, z, c, w=.32, d=.24, yaw=0.0):
    B((x, y, z+.03), (w, d, .06), c, (0, 0, yaw))
    B((x, y, z+.035), (w*.9, d*.88, .045), 'paper', (0, 0, yaw))

def cushion(x, y, z, c, s=.3):
    S((x, y, z), (s, s*.9, s*.4), c, 0)

def stool(x, y, c):
    C((x, y, .45), .26, .26, .08, 'wood', 7)
    C((x, y, .51), .23, .23, .05, c, 7)
    for i in range(3):
        a = i*math.tau/3 + .4
        L((x+.16*math.cos(a), y+.16*math.sin(a), .42),
          (x+.21*math.cos(a), y+.21*math.sin(a), 0), .03, .026, 'darkwood', 5)

def frame(w=2.1, h=2.0, c='darkwood'):
    for sx in (-1, 1):
        L((sx*w/2, .28, 0), (sx*w/2, .28, h), .045, .04, c, 5)
        L((sx*w/2, -.42, 0), (sx*w/2, .28, h*.55), .03, .026, 'wood', 5)
    L((-w/2-.08, .28, h+.03), (w/2+.08, .28, h+.03), .038, .038, c, 5)

def bench(w=2.2, top='wood', front='darkwood'):
    B((0, .05, .86), (w, .9, .09), top)
    for sx in (-1, 1):
        B((sx*(w/2-.14), .05, .42), (.12, .78, .84), front)
    B((0, -.34, .46), (w-.3, .04, .6), front)


# ---- extra frog helpers ----
def kettle(x, y, z, s=1.0, c='copper'):
    S((x, y, z+.22*s), (.24*s, .22*s, .2*s), c, 0)
    C((x, y, z+.42*s), .1*s, .13*s, .08*s, 'darkwood', 7)
    S((x, y, z+.5*s), (.05*s,)*3, 'gold', 0)
    L((x+.18*s, y, z+.28*s), (x+.38*s, y, z+.44*s), .045*s, .028*s, c, 5)   # spout
    ring((x-.05*s, y, z+.5*s), .17*s, .022*s, 'iron', rot=(0, math.radians(90), 0), maj=7)

def lilypad(x, y, z, s=1.0, c='lily'):
    C((x, y, z), .3*s, .34*s, .045*s, c, 9)
    C((x+.1*s, y-.05*s, z+.07*s), .02*s, .09*s, .13*s, 'petal', 6)          # lily bud
    S((x+.1*s, y-.05*s, z+.15*s), (.045*s,)*3, 'gold', 0)

def reed(x, y, z, h=.8, lean=0.0):
    L((x, y, z), (x+lean, y, z+h), .02, .013, 'reed', 5)
    C((x+lean, y, z+h+.09), .045, .03, .2, 'feather', 6)                   # cattail head

def quilt_panel(x, y, z, w, h, cols):
    B((x, y, z), (w, .045, h), cols[0])
    for i, c in enumerate(cols[1:]):
        B((x-w/2+w*(i+.5)/len(cols[1:]), y-.035, z), (w/len(cols[1:])-.03, .03, h*.82), c)

def crock(x, y, z, s=1.0, c='amberdeep'):
    C((x, y, z+.3*s), .3*s, .24*s, .6*s, c, 8)
    C((x, y, z+.63*s), .26*s, .26*s, .07*s, 'cream', 8)                     # cloth lid
    ring((x, y, z+.58*s), .27*s, .02*s, 'rope', maj=8)
    S((x, y, z+.7*s), (.07*s,)*3, 'lily', 0)

def basket(x, y, z, s=1.0, fill='amber'):
    C((x, y, z+.2*s), .24*s, .34*s, .4*s, 'palewood', 7)
    ring((x, y, z+.4*s), .34*s, .025*s, 'darkwood', maj=8)
    for dx, dy in ((-.13, 0), (.12, .06)):
        S((x+dx*s, y+dy*s, z+.44*s), (.13*s, .12*s, .1*s), fill, 0)

def gear(x, y, z, r=.3, c='brass'):
    C((x, y, z), r, r, .09, c, 10, (math.radians(90), 0, 0))
    for i in range(6):
        a = i*math.tau/6
        B((x+(r+.05)*math.cos(a), y, z+(r+.05)*math.sin(a)), (.13, .09, .13), c, (0, -a, 0))
    C((x, y-.03, z), .09, .09, .12, 'darkwood', 7, (math.radians(90), 0, 0))


# ---- extra turtle helpers ----
def shell_dome(x, y, z, s=1.0, c='shell'):
    S((x, y, z+.1*s), (.3*s, .24*s, .16*s), c, 0)
    for i in (-1, 0, 1):
        B((x+i*.13*s, y, z+.24*s), (.05*s, .34*s, .04*s), 'shelldeep')
    C((x, y, z+.02*s), .3*s, .32*s, .05*s, 'turtledeep', 8)

def scroll(x, y, z, length=.7, c='paper', yaw=0.0):
    dx, dy = math.cos(yaw)*length/2, math.sin(yaw)*length/2
    L((x-dx, y-dy, z), (x+dx, y+dy, z), .055, .055, c, 6)
    S((x-dx, y-dy, z), (.05,)*3, 'shelldeep', 0)
    S((x+dx, y+dy, z), (.05,)*3, 'shelldeep', 0)

def barrel(x, y, z, s=1.0, c='wood'):
    C((x, y, z+.3*s), .26*s, .23*s, .6*s, c, 8)
    ring((x, y, z+.14*s), .265*s, .022*s, 'iron', maj=8)
    ring((x, y, z+.48*s), .25*s, .022*s, 'iron', maj=8)
    C((x, y, z+.61*s), .22*s, .22*s, .04*s, 'palewood', 8)

def press_screw(x, y, z0, z1, c='brass'):
    C((x, y, (z0+z1)/2), .055, .055, z1-z0, c, 7)
    L((x-.24, y, z1), (x+.24, y, z1), .024, .024, 'darkwood', 5)
    S((x-.26, y, z1), (.045,)*3, 'shell', 0)
    S((x+.26, y, z1), (.045,)*3, 'shell', 0)


# ---- willow_reedmarket: Reedmarket Rest (turtle trade inn) ----
def reedmarket_shell_polish_bench():
    bench(2.0, 'wood', 'turtledeep')
    shell_dome(-.55, .1, .9, 1.05)
    shell_dome(.18, .16, .9, .8, 'shelldeep')
    shell_dome(.72, -.05, .9, .62)
    B((-.05, -.34, .93), (.55, .34, .05), 'cream', (0, 0, .12))       # polish cloth
    jar(.88, .3, .9, 'amber', .8, 'gold')                             # shell oil
    for i in range(3):                                                # polish brushes
        L((-.78+i*.14, -.36, .92), (-.72+i*.14, -.18, .98), .02, .014, 'palewood', 4)
    cushion(0, -.72, .14, 'turtle', .27)
    reed(-.98, .34, 0, .95, -.05); reed(.98, .34, 0, .8, .05)

def reedmarket_marsh_map_scroll_rack():
    frame(1.95, 1.9, 'darkwood')
    for z in (.45, 1.12):
        B((0, .12, z), (1.95, .55, .07), 'wood')
    for r, z in enumerate((.56, 1.23)):
        for i, x in enumerate((-.62, 0, .62)):                        # marsh-map scrolls
            scroll(x, .05, z, .52, ('paper', 'cream', 'sail')[(i+r) % 3], .06*(i-1))
    B((-.45, .18, 1.62), (.8, .05, .52), 'sail', (math.radians(-10), 0, 0))  # blank map
    for i in range(3):                                                # marsh channels, no text
        B((-.45, .13, 1.5+i*.13), (.62, .03, .035), 'dye', (math.radians(-10), 0, .1*(i-1)))
    shell_dome(.62, .1, 1.42, .7)
    basket(-.55, -.62, 0, .85, 'marsh'); cushion(.6, -.66, .14, 'amber', .26)

# ---- willow_archive: Willow Archive (shellwright records) ----
def archive_tide_chart_drafting_table():
    bench(2.0, 'wood', 'archive')
    B((-.25, .12, 1.18), (1.25, .06, .85), 'palewood', (math.radians(-24), 0, 0))  # drafting board
    B((-.25, .06, 1.2), (1.08, .04, .7), 'paper', (math.radians(-24), 0, 0))       # blank tide chart
    for i in range(3):                                                # tide curves, no numerals
        B((-.25, .02, 1.06+i*.16), (.9, .025, .03), 'dye', (math.radians(-24), 0, .05*(i-1)))
    L((.62, -.28, .92), (.78, -.05, 1.22), .016, .01, 'brass', 4)     # dividers
    L((.62, -.28, .92), (.45, -.02, 1.2), .016, .01, 'brass', 4)
    jar(.82, .28, .9, 'ink', .75, 'shell')                            # shell ink pot
    scroll(.55, .34, .96, .6, 'cream', .15)
    stool(-.2, -.95, 'archive')

def archive_shell_ink_grinding_stand():
    bench(1.95, 'wood', 'turtledeep')
    C((-.5, .05, .98), .34, .3, .14, 'stonedark', 9)                  # grinding stone
    S((-.5, .05, 1.07), (.24, .22, .05), 'ink', 0)                    # ground ink pool
    L((-.62, -.18, 1.05), (-.38, .22, 1.22), .045, .032, 'shell', 6)  # pestle
    for i, x in enumerate((.12, .52)):                                # shell bowls of pigment
        shell_dome(x, .22, .9, .55, ('shell', 'shelldeep')[i])
        S((x, .22, 1.06), (.11, .09, .04), ('ink', 'dyedeep')[i], 0)
    jar(.85, -.25, .9, 'ink', .85, 'gold')
    C((.78, .32, 1.02), .09, .075, .24, 'turtledeep', 7)              # quill pot
    feather(.74, .32, 1.1, .42, 'cream', -.08); feather(.84, .32, 1.1, .48, 'feather2', .08)
    cushion(-.45, -.7, .14, 'archive', .26)

# ---- willow_row_reed: Reedsmith Cottage ----
def reedsmith_reed_dye_vat_stand():
    B((0, .15, .16), (2.0, .75, .32), 'darkwood')                     # vat plinth
    for i, x in enumerate((-.55, .45)):                               # dye vats
        C((x, .12, .62), .4, .34, .62, ('turtledeep', 'shelldeep')[i], 9)
        C((x, .12, .94), .35, .35, .05, ('dye', 'amberdeep')[i], 9)
        ring((x, .12, .9), .39, .025, 'rope', maj=9)
    for i in range(4):                                                # reed bundles dipping
        x = -.72 + i*.16
        L((x, .3, .9), (x+.06, .42, 1.62), .022, .016, ('reed', 'dye', 'lily', 'reed')[i], 5)
    for i in range(3):
        x = .3 + i*.16
        L((x, .3, .9), (x-.05, .42, 1.5), .022, .016, ('amber', 'reed', 'amberdeep')[i], 5)
    basket(-.72, -.62, 0, .85, 'dye'); cushion(.68, -.66, .14, 'turtle', .26)
    reed(.98, .36, 0, .9, .05)

def reedsmith_shell_button_press():
    frame(1.9, 1.85, 'darkwood')
    B((0, .1, .52), (1.9, .6, .08), 'wood')                           # press bed
    B((0, .1, 1.28), (1.5, .5, .1), 'turtledeep')                     # platen
    press_screw(-.45, .1, 1.32, 1.78); press_screw(.45, .1, 1.32, 1.78)
    for i, x in enumerate((-.5, 0, .5)):                              # shell blanks under press
        C((x, .08, .62), .17, .17, .07, ('shell', 'shelldeep', 'cream')[i], 8)
    B((-.55, -.58, .3), (.85, .55, .1), 'palewood')                   # button tray
    for i in range(6):
        C((-.82+(i % 3)*.26, -.68+(i//3)*.22, .39), .075, .075, .045,
          ('shell', 'amber', 'turtle')[i % 3], 7)
    jar(.68, -.55, 0, 'shelldeep', 1.0, 'gold')                       # finished buttons
    shell_dome(.75, .28, .56, .6)

# ---- willow_row_heron: Heron House ----
def heron_reed_fishing_creel_stand():
    frame(1.95, 1.9, 'darkwood')
    L((-.88, .05, 1.55), (.88, .05, 1.55), .028, .028, 'reed', 5)     # hanging rail
    for i, x in enumerate((-.5, .42)):                                # woven creels
        L((x, .05, 1.55), (x, .02, 1.28), .014, .012, 'rope', 4)
        C((x, 0, .95), .3, .38, .62, ('palewood', 'reed')[i], 8)
        ring((x, 0, 1.26), .38, .028, 'darkwood', maj=8)
        ring((x, 0, .92), .34, .02, 'turtledeep', maj=8)
        S((x-.1, -.08, 1.3), (.16, .07, .07), 'silver', 0)            # marsh fish
        S((x+.12, .06, 1.3), (.14, .06, .06), 'silver', 0)
    L((.92, -.5, 0), (.55, -.35, 1.75), .02, .011, 'reed', 5)         # fishing rod
    L((.55, -.35, 1.75), (.42, -.3, 1.15), .006, .005, 'cream', 4)    # line
    S((.42, -.3, 1.1), (.035,)*3, 'amberdeep', 0)                     # float
    basket(-.7, -.66, 0, .8, 'marsh'); cushion(.15, -.72, .14, 'lily', .25)

def heron_feather_quill_writing_desk():
    bench(2.0, 'wood', 'turtledeep')
    book(-.45, .05, .9, 'turtledeep', .62, .45, .06)                  # blank ledger
    B((.35, -.12, .93), (.62, .44, .035), 'paper', (0, 0, -.08))      # blank letter sheet
    C((.78, .3, 1.02), .1, .085, .26, 'shelldeep', 7)                 # quill pot
    feather(.72, .3, 1.12, .5, 'cream', -.1)
    feather(.82, .3, 1.12, .56, 'feather2', .06)
    feather(.78, .36, 1.12, .44, 'silver', .14)
    jar(.12, .34, .9, 'ink', .7, 'shell')
    lantern(-.88, -.3, 1.18, .85, 'glow', 'turtledeep')
    L((-.88, -.3, .9), (-.88, -.3, .98), .026, .024, 'darkwood', 5)
    stool(.25, -.95, 'lily'); reed(.98, .36, 0, .85, .05)

# ---- willow_quay_hut: Quay Keeper's Hut ----
def quay_lantern_oil_barrel_rack():
    frame(1.95, 1.9, 'darkwood')
    B((0, .12, .42), (1.95, .6, .07), 'wood')
    barrel(-.62, .08, .46, .85); barrel(0, .08, .46, .95, 'palewood'); barrel(.62, .08, .46, .85)
    for i, x in enumerate((-.5, -.05, .4)):                           # oil cans above
        jar(x, .1, 1.32, ('amber', 'copper', 'amberdeep')[i], .95, 'iron')
        L((x+.07, .1, 1.6), (x+.2, .02, 1.76), .018, .01, 'brass', 4)  # spout
    B((0, .12, 1.28), (1.95, .55, .07), 'wood')
    lantern(.82, -.35, 1.15, .9, 'glow', 'iron')
    L((.82, -.35, .45), (.82, -.35, .92), .026, .024, 'darkwood', 5)
    cushion(-.6, -.68, .14, 'amberdeep', .26)

def quay_sailcloth_mending_frame():
    frame(2.0, 1.95, 'darkwood')
    B((0, .16, 1.12), (1.65, .05, 1.25), 'sail')                      # sailcloth panel
    for i, (x, z, c) in enumerate(((-.45, 1.35, 'turtle'), (.3, .95, 'amber'),
                                   (.52, 1.48, 'dye'), (-.2, .72, 'petal'))):
        B((x, .12, z), (.42, .03, .34), c, (0, 0, .05*(i-1)))         # mending patches
    for x in (-.72, 0, .72):                                          # lacing pegs
        S((x, .1, 1.8), (.04,)*3, 'shell', 0)
        L((x, .12, 1.78), (x, .14, 1.62), .01, .009, 'rope', 4)
    ring((-.68, -.6, .16), .3, .07, 'rope', maj=9)                      # rope coil
    C((.45, -.62, .22), .16, .16, .42, 'cream', 8)                    # thread spool
    C((.45, -.62, .45), .19, .19, .05, 'darkwood', 8)
    cushion(.05, -.72, .14, 'dye', .26); reed(-.98, .36, 0, .85, -.05)

# ---- willow_sedge_kiosk: Sedgewater Seed Kiosk ----
def sedge_seed_label_press():
    bench(2.0, 'wood', 'marshdeep')
    for sx in (-1, 1):
        L((sx*.55, .3, .9), (sx*.55, .3, 1.72), .04, .036, 'darkwood', 5)
    L((-.62, .3, 1.74), (.62, .3, 1.74), .036, .036, 'darkwood', 5)
    B((0, .18, 1.32), (1.05, .42, .09), 'turtledeep')                 # press platen
    press_screw(0, .24, 1.36, 1.86)
    for i in range(3):                                                # blank label cards
        B((-.08+i*.08, .05, .94+i*.035), (.72, .46, .03),
          ('cream', 'paper', 'sail')[i], (0, 0, .06*(i-1)))
    B((.72, -.3, .98), (.3, .24, .14), 'shelldeep')                   # label stamp block
    S((.72, -.3, 1.1), (.07,)*3, 'turtledeep', 0)
    for i, x in enumerate((-.82, -.55)):                              # seed jars
        jar(x, -.32, .9, ('amber', 'marsh')[i], .8, 'cream')
    basket(.62, .34, .9, .65, 'amber'); stool(-.15, -.95, 'marsh')

def sedge_marsh_water_sampling_stand():
    bench(1.95, 'wood', 'dyedeep')
    B((0, .34, 1.5), (1.8, .08, .08), 'darkwood')                     # bottle rail
    for sx in (-1, 1):
        L((sx*.85, .34, .9), (sx*.85, .34, 1.5), .03, .028, 'darkwood', 5)
    for i, x in enumerate((-.66, -.33, 0, .33, .66)):                 # sample bottles
        C((x, .12, 1.08), .095, .08, .36, ('glass', 'dye', 'glassdeep', 'lily', 'mist')[i], 7)
        C((x, .12, 1.3), .05, .065, .09, 'shell', 6)
        B((x, .015, 1.08), (.11, .02, .16), 'cream')                  # blank label
    C((-.62, -.34, 1.12), .2, .05, .26, 'copper', 8)                  # funnel
    L((-.62, -.34, .92), (-.62, -.34, 1.02), .028, .024, 'copper', 5)
    C((.45, -.4, .28), .34, .28, .52, 'turtledeep', 9)                # marsh-water bucket
    S((.45, -.4, .55), (.28, .26, .05), 'glassdeep', 0)
    book(.05, -.38, .9, 'dyedeep', .44, .32, -.06)                    # blank sampling log
    reed(-.98, .36, 0, .95, -.05); reed(.98, .36, 0, .8, .05)

PROPS = [
 ('reedmarket_shell_polish_bench', reedmarket_shell_polish_bench, 'Shell-polish bench with turtle shell domes, cloth, oil and brushes (willow_reedmarket)'),
 ('reedmarket_marsh_map_scroll_rack', reedmarket_marsh_map_scroll_rack, 'Rack of blank marsh-map scrolls under a channel chart (willow_reedmarket)'),
 ('archive_tide_chart_drafting_table', archive_tide_chart_drafting_table, 'Tilted drafting table with blank tide chart, dividers and ink (willow_archive)'),
 ('archive_shell_ink_grinding_stand', archive_shell_ink_grinding_stand, 'Shell-ink grinding stone, pigment shell bowls and quills (willow_archive)'),
 ('reedsmith_reed_dye_vat_stand', reedsmith_reed_dye_vat_stand, 'Twin reed dye vats with dipping reed bundles (willow_row_reed)'),
 ('reedsmith_shell_button_press', reedsmith_shell_button_press, 'Shell-button press with blanks, button tray and jar (willow_row_reed)'),
 ('heron_reed_fishing_creel_stand', heron_reed_fishing_creel_stand, 'Hanging reed fishing creels with marsh fish and rod (willow_row_heron)'),
 ('heron_feather_quill_writing_desk', heron_feather_quill_writing_desk, 'Writing desk with feather quills, blank ledger and lantern (willow_row_heron)'),
 ('quay_lantern_oil_barrel_rack', quay_lantern_oil_barrel_rack, 'Rack of lantern-oil barrels and spouted oil cans (willow_quay_hut)'),
 ('quay_sailcloth_mending_frame', quay_sailcloth_mending_frame, 'Sailcloth mending frame with patches, rope coil and spool (willow_quay_hut)'),
 ('sedge_seed_label_press', sedge_seed_label_press, 'Seed-label press over blank label cards with stamp and seed jars (willow_sedge_kiosk)'),
 ('sedge_marsh_water_sampling_stand', sedge_marsh_water_sampling_stand, 'Marsh-water sampling stand with labelled bottles, funnel and bucket (willow_sedge_kiosk)'),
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
kit, mat = 'willowmere_interiors_b3', 'WillowmereB3Vertex'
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
    dict(kit=kit, generator='tools/build_willowmere_interiors_b3.py',
         tri_budget=TRI_BUDGET, props=rows), indent=2) + '\n')
print('DONE', len(all_rows), 'avg_bytes', sum(r['bytes'] for r in rows)//len(rows),
      'avg_tris', sum(r['tris'] for r in rows)//len(rows), flush=True)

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
    dict(kit=kit, generator='tools/build_willowmere_interiors_b3.py',
         tri_budget=TRI_BUDGET, props=rows), indent=2) + '\n')
print('PACKED avg_bytes', sum(r['bytes'] for r in rows)//len(rows), flush=True)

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
