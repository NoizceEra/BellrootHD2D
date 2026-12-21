"""Lodge interiors batch 3: 2 NEW keeper-trade props per lodge
(lodge_marsh Reedmarsh/Sedgewick reedkeeper, lodge_amber Amber/
Aster vane tender, lodge_glass Glasswater/Nacre glass brewer,
lodge_ember Emberdeep/Cinderwick kiln keeper, lodge_star
Starfall/Vesper star cartographer, lodge_root Last Lantern/
Morrow last lamplighter), distinct from lodge_interiors (side
walls), lodge_interiors_b2 (south wall) and thin-room batch5
(side walls z2.85); placed on the north-wall flanks
(x=+-3.6, z=-3.8) by scripts/lodge_b3_interior_props.gd in the
same slice. Each lodge distinct silhouette/palette/story. Lean
by design (quality ratchet): chunky silhouettes, low segment
counts, target <650 tris/prop; packs to the
tools/pack_kit_glbs.py format in-script (quantized normals/
COLOR_0, no UVs). Blank labels/maps/charts/pages only (no text/
numerals), weather fixed per region, no player weather bells.
Run: blender --background --factory-startup --python tools/build_lodge_interiors_b3.py -- [--sheet /abs/sheet.png]
Writes art/models/lodge_interiors_b3/ (+MANIFEST.json). Z up, -Y faces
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
random.seed(12251)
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



# ---- lodge_marsh: Reedmarsh, Sedgewick reedkeeper ----
def marsh_reed_seed_sorting_stand():
    B((0,.1,.42),(1.5,.55,.84),'darkwood')                       # slim cabinet
    B((0,-.2,.6),(1.25,.04,.48),'marshdeep')                     # reed-green front
    for i,x in enumerate((-.48,0,.48)):                          # seed sorting trays
        B((x,-.05,.9),(.42,.5,.07),'palewood')
        S((x,-.05,.97),(.15,.16,.06),('amber','marsh','cream')[i],0)
    for i in range(5):                                           # graded reed stems
        x=-.6+i*.3
        L((x,.32,.84),(x-.05,.32,1.62+i*.06),.018,.012,'reed',5)
        C((x-.05,.32,1.72+i*.06),.04,.026,.18,'feather',6)       # cattail heads
    L((-.72,.32,.84),(.72,.32,1.0),.022,.022,'rope',4)           # tying cord
    lilypad(.58,-.28,.88,.55); jar(-.58,-.3,.84,'marsh',.7,'darkwood')

def marsh_lily_root_press():
    B((0,.05,.4),(1.35,.7,.8),'darkwood')                        # press base
    for sx in (-1,1):
        L((sx*.58,.25,.8),(sx*.58,.25,1.8),.04,.034,'wood',5)    # press posts
    L((-.66,.25,1.84),(.66,.25,1.84),.036,.036,'darkwood',5)
    press_screw(0,.25,.95,1.78,'brass')                          # screw + handles
    B((0,.1,.88),(.85,.6,.09),'palewood')                        # pressing plate
    for i,x in enumerate((-.28,0,.28)):                          # lily roots pressed
        S((x,-.05,.82),(.13,.12,.07),('cream','lily','marsh')[i],0)
    basket(-.55,-.32,0,.7,'lily'); cushion(.55,-.38,.13,'marsh',.24)

# ---- lodge_amber: Amber, Aster vane tender ----
def amber_chime_tuning_fork_stand():
    B((0,.12,.45),(1.4,.5,.9),'darkwood')                        # slim cabinet
    B((0,-.16,.62),(1.15,.04,.5),'amberdeep')                    # amber front
    for i,x in enumerate((-.5,-.17,.17,.5)):                     # tuning forks
        L((x,.05,.92),(x,.05,1.18),.02,.016,'brass',5)
        L((x-.07,.05,1.18),(x-.07,.05,1.52+i*.07),.016,.012,'gold',4)
        L((x+.07,.05,1.18),(x+.07,.05,1.52+i*.07),.016,.012,'gold',4)
        C((x,.05,.95),.09,.09,.06,'darkwood',7)                  # resonator cup
    L((-.65,.3,.9),(-.65,.3,1.95),.03,.026,'darkwood',5)
    L((.65,.3,.9),(.65,.3,1.95),.03,.026,'darkwood',5)
    L((-.72,.3,1.98),(.72,.3,1.98),.028,.028,'wood',5)
    ring((0,.3,1.72),.16,.025,'amber',rot=(0,0,0),maj=8)        # amber ring charm
    jar(-.52,-.3,.9,'amber',.65,'darkwood'); cushion(.52,-.38,.13,'amber',.24)

def amber_gust_chart_rack():
    frame(1.7,1.95,'darkwood')
    B((0,.24,1.32),(1.45,.04,1.05),'paper')                      # blank gust chart
    for i in range(4):                                           # wind ribbons pinned
        x=-.54+i*.36
        B((x,.18,1.55-(i%2)*.28),(.1,.03,.55),('amber','ember','gold','amberdeep')[i],(0,0,.18*(i-1.5)))
        S((x,.15,1.86-(i%2)*.28),(.04,)*3,'brass',0)             # pin
    B((0,.05,.55),(1.55,.5,.07),'wood')                          # lower shelf
    scroll(-.35,.0,.66,.75,'paper',0.0); scroll(.35,.08,.66,.7,'cream',0.15)
    feather(-.62,-.25,.6,.5,'amber',.06); feather(.62,-.25,.6,.45,'gold2',-.05)
    cushion(0,-.42,.13,'amberdeep',.25)

# ---- lodge_glass: Glasswater, Nacre glass brewer ----
def glass_bubble_annealing_stand():
    B((0,.08,.42),(1.5,.55,.84),'darkwood')                      # slim cabinet
    B((0,-.22,.6),(1.25,.04,.48),'glassdeep')                    # glass-blue front
    for i,x in enumerate((-.48,0,.48)):                          # annealing bubbles
        C((x,.05,.9),.16,.13,.07,'copper',8)                     # warming cup
        S((x,.05,1.18+i*.05),(.17,.15,.2),('glass','mist','frost')[i],0)
        ring((x,.05,1.42+i*.05),.1,.018,'brass',maj=7)
    L((-.72,.3,.84),(-.72,.3,1.85),.03,.026,'darkwood',5)
    L((.72,.3,.84),(.72,.3,1.85),.03,.026,'darkwood',5)
    L((-.79,.3,1.88),(.79,.3,1.88),.028,.028,'wood',5)
    lantern(0,.3,1.62,.7,'glass','glassdeep')                    # cool glass lantern
    jar(-.58,-.3,.84,'glass',.65,'brass'); cushion(.58,-.38,.13,'mist',.24)

def glass_shore_sand_sifter_table():
    bench(1.9,'palewood','darkwood')
    B((-.28,-.02,.95),(1.0,.6,.07),'darkwood')                   # sieve frame
    for i in range(4):
        B((-.64+i*.24,-.02,.99),(.05,.54,.03),'silver')          # mesh bars
    S((-.28,-.02,1.05),(.32,.22,.11),'shell',0)                  # shore sand heap
    for i,x in enumerate((.48,.72)):                             # graded sand jars
        jar(x,-.05,.9,('shell','glass')[i],.8,'brass')
    S((.6,.3,.95),(.16,.12,.08),'shelldeep',0)                   # shell scoop pile
    L((.35,-.32,.9),(.62,-.4,1.18),.02,.015,'darkwood',5)        # scoop handle
    cushion(-.4,-.42,.13,'glass',.25); basket(.55,-.35,0,.65,'shell')

# ---- lodge_ember: Emberdeep, Cinderwick kiln keeper ----
def ember_firing_cone_shelf():
    B((0,.15,.5),(1.35,.45,1.0),'stonedark')                     # stone shelf body
    for r,z in enumerate((.78,1.24,1.68)):
        B((0,-.12,z-.16),(1.28,.05,.06),'wood')                  # shelf rail
        for i,x in enumerate((-.45,-.15,.15,.45)):               # firing cones
            C((x,-.05,z),.085,.012,.3,('ember','amber','emberdeep','gold')[(i+r)%4],6,(.12*(i%2),0,.1*((i+r)%3-1)))
    L((-.62,.3,1.0),(-.62,.3,1.98),.032,.027,'darkwood',5)
    L((.62,.3,1.0),(.62,.3,1.98),.032,.027,'darkwood',5)
    B((0,.3,2.0),(1.35,.07,.1),'emberdeep')                      # kiln-red lintel
    jar(-.45,-.32,.02,'ember',.75,'darkwood'); cushion(.45,-.4,.13,'emberdeep',.24)

def ember_ember_bank_trough():
    B((0,.02,.38),(1.6,.75,.76),'stonedark')                     # stone trough
    B((0,-.36,.55),(1.35,.05,.42),'coal')                        # dark front face
    S((0,0,.82),(.62,.28,.16),'coal',0)                          # banked embers bed
    for i,x in enumerate((-.45,-.15,.18,.48)):                   # glowing ember lumps
        S((x,-.05+(i%2)*.14,.92),(.13,.11,.1),('ember','gold','emberdeep','ember')[i],0)
    L((-.7,.3,.76),(-.7,.3,1.7),.032,.027,'iron',5)              # poker posts
    L((.7,.3,.76),(.7,.3,1.7),.032,.027,'iron',5)
    L((-.5,.3,1.55),(.35,.18,.95),.02,.014,'iron',4)             # resting poker
    L((.55,.3,1.6),(-.2,.15,1.0),.02,.014,'darkwood',4)          # rake handle
    basket(-.6,-.38,0,.65,'coal'); cushion(.6,-.42,.13,'ember',.24)

# ---- lodge_star: Starfall, Vesper star cartographer ----
def star_astrolabe_calibration_stand():
    B((0,.1,.42),(1.45,.55,.84),'darkwood')                      # slim cabinet
    B((0,-.2,.6),(1.2,.04,.48),'stardeep')                       # night-violet front
    ring((0,.05,1.42),.42,.04,'brass',rot=(math.radians(90),0,0),maj=11)  # astrolabe ring
    ring((0,.02,1.42),.3,.028,'gold',rot=(math.radians(90),0,.5),maj=10)
    L((-.4,.05,1.42),(.4,.05,1.42),.02,.02,'brass',4)            # alidade bar
    L((0,.05,1.02),(0,.05,1.82),.018,.018,'brass',4)
    S((0,.0,1.42),(.07,.05,.07),'star',0)                        # centre star
    L((0,.12,.84),(0,.08,1.05),.04,.03,'darkwood',5)             # stand neck
    for i,x in enumerate((-.55,.55)):                            # calibration stars
        S((x,-.15,.98),(.09,.07,.09),('star','moon')[i],0)
        C((x,-.15,.9),.1,.08,.06,'brass',7)
    book(-.5,-.3,.84,'stardeep'); cushion(.52,-.4,.13,'star',.24)

def star_night_chart_rolling_rack():
    frame(1.7,1.95,'darkwood')
    B((0,.24,1.35),(1.45,.04,1.0),'night')                       # blank night chart
    for i in range(7):                                           # painted stars (no text)
        S((-.6+i*.2,.19,1.15+(i%3)*.32),(.045,.02,.045),('moon','star','gold2')[i%3],0)
    C((.48,.19,1.72),.13,.13,.03,'moon',9,(math.radians(90),0,0))  # moon disc
    B((0,.05,.55),(1.55,.5,.07),'wood')                          # lower shelf
    scroll(-.38,0,.66,.8,'night',0.0); scroll(.34,.08,.66,.72,'paper',-0.12)
    lantern(-.66,-.2,.95,.7,'star','stardeep')                   # violet lantern
    feather(.62,-.25,.6,.48,'star',-.05)
    cushion(0,-.42,.13,'stardeep',.25)

# ---- lodge_root: Last Lantern, Morrow last lamplighter ----
def root_lamp_oil_filling_stand():
    B((0,.08,.42),(1.5,.55,.84),'darkwood')                      # slim cabinet
    B((0,-.22,.6),(1.25,.04,.48),'rootdeep')                     # root-violet front
    barrel(-.45,.05,.84,.85,'wood')                              # lamp-oil barrel
    L((-.2,.05,1.5),(.25,.0,1.32),.024,.018,'copper',5)          # filling spout arm
    lantern(.48,-.05,1.12,.95,'glow','rootdeep')                 # lantern being filled
    for i,x in enumerate((-.05,.18)):                            # oil flasks
        jar(x,-.28,.84,('amber','gold')[i],.65,'darkwood')
    L((-.72,.3,.84),(-.72,.3,1.9),.03,.026,'darkwood',5)
    L((.72,.3,.84),(.72,.3,1.9),.03,.026,'darkwood',5)
    L((-.79,.3,1.93),(.79,.3,1.93),.028,.028,'wood',5)
    ring((0,.3,1.7),.13,.022,'brass',maj=8)                      # hanging spare ring
    cushion(.58,-.42,.13,'root',.24)

def root_wick_trimming_bench():
    bench(1.9,'wood','darkwood')
    for i,x in enumerate((-.6,-.2,.2,.6)):                       # lanterns awaiting trim
        lantern(x,-.08,1.12,.8,('glow','amber','glow','gold2')[i],'rootdeep' if i%2 else 'darkwood')
    L((-.35,-.38,.92),(-.1,-.44,1.05),.016,.012,'silver',4)      # trimming shears
    L((-.35,-.44,.92),(-.1,-.38,1.05),.016,.012,'silver',4)
    for i,x in enumerate((.38,.58)):                             # spare wick coils
        ring((x,-.36,.94),.09,.03,'cream',maj=7)
    book(-.72,.28,.9,'rootdeep',.3,.22,.2)                       # blank lamp ledger
    cushion(-.45,-.42,.13,'rootdeep',.25); basket(.58,-.35,0,.65,'amber')

PROPS = [
 ('marsh_reed_seed_sorting_stand', marsh_reed_seed_sorting_stand, 'Reed seed sorting trays under graded cattail stems (lodge_marsh)'),
 ('marsh_lily_root_press', marsh_lily_root_press, 'Screw press for lily roots with basket (lodge_marsh)'),
 ('amber_chime_tuning_fork_stand', amber_chime_tuning_fork_stand, 'Brass tuning forks over resonator cups, amber ring (lodge_amber)'),
 ('amber_gust_chart_rack', amber_gust_chart_rack, 'Blank gust chart with pinned wind ribbons and scrolls (lodge_amber)'),
 ('glass_bubble_annealing_stand', glass_bubble_annealing_stand, 'Glass bubbles annealing in warming cups, cool lantern (lodge_glass)'),
 ('glass_shore_sand_sifter_table', glass_shore_sand_sifter_table, 'Shore sand sifter table with graded sand jars (lodge_glass)'),
 ('ember_firing_cone_shelf', ember_firing_cone_shelf, 'Stone shelf of kiln firing cones under red lintel (lodge_ember)'),
 ('ember_ember_bank_trough', ember_ember_bank_trough, 'Stone trough of banked glowing embers with poker and rake (lodge_ember)'),
 ('star_astrolabe_calibration_stand', star_astrolabe_calibration_stand, 'Brass astrolabe rings over night-violet cabinet (lodge_star)'),
 ('star_night_chart_rolling_rack', star_night_chart_rolling_rack, 'Blank night chart with painted stars, moon and scrolls (lodge_star)'),
 ('root_lamp_oil_filling_stand', root_lamp_oil_filling_stand, 'Lamp-oil barrel filling a lantern, oil flasks (lodge_root)'),
 ('root_wick_trimming_bench', root_wick_trimming_bench, 'Wick trimming bench with lanterns, shears and wick coils (lodge_root)'),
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
kit, mat = 'lodge_interiors_b3', 'LodgeB3Vertex'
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
    dict(kit=kit, generator='tools/build_lodge_interiors_b3.py',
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
    dict(kit=kit, generator='tools/build_lodge_interiors_b3.py',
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
