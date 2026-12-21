"""Lebellia civic interiors batch 5: 2 NEW keeper-trade props per
capital civic room (lebellia_court Alderwick council clerk,
lebellia_exchangehall Cassia factor, lebellia_foundry Opal
glasswright, lebellia_conservatory Primrose seedkeeper,
lebellia_embassyhall Hazel interpreter, lebellia_freighthall
Cinnabar dispatcher), distinct from civic b2 (south side walls),
b3 (south entry flanks), thin-room north pair and code furniture;
placed on the north side-wall segments (x=+-5.15, z=-3.3, yaw
+-PI/2, scale 0.75; conservatory north corners x=+-4.95,
z=-3.95, yaw PI, scale 0.62, low silhouettes clearing garden
furniture) by scripts/lebellia_civic_b5_props.gd in the same
slice. Rat/owl capital civic identity per keeper; each room
distinct silhouette/palette/story. Lean by design (quality
ratchet): chunky silhouettes, low segment counts, target <650
tris/prop; packs to the tools/pack_kit_glbs.py format in-script
(quantized normals/COLOR_0, no UVs). Blank labels/maps/pages
only (no text/numerals), weather fixed per region, no player
weather bells.
Run: blender --background --factory-startup --python tools/build_lebellia_civic_interiors_b5.py -- [--sheet /abs/sheet.png]
Writes art/models/lebellia_civic_interiors_b5/ (+MANIFEST.json). Z up, -Y faces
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
random.seed(12261)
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




# ---- lebellia_court: Hall of the Crown, Alderwick council clerk ----
def court_petition_sorting_table():
    bench(1.9,'palewood','darkwood')
    B((0,.28,1.25),(1.7,.05,.62),'court')                       # petition board back
    for i,x in enumerate((-.6,-.2,.2,.6)):                       # sorted petition trays
        B((x,-.08,.94),(.34,.44,.07),'palewood')
        B((x,-.08,.99),(.28,.36,.035),'paper',(0,0,.08*(i-1.5)))
        S((x,.18,1.32+(i%2)*.18),(.05,.025,.05),'courtgold',0)   # ward seal discs
    jar(-.72,.3,.9,'court',.6,'courtgold'); book(.7,.28,.9,'court',.3,.22,-.15)
    cushion(-.45,-.42,.13,'court',.24)

def court_queue_token_rack():
    B((0,.12,.45),(1.4,.5,.9),'darkwood')                        # slim cabinet
    B((0,-.16,.62),(1.15,.04,.5),'court')                        # council front
    L((-.62,.28,.9),(-.62,.28,1.95),.03,.026,'darkwood',5)
    L((.62,.28,.9),(.62,.28,1.95),.03,.026,'darkwood',5)
    L((-.7,.28,1.98),(.7,.28,1.98),.028,.028,'wood',5)
    for i in range(6):                                           # blank queue tokens
        x=-.5+i*.2
        L((x,.28,1.95),(x,.24,1.68-(i%2)*.14),.012,.01,'rope',4)
        C((x,.22,1.58-(i%2)*.14),.075,.075,.035,('courtgold','cream','court')[i%3],8,(math.radians(90),0,0))
    scroll(-.35,-.2,.98,.7,'paper',0.1); jar(.5,-.25,.9,'courtgold',.6,'darkwood')

# ---- lebellia_exchangehall: Saffron Exchange, Cassia factor ----
def exchange_saffron_sample_vial_rack():
    B((0,.12,.45),(1.45,.5,.9),'darkwood')
    B((0,-.16,.62),(1.2,.04,.5),'exchange')
    for r,z in enumerate((1.05,1.42)):                           # sample vial shelves
        B((0,.05,z-.14),(1.3,.42,.06),'wood')
        for i,x in enumerate((-.48,-.16,.16,.48)):
            jar(x,.02,z,('saffron','amber','gold','ember')[(i+r)%4],.72,'exchangegold')
    L((-.66,.3,.9),(-.66,.3,1.85),.03,.026,'darkwood',5)
    L((.66,.3,.9),(.66,.3,1.85),.03,.026,'darkwood',5)
    B((0,.3,1.88),(1.42,.07,.1),'exchange')                      # saffron lintel
    basket(-.5,-.35,0,.65,'saffron'); cushion(.52,-.4,.13,'exchange',.24)

def exchange_safe_road_map_table():
    bench(1.9,'palewood','darkwood')
    B((-.15,-.02,.93),(1.25,.62,.05),'cream',(0,0,.06))          # blank road map
    for i in range(5):                                           # route pins (no text)
        x=-.62+i*.26
        S((x,-.18+(i%2)*.3,1.0),(.045,.045,.045),('saffron','exchange','gold')[i%3],0)
        L((x,-.18+(i%2)*.3,.96),(x,-.18+(i%2)*.3,1.0),.012,.012,'iron',4)
    L((-.62,-.18,.97),(.42,.12,.97),.014,.014,'saffron',4)       # route cord
    jar(.68,.25,.9,'saffron',.65,'exchangegold')
    scroll(.62,-.3,.96,.55,'paper',.4); cushion(-.5,-.42,.13,'saffron',.24)

# ---- lebellia_foundry: Glassbell Foundry, Opal glasswright ----
def foundry_bell_tuning_water_basin():
    B((0,.05,.4),(1.5,.7,.8),'stonedark')                         # stone basin stand
    B((0,-.33,.55),(1.25,.05,.42),'foundry')                     # teal front
    C((0,0,.88),.52,.42,.18,'copper',9)                          # tuning basin
    C((0,0,.97),.46,.46,.04,'glass',9)                           # still water disc
    for i,x in enumerate((-.28,0,.28)):                          # bells resting in water
        C((x,-.05+(i%2)*.12,1.08),.13,.05,.2,('foundrygold','glass','gold')[i],8)
        S((x,-.05+(i%2)*.12,1.22),(.04,)*3,'darkwood',0)
    L((-.68,.3,.8),(-.68,.3,1.8),.03,.026,'darkwood',5)
    L((.68,.3,.8),(.68,.3,1.8),.03,.026,'darkwood',5)
    L((-.75,.3,1.83),(.75,.3,1.83),.028,.028,'wood',5)
    lantern(0,.3,1.58,.7,'foundrygold','foundry')
    cushion(.55,-.42,.13,'foundry',.24)

def foundry_glass_cane_bundle_rack():
    B((0,.15,.35),(1.35,.45,.7),'darkwood')                       # cane bin
    B((0,-.1,.5),(1.1,.04,.4),'foundry')
    for i in range(7):                                           # coloured glass canes
        x=-.54+i*.18
        L((x,.12,.62),(x-.06+(i%3)*.05,.18,1.72+(i%3)*.14),.032,.026,
          ('glass','foundry','foundrygold','mist','glassdeep','amber','frost')[i],6)
    ring((0,.16,1.15),.62,.025,'rope',rot=(0,0,0),maj=10)        # bundle tie
    jar(-.55,-.32,.02,'glass',.75,'foundrygold')
    basket(.55,-.35,0,.65,'glass'); cushion(.1,-.42,.13,'foundrygold',.22)

# ---- lebellia_conservatory: Petalglass Conservatory, Primrose ----
# Low silhouettes (<=1.85m authored, scale 0.62 in room).
def conservatory_unfamiliar_seed_cradle():
    B((0,.05,.38),(1.6,.7,.76),'darkwood')                        # cradle base
    B((0,-.33,.52),(1.35,.05,.4),'conservatory')                  # leaf-green front
    for sx in (-1,1):                                            # cradle rockers
        L((sx*.7,-.42,.08),(sx*.7,.42,.08),.035,.035,'wood',5)
    for i,x in enumerate((-.5,0,.5)):                            # unfamiliar seed pots
        C((x,0,.86),.17,.13,.22,'amberdeep',7)
        reed(x,0,.95,.55,.06*(i-1)) if i!=1 else lilypad(x,0,1.0,.5)
        S((x+.12,-.14,.98),(.06,.05,.06),('petal','gold','leaf')[i],0)
    L((-.75,.3,.76),(-.75,.3,1.55),.028,.024,'darkwood',5)
    L((.75,.3,.76),(.75,.3,1.55),.028,.024,'darkwood',5)
    L((-.82,.3,1.58),(.82,.3,1.58),.026,.026,'wood',5)
    cushion(-.5,-.42,.13,'conservatory',.23)

def conservatory_petalglass_cloche_stand():
    B((0,.1,.42),(1.5,.55,.84),'darkwood')
    B((0,-.2,.6),(1.25,.04,.48),'conservatory')
    for i,x in enumerate((-.48,0,.48)):                          # petalglass cloches
        C((x,.02,.9),.19,.16,.07,'soil',8)                        # soil saucer
        S((x,.02,1.12+i*.04),(.17,.15,.22),('petal','conservatorygold','mist')[i],0)
        S((x,.02,1.02),(.07,.06,.1),'leaf',0)                     # seedling inside
        S((x,.02,1.38+i*.04),(.04,)*3,'gold',0)                   # cloche knob
    jar(-.62,-.3,.84,'conservatorygold',.6,'darkwood')
    basket(.58,-.35,0,.6,'petal'); cushion(.1,-.42,.13,'petal',.22)

# ---- lebellia_embassyhall: House of Many Banners, Hazel ----
def embassy_greeting_chime_rack():
    frame(1.7,1.95,'darkwood')
    for i in range(6):                                           # greeting chimes
        x=-.62+i*.25
        L((x,.26,1.92),(x,.22,1.62-(i%3)*.12),.011,.009,'rope',4)
        C((x,.2,1.48-(i%3)*.12),.055,.04,.24,
          ('bannerblue','embassy','leaf','amber','petal','embassygold')[i],6)
        S((x,.2,1.32-(i%3)*.12),(.04,)*3,'gold',0)
    B((0,.05,.55),(1.55,.5,.07),'wood')                          # lower shelf
    book(-.42,0,.58,'embassy'); scroll(.38,.05,.66,.72,'paper',-.1)
    feather(-.66,-.25,.58,.48,'embassygold',.05)
    cushion(0,-.42,.13,'embassy',.25)

def embassy_guest_gift_shelf():
    B((0,.15,.5),(1.35,.45,1.0),'darkwood')                       # gift shelf body
    B((0,-.1,.62),(1.1,.04,.55),'embassy')
    for r,z in enumerate((.82,1.28,1.68)):                        # guest gifts by custom
        B((0,-.08,z-.18),(1.28,.05,.06),'wood')
        for i,x in enumerate((-.45,-.15,.15,.45)):
            c=('bannerblue','petal','leaf','amber','embassygold','saffron','glass','shell')[(i+r*3)%8]
            if (i+r)%2:
                jar(x,-.05,z-.14,c,.62,'gold')
            else:
                B((x,-.05,z-.02),(.2,.18,.26),c,(0,0,.1*((i+r)%3-1)))
                B((x,-.05,z+.12),(.22,.2,.04),'cream')
    L((-.62,.3,1.0),(-.62,.3,1.95),.03,.026,'darkwood',5)
    L((.62,.3,1.0),(.62,.3,1.95),.03,.026,'darkwood',5)
    B((0,.3,1.98),(1.35,.07,.1),'embassy')
    cushion(.45,-.4,.13,'embassygold',.24)

# ---- lebellia_freighthall: Golden Freight Hall, Cinnabar ----
def freight_route_rope_coil_rack():
    B((0,.12,.45),(1.45,.5,.9),'darkwood')
    B((0,-.16,.62),(1.2,.04,.5),'freight')
    for i,x in enumerate((-.48,0,.48)):                          # route rope coils
        ring((x,.18,1.35),.21,.055,('rope','freightgold','palewood')[i],
             rot=(math.radians(90),0,0),maj=9)
        L((x,.28,.9),(x,.28,1.35),.028,.024,'darkwood',5)         # coil peg post
        S((x,-.22,1.0),(.07,.05,.07),('freightgold','gold','cream')[i],0)  # route tag
    L((-.7,.28,.9),(-.7,.28,1.8),.03,.026,'darkwood',5)
    L((.7,.28,.9),(.7,.28,1.8),.03,.026,'darkwood',5)
    L((-.77,.28,1.83),(.77,.28,1.83),.028,.028,'wood',5)
    barrel(-.55,-.35,0,.7,'wood'); cushion(.55,-.42,.13,'freight',.24)

def freight_maker_mark_stencil_cabinet():
    B((0,.1,.5),(1.4,.55,1.0),'darkwood')                         # stencil cabinet
    B((0,-.2,.66),(1.15,.04,.6),'freight')
    for i,x in enumerate((-.45,-.15,.15,.45)):                    # blank maker-mark stencils
        B((x,-.24,.66),(.22,.03,.5),('cream','freightgold','palewood','paper')[i],(0,0,.06*(i-1.5)))
        S((x,-.27,.78+(i%2)*.14),(.055,.02,.055),('freight','gold','amberdeep','darkwood')[i],0)
    for i,x in enumerate((-.4,0,.4)):                             # stencil blanks on top
        B((x,.05,1.06),(.3,.36,.04),'palewood',(0,0,.15*(i-1)))
    jar(-.58,-.3,1.0,'freightgold',.6,'darkwood')                 # marking pigment
    book(.58,.2,1.0,'freight',.3,.22,.18)
    basket(-.5,-.38,0,.65,'freightgold'); cushion(.52,-.42,.13,'freightgold',.24)

PROPS = [
 ('court_petition_sorting_table', court_petition_sorting_table, 'Petition sorting trays under ward seal discs (lebellia_court)'),
 ('court_queue_token_rack', court_queue_token_rack, 'Blank queue tokens hanging for waiting citizens (lebellia_court)'),
 ('exchange_saffron_sample_vial_rack', exchange_saffron_sample_vial_rack, 'Saffron sample vials on graded shelves (lebellia_exchangehall)'),
 ('exchange_safe_road_map_table', exchange_safe_road_map_table, 'Blank safe-road map with route pins and cord (lebellia_exchangehall)'),
 ('foundry_bell_tuning_water_basin', foundry_bell_tuning_water_basin, 'Bells resting in a tuning water basin (lebellia_foundry)'),
 ('foundry_glass_cane_bundle_rack', foundry_glass_cane_bundle_rack, 'Bundle of coloured glass canes in a bin (lebellia_foundry)'),
 ('conservatory_unfamiliar_seed_cradle', conservatory_unfamiliar_seed_cradle, 'Low cradle of unfamiliar seed pots (lebellia_conservatory)'),
 ('conservatory_petalglass_cloche_stand', conservatory_petalglass_cloche_stand, 'Low stand of petalglass cloches over seedlings (lebellia_conservatory)'),
 ('embassy_greeting_chime_rack', embassy_greeting_chime_rack, 'Greeting chimes in visiting-community colours (lebellia_embassyhall)'),
 ('embassy_guest_gift_shelf', embassy_guest_gift_shelf, 'Shelf of guest gifts kept by custom (lebellia_embassyhall)'),
 ('freight_route_rope_coil_rack', freight_route_rope_coil_rack, 'Route rope coils with blank route tags (lebellia_freighthall)'),
 ('freight_maker_mark_stencil_cabinet', freight_maker_mark_stencil_cabinet, 'Maker-mark stencil cabinet with pigment jar (lebellia_freighthall)'),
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
kit, mat = 'lebellia_civic_interiors_b5', 'LebelliaCivicB5Vertex'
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
    dict(kit=kit, generator='tools/build_lebellia_civic_interiors_b5.py',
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
    dict(kit=kit, generator='tools/build_lebellia_civic_interiors_b5.py',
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
