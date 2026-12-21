"""Chimecross interiors batch 2: 3 area-specific props per frog
room (inn The Drowsy Lily, store Bramble's Storeroom, brewery
Puddle's Brewhouse, mill The Mill House), frog rain/reed/lily/
kettle/quilt identity, distinct from chimecross_interiors and
wardrobe props already in these rooms; placed in-room by
scripts/chimecross_interiors_b2_props.gd in the same slice. Lean
by design (quality ratchet): chunky silhouettes, low segment
counts, target <600 tris/prop; packs to the
tools/pack_kit_glbs.py format in-script (quantized normals/
COLOR_0, no UVs). Blank packets/sheets/pages only (no text/
numerals), weather fixed per region, no player weather bells.
Run: blender --background --factory-startup --python tools/build_chimecross_interiors_b2.py -- [--sheet /abs/sheet.png]
Writes art/models/chimecross_interiors_b2/ (+MANIFEST.json). Z up, -Y faces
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
random.seed(12221)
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
           owl='8a6a4a', owlpale='e8dcc0', lens='bfe8ff')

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

# ---- inn: The Drowsy Lily (frog common room) ----
def inn_lily_tea_trolley():
    B((0, 0, .78), (1.9, .85, .08), 'wood')                                 # trolley top
    B((0, 0, .34), (1.75, .72, .06), 'darkwood')                            # lower shelf
    for sx in (-1, 1):
        for sy in (-1, 1):
            L((sx*.85, sy*.34, .12), (sx*.85, sy*.34, .78), .035, .032, 'darkwood', 5)
            ring((sx*.85, sy*.34, .13), .12, .03, 'brass', rot=(0, math.radians(90), 0), maj=7)
    L((-.95, 0, .78), (-1.08, 0, 1.02), .03, .026, 'brass', 5)              # push handle
    L((1.0, 0, .78), (1.08, 0, 1.02), .03, .026, 'brass', 5)
    kettle(-.45, .05, .82, 1.0)
    lilypad(.42, -.12, .85, 1.0)                                            # lily-pad tray
    for i, x in enumerate((.22, .62)):
        C((x, -.12, .94), .075, .06, .11, ('cream', 'petal')[i], 7)         # teacups
    jar(.82, .22, .82, 'marshdeep', .8, 'gold')                             # tea caddy
    for i, x in enumerate((-.42, .38)):                                     # spare quilts below
        B((x, 0, .46), (.62, .55, .16), ('petal', 'marsh')[i])
    reed(-.92, .3, 0, .95, -.06); reed(.95, .32, 0, .8, .05)

def inn_quilt_drying_rail():
    frame(1.95, 1.9, 'darkwood')
    L((-.88, .1, 1.62), (.88, .1, 1.62), .028, .028, 'reed', 5)             # drying rail
    quilt_panel(-.48, .06, 1.08, .82, 1.0, ('marshdeep', 'petal', 'cream', 'amber'))
    quilt_panel(.48, .06, 1.18, .82, .8, ('amberdeep', 'marsh', 'petalgold', 'cream'))
    for x in (-.82, -.14, .14, .82):
        S((x, .1, 1.66), (.04,)*3, 'gold', 0)                               # pegs
    basket(-.55, -.55, 0, .95, 'petal')                                     # mending basket
    cushion(.55, -.62, .14, 'marsh', .27)
    lantern(.88, -.55, .5, .8, 'glow', 'marshdeep')
    L((.88, -.55, 0), (.88, -.55, .3), .026, .024, 'darkwood', 5)

def inn_reedpipe_music_stand():
    bench(1.9, 'wood', 'marshdeep')
    for i in range(5):                                                     # reed pipes, graduated
        x = -.62 + i*.2; h = .62 - abs(i-2)*.1
        L((x, .18, .9), (x, .18, .9+h), .045, .04, ('reed', 'lily', 'marsh', 'reed', 'lily')[i], 6)
    B((.62, .12, 1.28), (.5, .05, .62), 'cream', (math.radians(-12), 0, .05))  # blank song sheet
    B((.62, .09, 1.28), (.38, .03, .48), 'paper', (math.radians(-12), 0, .05))
    C((.55, -.32, .98), .2, .23, .16, 'amberdeep', 9)                       # lily drum
    C((.55, -.32, 1.07), .2, .2, .03, 'cream', 9)
    lilypad(-.72, -.35, .93, .7)
    stool(.1, -.95, 'marsh')

# ---- store: Bramble's Storeroom ----
def store_seed_packet_spinner():
    L((0, .1, 0), (0, .1, 1.78), .045, .04, 'darkwood', 6)                  # spinner post
    C((0, .1, .06), .42, .48, .12, 'marshdeep', 9)
    for r, z in enumerate((.62, 1.12, 1.58)):
        ring((0, .1, z), .62, .028, 'brass', maj=8)
        for i in range(4):
            a = i*math.tau/4 + r*.4
            x, y = .62*math.cos(a), .1+.62*math.sin(a)
            B((x, y, z-.2), (.26, .035, .34),
              ('marsh', 'amber', 'petal', 'cream', 'lily', 'amberdeep')[(i+r) % 6], (0, 0, -a+math.pi/2))
    lilypad(0, .1, 1.86, .8)
    basket(-.78, -.55, 0, .85, 'marsh'); cushion(.78, -.6, .14, 'amber', .26)

def store_lily_jam_preserve_shelf():
    frame(1.95, 1.9, 'darkwood')
    for z in (.42, 1.05):
        B((0, .12, z), (1.95, .55, .07), 'wood')
    for r, z in enumerate((.46, 1.09)):
        for i, x in enumerate((-.66, -.22, .22, .66)):                      # preserve jars
            jar(x, .05, z, ('petal', 'amber', 'marsh', 'amberdeep', 'lily')[(i+r*2) % 5], .95, 'cream')
    lilypad(-.55, .05, 1.72, 1.0); lilypad(.45, .05, 1.72, .8, 'marsh')
    B((0, .26, 1.95), (1.95, .12, .1), 'marshdeep')
    cushion(0, -.62, .14, 'petal', .27)

def store_bramble_weighing_scale():
    bench(1.9, 'wood', 'amberdeep')
    L((0, .15, .9), (0, .15, 1.78), .04, .034, 'brass', 6)                  # scale post
    L((-.8, .15, 1.72), (.8, .15, 1.72), .028, .028, 'brass', 5)            # beam
    S((0, .15, 1.86), (.07,)*3, 'gold', 0)
    for sx in (-1, 1):                                                      # hanging reed baskets
        for dx in (-.16, .16):
            L((sx*.72, .15, 1.72), (sx*.72+dx, .15, 1.3), .011, .009, 'rope', 4)
        basket(sx*.72, .15, .92, .8, 'amber' if sx < 0 else 'marsh')
    for i, x in enumerate((-.3, -.05, .2)):                                 # brass weights
        C((x, -.32, .98), .09-i*.018, .07-i*.014, .13-i*.02, 'brass', 7)
    book(.62, -.3, .9, 'marshdeep', .4, .3, -.08)                           # blank tally book
    reed(-.9, .3, 0, .9, -.05); reed(.92, .3, 0, .75, .06)

# ---- brewery: Puddle's Brewhouse ----
def brew_lily_ferment_crocks():
    B((0, .18, .14), (1.95, .7, .28), 'darkwood')                           # crock bench plinth
    crock(-.62, .1, .28, 1.15, 'amberdeep')
    crock(.05, .16, .28, .95, 'marshdeep')
    crock(.68, .1, .28, 1.05, 'copper')
    for x in (-.62, .68):                                                   # bubble froth
        S((x-.1, -.08, 1.12), (.09, .08, .07), 'cream', 0)
    lilypad(-.05, -.62, .05, .9)
    basket(.72, -.6, 0, .8, 'marsh')
    reed(-.95, .35, 0, 1.0, -.06)

def brew_kettle_tap_stand():
    bench(1.9, 'wood', 'copper')
    kettle(-.5, .08, .9, 1.25)                                              # brew kettle
    for i, x in enumerate((.25, .62)):                                      # taps over mugs
        L((x, .28, 1.32), (x, -.05, 1.32), .032, .028, 'brass', 5)
        L((x, -.05, 1.32), (x, -.05, 1.14), .028, .024, 'brass', 5)
        S((x, .3, 1.42), (.055,)*3, ('marsh', 'amber')[i], 0)               # tap handle
        C((x, -.08, .97), .085, .07, .14, ('cream', 'marsh')[i], 7)         # mug
        S((x, -.08, 1.06), (.07, .07, .035), 'cream', 0)                    # foam
    L((.25, .3, .9), (.25, .3, 1.32), .035, .032, 'darkwood', 5)
    L((.62, .3, .9), (.62, .3, 1.32), .035, .032, 'darkwood', 5)
    jar(.88, -.35, .9, 'amber', .8, 'gold')
    stool(0, -.95, 'amberdeep')

def brew_reed_filter_press():
    frame(1.9, 1.92, 'darkwood')
    for i in range(4):                                                     # reed filter mats
        B((0, .05, .5+i*.3), (1.55, .5, .09), ('reed', 'palewood', 'marsh', 'reed')[i])
    for sx in (-1, 1):                                                      # press screws
        C((sx*.62, .05, 1.82), .06, .06, .34, 'brass', 7)
        L((sx*.62-.22, .05, 1.98), (sx*.62+.22, .05, 1.98), .024, .024, 'darkwood', 5)
    B((0, .05, 1.62), (1.65, .55, .1), 'wood')                              # press platen
    C((0, -.55, .22), .34, .28, .44, 'copper', 9)                           # drip bucket
    S((0, -.55, .46), (.26, .24, .05), 'amber', 0)
    lilypad(-.72, -.6, .05, .75); basket(.74, -.58, 0, .8, 'reed')

# ---- mill: The Mill House ----
def mill_grain_sieve_rack():
    frame(1.95, 1.9, 'darkwood')
    for r, z in enumerate((.55, 1.25)):
        B((0, .12, z-.32), (1.95, .5, .07), 'wood')
        for i, x in enumerate((-.6, 0, .6) if r else (-.42, .42)):          # round sieves leaning
            ring((x, .02, z), .27, .035, 'palewood', rot=(math.radians(78), 0, 0), maj=8)
            C((x, .05, z), .25, .25, .025, ('cream', 'amber', 'paper')[(i+r) % 3], 8,
              (math.radians(78), 0, 0))
    B((0, .26, 1.95), (1.95, .12, .1), 'amberdeep')
    basket(-.6, -.6, 0, .9, 'amber'); cushion(.62, -.62, .14, 'cream', .26)
    reed(.95, .32, 0, .85, .05)

def mill_oat_hopper_chute():
    for sx in (-1, 1):
        L((sx*.72, .28, 0), (sx*.72, .28, 1.5), .045, .04, 'darkwood', 5)
        L((sx*.72, -.42, 0), (sx*.72, .28, .9), .032, .028, 'wood', 5)
    L((-.8, .28, 1.52), (.8, .28, 1.52), .038, .038, 'darkwood', 5)
    C((0, .1, 1.28), .34, .72, .62, 'palewood', 8)                          # hopper funnel
    C((0, .1, 1.58), .66, .66, .07, 'amber', 8)                             # oats
    B((0, -.28, .78), (.42, .62, .07), 'wood', (math.radians(38), 0, 0))    # chute
    basket(0, -.62, 0, 1.05, 'cream')                                       # flour basket
    for i, x in enumerate((-.82, .82)):                                     # grain sacks
        S((x, -.35, .3), (.3, .26, .32), ('cream', 'palewood')[i], 0)
        C((x, -.35, .62), .13, .16, .12, 'rope', 7)

def mill_waterwheel_gear_bench():
    bench(1.95, 'wood', 'stonedark')
    gear(-.55, .18, 1.32, .3, 'brass')                                      # spare gear upright
    gear(.18, .2, 1.22, .22, 'copper')
    L((-.55, .3, .9), (-.55, .24, 1.05), .035, .03, 'darkwood', 5)
    L((.18, .3, .9), (.18, .26, 1.02), .032, .028, 'darkwood', 5)
    for i in range(3):                                                     # spare wheel paddles
        B((.72, .12-i*.02, 1.0+i*.16), (.5, .05, .13), 'palewood', (0, 0, .06*(i-1)))
    jar(-.85, -.35, .9, 'amberdeep', .8, 'iron')                            # oil can
    L((-.85, -.35, 1.16), (-.68, -.42, 1.34), .02, .012, 'brass', 4)
    C((-.15, -.38, .95), .16, .16, .07, 'stonedark', 9)                     # whetstone
    cushion(.1, -.68, .14, 'amber', .26)
    lilypad(-.78, -.68, .05, .7)

PROPS = [
 ('inn_lily_tea_trolley', inn_lily_tea_trolley, 'Tea trolley with copper kettle, lily-pad tray, teacups and spare quilts (inn)'),
 ('inn_quilt_drying_rail', inn_quilt_drying_rail, 'Patchwork quilts drying on a reed rail over a mending basket (inn)'),
 ('inn_reedpipe_music_stand', inn_reedpipe_music_stand, 'Graduated frog reed pipes, blank song sheet and lily drum (inn)'),
 ('store_seed_packet_spinner', store_seed_packet_spinner, 'Rotating seed-packet spinner with blank packets under a lily pad (store)'),
 ('store_lily_jam_preserve_shelf', store_lily_jam_preserve_shelf, 'Shelf of lily-jam and marsh preserve jars (store)'),
 ('store_bramble_weighing_scale', store_bramble_weighing_scale, 'Brass balance scale with hanging reed baskets and weights (store)'),
 ('brew_lily_ferment_crocks', brew_lily_ferment_crocks, 'Cloth-lidded ferment crocks with froth on a plinth (brewery)'),
 ('brew_kettle_tap_stand', brew_kettle_tap_stand, 'Brew kettle beside brass taps over foaming mugs (brewery)'),
 ('brew_reed_filter_press', brew_reed_filter_press, 'Reed filter-mat press with screw handles and drip bucket (brewery)'),
 ('mill_grain_sieve_rack', mill_grain_sieve_rack, 'Rack of round grain sieves over baskets (mill)'),
 ('mill_oat_hopper_chute', mill_oat_hopper_chute, 'Oat hopper funnel and chute over a flour basket (mill)'),
 ('mill_waterwheel_gear_bench', mill_waterwheel_gear_bench, 'Spare waterwheel gears and paddles, oil can and whetstone (mill)'),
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
kit, mat = 'chimecross_interiors_b2', 'ChimecrossB2Vertex'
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
    dict(kit=kit, generator='tools/build_chimecross_interiors_b2.py',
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
    dict(kit=kit, generator='tools/build_chimecross_interiors_b2.py',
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
