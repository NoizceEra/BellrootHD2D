"""Cloudgrove interiors batch 6: 6 NEW keeper-trade props each in perch
(The Perch Inn, Cirro) and zephyr (Zephyr Observatory, Aster),
the 6-GLB thinnest-tier sky rooms (b1 pair + b5 north pair +
thin-room pair each), distinct from all existing props; placed
on west/east wall segments and south entry flanks by
scripts/cloudgrove_b6_interior_props.gd in the same slice. Owl
sky identity per keeper; each room distinct silhouette/palette/
story. Lean by design (quality ratchet): chunky silhouettes,
low segment counts, target <650 tris/prop; packs to the
tools/pack_kit_glbs.py format in-script (quantized normals/
COLOR_0, no UVs). Blank labels/charts/pages only (no text/
numerals), weather fixed per region, no player weather bells.
Run: blender --background --factory-startup --python tools/build_cloudgrove_interiors_b6.py -- [--sheet /abs/sheet.png]
Writes art/models/cloudgrove_interiors_b6/ (+MANIFEST.json). Z up, -Y faces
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
random.seed(12266)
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
           posthousepale='f0c999', sealred='b84a3a', slate='33415e', perch='c98a5a',
           perchpale='f2d8a8', zephyr='5a6ab8', zephyrpale='c8d4f4')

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




# ---- perch: The Perch Inn, Cirro innkeeper ----
def perch_sway_bed_ladder_stand():
    for sx in (-1, 1):                                            # branch posts
        L((sx*.72,.26,0),(sx*.78,.26,1.95),.045,.036,'darkwood',5)
        L((sx*.72,-.42,0),(sx*.76,.26,1.1),.03,.026,'wood',5)
    L((-.82,.26,1.98),(.82,.26,1.98),.036,.036,'wood',5)         # sway rail
    for i in range(5):                                            # ladder rungs
        L((-.62,-.34+i*.02,.28+i*.34),(-.2,-.3+i*.02,.28+i*.34),.022,.022,'palewood',4)
    for x in (-.55,.55):                                          # hammock ropes
        L((x,.26,1.95),(x*.7,.05,1.28),.014,.012,'rope',4)
    S((0,.02,1.12),(.68,.3,.17),'perch',0)                        # sway-bed sling
    S((0,-.04,1.22),(.6,.24,.11),'perchpale',0)
    cushion(-.42,0,1.3,'kite',.2)                                 # guest pillow
    B((.3,-.3,.5),(.5,.04,.62),'perchpale',(0,0,.08))            # folded sway quilt
    basket(.58,-.32,0,.55,'kite'); cushion(-.35,-.44,.13,'perch',.22)

def perch_breakfast_cauldron_stand():
    B((0,.08,.34),(1.45,.6,.68),'darkwood')                       # hearth cabinet
    B((0,-.24,.5),(1.2,.04,.42),'perch')
    C((-.3,.02,.95),.34,.26,.42,'iron',8)                         # breakfast cauldron
    C((-.3,.02,1.18),.3,.3,.05,'amber',8)                         # morning broth
    ring((-.3,.02,1.32),.26,.02,'iron',rot=(0,math.radians(90),0),maj=8)
    L((-.08,-.1,1.2),(.24,-.3,1.48),.02,.016,'palewood',4)        # ladle
    S((.28,-.32,1.5),(.07,.05,.04),'brass',0)
    for i in range(3):                                            # stacked guest bowls
        C((.48,.18,.74+i*.13),.17-i*.02,.12-i*.015,.11,('perchpale','kite','perch')[i],7)
    jar(.62,-.26,.68,'amberdeep',.6,'gold')
    for i,x in enumerate((-.58,-.38)):                            # hanging mugs
        L((x,-.3,.68),(x,-.32,.5),.01,.01,'rope',4)
        C((x,-.32,.42),.07,.055,.14,('kite','perchpale')[i],6)
    cushion(.2,-.44,.13,'perchpale',.22)

def perch_wind_arrival_board():
    B((0,.12,.42),(1.3,.5,.84),'darkwood')                        # arrival cabinet
    B((0,-.16,.58),(1.05,.04,.44),'perch')
    B((0,.3,1.42),(1.4,.06,.95),'perch')                         # arrival board
    B((0,.26,1.42),(1.22,.03,.78),'cream')                        # blank sky chart
    for r,z in enumerate((1.68,1.42,1.16)):                       # wind pennant rows
        L((-.55,.22,z+.08),(.55,.22,z+.08),.01,.01,'rope',4)
        for i,x in enumerate((-.42,-.14,.14,.42)):
            B((x,.2,z),(.17,.025,.14),('kite','perchpale','amber','sky')[((i+r)%4)],(0,0,.18*((i+r)%3-1)))
    feather(-.52,-.2,.84,.4,'perchpale',.05)                      # sign-in quill
    book(.3,-.16,.84,'perch',.44,.32,-.1)                         # guest ledger
    cushion(.05,-.42,.13,'kite',.22)

def perch_luggage_saddle_rack():
    frame(1.55,1.85,'darkwood')
    L((-.7,.1,1.45),(.7,.1,1.45),.03,.03,'wood',5)                # saddle rail
    for i,x in enumerate((-.48,.02,.5)):                          # traveler packs
        S((x,.05,1.08-(i%2)*.14),(.21,.16,.3),('perch','kite','amberdeep')[i],0)
        B((x,-.12,1.1-(i%2)*.14),(.3,.04,.1),'rope')
        B((x+.1,-.14,.86-(i%2)*.14),(.13,.03,.17),'cream',(0,0,.14))  # blank tag
    B((0,.02,.52),(1.35,.46,.07),'wood')                          # boot shelf
    for i,x in enumerate((-.42,-.14,.3)):                         # guest boots
        B((x,-.08,.66),(.13,.3,.2),('darkwood','perch','kite')[i])
        B((x,-.26,.6),(.13,.14,.09),('darkwood','perch','kite')[i])
    basket(.58,-.3,0,.55,'perchpale'); cushion(-.45,-.42,.13,'perch',.22)

def perch_feather_quilt_mending_bench():
    bench(1.95,'palewood','darkwood')
    B((0,-.375,.46),(1.65,.04,.6),'perch')                        # bench front
    quilt_panel(-.42,-.18,1.06,.85,.72,['perch','kite','perchpale','amber','sky'])
    B((-.42,.18,.92),(.9,.5,.06),'cream')                         # quilt over bench top
    basket(.52,.12,.9,.62,'owlpale')                              # feather stuffing
    feather(.3,-.28,.9,.42,'owlpale',-.06); feather(.72,-.2,.9,.38,'feather2',.06)
    for i,x in enumerate((-.72,-.52)):                            # thread spools
        C((x,.3,.98),.06,.06,.16,('kite','amber')[i],6)
    ring((.05,-.3,1.0),.11,.018,'brass',rot=(math.radians(90),0,0),maj=8)  # mending hoop
    cushion(-.45,-.44,.13,'perch',.23); cushion(.5,-.44,.13,'kite',.21)

def perch_chorling_lamp_ladder():
    B((0,.05,.36),(1.35,.65,.72),'darkwood')                      # lamp-keeper base
    B((0,-.3,.5),(1.1,.04,.4),'kite')
    for sx in (-1,1):
        L((sx*.5,.22,.7),(sx*.55,.22,1.88),.038,.032,'darkwood',5)
    for i,z in enumerate((.92,1.28,1.64)):                        # ladder rungs + lamps
        L((-.52,.2,z),(.52,.2,z),.024,.024,'wood',4)
        lantern(-.34+i*.34,-.02,z+.24,.72,'glow','kite')
    S((.42,-.3,.86),(.24,.18,.12),'perchpale',0)                  # chorling nest cushion
    feather(.42,-.3,.9,.3,'owlpale',.08)
    jar(-.5,-.28,.72,'amber',.55,'brass')                         # lamp oil
    cushion(-.1,-.44,.13,'perchpale',.22)

# ---- zephyr: Zephyr Observatory, Aster sky cartographer ----
def zephyr_missing_year_blank_frame():
    frame(1.65,1.95,'darkwood')
    B((0,.26,1.34),(1.15,.05,1.05),'zephyr')                      # chart frame
    B((0,.22,1.34),(.98,.03,.9),'night')                          # star chart, gap left blank
    ring((0,.18,1.34),.24,.025,'gold',rot=(math.radians(90),0,0),maj=10)  # empty year ring
    pts=[(-.4,1.66),(-.16,1.52),(.18,1.64),(.4,1.44),(.34,1.08),(-.05,1.0),(-.38,1.12)]
    for i in range(len(pts)-1):                                   # drift line stops at the gap
        if i==2: continue
        L((pts[i][0],.19,pts[i][1]),(pts[i+1][0],.19,pts[i+1][1]),.01,.01,'zephyrpale',4)
    for i,(x,z) in enumerate(pts):
        S((x,.18,z),(.04,.03,.04),('star','moon','lens')[i%3],0)
    B((0,.02,.6),(1.3,.42,.07),'wood')                            # chart ledge
    scroll(-.38,-.05,.7,.6,'paper',.1); jar(.42,0,.63,'ink',.55,'gold')
    cushion(0,-.42,.13,'zephyr',.23)

def zephyr_windscript_listening_horn_stand():
    B((0,.08,.4),(1.4,.58,.8),'darkwood')                         # listening cabinet
    B((0,-.24,.56),(1.15,.04,.44),'zephyr')
    for i,x in enumerate((-.42,.42)):                             # windscript horns
        L((x,.24,.8),(x,.24,1.5),.032,.028,'darkwood',5)
        C((x,-.02,1.62),.3,.07,.5,('brass','zephyr')[i],8,(math.radians(-72),0,0))
        ring((x,-.24,1.7),.29,.024,'gold',rot=(math.radians(90),0,0),maj=9)
        for j in range(3):                                        # wind ribbons
            B((x-.14+j*.14,-.34,1.34-j*.1),(.07,.02,.34),('sky','star','zephyrpale')[j],(0,0,.22*(j-1)))
    scroll(0,-.2,.86,.62,'paper',-.08)                            # windscript scroll
    feather(.58,-.24,.8,.4,'zephyrpale',-.05)
    cushion(-.2,-.44,.13,'zephyrpale',.22)

def zephyr_star_drift_abacus_rack():
    frame(1.55,1.9,'darkwood')
    B((0,.28,1.3),(1.25,.05,1.0),'night')                         # drift board
    for r in range(4):                                            # abacus rows
        z=1.62-r*.22
        L((-.55,.2,z),(.55,.2,z),.012,.012,'brass',4)
        for i in range(5):
            x=-.44+i*.2+((r+i)%3)*.05
            S((x,.18,z),(.055,.04,.055),('star','moon','lens','zephyrpale')[((i+r)%4)],0)
    B((0,.02,.58),(1.3,.44,.07),'wood')                           # tally shelf
    book(-.38,-.02,.62,'zephyr',.4,.3,.08)
    jar(.42,-.05,.62,'stardeep',.55,'gold')
    cushion(.1,-.42,.13,'stardeep',.22)

def zephyr_lens_frost_cover_cradle():
    B((0,.05,.4),(1.55,.7,.8),'darkwood')                         # cover cradle
    B((0,-.32,.56),(1.3,.04,.44),'zephyr')
    for i,x in enumerate((-.48,0,.48)):                           # folded frost covers
        S((x,.08,.95+(i%2)*.1),(.24,.26,.16),('frost','zephyrpale','mist')[i],0)
        B((x,-.2,.86+(i%2)*.1),(.36,.04,.2),('zephyr','sky','star')[i])
    for i,x in enumerate((-.3,.3)):                               # spare lens caps
        ring((x,-.3,1.24),.16,.026,'brass',rot=(math.radians(90),0,0),maj=9)
        C((x,-.3,1.24),.14,.14,.03,'zephyr',9,(math.radians(90),0,0))
    jar(.62,-.26,.8,'lens',.55,'brass')                           # anti-frost oil
    cushion(-.45,-.44,.13,'zephyrpale',.22)

def zephyr_chart_weight_press():
    bench(1.95,'palewood','darkwood')
    B((0,-.375,.46),(1.65,.04,.6),'zephyr')                       # press front
    for i in range(3):                                            # chart stack under press
        B((-.35,-.02,.94+i*.04),(.78,.52,.035),('cream','paper','zephyrpale')[i],(0,0,.05*(i-1)))
    press_screw(-.35,-.02,1.02,1.62,'brass')                      # chart press screw
    B((-.35,-.02,1.04),(.6,.42,.05),'darkwood')                   # press plate
    for i,x in enumerate((.38,.62)):                              # brass chart weights
        C((x,.12,.98),.11,.14,.18,('brass','gold')[i],7)
        S((x,.12,1.12),(.05,)*3,'darkwood',0)
    scroll(.45,-.3,.96,.6,'paper',.15)
    cushion(-.4,-.44,.13,'zephyr',.23); cushion(.5,-.44,.13,'zephyrpale',.21)

def zephyr_night_watch_perch_rail():
    B((0,.08,.34),(1.45,.6,.68),'darkwood')                       # watch cabinet
    B((0,-.24,.48),(1.2,.04,.4),'zephyr')
    for sx in (-1,1):
        L((sx*.62,.24,.65),(sx*.62,.24,1.72),.04,.034,'darkwood',5)
    L((-.72,.24,1.74),(.72,.24,1.74),.04,.04,'wood',5)            # owl watch perch
    for i,x in enumerate((-.42,0,.42)):                           # perch wraps
        ring((x,.24,1.74),.075,.02,('star','zephyrpale','sky')[i],rot=(0,math.radians(90),0),maj=7)
    lantern(.55,-.12,1.28,.8,'glow','zephyr')                     # night-watch lamp
    stool(-.42,-.28,'zephyr')                                     # observer stool
    for i,x in enumerate((.18,.38)):                              # scroll tubes
        L((x,-.3,.68),(x+.06,-.24,1.28),.05,.045,('zephyr','stardeep')[i],6)
    feather(-.62,-.26,.68,.36,'owlpale',.05)
    cushion(.15,-.44,.13,'night',.22)

PROPS = [
 ('perch_sway_bed_ladder_stand', perch_sway_bed_ladder_stand, 'Sway-bed hammock ladder stand with quilt (perch)'),
 ('perch_breakfast_cauldron_stand', perch_breakfast_cauldron_stand, 'Breakfast cauldron stand with bowls and mugs (perch)'),
 ('perch_wind_arrival_board', perch_wind_arrival_board, 'Wind arrival pennant board with guest ledger (perch)'),
 ('perch_luggage_saddle_rack', perch_luggage_saddle_rack, 'Luggage saddle rack with packs and boots (perch)'),
 ('perch_feather_quilt_mending_bench', perch_feather_quilt_mending_bench, 'Feather quilt mending bench with stuffing basket (perch)'),
 ('perch_chorling_lamp_ladder', perch_chorling_lamp_ladder, 'Chorling lamp ladder with nest cushion (perch)'),
 ('zephyr_missing_year_blank_frame', zephyr_missing_year_blank_frame, 'Missing-year blank chart frame with empty ring (zephyr)'),
 ('zephyr_windscript_listening_horn_stand', zephyr_windscript_listening_horn_stand, 'Windscript listening horns with ribbons (zephyr)'),
 ('zephyr_star_drift_abacus_rack', zephyr_star_drift_abacus_rack, 'Star drift abacus rack with tally book (zephyr)'),
 ('zephyr_lens_frost_cover_cradle', zephyr_lens_frost_cover_cradle, 'Lens frost-cover cradle with spare caps (zephyr)'),
 ('zephyr_chart_weight_press', zephyr_chart_weight_press, 'Chart weight press with brass weights (zephyr)'),
 ('zephyr_night_watch_perch_rail', zephyr_night_watch_perch_rail, 'Night-watch owl perch rail with lamp and stool (zephyr)'),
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
kit, mat = 'cloudgrove_interiors_b6', 'CloudgroveB6Vertex'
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
    dict(kit=kit, generator='tools/build_cloudgrove_interiors_b6.py',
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
    dict(kit=kit, generator='tools/build_cloudgrove_interiors_b6.py',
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
