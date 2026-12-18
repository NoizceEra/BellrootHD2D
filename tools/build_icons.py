"""Icons kit (waymarker emblem stands). Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_icons.py -- [--sheet /abs/sheet.png]
Writes art/models/icons/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE vertex-colour material.
Lore: large readable emblems on rug/plinth stands like waymarkers -- the bell,
the chain of whispers in order (frogs, turtles, owls, rats, salamanders,
foxes), quiet hints of the three cabals (moss bells / Quiet Chorus, chalk
hand / Hollow Hand, ring-of-ears seal / Court of Listeners), an open
Chorling perch (never caged) and the garden wall gate. Hints only: no open
mystery (Bell maker/crack, energy source, XII, Listener, wall builder,
Chorling origins) is answered. Cozy storybook, never grim.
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
random.seed(7412)
PAL = dict(moss='5c8a52', moss2='7aa864', fleck='d8f0a0',
           wood='6b4a30', darkwood='4c3420', palewood='a8885c', bark='5c4230',
           stone='8a8f88', stone2='a8aca2', slate='4c5258', cream='f0e8d0',
           brass='b08a4c', gold='d8a83c', amber='f0a83c', amber2='ffcf7a',
           copper='b4703c', red='c45c4c', rust='b45a38', orange='d87a3c',
           plum='7a4a6c', teal='3f8a7a', sky='7aa8c4', rain2='8cc0dc',
           pink='f0b8c8', pink2='e088a8', cushion='c46a7a', cushion2='e098a8',
           leaf='5c9a4c', leaf2='86c468', leather='8a5c38', clay='b47a58',
           sage='9ab48a', frog='6aa84c', frog2='a8d878', turtle='4c7a5c',
           owl='8a6a4c', owl2='c4a878', rat='9a8a8c', rat2='c4b4b8',
           sal='d86a4c', sal2='f0a83c', fox='d87a3c', chalk='f4f0e4',
           ear='e0b498', ear2='c4886c', dark='2c2c30', white='ffffff')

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

def ring(p, r, t, c, rot=(0, 0, 0), maj=12, mnr=4):
    bpy.ops.mesh.primitive_torus_add(location=p, rotation=rot, major_radius=r, minor_radius=t,
                                     major_segments=maj, minor_segments=mnr)
    return paint(bpy.context.object, c)

def poly(verts, c, thick=0.0):
    me = bpy.data.meshes.new('poly'); o = bpy.data.objects.new('poly', me)
    bpy.context.collection.objects.link(o)
    n = len(verts)
    me.from_pydata([tuple(v) for v in verts] + ([(v[0], v[1]+thick, v[2]) for v in verts] if thick else []),
                   [], [tuple(range(n))] + ([tuple(range(2*n-1, n-1, -1))] if thick else []) +
                   ([(i, (i+1) % n, n+(i+1) % n, n+i) for i in range(n)] if thick else []))
    me.update()
    if not thick:
        bm = bmesh.new(); bm.from_mesh(me); bm.faces.ensure_lookup_table()
        vs = [v.co.copy() for v in bm.faces[0].verts]
        nv = [bm.verts.new(v) for v in reversed(vs)]; bm.faces.new(nv)
        bm.to_mesh(me); bm.free()
    return paint(o, c)

def rug(c='cushion', c2='cream', r=.9):
    C((0, 0, .035), r, r*.94, .07, c, 12)
    C((0, 0, .075), r*.78, r*.74, .03, c2, 11)
    C((0, 0, .09), r*.55, r*.52, .02, c, 10)

def stand(rug_c, rug_c2, shield_c, rim_c='brass'):
    """Rug + stone plinth + post + round shield disc facing -Y. Emblem sits at y~-0.18, z~1.35."""
    rug(rug_c, rug_c2, .9)
    C((0, .12, .22), .42, .34, .28, 'stone', 10)          # plinth
    C((0, .12, .4), .34, .3, .1, 'stone2', 10)
    L((0, .12, .4), (0, .12, 1.05), .055, .045, 'darkwood', 7)  # post
    L((-.3, .12, .12), (0, .12, .55), .03, .026, 'darkwood', 5)  # braces
    L((.3, .12, .12), (0, .12, .55), .03, .026, 'darkwood', 5)
    # shield disc (axis along Y) + rim
    C((0, .02, 1.38), .62, .62, .09, shield_c, 14, (math.pi/2, 0, 0))
    ring((0, -.03, 1.38), .62, .045, rim_c, rot=(math.pi/2, 0, 0), maj=16, mnr=4)
    S((0, .12, .48), (.07,)*3, 'brass', 0)
    # little ground dressing: pebbles / tufts at rug edge
    for x, y in ((-.68, -.55), (.66, -.5), (.72, .42)):
        S((x, y, .1), (.09, .07, .05), 'stone2', 0)
    for x, y in ((-.72, .3), (.55, -.68)):
        C((x, y, .16), .07, .01, .18, 'leaf', 6)

def bell(cx, cy, cz, body='gold', scale=1.0):
    s = scale
    ring((cx, cy, cz+.52*s), .09*s, .028*s, 'darkwood', rot=(0, math.pi/2, 0), maj=9, mnr=3)  # loop
    S((cx, cy, cz+.38*s), (.2*s, .15*s, .18*s), body, 1)       # crown dome
    C((cx, cy, cz+.05*s), .42*s, .2*s, .55*s, body, 12)        # flared body
    ring((cx, cy, cz-.22*s), .42*s, .04*s, 'brass', maj=14, mnr=3)  # lip
    S((cx, cy, cz-.3*s), (.09*s, .08*s, .1*s), 'darkwood', 0)  # clapper
    B((cx, cy-.3*s, cz+.12*s), (.5*s, .04, .09*s), 'amber2')   # shine band (front)

def eyes(cx, cy, cz, dx, r=.07, iris='dark'):
    for sx in (-dx, dx):
        S((cx+sx, cy, cz), (r, r*.55, r), 'white', 0)
        S((cx+sx, cy-r*.5, cz), (r*.48, r*.3, r*.48), iris, 0)

# ---------------- Icons kit ----------------
def bell_emblem_stand():
    stand('wine' if 'wine' in PAL else 'red', 'cream', 'teal')
    bell(0, -.16, 1.32, 'gold', 1.05)
    for sx, r in ((-.52, .16), (.52, .16)):                    # sound arcs
        ring((sx, -.14, 1.5), r, .022, 'amber2', rot=(math.pi/2, 0, 0), maj=10, mnr=3)
    for x in (-.35, .35):
        S((x, -.2, .98), (.05, .04, .06), 'brass', 0)          # small bells at shield foot

def frog_waymarker_emblem():
    stand('moss', 'cream', 'sky')
    S((0, -.14, 1.22), (.42, .2, .34), 'frog', 1)              # body
    S((0, -.24, 1.12), (.3, .1, .22), 'frog2', 0)              # belly
    for sx in (-.22, .22):                                     # eye stalks
        L((sx, -.18, 1.48), (sx, -.22, 1.66), .045, .04, 'frog', 6)
    eyes(0, -.26, 1.7, .22, .1)
    B((0, -.36, 1.34), (.34, .03, .045), 'dark')               # smile line
    for sx in (-.44, .44):                                     # splayed feet
        S((sx, -.22, .96), (.17, .12, .09), 'frog', 0)
        for i in range(3):
            S((sx+(i-1)*.11, -.36, .92), (.045,)*3, 'frog2', 0)
    C((-.48, -.16, 1.78), .14, .02, .06, 'leaf2', 8)           # lily pad hint
    S((.5, -.18, 1.82), (.07, .05, .07), 'pink', 0)            # pond flower

def turtle_ferry_emblem():
    stand('teal', 'cream', 'sage')
    S((0, -.1, 1.3), (.5, .22, .4), 'turtle', 1)               # shell
    S((0, -.3, 1.32), (.36, .07, .29), 'bark', 0)              # shell plate (dark rim read)
    S((0, -.35, 1.34), (.29, .05, .22), 'moss2', 0)
    for x, z in ((-.2, 1.48), (.18, 1.5), (0, 1.22), (-.28, 1.18), (.3, 1.2)):
        S((x, -.34, z), (.09, .04, .08), 'sage', 0)            # shell spots
    S((0, -.3, 1.8), (.19, .15, .17), 'frog2', 0)              # head up, big and forward
    eyes(0, -.44, 1.84, .08, .05)
    for sx in (-.52, .52):                                     # flippers
        S((sx, -.18, 1.08), (.18, .1, .1), 'turtle', 0)
    B((0, -.2, .94), (.62, .06, .07), 'rain2')                 # water line
    B((-.2, -.24, .86), (.3, .04, .05), 'sky')
    # tiny ferry lantern on a pole from the shell
    L((.34, -.05, 1.55), (.48, -.12, 1.92), .022, .018, 'darkwood', 5)
    B((.48, -.16, 1.84), (.13, .1, .16), 'amber2')
    C((.48, -.16, 1.96), .11, .03, .08, 'red', 7)

def owl_watch_emblem():
    stand('plum', 'cream', 'slate')
    S((0, -.14, 1.3), (.38, .2, .46), 'owl', 1)                # body
    S((0, -.3, 1.18), (.26, .08, .32), 'owl2', 0)              # belly
    for sx in (-.26, .26):                                     # ear tufts
        C((sx, -.14, 1.82), .09, .01, .24, 'owl', 6, (0, sx*1.2, 0))
    for sx in (-.17, .17):                                     # big watch eyes
        S((sx, -.32, 1.58), (.13, .05, .13), 'cream', 0)
        S((sx, -.37, 1.58), (.07, .03, .07), 'dark', 0)
        S((sx+.03, -.4, 1.62), (.025,)*3, 'white', 0)
    C((0, -.36, 1.42), .07, .01, .12, 'amber', 5, (math.pi, 0, 0))  # beak
    for sx in (-.4, .4):                                       # folded wings
        S((sx, -.12, 1.24), (.13, .14, .34), 'bark', 0)
    L((-.45, -.16, .92), (.45, -.16, .92), .04, .04, 'bark', 6)  # branch perch
    for sx in (-.14, .14):
        S((sx, -.2, .96), (.08, .07, .05), 'amber', 0)         # feet
    S((.52, -.16, 1.86), (.09, .04, .09), 'amber2', 0)         # early star

def rat_post_emblem():
    stand('rust', 'cream', 'cream', 'copper')
    S((-.05, -.14, 1.26), (.44, .2, .3), 'rat', 1)             # body
    C((.42, -.2, 1.38), .16, .03, .34, 'rat2', 8, (0, -math.pi/2.3, 0))  # pointed muzzle
    S((.58, -.28, 1.44), (.045,)*3, 'pink2', 0)                # nose
    for sx, z in ((.24, 1.62), (.02, 1.66)):                   # round ears
        S((sx, -.16, z), (.13, .05, .13), 'rat', 0)
        S((sx, -.21, z), (.08, .03, .08), 'pink', 0)
    eyes(.3, -.3, 1.5, .0, .055) if False else S((.32, -.32, 1.5), (.055, .04, .055), 'dark', 0)
    # long curling tail
    pts = [(-.45, -.12, 1.15), (-.62, -.14, 1.35), (-.58, -.14, 1.62), (-.38, -.14, 1.76)]
    for a, b in zip(pts, pts[1:]):
        L(a, b, .035, .026, 'pink2', 5)
    # letter envelope held at the front
    B((.05, -.38, 1.02), (.44, .05, .3), 'white', (0, 0, -.08))
    poly([(-.16, -.42, 1.16), (.26, -.42, 1.16), (.05, -.42, 1.0)], 'pink', thick=.02)
    S((.05, -.44, 1.04), (.05, .025, .05), 'red', 0)           # wax seal
    for sx in (-.3, .18):
        S((sx, -.26, .94), (.11, .09, .06), 'pink', 0)         # feet

def salamander_spring_emblem():
    stand('teal', 'cream', 'moss')
    S((-.08, -.14, 1.3), (.46, .18, .24), 'sal', 1)            # body
    S((.42, -.2, 1.42), (.2, .15, .17), 'sal', 0)              # head
    eyes(.48, -.34, 1.52, .0, .05) if False else S((.5, -.34, 1.52), (.05, .035, .05), 'dark', 0)
    B((.52, -.34, 1.34), (.16, .03, .04), 'dark')              # smile
    pts = [(-.5, -.12, 1.28), (-.66, -.13, 1.05), (-.55, -.13, .86), (-.34, -.13, .9)]
    for a, b in zip(pts, pts[1:]):                             # curled tail
        L(a, b, .07, .04, 'sal', 6)
    for x, z in ((-.3, 1.42), (-.05, 1.5), (.18, 1.44), (-.42, 1.2), (.05, 1.24)):
        S((x, -.3, z), (.07, .04, .07), 'sal2', 0)             # spots
    for x, z in ((-.34, 1.06), (.28, 1.08)):                   # legs
        L((x, -.16, z+.08), (x-.08, -.26, z-.12), .05, .04, 'sal', 5)
        S((x-.1, -.3, z-.14), (.09, .06, .05), 'sal2', 0)
    # spring pool + droplets
    C((.3, -.22, .88), .3, .27, .06, 'rain2', 11)
    ring((.3, -.24, .92), .19, .02, 'sky', maj=11, mnr=3)
    for x, z in ((-.52, 1.72), (.58, 1.78), (.05, 1.86)):
        S((x, -.2, z), (.045, .035, .07), 'rain2', 0)

def fox_trail_emblem():
    stand('orange', 'cream', 'moss')
    # big curled tail behind
    S((-.48, -.05, 1.18), (.2, .14, .42), 'fox', 1)
    S((-.5, -.1, .84), (.16, .12, .16), 'cream', 0)            # tail tip
    S((.02, -.14, 1.28), (.4, .2, .36), 'fox', 1)              # body/head mass
    poly([(-.34, -.3, 1.62), (.38, -.3, 1.62), (.02, -.3, 1.02)], 'fox', thick=.14)  # face wedge
    poly([(-.18, -.46, 1.3), (.22, -.46, 1.3), (.02, -.46, 1.04)], 'cream', thick=.03)  # muzzle blaze
    S((.02, -.5, 1.08), (.06, .04, .05), 'dark', 0)            # nose
    for sx in (-.3, .34):                                      # tall ears
        C((sx, -.16, 1.86), .14, .01, .42, 'fox', 6, (0, sx*.7, 0))
        C((sx, -.24, 1.84), .07, .01, .26, 'dark', 5, (0, sx*.7, 0))
    eyes(.02, -.44, 1.46, .18, .055)
    for sx in (-.24, .28):                                     # front paws
        S((sx, -.26, .92), (.1, .09, .07), 'dark', 0)
    for x in (-.58, -.38):                                     # trail paw prints on shield
        S((x, -.16, .98 if x < -.4 else .86), (.06, .03, .08), 'cream', 0)

def moss_bell_emblem():
    # Quiet Chorus hint: a moss-grown bell, small bells around. No reveal.
    stand('moss', 'cream', 'slate', 'moss2')
    bell(0, -.16, 1.3, 'moss2', 1.0)
    for x, z, r in ((-.3, 1.62, .14), (.28, 1.7, .12), (-.42, 1.3, .11),
                    (.44, 1.36, .1), (0, 1.86, .13), (-.18, 1.06, .1), (.24, 1.02, .09)):
        S((x, -.34, z), (r, r*.55, r*.8), 'moss', 0)           # moss cushions
    for x, z in ((-.52, 1.7), (.54, 1.66), (-.56, 1.12), (.58, 1.08)):
        L((x, -.14, z+.16), (x, -.16, z+.04), .012, .01, 'bark', 3)
        C((x, -.16, z-.04), .07, .035, .13, 'brass', 8)        # small hanging bells
    for x, z in ((-.36, 1.86), (.4, 1.9), (.12, .92)):
        S((x, -.2, z), (.05, .04, .05), 'fleck', 0)            # pale flecks / spores

def chalk_hand_emblem():
    # Hollow Hand hint: a friendly chalk handprint on a dark slate. No reveal.
    stand('slate', 'cream', 'slate', 'chalk')
    # palm + five chalk fingers (open, waving -- friendly, never grim)
    S((0, -.2, 1.24), (.3, .09, .34), 'chalk', 1)
    fingers = [(-.3, 1.62, -.34, 1.94), (-.12, 1.66, -.14, 2.02),
               (.07, 1.66, .08, 1.98), (.25, 1.6, .3, 1.86)]
    for x1, z1, x2, z2 in fingers:
        L((x1, -.22, z1), (x2, -.22, z2), .065, .052, 'chalk', 7)
        S((x2, -.22, z2), (.055, .045, .055), 'chalk', 0)
    L((-.26, -.22, 1.22), (-.52, -.22, 1.42), .07, .055, 'chalk', 7)  # thumb
    S((-.54, -.22, 1.44), (.055, .045, .055), 'chalk', 0)
    # chalk smudges / dust stars around
    for x, z in ((-.5, 1.86), (.52, 1.7), (.48, 1.02), (-.46, .98)):
        S((x, -.14, z), (.06, .03, .06), 'cream', 0)
    B((.42, -.34, .9), (.26, .05, .07), 'chalk', (0, 0, .3))   # chalk stick at foot
    S((0, -.3, 1.2), (.12, .04, .14), 'stone2', 0)             # palm shading smudge

def ring_of_ears_seal_emblem():
    # Court of Listeners hint: a ring of small ear shapes as a seal. No reveal.
    stand('plum', 'cream', 'cream', 'plum')
    ring((0, -.14, 1.4), .44, .035, 'plum', rot=(math.pi/2, 0, 0), maj=18, mnr=4)
    for i in range(8):
        a = i*math.tau/8 + math.tau/16
        x, z = .44*math.cos(a), 1.4+.44*math.sin(a)
        S((x, -.2, z), (.11, .06, .15), 'ear', 0)              # ear shell
        S((x*.92, -.26, z*.98+.03), (.06, .035, .09), 'ear2', 0)  # inner ear
    S((0, -.18, 1.4), (.17, .07, .17), 'amber2', 0)            # warm centre seal dot
    ring((0, -.22, 1.4), .24, .025, 'gold', rot=(math.pi/2, 0, 0), maj=14, mnr=3)
    for i in range(4):                                         # tiny bells between ears
        a = i*math.tau/4
        S((.58*math.cos(a), -.16, 1.4+.58*math.sin(a)), (.045,)*3, 'brass', 0)

def chorling_perch_emblem():
    # Open perch emblem: branch, cushion, leaves, tiny bells. Never caged.
    stand('moss2', 'cream', 'sky', 'palewood')
    L((-.52, -.16, 1.18), (.52, -.16, 1.34), .045, .04, 'bark', 7)   # open perch branch
    L((-.2, -.14, 1.22), (-.44, -.12, 1.52), .03, .02, 'bark', 5)
    L((.24, -.14, 1.3), (.48, -.12, 1.58), .03, .02, 'bark', 5)
    for x, z in ((-.48, 1.6), (-.18, 1.72), (.16, 1.66), (.52, 1.66), (0, 1.86)):
        S((x, -.16, z), (.17, .08, .1), 'leaf' if x < 0 else 'leaf2', 0)  # leaf canopy
    S((0, -.24, 1.02), (.34, .14, .12), 'cushion', 1)          # cushion nest below perch
    S((0, -.3, 1.1), (.24, .09, .08), 'cushion2', 0)
    for x in (-.34, .36):                                      # tiny bell charms
        L((x, -.18, 1.22), (x, -.2, 1.06), .01, .008, 'bark', 3)
        C((x, -.2, 1.0), .045, .025, .09, 'brass', 7)
    S((.58, -.18, 1.06), (.07, .05, .07), 'pink', 0)           # blossom
    S((-.6, -.18, 1.34), (.06, .05, .06), 'amber2', 0)

def garden_wall_gate_emblem():
    stand('sage', 'cream', 'sky', 'stone')
    # stone wall arc with an arched gate in the middle
    for sx in (-1, 1):
        for row, z in enumerate((1.02, 1.24, 1.46)):
            for i in range(2):
                x = sx*(.38+i*.24+(.06 if row % 2 else 0))
                B((x, -.16, z), (.22, .16, .2), 'stone' if (i+row) % 2 else 'stone2')
        B((sx*.34, -.16, 1.62), (.16, .18, .52), 'stone2')     # gate posts
        S((sx*.34, -.16, 1.94), (.09, .08, .09), 'moss', 0)    # mossy post caps
    for i in range(5):                                         # arch stones
        a = math.pi*(i/4)
        B((.34*math.cos(a), -.16, 1.72+.3*math.sin(a)), (.17, .16, .17),
          'stone' if i % 2 else 'stone2', (0, 0, a-math.pi/2))
    # open wooden gate doors, swung welcomingly outward
    for sx in (-1, 1):
        B((sx*.19, -.28, 1.3), (.26, .05, .62), 'wood', (0, sx*.28, 0))
        B((sx*.19, -.32, 1.5), (.24, .04, .08), 'darkwood', (0, sx*.28, 0))
        B((sx*.19, -.32, 1.12), (.24, .04, .08), 'darkwood', (0, sx*.28, 0))
        S((sx*.07, -.42, 1.3), (.04,)*3, 'brass', 0)           # ring handles
    for x, z in ((-.58, 1.58), (.6, 1.4), (-.44, 1.72), (.5, 1.78)):
        S((x, -.26, z), (.1, .06, .09), 'leaf', 0)             # vines
    S((0, -.2, 2.02), (.06, .04, .06), 'amber2', 0)            # light over the gate
    B((0, -.28, .9), (.4, .1, .06), 'stone2')                  # threshold step

PROPS = [('bell_emblem_stand', bell_emblem_stand, 'Bell emblem stand: golden bell with sound arcs on a teal shield waymarker'),
         ('frog_waymarker_emblem', frog_waymarker_emblem, 'Frog waymarker emblem (chain of whispers 1): smiling frog with lily pad and pond flower'),
         ('turtle_ferry_emblem', turtle_ferry_emblem, 'Turtle ferry emblem (chain of whispers 2): spotted turtle with a ferry lantern over a water line'),
         ('owl_watch_emblem', owl_watch_emblem, 'Owl watch emblem (chain of whispers 3): wide-eyed owl on a branch under an early star'),
         ('rat_post_emblem', rat_post_emblem, 'Rat post emblem (chain of whispers 4): post rat with curled tail holding a sealed letter'),
         ('salamander_spring_emblem', salamander_spring_emblem, 'Salamander spring emblem (chain of whispers 5): spotted salamander by a spring pool with droplets'),
         ('fox_trail_emblem', fox_trail_emblem, 'Fox trail emblem (chain of whispers 6): fox face with tall ears, curled tail and trail paw prints'),
         ('moss_bell_emblem', moss_bell_emblem, 'Moss bell emblem (Quiet Chorus hint): moss-grown bell ringed by small hanging bells, no reveal'),
         ('chalk_hand_emblem', chalk_hand_emblem, 'Chalk hand emblem (Hollow Hand hint): friendly open chalk handprint on dark slate, no reveal'),
         ('ring_of_ears_seal_emblem', ring_of_ears_seal_emblem, 'Ring-of-ears seal emblem (Court of Listeners hint): ring of eight small ears around a warm seal dot, no reveal'),
         ('chorling_perch_emblem', chorling_perch_emblem, 'Chorling perch emblem: open branch perch with leaf canopy, cushion nest and bell charms, never caged'),
         ('garden_wall_gate_emblem', garden_wall_gate_emblem, 'Garden wall gate emblem: mossy stone wall and arch with open wooden gates and a light above')]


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
kit, mat = 'icons', 'IconsVertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_icons.py',
         tri_budget=TRI_BUDGET, props=rows), indent=2) + '\n')
print('DONE', len(all_rows), flush=True)

if sheet_path:
    clear(); sheet_path.parent.mkdir(parents=True, exist_ok=True)
    for i, row in enumerate(all_rows):
        bpy.ops.import_scene.gltf(filepath=str(ROOT / 'art/models' / row['kit'] / (row['id'] + '.glb')))
        for ob in bpy.context.selected_objects:
            if ob.parent is None:
                ob.location = ((i % 4) * 4.8 - 7.2, -(i // 4) * 6.0 + 6.0, 0)
    bpy.ops.mesh.primitive_plane_add(size=70, location=(0, 0, -.01))
    pl = bpy.context.object; pm = bpy.data.materials.new('g'); pm.use_nodes = True
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.16, .26, .14, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.62, .72, .6, 1); sc.world = w
    sun = bpy.data.lights.new('s', 'SUN'); sun.energy = 3.5
    so = bpy.data.objects.new('s', sun); so.rotation_euler = (math.radians(50), 0, math.radians(-30))
    sc.collection.objects.link(so)
    cam = bpy.data.cameras.new('c'); cam.type = 'ORTHO'; cam.ortho_scale = 20.5
    co = bpy.data.objects.new('c', cam); co.location = (0, -26, 15)
    co.rotation_euler = (math.radians(62), 0, 0); sc.collection.objects.link(co); sc.camera = co
    sc.render.engine = 'CYCLES'; sc.cycles.samples = 16; sc.cycles.device = 'CPU'
    sc.render.resolution_x = 1800; sc.render.resolution_y = 1350
    sc.render.filepath = str(sheet_path); bpy.ops.render.render(write_still=True)
    print('SHEET', sheet_path, flush=True)
