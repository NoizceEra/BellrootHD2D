"""Bellroot set pieces.  blender -b --factory-startup -P tools/build_bellroot.py  ->  art/models/*.glb"""
import bpy, math, os, random
from mathutils import Vector

OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "art", "models")
random.seed(7)

def mat(name, rgb, rough=0.85, glow=0.0):
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    lin = tuple((c / 255) ** 2.2 for c in rgb) + (1,)
    b.inputs["Base Color"].default_value = lin
    b.inputs["Roughness"].default_value = rough
    if glow:
        b.inputs["Emission Color"].default_value = lin
        b.inputs["Emission Strength"].default_value = glow
    return m

def finish(o, m, bevel=0.0):
    o.data.materials.append(m)
    if bevel:
        mod = o.modifiers.new("b", "BEVEL")
        mod.width, mod.segments = bevel, 1
    return o

def box(p, s, m, rot=(0, 0, 0), bevel=0.04):
    bpy.ops.mesh.primitive_cube_add(size=1, location=p, rotation=rot)
    o = bpy.context.object
    o.scale = s
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return finish(o, m, bevel)

def cone(p, r1, r2, h, m, sides=8, rot=(0, 0, 0), bevel=0.02, cap="both"):
    # cap as in build_art.py: "top" strips underside, "none" both.
    bpy.ops.mesh.primitive_cone_add(vertices=sides, radius1=r1, radius2=r2, depth=h, location=p, rotation=rot)
    o = bpy.context.object
    if cap != "both":
        import bmesh
        bm = bmesh.new(); bm.from_mesh(o.data)
        drop = [f for f in bm.faces if abs(f.normal.z) > 0.99
                and (cap == "none" or f.calc_center_median().z < 0)]
        bmesh.ops.delete(bm, geom=drop, context="FACES_ONLY")
        bm.to_mesh(o.data); bm.free()
    return finish(o, m, bevel)

def ball(p, s, m, detail=2):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=detail, radius=1, location=p)
    o = bpy.context.object
    o.scale = s
    return finish(o, m)

def limb(a, b, r1, r2, m, sides=6, cap="both"):
    a, b = Vector(a), Vector(b)
    d = b - a
    o = cone((a + b) / 2, r1, r2, d.length, m, sides, bevel=0, cap=cap)
    o.rotation_euler = d.to_track_quat("Z", "Y").to_euler()
    return o

def export(name):
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, name + ".glb"), export_format="GLB", export_apply=True)
    print("exported", name, len(bpy.data.objects), "objects")
    bpy.ops.wm.read_factory_settings(use_empty=True)

# Z is up in Blender, -Y faces the game camera.
bpy.ops.wm.read_factory_settings(use_empty=True)


def wood():
    return mat("wood", (122, 82, 50)), mat("wood_dark", (80, 54, 38))

def torus(p, R, r, m, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_torus_add(major_radius=R, minor_radius=r, major_segments=18, minor_segments=6, location=p, rotation=rot)
    return finish(bpy.context.object, m)

def waterwheel():
    """Spins around its Y axis, centred on the origin."""
    w, d = wood()
    iron = mat("iron", (92, 96, 112), 0.45)
    for y in (-0.38, 0.38):
        torus((0, y, 0), 1.55, 0.09, d, (math.pi / 2, 0, 0))
        torus((0, y, 0), 0.5, 0.06, iron, (math.pi / 2, 0, 0))
        for i in range(8):
            a = i * math.tau / 8
            limb((0, y, 0), (math.cos(a) * 1.55, y, math.sin(a) * 1.55), 0.07, 0.07, w)
    for i in range(14):
        a = i * math.tau / 14
        box((math.cos(a) * 1.72, 0, math.sin(a) * 1.72), (0.38, 0.94, 0.08), w, (0, -a, 0), 0.02)
    cone((0, 0, 0), 0.22, 0.22, 1.25, iron, 10, (math.pi / 2, 0, 0))
    export("waterwheel")

def bell_shape(p, s, m, trim):
    x, y, z = p
    cone((x, y, z), 0.5 * s, 0.28 * s, 0.7 * s, m, 14)
    ball((x, y, z + 0.34 * s), (0.28 * s, 0.28 * s, 0.2 * s), m)
    torus((x, y, z - 0.33 * s), 0.5 * s, 0.05 * s, trim)
    torus((x, y, z + 0.6 * s), 0.1 * s, 0.035 * s, trim, (math.pi / 2, 0, 0))
    ball((x, y, z - 0.42 * s), (0.12 * s, 0.12 * s, 0.14 * s), trim)

def bell_post():
    w, d = wood()
    brass, trim = mat("brass", (222, 170, 62), 0.3), mat("trim", (150, 104, 40), 0.35)
    stone, leaf = mat("stone", (140, 138, 150)), mat("leaf", (96, 150, 66))
    cone((0, 0, 0.12), 0.85, 0.75, 0.24, stone, 8)
    for x in (-0.72, 0.72):
        limb((x, 0, 0.2), (x * 0.9, 0, 2.25), 0.12, 0.09, w)
        ball((x * 0.9, 0, 2.32), (0.14, 0.14, 0.14), d, 1)
    box((0, 0, 2.15), (1.7, 0.18, 0.18), d)
    bell_shape((0, 0, 1.4), 0.95, brass, trim)
    limb((0, 0, 1.98), (0, 0, 2.1), 0.04, 0.04, trim)
    for i in range(9):
        a = -0.8 + i * 0.2
        ball((a, random.uniform(-0.1, 0.1), 2.27), (0.13, 0.1, 0.06), leaf, 1)
    export("bell_post")

def bell_tower():
    stone, dark = mat("stone", (176, 160, 138)), mat("dark", (112, 98, 90))
    roof, w = mat("roof", (168, 74, 56)), mat("wood", (112, 76, 50))
    brass, trim = mat("brass", (188, 136, 60), 0.4), mat("trim", (118, 82, 38), 0.4)
    moss = mat("moss", (140, 120, 62))
    box((0, 0, 0.2), (3.6, 3.0, 0.4), dark)
    for x in (-1.35, 1.35):
        for y in (-1.05, 1.05):
            for i in range(11):
                box((x + random.uniform(-0.04, 0.04), y, 0.65 + i * 0.48), (0.6, 0.6, 0.46), stone if i % 3 else dark)
    box((0, 1.15, 2.2), (2.2, 0.35, 3.6), stone)                     # back wall
    box((0, -1.12, 0.12), (1.6, 0.9, 0.2), stone)                    # step
    box((0, 0.95, 1.2), (1.0, 0.1, 1.9), mat("door", (44, 32, 32)))
    box((0, 0, 4.2), (3.5, 2.9, 0.35), w)
    bell_shape((0, -0.35, 5.15), 1.35, brass, trim)
    box((0, -0.35, 6.15), (2.9, 0.22, 0.22), w)
    box((0, 0, 6.35), (3.6, 3.0, 0.25), w)
    cone((0, 0, 7.5), 2.75, 0.12, 2.1, roof, 4, (0, 0, math.pi / 4))
    ball((0, 0, 8.65), (0.2, 0.2, 0.26), brass, 1)
    cone((0, -1.4, 3.3), 0.5, 0.5, 0.08, dark, 16, (math.pi / 2, 0, 0))
    for a in (0.4, 2.2):
        limb((0, -1.46, 3.3), (math.cos(a) * 0.38, -1.46, 3.3 + math.sin(a) * 0.38), 0.03, 0.02, brass)
    for _ in range(36):
        ball((random.choice((-1.6, 1.6)) + random.uniform(-0.15, 0.15), -1.3, random.uniform(0.3, 3.8)), (0.12, 0.08, 0.12), moss, 1)
    export("bell_tower")

def fruit_tree():
    bark, dark = mat("bark", (118, 84, 58)), mat("dark", (82, 58, 46))
    leaves = [mat("leafa", (84, 142, 62)), mat("leafb", (120, 168, 66)), mat("leafc", (62, 112, 62))]
    fruit, stem = mat("fruit", (244, 138, 52), 0.35, 0.35), mat("stem", (90, 120, 50))
    limb((0, 0, 0), (0.15, 0.05, 2.6), 0.62, 0.38, bark, 9, cap="none")  # QA r2: buried/jointed limb caps, 1212 -> 1078
    for i in range(6):
        a = i * math.tau / 6 + 0.3
        limb((math.cos(a) * 0.3, math.sin(a) * 0.3, 0.55), (math.cos(a) * 1.35, math.sin(a) * 1.1, 0.02), 0.24, 0.06, dark, cap="none")
    crowns = [(-1.6, 0.1, 3.4, 1.15), (1.65, 0.2, 3.6, 1.2), (0.1, 0.4, 4.45, 1.5), (-0.5, -0.6, 3.5, 0.95), (0.8, -0.5, 3.15, 0.85)]
    for i, (x, y, z, s) in enumerate(crowns):
        limb((0.12, 0.05, 2.35), (x * 0.8, y * 0.8, z - 0.2), 0.25, 0.1, bark, cap="none")
        # QA prim diet 2026-12-21: 55 crown balls + 4 detail-2 fruit
        # balls were 1420 of fruit_tree's 1752 tris, joined shadow-on
        # at village/orchard (sun+lamp redraws multiply). Fewer, larger
        # crown balls + detail-1 fruit; burn skipped rnd calls so
        # treehouse builds identically.
        for _ in range(8):
            ball((x + random.uniform(-0.7, 0.7) * s, y + random.uniform(-0.5, 0.5) * s, z + random.uniform(-0.35, 0.5) * s), (0.63 * s, 0.57 * s, 0.48 * s), random.choice(leaves), 1)
        for _ in range(3):
            random.uniform(-0.7, 0.7); random.uniform(-0.5, 0.5)
            random.uniform(-0.35, 0.5); random.choice(leaves)
    for x, z in ((-1.9, 2.55), (-0.75, 2.45), (1.1, 2.3), (2.1, 2.7)):
        limb((x, -0.65, z + 0.65), (x, -0.8, z + 0.25), 0.03, 0.03, stem, cap="none")
        ball((x, -0.8, z), (0.3, 0.3, 0.34), fruit, 1)
    export("fruit_tree")

def treehouse():
    w, d = wood()
    roof, glow = mat("roof", (78, 130, 112)), mat("window", (255, 204, 110), 0.5, 3.0)
    wheel, leaf = mat("wheel", (70, 50, 40)), mat("leaf", (100, 156, 70))
    box((0, 0, 0.75), (3.2, 2.1, 0.22), d)
    for x in (-1.15, 1.15):
        for y in (-1.1, 1.1):
            torus((x, y, 0.5), 0.4, 0.11, wheel, (math.pi / 2, 0, 0))
    box((0, 0.05, 1.65), (2.7, 1.75, 1.6), w)
    for x in (-1.38, 1.38):
        cone((x * 0.98, -0.85, 1.65), 0.1, 0.1, 1.7, d, 6)
    box((-0.55, -0.86, 1.4), (0.62, 0.08, 1.1), d)
    for x in (0.35, 0.95):
        box((x, -0.85, 1.85), (0.42, 0.06, 0.45), glow, bevel=0)
        box((x, -0.89, 1.85), (0.05, 0.03, 0.47), d, bevel=0)
    for s in (-1, 1):
        box((s * 0.78, 0.05, 2.85), (1.85, 2.25, 0.18), roof, (0, s * 0.55, 0))
    limb((0.8, 0.2, 2.9), (0.8, 0.2, 3.7), 0.14, 0.13, d)
    for _ in range(13):
        ball((random.uniform(-1.4, 0.2), random.uniform(-0.8, 0.8), random.uniform(3.05, 3.5)), (0.4, 0.35, 0.28), leaf, 1)
    for _ in range(5):  # burn skipped leaf rnd
        random.uniform(-1.4, 0.2); random.uniform(-0.8, 0.8)
        random.uniform(3.05, 3.5)
    export("treehouse")

for build in (waterwheel, bell_post, bell_tower, fruit_tree, treehouse):
    build()
