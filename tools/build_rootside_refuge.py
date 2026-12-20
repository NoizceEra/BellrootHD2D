"""Rootside Refuge kit: Chapter IV Underroot interior/lived-in dressing
for Marl's Rootside Refuge -- bunk beds, soup hearth, tool wall, long
table, the Preserve/Share choice table (two blank plinths, no labels),
warm lamp sconces nobody lit, root cellar shelves, mended cloak rack,
lumen water barrel, salamander rest mat, blank notice pegboard and an
open Chorling warm perch by the hearth. Cozy storybook interior, warm
lamps, lived-in mending. NO open mystery is answered visually: no
energy-source explanation, no XII explanation, blank boards/notes
only, Chorling perch open and never caged. Procedural low-poly GLBs,
primitives only.

Run: blender --background --factory-startup --python tools/build_rootside_refuge.py -- [--sheet /abs/sheet.png]
Writes art/models/rootside_refuge/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE
vertex-colour material. Palette: root brown, brass, warm amber, teal
lumen glow, cream, moss.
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
random.seed(4104)
PAL = dict(root='6e4a2f', root2='8a6238', darkroot='4a3220', bark='5c4028',
           brass='b08a4c', brass2='d9b06a', amber='ffb84e', amber2='ffe6a8',
           cream='fff3d0', canvas='f0dfb8', paper='fff8e6', teal='2e7a7a',
           teal2='4aa8a0', lumen='7fe8d8', lumen2='c8fff2', moss='5c9a4c',
           moss2='9ad67a', russet='c96a3a', russet2='e08a52', red='b84a3c',
           plum='8a5a7a', stone='a89a80', stone2='8d8272', iron='4a4f58',
           rope='c8a878', soil='7a6248', soup='e08a3a', blanket='a85a4c',
           blanket2='e3c46a', pillow='f2e2c8')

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

# ---------------- shared refuge helpers ----------------
def ground(w=2.6, d=1.9, c='root'):
    # root-wood floor pad with a woven rug oval; pivot stays at z=0
    for z, r, cc, h in ((.05, w/2, c, .1), (.115, w/2-.32, 'blanket', .05), (.145, w/2-.58, 'canvas', .03)):
        o = C((0, 0, z), r, r-.1, h, cc, 10)
        o.scale = (1, d/w, 1)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

def lamp(x, y, z, s=1.0):
    # warm refuge lamp: brass cap/base, amber glass, nobody lit it
    C((x, y, z+.28*s), .19*s, .08*s, .16*s, 'brass', 8)
    S((x, y, z+.28*s), (.055*s,)*3, 'brass2', 0)
    S((x, y, z), (.16*s, .14*s, .19*s), 'amber', 0)
    S((x, y, z), (.095*s, .085*s, .12*s), 'amber2', 0)
    C((x, y, z-.25*s), .14*s, .1*s, .1*s, 'brass', 8)
    for sx in (-1, 1):
        L((x+sx*.15*s, y, z-.22*s), (x+sx*.15*s, y, z+.22*s), .016*s, .016*s, 'brass2', 4)

def mug(x, y, z, c):
    C((x, y, z+.08), .08, .065, .16, c, 7)
    C((x, y, z+.165), .065, .065, .015, 'cream', 7)
    ring((x+.095, y, z+.08), .05, .015, c, rot=(0, math.pi/2, 0), maj=7, mnr=3)

def jar(x, y, z, c='teal', s=1.0):
    C((x, y, z+.16*s), .13*s, .1*s, .32*s, c, 7)
    C((x, y, z+.35*s), .09*s, .11*s, .07*s, 'canvas', 7)      # cloth lid
    C((x, y, z+.29*s), .108*s, .108*s, .035*s, 'rope', 7)     # tied band

def books(x, y, z, n=3):
    cols = ['russet', 'teal', 'plum', 'moss']
    for i in range(n):
        B((x+i*.02, y, z+.05+i*.1), (.34-i*.03, .26, .09), cols[i % 4], (0, 0, .08*(i-1)))
        B((x+i*.02, y-.02, z+.05+i*.1), (.3-i*.03, .24, .06), 'paper', (0, 0, .08*(i-1)))

def stool(x, y, z0=.12):
    C((x, y, z0+.42), .26, .23, .08, 'root2', 9)
    for i in range(3):
        a = i*math.tau/3 + .5
        L((x+.17*math.cos(a), y+.17*math.sin(a), z0), (x+.13*math.cos(a), y+.13*math.sin(a), z0+.4),
          .035, .03, 'darkroot', 5)

def root_arch(w=2.6, h=2.5, y=.55):
    # curved root ribs framing the back of an interior prop
    for sx in (-1, 1):
        L((sx*w/2, y, .05), (sx*w/2*.92, y, h*.62), .09, .07, 'bark', 7)
        L((sx*w/2*.92, y, h*.62), (sx*w*.18, y, h), .07, .045, 'root', 6)
        B((sx*w/2, y, .16), (.36, .3, .3), 'moss', (0, 0, .4))
    L((-w*.18, y, h), (w*.18, y, h+.06), .045, .04, 'root', 6)

# ---------------- Rootside Refuge kit ----------------
def refuge_bunk_bed():
    ground(3.1, 2.0)
    # root-post bunk beds, mended blankets, pillow, ladder, bedside lamp
    for sx in (-1, 1):
        for sy in (-1, 1):
            L((sx*1.25, sy*.5, .05), (sx*1.25, sy*.5, 2.15), .075, .06, 'bark', 7)
            S((sx*1.25, sy*.5, 2.2), (.085,)*3, 'brass', 0)
    for z, bc in ((.55, 'blanket'), (1.62, 'teal')):
        B((0, 0, z), (2.55, 1.05, .14), 'root2')              # bed frame
        B((.12, 0, z+.13), (2.2, .95, .12), 'pillow')         # mattress
        B((.42, 0, z+.22), (1.55, .98, .1), bc)               # blanket
        B((.42, -.5, z+.1), (1.55, .05, .2), bc)            # blanket drape, camera side
        B((.42, 0, z+.28), (1.3, .7, .04), 'blanket2' if bc == 'blanket' else 'moss2')  # mended patch panel
        B((-.92, 0, z+.24), (.52, .68, .16), 'cream')         # pillow
        B((0, .55, z+.32), (2.55, .07, .5), 'root')           # back rail
    for i in range(4):                                        # ladder at the foot
        B((1.42, 0, .45+i*.48), (.07, .62, .07), 'root2')
    for sy in (-1, 1):
        L((1.42, sy*.32, .12), (1.42, sy*.32, 2.0), .04, .035, 'darkroot', 5)
    lamp(-1.25, -.72, 1.15, .85)                              # warm lamp on the bedpost
    L((-1.25, -.5, 1.42), (-1.25, -.72, 1.4), .016, .016, 'iron', 4)
    books(-.75, -.72, .14, 2)
    mug(-.3, -.78, .14, 'russet')
    S((.95, -.68, .2), (.22, .18, .12), 'moss2', 0)           # slippers-ish moss cushion

def refuge_soup_hearth():
    ground(3.0, 2.1)
    # stone-and-root hearth, soup pot over a cozy fire, bowls ready
    root_arch(2.9, 2.6, .62)
    B((0, .45, .95), (1.9, .5, 1.7), 'stone2')                # hearth back
    B((0, .38, .95), (1.55, .3, 1.35), 'stone')
    B((0, .1, .18), (2.0, 1.0, .22), 'stone2')                # hearth slab
    for sx in (-1, 1):
        B((sx*.88, .18, .75), (.34, .75, 1.15), 'stone')
        S((sx*.88, -.22, 1.35), (.16, .1, .12), 'moss2', 0)
    B((0, .18, 1.62), (2.1, .8, .18), 'darkroot')             # mantel beam
    C((0, .3, 2.05), .34, .24, .75, 'stone2', 8)              # chimney throat
    C((0, -.05, .34), .5, .44, .12, 'soil', 10)               # ash bed
    for i in range(3):
        a = i*math.tau/3 + .4
        L((.34*math.cos(a), -.05+.3*math.sin(a), .38), (-.08*math.cos(a), -.05-.06*math.sin(a), .52),
          .05, .04, 'darkroot', 5)
    C((0, -.05, .66), .26, .04, .62, 'russet2', 7)            # cozy flame
    C((.09, -.05, .76), .16, .025, .55, 'amber', 7, (0, math.radians(-10), 0))
    C((-.1, .02, .56), .12, .025, .36, 'amber2', 7, (0, math.radians(9), 0))
    # soup pot hanging from a swing arm
    L((.85, .1, 1.5), (0, -.05, 1.42), .032, .028, 'iron', 5)
    L((0, -.05, 1.42), (0, -.05, 1.24), .014, .014, 'iron', 4)
    S((0, -.05, 1.06), (.34, .3, .26), 'iron', 0)             # pot belly
    C((0, -.05, 1.28), .27, .29, .08, 'iron', 8)
    C((0, -.05, 1.31), .24, .24, .03, 'soup', 8)             # soup surface
    S((.1, -.12, 1.34), (.06, .05, .03), 'moss2', 0)          # herb fleck
    ring((0, -.05, 1.36), .22, .02, 'iron', rot=(0, math.pi/2, 0), maj=8, mnr=3)
    L((.3, -.2, 1.3), (.55, -.45, 1.02), .022, .03, 'root2', 5)  # ladle resting
    C((.58, -.48, .98), .07, .04, .06, 'brass', 8)
    for x, c in ((-.62, 'teal'), (-.35, 'russet'), (.68, 'moss')):  # bowls on the slab
        C((x, -.42, .36), .13, .08, .1, c, 9)
        C((x, -.42, .42), .1, .1, .02, 'soup', 9)
    jar(-.78, .3, 1.71, 'amber', .8); jar(.75, .3, 1.71, 'teal', .8)  # mantel jars
    lamp(.45, .28, 2.0, .8)
    for i in range(3):                                        # firewood stack
        L((1.18, -.35+i*.02, .26+i*.17), (1.18, .35, .26+i*.17), .085, .08, 'bark', 6)
        C((1.18, -.38+i*.02, .26+i*.17), .07, .07, .04, 'canvas', 7, (math.pi/2, 0, 0))

def marl_tool_wall():
    ground(2.9, 1.7)
    # Marl's peg wall of mending tools: hammer, wrench shapes, rope,
    # jars of fixings, folded cloth. Plain tools, no labels.
    root_arch(2.8, 2.65, .5)
    B((0, .42, 1.35), (2.3, .1, 2.1), 'root2')                # peg board
    B((0, .36, 1.35), (2.05, .04, 1.85), 'root')
    for ix in range(5):
        for iz in range(3):
            B((-.85+ix*.42, .32, .8+iz*.5), (.055, .03, .055), 'darkroot')  # peg holes
    # hammer
    L((-.82, .26, 1.95), (-.82, .26, 1.35), .035, .03, 'root2', 5)
    B((-.82, .26, 2.02), (.3, .11, .13), 'iron')
    # wrench (open jaw suggested by two prongs)
    L((-.35, .26, 1.9), (-.35, .26, 1.3), .032, .038, 'brass', 5)
    B((-.42, .26, 2.02), (.07, .09, .2), 'brass', (0, math.radians(18), 0))
    B((-.28, .26, 2.02), (.07, .09, .2), 'brass', (0, math.radians(-18), 0))
    # saw: toothed suggestion via stepped boxes + handle
    B((.28, .26, 1.86), (.78, .04, .2), 'stone', (0, 0, math.radians(-8)))
    for i in range(5):
        B((.02+i*.15, .26, 1.72-i*.02), (.07, .04, .07), 'stone2', (0, 0, math.radians(45)))
    B((.72, .26, 1.78), (.16, .1, .3), 'darkroot', (0, 0, math.radians(-8)))
    # coiled rope + hanging lantern
    ring((.88, .24, 1.25), .2, .045, 'rope', rot=(math.pi/2, 0, 0), maj=11, mnr=3)
    ring((.88, .22, 1.25), .14, .04, 'rope', rot=(math.pi/2, 0, 0), maj=10, mnr=3)
    lamp(-.88, .05, .95, .8)
    # lower shelf: jars, folded mending cloth, spool row
    B((0, .18, .52), (2.25, .55, .09), 'darkroot')
    jar(-.8, .15, .57, 'teal', .85); jar(-.42, .15, .57, 'amber', .85); jar(-.05, .15, .57, 'moss', .85)
    for i, c in enumerate(('blanket', 'canvas', 'teal')):
        B((.55, .15, .63+i*.11), (.52, .4, .1), c)
    for i, c in enumerate(('russet', 'amber', 'teal2')):
        C((.95, -.05+i*.2, .66), .06, .06, .18, c, 8)         # thread spools
        C((.95, -.05+i*.2, .77), .075, .075, .03, 'root2', 8)
    stool(-.95, -.55); mug(-.95, -.55, .62, 'teal')

def refuge_long_table():
    ground(3.3, 2.1)
    # long communal table: benches, bowls, bread, blank ledger, lamp
    B((0, 0, .92), (2.9, 1.15, .12), 'root2')
    B((0, 0, .86), (3.0, 1.25, .05), 'darkroot')
    for sx in (-1, 1):
        for sy in (-1, 1):
            L((sx*1.3, sy*.42, .1), (sx*1.34, sy*.45, .88), .065, .055, 'bark', 6)
        B((sx*1.32, 0, .35), (.09, .85, .09), 'root')
    B((0, 0, .3), (2.6, .09, .09), 'root')                    # stretcher
    for sy in (-1, 1):                                        # benches both sides
        B((0, sy*.95, .52), (2.6, .34, .09), 'root2')
        for sx in (-1, 1):
            B((sx*1.1, sy*.95, .3), (.11, .28, .42), 'darkroot')
        B((-.4, sy*.95, .6), (1.1, .3, .06), 'blanket' if sy < 0 else 'teal')  # bench cushions
    lamp(0, .1, 1.42, 1.05)                                   # table lamp, warm centre
    C((0, .1, 1.02), .16, .2, .1, 'brass', 9)
    for x, y, c in ((-.95, -.3, 'teal'), (-.95, .35, 'russet'), (.95, -.3, 'moss'), (.95, .35, 'plum')):
        C((x, y, 1.03), .14, .09, .1, c, 9)                   # soup bowls
        C((x, y, 1.09), .11, .11, .02, 'soup', 9)
        mug(x+.32, y-.05, .98, c)
    S((-.45, .38, 1.06), (.3, .17, .13), 'blanket2', 0)       # bread loaf on board
    B((-.45, .38, 1.0), (.72, .42, .04), 'root')
    for i in range(3):
        B((-.58+i*.13, .38, 1.16), (.03, .2, .03), 'canvas', (0, 0, .4))  # scored crust
    books(.55, -.35, .98, 2)                                  # blank ledger stack
    jar(1.32, .3, .98, 'amber', .8)
    S((-1.3, -.32, 1.08), (.1, .09, .09), 'russet2', 0)       # fruit
    S((-1.18, -.42, 1.08), (.09, .08, .08), 'moss2', 0)

def preserve_share_choice_table():
    ground(3.0, 2.0)
    # The choice table: two blank plinths side by side, nothing on
    # them, no labels, no symbols. Warm lamp between, benches facing.
    root_arch(2.9, 2.6, .6)
    B((0, .05, .78), (2.5, 1.0, .12), 'root2')                # table top
    B((0, .05, .71), (2.6, 1.1, .05), 'darkroot')
    for sx in (-1, 1):
        for sy in (-1, 1):
            L((sx*1.1, .05+sy*.36, .1), (sx*1.14, .05+sy*.38, .72), .06, .05, 'bark', 6)
    for sx, c in ((-1, 'moss'), (1, 'amber')):
        x = sx*.68
        B((x, .05, .92), (.62, .62, .14), 'stone2')           # plinth base
        C((x, .05, 1.18), .3, .24, .4, 'stone', 8)            # plinth body
        ring((x, .05, 1.02), .31, .035, c, maj=10, mnr=3)     # plain coloured band, no symbol
        B((x, .05, 1.44), (.66, .66, .12), 'stone')           # blank top slab -- empty
        B((x, .05, 1.52), (.5, .5, .04), 'canvas')            # plain cloth, nothing placed
    lamp(0, .05, 1.5, .95)                                    # warm lamp between the plinths
    C((0, .05, 1.06), .15, .19, .1, 'brass', 9)
    B((0, -.85, .5), (1.9, .34, .09), 'root2')                # facing bench
    for sx in (-1, 1):
        B((sx*.8, -.85, .28), (.11, .28, .4), 'darkroot')
    B((0, -.85, .58), (1.2, .3, .06), 'blanket')
    mug(-.55, -.6, .14, 'teal'); mug(.55, -.6, .14, 'russet')
    books(-1.15, -.55, .14, 2)

def warm_lamp_sconce_row():
    ground(3.2, 1.6)
    # root wall panel with a row of warm lamp sconces, all glowing
    # though nobody lit them; small shelf and stools below.
    root_arch(3.0, 2.7, .5)
    B((0, .42, 1.3), (2.7, .12, 2.2), 'bark')                 # root wall panel
    B((0, .35, 1.3), (2.45, .05, 1.95), 'root')
    for i, x in enumerate((-1.0, -.34, .34, 1.0)):
        L((x, .32, 1.78), (x, -.02, 1.92), .035, .03, 'brass', 5)   # sconce arm
        C((x, -.02, 1.82), .11, .07, .08, 'brass', 7)               # cup
        C((x, -.02, 2.08), .15, .11, .34, 'amber', 7)               # warm glass
        C((x, -.02, 2.3), .17, .07, .14, 'brass', 7)                # cap
        B((x, .3, 1.72), (.09, .05, .09), 'brass2')                 # wall boss
    B((0, .12, .78), (2.5, .5, .09), 'darkroot')              # low shelf
    jar(-.95, .1, .83, 'teal', .85); jar(-.55, .1, .83, 'amber', .85)
    books(.15, .1, .83, 3)
    C((.85, .1, .95), .16, .11, .24, 'moss', 9)               # plant pot
    for i in range(4):
        a = i*1.6
        L((.85, .1, 1.05), (.85+.16*math.cos(a), .1+.14*math.sin(a), 1.32), .02, .01, 'moss', 4)
        S((.85+.18*math.cos(a), .1+.16*math.sin(a), 1.36), (.07, .06, .08), 'moss2', 0)
    stool(-.7, -.55); stool(.7, -.55)
    mug(-.7, -.55, .62, 'russet')

def root_cellar_shelves():
    ground(3.1, 1.9)
    # cellar shelves grown between root ribs: preserve jars, sacks,
    # root vegetables, a hanging lamp. Blank jar cloths, no labels.
    root_arch(3.0, 2.75, .55)
    for sx in (-1, 1):
        L((sx*1.32, .3, .05), (sx*1.32, .3, 2.35), .075, .06, 'bark', 7)
        L((sx*1.32, -.35, .05), (sx*1.32, -.35, 2.35), .06, .05, 'root', 6)
    jar_cols = ['amber', 'teal', 'russet', 'moss', 'plum']
    for lvl, z in enumerate((.35, 1.05, 1.75)):
        B((0, 0, z), (2.75, .85, .1), 'root2')
        for i in range(4):
            x = -.98 + i*.65
            if (lvl + i) % 4 == 3:
                books(x, .05, z+.05, 1)
            else:
                jar(x, .1, z+.05, jar_cols[(lvl*2+i) % 5], 1.05)
                if i % 2 == 0:
                    B((x+.32, -.2, z+.2), (.3, .3, .3), 'canvas')  # stored bundle
                    B((x+.32, -.2, z+.37), (.32, .32, .05), 'rope')
    B((0, 0, 2.42), (2.75, .85, .1), 'darkroot')              # top board
    for x, c in ((-.85, 'canvas'), (0, 'blanket'), (.85, 'canvas')):  # sacks on top
        S((x, 0, 2.68), (.34, .28, .26), c, 0)
        B((x, 0, 2.88), (.26, .22, .07), 'rope')
    for x in (-1.05, -.55, .55, 1.05):                        # root veg crate at floor
        C((x, -.68, .24), .09, .03, .3, 'russet2', 5, (math.radians(24), 0, .2))
        B((x, -.78, .42), (.13, .1, .16), 'moss2', (0, 0, .3))
    B((0, -.68, .2), (2.5, .42, .3), 'root')                  # crate
    C((0, -.55, 2.12), .14, .1, .32, 'amber', 7)              # hanging warm lamp
    C((0, -.55, 2.33), .16, .06, .13, 'brass', 7)
    L((0, -.3, 2.42), (0, -.55, 2.4), .016, .016, 'iron', 4)

def mended_cloak_rack():
    ground(2.7, 1.7)
    # cloak rack of mended cloaks: patch panels, scarves, boots below
    root_arch(2.6, 2.6, .5)
    for sx in (-1, 1):
        L((sx*1.05, .25, .05), (sx*1.05, .25, 2.2), .07, .055, 'bark', 7)
        C((sx*1.05, .25, .13), .26, .2, .24, 'stone2', 8)
    L((-1.15, .25, 2.12), (1.15, .25, 2.12), .045, .04, 'root2', 6)  # hanging rail
    cloaks = [(-.78, 'teal', 'blanket2'), (-.26, 'russet', 'canvas'),
              (.26, 'moss', 'amber'), (.78, 'plum', 'teal2')]
    for x, c, patch in cloaks:
        B((x, .25, 2.16), (.07, .07, .14), 'brass')            # hook
        C((x, .22, 1.62), .3, .13, .95, c, 8)                 # cloak body, flared hem
        C((x, .22, 1.98), .15, .17, .22, c, 8)                # shoulders/hood roll
        B((x-.1, -.02, 1.42), (.2, .04, .26), patch, (0, 0, .12))   # mended patch, camera side
        B((x+.13, -.05, 1.78), (.15, .04, .18), patch, (0, 0, -.1)) # second patch
        C((x, .22, 1.18), .31, .29, .07, 'darkroot', 8)        # hem band
    # scarves draped on the rail ends
    for x, c in ((-1.05, 'amber'), (1.05, 'russet2')):
        B((x, .1, 1.82), (.16, .05, .62), c, (math.radians(6), 0, .08))
        B((x, .42, 1.9), (.16, .05, .46), c, (math.radians(-6), 0, -.06))
    for x in (-.78, -.26, .26, .78):                          # boots in a row below
        for dx in (-.09, .09):
            B((x+dx, -.35, .22), (.13, .16, .3), 'darkroot')
            B((x+dx, -.48, .14), (.13, .3, .12), 'bark')
            B((x+dx, -.35, .38), (.15, .18, .05), 'rope')
    lamp(1.25, -.35, 1.05, .8)
    L((1.25, -.35, .1), (1.25, -.35, .78), .035, .03, 'darkroot', 5)
    stool(-1.2, -.5)

def refuge_water_barrel_lumen():
    ground(2.7, 1.9)
    # water barrel with a soft teal lumen glow on the surface, dipper,
    # cups and a wash basin beside it. Glow only -- no source shown.
    for i in range(9):                                        # barrel staves
        a = i*math.tau/9
        B((.52*math.cos(a), .1+.52*math.sin(a), .62), (.34, .07, 1.05),
          'root2' if i % 2 == 0 else 'root', (0, 0, a+math.pi/2))
    for z in (.32, .68, 1.04):
        ring((0, .1, z), .56, .035, 'brass', maj=11, mnr=3)   # brass hoops
    C((0, .1, 1.12), .5, .5, .05, 'teal', 12)                 # water surface
    C((0, .1, 1.15), .36, .36, .03, 'lumen', 12)              # soft lumen glow disc
    C((-.12, .0, 1.17), .16, .16, .02, 'lumen2', 10)
    for i in range(4):                                        # glow motes rising, plain spheres
        S((-.25+i*.17, .05+(i % 2)*.12, 1.38+i*.14), (.045,)*3, 'lumen', 0)
    L((.45, -.25, 1.18), (.95, -.6, .92), .028, .024, 'root2', 5)  # dipper handle
    C((1.0, -.64, .86), .13, .09, .16, 'brass', 9)            # dipper cup
    C((1.0, -.64, .95), .1, .1, .02, 'lumen', 9)
    B((-1.0, -.35, .62), (.85, .6, .09), 'root2')             # wash stand
    for sx in (-1, 1):
        for sy in (-1, 1):
            B((-1.0+sx*.34, -.35+sy*.2, .3), (.09, .09, .6), 'darkroot')
    C((-1.0, -.35, .76), .34, .22, .2, 'teal', 11)            # wash basin
    C((-1.0, -.35, .85), .28, .28, .03, 'lumen', 11)
    B((-1.42, -.35, .55), (.06, .42, .55), 'canvas')          # towel over stand edge
    B((-1.42, -.35, .78), (.07, .44, .08), 'teal2')
    mug(.85, .45, .14, 'teal'); mug(1.15, .2, .14, 'russet')
    jar(-.95, .45, .14, 'amber', .9)
    S((.75, -.7, .2), (.2, .16, .12), 'moss2', 0)

def salamander_rest_mat():
    ground(2.9, 2.0)
    # low warm rest mat for salamander guests: woven mat, cushion
    # rings, warm stones, shallow dish, small lamp. Cozy, no cage.
    B((0, 0, .17), (2.2, 1.35, .07), 'blanket')               # woven mat
    B((0, 0, .21), (1.95, 1.12, .03), 'blanket2')
    for i in range(5):                                        # woven stripes
        B((-.8+i*.4, 0, .235), (.16, 1.12, .02), 'russet' if i % 2 == 0 else 'teal')
    for x, c in ((-.62, 'teal'), (.05, 'russet'), (.68, 'moss')):  # cushion rings to curl in
        ring((x, -.08, .3), .27, .1, c, maj=9, mnr=3)
        C((x, -.08, .26), .24, .24, .06, 'canvas', 10)
    for x, y in ((-1.05, .55), (-.35, .62), (.4, .6), (1.05, .5)):  # warm stones along the back
        S((x, y, .3), (.24, .18, .17), 'stone', 0)
        S((x, y-.1, .42), (.12, .07, .07), 'amber', 0)        # warm glow patch
    C((1.05, -.62, .24), .26, .15, .15, 'teal', 10)           # shallow water dish
    C((1.05, -.62, .32), .2, .2, .02, 'lumen', 10)
    C((-.95, -.65, .24), .24, .14, .14, 'russet', 10)         # snack dish
    for i in range(4):
        a = i*1.6
        S((-.95+.1*math.cos(a), -.65+.09*math.sin(a), .34), (.055,)*3, 'amber', 0)
    lamp(-1.2, .55, .95, .85)
    L((-1.2, .55, .1), (-1.2, .55, .68), .04, .034, 'darkroot', 6)
    C((-1.2, .55, .14), .2, .15, .16, 'stone2', 8)
    books(1.15, .62, .14, 2)
    S((.35, -.68, .22), (.18, .14, .1), 'moss2', 0)

def refuge_notice_pegboard_blank():
    ground(2.8, 1.6)
    # notice pegboard of pinned BLANK notes and a blank roster sheet;
    # nothing written anywhere. Bench and lamp below.
    root_arch(2.7, 2.6, .5)
    for sx in (-1, 1):
        L((sx*1.05, .35, .05), (sx*1.05, .35, 2.3), .065, .052, 'bark', 7)
    B((0, .35, 1.45), (2.25, .09, 1.65), 'root2')
    B((0, .29, 1.45), (2.0, .04, 1.42), 'canvas')
    B((0, .35, 2.36), (2.45, .34, .08), 'teal', (math.radians(12), 0, 0))  # little roof
    notes = [(-.78, .42), (-.38, .48), (.05, .4), (.48, .5), (.82, .38),
             (-.7, -.02), (-.25, .05), (.22, -.04), (.68, .02),
             (-.55, -.45), (-.05, -.5), (.45, -.44), (.85, -.42)]
    for i, (dx, dz) in enumerate(notes):
        B((dx, .24, 1.45+dz), (.3, .02, .38), 'paper' if i % 3 else 'cream',
          (0, 0, .09 if i % 2 else -.07))
        B((dx, .21, 1.45+dz+.17), (.05, .04, .05), 'brass')   # pin
    B((-.88, .24, -.02+1.45), (.34, .02, .6), 'paper', (0, 0, .05))  # big blank sheet
    B((0, -.45, .5), (1.9, .34, .09), 'root2')                # bench below
    for sx in (-1, 1):
        B((sx*.8, -.45, .28), (.11, .28, .4), 'darkroot')
    books(-.6, -.45, .55, 2)
    mug(.55, -.45, .55, 'teal')
    lamp(1.18, -.3, 1.1, .85)
    L((1.18, -.3, .1), (1.18, -.3, .82), .036, .03, 'darkroot', 5)
    jar(-1.18, -.35, .14, 'amber', .85)

def chorling_warm_perch_hearth():
    ground(2.8, 1.9)
    # OPEN Chorling perch beside a small hearth: branch, swing, nest
    # cushion, berry dish, warm lamp. Never caged, no bars anywhere.
    B((.85, .45, .55), (1.0, .55, 1.0), 'stone2')             # small hearth block
    B((.85, .18, .5), (.62, .18, .62), 'stone')
    C((.85, .05, .3), .3, .26, .1, 'soil', 9)
    C((.85, .05, .52), .18, .03, .45, 'russet2', 7)           # small cozy flame
    C((.92, .05, .6), .11, .02, .4, 'amber', 7, (0, math.radians(-9), 0))
    B((.85, .3, 1.12), (1.15, .6, .14), 'darkroot')           # mantel
    jar(.55, .35, 1.19, 'teal', .75); mug(1.15, .3, 1.19, 'russet')
    # perch post + branch reaching toward the warmth
    L((-.75, -.2, .05), (-.75, -.2, 1.5), .06, .048, 'bark', 7)
    C((-.75, -.2, .12), .26, .2, .2, 'stone2', 9)
    L((-.75, -.2, 1.45), (.35, -.28, 1.68), .055, .038, 'root2', 6)
    L((-.45, -.23, 1.56), (-.72, -.5, 1.86), .03, .02, 'root2', 5)
    L((-.05, -.26, 1.64), (.12, -.55, 1.9), .028, .018, 'root2', 5)
    for x, y, z, c in ((-.74, -.54, 1.92, 'moss2'), (-.3, -.45, 1.72, 'moss'), (.14, -.58, 1.96, 'moss2')):
        S((x, y, z), (.13, .1, .12), c, 0)                    # leaf tufts
    ring((-.75, -.2, .95), .085, .026, 'rope', maj=9, mnr=3)
    # open swing perch hanging from the branch
    for sx in (-1, 1):
        L((-.15+sx*.22, -.25, 1.6), (-.15+sx*.22, -.25, 1.08), .014, .014, 'rope', 4)
    L((-.42, -.25, 1.06), (.12, -.25, 1.06), .035, .03, 'root2', 6)
    S((-.15, -.25, 1.15), (.2, .15, .09), 'amber', 0)         # swing cushion
    # nest cushion bowl on a low stump
    C((-.95, .55, .3), .3, .34, .5, 'bark', 9)
    C((-.95, .55, .56), .34, .24, .14, 'blanket', 10)
    ring((-.95, .55, .64), .3, .07, 'blanket2', maj=11, mnr=3)
    C((.15, -.72, .22), .25, .15, .16, 'teal', 10)            # berry dish
    for i in range(5):
        a = i*1.4
        S((.15+.1*math.cos(a), -.72+.1*math.sin(a), .34), (.055,)*3, 'russet2', 0)
    C((-.55, -.78, .2), .21, .13, .14, 'stone', 10)           # water dish
    C((-.55, -.78, .28), .17, .17, .02, 'lumen', 10)
    lamp(.55, -.65, .85, .85)                                 # warm lamp by the perch
    L((.55, -.65, .1), (.55, -.65, .58), .036, .03, 'darkroot', 5)

PROPS = [('refuge_bunk_bed', refuge_bunk_bed, 'Rootside Refuge root-post bunk beds with mended patch blankets, pillows, ladder, bedside warm lamp, books and mug'),
         ('refuge_soup_hearth', refuge_soup_hearth, 'Refuge soup hearth: stone hearth under root ribs, soup pot hanging over a cozy fire, bowls ready, mantel jars and lamp, firewood stack'),
         ('marl_tool_wall', marl_tool_wall, "Marl's tool wall: peg board with hammer, wrench, saw and coiled rope, shelf of fixing jars, folded mending cloth and thread spools (plain tools, no labels)"),
         ('refuge_long_table', refuge_long_table, 'Refuge long communal table with benches and cushions, soup bowls and mugs, bread loaf, blank ledger stack and warm table lamp'),
         ('preserve_share_choice_table', preserve_share_choice_table, 'Preserve/Share choice table: two blank plinths side by side with plain coloured bands, nothing placed on them, no labels or symbols, warm lamp between, facing bench'),
         ('warm_lamp_sconce_row', warm_lamp_sconce_row, 'Root wall panel with a row of four warm lamp sconces glowing though nobody lit them, shelf with jars, books and a plant, stools below'),
         ('root_cellar_shelves', root_cellar_shelves, 'Root cellar shelves between root ribs: preserve jars with blank cloth lids, sacks, root vegetable crate and hanging warm lamp'),
         ('mended_cloak_rack', mended_cloak_rack, 'Mended cloak rack: four patched cloaks on a root rail, scarves, boots in a row below, lamp and stool'),
         ('refuge_water_barrel_lumen', refuge_water_barrel_lumen, 'Refuge water barrel with brass hoops and a soft teal lumen glow on the surface, dipper, wash basin stand with towel, cups and jar (glow only, no source shown)'),
         ('salamander_rest_mat', salamander_rest_mat, 'Salamander rest mat: woven striped mat with cushion rings to curl in, warm stones, water and snack dishes, warm lamp'),
         ('refuge_notice_pegboard_blank', refuge_notice_pegboard_blank, 'Refuge notice pegboard of pinned blank notes and a big blank sheet, nothing written, bench with books and mug below, warm lamp'),
         ('chorling_warm_perch_hearth', chorling_warm_perch_hearth, 'Open Chorling warm perch beside a small hearth: branch, swing cushion, nest bowl, berry and water dishes, warm lamp, never caged')]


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
kit, mat = 'rootside_refuge', 'RootsideRefugeVertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_rootside_refuge.py',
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
    sc.render.engine = 'CYCLES'; sc.cycles.samples = 8; sc.cycles.device = 'CPU'  # low-sample sheet; Workbench needs libEGL (absent)
    sc.render.resolution_x = 1900; sc.render.resolution_y = 1425
    sc.render.filepath = str(sheet_path); bpy.ops.render.render(write_still=True)
    print('SHEET', sheet_path, flush=True)
