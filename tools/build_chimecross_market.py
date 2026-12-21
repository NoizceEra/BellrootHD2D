"""Chimecross Market & Harvest kit batch 1: Chapter I village market and
harvest life in gentle-rain Chimecross. Weather is fixed per region --
there are NO player weather bells here, only market lanterns, chimes
and rain gear (gutter, barrel, puddles) for the rain that simply falls.
Procedural low-poly GLBs, primitives only. Does not duplicate the
chimecross_story / chimecross_interiors kits.

Run: blender --background --factory-startup --python tools/build_chimecross_market.py -- [--sheet /abs/sheet.png]
Writes art/models/chimecross_market/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE
vertex-colour material. Cozy storybook palette: wet cobble and moss,
slate/teal roofs, cream canvas, russet, lantern amber, dewberry purple,
bell-pepper red/gold/green, bread gold. Blank boards and notes only --
NO numerals, text or labels. Chorling perch is open, never caged.
No open mystery (Bell maker/crack, XII, Listener, Chorling origins)
is answered visually.
"""
import bpy, bmesh, math, json, sys, random, struct
from pathlib import Path
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[1]
args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
sheet_path = None
if "--sheet" in args:
    i = args.index("--sheet"); sheet_path = Path(args[i + 1])
TRI_BUDGET = 1350  # QA 2026-12-21 landmark diet lock (was 1500)
random.seed(1218)
PAL = dict(stone='b8b0a0', stone2='98907e', stone3='76705f', cobble='9a948a',
           slate='5a7a8c', slate2='47626f', brass='b08a4c', gold='f2c14e',
           cream='fff3d0', canvas='f0dfb8', paper='fff8e6', wood='8a6238',
           darkwood='5c4028', teal='2e7a7a', teal2='4aa8a0', sky='7fb8c9',
           puddle='8fc3d4', russet='c96a3a', russet2='e08a52', amber='ffb84e',
           amber2='ffe6a8', grass='6a9a4c', grass2='94c25e', moss='5c9a4c',
           moss2='9ad67a', wheat='e3c46a', wheat2='f2dd96', iron='4a4f58',
           soil='7a6248', berry='6a4a8a', berry2='9a6ab8', jam='8a3a5c',
           pepper_r='c94a3a', pepper_g='5c9a4c', pepper_y='f2a03a',
           pumpkin='e07a2e', pumpkin2='c95e22', bread='d9a05a',
           crust='b87a3e', pink='f2a8c0', lavender='b8a8e0', white='fdf6ec',
           red='b84a3c', rope='c8a878', straw='e8cf8a', leaf='4a7a3c')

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

def C(p, r1, r2, h, c, n=7, rot=(0, 0, 0), cap='top'):
    # QA 2026-12-21 landmark tri diet: strip the underside cap the
    # fixed above-camera (2.5D) never sees; sideways-rotated cones
    # keep both caps (ends face the camera). cap='none' (via L)
    # strips both buried/jointed ends.
    n = min(n, 8)  # segment cap: hero discs/barrels 9-12 -> 8 (octagon read kept)
    bpy.ops.mesh.primitive_cone_add(vertices=n, radius1=r1, radius2=r2, depth=h, location=p, rotation=rot)
    o = bpy.context.object
    if cap != 'both' and rot[0] == 0 and rot[1] == 0:
        bm = bmesh.new(); bm.from_mesh(o.data)
        drop = [f for f in bm.faces if abs(f.normal.z) > 0.99
                and (cap == 'none' or f.calc_center_median().z < 0)]
        bmesh.ops.delete(bm, geom=drop, context='FACES_ONLY')
        bm.to_mesh(o.data); bm.free()
    return paint(o, c)

def S(p, s, c, detail=0):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=detail, radius=1, location=p)
    o = bpy.context.object; o.scale = s
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return paint(o, c)

def L(a, b, r1, r2, c, n=5):
    a, b = Vector(a), Vector(b); d = b - a
    o = C((a+b)/2, r1, r2, d.length, c, n, cap='none')
    o.rotation_euler = d.to_track_quat('Z', 'Y').to_euler()
    return o

def ring(p, r, t, c, rot=(0, 0, 0), maj=10, mnr=3):
    bpy.ops.mesh.primitive_torus_add(location=p, rotation=rot, major_radius=r, minor_radius=t,
                                     major_segments=min(maj, 10), minor_segments=mnr)
    return paint(bpy.context.object, c)

# ---------------- shared market helpers ----------------
def ground(w=2.6, d=1.9):
    # wet cobble pad with a mossy inner patch; pivot stays at z=0
    for z, r, cc in ((.05, w/2, 'cobble'), (.11, w/2-.32, 'moss')):
        o = C((0, 0, z), r, r-.12, .1 if z < .1 else .05, cc, 10)
        o.scale = (1, d/w, 1)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    for i, (x, y) in enumerate(((-w/2+.35, -d/2+.3), (w/2-.4, -d/2+.42))):
        S((x, y, .1), (.16, .13, .06), 'stone2' if i % 2 else 'stone', 0)

def lantern(x, y, z, s=1.0):
    C((x, y, z+.3*s), .2*s, .09*s, .17*s, 'iron', 6)
    S((x, y, z+.3*s), (.06*s,)*3, 'brass', 0)
    S((x, y, z), (.17*s, .15*s, .2*s), 'amber', 0)
    C((x, y, z-.27*s), .15*s, .11*s, .1*s, 'iron', 6)
    for sx in (-1, 1):
        L((x+sx*.16*s, y, z-.24*s), (x+sx*.16*s, y, z+.24*s), .018*s, .018*s, 'brass', 4)
        L((x, y+sx*.14*s, z-.24*s), (x, y+sx*.14*s, z+.24*s), .018*s, .018*s, 'brass', 4)

def crate(x, y, z, w=.62, fill=None, rotz=0.0):
    # slatted crate; fill = colour of round produce mounded inside
    B((x, y, z+.17), (w, w*.72, .34), 'wood', (0, 0, rotz))
    B((x, y-w*.37, z+.18), (w+.04, .04, .1), 'darkwood', (0, 0, rotz))
    B((x, y, z+.35), (w+.05, w*.76, .05), 'darkwood', (0, 0, rotz))
    if fill:
        for i, (dx, dy) in enumerate(((-.16, -.08), (.02, .1), (.18, -.06), (-.05, -.14))):
            S((x+dx*w/.62, y+dy, z+.42), (.1, .095, .09), fill if i % 2 == 0 else 'grass2', 0)

def barrel(x, y, z, r=.34, h=.78):
    C((x, y, z+h/2), r*.88, r*.88, h, 'wood', 10)
    C((x, y, z+h/2), r, r, h*.44, 'darkwood', 10)
    ring((x, y, z+h*.82), r*.93, .028, 'iron', maj=10, mnr=2)
    ring((x, y, z+h*.18), r*.93, .028, 'iron', maj=10, mnr=2)

def jar(x, y, z, c='jam', s=1.0):
    C((x, y, z+.13*s), .085*s, .075*s, .26*s, c, 6)
    C((x, y, z+.28*s), .09*s, .09*s, .045*s, 'canvas', 6)      # cloth lid
    B((x, y-.082*s, z+.13*s), (.1*s, .015, .12*s), 'paper')    # blank label

def loaf(x, y, z, rotz=0.0, s=1.0):
    S((x, y, z+.09*s), (.21*s, .12*s, .1*s), 'bread', 0)
    for dx in (-.09, 0, .09):
        B((x+dx*s, y, z+.175*s), (.035, .13*s, .03), 'crust', (0, 0, rotz))

def flower_pot(x, y, z, c='pink', s=1.0):
    C((x, y, z+.13*s), .13*s, .17*s, .26*s, 'russet', 6)
    ring((x, y, z+.27*s), .17*s, .028*s, 'russet2', maj=7, mnr=2)
    S((x, y, z+.38*s), (.19*s, .17*s, .15*s), 'leaf', 0)
    for i, (dx, dy, dz) in enumerate(((-.12, -.08, .46), (.08, -.06, .54))):
        S((x+dx*s, y+dy*s, z+dz*s), (.07*s,)*3, c if i % 2 == 0 else 'cream', 0)

def pennants(pts, cols=('russet', 'amber', 'teal2', 'cream', 'pink')):
    for i in range(len(pts)-1):
        L(pts[i], pts[i+1], .015, .015, 'rope', 4)
    for i in range(1, len(pts)-1):
        x, y, z = pts[i]
        B((x, y, z-.13), (.19, .025, .23), cols[i % len(cols)], (0, 0, .06 if i % 2 else -.06))

def sack(x, y, z, c='canvas', s=1.0):
    S((x, y, z+.24*s), (.26*s, .23*s, .27*s), c, 0)
    C((x, y, z+.52*s), .1*s, .14*s, .14*s, c, 7)
    ring((x, y, z+.47*s), .12*s, .022*s, 'rope', maj=8, mnr=2)

# ---------------- Chimecross Market & Harvest kit ----------------
def market_stall_canopy_crates():
    ground(3.6, 2.3)
    for sx in (-1, 1):
        for sy, h in ((-1, 2.15), (1, 2.45)):
            L((sx*1.35, sy*.72, .05), (sx*1.35, sy*.72, h), .07, .058, 'darkwood', 7)
            C((sx*1.35, sy*.72, .12), .2, .15, .22, 'stone2', 6)
    # striped canopy: gable ridge along X, slopes front/back
    for i in range(6):
        x = -1.38 + i*.55
        c = 'teal' if i % 2 == 0 else 'cream'
        B((x, -.44, 2.42), (.56, 1.15, .06), c, (math.radians(26), 0, 0))
        B((x, .44, 2.42), (.56, 1.15, .06), 'cream' if i % 2 == 0 else 'teal', (math.radians(-26), 0, 0))
    L((-1.62, 0, 2.68), (1.62, 0, 2.68), .045, .045, 'darkwood', 6)
    for sx in (-1, 1):
        S((sx*1.62, 0, 2.68), (.075,)*3, 'brass', 0)
    # counter with cloth front
    B((0, -.28, .92), (2.7, .95, .1), 'wood')
    B((0, -.72, .58), (2.7, .06, .62), 'russet')
    B((0, -.74, .58), (2.4, .03, .4), 'amber')
    for sx in (-1, 1):
        B((sx*1.22, -.28, .45), (.12, .8, .9), 'darkwood')
    crate(-.88, -.3, .97, .66, 'pepper_r')
    crate(-.05, -.34, .97, .66, 'pumpkin')
    crate(.78, -.3, .97, .66, 'berry2')
    loaf(.38, -.62, .97, s=.85)
    crate(-1.15, -.95, .1, .7, 'grass2', .12)
    sack(1.35, .45, .1)
    for sx in (-1, 1):                                        # lanterns under canopy front
        lantern(sx*1.05, -.78, 1.78, .85)
        L((sx*1.05, -.72, 2.12), (sx*1.05, -.78, 2.06), .016, .016, 'iron', 4)
    B((0, -.8, 2.02), (2.7, .04, .16), 'russet')              # canopy valance strip
    B((0, -.82, 1.9), (2.7, .03, .1), 'amber')

def harvest_cart_wheelbarrow():
    ground(3.2, 2.1)
    # cart bed with slatted sides, tipped slightly toward camera
    B((0, .05, .78), (1.9, 1.0, .12), 'wood', (math.radians(5), 0, 0))
    for sy in (-1, 1):
        for i, z in enumerate((.95, 1.18)):
            B((0, .05+sy*.52, z), (1.9, .06, .16), 'darkwood' if i else 'wood', (math.radians(5), 0, 0))
        for x in (-.85, 0, .85):
            B((x, .05+sy*.52, 1.02), (.08, .06, .5), 'darkwood')
    for sx in (-1, 1):
        B((sx*.97, .05, 1.0), (.07, 1.0, .42), 'wood')
    # two big spoked wheels
    for sx in (-1, 1):
        ring((sx*1.08, .05, .58), .52, .07, 'darkwood', rot=(0, math.pi/2, 0), maj=12, mnr=2)
        ring((sx*1.08, .05, .58), .55, .03, 'iron', rot=(0, math.pi/2, 0), maj=12, mnr=2)
        C((sx*1.08, .05, .58), .13, .13, .16, 'wood', 8, (0, math.pi/2, 0))
        for i in range(5):
            a = i*math.tau/5
            L((sx*1.08, .05, .58), (sx*1.08, .05+.48*math.cos(a), .58+.48*math.sin(a)), .032, .028, 'wood', 5)
    L((-1.08, .05, .58), (1.08, .05, .58), .05, .05, 'iron', 6)
    # handles + resting legs at the front (-Y)
    for sx in (-1, 1):
        L((sx*.62, -.4, .82), (sx*.62, -1.25, .42), .045, .04, 'darkwood', 6)
        L((sx*.62, -.55, .72), (sx*.62, -.62, .1), .04, .036, 'darkwood', 5)
    # harvest load: pumpkins, wheat sheaves, greens, a crate
    for x, y, s, c in ((-.62, -.15, .3, 'pumpkin'), (-.18, .28, .36, 'pumpkin2'),
                       (.32, -.2, .28, 'pumpkin'), (.68, .25, .24, 'pumpkin')):
        S((x, y, 1.12), (s, s*.92, s*.78), c, 0)
        C((x, y, 1.12+s*.8), .045, .03, .14, 'leaf', 6, (math.radians(12), 0, 0))
    for x in (-.85, .88):
        C((x, .32, 1.3), .16, .05, .75, 'wheat', 7, (math.radians(-14), 0, 0))
        ring((x, .24, 1.12), .13, .025, 'rope', maj=8, mnr=2)
    crate(.05, -.32, .88, .55, 'grass2')
    lantern(-1.25, -.75, .62, .8)
    L((-1.25, -.75, .08), (-1.25, -.75, .36), .034, .03, 'darkwood', 6)

def dewberry_jam_stand():
    ground(2.7, 1.9)
    # two-tier stand with a little striped awning
    for sx in (-1, 1):
        L((sx*.95, .38, .05), (sx*.95, .38, 2.05), .06, .05, 'darkwood', 6)
        L((sx*.95, -.42, .05), (sx*.95, -.42, 1.72), .055, .046, 'darkwood', 6)
    for i in range(5):
        x = -.88 + i*.44
        B((x, -.02, 2.02), (.45, 1.25, .05), 'berry' if i % 2 == 0 else 'cream',
          (math.radians(20), 0, 0))
    B((0, -.45, .78), (2.05, .8, .09), 'wood')                # lower counter
    B((0, -.82, .5), (2.05, .05, .5), 'berry')
    B((0, .12, 1.2), (2.0, .55, .08), 'wood')                # upper shelf
    for sx in (-1, 1):
        B((sx*.92, -.45, .4), (.1, .7, .75), 'darkwood')
        B((sx*.92, .12, .98), (.09, .45, .5), 'darkwood')
    for i, x in enumerate((-.66, -.22, .22, .66)):  # jam jars, upper shelf
        jar(x, .02, 1.24, 'jam' if i % 2 == 0 else 'berry')
    for i, x in enumerate((-.62, .62)):               # and on the counter
        jar(x, -.62, .83, 'berry2' if i % 2 else 'jam', 1.1)
    # dewberry basket + blank round sign
    C((0, -.55, .98), .3, .38, .3, 'wood', 9)
    ring((0, -.55, 1.14), .38, .035, 'darkwood', maj=10, mnr=2)
    for i in range(7):
        a = i*1.15
        S((.2*math.cos(a), -.55+.18*math.sin(a), 1.18), (.085,)*3, 'berry' if i % 2 else 'berry2', 0)
    C((.98, -.5, 1.62), .3, .3, .05, 'cream', 12, (math.pi/2, 0, 0))
    ring((.98, -.53, 1.62), .3, .035, 'berry', rot=(math.pi/2, 0, 0), maj=12, mnr=2)
    S((.98, -.56, 1.62), (.11, .05, .11), 'berry2', 0)         # plain berry mark, no writing
    crate(-1.15, -.75, .1, .6, 'berry2', .15)
    sack(1.2, -.7, .1, 'canvas', .9)
    lantern(-.95, -.55, 1.45, .8)
    L((-.95, -.42, 1.7), (-.95, -.55, 1.68), .015, .015, 'iron', 4)

def bell_pepper_garland_arch():
    ground(3.3, 2.0)
    for sx in (-1, 1):
        L((sx*1.25, .15, .05), (sx*1.18, .15, 2.5), .075, .06, 'darkwood', 7)
        C((sx*1.28, .15, .14), .3, .23, .26, 'stone2', 8)
        L((sx*1.22, .15, .55), (sx*.78, .15, 1.3), .042, .036, 'wood', 5)
    for i in range(7):                                        # arched beam
        t = i/6; x = -1.18 + t*2.36; z = 2.48 + .4*math.sin(t*math.pi)
        ang = math.atan2(.4*math.pi*math.cos(t*math.pi)/2.36, 1)
        B((x, .15, z), (.42, .18, .16), 'wood' if i % 2 == 0 else 'darkwood', (0, -ang, 0))
    # two sagging garland swags of bell peppers (red/gold/green)
    cols = ('pepper_r', 'pepper_y', 'pepper_g')
    for swag, (x0, x1, z0) in enumerate(((-1.18, 0, 2.42), (0, 1.18, 2.42))):
        pts = [(x0+(x1-x0)*i/6, -.08, z0+.34*math.sin((x0+(x1-x0)*i/6)/1.18*math.pi/2)**2
                - .5*math.sin(i/6*math.pi)) for i in range(7)]
        for i in range(6):
            L(pts[i], pts[i+1], .014, .014, 'rope', 4)
        for i in range(1, 6):
            x, y, z = pts[i]
            L((x, y, z), (x, y, z-.12), .016, .014, 'leaf', 4)
            S((x, y, z-.3), (.14, .13, .17), cols[(i+swag) % 3], 0)   # pepper body
            C((x, y, z-.13), .07, .045, .09, 'leaf', 6)                # green cap
    lantern(0, -.12, 2.05, .9)                                # centre lantern under arch
    L((0, .1, 2.8), (0, -.12, 2.36), .016, .016, 'iron', 4)
    for sx in (-1, 1):                                        # pepper planters at the feet
        B((sx*1.25, -.55, .3), (.62, .5, .42), 'russet')
        B((sx*1.25, -.55, .53), (.56, .44, .06), 'soil')
        S((sx*1.25, -.55, .82), (.3, .26, .3), 'leaf', 0)
        for i, (dx, dz) in enumerate(((-.2, .7), (.16, .92))):
            S((sx*1.25+dx, -.78, dz), (.085, .08, .1), cols[(i+(sx > 0)) % 3], 0)
    crate(0, -.8, .1, .62, 'pepper_r')

def rain_barrel_gutter_spout():
    ground(2.8, 2.0)
    # eave + gutter trough above, downspout into the barrel: gentle rain, caught
    B((-.15, .55, 2.42), (2.3, .85, .09), 'slate', (math.radians(18), 0, 0))
    B((-.15, .55, 2.5), (2.3, .5, .07), 'slate2', (math.radians(18), 0, 0))
    for sx in (-1, 1):
        L((sx*.95-.15, .72, .05), (sx*.95-.15, .72, 2.3), .06, .05, 'darkwood', 6)
    B((-.15, .14, 2.22), (2.25, .2, .16), 'iron')             # gutter trough
    B((-.15, .14, 2.32), (2.25, .13, .05), 'puddle')          # rainwater in the gutter
    L((.78, .14, 2.2), (.78, -.05, 1.55), .055, .05, 'iron', 7)   # downspout
    L((.78, -.05, 1.55), (.55, -.28, 1.18), .05, .046, 'iron', 7) # elbow over barrel
    ring((.78, .05, 1.9), .07, .02, 'brass', maj=7, mnr=2)
    barrel(.45, -.35, .1, .42, .95)
    C((.45, -.35, 1.06), .37, .37, .04, 'puddle', 12)         # water surface
    ring((.45, -.35, 1.09), .18, .018, 'sky', maj=10, mnr=2)  # ripple ring
    for i, dz in enumerate((1.32, 1.22)):                     # drips falling from spout
        S((.55, -.28, dz), (.035, .035, .06), 'puddle', 0)
    L((.45, -.78, .62), (.45, -.95, .5), .04, .034, 'brass', 6)   # overflow tap
    S((.45, -.8, .72), (.06,)*3, 'brass', 0)
    C((.45, -.98, .24), .2, .15, .3, 'teal', 9)               # bucket under tap
    ring((.45, -.98, .4), .19, .024, 'iron', rot=(0, math.pi/2, 0), maj=9, mnr=2)
    C((-.75, -.7, .13), .48, .48, .035, 'puddle', 11)         # puddle on the cobbles
    ring((-.75, -.7, .16), .26, .016, 'sky', maj=10, mnr=2)
    flower_pot(-1.05, -.15, .1, 'lavender', 1.0)
    flower_pot(-.55, .35, .1, 'pink', .85)
    lantern(-1.05, .08, 1.66, .8)
    L((-1.1, .72, 1.95), (-1.05, .08, 1.92), .015, .015, 'iron', 4)

def village_well_bucket():
    ground(2.9, 2.1)
    C((0, .1, .42), .78, .7, .72, 'stone2', 11)               # stone well ring
    C((0, .1, .8), .84, .8, .14, 'stone', 11)                 # rim
    C((0, .1, .82), .62, .62, .06, 'slate2', 11)              # shadowed mouth
    C((0, .1, .78), .52, .52, .04, 'puddle', 11)              # water glint below
    for i in range(5):                                        # rim stones
        a = i*math.tau/5 + .3
        S((.8*math.cos(a), .1+.8*math.sin(a), .9), (.16, .14, .1),
          'stone' if i % 2 else 'stone2', 0)
    for sx in (-1, 1):
        L((sx*.85, .1, .05), (sx*.85, .1, 2.15), .075, .062, 'darkwood', 7)
        C((sx*.85, .1, .13), .24, .18, .24, 'stone2', 8)
        L((sx*.85, .1, 1.15), (sx*.45, .1, 1.75), .04, .034, 'wood', 5)
    for i in range(4):                                        # slate pitched roof
        x = -.78 + i*.52
        B((x, -.32, 2.42), (.54, 1.05, .06), 'slate' if i % 2 == 0 else 'slate2',
          (math.radians(30), 0, 0))
        B((x, .52, 2.42), (.54, 1.05, .06), 'slate2' if i % 2 == 0 else 'slate',
          (math.radians(-30), 0, 0))
    L((-1.05, .1, 2.68), (1.05, .1, 2.68), .045, .045, 'darkwood', 6)
    L((-.85, .1, 1.95), (.85, .1, 1.95), .075, .075, 'wood', 8)   # winding roller
    ring((-.3, .1, 1.95), .1, .03, 'rope', rot=(0, math.pi/2, 0), maj=8, mnr=2)
    ring((-.42, .1, 1.95), .1, .03, 'rope', rot=(0, math.pi/2, 0), maj=8, mnr=2)
    L((1.0, .1, 1.95), (1.22, .1, 1.95), .035, .035, 'iron', 5)   # crank
    L((1.22, .1, 1.95), (1.22, -.18, 1.72), .032, .032, 'iron', 5)
    S((1.22, -.2, 1.7), (.055,)*3, 'wood', 0)
    L((-.36, .1, 1.9), (-.36, .1, 1.32), .018, .018, 'rope', 4)   # rope to bucket
    C((-.36, .1, 1.12), .2, .25, .36, 'wood', 9)              # hanging bucket
    ring((-.36, .1, 1.24), .24, .024, 'iron', maj=9, mnr=2)
    C((-.36, .1, 1.29), .22, .22, .03, 'puddle', 10)
    ring((-.36, .1, 1.34), .2, .02, 'iron', rot=(0, math.pi/2, 0), maj=9, mnr=2)
    lantern(.85, -.32, 1.55, .82)
    L((.85, .02, 1.85), (.85, -.32, 1.83), .015, .015, 'iron', 4)
    flower_pot(-1.05, -.65, .1, 'pink', .95)
    flower_pot(1.08, -.6, .1, 'lavender', .85)
    C((.55, -.85, .13), .34, .34, .03, 'puddle', 10)          # spilt-water puddle

def bread_oven_outdoor():
    ground(3.2, 2.2)
    B((-.25, .3, .22), (1.9, 1.35, .36), 'stone2')            # stone base
    B((-.25, .3, .46), (1.75, 1.2, .14), 'stone')
    S((-.25, .38, .95), (.92, .78, .72), 'stone', 1)          # oven dome
    S((-.25, .38, 1.18), (.7, .58, .52), 'stone2', 1)
    for i, (x, y, z) in enumerate(((-.95, -.15, 1.15), (.45, -.1, 1.3), (-.25, -.32, 1.55))):
        S((x, y, z), (.2, .09, .14), 'moss2', 0)
    C((.42, .62, 1.85), .17, .14, .62, 'stone2', 8)           # chimney
    C((.42, .62, 2.2), .22, .18, .12, 'stone', 8)
    for i, (dx, dz, s) in enumerate(((0, 2.42, .14), (.08, 2.64, .18), (.18, 2.88, .22))):
        S((.42+dx, .62, dz), (s, s*.85, s*.8), 'white', 0)    # gentle smoke puffs
    # arched mouth facing camera: dark opening, amber glow, loaves on the sill
    S((-.25, -.38, .92), (.44, .2, .42), 'stone3', 1)
    S((-.25, -.46, .9), (.34, .14, .33), 'amber', 0)
    S((-.25, -.5, .84), (.24, .1, .22), 'amber2', 0)
    for i in range(7):                                        # arch stones round the mouth
        a = math.radians(15 + i*25)
        B((-.25+.52*math.cos(a), -.4, .92+.52*math.sin(a)), (.17, .14, .17),
          'stone' if i % 2 == 0 else 'stone2', (0, 0, a-math.pi/2))
    B((-.25, -.52, .5), (1.15, .42, .1), 'stone')             # sill shelf
    loaf(-.55, -.55, .56, s=.9); loaf(-.02, -.58, .56, s=.8)
    # baker's peel leaning on the dome
    L((.72, -.5, .12), (.55, -.28, 1.35), .032, .03, 'wood', 5)
    B((.52, -.24, 1.52), (.42, .05, .5), 'wood', (math.radians(-14), 0, 0))
    # wood pile + flour sacks + side table with loaves
    for i, (x, z) in enumerate(((-1.28, .24), (-1.28, .46), (-1.05, .35))):
        L((x, -.62, z), (x, .05, z), .11, .11, 'darkwood', 7)
        C((x, -.64, z), .09, .09, .04, 'canvas', 7, (math.pi/2, 0, 0))
    sack(1.05, .55, .1); sack(1.32, .1, .1, 'wheat', .9)
    B((1.05, -.62, .72), (.95, .55, .08), 'wood')
    for sx in (-1, 1):
        B((1.05+sx*.4, -.62, .38), (.09, .45, .68), 'darkwood')
    loaf(.82, -.62, .77, s=.85); loaf(1.28, -.66, .77, s=.75)
    jar(1.05, -.42, .77, 'jam', .9)
    lantern(-1.3, -.85, .66, .8)
    L((-1.3, -.85, .08), (-1.3, -.85, .4), .034, .03, 'darkwood', 6)

def flower_cart_umbrella():
    ground(3.1, 2.1)
    B((0, .05, .72), (1.85, .95, .11), 'wood')
    for sy in (-1, 1):
        B((0, .05+sy*.5, .92), (1.85, .06, .3), 'teal')
    for sx in (-1, 1):
        B((sx*.95, .05, .92), (.07, .95, .3), 'teal2')
        ring((sx*1.02, .05, .52), .46, .065, 'darkwood', rot=(0, math.pi/2, 0), maj=12, mnr=2)
        C((sx*1.02, .05, .52), .12, .12, .15, 'wood', 8, (0, math.pi/2, 0))
        for i in range(4):
            a = i*math.tau/4 + .3
            L((sx*1.02, .05, .52), (sx*1.02, .05+.42*math.cos(a), .52+.42*math.sin(a)),
              .03, .026, 'wood', 5)
        L((sx*.6, -.42, .74), (sx*.6, -1.2, .4), .042, .038, 'darkwood', 6)
        L((sx*.6, -.55, .66), (sx*.6, -.6, .1), .038, .034, 'darkwood', 5)
    L((-1.02, .05, .52), (1.02, .05, .52), .048, .048, 'iron', 6)
    # umbrella: pole, striped-look layered canopy, scalloped rim
    L((0, .18, .78), (0, .18, 2.5), .04, .034, 'darkwood', 6)
    C((0, .18, 2.42), 1.28, .14, .5, 'russet', 8)
    C((0, .18, 2.56), .92, .1, .38, 'cream', 8)
    C((0, .18, 2.72), .5, .07, .28, 'russet2', 9)
    S((0, .18, 2.92), (.07,)*3, 'brass', 0)
    for i in range(6):
        a = i*math.tau/6
        S((1.24*math.cos(a), .18+1.24*math.sin(a), 2.2), (.11, .11, .09),
          'cream' if i % 2 == 0 else 'russet2', 0)
    cols = ('pink', 'lavender', 'amber', 'white')
    for i, (x, y) in enumerate(((-.68, -.22), (-.24, .28), (.22, -.24), (.66, .26))):
        flower_pot(x, y, .78, cols[i], .92)
    # watering can beside the cart
    C((1.28, -.75, .3), .24, .2, .42, 'teal2', 9)
    L((1.42, -.82, .38), (1.78, -1.0, .58), .045, .07, 'teal', 6)

def notice_board_blank_ribbons():
    ground(2.8, 1.9)
    for sx in (-1, 1):
        L((sx*.85, .25, .05), (sx*.85, .25, 2.1), .065, .054, 'darkwood', 7)
        C((sx*.85, .25, .13), .26, .2, .24, 'stone2', 8)
    B((0, .28, 1.32), (1.95, .09, 1.3), 'wood')               # board + frame
    B((0, .22, 1.32), (1.78, .04, 1.14), 'teal')
    B((0, .2, 1.32), (1.62, .03, .98), 'canvas')
    for i in range(4):                                        # slate cap roof
        x = -.72 + i*.48
        B((x, .02, 2.14), (.5, .78, .06), 'slate' if i % 2 == 0 else 'slate2',
          (math.radians(24), 0, 0))
        B((x, .52, 2.14), (.5, .78, .06), 'slate2' if i % 2 == 0 else 'slate',
          (math.radians(-24), 0, 0))
    L((-1.02, .27, 2.3), (1.02, .27, 2.3), .04, .04, 'darkwood', 6)
    # blank notes only -- pinned paper, nothing written on any of them
    notes = [(-.58, .32), (-.18, .38), (.24, .3), (.6, .36), (-.62, -.08),
             (-.2, -.02), (.22, -.1), (.58, -.04), (-.4, -.42), (.05, -.44), (.48, -.4)]
    for i, (dx, dz) in enumerate(notes):
        B((dx, .17, 1.32+dz), (.3, .02, .36), 'paper' if i % 2 == 0 else 'cream',
          (0, 0, .07 if i % 2 else -.06))
        S((dx, .15, 1.32+dz+.15), (.028,)*3, 'russet' if i % 3 == 0 else 'brass', 0)
    # festival ribbons tied to the top corners, tails waving
    for sx, c in ((-1, 'pink'), (1, 'teal2')):
        S((sx*.92, .12, 2.02), (.075,)*3, c, 0)
        for k in range(3):
            B((sx*(.92+.05*k), .1, 1.82-.24*k), (.13-.02*k, .025, .26),
              c if k % 2 == 0 else 'cream', (0, math.radians(sx*10), math.radians(sx*8)))
    lantern(0, -.05, 1.98, .78)
    L((0, .2, 2.24), (0, -.05, 2.22), .015, .015, 'iron', 4)
    B((0, -.28, .32), (1.7, .42, .4), 'russet')               # flower box at the base
    B((0, -.28, .54), (1.6, .36, .06), 'soil')
    for i, x in enumerate((-.62, -.22, .2, .62)):
        S((x, -.3, .72), (.17, .15, .14), 'leaf', 0)
        S((x+.08, -.42, .84), (.065,)*3, ('pink', 'amber', 'lavender', 'white')[i], 0)
        S((x-.1, -.4, .8), (.055,)*3, 'cream', 0)
    crate(1.18, -.55, .1, .55, 'grass2', -.12)

def harvest_scarecrow_friendly():
    ground(2.9, 2.0)
    B((0, .15, .16), (2.2, 1.25, .1), 'soil')                 # tilled patch
    for i in range(3):
        B((0, -.28+i*.42, .23), (2.1, .2, .07), 'darkwood')
    for i, x in enumerate((-.85, -.45, .45, .85)):            # crop rows
        S((x, -.28, .42), (.17, .15, .16), 'leaf', 0)
        S((x, .56, .42), (.17, .15, .16), 'grass2', 0)
        S((x+.12, -.38, .5), (.06,)*3, 'pepper_r' if i % 2 else 'amber', 0)
    L((0, .15, .1), (0, .15, 2.15), .055, .048, 'darkwood', 7)   # post
    L((-1.05, .15, 1.78), (1.05, .15, 1.86), .04, .036, 'darkwood', 6)  # crossarm
    # friendly straw head: rosy cheeks, button eyes, carrot nose, wide hat
    S((0, .1, 2.12), (.3, .27, .3), 'straw', 1)
    S((-.11, -.15, 2.18), (.045,)*3, 'darkwood', 0)
    S((.11, -.15, 2.18), (.045,)*3, 'darkwood', 0)
    S((-.19, -.13, 2.02), (.07, .04, .06), 'pink', 0)
    S((.19, -.13, 2.02), (.07, .04, .06), 'pink', 0)
    C((0, -.22, 2.08), .055, .012, .2, 'pumpkin', 6, (math.radians(-95), 0, 0))
    ring((0, -.14, 1.96), .1, .018, 'crust', rot=(math.radians(70), 0, 0), maj=8, mnr=2)
    C((0, .1, 2.38), .52, .5, .06, 'wheat', 11)               # hat brim
    C((0, .1, 2.58), .3, .2, .36, 'wheat2', 10)
    ring((0, .1, 2.44), .31, .035, 'russet', maj=10, mnr=2)
    # patched shirt + scarf, straw hands, trousers and boots
    C((0, .13, 1.42), .42, .3, .78, 'teal', 8)
    B((.18, -.2, 1.3), (.2, .03, .24), 'amber', (0, 0, .15))  # patch
    ring((0, .12, 1.84), .24, .06, 'russet', maj=9, mnr=2)   # scarf
    B((.24, -.12, 1.6), (.14, .04, .4), 'russet2', (math.radians(8), 0, -.1))
    for sx in (-1, 1):
        L((sx*.3, .14, 1.74), (sx*1.02, .14, 1.82), .13, .1, 'teal2', 7)   # sleeves
        for k in range(4):                                    # straw fingers
            a = (k-1.5)*.35
            L((sx*1.02, .14, 1.82), (sx*1.22, .14+.12*math.sin(a), 1.82+.14*math.cos(a)-.06),
              .022, .01, 'straw', 4)
        L((sx*.16, .14, 1.05), (sx*.2, .14, .38), .13, .11, 'slate', 7)    # trouser legs
        B((sx*.2, .02, .3), (.2, .38, .14), 'darkwood')       # boots
        ring((sx*.2, .14, .44), .13, .03, 'straw', maj=8, mnr=2)
    # a small friendly bird perched on one arm
    S((-.72, .05, 2.02), (.14, .12, .13), 'sky', 0)
    S((-.72, -.06, 2.16), (.09,)*3, 'teal2', 0)
    C((-.72, -.17, 2.15), .035, .008, .1, 'amber', 5, (math.radians(-90), 0, 0))
    B((-.72, .2, 1.98), (.1, .22, .04), 'slate', (math.radians(28), 0, 0))
    for x, s in ((-.95, .3), (1.0, .26)):                     # pumpkins at the feet
        S((x, -.62, .32), (s, s*.9, s*.75), 'pumpkin', 0)
        C((x, -.62, .32+s*.78), .04, .028, .12, 'leaf', 6)
    lantern(1.25, -.5, .62, .78)
    L((1.25, -.5, .08), (1.25, -.5, .36), .032, .03, 'darkwood', 6)

def chorling_market_perch():
    ground(2.7, 1.9)
    # OPEN market perch -- branch, swing, dishes and a little awning.
    # Never caged: no bars, no enclosure, the sky is right there.
    B((-.1, .3, .3), (1.5, .7, .42), 'russet')                 # planter base
    B((-.1, .3, .53), (1.4, .62, .06), 'soil')
    for i, x in enumerate((-.62, -.2, .25, .55)):
        S((x, .28, .72), (.16, .14, .15), 'leaf' if i % 2 else 'grass2', 0)
        S((x+.07, .16, .84), (.055,)*3, ('pink', 'amber', 'lavender', 'cream')[i], 0)
    L((-.55, .05, .45), (-.55, .05, 1.55), .055, .046, 'darkwood', 7)
    L((-.95, -.14, 1.62), (.75, -.14, 1.82), .052, .038, 'wood', 6)   # perch branch
    L((-.7, .05, 1.68), (-.95, -.18, 1.92), .026, .017, 'wood', 5)
    L((.45, .05, 1.78), (.72, -.14, 2.0), .024, .016, 'wood', 5)
    for x, y, z, c in ((-.98, -.22, 1.98, 'moss2'), (.74, -.18, 2.05, 'moss'),
                       (-.15, -.16, 1.86, 'moss2')):
        S((x, y, z), (.13, .1, .11), c, 0)
    # little striped market awning over the perch, open on every side
    L((.62, .42, .45), (.62, .42, 2.3), .045, .04, 'darkwood', 6)
    L((-.85, .42, .45), (-.85, .42, 2.18), .045, .04, 'darkwood', 6)
    for i in range(4):
        x = -.72 + i*.48
        B((x, .14, 2.42), (.5, 1.05, .05), 'amber' if i % 2 == 0 else 'cream',
          (math.radians(18), 0, 0))
    for sx in (-1, 1):                                        # open swing perch
        L((.18+sx*.24, -.14, 1.74), (.18+sx*.24, -.14, 1.18), .014, .014, 'rope', 4)
    L((-.1, -.14, 1.16), (.46, -.14, 1.16), .034, .03, 'wood', 6)
    S((.18, -.14, 1.25), (.21, .16, .09), 'pink', 0)           # cushion on the swing
    S((-.55, -.16, 1.72), (.24, .2, .1), 'lavender', 0)       # nest cushion on branch
    ring((-.55, -.16, 1.66), .24, .045, 'straw', maj=10, mnr=2)
    C((.72, -.62, .2), .26, .15, .18, 'teal', 10)             # berry dish
    for i in range(5):
        a = i*1.4
        S((.72+.11*math.cos(a), -.62+.11*math.sin(a), .34), (.058,)*3,
          'berry' if i % 2 else 'berry2', 0)
    C((-.05, -.72, .18), .22, .13, .16, 'slate', 10)          # water dish
    C((-.05, -.72, .27), .18, .18, .02, 'puddle', 10)
    pts = [(-.85+1.47*i/5, -.42, 2.2 - .2*math.sin(i/5*math.pi)) for i in range(6)]
    pennants(pts, ('pink', 'amber', 'teal2', 'cream'))
    lantern(-1.05, -.55, .72, .8)
    L((-1.05, -.55, .08), (-1.05, -.55, .44), .034, .03, 'darkwood', 6)
    crate(.95, .35, .1, .52, 'berry2', .1)

def lantern_string_market_poles():
    ground(3.7, 2.2)
    for sx in (-1, 1):
        L((sx*1.45, 0, .05), (sx*1.45, 0, 2.9), .07, .056, 'darkwood', 7)
        C((sx*1.45, 0, .14), .3, .23, .26, 'stone2', 8)
        B((sx*1.45, 0, 2.78), (.16, .95, .12), 'wood')        # crossarm
        S((sx*1.45, 0, 2.99), (.08,)*3, 'brass', 0)
        ring((sx*1.45, 0, 2.35), .095, .026, 'rope', maj=8, mnr=2)
        B((sx*1.45, -.62, .28), (.55, .42, .38), 'russet')
        S((sx*1.45, -.62, .6), (.26, .22, .2), 'leaf', 0)
        S((sx*1.45-.12, -.78, .72), (.07,)*3, 'pink' if sx < 0 else 'lavender', 0)
        S((sx*1.45+.14, -.8, .68), (.06,)*3, 'cream', 0)
    # two sagging strings of paper lanterns; the big amber one in the
    # middle of the front string is the chapter-ends-on-a-light lantern
    strings = [(-.38, 2.82, .52, 5), (.38, 2.82, .44, 3)]
    cols = ('amber', 'cream', 'teal2', 'pink', 'amber2')
    for si, (y, z0, sag, n) in enumerate(strings):
        pts = [(-1.45+2.9*i/8, y, z0 - sag*math.sin(i/8*math.pi)) for i in range(9)]
        for i in range(8):
            L(pts[i], pts[i+1], .014, .014, 'rope', 4)
        for k in range(n):
            t = (k+1)/(n+1)
            x = -1.45 + 2.9*t; z = z0 - sag*math.sin(t*math.pi)
            big = (si == 0 and k == 2)
            s = 1.35 if big else .92
            L((x, y, z), (x, y, z-.14*s), .013, .013, 'iron', 4)
            S((x, y, z-.34*s), (.2*s, .18*s, .21*s), 'amber' if big else cols[(k+si) % 5], 0)
            C((x, y, z-.15*s), .09*s, .07*s, .07*s, 'darkwood', 6)
            B((x, y, z-.72*s), (.05, .02, .3*s), 'russet' if big else 'amber')
    crate(-.95, -.72, .1, .6, 'pumpkin', .1)
    sack(.95, -.72, .1, 'canvas', .95)

PROPS = [('market_stall_canopy_crates', market_stall_canopy_crates, 'Market stall with striped teal/cream canopy, cloth-front counter, crates of peppers/pumpkins/dewberries, a loaf, sack, ground crate and hanging lanterns under a valance strip'),
         ('harvest_cart_wheelbarrow', harvest_cart_wheelbarrow, 'Harvest cart with big spoked wheels, slatted bed, handles and legs, loaded with pumpkins, wheat sheaves and a crate of greens'),
         ('dewberry_jam_stand', dewberry_jam_stand, 'Dewberry jam stand: two-tier shelves of jam jars with cloth lids and blank labels, berry basket, blank round sign, striped awning and lantern'),
         ('bell_pepper_garland_arch', bell_pepper_garland_arch, 'Arched market gateway strung with two sagging garlands of red/gold/green bell peppers, centre lantern and pepper planters'),
         ('rain_barrel_gutter_spout', rain_barrel_gutter_spout, 'Rain barrel under a slate eave: gutter trough with rainwater, downspout and drips, ripple ring, overflow tap, bucket, puddle and flower pots'),
         ('village_well_bucket', village_well_bucket, 'Village well with stone ring, slate pitched roof, winding roller and crank, rope-hung bucket of water, lantern and flower pots'),
         ('bread_oven_outdoor', bread_oven_outdoor, 'Outdoor bread oven: mossy stone dome, glowing arched mouth with loaves on the sill, chimney with gentle smoke, wood pile, peel, flour sacks and loaf table'),
         ('flower_cart_umbrella', flower_cart_umbrella, 'Flower cart with spoked wheels and layered russet/cream umbrella, four pots of blooms and a watering can'),
         ('notice_board_blank_ribbons', notice_board_blank_ribbons, 'Village notice board under a slate cap: pinned blank notes only (nothing written), festival ribbons on the corners, lantern and flower box'),
         ('harvest_scarecrow_friendly', harvest_scarecrow_friendly, 'Friendly harvest scarecrow with straw hat, rosy cheeks, patched shirt and scarf, straw hands, a small bird on one arm, crop rows and pumpkins'),
         ('chorling_market_perch', chorling_market_perch, 'Open Chorling market perch (branch, swing, nest cushion, berry and water dishes) under a little striped awning, never caged'),
         ('lantern_string_market_poles', lantern_string_market_poles, 'Pair of market poles with crossarms and two sagging strings of paper lanterns around one big amber lantern, planter boxes, a crate and a sack at the pole bases')]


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
kit, mat = 'chimecross_market', 'ChimecrossMarketVertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_chimecross_market.py',
         tri_budget=TRI_BUDGET, props=rows), indent=2) + '\n')
print('DONE', len(all_rows), flush=True)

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
    dict(kit=kit, generator='tools/build_chimecross_market.py',
         tri_budget=TRI_BUDGET, props=rows), indent=2) + '\n')
print('PACKED avg_bytes', sum(r['bytes'] for r in rows)//len(rows),
      'avg_tris', sum(r['tris'] for r in rows)//len(rows), flush=True)

if sheet_path:
    clear(); sheet_path.parent.mkdir(parents=True, exist_ok=True)
    for i, row in enumerate(all_rows):
        bpy.ops.import_scene.gltf(filepath=str(ROOT / 'art/models' / row['kit'] / (row['id'] + '.glb')))
        for ob in bpy.context.selected_objects:
            if ob.parent is None:
                ob.location = ((i % 4) * 5.6 - 8.4, -(i // 4) * 7.2 + 7.2, 0)
    bpy.ops.mesh.primitive_plane_add(size=80, location=(0, 0, -.01))
    pl = bpy.context.object; pm = bpy.data.materials.new('g'); pm.use_nodes = True
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.5, .56, .44, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.7, .78, .84, 1); sc.world = w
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
