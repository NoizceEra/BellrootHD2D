"""Lebellia civic interiors batch 6: 6 NEW keeper-trade props each in the two capital
civic rooms with no bespoke kit yet (lebellia_observatory
Surveyor Vesper, lebellia_posthouse Postkeeper Lint),
distinct from the thin-room pair and code furniture;
placed on the north/mid side-wall segments (x=+-5.15,
z=-3.3/-0.6 observatory, z=-2.95/-0.6 posthouse clearing
the pigeonholes, yaw +-PI/2, scale 0.75) and south entry
flanks (x=+-3.0, z=3.7, yaw 0, scale 0.85) by
scripts/lebellia_civic_b6_props.gd in the same slice. Rat/owl capital civic identity per keeper; each room
distinct silhouette/palette/story. Lean by design (quality
ratchet): chunky silhouettes, low segment counts, target <650
tris/prop; packs to the tools/pack_kit_glbs.py format in-script
(quantized normals/COLOR_0, no UVs). Blank labels/maps/pages
only (no text/numerals), weather fixed per region, no player
weather bells.
Run: blender --background --factory-startup --python tools/build_lebellia_civic_interiors_b6.py -- [--sheet /abs/sheet.png]
Writes art/models/lebellia_civic_interiors_b6/ (+MANIFEST.json). Z up, -Y faces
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
random.seed(12262)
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
           posthousepale='f0c999', sealred='b84a3a', slate='33415e')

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




# ---- lebellia_observatory: Surveyor Vesper ----
def observatory_charter_route_cord_board():
    B((0,.1,.42),(1.5,.55,.84),'darkwood')                        # board cabinet
    B((0,-.2,.6),(1.25,.04,.5),'observatory')
    B((0,.3,1.45),(1.6,.06,1.05),'observatory')                   # charter board
    B((0,.26,1.45),(1.42,.03,.88),'cream')                        # blank route chart
    pts=[(-.58,1.18),(-.3,1.52),(.02,1.3),(.3,1.66),(.58,1.4)]
    for i in range(len(pts)-1):                                   # route cord (no text)
        L((pts[i][0],.22,pts[i][1]),(pts[i+1][0],.22,pts[i+1][1]),.014,.014,'sealred',4)
    for i,(x,z) in enumerate(pts):                                # charter pins
        S((x,.2,z),(.05,.04,.05),('gold','observatorypale','observatory')[i%3],0)
    scroll(-.45,-.18,.9,.62,'paper',.12); jar(.52,-.2,.84,'observatory',.6,'gold')
    cushion(.1,-.42,.13,'observatory',.24)

def observatory_lens_cleaning_bench():
    bench(1.9,'palewood','darkwood')
    B((0,.3,1.02),(1.6,.05,.28),'observatory')                    # lens rest rail
    for i,x in enumerate((-.52,0,.52)):                           # cleaned lens discs
        ring((x,.24,1.28),.17,.028,'brass',rot=(math.radians(90),0,0),maj=9)
        C((x,.24,1.28),.155,.155,.03,('lens','glass','observatorypale')[i],9,(math.radians(90),0,0))
    B((-.45,-.18,.94),(.55,.4,.045),'observatorypale',(0,0,.18))  # polishing cloth
    B((-.45,-.3,.78),(.5,.04,.3),'cream',(0,0,.18))               # cloth drape
    L((.28,-.25,.98),(.72,-.05,1.12),.05,.035,'brass',6)          # hand telescope
    C((.74,-.04,1.13),.055,.055,.04,'lens',7,(0,math.radians(72),0))
    jar(.68,.28,.9,'observatorypale',.55,'brass')
    cushion(-.5,-.42,.13,'observatorypale',.23)

def observatory_survey_chain_reel_rack():
    B((0,.12,.45),(1.45,.5,.9),'darkwood')
    B((0,-.16,.62),(1.2,.04,.5),'observatory')
    for i,x in enumerate((-.38,.38)):                             # chain reels
        ring((x,.12,1.32),.3,.05,'wood',rot=(math.radians(90),0,0),maj=10)
        ring((x,.12,1.32),.21,.045,'iron',rot=(math.radians(90),0,0),maj=9)
        C((x,.12,1.32),.07,.07,.16,'brass',7,(math.radians(90),0,0))
        L((x,.28,.9),(x,.28,1.32),.03,.026,'darkwood',5)
    for i in range(5):                                            # sagging survey chain
        x=-.38+i*.19
        S((x,.02,1.02-abs(i-2)*-.07),(.045,.04,.045),'silver',0)
    for i,x in enumerate((-.62,-.5,.55)):                         # survey stakes
        L((x,-.3,.05),(x+.06*(i-1),-.22,1.05),.026,.014,'palewood',5)
        B((x+.07*(i-1),-.22,1.08),(.16,.03,.1),('observatory','gold','observatorypale')[i],(0,0,.2))
    cushion(.15,-.42,.13,'observatory',.23)

def observatory_star_fixing_slate_stand():
    frame(1.6,1.9,'darkwood')
    B((0,.24,1.32),(.95,.05,1.0),'slate',(math.radians(-8),0,0))  # star-fixing slate
    B((0,.2,1.32),(1.05,.03,1.1),'observatory',(math.radians(-8),0,0))
    pts=[(-.32,1.62),(-.1,1.42),(.18,1.58),(.34,1.3),(.02,1.12),(-.28,1.18)]
    for i in range(len(pts)-1):
        L((pts[i][0],.16,pts[i][1]),(pts[i+1][0],.16,pts[i+1][1]),.01,.01,'observatorypale',4)
    for i,(x,z) in enumerate(pts):                                # fixed star pins
        S((x,.15,z),(.045,.035,.045),('star','gold','moon')[i%3],0)
    B((0,.05,.62),(1.3,.42,.07),'wood')                           # slate ledge
    book(-.38,0,.65,'observatory',.34,.25,.1)
    jar(.42,.02,.65,'night',.6,'gold')                            # chalk jar
    cushion(0,-.42,.13,'slate',.24)

def observatory_rumor_checking_ledger_desk():
    bench(2.0,'palewood','darkwood')
    B((0,-.375,.46),(1.7,.04,.6),'observatory')                    # desk front
    book(-.42,-.05,.9,'observatory',.62,.46,-.08)                 # rumor ledger
    B((-.42,-.05,1.0),(.5,.36,.03),'cream',(0,0,-.08))            # blank checked page
    for i,(x,y) in enumerate(((.42,.18),(.5,-.14))):              # chart rolls
        scroll(x,y,.98,.72,'paper',.25*(i*2-1))
    ring((.05,-.32,1.0),.13,.022,'brass',rot=(math.radians(90),0,0),maj=9)  # magnifier
    C((.05,-.32,1.0),.115,.115,.02,'lens',9,(math.radians(90),0,0))
    L((.05,-.3,.88),(.16,-.28,.72),.02,.016,'darkwood',5)
    jar(-.82,.26,.9,'ink',.55,'gold'); feather(.82,.24,.9,.42,'observatorypale',-.05)
    cushion(-.45,-.44,.13,'observatory',.24); cushion(.5,-.44,.13,'observatorypale',.22)

def observatory_lower_survey_marker_crate():
    B((0,.05,.42),(1.7,.75,.84),'wood')                           # marker crate
    for z in (.18,.46,.74):
        B((0,-.34,z),(1.74,.04,.12),'darkwood')                   # crate slats
    B((0,-.35,.46),(.5,.03,.3),'observatory')                     # blank crate plate
    for i,x in enumerate((-.58,-.2,.2,.58)):                      # route markers
        L((x,.08,.8),(x+.05*(i%2*2-1),.02,1.55+(i%3)*.12),.028,.016,'palewood',5)
        B((x+.14*(i%2*2-1),.02,1.5+(i%3)*.12),(.26,.03,.16),
          ('observatory','gold','observatorypale','sealred')[i],(0,0,.15*(i-1.5)))
    for i,x in enumerate((-.4,.05,.45)):                          # stone survey markers
        C((x,-.18,.92),.13,.09,.2,('stone','observatorypale','stonedark')[i],7)
    basket(-.68,-.38,0,.6,'observatorypale'); cushion(.62,-.42,.13,'observatory',.23)

# ---- lebellia_posthouse: Postkeeper Lint ----
def posthouse_uncharted_letter_blank_shelf():
    B((0,.15,.55),(1.4,.45,1.1),'darkwood')                       # blank-letter shelf
    B((0,-.1,.68),(1.15,.04,.6),'posthouse')
    for r,z in enumerate((.98,1.34,1.68)):                        # uncharted pigeonholes
        B((0,-.06,z-.2),(1.32,.05,.06),'wood')
        for i,x in enumerate((-.48,-.16,.16,.48)):
            B((x,-.08,z),(.24,.04,.3),('cream','paper','posthousepale')[((i+r)%3)],
              (0,0,.07*((i+r)%3-1)))                              # blank envelopes
            S((x,-.11,z+.08),(.04,.02,.04),('sealred','posthouse','gold')[(i+r)%3],0)
    L((-.66,.3,1.1),(-.66,.3,1.92),.03,.026,'darkwood',5)
    L((.66,.3,1.1),(.66,.3,1.92),.03,.026,'darkwood',5)
    B((0,.3,1.95),(1.42,.07,.1),'posthouse')                      # shelf lintel
    cushion(.45,-.4,.13,'posthouse',.24)

def posthouse_wax_seal_warming_stand():
    B((0,.08,.42),(1.45,.6,.84),'darkwood')
    B((0,-.24,.58),(1.2,.04,.48),'posthouse')
    C((-.35,.02,.92),.3,.22,.16,'iron',8)                         # warming brazier
    S((-.35,.02,1.02),(.2,.17,.08),'coal',0)
    S((-.35,.02,1.08),(.12,.1,.06),'ember',0)
    for i,x in enumerate((.18,.48)):                              # wax pots
        jar(x,.08,.84,('sealred','amber')[i],.8,'brass')
    for i,x in enumerate((-.55,-.25,.05,.35)):                    # seal stamps
        C((x,-.28,.92),.045,.055,.16,'darkwood',6)
        C((x,-.28,.86),.07,.07,.045,('gold','brass','posthousepale','sealred')[i],7)
    B((.62,-.24,.9),(.34,.26,.05),'cream',(0,0,.12))              # blank envelopes
    B((.62,-.24,.94),(.3,.22,.04),'paper',(0,0,-.06))
    cushion(-.45,-.42,.13,'posthousepale',.23)

def posthouse_traveler_bundle_tie_rack():
    frame(1.7,1.92,'darkwood')
    for i,x in enumerate((-.58,-.2,.2,.58)):                      # tied traveler bundles
        L((x,.26,1.9),(x,.2,1.58-(i%2)*.16),.012,.01,'rope',4)
        S((x,.18,1.32-(i%2)*.16),(.19,.15,.24),
          ('posthouse','posthousepale','bannerblue','amber')[i],0)
        ring((x,.18,1.32-(i%2)*.16),.17,.02,'rope',rot=(0,math.radians(90),0),maj=8)
        B((x+.12,.02,1.18-(i%2)*.16),(.13,.03,.17),'cream',(0,0,.15))  # blank tag
    B((0,.05,.55),(1.5,.48,.07),'wood')                           # tie shelf
    C((-.45,0,.72),.11,.11,.24,'rope',7)                          # twine spool
    C((-.45,0,.86),.13,.13,.04,'darkwood',7)
    basket(.42,-.05,.58,.62,'posthousepale')
    cushion(0,-.42,.13,'posthouse',.24)

def posthouse_road_home_parcel_cradle():
    B((0,.05,.4),(1.6,.72,.8),'darkwood')                         # parcel cradle
    B((0,-.33,.55),(1.35,.05,.42),'posthouse')
    for sx in (-1,1):
        L((sx*.68,-.42,.08),(sx*.68,.42,.08),.035,.035,'wood',5)  # cradle rockers
    parcels=[(-.45,.02,.98,.5,.42,.34,'palewood'),(.28,.06,1.02,.62,.48,.42,'cream'),
             (-.08,-.02,1.32,.44,.36,.3,'posthousepale')]
    for x,y,z,w,d,h,c in parcels:                                 # road-home parcels
        B((x,y,z),(w,d,h),c,(0,0,.06))
        B((x,y,z+h/2+.01),(w+.02,.05,.03),'rope',(0,0,.06))       # twine cross
        B((x,y,z+h/2+.01),(.05,d+.02,.03),'rope',(0,0,.06))
        B((x+w*.22,y-d/2-.02,z),(.16,.03,.12),'paper')           # blank label
    jar(.66,-.28,.8,'sealred',.55,'gold')
    cushion(-.55,-.42,.13,'posthouse',.23)

def posthouse_returned_letter_reading_desk():
    bench(2.0,'palewood','darkwood')
    B((0,-.375,.46),(1.7,.04,.6),'posthouse')                      # desk front
    for i in range(4):                                            # returned letter stack
        B((-.5,-.08,.94+i*.045),(.56,.4,.035),('cream','paper','posthousepale','cream')[i],
          (0,0,.09*(i-1.5)))
    B((.28,-.1,.95),(.62,.44,.03),'paper',(0,0,-.1))              # open blank letter
    B((.28,-.1,.97),(.02,.4,.02),'posthouse',(0,0,-.1))           # letter fold
    S((.52,-.24,1.0),(.05,.03,.05),'sealred',0)                   # broken seal
    lantern(.78,.22,1.12,.75,'posthousepale','posthouse')
    feather(-.05,.26,.9,.44,'posthousepale',.05)
    jar(-.85,.24,.9,'ink',.55,'gold')
    cushion(-.45,-.44,.13,'posthouse',.24); cushion(.5,-.44,.13,'posthousepale',.22)

def posthouse_dispatch_bell_rope_stand():
    B((0,.08,.35),(1.35,.55,.7),'darkwood')                       # dispatch base cabinet
    B((0,-.22,.48),(1.1,.04,.42),'posthouse')
    for sx in (-1,1):
        L((sx*.58,.22,.7),(sx*.58,.22,1.95),.04,.034,'darkwood',5)
    L((-.68,.22,1.98),(.68,.22,1.98),.034,.034,'wood',5)          # bell crossbar
    C((0,.18,1.62),.24,.09,.42,'gold',9)                          # dispatch bell
    C((0,.18,1.86),.1,.13,.08,'brass',8)
    S((0,.18,1.38),(.06,)*3,'iron',0)                             # clapper
    L((.3,.18,1.9),(.34,.05,.85),.02,.016,'rope',5)               # bell rope
    S((.34,.05,.8),(.055,)*3,'posthousepale',0)                   # rope knot
    ring((.34,.05,.68),.09,.02,'rope',rot=(math.radians(90),0,0),maj=8)
    B((-.4,-.26,.76),(.42,.3,.05),'cream',(0,0,.1))               # dispatch blanks
    B((-.4,-.26,.8),(.38,.26,.04),'paper',(0,0,-.05))
    jar(.52,-.28,.7,'sealred',.55,'gold')
    cushion(-.1,-.44,.13,'posthousepale',.23)

PROPS = [
 ('observatory_charter_route_cord_board', observatory_charter_route_cord_board, 'Charter route cord board with blank chart and pins (lebellia_observatory)'),
 ('observatory_lens_cleaning_bench', observatory_lens_cleaning_bench, 'Lens cleaning bench with discs, cloth and hand telescope (lebellia_observatory)'),
 ('observatory_survey_chain_reel_rack', observatory_survey_chain_reel_rack, 'Survey chain reels with stakes and flags (lebellia_observatory)'),
 ('observatory_star_fixing_slate_stand', observatory_star_fixing_slate_stand, 'Star-fixing slate easel with star pins (lebellia_observatory)'),
 ('observatory_rumor_checking_ledger_desk', observatory_rumor_checking_ledger_desk, 'Rumor-checking ledger desk with chart rolls and magnifier (lebellia_observatory)'),
 ('observatory_lower_survey_marker_crate', observatory_lower_survey_marker_crate, 'Crate of lower survey route markers and stones (lebellia_observatory)'),
 ('posthouse_uncharted_letter_blank_shelf', posthouse_uncharted_letter_blank_shelf, 'Blank-letter pigeonhole shelf for uncharted letters (lebellia_posthouse)'),
 ('posthouse_wax_seal_warming_stand', posthouse_wax_seal_warming_stand, 'Wax seal warming stand with brazier, pots and stamps (lebellia_posthouse)'),
 ('posthouse_traveler_bundle_tie_rack', posthouse_traveler_bundle_tie_rack, 'Traveler bundle tie rack with twine spool (lebellia_posthouse)'),
 ('posthouse_road_home_parcel_cradle', posthouse_road_home_parcel_cradle, 'Road-home parcel cradle with twine-tied parcels (lebellia_posthouse)'),
 ('posthouse_returned_letter_reading_desk', posthouse_returned_letter_reading_desk, 'Returned-letter reading desk with lamp and letter stack (lebellia_posthouse)'),
 ('posthouse_dispatch_bell_rope_stand', posthouse_dispatch_bell_rope_stand, 'Dispatch bell and rope stand with dispatch blanks (lebellia_posthouse)'),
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
kit, mat = 'lebellia_civic_interiors_b6', 'LebelliaCivicB6Vertex'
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
    dict(kit=kit, generator='tools/build_lebellia_civic_interiors_b6.py',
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
    dict(kit=kit, generator='tools/build_lebellia_civic_interiors_b6.py',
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
