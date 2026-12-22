"""Bramble/clover interiors batch 17: 6 NEW keeper-trade props
each in bramble_cabin (Bramblebrook Keeper's Cabin, Alder the
woodland keeper; 8 PLAN GLBs, 8-tier) and clover_pavilion
(Cloverbell Seed Pavilion, Pippa the seed gardener; 8 PLAN
GLBs, 8-tier) -- first two of the hinterland six queued by
b16 #724 (willowmere six is the Hermes lane, untouched) --
distinct from all existing props; placed on inner-flank,
side-gap, SE-pocket and north-gap segments clear of cot/
table/greenhouse beds/resident/grate by
scripts/bramble_clover_b17_interior_props.gd in the same
slice. Keeper fallen-branch/wickthread/promise identity vs
seed-gardener thirteenth-season/vault/shade identity; each
room distinct silhouette/palette. Lean by design (quality
ratchet): chunky silhouettes, low segment counts, target
<=480 tris/prop avg; packs to the tools/pack_kit_glbs.py
format in-script (quantized normals/COLOR_0, no UVs). Blank
labels/tags/pages only (no text/numerals), weather fixed per
region, no player weather bells.
Run: blender --background --factory-startup --python tools/build_bramble_clover_interiors_b17.py -- [--sheet /abs/sheet.png]
Writes art/models/bramble_clover_interiors_b17/ (+MANIFEST.json). Z up, -Y faces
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
random.seed(17297)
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
           cloverpink='f2b8d8', seedtan='d8b878')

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







# ---- bramble_cabin: Bramblebrook Keeper's Cabin (Alder,
# woodland keeper; fallen branches belong to the forest
# until a traveler needs shelter; grandfather's seed tally
# was a promise, never a debt) ----
def bramble_fallen_branch_rack():
    frame(1.7, 1.8, 'brambledeep')
    for i, x in enumerate((-0.52, -0.18, 0.16, 0.5)):        # fallen branches leaned
        L((x, 0.24, 0.08), (x + 0.1, 0.18, 1.58), .05, .038, 'barkbrown', 6)
        L((x + 0.05, 0.2, 1.0), (x + 0.3, 0.16, 1.34), .022, .014, 'barkbrown', 5)  # twig
        S((x + 0.32, 0.16, 1.4), (.07, .05, .09), 'bramble', 0)  # leaf tuft kept
    ring((-0.1, 0.2, 0.92), .3, .018, 'rope', maj=8)         # lashing
    B((0, 0.05, 0.2), (1.5, .55, .36), 'brambledeep')
    basket(0.52, -0.42, 0, 0.72, 'berry')                    # brambleberries
    cushion(-0.45, -0.5, 0.12, 'bramble', .25)

def bramble_wickthread_spool_bench():
    bench(1.8, 'palewood', 'brambledeep')
    for i, x in enumerate((-0.6, -0.28, 0.04)):              # wickthread spools
        C((x, 0.14, 1.02), .1, .1, .24, 'palewood', 7)
        ring((x, 0.14, 1.02), .105, .03, ('cream', 'berry', 'bramble')[i], maj=8)
        C((x, 0.14, 1.16), .12, .12, .035, 'darkwood', 7)
    L((0.04, 0.1, 1.1), (0.52, -0.24, 0.94), .008, .008, 'cream', 4)  # loose thread
    C((0.62, 0.08, 0.97), .13, .1, .14, 'barkbrown', 7)      # thread basket
    S((0.62, 0.08, 1.06), (.1, .09, .07), 'cream', 0)
    jar(0.8, -0.2, 0.9, 'berry', 0.72, 'darkwood')           # berry dye
    cushion(-0.2, -0.54, 0.12, 'bramble', .27)

def bramble_seed_pouch_cabinet():
    frame(1.7, 1.85, 'darkwood')
    B((0, 0.22, 1.24), (1.42, .05, 1.05), 'brambledeep')     # pouch board
    for i, x in enumerate((-0.48, -0.16, 0.16, 0.48)):
        for j, z in enumerate((1.52, 1.12)):
            if i == 3 and j == 0:
                B((x, 0.16, z + 0.14), (.045, .045, .045), 'brass')  # one pouch out with a traveler
                continue
            S((x, 0.13, z), (.11, .08, .15), ('seedtan', 'bramble', 'berry', 'cream')[(i + j) % 4], 0)
            C((x, 0.13, z + 0.16), .035, .05, .07, 'rope', 6)  # tied neck
            B((x, 0.05, z - 0.04), (.09, .015, .12), 'paper', (0.08, 0, 0))  # blank tag
    B((0, 0.05, 0.24), (1.5, .55, .44), 'brambledeep')
    basket(-0.5, -0.42, 0, 0.7, 'seedtan')
    cushion(0.45, -0.5, 0.12, 'berry', .25)

def bramble_keeper_cloak_stand():
    frame(1.1, 1.9, 'brambledeep')
    L((-0.46, 0.16, 1.66), (0.46, 0.16, 1.66), .024, .024, 'darkwood', 5)
    C((-0.24, 0.12, 1.12), .3, .17, 1.0, 'bramble', 8)       # keeper cloak
    C((-0.24, 0.1, 1.66), .17, .13, .12, 'brambledeep', 8)   # hood
    ring((-0.24, 0.08, 1.5), .14, .02, 'berry', maj=8)       # berry trim
    C((0.26, 0.12, 1.2), .24, .14, .82, 'barkbrown', 8)      # spare cloak for travelers
    S((0.26, 0.06, 1.56), (.06, .05, .06), 'gold', 0)        # clasp
    B((0, 0.05, 0.22), (1.05, .55, .4), 'brambledeep')
    cushion(-0.28, -0.48, 0.12, 'bramble', .25)

def bramble_acorn_lantern_stand():
    frame(1.1, 1.85, 'darkwood')
    for i, x in enumerate((-0.3, 0.02, 0.32)):                # acorn lanterns
        z = 1.42 - (i % 2) * 0.3
        L((x, 0.14, 1.8), (x, 0.14, z + 0.24), .01, .01, 'rope', 4)
        C((x, 0.12, z + 0.18), .13, .07, .12, 'barkbrown', 7)  # acorn cap
        S((x, 0.12, z), (.11, .1, .15), 'glow', 0)           # lit nut, no light
        C((x, 0.12, z - 0.17), .03, .005, .08, 'barkbrown', 6)  # acorn point
    B((0, 0.05, 0.24), (1.05, .55, .44), 'brambledeep')
    basket(0.3, -0.42, 0, 0.68, 'seedtan')                   # gathered acorns
    cushion(-0.3, -0.48, 0.12, 'cream', .24)

def bramble_promise_scroll_shelf():
    frame(1.1, 1.6, 'brambledeep')
    B((0, 0.2, 1.18), (.9, .05, .72), 'barkbrown')           # keepsake shelf back
    scroll(-0.2, 0.1, 1.34, .62, 'paper', 0.0)               # the promise, kept blank-side out
    ring((-0.2, 0.08, 1.34), .062, .016, 'berry', rot=(0, math.radians(90), 0), maj=7)
    S((0.3, 0.1, 1.3), (.09, .08, .12), 'bramble', 0)        # carved bird body
    S((0.38, 0.06, 1.44), (.055, .05, .055), 'brambledeep', 0)  # head
    C((0.45, 0.04, 1.42), .008, .03, .09, 'gold', 5, (0, math.radians(90), 0))  # beak
    book(-0.24, 0.02, 0.86, 'brambledeep')                   # keeper notes, blank
    jar(0.32, 0.02, 0.84, 'berry', 0.72, 'darkwood')
    B((0, 0.05, 0.22), (1.05, .55, .4), 'brambledeep')
    cushion(0.05, -0.5, 0.12, 'bramble', .25)

# ---- clover_pavilion: Cloverbell Seed Pavilion (Pippa,
# seed gardener; seed calendar has twelve seasons with a
# thirteenth blank for the unexpected; the empty season is
# the one we make ourselves) ----
def clover_thirteenth_season_calendar():
    frame(1.7, 1.95, 'cloverdeep')
    B((0, 0.22, 1.28), (1.44, .05, 1.1), 'cream')            # calendar board, blank
    for i in range(12):                                      # twelve season pegs
        a = i * math.tau / 12 + math.tau / 24
        x, z = 0.5 * math.cos(a), 1.3 + 0.38 * math.sin(a)
        S((x, 0.16, z), (.055, .04, .055),
          ('clover', 'cloverpink', 'seedgold', 'amber')[i % 4], 0)
    ring((0, 0.16, 1.3), .13, .02, 'cloverdeep', maj=9)      # thirteenth, left blank
    S((0, 0.15, 1.3), (.07, .04, .07), 'paper', 0)
    B((0, 0.05, 0.24), (1.5, .55, .44), 'cloverdeep')
    basket(-0.5, -0.42, 0, 0.7, 'cloverpink')
    cushion(0.45, -0.5, 0.12, 'clover', .25)

def clover_seed_vault_drawers():
    bench(1.8, 'palewood', 'cloverdeep')
    for i, x in enumerate((-0.58, -0.2, 0.18, 0.56)):        # vault drawers, blank labels
        for j, z in enumerate((1.06, 1.34)):
            B((x, 0.24, z), (.32, .3, .24), ('clover', 'seedtan', 'cloverpale', 'cloverpink')[(i + j) % 4])
            B((x, 0.07, z), (.16, .02, .1), 'paper')         # blank label
            S((x, 0.05, z - 0.09), (.03, .03, .03), 'brass', 0)  # pull
    jar(-0.66, -0.24, 0.9, 'seedgold', 0.78, 'cloverdeep')   # seed jar
    basket(0.58, -0.42, 0, 0.72, 'seedtan')
    cushion(-0.15, -0.54, 0.12, 'clover', .27)

def clover_pollinator_perch():
    frame(1.7, 1.7, 'cloverdeep')
    for i, x in enumerate((-0.52, -0.18, 0.18, 0.52)):       # clover heads at perch height
        L((x, 0.14, 0.42), (x + 0.05, 0.12, 1.18), .018, .013, 'cloverdeep', 5)
        S((x + 0.05, 0.1, 1.3), (.1, .09, .1), ('cloverpink', 'cream', 'cloverpink', 'seedgold')[i], 0)
        S((x - 0.08, 0.16, 0.86), (.09, .03, .06), 'clover', 0)  # leaf
    L((-0.66, -0.08, 1.02), (0.66, -0.08, 1.02), .022, .022, 'darkwood', 5)  # perch bar
    S((-0.3, -0.1, 1.14), (.09, .08, .08), 'amber', 0)       # resting pollinator, abstract
    S((0.34, -0.1, 1.13), (.08, .07, .07), 'cloverpink', 0)
    B((0, 0.05, 0.2), (1.5, .55, .36), 'soil')
    cushion(0.45, -0.5, 0.12, 'cloverpale', .25)

def clover_watering_can_stand():
    frame(1.1, 1.55, 'cloverdeep')
    C((-0.16, 0.02, 0.78), .24, .2, .42, 'clover', 8)        # watering can body
    L((-0.34, -0.02, 0.72), (-0.62, -0.14, 1.02), .035, .05, 'cloverdeep', 6)  # spout
    C((-0.66, -0.16, 1.06), .09, .05, .08, 'brass', 7)       # rose head
    ring((0.12, 0.02, 0.86), .13, .02, 'darkwood', rot=(0, math.radians(90), 0), maj=7)  # handle
    C((-0.16, 0.02, 1.02), .12, .14, .07, 'cloverdeep', 8)   # lid
    for i, x in enumerate((0.34, 0.5)):                      # seedling pots waiting
        C((x, -0.18, 0.52), .09, .07, .16, 'amberdeep', 7)
        S((x, -0.18, 0.66), (.07, .06, .08), 'clover', 0)
    B((0, 0.05, 0.22), (1.05, .55, .4), 'cloverdeep')
    cushion(-0.3, -0.48, 0.12, 'clover', .24)

def clover_bark_label_drying_rack():
    frame(1.1, 1.85, 'darkwood')
    for j, z in enumerate((1.58, 1.2, 0.82)):                # drying lines
        L((-0.44, 0.14, z), (0.44, 0.14, z), .012, .012, 'rope', 4)
        for i, x in enumerate((-0.3, 0.0, 0.3)):
            if j == 0 and i == 2:
                continue                                     # one label already planted
            B((x, 0.12, z - 0.14), (.17, .02, .26),
              ('barkbrown', 'seedtan', 'cloverpale')[(i + j) % 3], (0.05, 0, 0.04 * (i - 1)))
    B((0, 0.05, 0.24), (1.05, .55, .44), 'cloverdeep')
    basket(-0.3, -0.42, 0, 0.68, 'barkbrown')                # bark offcuts
    cushion(0.3, -0.48, 0.12, 'cloverpale', .24)

def clover_seedling_shade_frame():
    frame(1.1, 1.7, 'cloverdeep')
    B((0, 0.08, 1.5), (.92, .5, .04), 'cloverpale', (0.32, 0, 0))  # shade cloth, tilted
    for i, x in enumerate((-0.3, 0.0, 0.3)):                 # seedlings beneath
        C((x, -0.05, 0.52), .11, .09, .2, 'amberdeep', 7)
        L((x, -0.05, 0.62), (x, -0.05, 0.92), .014, .01, 'cloverdeep', 4)
        S((x - 0.07, -0.05, 0.94), (.08, .03, .05), 'clover', 0)
        S((x + 0.07, -0.05, 1.0), (.08, .03, .05), 'clover', 0)
    B((0, 0.05, 0.22), (1.05, .55, .4), 'soil')
    jar(0.36, -0.3, 0.42, 'clover', 0.7, 'darkwood')
    cushion(-0.3, -0.48, 0.12, 'clover', .24)

PROPS = [
    ('bramble_fallen_branch_rack', bramble_fallen_branch_rack, 'Fallen branch shelter rack (bramble_cabin)'),
    ('bramble_wickthread_spool_bench', bramble_wickthread_spool_bench, 'Wickthread spool bench (bramble_cabin)'),
    ('bramble_seed_pouch_cabinet', bramble_seed_pouch_cabinet, 'Seed pouch cabinet, blank tags (bramble_cabin)'),
    ('bramble_keeper_cloak_stand', bramble_keeper_cloak_stand, 'Keeper cloak stand (bramble_cabin)'),
    ('bramble_acorn_lantern_stand', bramble_acorn_lantern_stand, 'Acorn lantern stand (bramble_cabin)'),
    ('bramble_promise_scroll_shelf', bramble_promise_scroll_shelf, 'Promise scroll keepsake shelf (bramble_cabin)'),
    ('clover_thirteenth_season_calendar', clover_thirteenth_season_calendar, 'Thirteenth season calendar, blank centre (clover_pavilion)'),
    ('clover_seed_vault_drawers', clover_seed_vault_drawers, 'Seed vault drawers, blank labels (clover_pavilion)'),
    ('clover_pollinator_perch', clover_pollinator_perch, 'Clover pollinator perch (clover_pavilion)'),
    ('clover_watering_can_stand', clover_watering_can_stand, 'Watering can stand (clover_pavilion)'),
    ('clover_bark_label_drying_rack', clover_bark_label_drying_rack, 'Bark label drying rack (clover_pavilion)'),
    ('clover_seedling_shade_frame', clover_seedling_shade_frame, 'Seedling shade frame (clover_pavilion)'),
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
kit, mat = 'bramble_clover_interiors_b17', 'BrambleCloverB17Vertex'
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
    dict(kit=kit, generator='tools/build_bramble_clover_interiors_b17.py',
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
    dict(kit=kit, generator='tools/build_bramble_clover_interiors_b17.py',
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
