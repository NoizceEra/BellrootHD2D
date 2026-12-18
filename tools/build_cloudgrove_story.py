"""Cloudgrove story kit. Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_cloudgrove_story.py -- [--sheet /abs/sheet.png]
Writes art/models/cloudgrove_story/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE vertex-colour material.
Lore (Ch II Cloudgrove): owls, sky ferry, stuck skyway, tie/free choice, owl confession,
ring-of-ears seal (Court of Listeners clue, small oddity; Listener never shown/defined),
archive roosts, stability vs freedom, cozy; Chorlings never caged; no mystery answered.
Distinct from existing art/models/cloudgrove_wave2/ decor kit (no shared ids).
"""
import bpy, bmesh, math, json, sys, random
from pathlib import Path
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[1]
args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
sheet_path = Path(args[args.index("--sheet") + 1]) if "--sheet" in args else None
TRI_BUDGET = 1500
random.seed(2113)
PAL = dict(cloud='f4ecd8', cloud2='dfeaf2', cloudblue='b8d0e4', sky='8fb4d8', dusk='6a5a8c',
           dusk2='4c4070', violet='8a6aa8', brass='b08a4c', brass2='d8b45c', owlbrown='7a5638',
           owldark='523822', owlcream='f0e0c0', amber='f0a83c', amber2='ffcf7a', teal='2f8a7a',
           teal2='57b8a4', red='c45c4c', red2='e08868', wood='6b4a30', darkwood='4c3420',
           palewood='a8885c', stone='8a90a0', darkstone='5c6274', paper='f8f2dc', cream='f0e8d0',
           iron='4c5258', rope='c8a86a', ink='3c3060')

def lin(h):
    c = PAL.get(h, h)
    return tuple(((int(c[i:i+2], 16)/255) ** 2.2) for i in (0, 2, 4)) + (1.0,)

def paint(o, c):
    me = o.data
    attr = me.color_attributes.get('Col') or me.color_attributes.new(name='Col', type='FLOAT_COLOR', domain='CORNER')
    for d in attr.data: d.color = lin(c)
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

def rnd(a, b): return random.uniform(a, b)

def cloud_base(r=1.0, n=6, z=0.16):
    S((0, 0, z), (r, r*0.82, z), 'cloud', 1)
    for i in range(n):
        a = i*math.tau/n + rnd(-.2, .2)
        S((r*.72*math.cos(a), r*.6*math.sin(a), z*.8), (r*.42, r*.36, z*.8), 'cloud2' if i % 2 else 'cloud', 0)
    S((r*.3, -r*.3, z*1.5), (r*.4, r*.32, z*.7), 'cloud', 0)

def lantern(cx, cy, cz, r=0.16):
    S((cx, cy, cz), (r, r*0.92, r*1.18), 'amber', 1)
    ring((cx, cy, cz+r*1.12), r*0.62, .018, 'brass', maj=7, mnr=3)
    ring((cx, cy, cz-r*1.12), r*0.62, .018, 'brass', maj=7, mnr=3)
    S((cx, cy, cz), (r*0.45, r*0.4, r*0.55), 'amber2', 0)

def owl(cx, cy, base, s=1.0, body='owlbrown'):
    S((cx, cy, base+.34*s), (.27*s, .23*s, .36*s), body, 1)
    S((cx, cy-.15*s, base+.3*s), (.18*s, .1*s, .27*s), 'owlcream', 1)
    S((cx, cy-.04*s, base+.72*s), (.25*s, .21*s, .22*s), body, 1)
    S((cx, cy-.17*s, base+.72*s), (.19*s, .08*s, .17*s), 'owlcream', 1)
    for sx in (-1, 1):
        C((cx+sx*.17*s, cy, base+.96*s), .07*s, .01*s, .2*s, 'owldark', 5, (0, sx*-.35, 0))
        S((cx+sx*.09*s, cy-.24*s, base+.76*s), (.055*s, .03*s, .055*s), 'ink', 0)
        S((cx+sx*.09*s, cy-.265*s, base+.79*s), (.02*s,)*3, 'amber2', 0)
        S((cx+sx*.27*s, cy-.02*s, base+.38*s), (.09*s, .17*s, .3*s), 'owldark', 0)
        L((cx+sx*.1*s, cy-.12*s, base+.02*s), (cx+sx*.1*s, cy-.24*s, base+.01*s), .025*s, .02*s, 'brass2', 4)
    C((cx, cy-.26*s, base+.66*s), .045*s, .005*s, .1*s, 'amber', 5, (math.pi/2, 0, 0))

def scroll(cx, cy, cz, length=.5, r=.06, col='paper', rotz=0):
    L((cx-length/2*math.cos(rotz), cy-length/2*math.sin(rotz), cz),
      (cx+length/2*math.cos(rotz), cy+length/2*math.sin(rotz), cz), r, r, col, 7)
    ring((cx, cy, cz), r*1.05, .014, 'red', rot=(0, math.pi/2, rotz), maj=7, mnr=3)

def planks(cx, cy, w=1.8, d=1.0, z=0.3):
    for i in range(5):
        B((cx, cy-d/2+(i+.5)*d/5, z), (w, d/5-.03, .09), 'palewood' if i % 2 else 'wood')

def sky_ferry_dock():
    cloud_base(1.25, 7)
    planks(0, 0, 2.2, 1.25, .34)
    for x in (-0.95, 0.95):
        L((x, -.45, .3), (x, -.45, 1.15), .06, .05, 'darkwood', 7)
        ring((x, -.45, .95), .1, .028, 'rope', maj=8, mnr=3)
        S((x, -.45, 1.2), (.07,)*3, 'brass', 0)
    L((-0.85, .4, .3), (-0.85, .4, 2.3), .065, .05, 'darkwood', 7)
    L((0.85, .4, .3), (0.85, .4, 2.3), .065, .05, 'darkwood', 7)
    L((-0.95, .4, 2.3), (0.95, .4, 2.3), .055, .055, 'wood', 6)
    ring((0, .4, 2.3), .13, .035, 'brass', rot=(0, math.pi/2, 0), maj=9, mnr=3)
    for sx in (-1, 1):
        L((0, .4, 2.22), (sx*.42, .15, 1.55), .018, .018, 'rope', 4)
    C((0, .15, 1.32), .52, .38, .42, 'palewood', 9)
    ring((0, .15, 1.53), .52, .04, 'darkwood', maj=11, mnr=3)
    B((0, .15, 1.56), (.8, .5, .07), 'teal')
    owl(0.22, .28, 1.56, .55)
    lantern(-0.85, .12, 1.95, .14); lantern(0.85, .12, 1.95, .14)
    poly([(-0.85, .4, 2.3), (-0.3, .4, 2.18), (-0.85, .4, 2.02)], 'teal2', thick=.025)
    scroll(-0.7, -.35, .45, .55, .055); B((0.68, -.3, .52), (.42, .36, .3), 'wood')

def skyway_pylon():
    cloud_base(1.05, 6)
    C((0, 0, .95), .55, .34, 1.7, 'stone', 8)
    C((0, 0, .32), .72, .6, .3, 'darkstone', 8)
    for z in (.75, 1.35, 1.85):
        ring((0, 0, z), .5-(z-.75)*.14, .045, 'brass', maj=10, mnr=3)
    B((0, 0, 2.02), (.95, .34, .2), 'darkwood')
    for sx in (-1, 1):
        ring((sx*.38, 0, 1.82), .14, .04, 'brass', rot=(0, math.pi/2, 0), maj=9, mnr=3)
    L((-1.5, 0, 2.35), (-.38, 0, 1.95), .022, .022, 'iron', 5)
    L((.38, 0, 1.95), (1.5, 0, 2.35), .022, .022, 'iron', 5)
    pts = [(-1.5, -.28, 1.55), (-.75, -.3, 1.18), (0, -.3, 1.05), (.75, -.3, 1.18), (1.5, -.28, 1.55)]
    for a, b in zip(pts, pts[1:]): L(a, b, .02, .02, 'rope', 5)
    B((0.55, -.42, 1.28), (.62, .42, .38), 'teal', (0, .16, .1))
    B((0.55, -.65, 1.28), (.5, .04, .26), 'cream', (0, .16, .1))
    ring((0.55, -.3, 1.56), .11, .032, 'iron', rot=(0, math.pi/2, .16), maj=8, mnr=3)
    B((-0.62, -.55, .42), (.5, .32, .26), 'red'); B((-0.62, -.55, .58), (.54, .36, .07), 'darkwood')
    lantern(0, -.42, 2.28, .13)
    S((0, 0, 2.24), (.1, .09, .12), 'dusk', 0)

def archive_roost_shelf():
    cloud_base(1.15, 6)
    for x in (-0.85, 0.85):
        B((x, .25, 1.15), (.12, .55, 2.0), 'darkwood')
    B((0, .48, 1.15), (1.85, .08, 2.05), 'wood')
    C((0, .25, 2.32), 1.15, .12, .42, 'dusk', 4, (0, 0, math.pi/4))
    cols = ['red', 'teal', 'dusk', 'brass2', 'violet', 'teal2']
    for si, z in enumerate((.45, 1.05, 1.65)):
        B((0, .22, z), (1.7, .5, .08), 'palewood')
        for i in range(6):
            x = -.68 + i*.27
            if (i + si) % 3 == 2:
                scroll(x, .12, z+.16, .34, .055, 'paper', math.pi/2)
            else:
                B((x, .18, z+.24), (.17, .3, .4), cols[(i+si*2) % 6], (0, 0, rnd(-.05, .05)))
                B((x, .02, z+.24), (.18, .04, .3), 'paper')
    for sx in (-1, 1):
        L((.55+sx*.18, -.62, .15), (.55+sx*.18, -.05, 1.75), .035, .03, 'wood', 6)
    for i in range(4):
        t = i/3; L((.37, -.62+.57*t, .45+1.15*t), (.73, -.62+.57*t, .45+1.15*t), .025, .025, 'palewood', 5)
    owl(-1.0, -.55, .28, .72)
    lantern(0.78, -.28, 1.95, .12)

def seal_stamp_desk():
    cloud_base(1.05, 6)
    planks(0, 0, 1.9, 1.1, .3)
    for x in (-0.75, 0.75):
        for y in (-0.3, 0.3): L((x, y, .32), (x, y, .88), .055, .05, 'darkwood', 6)
    B((0, 0, .94), (1.8, .95, .1), 'wood')
    B((-0.15, -0.05, 1.02), (.95, .68, .035), 'paper', (0, 0, .04))
    for i in range(3):
        B((-0.32, -0.24+i*.15, 1.045), (.55, .035, .012), 'dusk', (0, 0, .04))
    ring((0.22, 0.14, 1.05), .15, .028, 'violet', maj=14, mnr=4)
    for i in range(8):
        a = i*math.tau/8
        S((0.22+.19*math.cos(a), 0.14+.19*math.sin(a), 1.055), (.045, .045, .03), 'violet', 0)
    S((0.22, 0.14, 1.05), (.05, .05, .025), 'dusk', 0)
    C((0.62, -0.28, 1.06), .17, .17, .09, 'brass', 12)
    ring((0.62, -0.28, 1.115), .12, .02, 'violet', maj=12, mnr=3)
    C((0.62, -0.28, 1.2), .05, .085, .2, 'darkwood', 8)
    S((0.62, -0.28, 1.34), (.085, .08, .09), 'owlbrown', 0)
    C((-0.68, 0.28, 1.07), .09, .07, .16, 'ink', 8)
    L((-0.68, .28, 1.14), (-0.45, .05, 1.34), .014, .004, 'cream', 4)
    scroll(-0.62, -0.32, 1.06, .5, .05)
    lantern(0.72, 0.34, 1.32, .12)
    L((0.72, .38, .98), (0.72, .34, 1.5), .022, .018, 'darkwood', 5)

def tie_free_banner_post():
    cloud_base(.95, 6)
    L((0, 0, .1), (0, 0, 2.5), .065, .05, 'darkwood', 7)
    C((0, 0, .24), .34, .27, .26, 'darkstone', 8)
    L((-0.95, 0, 2.38), (0.95, 0, 2.38), .045, .045, 'wood', 6)
    S((0, 0, 2.58), (.08,)*3, 'brass', 0)
    L((-0.8, 0, .35), (-0.8, 0, 2.38), .04, .035, 'darkwood', 6)
    C((-0.8, 0, 1.62), .17, .15, 1.35, 'teal', 9)
    for z in (1.05, 1.45, 1.85, 2.2):
        ring((-0.8, 0, z), .175, .03, 'rope', maj=9, mnr=3)
    poly([(-0.95, -.16, 2.3), (-0.65, -.16, 2.3), (-0.8, -.16, 2.02)], 'teal2', thick=.02)
    poly([(0.12, 0, 2.36), (0.55, -.06, 2.42), (0.98, -.02, 2.28), (0.95, -.02, 1.82),
          (0.52, -.08, 1.94), (0.12, 0, 1.86)], 'red', thick=.03)
    poly([(0.12, -.03, 2.2), (0.5, -.1, 2.26), (0.9, -.05, 2.12), (0.88, -.05, 1.98),
          (0.5, -.12, 2.06), (0.12, -.03, 2.02)], 'red2', thick=.02)
    for x, z in ((0.95, 1.82), (0.7, 1.86)):
        L((x, -.04, z), (x+.14, -.1, z-.34), .02, .006, 'amber2', 4)
    ring((-0.35, -.5, .36), .17, .045, 'rope', maj=10, mnr=4)
    ring((-0.35, -.5, .46), .14, .04, 'rope', maj=10, mnr=4)
    lantern(0.42, -.42, .62, .13)
    L((0.42, -.42, .15), (0.42, -.42, .82), .03, .026, 'darkwood', 5)

def owl_perch_cluster():
    cloud_base(1.2, 7)
    L((-0.75, .3, .15), (-0.6, .25, 1.5), .07, .05, 'darkwood', 7)
    L((0.8, .35, .15), (0.62, .3, 1.75), .07, .05, 'darkwood', 7)
    L((-0.85, .22, 1.28), (0.75, .28, 1.52), .05, .045, 'wood', 6)
    L((-0.6, .25, .85), (0.15, -.15, 1.02), .04, .035, 'wood', 6)
    owl(-0.45, .2, 1.38, .95)
    owl(0.38, .24, 1.5, .72, 'owldark')
    owl(-0.12, -.18, 1.06, .5)
    C((0.62, -.32, .62), .3, .2, .22, 'rope', 9)
    ring((0.62, -.32, .74), .29, .045, 'palewood', maj=10, mnr=3)
    S((0.54, -.36, .78), (.09, .08, .11), 'cloud2', 0); S((0.72, -.28, .78), (.09, .08, .11), 'cream', 0)
    L((0.62, -.32, .15), (0.62, -.32, .55), .045, .04, 'darkwood', 6)
    for x, y, z in ((-0.85, -.45, .42), (0.95, -.3, .5), (-0.2, -.7, .38)):
        S((x, y, z), (.09, .08, .1), 'violet', 0)
    lantern(-0.88, -.28, 1.02, .12)
    L((-0.75, .05, 1.2), (-0.88, -.28, 1.18), .018, .018, 'rope', 4)

def cloud_anchor_rock():
    C((0, 0, .55), .95, .42, 1.1, 'stone', 8)
    C((0, 0, 1.28), .42, .68, .4, 'darkstone', 8)
    cloud_base(1.3, 7, .2)
    S((0, 0, 1.56), (.72, .6, .18), 'cloud', 1)
    L((0, -.1, 1.45), (0, -.1, 2.75), .07, .06, 'brass', 7)
    L((-0.42, -.1, 2.5), (0.42, -.1, 2.5), .045, .045, 'brass', 6)
    ring((0, -.1, 2.92), .16, .04, 'brass2', maj=11, mnr=4)
    L((-0.62, -.1, 1.95), (0, -.1, 1.5), .055, .07, 'brass', 6)
    L((0.62, -.1, 1.95), (0, -.1, 1.5), .055, .07, 'brass', 6)
    for sx in (-1, 1):
        C((sx*.66, -.1, 2.02), .14, .02, .3, 'brass2', 5, (0, sx*-.7, 0))
        L((sx*.4, -.1, 2.48), (sx*1.05, -.55, .42), .022, .022, 'rope', 5)
        C((sx*1.05, -.55, .34), .12, .09, .22, 'darkwood', 7)
    lantern(0.55, .35, 1.95, .13)
    L((0.3, .2, 1.6), (0.55, .35, 2.12), .025, .02, 'darkwood', 5)
    owl(-0.48, .32, 1.66, .58)

def feather_post_box():
    cloud_base(.9, 6)
    L((0, .15, .12), (0, .15, .85), .07, .06, 'darkwood', 7)
    C((0, .15, .26), .32, .26, .24, 'darkstone', 8)
    B((0, 0, 1.28), (.85, .62, .9), 'dusk')
    C((0, 0, 1.92), .68, .08, .4, 'dusk2', 4, (0, 0, math.pi/4))
    B((0, -.33, 1.48), (.56, .05, .09), 'ink')
    B((0.1, -.37, 1.56), (.4, .03, .26), 'paper', (.12, 0, .06))
    ring((0.1, -.4, 1.6), .07, .016, 'violet', rot=(math.pi/2, 0, 0), maj=9, mnr=3)
    B((0, -.33, 1.05), (.5, .05, .34), 'brass2')
    S((0, -.37, 1.05), (.09, .03, .09), 'dusk', 0)
    L((0, .05, 2.05), (0.16, .05, 2.95), .03, .014, 'owldark', 5)
    for i in range(5):
        t = i/4; z = 2.32 + t*.55; w = .4*(1-t*.4)
        B((0.06+t*.12+w/2, .02, z), (w, .025, .17), 'owlcream', (0, -.55, 0))
        B((0.06+t*.12-w/2, .02, z), (w, .025, .17), 'cloudblue', (0, .55, 0))
    scroll(-0.55, -.45, .42, .5, .055); scroll(0.58, -.4, .4, .44, .05, 'cream', .5)
    lantern(-0.62, .3, 1.15, .12)
    L((-0.4, .2, 1.3), (-0.62, .3, 1.32), .02, .02, 'darkwood', 5)

def sky_lantern_post():
    cloud_base(.95, 6)
    pts = [(0, .15, .12), (0, .15, 1.1), (.06, .12, 1.95), (.3, .08, 2.5), (.68, .05, 2.72)]
    for a, b in zip(pts, pts[1:]): L(a, b, .06, .045, 'darkwood', 7)
    C((0, .15, .26), .36, .29, .26, 'darkstone', 8)
    ring((0, .15, .72), .13, .032, 'brass', maj=9, mnr=3)
    L((.68, .05, 2.72), (.68, .05, 2.5), .014, .014, 'rope', 4)
    lantern(.68, .05, 2.18, .27)
    poly([(.68, -.2, 1.92), (.5, -.2, 1.55), (.68, -.2, 1.66), (.86, -.2, 1.55)], 'red', thick=.02)
    L((0, .15, 1.55), (-0.5, .02, 1.68), .035, .03, 'darkwood', 5)
    lantern(-0.52, .02, 1.4, .15)
    for x, col in ((.3, 'teal2'), (.48, 'amber2')):
        L((x, .02, 2.52), (x-.18, -.06, 2.05), .022, .007, col, 4)
    for i, x in enumerate((-.18, 0, .18)):
        L((x, .1, 2.0), (x, .1, 1.82-i*.05), .01, .01, 'rope', 4)
        C((x, .1, 1.74-i*.05), .07, .04, .13, 'brass', 8)
    owl(-0.55, -.5, .34, .6)

def rope_bridge_anchor():
    cloud_base(1.2, 7)
    for x in (-0.72, 0.72):
        L((x, .35, .15), (x, .35, 1.7), .085, .07, 'darkwood', 8)
        C((x, .35, .3), .3, .24, .28, 'darkstone', 8)
        ring((x, .35, 1.45), .13, .035, 'brass', maj=9, mnr=3)
        ring((x, .35, .62), .15, .04, 'rope', maj=9, mnr=4)
        S((x, .35, 1.78), (.09,)*3, 'brass2', 0)
    L((-0.72, .35, 1.58), (0.72, .35, 1.58), .04, .04, 'wood', 6)
    for i in range(6):
        t = i/5; y = .3 - t*.95; z = .8 - .24*math.sin(t*math.pi*.7)
        B((0, y, z), (1.15, .16, .06), 'palewood' if i % 2 else 'wood', (0.1, 0, 0))
    for sx in (-1, 1):
        pts = [(sx*.72, .35, 1.45), (sx*.6, -.12, 1.12), (sx*.6, -.68, 1.02)]
        for a, b in zip(pts, pts[1:]): L(a, b, .026, .026, 'rope', 5)
        L((sx*.6, -.12, 1.12), (sx*.55, -.12, .68), .016, .016, 'rope', 4)
    lantern(0, .35, 1.32, .14)
    scroll(0.95, -.5, .42, .46, .05, 'paper', .4)

def wind_sail_cart():
    cloud_base(1.2, 7)
    B((0, 0, .72), (1.7, .95, .14), 'wood')
    for sx in (-1, 1):
        B((sx*.82, 0, .98), (.08, .95, .42), 'darkwood')
        ring((sx*.62, -.52, .48), .4, .07, 'darkwood', rot=(math.pi/2, 0, 0), maj=12, mnr=4)
        ring((sx*.62, .52, .48), .4, .07, 'darkwood', rot=(math.pi/2, 0, 0), maj=12, mnr=4)
        S((sx*.62, -.56, .48), (.1, .06, .1), 'brass', 0); S((sx*.62, .56, .48), (.1, .06, .1), 'brass', 0)
    L((-0.62, 0, .48), (0.62, 0, .48), .045, .045, 'iron', 6)
    L((-0.15, .1, .75), (-0.15, .1, 2.85), .05, .04, 'darkwood', 7)
    poly([(-0.12, .06, 2.8), (0.85, -.02, 2.45), (0.78, -.02, 1.55), (-0.12, .06, 1.35)], 'teal', thick=.035)
    poly([(-0.1, .0, 2.35), (0.8, -.08, 2.08), (0.79, -.08, 1.85), (-0.1, 0, 1.95)], 'cream', thick=.02)
    L((-0.15, .1, 1.32), (0.8, .02, 1.5), .035, .03, 'wood', 6)
    poly([(-0.15, .1, 2.88), (0.42, .1, 2.78), (-0.15, .1, 2.66)], 'red', thick=.02)
    B((-0.55, -.18, 1.02), (.55, .5, .45), 'palewood'); B((0.45, .22, .98), (.5, .45, .38), 'wood')
    scroll(-0.55, -.18, 1.32, .5, .055); scroll(0.45, .22, 1.24, .44, .05, 'cream', .4)
    owl(0.62, -.3, .82, .58)
    lantern(-0.82, -.42, 1.35, .12)

def chorling_cloud_perch():
    cloud_base(1.25, 8, .22)
    S((0, .1, .55), (.66, .52, .38), 'cloud', 1)
    S((0, .2, .95), (.4, .32, .3), 'cloud2', 1)
    S((-0.55, -.25, .48), (.42, .34, .24), 'cloud2', 1)
    S((0.58, -.2, .46), (.4, .33, .23), 'cloud', 1)
    pts = [(-0.7, .35, .45), (-0.45, .3, 1.05), (0, .25, 1.3), (0.5, .3, 1.12)]
    for a, b in zip(pts, pts[1:]): L(a, b, .065, .05, 'darkwood', 7)
    C((0, .18, 1.34), .34, .24, .18, 'rope', 10)
    ring((0, .18, 1.44), .33, .04, 'teal2', maj=11, mnr=3)
    S((0, .18, 1.46), (.24, .2, .07), 'owlcream', 1)
    L((0.5, .3, 1.12), (0.62, .18, .92), .012, .012, 'rope', 4)
    C((0.62, .18, .84), .09, .05, .15, 'brass', 9)
    S((0.62, .18, .74), (.035,)*3, 'darkwood', 0)
    for x, col in ((-0.45, 'red2'), (-0.3, 'teal2')):
        L((x, .26, 1.12), (x-.12, .12, .78), .02, .006, col, 4)
    for x, y, z in ((-0.35, -.42, .68), (-0.2, -.55, .62), (0.42, -.48, .64)):
        S((x, y, z), (.06,)*3, 'violet', 0)
    for x, y, z in ((-0.55, -.1, 1.25), (0.55, -.25, 1.5), (0.1, -.55, 1.75), (-0.15, .45, 1.65)):
        S((x, y, z), (.042,)*3, 'amber2', 0)
    lantern(0.78, .42, .85, .13)
    L((0.78, .42, .4), (0.78, .42, 1.02), .028, .024, 'darkwood', 5)

PROPS = [('sky_ferry_dock', sky_ferry_dock, 'Sky ferry dock: gondola basket, ferryman owl, mooring posts on cloud'),
         ('skyway_pylon', skyway_pylon, 'Stuck skyway pylon: one cable taut, one slack, jammed tilted pulley cart'),
         ('archive_roost_shelf', archive_roost_shelf, 'Archive roost shelf: scrolls, ledgers, ladder, roosting archive owl'),
         ('seal_stamp_desk', seal_stamp_desk, 'Seal-stamp desk: ring-of-ears violet wax seal clue, brass stamp, letter'),
         ('tie_free_banner_post', tie_free_banner_post, 'Tie/free banner post: bound teal banner vs free-flying red banner'),
         ('owl_perch_cluster', owl_perch_cluster, 'Owl perch cluster: three owls and owlet on branches, nest with eggs'),
         ('cloud_anchor_rock', cloud_anchor_rock, 'Cloud anchor rock: brass anchor mooring a sky island, owl lookout'),
         ('feather_post_box', feather_post_box, 'Feather post box: violet owl-post box, sealed letter, feather crest'),
         ('sky_lantern_post', sky_lantern_post, 'Sky lantern post: great amber lantern, chime bells, ribbons, owl'),
         ('rope_bridge_anchor', rope_bridge_anchor, 'Rope bridge anchor: twin posts, sagging plank deck setting out'),
         ('wind_sail_cart', wind_sail_cart, 'Wind sail cart: teal sail cart with scrolls and cart-owl'),
         ('chorling_cloud_perch', chorling_cloud_perch, 'Chorling cloud perch: open nest cup on cloud, bell and berries, never caged')]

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
kit, mat = 'cloudgrove_story', 'CloudgroveStoryVertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_cloudgrove_story.py',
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
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.32, .38, .52, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.72, .78, .88, 1); sc.world = w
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
