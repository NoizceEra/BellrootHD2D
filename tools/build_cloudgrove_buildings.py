"""Cloudgrove solid buildings: houses and towers, each built at its exact game footprint as ONE vertex-coloured mesh.
Replaces the old stack of a scaled prop + loose door/window boxes. Origin: centre of the footprint at ground level, door on -Y (glTF +Z).
Run: python tools/run_blender.py tools/build_cloudgrove_buildings.py -- <repo> <dest> [<snapshot dir>]
"""
import sys, math, json, random
from pathlib import Path
args = sys.argv[sys.argv.index("--") + 1:]
REPO, DEST = Path(args[0]), Path(args[1])
SNAP = Path(args[2]) if len(args) > 2 else None
src = (REPO / "tools/build_lebellia_environment.py").read_text(encoding="utf8").split("rows=[]\njobs=")[0]
src = src.replace("Path(__file__).resolve().parents[1]", "Path(r'%s')" % REPO)
exec(src)
DEST.mkdir(parents=True, exist_ok=True)
OUT = DEST
random.seed(4410)
cream = 'f1e6c9'; plaster = 'e7d3b0'; trim = 'd9c9a3'; lapis = '426c9f'; roof2 = '35598c'; brass = 'd8b66d'; indigo = '374d78'
wood = '7a573b'; stone = 'c9ccd8'; stone2 = 'aeb3c4'; glass = 'ffe7a0'; frame = '5b4a6b'; ember = 'ffb060'; leaf = '5fa57a'; rose = 'f0a8bd'


def B(p,s,c,rot=(0,0,0)):return box(p,s,M(c),rot,bevel=0)


def f1(v):
    return ("%.1f" % v).replace(".", "p")


def mesh_obj(verts, faces, c):
    m = bpy.data.meshes.new('m'); m.from_pydata(verts, [], faces); m.update()
    o = bpy.data.objects.new('m', m); bpy.context.collection.objects.link(o); o.data.materials.append(M(c))
    return o


def hip_roof(w, d, z0, rise, over, c, c_under=None):
    X, Y = w / 2 + over, d / 2 + over
    a = max((w - d) / 2, 0.12)
    z1 = z0 + rise
    v = [(-X, -Y, z0), (X, -Y, z0), (X, Y, z0), (-X, Y, z0), (-a, 0, z1), (a, 0, z1)]
    mesh_obj(v, [(0, 1, 5, 4), (1, 2, 5), (2, 3, 4, 5), (3, 0, 4), (3, 2, 1, 0)], c)
    # lit eave trim and ridge cap
    B((0, -Y, z0 + .02), (2 * X + .1, .12, .12), brass); B((0, Y, z0 + .02), (2 * X + .1, .12, .12), brass)
    B((-X, 0, z0 + .02), (.12, 2 * Y, .12), brass); B((X, 0, z0 + .02), (.12, 2 * Y, .12), brass)
    B((0, 0, z1 + .03), (2 * a + .5, .2, .16), brass)
    S((-a - .25, 0, z1 + .03), (.12, .12, .12), brass); S((a + .25, 0, z1 + .03), (.12, .12, .12), brass)
    # shingle courses: darker ribbons laid on the two long slopes
    for k, t in enumerate([0.28, 0.52, 0.76]):
        zz = z0 + rise * t; yy = (Y - (Y) * t)
        B((0, -yy - .015, zz + .012), (2 * (X - (X - a) * t) - .1, .035, .06), roof2, (math.atan2(rise, Y) * -1 + 0, 0, 0))
        B((0, yy + .015, zz + .012), (2 * (X - (X - a) * t) - .1, .035, .06), roof2, (math.atan2(rise, Y), 0, 0))


def window(x, y, z, axis, sx=.62, sz=.8):
    """axis: -1 front(-Y) +1 back(+Y) ; 'L' -X ; 'R' +X"""
    if axis in (-1, 1):
        B((x, y + axis * .02, z), (sx + .2, .1, sz + .2), frame); B((x, y + axis * .05, z), (sx, .06, sz), glass)
        B((x, y + axis * .02, z), (.05, .12, sz), frame); B((x, y + axis * .02, z), (sx, .12, .05), frame)
        B((x, y + axis * .1, z - sz / 2 - .1), (sx + .34, .2, .08), trim)
    else:
        s = 1 if axis == 'R' else -1
        B((x + s * .02, y, z), (.1, sx + .2, sz + .2), frame); B((x + s * .05, y, z), (.06, sx, sz), glass)
        B((x + s * .02, y, z), (.12, .05, sz), frame); B((x + s * .02, y, z), (.12, sx, .05), frame)
        B((x + s * .1, y, z - sz / 2 - .1), (.2, sx + .34, .08), trim)


def house(w, d, h, wall):
    base = .22
    B((0, 0, base / 2), (w + .34, d + .34, base), stone2)                       # plinth
    B((0, 0, base + (h - base) / 2), (w, d, h - base), wall)                    # body
    for sx in (-1, 1):
        for sy in (-1, 1):
            B((sx * w / 2, sy * d / 2, base + (h - base) / 2), (.26, .26, h - base + .04), trim)   # corner pilasters
    B((0, 0, h - .08), (w + .24, d + .24, .16), brass)                          # cornice
    B((0, 0, h - .3), (w + .1, d + .1, .08), trim)
    tall = h > 4.3
    if tall:
        B((0, 0, h * .5), (w + .12, d + .12, .1), trim)                         # floor band
    # roof
    hip_roof(w, d, h + .02, max(1.0, d * .46), .42, lapis)
    # door with arch, steps, lanterns
    B((0, -d / 2 - .02, .22 + .95), (1.18, .1, 1.9), trim)
    C((0, -d / 2 - .02, .22 + 1.9), .59, .59, .1, trim, 14, (math.pi / 2, 0, 0))
    B((0, -d / 2 - .05, .22 + .8), (.84, .08, 1.6), wood)
    C((0, -d / 2 - .06, .22 + 1.6), .42, .42, .08, wood, 14, (math.pi / 2, 0, 0))
    B((0, -d / 2 - .1, .22 + .8), (.05, .1, 1.5), brass)
    S((.26, -d / 2 - .12, 1.0), (.05, .05, .05), brass)
    B((0, -d / 2 - .34, .09), (1.5, .56, .18), stone); B((0, -d / 2 - .2, .2), (1.2, .36, .08), stone2)
    for sx in (-1, 1):
        L((sx * .92, -d / 2 - .22, .0), (sx * .92, -d / 2 - .22, 1.15), .05, .04, wood)
        S((sx * .92, -d / 2 - .22, 1.3), (.13, .13, .17), 'cfe9ff'); S((sx * .92, -d / 2 - .22, 1.3), (.075, .075, .1), ember)
    # windows: front flanking the door, back, and both sides
    rows = [h * .62] if not tall else [1.7, h - 1.25]
    nfront = max(1, int((w - 1.6) / 2.4))
    xs = [(-1 if i % 2 == 0 else 1) * (1.1 + (i // 2) * 1.5) for i in range(nfront * 2)]
    xs = [x for x in xs if abs(x) < w / 2 - .5]
    for z in rows:
        for x in xs:
            window(x, -d / 2, z, -1)
        for x in ([-w * .27, 0, w * .27] if w > 5 else [-w * .22, w * .22]):
            window(x, d / 2, z, 1)
        for yy in ([0] if d < 3.8 else [-d * .2, d * .2]):
            window(w / 2, yy, z, 'R'); window(-w / 2, yy, z, 'L')
    if tall:  # the door has no upper window clash: add one above the door
        window(0, -d / 2, h - 1.25, -1, .7, .85)
    # portico for the grand ones
    if w >= 6.0:
        ex = -d / 2 - .55
        for sx in (-.34, -.12, .12, .34):
            C((sx * w, ex, base + (h - .5) / 2), .16, .18, h - .6, trim, 10); B((sx * w, ex, base + .08), (.44, .44, .16), stone); B((sx * w, ex, h - .32), (.4, .4, .12), brass)
        B((0, ex, h - .12), (w * .8, .62, .26), trim)
        verts = [(-w * .4, ex - .31, h + .02), (w * .4, ex - .31, h + .02), (0, ex - .31, h + .75), (-w * .4, ex + .31, h + .02), (w * .4, ex + .31, h + .02), (0, ex + .31, h + .75)]
        mesh_obj(verts, [(0, 1, 2), (4, 3, 5), (0, 2, 5, 3), (1, 4, 5, 2), (0, 3, 4, 1)], cream)
        B((0, ex - .33, h + .22), (.6, .06, .3), lapis)
        B((0, ex + 0.05, base - .04), (w * .86, 1.1, .12), stone)
    elif w < 4.6:  # small homes: chimney and a flower box
        B((w * .26, d * .2, h + .85), (.55, .55, 1.15), stone2); B((w * .26, d * .2, h + 1.46), (.68, .68, .12), brass)
        B((-w * .27, -d / 2 - .2, 1.3), (.9, .26, .22), wood)
        for i, x in enumerate([-.3, 0, .3]):
            S((-w * .27 + x, -d / 2 - .2, 1.5), (.14, .14, .18), [rose, leaf, rose][i])


def tower(h):
    n = 8
    C((0, 0, .18), 1.38, 1.4, .36, stone2, n)
    C((0, 0, .36 + (h - .36) / 2), 1.1, .92, h - .36, cream, n)
    for t in (.3, .62, .9):
        C((0, 0, h * t), 1.12 - .18 * t, 1.12 - .18 * t, .12, brass if t != .62 else trim, n)
    for k in range(4):                       # arrow slits and a door on each cardinal face
        a = k * math.pi / 2
        for t, hh in ((.46, .75), (.76, .7)):
            px, py = math.sin(a) * (1.06 - .15 * t), -math.cos(a) * (1.06 - .15 * t)
            B((px, py, h * t), (.3, .3, hh), frame, (0, 0, a)); B((px * 1.01, py * 1.01, h * t), (.14, .32, hh - .1), glass, (0, 0, a))
    B((0, -1.06, .72), (.72, .14, 1.28), trim); B((0, -1.1, .66), (.52, .12, 1.12), wood)
    C((0, -1.08, 1.3), .3, .3, .1, wood, 12, (math.pi / 2, 0, 0))
    C((0, 0, h + .12), 1.3, 1.06, .24, stone, n)                        # corbelled gallery
    C((0, 0, h + .3), 1.3, 1.3, .12, brass, n)
    for k in range(8):                                                   # merlons
        a = k * math.pi / 4 + math.pi / 8
        B((math.sin(a) * 1.18, -math.cos(a) * 1.18, h + .56), (.32, .2, .36), cream, (0, 0, a))
    C((0, 0, h + .5 + .1), 1.0, 1.0, .1, stone2, n)
    C((0, 0, h + .5 + 1.1), 1.2, .0, 2.0, lapis, n)                      # conical roof
    for k in range(8):
        a = k * math.pi / 4
        L((math.sin(a) * .15, -math.cos(a) * .15, h + 2.55), (math.sin(a) * .98, -math.cos(a) * .98, h + .78), .035, .025, roof2)
    C((0, 0, h + 2.7), .12, .12, .5, brass, 8); S((0, 0, h + 3.0), (.14, .14, .14), brass)
    B((.3, 0, h + 3.05), (.6, .03, .28), 'e86a8a')                       # pennant


houses = [  # (w, d, h, plaster?)
    (8.0, 3.4, 3.6, 0), (4.2, 3.0, 2.8, 0), (3.2, 2.6, 2.2, 1), (7.0, 3.4, 4.2, 0), (7.0, 3.4, 4.0, 0), (5.6, 3.0, 3.5, 0),
    (7.2, 3.6, 4.6, 0), (6.0, 3.6, 4.4, 0), (6.4, 3.6, 5.0, 0), (8.0, 4.5, 5.7, 0), (7.0, 3.6, 4.2, 0), (6.0, 3.2, 3.8, 0),
    (5.2, 3.0, 3.0, 0), (7.2, 4.0, 3.7, 0), (6.0, 3.0, 3.2, 0), (6.0, 3.0, 2.9, 1), (5.5, 3.0, 3.2, 0)]
towers = [6.0, 3.6, 4.2]
jobs = []
for (w, d, h, p) in houses:
    jobs.append(("bld_house_%s_%s_%s_%s" % (f1(w), f1(d), f1(h), "p" if p else "c"), lambda w=w, d=d, h=h, p=p: house(w, d, h, plaster if p else cream)))
for h in towers:
    jobs.append(("bld_tower_%s" % f1(h), lambda h=h: tower(h)))
rows = []
for id, fn in jobs:
    bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)
    fn(); rows.append(export_prop(id))
(OUT / 'manifest.json').write_text(json.dumps(rows, indent=2) + '\n')
print("BUILDINGS", len(rows), "tris", sum(r['triangles'] for r in rows), "max", max(r['triangles'] for r in rows), "bytes", sum(r['bytes'] for r in rows), flush=True)

# snapshot: render a few of the baked meshes for a visual check
if SNAP:
    SNAP.mkdir(parents=True, exist_ok=True)
    for id in ["bld_house_7p0_3p4_4p2_c", "bld_house_4p2_3p0_2p8_c", "bld_house_8p0_4p5_5p7_c", "bld_tower_6p0"]:
        bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)
        bpy.ops.import_scene.gltf(filepath=str(OUT / (id + ".glb")))
        for o in bpy.context.scene.objects:
            if o.type == 'MESH':
                for slot in o.material_slots:
                    nt = slot.material.node_tree
                    bs = nt.nodes['Principled BSDF']
        sc = bpy.context.scene
        sc.render.engine = 'BLENDER_EEVEE' if 'BLENDER_EEVEE' in [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties['engine'].enum_items] else sc.render.engine
        cam = bpy.data.objects.new('cam', bpy.data.cameras.new('cam')); sc.collection.objects.link(cam); sc.camera = cam
        cam.location = (7.5, -10.5, 6.0); cam.rotation_euler = (math.radians(65), 0, math.radians(35))
        cam.data.lens = 38
        sun = bpy.data.objects.new('sun', bpy.data.lights.new('sun', 'SUN')); sc.collection.objects.link(sun)
        sun.rotation_euler = (math.radians(50), math.radians(10), math.radians(25)); sun.data.energy = 3.5
        sc.world = bpy.data.worlds.new('w'); sc.world.color = (.75, .85, 1.0)
        sc.render.resolution_x = 640; sc.render.resolution_y = 480
        sc.render.filepath = str(SNAP / (id + ".png")); bpy.ops.render.render(write_still=True)
    print("SNAPSHOTS", SNAP, flush=True)
