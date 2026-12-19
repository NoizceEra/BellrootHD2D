"""Willowmere batch 2 kit: Reedmarsh chain-of-whispers set dressing
(story bible digest, Ch II Willowmere). Turtles carry tide-letters,
frogs sing the Quiet Chorus dusk choir, owls pass overhead, moss
bells mark the Quiet Chorus, Chorlings prominent and never caged.
Reed ferry dock post, frog choir lily pads, turtle basking stones,
owl roost arch, moss bell buoy, reed weaver frame, marsh lantern
row, willow root bench, dew net gate, open heron fishing perch,
peat tea table, open Chorling reed swing. Cozy storybook, ends on
a light. NO open mystery answered: no Bell maker/crack, no energy
source, no XII, no Listener, no wall builder, no Chorling origins.
Moss bells are small local Quiet Chorus bells only. Procedural
low-poly GLBs, primitives only. Willowmere decor rule honoured in
design: each prop is a self-contained replace/merge cluster.

Run: blender --background --factory-startup --python tools/build_willowmere_batch2.py -- [--sheet /abs/sheet.png]
Writes art/models/willowmere_batch2/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE
vertex-colour material. Palette: fog green, reed gold, lantern amber,
lily pink, turtle slate, moss, marsh teal water.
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
random.seed(121820)
PAL = dict(wood='8a6a48', wood2='a8845c', darkwood='5f4630', bark='6e5138',
           weathered='9a8a72', pale='e8d3a8', cream='fff3d0', paper='fff8e6',
           amber='ffb84e', amber2='ffe6a8', brass='b08a4c', brass2='d9b06a',
           reed='c9b458', reed2='a8a04e', sage='7ea08a', fog='9db8a4',
           moss='5e8a4e', moss2='7aa85e', lily='d9a7b8', lily2='eec3d2',
           pad='4e8a5e', pad2='6aa86e', water='3e7a7e', water2='5e9a9e',
           slate='4f6f7a', stone='a89a80', stone2='8d8272', stone3='c2b49a',
           rope='c8a878', frog='6aa84e', frog2='8ac46a', shell='5e7a52',
           shell2='7a9a62', dew='9fd8e0', cushion='b85e6a', cushion2='e3c46a',
           teal='2e7a7a', dark='3a322a', peat='4a3826', heron='b8c4c8')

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

# ---------------- shared marsh helpers ----------------
def ground(w=2.9, d=2.1, water=True):
    """Marsh clearing: teal water disc with fog-green bank rim."""
    for z, r, cc, h in ((.05, w/2, 'sage', .1), (.1, w/2-.22, 'water' if water else 'moss', .06),
                        (.13, w/2-.5, 'water2' if water else 'moss2', .04)):
        o = C((0, 0, z), r, r-.08, h, cc, 10)
        o.scale = (1, d/w, 1)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

def reeds(x, y, s=1.0, n=4):
    for i in range(n):
        dx, dy = .13*math.cos(i*1.7+x), .1*math.sin(i*1.7+x)
        h = (.75+.18*((i*37) % 3)/2)*s
        L((x+dx, y+dy, .08), (x+dx+.12*s, y+dy, .08+h), .026*s, .008*s,
          'reed' if i % 2 else 'pad2', 4)
        if i % 2 == 0:
            S((x+dx+.12*s, y+dy, .14+h), (.045*s, .045*s, .11*s), 'reed2', 0)

def lantern(x, y, z, s=1.0, lit=True):
    C((x, y, z+.3*s), .2*s, .09*s, .17*s, 'brass', 8)
    S((x, y, z+.42*s), (.055*s,)*3, 'brass2', 0)
    S((x, y, z), (.17*s, .15*s, .2*s), 'amber' if lit else 'dew', 0)
    S((x, y, z), (.1*s, .09*s, .13*s), 'amber2' if lit else 'cream', 0)
    C((x, y, z-.26*s), .15*s, .11*s, .1*s, 'brass', 8)
    for sx in (-1, 1):
        L((x+sx*.16*s, y, z-.22*s), (x+sx*.16*s, y, z+.24*s), .016*s, .016*s, 'brass2', 4)

def moss_bell(x, y, z, s=1.0):
    """Small local Quiet Chorus moss bell: brass bell, moss cap, rope."""
    C((x, y, z), .17*s, .07*s, .3*s, 'brass', 9)
    S((x, y, z+.17*s), (.15*s, .14*s, .09*s), 'moss', 0)
    S((x+.08*s, y-.05*s, z+.1*s), (.08*s, .07*s, .06*s), 'moss2', 0)
    S((x, y, z-.19*s), (.05*s,)*3, 'darkwood', 0)
    ring((x, y, z+.28*s), .05*s, .016*s, 'rope', maj=7, mnr=3)

def lily_pad(x, y, z=.16, r=.34, flower=True):
    o = C((x, y, z), r, r-.05, .05, 'pad', 9)
    o.scale = (1, .82, 1); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if flower:
        for i in range(3):
            a = i*math.tau/3
            S((x+.11*math.cos(a), y+.09*math.sin(a), z+.1), (.09, .07, .07), 'lily', 0)
        S((x, y, z+.13), (.07, .07, .08), 'amber2', 0)

def frog(x, y, z, s=1.0, rz=0.0):
    S((x, y, z+.13*s), (.17*s, .15*s, .14*s), 'frog', 0)
    for sx in (-1, 1):
        S((x+sx*.09*s, y-.07*s, z+.27*s), (.06*s,)*3, 'frog2', 0)
    S((x, y+.06*s, z+.04*s), (.24*s, .13*s, .06*s), 'frog', 0)

def turtle(x, y, z, s=1.0):
    S((x, y, z+.16*s), (.34*s, .42*s, .2*s), 'shell', 0)
    S((x, y, z+.24*s), (.26*s, .33*s, .15*s), 'shell2', 0)
    for dx, dy in ((0, -.05), (-.15, .17), (.15, .17)):
        S((x+dx*s, y+dy*s, z+.35*s), (.09*s, .11*s, .05*s), 'moss', 0)
    S((x, y-.48*s, z+.14*s), (.11*s, .13*s, .1*s), 'frog2', 0)
    for sx in (-1, 1):
        S((x+sx*.33*s, y, z+.05*s), (.12*s, .34*s, .06*s), 'frog2', 0)

# ---------------- Willowmere batch 2 kit ----------------
def reed_ferry_dock_post():
    ground(3.2, 2.2)
    # turtle-ferry dock: plank jetty over water, mooring post with
    # rope coil, blank tide-letter satchel, lit lantern, waiting frog
    for i in range(5):
        B((-1.1+i*.55, -.15, .34), (.5, 1.15, .09), 'wood2' if i % 2 else 'wood')
    for x in (-1.25, 0, 1.25):
        for y in (-.6, .3):
            L((x, y, .02), (x, y, .36), .07, .06, 'darkwood', 7)
    L((1.35, .35, .1), (1.35, .35, 1.85), .09, .07, 'bark', 8)   # mooring post
    ring((1.35, .35, 1.62), .11, .035, 'rope', maj=9, mnr=3)
    ring((1.35, .35, 1.48), .11, .035, 'rope', maj=9, mnr=3)
    L((1.35, .35, 1.55), (.75, -.45, .42), .028, .028, 'rope', 5)  # mooring rope
    L((1.35, .35, 1.85), (.72, .35, 1.85), .04, .04, 'darkwood', 6)
    L((.78, .35, 1.85), (.78, .35, 1.68), .015, .015, 'rope', 4)
    lantern(.78, .3, 1.32, 1.05)
    B((-.95, -.15, .62), (.52, .34, .46), 'reed2')               # tide-letter satchel
    B((-.95, -.34, .72), (.54, .05, .24), 'reed')
    B((-.95, -.36, .62), (.16, .04, .16), 'brass')
    B((-.35, -.2, .48), (.4, .03, .28), 'paper', (0, 0, .3))     # blank tide-letter
    frog(.25, -.35, .38, .9)
    reeds(-1.45, .75); reeds(1.5, -.8, .9); lily_pad(-1.15, -.85, .15, .3)

def frog_choir_lily_pads():
    ground(3.3, 2.3)
    # Quiet Chorus dusk choir: frogs on lily pads in a ring around a
    # moss-bell buoy stone, sheet-music reed stand (blank), lanterns
    C((0, .15, .3), .42, .34, .42, 'stone2', 9)
    C((0, .15, .55), .34, .28, .12, 'stone3', 9)
    L((0, .15, .55), (0, .15, 1.25), .045, .04, 'darkwood', 6)
    moss_bell(0, .1, 1.02, 1.15)
    for i, (x, y, s) in enumerate(((-1.15, -.45, 1.0), (-.55, -.75, .85),
                                   (.6, -.72, .95), (1.18, -.4, .8),
                                   (-1.05, .55, .75), (1.05, .58, .9))):
        lily_pad(x, y, .15, .36*s+.1, flower=(i % 2 == 0))
        frog(x, y+.02, .2, s)
    L((-.35, -.95, .12), (-.35, -.95, .78), .03, .026, 'wood', 5)  # music stand
    B((-.35, -.98, .92), (.52, .04, .4), 'paper', (math.radians(-16), 0, 0))
    for x in (-1.45, 1.45):
        S((x, -.85, .2), (.09, .08, .1), 'amber', 0)
    reeds(-1.5, .8, .9, 3); reeds(1.52, .75, .85, 3)

def turtle_basking_stones():
    ground(3.3, 2.3)
    # turtles basking on warm flat stones, tide-letter bottle rack,
    # blank letters drying on a reed line, small lantern
    for (x, y, r, h) in ((-0.95, -.25, .78, .34), (.75, .35, .9, .42), (.15, -.8, .55, .26)):
        C((x, y, h/2+.08), r, r-.14, h, 'stone', 9)
        C((x, y, h+.1), r-.16, r-.24, .07, 'stone3', 9)
    turtle(-.95, -.25, .48, 1.05)
    turtle(.75, .38, .58, 1.25)
    turtle(.15, -.8, .38, .62)
    for x in (-1.45, -1.05):                                     # drying line
        L((x, .78, .1), (x, .78, 1.3), .035, .03, 'wood', 5)
    L((-1.45, .78, 1.26), (-1.05, .78, 1.26), .014, .014, 'rope', 4)
    for i, x in enumerate((-1.36, -1.2)):
        B((x, .76, 1.02), (.13, .02, .34), 'paper' if i else 'cream')
    for i in range(3):                                           # bottle rack
        x = 1.32; y = -.55+i*.34
        C((x, y, .34), .1, .085, .36, 'teal', 7)
        C((x, y, .56), .04, .055, .1, 'teal', 7)
        B((x, y-.09, .36), (.1, .02, .14), 'paper')
    B((1.32, -.21, .14), (.34, 1.05, .08), 'wood')
    lantern(-1.42, -.85, .62, .85)
    L((-1.42, -.85, .1), (-1.42, -.85, .4), .035, .03, 'darkwood', 5)
    reeds(1.5, .85, .9); lily_pad(-.2, .72, .15, .3)

def owl_roost_arch():
    ground(3.2, 2.1, water=False)
    # owls pass through Willowmere: open roost arch with nest bowls,
    # blank letter drop box, feather tokens, lit lantern below
    for sx in (-1, 1):
        C((sx*1.15, .1, .18), .34, .26, .3, 'stone2', 8)
        L((sx*1.15, .1, .25), (sx*1.05, .1, 2.3), .11, .085, 'bark', 7)
        L((sx*1.08, .1, 1.55), (sx*.55, .1, 2.05), .05, .04, 'bark', 6)
    for i in range(9):                                           # arch crown
        t = math.pi*i/8
        x, z = 1.05*math.cos(t), 2.3+.55*math.sin(t)
        B((x, .1, z), (.34, .2, .18), 'wood' if i % 2 else 'wood2',
          (0, t+math.pi/2, 0))
    for x, z in ((-.62, 2.62), (0, 2.86), (.62, 2.62)):          # nest bowls
        C((x, .1, z), .3, .18, .16, 'reed2', 8)
        ring((x, .1, z+.08), .28, .04, 'reed', maj=9, mnr=3)
        S((x, .1, z+.1), (.16, .14, .07), 'cream', 0)
    for i, x in enumerate((-.45, 0, .45)):                       # feather tokens
        L((x, -.02, 2.55), (x, -.06, 2.28), .012, .012, 'rope', 4)
        S((x, -.06, 2.12), (.07, .03, .17), 'cream' if i % 2 else 'heron', 0)
    B((1.15, -.42, .78), (.5, .3, .66), 'wood2')                 # letter drop box
    B((1.15, -.58, 1.0), (.34, .03, .06), 'dark')
    B((1.15, -.58, .72), (.3, .03, .22), 'paper')
    C((1.15, -.42, 1.16), .36, .2, .12, 'slate', 8)
    lantern(-1.15, -.45, .95, .95)
    L((-1.15, -.45, .1), (-1.15, -.45, .62), .04, .035, 'darkwood', 5)
    reeds(-1.5, .8, .85); reeds(1.5, .8, .85)
    for x, y in ((-.5, -.7), (.45, -.75)):
        S((x, y, .16), (.2, .16, .1), 'moss', 0)

def moss_bell_buoy():
    ground(3.0, 2.2)
    # Quiet Chorus moss bell on a floating reed buoy, anchor rope to
    # a shore stone, frog lookout, lanterns bobbing alongside
    for i in range(6):                                           # reed float ring
        a = i*math.tau/6
        L((.78*math.cos(a), .55*math.sin(a), .2),
          (.78*math.cos(a+.5), .55*math.sin(a+.5), .2), .09, .09, 'reed2', 6)
    for i in range(5):
        B((-.55+i*.28, 0, .3), (.24, .95, .08), 'wood2' if i % 2 else 'wood')
    L((0, 0, .3), (0, 0, 1.7), .07, .055, 'darkwood', 7)
    L((-.62, 0, 1.58), (.62, 0, 1.58), .04, .04, 'darkwood', 6)
    for sx in (-1, 1):
        L((sx*.55, 0, 1.58), (sx*.55, 0, 1.42), .014, .014, 'rope', 4)
        moss_bell(sx*.55, -.02, 1.14, 1.0)
    moss_bell(0, -.02, 1.78, 1.25)
    ring((0, 0, .95), .1, .03, 'rope', maj=8, mnr=3)
    frog(.42, -.32, .34, .8)
    for x, y in ((-1.05, -.62), (1.08, -.55)):
        C((x, y, .2), .2, .15, .14, 'reed2', 7)
        lantern(x, y, .52, .8)
    C((-1.3, .72, .22), .36, .28, .36, 'stone2', 8)              # anchor stone
    L((-1.3, .72, .42), (-.7, .3, .26), .024, .024, 'rope', 5)
    lily_pad(.95, .68, .15, .3); lily_pad(-.85, -.85, .15, .26, flower=False)
    reeds(1.42, .8, .8)

def reed_weaver_frame():
    ground(3.1, 2.1, water=False)
    # reed weaver's loom frame: half-woven reed mat, reed bundles,
    # dyed skeins, stool, basket of cut reeds, lit lantern
    for sx in (-1, 1):
        L((sx*1.05, .25, .08), (sx*1.05, .25, 1.95), .06, .05, 'wood', 6)
        L((sx*1.05, -.45, .08), (sx*1.05, .25, .75), .045, .04, 'wood', 5)
        C((sx*1.05, .1, .1), .24, .19, .16, 'stone2', 8)
    L((-1.05, .25, 1.9), (1.05, .25, 1.9), .045, .045, 'darkwood', 6)
    L((-1.05, .25, .55), (1.05, .25, .55), .045, .045, 'darkwood', 6)
    for i in range(9):                                           # warp threads
        x = -.88+i*.22
        L((x, .22, .58), (x, .22, 1.88), .012, .012, 'rope', 4)
    for j in range(5):                                           # woven rows
        z = .68+j*.17
        for i in range(8):
            x = -.77+i*.22
            B((x, .2 if (i+j) % 2 else .26, z), (.2, .05, .15),
              ('reed', 'sage', 'lily', 'reed2')[(i+j) % 4])
    for i, (x, c) in enumerate(((-1.32, 'reed'), (-1.32, 'sage'))):  # reed bundles
        for k in range(4):
            L((x+.07*(k % 2), -.5+.08*(k//2), .08),
              (x+.16+.05*(k % 2), -.5+.08*(k//2), 1.05), .024, .012, c, 4)
        ring((x+.07, -.46, .42), .11, .03, 'rope', rot=(0, .25, 0), maj=7, mnr=3)
    C((1.3, -.5, .26), .3, .23, .44, 'reed2', 8)                 # basket
    ring((1.3, -.5, .48), .29, .035, 'reed', maj=9, mnr=3)
    for k in range(4):
        L((1.3, -.5, .45), (1.14+.11*k, -.62+.06*k, 1.05), .022, .01, 'reed', 4)
    C((0, -.72, .4), .34, .34, .09, 'wood2', 9)                  # stool
    for i in range(3):
        a = i*math.tau/3+.5
        L((.22*math.cos(a), -.72+.22*math.sin(a), .36),
          (.3*math.cos(a), -.72+.3*math.sin(a), .05), .035, .04, 'wood', 5)
    lantern(1.38, .55, .8, .85)
    L((1.38, .55, .08), (1.38, .55, .48), .035, .03, 'darkwood', 5)
    reeds(-1.48, .8, .8)

def marsh_lantern_row():
    ground(3.6, 2.0)
    # lantern row along the marsh path: three posts of rising height,
    # strung festoon lights, stepping stones, frog guide at the end
    heights = (1.55, 1.95, 2.35)
    tops = []
    for i, x in enumerate((-1.35, 0, 1.35)):
        h = heights[i]; y = .35-.18*i
        C((x, y, .14), .3, .23, .22, 'stone2', 8)
        L((x, y, .15), (x, y, h), .06, .048, 'darkwood', 7)
        ring((x, y, h-.32), .085, .026, 'rope', maj=8, mnr=3)
        L((x, y, h), (x, y-.42, h), .035, .035, 'darkwood', 5)
        L((x, y-.4, h), (x, y-.4, h-.16), .013, .013, 'rope', 4)
        lantern(x, y-.42, h-.52, 1.0)
        tops.append((x, y, h))
    for i in range(2):                                           # festoon swags
        a, b = Vector(tops[i]), Vector(tops[i+1])
        for k in range(1, 5):
            t = k/5; p = a.lerp(b, t); p.z -= .34*math.sin(math.pi*t)
            S((p.x, p.y-.05, p.z), (.055, .05, .065), 'amber', 0)
    for i, x in enumerate((-1.1, -.4, .35, 1.05)):               # stepping stones
        C((x, -.72+.12*(i % 2), .15), .34, .28, .12, 'stone3' if i % 2 else 'stone', 8)
    frog(1.55, -.68, .14, .85)
    reeds(-1.62, .75, .9); reeds(1.62, .7, .85)
    lily_pad(-.75, -.95, .14, .26, flower=False)

def willow_root_bench():
    ground(3.3, 2.2, water=False)
    # bench grown from willow roots under a drooping canopy curtain,
    # cushions, blank book, mug, Chorling light dots, lit lantern
    for sx in (-1, 1):
        L((sx*1.25, .55, .18), (sx*1.05, .35, 1.5), .17, .12, 'bark', 7)
        L((sx*1.25, .55, .14), (sx*.72, -.25, .3), .1, .07, 'bark', 6)
        L((sx*1.25, .55, .13), (sx*1.5, -.3, .22), .09, .06, 'bark', 6)
        S((sx*1.05, .35, 1.72), (.52, .42, .5), 'sage', 0)
        S((sx*.55, .4, 2.0), (.6, .45, .52), 'fog', 0)
    S((0, .42, 2.25), (.72, .5, .55), 'sage', 0)
    for i in range(9):                                           # drooping strands
        x = -1.15+i*.29
        L((x, .05, 1.95-.1*abs(i-4)/4), (x+.08, -.02, 1.15+.14*((i*29) % 3)/2),
          .02, .008, 'moss2' if i % 2 else 'sage', 4)
    B((0, .12, .56), (2.15, .62, .14), 'wood2')                  # seat
    B((-.52, .1, .68), (.92, .52, .11), 'cushion')
    B((.55, .1, .68), (.92, .52, .11), 'cushion2')
    B((0, .42, .95), (2.15, .13, .5), 'wood')                    # backrest
    B((-.52, .36, .98), (.9, .08, .42), 'sage')
    B((.55, .36, .98), (.9, .08, .42), 'lily2')
    B((-.55, -.08, .78), (.44, .34, .05), 'paper', (0, 0, .25))  # blank book
    B((-.55, -.08, .75), (.48, .38, .03), 'teal', (0, 0, .25))
    C((.72, -.1, .82), .085, .07, .17, 'lily', 7)                # mug
    ring((.82, -.1, .82), .052, .016, 'lily', rot=(0, math.pi/2, 0), maj=7, mnr=3)
    lantern(1.42, -.55, .78, .9)
    L((1.42, -.55, .06), (1.42, -.55, .45), .04, .035, 'darkwood', 5)
    for x, y in ((-.9, -.68), (-.3, -.8), (.35, -.78)):
        S((x, y, .16), (.06, .05, .06), 'amber', 0)
    reeds(-1.55, .85, .8)

def dew_net_gate():
    ground(3.2, 2.1, water=False)
    # dew-collecting net gate, swung OPEN: woven net panels beaded
    # with dew, dew jars below, frog gatekeeper, lit lantern
    for sx in (-1, 1):
        C((sx*1.25, .2, .16), .32, .25, .26, 'stone2', 8)
        L((sx*1.25, .2, .2), (sx*1.25, .2, 2.15), .085, .068, 'bark', 7)
        S((sx*1.25, .2, 2.28), (.11,)*3, 'brass2', 0)
        ring((sx*1.25, .2, 1.7), .1, .028, 'rope', maj=8, mnr=3)
    L((-1.25, .2, 2.08), (1.25, .2, 2.08), .04, .04, 'darkwood', 6)
    for i in range(4):                                           # hanging dew strands
        x = -.68+i*.45
        L((x, .16, 2.05), (x, .16, 1.72), .01, .01, 'rope', 4)
        S((x, .16, 1.64), (.05, .045, .07), 'dew', 0)
    # open gate leaf, angled toward camera-left, net of rope + dew
    gx, gz = -1.25, 0
    for j in range(4):
        z = .45+j*.42
        L((gx, .2, z), (gx+.95, -.55, z), .02, .02, 'rope', 4)
    for i in range(4):
        t = i/3
        L((gx+.95*t, .2-.75*t, .42), (gx+.95*t, .2-.75*t, 1.78), .018, .018, 'rope', 4)
        for j in range(2):
            S((gx+.95*t, .16-.75*t, .85+j*.5), (.035, .03, .045), 'dew', 0)
    L((gx, .2, 1.82), (gx+.95, -.55, 1.82), .035, .035, 'wood', 5)
    L((gx, .2, .42), (gx+.95, -.55, .42), .035, .035, 'wood', 5)
    for i, x in enumerate((.55, .92, 1.28)):                     # dew jars
        C((x, -.62, .3), .15, .12, .42, 'dew', 8)
        C((x, -.62, .55), .09, .11, .09, 'brass', 8)
        S((x, -.62, .3), (.09, .08, .14), 'water2', 0)
    frog(.15, -.72, .1, .9)
    lantern(-1.45, -.6, .85, .9)
    L((-1.45, -.6, .06), (-1.45, -.6, .5), .04, .035, 'darkwood', 5)
    reeds(1.55, .8, .85); reeds(-1.55, .85, .8)

def heron_fishing_perch():
    ground(3.1, 2.2)
    # open heron fishing perch: leaning snag over the water, woven
    # nest platform, fish basket, blank catch tally board, lantern
    L((-.75, .55, .16), (-.15, .1, 1.85), .14, .09, 'bark', 7)
    L((-.15, .1, 1.85), (.75, -.25, 2.05), .075, .05, 'bark', 6)  # perch arm
    L((-.35, .28, 1.25), (.35, .55, 1.72), .05, .035, 'bark', 6)
    L((-.75, .55, .12), (-1.25, -.1, .28), .09, .06, 'bark', 6)
    L((-.75, .55, .11), (-.2, .95, .24), .08, .055, 'bark', 6)
    C((-.55, .75, .16), .42, .34, .26, 'stone2', 8)
    C((.42, -.18, 2.12), .42, .3, .17, 'reed2', 9)               # nest platform
    ring((.42, -.18, 2.2), .4, .05, 'reed', maj=10, mnr=3)
    S((.42, -.18, 2.22), (.24, .2, .09), 'cream', 0)
    for i in range(4):                                           # feather tokens
        a = i*1.7
        S((.42+.34*math.cos(a), -.18+.28*math.sin(a), 2.3), (.06, .025, .14),
          'heron' if i % 2 else 'cream', 0)
    C((1.05, -.62, .28), .34, .26, .48, 'reed2', 8)              # fish basket
    ring((1.05, -.62, .52), .33, .04, 'reed', maj=9, mnr=3)
    for i in range(3):
        S((.92+i*.14, -.62, .56), (.16, .06, .07), 'heron', 0)
        C((.78+i*.14, -.62, .56), .07, .01, .12, 'slate', 5, (0, math.pi/2, 0))
    B((-1.15, -.62, .78), (.62, .06, .8), 'wood2')                # blank tally board
    B((-1.15, -.66, .8), (.5, .03, .66), 'paper')
    for x in (-1.32, -.98):
        L((x, -.55, .06), (x, -.55, .5), .04, .035, 'wood', 5)
    lantern(.15, -.85, .72, .9)
    L((.15, -.85, .08), (.15, -.85, .4), .04, .035, 'darkwood', 5)
    lily_pad(-.55, -.85, .15, .3); reeds(1.45, .75, .9)

def peat_tea_table():
    ground(3.1, 2.2, water=False)
    # peat tea table: low round table, steaming kettle on a peat
    # brazier, cups, cushions, blank tide-letter, frog guest, lantern
    C((0, 0, .52), .95, .85, .12, 'wood2', 11)
    ring((0, 0, .58), .92, .04, 'brass', maj=12, mnr=3)
    C((0, 0, .26), .34, .46, .44, 'darkwood', 9)
    C((0, 0, .07), .58, .64, .12, 'stone2', 10)
    C((-.38, -.05, .72), .3, .22, .2, 'peat', 8)                 # brazier
    for i in range(3):
        a = i*1.9
        S((-.38+.13*math.cos(a), -.05+.11*math.sin(a), .84), (.09, .08, .06),
          'amber' if i % 2 else 'peat', 0)
    S((-.38, -.05, 1.02), (.24, .22, .2), 'slate', 0)            # kettle
    C((-.38, -.05, 1.22), .1, .13, .08, 'brass', 8)
    L((-.56, -.05, 1.05), (-.78, -.12, 1.18), .045, .025, 'slate', 5)
    ring((-.38, -.05, 1.3), .15, .025, 'darkwood', rot=(0, math.pi/2, 0), maj=8, mnr=3)
    for i in range(2):                                           # steam puffs
        S((-.8-.06*i, -.14, 1.3+.17*i), (.07+.02*i,)*3, 'cream', 0)
    for (x, y, c) in ((.38, -.42, 'lily'), (.62, .18, 'teal'), (-.05, .55, 'sage')):
        C((x, y, .66), .1, .08, .15, c, 7)
        C((x, y, .74), .085, .085, .02, 'amber2', 7)
        ring((x+.11, y, .66), .05, .015, c, rot=(0, math.pi/2, 0), maj=7, mnr=3)
    B((.45, -.05, .62), (.42, .3, .035), 'paper', (0, 0, -.3))   # blank letter
    for (x, y, c) in ((-1.15, -.35, 'cushion'), (1.12, -.3, 'cushion2'), (.1, .95, 'sage')):
        C((x, y, .2), .42, .46, .26, c, 9)
        ring((x, y, .33), .4, .035, 'cream', maj=10, mnr=3)
    frog(1.12, -.32, .34, .85)
    lantern(-1.35, .62, .9, .95)
    L((-1.35, .62, .06), (-1.35, .62, .52), .04, .035, 'darkwood', 5)
    reeds(1.5, .85, .85); reeds(-1.52, -.7, .8)

def chorling_reed_swing():
    ground(3.2, 2.2)
    # open Chorling reed swing: willow arch, wide cushion swing on
    # reed ropes (open, never caged), berry + water dishes, lanterns
    for sx in (-1, 1):
        C((sx*1.2, .3, .16), .34, .27, .26, 'stone2', 8)
        L((sx*1.2, .3, .2), (sx*1.08, .3, 2.25), .1, .08, 'bark', 7)
        S((sx*1.02, .35, 2.42), (.44, .36, .4), 'sage', 0)
    S((0, .38, 2.62), (.62, .42, .46), 'fog', 0)
    L((-1.08, .3, 2.22), (1.08, .3, 2.22), .05, .05, 'darkwood', 6)
    for i in range(7):                                           # drooping strands
        x = -.95+i*.32
        L((x, .02, 2.3), (x+.06, -.04, 1.72+.1*((i*31) % 3)/2), .018, .008,
          'moss2' if i % 2 else 'sage', 4)
    for sx in (-1, 1):                                           # swing ropes
        L((sx*.62, .3, 2.22), (sx*.58, -.05, .92), .026, .026, 'reed2', 5)
        ring((sx*.62, .3, 2.22), .075, .026, 'rope', rot=(0, math.pi/2, 0), maj=7, mnr=3)
    B((0, -.05, .86), (1.35, .58, .1), 'wood2')                  # swing seat
    B((0, -.05, .96), (1.22, .48, .11), 'cushion')
    B((-.34, .16, 1.12), (.5, .1, .34), 'cushion2')
    B((.36, .16, 1.12), (.5, .1, .34), 'lily2')
    for i in range(5):                                           # light dots on ropes
        z = 1.15+i*.24
        S((-.6, .1, z), (.045,)*3, 'amber', 0)
        S((.6, .1, z), (.045,)*3, 'amber2', 0)
    C((-.95, -.72, .2), .26, .2, .16, 'teal', 8)                 # water dish
    C((-.95, -.72, .29), .21, .21, .03, 'water2', 8)
    C((.95, -.72, .2), .26, .2, .16, 'lily', 8)                  # berry dish
    for i in range(5):
        a = i*1.35
        S((.95+.11*math.cos(a), -.72+.09*math.sin(a), .32), (.06,)*3, 'cushion', 0)
    lantern(-1.45, -.55, .85, .9)
    L((-1.45, -.55, .06), (-1.45, -.55, .48), .04, .035, 'darkwood', 5)
    lantern(1.45, -.55, .85, .9)
    L((1.45, -.55, .06), (1.45, -.55, .48), .04, .035, 'darkwood', 5)
    lily_pad(.15, -.9, .14, .28); reeds(-1.55, .85, .8)

PROPS = [('reed_ferry_dock_post', reed_ferry_dock_post, 'Reed ferry dock post: plank jetty over marsh water, mooring post with rope coils and mooring rope, lit lantern on an arm, tide-letter satchel, blank tide-letter and a waiting frog'),
         ('frog_choir_lily_pads', frog_choir_lily_pads, 'Frog choir lily pads: six frogs on flowering lily pads in a ring around a stone with a small Quiet Chorus moss bell, blank sheet-music reed stand and dotted lights'),
         ('turtle_basking_stones', turtle_basking_stones, 'Turtle basking stones: three turtles basking on warm flat stones, blank tide-letters drying on a reed line, tide-letter bottle rack and a lit lantern'),
         ('owl_roost_arch', owl_roost_arch, 'Owl roost arch: open wooden arch with three nest bowls, hanging feather tokens, blank letter drop box and a lit lantern below'),
         ('moss_bell_buoy', moss_bell_buoy, 'Moss bell buoy: floating reed-ring buoy with three small Quiet Chorus moss bells on a crossarm, anchor rope to a shore stone, frog lookout and bobbing lanterns'),
         ('reed_weaver_frame', reed_weaver_frame, 'Reed weaver frame: loom frame with a half-woven reed mat in reed/sage/lily rows, reed bundles, basket of cut reeds, stool and a lit lantern'),
         ('marsh_lantern_row', marsh_lantern_row, 'Marsh lantern row: three rising lantern posts with festoon light swags, stepping stones and a frog guide at the end of the path'),
         ('willow_root_bench', willow_root_bench, 'Willow root bench: cushioned bench grown from willow roots under a drooping canopy curtain, blank book, mug, Chorling light dots and a lit lantern'),
         ('dew_net_gate', dew_net_gate, 'Dew net gate: dew-collecting net gate swung open, dew-beaded rope net, hanging dew strands, dew jars, frog gatekeeper and a lit lantern'),
         ('heron_fishing_perch', heron_fishing_perch, 'Heron fishing perch: open leaning snag over the water with a woven nest platform, feather tokens, fish basket, blank catch tally board and a lit lantern'),
         ('peat_tea_table', peat_tea_table, 'Peat tea table: low round table with a steaming kettle on a peat brazier, three cups, cushions, blank tide-letter, frog guest and a lit lantern'),
         ('chorling_reed_swing', chorling_reed_swing, 'Chorling reed swing: open willow arch with a wide cushion swing on reed ropes (open, never caged), berry and water dishes, light dots and twin lit lanterns')]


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
kit, mat = 'willowmere_batch2', 'WillowmereBatch2Vertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_willowmere_batch2.py',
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
