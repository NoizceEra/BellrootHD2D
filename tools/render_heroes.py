"""Rigged frog heroes rendered to pixel sheets.
blender -b --factory-startup -P tools/render_heroes.py -- [class ...]
Sheet: 15 columns (idle 0-3, walk 4-9, attack 10-13, hurt 14) x 8 rows (S SE E NE N NW W SW)."""
import bpy, math, os, sys, tempfile
import numpy as np
from mathutils import Vector

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "art", "heroes")
W = H = 80
COLS = 15

CLASSES = {
    # one calling per Bellkeeper weapon family
    "bellstaff": ("priest", (236, 226, 196), (255, 214, 90)),
    "bow": ("archer", (44, 128, 84), (110, 235, 180)),
    "blades": ("blades", (92, 54, 140), (255, 230, 80)),
    "hammer": ("knight", (150, 40, 62), (205, 218, 238)),
    "windhook": ("windhook", (38, 120, 162), (150, 235, 255)),
    "sage": ("sage", (112, 100, 160), (170, 255, 220)),
    # townsfolk
    "merchant": ("mage", (176, 96, 40), (255, 220, 120)),
    "smith": ("knight", (92, 72, 62), (255, 140, 60)),
    "brewer": ("priest", (66, 128, 108), (140, 255, 200)),
    "farmer": ("windhook", (148, 140, 48), (250, 230, 120)),
    "gatherer": ("mage", (120, 70, 150), (200, 150, 255)),
    "lamplighter": ("priest", (70, 70, 124), (160, 220, 255)),
    "hermit": ("sage", (112, 156, 200), (220, 240, 255)),
    "tinker": ("blades", (190, 108, 40), (255, 240, 100)),
}
SKIN, BELLY, WHITE, BLACK = (96, 190, 62), (206, 222, 110), (250, 248, 238), (22, 16, 30)
GOLD, WOOD, STEEL, PINK = (240, 184, 44), (130, 80, 40), (188, 200, 220), (240, 112, 156)

def toon(rgb, glow=False):
    name = "m%d_%d_%d_%d" % (*rgb, glow)
    if name in bpy.data.materials:
        return bpy.data.materials[name]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    n, l = m.node_tree.nodes, m.node_tree.links
    n.clear()
    out, emit = n.new("ShaderNodeOutputMaterial"), n.new("ShaderNodeEmission")
    base = [(c / 255) ** 2.2 for c in rgb]
    if glow:
        emit.inputs["Color"].default_value = (*base, 1)
    else:
        diff, to_rgb, ramp = n.new("ShaderNodeBsdfDiffuse"), n.new("ShaderNodeShaderToRGB"), n.new("ShaderNodeValToRGB")
        diff.inputs["Color"].default_value = (1, 1, 1, 1)
        ramp.color_ramp.interpolation = "CONSTANT"
        e = ramp.color_ramp.elements
        e[0].position = 0.0
        e[0].color = (base[0] * 0.38, base[1] * 0.34, base[2] * 0.52, 1)   # cool shadow
        e[1].position = 0.22
        e[1].color = (*base, 1)
        hi = ramp.color_ramp.elements.new(0.78)
        hi.color = (min(1, base[0] * 1.35 + 0.03), min(1, base[1] * 1.3 + 0.025), min(1, base[2] * 1.15), 1)
        l.new(diff.outputs[0], to_rgb.inputs[0])
        l.new(to_rgb.outputs[0], ramp.inputs[0])
        l.new(ramp.outputs[0], emit.inputs["Color"])
    l.new(emit.outputs[0], out.inputs[0])
    return m

def add(o, rgb, parent, glow=False):
    o.data.materials.append(toon(rgb, glow))
    o.parent = parent
    return o

def ball(parent, p, s, rgb, glow=False):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=20, ring_count=12, radius=1)
    o = bpy.context.object
    o.location, o.scale = p, s
    return add(o, rgb, parent, glow)

def box(parent, p, s, rgb, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=1)
    o = bpy.context.object
    o.location, o.scale, o.rotation_euler = p, s, rot
    return add(o, rgb, parent)

def cone(parent, p, r1, r2, h, rgb, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cone_add(vertices=18, radius1=r1, radius2=r2, depth=h)
    o = bpy.context.object
    o.location, o.rotation_euler = p, rot
    return add(o, rgb, parent)

def rod(parent, a, b, r, rgb):
    a, b = Vector(a), Vector(b)
    o = cone(parent, (a + b) / 2, r, r, (b - a).length, rgb)
    o.rotation_euler = (b - a).to_track_quat("Z", "Y").to_euler()
    return o

def pivot(parent, p):
    o = bpy.data.objects.new("pivot", None)
    bpy.context.collection.objects.link(o)
    o.parent, o.location = parent, p
    return o

# The frog faces -Y (the camera). Its right hand is on -X.
def build(kind, robe, gem):
    dark = tuple(int(c * 0.65) for c in robe)
    r = {}
    root = r["root"] = pivot(None, (0, 0, 0))
    torso = r["torso"] = pivot(root, (0, 0, 0.36))
    for side, x in (("l", 0.2), ("r", -0.2)):
        leg = r["leg_" + side] = pivot(root, (x, 0, 0.36))
        rod(leg, (0, 0, 0), (x * 0.15, -0.02, -0.28), 0.09, SKIN)
        ball(leg, (x * 0.2, -0.1, -0.3), (0.15, 0.23, 0.065), SKIN)
        for t in (-0.09, 0.0, 0.09):
            ball(leg, (x * 0.2 + t, -0.31, -0.32), (0.045, 0.06, 0.04), SKIN)
    body_rgb = STEEL if kind == "knight" else robe
    cone(torso, (0, 0, 0.27), 0.41, 0.24, 0.56, body_rgb)
    cone(torso, (0, 0, 0.02), 0.425, 0.415, 0.09, GOLD)
    cone(torso, (0, 0, 0.19), 0.38, 0.35, 0.08, WOOD)
    box(torso, (0, -0.37, 0.19), (0.11, 0.05, 0.1), GOLD)
    if kind == "knight":
        box(torso, (0, -0.31, 0.36), (0.24, 0.07, 0.3), robe)
        box(torso, (0, -0.35, 0.38), (0.07, 0.03, 0.2), GOLD)
        for x in (-0.33, 0.33):
            ball(torso, (x, 0, 0.49), (0.17, 0.19, 0.12), STEEL)
        box(torso, (0, 0.3, 0.22), (0.56, 0.07, 0.66), robe, (0.2, 0, 0))
    elif kind in ("priest", "sage"):
        box(torso, (0, -0.31, 0.3), (0.17, 0.07, 0.48), GOLD, (-0.28, 0, 0))
        box(torso, (0, -0.35, 0.36), (0.18, 0.03, 0.05), WHITE, (-0.28, 0, 0))
    else:
        ball(torso, (0, -0.26, 0.34), (0.17, 0.1, 0.18), BELLY if kind == "mage" else dark)
        box(torso, (0, 0.27, 0.26), (0.48, 0.08, 0.56), dark, (0.22, 0, 0))
    if kind == "archer":
        quiver = pivot(torso, (0.1, 0.38, 0.38))
        quiver.rotation_euler = (0, 0.5, 0)
        cone(quiver, (0, 0, 0), 0.1, 0.12, 0.55, WOOD)
        for x in (-0.06, 0.0, 0.06):
            rod(quiver, (x, 0, 0.25), (x * 1.5, 0, 0.5), 0.018, WOOD)
            box(quiver, (x * 1.5, 0, 0.5), (0.05, 0.03, 0.12), WHITE)

    head = r["head"] = pivot(torso, (0, 0, 0.55))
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
    if kind in ("mage", "sage"):
        hat = pivot(head, (0, 0.1, 0.66))
        hat.rotation_euler = (-0.14, 0, 0)
        cone(hat, (0, 0, 0), 0.5, 0.46, 0.06, dark)
        cone(hat, (0, 0, 0.08), 0.31, 0.27, 0.1, GOLD)
        cone(hat, (0, 0, 0.29), 0.27, 0.11, 0.34, robe)
        cone(hat, (0.07, 0.05, 0.52), 0.11, 0.0, 0.25, robe, (-0.4, 0.55, 0))
        if kind == "mage":
            ball(hat, (0, -0.24, 0.22), (0.055, 0.04, 0.055), gem, True)
    elif kind == "knight":
        ball(head, (0, 0.03, 0.55), (0.42, 0.36, 0.2), STEEL)
        box(head, (0, -0.28, 0.6), (0.62, 0.1, 0.07), GOLD)
        for i in range(5):
            ball(head, (0, -0.1 + i * 0.1, 0.8 - i * i * 0.012), (0.07, 0.1, 0.12), (214, 54, 60))
    elif kind == "archer":
        ball(head, (0, 0.06, 0.55), (0.43, 0.38, 0.17), robe)
        cone(head, (0, 0.38, 0.62), 0.22, 0.0, 0.46, robe, (-1.15, 0, 0))
        rod(head, (0.28, 0.0, 0.62), (0.44, 0.22, 0.95), 0.035, (232, 72, 52))
    elif kind == "blades":      # headband with trailing tails
        cone(head, (0, 0.0, 0.5), 0.42, 0.4, 0.1, robe)
        for x in (-0.1, 0.12):
            rod(head, (x, 0.3, 0.5), (x * 2.6, 0.72, 0.3), 0.045, robe)
        ball(head, (0, -0.36, 0.52), (0.06, 0.03, 0.06), gem, True)
    elif kind == "windhook":    # aviator cap, goggles and a long scarf
        ball(head, (0, 0.05, 0.54), (0.43, 0.37, 0.19), (132, 86, 52))
        for x in (-0.15, 0.15):
            ball(head, (x, -0.29, 0.63), (0.11, 0.07, 0.1), GOLD)
            ball(head, (x, -0.35, 0.63), (0.07, 0.03, 0.065), gem, True)
        cone(head, (0, 0, 0.02), 0.36, 0.34, 0.12, (236, 104, 74))
        rod(head, (0.16, 0.24, 0.02), (0.55, 0.55, -0.14), 0.07, (236, 104, 74))
    else:  # priest hood and halo
        ball(head, (0, 0.23, 0.32), (0.47, 0.27, 0.4), robe)
        for i in range(20):
            a = i * math.tau / 20
            ball(head, (math.cos(a) * 0.3, math.sin(a) * 0.2, 0.9), (0.05, 0.05, 0.035), GOLD, True)

    if kind == "sage":
        ball(head, (0, -0.3, 0.02), (0.23, 0.12, 0.17), WHITE)
        cone(head, (0, -0.31, -0.2), 0.0, 0.14, 0.34, WHITE)
        for x in (-0.22, 0.22):
            box(head, (x, -0.28, 0.62), (0.2, 0.07, 0.06), WHITE)

    for side, x in (("l", 0.31), ("r", -0.31)):
        arm = r["arm_" + side] = pivot(torso, (x, 0, 0.46))
        rod(arm, (0, 0, 0), (x * 0.45, -0.05, -0.26), 0.095, body_rgb)
        r["hand_" + side] = hand = pivot(arm, (x * 0.5, -0.07, -0.31))
        ball(hand, (0, 0, 0), (0.095, 0.095, 0.095), SKIN)
    main, off = r["hand_r"], r["hand_l"]
    weapon = r["weapon"] = pivot(main, (-0.13, -0.08, 0))
    if kind in ("mage", "priest", "sage"):
        rod(weapon, (0, 0, -0.42), (0, 0, 0.72), 0.036, GOLD if kind == "priest" else WOOD)
        if kind == "priest":
            for i in range(14):
                a = i * math.tau / 14
                ball(weapon, (math.cos(a) * 0.14, 0, 0.88 + math.sin(a) * 0.14), (0.042,) * 3, GOLD)
            r["gem"] = ball(weapon, (0, 0, 0.88), (0.07,) * 3, gem, True)
            cone(weapon, (0, -0.02, 0.62), 0.14, 0.06, 0.18, GOLD)      # the staff's bell
        else:
            for x in (-0.08, 0.08):
                rod(weapon, (0, 0, 0.7), (x, 0, 0.86), 0.028, WOOD)
            r["gem"] = ball(weapon, (0, 0, 0.88), (0.11, 0.11, 0.13), gem, True)
    elif kind == "knight":
        rod(weapon, (0, 0, -0.14), (0, 0, 0.08), 0.045, WOOD)
        rod(weapon, (0, 0, 0.05), (0, 0, 0.62), 0.045, WOOD)                 # Chime Hammer
        cone(weapon, (0, 0, 0.78), 0.19, 0.19, 0.4, GOLD, (0, math.pi / 2, 0))
        for x in (-0.22, 0.22):
            cone(weapon, (x, 0, 0.78), 0.215, 0.215, 0.07, STEEL, (0, math.pi / 2, 0))
        ball(weapon, (0, -0.19, 0.78), (0.055, 0.04, 0.055), gem, True)
        shield = pivot(off, (0.06, -0.12, 0.06))
        ball(shield, (0, 0, 0), (0.25, 0.07, 0.3), robe)
        ball(shield, (0, -0.055, 0), (0.17, 0.04, 0.21), STEEL)
        ball(shield, (0, -0.1, 0), (0.07, 0.035, 0.08), GOLD)
    elif kind == "blades":      # a clapper blade in each hand
        for hand_w in (weapon, pivot(off, (0.1, -0.08, 0))):
            rod(hand_w, (0, 0, -0.12), (0, 0, 0.08), 0.04, WOOD)
            ball(hand_w, (0, 0, -0.15), (0.07, 0.07, 0.07), GOLD)
            box(hand_w, (0, 0, 0.32), (0.11, 0.04, 0.46), STEEL)
            cone(hand_w, (0, 0, 0.62), 0.062, 0.0, 0.16, gem)
    elif kind == "windhook":
        rod(weapon, (0, 0, -0.35), (0, 0, 0.66), 0.036, WOOD)
        hook = [(0, 0, 0.66), (0.0, -0.02, 0.86), (0.18, -0.02, 0.96), (0.32, -0.02, 0.84), (0.3, -0.02, 0.68)]
        for a, b in zip(hook, hook[1:]):
            rod(weapon, a, b, 0.04, STEEL)
        ball(weapon, (0, 0, 0.66), (0.08, 0.08, 0.08), gem, True)
    else:  # bow, held in the off hand
        bow = r["bow"] = pivot(off, (0, -0.08, 0.04))
        pts = [(0, 0.16 - 0.24 * math.cos(a), math.sin(a) * 0.52) for a in [(-1.35 + i * 0.45) for i in range(7)]]
        for a, b in zip(pts, pts[1:]):
            rod(bow, a, b, 0.035, WOOD)
        r["string"] = rod(bow, pts[0], pts[-1], 0.01, WHITE)
        arrow = r["arrow"] = pivot(bow, (0, 0, 0))
        rod(arrow, (0, 0.3, 0), (0, -0.36, 0), 0.018, WOOD)
        cone(arrow, (0, -0.4, 0), 0.055, 0.0, 0.12, gem, (math.pi / 2, 0, 0))
    return r

def pose(r, kind, col):
    """Sets every moving pivot for sheet column `col`."""
    for k in ("torso", "head", "leg_l", "leg_r", "arm_l", "arm_r", "weapon"):
        r[k].rotation_euler = (0, 0, 0)
    r["torso"].location = (0, 0, 0.36)
    r["torso"].scale = (1, 1, 1)
    r["head"].location = (0, 0, 0.55)
    r["leg_l"].location = (0.2, 0, 0.36)
    r["leg_r"].location = (-0.2, 0, 0.36)
    squint = False
    melee = kind in ("knight", "blades", "windhook")
    rest_r = -0.12 if kind != "knight" else 0.0
    r["arm_r"].rotation_euler = (rest_r, 0.12, 0)
    r["arm_l"].rotation_euler = (0, -0.12, 0)
    if melee:
        r["weapon"].rotation_euler = (0.45, -0.25, 0)
    glow = 1.0
    if "arrow" in r:
        r["arrow"].hide_render = True
        for c in r["arrow"].children:
            c.hide_render = True

    if col < 4:                                   # idle: breathe, blink on the third frame
        b = math.sin(col / 4 * math.tau)
        r["torso"].location.z = 0.36 + b * 0.018
        r["torso"].scale = (1 + b * 0.015, 1 + b * 0.015, 1 + b * 0.025)
        r["head"].location.z = 0.55 + math.sin((col - 0.7) / 4 * math.tau) * 0.022
        r["arm_l"].rotation_euler.y = -0.12 - b * 0.08
        glow = 1.0 + b * 0.12
        squint = col == 2
    elif col < 10:                                # walk: 6 frames
        a = (col - 4) / 6 * math.tau
        s = math.sin(a)
        for side, sign in (("l", 1), ("r", -1)):
            leg = r["leg_" + side]
            leg.rotation_euler.x = s * sign * 0.75
            leg.location.z = 0.36 + max(0.0, math.cos(a) * sign) * 0.11
        r["torso"].location.z = 0.36 + abs(math.cos(a)) * 0.065 - 0.015
        r["torso"].rotation_euler = (0.13, s * 0.07, s * 0.12)
        r["head"].rotation_euler = (-0.08, -s * 0.05, -s * 0.08)
        r["arm_l"].rotation_euler.x = -s * 0.7
        r["arm_r"].rotation_euler.x = rest_r + s * (0.45 if kind != "knight" else 0.7)
    elif col < 14:                                # attack: wind up, hold, strike, recover
        i = col - 10
        lean = (-0.16, -0.24, 0.34, 0.16)[i]
        r["torso"].rotation_euler.x = lean
        r["head"].rotation_euler.x = -lean * 0.4
        r["leg_l"].rotation_euler.x = (0.1, 0.2, -0.45, -0.25)[i]
        r["leg_r"].rotation_euler.x = (-0.1, -0.2, 0.4, 0.2)[i]
        if melee:
            r["arm_r"].rotation_euler = ((-2.0, -2.7, -1.0, -0.45)[i], (0.3, 0.4, -0.1, 0)[i], 0)
            r["weapon"].rotation_euler = ((-0.2, -0.5, 1.45, 1.9)[i], 0, 0)
            r["torso"].rotation_euler.z = (-0.45, -0.7, 0.55, 0.35)[i]
            r["arm_l"].rotation_euler.x = (-0.4, -0.6, 0.3, 0.1)[i]
        elif kind == "archer":
            r["torso"].rotation_euler.z = (-0.3, -0.45, -0.4, -0.15)[i]
            r["head"].rotation_euler.z = (0.25, 0.4, 0.35, 0.12)[i]
            r["arm_l"].rotation_euler = (-1.5, -0.1, 0)
            r["bow"].rotation_euler = (1.5, 0, 0)
            r["arm_r"].rotation_euler = ((-1.3, -1.15, -0.6, -0.3)[i], (0.0, -0.25, 0.5, 0.2)[i], 0)
            if i < 2:
                r["arrow"].hide_render = False
                r["arrow"].location.y = (0.05, 0.16)[i]
                for c in r["arrow"].children:
                    c.hide_render = False
        else:
            r["arm_r"].rotation_euler = ((-0.9, -2.2, -1.45, -0.8)[i], 0.15, 0)
            r["weapon"].rotation_euler = ((0.5, 1.6, 2.5, 1.2)[i] if kind != "priest" else (0.7, 1.9, 1.7, 0.9)[i], 0, 0)
            r["arm_l"].rotation_euler.x = (-0.5, -1.0, -1.6, -0.7)[i]
            glow = (1.15, 1.5, 1.8, 1.2)[i]
        squint = i == 2
    else:                                         # hurt: knocked back
        r["torso"].rotation_euler = (-0.38, 0.14, 0)
        r["head"].rotation_euler.x = -0.18
        r["arm_l"].rotation_euler = (-0.7, -0.9, 0)
        r["arm_r"].rotation_euler = (-0.8, 0.8, 0)
        r["leg_l"].rotation_euler.x = -0.4
        squint = True
    if kind != "archer":
        if "bow" in r:
            r["bow"].rotation_euler = (0, 0, 0)
    elif not 10 <= col < 14:
        r["bow"].rotation_euler = (0, 0, 0)
    if "gem" in r:
        base = 0.07 if kind == "priest" else 0.11
        r["gem"].scale = (base * glow, base * glow, base * glow * 1.15)
    for o in r["eyes"]:
        o.hide_render = squint
    for o in r["lids"]:
        o.hide_render = not squint

def setup_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    try:
        sc.render.engine = "BLENDER_EEVEE_NEXT"
    except TypeError:  # Blender 5 uses the shorter engine id.
        sc.render.engine = "BLENDER_EEVEE"
    if hasattr(sc.eevee, "taa_render_samples"):
        sc.eevee.taa_render_samples = 1
    sc.render.resolution_x, sc.render.resolution_y = W, H
    sc.render.film_transparent = True
    sc.render.filter_size = 0.01
    sc.render.dither_intensity = 0.0
    sc.view_settings.view_transform = "Standard"
    sc.render.image_settings.color_mode = "RGBA"
    tilt = math.radians(24)
    ppu = 33.0
    cam = bpy.data.cameras.new("c")
    cam.type = "ORTHO"
    cam.ortho_scale = W / ppu
    o = bpy.data.objects.new("c", cam)
    sc.collection.objects.link(o)
    # the ground point under the frog lands 9 px above the bottom edge
    centre = Vector((0, 0, (H / 2 - 9) / ppu / math.cos(tilt)))
    back = Vector((0, -math.cos(tilt), math.sin(tilt)))
    o.location = centre + back * 8
    o.rotation_euler = (math.pi / 2 - tilt, 0, 0)
    sc.camera = o
    sun = bpy.data.lights.new("s", "SUN")
    sun.energy = 3.2
    sun.use_shadow = False
    s = bpy.data.objects.new("s", sun)
    sc.collection.objects.link(s)
    s.rotation_euler = (math.radians(42), math.radians(-34), 0)
    return sc

def outline(px):
    """px: H x W x 4 floats. Hard alpha plus a 1 px dark rim."""
    solid = px[..., 3] > 0.5
    px[~solid] = 0
    px[solid, 3] = 1
    near = np.zeros_like(solid)
    near[1:] |= solid[:-1]
    near[:-1] |= solid[1:]
    near[:, 1:] |= solid[:, :-1]
    near[:, :-1] |= solid[:, 1:]
    px[near & ~solid] = (0.07, 0.04, 0.11, 1)
    return px

def render_class(name):
    kind, robe, gem = CLASSES[name]
    sc = setup_scene()
    rig = build(kind, robe, gem)
    sheet = np.zeros((H * 8, W * COLS, 4), dtype=np.float32)
    tmp = os.path.join(tempfile.gettempdir(), "frog_frame.png")
    sc.render.filepath = tmp
    for d in range(8):
        rig["root"].rotation_euler = (0, 0, d * math.pi / 4)
        for col in range(COLS):
            pose(rig, kind, col)
            bpy.ops.render.render(write_still=True)
            img = bpy.data.images.load(tmp, check_existing=False)
            px = np.empty(W * H * 4, dtype=np.float32)
            img.pixels.foreach_get(px)
            bpy.data.images.remove(img)
            y = (7 - d) * H                       # Blender images are bottom-up
            sheet[y:y + H, col * W:(col + 1) * W] = outline(px.reshape(H, W, 4))
    out = bpy.data.images.new("sheet", W * COLS, H * 8, alpha=True)
    out.pixels.foreach_set(sheet.ravel())
    out.filepath_raw = os.path.join(OUT, name + ".png")
    out.file_format = "PNG"
    out.save()
    print("SHEET", name, flush=True)

if __name__ == "__main__":
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    for n in args or CLASSES:
        render_class(n)
