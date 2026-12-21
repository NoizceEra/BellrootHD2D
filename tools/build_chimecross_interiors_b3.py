"""Chimecross interiors batch 3: 2 area-specific frog props per
room (inn Drowsy Lily, store Bramble's Storeroom, smithy
Tansy's Smithy, brewery Puddle's Brewhouse, mill Mill House,
bellkeeper_cottage Bellkeeper Cottage), distinct from the
chimecross_interiors / b2 / thin-room props already in these
rooms; placed in-room by scripts/chimecross_b3_interior_props.gd
in the same slice. Frog identity: rain, reeds, lily, kettle,
quilt, chorling nest. Lean
by design (quality ratchet): chunky silhouettes, low segment
counts, target <650 tris/prop; packs to the
tools/pack_kit_glbs.py format in-script (quantized normals/
COLOR_0, no UVs). Blank labels/maps/charts/pages only (no text/
numerals), weather fixed per region, no player weather bells.
Run: blender --background --factory-startup --python tools/build_chimecross_interiors_b3.py -- [--sheet /abs/sheet.png]
Writes art/models/chimecross_interiors_b3/ (+MANIFEST.json). Z up, -Y faces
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
random.seed(12243)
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



# ---- inn: The Drowsy Lily ----
def inn_rain_gauge_stand():
    B((0,.08,.42),(1.6,.55,.84),'darkwood')                      # slim cabinet
    B((0,-.22,.62),(1.35,.04,.5),'marshdeep')                    # quilt-green front
    for i,x in enumerate((-.5,0,.5)):                            # glass rain gauges
        C((x,.05,1.22),.11,.09,.72,'glass',7)
        C((x,.05,1.02+i*.09),.085,.075,.3,'dye',7)               # rainwater fill
        ring((x,.05,1.6),.1,.02,'brass',maj=7)
        C((x,.05,.88),.13,.13,.06,'copper',7)                    # funnel cup
    L((-.78,.18,.84),(-.78,.18,1.78),.03,.026,'darkwood',5)
    L((.78,.18,.84),(.78,.18,1.78),.03,.026,'darkwood',5)
    L((-.85,.18,1.8),(.85,.18,1.8),.028,.028,'wood',5)
    lilypad(-.62,-.18,.9,.7); kettle(.62,-.12,.86,.62,'copper')

def inn_lily_pad_coat_tree():
    C((0,.1,.06),.55,.62,.12,'darkwood',9)                       # round base
    L((0,.1,0),(0,.1,1.95),.055,.042,'wood',6)                   # trunk post
    for i in range(5):                                           # lily-pad hooks
        a=i*math.tau/5+.4; x,y=.52*math.cos(a),.1+.34*math.sin(a)
        L((0,.1,1.55+i*.07),(x,y,1.72+i*.07),.026,.02,'darkwood',5)
        C((x,y,1.76+i*.07),.2,.23,.04,('lily','marsh','reed')[i%3],8)
    S((-.42,-.18,1.05),(.26,.13,.5),'marshdeep',0)               # guest rain cloak
    S((.45,-.12,1.12),(.24,.12,.44),'amberdeep',0)
    C((0,.1,2.02),.3,.34,.05,'lily',9)                           # top pad + bud
    C((.08,.05,2.12),.02,.09,.14,'petal',6)
    basket(-.55,.28,0,.8,'amber'); cushion(.55,-.55,.14,'marsh',.26)

# ---- store: Bramble's Storeroom ----
def store_reed_basket_weaving_frame():
    frame(1.95,1.9,'darkwood')
    for i in range(6):                                           # warp reeds
        x=-.75+i*.3
        L((x,.08,.55),(x,.08,1.7),.016,.013,'reed',4)
    for j,z in enumerate((.75,1.0,1.25,1.5)):                    # woven weft rows
        B((0,.04,z),(1.55,.05,.16),('palewood','marsh','amber','reed')[j])
    basket(-.6,-.55,0,.95,'lily'); basket(.45,-.6,0,.8,'amber')  # finished baskets
    for i in range(3):                                           # reed bundle leaning
        L((.82+i*.07,.3,0),(.7+i*.07,.18,1.15),.022,.015,'reed',5)
    cushion(-.05,-.72,.14,'amber',.25)

def store_bramble_ribbon_spool_rack():
    B((0,.12,.5),(1.35,.5,1.0),'darkwood')                       # slim rack body
    for r,z in enumerate((.72,1.18,1.62)):
        B((0,-.16,z-.14),(1.3,.05,.06),'wood')                   # spool rail
        for i,x in enumerate((-.48,-.16,.16,.48)):               # ribbon spools
            C((x,-.1,z),.1,.1,.16,('ember','amber','marsh','dye','petal')[(i+r)%5],7,(math.radians(90),0,0))
            B((x,-.22,z-.22),(.12,.02,.3),('amber','marsh','dye','petal','ember')[(i+r)%5])
    L((-.62,.2,1.0),(-.62,.2,1.85),.03,.026,'darkwood',5)
    L((.62,.2,1.0),(.62,.2,1.85),.03,.026,'darkwood',5)
    B((0,.2,1.88),(1.35,.06,.1),'bramble' if False else 'marshdeep')
    jar(-.45,-.3,.02,'petal',.8,'darkwood'); cushion(.42,-.42,.13,'petal',.24)

# ---- smithy: Tansy's Smithy ----
def smithy_bell_clapper_display_rack():
    frame(1.95,1.9,'darkwood')
    L((-.88,.05,1.62),(.88,.05,1.62),.03,.03,'iron',5)           # hanging rail
    for i,x in enumerate((-.62,-.21,.21,.62)):                   # finished bells
        L((x,.05,1.62),(x,.05,1.42),.018,.015,'rope',4)
        C((x,.05,1.2),.2,.1,.42,('brass','copper','gold','brass')[i],8)
        S((x,.05,.94),(.07,.06,.09),'iron',0)                    # clapper
    B((0,.1,.55),(1.75,.55,.07),'wood')                          # lower shelf
    for i,x in enumerate((-.55,0,.55)):                          # bell blanks
        C((x,.05,.78),.16,.09,.36,'stonedark',7)
    basket(-.62,-.6,0,.8,'coal'); cushion(.55,-.68,.14,'emberdeep',.25)

def smithy_lily_ash_sifter():
    B((0,.05,.8),(1.85,.85,.09),'wood')                          # sifter table top
    for sx in (-1,1):
        B((sx*.78,.05,.4),(.13,.72,.8),'darkwood')
    B((-.25,0,.95),(1.05,.62,.07),'iron')                        # mesh sieve frame
    for i in range(4):
        B((-.62+i*.25,0,.99),(.05,.58,.03),'silver')
    S((-.25,0,1.05),(.34,.24,.12),'stonedark',0)                 # ash heap
    C((.62,.05,1.05),.24,.18,.42,'copper',8)                     # quench bucket
    C((.62,.05,1.27),.2,.2,.04,'dye',8)                          # water
    L((.45,-.35,.9),(.75,-.45,1.25),.022,.016,'darkwood',5)      # scoop handle
    lilypad(.62,-.35,.9,.6)
    basket(-.6,-.62,0,.75,'coal'); cushion(.45,-.7,.14,'ember',.25)

# ---- brewery: Puddle's Brewhouse ----
def brew_rain_barrel_dipper_stand():
    B((0,.1,.4),(1.6,.5,.8),'darkwood')                          # slim stand
    barrel(-.45,.02,.8,.95,'wood')                               # rain barrel on top
    C((-.45,.02,1.42),.2,.2,.04,'dye',8)                         # rainwater surface
    L((.35,.05,.85),(.35,.05,1.7),.032,.027,'darkwood',5)        # dipper post
    L((.35,.05,1.66),(.72,.05,1.5),.02,.016,'wood',4)
    C((.78,.05,1.38),.13,.1,.2,'copper',7)                       # dipper cup
    for i,x in enumerate((.15,.5)):                              # tasting mugs
        C((x,-.22,.92),.09,.075,.17,('amber','marsh')[i],7)
    lilypad(.68,-.2,.86,.62); reed(-.78,.22,.8,.75,-.06)

def brew_cork_sorting_tray_table():
    bench(2.0,'palewood','darkwood')
    for i,dx in enumerate((-.55,0,.55)):                         # sorting trays
        B((dx,-.05,.95),(.48,.6,.08),'darkwood')
        for j in range(3):                                       # corks
            C((dx-.13+j*.13,-.12+(j%2)*.18,1.06),.045,.055,.16,'palewood',6,(math.radians(90),0,.3*j))
    jar(.8,.3,.9,'amber',.8,'darkwood')                          # sample jar
    crock(-.8,.28,.9,.62,'marshdeep')
    cushion(-.3,-.72,.14,'marsh',.26); basket(.62,-.62,0,.75,'amber')

# ---- mill: The Mill House ----
def mill_flour_dust_bellows_stand():
    B((0,.08,.42),(1.35,.55,.84),'darkwood')                     # slim cabinet
    S((0,-.05,1.18),(.42,.2,.34),'amberdeep',0)                  # bellows bag
    B((0,-.28,1.18),(.7,.05,.5),'wood')                          # bellows boards
    B((0,.18,1.18),(.7,.05,.5),'darkwood')
    L((0,-.05,1.18),(0,-.05,1.62),.035,.025,'iron',5)            # nozzle up
    L((-.3,-.05,.95),(-.55,-.2,.62),.024,.018,'darkwood',5)      # handles
    L((.3,-.05,.95),(.55,-.2,.62),.024,.018,'darkwood',5)
    for i,x in enumerate((-.45,.45)):                            # flour sacks
        S((x,-.28,.2),(.24,.18,.2),'cream',0)
        ring((x,-.28,.38),.13,.02,'rope',maj=7)
    reed(.6,.22,.84,.7,.06)

def mill_lily_seed_winnow_fan():
    B((0,.1,.45),(1.25,.7,.9),'darkwood')                        # fan housing
    ring((0,-.28,1.15),.42,.045,'palewood',rot=(math.radians(90),0,0),maj=10)
    for i in range(5):                                           # fan blades
        a=i*math.tau/5
        B((.26*math.cos(a),-.3,1.15+.26*math.sin(a)),(.34,.03,.16),'reed',(0,-a,.5))
    S((0,-.32,1.15),(.09,.06,.09),'brass',0)                     # hub
    B((0,-.35,.32),(1.05,.45,.08),'wood')                        # seed tray
    for i,x in enumerate((-.32,0,.32)):
        S((x,-.35,.42),(.16,.13,.08),('amber','marsh','cream')[i],0)
    L((.55,.1,.9),(.55,.1,1.45),.026,.022,'darkwood',5)          # crank post
    L((.55,.1,1.45),(.72,-.1,1.3),.02,.016,'iron',4)
    lilypad(-.45,.3,.94,.6)

# ---- bellkeeper_cottage ----
def keeper_bell_rope_coil_stand():
    frame(1.95,1.9,'darkwood')
    for i,x in enumerate((-.55,.05,.62)):                        # rope coils on pegs
        C((x,.12,1.45-i*.18),.035,.035,.3,'brass',5,(math.radians(90),0,0))
        ring((x,-.05,1.32-i*.18),.24,.055,'rope',rot=(math.radians(90),0,0),maj=9)
        ring((x,-.05,1.32-i*.18),.15,.045,'palewood',rot=(math.radians(90),0,0),maj=8)
    B((0,.1,.5),(1.75,.5,.07),'wood')                            # shelf
    for i,x in enumerate((-.5,.1,.6)):                           # spare small bells
        C((x,.05,.72),.15,.08,.34,('brass','gold','copper')[i],8)
    cushion(-.55,-.68,.14,'marsh',.26); basket(.6,-.6,0,.8,'lily')

def keeper_chorling_perch_ladder():
    for sx in (-1,1):                                            # ladder rails
        L((sx*.62,.3,0),(sx*.62,.3,1.95),.04,.034,'darkwood',5)
        L((sx*.62,-.42,0),(sx*.62,.3,1.1),.028,.024,'wood',5)    # brace legs
    for i,z in enumerate((.45,.95,1.45,1.9)):                    # perch rungs
        L((-.68,.3,z),(.68,.3,z),.03,.03,'palewood',5)
        cushion(-.3+(i%2)*.6,.28,z+.1,('marsh','amber','petal','dye')[i],.24)
    lilypad(.45,-.15,1.02,.75)                                   # lily platform
    basket(-.5,-.55,0,.85,'amber')                               # feather basket
    lantern(.72,.25,1.62,.75,'glow','marshdeep')
    cushion(.1,-.72,.14,'marsh',.25)

PROPS = [
 ('inn_rain_gauge_stand', inn_rain_gauge_stand, 'Glass rain gauges over a quilt-green cabinet with kettle (inn)'),
 ('inn_lily_pad_coat_tree', inn_lily_pad_coat_tree, 'Lily-pad coat tree with guest rain cloaks and basket (inn)'),
 ('store_reed_basket_weaving_frame', store_reed_basket_weaving_frame, 'Reed basket weaving frame with woven rows and baskets (store)'),
 ('store_bramble_ribbon_spool_rack', store_bramble_ribbon_spool_rack, 'Ribbon spool rack with hanging ribbon tails (store)'),
 ('smithy_bell_clapper_display_rack', smithy_bell_clapper_display_rack, 'Finished bells with clappers over bell blanks (smithy)'),
 ('smithy_lily_ash_sifter', smithy_lily_ash_sifter, 'Ash sifter table with mesh sieve and quench bucket (smithy)'),
 ('brew_rain_barrel_dipper_stand', brew_rain_barrel_dipper_stand, 'Rain barrel dipper stand with tasting mugs (brewery)'),
 ('brew_cork_sorting_tray_table', brew_cork_sorting_tray_table, 'Cork sorting tray table with sample jar and crock (brewery)'),
 ('mill_flour_dust_bellows_stand', mill_flour_dust_bellows_stand, 'Flour-dust bellows stand with flour sacks (mill)'),
 ('mill_lily_seed_winnow_fan', mill_lily_seed_winnow_fan, 'Lily seed winnowing fan with seed tray and crank (mill)'),
 ('keeper_bell_rope_coil_stand', keeper_bell_rope_coil_stand, 'Bell rope coils on pegs over spare small bells (bellkeeper_cottage)'),
 ('keeper_chorling_perch_ladder', keeper_chorling_perch_ladder, 'Chorling perch ladder with cushions, lily platform and lantern (bellkeeper_cottage)'),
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
kit, mat = 'chimecross_interiors_b3', 'ChimecrossB3Vertex'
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
    dict(kit=kit, generator='tools/build_chimecross_interiors_b3.py',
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
    dict(kit=kit, generator='tools/build_chimecross_interiors_b3.py',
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
