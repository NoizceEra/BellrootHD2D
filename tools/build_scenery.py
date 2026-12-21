"""Region scenery. Each model is joined into one mesh so the game can instance it by the thousand.
blender -b --factory-startup -P tools/build_scenery.py"""
import bpy, math, os, random
from mathutils import Vector

exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "build_art.py")).read().split("def statue():")[0])
random.seed(21)

def export_joined(name):
    meshes = [o for o in bpy.data.objects if o.type == "MESH"]
    bpy.ops.object.select_all(action="DESELECT")
    for o in meshes:
        o.select_set(True)
        bpy.context.view_layer.objects.active = o
    for o in meshes:                       # bake bevels before joining
        bpy.context.view_layer.objects.active = o
        for m in list(o.modifiers):
            bpy.ops.object.modifier_apply(modifier=m.name)
    bpy.context.view_layer.objects.active = meshes[0]
    bpy.ops.object.join()
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    export(name)

def torus(p, R, r, m, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_torus_add(major_radius=R, minor_radius=r, major_segments=18, minor_segments=5, location=p, rotation=rot)
    return finish(bpy.context.object, m)

def rnd(a, b):
    return random.uniform(a, b)

def crown(centre, spread, size, mats, count, burn=0):
    # burn: skipped balls whose rnd calls are still consumed, so later
    # models in the shared seed-21 stream build identically (QA prim
    # diet 2026-12-21: crown ico-balls were 840 of blossom's 1260 tris,
    # scattered grove-wide at village/orchard; fewer, larger balls keep
    # the picture-book silhouette).
    for _ in range(count):
        p = (centre[0] + rnd(-spread, spread), centre[1] + rnd(-spread, spread) * 0.7, centre[2] + rnd(-spread, spread) * 0.5)
        s = size * rnd(0.7, 1.2)
        ball(p, (s, s * 0.9, s * 0.75), random.choice(mats), 1)
    for _ in range(burn):
        rnd(-spread, spread); rnd(-spread, spread); rnd(-spread, spread)
        rnd(0.7, 1.2); random.choice(mats)

def blossom(name, leaf_rgb, bark_rgb, glow=0.15):
    bark = mat("bark", bark_rgb)
    leaves = [mat("l%d" % i, tuple(min(255, int(c * f)) for c in leaf_rgb), 0.8, glow) for i, f in enumerate((0.82, 1.0, 1.15))]
    # QA 2026-12-21 village prims r2: limb end caps are buried,
    # jointed or inside crowns; strip both (860 -> 820 tris).
    limb((0, 0, 0), (0.25, 0, 1.4), 0.3, 0.2, bark, cap="none")
    limb((0.25, 0, 1.4), (-0.15, 0, 2.5), 0.2, 0.12, bark, cap="none")
    for x, z, s in ((-1.0, 2.7, 0.8), (0.9, 2.5, 0.75), (0.0, 3.3, 0.95)):
        limb((0.0, 0, 1.9), (x * 0.8, 0, z - 0.2), 0.11, 0.05, bark, cap="none")
        crown((x, 0, z), s * 0.7, 0.48 * s, leaves, 10, burn=4)
    for _ in range(8):
        ball((rnd(-1.4, 1.4), rnd(-1.2, 0.6), 0.04), (0.09, 0.08, 0.02), leaves[2], 1)
    for _ in range(8):  # burn skipped litter rnd (see crown)
        rnd(-1.4, 1.4); rnd(-1.2, 0.6)
    export_joined(name)

def willow():
    bark = mat("bark", (96, 84, 116))
    leaf = [mat("a", (122, 150, 196)), mat("b", (156, 132, 200)), mat("c", (108, 170, 178))]
    glow = mat("glow", (200, 255, 235), 0.4, 4.0)
    limb((0, 0, 0), (-0.2, 0, 1.6), 0.36, 0.2, bark, cap="none")
    limb((-0.2, 0, 1.6), (0.15, 0, 2.7), 0.2, 0.1, bark, cap="none")
    crown((0.1, 0, 2.9), 0.9, 0.63, leaf, 13, burn=5)
    for i in range(34):
        a = i * math.tau / 34
        x, y = 0.1 + math.cos(a) * rnd(0.9, 1.35), math.sin(a) * rnd(0.6, 1.0)
        drop = rnd(0.7, 1.8)
        limb((x, y, 2.8), (x * 1.06, y * 1.06, 2.8 - drop), 0.05, 0.015, random.choice(leaf), 4, cap="none")
        if i % 7 == 0:
            limb((x, y, 2.8), (x, y, 2.0), 0.01, 0.01, bark, 4, cap="none")
            ball((x, y, 1.9), (0.1, 0.1, 0.13), glow, 1)
    export_joined("willow")

def shroom(name, cap_rgb, glow):
    stem, cap = mat("stem", (232, 220, 206)), mat("cap", cap_rgb, 0.5, glow)
    spot = mat("spot", (255, 250, 230), 0.4, glow * 2.0 + 0.5)
    for x, y, h, r in ((0, 0, 1.9, 0.95), (-0.8, -0.2, 1.0, 0.5), (0.75, -0.35, 0.65, 0.36)):
        limb((x, y, 0), (x * 1.08, y, h), r * 0.24, r * 0.16, stem, 8)
        ball((x * 1.08, y, h), (r, r, r * 0.46), cap, 2)
        cone((x * 1.08, y, h - r * 0.18), r * 0.92, r * 0.55, r * 0.14, stem, 14)
        for _ in range(7):
            a, d = rnd(0, math.tau), rnd(0.15, 0.78)
            ball((x * 1.08 + math.cos(a) * r * d, y + math.sin(a) * r * d, h + r * 0.46 * math.sqrt(1 - d * d)), (r * 0.09, r * 0.09, r * 0.04), spot, 1)
    export_joined(name)

def shroom_small(name, cap_rgb, glow):
    # QA 2026-12-19 prim diet: hero shroom() is 984 tris (subdiv-2 cap
    # balls + 21 spot balls) yet flora/drift scatter it at 0.15-0.38
    # scale by the hundred (roots 180, fogwood 80, far-zone drifts).
    # Same 3-stem layout, cap/stem/spot materials and AABB class, but
    # caps are flattened 8-sided cones and spots flat 5-sided discs:
    # at glow-dot scale the picture-book read is silhouette + hue.
    # Grove/landmark shrooms keep the hero mesh.
    stem, cap = mat("stem", (232, 220, 206)), mat("cap", cap_rgb, 0.5, glow)
    spot = mat("spot", (255, 250, 230), 0.4, glow * 2.0 + 0.5)
    for x, y, h, r in ((0, 0, 1.9, 0.95), (-0.8, -0.2, 1.0, 0.5), (0.75, -0.35, 0.65, 0.36)):
        limb((x, y, 0), (x * 1.08, y, h), r * 0.24, r * 0.16, stem, 5, cap="none")
        cone((x * 1.08, y, h + r * 0.16), r, r * 0.28, r * 0.52, cap, 8, (0, 0, rnd(0, math.tau)), 0, cap="top")
        for _ in range(2):
            a, d = rnd(0, math.tau), rnd(0.2, 0.62)
            cone((x * 1.08 + math.cos(a) * r * d, y + math.sin(a) * r * d,
                  h + r * 0.16 + r * 0.26 * (1 - d)), r * 0.13, r * 0.13, r * 0.05, spot, 5, (0, 0, a), 0, cap="top")
    export_joined(name)

def fern():
    g = [mat("a", (78, 150, 80)), mat("b", (128, 180, 76))]
    for i in range(9):
        a = i * math.tau / 9 + rnd(-0.2, 0.2)
        mid = (math.cos(a) * 0.22, math.sin(a) * 0.22, rnd(0.2, 0.34))
        # QA r2: 3-sided fronds at cm scale, 108 -> 81 tris.
        limb((0, 0, 0), mid, 0.03, 0.07, g[i % 2], 3, cap="none")
        limb(mid, (math.cos(a) * 0.48, math.sin(a) * 0.48, rnd(0.08, 0.18)), 0.07, 0.0, g[i % 2], 3, cap="none")
    export_joined("fern")

def flowers(name, rgb):
    # QA 2026-12-18 prim diet: 7 heads x (5 petal + eye + leaf ico-balls
    # @20 tris) made this a 1064-tri mesh scattered by the hundred
    # (orchard flowers_gold alone authored 260 x 1064). One 5-sided petal
    # disc + eye cone + tapered leaf per head keeps the picture-book read
    # at authored scale (~0.2 m heads) for roughly 40% of the tris.
    # Same head positions/heights, surfaces, materials and AABB class.
    stem, petal, eye = mat("stem", (82, 134, 62)), mat("petal", rgb, 0.7, 0.5), mat("eye", (255, 220, 90), 0.5, 1.2)
    # QA 2026-12-21 flower prim cut: 7->5 heads (350->250 tris/instance;
    # cap-strip same day 250->190: stem/leaf caps + petal/eye undersides).
    # orchard authors 330 flower instances, ~-33k prims toward the 350k
    # budget). Burn the skipped heads' rnd calls (5 per head: x, y, h,
    # petal rot, eye rot) so the surviving 5 heads are an exact subset
    # of the old clump and every later model's rnd stream is unchanged.
    for _ in range(5):
        x, y, h = rnd(-0.3, 0.3), rnd(-0.25, 0.25), rnd(0.14, 0.34)
        limb((x, y, 0), (x, y, h), 0.016, 0.012, stem, 3, cap="none")
        cone((x, y, h), 0.09, 0.035, 0.04, petal, 5, (0, 0, rnd(0, math.tau)), 0, cap="none")  # top cap hidden under eye cone
        cone((x, y, h + 0.028), 0.032, 0.016, 0.032, eye, 5, (0, 0, rnd(0, math.tau)), 0, cap="top")
        limb((x, y, h * 0.45), (x + 0.12, y, h * 0.55), 0.026, 0.0, stem, 3, cap="none")
    for _ in range(2):
        rnd(-0.3, 0.3); rnd(-0.25, 0.25); rnd(0.14, 0.34)
        rnd(0, math.tau); rnd(0, math.tau)
    export_joined(name)

def lilypad():
    # QA 2026-12-19: bevelled cones made a pond pad 600 tris, scattered
    # per pond/drift at <=1.0 scale. Same layout/materials, bevel off
    # and 8-sided pads; the read is a flat disc + pink flower.
    pad, flower = mat("pad", (74, 142, 84)), mat("flower", (250, 170, 210), 0.5, 0.8)
    for x, y, r in ((0, 0, 0.42), (0.62, 0.2, 0.28), (-0.4, -0.45, 0.22)):
        cone((x, y, 0.02), r, r, 0.04, pad, 8, (0, 0, 0), 0, cap="top")
    for i in range(7):
        a = i * math.tau / 7
        cone((math.cos(a) * 0.09, math.sin(a) * 0.09, 0.14), 0.07, 0.0, 0.2, flower, 5, (math.sin(a) * 0.7, -math.cos(a) * 0.7, 0), 0, cap="none")
    export_joined("lilypad")

def ice_spire():
    ice, pale = mat("ice", (140, 208, 250), 0.1, 0.9), mat("pale", (226, 246, 255), 0.1, 1.4)
    snow = mat("snow", (238, 246, 252))
    for x, y, h, t in ((0, 0, 2.2, 0), (-0.45, 0.1, 1.3, -0.3), (0.5, -0.05, 1.1, 0.35), (0.12, -0.35, 0.7, 0.1)):
        cone((x + math.sin(t) * h / 2, y, math.cos(t) * h / 2), 0.24, 0.0, h, ice if h > 1 else pale, 6, (0, t, 0), 0, cap="none")  # QA r2: 2cm bevel + buried base cap were 128 of 356 tris
    for _ in range(9):
        ball((rnd(-0.7, 0.7), rnd(-0.45, 0.35), 0.05), (rnd(0.2, 0.38), 0.25, 0.12), snow, 1)
    export_joined("ice_spire")

def spirit_lantern():
    stone, glow = mat("stone", (112, 108, 140)), mat("glow", (190, 240, 255), 0.3, 5.0)
    cone((0, 0, 0.1), 0.34, 0.28, 0.2, stone, 6)
    cone((0, 0, 0.62), 0.1, 0.08, 0.86, stone, 6)
    cone((0, 0, 1.08), 0.26, 0.26, 0.08, stone, 6)
    ball((0, 0, 1.32), (0.17, 0.17, 0.2), glow, 2)
    for i in range(4):
        a = i * math.tau / 4 + 0.78
        limb((math.cos(a) * 0.21, math.sin(a) * 0.21, 1.1), (math.cos(a) * 0.21, math.sin(a) * 0.21, 1.55), 0.025, 0.025, stone, 4)
    cone((0, 0, 1.68), 0.42, 0.04, 0.32, stone, 6)
    export_joined("spirit_lantern")

def windmill():
    wall, roof, wood = mat("wall", (226, 204, 168)), mat("roof", (190, 96, 66)), mat("wood", (110, 74, 48))
    sail, win = mat("sail", (244, 232, 200)), mat("win", (255, 200, 100), 0.5, 3.0)
    cone((0, 0, 1.7), 1.15, 0.78, 3.4, wall, 10)
    cone((0, 0, 3.9), 1.05, 0.0, 1.15, roof, 10)
    box((0, -1.08, 0.55), (0.6, 0.14, 1.1), wood)
    box((0, -0.97, 1.9), (0.34, 0.12, 0.4), win)
    hub = Vector((0, -1.15, 3.1))
    ball(hub, (0.18, 0.2, 0.18), wood, 1)
    for i in range(4):
        a = i * math.tau / 4 + 0.5
        d = Vector((math.cos(a), 0, math.sin(a)))
        limb(hub, hub + d * 2.0, 0.05, 0.04, wood, 4)
        box(hub + d * 1.25 + Vector((-d.z, -0.02, d.x)) * 0.2, (1.3, 0.04, 0.38), sail, (0, -a, 0), 0.0)
    export_joined("windmill")

def observatory():
    stone, dome = mat("stone", (118, 112, 150)), mat("dome", (90, 130, 170), 0.3)
    brass, glow = mat("brass", (214, 170, 80), 0.3), mat("glow", (255, 232, 110), 0.3, 4.0)
    cone((0, 0, 0.25), 2.3, 2.1, 0.5, stone, 12)
    cone((0, 0, 1.6), 1.6, 1.45, 2.3, stone, 12)
    ball((0, 0, 2.75), (1.55, 1.55, 1.25), dome, 3)
    torus((0, 0, 2.78), 1.55, 0.09, brass)
    limb((0.1, -0.5, 3.4), (1.5, -1.6, 4.7), 0.24, 0.34, brass, 10)
    for i in range(5):
        a = math.pi + 0.45 + i * 0.55
        box((math.cos(a) * 1.52, math.sin(a) * 1.52, 1.7), (0.2, 0.2, 0.55), glow, (0, 0, a))
    limb((-0.7, 0, 3.7), (-0.9, 0, 5.2), 0.05, 0.02, brass)
    ball((-0.9, 0, 5.3), (0.16, 0.16, 0.16), glow, 1)
    export_joined("observatory")

def storm_rod():
    iron, coil, glow = mat("iron", (70, 68, 96), 0.4), mat("coil", (200, 140, 70), 0.3), mat("glow", (255, 236, 90), 0.3, 5.0)
    cone((0, 0, 0.15), 0.35, 0.26, 0.3, iron, 6)
    limb((0, 0, 0.3), (0, 0, 2.4), 0.08, 0.04, iron)
    for z in (0.8, 1.05, 1.3, 1.55):
        torus((0, 0, z), 0.14, 0.03, coil)
    ball((0, 0, 2.52), (0.14, 0.14, 0.14), glow, 1)
    export_joined("storm_rod")

def float_rock():
    rock, top, glow = mat("rock", (92, 84, 120)), mat("top", (96, 140, 120)), mat("glow", (150, 190, 255), 0.2, 3.0)
    cone((0, 0, 1.35), 0.12, 0.95, 1.3, rock, 7)
    cone((0, 0, 2.1), 0.98, 0.9, 0.22, top, 7)
    for x, y, h in ((-0.3, 0.1, 0.55), (0.25, -0.2, 0.35), (0.4, 0.25, 0.25)):
        cone((x, y, 2.2 + h / 2), 0.1, 0.0, h, glow, 5)
    for _ in range(5):
        ball((rnd(-0.9, 0.9), rnd(-0.6, 0.4), rnd(0.3, 1.0)), (0.12, 0.1, 0.14), rock, 1)
    export_joined("float_rock")

def mossy_rock():
    rock, moss = mat("rock", (128, 124, 134)), mat("moss", (96, 148, 72))
    for x, y, s in ((0, 0, 0.55), (0.5, -0.15, 0.32), (-0.42, 0.1, 0.28)):
        ball((x, y, s * 0.5), (s, s * 0.85, s * 0.7), rock, 1)
        ball((x - 0.05, y, s * 1.02), (s * 0.7, s * 0.6, s * 0.24), moss, 1)
    export_joined("mossy_rock")

def root_arch():
    bark, moss = mat("bark", (96, 68, 76)), mat("moss", (86, 150, 120))
    glow = mat("glow", (150, 255, 220), 0.3, 4.0)
    for off, r in ((0.0, 0.34), (0.28, 0.2)):
        pts = [(math.cos(a) * (2.0 - off), off - 0.1, math.sin(a) * (3.0 - off * 2)) for a in [math.pi * i / 9 for i in range(10)]]
        for p, q in zip(pts, pts[1:]):
            limb(p, q, r, r * 0.92, bark, 7)
    for i in range(1, 9):
        a = math.pi * i / 9
        ball((math.cos(a) * 2.0, -0.35, math.sin(a) * 3.0), (0.22, 0.14, 0.14), moss, 1)
        if i % 2:
            z = math.sin(a) * 3.0
            limb((math.cos(a) * 2.0, -0.3, z), (math.cos(a) * 2.0, -0.35, z - rnd(0.4, 0.9)), 0.015, 0.01, moss, 4)
            ball((math.cos(a) * 2.0, -0.35, z - rnd(0.5, 0.9)), (0.07, 0.07, 0.09), glow, 1)
    export_joined("root_arch")

def lantern_string():
    wood = mat("wood", (110, 74, 48))
    lamps = [mat("p%d" % i, c, 0.5, 3.0) for i, c in enumerate(((255, 140, 120), (255, 214, 110), (140, 230, 200), (190, 160, 255)))]
    for x in (-2.0, 2.0):
        limb((x, 0, 0), (x, 0, 2.7), 0.09, 0.06, wood)
    pts = [(-2.0 + i * 0.4, 0, 2.65 - math.sin(math.pi * i / 10) * 0.45) for i in range(11)]
    for p, q in zip(pts, pts[1:]):
        limb(p, q, 0.012, 0.012, wood, 4)
    for i, p in enumerate(pts[1:-1]):
        ball((p[0], p[1], p[2] - 0.15), (0.11, 0.11, 0.14), lamps[i % 4], 1)
    export_joined("lantern_string")

def great_trunk():
    bark, dark = mat("bark", (112, 82, 72)), mat("dark", (82, 60, 60))
    moss, win = mat("moss", (86, 134, 82)), mat("win", (255, 206, 120), 0.5, 3.0)
    limb((0, 0, 0), (0.5, 0, 22), 5.0, 3.4, bark, 14)
    for i in range(16):
        a = i * math.tau / 16
        limb((math.cos(a) * 4.8, math.sin(a) * 4.8, 0), (math.cos(a) * 3.5 + 0.5, math.sin(a) * 3.5, 21), 0.55, 0.3, dark, 6)
    for i in range(7):
        a = i * math.tau / 7
        limb((math.cos(a) * 4, math.sin(a) * 4, 1.6), (math.cos(a) * 9, math.sin(a) * 9, 0), 1.3, 0.2, bark, 7)
    for z, a in ((6, -1.9), (9, -1.2), (13, -2.2), (16, -1.5)):
        r = 5.0 - z * 0.07
        ball((math.cos(a) * r, math.sin(a) * r, z), (0.5, 0.3, 0.7), win, 1)
        cone((math.cos(a) * (r + 0.4), math.sin(a) * (r + 0.4), z - 0.8), 1.1, 1.0, 0.25, moss, 9)
    for x in (-8, 8):
        limb((0, 0, 15), (x, -1, 19), 1.6, 0.5, bark, 8)
        crown((x, -1, 20), 3.0, 1.9, [moss], 14)
    export_joined("great_trunk")

blossom("blossom_tree", (244, 160, 196), (112, 76, 70))
blossom("gold_tree", (250, 196, 84), (118, 84, 58))
blossom("snow_tree", (210, 232, 255), (124, 120, 150), 0.35)
willow()
shroom("shroom_violet", (150, 96, 220), 0.9)
shroom("shroom_teal", (70, 200, 196), 0.9)
shroom("shroom_amber", (240, 140, 74), 0.5)
fern()
flowers("flowers_pink", (250, 130, 180))
flowers("flowers_blue", (130, 170, 255))
flowers("flowers_gold", (255, 206, 80))
for build in (lilypad, ice_spire, spirit_lantern, windmill, observatory, storm_rod, float_rock, mossy_rock, root_arch, lantern_string, great_trunk):
    build()
# After every legacy build so the shared rnd sequence above is unchanged.
shroom_small("shroom_violet_small", (150, 96, 220), 0.9)
shroom_small("shroom_teal_small", (70, 200, 196), 0.9)
shroom_small("shroom_amber_small", (240, 140, 74), 0.5)
