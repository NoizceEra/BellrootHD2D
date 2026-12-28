"""Festival/skyroot interiors batch 27: 6 NEW keeper
props each in cloudgrove_wind_festival (Festival of
the Winds: ribbon spool rack, kite-tail bench, feast
tray stand, blank songsheet stand, perch garland
frame, token basket table) and cloudgrove_skyroot_
archive (Skyroot Memory Archive: root ring stand,
blank survey cord table, resonator tuning bench,
blank bark rubbing frame, seed vial cabinet, memory
thread loom) -- documented next slice after b26
grandmaster/aerie (#795), Cloudgrove art-kit
remainder (then citadel) -- distinct from festival
furnish (chimes/feast/dispatch/benches) and skyroot
furnish (resonator columns, dispatch, survey tablet,
gate) and thin PLAN/PLAN2/PLAN3 rows (bunting, sash
stand, wind chime cluster, bell lantern, kite pole,
market awning / roost shelf, first-flight slate,
scholar perch, driftglass cabinet, bound-volume
cradle, correspondence cabinet); placed on inner-
flank columns only (wall/north/south gaps left free
for placement lane) by
scripts/festival_skyroot_b27_interior_props.gd in
the same slice. Festival teal-coral-gold celebration
identity vs skyroot violet-bark-mist archive
identity; each room distinct silhouette/palette.
Lean by design (quality ratchet): chunky silhouettes,
low segment counts, target <=480 tris/prop avg; packs
to the tools/pack_kit_glbs.py format in-script
(quantized normals/COLOR_0, no UVs). Blank
labels/tags/pages only (no text/numerals), weather
fixed per region, no player weather bells, no
mystery answered.
Run: blender --background --factory-startup --python tools/build_festival_skyroot_interiors_b27.py -- [--sheet /abs/sheet.png]
Writes art/models/festival_skyroot_interiors_b27/ (+MANIFEST.json). Z up, -Y faces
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
random.seed(21327)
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
           sail='f0e6cc', ink='2e3a5a', silver='c8d4dc', observatory='768ca8',
           observatorypale='d5e3e4', posthouse='638a80',
           posthousepale='f0c999', sealred='b84a3a', slate='33415e', guild='557f8b',
           guildpale='e8d9a8', lab='4a7a9a', labpale='d8ecf4',
           acad='5a6a9a', acadpale='d8dcf0', script='7a5a8a',
           scriptpale='e2d4ec', bronze='a87848', bronzedeep='7a5630',
           cloudbell='8aa8c8', cloudbellpale='e8eef4', nimbus='7ab8c8',
           nimbusdeep='3a6a8a', seedbank='c98a3a', seedbankdeep='7a4a22',
           dew='5ea8a0', dewdeep='2e6a6a', dewpale='dff2e8',
           drift='5a9ab8', driftdeep='2e4a6a', moonweave='4a5a9a',
           moonweavedeep='2a3558', net='5a9a8a', netdeep='2e5a52',
           watch='6a9a5e', watchdeep='3a5e3e', smith='a85a34',
           smithdeep='5e3420', skyhall='5a7ab8', skyhalldeep='2e4470',
           regent='c8a84e', herb='5ea87a', herbdeep='2e5a4a',
           silverleaf='c8dcc8', seedgold='e8c86a', bramble='5a7a4a', brambledeep='38502e',
           berry='7a3a6a', berrydeep='4e2444', barkbrown='6a4a2e',
           clover='6ec98a', cloverdeep='3a8a5a', cloverpale='d8f2c8',
           cloverpink='f2b8d8', seedtan='d8b878',
           oldroot='6a7a52', oldrootdeep='42502e',
           mistpale='e4f2f4', moonreed='7a9a6a',
           moonreeddeep='46604a', tide='3a7a8a',
           tidepale='b8dcd8', reedtan='c8b078',
           shellsong='8a9a6a', shellsongdeep='54663e',
           tideglass='5a9a9a', tideglassdeep='34666a',
           amberpale='f8dcb0', perch='c88a4a', perchdeep='7a4e26',
           perchpale='f4e2c0', zephyr='6a7ab8', zephyrdeep='3a4470',
           zephyrpale='d8e2f4', lapishome='3a5a9a',
           lapishomedeep='24365e', lapishomepale='d8e2f4',
           sagehome='6a9a72', sagehomedeep='3f6a4a',
           sagehomepale='e2eed8', aerie='8a6aa8',
           aeriedark='4e3a66', aeriepale='e8dcf4',
           wind='3a7a7a', winddark='224e4e',
           windpale='d4ece8',
           celestial='2a4a7a', celestialdark='16283f',
           celestialpale='d8e4f4', stargold='e8c86a',
           gardens='4a7a4a', gardensdark='2a4a2e',
           gardenspale='dcecd0', bloom='e8a8c8',
           convocation='4a3a6e', convocationdark='2c2145',
           convocationpale='e2dcf2', orderarcanist='8a7ae8',
           orderranger='5ea87a', orderwindblade='5ab8d8',
           orderknight='b84a3a', orderskywarden='e0a83c',
           proving='1e3a4e', provingdark='12222e',
           provingpale='d4ecf2', astral='7a6ae8',
           astraldeep='3a2e7a', library='4a3566',
           librarydark='2e2044', librarypale='e2d8f2',
           palace='c8a84e', palacedark='6a5426',
           palacepale='f4e8c8', grand='24425e',
           granddark='14263a', grandpale='d4ecf2',
           royal='7a4a8a', royaldark='4a2a5a',
           royalpale='ecd8f4', fest='2a8a8a', festdark='1c4a56',
           festpale='d8f2ec', coral='f28a6a', skyroot='6a5a9a',
           skyrootdark='3a2e5e', skyrootpale='e6def6')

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











# ---- festival: Festival of the Winds (owl festival
# prep; ribbon spools, kite tails, feast trays, blank
# songsheets, perch garland, token baskets -- labels
# blank, no weather bells) ----
def festival_ribbon_spool_rack():
    frame(1.7, 1.85, 'festdark')
    for z in (0.82, 1.3):
        B((0, 0.14, z), (1.5, .44, .06), 'darkwood')
    for i, (x, z) in enumerate(((-0.48, 1.02), (0.0, 1.02), (0.48, 1.02),
                                (-0.48, 1.5), (0.0, 1.5), (0.48, 1.5))):
        C((x, 0.08, z), .13, .13, .3, ('coral', 'stargold', 'fest')[i % 3], 7,
          (math.radians(90), 0, 0))                                     # ribbon spool
        C((x, -0.1, z), .15, .15, .04, 'palewood', 7, (math.radians(90), 0, 0))
        B((x + .06, -0.16, z - .2), (.09, .02, .3),
          ('stargold', 'fest', 'coral')[i % 3], (0.1, 0, 0.12))         # ribbon tail, blank
    B((0, 0.05, 0.2), (1.5, .55, .36), 'festdark')
    cushion(0.45, -0.52, 0.12, 'fest', .24)

def festival_kite_tail_bench():
    bench(1.7, 'palewood', 'festdark')
    pts = [(-0.65, -0.1, 0.95), (-0.35, 0.12, 0.97), (0.0, -0.12, 0.95),
           (0.35, 0.12, 0.97), (0.65, -0.08, 0.95)]
    for i in range(len(pts) - 1):                                       # kite-tail cord
        L(pts[i], pts[i + 1], .016, .016, 'rope', 4)
    for i, (x, y, z) in enumerate(pts):                                 # tail bows, blank
        B((x, y, z + .05), (.16, .03, .1), ('coral', 'stargold', 'fest')[i % 3],
          (0, 0, 0.5 if i % 2 else -0.5))
    jar(0.62, 0.28, 0.9, 'fest', 0.6, 'gold')                           # cord jar
    feather(-0.6, 0.26, 0.92, .36, 'feather2', -0.05)
    cushion(-0.42, -0.56, 0.12, 'coral', .25)

def festival_feast_tray_stand():
    frame(1.1, 1.7, 'festdark')
    for i, z in enumerate((0.55, 1.0, 1.45)):
        B((0, 0.0, z), (.95, .62, .05), 'palewood')                     # feast tray
        B((0, -0.3, z + .05), (.95, .04, .1), 'festdark')               # tray lip
        for j, x in enumerate((-0.28, 0.05, 0.32)):
            S((x, -0.05 + .12 * (j % 2), z + .1), (.11, .1, .07),
              ('coral', 'amber', 'festpale')[(i + j) % 3], 0)           # covered dish
    B((0.3, -0.3, 0.3), (.13, .02, .18), 'paper', (0.1, 0, 0.03))       # blank tray tag
    B((0, 0.05, 0.16), (1.05, .55, .28), 'festdark')
    cushion(-0.28, -0.52, 0.12, 'fest', .23)

def festival_blank_songsheet_stand():
    frame(1.7, 1.8, 'festdark')
    L((-0.72, -0.02, 1.0), (0.72, -0.02, 1.0), .03, .03, 'brass', 6)    # songsheet ledge rail
    for i, x in enumerate((-0.48, 0.0, 0.48)):
        B((x, 0.02, 1.34), (.38, .04, .62), 'festpale', (0.14, 0, 0.03 * (i - 1)))  # blank songsheet
        B((x, -0.03, 1.08), (.3, .03, .08), ('coral', 'stargold', 'fest')[i])       # sheet band, blank
        S((x, -0.05, 1.6), (.04, .018, .04), 'stargold', 0)             # sheet pin
    scroll(0, -0.2, 0.52, .62, 'paper')                                 # spare blank songsheet scroll
    B((0, 0.05, 0.2), (1.5, .55, .36), 'festdark')
    cushion(0.45, -0.52, 0.12, 'festpale', .24)

def festival_perch_garland_frame():
    frame(1.1, 1.95, 'festdark')
    L((-0.42, -0.08, 1.5), (0.42, -0.08, 1.5), .045, .045, 'palewood', 6)  # festival perch bar
    cushion(0, -0.08, 1.58, 'fest', .3)
    for i in range(7):                                                  # sagging garland
        t = i / 6.0
        x = -0.45 + .9 * t
        z = 1.86 - .34 * (1 - (2 * t - 1) ** 2)
        S((x, -0.14, z), (.07, .04, .07), ('coral', 'stargold', 'leaf')[i % 3], 0)
    for sx in (-1, 1):
        feather(sx * 0.34, -0.2, 0.78, .42, 'feather2', sx * 0.06)
    B((0, 0.05, 0.22), (1.05, .55, .4), 'festdark')
    cushion(0.28, -0.52, 0.12, 'coral', .23)

def festival_token_basket_table():
    bench(1.7, 'palewood', 'festdark')
    basket(-0.45, 0.05, 0.9, 0.85, 'stargold')                          # token basket
    basket(0.42, 0.1, 0.9, 0.7, 'coral')                                # token basket
    for i, x in enumerate((-0.05, 0.12, 0.28)):                         # loose festival tokens
        C((x, -0.3, 0.93), .07, .07, .025, ('stargold', 'fest', 'coral')[i], 8)
    B((-0.45, -0.32, 1.02), (.13, .02, .16), 'paper', (0.1, 0, 0.03))   # blank basket tag
    cushion(-0.42, -0.56, 0.12, 'fest', .25)

# ---- skyroot: Skyroot Memory Archive (ancient root
# memory keeping; root ring, blank survey cords,
# resonator tuning, blank bark rubbings, seed vials,
# memory thread loom -- labels blank, no mystery
# answered) ----
def skyroot_root_ring_stand():
    frame(1.1, 1.95, 'skyrootdark')
    ring((0, 0.1, 1.32), .42, .055, 'barkbrown',
         rot=(math.radians(90), 0, 0), maj=11)                          # root ring
    ring((0, 0.06, 1.32), .3, .03, 'skyroot',
         rot=(math.radians(90), 0, 0), maj=10)                          # inner root ring
    for i in range(4):                                                  # root spokes
        a = i * math.tau / 4 + .4
        L((0, 0.04, 1.32), (.4 * math.cos(a), 0.04, 1.32 + .4 * math.sin(a)),
          .028, .02, 'barkbrown', 5)
    S((0, -0.02, 1.32), (.09, .05, .09), 'skyrootpale', 0)              # ring heart knot
    B((0.3, -0.28, 0.62), (.13, .02, .18), 'paper', (0.1, 0, 0.03))     # blank ring tag
    B((0, 0.05, 0.22), (1.05, .55, .4), 'skyrootdark')
    cushion(-0.28, -0.52, 0.12, 'skyroot', .23)

def skyroot_blank_survey_cord_table():
    bench(1.7, 'palewood', 'skyrootdark')
    B((-0.15, 0.0, 0.94), (1.05, .66, .04), 'skyrootpale', (0, 0, 0.04))  # blank survey sheet
    pts = [(-0.55, -0.2), (-0.25, 0.15), (0.05, -0.12), (0.3, 0.18)]    # survey cord, blank
    for i in range(len(pts) - 1):
        L((pts[i][0], pts[i][1], 0.99), (pts[i + 1][0], pts[i + 1][1], 0.99),
          .014, .014, 'coral', 4)
    for x, y in pts:                                                    # survey pegs
        C((x, y, 1.0), .035, .028, .09, 'brass', 6)
    jar(0.62, 0.24, 0.9, 'skyroot', 0.6, 'brass')                       # peg jar
    feather(0.55, -0.28, 0.92, .38, 'feather2', 0.05)
    cushion(-0.42, -0.56, 0.12, 'skyroot', .25)

def skyroot_resonator_tuning_bench():
    bench(1.7, 'palewood', 'skyrootdark')
    for i, x in enumerate((-0.5, 0.0, 0.5)):                            # resonator bowls
        C((x, 0.12, 1.02), .17, .1, .2, ('skyroot', 'barkbrown', 'skyroot')[i], 8)
        ring((x, 0.12, 1.13), .16, .02, 'brass', maj=9)
        for sx in (-1, 1):                                              # tuning fork prongs
            L((x + sx * .05, -0.22, 0.95), (x + sx * .05, -0.22, 1.28),
              .014, .011, 'silver', 4)
        L((x, -0.22, 0.92), (x, -0.22, 1.02), .02, .018, 'darkwood', 5)
    B((0, -0.34, 0.62), (.13, .02, .16), 'paper', (0.1, 0, 0.03))       # blank tuning tag
    cushion(0.42, -0.56, 0.12, 'skyrootpale', .25)

def skyroot_blank_bark_rubbing_frame():
    frame(1.7, 1.85, 'skyrootdark')
    B((0, 0.16, 1.28), (1.3, .08, .95), 'barkbrown')                    # bark panel
    for i in range(4):                                                  # bark ridges
        B((-0.48 + i * .32, 0.1, 1.28), (.07, .05, .9), 'soil')
    B((-0.18, 0.04, 1.3), (.72, .03, .8), 'skyrootpale', (0.05, 0, 0.03))  # blank rubbing sheet
    scroll(0.48, -0.14, 0.62, .55, 'paper')                             # spare blank rubbing scroll
    jar(-0.55, -0.16, 0.46, 'skyroot', 0.55, 'brass')                   # rubbing pigment jar
    B((0, 0.05, 0.2), (1.5, .55, .36), 'skyrootdark')
    cushion(0.45, -0.52, 0.12, 'skyroot', .24)

def skyroot_seed_vial_cabinet():
    frame(1.7, 1.85, 'skyrootdark')
    for z in (0.82, 1.3):
        B((0, 0.14, z), (1.5, .44, .06), 'darkwood')
    for i, (x, z) in enumerate(((-0.48, 0.86), (0.0, 0.86), (0.48, 0.86),
                                (-0.48, 1.34), (0.0, 1.34), (0.48, 1.34))):
        jar(x, 0.08, z, ('glass', 'skyroot', 'seedgold')[i % 3], 0.85, 'barkbrown')  # seed vial
        S((x, 0.08, z + .1), (.045, .045, .05), 'seedtan', 0)           # seed cluster
    B((0.55, -0.2, 0.55), (.12, .02, .16), 'paper', (0.1, 0, 0.03))     # blank vial tag
    B((0, 0.05, 0.2), (1.5, .55, .36), 'skyrootdark')
    cushion(-0.45, -0.52, 0.12, 'skyrootpale', .24)

def skyroot_memory_thread_loom():
    frame(1.7, 1.85, 'skyrootdark')
    B((-0.25, 0.06, 1.18), (.85, .04, .78), 'skyroot')                  # woven memory panel, blank
    for i in range(5):                                                  # warp threads
        x = -0.58 + i * .17
        L((x, 0.0, 0.82), (x, 0.0, 1.62), .011, .011,
          ('skyrootpale', 'stargold')[i % 2], 4)
    for i, z in enumerate((0.98, 1.18, 1.38)):                          # weft bands, blank
        B((-0.25, 0.02, z), (.85, .03, .09), ('skyrootpale', 'skyrootdark', 'stargold')[i])
    L((0.42, -0.16, 0.98), (0.66, -0.16, 0.98), .035, .02, 'palewood', 6)  # loom shuttle
    S((0.54, -0.2, 0.98), (.06, .04, .05), 'coral', 0)                  # thread ball
    B((0, 0.05, 0.2), (1.5, .55, .36), 'skyrootdark')
    cushion(0.45, -0.52, 0.12, 'skyroot', .24)

PROPS = [
    ('festival_ribbon_spool_rack', festival_ribbon_spool_rack, 'Ribbon spool rack (festival)'),
    ('festival_kite_tail_bench', festival_kite_tail_bench, 'Kite-tail bench (festival)'),
    ('festival_feast_tray_stand', festival_feast_tray_stand, 'Feast tray stand, blank tray tag (festival)'),
    ('festival_blank_songsheet_stand', festival_blank_songsheet_stand, 'Blank songsheet stand (festival)'),
    ('festival_perch_garland_frame', festival_perch_garland_frame, 'Perch garland frame (festival)'),
    ('festival_token_basket_table', festival_token_basket_table, 'Token basket table, blank basket tag (festival)'),
    ('skyroot_root_ring_stand', skyroot_root_ring_stand, 'Root ring stand, blank ring tag (skyroot)'),
    ('skyroot_blank_survey_cord_table', skyroot_blank_survey_cord_table, 'Blank survey cord table (skyroot)'),
    ('skyroot_resonator_tuning_bench', skyroot_resonator_tuning_bench, 'Resonator tuning bench, blank tuning tag (skyroot)'),
    ('skyroot_blank_bark_rubbing_frame', skyroot_blank_bark_rubbing_frame, 'Blank bark rubbing frame (skyroot)'),
    ('skyroot_seed_vial_cabinet', skyroot_seed_vial_cabinet, 'Seed vial cabinet, blank vial tag (skyroot)'),
    ('skyroot_memory_thread_loom', skyroot_memory_thread_loom, 'Memory thread loom, blank woven panel (skyroot)'),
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
kit, mat = 'festival_skyroot_interiors_b27', 'FestivalSkyrootB27Vertex'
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
    dict(kit=kit, generator='tools/build_festival_skyroot_interiors_b27.py',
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
    dict(kit=kit, generator='tools/build_festival_skyroot_interiors_b27.py',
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
