"""Town stalls, workstations and gatherable nodes.  blender -b --factory-startup -P tools/build_props.py"""
import bpy, math, os, random

exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "build_art.py")).read().split("def statue():")[0])
random.seed(5)

def wood():
    return mat("wood", (128, 82, 48))

def stall():
    w, a, b = wood(), mat("a", (196, 62, 78)), mat("b", (244, 232, 204))
    box((0, 0, 0.55), (2.1, 0.8, 0.14), w)
    box((0, 0.05, 0.25), (1.9, 0.6, 0.5), mat("d", (96, 60, 38)))
    for x in (-1.0, 1.0):
        limb((x, 0.36, 0), (x, 0.36, 2.2), 0.06, 0.05, w)
        limb((x, -0.36, 0), (x, -0.36, 1.8), 0.06, 0.05, w)
    for i in range(7):
        m = a if i % 2 == 0 else b
        box((-0.99 + i * 0.33, -0.02, 2.04), (0.33, 1.05, 0.07), m, (0.4, 0, 0))
        cone((-0.99 + i * 0.33, -0.52, 1.74), 0.0, 0.16, 0.18, m, 4)
    for x, c in ((-0.7, (230, 80, 90)), (-0.35, (250, 190, 60)), (0.05, (90, 160, 240)), (0.45, (140, 220, 120)), (0.75, (200, 130, 240))):
        ball((x, -0.12, 0.76), (0.13, 0.13, 0.16), mat("p%d" % c[0] + str(c[1]), c, 0.3, 0.6), 2)
        cone((x, -0.12, 0.94), 0.05, 0.05, 0.1, w)
    export("stall")

def forge():
    stone, iron = mat("stone", (110, 104, 122)), mat("iron", (74, 72, 96), 0.35)
    fire = mat("fire", (255, 140, 40), 0.5, 5.0)
    box((-0.6, 0.2, 0.45), (1.1, 0.9, 0.9), stone)
    box((-0.6, -0.27, 0.45), (0.6, 0.08, 0.42), fire)
    cone((-0.6, 0.25, 1.35), 0.5, 0.25, 0.9, stone, 6)
    cone((-0.6, 0.25, 2.0), 0.22, 0.22, 0.5, stone, 6)
    cone((0.6, -0.1, 0.25), 0.28, 0.22, 0.5, wood())
    box((0.6, -0.1, 0.62), (0.72, 0.3, 0.2), iron)
    cone((1.08, -0.1, 0.62), 0.12, 0.0, 0.28, iron, 8, (0, math.pi / 2, 0))
    export("forge")

def cauldron():
    iron, brew = mat("iron", (66, 62, 86), 0.35), mat("brew", (110, 255, 170), 0.2, 3.0)
    fire = mat("fire", (255, 130, 40), 0.5, 4.0)
    ball((0, 0, 0.62), (0.58, 0.58, 0.46), iron, 3)
    cone((0, 0, 0.99), 0.5, 0.54, 0.12, iron, 14)
    cone((0, 0, 1.04), 0.44, 0.44, 0.04, brew, 14)
    for x, y, r in ((-0.16, -0.1, 0.09), (0.2, 0.05, 0.12), (0.0, 0.18, 0.07)):
        ball((x, y, 1.1), (r, r, r), brew, 2)
    for i in range(6):
        a = i * math.tau / 6
        limb((math.cos(a) * 0.62, math.sin(a) * 0.62, 0.06), (math.cos(a) * 0.1, math.sin(a) * 0.1, 0.14), 0.07, 0.06, wood())
        cone((math.cos(a) * 0.3, math.sin(a) * 0.3, 0.2), 0.1, 0.0, 0.26, fire, 5)
    export("cauldron")

def noticeboard():
    w, paper, pin = wood(), mat("paper", (244, 226, 180)), mat("pin", (220, 70, 70))
    for x in (-0.8, 0.8):
        limb((x, 0, 0), (x, 0, 1.9), 0.09, 0.07, w)
    box((0, 0, 1.25), (1.7, 0.12, 0.95), w)
    cone((0, 0, 2.0), 1.15, 0.0, 0.5, mat("roof", (90, 70, 130)), 4, (0, 0, math.pi / 4))
    for x, z, t in ((-0.48, 1.4, 0.06), (0.05, 1.18, -0.08), (0.5, 1.38, 0.04)):
        box((x, -0.08, z), (0.4, 0.02, 0.48), paper, (0, t, 0), 0.0)
        ball((x, -0.1, z + 0.19), (0.045, 0.03, 0.045), pin, 1)
    export("noticeboard")

def logs():
    w, pale, glow = wood(), mat("pale", (230, 196, 140)), mat("glow", (255, 190, 90), 0.4, 2.5)
    for y, z in ((-0.2, 0.17), (0.2, 0.17), (0.0, 0.48)):
        cone((0, y, z), 0.19, 0.19, 1.0, w, 9, (0, math.pi / 2, 0))
        cone((-0.51, y, z), 0.13, 0.13, 0.03, pale, 9, (0, math.pi / 2, 0))
        cone((-0.53, y, z), 0.06, 0.06, 0.02, glow, 9, (0, math.pi / 2, 0))
    export("logs")

def silver_ore():
    rock, ore = mat("rock", (104, 100, 126)), mat("ore", (222, 238, 255), 0.15, 2.2)
    ball((0, 0, 0.18), (0.46, 0.36, 0.26), rock, 1)
    for x, y, h, t in ((0, 0, 0.85, 0), (-0.24, -0.08, 0.55, -0.45), (0.26, 0.02, 0.5, 0.5), (0.06, -0.2, 0.34, 0.2)):
        cone((x + math.sin(t) * h * 0.4, y, 0.2 + math.cos(t) * h * 0.45), 0.13, 0.0, h, ore, 5, (0, t, 0))
    export("silver_ore")

def sluice():
    w, stone = wood(), mat("stone", (112, 108, 128))
    weed, iron = mat("weed", (80, 130, 70)), mat("iron", (90, 90, 110), 0.3)
    for x in (-0.85, 0.85):
        box((x, 0, 0.7), (0.34, 0.5, 1.4), stone)
    box((0, 0, 1.45), (2.05, 0.4, 0.2), stone)
    for i in range(5):
        box((-0.52 + i * 0.26, 0, 0.6), (0.23, 0.14, 1.1), w)
    torus_p = (0, -0.16, 1.45)
    bpy.ops.mesh.primitive_torus_add(major_radius=0.26, minor_radius=0.05, location=torus_p, rotation=(math.pi / 2, 0, 0))
    finish(bpy.context.object, iron)
    for _ in range(14):
        ball((random.uniform(-0.65, 0.65), -0.16, random.uniform(0.1, 0.75)), (0.13, 0.08, 0.09), weed, 1)
    export("sluice")

def winch():
    w, iron, rope = wood(), mat("iron", (92, 92, 116), 0.3), mat("rope", (220, 196, 130))
    for x in (-0.42, 0.42):
        limb((x, -0.2, 0), (x, 0, 0.75), 0.08, 0.06, w)
        limb((x, 0.2, 0), (x, 0, 0.75), 0.08, 0.06, w)
    cone((0, 0, 0.75), 0.13, 0.13, 1.05, w, 10, (0, math.pi / 2, 0))
    for i in range(5):
        cone((-0.2 + i * 0.1, 0, 0.75), 0.18, 0.18, 0.08, rope, 12, (0, math.pi / 2, 0))
    limb((0.55, 0, 0.75), (0.55, -0.05, 1.12), 0.045, 0.045, iron)
    limb((0.55, -0.05, 1.12), (0.76, -0.05, 1.12), 0.05, 0.05, iron)
    export("winch")

def dewbush():
    leaf, berry = mat("leaf", (78, 148, 82)), mat("berry", (255, 90, 150), 0.25, 2.2)
    for x, y, z, r in ((0, 0, 0.34, 0.42), (-0.34, 0.05, 0.24, 0.28), (0.34, -0.02, 0.26, 0.3)):
        ball((x, y, z), (r, r * 0.85, r * 0.8), leaf, 1)
    for _ in range(13):
        ball((random.uniform(-0.5, 0.5), random.uniform(-0.42, -0.25), random.uniform(0.18, 0.62)), (0.08, 0.08, 0.08), berry, 2)
    export("dewbush")

def chest():
    w, gold, glow = wood(), mat("gold", (230, 180, 60), 0.3), mat("glow", (130, 220, 255), 0.3, 3.0)
    box((0, 0, 0.24), (0.9, 0.55, 0.45), w)
    cone((0, 0, 0.47), 0.29, 0.29, 0.9, w, 12, (0, math.pi / 2, 0))
    for x in (-0.32, 0.32):
        box((x, 0, 0.3), (0.09, 0.6, 0.6), gold)
    box((0, -0.3, 0.42), (0.16, 0.06, 0.2), gold)
    ball((0, -0.34, 0.42), (0.05, 0.03, 0.05), glow, 1)
    export("chest")

for build in (stall, forge, cauldron, noticeboard, logs, silver_ore, sluice, winch, dewbush, chest):
    build()
