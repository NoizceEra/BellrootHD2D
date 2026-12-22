"""Aerie/windwright interiors batch 22: 6 NEW keeper-trade
props each in cloudgrove_aerie_commons (Aerie Commons,
communal sky-owl gathering/perch commons: shared roster,
communal tea, message kites, guests expected) and
cloudgrove_windwright_exchange (Windwright Exchange,
windwrights' trade: sailcloth, vanes, rigging, bridge
crews, blank charters) -- Cloudgrove civic pair,
documented next slice after b21 lapis/sage (#757),
thinnest tier at 4 PLAN GLBs each, no b11-b21 6-prop
keeper kit (willowmere six is the Hermes lane,
untouched) -- distinct from civic furnish (dispatch
desk, benches/stalls) and thin PLAN/PLAN2 pairs
(feather post box, scholar perch, meeting perch ring,
correspondence cabinet / route board, kite silk stock,
pigeonhole cabinet, kite spar sorting rack); placed on
inner-flank columns only (wall/north/south gaps left
free for placement lane) by
scripts/aerie_windwright_b22_interior_props.gd in the
same slice. Plum-dawn commons identity vs teal-brass
windwright identity; each room distinct
silhouette/palette. Lean by design (quality ratchet):
chunky silhouettes, low segment counts, target <=480
tris/prop avg; packs to the tools/pack_kit_glbs.py
format in-script (quantized normals/COLOR_0, no UVs).
Blank labels/tags/pages only (no text/numerals),
weather fixed per region, no player weather bells.
Run: blender --background --factory-startup --python tools/build_aerie_windwright_interiors_b22.py -- [--sheet /abs/sheet.png]
Writes art/models/aerie_windwright_interiors_b22/ (+MANIFEST.json). Z up, -Y faces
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
random.seed(21322)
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
           windpale='d4ece8')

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










# ---- aerie: Aerie Commons (communal sky-owl
# gathering/perch commons; shared roster, communal
# tea, message kites, guests always expected) ----
def aerie_perch_roster_stand():
    frame(1.7, 1.85, 'aeriedark')
    B((0, 0.14, 1.2), (1.5, .06, .95), 'aeriepale', (0.06, 0, 0))       # roster board, blank tags
    for i, x in enumerate((-0.56, -0.28, 0.0, 0.28, 0.56)):              # perch pegs, one per household
        L((x, 0.02, 1.42), (x, -0.22, 1.42), .028, .024, 'darkwood', 5)
        B((x, -0.02, 1.14), (.15, .02, .24), ('paper', 'amberpale')[i % 2], (0.08, 0, 0.04 * (i - 2)))
    feather(-0.62, -0.05, 0.78, .42, 'feather2', -0.06)                  # roster keeper's marker feather
    jar(0.55, 0.0, 0.72, 'aerie', 0.72, 'gold')                           # spare peg jar
    B((0, 0.05, 0.2), (1.5, .55, .36), 'aeriedark')
    cushion(-0.45, -0.52, 0.12, 'aerie', .24)

def aerie_communal_kettle_tea_stand():
    bench(1.7, 'palewood', 'aeriedark')
    kettle(-0.45, 0.02, 0.9, 1.0, 'copper')                              # commons kettle, always on
    for i, x in enumerate((0.05, 0.38, 0.68)):                            # cups for whoever lands
        C((x, -0.12, 0.96), .09, .065, .11, ('cream', 'aeriepale', 'amberpale')[i], 8)
    jar(0.62, 0.22, 0.9, 'aerie', 0.74, 'darkwood')                       # communal tea
    for i, x in enumerate((-0.55, -0.2, 0.15)):                           # kindling for the next boil
        L((x, -0.34, 0.16), (x + 0.08, -0.3, 0.16), .07, .065, 'barkbrown', 6)
    cushion(0.35, -0.56, 0.12, 'amberpale', .25)

def aerie_message_kite_drop_basket():
    frame(1.1, 1.8, 'darkwood')
    basket(0, -0.05, 0.55, 1.15, 'aeriepale')                             # drop basket for message kites
    for i, (x, c) in enumerate(((-0.3, 'kite'), (0.05, 'amber'), (0.36, 'violet'))):
        L((x, 0.1, 1.0), (x + 0.1, 0.02, 1.62), .014, .01, 'darkwood', 4)  # kite spar
        B((x + 0.06, 0.05, 1.5), (.3, .02, .34), c, (0.1, 0, 0.5))         # folded message kite
        B((x - 0.02, -0.08, 1.18), (.13, .02, .18), 'paper', (0.1, 0, 0.05 * (i - 1)))  # blank message tag
    B((0, 0.05, 0.2), (1.05, .55, .36), 'aeriedark')
    cushion(-0.3, -0.55, 0.12, 'aerie', .23)

def aerie_guest_perch_cushion_shelf():
    frame(1.7, 1.8, 'aeriedark')
    for z in (0.82, 1.3):
        B((0, 0.14, z), (1.5, .44, .06), 'darkwood')
    for i, (x, z) in enumerate(((-0.42, 1.02), (0.42, 1.02), (-0.42, 1.5), (0.42, 1.5))):
        cushion(x, 0.08, z, ('aerie', 'amberpale', 'kite', 'violet')[i], .34)  # guest perch cushions
        B((x + 0.3, -0.12, z - 0.16), (.12, .02, .16), 'paper', (0.1, 0, 0.04))  # blank guest tag
    lantern(0, -0.2, 0.52, 0.8, 'glow', 'aeriedark')                       # lamp for late arrivals
    B((0, 0.05, 0.2), (1.5, .55, .36), 'aeriedark')
    cushion(0.45, -0.52, 0.12, 'aeriepale', .24)

def aerie_commons_notice_easel():
    frame(1.7, 1.9, 'darkwood')
    B((0, 0.14, 1.22), (1.42, .05, 1.05), 'aerie', (0.06, 0, 0))         # notice board
    for i, (x, z, c) in enumerate(((-0.44, 1.42, 'paper'), (0.0, 1.34, 'amberpale'),
                                   (0.44, 1.44, 'paper'), (-0.24, 0.98, 'aeriepale'),
                                   (0.26, 1.0, 'paper'))):
        B((x, 0.08, z), (.3, .02, .38), c, (0.06, 0, 0.05 * (i - 2)))     # blank notices, pinned
        S((x, 0.05, z + 0.17), (.032,)*3, 'gold', 0)                      # pin
    jar(-0.55, -0.18, 0.44, 'aerie', 0.66, 'brass')                       # spare pins
    book(0.42, -0.2, 0.44, 'aeriedark', .32, .24, 0.05)                   # commons log, blank pages
    B((0, 0.05, 0.2), (1.5, .55, .36), 'aeriedark')
    cushion(-0.45, -0.52, 0.12, 'aerie', .24)

def aerie_lost_feather_return_tray():
    frame(1.1, 1.65, 'aeriedark')
    B((0, 0.0, 0.96), (0.98, .6, .07), 'palewood')                        # return tray table
    B((0, -0.28, 1.04), (0.98, .04, .12), 'aeriedark')                    # tray lip
    for i, (x, c) in enumerate(((-0.32, 'feather2'), (-0.1, 'owlpale'),
                                (0.12, 'feather2'), (0.34, 'amberpale'))):
        feather(x, -0.05, 1.0, .4, c, 0.08 * (i - 1.5))                   # lost feathers, awaiting owners
        B((x, -0.24, 1.06), (.11, .02, .14), 'paper', (0.15, 0, 0.04 * (i - 1.5)))  # blank return tag
    lantern(-0.38, 0.18, 1.34, 0.72, 'glow', 'aeriedark')
    B((0, 0.05, 0.22), (1.05, .55, .4), 'aeriedark')
    cushion(0.28, -0.52, 0.12, 'aeriepale', .23)

# ---- windwright: Windwright Exchange (windwrights'
# trade; sailcloth, vanes, rigging, bridge crews,
# charters signed blank-side out) ----
def windwright_sailcloth_bolt_stand():
    frame(1.7, 1.85, 'winddark')
    B((0, 0.05, 0.2), (1.5, .55, .36), 'winddark')
    for i, x in enumerate((-0.56, -0.28, 0.0, 0.28, 0.56)):               # sailcloth bolts
        L((x, 0.14, 0.38), (x + 0.04, 0.06, 1.56), .08, .075,
          ('sail', 'windpale', 'cream', 'kite', 'sail')[i], 7)
        B((x + 0.02, -0.05, 0.9), (.12, .02, .18), 'paper', (0.08, 0, 0.04 * (i - 2)))  # blank bolt tag
    cushion(-0.45, -0.52, 0.12, 'wind', .24)

def windwright_vane_calibration_bench():
    bench(1.7, 'palewood', 'winddark')
    L((-0.45, 0.05, 0.9), (-0.45, 0.05, 1.62), .03, .026, 'brass', 6)     # vane mast under calibration
    L((-0.78, 0.05, 1.56), (-0.12, 0.05, 1.56), .018, .018, 'brass', 4)  # vane arm
    C((-0.06, 0.05, 1.56), .001, .09, .2, 'wind', 6, (0, math.radians(-90), 0))  # arrow head
    B((-0.84, 0.05, 1.56), (.04, .02, .3), 'kite')                        # tail fin
    S((-0.45, 0.05, 1.66), (.05,)*3, 'gold', 0)
    for i, x in enumerate((0.12, 0.44)):                                  # blank calibration marks card
        B((x, -0.14, 0.96), (.24, .02, .3), 'paper', (0.35, 0, 0.04 * (i - 0.5)))
    jar(0.68, 0.18, 0.9, 'wind', 0.68, 'brass')                            # bearing oil
    cushion(0.3, -0.56, 0.12, 'windpale', .25)

def windwright_rigging_knot_sample_board():
    frame(1.7, 1.85, 'darkwood')
    B((0, 0.14, 1.2), (1.5, .06, .98), 'windpale', (0.06, 0, 0))         # knot sample board
    for i, (x, z) in enumerate(((-0.5, 1.42), (0.0, 1.42), (0.5, 1.42),
                                (-0.5, 0.98), (0.0, 0.98), (0.5, 0.98))):
        ring((x, 0.04, z), .11, .028, ('rope', 'kite', 'amber')[i % 3],
             rot=(math.radians(90), 0, 0.3 * (i % 3)), maj=8)             # sample knot, tied and kept
        L((x - 0.12, 0.04, z - 0.14), (x + 0.1, 0.04, z - 0.2), .016, .013, 'rope', 4)  # loose end
    B((0, 0.05, 0.2), (1.5, .55, .36), 'winddark')
    cushion(0.45, -0.52, 0.12, 'wind', .24)

def windwright_bridge_crew_tool_stand():
    frame(1.1, 1.75, 'winddark')
    B((0, 0.14, 1.24), (.88, .05, .82), 'darkwood', (0.06, 0, 0))        # crew tool board
    for i, x in enumerate((-0.28, 0.0, 0.28)):                            # bridge-crew tools, hung ready
        L((x, 0.06, 1.52), (x, 0.02, 1.06), .026, .022, 'palewood', 5)    # handle
        B((x, 0.02, 1.0), (.16, .05, .12), ('iron', 'brass', 'iron')[i])  # head
    ring((-0.24, -0.2, 0.52), .17, .035, 'rope', maj=8)                   # spare tether coil
    jar(0.3, -0.18, 0.44, 'wind', 0.66, 'darkwood')                       # fastener jar
    B((0, 0.05, 0.22), (1.05, .55, .4), 'winddark')
    cushion(-0.3, -0.52, 0.12, 'windpale', .23)

def windwright_charter_scroll_shelf():
    frame(1.7, 1.8, 'darkwood')
    for z in (0.82, 1.3):
        B((0, 0.14, z), (1.5, .44, .06), 'winddark')
    for i, (x, z) in enumerate(((-0.42, 0.98), (0.42, 0.98), (-0.42, 1.46), (0.42, 1.46))):
        scroll(x, 0.1, z, .62, ('paper', 'cream')[i % 2])                 # blank charter scrolls
        ring((x, 0.1, z), .062, .016, ('sealred', 'wind')[i % 2],
             rot=(0, math.radians(90), 0), maj=8)                         # charter ribbon
        B((x + 0.2, -0.06, z - 0.15), (.12, .02, .16), 'paper', (0.1, 0, 0.04))  # blank charter tag
    book(0, -0.16, 0.44, 'winddark', .34, .26, -0.04)                     # exchange ledger, blank pages
    B((0, 0.05, 0.2), (1.5, .55, .36), 'winddark')
    cushion(0.45, -0.52, 0.12, 'wind', .24)

def windwright_wind_gauge_cradle():
    frame(1.1, 1.7, 'winddark')
    B((0, 0.02, 0.94), (.94, .58, .07), 'palewood')                       # gauge bench top
    C((-0.18, 0.05, 1.28), .3, .3, .09, 'brass', 10, (math.radians(90), 0, 0))  # gauge dial case
    C((-0.18, -0.01, 1.28), .25, .25, .03, 'cream', 10, (math.radians(90), 0, 0))  # blank dial face
    for i in range(5):                                                    # blank tick marks, no numerals
        a = -0.9 + i * 0.45
        B((-0.18 + 0.19 * math.sin(a), -0.03, 1.28 + 0.19 * math.cos(a)),
          (.025, .015, .07), 'winddark', (0, -a, 0))
    L((-0.18, -0.04, 1.28), (-0.06, -0.04, 1.44), .014, .008, 'sealred', 4)  # needle at rest
    S((-0.18, -0.05, 1.28), (.035,)*3, 'brass', 0)
    L((-0.18, 0.08, 0.98), (-0.18, 0.08, 1.14), .04, .045, 'darkwood', 6)  # cradle post
    jar(0.34, 0.14, 0.98, 'wind', 0.66, 'brass')                           # spare gauge glass
    lantern(0.38, -0.18, 1.3, 0.72, 'glow', 'winddark')
    B((0, 0.05, 0.22), (1.05, .55, .4), 'winddark')
    cushion(-0.28, -0.52, 0.12, 'windpale', .23)

PROPS = [
    ('aerie_perch_roster_stand', aerie_perch_roster_stand, 'Shared perch roster stand, blank tags (aerie)'),
    ('aerie_communal_kettle_tea_stand', aerie_communal_kettle_tea_stand, 'Communal kettle and tea stand (aerie)'),
    ('aerie_message_kite_drop_basket', aerie_message_kite_drop_basket, 'Message kite drop basket, blank tags (aerie)'),
    ('aerie_guest_perch_cushion_shelf', aerie_guest_perch_cushion_shelf, 'Guest perch cushion shelf, blank tags (aerie)'),
    ('aerie_commons_notice_easel', aerie_commons_notice_easel, 'Commons notice easel, blank notices (aerie)'),
    ('aerie_lost_feather_return_tray', aerie_lost_feather_return_tray, 'Lost-feather return tray, blank tags (aerie)'),
    ('windwright_sailcloth_bolt_stand', windwright_sailcloth_bolt_stand, 'Sailcloth bolt stand, blank tags (windwright)'),
    ('windwright_vane_calibration_bench', windwright_vane_calibration_bench, 'Wind-vane calibration bench, blank marks (windwright)'),
    ('windwright_rigging_knot_sample_board', windwright_rigging_knot_sample_board, 'Rigging knot sample board (windwright)'),
    ('windwright_bridge_crew_tool_stand', windwright_bridge_crew_tool_stand, 'Bridge crew tool stand (windwright)'),
    ('windwright_charter_scroll_shelf', windwright_charter_scroll_shelf, 'Blank charter scroll shelf (windwright)'),
    ('windwright_wind_gauge_cradle', windwright_wind_gauge_cradle, 'Brass wind gauge cradle, blank dial (windwright)'),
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
kit, mat = 'aerie_windwright_interiors_b22', 'AerieWindwrightB22Vertex'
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
    dict(kit=kit, generator='tools/build_aerie_windwright_interiors_b22.py',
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
    dict(kit=kit, generator='tools/build_aerie_windwright_interiors_b22.py',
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
