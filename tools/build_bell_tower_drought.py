"""Bell Tower Drought kit: Chapter I climax set dressing -- the Parched
Warden's bell tower arena, drought giving way to first rain. Cracked
earth and dry ochre on one side, rain teal, puddles and returning moss
on the other; every scene ends on a light (lanterns stay lit). The bell
frame is shown weathered and empty-slung only -- NO cause of any crack,
no Bell maker, energy source, XII, Listener, wall builder or Chorling
origin is answered visually. Blank boards only, no numerals/text/labels.
Chorling perch is open, never caged. Cozy storybook, never grim.
Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_bell_tower_drought.py -- [--sheet /abs/sheet.png]
Writes art/models/bell_tower_drought/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE
vertex-colour material. Palette: dry ochre, cracked earth, slate,
brass, rain teal, moss returning.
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
random.seed(12018)
PAL = dict(ochre='d9a85c', ochre2='e8c078', earth='a8763e', earth2='8a5c30',
           crack='5c3d20', slate='5e707c', slate2='7d929e', stone='c2b096',
           stone2='a08c70', brass='b08a4c', brass2='d9b06a', cream='fff3d0',
           canvas='f0dfb8', wood='8a6238', darkwood='5c4028', teal='2e7a7a',
           teal2='4aa8a0', rain='6fc3cf', rain2='a8e2ea', moss='5c9a4c',
           moss2='9ad67a', amber='ffb84e', amber2='ffe6a8', rope='c8a878',
           iron='4a4f58', silver='cfd8dc', silver2='eef4f4', straw='e3c46a')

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

# ---------------- shared drought helpers ----------------
def ground(w=2.6, d=1.9, wet=False):
    # cracked-earth pad (pivot z=0); wet variant darkens toward rain
    for z, r, cc in ((.05, w/2, 'earth2' if wet else 'earth'), (.11, w/2-.3, 'earth' if wet else 'ochre')):
        o = C((0, 0, z), r, r-.12, .1 if z < .1 else .05, cc, 10)
        o.scale = (1, d/w, 1)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    # crack lines radiating on the pad
    for i in range(4):
        a = i*1.6 + .4
        x, y = .45*math.cos(a), .32*math.sin(a)
        B((x, y, .145), (.55, .045, .02), 'crack', (0, 0, a))
        B((x+.28*math.cos(a+.7), y+.2*math.sin(a+.7), .145), (.3, .035, .02), 'crack', (0, 0, a+.7))

def sprout(x, y, h=.3):
    # first green returning after rain
    L((x, y, .12), (x+.04, y, .12+h), .02, .01, 'moss', 4)
    S((x-.06, y, .16+h), (.09, .05, .04), 'moss2', 0)
    S((x+.1, y+.03, .2+h), (.08, .05, .04), 'moss', 0)

def puddle(x, y, r=.4):
    o = C((x, y, .15), r, r*.92, .035, 'rain', 10)
    o.scale = (1, .72, 1); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    o = C((x-.08, y-.05, .175), r*.55, r*.5, .02, 'rain2', 9)
    o.scale = (1, .7, 1); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    ring((x+.1, y+.06, .19), r*.32, .014, 'rain2', maj=10, mnr=3)  # rain ripple

def droplet(x, y, z, s=1.0):
    S((x, y, z), (.05*s, .045*s, .075*s), 'rain', 0)
    C((x, y, z+.1*s), .035*s, .005, .1*s, 'rain2', 6)

def lantern(x, y, z, s=1.0):
    C((x, y, z+.3*s), .2*s, .09*s, .17*s, 'iron', 8)
    S((x, y, z+.3*s), (.06*s,)*3, 'brass', 0)
    S((x, y, z), (.17*s, .15*s, .2*s), 'amber', 1)
    S((x, y, z), (.1*s, .09*s, .13*s), 'amber2', 0)
    C((x, y, z-.27*s), .15*s, .11*s, .1*s, 'iron', 8)
    for sx in (-1, 1):
        L((x+sx*.16*s, y, z-.24*s), (x+sx*.16*s, y, z+.24*s), .018*s, .018*s, 'brass', 4)
        L((x, y+sx*.14*s, z-.24*s), (x, y+sx*.14*s, z+.24*s), .018*s, .018*s, 'brass', 4)

def stones(x, y, n=4, seed=0, r=.15):
    for i in range(n):
        a = (i+seed) * 1.9
        S((x + r*1.5*math.cos(a), y + r*1.3*math.sin(a), .16),
          (r*(0.8+((i+seed) % 3)*.2), r*.8, r*.6), 'stone2' if i % 2 else 'stone', 0)

def barrel(x, y, z0=.12, water=False):
    C((x, y, z0+.42), .34, .3, .84, 'wood', 9)
    C((x, y, z0+.42), .365, .365, .2, 'darkwood', 9)
    for z in (z0+.14, z0+.7):
        ring((x, y, z), .345, .028, 'iron', maj=9, mnr=3)
    if water:
        C((x, y, z0+.83), .28, .28, .03, 'rain', 10)
    else:
        C((x, y, z0+.85), .29, .29, .04, 'darkwood', 10)

def bucket(x, y, z0=.12, water=False):
    C((x, y, z0+.2), .17, .22, .4, 'slate', 9)
    ring((x, y, z0+.4), .22, .02, 'iron', maj=10, mnr=3)
    if water:
        C((x, y, z0+.39), .19, .19, .025, 'rain', 9)
    for i in range(4):  # rope handle arc
        a0, a1 = i*math.pi/4, (i+1)*math.pi/4
        L((x+.22*math.cos(a0), y, z0+.4+.26*math.sin(a0)),
          (x+.22*math.cos(a1), y, z0+.4+.26*math.sin(a1)), .016, .016, 'rope', 4)

# ---------------- Bell Tower Drought kit ----------------
def cracked_bell_frame_arch():
    ground(3.4, 2.1)
    # weathered empty bell frame: twin slate-footed posts, arched yoke,
    # hanging rope + pulley, NO bell and no hint why (mystery untouched)
    for sx in (-1, 1):
        L((sx*1.15, .15, .05), (sx*1.02, .15, 2.7), .12, .09, 'darkwood', 7)
        C((sx*1.18, .15, .2), .4, .3, .38, 'slate', 8)
        L((sx*1.12, .15, .55), (sx*.58, .15, 1.5), .055, .045, 'wood', 5)
        ring((sx*1.06, .15, 1.8), .14, .032, 'rope', maj=9, mnr=3)
        S((sx*1.02, .15, 2.78), (.1,)*3, 'brass', 0)
        # dry crack inlay down the post (weathering only)
        B((sx*1.09, .02, 1.15), (.035, .03, .8), 'crack', (0, math.radians(sx*4), 0))
    for i in range(7):  # arched yoke beam
        t = i/6; x = -1.02 + t*2.04; z = 2.72 + .4*math.sin(t*math.pi)
        ang = math.atan2(.4*math.pi*math.cos(t*math.pi)/2.04, 1)
        B((x, .15, z), (.37, .22, .18), 'wood' if i % 2 == 0 else 'darkwood', (0, -ang, 0))
    ring((0, .15, 2.92), .16, .035, 'iron', rot=(0, math.pi/2, 0), maj=10, mnr=3)  # pulley wheel
    L((0, .15, 2.92), (0, .15, 1.95), .025, .025, 'rope', 5)     # hanging bell rope
    ring((0, .15, 1.82), .13, .04, 'rope', maj=9, mnr=3)          # rope loop, waiting
    S((0, .15, 1.66), (.07, .07, .1), 'brass2', 0)                # rope tassel weight
    for sx in (-1, 1):  # small slate roof cheeks, rain returning at edges
        B((sx*.5, .15, 3.18), (.85, .9, .07), 'slate', (math.radians(10), math.radians(-sx*12), 0))
    lantern(-1.02, -.35, 2.2, .95); lantern(1.02, -.35, 2.2, .95)
    for sx in (-1, 1):
        L((sx*1.02, .0, 2.55), (sx*1.02, -.35, 2.5), .018, .018, 'iron', 4)
    puddle(.55, -.65, .42); sprout(-.7, -.6); sprout(-.5, -.75, .22)
    stones(1.3, .6, 3, 2, .13)

def parched_warden_perch_ring():
    ground(2.9, 2.0)
    # Warden's lookout: tall post, wide open perch ring, blank banner
    L((0, .25, .05), (0, .25, 2.35), .11, .08, 'darkwood', 7)
    C((0, .25, .2), .46, .35, .38, 'slate', 9)
    ring((0, .25, 1.1), .13, .03, 'rope', maj=9, mnr=3)
    for i in range(4):  # perch ring supports
        a = i*math.tau/4 + .4
        L((0, .25, 2.05), (.62*math.cos(a), .25+.62*math.sin(a), 2.42), .035, .028, 'wood', 5)
    ring((0, .25, 2.48), .66, .055, 'wood', maj=14, mnr=4)       # open perch ring
    ring((0, .25, 2.48), .66, .02, 'brass', maj=14, mnr=3)
    for i in range(6):  # straw nest tufts tucked in the ring
        a = i*1.1
        S((.6*math.cos(a), .25+.6*math.sin(a), 2.56), (.13, .1, .07), 'straw', 0)
    L((0, .25, 2.35), (0, .25, 3.05), .04, .03, 'darkwood', 6)
    S((0, .25, 3.12), (.08,)*3, 'brass', 0)
    B((.34, .25, 2.88), (.62, .03, .34), 'ochre')                 # blank banner
    B((.34, .23, 2.88), (.46, .015, .2), 'cream')
    lantern(-.55, -.35, 1.55, .9)
    L((0, .1, 1.9), (-.55, -.35, 1.86), .02, .02, 'darkwood', 4)
    bucket(.75, -.5, water=True)
    sprout(-.85, -.55); puddle(.2, -.7, .34)

def drought_cracked_field_patch():
    ground(3.3, 2.2)
    # parched field: cracked plates, dry crop rows, one green corner
    for i in range(6):
        for j in range(3):
            x, y = -1.25+i*.5, -.62+j*.58
            B((x, y, .17), (.44, .5, .07), 'ochre' if (i+j) % 2 else 'earth',
              (math.radians((i%3-1)*3), math.radians((j-1)*3), (i-j)*.05))
    for i in range(7):  # dry stalks, heads bowed
        x = -1.2+i*.4; y = -.35 if i % 2 else .35
        L((x, y, .18), (x+.1, y, .78), .022, .012, 'straw', 4)
        S((x+.14, y, .82), (.05, .045, .1), 'ochre2', 0)
    # scarecrow-less marker post with blank board + hanging empty bucket
    L((1.25, .55, .05), (1.25, .55, 1.7), .06, .048, 'darkwood', 6)
    B((1.25, .5, 1.42), (.56, .05, .4), 'wood')
    B((1.25, .46, 1.42), (.42, .02, .28), 'canvas')
    L((1.25, .55, 1.68), (.9, .35, 1.66), .03, .026, 'wood', 5)
    bucket(.88, .35, z0=.72)
    L((.88, .35, 1.66), (.88, .35, 1.34), .014, .014, 'rope', 4)
    sprout(-1.3, -.8, .36); sprout(-1.05, -.85, .26)              # green returning, one corner
    puddle(-1.15, -.62, .3)

def rain_return_puddle_basin():
    ground(3.0, 2.1, wet=True)
    # stone-rimmed basin catching first rain, ripples, drips, sprouts
    C((0, .1, .24), 1.05, .88, .34, 'slate', 11)
    ring((0, .1, .42), .95, .07, 'stone', maj=13, mnr=4)
    C((0, .1, .43), .86, .86, .04, 'rain', 11)
    C((-.2, -.05, .46), .45, .45, .02, 'rain2', 10)
    for r in (.3, .52, .72):
        ring((.15, .18, .47), r, .013, 'rain2', maj=12, mnr=3)
    # drip spout: tilted gutter pipe feeding the basin
    L((-1.25, .55, 1.55), (-.55, .3, 1.05), .07, .06, 'slate2', 7)
    L((-1.25, .55, .05), (-1.25, .55, 1.6), .055, .048, 'darkwood', 6)
    C((-1.25, .55, .14), .26, .2, .26, 'stone2', 8)
    for z in (.92, .72, .52):
        droplet(-.48, .28, z, .9)
    for i in range(5):  # moss creeping back over the rim
        a = i*1.3 + .5
        S((.95*math.cos(a), .1+.95*math.sin(a), .48), (.15, .12, .07), 'moss2' if i % 2 else 'moss', 0)
    bucket(1.15, -.55, water=True)
    sprout(-.9, -.7, .34); sprout(1.0, .55, .28); puddle(.75, -.75, .32)

def resonance_mark_stone():
    ground(2.6, 1.9)
    # standing stone with concentric resonance rings (plain marks only,
    # no glyphs/numerals, nothing explained)
    B((0, .3, .18), (1.1, .85, .3), 'slate')
    C((0, .3, 1.25), .48, .36, 1.95, 'stone', 8)
    ring((0, .3, .62), .47, .045, 'stone2', maj=10, mnr=3)
    C((0, .3, 2.36), .42, .24, .3, 'slate', 8)
    S((0, .3, 2.6), (.15, .15, .13), 'stone', 0)
    for r, c in ((.34, 'brass'), (.24, 'teal2'), (.14, 'brass2')):  # resonance rings, camera face
        ring((0, -.14, 1.55), r, .028, c, rot=(math.pi/2, 0, 0), maj=14, mnr=3)
    S((0, -.16, 1.55), (.07, .05, .07), 'amber', 0)               # warm centre light-stone
    for sx in (-1, 1):  # small echo stones either side
        C((sx*.85, -.15, .5), .26, .19, .85, 'stone2', 7)
        ring((sx*.85, -.4, .62), .15, .022, 'teal2', rot=(math.pi/2, 0, 0), maj=11, mnr=3)
        S((sx*.85, -.42, .62), (.045, .035, .045), 'amber2', 0)
    lantern(-.95, -.6, .72, .85)
    L((-.95, -.6, .05), (-.95, -.6, .42), .036, .032, 'darkwood', 6)
    puddle(.7, -.68, .36); sprout(-.55, -.75)

def cloudsilver_ingot_cradle():
    ground(2.7, 1.9, wet=True)
    # cradle rack of pale cloudsilver ingots (plain metal, no origin told)
    for sx in (-1, 1):
        L((sx*.85, .35, .08), (sx*.85, .35, 1.05), .06, .05, 'darkwood', 6)
        L((sx*.85, -.45, .08), (sx*.85, -.45, .72), .055, .046, 'darkwood', 6)
        L((sx*.85, -.45, .72), (sx*.85, .35, 1.05), .04, .036, 'wood', 5)
        C((sx*.85, .35, .14), .24, .18, .24, 'slate', 8)
    for z, y in ((.78, .28), (.62, -.05), (.46, -.38)):           # cradle rails
        L((-0.92, y, z), (.92, y, z), .04, .04, 'wood', 5)
    rows = [(-.55, .3, .92), (0, .3, .92), (.55, .3, .92),
            (-.28, -.02, .76), (.28, -.02, .76), (0, -.36, .6)]
    for x, y, z in rows:  # ingots: tapered pale bars with bright top
        B((x, y, z), (.44, .24, .16), 'silver')
        B((x, y, z+.1), (.34, .17, .06), 'silver2')
        B((x, y-.13, z), (.3, .02, .08), 'rain2')
    lantern(1.05, -.55, .8, .85)
    L((1.05, -.55, .05), (1.05, -.55, .5), .036, .032, 'darkwood', 6)
    bucket(-1.05, -.55, water=True); sprout(.75, .62, .26)

def resonant_wood_log_rack():
    ground(3.0, 2.0)
    # rack of resonant-wood logs, end grain rings, one log on trestles
    for sx in (-1, 1):
        L((sx*1.05, .45, .08), (sx*1.05, .45, 1.5), .06, .05, 'darkwood', 6)
        L((sx*1.05, -.5, .08), (sx*1.05, -.5, .95), .055, .046, 'darkwood', 6)
        L((sx*1.05, -.5, .95), (sx*1.05, .45, 1.5), .04, .036, 'wood', 5)
        C((sx*1.05, .45, .14), .25, .19, .24, 'stone2', 8)
    log_rows = [(0, .38, .42), (-.55, .38, .42), (.55, .38, .42),
                (-.28, .3, .78), (.28, .3, .78), (0, .22, 1.12)]
    for x, y, z in log_rows:  # logs lying along X, ringed end grain to camera-left
        L((x-.62, y, z), (x+.62, y, z), .19, .19, 'wood', 7)
        C((x-.64, y, z), .16, .16, .04, 'canvas', 7, (0, math.pi/2, 0))
        ring((x-.67, y, z), .1, .018, 'earth', rot=(0, math.pi/2, 0), maj=8, mnr=3)
        S((x-.68, y, z), (.03, .05, .05), 'brass', 0)
    # one log raised on trestles in front, mallet resting beside it
    for sx in (-1, 1):
        L((sx*.55-.08, -.72, .08), (sx*.55, -.72, .52), .04, .034, 'darkwood', 5)
        L((sx*.55+.08, -.72, .08), (sx*.55, -.72, .52), .04, .034, 'darkwood', 5)
    L((-.8, -.72, .68), (.8, -.72, .68), .16, .16, 'ochre2', 8)
    C((-.82, -.72, .68), .13, .13, .04, 'canvas', 9, (0, math.pi/2, 0))
    ring((-.85, -.72, .68), .075, .016, 'teal2', rot=(0, math.pi/2, 0), maj=9, mnr=3)
    L((.95, -.6, .15), (1.2, -.45, .62), .028, .024, 'darkwood', 5)  # mallet handle
    S((1.24, -.43, .7), (.11, .1, .12), 'wood', 0)
    sprout(-1.25, -.7, .3); puddle(1.05, -.8, .3)

def sluice_wheel_stand():
    ground(2.9, 2.0, wet=True)
    # tower-arena sluice wheel on a stand over a narrow water channel
    B((0, -.55, .2), (2.2, .55, .18), 'slate')                    # channel bed
    B((0, -.55, .31), (2.05, .4, .05), 'rain')
    for sx in (-1, 1):
        B((sx*1.05, -.55, .34), (.22, .62, .3), 'stone')
        L((sx*.62, .35, .08), (sx*.5, .35, 1.75), .07, .055, 'darkwood', 6)
        C((sx*.66, .35, .14), .27, .2, .24, 'stone2', 8)
        L((sx*.62, .35, .5), (sx*.2, .35, 1.25), .04, .034, 'wood', 5)
    L((-0.72, .35, 1.78), (.72, .35, 1.78), .05, .05, 'wood', 6)  # axle beam
    ring((0, .12, 1.78), .62, .055, 'wood', rot=(math.pi/2, 0, 0), maj=14, mnr=4)  # wheel
    ring((0, .12, 1.78), .62, .02, 'brass', rot=(math.pi/2, 0, 0), maj=14, mnr=3)
    for i in range(6):  # spokes + paddle boards
        a = i*math.tau/6
        L((0, .12, 1.78), (.6*math.cos(a), .12, 1.78+.6*math.sin(a)), .032, .028, 'darkwood', 5)
        B((.66*math.cos(a), .12, 1.78+.66*math.sin(a)), (.2, .1, .26), 'teal' if i % 2 else 'wood',
          (0, -a, 0))
    S((0, .05, 1.78), (.13, .1, .13), 'brass', 0)
    L((.5, .3, 1.78), (.95, .3, 1.78), .04, .04, 'iron', 6)       # crank
    L((.95, .3, 1.78), (.95, .3, 1.45), .032, .032, 'wood', 5)
    for z in (1.0, .78, .56):
        droplet(-.3, -.35, z, .85)
    lantern(-1.05, -.35, .85, .85)
    L((-1.05, -.35, .05), (-1.05, -.35, .55), .036, .032, 'darkwood', 6)
    sprout(1.1, .55, .32); sprout(-1.15, .6, .24)

def dry_well_bucket():
    ground(2.7, 2.0)
    # dry well: slate ring, windlass, bucket resting empty on the rim,
    # first puddle at its foot (rain just returning)
    C((0, .2, .42), .78, .66, .72, 'slate', 11)
    ring((0, .2, .8), .72, .06, 'stone', maj=13, mnr=4)
    C((0, .2, .78), .6, .6, .05, 'crack', 10)                     # dark dry interior
    for i in range(6):
        a = i*1.1 + .3
        S((.72*math.cos(a), .2+.72*math.sin(a), .55), (.14, .11, .1),
          'stone2' if i % 2 else 'stone', 0)
    for sx in (-1, 1):
        L((sx*.85, .2, .08), (sx*.85, .2, 1.95), .065, .052, 'darkwood', 6)
        C((sx*.85, .2, .14), .26, .2, .24, 'stone2', 8)
    L((-0.95, .2, 1.92), (.95, .2, 1.92), .06, .06, 'wood', 7)    # windlass drum
    for x in (-.18, 0, .18):
        ring((x, .2, 1.92), .085, .026, 'rope', rot=(0, math.pi/2, 0), maj=9, mnr=3)
    L((.95, .2, 1.92), (1.25, .2, 1.92), .035, .035, 'iron', 5)   # crank
    L((1.25, .2, 1.92), (1.25, .2, 1.6), .03, .03, 'wood', 5)
    L((0, .2, 1.9), (0, .2, 1.35), .02, .02, 'rope', 4)           # rope to bucket
    bucket(0, .2, z0=.98)                                          # empty bucket on rim
    B((-.85, -.02, 1.55), (.34, .04, .26), 'wood')                # blank board on post
    B((-.85, -.05, 1.55), (.24, .02, .17), 'canvas')
    lantern(.85, -.3, 1.45, .85)
    puddle(.65, -.7, .4); sprout(-.8, -.65, .3); stones(-1.05, .55, 3, 4, .12)

def first_rain_barrel():
    ground(2.8, 2.0, wet=True)
    # first-rain barrel under a gutter spout, overflow bucket, sprouts
    barrel(-.35, .25, water=True)
    L((-1.15, .6, 2.05), (-.45, .32, 1.55), .07, .06, 'slate2', 7)  # gutter spout
    L((-1.15, .6, .05), (-1.15, .6, 2.1), .055, .048, 'darkwood', 6)
    C((-1.15, .6, .14), .26, .2, .26, 'stone2', 8)
    B((-1.15, .6, 2.16), (.5, .42, .07), 'slate', (math.radians(12), 0, 0))
    for z in (1.42, 1.24, 1.06):
        droplet(-.4, .3, z, .95)
    barrel(.62, .45)                                               # second barrel, still dry-lidded
    bucket(.55, -.55, water=True)
    # ladle + cups ready for the first drink of rain
    L((-.05, -.5, .18), (.28, -.62, .42), .02, .018, 'wood', 4)
    S((-.1, -.48, .16), (.09, .08, .06), 'brass', 0)
    for x, c in ((-.75, 'teal'), (-.5, 'ochre')):
        C((x, -.62, .2), .075, .06, .15, c, 8)
        C((x, -.62, .28), .06, .06, .015, 'rain2', 8)
    lantern(1.1, -.5, .8, .85)
    L((1.1, -.5, .05), (1.1, -.5, .5), .036, .032, 'darkwood', 6)
    sprout(-.95, -.7, .34); puddle(.05, -.8, .34)

def bell_rope_coil_post():
    ground(2.6, 1.9)
    # bell-rope station: stout post, big rope coils, hanging loop + tassel
    L((-.45, .25, .05), (-.45, .25, 2.3), .1, .078, 'darkwood', 7)
    C((-.45, .25, .2), .42, .32, .38, 'slate', 9)
    L((-.45, .25, 2.18), (.35, .25, 2.18), .05, .044, 'wood', 6)  # cross arm
    L((-.45, .25, 1.7), (.12, .25, 2.14), .038, .032, 'wood', 5)
    S((-.45, .25, 2.38), (.09,)*3, 'brass', 0)
    ring((.3, .25, 2.05), .13, .032, 'iron', rot=(0, math.pi/2, 0), maj=10, mnr=3)  # pulley
    L((.3, .25, 2.05), (.3, .25, 1.25), .026, .026, 'rope', 5)
    ring((.3, .25, 1.12), .14, .042, 'rope', maj=9, mnr=3)        # hand loop
    S((.3, .25, .94), (.075, .075, .11), 'brass2', 0)
    for i, (r, z) in enumerate(((.42, .2), (.38, .36), (.33, .52))):  # spare coils at foot
        ring((.55, -.45, z), r, .07, 'rope' if i % 2 == 0 else 'ochre2', maj=12, mnr=4)
    ring((-.45, .25, 1.35), .13, .04, 'rope', maj=9, mnr=3)       # coil hung on post
    ring((-.45, .25, 1.18), .13, .04, 'ochre2', maj=9, mnr=3)
    B((-.45, .08, 1.78), (.4, .04, .3), 'wood')                   # blank board
    B((-.45, .05, 1.78), (.3, .02, .2), 'canvas')
    lantern(-1.0, -.5, .78, .85)
    L((-1.0, -.5, .05), (-1.0, -.5, .48), .036, .032, 'darkwood', 6)
    bucket(1.0, .35, water=True); sprout(-.15, -.75, .28); puddle(.35, -.8, .3)

def chorling_drizzlet_perch_basin():
    ground(2.9, 2.0, wet=True)
    # OPEN Chorling perch over a shallow drizzle basin -- never caged.
    C((0, -.25, .2), .85, .7, .26, 'slate', 11)                   # shallow basin
    ring((0, -.25, .34), .78, .055, 'stone', maj=13, mnr=4)
    C((0, -.25, .35), .68, .68, .035, 'rain', 11)
    for r in (.24, .42):
        ring((.12, -.18, .38), r, .012, 'rain2', maj=11, mnr=3)
    for sx in (-1, 1):  # perch posts either side of the basin
        L((sx*.95, .35, .05), (sx*.95, .35, 1.55), .06, .048, 'darkwood', 6)
        C((sx*.95, .35, .13), .26, .2, .24, 'stone2', 8)
    L((-1.05, .35, 1.58), (1.05, .35, 1.72), .05, .042, 'wood', 6)  # open perch branch
    L((-.6, .35, 1.62), (-.85, .1, 1.9), .028, .018, 'wood', 5)
    for x, y, z, c in ((-.88, .06, 1.96, 'moss2'), (-.25, .18, 1.78, 'moss'), (.5, .18, 1.84, 'moss2')):
        S((x, y, z), (.14, .11, .12), c, 0)
    for sx in (-1, 1):  # open swing perch above the water
        L((.3+sx*.2, .35, 1.68), (.3+sx*.2, .35, 1.15), .014, .014, 'rope', 4)
    L((.06, .35, 1.13), (.54, .35, 1.13), .034, .03, 'wood', 6)
    S((.3, .35, 1.22), (.19, .14, .085), 'amber', 0)
    # drizzle spout dripping into the basin, droplets mid-fall
    L((-1.2, -.5, 1.5), (-.55, -.35, 1.08), .06, .05, 'slate2', 7)
    L((-1.2, -.5, .05), (-1.2, -.5, 1.55), .05, .044, 'darkwood', 6)
    for z in (.95, .75, .55):
        droplet(-.48, -.32, z, .9)
    C((.95, -.6, .18), .24, .14, .16, 'teal', 10)                 # berry dish
    for i in range(5):
        a = i*1.4
        S((.95+.1*math.cos(a), -.6+.1*math.sin(a), .3), (.055,)*3, 'ochre2', 0)
    lantern(1.15, .55, .85, .85)
    L((1.15, .55, .05), (1.15, .55, .55), .036, .032, 'darkwood', 6)
    sprout(-1.05, .65, .32); sprout(.7, -.85, .26)

PROPS = [('cracked_bell_frame_arch', cracked_bell_frame_arch, 'Weathered empty bell frame arch: slate-footed posts, arched yoke, pulley and waiting rope loop, slate roof cheeks, twin lanterns, first puddle (no bell, no cause shown)'),
         ('parched_warden_perch_ring', parched_warden_perch_ring, 'Parched Warden perch ring: tall lookout post, wide open straw-tucked perch ring, blank banner, lantern and a bucket of returning rain'),
         ('drought_cracked_field_patch', drought_cracked_field_patch, 'Drought-cracked field patch: tilted parched plates, bowed dry stalks, blank marker board with empty bucket, first green corner and puddle'),
         ('rain_return_puddle_basin', rain_return_puddle_basin, 'Rain-return puddle basin: slate-rimmed basin of rippling rain water fed by a drip spout, moss creeping back, full bucket and sprouts'),
         ('resonance_mark_stone', resonance_mark_stone, 'Resonance mark stone: standing stone with plain concentric brass/teal resonance rings and warm centre, smaller echo stones, lantern and puddle'),
         ('cloudsilver_ingot_cradle', cloudsilver_ingot_cradle, 'Cloudsilver ingot cradle: tiered rack of pale tapered ingots with bright tops, lantern and rain bucket'),
         ('resonant_wood_log_rack', resonant_wood_log_rack, 'Resonant-wood log rack: stacked logs with ringed end grain, one log raised on trestles with a resting mallet'),
         ('sluice_wheel_stand', sluice_wheel_stand, 'Tower-arena sluice wheel stand: spoked paddle wheel with crank over a narrow rain channel, drips and lantern'),
         ('dry_well_bucket', dry_well_bucket, 'Dry well with windlass and empty bucket resting on the rim, blank board, lantern and the first puddle at its foot'),
         ('first_rain_barrel', first_rain_barrel, 'First-rain barrel under a gutter spout with falling droplets, second lidded barrel, full bucket, ladle and cups of rain'),
         ('bell_rope_coil_post', bell_rope_coil_post, 'Bell-rope coil post: stout post with cross arm, pulley, hand loop and tassel, spare rope coils stacked at its foot, blank board'),
         ('chorling_drizzlet_perch_basin', chorling_drizzlet_perch_basin, 'Open Chorling drizzlet perch (branch, swing, berry dish) over a shallow rippling drizzle basin, never caged')]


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
kit, mat = 'bell_tower_drought', 'BellTowerDroughtVertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_bell_tower_drought.py',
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
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.62, .55, .4, 1)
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
    sc.render.engine = 'CYCLES'; sc.cycles.samples = 8; sc.cycles.device = 'CPU'
    sc.render.resolution_x = 1900; sc.render.resolution_y = 1425
    sc.render.filepath = str(sheet_path); bpy.ops.render.render(write_still=True)
    print('SHEET', sheet_path, flush=True)
