"""Northwatch lower road kit batch 1: Chapter III Northwatch lower road
opening -- watch-post lanterns answering each other, road opening as a
welcome, chapter ends on a light. Cozy storybook, never grim/military.
Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_northwatch.py -- [--sheet /abs/sheet.png]
Writes art/models/northwatch/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE
vertex-colour material. Blank waymarks/sign boards only -- NO numerals,
text or labels, and no open mystery (Bell maker/crack, energy source,
XII, Listener, wall builder, Chorling origins) is answered visually.
Chorling perch is open, never caged. No weapons, no barred gates: the
lower road gate stands open.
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
random.seed(1218)
PAL = dict(stone='b0a894', stone2='8f8a7a', slate='5a6b7a', slate2='7f95a6',
           brass='b08a4c', gold='f2c14e', cream='fff3d0', snow='f4f7f5',
           wood='8a6238', darkwood='5c4028', pine='3e6b4f', pine2='5c9a6a',
           teal='2e7a7a', teal2='4aa8a0', red='c0503f', amber='ffb84e',
           amber2='ffe6a8', moss='5c9a4c', moss2='9ad67a', ink='3a3f4a',
           cushion='7a5a8a', rope='c8a878', iron='4a4f58', dirt='9a7a54',
           cloak1='4a6b9a', cloak2='a85a4a', cloak3='5c8a5a', bread='d8a860')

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

def C(p, r1, r2, h, c, n=8, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cone_add(vertices=n, radius1=r1, radius2=r2, depth=h, location=p, rotation=rot)
    return paint(bpy.context.object, c)

def S(p, s, c, detail=0):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=detail, radius=1, location=p)
    o = bpy.context.object; o.scale = s
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return paint(o, c)

def L(a, b, r1, r2, c, n=6):
    a, b = Vector(a), Vector(b); d = b - a
    o = C((a+b)/2, r1, r2, d.length, c, n)
    o.rotation_euler = d.to_track_quat('Z', 'Y').to_euler()
    return o

def ring(p, r, t, c, rot=(0, 0, 0), maj=12, mnr=3):
    bpy.ops.mesh.primitive_torus_add(location=p, rotation=rot, major_radius=r, minor_radius=t,
                                     major_segments=maj, minor_segments=mnr)
    return paint(bpy.context.object, c)

# ---------------- shared northwatch helpers ----------------
def road_base(w=2.2, d=1.3):
    B((0, 0, .045), (w, d, .09), 'dirt')
    B((0, 0, .1), (w-.2, d-.2, .04), 'stone')
    for i in range(5):  # worn stepping stones, front edge
        x = -w/2+.3+i*(w-.6)/4
        C((x, -d/2+.18, .13), .14, .12, .05, 'stone2', 7)

def lantern(x, y, z, s=1.0):
    C((x, y, z+.28*s), .2*s, .09*s, .16*s, 'iron', 8)      # cap
    S((x, y, z+.4*s), (.05*s,)*3, 'brass', 0)
    S((x, y, z), (.16*s, .14*s, .19*s), 'amber', 0)        # warm glass
    S((x, y, z), (.09*s, .08*s, .12*s), 'amber2', 0)       # core
    C((x, y, z-.24*s), .14*s, .1*s, .09*s, 'iron', 8)      # base tray
    for sx in (-1, 1):
        L((x+sx*.15*s, y, z-.2*s), (x+sx*.15*s, y, z+.2*s), .016*s, .016*s, 'brass', 4)

def mug(x, y, z, c):
    C((x, y, z+.09), .085, .07, .18, c, 8)
    C((x, y, z+.185), .07, .07, .015, 'cream', 8)
    ring((x+.1, y, z+.09), .05, .015, c, rot=(0, math.pi/2, 0), maj=8, mnr=3)

def ribbon_sag(a, b, sag=.28, c='red'):
    pts = []
    for i in range(7):
        t = i/6
        pts.append((a[0]+(b[0]-a[0])*t, a[1]+(b[1]-a[1])*t,
                    a[2]+(b[2]-a[2])*t - sag*math.sin(math.pi*t)))
    for i in range(6):
        L(pts[i], pts[i+1], .03, .03, c, 5)
    for i in range(1, 6):  # little pennant flags (blank, festive)
        x, y, z = pts[i]
        B((x, y, z-.11), (.13, .025, .17), ['amber', 'teal2', 'cream', 'red', 'moss2'][i-1],
          (0, 0, .12 if i % 2 else -.12))

def pine_sprig(x, y, z, s=1.0):
    L((x, y, z), (x, y, z+.3*s), .025*s, .018*s, 'darkwood', 5)
    C((x, y, z+.42*s), .2*s, .04*s, .5*s, 'pine', 7)
    C((x, y, z+.62*s), .14*s, .03*s, .38*s, 'pine2', 7)
    S((x, y, z+.78*s), (.07*s, .07*s, .05*s), 'snow', 0)

# ---------------- Northwatch lower road kit ----------------
def lower_road_gate_arch():
    road_base(3.6, 1.5)
    for sx in (-1, 1):  # stone gate posts, road left wide open
        B((sx*1.45, .15, .75), (.55, .6, 1.5), 'stone')
        B((sx*1.45, .15, .18), (.75, .8, .36), 'stone2')
        B((sx*1.45, .15, 1.58), (.68, .72, .18), 'slate')
        S((sx*1.45, .15, 1.78), (.13, .13, .1), 'snow', 0)
        B((sx*1.45, -.18, .95), (.3, .06, .5), 'cream')     # blank welcome plaque
        # open gate leaf swung back against the post (never barred shut)
        B((sx*1.78, .55, .62), (.06, .85, 1.05), 'wood')
        for z in (.3, .62, .94):
            B((sx*1.78, .55, z), (.09, .9, .11), 'darkwood')
        lantern(sx*1.45, -.42, 1.42, .95)
        L((sx*1.45, -.15, 1.78), (sx*1.45, -.42, 1.82), .028, .024, 'darkwood', 5)
    # arched lintel of short beams
    for i in range(9):
        t = i/8; ang = math.pi*t
        x = -1.45+2.9*t; z = 1.66+.6*math.sin(ang)
        B((x, .15, z), (.62, .36, .22), 'darkwood', (0, math.radians(34-68*t), 0))
    S((0, .15, 2.5), (.17, .14, .17), 'amber', 0)           # centre light
    C((0, .15, 2.7), .2, .09, .16, 'iron', 8)
    ribbon_sag((-1.45, -.22, 1.62), (1.45, -.22, 1.62), .34, 'red')
    pine_sprig(-1.95, -.35, .1, .9); pine_sprig(1.95, -.35, .1, .9)

def watch_post_lantern_pair_stand():
    road_base(1.7, 1.3)
    C((0, .1, .16), .4, .32, .24, 'stone2', 9)
    C((0, .1, 1.05), .075, .055, 1.75, 'darkwood', 8)
    ring((0, .1, .6), .11, .028, 'brass', maj=10, mnr=3)
    ring((0, .1, 1.55), .095, .024, 'brass', maj=10, mnr=3)
    # cross arm: two lanterns at answering heights (call + reply)
    L((-0.78, .1, 1.98), (0.78, .1, 2.14), .04, .04, 'wood', 6)
    L((0, .1, 1.6), (-0.62, .1, 2.0), .026, .022, 'darkwood', 5)
    L((0, .1, 1.6), (0.62, .1, 2.12), .026, .022, 'darkwood', 5)
    L((-0.72, .1, 2.0), (-0.72, .1, 1.86), .014, .014, 'iron', 4)
    lantern(-0.72, .1, 1.5, 1.05)
    L((0.72, .1, 2.13), (0.72, .1, 1.98), .014, .014, 'iron', 4)
    lantern(0.72, .1, 1.62, .9)
    S((0, .1, 2.24), (.09,)*3, 'brass', 0)
    ribbon_sag((-0.72, .02, 1.86), (0.72, .02, 1.98), .22, 'teal')
    mug(.42, -.42, .12, 'red')
    B((-.45, -.42, .24), (.5, .38, .26), 'wood')            # watch stool block
    B((-.45, -.42, .4), (.54, .42, .07), 'cushion')

def answering_lantern_beacon_post():
    road_base(1.8, 1.5)
    for i, (w, z) in enumerate(((1.1, .22), (.88, .48), (.66, .72))):  # stepped stone foot
        B((0, .1, z), (w, w*.85, .26), 'stone' if i % 2 == 0 else 'stone2')
    C((0, .1, 1.65), .11, .075, 1.7, 'darkwood', 8)         # tall post
    ring((0, .1, 1.15), .14, .03, 'brass', maj=10, mnr=3)
    ring((0, .1, 2.15), .11, .026, 'brass', maj=10, mnr=3)
    # big beacon lantern in an open frame (chapter ends on a light)
    lantern(0, .1, 2.78, 1.55)
    for sx in (-1, 1):
        L((sx*.3, .1, 2.32), (sx*.3, .1, 3.28), .026, .026, 'iron', 5)
    C((0, .1, 3.38), .42, .14, .24, 'slate', 8)            # beacon cap
    S((0, .1, 3.56), (.1, .1, .07), 'snow', 0)
    # smaller answering lantern on a side arm, lower = the reply
    L((0, .1, 2.0), (.72, -.18, 2.14), .03, .026, 'wood', 5)
    L((.72, -.18, 2.14), (.72, -.18, 2.0), .013, .013, 'iron', 4)
    lantern(.72, -.18, 1.68, .85)
    ribbon_sag((-.3, -.05, 2.3), (.72, -.24, 2.02), .18, 'amber')
    pine_sprig(-.68, -.4, .1, .8)

def road_milestone_blank_waymarks():
    road_base(1.5, 1.2)
    B((0, .1, .62), (.62, .5, 1.15), 'stone')
    C((0, .1, 1.32), .36, .2, .3, 'stone2', 8)              # rounded cap
    S((0, .1, 1.52), (.16, .14, .09), 'snow', 0)
    B((0, -.17, .92), (.42, .05, .5), 'cream')              # blank waymark panel
    B((0, -.2, .92), (.3, .03, .36), 'slate2')              # blank inset (no numerals)
    for sx in (-1, 1):  # blank side waymarks
        B((sx*.33, .1, .68), (.04, .34, .4), 'cream')
        B((sx*.36, .1, .68), (.025, .24, .28), 'teal2')
    B((0, -.18, .38), (.46, .05, .2), 'brass')              # blank brass plate
    # lantern niche at the foot, pebble ring, flowers
    lantern(.52, -.38, .42, .8)
    L((.52, -.38, .1), (.52, -.38, .2), .035, .03, 'darkwood', 5)
    for i in range(7):
        a = i*math.tau/7
        S((.52*math.cos(a), .1+.42*math.sin(a), .15), (.09, .08, .07), 'stone2', 0)
    for x, c in ((-.52, 'red'), (-.4, 'amber'), (.42, 'cream')):
        L((x, -.42, .1), (x, -.42, .34), .016, .012, 'moss', 4)
        S((x, -.42, .4), (.07,)*3, c, 0)

def toll_free_passage_signpost():
    road_base(1.6, 1.2)
    C((0, .1, .14), .36, .28, .22, 'stone2', 9)
    C((0, .1, 1.15), .07, .055, 2.05, 'darkwood', 8)
    S((0, .1, 2.28), (.1,)*3, 'brass', 0)
    # three blank boards pointing onward (no text, no toll board)
    boards = [(1.95, .62, 0, 'teal'), (1.62, -.58, 0, 'wood'), (1.3, .5, -.35, 'red')]
    for z, dx, dy, c in boards:
        L((0, .1, z), (dx, .1+dy, z), .03, .03, 'darkwood', 5)
        ang = math.atan2(dy, dx)
        B((dx*.72, .1+dy*.72, z), (.85, .05, .24), c, (0, 0, ang))
        B((dx*.72, .06+dy*.72, z), (.62, .03, .14), 'cream', (0, 0, ang))  # blank face
        C((dx*1.12, .1+dy*1.12, z), .13, .02, .24, c, 4, (0, math.pi/2, ang))  # arrow tip
    # open ribbon + empty welcome bowl (passage is free, nothing owed)
    ribbon_sag((-.55, -.05, 1.18), (.55, -.05, 1.18), .2, 'red')
    B((.52, -.42, .3), (.44, .4, .48), 'stone')
    C((.52, -.42, .62), .24, .13, .16, 'brass', 9)
    C((.52, -.42, .68), .18, .18, .03, 'cream', 9)
    lantern(-.55, -.4, .5, .85)
    L((-.55, -.4, .1), (-.55, -.4, .28), .035, .03, 'darkwood', 5)

def watch_shelter_bench_roof():
    road_base(2.7, 1.5)
    for sx in (-1, 1):
        for sy in (-1, 1):
            B((sx*1.08, sy*.42+.05, .95), (.13, .13, 1.9), 'darkwood')
            B((sx*1.08, sy*.42+.05, .12), (.24, .24, .24), 'stone2')
    B((0, .52, 1.05), (2.3, .09, 1.5), 'slate2')            # back wall, half height feel
    B((0, .46, 1.05), (2.05, .05, 1.25), 'wood')
    # pitched roof with snow
    B((-0.62, .05, 2.18), (1.5, 1.35, .08), 'pine', (0, math.radians(-24), 0))
    B((0.62, .05, 2.18), (1.5, 1.35, .08), 'pine2', (0, math.radians(24), 0))
    B((-0.62, .05, 2.27), (1.42, 1.28, .05), 'snow', (0, math.radians(-24), 0))
    B((0.62, .05, 2.27), (1.42, 1.28, .05), 'snow', (0, math.radians(24), 0))
    L((-1.25, .05, 2.44), (1.25, .05, 2.44), .045, .045, 'darkwood', 6)
    # bench with cushions under shelter
    B((0, .18, .52), (2.1, .55, .1), 'wood')
    for i in range(3):
        B((-.68+i*.68, .14, .6), (.58, .46, .08), ['cushion', 'teal', 'red'][i])
    for sx in (-1, 1):
        B((sx*.92, .18, .28), (.13, .5, .46), 'darkwood')
    B((0, .42, .95), (2.1, .08, .22), 'wood')               # backrest rail
    lantern(-.95, -.48, 1.55, .9)                           # shelter lantern
    L((-1.08, -.37, 1.9), (-.95, -.48, 1.92), .026, .022, 'darkwood', 5)
    mug(.72, -.3, .12, 'amber')
    B((-.7, -.42, .26), (.46, .34, .3), 'red')              # satchel on the ground

def supply_crate_stack_mugs():
    road_base(2.1, 1.4)
    def crate(x, y, z, w=.72, c='wood'):
        B((x, y, z), (w, w*.78, w*.62), c)
        for dz in (-w*.24, w*.24):
            B((x, y-w*.4, z+dz), (w+.03, .04, .09), 'darkwood')
        for sx in (-1, 1):
            B((x+sx*(w/2-.05), y-w*.4, z), (.09, .04, w*.62), 'darkwood')
    crate(-.55, .12, .42); crate(.42, .18, .42, .8, 'pine2'); crate(-.18, .1, 1.02, .66)
    crate(.78, -.38, .34, .56)
    # sacks + jars + bread on top (supplies for the road, shared freely)
    S((-.62, -.42, .32), (.3, .26, .32), 'rope', 0)
    C((-.62, -.42, .66), .12, .16, .16, 'dirt', 8)
    S((.18, -.48, .28), (.26, .23, .28), 'cream', 0)
    for x, c in ((-.38, 'teal'), (-.12, 'red')):
        C((x, .05, 1.5), .11, .13, .28, c, 8)
        C((x, .05, 1.67), .13, .1, .07, 'darkwood', 8)
    S((.28, .02, 1.44), (.24, .13, .11), 'bread', 0)
    B((.28, -.1, 1.5), (.3, .03, .05), 'cream')
    mug(.72, -.38, .66, 'amber'); mug(.92, -.3, .66, 'teal')
    lantern(-.92, -.45, .55, .85)
    L((-.92, -.45, .1), (-.92, -.45, .32), .035, .03, 'darkwood', 5)

def road_mender_tool_rack():
    road_base(2.2, 1.2)
    for sx in (-1, 1):
        B((sx*.92, .22, .85), (.13, .14, 1.7), 'darkwood')
        B((sx*.92, .22, .1), (.3, .46, .2), 'stone2')
        S((sx*.92, .22, 1.76), (.08,)*3, 'brass', 0)
    B((0, .22, 1.58), (2.0, .1, .14), 'wood')
    B((0, .22, .92), (2.0, .08, .11), 'wood')
    B((0, .3, .85), (1.9, .05, 1.35), 'slate2')              # back board
    # shovel, rake, hammer, saw-ish plank tools (mending, not weapons)
    L((-.68, .05, .25), (-.6, .02, 1.45), .032, .028, 'wood', 6)
    B((-.7, .02, .22), (.24, .04, .34), 'iron')             # shovel blade
    L((-.25, .05, .3), (-.18, .02, 1.45), .03, .026, 'wood', 6)
    B((-.27, .02, .28), (.4, .04, .07), 'iron')             # rake head
    for i in range(5):
        L((-.43+i*.08, .02, .28), (-.43+i*.08, .02, .14), .012, .01, 'iron', 4)
    L((.28, .05, .75), (.34, .02, 1.4), .032, .028, 'darkwood', 6)
    B((.36, .02, 1.46), (.3, .11, .14), 'iron')             # mallet head
    L((.68, .05, .4), (.62, .02, 1.35), .028, .024, 'wood', 6)
    B((.7, .0, .55), (.05, .03, .62), 'slate2', (0, .18, 0))  # saw blade
    # planks, bucket, coiled rope at the foot
    for i in range(3):
        B((-0.55+i*.14, -.48, .16+i*.09), (1.05, .3, .07), 'wood' if i % 2 == 0 else 'pine2', (0, 0, .05*i))
    C((.78, -.45, .26), .22, .16, .34, 'slate', 9)
    ring((.78, -.45, .46), .2, .02, 'iron', maj=10, mnr=3)
    ring((.32, -.5, .2), .2, .055, 'rope', maj=11, mnr=4)
    ring((.32, -.5, .3), .16, .05, 'rope', maj=11, mnr=4)

def cloak_peg_rail():
    road_base(2.3, 1.1)
    for sx in (-1, 1):
        B((sx*1.0, .18, .85), (.14, .15, 1.7), 'darkwood')
        B((sx*1.0, .18, .1), (.32, .5, .2), 'stone2')
        L((sx*1.0, .18, .55), (sx*.72, -.3, .05), .036, .032, 'darkwood', 5)
    L((-1.08, .18, 1.62), (1.08, .18, 1.62), .045, .045, 'wood', 7)
    B((0, .18, 1.82), (2.25, .3, .07), 'pine', (math.radians(18), 0, 0))  # snow hood
    B((0, .12, 1.88), (2.18, .26, .04), 'snow', (math.radians(18), 0, 0))
    # three cloaks on pegs (flattened cones) + hats + scarves
    for x, c, hat in ((-.68, 'cloak1', 'red'), (0, 'cloak2', 'amber'), (.68, 'cloak3', 'teal')):
        L((x, .18, 1.62), (x, -.08, 1.58), .03, .026, 'brass', 5)  # peg
        o = C((x, -.02, 1.02), .3, .13, 1.05, c, 9)
        o.scale = (1.0, .55, 1.0)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
        S((x, -.02, 1.58), (.15, .1, .1), c, 0)             # shoulders
        ring((x, -.05, 1.42), .13, .035, hat, rot=(math.pi/2, 0, 0), maj=9, mnr=3)  # scarf
        C((x, -.02, 1.78), .2, .2, .035, hat, 10)           # hat brim
        C((x, -.02, 1.87), .13, .1, .15, hat, 9)
    # mittens + boots below
    for x in (-.68, .68):
        S((x-.18, -.3, .2), (.09, .07, .13), 'red', 0)
        B((x+.16, -.42, .14), (.13, .3, .16), 'darkwood')
        B((x+.16, -.52, .07), (.14, .18, .08), 'darkwood')

def boundary_stone_pair_ribbon():
    road_base(2.4, 1.2)
    for sx, h in ((-1, 1.25), (1, 1.05)):
        B((sx*.85, .1, h/2+.08), (.5, .46, h), 'stone')
        C((sx*.85, .1, h+.24), .3, .16, .3, 'stone2', 8)
        S((sx*.85, .1, h+.44), (.15, .13, .08), 'snow', 0)
        B((sx*.85, -.15, .72), (.3, .05, .42), 'cream')     # blank boundary face
        B((sx*.85, -.18, .72), (.2, .03, .28), 'teal2')
        S((sx*.85, -.2, 1.02), (.06,)*3, 'brass', 0)        # blank brass stud
    ribbon_sag((-.85, -.18, 1.18), (.85, -.18, 1.0), .3, 'red')  # welcome ribbon, no barrier
    # ground lantern between, flowers, pine sprigs
    lantern(0, -.42, .48, .9)
    L((0, -.42, .1), (0, -.42, .24), .038, .033, 'darkwood', 5)
    for x, c in ((-.45, 'amber'), (-.3, 'red'), (.35, 'cream'), (.5, 'amber')):
        L((x, -.3, .1), (x, -.3, .32), .015, .011, 'moss', 4)
        S((x, -.3, .38), (.065,)*3, c, 0)
    pine_sprig(-1.25, -.3, .1, .85); pine_sprig(1.25, -.3, .1, .85)

def lookout_step_platform_rail():
    road_base(2.2, 1.7)
    # three broad steps up to a small lookout deck (open, friendly)
    B((0, -.55, .16), (1.7, .55, .32), 'stone')
    B((0, -.55, .34), (1.74, .58, .06), 'pine2')
    B((0, -.12, .36), (1.7, .55, .4), 'stone2')
    B((0, -.12, .58), (1.74, .58, .06), 'wood')
    B((0, .32, .58), (1.9, .7, .44), 'wood')                # deck
    for i in range(4):
        B((-.72+i*.48, .32, .82), (.42, .66, .05), 'pine2' if i % 2 else 'wood')
    for sx in (-1, 1):  # rails both sides, front left open to the road
        for y, z in ((-.55, .32), (-.12, .56), (.32, .8)):
            L((sx*.88, y, z), (sx*.88, y, z+.72), .035, .032, 'darkwood', 6)
        L((sx*.88, -.55, 1.04), (sx*.88, .32, 1.52), .04, .04, 'wood', 6)
        L((sx*.88, -.55, .72), (sx*.88, .32, 1.18), .026, .026, 'wood', 5)
        S((sx*.88, .32, 1.58), (.07,)*3, 'brass', 0)
    B((0, .62, 1.28), (1.8, .07, .1), 'wood')               # back rail
    for sx in (-1, 1):
        L((sx*.88, .62, .8), (sx*.88, .62, 1.3), .035, .032, 'darkwood', 6)
    # spyglass on a tripod + lantern on the deck corner
    for a in (.4, 2.5, 4.5):
        L((.35, .3, 1.42), (.35+.34*math.cos(a), .3+.34*math.sin(a), .84), .026, .022, 'darkwood', 5)
    L((.05, .45, 1.5), (.66, .08, 1.76), .07, .095, 'brass', 8)
    L((.66, .08, 1.76), (.82, -.02, 1.84), .105, .105, 'teal', 8)
    lantern(-.68, .48, 1.32, .9)
    L((-.68, .48, .84), (-.68, .48, 1.06), .035, .03, 'darkwood', 5)
    mug(-.35, -.55, .34, 'teal')

def chorling_perch_gate_post():
    road_base(2.0, 1.3)
    # single friendly gate post with a short open fence run
    B((-.62, .28, .78), (.46, .46, 1.45), 'stone')
    B((-.62, .28, .14), (.64, .64, .28), 'stone2')
    B((-.62, .28, 1.58), (.58, .58, .16), 'slate')
    S((-.62, .28, 1.72), (.14, .13, .08), 'snow', 0)
    B((-.62, .03, .95), (.28, .05, .42), 'cream')           # blank plaque
    for i in range(3):  # low open fence rails trailing away
        x = -.05+i*.5
        B((x, .38, .42), (.1, .1, .84), 'darkwood')
        S((x, .38, .9), (.065,)*3, 'brass', 0)
    L((-.4, .38, .72), (1.0, .38, .72), .035, .035, 'wood', 6)
    L((-.4, .38, .42), (1.0, .38, .42), .03, .03, 'wood', 6)
    # OPEN perch: branch from the post, swing, cushion, dishes -- never caged
    L((-.62, .05, 1.45), (.55, -.28, 1.68), .05, .036, 'wood', 6)
    L((-.2, -.08, 1.56), (-.32, -.3, 1.8), .026, .017, 'wood', 5)
    for x, y, z, c in ((-.36, -.34, 1.86, 'pine2'), (-.16, -.24, 1.74, 'pine'), (.3, -.34, 1.78, 'pine2')):
        S((x, y, z), (.13, .1, .12), c, 0)
    for sx in (-1, 1):
        L((.28+sx*.2, -.26, 1.64), (.28+sx*.2, -.26, 1.14), .013, .013, 'rope', 4)
    L((.04, -.26, 1.12), (.52, -.26, 1.12), .033, .029, 'wood', 6)
    S((.28, -.26, 1.2), (.19, .14, .085), 'cushion', 0)     # nest cushion on swing
    C((.62, -.52, .18), .23, .13, .16, 'teal', 9)           # dewberry dish
    for i in range(5):
        a = i*1.4
        S((.62+.1*math.cos(a), -.52+.1*math.sin(a), .3), (.055,)*3, 'cushion', 0)
    C((.08, -.58, .16), .19, .11, .14, 'slate2', 9)         # water dish
    C((.08, -.58, .24), .15, .15, .02, 'teal2', 9)
    lantern(-.95, -.42, .62, .9)
    L((-.95, -.42, .1), (-.95, -.42, .36), .036, .032, 'darkwood', 5)

PROPS = [('lower_road_gate_arch', lower_road_gate_arch, 'Open lower-road gate arch: stone posts, swung-back gate leaves, twin lanterns, welcome ribbon'),
         ('watch_post_lantern_pair_stand', watch_post_lantern_pair_stand, 'Watch-post lantern pair stand: two lanterns at answering heights on one cross arm'),
         ('answering_lantern_beacon_post', answering_lantern_beacon_post, 'Answering lantern beacon post: tall beacon light with a smaller reply lantern'),
         ('road_milestone_blank_waymarks', road_milestone_blank_waymarks, 'Road milestone with blank waymark panels (no numerals) and a foot lantern'),
         ('toll_free_passage_signpost', toll_free_passage_signpost, 'Toll-free passage signpost: three blank boards, welcome ribbon, empty bowl'),
         ('watch_shelter_bench_roof', watch_shelter_bench_roof, 'Watch shelter bench with snow pitched roof, cushions and shelter lantern'),
         ('supply_crate_stack_mugs', supply_crate_stack_mugs, 'Supply crate stack with sacks, jars, bread and mugs for travellers'),
         ('road_mender_tool_rack', road_mender_tool_rack, 'Road-mender tool rack: shovel, rake, mallet, saw, planks, bucket and rope'),
         ('cloak_peg_rail', cloak_peg_rail, 'Snow/rain cloak peg rail: three cloaks, hats and scarves under a snow hood'),
         ('boundary_stone_pair_ribbon', boundary_stone_pair_ribbon, 'Boundary stone pair joined by a welcome ribbon, ground lantern between'),
         ('lookout_step_platform_rail', lookout_step_platform_rail, 'Lookout step platform with rails, spyglass tripod and deck lantern'),
         ('chorling_perch_gate_post', chorling_perch_gate_post, 'Open Chorling perch on a gate post: branch, swing, dewberry dish, never caged')]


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
kit, mat = 'northwatch', 'NorthwatchVertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_northwatch.py',
         tri_budget=TRI_BUDGET, props=rows), indent=2) + '\n')
print('DONE', len(all_rows), flush=True)

if sheet_path:
    clear(); sheet_path.parent.mkdir(parents=True, exist_ok=True)
    for i, row in enumerate(all_rows):
        bpy.ops.import_scene.gltf(filepath=str(ROOT / 'art/models' / row['kit'] / (row['id'] + '.glb')))
        for ob in bpy.context.selected_objects:
            if ob.parent is None:
                ob.location = ((i % 4) * 5.2 - 7.8, -(i // 4) * 6.4 + 6.4, 0)
    bpy.ops.mesh.primitive_plane_add(size=80, location=(0, 0, -.01))
    pl = bpy.context.object; pm = bpy.data.materials.new('g'); pm.use_nodes = True
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.55, .56, .52, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.74, .78, .8, 1); sc.world = w
    sun = bpy.data.lights.new('s', 'SUN'); sun.energy = 3.5
    so = bpy.data.objects.new('s', sun); so.rotation_euler = (math.radians(50), 0, math.radians(-30))
    sc.collection.objects.link(so)
    cam = bpy.data.cameras.new('c'); cam.type = 'ORTHO'; cam.ortho_scale = 22.5
    co = bpy.data.objects.new('c', cam); co.location = (0, -28, 16)
    co.rotation_euler = (math.radians(62), 0, 0); sc.collection.objects.link(co); sc.camera = co
    # Low-sample Cycles (Workbench needs libEGL, absent on this machine)
    sc.render.engine = 'CYCLES'; sc.cycles.samples = 6; sc.cycles.device = 'CPU'
    sc.render.resolution_x = 1900; sc.render.resolution_y = 1425
    sc.render.filepath = str(sheet_path); bpy.ops.render.render(write_still=True)
    print('SHEET', sheet_path, flush=True)
