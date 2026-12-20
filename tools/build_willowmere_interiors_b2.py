"""Willowmere interiors batch 2: 2 area-specific props per Willowmere
room (willow_reedmarket/willow_archive/willow_row_reed/
willow_row_heron/willow_quay_hut/willow_sedge_kiosk), the next
thinnest interior set at 2 bespoke GLBs each after cloudgrove b3
(#257) and smithy/rootways (#259), tied to each room's trade in
scripts/interiors.gd (Reedmarket provisions/rest, Willow Archive
flood accounts, Reedsmith lantern braids, Heron hearth, Quay
lantern ledger, Sedgewater seed ledger) in the Willowmere turtle
reed/shell/marsh palette; placed in-room by
scripts/willowmere_b2_interior_props.gd in the same slice.
Lean by design (quality ratchet #232: avg <=850 tris/prop):
chunky silhouettes, low segment counts, ~600 tris/prop target.
Blank labels/ledgers/marks only (no text/numerals), lantern motif,
weather fixed per region, no player weather bells, Chorling perch
open (never caged).
Run: blender --background --factory-startup --python tools/build_willowmere_interiors_b2.py -- [--sheet /abs/sheet.png]
Writes art/models/willowmere_interiors_b2/ (+MANIFEST.json). Z up, -Y faces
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
random.seed(12189)
PAL = dict(reed='7a9a4e', reeddeep='4a6e34', reedpale='c9d49a',
           marsh='3e7a6e', marshdeep='2a5548', teal='5ea89a',
           shell='f2e4c8', shellpink='e8b8a8', shelldeep='c98a72',
           lily='e8a8c0', lilypale='f5d4e2', leaf='4a8a5e',
           leaf2='7ab87a', peat='5a4632', darkwood='4a3620',
           wood='9a7a52', palewood='c8a878', rope='c8a878',
           amber='ffb84e', glow='ffe9b0', gold='e8b84e',
           heron='8aa8b8', herondeep='5a7a8e', feather='c9d4dc',
           egg='fdf6ec', clay='b8704e', cream='f5ead2',
           paper='fff8e6', iron='4a4f58', stone='8a8f96',
           water='7fb8c9', seed='e8d28a', sprout='9ad47a')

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
def lantern(x, y, z, s=1.0, glow='glow', cap='reeddeep'):
    C((x, y, z+.22*s), .15*s, .07*s, .13*s, cap, 6)
    S((x, y, z), (.13*s, .11*s, .16*s), glow, 0)
    C((x, y, z-.2*s), .11*s, .09*s, .08*s, cap, 6)

def jar(x, y, z, c, s=1.0, lid='shelldeep'):
    C((x, y, z+.13*s), .085*s, .072*s, .26*s, c, 7)
    C((x, y, z+.28*s), .088*s, .088*s, .045*s, lid, 7)

def cushion(x, y, z, c, s=.3):
    S((x, y, z), (s, s*.9, s*.4), c, 0)

def stool(x, y, c):
    C((x, y, .45), .26, .26, .08, 'wood', 8)
    C((x, y, .51), .23, .23, .05, c, 8)
    for i in range(3):
        a = i*math.tau/3 + .4
        L((x+.16*math.cos(a), y+.16*math.sin(a), .42),
          (x+.21*math.cos(a), y+.21*math.sin(a), 0), .03, .026, 'darkwood', 5)

def frame(w=2.1, h=2.0, c='darkwood'):
    for sx in (-1, 1):
        L((sx*w/2, .28, 0), (sx*w/2, .28, h), .045, .04, c, 5)
        L((sx*w/2, -.42, 0), (sx*w/2, .28, h*.55), .03, .026, 'wood', 5)
    L((-w/2-.08, .28, h+.03), (w/2+.08, .28, h+.03), .038, .038, c, 5)

def bench(w=2.2, top='wood', front='marsh'):
    B((0, .05, .86), (w, .9, .09), top)
    for sx in (-1, 1):
        B((sx*(w/2-.14), .05, .42), (.12, .78, .84), front)
    B((0, -.34, .46), (w-.3, .04, .6), front)

def basket(x, y, z, s=1.0, c='rope'):
    C((x, y, z), .3*s, .2*s, .34*s, c, 8)
    ring((x, y, z+.18*s), .3*s, .028*s, 'darkwood', maj=9)

def reed_bundle(x, y, z, h=1.1, c='reed'):
    for dx, dy in ((-.06, 0), (.06, .03), (0, -.06)):
        L((x+dx, y+dy, z), (x+dx*1.8, y+dy*1.8, z+h), .022, .012, c, 4)
    ring((x, y, z+h*.32), .085, .02, 'rope', maj=8)

def lily(x, y, z, s=1.0, c='lily'):
    C((x, y, z), .16*s, .05*s, .1*s, c, 7)
    S((x, y, z+.06*s), (.06*s, .06*s, .05*s), 'glow', 0)

# ---- willow_reedmarket: Reedmarket Rest, provisions + rest ----
def reedmarket_peat_tea_urn_stand():
    bench(2.0, 'palewood', 'marsh')
    C((-.5, .1, 1.18), .34, .26, .56, 'clay', 8)          # peat-tea urn
    C((-.5, .1, 1.5), .28, .2, .1, 'darkwood', 8)
    S((-.5, .1, 1.58), (.07,)*3, 'amber', 0)
    L((-.2, -.05, 1.1), (.02, -.3, .98), .035, .025, 'iron', 5)  # spigot
    for i, x in enumerate((.35, .62, .89)):               # shell cups
        C((x, -.18, .96), .085, .06, .11, 'shell' if i != 1 else 'shellpink', 7)
    B((.55, .28, .93), (.85, .4, .04), 'reedpale')       # woven reed mat
    jar(.82, .28, .9, 'peat', .95, 'reeddeep')            # peat jar
    lily(-.92, -.3, .95, .9)
    stool(-.35, -.85, 'marsh'); cushion(.6, -.85, .15, 'lily', .27)

def reedmarket_open_chorling_perch():
    for sx in (-1, 1):                                    # open perch posts
        L((sx*.85, .3, 0), (sx*.85, .3, 1.85), .045, .04, 'darkwood', 5)
        L((sx*.85, -.45, 0), (sx*.85, .3, 1.0), .03, .026, 'wood', 5)
    L((-1.0, .3, 1.88), (1.0, .3, 1.88), .04, .04, 'wood', 5)   # perch bar
    L((-.62, .3, 1.3), (.62, .3, 1.3), .032, .032, 'palewood', 5)
    basket(0, .3, 1.02, 1.05, 'reed')                      # open nest basket
    cushion(0, .3, 1.22, 'lilypale', .24)
    for sx in (-1, 1):                                     # hanging lanterns
        L((sx*.85, .3, 1.85), (sx*.85, .05, 1.62), .012, .012, 'rope', 4)
        lantern(sx*.85, .02, 1.42, .8, 'glow', 'marshdeep')
    B((0, -.15, .05), (2.1, .95, .1), 'marsh')             # marsh rug plinth
    B((0, -.15, .11), (1.8, .7, .03), 'reedpale')
    lily(-.7, -.55, .16, 1.0); lily(.72, -.5, .16, .85, 'lilypale')
    cushion(-.45, -.72, .14, 'teal', .26)

# ---- willow_archive: Willow Archive, flood accounts ----
def archive_flood_mark_pole():
    B((0, .1, .07), (1.7, .8, .14), 'stone')               # shell-stone base
    L((-.35, .15, .1), (-.35, .15, 2.05), .055, .045, 'darkwood', 6)
    for i, (z, c) in enumerate(((.55, 'water'), (.95, 'teal'),
                                (1.35, 'amber'), (1.72, 'shellpink'))):
        ring((-.35, .15, z), .085, .028, c, maj=8)         # blank flood bands
        B((-.12, .15, z), (.34, .05, .16), 'shell')        # blank shell tag
    C((-.35, .15, 2.12), .16, .07, .16, 'shelldeep', 7)    # shell cap
    lantern(.55, -.25, .62, .9, 'glow', 'marshdeep')
    L((.55, -.25, 0), (.55, -.25, .42), .028, .026, 'darkwood', 5)
    basket(.62, .32, .3, .95, 'rope')                      # shell tablets
    for dx, dy in ((-.09, 0), (.09, .04), (0, -.08)):
        S((.62+dx, .32+dy, .52), (.11, .09, .04), 'shell', 0)
    cushion(-.75, -.6, .14, 'heron', .27)

def archive_shell_tablet_press():
    bench(2.0, 'wood', 'herondeep')
    B((-.35, .05, .95), (.95, .65, .07), 'palewood')       # press bed
    for i, c in enumerate(('shell', 'shellpink', 'shell')):
        S((-.35, .05, 1.02+i*.07), (.34, .24, .035), c, 0)  # blank tablets
    for sx in (-1, 1):
        L((sx*.42-.35, .3, .9), (sx*.42-.35, .3, 1.66), .04, .036, 'iron', 5)
    B((-.35, .3, 1.7), (1.05, .14, .12), 'darkwood')
    L((-.35, .3, 1.64), (-.35, .3, 1.26), .06, .052, 'iron', 6)
    B((-.35, .18, 1.2), (.8, .5, .07), 'shelldeep')
    L((-.95, .3, 1.7), (.25, .3, 1.7), .026, .026, 'wood', 5)
    S((-.98, .3, 1.7), (.06,)*3, 'amber', 0); S((.28, .3, 1.7), (.06,)*3, 'amber', 0)
    for i, x in enumerate((.55, .82)):
        jar(x, -.2, .9, 'water' if i else 'teal', .9, 'shelldeep')
    B((.68, .3, .93), (.42, .3, .06), 'heron')             # blank ledger
    B((.68, .3, .97), (.38, .26, .04), 'paper')
    stool(-.4, -.85, 'heron'); cushion(.55, -.85, .15, 'shellpink', .27)

# ---- willow_row_reed: Reedsmith Cottage, lantern braids ----
def reedsmith_lantern_braid_rack():
    frame(2.0, 1.95, 'darkwood')
    B((0, .14, .5), (2.0, .52, .07), 'wood')
    for i, x in enumerate((-.66, 0, .66)):                 # lantern braids
        L((x, .28, 1.98), (x, .12, 1.78), .012, .012, 'rope', 4)
        lantern(x, .1, 1.56, .95, 'glow', ('reeddeep', 'marshdeep', 'shelldeep')[i])
        L((x, .1, 1.36), (x+.05, .1, 1.14), .011, .011, 'rope', 4)
        lantern(x+.06, .1, .98, .7, 'amber', 'reeddeep')
    for i, x in enumerate((-.66, 0, .66)):                 # braid stock jars
        jar(x, .14, .54, ('amber', 'glow', 'lily')[i], 1.0, 'darkwood')
    reed_bundle(-.88, -.35, 0, 1.15, 'reed')
    reed_bundle(.88, -.35, 0, 1.0, 'reedpale')
    cushion(0, -.68, .14, 'reed', .29)

def reedsmith_reed_bundle_sorter():
    bench(2.0, 'palewood', 'reeddeep')
    for i, x in enumerate((-.72, -.36, 0, .36, .72)):      # sorted bundles
        reed_bundle(x, .22, .9, .78 - (i % 2)*.14,
                    ('reed', 'reedpale', 'marsh', 'reed', 'teal')[i])
    B((0, -.28, .93), (1.7, .34, .04), 'reedpale')         # sorting mat
    for i, x in enumerate((-.55, -.18, .2, .58)):          # cut reed lengths
        L((x-.14, -.28, .98), (x+.14, -.28, .98), .02, .016,
          ('reed', 'marsh', 'reedpale', 'teal')[i], 4)
    basket(-.8, -.62, .2, .9, 'rope')
    lantern(.88, -.45, .55, .8, 'glow', 'reeddeep')
    L((.88, -.45, 0), (.88, -.45, .34), .026, .024, 'darkwood', 5)
    cushion(.35, -.8, .14, 'reedpale', .26)

# ---- willow_row_heron: Heron House, heron hearth ----
def heron_egg_warming_basket_stand():
    for sx in (-1, 1):
        L((sx*.72, .25, 0), (sx*.6, .25, .95), .045, .04, 'darkwood', 5)
        L((sx*.72, -.4, 0), (sx*.6, .25, .95), .03, .026, 'wood', 5)
    B((0, .1, .98), (1.55, .75, .08), 'palewood')
    basket(0, .1, 1.2, 1.35, 'reed')                       # warming basket
    for dx, dy in ((-.18, .05), (.16, -.08), (0, .16), (.05, -.2)):
        S((dx, .1+dy, 1.48), (.13, .11, .16), 'egg', 0)    # heron eggs
    cushion(0, .1, 1.36, 'lilypale', .3)
    L((-.55, .35, 1.0), (-.68, .35, 1.62), .014, .008, 'herondeep', 4)
    S((-.66, .35, 1.5), (.055, .018, .24), 'feather', 0)   # heron feather
    lantern(.78, -.45, .55, .85, 'glow', 'herondeep')
    L((.78, -.45, 0), (.78, -.45, .34), .026, .024, 'darkwood', 5)
    B((0, -.2, .05), (1.9, .85, .1), 'heron')              # hearth rug plinth
    B((0, -.2, .11), (1.6, .6, .03), 'cream')
    cushion(-.6, -.68, .14, 'heron', .26)

def heron_marsh_herb_drying_rack():
    frame(1.95, 1.9, 'darkwood')
    B((0, .14, .48), (1.95, .5, .07), 'wood')
    L((-.9, .28, 1.45), (.9, .28, 1.45), .028, .028, 'palewood', 5)
    for i, x in enumerate((-.7, -.35, 0, .35, .7)):        # herb bundles
        L((x, .28, 1.9), (x, .2, 1.66), .011, .011, 'rope', 4)
        C((x, .18, 1.42), .13, .04, .48,
          ('leaf', 'leaf2', 'marsh', 'reed', 'teal')[i], 7)
        ring((x, .18, 1.62), .06, .018, 'rope', maj=8)
    for i, x in enumerate((-.6, -.2, .2, .6)):             # dried-herb jars
        jar(x, .14, .52, ('leaf2', 'seed', 'lily', 'marsh')[i], .95, 'darkwood')
    basket(.78, -.5, .2, .85, 'rope')
    S((.78, -.5, .42), (.16, .14, .1), 'leaf2', 0)
    cushion(-.5, -.68, .14, 'leaf', .27)

# ---- willow_quay_hut: Quay Keeper's Hut, lantern ledger ----
def quay_mooring_rope_coil_stand():
    for sx in (-1, 1):
        L((sx*.8, .28, 0), (sx*.8, .28, 1.7), .048, .042, 'darkwood', 5)
        B((sx*.8, .0, .06), (.16, 1.05, .12), 'darkwood')
    L((-.95, .28, 1.72), (.95, .28, 1.72), .04, .04, 'wood', 5)
    L((-.8, .28, .95), (.8, .28, .95), .034, .034, 'wood', 5)
    for i, x in enumerate((-.52, 0, .52)):                 # rope coils
        ring((x, .18, 1.34), .3, .07, 'rope' if i != 1 else 'reedpale',
             rot=(math.radians(90), 0, 0), maj=10)
        ring((x, .18, 1.34), .19, .055, 'palewood',
             rot=(math.radians(90), 0, 0), maj=9)
    for x in (-.45, .45):                                  # spare coils low
        ring((x, -.3, .3), .28, .065, 'rope', maj=10)
    lantern(0, -.62, .6, .9, 'glow', 'marshdeep')
    L((0, -.62, 0), (0, -.62, .4), .028, .026, 'darkwood', 5)
    cushion(-.78, -.72, .14, 'marsh', .26)

def quay_tide_bell_frame():
    frame(1.9, 1.95, 'darkwood')
    C((-.35, .2, 1.5), .3, .13, .46, 'gold', 8)            # tide bell
    S((-.35, .2, 1.24), (.065,)*3, 'iron', 0)
    L((-.35, .2, 1.74), (-.35, .2, 1.98), .026, .022, 'rope', 4)
    L((-.35, .2, 1.24), (-.28, .05, .72), .014, .012, 'rope', 4)
    S((-.27, .03, .66), (.055,)*3, 'amber', 0)             # bell pull bead
    L((.55, .2, .1), (.55, .2, 1.85), .045, .038, 'palewood', 6)  # tide staff
    for z, c in ((.5, 'water'), (.9, 'teal'), (1.3, 'amber'), (1.65, 'shellpink')):
        ring((.55, .2, z), .07, .024, c, maj=8)            # blank tide bands
    basket(-.72, -.45, .2, .9, 'rope')
    jar(.78, -.4, 0, 'water', 1.05, 'marshdeep')
    cushion(.15, -.68, .14, 'teal', .28)

# ---- willow_sedge_kiosk: Sedgewater Seed Kiosk, seed ledger ----
def sedge_seed_winnowing_tray_stand():
    for sx in (-1, 1):
        L((sx*.78, .3, 0), (sx*.66, .18, 1.02), .045, .04, 'darkwood', 5)
        L((sx*.78, -.42, 0), (sx*.66, .18, 1.02), .03, .026, 'wood', 5)
    C((0, .05, 1.12), .85, .62, .16, 'reedpale', 9,
      (math.radians(-9), 0, 0))                            # winnowing tray
    ring((0, .02, 1.2), .82, .03, 'reeddeep',
         rot=(math.radians(-9), 0, 0), maj=11)
    for i, (dx, dy) in enumerate(((-.4, -.1), (-.12, .14), (.18, -.16),
                                  (.45, .08), (0, -.3), (.3, .26))):
        S((dx, dy, 1.24), (.09, .08, .045),
          ('seed', 'sprout', 'amber')[i % 3], 0)           # seed heap beads
    basket(-.72, -.55, .2, .95, 'rope')
    basket(.72, -.55, .2, .85, 'reed')
    S((-.72, -.55, .44), (.18, .15, .09), 'seed', 0)
    cushion(0, -.8, .14, 'seed', .26)

def sedge_sprout_nursery_rack():
    frame(1.95, 1.9, 'darkwood')
    for z in (.48, 1.08):
        B((0, .14, z), (1.95, .52, .07), 'wood')
    for r, z in enumerate((.52, 1.12)):
        for i, x in enumerate((-.68, -.23, .23, .68)):     # sprout pots
            C((x, .14, z+.1), .13, .095, .2, 'clay' if (i+r) % 2 else 'shelldeep', 7)
            S((x, .14, z+.3), (.12, .1, .13),
              ('sprout', 'leaf2', 'lily', 'leaf')[(i+r) % 4], 0)
            L((x, .14, z+.36), (x+.05, .14, z+.52), .012, .008, 'leaf', 4)
    lantern(0, -.5, .58, .85, 'glow', 'reeddeep')
    L((0, -.5, 0), (0, -.5, .38), .026, .024, 'darkwood', 5)
    jar(-.8, -.45, 0, 'water', 1.0, 'reeddeep')            # watering jar
    cushion(.62, -.68, .14, 'sprout', .26)

PROPS = [
 ('reedmarket_peat_tea_urn_stand', reedmarket_peat_tea_urn_stand, 'Peat-tea urn stand with shell cups and reed mat (willow_reedmarket)'),
 ('reedmarket_open_chorling_perch', reedmarket_open_chorling_perch, 'Open Chorling perch with nest basket and hanging lanterns (willow_reedmarket)'),
 ('archive_flood_mark_pole', archive_flood_mark_pole, 'Flood-mark pole with blank shell tags and tablet basket (willow_archive)'),
 ('archive_shell_tablet_press', archive_shell_tablet_press, 'Shell-tablet press bench with blank tablets and jars (willow_archive)'),
 ('reedsmith_lantern_braid_rack', reedsmith_lantern_braid_rack, 'Lantern braid rack with reed bundles (willow_row_reed)'),
 ('reedsmith_reed_bundle_sorter', reedsmith_reed_bundle_sorter, 'Reed bundle sorting bench with cut lengths (willow_row_reed)'),
 ('heron_egg_warming_basket_stand', heron_egg_warming_basket_stand, 'Heron egg warming basket stand with feather (willow_row_heron)'),
 ('heron_marsh_herb_drying_rack', heron_marsh_herb_drying_rack, 'Marsh herb drying rack with dried-herb jars (willow_row_heron)'),
 ('quay_mooring_rope_coil_stand', quay_mooring_rope_coil_stand, 'Mooring rope coil stand with lantern (willow_quay_hut)'),
 ('quay_tide_bell_frame', quay_tide_bell_frame, 'Tide bell frame with blank-banded tide staff (willow_quay_hut)'),
 ('sedge_seed_winnowing_tray_stand', sedge_seed_winnowing_tray_stand, 'Seed winnowing tray stand with seed baskets (willow_sedge_kiosk)'),
 ('sedge_sprout_nursery_rack', sedge_sprout_nursery_rack, 'Sprout nursery rack with potted seedlings (willow_sedge_kiosk)'),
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
kit, mat = 'willowmere_interiors_b2', 'WillowmereB2Vertex'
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
    dict(kit=kit, generator='tools/build_willowmere_interiors_b2.py',
         tri_budget=TRI_BUDGET, props=rows), indent=2) + '\n')
print('DONE', len(all_rows), 'avg_bytes', sum(r['bytes'] for r in rows)//len(rows),
      'avg_tris', sum(r['tris'] for r in rows)//len(rows), flush=True)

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
