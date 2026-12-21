"""Set pieces for Frog Diorama.  blender -b -P tools/build_art.py  ->  art/models/*.glb"""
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
    # cap: "both" (default, unchanged), "top" (strip the underside cap
    # the fixed above-camera never sees), "none" (strip both; buried or
    # pointed ends). QA 2026-12-21 scatter cap-strip: ngon caps were
    # ~1/3 of fern/flower/shroom_small tris at scatter scale.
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

def statue():
    stone, dark = mat("stone", (150, 148, 160)), mat("dark", (96, 92, 108))
    moss, gold = mat("moss", (82, 120, 58)), mat("gold", (214, 168, 60), 0.35)
    gem = mat("gem", (110, 230, 200), 0.2, 3.0)
    cone((0, 0, 0.12), 1.15, 1.05, 0.24, dark, 8)
    cone((0, 0, 0.42), 0.85, 0.75, 0.4, stone, 8)
    ball((0, 0, 1.05), (0.52, 0.44, 0.55), stone)                      # body
    ball((0, -0.05, 1.65), (0.5, 0.42, 0.34), stone)                   # head
    for x in (-0.24, 0.24):
        ball((x, -0.2, 1.93), (0.17, 0.16, 0.17), stone)
        ball((x, -0.34, 1.95), (0.07, 0.05, 0.07), dark)
        ball((x * 1.9, -0.18, 0.76), (0.24, 0.34, 0.2), stone)         # haunches
        limb((x * 1.5, -0.2, 1.3), (x * 1.2, -0.46, 0.72), 0.11, 0.09, stone)
    box((0, -0.43, 1.57), (0.52, 0.05, 0.04), dark)                    # mouth
    cone((0, 0.02, 2.14), 0.52, 0.5, 0.07, dark, 10)                   # hat brim
    cone((0, 0.1, 2.52), 0.34, 0.0, 0.75, dark, 8, (-0.25, 0, 0))
    cone((0, 0.02, 2.21), 0.36, 0.34, 0.09, gold, 10)
    limb((0.72, -0.3, 0.55), (0.6, -0.36, 2.15), 0.05, 0.045, gold)    # staff
    ball((0.59, -0.37, 2.33), (0.15, 0.15, 0.19), gem, 1)
    for _ in range(14):
        a = random.uniform(0, math.tau)
        ball((math.cos(a) * 0.9, math.sin(a) * 0.9, 0.25), (random.uniform(0.08, 0.2),) * 2 + (0.05,), moss, 1)
    export("statue")

def arch():
    stone, dark, moss = mat("stone", (134, 130, 145)), mat("dark", (88, 84, 100)), mat("moss", (74, 112, 60))
    rune = mat("rune", (150, 110, 255), 0.3, 4.0)
    for x in (-1.7, 1.7):
        box((x, 0, 0.15), (1.0, 1.0, 0.3), dark)
        for i in range(6):
            box((x + random.uniform(-0.04, 0.04), 0, 0.55 + i * 0.46), (0.66, 0.66, 0.44), stone if i % 2 else dark, (0, 0, random.uniform(-0.07, 0.07)))
        box((x, -0.35, 1.5), (0.12, 0.03, 0.5), rune, bevel=0)
        box((x, -0.35, 1.5), (0.3, 0.03, 0.1), rune, bevel=0)
    for i in range(9):
        a = math.pi * i / 8
        box((math.cos(a) * 1.7, 0, 3.05 + math.sin(a) * 1.15), (0.62, 0.72, 0.5), stone if i % 2 else dark, (0, math.pi / 2 - a, 0))
    ball((0, -0.3, 4.2), (0.2, 0.16, 0.26), rune, 1)
    for _ in range(40):
        a = random.uniform(0, math.pi)
        ball((math.cos(a) * 1.75, random.uniform(-0.25, 0.25), 3.2 + math.sin(a) * 1.35), (0.13, 0.13, 0.06), moss, 1)
    for x in (-1.45, -0.7, 0.9, 1.5):
        top = 3.2 + math.sin(math.acos(x / 1.7)) * 0.9
        limb((x, -0.3, top), (x + random.uniform(-0.1, 0.1), -0.34, top - random.uniform(0.6, 1.4)), 0.035, 0.01, moss)
    export("arch")

def crystals():
    glow = mat("crystal", (96, 224, 205), 0.15, 2.2)
    pale = mat("pale", (190, 250, 240), 0.15, 3.0)
    rock = mat("rock", (70, 68, 88))
    for _ in range(7):
        ball((random.uniform(-0.5, 0.5), random.uniform(-0.35, 0.35), 0.08), (random.uniform(0.2, 0.45), random.uniform(0.2, 0.4), 0.18), rock, 1)
    for i, (x, y, h, tilt) in enumerate([(0, 0, 1.7, 0), (-0.35, 0.05, 1.05, -0.4), (0.38, 0, 0.95, 0.45), (0.1, -0.28, 0.6, 0.15), (-0.18, 0.25, 0.8, -0.1)]):
        m = pale if i == 3 else glow
        top = Vector((x + math.sin(tilt) * h, y, math.cos(tilt) * h))
        limb((x, y, 0), top, 0.17, 0.14, m)
        o = cone(top + (top - Vector((x, y, 0))).normalized() * 0.14, 0.14, 0.0, 0.28, m, 6, bevel=0)
        o.rotation_euler = (0, tilt, 0)
    export("crystals")

def dead_tree():
    bark, dark = mat("bark", (92, 74, 66)), mat("dark", (58, 46, 46))
    cap = mat("cap", (190, 220, 90), 0.4, 1.6)
    def branch(a, direction, length, r, depth):
        d = Vector(direction).normalized()
        b = Vector(a) + d * length
        limb(a, b, r, r * 0.62, bark)
        if depth:
            for _ in range(3 if depth > 2 else 2):
                nd = d + Vector((random.uniform(-0.9, 0.9), random.uniform(-0.6, 0.6), random.uniform(-0.15, 0.7)))
                branch(b, nd, length * 0.72, r * 0.6, depth - 1)
    branch((0, 0, 0), (0.1, 0, 1), 1.25, 0.28, 3)
    for i in range(5):
        a = i * math.tau / 5
        limb((math.cos(a) * 0.12, math.sin(a) * 0.12, 0.35), (math.cos(a) * 0.7, math.sin(a) * 0.7, 0), 0.13, 0.04, dark)
    for _ in range(7):
        x, y = random.uniform(-0.6, 0.6), random.uniform(-0.55, 0.2)
        cone((x, y, 0.08), 0.025, 0.025, 0.16, dark, 5, bevel=0)
        cone((x, y, 0.19), 0.11, 0.0, 0.09, cap, 7, bevel=0)
    export("dead_tree")

def throne():
    bone, dark = mat("bone", (112, 100, 80)), mat("dark", (50, 44, 38))
    ember = mat("ember", (255, 120, 40), 0.4, 4.0)
    for i in range(11):
        a = math.pi * (i / 10)
        base = Vector((math.cos(a) * 3.6, math.sin(a) * 1.9, 0))
        h = 1.5 + math.sin(a) * 1.7 + random.uniform(-0.2, 0.3)
        mid = base + Vector((0, 0, h * 0.7))
        limb(base, mid, 0.26, 0.16, bone)
        limb(mid, Vector((base.x * 0.78, base.y * 0.55, h * 1.2)), 0.16, 0.01, bone)
        ball((base.x, base.y, 0.1), (0.5, 0.45, 0.22), dark, 1)
    for x in (-3.2, 3.2):
        cone((x, -0.6, 0.45), 0.28, 0.42, 0.9, dark, 8)
        ball((x, -0.6, 1.05), (0.26, 0.26, 0.32), ember, 1)
    export("throne")

for build in (statue, arch, crystals, dead_tree, throne):
    build()
