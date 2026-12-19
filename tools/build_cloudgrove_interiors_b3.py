"""Cloudgrove interiors batch 3: 2 area-specific props per thinnest
Cloudgrove room (dewdrift/cloudbell/throne/driftglass/
moonweave_reading/silverwind_herbarium, thin-room audit #252), tied
to each room's trade/lore in scripts/interiors.gd (grower's dew
gardens, bellmaker's tones, Skyhall council, route-shard archive,
Quill's blue-ink crossing ledger, Serein's suspended-basket
herbarium) in the Cloudgrove owl sky palette (lapis/gold/dew/moon);
placed in-room by scripts/cloudgrove_b3_interior_props.gd in the
same slice. Next interior slice: rootways bramble/sky/fen + smithy.
Lean by design (quality ratchet #232: avg <=850 tris/prop):
chunky silhouettes, low segment counts, ~650 tris/prop target.
Blank labels/charts/ledgers only (no text/numerals), lantern motif,
weather fixed per region, no player weather bells, Chorling perch
open (never caged).
Run: blender --background --factory-startup --python tools/build_cloudgrove_interiors_b3.py -- [--sheet /abs/sheet.png]
Writes art/models/cloudgrove_interiors_b3/ (+MANIFEST.json). Z up, -Y faces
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
random.seed(12188)
PAL = dict(sky='7fb8e0', skydeep='3a6ea8', lapis='2a4a9a', lapis2='4a6ec9',
           cloud='fdf6ec', cloud2='e8eef8', cream='f5ead2', gold='e8b84e',
           gold2='ffe2a0', amber='ffb84e', feather='8a6a42',
           feather2='c9a86a', darkwood='4a3620', wood='9a7a52',
           palewood='c8a878', silk='2e9a92', silk2='5ec9bc',
           silkpink='e88ab0', violet='7a5ea8', violetdeep='5a4a9a',
           moon='f2e8c9', brass='b08a4c', iron='4a4f58', stone='8a8f96',
           paper='fff8e6', leaf='4a8a5e', leaf2='7ab87a', leafdeep='35684a',
           silver='c9d4dc', silver2='e8f0f4', glass='a8d8e8',
           glassdeep='3a8ab8', night='2a3558', russet='c96a3a',
           wax='a83a3a', rope='c8a878', dew='9ad4e8', ink='2a4a9a',
           soil='5a4632', petal='e2a8c8', glow='ffe9b0')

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
def lantern(x, y, z, s=1.0, glow='glow', cap='lapis'):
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

def bench(w=2.2, top='wood', front='lapis'):
    B((0, .05, .86), (w, .9, .09), top)
    for sx in (-1, 1):
        B((sx*(w/2-.14), .05, .42), (.12, .78, .84), front)
    B((0, -.34, .46), (w-.3, .04, .6), front)

def basket(x, y, z, s=1.0, c='rope'):
    C((x, y, z), .3*s, .2*s, .34*s, c, 8)
    ring((x, y, z+.18*s), .3*s, .028*s, 'darkwood', maj=9)

# ---- dewdrift: Dewdrift Conservatory, dew gardens (dew/leaf/silk) ----
def dewdrift_dew_funnel_rack():
    frame(2.0, 1.95, 'darkwood')
    B((0,.14,.55),(2.0,.52,.07),'wood')                # lower shelf
    for i,x in enumerate((-.68,0,.68)):                # dew-collector funnels
        C((x,.14,1.62),.3,.05,.42,'glass' if i!=1 else 'dew',8)
        L((x,.14,1.42),(x,.14,1.05),.028,.022,'brass',5)  # drip stem
        jar(x,.14,.59,'dew' if i!=1 else 'silk2',1.15,'brass')  # catch jar
        S((x,.14,1.88),(.09,.08,.07),'dew',0)          # dew bead on rim
    L((-.95,.28,1.98),(.95,.28,1.98),.03,.03,'silk',5)  # silk tie rail
    for x in (-.68,0,.68):
        L((x,.28,1.98),(x,.16,1.8),.01,.01,'rope',4)  # funnel hangers
    for i,x in enumerate((-.45,.45)):                  # seedlings between jars
        C((x,-.3,.68),.11,.08,.18,'russet',7)
        S((x,-.3,.85),(.11,.1,.12),'leaf2' if i else 'petal',0)
    cushion(0,-.68,.14,'silk',.29)

def dewdrift_mist_pump_bench():
    bench(2.0,'palewood','leaf')
    C((-.55,.12,1.14),.3,.24,.46,'brass',8)            # mist pump drum
    ring((-.55,.12,1.4),.26,.035,'darkwood',maj=9)
    L((-.55,.12,1.37),(-.55,.12,1.72),.035,.03,'iron',5)  # pump handle stem
    L((-.85,.12,1.72),(-.25,.12,1.72),.028,.028,'wood',5)
    S((-.88,.12,1.72),(.06,)*3,'leaf',0); S((-.22,.12,1.72),(.06,)*3,'leaf',0)
    L((-.3,.12,1.3),(.55,-.05,1.42),.032,.026,'brass',5)  # mist pipe
    for i,x in enumerate((.15,.42,.68)):               # mist nozzles
        C((x,-.02,1.34),.07,.035,.12,'glassdeep',6)
        S((x,-.02,1.22),(.055,.05,.07),'dew',0)
    for i,x in enumerate((.3,.62)):                    # dew jars under nozzles
        jar(x,-.18,.9,'dew',.95,'leaf')
    C((.88,.3,1.02),.13,.1,.24,'russet',7)             # potted sprout
    S((.88,.3,1.24),(.13,.12,.14),'leaf2',0)
    stool(-.4,-.85,'leaf'); cushion(.55,-.85,.15,'silk2',.28)

# ---- cloudbell: Cloudbell Bellhouse, bellmaker's tones (gold/lapis) ----
def cloudbell_tuning_fork_rack():
    frame(1.95, 1.9, 'darkwood')
    B((0,.14,.5),(1.95,.5,.07),'wood')
    B((0,.14,1.08),(1.95,.5,.07),'wood')
    for r,z in enumerate((.54,1.12)):                  # graduated tuning forks
        for i,x in enumerate((-.72,-.36,0,.36,.72)):
            h=.42-r*.07-i*.02
            L((x,.12,z),(x,.12,z+h*.4),.026,.022,'brass',5)   # stem
            for sx in (-1,1):                          # fork tines
                L((x+sx*.055,.12,z+h*.38),(x+sx*.055,.12,z+h),.018,.014,
                  'gold' if (i+r)%2 else 'silver',4)
            S((x,.12,z+.02),(.07,.06,.05),'lapis' if (i+r)%2 else 'gold2',0)
    C((0,.2,1.78),.24,.11,.38,'gold',8)                # reference hand bell
    S((0,.2,1.56),(.06,)*3,'iron',0)
    L((0,.2,1.97),(0,.2,2.12),.028,.024,'darkwood',5)
    for i,x in enumerate((-.6,.6)):                    # small bells flanking
        C((x,.2,1.72),.16,.08,.28,'silver' if i else 'gold2',7)
        S((x,.2,1.55),(.045,)*3,'iron',0)
    cushion(0,-.68,.14,'lapis2',.29)

def cloudbell_rope_winch():
    for sx in (-1,1):                                  # winch A-frames
        L((sx*.78,-.42,0),(sx*.78,.18,1.5),.05,.044,'darkwood',5)
        L((sx*.78,.55,0),(sx*.78,.18,1.5),.05,.044,'darkwood',5)
        B((sx*.78,.05,.06),(.14,1.15,.12),'darkwood')
    L((-.95,.18,1.5),(.95,.18,1.5),.06,.06,'wood',6)   # drum axle
    C((0,.18,1.5),.34,.34,.95,'rope',9,(0,math.radians(90),0))  # rope coil drum
    for x in (-.42,-.14,.14,.42):
        ring((x,.18,1.5),.35,.035,'palewood',rot=(0,math.radians(90),0),maj=9)
    L((.95,.18,1.5),(1.12,.18,1.5),.04,.04,'iron',5)   # crank
    L((1.12,.18,1.5),(1.12,-.14,1.18),.032,.028,'iron',5)
    S((1.12,-.18,1.14),(.065,)*3,'gold',0)
    L((-.3,.18,1.82),(-.3,.18,2.14),.02,.016,'rope',4)  # rope rising to bells
    C((-.3,.18,2.02),.13,.06,.2,'gold2',7)             # signal bell on rope
    basket(-.72,-.55,.2,.9)                            # spare rope basket
    ring((-.72,-.55,.42),.22,.045,'rope',maj=9)
    cushion(.55,-.68,.14,'gold',.28)

# ---- throne: The Skyhall council (lapis/gold/moon) ----
def skyhall_council_perch_arc():
    for i in range(5):                                 # arc of council perches
        a = math.radians(-56 + i*28)
        x, y = 1.05*math.sin(a), .45 - .55*math.cos(a)
        L((x,y,0),(x,y,1.02),.042,.036,'darkwood',5)
        L((x-.3,y,1.06),(x+.3,y,1.06),.04,.04,'wood',5)  # perch bar
        cushion(x,y+.02,1.14,('lapis2','gold','violet','silk','lapis')[i],.17)
        feather(x+.24,y+.06,1.08,.34,('gold2','silver2','moon','silk2','gold')[i],.06)
    B((0,-.15,.05),(2.2,.95,.1),'lapis')               # council rug plinth
    B((0,-.15,.11),(1.9,.7,.03),'gold')
    for sx in (-1,1):                                  # feather standards
        L((sx*1.02,.42,0),(sx*1.02,.42,1.95),.038,.032,'brass',5)
        C((sx*1.02,.42,1.68),.17,.05,.5,'lapis' if sx<0 else 'violet',6)
        S((sx*1.02,.42,2.0),(.075,)*3,'gold',0)
    lantern(0,-.62,.42,.85,'gold2','lapis')
    L((0,-.62,0),(0,-.62,.2),.026,.024,'darkwood',5)

def skyhall_sky_chart_easel():
    for sx in (-1,1):
        L((sx*.85,.3,0),(sx*.62,.3,2.0),.045,.04,'darkwood',5)
        L((sx*.85,-.45,0),(sx*.62,.3,1.15),.032,.028,'wood',5)
    L((-.72,.3,2.02),(.72,.3,2.02),.038,.038,'brass',5)
    B((0,.26,1.32),(1.55,.06,1.25),'lapis',(math.radians(-10),0,0))  # chart board
    B((0,.2,1.34),(1.34,.04,1.05),'night',(math.radians(-10),0,0))   # blank sky chart
    for i,(dx,dz) in enumerate(((-.45,.32),(-.1,.42),(.3,.28),(-.3,-.05),
                                 (.08,.02),(.45,-.12),(-.05,-.36),(.38,-.4))):
        S((dx,.16,1.34+dz),(.045,.03,.045),'moon' if i%3 else 'gold2',0)  # stars, no routes
    ring((.05,.15,1.36),.34,.02,'silver',rot=(math.radians(80),0,0),maj=11)  # lens ring
    C((-.62,-.35,.62),.2,.14,.42,'brass',8)            # chart scroll tube
    C((-.62,-.35,.86),.15,.15,.06,'lapis',8)
    B((.55,-.42,.95),(.5,.04,.72),'silk',(0,0,.12))    # kite pennant leaning
    B((.55,-.44,.95),(.34,.03,.5),'gold2',(0,0,.12))
    L((.55,-.4,.55),(.55,-.4,0),.02,.016,'darkwood',4)
    cushion(-.05,-.75,.14,'violet',.28)

# ---- driftglass: Driftglass Archive, route-shards (glass/violet) ----
def driftglass_shard_cabinet():
    B((0,.3,1.0),(2.0,.14,1.95),'darkwood')            # cabinet back
    B((0,.18,1.0),(1.84,.08,1.78),'violetdeep')
    for sx in (-1,1): B((sx*.96,.1,.5),(.12,.6,1.0),'darkwood')
    B((0,.18,2.02),(2.12,.34,.1),'silver')
    for r in range(3):                                 # shard pigeonholes
        z = 1.6 - r*.52
        B((0,.1,z-.24),(1.8,.3,.06),'wood')
        for i in range(4):
            x = -.66 + i*.44
            B((x,.12,z),(.36,.05,.42),'night')
            C((x,.02,z-.02),.11,.02,.34,('glass','dew','violet','silver2')[(i+r)%4],
              5,(math.radians(-8),0,(i-1.5)*.1))       # route-shard, blank face
    basket(-.75,-.55,.2,.9,'wood')                     # unsorted shards
    for i,(dx,dy) in enumerate(((-.1,0),(.09,.05),(0,-.09))):
        C((-.75+dx,-.55+dy,.5),.07,.015,.2,('glass','violet','dew')[i],5)
    cushion(.55,-.68,.14,'violet',.28)

def driftglass_ledger_sorting_desk():
    bench(2.0,'wood','violetdeep')
    for i,(x,c) in enumerate(((-.72,'lapis'),(-.72,'violet'),(-.7,'skydeep'))):
        book(x,.25,.9+i*.07,c,.42,.3,(i-1)*.09)        # shipping ledger stack
    B((.25,-.12,.93),(.95,.55,.05),'paper')            # blank sorting sheet
    for i,(dx,dy) in enumerate(((-.28,-.1),(.02,.08),(.3,-.06),(-.05,-.16))):
        C((.25+dx,-.12+dy,1.02),.075,.015,.16,('glass','dew','silver2','violet')[i],5)
    B((.78,.28,.97),(.4,.34,.1),'darkwood')            # shard tray
    jar(.88,-.28,.9,'ink',.85,'silver')                # blue ink
    feather(.62,-.3,.92,.4,'silver2',.08)
    lantern(-.95,-.35,.55,.8,'dew','violetdeep')
    L((-.95,-.35,0),(-.95,-.35,.34),.026,.024,'darkwood',5)
    stool(-.35,-.85,'violet'); cushion(.6,-.85,.15,'glass',.27)

# ---- moonweave_reading: Quill, blue-ink crossings (ink/moon/violet) ----
def moonweave_blue_ink_desk():
    bench(2.0,'palewood','lapis')
    B((-.2,-.05,.93),(1.05,.6,.04),'paper')            # blank crossing sheet
    B((-.2,-.05,.96),(.9,.46,.015),'cloud2')
    for i,x in enumerate((.48,.7,.92)):                # blue ink pots
        jar(x,-.25,.9,'ink' if i!=1 else 'lapis2',.8,'silver')
    feather(-.78,-.25,.92,.46,'silver2',.1)
    feather(-.6,-.32,.92,.38,'moon',-.06)
    for i,(x,c) in enumerate(((.62,'violet'),(.62,'lapis'),(.64,'night'))):
        book(x,.3,.9+i*.07,c,.4,.29,(i-1)*.08)         # crossing ledgers
    C((-.82,.3,1.08),.09,.07,.34,'cream',7,(0,math.radians(90),0))  # rolled chart
    ring((-.82,.3,1.08),.095,.016,'violet',rot=(0,math.radians(90),0),maj=8)
    lantern(-1.05,-.3,.55,.8,'moon','lapis')
    L((-1.05,-.3,0),(-1.05,-.3,.34),.026,.024,'darkwood',5)
    stool(-.35,-.85,'lapis2'); cushion(.6,-.85,.15,'moon',.27)

def moonweave_crossing_ledger_stand():
    B((0,.15,.06),(1.6,.7,.12),'darkwood')
    for sx in (-1,1): L((sx*.58,.15,.1),(sx*.46,.02,1.02),.05,.042,'darkwood',5)
    B((0,.0,1.1),(1.45,.6,.07),'lapis',(math.radians(-24),0,0))  # sloped stand
    for sx in (-1,1):                                  # open blank ledger pages
        B((sx*.34,-.03,1.16),(.62,.46,.03),'paper',(math.radians(-24),0,sx*.05))
    B((0,-.03,1.15),(.06,.48,.045),'violet',(math.radians(-24),0,0))  # spine
    jar(.66,.3,.12,'ink',.9,'silver')
    feather(-.66,.28,.14,.42,'moon',.08)
    for sx in (-1,1): L((sx*.68,.4,.1),(sx*.68,.4,1.82),.04,.036,'darkwood',5)
    B((0,.4,1.86),(1.5,.1,.09),'silver')
    C((0,.4,1.58),.2,.07,.34,'moon',7)                 # crescent-moon finial bell
    S((0,.4,1.38),(.05,)*3,'gold',0)
    cushion(-.45,-.62,.14,'violet',.28); cushion(.5,-.62,.14,'lapis2',.26)

# ---- silverwind_herbarium: Serein, suspended baskets (silver/leaf) ----
def silverwind_herb_press_table():
    bench(2.0,'palewood','leafdeep')
    B((-.35,.05,.95),(.95,.65,.07),'wood')             # press bed
    for i,(dx,c) in enumerate(((-.62,'leaf2'),(-.35,'petal'),(-.08,'leaf'))):
        S((dx,.05,1.03),(.14,.2,.045),c,0)             # pressed herbs, blank sheets
        B((dx,.05,1.0),(.24,.42,.02),'paper')
    for sx in (-1,1): L((sx*.42-.35,.3,.9),(sx*.42-.35,.3,1.66),.04,.036,'iron',5)
    B((-.35,.3,1.7),(1.05,.14,.12),'darkwood')         # press beam
    L((-.35,.3,1.64),(-.35,.3,1.18),.06,.052,'iron',6) # screw
    B((-.35,.18,1.12),(.8,.5,.07),'silver')            # press plate
    L((-.95,.3,1.7),(.25,.3,1.7),.026,.026,'wood',5)
    S((-.98,.3,1.7),(.06,)*3,'leaf',0); S((.28,.3,1.7),(.06,)*3,'leaf',0)
    for i,x in enumerate((.55,.82)):                   # seed jars
        jar(x,-.2,.9,'silver2' if i else 'leaf2',.9,'silver')
    book(.68,.3,.9,'leafdeep',.36,.26,-.08)
    stool(-.4,-.85,'leaf'); cushion(.55,-.85,.15,'silver',.27)

def silverwind_seed_journal_desk():
    bench(1.95,'wood','silver')
    for sx in (-1,1): L((sx*.82,.38,.9),(sx*.82,.38,1.95),.036,.032,'darkwood',5)
    L((-.9,.38,1.98),(.9,.38,1.98),.034,.034,'darkwood',5)
    for i,x in enumerate((-.5,0,.5)):                  # suspended root baskets
        L((x,.38,1.98),(x,.3,1.62),.011,.011,'rope',4)
        basket(x,.3,1.44,.72,'rope' if i!=1 else 'leaf')
        S((x,.3,1.62),(.15,.13,.13),('leaf2','petal','silk2')[i],0)
        L((x,.3,1.3),(x+.06,.24,1.02),.014,.01,'leafdeep',4)  # trailing root
    B((-.3,-.12,.93),(.85,.55,.04),'paper')            # blank seed journal
    B((-.3,-.12,.96),(.72,.44,.015),'cloud2')
    feather(.28,-.28,.92,.4,'silver2',.08)
    jar(.55,-.25,.9,'ink',.8,'silver')
    for i,x in enumerate((.78,)):                      # wind-carried seed jar
        jar(x,.25,.9,'dew',1.0,'leaf')
        S((x,.25,1.32),(.06,.05,.09),'petal',0)
    stool(-.35,-.85,'silver'); cushion(.6,-.85,.15,'leaf2',.27)

PROPS = [
 ('dewdrift_dew_funnel_rack', dewdrift_dew_funnel_rack, 'Suspended glass dew-collector funnels dripping into catch jars (dewdrift)'),
 ('dewdrift_mist_pump_bench', dewdrift_mist_pump_bench, 'Brass mist pump bench with nozzle pipe and dew jars (dewdrift)'),
 ('cloudbell_tuning_fork_rack', cloudbell_tuning_fork_rack, 'Graduated tuning fork rack under reference hand bells (cloudbell)'),
 ('cloudbell_rope_winch', cloudbell_rope_winch, 'Bell-rope coil winch with crank and signal bell (cloudbell)'),
 ('skyhall_council_perch_arc', skyhall_council_perch_arc, 'Arc of five council perches with feather standards (throne)'),
 ('skyhall_sky_chart_easel', skyhall_sky_chart_easel, 'Blank sky-chart easel with star beads, lens ring and kite pennant (throne)'),
 ('driftglass_shard_cabinet', driftglass_shard_cabinet, 'Pigeonhole cabinet of blank route-shards (driftglass)'),
 ('driftglass_ledger_sorting_desk', driftglass_ledger_sorting_desk, 'Shipping ledger sorting desk with shard tray and blue ink (driftglass)'),
 ('moonweave_blue_ink_desk', moonweave_blue_ink_desk, 'Blue-ink writing desk with blank crossing sheet and ledgers (moonweave_reading)'),
 ('moonweave_crossing_ledger_stand', moonweave_crossing_ledger_stand, 'Crossing ledger stand, open blank pages under a moon bell (moonweave_reading)'),
 ('silverwind_herb_press_table', silverwind_herb_press_table, 'Herb press table with pressed sheets and seed jars (silverwind_herbarium)'),
 ('silverwind_seed_journal_desk', silverwind_seed_journal_desk, 'Seed journal desk under suspended root baskets (silverwind_herbarium)'),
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
kit, mat = 'cloudgrove_interiors_b3', 'CloudgroveB3Vertex'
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
    dict(kit=kit, generator='tools/build_cloudgrove_interiors_b3.py',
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
