"""Plains Outer Watch kit: Chapter V Great Plains set dressing -- Outer
Watch fox posts, the eastern waystation with Sedge's lantern still lit,
Windgrass Reach, ancient bridge segments and horizon other-tree
silhouettes. Fixed wind, open sky for the first time, answering watch
lanterns. The bridge is plain ancient stone with NO explanatory labels,
and no open mystery (Bell maker/crack, energy source, XII, Listener,
wall builder, Chorling origins) is answered visually. Procedural
low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_plains_outerwatch.py -- [--sheet /abs/sheet.png]
Writes art/models/plains_outerwatch/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE
vertex-colour material. Cozy storybook plains palette: windgrass gold
and green, sky teal, fox russet, cream canvas, pale ancient stone,
lantern amber. Blank boards and notes only -- NO numerals, text or
labels. Chorling perch is open, never caged. All streamers, grass and
scarves lean the same way: the fixed plains wind blows toward +X.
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
random.seed(5118)
PAL = dict(stone='c9bda6', stone2='a89a80', stone3='8d8272', slate='6a7d8c',
           brass='b08a4c', gold='f2c14e', cream='fff3d0', canvas='f0dfb8',
           paper='fff8e6', wood='8a6238', darkwood='5c4028', teal='2e7a7a',
           teal2='4aa8a0', sky='7fb8c9', russet='c96a3a', russet2='e08a52',
           amber='ffb84e', amber2='ffe6a8', grass='7aa84c', grass2='a8c95e',
           wheat='e3c46a', wheat2='f2dd96', moss='5c9a4c', moss2='9ad67a',
           distant='5e8a8a', distant2='84aca0', trunk='6e5638', red='b84a3c',
           rope='c8a878', iron='4a4f58', soil='7a6248', flower='f2e2f0')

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

def ring(p, r, t, c, rot=(0, 0, 0), maj=14, mnr=3):
    bpy.ops.mesh.primitive_torus_add(location=p, rotation=rot, major_radius=r, minor_radius=t,
                                     major_segments=maj, minor_segments=mnr)
    return paint(bpy.context.object, c)

# ---------------- shared plains helpers ----------------
def ground(w=2.4, d=1.7, c='grass'):
    # low windgrass ground pad every prop sits on (pivot stays at z=0)
    for z, r, cc in ((.05, w/2, c), (.11, w/2-.3, 'grass2')):
        o = C((0, 0, z), r, r-.12, .1 if z < .1 else .05, cc, 10)
        o.scale = (1, d/w, 1)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

def grass_tuft(x, y, n=5, h=.55, seed=0):
    # blades all bend toward +X: the fixed plains wind
    for i in range(n):
        a = (i + seed) * 2.4
        bx, by = x + .09*math.cos(a), y + .09*math.sin(a)
        hh = h * (0.75 + ((i*7+seed) % 4) * .14)
        L((bx, by, .08), (bx + hh*.45, by + .03*math.sin(a), .08 + hh),
          .028, .008, 'wheat' if (i+seed) % 3 == 0 else 'grass2', 4)
        if (i+seed) % 3 == 0:
            S((bx + hh*.48, by + .03*math.sin(a), .1 + hh), (.045, .04, .09), 'wheat2', 0)

def lantern(x, y, z, s=1.0):
    C((x, y, z+.3*s), .2*s, .09*s, .17*s, 'iron', 8)
    S((x, y, z+.3*s), (.06*s,)*3, 'brass', 0)
    S((x, y, z), (.17*s, .15*s, .2*s), 'amber', 1)
    S((x, y, z), (.1*s, .09*s, .13*s), 'amber2', 0)
    C((x, y, z-.27*s), .15*s, .11*s, .1*s, 'iron', 8)
    for sx in (-1, 1):
        L((x+sx*.16*s, y, z-.24*s), (x+sx*.16*s, y, z+.24*s), .018*s, .018*s, 'brass', 4)
        L((x, y+sx*.14*s, z-.24*s), (x, y+sx*.14*s, z+.24*s), .018*s, .018*s, 'brass', 4)

def streamer(x, y, z, length=.8, c='russet', droop=.1):
    # ribbon flying toward +X in the fixed wind, three waving segments
    pts = [(x, y, z)]
    for i in range(1, 4):
        pts.append((x + length*i/3, y + .05*math.sin(i*2.1), z - droop*i/3 + .05*math.sin(i*1.7)))
    for i in range(3):
        a, b = pts[i], pts[i+1]
        mid = ((a[0]+b[0])/2, (a[1]+b[1])/2, (a[2]+b[2])/2)
        ang = math.atan2(b[2]-a[2], b[0]-a[0])
        B(mid, (length/3+.03, .025, .13 - i*.025), c if i % 2 == 0 else 'cream', (0, -ang, 0))

def stones(x, y, n=4, seed=0, r=.16):
    for i in range(n):
        a = (i+seed) * 1.9
        S((x + r*1.5*math.cos(a), y + r*1.3*math.sin(a), .1),
          (r*(0.8+((i+seed) % 3)*.2), r*.8, r*.62), 'stone2' if i % 2 else 'stone', 0)

def bench(x=0, y=0, w=2.0, z0=0.0):
    B((x, y, .48+z0), (w, .5, .1), 'wood')
    for sx in (-1, 1):
        B((x+sx*(w/2-.15), y-.15, .24+z0), (.12, .12, .48), 'darkwood')
        B((x+sx*(w/2-.15), y+.17, .24+z0), (.12, .12, .48), 'darkwood')
        B((x+sx*(w/2-.15), y+.23, .82+z0), (.11, .1, .8), 'darkwood')
    B((x, y+.23, 1.12+z0), (w, .09, .2), 'wood')
    B((x, y+.23, .8+z0), (w-.1, .07, .13), 'darkwood')

def pack(x, y, z, c='teal', rotz=0.0):
    B((x, y, z+.24), (.42, .3, .48), c, (0, 0, rotz))
    B((x, y-.16, z+.3), (.34, .05, .3), 'canvas', (0, 0, rotz))
    B((x, y, z+.5), (.36, .26, .09), 'russet', (0, 0, rotz))
    ring((x, y+.17, z+.34), .11, .025, 'rope', rot=(math.pi/2, 0, rotz), maj=8, mnr=3)

def mug(x, y, z, c):
    C((x, y, z+.09), .085, .07, .18, c, 9)
    C((x, y, z+.185), .07, .07, .015, 'cream', 9)
    ring((x+.1, y, z+.09), .055, .016, c, rot=(0, math.pi/2, 0), maj=8, mnr=3)

# ---------------- Plains Outer Watch kit ----------------
def outer_watch_post_arch():
    ground(3.2, 2.0)
    # twin fox-watch posts carrying an arched lookout beam over the road
    for sx in (-1, 1):
        L((sx*1.15, .15, .05), (sx*1.05, .15, 2.5), .11, .085, 'darkwood', 7)
        C((sx*1.18, .15, .16), .34, .26, .3, 'stone2', 8)
        L((sx*1.12, .15, .5), (sx*.62, .15, 1.35), .05, .042, 'wood', 5)   # brace
        ring((sx*1.08, .15, 1.55), .13, .03, 'rope', maj=9, mnr=3)
        S((sx*1.05, .15, 2.56), (.1,)*3, 'brass', 0)
    for i in range(7):  # arched beam, segment boxes along a shallow arc
        t = i/6; x = -1.05 + t*2.1; z = 2.52 + .42*math.sin(t*math.pi)
        ang = math.atan2(.42*math.pi*math.cos(t*math.pi)/2.1, 1)
        B((x, .15, z), (.38, .2, .17), 'wood' if i % 2 == 0 else 'darkwood', (0, -ang, 0))
    B((0, .15, 2.86), (.62, .5, .09), 'wood')                 # lookout platform
    for sx in (-1, 1):
        B((sx*.28, -.08, 3.05), (.06, .06, .34), 'darkwood')
    B((0, -.08, 3.2), (.62, .06, .07), 'wood')                # platform rail, camera side
    lantern(0, -.28, 2.42, 1.05)                              # answering watch lantern
    L((0, -.05, 2.78), (0, -.28, 2.72), .02, .02, 'iron', 4)
    C((0, .02, 2.28), .17, .17, .04, 'russet', 10, (math.pi/2, 0, 0))  # blank fox-watch disc
    streamer(-1.02, .02, 2.34, .95, 'russet')
    streamer(1.02, .02, 2.34, .8, 'teal')
    streamer(-.3, -.1, 3.16, .6, 'amber')
    # ladder up the left post
    for i in range(5):
        B((-1.32, -.18, .55+i*.42), (.4, .07, .06), 'wood')
    for sx in (-1, 1):
        L((-1.32+sx*.2, -.18, .25), (-1.32+sx*.2, -.18, 2.35), .035, .032, 'darkwood', 5)
    grass_tuft(-1.35, -.55, 5, .6, 1); grass_tuft(1.3, -.6, 5, .55, 3)
    grass_tuft(.55, .62, 4, .5, 5); stones(1.25, .55, 3, 2, .13)

def answering_lantern_pair_posts():
    ground(2.9, 1.8)
    # two watch posts of different heights; lanterns lit to answer each other
    for x, h, c in ((-.95, 2.25, 'russet'), (.95, 1.8, 'teal')):
        L((x, 0, .05), (x, 0, h), .085, .065, 'darkwood', 7)
        C((x, 0, .14), .3, .23, .26, 'stone2', 8)
        B((x, 0, h+.06), (.52, .34, .08), 'wood')
        B((x-.2, 0, h+.2), (.4, .42, .06), c, (0, math.radians(-24), 0))
        B((x+.2, 0, h+.2), (.4, .42, .06), c, (0, math.radians(24), 0))
        lantern(x, -.3, h-.42, 1.0)
        L((x, -.05, h-.02), (x, -.3, h-.12), .018, .018, 'iron', 4)
        ring((x, 0, h-.75), .105, .026, 'rope', maj=9, mnr=3)
        streamer(x+.06, -.05, h-.78, .62, c)
    # sagging rope strung between the posts, blank pennants in the wind
    pts = [(-.95+1.9*i/6, 0, 2.05 - .38*math.sin(i/6*math.pi) - .22*i/6) for i in range(7)]
    for i in range(6):
        L(pts[i], pts[i+1], .016, .016, 'rope', 4)
    for i in range(1, 6):
        x, y, z = pts[i]
        B((x+.09, y, z-.14), (.2, .025, .24), ['russet', 'amber', 'teal', 'cream', 'russet2'][i-1], (0, math.radians(-18), 0))
    grass_tuft(-.35, -.55, 5, .6, 2); grass_tuft(.4, .5, 5, .55, 4)
    stones(0, -.62, 3, 1, .12)

def sedges_lantern_shrine():
    # eastern waystation: Sedge's lantern still lit, blank note board beside it
    ground(2.7, 1.9)
    B((-.35, .28, .16), (1.15, .8, .24), 'stone')
    B((-.35, .28, .32), (.95, .64, .1), 'stone2')
    for sx in (-1, 1):
        L((-.35+sx*.48, .28, .3), (-.35+sx*.48, .28, 1.78), .065, .055, 'darkwood', 6)
    B((-.35, .52, 1.05), (1.05, .09, 1.45), 'canvas')         # shrine back panel
    B((-.35, .46, 1.05), (.82, .04, 1.18), 'teal')            # painted inner panel, blank
    B((-.62, .2, 1.95), (.85, .95, .07), 'russet', (0, math.radians(-26), 0))
    B((-.08, .2, 1.95), (.85, .95, .07), 'russet2', (0, math.radians(26), 0))
    L((-.35, -.22, 2.14), (-.35, .62, 2.14), .04, .04, 'darkwood', 6)
    B((-.35, .3, .72), (.78, .5, .1), 'wood')                 # shrine shelf
    lantern(-.35, .05, 1.28, 1.35)                            # Sedge's lantern, still lit
    L((-.35, .1, 1.86), (-.35, .05, 1.7), .018, .018, 'iron', 4)
    for dx, c in ((-.68, 'amber'), (-.02, 'teal2')):
        C((dx, .18, .86), .07, .058, .17, c, 8)               # oil flasks kept ready
        S((dx, .18, .98), (.04,)*3, 'brass', 0)
    mug(-.62, -.18, .38, 'russet')
    # blank note board: pinned blank notes only, nothing written
    for sx in (-1, 1):
        L((.82+sx*.34, .3, .05), (.82+sx*.34, .3, 1.62), .05, .042, 'darkwood', 6)
    B((.82, .3, 1.08), (.92, .07, 1.0), 'wood')
    B((.82, .25, 1.08), (.78, .03, .86), 'canvas')
    B((.82, .3, 1.66), (1.05, .3, .07), 'teal', (math.radians(14), 0, 0))
    for i, (dx, dz) in enumerate(((-.24, .26), (.05, .3), (.28, .18), (-.18, -.05), (.16, -.1), (-.02, -.32))):
        B((.82+dx, .22, 1.08+dz), (.2, .02, .26), 'paper' if i % 2 == 0 else 'cream',
          (0, 0, .1 if i % 2 else -.08))
        S((.82+dx, .2, 1.08+dz+.12), (.025,)*3, 'brass', 0)
    streamer(.48, .18, 1.6, .55, 'amber')
    grass_tuft(-1.05, -.55, 5, .6, 6); grass_tuft(.95, -.5, 4, .5, 1)
    stones(-.35, -.62, 3, 4, .12)

def waystation_bench_shelter():
    ground(3.1, 2.0)
    bench(-.15, .28, w=2.3, z0=.1)
    B((-.15, .22, .66), (1.5, .42, .07), 'russet')            # cushion blanket
    B((-.15, .22, .71), (1.34, .34, .04), 'amber')
    for sx in (-1, 1):                                        # shelter posts + windbreak back
        L((sx*1.32, .55, .05), (sx*1.32, .55, 2.35), .075, .06, 'darkwood', 7)
        L((sx*1.32, -.55, .05), (sx*1.32, -.55, 2.05), .065, .055, 'darkwood', 6)
        C((sx*1.32, .55, .13), .26, .2, .24, 'stone2', 8)
        L((sx*1.32, -.55, 1.95), (sx*1.32, .55, 2.28), .04, .036, 'wood', 5)
    B((0, .62, 1.25), (2.6, .07, 1.7), 'canvas')              # canvas windbreak
    B((0, .57, 1.25), (2.3, .03, 1.35), 'teal')
    for i in range(3):                                        # roof planks sloping to camera
        B((0, .52-i*.52, 2.5-i*.19), (2.95, .56, .06), 'wood' if i % 2 == 0 else 'darkwood',
          (math.radians(20), 0, 0))
    lantern(1.05, -.55, 1.62, .95)
    L((1.32, -.55, 1.98), (1.05, -.55, 1.94), .018, .018, 'iron', 4)
    pack(-1.0, -.5, .1, 'teal', .2); pack(.55, -.62, .1, 'russet', -.15)
    mug(.72, .18, .74, 'teal')
    B((-.75, .12, .72), (.5, .36, .05), 'paper', (0, 0, .12)) # blank map sheet left on bench
    streamer(-1.32, -.5, 1.98, .7, 'teal')
    grass_tuft(1.35, .75, 4, .5, 3); grass_tuft(-1.4, -.75, 5, .55, 7)

def windgrass_reach_tuft_cluster():
    ground(3.0, 2.1)
    # dense Windgrass Reach tufts, every blade bent the same way (+X)
    spots = [(-1.05, -.45), (-.7, .25), (-.35, -.6), (-.1, .45), (.2, -.25),
             (.5, .55), (.75, -.55), (1.0, .2), (-.95, .6), (.35, .05)]
    for i, (x, y) in enumerate(spots):
        grass_tuft(x, y, 5 if i % 2 == 0 else 4, .78 if i % 3 == 0 else .6, i)
    for i, (x, y) in enumerate(((-.55, -.15), (.15, -.7), (.65, .15), (-.2, .75))):
        S((x, y, .22), (.09, .08, .07), 'flower', 0)          # pale plains flowers
        L((x, y, .1), (x+.1, y, .2), .016, .01, 'moss', 4)
    stones(-1.15, .05, 3, 5, .14); stones(.95, -.35, 3, 2, .12)
    # a fallen waymarker stone half-hidden in the grass, blank
    B((.05, -.45, .2), (.55, .34, .16), 'stone', (math.radians(8), math.radians(-6), .3))
    B((.05, -.6, .3), (.34, .03, .1), 'moss2', (0, 0, .3))

def windgrass_streamer_pole():
    ground(2.3, 1.7)
    L((-.35, 0, .05), (-.35, 0, 3.0), .07, .05, 'darkwood', 7)
    C((-.35, 0, .16), .38, .29, .3, 'stone2', 9)
    for z in (.85, 1.55, 2.25):
        ring((-.35, 0, z), .095, .026, 'rope', maj=9, mnr=3)
    S((-.35, 0, 3.08), (.09,)*3, 'brass', 0)
    lantern(-.62, -.25, 2.52, .9)
    L((-.35, 0, 2.86), (-.62, -.25, 2.84), .02, .02, 'darkwood', 4)
    # stacked streamers reading the fixed wind, longest at the top
    streamer(-.3, 0, 2.92, 1.35, 'russet', .16)
    streamer(-.3, 0, 2.45, 1.1, 'amber', .13)
    streamer(-.3, 0, 1.98, .9, 'teal', .1)
    streamer(-.3, 0, 1.52, .7, 'cream', .08)
    streamer(-.3, 0, 1.08, .52, 'russet2', .06)
    # small blank pennant board + grass showing the same wind at ground level
    B((-.35, -.12, .68), (.4, .04, .3), 'wood')
    B((-.35, -.15, .68), (.3, .02, .2), 'canvas')
    grass_tuft(.55, -.55, 6, .65, 2); grass_tuft(.75, .45, 5, .6, 5)
    grass_tuft(-.85, .5, 4, .5, 8); stones(-.35, -.62, 3, 3, .12)

def ancient_bridge_segment_arch():
    ground(3.4, 2.2, 'grass')
    # plain ancient stone bridge segment: arched undercroft, slab deck,
    # low parapets. No markings, labels or explanation of any kind.
    for sx in (-1, 1):                                        # abutments
        B((sx*1.35, 0, .45), (.7, 1.5, .9), 'stone2')
        B((sx*1.35, 0, .95), (.8, 1.6, .14), 'stone')
    for i in range(9):                                        # arch ring segments
        t = i/8; ang = math.radians(180 - t*180)
        x = 1.05*math.cos(ang); z = .35 + .78*math.sin(ang)
        B((x, -.62, z), (.34, .24, .3), 'stone' if i % 2 == 0 else 'stone2', (0, ang-math.pi/2, 0))
        B((x, .62, z), (.34, .24, .3), 'stone2' if i % 2 == 0 else 'stone', (0, ang-math.pi/2, 0))
    B((0, 0, .32), (1.5, 1.0, .1), 'slate')                   # shadowed water slab under arch
    C((0, 0, .38), .55, .55, .03, 'sky', 10)
    for i in range(6):                                        # deck slabs, gently crowned
        x = -1.38 + i*.55; z = 1.14 + .14*(1 - (x/1.6)**2)
        B((x, 0, z), (.52, 1.55, .16), 'stone' if i % 2 == 0 else 'stone2',
          (0, math.radians(-7*(x/1.6)), 0))
    for sy in (-1, 1):                                        # parapets + coping
        for i in range(5):
            x = -1.2 + i*.6; z = 1.42 + .13*(1 - (x/1.6)**2)
            B((x, sy*.68, z), (.56, .16, .26), 'stone2')
            B((x, sy*.68, z+.17), (.6, .22, .09), 'stone')
    for x, y in ((-1.2, -.68), (1.2, -.68), (-1.2, .68), (1.2, .68)):
        B((x, y, 1.78), (.3, .3, .42), 'stone')               # plain corner blocks
        S((x, y, 2.04), (.13, .13, .1), 'stone2', 0)
    for x, y, z in ((-.9, -.78, .8), (.55, -.78, 1.0), (1.45, -.5, .6), (-.3, .78, .9)):
        S((x, y, z), (.2, .07, .13), 'moss2', 0)              # moss, nothing carved
    lantern(0, -.85, 1.62, .85)                               # travellers' lantern on parapet
    grass_tuft(-1.55, -.8, 4, .5, 4); grass_tuft(1.55, .8, 4, .5, 6)

def ancient_bridge_rail_pylon():
    ground(2.6, 1.8)
    # tall plain ancient pylon where bridge rail meets the road; unmarked
    B((0, 0, .18), (1.15, 1.0, .3), 'stone2')
    B((0, 0, .4), (.92, .8, .16), 'stone')
    C((0, 0, 1.35), .42, .34, 1.8, 'stone', 8)
    ring((0, 0, .78), .42, .05, 'stone2', maj=10, mnr=3)
    ring((0, 0, 1.95), .37, .045, 'stone2', maj=10, mnr=3)
    C((0, 0, 2.42), .5, .3, .34, 'stone2', 8)                 # plain cap
    S((0, 0, 2.68), (.16, .16, .14), 'stone', 0)
    # lantern niche facing the road (camera side), lantern lit inside
    B((0, -.36, 1.55), (.44, .16, .66), 'stone3')
    lantern(0, -.48, 1.52, .8)
    B((0, -.42, 1.94), (.56, .2, .1), 'stone2')
    for sx in (-1, 1):                                        # rail stubs running off both ways
        B((sx*.85, .18, 1.28), (.85, .18, .22), 'stone')
        B((sx*.85, .18, 1.0), (.85, .14, .16), 'stone2')
        B((sx*1.24, .18, .95), (.2, .24, .95), 'stone2')
        S((sx*1.24, .18, 1.5), (.11, .11, .09), 'stone', 0)
    for x, y, z in ((-.3, -.3, .95), (.34, .28, 1.7), (-.2, .36, 2.15)):
        S((x, y, z), (.17, .08, .12), 'moss2', 0)
    streamer(.1, -.1, 2.3, .6, 'amber')
    grass_tuft(-.95, -.6, 5, .55, 1); grass_tuft(.95, -.55, 4, .5, 9)
    stones(.7, .6, 3, 6, .12)

def horizon_other_tree_silhouette():
    ground(3.0, 2.0)
    # a lone other-tree on the horizon: muted distant colours, wide canopy,
    # branches reaching downwind. Silhouette dressing, still a real prop.
    L((0, .2, .05), (.12, .2, 1.5), .17, .12, 'trunk', 7)
    L((.12, .2, 1.4), (.85, .25, 2.25), .09, .05, 'trunk', 6)
    L((.12, .2, 1.45), (-.62, .15, 2.3), .085, .045, 'trunk', 6)
    L((.12, .2, 1.5), (.3, .05, 2.6), .08, .04, 'trunk', 6)
    L((.6, .22, 1.95), (1.25, .3, 2.45), .05, .028, 'trunk', 5)
    L((-.35, .17, 2.0), (-.95, .1, 2.55), .045, .026, 'trunk', 5)
    for i in range(4):                                        # surface roots
        a = i*1.7 + .4
        L((0, .2, .22), (.55*math.cos(a), .2+.5*math.sin(a), .04), .06, .03, 'trunk', 5)
    canopy = [(.15, .2, 2.95, .95, 'distant'), (.95, .28, 2.62, .68, 'distant2'),
              (-.72, .12, 2.72, .66, 'distant'), (.45, -.05, 3.3, .6, 'distant2'),
              (-.25, .42, 3.32, .58, 'distant'), (1.32, .32, 2.4, .44, 'distant'),
              (-1.05, .08, 2.5, .42, 'distant2')]
    for x, y, z, r, c in canopy:
        S((x, y, z), (r, r*.72, r*.8), c, 1)
    for i, (x, y, z) in enumerate(((.8, -.25, 2.35), (-.55, -.3, 2.45), (.2, -.42, 2.8))):
        S((x, y, z), (.3, .18, .24), 'moss2', 0)              # nearer lit leaf clusters
    lantern(.62, -.32, 1.72, .8)                              # way lantern hung for travellers
    L((.62, -.1, 2.05), (.62, -.32, 2.0), .016, .016, 'rope', 4)
    grass_tuft(-1.1, -.6, 5, .6, 3); grass_tuft(1.15, -.55, 5, .55, 7)
    grass_tuft(.3, .75, 4, .5, 2); stones(-.75, .55, 3, 8, .13)

def fox_scout_waymarker():
    ground(2.5, 1.8)
    # fox scout cairn + blank direction boards; russet scarf in the wind
    for i, (r, z) in enumerate(((.52, .2), (.42, .48), (.32, .72))):
        C((-.45, .25, z), r, r-.09, .3, 'stone' if i % 2 == 0 else 'stone2', 8)
    S((-.45, .25, .95), (.17, .15, .14), 'stone', 0)
    S((-.62, .02, .62), (.14, .06, .1), 'moss2', 0)
    L((.42, .1, .05), (.42, .1, 2.15), .07, .055, 'darkwood', 7)
    C((.42, .1, .14), .3, .23, .26, 'stone2', 8)
    S((.42, .1, 2.24), (.09,)*3, 'brass', 0)
    # blank arrow boards (no writing): one each way along the road
    B((.78, .1, 1.92), (.78, .06, .24), 'wood')
    C((1.26, .1, 1.92), .17, .01, .26, 'wood', 4, (0, math.radians(-90), 0))
    B((.1, .1, 1.58), (.7, .06, .22), 'darkwood')
    C((-.34, .1, 1.58), .15, .01, .24, 'darkwood', 4, (0, math.radians(90), 0))
    B((.72, .06, 1.92), (.5, .02, .13), 'canvas')             # blank painted faces
    B((.16, .06, 1.58), (.44, .02, .12), 'canvas')
    ring((.42, .1, 2.08), .1, .028, 'russet', maj=9, mnr=3)   # scout scarf knot
    streamer(.48, .02, 2.06, .78, 'russet', .12)
    lantern(.42, -.28, 1.18, .9)
    L((.42, .02, 1.42), (.42, -.28, 1.4), .018, .018, 'iron', 4)
    for i in range(4):                                        # flat paw-step stones, plain
        C((-.75+i*.42, -.62+ (i % 2)*.16, .13), .13, .11, .07, 'stone2', 7)
    grass_tuft(-1.0, -.5, 5, .55, 5); grass_tuft(1.0, .55, 4, .5, 1)
    pack(.95, -.55, .08, 'teal', -.2)

def traveller_rest_fire_ring():
    ground(3.0, 2.1)
    C((0, 0, .12), .72, .64, .1, 'soil', 10)                  # ash bed
    for i in range(8):                                        # ring of stones
        a = i*math.tau/8
        S((.78*math.cos(a), .78*math.sin(a), .2), (.17, .15, .14),
          'stone' if i % 2 == 0 else 'stone2', 0)
    for i in range(4):                                        # crossed logs
        a = i*math.tau/4 + .4
        L((.42*math.cos(a), .42*math.sin(a), .2), (-.1*math.cos(a), -.1*math.sin(a), .38),
          .055, .045, 'darkwood', 5)
    C((0, 0, .58), .32, .05, .78, 'russet2', 7)                  # cozy flame, leaning downwind
    C((.12, 0, .7), .2, .03, .68, 'amber', 7, (0, math.radians(-14), 0))
    C((-.12, .08, .44), .15, .03, .4, 'amber2', 7, (0, math.radians(10), 0))
    for i in range(3):                                        # kettle tripod
        a = i*math.tau/3 + .7
        L((.55*math.cos(a), .55*math.sin(a), .12), (0, 0, 1.42), .028, .022, 'iron', 5)
    L((0, 0, 1.42), (0, 0, 1.2), .014, .014, 'iron', 4)
    S((0, 0, 1.04), (.19, .17, .16), 'iron', 0)                # kettle
    C((.18, -.05, 1.08), .045, .02, .22, 'iron', 6, (0, math.radians(-55), 0))
    ring((0, 0, 1.2), .13, .02, 'iron', rot=(0, math.pi/2, 0), maj=9, mnr=3)
    for x, y, rz in ((-1.05, -.35, .5), (1.05, -.3, -.45), (0, .95, 0)):  # log seats
        L((x-.5*math.cos(rz), y-.5*math.sin(rz), .28), (x+.5*math.cos(rz), y+.5*math.sin(rz), .28),
          .17, .17, 'wood', 7)
        C((x-.52*math.cos(rz), y-.52*math.sin(rz), .28), .14, .14, .04, 'canvas', 8,
          (0, math.pi/2, -rz))
    mug(-.95, -.55, .46, 'russet'); mug(1.0, -.5, .46, 'teal')
    pack(-1.25, .45, .08, 'russet', .3); pack(1.25, .5, .08, 'teal', -.25)
    lantern(1.3, -.75, .62, .85)
    L((1.3, -.75, .05), (1.3, -.75, .36), .036, .032, 'darkwood', 6)
    grass_tuft(-1.3, -.8, 4, .5, 6); grass_tuft(.6, .85, 4, .45, 3)

def chorling_perch_windgrass_arch():
    ground(2.8, 1.9)
    # OPEN Chorling perch under a bent windgrass arch -- never caged, no bars.
    for i, (x, lean) in enumerate(((-.95, .5), (-.72, .72), (.95, -.45), (.72, -.68))):
        # tall grass stems curving over to form the arch
        L((x, .3, .08), (x+lean*.55, .3, 1.45), .04, .028, 'grass', 5)
        L((x+lean*.55, .3, 1.45), (lean*.35, .3, 2.25), .028, .016, 'grass2', 5)
        S((lean*.35+.08, .3, 2.3), (.05, .045, .11), 'wheat2', 0)
    L((-.85, .3, 1.0), (.85, .3, 1.12), .03, .026, 'wood', 5)  # cross stem
    # open perch branch on a post, swing, nest cushion
    L((-.55, -.25, .05), (-.55, -.25, 1.25), .055, .045, 'darkwood', 7)
    C((-.55, -.25, .08), .24, .18, .15, 'stone2', 9)
    L((-.95, -.25, 1.3), (.65, -.25, 1.46), .055, .04, 'wood', 6)
    L((-.7, -.25, 1.36), (-.92, -.45, 1.6), .028, .018, 'wood', 5)
    for x, y, z, c in ((-.94, -.48, 1.66, 'moss2'), (-.2, -.42, 1.52, 'moss'), (.48, -.42, 1.56, 'moss2')):
        S((x, y, z), (.13, .1, .12), c, 0)
    for sx in (-1, 1):                                        # open swing perch
        L((.28+sx*.22, -.25, 1.42), (.28+sx*.22, -.25, .92), .014, .014, 'rope', 4)
    L((.02, -.25, .9), (.54, -.25, .9), .035, .03, 'wood', 6)
    S((.28, -.25, .99), (.2, .15, .09), 'amber', 0)
    C((.68, -.6, .18), .24, .14, .16, 'teal', 10)             # berry dish
    for i in range(5):
        a = i*1.4
        S((.68+.1*math.cos(a), -.6+.1*math.sin(a), .3), (.055,)*3, 'russet2', 0)
    C((-.15, -.68, .16), .2, .12, .14, 'slate', 10)           # water dish
    C((-.15, -.68, .24), .16, .16, .02, 'sky', 10)
    lantern(.95, -.3, .78, .85)
    L((.95, -.3, .05), (.95, -.3, .5), .038, .033, 'darkwood', 6)
    streamer(-.5, .22, 2.05, .65, 'amber', .1)
    grass_tuft(-1.1, -.6, 5, .6, 4); grass_tuft(1.05, .55, 5, .55, 8)

PROPS = [('outer_watch_post_arch', outer_watch_post_arch, 'Outer Watch fox post arch over the road: twin posts, arched lookout beam and platform, answering lantern, blank fox-watch disc, wind streamers, ladder'),
         ('answering_lantern_pair_posts', answering_lantern_pair_posts, 'Pair of watch lantern posts of different heights lit to answer each other, sagging rope with blank pennants in the fixed wind'),
         ('sedges_lantern_shrine', sedges_lantern_shrine, "Eastern waystation shrine with Sedge's lantern still lit, oil flasks kept ready and a blank note board (pinned blank notes, nothing written)"),
         ('waystation_bench_shelter', waystation_bench_shelter, 'Waystation bench shelter: canvas windbreak, plank roof, cushion blanket, traveller packs, blank map sheet and lantern'),
         ('windgrass_reach_tuft_cluster', windgrass_reach_tuft_cluster, 'Windgrass Reach tuft cluster: dense grass and wheat heads all bent the same way by the fixed wind, pale flowers, half-hidden blank waystone'),
         ('windgrass_streamer_pole', windgrass_streamer_pole, 'Tall wind streamer pole with stacked ribbons reading the fixed plains wind, lantern and blank pennant board'),
         ('ancient_bridge_segment_arch', ancient_bridge_segment_arch, 'Plain ancient stone bridge segment: arched undercroft over water, crowned slab deck, low parapets, moss and a travellers lantern (no markings or labels)'),
         ('ancient_bridge_rail_pylon', ancient_bridge_rail_pylon, 'Plain ancient bridge rail pylon with unmarked cap, lit lantern niche facing the road and rail stubs running off both ways'),
         ('horizon_other_tree_silhouette', horizon_other_tree_silhouette, 'Lone horizon other-tree silhouette in muted distant colours, wide downwind canopy and a way lantern hung for travellers'),
         ('fox_scout_waymarker', fox_scout_waymarker, 'Fox scout waymarker: stone cairn, blank arrow boards both ways along the road, russet scarf streaming in the wind, lantern and packs'),
         ('traveller_rest_fire_ring', traveller_rest_fire_ring, 'Traveller rest fire ring: stone circle, cozy flame leaning downwind, kettle tripod, log seats, mugs, packs and lantern'),
         ('chorling_perch_windgrass_arch', chorling_perch_windgrass_arch, 'Open Chorling perch (branch, swing, berry and water dishes) under a bent windgrass arch, never caged')]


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
kit, mat = 'plains_outerwatch', 'PlainsOuterwatchVertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_plains_outerwatch.py',
         tri_budget=TRI_BUDGET, props=rows), indent=2) + '\n')
print('DONE', len(all_rows), flush=True)

if sheet_path:
    clear(); sheet_path.parent.mkdir(parents=True, exist_ok=True)
    order = list(range(12)); order[4], order[8] = order[8], order[4]
    for i, row in enumerate(all_rows[j] for j in order):
        bpy.ops.import_scene.gltf(filepath=str(ROOT / 'art/models' / row['kit'] / (row['id'] + '.glb')))
        for ob in bpy.context.selected_objects:
            if ob.parent is None:
                ob.location = ((i % 4) * 5.6 - 8.4, -(i // 4) * 7.2 + 7.2, 0)
    bpy.ops.mesh.primitive_plane_add(size=80, location=(0, 0, -.01))
    pl = bpy.context.object; pm = bpy.data.materials.new('g'); pm.use_nodes = True
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.55, .58, .42, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.72, .8, .84, 1); sc.world = w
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
