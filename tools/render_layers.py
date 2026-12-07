"""Modular frog: body, outfit, hat and weapon rendered as separate layers with a depth map each.
blender -b --factory-startup -P tools/render_layers.py
Output art/layers/<pose>_<layer>.png (colour) and ..._d.png (distance from camera, darker is nearer).
Sheets match render_heroes.py: 15 columns by 8 directions."""
import bpy, math, os, sys, tempfile
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import render_heroes as rh
from render_heroes import ball, box, cone, rod, pivot, W, H, COLS, SKIN, BELLY, WHITE, BLACK, GOLD, WOOD, STEEL, PINK

OUT = os.path.join(rh.ROOT, "art", "layers")
# pose set -> (kind understood by render_heroes.pose, weapon types that use it)
POSES = {"cast": ("priest", ("staff",)), "melee": ("windhook", ("sword", "hook")), "heavy": ("knight", ("hammer",)), "shoot": ("archer", ("bow",))}
HATS = ("hood", "wizard", "helm")
RED, LEATHER, DARK_LEATHER = (150, 40, 62), (150, 98, 56), (96, 60, 38)
CREAM, VIOLET, GREEN, GEM = (236, 226, 196), (96, 74, 170), (44, 128, 84), (130, 240, 255)
# three tiers of each armour: main, trim, accent
ROBE = ((CREAM, GOLD, VIOLET), ((176, 218, 232), STEEL, (44, 128, 140)), ((122, 92, 188), GOLD, (240, 120, 170)))
JERKIN = ((LEATHER, DARK_LEATHER, GREEN), ((108, 92, 62), STEEL, (50, 112, 104)), ((100, 62, 118), GOLD, (196, 60, 92)))
PLATE = ((STEEL, GOLD, RED), ((214, 230, 246), STEEL, (48, 96, 180)), ((238, 188, 60), (255, 236, 150), VIOLET))
# weapon tiers: metal, gem
METAL = ((GOLD, GEM), ((206, 224, 244), (120, 220, 255)), ((178, 128, 236), (255, 150, 220)))

def build(pose_name):
    """Returns the rig and {layer: [objects]}."""
    layers = {}
    seen = set()
    def claim(name):
        new = [o for o in bpy.data.objects if o.type == "MESH" and o not in seen]
        seen.update(new)
        layers[name] = new

    r = {}
    root = r["root"] = pivot(None, (0, 0, 0))
    torso = r["torso"] = pivot(root, (0, 0, 0.36))
    head = r["head"] = pivot(torso, (0, 0, 0.55))
    for side, x in (("l", 0.2), ("r", -0.2)):
        r["leg_" + side] = pivot(root, (x, 0, 0.36))
    for side, x in (("l", 0.31), ("r", -0.31)):
        arm = r["arm_" + side] = pivot(torso, (x, 0, 0.46))
        r["hand_" + side] = pivot(arm, (x * 0.5, -0.07, -0.31))
    weapon = r["weapon"] = pivot(r["hand_r"], (-0.13, -0.08, 0))

    # ---- bare frog ----
    for side, x in (("l", 0.2), ("r", -0.2)):
        leg = r["leg_" + side]
        rod(leg, (0, 0, 0), (x * 0.15, -0.02, -0.28), 0.09, SKIN)
        ball(leg, (x * 0.2, -0.1, -0.3), (0.15, 0.23, 0.065), SKIN)
        for t in (-0.09, 0.0, 0.09):
            ball(leg, (x * 0.2 + t, -0.31, -0.32), (0.045, 0.06, 0.04), SKIN)
    ball(torso, (0, 0, 0.24), (0.29, 0.22, 0.33), SKIN)
    ball(torso, (0, -0.1, 0.24), (0.2, 0.15, 0.24), BELLY)
    ball(head, (0, -0.02, 0.22), (0.44, 0.35, 0.28), SKIN)
    ball(head, (0, -0.1, 0.12), (0.35, 0.28, 0.15), BELLY)
    r["eyes"], r["lids"] = [], []
    for x in (-0.22, 0.22):
        ball(head, (x, -0.1, 0.45), (0.17, 0.16, 0.17), SKIN)
        r["eyes"].append(ball(head, (x, -0.21, 0.47), (0.125, 0.08, 0.125), WHITE, True))
        r["eyes"].append(ball(head, (x * 0.94, -0.29, 0.46), (0.062, 0.035, 0.078), BLACK, True))
        r["eyes"].append(ball(head, (x * 0.94 - 0.025, -0.325, 0.49), (0.022, 0.012, 0.022), WHITE, True))
        r["lids"].append(box(head, (x, -0.31, 0.455), (0.2, 0.03, 0.04), BLACK))
        ball(head, (x * 1.45, -0.29, 0.17), (0.075, 0.035, 0.05), PINK, True)
    box(head, (0, -0.372, 0.19), (0.28, 0.02, 0.026), BLACK)
    for side, x in (("l", 0.31), ("r", -0.31)):
        rod(r["arm_" + side], (0, 0, 0), (x * 0.45, -0.05, -0.26), 0.085, SKIN)
        ball(r["hand_" + side], (0, 0, 0), (0.095, 0.095, 0.095), SKIN)
    claim("body")

    # ---- armour, three tiers of each weight ----
    def sleeves(rgb, reach):
        for side, x in (("l", 0.31), ("r", -0.31)):
            rod(r["arm_" + side], (0, 0, 0), (x * 0.45 * reach, -0.05 * reach, -0.26 * reach), 0.108, rgb)

    for t, (main, trim, accent) in enumerate(ROBE):
        cone(torso, (0, 0, 0.2), 0.45, 0.23, 0.68, main)
        cone(torso, (0, 0, -0.1), 0.455, 0.445, 0.08, trim)
        box(torso, (0, -0.33, 0.28), (0.15, 0.06, 0.5), accent, (-0.3, 0, 0))
        sleeves(main, 0.85)
        if t >= 1:      # a short mantle over the shoulders
            cone(torso, (0, 0, 0.47), 0.37, 0.24, 0.17, accent)
            cone(torso, (0, 0, 0.39), 0.375, 0.365, 0.035, trim)
        if t == 2:
            ball(torso, (0, -0.35, 0.44), (0.075, 0.05, 0.085), GEM, True)
            box(torso, (0, 0.32, 0.18), (0.5, 0.07, 0.7), accent, (0.22, 0, 0))
        claim("robe%d" % t)

    for t, (main, trim, accent) in enumerate(JERKIN):
        cone(torso, (0, 0, 0.29), 0.37, 0.24, 0.48, main)
        cone(torso, (0, 0, 0.11), 0.385, 0.375, 0.09, trim if t else DARK_LEATHER)
        box(torso, (0, -0.35, 0.11), (0.11, 0.05, 0.09), GOLD)
        rod(torso, (-0.2, -0.28, 0.5), (0.24, -0.33, 0.14), 0.035, DARK_LEATHER)
        box(torso, (0, 0.28, 0.27), (0.5, 0.07, 0.56), accent, (0.22, 0, 0))
        sleeves(DARK_LEATHER if t == 0 else main, 0.6)
        if t >= 1:
            for x in (-0.31, 0.31):
                ball(torso, (x, 0, 0.5), (0.13, 0.15, 0.09), trim)
            for x in (-0.14, 0.14):
                ball(torso, (x, -0.34, 0.26), (0.035,) * 3, STEEL)
        if t == 2:
            ball(torso, (0, -0.38, 0.11), (0.055, 0.04, 0.055), GEM, True)
            cone(torso, (0, 0, 0.52), 0.3, 0.22, 0.1, accent)
        claim("leather%d" % t)

    for t, (main, trim, accent) in enumerate(PLATE):
        cone(torso, (0, 0, 0.27), 0.42, 0.26, 0.56, main)
        cone(torso, (0, 0, 0.02), 0.435, 0.425, 0.09, trim)
        box(torso, (0, -0.32, 0.34), (0.24, 0.07, 0.32), accent)
        box(torso, (0, -0.36, 0.37), (0.07, 0.03, 0.2), trim)
        for x in (-0.34, 0.34):
            ball(torso, (x, 0, 0.5), (0.18 + t * 0.025, 0.2 + t * 0.02, 0.13 + t * 0.015), main)
            ball(torso, (x, -0.17, 0.52), (0.05, 0.04, 0.05), trim)
            if t >= 1:
                cone(torso, (x * 1.15, 0, 0.64), 0.07, 0.0, 0.2, trim, (0, x * 1.4, 0))
        box(torso, (0, 0.31, 0.22), (0.56, 0.07, 0.68), accent, (0.2, 0, 0))
        sleeves(main, 1.0)
        if t == 2:
            ball(torso, (0, -0.39, 0.37), (0.07, 0.05, 0.08), GEM, True)
        claim("plate%d" % t)

    # ---- hats ----
    ball(head, (0, 0.23, 0.32), (0.47, 0.27, 0.4), CREAM)
    for i in range(20):
        a = i * math.tau / 20
        ball(head, (math.cos(a) * 0.3, math.sin(a) * 0.2, 0.9), (0.05, 0.05, 0.035), GOLD, True)
    claim("hood")

    hat = pivot(head, (0, 0.1, 0.66))
    hat.rotation_euler = (-0.14, 0, 0)
    cone(hat, (0, 0, 0), 0.5, 0.46, 0.06, (70, 52, 124))
    cone(hat, (0, 0, 0.08), 0.31, 0.27, 0.1, GOLD)
    cone(hat, (0, 0, 0.29), 0.27, 0.11, 0.34, VIOLET)
    cone(hat, (0.07, 0.05, 0.52), 0.11, 0.0, 0.25, VIOLET, (-0.4, 0.55, 0))
    ball(hat, (0, -0.24, 0.22), (0.055, 0.04, 0.055), GEM, True)
    claim("wizard")

    ball(head, (0, 0.03, 0.55), (0.42, 0.36, 0.2), STEEL)
    box(head, (0, -0.28, 0.6), (0.62, 0.1, 0.07), GOLD)
    for i in range(5):
        ball(head, (0, -0.1 + i * 0.1, 0.8 - i * i * 0.012), (0.07, 0.1, 0.12), (214, 54, 60))
    claim("helm")

    # ---- regalia for advanced classes: pale, so the game can tint each one ----
    pale, shade = (238, 238, 238), (168, 168, 168)
    cone(head, (0, 0.06, 0.7), 0.25, 0.27, 0.09, shade)
    for i in range(7):
        a = i * math.tau / 7
        cone(head, (math.cos(a) * 0.23, 0.06 + math.sin(a) * 0.23, 0.84), 0.065, 0.0, 0.22, pale)
    claim("crown")
    for x in (-1, 1):
        rod(head, (x * 0.2, 0.08, 0.6), (x * 0.42, 0.08, 0.95), 0.045, pale)
        rod(head, (x * 0.42, 0.08, 0.95), (x * 0.4, 0.08, 1.18), 0.035, pale)
        rod(head, (x * 0.36, 0.08, 0.86), (x * 0.62, 0.08, 0.98), 0.032, shade)
    claim("antlers")
    for i in range(18):
        a = i * math.tau / 18
        ball(head, (math.cos(a) * 0.34, 0.04 + math.sin(a) * 0.3, 1.04), (0.05, 0.05, 0.04), pale, True)
    claim("halo")
    ball(head, (0, -0.31, 0.09), (0.35, 0.13, 0.12), pale)
    box(head, (0, -0.4, 0.17), (0.56, 0.05, 0.05), shade)
    box(head, (0.2, 0.22, 0.02), (0.12, 0.06, 0.4), shade, (0.5, 0.2, 0))
    claim("veil")
    for i in range(11):
        a = i * math.tau / 11
        ball(torso, (math.cos(a) * 0.33, math.sin(a) * 0.27, 0.52), (0.14, 0.13, 0.11), pale if i % 2 else shade)
    claim("mantle")
    cone(torso, (0, 0.3, 0.06), 0.66, 0.34, 0.9, pale, (0.16, 0, 0))
    cone(torso, (0, 0.33, -0.36), 0.69, 0.66, 0.09, shade, (0.16, 0, 0))
    for x in (-1, 1):
        cone(torso, (x * 0.4, 0.14, 0.72), 0.15, 0.0, 0.36, pale, (0, x * 0.75, 0))
    claim("cape")
    for x in (-1, 1):
        for k, (reach, lift, size) in enumerate(((0.5, 0.66, 0.2), (0.68, 0.5, 0.17), (0.66, 0.3, 0.13))):
            rod(torso, (x * 0.12, 0.28, 0.38), (x * reach, 0.34, lift), 0.045, shade)
            ball(torso, (x * reach, 0.34, lift), (size, 0.04, size * 0.55), pale)
    claim("wings")
    rod(torso, (0.3, 0.3, 0.0), (0.3, 0.3, 1.45), 0.035, shade)
    box(torso, (0.47, 0.3, 1.22), (0.34, 0.04, 0.4), pale)
    ball(torso, (0.3, 0.3, 1.5), (0.07, 0.07, 0.07), pale, True)
    claim("banner")

    # ---- every weapon that uses this pose, three tiers each ----
    for w in POSES[pose_name][1]:
        for t, (metal, gem) in enumerate(METAL):
            if w == "staff":
                rod(weapon, (0, 0, -0.42), (0, 0, 0.72), 0.036, metal)
                for i in range(14):
                    a = i * math.tau / 14
                    ball(weapon, (math.cos(a) * 0.14, 0, 0.88 + math.sin(a) * 0.14), (0.042,) * 3, metal)
                ball(weapon, (0, 0, 0.88), (0.07 + t * 0.012,) * 3, gem, True)
                cone(weapon, (0, -0.02, 0.62), 0.14, 0.06, 0.18, metal)
                if t == 2:
                    for x in (-0.22, 0.22):
                        cone(weapon, (x, 0, 0.98), 0.05, 0.0, 0.22, gem, (0, x * 3.0, 0))
            elif w == "sword":
                rod(weapon, (0, 0, -0.12), (0, 0, 0.1), 0.045, WOOD)
                ball(weapon, (0, 0, -0.15), (0.075,) * 3, metal)
                box(weapon, (0, 0, 0.12), (0.34 + t * 0.04, 0.08, 0.07), metal)
                blade = STEEL if t == 0 else metal
                box(weapon, (0, 0, 0.48), (0.14 + t * 0.02, 0.05, 0.66), blade)
                cone(weapon, (0, 0, 0.9), 0.08 + t * 0.012, 0.0, 0.2, blade)
                box(weapon, (0, -0.03, 0.48), (0.035 + t * 0.012, 0.02, 0.56), gem)
            elif w == "hook":
                rod(weapon, (0, 0, -0.35), (0, 0, 0.66), 0.036, WOOD)
                path = [(0, 0, 0.66), (0.0, -0.02, 0.86), (0.18, -0.02, 0.96), (0.32, -0.02, 0.84), (0.3, -0.02, 0.68)]
                for a, b in zip(path, path[1:]):
                    rod(weapon, a, b, 0.04 + t * 0.006, STEEL if t == 0 else metal)
                ball(weapon, (0, 0, 0.66), (0.08 + t * 0.012,) * 3, gem, True)
                if t == 2:
                    cone(weapon, (-0.14, 0, 0.82), 0.06, 0.0, 0.24, metal, (0, -1.2, 0))
            elif w == "hammer":
                rod(weapon, (0, 0, -0.14), (0, 0, 0.62), 0.045, WOOD)
                head_r = 0.19 + t * 0.018
                cone(weapon, (0, 0, 0.78), head_r, head_r, 0.4, metal, (0, math.pi / 2, 0))
                for x in (-0.22, 0.22):
                    cone(weapon, (x, 0, 0.78), head_r + 0.025, head_r + 0.025, 0.07, STEEL, (0, math.pi / 2, 0))
                ball(weapon, (0, -head_r, 0.78), (0.055, 0.04, 0.055), gem, True)
                if t == 2:
                    cone(weapon, (0, 0, 1.06), 0.07, 0.0, 0.2, gem)
                shield = pivot(r["hand_l"], (0.06, -0.12, 0.06))
                ball(shield, (0, 0, 0), (0.25, 0.07, 0.3), (RED, (48, 96, 180), VIOLET)[t])
                ball(shield, (0, -0.055, 0), (0.17, 0.04, 0.21), STEEL)
                ball(shield, (0, -0.1, 0), (0.07, 0.035, 0.08), metal)
            else:
                bow = pivot(r["hand_l"], (0, -0.08, 0.04))
                pts = [(0, 0.16 - 0.24 * math.cos(a), math.sin(a) * (0.52 + t * 0.04)) for a in [(-1.35 + i * 0.45) for i in range(7)]]
                for a, b in zip(pts, pts[1:]):
                    rod(bow, a, b, 0.035 + t * 0.006, WOOD if t == 0 else metal)
                string = rod(bow, pts[0], pts[-1], 0.01, WHITE)
                arrow = pivot(bow, (0, 0, 0))
                rod(arrow, (0, 0.3, 0), (0, -0.36, 0), 0.018, WOOD)
                cone(arrow, (0, -0.4, 0), 0.055, 0.0, 0.12, gem, (math.pi / 2, 0, 0))
                if t:
                    for p in (pts[0], pts[-1]):
                        ball(bow, p, (0.05 + t * 0.01,) * 3, gem, True)
                # the three bows share one pose, so keep every one of them posed
                r.setdefault("bows", []).append(bow)
                r.setdefault("arrows", []).append(arrow)
                r["bow"], r["arrow"], r["string"] = bow, arrow, string
            claim("%s%d" % (w, t))
    if pose_name == "heavy":
        skyguard(r, claim)
    skywrought(r, claim, pose_name)
    if pose_name == "cast":
        townsfolk(r, claim)
    return r, layers

SKY, SKYDEEP, PEARL = (92, 170, 236), (40, 84, 168), (232, 240, 252)

def skyguard(r, claim):
    """Cloudgrove's knights: pearl plate, wing pauldrons, a winged helm, a lance and a kite shield."""
    torso, head = r["torso"], r["head"]
    cone(torso, (0, 0, 0.27), 0.43, 0.26, 0.56, PEARL)
    cone(torso, (0, 0, 0.03), 0.445, 0.435, 0.08, GOLD)
    cone(torso, (0, 0, -0.07), 0.47, 0.43, 0.13, SKYDEEP)
    cone(torso, (0, 0, 0.50), 0.31, 0.22, 0.09, GOLD)                          # gorget
    box(torso, (0, -0.35, 0.14), (0.2, 0.05, 0.46), SKY, (-0.22, 0, 0))        # tabard
    ball(torso, (0, -0.40, 0.31), (0.085, 0.04, 0.085), GEM, True)
    for x in (-1, 1):
        ball(torso, (x * 0.34, 0, 0.50), (0.18, 0.2, 0.12), PEARL)
        for k, (reach, lift, size) in enumerate(((0.52, 0.60, 0.16), (0.55, 0.50, 0.13), (0.52, 0.41, 0.1))):
            ball(torso, (x * reach, 0.0, lift), (size, 0.09, 0.045), PEARL if k % 2 == 0 else SKY)   # feathered plates
        box(torso, (x * 0.17, 0.34, 0.12), (0.26, 0.05, 0.82), SKYDEEP, (0.24, x * 0.07, 0))          # split cape
        box(torso, (x * 0.20, 0.45, -0.27), (0.27, 0.05, 0.07), GOLD, (0.24, x * 0.07, 0))
    for side, x in (("l", 0.31), ("r", -0.31)):
        rod(r["arm_" + side], (0, 0, 0), (x * 0.45, -0.05, -0.26), 0.108, PEARL)
        ball(r["arm_" + side], (x * 0.40, -0.045, -0.23), (0.13, 0.12, 0.09), GOLD)
    claim("skyguard")

    def helm(captain):
        ball(head, (0, 0.04, 0.56), (0.43, 0.37, 0.2), PEARL)
        box(head, (0, -0.29, 0.61), (0.6, 0.09, 0.065), GOLD)
        ball(head, (0, -0.34, 0.66), (0.065, 0.04, 0.08), GEM, True)
        for x in (-1, 1):
            for k, (out, up, long) in enumerate(((0.50, 0.78, 0.2), (0.54, 0.68, 0.17), (0.52, 0.58, 0.13))):
                big = 1.3 if captain else 1.0
                ball(head, (x * out, 0.08, up + (0.06 if captain else 0)), (0.055 * big, 0.07, long * big), PEARL if k != 1 else SKY)
        plume = GOLD if captain else SKY
        for i in range(6):
            ball(head, (0, -0.08 + i * 0.1, 0.84 - i * i * 0.014), (0.065 if not captain else 0.085, 0.1, 0.13 if not captain else 0.17), plume)
    helm(False)
    claim("skyhelm")
    helm(True)
    claim("skycaptain")

    weapon = r["weapon"]
    rod(weapon, (0, 0, -0.4), (0, 0, 1.0), 0.032, PEARL)
    cone(weapon, (0, 0, 1.15), 0.085, 0.0, 0.32, STEEL)
    ball(weapon, (0, 0, 0.98), (0.07, 0.07, 0.06), GOLD)
    box(weapon, (0.17, 0, 0.84), (0.3, 0.025, 0.2), SKY)                       # pennant
    box(weapon, (0.17, 0, 0.84), (0.3, 0.03, 0.045), GOLD)
    shield = pivot(r["hand_l"], (0.06, -0.12, 0.05))
    ball(shield, (0, 0, 0.05), (0.24, 0.065, 0.25), SKYDEEP)
    cone(shield, (0, 0, -0.24), 0.0, 0.19, 0.28, SKYDEEP)
    ball(shield, (0, -0.05, 0.06), (0.17, 0.035, 0.18), PEARL)
    for x in (-1, 1):
        ball(shield, (x * 0.08, -0.085, 0.09), (0.095, 0.02, 0.04), SKY)
    ball(shield, (0, -0.09, 0.05), (0.04, 0.025, 0.09), GOLD)
    claim("lance0")

def skywrought(r, claim, pose_name):
    """Five level-8 sets sold in Cloudgrove, one themed on each calling, wearable by any."""
    torso, head, weapon = r["torso"], r["head"], r["weapon"]
    IVORY, LILAC, CYAN = (244, 240, 252), (168, 140, 230), (130, 236, 255)
    TEAL, MINT, PALE = (34, 118, 112), (150, 232, 190), (226, 240, 236)
    INDIGO, VOLT, NIGHT = (58, 48, 112), (255, 220, 60), (34, 28, 70)
    EMBER, SAND, BROWN = (222, 106, 52), (244, 214, 156), (112, 72, 50)
    IRON, SLATE, SUN = (112, 132, 176), (60, 74, 120), (248, 196, 60)

    def sleeves(rgb, reach, thick=0.108):
        for side, x in (("l", 0.31), ("r", -0.31)):
            rod(r["arm_" + side], (0, 0, 0), (x * 0.45 * reach, -0.05 * reach, -0.26 * reach), thick, rgb)

    # Skyweaver: long ivory robe, cloud collar, star sash
    cone(torso, (0, 0, 0.18), 0.47, 0.22, 0.72, IVORY)
    cone(torso, (0, 0, -0.13), 0.485, 0.47, 0.09, LILAC)
    box(torso, (0, -0.33, 0.2), (0.13, 0.05, 0.56), LILAC, (-0.3, 0, 0))
    for z, y in ((0.36, -0.37), (0.2, -0.42), (0.04, -0.47)):
        ball(torso, (0, y, z), (0.035, 0.02, 0.045), CYAN, True)
    for i in range(12):
        a = i * math.tau / 12
        ball(torso, (math.cos(a) * 0.29, math.sin(a) * 0.23, 0.5), (0.11, 0.1, 0.085), PALE)
    for side, x in (("l", 0.31), ("r", -0.31)):
        rod(r["arm_" + side], (0, 0, 0), (x * 0.3, -0.03, -0.17), 0.108, IVORY)
        ball(r["arm_" + side], (x * 0.36, -0.04, -0.2), (0.14, 0.13, 0.1), LILAC)
    claim("sky_robe")
    cone(head, (0, 0.02, 0.62), 0.37, 0.35, 0.06, SUN)
    ball(head, (0, -0.34, 0.66), (0.065, 0.04, 0.085), CYAN, True)
    for i in range(16):
        a = i * math.tau / 16
        ball(head, (math.cos(a) * 0.3, 0.04 + math.sin(a) * 0.26, 0.98), (0.042, 0.042, 0.034), CYAN, True)
    claim("skyhalo")

    # Galefeather: teal jerkin under a feathered shoulder cape
    cone(torso, (0, 0, 0.29), 0.37, 0.24, 0.48, TEAL)
    cone(torso, (0, 0, 0.1), 0.39, 0.38, 0.08, BROWN)
    rod(torso, (-0.2, -0.28, 0.5), (0.24, -0.33, 0.14), 0.035, BROWN)
    for i in range(13):
        a = math.pi * (-0.15 + 1.3 * i / 12)
        cone(torso, (math.cos(a) * 0.38, math.sin(a) * 0.32, 0.36), 0.0, 0.1, 0.34, MINT if i % 2 else PALE, (math.sin(a) * 0.5, -math.cos(a) * 0.5, 0))
    box(torso, (0, 0.34, 0.14), (0.46, 0.05, 0.62), TEAL, (0.24, 0, 0))
    sleeves(TEAL, 0.7)
    claim("sky_ranger")
    ball(head, (0, 0.05, 0.56), (0.42, 0.38, 0.17), TEAL)
    cone(head, (0, -0.34, 0.58), 0.2, 0.0, 0.3, TEAL, (1.5, 0, 0))
    for k, (up, back) in enumerate(((0.9, 0.12), (1.0, 0.3), (1.04, 0.5))):
        ball(head, (0.3, back, up - 0.08), (0.04, 0.15, 0.065), PALE if k < 2 else MINT)
    ball(head, (0.31, -0.08, 0.66), (0.06,) * 3, SUN)
    claim("skyfeather")

    # Stormdancer: indigo wraps, a lightning sash, one trailing scarf
    cone(torso, (0, 0, 0.29), 0.36, 0.23, 0.5, INDIGO)
    for turn in (0.55, -0.55):
        box(torso, (0, -0.34, 0.3), (0.08, 0.04, 0.52), NIGHT, (-0.22, turn, 0))
    cone(torso, (0, 0, 0.11), 0.385, 0.372, 0.11, VOLT)
    for x, z in ((0.16, 0.0), (0.2, -0.1), (0.15, -0.2)):
        box(torso, (x, -0.38, z), (0.09, 0.04, 0.12), VOLT, (0, 0.5 if z == -0.1 else -0.4, 0))
    ball(torso, (-0.33, 0, 0.5), (0.17, 0.18, 0.1), NIGHT)
    cone(torso, (-0.44, 0, 0.62), 0.065, 0.0, 0.22, VOLT, (0, -0.8, 0))
    sleeves(NIGHT, 0.95)
    claim("sky_dancer")
    ball(head, (0, 0.1, 0.46), (0.45, 0.33, 0.28), INDIGO)
    ball(head, (0, -0.3, 0.12), (0.34, 0.13, 0.13), NIGHT)
    box(head, (0, -0.3, 0.62), (0.56, 0.08, 0.07), VOLT)
    for x, far in ((0.1, 0.8), (0.24, 0.66)):
        rod(head, (x, 0.28, 0.12), (x + 0.2, far, -0.04), 0.055, VOLT)
    claim("skymask")

    # Windrider: flight harness with glider fins
    cone(torso, (0, 0, 0.28), 0.38, 0.25, 0.5, EMBER)
    cone(torso, (0, 0, 0.09), 0.395, 0.385, 0.09, BROWN)
    for x in (-0.13, 0.13):
        box(torso, (x, -0.33, 0.3), (0.06, 0.04, 0.46), BROWN, (-0.24, 0, 0))
    ball(torso, (0, -0.39, 0.24), (0.075, 0.04, 0.075), SUN)
    cone(torso, (0, 0, 0.5), 0.33, 0.24, 0.13, SAND)
    for x in (-1, 1):
        box(torso, (x * 0.46, 0.33, 0.42), (0.52, 0.04, 0.2), SAND, (0, -x * 0.5, 0))
        box(torso, (x * 0.54, 0.35, 0.24), (0.44, 0.04, 0.13), EMBER, (0, -x * 0.34, 0))
        rod(torso, (x * 0.08, 0.3, 0.34), (x * 0.7, 0.32, 0.62), 0.03, BROWN)
    sleeves(BROWN, 0.8)
    claim("sky_rider")
    ball(head, (0, 0.06, 0.55), (0.44, 0.38, 0.2), BROWN)
    for x in (-0.16, 0.16):
        ball(head, (x, -0.29, 0.66), (0.14, 0.08, 0.12), SUN)
        ball(head, (x, -0.36, 0.66), (0.095, 0.035, 0.08), CYAN, True)
    for x in (-0.42, 0.42):
        ball(head, (x, 0.02, 0.34), (0.06, 0.12, 0.19), SAND)
    claim("skygoggles")

    # Bastion Cloudplate: broad iron plate and a horned great helm
    cone(torso, (0, 0, 0.27), 0.47, 0.29, 0.58, IRON)
    cone(torso, (0, 0, 0.01), 0.49, 0.475, 0.11, SLATE)
    box(torso, (0, -0.35, 0.3), (0.3, 0.08, 0.34), SLATE)
    ball(torso, (0, -0.4, 0.32), (0.1, 0.045, 0.1), SUN)
    for x in (-1, 1):
        ball(torso, (x * 0.41, 0, 0.51), (0.25, 0.26, 0.18), IRON)
        cone(torso, (x * 0.41, 0, 0.45), 0.255, 0.25, 0.055, SUN)
        ball(torso, (x * 0.47, -0.19, 0.55), (0.055,) * 3, SUN)
    box(torso, (0, 0.36, 0.2), (0.62, 0.07, 0.7), SLATE, (0.2, 0, 0))
    sleeves(IRON, 1.0, 0.125)
    claim("sky_plate")
    ball(head, (0, 0.04, 0.55), (0.46, 0.4, 0.23), IRON)
    box(head, (0, -0.29, 0.62), (0.66, 0.12, 0.08), SLATE)
    box(head, (0, -0.33, 0.7), (0.08, 0.1, 0.22), SUN)
    for x in (-1, 1):
        rod(head, (x * 0.38, 0.02, 0.58), (x * 0.66, 0.02, 0.76), 0.07, SUN)
        cone(head, (x * 0.7, 0.02, 0.92), 0.07, 0.0, 0.3, SAND, (0, x * 0.25, 0))
        ball(head, (x * 0.41, -0.06, 0.28), (0.075, 0.17, 0.2), IRON)
    claim("skybastion")

    # ---- weapons ----
    for w in POSES[pose_name][1]:
        if w == "staff":
            rod(weapon, (0, 0, -0.42), (0, 0, 0.72), 0.034, IVORY)
            arc = [(math.cos(a) * 0.2, 0, 0.92 + math.sin(a) * 0.2) for a in [math.pi * (0.8 + 1.4 * i / 8) for i in range(9)]]
            for a, b in zip(arc, arc[1:]):
                rod(weapon, a, b, 0.045, SUN)
            ball(weapon, (0, 0, 0.94), (0.095,) * 3, CYAN, True)
            for p in ((-0.23, 0, 1.12), (0.25, 0, 1.06), (0.04, 0, 1.2)):
                ball(weapon, p, (0.045,) * 3, LILAC, True)
        elif w == "sword":
            rod(weapon, (0, 0, -0.12), (0, 0, 0.1), 0.045, NIGHT)
            for x in (-1, 1):
                ball(weapon, (x * 0.13, 0, 0.14), (0.13, 0.04, 0.05), IVORY)
            path = [(0, 0, 0.14), (0.02, 0, 0.42), (0.07, 0, 0.68), (0.17, 0, 0.94)]
            for i, (a, b) in enumerate(zip(path, path[1:])):
                rod(weapon, a, b, 0.07 - i * 0.012, CYAN)
            cone(weapon, (0.22, 0, 1.02), 0.045, 0.0, 0.18, IVORY, (0, 0.5, 0))
        elif w == "hook":
            rod(weapon, (0, 0, -0.4), (0, 0, 0.7), 0.034, EMBER)
            for x in (-1, 1):
                path = [(0, 0, 0.7), (x * 0.1, -0.02, 0.9), (x * 0.28, -0.02, 0.92), (x * 0.32, -0.02, 0.74)]
                for a, b in zip(path, path[1:]):
                    rod(weapon, a, b, 0.045, SAND)
            ball(weapon, (0, 0, 0.72), (0.09,) * 3, CYAN, True)
            box(weapon, (0.12, 0, -0.34), (0.22, 0.02, 0.09), CYAN, (0, 0.4, 0))
        elif w == "hammer":
            rod(weapon, (0, 0, -0.14), (0, 0, 0.62), 0.048, SLATE)
            for x, z, size in ((0, 0.8, 0.22), (-0.21, 0.78, 0.17), (0.21, 0.78, 0.17), (-0.08, 0.95, 0.14), (0.12, 0.93, 0.13)):
                ball(weapon, (x, 0, z), (size, size * 0.9, size * 0.85), PALE)
            for x, z in ((0.02, 0.56), (-0.05, 0.47)):
                box(weapon, (x + 0.1, -0.03, z), (0.07, 0.05, 0.13), VOLT, (0, 0.6, 0))
            shield = pivot(r["hand_l"], (0.06, -0.12, 0.06))
            box(shield, (0, 0, 0), (0.42, 0.08, 0.54), IRON)
            box(shield, (0, -0.05, 0), (0.3, 0.03, 0.42), SLATE)
            ball(shield, (0, -0.08, 0.02), (0.09, 0.035, 0.11), SUN)
        else:
            bow = pivot(r["hand_l"], (0, -0.08, 0.04))
            pts = [(0, 0.16 - 0.24 * math.cos(a), math.sin(a) * 0.6) for a in [(-1.35 + i * 0.45) for i in range(7)]]
            for a, b in zip(pts, pts[1:]):
                rod(bow, a, b, 0.045, TEAL)
            for end in (-1, 1):
                for k in range(3):
                    ball(bow, (0, -0.02 + k * 0.08, end * (0.52 - k * 0.1)), (0.03, 0.14 - k * 0.025, 0.045), PALE if k != 1 else MINT)
            ball(bow, (0, -0.1, 0), (0.06,) * 3, CYAN, True)
            string = rod(bow, pts[0], pts[-1], 0.01, WHITE)
            arrow = pivot(bow, (0, 0, 0))
            rod(arrow, (0, 0.3, 0), (0, -0.36, 0), 0.018, WOOD)
            cone(arrow, (0, -0.4, 0), 0.06, 0.0, 0.13, CYAN, (math.pi / 2, 0, 0))
            r.setdefault("bows", []).append(bow)
            r.setdefault("arrows", []).append(arrow)
        claim("%s3" % w)


TOWN_NAMES = {"pilot", "pilotcap", "trader", "tradercap", "watcher", "belcap", "elderrobe", "elderhat", "regent", "regentcrown",
              "guildcoat", "guildhat", "innkeeper", "chefhat", "reeve", "reevecap", "netmender", "strawhat"} | {"folk%d" % i for i in range(9)}

def townsfolk(r, claim):
    """Nine Cloudgrove townsfolk, each with their own coat, headwear and carried tool (cast pose, tools folk0 to folk8)."""
    torso, head, weapon = r["torso"], r["head"], r["weapon"]
    LEATHER, FUR, TEAL, GOLD2 = (122, 84, 52), (240, 230, 208), (40, 140, 150), (236, 190, 70)
    ORANGE, CREAM, BRASS, GLASS = (226, 130, 56), (246, 234, 206), (196, 150, 70), (140, 232, 255)
    LILAC, PLUM, MOSS, BARK = (150, 120, 214), (96, 64, 150), (92, 140, 70), (110, 82, 52)
    SKYB, DEEP, WHITE, NAVY = (110, 176, 240), (46, 90, 176), (250, 250, 255), (44, 60, 120)
    GREEN, STRAW, ROPE, INK = (66, 120, 84), (232, 204, 120), (206, 176, 120), (60, 40, 40)

    def sleeves(rgb, reach=0.8, thick=0.108):
        for side, x in (("l", 0.31), ("r", -0.31)):
            rod(r["arm_" + side], (0, 0, 0), (x * 0.45 * reach, -0.05 * reach, -0.26 * reach), thick, rgb)

    def body(rgb, base=0.4, top=0.26, h=0.5, z=0.29):
        cone(torso, (0, 0, z), base, top, h, rgb)

    # Gale, seed-pod pilot: flight jacket, fur collar, long teal scarf
    body(LEATHER)
    cone(torso, (0, 0, 0.1), 0.42, 0.41, 0.07, BARK)
    for i in range(11):
        a = i * math.tau / 11
        ball(torso, (math.cos(a) * 0.27, math.sin(a) * 0.22, 0.52), (0.1, 0.1, 0.08), FUR)
    box(torso, (0.12, -0.35, 0.36), (0.12, 0.05, 0.34), TEAL, (-0.2, 0.4, 0))
    box(torso, (0, 0.36, 0.14), (0.14, 0.05, 0.7), TEAL, (0.3, 0, 0))
    sleeves(LEATHER)
    claim("pilot")
    ball(head, (0, 0.05, 0.55), (0.43, 0.38, 0.2), LEATHER)
    for x in (-1, 1):
        ball(head, (x * 0.4, 0.04, 0.3), (0.07, 0.14, 0.18), BARK)
        ball(head, (x * 0.15, -0.3, 0.7), (0.13, 0.07, 0.11), BRASS)
        ball(head, (x * 0.15, -0.36, 0.7), (0.09, 0.03, 0.075), GLASS, True)
    box(head, (0, -0.3, 0.72), (0.4, 0.05, 0.05), BRASS)
    claim("pilotcap")
    rod(weapon, (0, 0, -0.42), (0, 0, 0.95), 0.036, BARK)
    box(weapon, (0.05, 0, 0.78), (0.2, 0.04, 0.44), TEAL)
    box(weapon, (0.05, 0, 0.78), (0.04, 0.045, 0.44), BRASS)
    claim("folk0")

    # Brisa, sky trader: striped vest, a bedroll pack, wide tricorn
    body(CREAM)
    for k in range(4):
        cone(torso, (0, 0, 0.12 + k * 0.12), 0.4 - k * 0.04, 0.39 - k * 0.04, 0.05, ORANGE)
    box(torso, (0, 0.34, 0.26), (0.5, 0.2, 0.56), BARK)
    ball(torso, (0, 0.42, 0.62), (0.3, 0.1, 0.12), ORANGE)
    ball(torso, (0.2, -0.36, 0.1), (0.1, 0.07, 0.1), GOLD2)
    sleeves(CREAM)
    claim("trader")
    ball(head, (0, 0.04, 0.5), (0.4, 0.36, 0.16), SKYB)
    cone(head, (0, 0.04, 0.58), 0.58, 0.4, 0.07, DEEP)
    for x in (-1, 1):
        ball(head, (x * 0.5, -0.1, 0.62), (0.14, 0.2, 0.06), DEEP)
    rod(head, (0.3, 0.0, 0.68), (0.5, 0.2, 1.0), 0.04, ORANGE)
    ball(head, (0.5, 0.22, 1.04), (0.07, 0.12, 0.05), CREAM)
    claim("tradercap")
    rod(weapon, (0, 0, -0.42), (0, 0, 0.9), 0.034, BARK)
    rod(weapon, (0, 0, 0.9), (0.2, 0, 0.98), 0.03, BRASS)
    box(weapon, (0.22, 0, 0.78), (0.14, 0.14, 0.18), GOLD2)
    ball(weapon, (0.22, 0, 0.78), (0.08, 0.08, 0.1), WHITE, True)
    claim("folk1")

    # Pip, chime-watcher: lilac tunic, a sash of tiny bells, a belled hood
    body(LILAC)
    box(torso, (0, -0.34, 0.3), (0.1, 0.05, 0.6), PLUM, (-0.2, 0.55, 0))
    for i in range(5):
        ball(torso, (-0.12 + i * 0.06, -0.38, 0.5 - i * 0.1), (0.05, 0.05, 0.06), GOLD2, True)
    sleeves(LILAC, 0.8)
    claim("watcher")
    ball(head, (0, 0.06, 0.55), (0.44, 0.4, 0.22), PLUM)
    ball(head, (0, 0.34, 0.42), (0.3, 0.14, 0.26), PLUM)
    for x, y in ((-0.3, 0.0), (0.3, 0.0), (0, -0.3)):
        rod(head, (x, y, 0.7), (x * 1.3, y * 1.3, 0.86), 0.03, BRASS)
        ball(head, (x * 1.3, y * 1.3, 0.84), (0.075, 0.075, 0.09), GOLD2, True)
    claim("belcap")
    rod(weapon, (0, 0, -0.42), (0, 0, 1.0), 0.034, BARK)
    box(weapon, (0, 0, 0.98), (0.5, 0.04, 0.04), BRASS)
    for x in (-0.22, 0, 0.22):
        rod(weapon, (x, 0, 0.98), (x, 0, 0.84), 0.015, WHITE)
        cone(weapon, (x, 0, 0.76), 0.06, 0.095, 0.15, GOLD2)
    claim("folk2")

    # Osier, elder: long moss robe, brown shawl, a broad moss hat and a white beard
    cone(torso, (0, 0, 0.19), 0.47, 0.25, 0.74, MOSS)
    cone(torso, (0, 0, -0.14), 0.485, 0.47, 0.08, BARK)
    box(torso, (0, -0.3, 0.46), (0.5, 0.06, 0.16), BARK, (0.3, 0, 0))
    box(torso, (0, 0.3, 0.44), (0.5, 0.06, 0.28), BARK, (-0.3, 0, 0))
    sleeves(MOSS, 0.9)
    claim("elderrobe")
    cone(head, (0, 0.04, 0.6), 0.62, 0.38, 0.06, MOSS)
    ball(head, (0, 0.04, 0.72), (0.34, 0.3, 0.17), MOSS)
    for k in range(4):
        ball(head, (-0.14 + k * 0.09, -0.34, 0.1 - (k % 2) * 0.06), (0.07, 0.07, 0.2), WHITE)
    ball(head, (0, -0.33, 0.2), (0.22, 0.07, 0.09), WHITE)
    claim("elderhat")
    rod(weapon, (0, 0, -0.42), (0.04, 0, 0.7), 0.045, BARK)
    rod(weapon, (0.04, 0, 0.7), (-0.06, 0, 0.98), 0.05, BARK)
    ball(weapon, (-0.07, 0, 1.0), (0.1, 0.1, 0.09), MOSS)
    claim("folk3")

    # Aurel, regent: sky gown, ermine collar, long cape, gold circlet
    cone(torso, (0, 0, 0.18), 0.5, 0.27, 0.74, SKYB)
    cone(torso, (0, 0, -0.15), 0.515, 0.5, 0.08, GOLD2)
    cone(torso, (0, 0, 0.4), 0.34, 0.31, 0.05, GOLD2)
    for i in range(12):
        a = i * math.tau / 12
        ball(torso, (math.cos(a) * 0.3, math.sin(a) * 0.24, 0.52), (0.11, 0.1, 0.085), WHITE)
    box(torso, (0, 0.36, 0.1), (0.7, 0.06, 0.95), DEEP, (0.24, 0, 0))
    box(torso, (0, 0.4, -0.37), (0.72, 0.06, 0.08), GOLD2, (0.24, 0, 0))
    sleeves(SKYB, 0.9)
    claim("regent")
    cone(head, (0, 0.03, 0.62), 0.37, 0.35, 0.07, GOLD2)
    for i in range(7):
        a = math.pi * (-0.15 + 1.3 * i / 6) + math.pi * 0.5
        cone(head, (math.cos(a) * 0.32, 0.03 + math.sin(a) * 0.3, 0.66), 0.045, 0.0, 0.2 if i % 2 == 0 else 0.13, GOLD2)
    ball(head, (0, -0.33, 0.7), (0.07, 0.04, 0.09), WHITE, True)
    claim("regentcrown")
    rod(weapon, (0, 0, -0.42), (0, 0, 0.88), 0.034, GOLD2)
    ball(weapon, (0, 0, 0.98), (0.12, 0.12, 0.12), WHITE, True)
    for x in (-1, 1):
        box(weapon, (x * 0.16, 0, 0.98), (0.2, 0.03, 0.07), SKYB, (0, 0, x * 0.4))
    claim("folk4")

    # Zephyra, guildmaster: plum coat, gold epaulettes, wind-badge sash, feathered cap
    body(PLUM, 0.42, 0.27, 0.56, 0.27)
    cone(torso, (0, 0, 0.0), 0.45, 0.43, 0.08, BRASS)
    box(torso, (0, -0.35, 0.3), (0.12, 0.05, 0.62), GOLD2, (-0.2, 0.55, 0))
    ball(torso, (0.14, -0.37, 0.22), (0.08, 0.04, 0.08), GLASS, True)
    for x in (-1, 1):
        ball(torso, (x * 0.36, 0, 0.52), (0.18, 0.18, 0.09), GOLD2)
        for k in range(3):
            ball(torso, (x * (0.36 + k * 0.05), 0.0, 0.43 - k * 0.04), (0.02, 0.02, 0.07), WHITE)
    sleeves(PLUM, 0.9)
    claim("guildcoat")
    ball(head, (0, 0.05, 0.54), (0.42, 0.37, 0.18), NAVY)
    cone(head, (0, 0.04, 0.64), 0.34, 0.2, 0.34, NAVY)
    box(head, (0, -0.3, 0.64), (0.46, 0.05, 0.06), GOLD2)
    rod(head, (0.18, 0.04, 0.9), (0.4, 0.3, 1.25), 0.04, SKYB)
    ball(head, (0.4, 0.32, 1.28), (0.06, 0.12, 0.09), WHITE)
    claim("guildhat")
    rod(weapon, (0, 0, -0.42), (0, 0, 0.8), 0.04, BRASS)
    arc = [(math.cos(a) * 0.14, 0, 0.92 + math.sin(a) * 0.14) for a in [math.pi * (0.9 + 1.2 * i / 7) for i in range(8)]]
    for a, b in zip(arc, arc[1:]):
        rod(weapon, a, b, 0.05, BRASS)
    ball(weapon, (0, 0, 0.8), (0.08, 0.08, 0.08), GLASS, True)
    claim("folk5")

    # Cirro, innkeeper: cream tunic, a blue-striped apron, a tall white cap
    body(CREAM)
    box(torso, (0, -0.33, 0.2), (0.34, 0.05, 0.5), WHITE, (-0.12, 0, 0))
    for z in (0.02, 0.14, 0.26, 0.38):
        box(torso, (0, -0.355, z), (0.35, 0.02, 0.04), SKYB, (-0.12, 0, 0))
    ball(torso, (0, -0.35, 0.42), (0.1, 0.03, 0.06), SKYB)
    sleeves(CREAM, 0.8)
    claim("innkeeper")
    cone(head, (0, 0.04, 0.6), 0.3, 0.33, 0.1, WHITE)
    for k, (x, y, z, s) in enumerate(((0, 0, 0.82, 0.3), (-0.14, 0.04, 0.96, 0.2), (0.14, 0.0, 0.96, 0.2), (0, 0.06, 1.08, 0.2))):
        ball(head, (x, y + 0.04, z), (s, s * 0.9, s * 0.8), WHITE)
    claim("chefhat")
    rod(weapon, (0, 0, -0.42), (0, 0, 0.8), 0.034, BARK)
    ball(weapon, (0, 0, 0.92), (0.15, 0.15, 0.08), BRASS)
    ball(weapon, (0, 0, 0.95), (0.11, 0.11, 0.05), ORANGE)
    claim("folk6")

    # Tamsin, reeve: green coat of office, a chain, a satchel, a flat bark-badged cap
    body(GREEN)
    cone(torso, (0, 0, 0.1), 0.42, 0.41, 0.06, BARK)
    for i in range(9):
        a = math.pi * (0.1 + 0.8 * i / 8)
        ball(torso, (math.cos(a) * 0.3 * -1, -0.3 * math.sin(a) - 0.04, 0.46 - math.sin(a) * 0.1), (0.04, 0.04, 0.04), GOLD2)
    ball(torso, (0, -0.4, 0.37), (0.08, 0.04, 0.08), GOLD2)
    box(torso, (0.22, -0.2, 0.2), (0.07, 0.05, 0.62), BARK, (0, 0.2, 0.6))
    box(torso, (-0.3, -0.1, 0.12), (0.2, 0.14, 0.2), BARK)
    sleeves(GREEN, 0.8)
    claim("reeve")
    ball(head, (0, 0.04, 0.5), (0.43, 0.38, 0.11), BARK)
    cone(head, (0, -0.04, 0.58), 0.44, 0.4, 0.05, BARK)
    ball(head, (0, -0.34, 0.58), (0.09, 0.04, 0.08), GOLD2)
    claim("reevecap")
    rod(weapon, (0, 0, -0.42), (0, 0, 0.9), 0.034, BARK)
    ball(weapon, (0, 0, 0.86), (0.07, 0.15, 0.07), CREAM)
    ball(weapon, (0, 0, 0.72), (0.07, 0.15, 0.07), CREAM)
    ball(weapon, (0.0, -0.09, 0.8), (0.05, 0.03, 0.05), (190, 60, 60))
    claim("folk7")

    # Sedge, netmender: patched wrap, a draped rope net, a straw hat
    body(BARK, 0.4, 0.26, 0.5, 0.29)
    box(torso, (0.12, -0.32, 0.3), (0.16, 0.03, 0.14), ORANGE)
    for k in range(4):
        rod(torso, (-0.3 + k * 0.2, -0.34, 0.54), (-0.1 + k * 0.2, -0.38, 0.06), 0.015, ROPE)
        rod(torso, (0.3 - k * 0.2, -0.34, 0.54), (0.1 - k * 0.2, -0.38, 0.06), 0.015, ROPE)
    ball(torso, (0, 0.0, 0.52), (0.4, 0.3, 0.1), ROPE)
    sleeves(BARK, 0.85)
    claim("netmender")
    cone(head, (0, 0.04, 0.6), 0.7, 0.42, 0.08, STRAW)
    ball(head, (0, 0.04, 0.68), (0.32, 0.29, 0.15), STRAW)
    box(head, (0, 0.04, 0.64), (0.62, 0.62, 0.03), BARK)
    claim("strawhat")
    rod(weapon, (0, 0, -0.42), (0, 0, 0.95), 0.03, BARK)
    cone(weapon, (0, 0, 1.05), 0.0, 0.05, 0.2, STRAW)
    ball(weapon, (0.12, 0, 0.62), (0.15, 0.1, 0.18), ROPE)
    ball(weapon, (0.12, 0, 0.62), (0.09, 0.12, 0.11), BARK)
    claim("folk8")

def depth_material():
    """Emits distance from the camera, so layers can be sorted pixel by pixel."""
    m = bpy.data.materials.new("depth")
    m.use_nodes = True
    n, l = m.node_tree.nodes, m.node_tree.links
    n.clear()
    out, emit = n.new("ShaderNodeOutputMaterial"), n.new("ShaderNodeEmission")
    cam, span = n.new("ShaderNodeCameraData"), n.new("ShaderNodeMapRange")
    span.inputs["From Min"].default_value = 6.4
    span.inputs["From Max"].default_value = 9.6
    l.new(cam.outputs["View Z Depth"], span.inputs["Value"])
    l.new(span.outputs["Result"], emit.inputs["Color"])
    l.new(emit.outputs[0], out.inputs[0])
    return m

def shoot(sc, tmp):
    bpy.ops.render.render(write_still=True)
    img = bpy.data.images.load(tmp, check_existing=False)
    px = np.empty(W * H * 4, dtype=np.float32)
    img.pixels.foreach_get(px)
    bpy.data.images.remove(img)
    px = px.reshape(H, W, 4)
    solid = px[..., 3] > 0.5
    px[~solid] = 0
    px[solid, 3] = 1
    return px

def save(sheet, path):
    out = bpy.data.images.new("sheet", W * COLS, H * 8, alpha=True)
    out.pixels.foreach_set(sheet.ravel())
    out.filepath_raw = path
    out.file_format = "PNG"
    out.save()
    bpy.data.images.remove(out)

def render_pose(pose_name):
    if ONLY and set(ONLY) <= {"skyguard", "skyhelm", "skycaptain", "lance0"} and pose_name != "heavy":
        return
    if ONLY and set(ONLY) <= TOWN_NAMES and pose_name != "cast":
        return
    kind = POSES[pose_name][0]
    sc = rh.setup_scene()
    rig, layers = build(pose_name)
    depth = depth_material()
    colour = {o: o.data.materials[0] for objs in layers.values() for o in objs}
    wanted = [n for n in layers if not ONLY or n in ONLY]
    sheets = {n: [np.zeros((H * 8, W * COLS, 4), dtype=np.float32) for _ in range(2)] for n in wanted}
    tmp = os.path.join(tempfile.gettempdir(), "frog_layer_%s.png" % pose_name)
    sc.render.filepath = tmp
    for d in range(8):
        rig["root"].rotation_euler = (0, 0, d * math.pi / 4)
        for col in range(COLS):
            for o in colour:
                o.hide_render = False
            rh.pose(rig, kind, col)
            # copy the posed bow and arrow onto the other tiers
            for bow in rig.get("bows", []):
                bow.rotation_euler = rig["bow"].rotation_euler
            for arrow in rig.get("arrows", []):
                arrow.location = rig["arrow"].location
                for o in arrow.children:
                    o.hide_render = not 10 <= col < 12
            hidden = {o: o.hide_render for o in colour}
            y, x = (7 - d) * H, col * W
            for name in wanted:
                objs = layers[name]
                mine = set(objs)
                for o in colour:
                    o.hide_render = hidden[o] or o not in mine
                for i in range(2):
                    for o in objs:
                        o.data.materials[0] = depth if i else colour[o]
                    sheets[name][i][y:y + H, x:x + W] = shoot(sc, tmp)
        print("DIR", pose_name, d, flush=True)
    for name, (col_sheet, depth_sheet) in sheets.items():
        stem = os.path.join(OUT, "%s_%s" % (pose_name, name))
        save(col_sheet, stem + ".png")
        save(depth_sheet, stem + "_d.png")
    print("POSE", pose_name, flush=True)

# "-- crown cape" renders only those layers
ONLY = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
os.makedirs(OUT, exist_ok=True)
for name in POSES:
    if os.environ.get("POSE", name) == name:
        render_pose(name)
