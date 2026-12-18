"""Hollow Hand kit: Chapter IV Hollow Hand / Hob Wickerby dressing --
chalk hands pressed on dark switches, machines switched off so the
truth can be heard, Hob's workbench, unlit lamps, a hand-shaped hollow,
lever rows, chalk buckets, cable spool, salamander warming stone,
lamp-tender's stool, a blank OFF notice board and an open Chorling
perch dusted with chalk. Cozy storybook, never grim, no species-coded
villains. NO open mystery is answered visually: no energy-source
explanation, no Bell maker/crack, no XII, no Listener, no wall
builder; boards/notebooks blank; Chorling perch open, never caged.
Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_hollow_hand.py -- [--sheet /abs/sheet.png]
Writes art/models/hollow_hand/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE
vertex-colour material. Palette: root brown, brass, chalk white,
slate/dark iron (switched-off machines), unlit amber glass, moss.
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
random.seed(3604)
PAL = dict(root='6e4a2f', root2='8a6238', darkroot='4a3220', bark='5c4028',
           brass='b08a4c', brass2='d9b06a', amber='ffb84e', amber2='ffe6a8',
           amberdark='8a5a2a', amberdim='6e4a26',
           cream='fff3d0', canvas='f0dfb8', paper='fff8e6', chalk='f7f3e8',
           chalkdim='d8d2c2', slate='3c4148', slate2='545a63', iron='4a4f58',
           dark='2c2f34', teal='2e7a7a', lumen='7fe8d8',
           moss='5c9a4c', moss2='9ad67a', russet='c96a3a', russet2='e08a52',
           red='b84a3c', stone='a89a80', stone2='8d8272', rope='c8a878',
           soil='7a6248', blanket='a85a4c', blanket2='e3c46a', pillow='f2e2c8')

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

# ---------------- shared Hollow Hand helpers ----------------
def ground(w=2.6, d=1.9, c='root'):
    for z, r, cc, h in ((.05, w/2, c, .1), (.115, w/2-.32, 'slate2', .05), (.145, w/2-.58, 'canvas', .03)):
        o = C((0, 0, z), r, r-.1, h, cc, 10)
        o.scale = (1, d/w, 1)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

def chalk_hand(x, y, z, s=1.0, c='chalk'):
    """White chalk hand print on a front (-Y) face at y: palm + 4 fingers
    + thumb, flattened boxes/spheres. z is palm centre."""
    S((x, y, z), (.17*s, .035*s, .19*s), c, 0)                      # palm
    for dx, fh in ((-0.135, .20), (-0.045, .27), (0.045, .25), (0.13, .18)):
        B((x+dx*s, y, z+(.16+fh/2)*s), (.065*s, .05*s, fh*s), c, (0, math.radians(dx*40), 0))
        S((x+dx*s*1.08, y, z+(.16+fh)*s), (.038*s, .03*s, .045*s), c, 0)  # fingertip
    B((x-.21*s, y, z+.02*s), (.06*s, .05*s, .22*s), c, (0, math.radians(38), 0))  # thumb
    S((x, y+.005, z-.2*s), (.13*s, .03*s, .07*s), 'chalkdim' if c == 'chalk' else c, 0)  # smudge

def lamp(x, y, z, s=1.0, lit=True):
    glass, core = ('amber', 'amber2') if lit else ('amberdark', 'amberdim')
    C((x, y, z+.28*s), .19*s, .08*s, .16*s, 'brass', 8)
    S((x, y, z+.28*s), (.055*s,)*3, 'brass2', 0)
    S((x, y, z), (.16*s, .14*s, .19*s), glass, 0)
    S((x, y, z), (.095*s, .085*s, .12*s), core, 0)
    C((x, y, z-.25*s), .14*s, .1*s, .1*s, 'brass', 8)
    for sx in (-1, 1):
        L((x+sx*.15*s, y, z-.22*s), (x+sx*.15*s, y, z+.22*s), .016*s, .016*s, 'brass2', 4)

def mug(x, y, z, c):
    C((x, y, z+.08), .08, .065, .16, c, 7)
    C((x, y, z+.165), .065, .065, .015, 'cream', 7)
    ring((x+.095, y, z+.08), .05, .015, c, rot=(0, math.pi/2, 0), maj=7, mnr=3)

def stool(x, y, z0=.12):
    C((x, y, z0+.42), .26, .23, .08, 'root2', 9)
    for i in range(3):
        a = i*math.tau/3 + .5
        L((x+.17*math.cos(a), y+.17*math.sin(a), z0), (x+.13*math.cos(a), y+.13*math.sin(a), z0+.4),
          .035, .03, 'darkroot', 5)

def lever(x, y, z, down=True, s=1.0):
    """Big switch lever on a front face; down = OFF."""
    C((x, y, z), .13*s, .13*s, .1*s, 'brass', 9, (math.pi/2, 0, 0))   # pivot boss
    S((x, y-.06*s, z), (.06*s,)*3, 'brass2', 0)
    tip = (x, y-.34*s, z-.52*s) if down else (x, y-.34*s, z+.52*s)
    L((x, y-.05*s, z), tip, .04*s, .032*s, 'iron', 6)
    S(tip, (.11*s,)*3, 'red' if down else 'moss', 0)                   # knob
    # slot plate behind
    B((x, y+.03*s, z), (.16*s, .04*s, 1.0*s), 'dark')

def chalk_sticks(x, y, z, n=3, lying=True):
    for i in range(n):
        if lying:
            L((x+i*.09, y, z), (x+i*.09+.05, y+.3, z+.01), .028, .024, 'chalk', 6)
        else:
            L((x+i*.08-.08, y, z), (x+i*.08-.06, y+.02, z+.34), .028, .024, 'chalk', 6)

def root_arch(w=2.6, h=2.5, y=.55):
    for sx in (-1, 1):
        L((sx*w/2, y, .05), (sx*w/2*.92, y, h*.62), .09, .07, 'bark', 7)
        L((sx*w/2*.92, y, h*.62), (sx*w*.18, y, h), .07, .045, 'root', 6)
        B((sx*w/2, y, .16), (.36, .3, .3), 'moss', (0, 0, .4))
    L((-w*.18, y, h), (w*.18, y, h+.06), .045, .04, 'root', 6)

# ---------------- Hollow Hand kit ----------------
def chalk_hand_switch_post():
    ground(2.7, 1.9)
    # post with a big lever thrown OFF and a chalk hand on the panel
    L((0, .25, .05), (0, .25, 2.3), .11, .09, 'bark', 8)
    C((0, .25, .16), .42, .34, .3, 'stone2', 9)
    B((0, .18, 1.55), (1.15, .18, 1.5), 'slate')               # switch panel
    B((0, .07, 1.55), (1.0, .06, 1.34), 'slate2')
    B((0, .12, 2.36), (1.35, .5, .1), 'darkroot', (math.radians(14), 0, 0))  # cap roof
    lever(-.28, .02, 1.62, down=True, s=1.15)
    chalk_hand(.3, .02, 1.5, s=1.25)
    for sx in (-1, 1):                                         # corner bolts
        for zz in (.95, 2.15):
            S((sx*.46, .02, zz), (.05, .04, .05), 'brass', 0)
    C((.28, -.35, .3), .2, .15, .34, 'root2', 8)               # chalk pot at foot
    chalk_sticks(.2, -.38, .42, 3, lying=False)
    B((-.55, -.5, .2), (.5, .35, .12), 'canvas', (0, 0, .3))   # dropped cloth
    S((.75, -.55, .2), (.2, .16, .12), 'moss2', 0)
    lamp(-.95, -.35, .95, .8, lit=False)
    L((-.95, -.35, .1), (-.95, -.35, .66), .036, .03, 'darkroot', 5)

def dark_switch_machine():
    ground(3.1, 2.0)
    # brass-and-root machine gone dark: unlit lamp, chalk hand, lever OFF.
    # What it powered is not shown and not answered.
    B((0, .15, .72), (2.2, .95, 1.2), 'root')                  # root housing
    B((0, -.28, .78), (1.95, .14, 1.05), 'slate')              # dark front plate
    B((0, .15, 1.4), (2.35, 1.05, .14), 'darkroot')            # top beam
    for sx in (-1, 1):
        C((sx*1.02, .15, .28), .2, .24, .5, 'bark', 8)         # root feet
        ring((sx*.78, -.38, 1.05), .17, .04, 'brass', rot=(math.pi/2, 0, 0), maj=10, mnr=3)  # dial rims, blank
        C((sx*.78, -.37, 1.05), .13, .13, .04, 'dark', 10, (math.pi/2, 0, 0))
        L((sx*.78, -.4, 1.05), (sx*.78-.07, -.4, .96), .018, .014, 'chalkdim', 4)  # needle at rest
    lever(-.35, -.36, .78, down=True, s=.95)
    chalk_hand(.38, -.37, .68, s=1.1)
    lamp(0, .1, 1.92, 1.0, lit=False)                          # dark unlit lamp on top
    L((0, .1, 1.42), (0, .1, 1.6), .04, .035, 'brass', 6)
    # cable drooping, disconnected, coiled at the side
    L((1.1, -.1, .9), (1.45, -.45, .45), .045, .04, 'dark', 6)
    ring((1.32, -.6, .24), .26, .055, 'dark', maj=11, mnr=3)
    ring((1.32, -.6, .34), .19, .05, 'slate', maj=10, mnr=3)
    C((-1.3, -.55, .28), .22, .16, .36, 'root2', 8)            # chalk bucket
    chalk_sticks(-1.38, -.58, .4, 3, lying=False)
    S((-1.05, .55, .22), (.24, .18, .14), 'moss', 0)

def hob_wickerby_workbench():
    ground(3.3, 2.1)
    # Hob Wickerby's bench: tools laid down, chalk sticks, mug, stool.
    # A lamp-tender's bench, not a villain's lair.
    B((0, .1, .95), (2.9, 1.05, .13), 'root2')
    B((0, .1, .87), (3.0, 1.15, .05), 'darkroot')
    for sx in (-1, 1):
        for sy in (-1, 1):
            L((sx*1.32, .1+sy*.4, .1), (sx*1.36, .1+sy*.43, .9), .065, .055, 'bark', 6)
    B((0, .1, .32), (2.6, .09, .09), 'root')
    # back tool rail with hanging tools
    for sx in (-1, 1):
        L((sx*1.35, .52, .95), (sx*1.35, .52, 2.15), .05, .042, 'darkroot', 6)
    B((0, .52, 2.08), (2.8, .08, .12), 'root')
    B((0, .5, 1.72), (2.6, .05, .6), 'slate2')                 # dark back board
    chalk_hand(.95, .46, 1.66, s=.85)
    L((-.95, .44, 1.92), (-.95, .44, 1.42), .032, .028, 'root2', 5)  # hammer
    B((-.95, .44, 1.98), (.27, .1, .12), 'iron')
    L((-.5, .44, 1.9), (-.5, .44, 1.44), .03, .036, 'brass', 5)      # wrench
    B((-.57, .44, 2.0), (.06, .08, .18), 'brass', (0, math.radians(18), 0))
    B((-.43, .44, 2.0), (.06, .08, .18), 'brass', (0, math.radians(-18), 0))
    ring((-.05, .42, 1.68), .17, .04, 'rope', rot=(math.pi/2, 0, 0), maj=10, mnr=3)
    # on the bench: open blank notebook, chalk, mug, unlit lamp, parts
    B((-.55, -.05, 1.05), (.72, .52, .05), 'paper', (0, 0, .12))      # blank notebook
    B((-.55, -.05, 1.02), (.78, .56, .03), 'russet', (0, 0, .12))
    chalk_sticks(.05, -.28, 1.05, 3)
    mug(.55, .28, 1.02, 'teal')
    lamp(1.15, .25, 1.42, .9, lit=False)
    C((1.15, .25, 1.06), .15, .19, .1, 'brass', 9)
    ring((.95, -.25, 1.08), .14, .04, 'brass', maj=9, mnr=3)         # spare gear ring
    for i in range(3):
        S((.68+i*.14, -.32, 1.07), (.05,)*3, 'brass2', 0)            # loose bolts
    B((-1.15, .2, 1.12), (.4, .34, .2), 'canvas')                     # folded cloth
    stool(-.35, -.78)
    C((1.25, -.7, .3), .24, .18, .4, 'root2', 8)                     # chalk bucket by bench
    chalk_sticks(1.16, -.73, .44, 3, lying=False)

def chalk_hand_lamp_unlit():
    ground(2.5, 1.8)
    # lamp post gone dark, chalk hand pressed on its base
    B((0, 0, .45), (1.05, .82, .9), 'stone2')                  # stone plinth
    B((0, 0, .93), (1.18, .92, .1), 'stone')
    L((0, 0, .45), (0, 0, 2.15), .07, .055, 'iron', 8)
    ring((0, 0, 1.05), .11, .035, 'brass', maj=9, mnr=3)
    ring((0, 0, 1.72), .1, .032, 'brass', maj=9, mnr=3)
    chalk_hand(0, -.43, .42, s=.85)
    lamp(0, 0, 2.48, 1.25, lit=False)                          # unlit amber glass
    # small switch box on the post, lever OFF
    B((.28, -.05, 1.32), (.34, .22, .55), 'slate')
    lever(.28, -.17, 1.36, down=True, s=.55)
    S((.62, -.55, .2), (.22, .17, .13), 'moss2', 0)
    S((-.68, -.45, .18), (.18, .15, .11), 'moss', 0)
    C((-.55, .45, .26), .2, .15, .34, 'root2', 8)
    chalk_sticks(-.62, .42, .38, 2, lying=False)

def hand_hollow_wall_panel():
    ground(3.0, 1.7)
    # root-and-stone panel with a hand-shaped hollow: dark hand
    # silhouette recessed in the middle, chalk dust on the rim.
    root_arch(2.9, 2.65, .5)
    B((0, .4, 1.32), (2.35, .22, 2.15), 'stone2')
    B((0, .27, 1.32), (2.1, .08, 1.9), 'stone')
    for sx in (-1, 1):                                         # root ribs over stone
        L((sx*1.05, .2, .3), (sx*.95, .2, 2.3), .06, .045, 'bark', 6)
        S((sx*1.02, .12, .42), (.15, .1, .13), 'moss2', 0)
    # the hollow: big dark hand, slightly recessed, chalk rim behind it
    chalk_hand(0, .2, 1.28, s=2.05, c='chalkdim')
    chalk_hand(0, .16, 1.28, s=1.85, c='dark')
    # small chalk hand prints either side, like visitors tried the fit
    chalk_hand(-.82, .2, .72, s=.7)
    chalk_hand(.85, .2, 1.95, s=.62)
    lamp(-1.18, -.35, .95, .8, lit=False)
    L((-1.18, -.35, .1), (-1.18, -.35, .66), .036, .03, 'darkroot', 5)
    stool(1.05, -.55)
    C((.55, -.62, .26), .2, .15, .34, 'root2', 8)
    chalk_sticks(.47, -.65, .38, 3, lying=False)

def switch_lever_row():
    ground(3.2, 1.9)
    # row of three big levers on a root frame; the middle one is down.
    for sx in (-1, 1):
        L((sx*1.35, .3, .05), (sx*1.35, .3, 1.95), .08, .065, 'bark', 7)
        C((sx*1.35, .3, .14), .3, .24, .26, 'stone2', 8)
    B((0, .3, 1.78), (2.95, .16, .3), 'darkroot')
    B((0, .3, .55), (2.95, .16, .24), 'root')
    B((0, .22, 1.16), (2.7, .1, 1.05), 'slate')                # panel
    lever(-.88, .15, 1.2, down=False, s=1.0)
    lever(0, .15, 1.2, down=True, s=1.1)
    lever(.88, .15, 1.2, down=False, s=1.0)
    chalk_hand(0, .14, .8, s=.65)                             # chalk hand under the OFF lever
    for x in (-.88, .88):
        S((x, .12, 1.72), (.07, .05, .07), 'amber', 0)         # small lit tell-tales
    S((0, .12, 1.72), (.07, .05, .07), 'dark', 0)              # middle one dark
    # cables dropping from the frame, one unplugged and coiled
    for x in (-.88, .88):
        L((x, .3, .45), (x, .55, .08), .04, .036, 'dark', 6)
    L((0, .3, .45), (.35, -.25, .12), .04, .036, 'dark', 6)
    ring((.62, -.5, .2), .24, .05, 'dark', maj=11, mnr=3)
    C((-1.15, -.6, .28), .22, .16, .36, 'root2', 8)
    chalk_sticks(-1.23, -.63, .4, 3, lying=False)
    S((1.25, -.65, .2), (.2, .16, .12), 'moss2', 0)

def chalk_bucket_tools():
    ground(2.6, 1.9)
    # the chalking kit left by a switch: bucket of chalk, brush, cloth,
    # spare sticks in a tray, small stool. Someone was here recently.
    C((-.45, 0, .48), .46, .36, .78, 'root2', 11)              # big bucket
    ring((-.45, 0, .82), .45, .045, 'brass', maj=12, mnr=3)
    ring((-.45, 0, .3), .4, .04, 'brass', maj=12, mnr=3)
    C((-.45, 0, .86), .4, .4, .05, 'chalkdim', 11)             # chalk dust surface
    chalk_hand(-.45, -.44, .42, s=.8)
    for i in range(5):                                         # chalk sticks standing in bucket
        a = i*1.25
        L((-.45+.2*math.cos(a), .18*math.sin(a), .8),
          (-.45+.24*math.cos(a), .22*math.sin(a), 1.06), .032, .028, 'chalk', 6)
    ring((-.45, 0, 1.08), .42, .028, 'rope', rot=(0, math.pi/2.6, 0), maj=11, mnr=3)  # handle
    # tray of spare sticks + brush
    B((.62, -.35, .24), (1.0, .62, .1), 'darkroot')
    B((.62, -.35, .32), (.88, .5, .05), 'canvas')
    chalk_sticks(.32, -.52, .38, 4)
    L((.85, -.15, .38), (1.05, .18, .4), .035, .04, 'root2', 6)   # brush handle
    B((1.08, .24, .38), (.16, .2, .09), 'chalk', (0, 0, -.5))     # chalky brush head
    B((.55, .5, .2), (.62, .42, .09), 'canvas', (0, 0, .25))      # folded dust cloth
    B((.55, .5, .28), (.5, .34, .07), 'chalkdim', (0, 0, .1))
    stool(-1.05, -.62)
    mug(-1.05, -.62, .62, 'russet')
    lamp(1.15, .55, .9, .8, lit=True)                          # one warm lamp still lit
    L((1.15, .55, .1), (1.15, .55, .62), .036, .03, 'darkroot', 5)

def coiled_cable_spool():
    ground(2.8, 2.0)
    # big cable spool set diagonal so flange + coils both read from the
    # camera, dark cable coiled, loose end unplugged with a brass plug.
    a = math.radians(38)
    u = Vector((math.cos(a), math.sin(a), 0))
    rot = Vector((u.x, u.y, 0)).to_track_quat('Z', 'Y').to_euler()
    for sgn in (-1, 1):
        c = u * (sgn * .62)
        C((c.x, c.y, .95), .84, .84, .12, 'root2', 12, rot)    # flanges
        ring((c.x + u.x*sgn*.07, c.y + u.y*sgn*.07, .95), .84, .05, 'darkroot', rot=rot, maj=13, mnr=3)
        # flange spokes on the outer face
        for k in range(3):
            aa = k * math.tau / 3 + .4
            off = Vector((math.cos(aa) * .45, 0, math.sin(aa) * .45))
            # rotate offset around spool axis approx via z-rotation of x part
            ox = off.x * math.cos(a) ; oy = off.x * math.sin(a)
            B((c.x + u.x*sgn*.1 + ox, c.y + u.y*sgn*.1 + oy, .95 + off.z),
              (.5, .09, .09), 'darkroot', (0, -aa, a))
    c0, c1 = u * -.58, u * .58
    L((c0.x, c0.y, .95), (c1.x, c1.y, .95), .42, .42, 'bark', 10)  # drum core
    for i in range(5):                                         # cable coils (low-seg tori)
        c = u * (-.42 + i * .21)
        ring((c.x, c.y, .95), .58, .1, 'dark' if i % 2 == 0 else 'slate',
             rot=rot, maj=12, mnr=3)
    c0, c1 = u * -.78, u * .78
    L((c0.x, c0.y, .95), (c1.x, c1.y, .95), .12, .12, 'iron', 8)   # axle
    for sgn in (-1, 1):
        c = u * (sgn * .78)
        B((c.x, c.y, .42), (.14, .7, .8), 'darkroot', (0, 0, a))   # support cheeks
    # leaning slate tag with chalk hand at the front
    B((-1.02, -.58, .42), (.56, .07, .72), 'slate', (math.radians(-10), 0, .15))
    chalk_hand(-1.02, -.64, .4, s=.62)
    # loose cable end trailing to an unplugged brass plug
    L((.3, -.5, .55), (.75, -.85, .18), .055, .05, 'dark', 6)
    ring((.95, -.75, .16), .2, .05, 'dark', maj=10, mnr=3)
    C((1.22, -.55, .2), .09, .11, .26, 'brass', 8, (math.radians(70), 0, -.6))
    for dx in (-.04, .04):
        L((1.3+dx, -.42, .28), (1.36+dx, -.3, .34), .016, .014, 'brass2', 4)  # prongs
    S((-1.15, -.65, .2), (.2, .16, .12), 'moss2', 0)
    C((1.15, .55, .26), .2, .15, .34, 'root2', 8)
    chalk_sticks(1.07, .52, .38, 2, lying=False)

def salamander_warming_stone():
    ground(2.9, 2.0)
    # flat warm stone for salamander guests by a dark switch: moss,
    # cushion ring, shallow dish, one small unlit lamp. No animal figure.
    S((0, 0, .32), (1.05, .72, .3), 'stone', 0)                # broad flat stone
    S((0, -.05, .52), (.78, .5, .16), 'stone2', 0)
    S((-.15, -.12, .62), (.42, .28, .09), 'amber', 0)          # warm patch
    S((-.15, -.12, .66), (.26, .17, .06), 'amber2', 0)
    ring((.62, .28, .58), .3, .1, 'russet', maj=9, mnr=3)      # cushion ring to curl in
    C((.62, .28, .52), .26, .26, .06, 'canvas', 10)
    for x, y in ((-1.05, .5), (-.4, .68), (.35, .66), (1.08, .45)):
        S((x, y, .26), (.24, .18, .16), 'moss', 0)             # moss mounds
        S((x+.08, y-.08, .38), (.12, .09, .08), 'moss2', 0)
    C((-1.0, -.62, .22), .26, .15, .15, 'teal', 10)            # shallow water dish
    C((-1.0, -.62, .3), .2, .2, .02, 'lumen', 10)
    C((.95, -.65, .2), .22, .13, .14, 'russet', 10)            # snack dish
    for i in range(4):
        a = i*1.6
        S((.95+.09*math.cos(a), -.65+.08*math.sin(a), .3), (.05,)*3, 'amber', 0)
    lamp(-1.18, .5, .92, .8, lit=False)                        # small unlit lamp
    L((-1.18, .5, .1), (-1.18, .5, .64), .036, .03, 'darkroot', 5)
    chalk_hand(.3, -.62, .32, s=.6)                            # chalk hand on stone edge
    B((-.55, -.78, .18), (.7, .34, .06), 'blanket', (0, 0, .15))  # folded blanket

def lamp_tender_stool_lantern():
    ground(2.6, 1.9)
    # lamp-tender's rest: stool with a lantern resting on it, blank
    # notebook, mug, chalk sticks -- Hob sat here and listened.
    stool(-.45, -.1)
    lamp(-.45, -.1, .95, 1.0, lit=False)                       # lantern resting, dark
    B((.45, -.35, .18), (.8, .6, .24), 'root')                 # crate
    B((.45, -.35, .32), (.72, .54, .04), 'teal', (0, 0, -.18))
    B((.45, -.35, .36), (.66, .48, .05), 'paper', (0, 0, -.18)) # blank notebook on crate
    chalk_sticks(.18, -.68, .16, 2)
    mug(.95, .25, .14, 'russet')
    # hanging spare lantern from a root crook, also unlit
    L((.95, .5, .05), (.95, .5, 1.85), .055, .045, 'bark', 7)
    L((.95, .5, 1.8), (.45, .3, 2.0), .04, .03, 'root2', 6)
    L((.45, .3, 2.0), (.45, .3, 1.78), .014, .014, 'rope', 4)
    lamp(.45, .3, 1.42, .85, lit=False)
    C((.95, .5, .13), .26, .2, .24, 'stone2', 8)
    B((.95, .38, 1.05), (.55, .08, .72), 'slate')              # slate tag on the crook post
    chalk_hand(.95, .32, 1.0, s=.6)
    S((-1.0, .55, .2), (.22, .17, .13), 'moss2', 0)
    B((-1.0, -.7, .18), (.55, .36, .1), 'blanket', (0, 0, .3)) # folded cloak

def blank_off_notice_board():
    ground(2.9, 1.7)
    # notice board for the switch-off: big blank sheet, pinned blank
    # notes, chalk hand in the corner. Nothing written anywhere.
    root_arch(2.8, 2.65, .5)
    for sx in (-1, 1):
        L((sx*1.08, .35, .05), (sx*1.08, .35, 2.32), .065, .052, 'bark', 7)
    B((0, .35, 1.48), (2.3, .09, 1.7), 'slate2')
    B((0, .29, 1.48), (2.05, .04, 1.46), 'slate')
    B((0, .35, 2.42), (2.5, .36, .08), 'darkroot', (math.radians(12), 0, 0))
    B((-.42, .24, 1.52), (.95, .02, 1.15), 'paper', (0, 0, .03))   # big blank sheet
    B((-.42, .21, 2.06), (.06, .04, .06), 'brass')
    B((-.42, .21, .98), (.06, .04, .06), 'brass')
    notes = [(.52, .45), (.88, .38), (.55, -.05), (.9, -.12), (.6, -.52), (.25, -.55)]
    for i, (dx, dz) in enumerate(notes):
        B((dx, .24, 1.48+dz), (.3, .02, .38), 'cream' if i % 3 else 'paper',
          (0, 0, .08 if i % 2 else -.06))
        B((dx, .21, 1.48+dz+.17), (.05, .04, .05), 'brass')
    chalk_hand(-.98, .22, .88, s=.72)                          # chalk hand, bottom corner
    # a small lever beside the board, OFF, and a bench below
    B((1.32, .1, 1.0), (.3, .24, .8), 'slate')
    lever(1.32, -.03, 1.05, down=True, s=.6)
    B((-.2, -.5, .5), (1.9, .34, .09), 'root2')
    for sx in (-1, 1):
        B((sx*.8-.2, -.5, .28), (.11, .28, .4), 'darkroot')
    mug(-.75, -.5, .55, 'teal')
    C((.45, -.55, .28), .2, .15, .34, 'root2', 8)
    chalk_sticks(.37, -.58, .4, 3, lying=False)
    lamp(-1.25, -.35, .95, .8, lit=False)
    L((-1.25, -.35, .1), (-1.25, -.35, .66), .036, .03, 'darkroot', 5)

def chorling_open_perch_chalk():
    ground(2.8, 1.9)
    # OPEN Chorling perch, chalk-dusted, warm lamp lit. Never caged:
    # branch, swing, nest bowl, berry dish. A small chalk hand print
    # on the post says a friend was here.
    L((-.7, -.15, .05), (-.7, -.15, 1.55), .06, .048, 'bark', 7)
    C((-.7, -.15, .12), .27, .21, .2, 'stone2', 9)
    B((-.7, -.2, .68), (.52, .06, .78), 'slate')               # slate tag on perch post
    chalk_hand(-.7, -.25, .64, s=.62)
    L((-.7, -.15, 1.5), (.4, -.22, 1.72), .055, .038, 'root2', 6)
    L((-.4, -.18, 1.6), (-.68, -.45, 1.9), .03, .02, 'root2', 5)
    L((0, -.2, 1.68), (.18, -.5, 1.94), .028, .018, 'root2', 5)
    for x, y, z, c in ((-.7, -.5, 1.96, 'moss2'), (-.25, -.42, 1.76, 'moss'), (.2, -.54, 1.98, 'moss2')):
        S((x, y, z), (.13, .1, .12), c, 0)
    # chalk dusting along the branch: pale flattened patches
    for x, z in ((-.5, 1.58), (-.15, 1.66), (.2, 1.72)):
        S((x, -.2, z), (.14, .07, .045), 'chalkdim', 0)
    ring((-.7, -.15, 1.0), .085, .026, 'rope', maj=9, mnr=3)
    for sx in (-1, 1):                                         # open swing perch
        L((-.1+sx*.22, -.2, 1.64), (-.1+sx*.22, -.2, 1.12), .014, .014, 'rope', 4)
    L((-.37, -.2, 1.1), (.17, -.2, 1.1), .035, .03, 'root2', 6)
    S((-.1, -.2, 1.19), (.2, .15, .09), 'amber', 0)
    S((-.1, -.2, 1.26), (.13, .09, .04), 'chalkdim', 0)        # chalk dust on cushion
    C((-.95, .55, .3), .3, .34, .5, 'bark', 9)                 # nest stump
    C((-.95, .55, .56), .34, .24, .14, 'blanket', 10)
    ring((-.95, .55, .64), .3, .07, 'blanket2', maj=11, mnr=3)
    C((.2, -.7, .22), .25, .15, .16, 'teal', 10)              # berry dish
    for i in range(5):
        a = i*1.4
        S((.2+.1*math.cos(a), -.7+.1*math.sin(a), .34), (.055,)*3, 'russet2', 0)
    C((-.5, -.75, .2), .21, .13, .14, 'stone', 10)             # water dish
    C((-.5, -.75, .28), .17, .17, .02, 'lumen', 10)
    lamp(.62, -.6, .88, .9, lit=True)                          # warm lamp, lit -- chapter ends on a light
    L((.62, -.6, .1), (.62, -.6, .6), .036, .03, 'darkroot', 5)
    B((.95, .45, .55), (.85, .5, .95), 'slate')                # dark switch box behind, OFF
    lever(.95, .18, .62, down=True, s=.62)
    chalk_hand(.95, .17, .84, s=.42)

PROPS = [('chalk_hand_switch_post', chalk_hand_switch_post, 'Switch post with big lever thrown OFF, white chalk hand print on the slate panel, chalk pot and unlit lamp at its foot'),
         ('dark_switch_machine', dark_switch_machine, 'Brass-and-root switch machine gone dark: unlit lamp on top, blank dials at rest, lever OFF, chalk hand on the front plate, cable unplugged and coiled (what it powered is not shown)'),
         ('hob_wickerby_workbench', hob_wickerby_workbench, "Hob Wickerby's workbench: hammer, wrench and rope on a dark back board with a chalk hand, blank notebook, chalk sticks, mug, unlit lamp, stool and chalk bucket"),
         ('chalk_hand_lamp_unlit', chalk_hand_lamp_unlit, 'Lamp post gone dark with unlit amber glass, chalk hand pressed on its stone base, small switch box with lever OFF'),
         ('hand_hollow_wall_panel', hand_hollow_wall_panel, 'Root-and-stone wall panel with a hand-shaped hollow (dark hand silhouette with chalk-dusted rim), small chalk hand prints either side, unlit lamp and stool'),
         ('switch_lever_row', switch_lever_row, 'Row of three big switch levers on a root frame, middle lever down/OFF with dark tell-tale and chalk hand beneath it, one cable unplugged and coiled'),
         ('chalk_bucket_tools', chalk_bucket_tools, 'Chalking kit left by a switch: bucket of chalk sticks with chalk hand on its side, tray of spare sticks, chalky brush, dust cloth, stool, mug and one warm lamp still lit'),
         ('coiled_cable_spool', coiled_cable_spool, 'Big cable spool with dark cable coiled on the drum, loose end trailing to an unplugged brass plug, chalk hand on the flange'),
         ('salamander_warming_stone', salamander_warming_stone, 'Flat salamander warming stone with warm amber patch, cushion ring, moss mounds, water and snack dishes, small unlit lamp and chalk hand on the edge (no animal figure)'),
         ('lamp_tender_stool_lantern', lamp_tender_stool_lantern, "Lamp-tender's rest: stool with a dark lantern resting on it, blank notebook on a crate, mug, spare unlit lantern hanging from a root crook, chalk hand on the post"),
         ('blank_off_notice_board', blank_off_notice_board, 'Blank OFF notice board: big blank sheet and pinned blank notes, nothing written, chalk hand in the corner, small lever OFF beside it, bench and unlit lamp below'),
         ('chorling_open_perch_chalk', chorling_open_perch_chalk, 'Open Chorling perch dusted with chalk: branch, swing cushion, nest bowl, berry and water dishes, warm lamp lit, dark switch box OFF behind, never caged')]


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
    for old in list(bpy.data.materials):
        if old.name.startswith(mat_name): bpy.data.materials.remove(old)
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
kit, mat = 'hollow_hand', 'HollowHandVertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_hollow_hand.py',
         tri_budget=TRI_BUDGET, props=rows), indent=2) + '\n')
print('DONE', len(all_rows), flush=True)

if sheet_path:
    clear(); sheet_path.parent.mkdir(parents=True, exist_ok=True)
    for i, row in enumerate(all_rows):
        bpy.ops.import_scene.gltf(filepath=str(ROOT / 'art/models' / row['kit'] / (row['id'] + '.glb')))
        for ob in bpy.context.selected_objects:
            if ob.parent is None:
                ob.location = ((i % 4) * 5.6 - 8.4, -(i // 4) * 7.2 + 7.2, 0)
    bpy.ops.mesh.primitive_plane_add(size=80, location=(0, 0, -.01))
    pl = bpy.context.object; pm = bpy.data.materials.new('g'); pm.use_nodes = True
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.32, .26, .2, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.42, .36, .3, 1); sc.world = w
    sun = bpy.data.lights.new('s', 'SUN'); sun.energy = 3.5
    so = bpy.data.objects.new('s', sun); so.rotation_euler = (math.radians(50), 0, math.radians(-30))
    sc.collection.objects.link(so)
    cam = bpy.data.cameras.new('c'); cam.type = 'ORTHO'; cam.ortho_scale = 24.5
    co = bpy.data.objects.new('c', cam); co.location = (0, -28, 16)
    co.rotation_euler = (math.radians(62), 0, 0); sc.collection.objects.link(co); sc.camera = co
    sc.render.engine = 'CYCLES'; sc.cycles.samples = 8; sc.cycles.device = 'CPU'
    sc.render.resolution_x = 1900; sc.render.resolution_y = 1425
    sc.render.filepath = str(sheet_path); bpy.ops.render.render(write_still=True)
    print('SHEET', sheet_path, flush=True)
