"""Crypt/orrery interiors batch 30: 6 NEW props each in starweft_crypt (Starweft Echo Vault) and starweft_orrery (Starweft Sunken Orrery), linked Starweft bark pair, thinnest non-Willowmere rooms in the b30 population audit (6 bespoke rows each, thin PLAN/PLAN2/PLAN3 pairs only; willowmere untouched, Hermes lane). Distinct from thin-room reused props in these rooms (star chart desk, lens cradle, skydew still, song stones, upside-down map board, driftglass sorter, wind-vane bench, camp log stand) and starweft b2/b5/b9/b29 kits; inner-flank columns only. Crypt slate-indigo driftglass echo identity vs orrery indigo-brass-kitesilk repair identity. Lean, blank labels only, no weather bells, no mystery answered (the missing star stays missing).
Run: blender --background --factory-startup --python tools/build_crypt_orrery_interiors_b30.py -- [--sheet /abs/sheet.png]
Writes art/models/crypt_orrery_interiors_b30/ (+MANIFEST.json). Z up, -Y faces game camera, pivot base centre, metres, <=2.2m, one mesh + ONE vertex-colour material."""

import bpy, bmesh, math, json, sys, random, struct
from pathlib import Path
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[1]
args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
sheet_path = None
if "--sheet" in args:
    i = args.index("--sheet"); sheet_path = Path(args[i + 1])
TRI_BUDGET = 1500
random.seed(21330)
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
           skyrootdark='3a2e5e', skyrootpale='e6def6', citadel='3a4468', citadeldark='232a44', citadelpale='d8def2', moss='6a8a5e', aether='2a7a6a', aetherdark='1c4a44', aetherpale='d8f2e4', fern='4a9a5e', ferndeep='2e6a3e', starweft='4a4a8a', starweftdark='2c2c52', starweftpale='dcd8f4', nimbusway='3a7a8a', nimbuswaydark='224e5e', nimbuswaypale='d8ecf0', crypt='616f9a', cryptdark='3a4468', cryptpale='c1c8e8', orrery='5a6aa8', orrerydark='34406e', orrerypale='d8dcf4', driftpale='b8e4f0')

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













# ---- crypt: Starweft Echo Vault (broken lens,
# echo rings, driftglass, route threads; slate
# indigo 616f9a / pale c1c8e8 bark palette) ----
def crypt_echo_ring_stand():
    frame(1.7, 1.85, 'cryptdark')
    for i, r in enumerate((0.46, 0.34, 0.22)):                          # echo rings, blank
        ring((0, 0.02-i*0.05, 1.3), r, .028, ('brass', 'crypt', 'driftpale')[i], rot=(math.radians(90), 0, 0), maj=11)
    S((0, -0.1, 1.3), (.06,)*3, 'lens', 0)                              # echo bead
    for i, a in enumerate((0.5, 2.4, 4.4)):                             # blank ring studs
        S((.46*math.cos(a), -0.02, 1.3+.46*math.sin(a)), (.04,)*3, ('star', 'moon', 'stargold')[i], 0)
    B((0.48, -0.28, 0.58), (.13, .02, .17), 'paper', (0.1, 0, 0.03))    # blank echo tag
    B((0, 0.05, 0.2), (1.5, .55, .36), 'cryptdark')
    cushion(-0.45, -0.52, 0.12, 'crypt', .24)

def crypt_broken_lens_shard_rack():
    frame(1.7, 1.85, 'cryptdark')
    L((-0.68, -0.02, 1.62), (0.68, -0.02, 1.62), .03, .03, 'brass', 6)  # rack bar
    for i, x in enumerate((-0.48, 0.0, 0.48)):                          # lens shards, blank
        L((x, -0.02, 1.62), (x, -0.02, 1.46), .014, .014, 'iron', 4)
        C((x, -0.02, 1.16), .26-i*.03, .1, .56, ('lens', 'driftpale', 'cryptpale')[i], 7)
        ring((x, -0.02, 1.42), .12, .018, 'copper', maj=8)
    B((-0.45, -0.28, 0.58), (.13, .02, .17), 'paper', (0.1, 0, 0.03))   # blank shard tag
    B((0, 0.05, 0.2), (1.5, .55, .36), 'cryptdark')
    cushion(0.45, -0.52, 0.12, 'cryptpale', .24)

def crypt_driftglass_echo_tile_board():
    frame(1.7, 1.85, 'cryptdark')
    B((0, 0.12, 1.3), (1.25, .07, .85), 'crypt')                       # tile board
    for i, (x, z) in enumerate(((-0.42, 1.5), (0.0, 1.52), (0.42, 1.48),
                                (-0.42, 1.12), (0.0, 1.1), (0.42, 1.14))):  # driftglass tiles, blank
        B((x, 0.04, z), (.3, .04, .28), ('driftpale', 'lens', 'cryptpale', 'star', 'drift', 'moon')[i], (0.04, 0, 0.05*(i % 3-1)))
    scroll(-0.42, -0.22, 0.5, .55, 'paper')
    B((0, 0.05, 0.2), (1.5, .55, .36), 'cryptdark')
    cushion(0.45, -0.52, 0.12, 'crypt', .24)

def crypt_route_thread_spool_bench():
    bench(1.7, 'palewood', 'cryptdark')
    for i, x in enumerate((-0.52, -0.05, 0.42)):                        # route thread spools
        C((x, 0.1, 1.06), .11, .11, .3, ('star', 'driftpale', 'stargold')[i], 8)
        C((x, 0.1, 0.93), .15, .15, .05, 'darkwood', 8)
        C((x, 0.1, 1.2), .15, .15, .05, 'darkwood', 8)
    pts = [(-0.52, -0.12, 0.98), (-0.05, -0.28, 0.96), (0.42, -0.12, 0.98)]  # loose route thread
    for i in range(len(pts)-1):
        L(pts[i], pts[i+1], .016, .016, 'cryptpale', 4)
    B((0.62, -0.3, 0.96), (.12, .02, .15), 'paper', (0.1, 0, 0.03))     # blank thread tag
    cushion(-0.42, -0.56, 0.12, 'cryptpale', .25)

def crypt_blank_route_slate_easel():
    frame(1.7, 1.85, 'cryptdark')
    B((0, 0.1, 1.28), (1.15, .06, .9), 'slate', (0.06, 0, 0))           # blank route slate
    B((-0.2, 0.04, 1.34), (.6, .03, .55), 'cryptpale', (0.06, 0, 0.02))  # blank route sheet
    for i, x in enumerate((-0.45, -0.15, 0.15, 0.45)):                  # blank route pegs
        S((x, -0.06, 0.84), (.045,)*3, ('brass', 'star', 'moon', 'copper')[i], 0)
    feather(0.55, -0.25, 0.55, .4, 'feather2', 0.06)
    B((0, 0.05, 0.2), (1.5, .55, .36), 'cryptdark')
    cushion(-0.45, -0.52, 0.12, 'crypt', .24)

def crypt_starspool_nest_cradle():
    frame(1.7, 1.85, 'cryptdark')
    C((0, 0.02, 0.98), .42, .3, .3, 'barkbrown', 9)                     # nest bowl
    ring((0, 0.02, 1.13), .42, .035, 'darkwood', maj=10)
    for i, (x, z) in enumerate(((-0.2, 1.22), (0.16, 1.3), (0.02, 1.42))):  # silk-wound spools, blank
        S((x, -0.05, z), (.15, .13, .15), ('cryptpale', 'star', 'driftpale')[i], 0)
        ring((x, -0.05, z), .15, .018, 'brass', rot=(math.radians(70), 0, 0.4*i), maj=9)
    L((-0.55, -0.3, 0.6), (-0.2, -0.34, 0.78), .014, .014, 'cryptpale', 4)  # loose silk thread
    B((0.5, -0.28, 0.58), (.13, .02, .17), 'paper', (0.1, 0, 0.03))     # blank nest tag
    B((0, 0.05, 0.2), (1.5, .55, .36), 'cryptdark')
    cushion(0.45, -0.52, 0.12, 'cryptpale', .24)

# ---- orrery: Starweft Sunken Orrery (missing
# star, three repair hands, kite silk; indigo
# brass repair identity) ----
def orrery_missing_star_ring_frame():
    frame(1.7, 1.85, 'orrerydark')
    for i in range(9):                                                 # orbit ring with a gap, blank
        a = i*math.tau/11 + 0.5
        if i == 4:
            continue                                                    # the missing star stays missing
        S((.48*math.cos(a), 0.0, 1.3+.48*math.sin(a)), (.055,)*3,
          ('stargold', 'star', 'moon', 'lens')[i % 4], 0)
    ring((0, 0.06, 1.3), .48, .022, 'brass', rot=(math.radians(90), 0, 0), maj=12)
    S((0, 0.0, 1.3), (.11, .1, .11), 'stargold', 0)                     # centre sun bead, blank
    L((0, 0.06, 0.82), (0, 0.06, 1.78), .018, .018, 'copper', 5)
    B((0.5, -0.28, 0.58), (.13, .02, .17), 'paper', (0.1, 0, 0.03))     # blank orbit tag
    B((0, 0.05, 0.2), (1.5, .55, .36), 'orrerydark')
    cushion(-0.45, -0.52, 0.12, 'orrery', .24)

def orrery_repair_hand_tool_bench():
    bench(1.7, 'palewood', 'orrerydark')
    for i, x in enumerate((-0.52, 0.0, 0.52)):                          # three repair hands' tool sets, blank
        B((x, 0.14, 0.94), (.4, .34, .07), ('orrery', 'celestial', 'stardeep')[i])  # tool roll
        L((x-0.1, -0.12, 0.95), (x-0.02, -0.3, 0.95), .02, .012, 'brass', 5)
        L((x+0.08, -0.12, 0.95), (x+0.16, -0.28, 0.95), .018, .01, 'copper', 5)
        S((x, -0.2, 0.98), (.04,)*3, ('stargold', 'moon', 'star')[i], 0)  # blank tool stud
    cushion(0.42, -0.56, 0.12, 'orrerypale', .25)

def orrery_kite_silk_sail_rack():
    frame(1.7, 1.85, 'orrerydark')
    L((-0.68, -0.02, 1.66), (0.68, -0.02, 1.66), .03, .03, 'copper', 6)  # rack bar
    for i, x in enumerate((-0.45, 0.0, 0.45)):                          # kite silk sails, blank
        C((x, -0.02, 1.26), .3, .05, .74, ('orrerypale', 'kite', 'coral')[i], 6)
        L((x-0.24, -0.16, 1.0), (x+0.24, -0.16, 1.52), .012, .012, 'darkwood', 4)
        B((x, -0.24, 0.92), (.12, .02, .16), 'paper', (0.1, 0, 0.03))   # blank sail tag
    B((0, 0.05, 0.2), (1.5, .55, .36), 'orrerydark')
    cushion(0.45, -0.52, 0.12, 'orrery', .24)

def orrery_orbit_bead_counting_frame():
    frame(1.7, 1.85, 'orrerydark')
    for j, z in enumerate((1.58, 1.3, 1.02)):                           # bead rails, blank count
        L((-0.6, 0.0, z), (0.6, 0.0, z), .018, .018, 'brass', 5)
        for i in range(4):
            x = -0.45 + i*0.3 + (0.07 if (i+j) % 2 else -0.05)
            S((x, -0.03, z), (.065, .055, .065),
              ('stargold', 'star', 'lens', 'moon')[(i+j) % 4], 0)
    B((-0.48, -0.28, 0.58), (.13, .02, .17), 'paper', (0.1, 0, 0.03))   # blank count tag
    B((0, 0.05, 0.2), (1.5, .55, .36), 'orrerydark')
    cushion(-0.45, -0.52, 0.12, 'orrerypale', .24)

def orrery_sunken_gear_cradle():
    frame(1.7, 1.85, 'orrerydark')
    C((0, 0.05, 0.62), .52, .62, .5, 'stonedark', 9)                    # sunken stone cradle
    gear(0, -0.08, 1.18, .34, 'brass')                                  # half-sunken gear, blank
    gear(-0.48, -0.12, 0.92, .2, 'copper')
    for i, x in enumerate((-0.35, 0.38)):                               # blank gear studs
        S((x, -0.3, 0.55), (.045,)*3, ('star', 'moon')[i], 0)
    B((0.52, -0.3, 0.6), (.13, .02, .17), 'paper', (0.1, 0, 0.03))      # blank gear tag
    B((0, 0.05, 0.2), (1.5, .55, .36), 'orrerydark')
    cushion(0.45, -0.52, 0.12, 'orrery', .24)

def orrery_blank_repair_note_board():
    frame(1.7, 1.85, 'orrerydark')
    B((0, 0.12, 1.3), (1.25, .07, .85), 'orrery')                       # note board
    for i, (x, z) in enumerate(((-0.42, 1.38), (0.0, 1.3), (0.42, 1.4))):  # three hands' notes, blank
        B((x, 0.05, z), (.34, .03, .52), ('paper', 'orrerypale', 'cream')[i], (0.04, 0, 0.06*(i-1)))
        S((x, -0.02, z+0.28), (.035,)*3, ('sealred', 'brass', 'copper')[i], 0)  # blank note pin
    scroll(0.42, -0.22, 0.5, .55, 'paper')
    B((0, 0.05, 0.2), (1.5, .55, .36), 'orrerydark')
    cushion(-0.45, -0.52, 0.12, 'orrerypale', .24)

PROPS = [
    ('crypt_echo_ring_stand', crypt_echo_ring_stand, 'Echo ring stand, blank ring studs (crypt)'),
    ('crypt_broken_lens_shard_rack', crypt_broken_lens_shard_rack, 'Broken lens shard rack, blank shard tag (crypt)'),
    ('crypt_driftglass_echo_tile_board', crypt_driftglass_echo_tile_board, 'Driftglass echo tile board, blank tiles (crypt)'),
    ('crypt_route_thread_spool_bench', crypt_route_thread_spool_bench, 'Route thread spool bench, blank thread tag (crypt)'),
    ('crypt_blank_route_slate_easel', crypt_blank_route_slate_easel, 'Blank route slate easel (crypt)'),
    ('crypt_starspool_nest_cradle', crypt_starspool_nest_cradle, 'Starspool nest cradle, blank nest tag (crypt)'),
    ('orrery_missing_star_ring_frame', orrery_missing_star_ring_frame, 'Missing-star ring frame, gap stays blank (orrery)'),
    ('orrery_repair_hand_tool_bench', orrery_repair_hand_tool_bench, 'Three repair hands tool bench, blank tool rolls (orrery)'),
    ('orrery_kite_silk_sail_rack', orrery_kite_silk_sail_rack, 'Kite silk sail rack, blank sail tags (orrery)'),
    ('orrery_orbit_bead_counting_frame', orrery_orbit_bead_counting_frame, 'Orbit bead counting frame, blank count (orrery)'),
    ('orrery_sunken_gear_cradle', orrery_sunken_gear_cradle, 'Sunken gear cradle, blank gear tag (orrery)'),
    ('orrery_blank_repair_note_board', orrery_blank_repair_note_board, 'Blank repair note board, three hands (orrery)'),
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
kit, mat = 'crypt_orrery_interiors_b30', 'CryptOrreryB30Vertex'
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
    dict(kit=kit, generator='tools/build_crypt_orrery_interiors_b30.py',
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
    dict(kit=kit, generator='tools/build_crypt_orrery_interiors_b30.py',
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
