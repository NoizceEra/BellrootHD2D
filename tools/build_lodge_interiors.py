"""Six-lodges interiors enrichment kit: 2 area-specific props per lodge
room (lodge_marsh/amber/glass/ember/star/root), tied to each keeper's
trade in scripts/lodge_life.gd (Sedgewick reedkeeper, Aster vane
tender, Nacre glass brewer, Cinderwick kiln keeper, Vesper star
cartographer, Morrow last lamplighter). Lodges were audited thin
(docs/AGENT_COORDINATION.md interior queue); placed in-room by
scripts/lodge_interior_props.gd in the same slice.
Lean by design (quality ratchet: kit avg bytes regressed on main):
chunky silhouettes, low segment counts, ~650 tris/prop target.
Blank labels/charts only (no text/numerals), lantern motif, weather
fixed per region, no player weather bells.
Run: blender --background --factory-startup --python tools/build_lodge_interiors.py -- [--sheet /abs/sheet.png]
Writes art/models/lodge_interiors/ (+MANIFEST.json). Z up, -Y faces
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
random.seed(12186)
PAL = dict(darkwood='4a3620', wood='9a7a52', palewood='c8a878', rope='c8a878',
           paper='fff8e6', cream='f5e6c4', brass='b08a4c', iron='4a4f58',
           stone='8a8f96', stonedark='5c6068', gold='e8b84e', gold2='ffe2a0',
           marsh='a7dd77', marshdeep='4a8a5e', reed='7ab87a', lily='5ec98a',
           amber='f4bf71', amberdeep='c96a3a', feather='8a6a42', feather2='c9a86a',
           glass='9ee7ff', glassdeep='3a8ab8', frost='e8f4f8', mist='c8e8f4',
           ember='ff905f', emberdeep='c94a2a', coal='2e2a30', tonic='e87a3a',
           star='c8b4ff', stardeep='5a4a9a', night='2a3558', moon='f2e8c9',
           root='ded5f4', rootdeep='6a5a8a', shard='9a7ae8', glow='ffe9b0')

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
    C((x, y, z+.13*s), .085*s, .072*s, .26*s, c, 7)
    C((x, y, z+.28*s), .088*s, .088*s, .045*s, lid, 7)

def book(x, y, z, c, w=.32, d=.24, yaw=0.0):
    B((x, y, z+.03), (w, d, .06), c, (0, 0, yaw))
    B((x, y, z+.035), (w*.9, d*.88, .045), 'paper', (0, 0, yaw))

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

def bench(w=2.2, top='wood', front='darkwood'):
    B((0, .05, .86), (w, .9, .09), top)
    for sx in (-1, 1):
        B((sx*(w/2-.14), .05, .42), (.12, .78, .84), front)
    B((0, -.34, .46), (w-.3, .04, .6), front)

# ---- lodge_marsh: Sedgewick, reedkeeper ----
def marsh_plank_rack():
    frame(2.1, 1.95)
    cols = ('palewood', 'wood', 'palewood', 'reed', 'wood')
    for i, x in enumerate((-.8, -.4, 0, .4, .8)):  # drying footbridge planks
        B((x, .12, .95), (.3, .05, 1.85), cols[i], (math.radians(9), 0, (i-2)*.02))
        B((x, -.02, 1.45), (.32, .03, .09), 'rope')  # rope tie
    for i, x in enumerate((-.95, -.68)):  # bark bundles for braces
        C((x, -.55, .22), .13, .11, .44, 'feather', 7)
        ring((x, -.55, .3), .13, .02, 'marshdeep', maj=8)
    C((.85, -.55, .2), .24, .18, .4, 'marshdeep', 8)  # reed basket
    for i in range(3):
        feather(.8+i*.06, -.55, .38, .55, 'reed', (i-1)*.06)
    cushion(.25, -.62, .14, 'marsh', .3)
    lantern(1.28, -.3, .55, .8, 'glow', 'marshdeep')
    L((1.28, -.3, 0), (1.28, -.3, .34), .026, .024, 'darkwood', 5)

def marsh_stew_hearth():
    B((0, .3, .55), (1.9, .55, 1.1), 'stone')           # hearth back
    B((0, .02, .42), (.95, .1, .62), 'coal')            # fire mouth
    for i, x in enumerate((-.25, 0, .25)):
        C((x, -.02, .3), .13, .03, .42, 'ember' if i != 1 else 'gold', 6)
    B((0, .3, 1.18), (2.0, .6, .14), 'stonedark')       # mantel
    B((0, -.28, .07), (1.7, .5, .14), 'stonedark')      # hearthstone
    for sx in (-1, 1):                                   # tripod + kettle
        L((sx*.42, -.18, 0), (0, -.18, 1.05), .028, .024, 'iron', 5)
    L((0, .22, 0), (0, -.18, 1.05), .028, .024, 'iron', 5)
    S((0, -.18, .68), (.3, .28, .26), 'iron', 0)
    C((0, -.18, .94), .17, .13, .1, 'stonedark', 7)
    S((0, -.18, 1.0), (.16, .15, .05), 'marsh', 0)      # stew surface
    for i, x in enumerate((-.72, .72)):                  # bowls on mantel
        C((x, .3, 1.32), .13, .08, .12, 'marshdeep' if i else 'cream', 7)
    jar(-.35, .32, 1.25, 'reed', .8); jar(.38, .32, 1.25, 'amber', .7)
    B((0, -.72, .025), (1.5, .55, .05), 'reed')         # reed mat
    cushion(-.85, -.68, .13, 'marshdeep', .28)
    cushion(.85, -.68, .13, 'marsh', .28)

# ---- lodge_amber: Aster, vane tender ----
def amber_vane_workbench():
    bench(2.2, 'wood', 'amberdeep')
    L((-.55, .1, .9), (-.55, .1, 1.72), .03, .026, 'iron', 5)   # spare vane on stand
    B((-.55, .1, 1.78), (1.15, .04, .1), 'amber')
    B((-1.18, .1, 1.78), (.34, .03, .42), 'amberdeep')          # tail blade
    C((.08, .1, 1.78), .02, .1, .24, 'gold', 6, (0, math.radians(90), 0))
    S((-.55, .1, 1.62), (.07,)*3, 'brass', 0)
    for i in range(3):                                           # balancing feathers
        feather(.35+i*.13, .28, .9, .42, 'feather2' if i % 2 else 'amber', .08)
    jar(.88, -.18, .9, 'amberdeep', .9)
    for i in range(2):
        feather(.84+i*.09, -.18, 1.14, .4, 'cream', (i-.5)*.12)
    book(-.15, -.22, .9, 'amberdeep', .36, .27, .12)             # blank wind log
    C((.55, -.25, .97), .09, .05, .14, 'gold', 7)                # chime blank
    stool(-.4, -.85, 'amber'); cushion(.55, -.85, .15, 'amberdeep', .29)

def amber_chime_rack():
    frame(2.15, 2.02)
    for i, x in enumerate((-.84, -.42, 0, .42, .84)):            # Homeward Chimes
        z = 1.5 - (i % 2)*.16
        L((x, .28, 2.02), (x, .28, z+.24), .011, .011, 'rope', 4)
        C((x, .28, z+.14), .08, .11, .12, 'brass', 7)
        C((x, .28, z), .18, .085, .27, 'amber' if i != 2 else 'gold', 7)
        C((x, .28, z-.18), .045, .045, .07, 'iron', 6)
        B((x, .28, z-.36), (.1, .02, .24), 'amberdeep' if i % 2 else 'cream')
    C((-.95, -.5, .24), .3, .23, .48, 'feather', 8)              # feather basket
    for i in range(2):
        feather(-1.0+i*.12, -.5, .46, .5, 'feather2', (i-.5)*.1)
    cushion(.75, -.6, .15, 'amber', .31)
    lantern(1.3, -.25, .55, .8, 'gold2', 'amberdeep')
    L((1.3, -.25, 0), (1.3, -.25, .34), .026, .024, 'darkwood', 5)

# ---- lodge_glass: Nacre, glass brewer ----
def glass_brewing_stand():
    for sx in (-1, 1):
        L((sx*1.02, .28, 0), (sx*1.02, .28, 1.95), .045, .04, 'darkwood', 5)
    for z in (.55, 1.12, 1.68):
        B((0, .16, z), (2.15, .52, .07), 'wood')
    for i, x in enumerate((-.65, 0, .65)):                       # mist brewing jars
        jar(x, .16, 1.72, ('glass', 'mist', 'glassdeep')[i], 1.05, 'frost')
        C((x, .16, 2.06), .05, .01, .12, 'frost', 6)             # frost spike
    for i, x in enumerate((-.65, 0, .65)):                       # steeping vats
        C((x, .16, 1.38), .24, .2, .44, 'glassdeep' if i != 1 else 'glass', 8)
        C((x, .16, 1.62), .2, .2, .05, 'mist', 8)
    for i, x in enumerate((-.55, 0, .55)):                       # vial row
        jar(x, .16, .59, 'glass' if i % 2 else 'mist', .75, 'glassdeep')
    L((1.28, -.35, 0), (1.12, .05, 1.35), .026, .022, 'wood', 5)  # ladle staff
    C((1.1, .08, 1.42), .11, .07, .12, 'glass', 7)
    cushion(-.8, -.62, .14, 'glass', .29)
    lantern(-1.3, -.3, .55, .8, 'mist', 'glassdeep')
    L((-1.3, -.3, 0), (-1.3, -.3, .34), .026, .024, 'darkwood', 5)

def glass_vial_cabinet():
    B((0, .3, 1.0), (2.0, .14, 2.0), 'glassdeep')                # cabinet back
    for sx in (-1, 1):
        B((sx*1.0, .12, 1.0), (.1, .5, 2.0), 'darkwood')
    B((0, .12, 2.04), (2.1, .55, .1), 'darkwood')
    B((0, .12, .06), (2.1, .55, .12), 'darkwood')
    for z in (.62, 1.18, 1.72):
        B((0, .1, z), (1.95, .44, .06), 'palewood')
    for r, z in enumerate((.65, 1.21, 1.75)):                    # breath-draught vials
        for i, x in enumerate((-.66, -.22, .22, .66)):
            c = ('glass', 'mist', 'frost', 'glassdeep')[(i+r) % 4]
            C((x, .08, z+.14), .08, .045, .28, c, 7)
            B((x, -.005, z+.15), (.08, .015, .1), 'paper')       # blank label
    B((0, -.16, .32), (1.6, .04, .1), 'frost')                   # ice rim
    for i, x in enumerate((-.45, 0, .45)):
        C((x, -.16, .2), .045, .005, .22, 'mist', 6, (math.pi, 0, 0))
    cushion(-.55, -.78, .15, 'glass', .3); cushion(.6, -.78, .15, 'mist', .3)

# ---- lodge_ember: Cinderwick, kiln keeper ----
def ember_kiln_toolrack():
    frame(2.1, 1.95)
    for i, x in enumerate((-.75, -.38, 0)):                      # hanging kiln tools
        L((x, .2, 1.9), (x, .2, 1.25), .02, .016, 'iron', 5)
        B((x, .2, 1.14), (.16, .04, .24), 'emberdeep' if i != 1 else 'brass')
    # bellows pair on the right
    for i, dz in enumerate((0, .16)):
        S((.62, .18, 1.45+dz), (.34, .1, .2), 'feather' if i else 'amberdeep', 0)
    L((.62, .18, 1.62), (.62, .18, 1.95), .03, .026, 'darkwood', 5)
    C((.62, .18, 1.2), .05, .1, .22, 'iron', 6)
    for i, (x, z) in enumerate(((-.85, .18), (-.45, .18), (-.65, .52))):  # pith/bark stack
        L((x-.3, -.5, z), (x+.3, -.5, z), .15, .14, 'feather' if i != 1 else 'darkwood', 7)
    C((.8, -.52, .26), .3, .23, .52, 'iron', 8)                  # coal scuttle
    for i, (dx, dy) in enumerate(((-.12, 0), (.1, .06), (0, -.12))):
        S((.8+dx, -.52+dy, .56), (.13, .12, .1), 'coal', 0)
    S((.8, -.52, .62), (.07, .06, .06), 'ember', 0)
    cushion(.15, -.68, .14, 'emberdeep', .29)
    lantern(1.3, .15, .55, .8, 'ember', 'iron')
    L((1.3, .15, 0), (1.3, .15, .34), .026, .024, 'iron', 5)

def ember_tonic_crates():
    for i, (x, z, yaw) in enumerate(((-.62, .34, .04), (.55, .34, -.03), (-.05, 1.0, .08))):
        B((x, .1, z), (1.05, .72, .62), 'wood' if i != 1 else 'palewood', (0, 0, yaw))
        B((x, -.28, z), (1.08, .04, .14), 'emberdeep', (0, 0, yaw))
        B((x, -.28, z), (.14, .04, .62), 'darkwood', (0, 0, yaw))
    for i, x in enumerate((-.38, -.05, .28)):                    # thunder cordial bottles
        C((x, .05, 1.48), .09, .07, .34, 'tonic' if i != 1 else 'ember', 7)
        C((x, .05, 1.7), .035, .045, .12, 'gold', 6)
        B((x, -.045, 1.48), (.09, .015, .12), 'paper')
    C((1.05, -.45, .42), .34, .3, .84, 'darkwood', 9)            # cordial keg
    ring((1.05, -.45, .68), .345, .025, 'iron', maj=10)
    ring((1.05, -.45, .2), .33, .025, 'iron', maj=10)
    C((1.05, -.45, .9), .09, .05, .14, 'brass', 7)               # tap funnel
    jar(-1.12, -.5, 0, 'emberdeep', 1.0)

# ---- lodge_star: Vesper, star cartographer ----
def star_chart_desk():
    bench(2.25, 'darkwood', 'stardeep')
    B((-.3, .02, .94), (1.25, .68, .03), 'night', (0, 0, .05))   # blank night chart
    for i, (dx, dy) in enumerate(((-.75, -.15), (-.45, .12), (-.15, -.08),
                                  (.12, .16), (-.6, .2), (.0, -.24))):
        S((dx, dy, .97), (.035, .035, .02), 'moon' if i % 2 else 'star', 0)
    B((.72, -.05, .93), (.55, .42, .025), 'paper', (0, 0, -.14))  # blank wind chart
    for i in range(3):
        feather(.55+i*.16, .28, .9, .4, 'star' if i != 1 else 'moon', .1)
    jar(.98, -.28, .9, 'stardeep', .85, 'moon')                   # ink jar
    C((-.95, -.25, .98), .1, .07, .16, 'brass', 7)                # chart weight bell
    book(-.92, .3, .9, 'stardeep', .34, .25, -.1)
    stool(-.35, -.85, 'star'); cushion(.6, -.85, .15, 'stardeep', .29)

def star_wind_orrery():
    C((0, .05, .42), .42, .52, .84, 'night', 9)                  # pedestal
    ring((0, .05, .86), .44, .035, 'brass', maj=11)
    L((0, .05, .84), (0, .05, 1.32), .032, .028, 'brass', 5)
    S((0, .05, 1.4), (.17, .16, .17), 'moon', 0)                # central star
    ring((0, .05, 1.38), .56, .028, 'star', (math.radians(68), 0, .3), maj=12)
    ring((0, .05, 1.38), .8, .024, 'stardeep', (math.radians(105), 0, -.5), maj=12)
    for i, (x, y, z, c) in enumerate(((-.52, -.18, 1.6, 'star'), (.56, .22, 1.2, 'glass'),
                                      (-.78, .3, 1.14, 'moon'), (.8, -.2, 1.64, 'star'))):
        S((x, y, z), (.09, .085, .09), c, 0)
    for i, x in enumerate((-.75, .75)):                           # chart scrolls at base
        C((x, -.55, .14), .09, .09, .62, 'paper', 7, (0, math.radians(90), 0))
    cushion(-.85, -.7, .14, 'star', .28)
    lantern(1.05, -.55, .55, .8, 'star', 'stardeep')
    L((1.05, -.55, 0), (1.05, -.55, .34), .026, .024, 'darkwood', 5)

# ---- lodge_root: Morrow, last lamplighter ----
def root_lantern_wall():
    frame(2.2, 2.05, 'rootdeep')
    for i, x in enumerate((-.88, -.44, 0, .44, .88)):            # kept lanterns
        z = 1.52 - (i % 2)*.18
        L((x, .28, 2.05), (x, .28, z+.3), .011, .011, 'rope', 4)
        lantern(x, .28, z, .95, 'glow' if i != 2 else 'root',
                'rootdeep' if i % 2 else 'darkwood')
    for i, x in enumerate((-.55, 0, .55)):                       # oil jars below
        jar(x, -.05, 0, 'rootdeep' if i % 2 else 'brass', .95, 'gold')
    B((0, -.05, .02), (1.9, .5, .05), 'rootdeep')                # drip mat
    cushion(-1.05, -.68, .14, 'root', .28)
    
def root_shard_lamp_bench():
    bench(2.2, 'darkwood', 'rootdeep')
    L((-.45, .12, .9), (-.45, .12, 1.32), .04, .035, 'iron', 5)  # the last lantern, open
    C((-.45, .12, 1.72), .3, .14, .22, 'rootdeep', 8)
    S((-.45, .12, 1.48), (.24, .21, .26), 'glow', 0)
    C((-.45, .12, 1.24), .22, .18, .12, 'iron', 8)
    for i, (dx, dz, lean) in enumerate(((-.14, 1.34, -.3), (.02, 1.42, .1), (.16, 1.32, .35))):
        C((-.45+dx, -.05, dz), .055, .008, .34, 'shard', 6, (lean, 0, lean))  # discord shards
    for i, x in enumerate((.35, .62, .89)):                      # wick spools
        C((x, .25, .98), .085, .085, .16, 'cream', 7)
        C((x, .25, 1.08), .1, .1, .03, 'wood', 7)
    jar(.55, -.25, .9, 'brass', .9)                              # lamp oil
    book(.05, -.28, .9, 'rootdeep', .34, .25, .1)                # blank lamp log
    feather(.18, -.2, .94, .36, 'root', .12)
    stool(-.45, -.85, 'root'); cushion(.6, -.85, .15, 'rootdeep', .29)

PROPS = [
 ('marsh_plank_rack', marsh_plank_rack, 'Drying footbridge planks with rope ties, bark brace bundles and reed basket (lodge_marsh)'),
 ('marsh_stew_hearth', marsh_stew_hearth, 'Stone stew hearth with tripod kettle, mantel bowls and reed mat (lodge_marsh)'),
 ('amber_vane_workbench', amber_vane_workbench, 'Spare weather vane on a stand, balancing feathers, chime blank and blank wind log (lodge_amber)'),
 ('amber_chime_rack', amber_chime_rack, 'Five hanging Homeward Chimes with feather garland and feather basket (lodge_amber)'),
 ('glass_brewing_stand', glass_brewing_stand, 'Mist brewing jars with frost spikes, steeping vats and vial row (lodge_glass)'),
 ('glass_vial_cabinet', glass_vial_cabinet, 'Cabinet of blank-labelled breath-draught vials over an ice rim (lodge_glass)'),
 ('ember_kiln_toolrack', ember_kiln_toolrack, 'Kiln tools and bellows over a pith/bark stack and coal scuttle (lodge_ember)'),
 ('ember_tonic_crates', ember_tonic_crates, 'Stacked crates, thunder cordial bottles and cordial keg (lodge_ember)'),
 ('star_chart_desk', star_chart_desk, 'Night chart desk with star studs, blank wind chart and feather quills (lodge_star)'),
 ('star_wind_orrery', star_wind_orrery, 'Tilted-ring wind orrery with feather-vane stars and chart scrolls (lodge_star)'),
 ('root_lantern_wall', root_lantern_wall, 'Five kept lanterns over oil jars on a drip mat (lodge_root)'),
 ('root_shard_lamp_bench', root_shard_lamp_bench, 'Open last lantern with discord shards, wick spools and blank lamp log (lodge_root)'),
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
kit, mat = 'lodge_interiors', 'LodgeInteriorsVertex'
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
    dict(kit=kit, generator='tools/build_lodge_interiors.py',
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
