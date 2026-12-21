"""Willowmere interiors batch 4: 2 NEW keeper-trade props per
turtle room (willow_reedmarket provisions inn, willow_archive
owl archivist, willow_row_reed Orra reedsmith, willow_row_heron
Hesh, willow_quay_hut lantern keeper, willow_sedge_kiosk seed
ledger), distinct from willowmere_interiors, _b2 and _b3 pairs
and code furniture; placed on the north side-wall segments
(x=+-5.15, z=-3.3, yaw +-PI/2, scale 0.75; archive low north
corners x=+-4.95, z=-3.95, yaw 0, scale 0.62 clearing archive
shelves/globe; reedmarket west prop mid-west floor clearing inn
beds) by scripts/willowmere_b4_interior_props.gd in the same
slice. Turtle reed/shell/marsh-trade identity per keeper; each
room distinct silhouette/palette/story. Lean by design (quality
ratchet): chunky silhouettes, low segment counts, target <650
tris/prop; packs to the tools/pack_kit_glbs.py format in-script
(quantized normals/COLOR_0, no UVs). Blank labels/maps/pages
only (no text/numerals), weather fixed per region, no player
weather bells.
Run: blender --background --factory-startup --python tools/build_willowmere_interiors_b4.py -- [--sheet /abs/sheet.png]
Writes art/models/willowmere_interiors_b4/ (+MANIFEST.json). Z up, -Y faces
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
random.seed(12264)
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




# ---- willow_reedmarket: Reedmarket Rest, provisions inn ----
def reedmarket_mud_boot_drying_rack():
    B((0,.1,.32),(1.6,.55,.64),'darkwood')                       # drip trough base
    B((0,-.22,.45),(1.35,.04,.4),'turtle')                       # marsh-green front
    C((0,-.05,.68),.62,.62,.05,'glassdeep',9)                    # drip water sheen
    for sx in (-1,1):                                            # boot peg rails
        L((sx*.72,.26,.64),(sx*.72,.26,1.78),.03,.026,'darkwood',5)
    L((-.8,.26,1.8),(.8,.26,1.8),.028,.028,'wood',5)
    L((-.8,.26,1.22),(.8,.26,1.22),.024,.024,'wood',5)
    for i,x in enumerate((-.52,-.18,.18,.52)):                   # upside-down mud boots
        z=1.8 if i%2==0 else 1.22
        L((x,.24,z),(x,.1,z-.34),.055,.05,('turtledeep','amberdeep','dye','feather')[i],6)
        B((x,.02,z-.4),(.13,.3,.11),('turtledeep','amberdeep','dye','feather')[i])
        if i%2==0: S((x-.04,-.08,z-.46),(.05,.06,.04),'soil',0)  # dried marsh mud
    jar(-.55,-.38,0,'lily',.8,'turtle'); cushion(.55,-.4,.13,'turtle',.23)

def reedmarket_guest_shell_hook_rack():
    B((0,.14,.42),(1.45,.48,.84),'darkwood')                     # guest shelf body
    B((0,-.13,.58),(1.2,.04,.5),'turtle')
    for sx in (-1,1):
        L((sx*.66,.28,.84),(sx*.66,.28,1.95),.03,.026,'darkwood',5)
    L((-.74,.28,1.98),(.74,.28,1.98),.028,.028,'wood',5)
    for i,x in enumerate((-.48,-.16,.16,.48)):                   # shell guest hooks
        L((x,.28,1.95),(x,.16,1.72),.014,.012,'rope',4)
        S((x,.1,1.58),(.19,.15,.1),('shell','lily','amber','glass')[i],0)
        C((x,.1,1.5),.19,.2,.04,'turtledeep',8)
        B((x,.02,1.28),(.2,.05,.3),('marsh','petal','sail','dye')[i])  # hanging guest wraps
    jar(-.5,-.05,.84,'amber',.65,'turtle'); book(.48,-.02,.84,'turtledeep',.3,.22,.15)
    cushion(0,-.42,.13,'marsh',.24)

# ---- willow_archive: Willow Archive, owl archivist (low corners) ----
def archive_flood_account_comparison_stand():
    B((0,.05,.36),(1.6,.68,.72),'darkwood')                      # low stand
    B((0,-.32,.5),(1.35,.05,.38),'archive')                      # archivist violet front
    for sx in (-1,1):                                            # two flood accounts
        B((sx*.4,.02,.95),(.62,.05,.52),'paper',(math.radians(-18),0,sx*.06))
        B((sx*.4,.06,.92),(.68,.04,.58),'archive' if sx<0 else 'dye',(math.radians(-18),0,sx*.06))
        S((sx*.4,-.1,1.14),(.06,.03,.06),'archivegold',0)        # blank seal disc
    L((0,.24,.72),(0,.24,1.5),.028,.024,'darkwood',5)            # divider post
    lantern(0,.24,1.62,.62,'archivegold','archive')
    feather(-.68,-.2,.72,.42,'archivegold',.05)
    jar(.66,-.18,.72,'ink',.6,'archivegold'); cushion(-.45,-.42,.13,'archive',.23)

def archive_root_journey_scroll_cradle():
    B((0,.08,.34),(1.55,.6,.68),'darkwood')                      # cradle base
    B((0,-.26,.48),(1.3,.04,.36),'dye')                          # river-teal front
    for sx in (-1,1):                                            # cradle rockers
        L((sx*.68,-.4,.08),(sx*.68,.4,.08),.035,.035,'wood',5)
    scroll(-.38,.05,.82,.78,'paper',.12)                         # lost-root account
    scroll(.38,.05,.82,.78,'cream',-.12)                         # journey account
    for i,x in enumerate((-.38,.38)):                            # root vs road tokens
        if i==0:
            L((x,-.18,.72),(x-.1,-.3,1.05),.03,.018,'rootdeep',5)
            L((x,-.18,.72),(x+.12,-.3,1.0),.026,.015,'rootdeep',5)
        else:
            ring((x,-.24,.92),.13,.028,'gold',rot=(math.radians(90),0,0),maj=8)
    L((-.72,.28,.68),(-.72,.28,1.42),.028,.024,'darkwood',5)
    L((.72,.28,.68),(.72,.28,1.42),.028,.024,'darkwood',5)
    L((-.79,.28,1.45),(.79,.28,1.45),.026,.026,'wood',5)
    cushion(.45,-.42,.13,'dye',.23)

# ---- willow_row_reed: Reedsmith Cottage, Orra ----
def reedsmith_wet_reed_steaming_rack():
    B((0,.08,.38),(1.55,.62,.76),'stonedark')                    # steam trough stand
    B((0,-.28,.55),(1.3,.05,.42),'turtledeep')
    C((0,0,.82),.55,.45,.16,'copper',7)                          # steaming basin
    C((0,0,.92),.48,.48,.04,'mist',7)                            # steam water disc
    for i,x in enumerate((-.45,-.15,.15,.45)):                   # wet reed bundles steaming
        for j in range(2):
            L((x-.05+j*.1,.05,.9),(x-.02+j*.1+.04*((i+j)%3-1),.05,1.62),.02,.013,'reed',5)
            C((x-.02+j*.1+.04*((i+j)%3-1),.05,1.7),.042,.028,.18,'feather',6)
        ring((x,.05,1.12),.09,.02,'rope',maj=6,mnr=2)
    for sx in (-1,1):
        L((sx*.7,.28,.76),(sx*.7,.28,1.9),.03,.026,'darkwood',5)
    L((-.78,.28,1.93),(.78,.28,1.93),.028,.028,'wood',5)
    jar(.58,-.38,0,'copper',.9,'darkwood'); cushion(-.55,-.42,.13,'reed',.23)

def reedsmith_finished_braid_hanging_rail():
    frame(1.7,1.95,'darkwood')
    for i,x in enumerate((-.54,-.18,.18,.54)):                   # finished lantern braids
        c=('amber','lily','dye','petal')[i]
        L((x,.26,1.92),(x,.2,1.66-(i%2)*.12),.013,.011,'rope',4)
        for j in range(2):                                       # braid knots
            S((x,.18,1.56-(i%2)*.12-j*.2),(.075,.055,.1),c,0)
        S((x,.16,1.04-(i%2)*.12),(.09,.08,.11),c,0)
        C((x,.16,1.18-(i%2)*.12),.1,.05,.07,'turtledeep',6)
    B((0,.05,.5),(1.55,.5,.07),'wood')                           # lower shelf
    jar(-.45,-.02,.54,'reed',.7,'shell'); jar(.45,0,.54,'dye',.65,'shell')
    cushion(0,-.42,.13,'turtle',.24)

# ---- willow_row_heron: Heron House, Hesh ----
def heron_wading_stilt_rack():
    B((0,.12,.4),(1.45,.5,.8),'darkwood')                        # stilt bin
    B((0,-.16,.56),(1.2,.04,.48),'dye')                          # river front
    for i,x in enumerate((-.52,-.26,0,.26,.52)):                 # marsh wading stilts
        lean=.07*((i%3)-1)
        L((x,.1,.72),(x+lean,.16,1.86-(i%2)*.14),.032,.026,'palewood',5)
        B((x+lean*.45,-.02,1.18-(i%2)*.07),(.2,.16,.05),'wood')  # foot rest
        S((x+lean,.16,1.9-(i%2)*.14),(.05,)*3,('feather2','lily','amber')[i%3],0)
    ring((0,.12,1.05),.58,.024,'rope',maj=8)                    # bundle tie
    jar(-.52,-.38,0,'feather2',.8,'dye'); cushion(.52,-.42,.13,'dye',.23)

def heron_molted_feather_sorting_stand():
    bench(1.9,'palewood','darkwood')
    B((0,.3,1.22),(1.65,.05,.55),'dye')                          # sorting board back
    for i,x in enumerate((-.6,-.2,.2,.6)):                       # graded feather trays
        B((x,-.08,.94),(.34,.44,.07),'palewood')
        for j in range(2):
            feather(x-.07+j*.14,-.12,.98,.4,('feather2','cream','mist','petal')[(i+j)%4],.04*(j*2-1))
        if i%2==0: S((x,.16,1.3),(.05,.025,.05),'gold',0)        # blank grade discs
    jar(-.72,.28,.9,'mist',.6,'dye'); book(.7,.26,.9,'dye',.3,.22,-.15)
    cushion(-.45,-.42,.13,'mist',.23)

# ---- willow_quay_hut: Quay Keeper's Hut, lantern keeper ----
def quay_lantern_wick_trimming_bench():
    bench(1.9,'wood','darkwood')
    B((0,.3,1.28),(1.7,.05,.6),'turtledeep')                     # lantern board back
    for i,x in enumerate((-.55,0,.55)):                          # lanterns awaiting wicks
        lantern(x,-.05,1.18,.85,('glow','amber','lily')[i],'iron')
        L((x,.3,1.55),(x,.05,1.42),.012,.01,'rope',4)
    for i,x in enumerate((-.35,.35)):                            # wick coils + trim shears
        ring((x,-.28,.96),.11,.03,'cream',maj=8)
        L((x+.16,-.3,.95),(x+.3,-.18,1.02),.016,.012,'silver',4)
        L((x+.16,-.18,.95),(x+.3,-.3,1.02),.016,.012,'silver',4)
    jar(-.75,.25,.9,'amber',.6,'iron'); cushion(.5,-.42,.13,'turtledeep',.23)

def quay_boat_hook_rack():
    B((0,.14,.42),(1.4,.48,.84),'darkwood')                      # hook rack body
    B((0,-.13,.58),(1.15,.04,.5),'turtledeep')
    for i,x in enumerate((-.5,-.17,.17,.5)):                     # boat hooks + poles
        lean=.06*((i%2)*2-1)
        L((x,.08,.8),(x+lean,.14,1.92-(i%2)*.16),.03,.025,'palewood',5)
        L((x+lean,.14,1.92-(i%2)*.16),(x+lean+.14,.02,1.78-(i%2)*.16),.02,.014,'brass',5)
        S((x,-.16,.98),(.055,.04,.055),('amber','lily','dye','shell')[i],0)  # blank berth tags
    ring((0,.1,1.28),.55,.024,'rope',maj=8)
    jar(-.52,-.38,0,'wood',.9,'iron'); cushion(.52,-.42,.13,'amber',.23)

# ---- willow_sedge_kiosk: Sedgewater Seed Kiosk, seed ledger ----
def sedge_germination_test_tray_stand():
    B((0,.1,.42),(1.5,.52,.84),'darkwood')                       # test stand body
    B((0,-.2,.6),(1.25,.04,.5),'leafdeep')                       # seed-green front
    for r,z in enumerate((1.02,1.4)):                            # germination tray shelves
        B((0,.02,z-.12),(1.35,.44,.06),'wood')
        for i,x in enumerate((-.48,-.16,.16,.48)):
            C((x,0,z),.14,.11,.1,'soil',6)                       # test soil cups
            L((x,0,z+.04),(x+.04*((i+r)%3-1),0,z+.3),.016,.011,'reed',4)
            S((x+.04*((i+r)%3-1),0,z+.34),(.07,.05,.09),'lily' if (i+r)%2 else 'leaf',0)
    for sx in (-1,1):
        L((sx*.68,.28,.84),(sx*.68,.28,1.86),.03,.026,'darkwood',5)
    B((0,.28,1.9),(1.45,.07,.1),'leafdeep')                      # seed lintel
    cushion(-.5,-.42,.13,'leaf',.23)

def sedge_dried_seed_pod_sorting_table():
    bench(1.9,'palewood','darkwood')
    B((0,.3,1.24),(1.65,.05,.56),'leafdeep')                     # sorting board back
    for i,x in enumerate((-.6,-.2,.2,.6)):                       # dried pod trays
        B((x,-.08,.94),(.34,.44,.07),'palewood')
        for j in range(2):
            S((x-.07+j*.14,-.1+(j%2)*.12,1.02),(.06,.05,.11),
              ('amberdeep','feather','leafdeep','saffron')[(i+j)%4],0)
        if i%2==0: S((x,.16,1.32),(.05,.025,.05),'gold',0)       # blank sort discs
    jar(-.7,.26,.9,'amber',.65,'shell'); jar(.72,.26,.9,'leaf',.6,'shell')
    cushion(.45,-.42,.13,'leafdeep',.23)

PROPS = [
 ('reedmarket_mud_boot_drying_rack', reedmarket_mud_boot_drying_rack, 'Guest mud boots drying over a drip trough (willow_reedmarket)'),
 ('reedmarket_guest_shell_hook_rack', reedmarket_guest_shell_hook_rack, 'Shell guest hooks with hanging wraps (willow_reedmarket)'),
 ('archive_flood_account_comparison_stand', archive_flood_account_comparison_stand, 'Low stand comparing the two flood accounts (willow_archive)'),
 ('archive_root_journey_scroll_cradle', archive_root_journey_scroll_cradle, 'Low cradle of lost-root and journey scrolls (willow_archive)'),
 ('reedsmith_wet_reed_steaming_rack', reedsmith_wet_reed_steaming_rack, 'Wet reed bundles steaming over a copper basin (willow_row_reed)'),
 ('reedsmith_finished_braid_hanging_rail', reedsmith_finished_braid_hanging_rail, 'Finished lantern braids hanging on a rail (willow_row_reed)'),
 ('heron_wading_stilt_rack', heron_wading_stilt_rack, 'Marsh wading stilts bundled in a rack (willow_row_heron)'),
 ('heron_molted_feather_sorting_stand', heron_molted_feather_sorting_stand, 'Graded molted-feather sorting trays (willow_row_heron)'),
 ('quay_lantern_wick_trimming_bench', quay_lantern_wick_trimming_bench, 'Lantern wick-trimming bench with wick coils (willow_quay_hut)'),
 ('quay_boat_hook_rack', quay_boat_hook_rack, 'Boat hooks racked with blank berth tags (willow_quay_hut)'),
 ('sedge_germination_test_tray_stand', sedge_germination_test_tray_stand, 'Seed germination test trays on shelves (willow_sedge_kiosk)'),
 ('sedge_dried_seed_pod_sorting_table', sedge_dried_seed_pod_sorting_table, 'Dried seed-pod sorting trays (willow_sedge_kiosk)'),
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
kit, mat = 'willowmere_interiors_b4', 'WillowmereB4Vertex'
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
    dict(kit=kit, generator='tools/build_willowmere_interiors_b4.py',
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
    dict(kit=kit, generator='tools/build_willowmere_interiors_b4.py',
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
