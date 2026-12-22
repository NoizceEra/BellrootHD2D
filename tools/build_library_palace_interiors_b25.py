"""Library/palace interiors batch 25: 6 NEW keeper
props each in cloudgrove_forbidden_library (Forbidden
Library, eternal_library: chained blank folio cradle,
seal chain stand, blank index card cabinet, reading
perch, lens polishing bench, redacted scroll shelf)
and cloudgrove_eternal_palace (Palace of the Eternal
Scholars, eternal_trial: blank final accord lectern,
scholar perch throne, guardian brazier stand, blank
relic tablet shelf, star crown stand, accord seal
press) -- documented next slice after b24
convocation/proving (#778), thinnest tier at 4 PLAN
GLBs each, no b11-b24 6-prop keeper kit (willowmere
six is the Hermes lane, untouched) -- distinct from
library furnish (archive stacks, lens) and palace
furnish (floor sigil, arch, beacons, reliquary, lens)
and thin PLAN/PLAN2 pairs (blank folio press, seal
stamp desk, windscript drying rack, feather quill
cabinet / blank folio press, prism lens shelf,
first-flight honor board, bound volume cradle rack);
placed on inner-flank columns only (wall/north/south
gaps left free for placement lane) by
scripts/library_palace_b25_interior_props.gd in the
same slice. Library violet-ink/seal-red identity vs
palace ivory-gold eternal identity; each room
distinct silhouette/palette. Lean by design (quality
ratchet): chunky silhouettes, low segment counts,
target <=480 tris/prop avg; packs to the
tools/pack_kit_glbs.py format in-script (quantized
normals/COLOR_0, no UVs). Blank labels/tags/pages
only (no text/numerals), weather fixed per region,
no player weather bells.
Run: blender --background --factory-startup --python tools/build_library_palace_interiors_b25.py -- [--sheet /abs/sheet.png]
Writes art/models/library_palace_interiors_b25/ (+MANIFEST.json). Z up, -Y faces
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
random.seed(21325)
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
           palacepale='f4e8c8')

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










# ---- library: Forbidden Library (suppressed folio,
# archive stacks, lens; chained blank folio, seal
# chain, blank index cards, reading perch, lens
# polishing, redacted scrolls -- all labels blank) ----
def library_chained_folio_cradle():
    bench(1.7, 'palewood', 'librarydark')
    for sx in (-1, 1):                                                    # cradle cheeks
        B((sx * 0.42, 0.02, 1.12), (.08, .62, .5), 'librarydark', (0, 0, sx * 0.18))
    book(0, 0.0, 1.06, 'library', .78, .56, 0.0)                          # chained blank folio
    B((0, -0.02, 1.16), (.1, .5, .03), 'sealred')                         # suppression band, blank
    for i in range(5):                                                    # chain links to bench
        ring((-0.5 + i * 0.16, -0.34, 1.02 - i * 0.03), .05, .014, 'iron',
             rot=(math.radians(90), 0, 0.4 * i), maj=7)
    S((0.34, -0.34, 0.9), (.06, .03, .06), 'sealred', 0)                  # wax seal blob
    jar(0.64, 0.24, 0.9, 'library', 0.62, 'gold')                         # ink jar
    cushion(-0.42, -0.56, 0.12, 'library', .25)

def library_seal_chain_stand():
    frame(1.1, 1.9, 'librarydark')
    ring((0, 0.0, 1.42), .34, .04, 'brass', rot=(math.radians(90), 0, 0), maj=11)  # seal ring
    C((0, -0.02, 1.42), .16, .16, .06, 'sealred', 9, (math.radians(90), 0, 0))      # blank seal disc
    S((0, -0.07, 1.42), (.07, .03, .07), 'gold', 0)
    for i in range(4):                                                    # hanging chain links
        ring((-0.3 + i * 0.2, -0.1, 1.02 - 0.08 * abs(i - 1.5)), .055, .015, 'iron',
             rot=(math.radians(90), 0, 0.5 * i), maj=7)
    L((0, 0.08, 0.6), (0, 0.02, 1.1), .035, .03, 'darkwood', 5)
    B((0.3, -0.22, 0.72), (.13, .02, .18), 'paper', (0.1, 0, 0.03))       # blank custody tag
    B((0, 0.05, 0.22), (1.05, .55, .4), 'librarydark')
    cushion(-0.28, -0.52, 0.12, 'librarypale', .23)

def library_index_card_cabinet():
    frame(1.7, 1.8, 'librarydark')
    for z in (0.78, 1.24):
        B((0, 0.12, z), (1.5, .46, .06), 'darkwood')
    for i, (x, z) in enumerate(((-0.48, 1.0), (0.0, 1.0), (0.48, 1.0),
                                (-0.48, 1.46), (0.0, 1.46), (0.48, 1.46))):
        B((x, 0.06, z), (.4, .3, .34), 'library')                         # card drawer
        B((x, -0.1, z + 0.05), (.22, .02, .12), 'paper')                  # blank index label
        S((x, -0.12, z - 0.08), (.035,)*3, 'brass', 0)                    # drawer pull
    B((0, 0.05, 0.2), (1.5, .55, .36), 'librarydark')
    cushion(0.45, -0.52, 0.12, 'library', .24)

def library_reading_perch():
    frame(1.7, 1.8, 'librarydark')
    L((-0.72, -0.05, 1.34), (0.72, -0.05, 1.34), .04, .04, 'palewood', 6)  # reading perch rail
    for i, x in enumerate((-0.48, 0.0, 0.48)):
        cushion(x, -0.05, 1.42, ('library', 'librarypale', 'library')[i], .2)
        book(x, -0.3, 0.78, 'librarydark', .3, .22, 0.05 * (i - 1))       # blank reading book
        L((x, 0.08, 0.88), (x, -0.05, 1.32), .024, .022, 'darkwood', 5)
    lantern(0.68, -0.18, 1.02, 0.72, 'glow', 'librarydark')               # reading lantern
    feather(-0.68, -0.14, 0.92, .42, 'feather2', -0.05)
    B((0, 0.05, 0.2), (1.5, .55, .36), 'librarydark')
    cushion(-0.45, -0.52, 0.12, 'librarypale', .24)

def library_lens_polishing_bench():
    bench(1.7, 'palewood', 'librarydark')
    ring((-0.32, 0.02, 1.22), .3, .035, 'brass', rot=(math.radians(75), 0, 0), maj=11)  # lens rim
    C((-0.32, 0.0, 1.22), .27, .27, .03, 'lens', 11, (math.radians(75), 0, 0))         # blank lens
    L((-0.32, 0.16, 0.9), (-0.32, 0.08, 1.05), .03, .026, 'darkwood', 5)  # lens stand
    B((0.38, -0.05, 0.94), (.5, .4, .05), 'librarypale', (0, 0, 0.06))    # polishing cloth
    jar(0.62, 0.26, 0.9, 'library', 0.6, 'brass')                         # lens oil jar
    S((0.2, -0.28, 0.96), (.09, .07, .05), 'cream', 0)                    # cloth pad
    cushion(0.42, -0.56, 0.12, 'library', .25)

def library_redacted_scroll_shelf():
    frame(1.7, 1.8, 'librarydark')
    for z in (0.82, 1.3):
        B((0, 0.14, z), (1.5, .44, .06), 'darkwood')
    for i, (x, z) in enumerate(((-0.42, 0.98), (0.42, 0.98),
                                (-0.42, 1.46), (0.42, 1.46))):
        scroll(x, 0.1, z, .62, ('paper', 'cream')[i % 2])                 # redacted scroll, blank
        B((x, 0.02, z), (.2, .13, .13), 'librarydark')                    # redaction band
        ring((x + 0.18, 0.1, z), .062, .016, 'sealred',
             rot=(0, math.radians(90), 0), maj=8)                         # seal tie
    book(0, -0.16, 0.44, 'librarydark', .34, .26, -0.04)                 # shelf index, blank
    B((0, 0.05, 0.2), (1.5, .55, .36), 'librarydark')
    cushion(-0.45, -0.52, 0.12, 'library', .24)

# ---- palace: Palace of the Eternal Scholars (final
# accord reliquary, guardian echoes; blank accord
# lectern, scholar perch throne, guardian braziers,
# blank relic tablets, star crown, accord seal press
# -- ivory-gold eternal identity, labels blank) ----
def palace_accord_lectern():
    bench(1.7, 'palewood', 'palacedark')
    B((0, 0.02, 0.98), (1.05, .62, .07), 'palace', (0.28, 0, 0))          # sloped lectern desk
    book(-0.1, -0.04, 1.02, 'palacedark', .66, .48, 0.0)                  # blank final accord
    ring((0.34, -0.3, 0.98), .11, .02, 'stargold', rot=(math.radians(90), 0, 0), maj=9)  # accord ring
    S((0.34, -0.32, 1.12), (.045,)*3, 'astral', 0)
    jar(0.64, 0.22, 0.9, 'palace', 0.62, 'gold')                          # quill jar
    feather(0.64, 0.2, 1.1, .4, 'feather2', 0.05)
    cushion(-0.42, -0.56, 0.12, 'palace', .25)

def palace_scholar_perch_throne():
    frame(1.1, 1.95, 'palacedark')
    L((-0.42, -0.08, 1.5), (0.42, -0.08, 1.5), .045, .045, 'palewood', 6)  # throne perch bar
    cushion(0, -0.08, 1.58, 'palace', .32)
    for sx in (-1, 1):                                                    # throne finials
        S((sx * 0.5, 0.28, 1.98), (.08,)*3, 'stargold', 0)
        L((sx * 0.3, 0.05, 0.95), (sx * 0.3, -0.08, 1.5), .028, .026, 'darkwood', 5)
    ring((0, 0.24, 1.78), .2, .025, 'stargold', rot=(math.radians(90), 0, 0), maj=10)  # halo ring
    B((0, -0.24, 0.74), (.13, .02, .18), 'paper', (0.1, 0, 0.03))         # blank scholar tag
    B((0, 0.05, 0.22), (1.05, .55, .4), 'palacedark')
    cushion(0.28, -0.52, 0.12, 'palacepale', .23)

def palace_guardian_brazier_stand():
    bench(1.7, 'palewood', 'palacedark')
    for i, x in enumerate((-0.45, 0.45)):                                 # two guardian braziers
        C((x, 0.05, 1.08), .2, .12, .3, 'brass', 8)
        S((x, 0.05, 1.3), (.15, .13, .14), ('astral', 'stargold')[i], 0)  # echo flame, no light
        L((x, 0.05, 0.9), (x, 0.05, 0.98), .035, .03, 'darkwood', 5)
        B((x, -0.24, 0.96), (.12, .02, .16), 'paper', (0.1, 0, 0.03))     # blank guardian tag
    jar(0.0, 0.28, 0.9, 'palace', 0.6, 'gold')                            # offering jar
    cushion(-0.42, -0.56, 0.12, 'palace', .25)

def palace_relic_tablet_shelf():
    frame(1.7, 1.8, 'palacedark')
    for z in (0.82, 1.3):
        B((0, 0.14, z), (1.5, .44, .06), 'darkwood')
    for i, (x, z) in enumerate(((-0.48, 1.06), (0.0, 1.06), (0.48, 1.06),
                                (-0.48, 1.54), (0.0, 1.54), (0.48, 1.54))):
        B((x, 0.08, z), (.34, .05, .4), 'palacepale', (0.1, 0, 0.03 * (i % 3 - 1)))  # blank relic tablet
        S((x, 0.04, z + 0.12), (.04, .018, .04), ('stargold', 'astral')[i % 2], 0)   # relic star pin
    B((0, 0.05, 0.2), (1.5, .55, .36), 'palacedark')
    cushion(0.45, -0.52, 0.12, 'palace', .24)

def palace_star_crown_stand():
    frame(1.1, 1.9, 'palacedark')
    C((0, 0.0, 1.34), .3, .34, .22, 'stargold', 9)                        # star crown band
    for i in range(5):                                                    # crown star points
        a = i * math.tau / 5 + 0.3
        x, y = 0.3 * math.cos(a), 0.3 * math.sin(a)
        C((x, y, 1.58), .07, .01, .26, 'stargold', 5)
        S((x, y, 1.74), (.045,)*3, 'astral', 0)
    cushion(0, 0.0, 1.12, 'palace', .34)                                  # crown cushion
    L((0, 0.1, 0.62), (0, 0.04, 1.0), .035, .03, 'darkwood', 5)
    B((0.3, -0.22, 0.72), (.13, .02, .18), 'paper', (0.1, 0, 0.03))       # blank crown tag
    B((0, 0.05, 0.22), (1.05, .55, .4), 'palacedark')
    cushion(-0.28, -0.52, 0.12, 'palacepale', .23)

def palace_accord_seal_press():
    bench(1.7, 'palewood', 'palacedark')
    B((-0.35, 0.0, 0.96), (.72, .5, .09), 'darkwood')                     # press bed
    book(-0.35, -0.02, 1.0, 'palace', .58, .4, 0.0)                       # blank accord leaves
    C((-0.35, -0.02, 1.14), .14, .14, .05, 'sealred', 9)                  # blank accord seal
    B((-0.35, 0.0, 1.34), (.66, .46, .08), 'darkwood')                    # press platen
    press_screw(-0.35, 0.0, 1.38, 1.76, 'brass')
    for sx in (-1, 1):
        L((-0.35 + sx * 0.36, 0.18, 0.9), (-0.35 + sx * 0.36, 0.18, 1.8),
          .03, .028, 'palacedark', 5)
    L((-0.79, 0.18, 1.8), (0.09, 0.18, 1.8), .03, .03, 'palacedark', 5)
    jar(0.58, 0.18, 0.9, 'palace', 0.62, 'gold')                          # seal wax jar
    cushion(0.42, -0.56, 0.12, 'palacepale', .25)

PROPS = [
    ('library_chained_folio_cradle', library_chained_folio_cradle, 'Chained blank folio cradle (library)'),
    ('library_seal_chain_stand', library_seal_chain_stand, 'Seal chain stand, blank custody tag (library)'),
    ('library_index_card_cabinet', library_index_card_cabinet, 'Blank index card cabinet (library)'),
    ('library_reading_perch', library_reading_perch, 'Reading perch, blank reading books (library)'),
    ('library_lens_polishing_bench', library_lens_polishing_bench, 'Lens polishing bench (library)'),
    ('library_redacted_scroll_shelf', library_redacted_scroll_shelf, 'Redacted scroll shelf, blank scrolls (library)'),
    ('palace_accord_lectern', palace_accord_lectern, 'Blank final accord lectern (palace)'),
    ('palace_scholar_perch_throne', palace_scholar_perch_throne, 'Scholar perch throne, blank scholar tag (palace)'),
    ('palace_guardian_brazier_stand', palace_guardian_brazier_stand, 'Guardian brazier stand, blank guardian tags (palace)'),
    ('palace_relic_tablet_shelf', palace_relic_tablet_shelf, 'Blank relic tablet shelf (palace)'),
    ('palace_star_crown_stand', palace_star_crown_stand, 'Star crown stand, blank crown tag (palace)'),
    ('palace_accord_seal_press', palace_accord_seal_press, 'Accord seal press, blank accord leaves (palace)'),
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
kit, mat = 'library_palace_interiors_b25', 'LibraryPalaceB25Vertex'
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
    dict(kit=kit, generator='tools/build_library_palace_interiors_b25.py',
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
    dict(kit=kit, generator='tools/build_library_palace_interiors_b25.py',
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
