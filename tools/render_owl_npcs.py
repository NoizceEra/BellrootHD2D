#!/usr/bin/env python3
"""Original Bellroot owl NPCs via the existing Blender hero art renderer.

Usage:
  blender -b --factory-startup -P tools/render_owl_npcs.py -- --preview
  blender -b --factory-startup -P tools/render_owl_npcs.py -- --full
Output:
  art/owls/owl_{archivist,wayfinder}_portrait.png (80 x 80)
  art/heroes/owl_{archivist,wayfinder}.png (15 x 8 sheets)
  art/owls/owl_turnaround.png (contact sheet)
No species unlocks, gameplay or story identities are created.
"""
import math
import os
import sys
import tempfile
import numpy as np
import bpy
from mathutils import Vector
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import render_heroes as art

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PORTRAITS = os.path.join(ROOT, "art", "owls")
SHEETS = os.path.join(ROOT, "art", "heroes")
os.makedirs(PORTRAITS, exist_ok=True)
W = H = 80
COLS, ROWS = 15, 8
OUTLINE = (0.07, 0.04, 0.11, 1.0)

PALETTES = {
    "archivist": dict(body=(148, 99, 62), facial=(231, 198, 140), chest=(198, 164, 112),
                      wings=(111, 69, 50), robe=(54, 99, 100), trim=(205, 159, 83),
                      iris=(222, 160, 62), feet=(190, 130, 59), book=(105, 58, 70)),
    "wayfinder": dict(body=(159, 175, 176), facial=(240, 238, 212), chest=(205, 216, 203),
                      wings=(106, 128, 140), robe=(109, 66, 103), trim=(202, 179, 116),
                      iris=(106, 184, 190), feet=(175, 133, 92), book=(75, 116, 131)),
}


def feather(parent, start, end, radius, rgb):
    return art.rod(parent, start, end, radius, rgb)


def build(kind, variant="work"):
    p = PALETTES[kind].copy()
    if variant == "rain":
        p["robe"] = (56, 74, 92) if kind == "archivist" else (56, 89, 97)
        p["trim"] = (144, 166, 159)
    elif variant == "festival":
        p["robe"] = (130, 63, 65) if kind == "archivist" else (49, 112, 112)
        p["trim"] = (238, 192, 88)
    root = art.pivot(None, (0, 0, 0))
    torso = art.pivot(root, (0, 0, 0.36))
    r = dict(root=root, torso=torso, wings=[], feet=[], lids=[])
    # Rounder archivist and long-winged wayfinder stay different in grayscale.

    # Owl feet are deliberately visible below the scholar's mantle.
    for x in (-0.19, 0.19):
        leg = art.pivot(root, (x, -0.045, 0.27))
        r["feet"].append(leg)
        art.ball(leg, (0, 0, -0.09), (.11, .12, .17), p["feet"])
        for dx in (-.075, 0, .075):
            art.rod(leg, (dx * .5, -.11, -.19), (dx, -.3, -.25), .029, p["feet"])

    # Sculpted lower body, tunic and little scalloped feather hem.
    art.ball(torso, (0, .00, .28), (.41 if kind == "archivist" else .35, .32, .47), p["body"])
    # The owl's rear plumage must remain visible through the travel clothes.
    for x in (-.24, 0, .24):
        art.ball(torso, (x, .27, -.01), (.145, .14, .24), p["wings"])
    art.cone(torso, (0, .03, .15), .43, .27, .50, p["robe"])
    art.ball(torso, (0, -.29, .37), (.27, .085, .32), p["chest"])
    art.box(torso, (0, -.37, .16), (.40, .055, .07), p["trim"])
    art.ball(torso, (0, -.395, .18), (.075, .055, .07), p["trim"])
    if variant == "rain":
        # Folded weather mantle with a real downward cape silhouette and clasp.
        art.box(torso, (0, .31, .18), (.79, .15, .84), p["robe"], (.08, 0, 0))
        for sx in (-1, 1):
            art.cone(torso, (sx*.38, .32, -.13), .17, .005, .43, p["robe"], (math.pi, 0, 0))
            art.ball(torso, (sx*.34, -.16, .55), (.19, .20, .15), p["robe"])
        art.ball(torso, (0, -.32, .51), (.12, .07, .10), p["trim"])
        art.box(torso, (0, .40, .29), (.27, .08, .39), p["trim"])
    elif variant == "festival":
        # Structural asymmetrical sash, tiny bell clasp and trailing pennant.
        art.box(torso, (.14, -.345, .36), (.16, .08, .59), p["trim"], (0, 0, -.22))
        art.ball(torso, (.13, -.43, .34), (.09, .055, .10), (255, 217, 124))
        art.cone(torso, (.13, -.46, .27), .08, .012, .16, p["trim"], (math.pi, 0, 0))
        art.box(torso, (.32, .34, -.01), (.17, .06, .60), p["trim"], (0, -.1, .15))
        for sx in (-1, 1):
            art.ball(torso, (sx*.30, -.32, .50), (.11, .10, .095), p["trim"])
    for x in (-.23, -.08, .08, .23):
        feather(torso, (x, -.12, -.03), (x * 1.15, -.13, -.24), .068, p["robe"])
    # Breast feather pennants: thicker and fewer, so they survive 80px reduction.
    for x in (-.19, 0, .19):
        art.ball(torso, (x, -.39, .31), (.10, .055, .17), p["facial"])
        art.cone(torso, (x * 1.05, -.395, .17), .09, 0.005, .18, p["chest"], (math.pi, 0, 0))

    # Wings read as folded arms rather than frog-like hands.
    for sign in (-1, 1):
        wing = art.pivot(torso, (sign * (.40 if kind == "archivist" else .34), 0.01, .42))
        r["wings"].append(wing)
        art.ball(wing, (sign * .085, .03, -.13), (.18, .23, .34), p["wings"])
        for i in range(3):
            feather(wing, (sign * (.13 + .02 * i), -.065, -.22),
                    (sign * (.25 + .01 * i), -.04, -.41 + i * .045), .075, p["body"])
        # A pointed feathered wing-tip instead of a human hand-shaped ball.
        art.ball(wing, (sign * .15, -.10, -.33), (.10, .11, .11), p["wings"])
        for n in range(3):
            art.cone(wing, (sign * (.17 + .055 * n), -.11, -.39 - .04 * n), .085, .008, .20, p["wings"], (math.pi, 0, 0))

    head = art.pivot(torso, (0, -.04, .77))
    r["head"] = head
    # Large round owl head, facial discs, brow tufts, contrasting beak.
    art.ball(head, (0, .01, .09), (.51 if kind == "archivist" else .46, .40, .40), p["body"])
    # A rear crown fan makes the back view unmistakably avian.
    for x in (-.30, -.15, 0, .15, .30):
        art.ball(head, (x, .29, .15), (.11, .10, .20), p["wings"])
    for sign in (-1, 1):
        art.cone(head, (sign * .38, .03, .46), .17, 0.015, .30, p["wings"],
                 (0, sign * -.23, sign * -.27))
        # Pale facial discs sit slightly proud of the skull, with dark outer ring.
        art.ball(head, (sign * .215, -.335, .12), (.267, .13, .282), p["wings"])
        art.ball(head, (sign * .215, -.362, .11), (.239, .13, .255), p["facial"])
        art.ball(head, (sign * .215, -.449, .11), (.139, .063, .158), (251, 239, 213))
        art.ball(head, (sign * .215, -.504, .115), (.081, .032, .095), p["iris"])
        art.ball(head, (sign * .215, -.529, .116), (.048, .025, .066), (33, 31, 42))
        art.ball(head, (sign * .198, -.549, .151), (.021, .013, .025), (255, 250, 224), True)
        # brow ridge and compact cheek feather shapes
        brow = art.ball(head, (sign * .24, -.430, .31), (.24, .065, .078), p["wings"])
        blink = art.ball(head, (sign * .215, -.565, .11), (.148, .030, .080), p["wings"])
        blink.hide_render = True
        r["lids"].append(blink)
        # Short cheek ruff scallops, not an undifferentiated feather sphere.
        for i in range(2):
            art.cone(head, (sign * (.43 + .025*i), -.31, -.13 + i*.08), .095, .006, .17, p["facial"], (math.pi, 0, sign*.15))
        art.ball(head, (sign * .38, -.28, -.09), (.13, .16, .15), p["facial"])
    # Distinct hooked beak, with an angled lower tip visible at profile angles.
    art.cone(head, (0, -.55, -.005), .126, .012, .245, p["feet"], (math.pi / 2, 0, 0))
    art.ball(head, (0, -.607, -.083), (.080, .062, .091), p["feet"])
    # Lower breast feather marks avoid excessively fine single-pixel fuzz.
    for x in (-.16, .16):
        feather(torso, (x, -.39, .11), (x * 1.10, -.395, -.015), .049, p["chest"])

    # Distinctive scholarly/work equipment; silhouette is visible from behind.
    if kind == "archivist":
        # Visible folio binding and slim sealed record tube on the back.
        art.box(torso, (-.34, -.39, .23), (.28, .14, .33), p["book"], (0, 0, -.25))
        art.box(torso, (-.37, -.48, .23), (.065, .025, .31), p["trim"])
        art.rod(torso, (.33, .40, .01), (.33, .42, .59), .060, p["book"])
        art.ball(torso, (.33, .42, .59), (.075, .075, .055), p["trim"])
        art.box(torso, (-.34, -.479, .23), (.22, .018, .275), p["trim"], (0, 0, -.25))
        art.rod(torso, (.40, -.21, .07), (.51, -.26, .77), .026, p["trim"])
        art.ball(torso, (.51, -.26, .80), (.075, .055, .11), p["facial"])
        art.box(torso, (0, .318, .39), (.37, .11, .25), p["book"], (.1, 0, 0))
    else:
        # External travel-pack silhouette with cross-body strap and rolled map.
        art.box(torso, (.34, -.34, .17), (.30, .20, .37), p["book"], (0, 0, .18))
        art.box(torso, (-.15, -.34, .31), (.075, .05, .60), p["trim"], (0, 0, -.35))
        art.rod(torso, (-.31, .38, .08), (-.32, .39, .68), .077, p["book"])
        art.ball(torso, (-.32, .39, .70), (.092, .09, .050), p["trim"])
        art.rod(torso, (.39, -.45, .12), (.45, -.45, .55), .026, p["trim"])
        art.ball(torso, (.45, -.45, .60), (.12, .05, .12), p["trim"])
        art.ball(torso, (.45, -.502, .61), (.055, .025, .055), p["iris"])
        art.box(torso, (-.22, .32, .26), (.20, .10, .33), p["book"], (0, 0, -.16))
    return r


def pose(rig, col):
    root = rig["root"]
    torso = rig["torso"]
    head = rig["head"]
    for i, f in enumerate(rig["feet"]):
        f.rotation_euler = (0, 0, 0)
        f.location = ((-1 if i == 0 else 1)*.19, -.045, .27)
    for w in rig["wings"]:
        w.rotation_euler = (0, 0, 0)
    for lid in rig["lids"]:
        lid.hide_render = True
    torso.location = (0, 0, .36)
    torso.rotation_euler = (0, 0, 0)
    head.rotation_euler = (0, 0, 0)
    if col < 4:
        # Soft asymmetric head tilts and a deliberate blink on idle frame 2.
        tilt = ((0, 0, 0), (.018, -.045, .045), (.008, .026, -.02), (-.022, .055, -.058))[col]
        torso.location.z += (0, .018, .009, -.012)[col]
        head.rotation_euler = tilt
        if col == 2:
            for lid in rig["lids"]:
                lid.hide_render = False
    elif col < 10:
        a = (col - 4) * math.tau / 6
        s = math.sin(a)
        torso.location.z += abs(math.cos(a)) * .048
        torso.rotation_euler = (.03, 0, .04 * s)
        head.rotation_euler = (-.018, -.025 * s, -.01 * s)
        for i, w in enumerate(rig["wings"]):
            w.rotation_euler.x = (1 if i == 0 else -1) * s * .20
        for i, f in enumerate(rig["feet"]):
            advance = s if i == 0 else -s
            f.rotation_euler.x = (.27 if i == 0 else -.27) * s
            # Lift the advancing talon and leave the other planted.
            f.location.z = .27 + max(0.0, advance) * .065
            f.location.y = -.045 - max(0.0, advance) * .045
    elif col < 14:
        a = (-.18, -.30, .28, .09)[col - 10]
        torso.rotation_euler.x = a
        head.rotation_euler.x = -a * .38
        rig["wings"][0].rotation_euler.y = (.20, .40, -.50, -.12)[col - 10]
        rig["wings"][1].rotation_euler.y = (-.20, -.40, .50, .12)[col - 10]
    else:
        torso.rotation_euler = (-.26, .12, 0)
        head.rotation_euler = (-.14, 0, -.10)


def pixels(tmp):
    img = bpy.data.images.load(tmp, check_existing=False)
    px = np.empty(W * H * 4, dtype=np.float32)
    img.pixels.foreach_get(px)
    bpy.data.images.remove(img)
    return art.outline(px.reshape(H, W, 4))


def render_person(kind, mode, variant="work"):
    scene = art.setup_scene()
    scene.render.image_settings.file_format = "PNG"
    rig = build(kind, variant)
    root = rig["root"]
    temporary = os.path.join(tempfile.gettempdir(), "bellroot_owl_frame.png")
    scene.render.filepath = temporary
    sheet = np.zeros((H * 8, W * COLS, 4), dtype=np.float32)
    if mode == "preview":
        directions = [0, 2, 4, 6]
        columns = [0]
    else:
        directions = range(8)
        columns = range(COLS)
    for d in directions:
        root.rotation_euler = (0, 0, d * math.pi / 4)
        for col in columns:
            pose(rig, col)
            bpy.ops.render.render(write_still=True)
            sheet[(7 - d) * H:(8 - d) * H, col * W:(col + 1) * W] = pixels(temporary)
        print("OWL_RENDER", kind, variant, mode, d, flush=True)
    # Original frog and turtle pipeline stores RGBA sprite sheets in 1200 x 640.
    if mode == "preview":
        sample = np.zeros((H, W * 4, 4), dtype=np.float32)
        for i, d in enumerate(directions):
            sample[:, i * W:(i + 1) * W] = sheet[(7 - d) * H:(8 - d) * H, 0:W]
        out = bpy.data.images.new("owl_turn", W * 4, H, alpha=True)
        out.pixels.foreach_set(sample.ravel())
        out.filepath_raw = os.path.join(PORTRAITS, "owl_" + kind + "_turnaround.png")
    else:
        out = bpy.data.images.new("owl_sheet", W * COLS, H * ROWS, alpha=True)
        out.pixels.foreach_set(sheet.ravel())
        filename = "owl_" + kind + ("" if variant == "work" else "_" + variant) + ".png"
        out.filepath_raw = os.path.join(SHEETS, filename)
    out.file_format = "PNG"
    out.save()
    bpy.data.images.remove(out)
    print("OWL_FINISHED", kind, variant, mode, flush=True)


if __name__ == "__main__":
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    mode = "preview" if "--preview" in args else "full"
    outfits = ("work",) if mode == "preview" else (("rain", "festival") if "--variants" in args else ("work", "rain", "festival"))
    for who in ("archivist", "wayfinder"):
        for outfit in outfits:
            render_person(who, mode, outfit)
