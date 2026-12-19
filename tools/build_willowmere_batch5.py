"""Willowmere batch 5 kit: Reedmarsh whisper-chain / chain-of-whispers
set dressing (story bible digest, Ch II Willowmere). Frogs keep
the croak beat, turtles run the ferry tickets, owls lock letters
for the night run, small moss bells mark the Quiet Chorus, a
chalk hand marks the Hollow Hand, a ring of ears marks the Court
of Listeners, Chorlings ride an open lantern float, never caged;
lantern light ends every cluster. Lean by design (ratchet: kit
avg must not regress): fewer, larger primitives, avg <=750 tris. Procedural
low-poly GLBs, primitives only. NO open mystery answered: no Bell
maker/crack, no energy source, no XII, no Listener, no wall
builder, no Chorling origins. Letters/boards blank. Willowmere
decor rule: each prop is a self-contained replace/merge cluster.

Run: blender --background --factory-startup --python tools/build_willowmere_batch5.py -- [--sheet /abs/sheet.png]
Writes art/models/willowmere_batch5/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE
vertex-colour material. Palette: fog green, reed gold, lantern amber,
lily pink, turtle slate, moss, marsh teal water, chalk cream.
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
random.seed(121908)
PAL = dict(wood='8a6a48', wood2='a8845c', darkwood='5f4630', bark='6e5138',
           weathered='9a8a72', pale='e8d3a8', cream='fff3d0', paper='fff8e6',
           chalk='f4f1e4', amber='ffb84e', amber2='ffe6a8', brass='b08a4c',
           brass2='d9b06a', reed='c9b458', reed2='a8a04e', sage='7ea08a',
           fog='9db8a4', moss='5e8a4e', moss2='7aa85e', lily='d9a7b8',
           lily2='eec3d2', pad='4e8a5e', pad2='6aa86e', water='3e7a7e',
           water2='5e9a9e', mirror='bfe3e2', slate='4f6f7a', stone='a89a80',
           stone2='8d8272', stone3='c2b49a', rope='c8a878', frog='6aa84e',
           frog2='8ac46a', shell='5e7a52', shell2='7a9a62', dew='9fd8e0',
           cushion='b85e6a', cushion2='e3c46a', teal='2e7a7a', dark='3a322a',
           peat='4a3826', heron='b8c4c8', berry='8e3a5e', ear='e8b8a0')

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

def ring(p, r, t, c, rot=(0, 0, 0), maj=9, mnr=3):
    bpy.ops.mesh.primitive_torus_add(location=p, rotation=rot, major_radius=r, minor_radius=t,
                                     major_segments=maj, minor_segments=mnr)
    return paint(bpy.context.object, c)

# ---------------- shared marsh helpers (lean) ----------------
def ground(w=3.0, d=2.2, water=True):
    """Marsh clearing: two lean discs, bank rim + water/moss."""
    for z, r, cc, h in ((.05, w/2, 'sage', .1), (.11, w/2-.3, 'water' if water else 'moss', .05)):
        o = C((0, 0, z), r, r-.08, h, cc, 9)
        o.scale = (1, d/w, 1)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

def reeds(x, y, s=1.0):
    for i in range(3):
        dx = .14*math.cos(i*2.1+x); dy = .1*math.sin(i*2.1+x)
        h = (.8+.16*i)*s
        L((x+dx, y+dy, .08), (x+dx+.1*s, y+dy, .08+h), .026*s, .008*s,
          'reed' if i % 2 else 'pad2', 4)
    S((x+.1*s, y, .16+.96*s), (.05*s, .05*s, .12*s), 'reed2', 0)

def lantern(x, y, z, s=1.0):
    C((x, y, z+.28*s), .19*s, .08*s, .16*s, 'brass', 7)
    S((x, y, z), (.16*s, .14*s, .19*s), 'amber', 0)
    S((x, y, z), (.09*s, .08*s, .12*s), 'amber2', 0)
    C((x, y, z-.24*s), .14*s, .1*s, .09*s, 'brass', 7)

def lantern_post(x, y, h=1.5, s=1.0):
    L((x, y, .06), (x, y, h), .045, .038, 'darkwood', 5)
    lantern(x, y-.05, h+.12, s)

def moss_bell(x, y, z, s=1.0):
    """Small local Quiet Chorus moss bell."""
    C((x, y, z), .17*s, .07*s, .3*s, 'brass', 8)
    S((x, y, z+.16*s), (.15*s, .14*s, .09*s), 'moss', 0)
    S((x, y, z-.19*s), (.05*s,)*3, 'darkwood', 0)

def lily_pad(x, y, z=.15, r=.34):
    o = C((x, y, z), r, r-.05, .05, 'pad', 8)
    o.scale = (1, .82, 1); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    S((x, y, z+.1), (.1, .09, .09), 'lily', 0)
    S((x, y, z+.16), (.06, .06, .07), 'amber2', 0)

def frog(x, y, z, s=1.0):
    S((x, y, z+.13*s), (.18*s, .16*s, .15*s), 'frog', 0)
    for sx in (-1, 1):
        S((x+sx*.09*s, y-.08*s, z+.28*s), (.06*s,)*3, 'frog2', 0)

def turtle(x, y, z, s=1.0):
    S((x, y, z+.17*s), (.35*s, .43*s, .21*s), 'shell', 0)
    S((x, y+.02*s, z+.3*s), (.2*s, .26*s, .1*s), 'moss', 0)
    S((x, y-.5*s, z+.15*s), (.11*s, .13*s, .1*s), 'frog2', 0)
    for sx in (-1, 1):
        S((x+sx*.34*s, y, z+.05*s), (.12*s, .32*s, .06*s), 'frog2', 0)

# ---------------- Willowmere batch 5 kit ----------------
def owl(x, y, z, s=1.0):
    S((x, y, z+.3*s), (.28*s, .25*s, .36*s), 'weathered', 0)
    S((x, y-.06*s, z+.62*s), (.25*s, .22*s, .24*s), 'heron', 0)
    for sx in (-1, 1):
        C((x+sx*.15*s, y-.04*s, z+.85*s), .06*s, .01*s, .18*s, 'weathered', 5, (0, sx*.35, 0))
        S((x+sx*.1*s, y-.24*s, z+.64*s), (.07*s, .04*s, .085*s), 'cream', 0)
        S((x+sx*.28*s, y+.02*s, z+.3*s), (.1*s, .18*s, .28*s), 'slate', 0)
    C((x, y-.27*s, z+.5*s), .045*s, .01*s, .09*s, 'amber', 5, (math.pi/2.4, 0, 0))

def rat(x, y, z, s=1.0):
    S((x, y, z+.16*s), (.17*s, .3*s, .17*s), 'weathered', 0)
    S((x, y-.34*s, z+.2*s), (.13*s, .14*s, .13*s), 'heron', 0)
    for sx in (-1, 1):
        S((x+sx*.11*s, y-.36*s, z+.34*s), (.07*s, .04*s, .08*s), 'ear', 0)
    L((x, y+.3*s, z+.1*s), (x+.35*s, y+.62*s, z+.22*s), .03*s, .012*s, 'ear', 4)

def salamander(x, y, z, s=1.0):
    S((x, y, z+.14*s), (.16*s, .42*s, .15*s), 'cushion', 0)
    S((x, y-.48*s, z+.17*s), (.15*s, .16*s, .13*s), 'amber', 0)
    for sx in (-1, 1):
        S((x+sx*.2*s, y-.1*s, z+.06*s), (.1*s, .16*s, .05*s), 'berry', 0)
        S((x+sx*.08*s, y+.05*s, z+.3*s), (.05*s,)*3, 'amber2', 0)
    L((x, y+.42*s, z+.12*s), (x+.3*s, y+.75*s, z+.2*s), .05*s, .015*s, 'berry', 4)

def fox(x, y, z, s=1.0):
    S((x, y, z+.3*s), (.24*s, .42*s, .28*s), 'amber', 0)
    S((x, y-.5*s, z+.48*s), (.2*s, .22*s, .2*s), 'amber', 0)
    C((x, y-.74*s, z+.4*s), .09*s, .02*s, .24*s, 'cream', 5, (math.pi/2, 0, 0))
    for sx in (-1, 1):
        C((x+sx*.12*s, y-.48*s, z+.72*s), .07*s, .01*s, .22*s, 'berry', 5, (0, sx*.25, 0))
        L((x+sx*.14*s, y-.15*s, z+.02*s), (x+sx*.14*s, y-.15*s, z+.28*s), .05*s, .045*s, 'dark', 4)
    S((x+.28*s, y+.5*s, z+.34*s), (.16*s, .34*s, .2*s), 'cream', 0)

def rat_reed_letter_sorter():
    ground(3.1, 2.2, water=False)
    B((0, .3, .8), (1.8, .55, 1.35), 'wood')
    for i in range(4):
        x = -.66+i*.44
        B((x, -.02, 1.05), (.36, .05, .5), ('teal','sage','lily','cushion2')[i])
        B((x, -.06, .62), (.3, .04, .22), 'paper', (0, 0, .08*(i-1.5)))
    B((0, .22, 1.62), (2.0, .9, .09), 'reed2', (math.radians(14), 0, 0))
    rat(-1.05, -.55, .12, .95); rat(1.05, -.5, .12, .75)
    C((1.25, .45, .3), .26, .21, .44, 'wood2', 7)
    lantern_post(-1.4, .45, 1.35, .9); reeds(1.45, .8)

def salamander_ember_tea_stove():
    ground(3.0, 2.2, water=False)
    C((-.3, .2, .45), .55, .46, .72, 'stone2', 8)
    C((-.3, .2, .86), .42, .42, .08, 'dark', 8)
    S((-.3, -.18, .55), (.3, .12, .24), 'amber', 0)
    L((-.3, .45, .8), (-.3, .45, 1.65), .11, .09, 'slate', 6)
    S((.55, -.25, .95), (.24, .22, .2), 'teal', 0)
    L((.36, -.25, .98), (.18, -.3, 1.1), .04, .02, 'teal', 4)
    B((.55, -.25, .62), (.7, .55, .5), 'wood2')
    salamander(.95, .45, .12, .85); frog(-1.1, -.6, .12, .85)
    lantern_post(-1.4, .5, 1.3, .88); reeds(1.45, .85)

def fox_scarf_marsh_stand():
    ground(3.1, 2.2, water=False)
    for sx in (-1, 1):
        L((sx*1.0, .3, .08), (sx*1.0, .3, 1.9), .06, .05, 'darkwood', 6)
        C((sx*1.0, .3, .12), .27, .21, .18, 'stone2', 7)
    L((-1.1, .3, 1.82), (1.1, .3, 1.82), .038, .038, 'darkwood', 5)
    for i, x in enumerate((-.7, -.24, .24, .7)):
        B((x, .24, 1.38), (.34, .06, .82), ('berry','teal','cushion2','lily')[i], (0, 0, .06*(i-1.5)))
        B((x, .2, .92), (.3, .05, .14), 'cream')
    fox(-.85, -.6, .1, .9)
    C((1.2, -.55, .3), .27, .22, .46, 'wood2', 7)
    S((1.2, -.55, .6), (.2, .18, .12), 'sage', 0)
    lantern_post(1.45, .5, 1.35, .9); reeds(-1.5, .85)

def moss_bell_fog_chime_gate():
    ground(3.2, 2.2)
    for sx in (-1, 1):
        L((sx*1.15, .35, .08), (sx*1.15, .35, 2.1), .07, .055, 'bark', 6)
        S((sx*1.15, .35, 2.2), (.34, .3, .3), 'moss2', 0)
    ring((0, .32, 1.95), .95, .06, 'bark', rot=(0, 0, 0), maj=11, mnr=3)
    for i, x in enumerate((-.72, -.36, 0, .36, .72)):
        z = 1.78 - .18*abs(i-2)/2
        L((x, .3, 1.95), (x, .3, z+.22), .014, .014, 'rope', 4)
        moss_bell(x, .28, z, .8)
    frog(-1.25, -.65, .14, .85); turtle(1.15, -.6, .12, .8)
    lantern_post(1.5, .45, 1.3, .88); lily_pad(-1.3, -.9, .14, .26)

def chalk_hand_mudprint_path():
    ground(3.2, 2.3, water=False)
    for i in range(4):
        x = -.95+i*.62; y = -.55+.38*i
        C((x, y, .16), .34, .3, .1, 'peat', 8)
        S((x, y-.04, .24), (.15, .05, .17), 'chalk', 0)
        for dx in (-.12, -.04, .04, .12):
            L((x+dx, y-.06, .22), (x+dx, y-.06, .4), .032, .026, 'chalk', 4)
    B((1.15, .55, .75), (.85, .09, 1.05), 'slate')
    S((1.15, .48, .88), (.18, .05, .22), 'chalk', 0)
    C((-1.3, .65, .28), .25, .2, .42, 'wood2', 7)
    B((-1.3, .65, .56), (.06, .06, .26), 'chalk', (0, .14, 0))
    lantern_post(-1.45, -.6, 1.3, .88); reeds(1.5, -.8)

def ear_ring_whisper_well():
    ground(3.1, 2.2, water=False)
    C((0, .1, .42), .78, .68, .68, 'stone', 9)
    C((0, .1, .78), .62, .62, .06, 'water2', 9)
    for sx in (-1, 1):
        L((sx*.95, .35, .08), (sx*.95, .35, 1.75), .06, .05, 'darkwood', 6)
    B((0, .38, 1.95), (2.15, .95, .09), 'reed2', (math.radians(15), 0, 0))
    ring((0, -.05, 1.45), .42, .06, 'brass', rot=(math.pi/2, 0, 0), maj=10, mnr=3)
    for i in range(6):
        a = i*math.tau/6+.3
        S((.42*math.cos(a), -.16, 1.45+.42*math.sin(a)), (.09, .045, .13), 'ear', 0)
    L((0, .3, 1.8), (0, .1, 1.0), .018, .018, 'rope', 4)
    C((.95, -.6, .26), .24, .19, .4, 'teal', 7)
    frog(-1.1, -.6, .12, .85)
    lantern_post(-1.45, .45, 1.3, .88); reeds(1.5, .85)

def chorling_moon_raft_nook():
    ground(3.3, 2.3)
    B((0, 0, .28), (2.3, 1.1, .22), 'wood2')
    C((-.95, 0, .42), .42, .42, .16, 'cushion2', 9)
    B((.45, 0, .46), (.95, .75, .15), 'cushion')
    ring((.1, .35, 1.3), .82, .065, 'reed', rot=(math.pi/2, 0, 0), maj=11, mnr=3)
    S((.1, .22, 2.18), (.2, .08, .2), 'amber2', 0)
    for i in range(4):
        a = math.radians(45+i*30)
        S((.1+.82*math.cos(a), .2, 1.3+.82*math.sin(a)), (.05,)*3, 'amber', 0)
    for sx in (-1, 1):
        L((.1+sx*.62, .35, .78), (.1+sx*.76, .35, .4), .05, .045, 'bark', 5)
    C((-1.15, -.68, .44), .21, .16, .14, 'teal', 7)
    C((1.15, -.68, .44), .21, .16, .14, 'lily', 7)
    lantern_post(1.45, .5, 1.45, .9); lily_pad(-1.4, -.9, .14, .27)

def heron_lookout_perch():
    ground(3.0, 2.2)
    L((-.4, .3, .08), (-.3, .28, 2.0), .09, .065, 'bark', 6)
    L((-1.0, .25, 1.95), (.55, .25, 2.08), .05, .042, 'bark', 5)
    S((-.15, .22, 2.42), (.34, .3, .42), 'heron', 0)
    L((-.15, .05, 2.68), (-.15, -.28, 2.95), .07, .055, 'heron', 5)
    S((-.15, -.36, 3.0), (.15, .16, .15), 'cream', 0)
    C((-.15, -.66, 2.96), .045, .008, .42, 'amber', 5, (math.pi/2, 0, 0))
    for sx in (-1, 1):
        L((-.15+sx*.12, .22, 2.05), (-.15+sx*.12, .22, 2.28), .028, .024, 'amber', 4)
        S((-.15+sx*.3, .3, 2.42), (.1, .2, .34), 'slate', 0)
    C((.85, -.5, .3), .3, .24, .46, 'wood2', 7)
    S((.85, -.5, .6), (.16, .14, .1), 'lily2', 0)
    frog(1.2, .45, .14, .8)
    lantern_post(-1.35, -.55, 1.3, .88); lily_pad(1.3, -.9, .14, .26)

def snail_post_box_garden():
    ground(3.1, 2.2, water=False)
    S((-.35, .15, .62), (.62, .55, .56), 'lily', 0)
    ring((-.35, -.42, .62), .34, .1, 'berry', rot=(math.pi/2, 0, 0), maj=10, mnr=3)
    B((-.35, -.48, .95), (.62, .05, .13), 'dark')
    B((-.35, -.52, 1.12), (.44, .04, .3), 'paper', (-.25, 0, .06))
    S((.55, -.25, .28), (.42, .34, .24), 'sage', 0)
    S((.92, -.42, .42), (.16, .15, .16), 'frog2', 0)
    for sx in (-1, 1):
        L((.92+sx*.08, -.45, .55), (.92+sx*.13, -.48, .88), .022, .016, 'frog2', 4)
        S((.92+sx*.14, -.48, .92), (.05,)*3, 'dark', 0)
    for x, y in ((-1.25, -.7), (.15, -.85), (1.3, .55)):
        S((x, y, .2), (.18, .15, .14), 'moss2', 0)
        S((x, y-.08, .36), (.07, .06, .07), 'lily2', 0)
    lantern_post(1.45, -.55, 1.3, .88); reeds(-1.5, .85)

def firefly_jar_library():
    ground(3.1, 2.2, water=False)
    B((0, .35, .85), (1.9, .5, 1.55), 'darkwood')
    for j, z in enumerate((.5, 1.05, 1.55)):
        B((0, .05, z-.22), (1.75, .42, .07), 'wood2')
        for i in range(4):
            x = -.66+i*.44
            C((x, .02, z), .14, .12, .3, 'mirror' if (i+j) % 2 else 'dew', 7)
            S((x, -.02, z), (.06, .05, .08), 'amber', 0)
            C((x, .02, z+.18), .1, .1, .05, 'brass', 7)
    B((0, .28, 1.78), (2.1, .9, .09), 'moss2', (math.radians(13), 0, 0))
    owl(1.15, -.45, .12, .8); frog(-1.2, -.6, .12, .85)
    lantern_post(-1.45, .45, 1.3, .88); reeds(1.5, .85)

def willow_root_footbridge():
    ground(3.4, 2.3)
    for i in range(5):
        x = -1.2+i*.6; z = .42+.22*math.sin(i*math.pi/4)
        B((x, 0, z), (.58, 1.05, .13), 'wood2' if i % 2 else 'wood', (0, .18*math.cos(i*math.pi/4), 0))
    for sy in (-1, 1):
        L((-1.45, sy*.52, .75), (0, sy*.52, 1.12), .045, .04, 'bark', 5)
        L((0, sy*.52, 1.12), (1.45, sy*.52, .75), .04, .045, 'bark', 5)
        for x in (-1.3, 0, 1.3):
            L((x, sy*.52, .35), (x, sy*.52, .95 if x == 0 else .78), .04, .036, 'bark', 5)
    S((-1.55, .55, .55), (.34, .3, .5), 'bark', 0)
    S((1.55, -.55, .5), (.32, .28, .45), 'moss2', 0)
    turtle(-.9, -.85, .14, .75); frog(1.0, .8, .14, .8)
    lantern_post(1.5, .65, 1.35, .88); lily_pad(-1.45, -.9, .14, .26)

def chapter_lantern_causeway():
    ground(3.3, 2.3, water=False)
    for i in range(4):
        x = -1.2+i*.8
        C((x, .45-.28*i, .15), .36, .31, .12, 'stone3', 8)
    for i, (x, y, h) in enumerate(((-1.25, -.55, 1.15), (-.42, -.72, 1.45), (.42, -.72, 1.45), (1.25, -.55, 1.15))):
        lantern_post(x, y, h, .92 if i in (1, 2) else .8)
    ring((0, .45, 1.55), .58, .06, 'brass', rot=(math.pi/2, 0, 0), maj=10, mnr=3)
    lantern(0, .38, 1.55, 1.15)
    for sx in (-1, 1):
        L((sx*.55, .45, .1), (sx*.55, .45, 1.15), .055, .048, 'darkwood', 5)
    frog(-1.35, .75, .12, .85); turtle(1.25, .7, .12, .8)
    reeds(-1.55, -.9); reeds(1.55, -.9)

PROPS = [('rat_reed_letter_sorter', rat_reed_letter_sorter, 'Rat reed letter sorter: pigeonhole sorter with blank letters under a reed roof, two rat sorters and a lit lantern'),
         ('salamander_ember_tea_stove', salamander_ember_tea_stove, 'Salamander ember tea stove: stone stove with glowing ember mouth, kettle on a stand, salamander and frog and a lit lantern'),
         ('fox_scarf_marsh_stand', fox_scarf_marsh_stand, 'Fox scarf marsh stand: rack of four woven scarves, fox customer, yarn basket and a lit lantern'),
         ('moss_bell_fog_chime_gate', moss_bell_fog_chime_gate, 'Moss bell fog chime gate: bark gate ring hung with five small Quiet Chorus moss bells, frog, turtle and a lit lantern'),
         ('chalk_hand_mudprint_path', chalk_hand_mudprint_path, 'Chalk hand mudprint path: four stepping stones each bearing a cream chalk hand print (Hollow Hand mark), slate board, chalk bucket and a lit lantern'),
         ('ear_ring_whisper_well', ear_ring_whisper_well, 'Ear ring whisper well: stone well under a reed roof with a brass ring of ears (Court of Listeners motif), bucket, frog and a lit lantern'),
         ('chorling_moon_raft_nook', chorling_moon_raft_nook, 'Chorling moon raft nook: open raft with cushion nest under an open moon lantern arch (open, never caged), dishes and a lit lantern'),
         ('heron_lookout_perch', heron_lookout_perch, 'Heron lookout perch: heron on a tall bark perch over the marsh, fish basket, frog and a lit lantern'),
         ('snail_post_box_garden', snail_post_box_garden, 'Snail post box garden: snail-shell post box with blank letter, garden snail, moss mounds and a lit lantern'),
         ('firefly_jar_library', firefly_jar_library, 'Firefly jar library: shelves of twelve glowing firefly jars under a moss roof, owl, frog and a lit lantern'),
         ('willow_root_footbridge', willow_root_footbridge, 'Willow root footbridge: arched plank bridge with root rails over marsh water, turtle, frog and a lit lantern'),
         ('chapter_lantern_causeway', chapter_lantern_causeway, 'Chapter lantern causeway: stepping-stone causeway between four lit lanterns and a central brass-ring lantern, frog and turtle')]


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
kit, mat = 'willowmere_batch5', 'WillowmereBatch5Vertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
avg = sum(r['tris'] for r in rows) / len(rows)
print('AVG_TRIS', round(avg, 1), flush=True)
assert avg <= 750, ('lean avg target', avg)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_willowmere_batch5.py',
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
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.3, .36, .3, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.4, .46, .42, 1); sc.world = w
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
