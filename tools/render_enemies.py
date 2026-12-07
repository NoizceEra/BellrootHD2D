"""Rigged enemies rendered to pixel sheets with the same layout as the heroes:
15 columns (idle 0-3, walk 4-9, attack 10-13, hurt 14) x 8 directions.
blender -b --factory-startup -P tools/render_enemies.py -- [kind ...]"""
import bpy, math, os, sys, tempfile, random
import numpy as np
from mathutils import Vector

sys.path.append(os.path.dirname(os.path.abspath(__file__)))
from render_heroes import ball, box, cone, rod, pivot, outline, setup_scene
import render_heroes

OUT = os.path.join(render_heroes.ROOT, "art", "enemies")
COLS = 15
BLACK, WHITE = (22, 16, 30), (250, 248, 238)

def limb(parent, at, end, r, rgb, tip=None, tip_r=0.1):
    p = pivot(parent, at)
    rod(p, (0, 0, 0), end, r, rgb)
    if tip:
        ball(p, end, (tip_r, tip_r, tip_r * 0.8), tip)
    return p

def eyes(parent, x, y, z, rgb, r=0.07, glow=True):
    for sx in (-x, x):
        ball(parent, (sx, y, z), (r, r * 0.6, r), rgb, glow)

# Every builder returns {"body": pivot, "legs": [...], "arms": [...], "wings": [...]}; front is -Y.
def imp(root):
    red, dark, horn = (214, 62, 42), (130, 28, 34), (244, 214, 150)
    b = pivot(root, (0, 0, 0.42))
    ball(b, (0, 0, 0.2), (0.3, 0.26, 0.32), red)
    ball(b, (0, -0.18, 0.14), (0.2, 0.12, 0.2), (250, 148, 52))
    ball(b, (0, -0.04, 0.68), (0.36, 0.31, 0.3), red)
    for x in (-1, 1):
        cone(b, (x * 0.24, 0, 0.98), 0.09, 0.0, 0.36, horn, (0, x * 0.5, 0))
        cone(b, (x * 0.42, 0.02, 0.7), 0.08, 0.0, 0.28, red, (0, x * 1.5, 0))
    eyes(b, 0.14, -0.31, 0.73, (255, 236, 80), 0.085)
    eyes(b, 0.13, -0.37, 0.73, BLACK, 0.034)
    box(b, (0, -0.33, 0.57), (0.26, 0.04, 0.07), BLACK)
    for x in (-0.08, 0.08):
        cone(b, (x, -0.35, 0.57), 0.028, 0.0, 0.07, WHITE, (math.pi, 0, 0))
    tail = pivot(b, (0, 0.22, 0.05))
    rod(tail, (0, 0, 0), (0, 0.4, 0.12), 0.05, dark)
    rod(tail, (0, 0.4, 0.12), (0, 0.5, 0.45), 0.04, dark)
    cone(tail, (0, 0.52, 0.55), 0.12, 0.0, 0.22, (255, 130, 40))
    wings = []
    for x in (-1, 1):
        w = pivot(b, (x * 0.2, 0.2, 0.38))
        for i, (dx, dz) in enumerate(((0.5, 0.34), (0.58, 0.1), (0.46, -0.1))):
            rod(w, (0, 0, 0), (x * dx, 0.06, dz), 0.035, dark)
            ball(w, (x * dx * 0.6, 0.07, dz * 0.55), (0.18, 0.025, 0.09), (170, 40, 44))
        wings.append(w)
    arms = [limb(b, (x * 0.27, -0.02, 0.35), (x * 0.18, -0.2, -0.18), 0.07, red, dark) for x in (-1, 1)]
    legs = [limb(root, (x * 0.15, 0, 0.45), (x * 0.05, -0.04, -0.38), 0.085, red, dark, 0.13) for x in (-1, 1)]
    return {"body": b, "legs": legs, "arms": arms, "wings": wings}

def wisp(root):
    ice, pale, deep = (112, 192, 244), (222, 246, 255), (64, 118, 200)
    b = pivot(root, (0, 0, 0.45))
    ball(b, (0, 0, 0.5), (0.34, 0.3, 0.36), ice)
    ball(b, (0, -0.12, 0.46), (0.26, 0.22, 0.27), pale)
    eyes(b, 0.12, -0.34, 0.53, (30, 40, 96), 0.07)
    ball(b, (0, -0.34, 0.36), (0.07, 0.03, 0.09), (30, 40, 96), True)
    for i, (r, z, y) in enumerate(((0.24, 0.16, 0.04), (0.16, -0.07, 0.12), (0.09, -0.25, 0.2), (0.05, -0.36, 0.28))):
        ball(b, (0, y, z), (r, r, r), ice if i % 2 == 0 else deep)
    for x in (-0.18, 0, 0.18):
        cone(b, (x, 0.04, 0.92 - abs(x)), 0.08, 0.0, 0.3, pale, (0, x * 2, 0))
    arms = []
    for x in (-1, 1):
        a = pivot(b, (x * 0.42, 0, 0.42))
        cone(a, (x * 0.12, -0.05, 0.08), 0.08, 0.0, 0.3, pale, (0, x * 0.4, 0), )
        cone(a, (x * 0.12, -0.05, -0.18), 0.0, 0.08, 0.22, deep, (0, x * -0.2, 0))
        arms.append(a)
    return {"body": b, "legs": [], "arms": arms, "wings": []}

def beetle(root):
    shell, dark, volt = (104, 66, 168), (58, 34, 92), (255, 226, 70)
    b = pivot(root, (0, 0, 0.3))
    ball(b, (0, 0.14, 0.22), (0.46, 0.52, 0.34), shell)
    box(b, (0, 0.14, 0.55), (0.04, 0.8, 0.04), volt)
    for x in (-1, 1):
        for y, z in ((0.0, 0.46), (0.34, 0.42)):
            ball(b, (x * 0.24, y, z), (0.08, 0.1, 0.06), volt, True)
    ball(b, (0, -0.4, 0.2), (0.26, 0.2, 0.2), dark)
    eyes(b, 0.15, -0.56, 0.27, volt, 0.075)
    for x in (-1, 1):
        rod(b, (x * 0.1, -0.5, 0.36), (x * 0.3, -0.68, 0.68), 0.028, dark)
        ball(b, (x * 0.3, -0.68, 0.7), (0.06, 0.06, 0.06), volt, True)
        cone(b, (x * 0.12, -0.64, 0.1), 0.06, 0.0, 0.26, volt, (math.pi / 2, 0, x * 0.4))
    legs = []
    for x in (-1, 1):
        for y in (-0.22, 0.1, 0.42):
            p = pivot(b, (x * 0.34, y, 0.1))
            rod(p, (0, 0, 0), (x * 0.26, -0.02, 0.08), 0.045, dark)
            rod(p, (x * 0.26, -0.02, 0.08), (x * 0.34, -0.05, -0.38), 0.035, dark)
            legs.append(p)
    return {"body": b, "legs": legs, "arms": [], "wings": []}

def golem(root):
    mud, dark, moss, ember = (150, 108, 68), (98, 70, 48), (98, 142, 62), (255, 168, 44)
    b = pivot(root, (0, 0, 0.4))
    ball(b, (0, 0, 0.42), (0.45, 0.34, 0.42), mud)
    ball(b, (0, 0.02, 0.72), (0.5, 0.34, 0.24), dark)
    ball(b, (0, -0.1, 0.9), (0.24, 0.22, 0.2), mud)
    eyes(b, 0.1, -0.3, 0.92, ember, 0.055)
    ball(b, (0, -0.35, 0.42), (0.12, 0.05, 0.14), ember, True)
    for x, z in ((-0.36, 0.84), (0.3, 0.88), (0.06, 0.66)):
        ball(b, (x, -0.1, z), (0.17, 0.2, 0.08), moss)
    arms = []
    for x in (-1, 1):
        a = pivot(b, (x * 0.5, 0, 0.7))
        ball(a, (x * 0.1, 0, -0.16), (0.16, 0.18, 0.24), dark)
        ball(a, (x * 0.15, -0.04, -0.52), (0.23, 0.24, 0.24), mud)
        arms.append(a)
    legs = [limb(root, (x * 0.22, 0, 0.42), (x * 0.03, 0, -0.3), 0.15, dark, mud, 0.2) for x in (-1, 1)]
    return {"body": b, "legs": legs, "arms": arms, "wings": []}

def skeleton(root):
    bone, shade, red, iron, wood = (232, 226, 206), (170, 160, 150), (255, 54, 54), (160, 168, 186), (122, 78, 44)
    b = pivot(root, (0, 0, 0.55))
    rod(b, (0, 0.04, -0.05), (0, 0.04, 0.45), 0.055, shade)
    ball(b, (0, 0, -0.04), (0.19, 0.12, 0.08), bone)
    for z, w in ((0.17, 0.2), (0.29, 0.24), (0.41, 0.27)):
        box(b, (0, -0.04, z), (w * 2, 0.17, 0.055), bone)
    box(b, (0, -0.13, 0.29), (0.07, 0.05, 0.34), bone)
    ball(b, (0, -0.02, 0.76), (0.28, 0.27, 0.27), bone)
    box(b, (0, -0.14, 0.55), (0.28, 0.2, 0.11), bone)
    eyes(b, 0.11, -0.25, 0.77, BLACK, 0.085)
    eyes(b, 0.11, -0.31, 0.77, red, 0.036)
    for x in (-0.08, 0, 0.08):
        box(b, (x, -0.25, 0.55), (0.022, 0.02, 0.08), BLACK)
    arms = [limb(b, (x * 0.31, 0, 0.44), (x * 0.12, -0.1, -0.4), 0.045, bone, bone, 0.075) for x in (-1, 1)]
    sword = pivot(arms[0], (-0.12, -0.14, -0.4))
    box(sword, (0, -0.28, 0.02), (0.04, 0.58, 0.11), iron)
    box(sword, (0, 0.03, 0.02), (0.05, 0.06, 0.26), wood)
    shield = pivot(arms[1], (0.14, -0.2, -0.36))
    ball(shield, (0, 0, 0), (0.22, 0.06, 0.22), wood)
    ball(shield, (0, -0.06, 0), (0.07, 0.04, 0.07), iron)
    legs = [limb(root, (x * 0.13, 0, 0.52), (x * 0.02, 0, -0.47), 0.05, bone, shade, 0.11) for x in (-1, 1)]
    return {"body": b, "legs": legs, "arms": arms, "wings": []}

def bat(root):
    fur, dark, pink = (112, 72, 132), (70, 44, 88), (240, 112, 156)
    b = pivot(root, (0, 0, 0.5))
    ball(b, (0, 0, 0.4), (0.27, 0.24, 0.29), fur)
    for x in (-1, 1):
        cone(b, (x * 0.18, 0, 0.74), 0.11, 0.0, 0.36, fur, (0, x * 0.35, 0))
        cone(b, (x * 0.18, -0.05, 0.72), 0.05, 0.0, 0.24, pink, (0, x * 0.35, 0))
    eyes(b, 0.1, -0.23, 0.48, (255, 70, 90), 0.065)
    box(b, (0, -0.24, 0.31), (0.2, 0.03, 0.06), BLACK)
    for x in (-0.06, 0.06):
        cone(b, (x, -0.26, 0.28), 0.025, 0.0, 0.09, WHITE, (math.pi, 0, 0))
    wings = []
    for x in (-1, 1):
        w = pivot(b, (x * 0.22, 0.05, 0.45))
        rod(w, (0, 0, 0), (x * 0.4, 0, 0.26), 0.035, dark)
        rod(w, (x * 0.4, 0, 0.26), (x * 0.8, 0, 0.06), 0.028, dark)
        for i, (px, pz, s) in enumerate(((0.22, 0.02, 0.2), (0.47, 0.06, 0.19), (0.66, 0.02, 0.13))):
            ball(w, (x * px, 0.02, pz), (s, 0.022, s * 0.85), (146, 88, 160))
        wings.append(w)
    return {"body": b, "legs": [], "arms": [], "wings": wings}

def treant(root):
    bark, dark, leaf, leaf2, eye = (122, 86, 54), (80, 56, 40), (72, 134, 52), (112, 166, 60), (180, 255, 90)
    b = pivot(root, (0, 0, 0.3))
    cone(b, (0, 0, 0.45), 0.32, 0.25, 0.85, bark)
    for x, y, z, r in ((0, 0.05, 1.2, 0.4), (-0.34, 0.05, 1.04, 0.27), (0.36, 0.08, 1.08, 0.28), (0.1, 0, 1.46, 0.24)):
        ball(b, (x, y, z), (r, r * 0.9, r * 0.82), leaf)
        ball(b, (x - 0.1, y - 0.2, z + 0.12), (r * 0.45,) * 3, leaf2)
    eyes(b, 0.12, -0.27, 0.62, eye, 0.07)
    for x in (-0.12, 0.12):
        box(b, (x, -0.29, 0.73), (0.19, 0.07, 0.06), dark, (0, x * 3, 0))
    box(b, (0, -0.29, 0.38), (0.22, 0.05, 0.08), BLACK)
    arms = []
    for x in (-1, 1):
        a = pivot(b, (x * 0.27, 0, 0.62))
        rod(a, (0, 0, 0), (x * 0.34, -0.08, -0.16), 0.085, bark)
        for d in ((0.2, -0.1, -0.24), (0.08, -0.14, -0.34), (0.24, -0.06, -0.02)):
            rod(a, (x * 0.34, -0.08, -0.16), (x * (0.34 + d[0]), -0.08 + d[1], -0.16 + d[2]), 0.034, dark)
        arms.append(a)
    legs = [limb(root, (x * 0.2, 0, 0.34), (x * 0.14, -0.06, -0.28), 0.13, dark, dark, 0.15) for x in (-1, 1)]
    return {"body": b, "legs": legs, "arms": arms, "wings": []}

def yeti(root):
    fur, shade, face, horn = (232, 240, 250), (172, 196, 224), (104, 150, 200), (128, 108, 96)
    b = pivot(root, (0, 0, 0.42))
    ball(b, (0, 0, 0.42), (0.47, 0.38, 0.47), fur)
    ball(b, (0, -0.24, 0.34), (0.3, 0.2, 0.3), shade)
    ball(b, (0, -0.08, 0.92), (0.32, 0.29, 0.27), fur)
    ball(b, (0, -0.28, 0.88), (0.22, 0.12, 0.18), face)
    eyes(b, 0.1, -0.39, 0.93, (255, 244, 120), 0.045)
    box(b, (0, -0.4, 0.8), (0.18, 0.03, 0.06), BLACK)
    for x in (-1, 1):
        cone(b, (x * 0.06, -0.41, 0.8), 0.022, 0.0, 0.08, WHITE, (math.pi, 0, 0))
        cone(b, (x * 0.3, -0.02, 1.14), 0.09, 0.0, 0.34, horn, (0, x * 0.75, 0))
    arms = []
    for x in (-1, 1):
        a = pivot(b, (x * 0.46, 0, 0.65))
        rod(a, (0, 0, 0), (x * 0.16, -0.05, -0.46), 0.15, fur)
        ball(a, (x * 0.18, -0.06, -0.54), (0.18, 0.19, 0.17), face)
        arms.append(a)
    legs = [limb(root, (x * 0.22, 0, 0.45), (x * 0.03, -0.04, -0.34), 0.16, fur, face, 0.2) for x in (-1, 1)]
    return {"body": b, "legs": legs, "arms": arms, "wings": []}

def scorpion(root):
    plate, dark, lava = (168, 62, 38), (86, 34, 32), (255, 150, 40)
    b = pivot(root, (0, 0, 0.28))
    for y, r in ((-0.2, 0.3), (0.12, 0.34), (0.42, 0.26)):
        ball(b, (0, y, 0.12), (r, r * 0.8, 0.2), plate)
        box(b, (0, y, 0.32), (r * 1.2, 0.05, 0.03), lava)
    eyes(b, 0.11, -0.47, 0.2, (255, 232, 90), 0.05)
    tail = pivot(b, (0, 0.55, 0.15))
    pts = [(0, 0, 0), (0, 0.24, 0.24), (0, 0.22, 0.56), (0, 0.02, 0.78), (0, -0.24, 0.8)]
    for i, (a, c) in enumerate(zip(pts, pts[1:])):
        rod(tail, a, c, 0.09 - i * 0.012, dark)
        ball(tail, c, (0.11 - i * 0.01,) * 3, plate)
    cone(tail, (0, -0.37, 0.72), 0.09, 0.0, 0.26, lava, (2.1, 0, 0))
    arms = []
    for x in (-1, 1):
        a = pivot(b, (x * 0.24, -0.36, 0.1))
        rod(a, (0, 0, 0), (x * 0.24, -0.2, 0.04), 0.07, dark)
        ball(a, (x * 0.3, -0.34, 0.06), (0.16, 0.2, 0.12), plate)
        for s in (-1, 1):
            cone(a, (x * 0.3 + s * 0.08, -0.55, 0.06), 0.055, 0.0, 0.22, dark, (math.pi / 2, 0, 0))
        arms.append(a)
    legs = []
    for x in (-1, 1):
        for y in (-0.1, 0.16, 0.42):
            p = pivot(b, (x * 0.26, y, 0.08))
            rod(p, (0, 0, 0), (x * 0.28, 0, 0.1), 0.045, dark)
            rod(p, (x * 0.28, 0, 0.1), (x * 0.42, 0, -0.34), 0.032, dark)
            legs.append(p)
    return {"body": b, "legs": legs, "arms": arms, "wings": []}

def boss(root):
    """The Parched Warden: a cracked tower bell overgrown with dead root."""
    brass, dark, patina, root_c, dry, eye = (170, 118, 52), (84, 54, 34), (92, 130, 108), (112, 80, 54), (206, 170, 104), (255, 150, 40)
    b = pivot(root, (0, 0, 0.22))
    cone(b, (0, 0, 0.62), 0.66, 0.4, 0.86, brass)
    cone(b, (0, 0, 0.2), 0.74, 0.7, 0.14, dark)
    ball(b, (0, 0, 1.05), (0.4, 0.4, 0.28), brass)
    cone(b, (0, 0, 0.86), 0.47, 0.45, 0.08, patina)
    for i in range(7):                                   # torn yoke and horns
        x = -0.36 + i * 0.12
        cone(b, (x, 0.02, 1.36 - abs(x) * 0.5), 0.07, 0.0, 0.3 + (i % 2) * 0.12, dry, (0, x * 1.3, 0))
    box(b, (0, -0.55, 0.72), (0.5, 0.1, 0.22), BLACK)
    eyes(b, 0.14, -0.62, 0.74, eye, 0.085)
    for pts in (((0.05, -0.6, 0.55), (-0.1, -0.66, 0.4), (0.06, -0.72, 0.24)), ((0.3, -0.47, 0.95), (0.36, -0.5, 0.72), (0.26, -0.58, 0.5))):
        for q, w in zip(pts, pts[1:]):
            rod(b, q, w, 0.022, BLACK)                   # cracks
    ball(b, (0, -0.1, 0.06), (0.17, 0.17, 0.17), dark)   # clapper
    arms = []
    for x in (-1, 1):
        a = pivot(b, (x * 0.5, -0.1, 0.74))
        rod(a, (0, 0, 0), (x * 0.34, -0.12, -0.26), 0.1, root_c)
        rod(a, (x * 0.34, -0.12, -0.26), (x * 0.4, -0.3, -0.66), 0.08, root_c)
        for t in (-0.12, 0.0, 0.13):
            rod(a, (x * 0.4, -0.3, -0.66), (x * 0.4 + t, -0.46, -0.86), 0.035, dry)
        arms.append(a)
    legs = [limb(root, (x * 0.34, 0.1, 0.46), (x * 0.26, -0.12, -0.38), 0.14, root_c, dark, 0.19) for x in (-1, 1)]
    return {"body": b, "legs": legs, "arms": arms, "wings": []}

def drizzlet(root):
    blue, pale, deep, pink = (88, 170, 226), (204, 240, 255), (50, 104, 180), (246, 150, 180)
    b = pivot(root, (0, 0, 0.3))
    ball(b, (0, 0, 0.24), (0.34, 0.31, 0.27), blue)
    ball(b, (0, -0.14, 0.18), (0.25, 0.2, 0.18), pale)
    cone(b, (0, 0.02, 0.55), 0.19, 0.0, 0.3, blue, (-0.25, 0, 0))
    ball(b, (0, 0.1, 0.72), (0.06, 0.06, 0.08), pale, True)
    eyes(b, 0.14, -0.29, 0.31, (26, 36, 78), 0.082, True)
    eyes(b, 0.115, -0.345, 0.345, WHITE, 0.025, True)
    for x in (-1, 1):
        ball(b, (x * 0.23, -0.24, 0.2), (0.055, 0.03, 0.035), pink, True)
    tail = pivot(b, (0, 0.26, 0.14))
    rod(tail, (0, 0, 0), (0, 0.24, 0.06), 0.07, deep)
    cone(tail, (0, 0.34, 0.1), 0.15, 0.0, 0.2, deep, (-1.2, 0, 0))
    wings = []
    for x in (-1, 1):
        w = pivot(b, (x * 0.3, 0.02, 0.28))
        ball(w, (x * 0.16, 0.02, 0.03), (0.19, 0.05, 0.1), deep)
        wings.append(w)
    legs = [limb(root, (x * 0.15, -0.02, 0.32), (x * 0.03, -0.05, -0.24), 0.06, blue, deep, 0.09) for x in (-1, 1)]
    return {"body": b, "legs": legs, "arms": [], "wings": wings}

def _warden(root, body, trim, dark, limb_c, eye):
    """A cracked guardian bell; each region dresses it differently."""
    b = pivot(root, (0, 0, 0.22))
    cone(b, (0, 0, 0.62), 0.64, 0.38, 0.84, body)
    cone(b, (0, 0, 0.2), 0.72, 0.68, 0.14, dark)
    ball(b, (0, 0, 1.04), (0.38, 0.38, 0.28), body)
    cone(b, (0, 0, 0.86), 0.45, 0.43, 0.08, trim)
    box(b, (0, -0.55, 0.72), (0.48, 0.1, 0.2), BLACK)
    eyes(b, 0.14, -0.62, 0.73, eye, 0.085)
    ball(b, (0, -0.1, 0.06), (0.17, 0.17, 0.17), dark)
    arms = []
    for x in (-1, 1):
        a = pivot(b, (x * 0.5, -0.1, 0.72))
        rod(a, (0, 0, 0), (x * 0.34, -0.12, -0.28), 0.1, limb_c)
        ball(a, (x * 0.38, -0.2, -0.46), (0.17, 0.17, 0.17), limb_c)
        arms.append(a)
    legs = [limb(root, (x * 0.34, 0.1, 0.46), (x * 0.26, -0.12, -0.38), 0.14, limb_c, dark, 0.19) for x in (-1, 1)]
    return b, {"body": b, "legs": legs, "arms": arms, "wings": []}

def fogwarden(root):
    pale = (206, 196, 240)
    b, rig = _warden(root, (112, 96, 168), pale, (60, 48, 96), (80, 66, 128), (180, 255, 230))
    for i in range(9):
        a = i * math.tau / 9
        cone(b, (math.cos(a) * 0.62, math.sin(a) * 0.55, 0.06), 0.16, 0.0, 0.5, pale, (math.pi, 0, 0))
    for x in (-0.45, 0.0, 0.45):
        ball(b, (x, 0.05, 1.5 - abs(x) * 0.4), (0.1, 0.1, 0.13), (180, 255, 230), True)
    return rig

def rimewarden(root):
    ice, white = (150, 214, 246), (236, 248, 255)
    b, rig = _warden(root, (86, 140, 196), white, (50, 80, 130), (120, 176, 222), (255, 255, 255))
    for i in range(7):
        x = -0.45 + i * 0.15
        cone(b, (x, 0.02, 1.42 - abs(x) * 0.55), 0.09, 0.0, 0.46 - abs(x) * 0.35, ice, (0, x * 1.4, 0))
    for x in (-0.48, -0.24, 0.24, 0.48):
        cone(b, (x, -0.55 + abs(x) * 0.35, 0.3), 0.06, 0.0, 0.3, white, (math.pi, 0, 0))
    return rig

def stormwarden(root):
    volt, slate = (255, 226, 70), (70, 76, 128)
    b, rig = _warden(root, slate, volt, (36, 36, 72), (98, 104, 160), volt)
    for x in (-1, 1):
        pts = ((x * 0.2, 0, 1.2), (x * 0.48, 0, 1.42), (x * 0.34, 0, 1.56), (x * 0.62, 0, 1.86))
        for q, w in zip(pts, pts[1:]):
            rod(b, q, w, 0.05, volt)
        ball(b, (x * 0.62, 0, 1.86), (0.09, 0.09, 0.09), volt, True)
    for pts in (((0.08, -0.6, 0.55), (-0.08, -0.67, 0.4), (0.1, -0.73, 0.22)),):
        for q, w in zip(pts, pts[1:]):
            rod(b, q, w, 0.028, volt)
    return rig

def _chorling(root, body, belly, dark):
    b = pivot(root, (0, 0, 0.3))
    ball(b, (0, 0, 0.24), (0.33, 0.3, 0.27), body)
    ball(b, (0, -0.14, 0.18), (0.24, 0.2, 0.17), belly)
    eyes(b, 0.14, -0.29, 0.31, (26, 30, 56), 0.08, True)
    eyes(b, 0.115, -0.345, 0.345, WHITE, 0.025, True)
    for x in (-1, 1):
        ball(b, (x * 0.23, -0.24, 0.2), (0.055, 0.03, 0.035), (246, 150, 180), True)
    legs = [limb(root, (x * 0.15, -0.02, 0.32), (x * 0.03, -0.05, -0.24), 0.06, body, dark, 0.09) for x in (-1, 1)]
    return b, {"body": b, "legs": legs, "arms": [], "wings": []}

def puffernote(root):
    mint, cream, deep = (150, 224, 190), (244, 250, 226), (76, 160, 140)
    b, rig = _chorling(root, mint, cream, deep)
    for i in range(7):
        a = -1.2 + i * 0.4
        ball(b, (math.sin(a) * 0.3, 0.06, 0.34 + math.cos(a) * 0.28), (0.11, 0.1, 0.11), cream)
    for x in (-1, 1):
        w = pivot(b, (x * 0.3, 0.04, 0.26))
        ball(w, (x * 0.18, 0.02, 0.06), (0.2, 0.04, 0.09), deep)
        rig["wings"].append(w)
    return rig

def mossbell(root):
    moss, leaf, deep = (122, 168, 70), (206, 220, 130), (72, 108, 44)
    b, rig = _chorling(root, moss, leaf, deep)
    cone(b, (0, 0.02, 0.52), 0.3, 0.12, 0.24, (220, 168, 60))
    ball(b, (0, 0.02, 0.66), (0.12, 0.12, 0.08), (220, 168, 60))
    for x in (-1, 1):
        ball(b, (x * 0.16, 0.02, 0.76), (0.15, 0.06, 0.06), moss)
    return rig

def hushcap(root):
    stem, cap, spot = (226, 214, 240), (132, 92, 196), (210, 196, 255)
    b, rig = _chorling(root, stem, (244, 238, 250), (150, 130, 180))
    ball(b, (0, 0.03, 0.54), (0.46, 0.42, 0.2), cap)
    for x, y, z in ((-0.24, -0.26, 0.62), (0.18, -0.3, 0.6), (0.0, -0.1, 0.74), (0.34, -0.02, 0.62)):
        ball(b, (x, y, z), (0.065, 0.065, 0.045), spot, True)
    return rig

def snarl(root):
    """Discord: a knot of thorn root around a cracked chime."""
    root_c, thorn, void, eye = (86, 58, 72), (196, 150, 110), (60, 20, 76), (255, 80, 170)
    b = pivot(root, (0, 0, 0.34))
    ball(b, (0, 0, 0.3), (0.34, 0.3, 0.32), void)
    random.seed(11)
    for i in range(16):
        a, z = random.uniform(0, math.tau), random.uniform(0.05, 0.62)
        q = (math.cos(a) * 0.36, math.sin(a) * 0.3, z)
        w = (math.cos(a + 1.3) * 0.4, math.sin(a + 1.3) * 0.34, random.uniform(0.05, 0.66))
        if q[1] > -0.2 or w[1] > -0.2:
            rod(b, q, w, 0.045, root_c)
        cone(b, (q[0] * 1.2, q[1] * 1.2, q[2]), 0.04, 0.0, 0.18, thorn, (math.sin(a) * -1.5, math.cos(a) * 1.5, 0))
    eyes(b, 0.13, -0.31, 0.34, eye, 0.085)
    legs = [limb(root, (x * 0.24, y, 0.4), (x * 0.24, y * 0.6, -0.34), 0.06, root_c, thorn, 0.08) for x in (-1, 1) for y in (-0.16, 0.2)]
    return {"body": b, "legs": legs, "arms": [], "wings": []}

def shrill(root):
    """Discord: a broken chime that screeches."""
    brass, void, eye, shard = (150, 110, 150), (54, 24, 70), (120, 255, 240), (222, 190, 90)
    b = pivot(root, (0, 0, 0.42))
    cone(b, (0, 0, 0.38), 0.36, 0.18, 0.46, brass)
    ball(b, (0, 0, 0.62), (0.2, 0.2, 0.15), brass)
    ball(b, (0, -0.24, 0.26), (0.19, 0.1, 0.14), void)
    eyes(b, 0.12, -0.27, 0.46, eye, 0.075)
    for x in (-0.2, 0.0, 0.2):
        cone(b, (x, 0.02, 0.8 - abs(x) * 0.5), 0.06, 0.0, 0.24, shard, (0, x * 2.4, 0))
    ball(b, (0, -0.02, 0.02), (0.09, 0.09, 0.11), shard)
    wings = []
    for x in (-1, 1):
        w = pivot(b, (x * 0.28, 0.08, 0.42))
        for dx, dz in ((0.55, 0.3), (0.62, 0.02), (0.44, -0.2)):
            cone(w, (x * dx * 0.5, 0.02, dz * 0.5), 0.1, 0.0, 0.56, void, (0, x * math.atan2(dx, dz), 0))
        wings.append(w)
    return {"body": b, "legs": [], "arms": [], "wings": wings}

def knell(root):
    """Discord: a hunched toll that drags its own broken bell."""
    hide, bell, void, eye = (96, 88, 112), (130, 92, 60), (40, 22, 52), (255, 190, 60)
    b = pivot(root, (0, 0, 0.42))
    ball(b, (0, 0.08, 0.24), (0.4, 0.34, 0.36), hide)
    cone(b, (0, 0.2, 0.62), 0.34, 0.14, 0.4, bell)
    ball(b, (0, -0.22, 0.42), (0.24, 0.18, 0.2), void)
    eyes(b, 0.1, -0.39, 0.46, eye, 0.06)
    arms = []
    for x in (-1, 1):
        a = pivot(b, (x * 0.38, -0.04, 0.38))
        rod(a, (0, 0, 0), (x * 0.2, -0.12, -0.5), 0.1, hide)
        ball(a, (x * 0.23, -0.14, -0.6), (0.17, 0.17, 0.15), void)
        arms.append(a)
    legs = [limb(root, (x * 0.2, 0.05, 0.42), (x * 0.05, -0.05, -0.34), 0.11, hide, void, 0.14) for x in (-1, 1)]
    return {"body": b, "legs": legs, "arms": arms, "wings": []}

def cindersong(root):
    coral, cream, flame = (240, 128, 76), (255, 232, 180), (255, 190, 50)
    b, rig = _chorling(root, coral, cream, (170, 70, 50))
    for x, h in ((-0.14, 0.2), (0.0, 0.34), (0.14, 0.24)):
        cone(b, (x, 0.02, 0.48 + h / 2), 0.09, 0.0, h, flame, (0, x * 1.5, 0))
    return rig

def knockroot(root):
    bark, pale, leaf = (160, 112, 74), (222, 190, 140), (108, 160, 70)
    b, rig = _chorling(root, bark, pale, (100, 70, 46))
    cone(b, (0, 0.02, 0.5), 0.26, 0.2, 0.16, bark)
    cone(b, (0, 0.02, 0.6), 0.18, 0.18, 0.04, pale)
    for x in (-0.28, 0.28):
        rod(b, (x * 0.6, 0.02, 0.52), (x, 0.02, 0.76), 0.035, bark)
        ball(b, (x, 0.02, 0.8), (0.09, 0.06, 0.07), leaf)
    return rig

def thundersnoot(root):
    gold, cream, slate = (250, 212, 70), (255, 244, 200), (90, 82, 140)
    b, rig = _chorling(root, gold, cream, slate)
    ball(b, (0, -0.33, 0.22), (0.11, 0.09, 0.085), (246, 140, 150))
    for x in (-1, 1):
        pts = ((x * 0.2, 0.02, 0.46), (x * 0.36, 0.02, 0.58), (x * 0.26, 0.02, 0.68), (x * 0.42, 0.02, 0.84))
        for q, w in zip(pts, pts[1:]):
            rod(b, q, w, 0.04, slate)
    return rig

def glimmermoth(root):
    fur, cream, wing = (244, 226, 250), (255, 250, 230), (180, 150, 250)
    b, rig = _chorling(root, fur, cream, (150, 120, 190))
    for x in (-1, 1):
        rod(b, (x * 0.1, -0.05, 0.48), (x * 0.24, -0.05, 0.76), 0.018, wing)
        ball(b, (x * 0.24, -0.05, 0.78), (0.055, 0.055, 0.055), (255, 232, 120), True)
        w = pivot(b, (x * 0.26, 0.12, 0.3))
        ball(w, (x * 0.24, 0.02, 0.18), (0.25, 0.04, 0.22), wing)
        ball(w, (x * 0.18, 0.02, -0.12), (0.17, 0.04, 0.14), (250, 170, 220))
        ball(w, (x * 0.27, -0.03, 0.2), (0.09, 0.02, 0.08), (255, 236, 130), True)
        rig["wings"].append(w)
    return rig

def murmur(root):
    """A shy fragment of the broken weather-song."""
    core, halo = (255, 244, 190), (160, 230, 255)
    b = pivot(root, (0, 0, 0.4))
    ball(b, (0, 0, 0.24), (0.19, 0.18, 0.2), core, True)
    cone(b, (0, 0.02, 0.5), 0.11, 0.0, 0.24, core, (0, 0.5, 0))
    eyes(b, 0.075, -0.18, 0.26, (46, 60, 96), 0.045, True)
    for i in range(6):
        a = i * math.tau / 6
        ball(b, (math.cos(a) * 0.34, math.sin(a) * 0.2, 0.22 + math.sin(a * 2) * 0.12), (0.045, 0.045, 0.045), halo, True)
    return {"body": b, "legs": [], "arms": [], "wings": []}

def lanternsnail(root):
    """Reedmarsh grazer: a luminescent shell with a nest of curled reeds."""
    moss, deep, fern = (99, 169, 101), (27, 80, 71), (170, 219, 120)
    shell, amber, seam = (61, 106, 95), (249, 192, 79), (159, 111, 47)
    b = pivot(root, (0, 0.02, 0.24))
    ball(b, (0, -0.01, -0.02), (0.36, 0.60, 0.20), deep)
    ball(b, (0, -0.08, 0.06), (0.35, 0.50, 0.20), moss)
    ball(b, (0, 0.21, 0.42), (0.39, 0.40, 0.47), shell)
    for side in (-1, 1):
        ball(b, (side * 0.28, 0.21, 0.45), (0.12, 0.31, 0.36), seam)
        ball(b, (side * 0.33, 0.21, 0.45), (0.085, 0.245, 0.29), amber)
        pts = []
        for i in range(24):
            a = i / 23 * math.tau * 1.38
            r = 0.239 * (1 - 0.92 * i / 23)
            pts.append((side * 0.414, 0.19 + math.cos(a) * r, 0.44 + math.sin(a) * r * 1.13))
        for u, v in zip(pts, pts[1:]):
            rod(b, u, v, 0.017, seam)
    ball(b, (0, -0.37, 0.16), (0.26, 0.23, 0.20), moss)
    ball(b, (0, -0.47, 0.09), (0.18, 0.16, 0.13), fern)
    ball(b, (0, -0.616, 0.116), (0.088, 0.025, 0.019), deep)
    arms = []
    for side in (-1, 1):
        a = pivot(b, (side * 0.11, -0.43, 0.24))
        rod(a, (0, 0, 0), (side * 0.09, -0.07, 0.31), 0.035, moss)
        ball(a, (side * 0.09, -0.07, 0.31), (0.084, 0.08, 0.078), fern)
        ball(a, (side * 0.086, -0.128, 0.31), (0.036, 0.031, 0.04), BLACK, True)
        ball(a, (side * 0.075, -0.151, 0.33), (0.014, 0.012, 0.015), WHITE, True)
        arms.append(a)
    for x,y,z in [(-0.12,0.25,.87),(0.09,.39,.83),(0.17,.21,.82)]:
        rod(b,(x,y,z),(x*.9,y+.12,z+.17),.018,deep)
        l=ball(b,(x*.9,y+.12,z+.17),(.070,.106,.026),fern)
        l.rotation_euler.x = .5
    return {"body": b, "legs": [], "arms": arms, "wings": []}


def rimehare(root):
    """Glasswater snow runner: frosted ears, dark mitts and a crystal ruff."""
    fur, snow, ink, ice = (171, 207, 227), (236, 248, 246), (51, 80, 114), (91, 197, 222)
    b = pivot(root, (0, 0, .38))
    ball(b, (0, .12, .16), (.33, .36, .30), fur)
    ball(b, (0, -.20, .26), (.25, .24, .28), snow)
    ball(b, (0, -.29, .54), (.28, .26, .26), snow)
    for s in (-1, 1):
        ear = ball(b, (s*.15, -.21, .89), (.103, .116, .305), fur)
        ear.rotation_euler.y = s*.25
        inner = ball(b, (s*.15, -.307, .92), (.051, .033, .204), ice)
        inner.rotation_euler.y = s*.25
        ball(b, (s*.18, -.44, .45), (.14,.12,.108), snow)
        ball(b, (s*.14, -.515, .58), (.067,.043,.082), ink, True)
        ball(b, (s*.137-.014, -.552, .607), (.022,.010,.024), (255,248,221), True)
        cone(b, (s*.23, -.35, .29), .08,.01,.25, ice, (math.pi, s*.54, 0))
    ball(b, (0, -.56, .495), (.062, .047, .045), (112,86,125))
    ball(b, (0, .43, .22), (.15,.13,.13), snow)
    arms = [limb(b,(s*.18,-.24,.10),(s*.04,-.10,-.33),.07,fur,ink,.082) for s in (-1,1)]
    legs = []
    for s in (-1,1):
        leg=pivot(root,(s*.224,.18,.33))
        ball(leg,(s*.022,-.015,-.041),(.134,.169,.20),fur)
        ball(leg,(s*.02,-.095,-.231),(.124,.226,.075),ink)
        ball(leg,(s*.018,-.194,-.198),(.097,.111,.032),ice)
        legs.append(leg)
    return {"body":b,"legs":legs,"arms":arms,"wings":[]}


def cloudray(root):
    """Cloudgrove sky ray: a paper-kite shape with long fins and a tassel tail."""
    plum, blue, pearl, gold = (66,56,113), (106,159,205), (222,238,234), (249,193,90)
    b=pivot(root,(0,0,.28))
    ball(b,(0,.06,.34),(.31,.54,.17),blue)
    ball(b,(0,-.11,.25),(.27,.42,.11),pearl)
    ball(b,(0,-.31,.36),(.31,.26,.16),blue)
    for s in (-1,1):
        ball(b,(s*.135,-.51,.39),(.063,.050,.068),plum,True)
        ball(b,(s*.141-.015,-.551,.413),(.015,.010,.021),WHITE,True)
        cone(b,(s*.20,-.52,.43),.09,.006,.25,plum,(math.pi*.52,s*.37,0))
    ball(b,(0,-.551,.30),(.085,.017,.023),plum)
    wings=[]
    for s in (-1,1):
        w=pivot(b,(s*.18,.02,.32))
        fin=ball(w,(s*.34,.035,.01),(.405,.35,.06),plum)
        fin.rotation_euler.z=s*.28
        fin=ball(w,(s*.32,-.005,.047),(.37,.285,.045),blue)
        fin.rotation_euler.z=s*.25
        cone(w,(s*.60,.07,.018),.175,.0,.49,blue,(0,s*math.pi/2,-s*.34))
        rod(w,(s*.10,-.12,.091),(s*.55,-.04,.072),.018,gold)
        for i in range(2):
            ball(w,(s*(.42+i*.12),-.083+i*.11,.073),(.067,.11,.018),pearl)
        wings.append(w)
    tail=pivot(b,(0,.49,.29))
    tail_points=[(0,0,0),(.06,.26,-.02),(.12,.53,-.12),(.03,.75,-.03)]
    for u,v in zip(tail_points,tail_points[1:]):
        rod(tail,u,v,.035,plum)
    l=ball(tail,(.03,.75,-.03),(.102,.15,.036),gold)
    l.rotation_euler.z=-.3
    return {"body":b,"legs":[],"arms":[tail],"wings":wings}

def kilnback(root):
    """Emberdeep salamander carrying a ridge of firelit ceramic plates."""
    soot, rust, ember = (70,41,50), (166,69,49), (254,149,55)
    ochre, cream = (235,108,51), (255,224,133)
    b=pivot(root,(0,0,.27))
    ball(b,(0,.13,.15),(.33,.46,.24),soot)
    ball(b,(0,.03,.23),(.29,.41,.21),rust)
    ball(b,(0,-.35,.20),(.31,.27,.20),rust)
    ball(b,(0,-.49,.125),(.27,.22,.13),ochre)
    for s in (-1,1):
        ball(b,(s*.18,-.483,.28),(.095,.089,.093),soot)
        ball(b,(s*.188,-.552,.292),(.062,.033,.061),cream,True)
        ball(b,(s*.183,-.582,.292),(.024,.012,.034),BLACK,True)
        ball(b,(s*.17,-.66,.119),(.028,.014,.022),soot)
    legs=[]
    for s in (-1,1):
        for y in (-.31,.26):
            p=pivot(b,(s*.24,y,.031))
            rod(p,(0,0,0),(s*.18,-.024,-.11),.064,soot)
            ball(p,(s*.22,-.081,-.17),(.093,.102,.043),rust)
            for t in range(3):
                ball(p,(s*.234+(t-1)*.036,-.139,-.162),(.019,.048,.025),ember)
            legs.append(p)
    for j,(y,z,w) in enumerate([(-.19,.423,.19),(.045,.48,.24),(.26,.43,.21),(.45,.33,.16)]):
        l=box(b,(0,y,z),(w*2,.17,.126),soot,(.07,j*.09,.1))
        box(b,(0,y-.048,z+.065),(w*1.66,.045,.024),ember)
        cone(b,(.03,y+.02,z+.09),.062,.006,.154,ochre,(.14,.33,0))
    t=pivot(b,(0,.48,.075))
    tails=[(0,0,0),(.10,.29,.02),(.28,.50,.12),(.31,.69,.30),(.23,.77,.39)]
    for i,(u,v) in enumerate(zip(tails,tails[1:])):
        rod(t,u,v,.111-i*.024,rust)
        ball(t,v,(.091-i*.018,.095-i*.018,.085-i*.015),ember if i==3 else soot)
    return {"body":b,"legs":legs,"arms":[t],"wings":[]}


def starspool(root):
    """Starfall Heights spider with a midnight body and a luminous silk spool."""
    navy, blue, warm = (46,47,88), (91,101,157), (225,176,94)
    lilac, silk=(167,161,235),(237,231,194)
    b=pivot(root,(0,0,.31))
    ball(b,(0,.22,.31),(.35,.39,.31),navy)
    ball(b,(0,-.22,.14),(.27,.26,.20),blue)
    ball(b,(0,.20,.54),(.26,.28,.14),lilac)
    for a in range(8):
        t=a*math.tau/8
        ball(b,(.206*math.cos(t),.20+.23*math.sin(t),.589),(.043,.036,.035),warm,True)
    for s in (-1,1):
        ball(b,(s*.119,-.430,.191),(.071,.048,.079),navy,True)
        ball(b,(s*.132,-.463,.208),(.035,.019,.033),silk,True)
        ball(b,(s*.192,-.380,.093),(.059,.048,.067),lilac)
    legs=[]
    for s in (-1,1):
        for i,y in enumerate((-.24,-.04,.15,.33)):
            p=pivot(b,(s*.22,y,.14))
            knee=(s*(.28+(.04 if i in (1,2) else 0)), (i-1.5)*.15,.11)
            foot=(s*(.40+(.04 if i in (1,2) else 0)),(i-1.5)*.15-.07,-.345)
            rod(p,(0,0,0),knee,.050,navy)
            ball(p,knee,(.068,.066,.062),lilac)
            rod(p,knee,foot,.039,blue)
            ball(p,foot,(.051,.048,.039),warm)
            legs.append(p)
    return {"body":b,"legs":legs,"arms":[],"wings":[]}


def hushbloom(root):
    """Silent Root mimic: white-tipped petals conceal a dark, two-eyed mouth."""
    bark, plum, iris = (53,72,60),(86,48,102),(155,88,156)
    lime, pale = (187,212,130),(255,213,174)
    b=pivot(root,(0,0,.39))
    ball(b,(0,.03,.19),(.23,.22,.36),bark)
    cone(b,(0,.055,.49),.24,.13,.34,bark,(.12,0,0))
    for s in (-1,1):
        l=ball(b,(s*.19,.01,.28),(.21,.085,.087),lime)
        l.rotation_euler.y=-s*.50
    mouth=pivot(b,(0,-.14,.66))
    ball(mouth,(0,.02,.03),(.39,.19,.27),plum)
    for i in range(6):
        a=i*math.tau/6
        x,z=math.cos(a),math.sin(a)
        pet=ball(mouth,(x*.31,-.01,z*.28+.05),(.105,.079,.215),iris)
        pet.rotation_euler.y=math.atan2(x,z)
        pet=ball(mouth,(x*.458,-.047,z*.42+.05),(.066,.05,.104),pale)
        pet.rotation_euler.y=math.atan2(x,z)
    ball(mouth,(0,-.17,.045),(.245,.085,.172),(31,25,48),True)
    for s in (-1,1):
        ball(mouth,(s*.098,-.241,.071),(.044,.022,.058),lime,True)
        cone(mouth,(s*.15,-.249,-.051),.026,.003,.084,pale)
    legs=[]
    for s in (-1,1):
        for y in (-.13,.16):
            p=pivot(root,(s*.12,y,.36))
            rod(p,(0,0,0),(s*.14,y*.72,-.14),.067,bark)
            rod(p,(s*.14,y*.72,-.14),(s*.24,y*1.10,-.31),.047,bark)
            ball(p,(s*.25,y*1.28,-.315),(.102,.084,.044),(116,127,76))
            legs.append(p)
    return {"body":b,"legs":legs,"arms":[mouth],"wings":[]}

def pealbud(root):
    """An orchard bud that grew in a lost bell and learned to walk in it."""
    metal, shadow, shine = (191,129,60), (91,57,47), (247,204,108)
    leaf, pale, petal = (107,174,79), (214,224,135), (239,165,172)
    b=pivot(root,(0,0,.34))
    cone(b,(0,.02,.32),.375,.208,.43,metal)
    cone(b,(0,.02,.112),.424,.378,.088,shine)
    ball(b,(0,-.073,.063),(.283,.253,.085),shadow)
    ball(b,(0,-.342,.379),(.224,.065,.107),shadow,True)
    for s in (-1,1):
        ball(b,(s*.092,-.396,.388),(.048,.026,.054),pale,True)
        ball(b,(s*.087,-.416,.395),(.021,.011,.026),BLACK,True)
        g=ball(b,(s*.15,-.17,.106),(.063,.11,.055),metal)
        g.rotation_euler.y=s*.35
    ball(b,(0,.01,.60),(.12,.105,.16),leaf)
    for i in range(5):
        t=i*math.tau/5
        g=ball(b,(math.cos(t)*.165,math.sin(t)*.16,.71),(.107,.081,.056),petal)
        g.rotation_euler.z=t
    ball(b,(0,0,.751),(.102,.091,.062),shine,True)
    legs=[]
    for s in (-1,1):
        p=pivot(root,(s*.19,.03,.375))
        rod(p,(0,0,0),(s*.081,-.035,-.272),.067,leaf)
        ball(p,(s*.095,-.10,-.278),(.091,.127,.065),leaf)
        legs.append(p)
    return {"body":b,"legs":legs,"arms":[],"wings":[]}


def rainwick(root):
    """A root lantern on two legs. A curled leaf keeps its rainlight burning."""
    teal, dark, jade, sky = (57,147,139), (34,79,77), (134,188,107), (169,236,225)
    b=pivot(root,(0,0,.42))
    ball(b,(0,0,.24),(.285,.244,.355),teal)
    ball(b,(0,-.169,.202),(.198,.111,.259),sky)
    ball(b,(0,-.259,.268),(.152,.022,.096),dark,True)
    for s in (-1,1):
        ball(b,(s*.059,-.28,.277),(.032,.013,.044),(242,246,171),True)
        for k in range(3):
            y,z = -.16-.04*k,.06+.065*k
            rod(b,(s*.18,y,z),(s*.243,y+.078,z+.043),.022,dark)
    crown=pivot(b,(0,.02,.58))
    cap=ball(crown,(0,.075,.055),(.465,.35,.092),jade)
    cap.rotation_euler.x=.19
    rod(crown,(-.34,-.135,.036),(.295,.18,.112),.025,dark)
    for x,y,z in [(-.29,-.137,-.043),(.263,-.146,-.062),(.363,.12,-.07)]:
        ball(crown,(x,y,z),(.043,.045,.071),sky,True)
    cone(crown,(0,.06,.258),.072,.013,.30,jade,(.24,.5,0))
    legs=[]
    for s in (-1,1):
        p=pivot(root,(s*.13,0,.445))
        rod(p,(0,0,0),(s*.067,-.05,-.29),.052,dark)
        ball(p,(s*.07,-.10,-.31),(.100,.143,.048),teal)
        legs.append(p)
    arms=[limb(b,(s*.245,.0,.32),(s*.124,-.10,-.26),.048,jade,dark,.058) for s in (-1,1)]
    return {"body":b,"legs":legs,"arms":[*arms,crown],"wings":[]}


def echoburl(root):
    """A voice trapped in a walking knot of wood, with split tuning-fork antlers."""
    bark, old, moss, glow = (115,87,72), (65,55,68), (136,150,94), (200,197,255)
    b=pivot(root,(0,.04,.45))
    ball(b,(0,.135,.23),(.37,.42,.31),old)
    ball(b,(0,-.13,.44),(.36,.30,.35),bark)
    ball(b,(0,-.378,.47),(.264,.08,.232),old)
    ball(b,(0,-.449,.471),(.190,.025,.158),(42,40,62),True)
    for s in (-1,1):
        ball(b,(s*.092,-.479,.495),(.049,.01,.058),glow,True)
        rod(b,(s*.25,-.03,.62),(s*.401,.036,.86),.075,old)
        rod(b,(s*.401,.036,.86),(s*.424,.041,1.12),.052,bark)
        rod(b,(s*.401,.036,.86),(s*.565,.026,1.05),.041,bark)
        ball(b,(s*.424,.041,1.12),(.066,.062,.061),glow,True)
        ball(b,(s*.565,.026,1.05),(.050,.047,.047),glow,True)
        ball(b,(s*.31,.16,.38),(.125,.16,.103),moss)
        cone(b,(s*.315,.34,.12),.116,.035,.153,bark,(.36,.23,0))
    legs=[]
    for s in (-1,1):
        for y in (-.18,.25):
            p=pivot(root,(s*.216,y,.48))
            rod(p,(0,0,0),(s*.15,.026,-.18),.088,old)
            rod(p,(s*.15,.026,-.18),(s*.165,-.039,-.352),.071,bark)
            ball(p,(s*.18,-.097,-.374),(.096,.137,.051),moss)
            legs.append(p)
    return {"body":b,"legs":legs,"arms":[],"wings":[]}

KINDS = {f.__name__: f for f in (imp, wisp, beetle, golem, skeleton, bat, treant, yeti, scorpion, boss, drizzlet, fogwarden, rimewarden, stormwarden, puffernote, mossbell, hushcap, snarl, shrill, knell, cindersong, knockroot, thundersnoot, glimmermoth, murmur, lanternsnail, rimehare, cloudray, kilnback, starspool, hushbloom, pealbud, rainwick, echoburl)}

def pose(r, rest, col):
    for o, (loc, rot) in rest.items():
        o.location, o.rotation_euler = loc, rot
    b, legs, arms, wings = r["body"], r["legs"], r["arms"], r["wings"]
    b.scale = (1, 1, 1)
    flap = 0.0
    if col < 4:
        s = math.sin(col / 4 * math.tau)
        b.location.z += s * 0.03
        b.scale = (1 + s * 0.02, 1 + s * 0.02, 1 - s * 0.025)
        for i, a in enumerate(arms):
            a.rotation_euler.x += s * 0.12
        flap = (0.55, 0.0, -0.55, 0.0)[col]
    elif col < 10:
        a = (col - 4) / 6 * math.tau
        s = math.sin(a)
        for i, leg in enumerate(legs):
            side = 1 if (i % 2 == 0) else -1
            if len(legs) > 2:                      # scuttling: swing around Z, lift alternately
                leg.rotation_euler.z += s * side * 0.45
                leg.location.z += max(0.0, math.cos(a) * side) * 0.09
            else:
                leg.rotation_euler.x += s * side * 0.7
                leg.location.z += max(0.0, math.cos(a) * side) * 0.1
        for i, arm in enumerate(arms):
            arm.rotation_euler.x += s * (-0.5 if i == 0 else 0.5)
        b.location.z += abs(math.cos(a)) * 0.07 - 0.02
        b.rotation_euler.y = s * 0.09
        flap = math.sin(a) * 0.75
    elif col < 14:
        i = col - 10
        b.rotation_euler.x = (-0.22, -0.34, 0.42, 0.18)[i]
        b.location.y += (0.06, 0.12, -0.24, -0.1)[i]
        for arm in arms:
            arm.rotation_euler.x += (-1.0, -1.9, -0.5, -0.2)[i]
        b.scale = ((1, 1, 1), (0.96, 0.96, 1.08), (1.1, 1.1, 0.88), (1, 1, 1))[i]
        flap = (0.8, 1.0, -0.7, 0.0)[i]
    else:
        b.rotation_euler = (-0.35, 0.18, 0)
        b.scale = (1.1, 1.1, 0.86)
        for i, arm in enumerate(arms):
            arm.rotation_euler.y += 0.8 if i == 0 else -0.8
        flap = -0.4
    for i, w in enumerate(wings):
        w.rotation_euler.y = flap * (1 if i == 0 else -1)

def render_kind(name):
    size = 192 if name == "boss" or name.endswith("warden") else 96
    render_heroes.W = render_heroes.H = 96
    sc = setup_scene()
    sc.render.resolution_x = sc.render.resolution_y = size
    root = pivot(None, (0, 0, 0.18 if name == "boss" or name.endswith("warden") else {"scorpion": 0.12}.get(name, 0.0)))
    # The attack and flight poses need room to bank without clipping the atlas cell.
    fit = {"lanternsnail": 0.82, "rimehare": 0.83, "cloudray": 0.73, "kilnback": 0.78, "starspool": 0.78, "hushbloom": 0.80, "pealbud": 0.78, "rainwick": 0.78, "echoburl": 0.78}.get(name, 1.0)
    root.scale = (fit, fit, fit)
    if fit < 1.0:
        root.location.z += {"cloudray": 0.43, "kilnback": 0.58, "starspool": 0.31, "hushbloom": 0.30, "pealbud": 0.37, "rainwick": 0.41, "echoburl": 0.44}.get(name, 0.25)  # preserve the outline at the lowest attack pose
    rig = KINDS[name](root)
    bpy.context.view_layer.update()
    rest = {o: (o.location.copy(), o.rotation_euler.copy()) for o in bpy.data.objects if o.type == "EMPTY" and o is not root}
    sheet = np.zeros((size * 8, size * COLS, 4), dtype=np.float32)
    sc.render.filepath = tmp = os.path.join(tempfile.gettempdir(), f"bellroot_foe_{os.getpid()}_{name}.png")
    for d in range(8):
        root.rotation_euler = (0, 0, d * math.pi / 4)
        for col in range(COLS):
            pose(rig, rest, col)
            bpy.ops.render.render(write_still=True)
            img = bpy.data.images.load(tmp, check_existing=False)
            px = np.empty(size * size * 4, dtype=np.float32)
            img.pixels.foreach_get(px)
            bpy.data.images.remove(img)
            y = (7 - d) * size
            sheet[y:y + size, col * size:(col + 1) * size] = outline(px.reshape(size, size, 4))
    out = bpy.data.images.new("sheet", size * COLS, size * 8, alpha=True)
    out.pixels.foreach_set(sheet.ravel())
    out.filepath_raw = os.path.join(OUT, name + ".png")
    out.file_format = "PNG"
    out.save()
    print("SHEET", name, flush=True)

if __name__ == "__main__":
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    for n in args or KINDS:
        render_kind(n)
