"""TRUE Blender rigs for four new Bellroot species (chibi storybook proportions), rendered to the 15x8 x 80px sprite contract.
Fox (Rowan), Mouse (Tuck), Salamander (Marl), Beetle (Brindle). ART-ONLY: nothing here registers an NPC.
Each species renders twice: a dressed sheet (starter outfit + tool) and a *_base sheet with the bare body, so outfits can be layered later.
Usage: blender -b --factory-startup -P tools/render_species_r1.py -- --preview|--full [names]
No image-generation concept art is used as runtime pixels.
"""
import os, sys, math, tempfile
import bpy, numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import render_heroes as a
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.makedirs(os.path.join(ROOT, "art", "species"), exist_ok=True)
CREAM = (250, 238, 210); BRASS = (236, 186, 80); INK = (48, 36, 44); BROWN = (126, 82, 52); WHITE = (255, 252, 246)
PINK = (246, 168, 176); GLOW = (255, 232, 150); SKYGLASS = (150, 236, 255)
BODY_Z = .27; LEG_Z = .24

def new_rig():
    root = a.pivot(None, (0, 0, 0)); root.scale = (1.15, 1.15, 1.15); chest = a.pivot(root, (0, 0, BODY_Z))
    return dict(root=root, torso=chest, head=None, legs=[], arms=[], lids=[], sway=[], fx=[]), root, chest

def limbs(rig, root, chest, skin, foot, hand, toe=None, sx=.16):
    for sign in (-1, 1):
        leg = a.pivot(root, (sign * sx, 0, LEG_Z)); rig["legs"].append(leg); rig["fx"].append(sign * sx)
        a.ball(leg, (sign * .02, -.03, -.09), (.11, .12, .13), skin)
        a.ball(leg, (sign * .03, -.1, -.19), (.125, .17, .08), foot)
        if toe:
            for t in (-1, 0, 1): a.ball(leg, (sign * .03 + t * .05, -.25, -.205), (.03, .03, .03), toe)
    for s in (-1, 1):
        arm = a.pivot(chest, (s * .27, -.03, .32)); rig["arms"].append(arm)
        a.ball(arm, (s * .07, -.04, -.1), (.1, .11, .15), skin)
        a.ball(arm, (s * .1, -.09, -.22), (.095, .095, .095), hand)

def torso(chest, skin, belly):
    a.ball(chest, (0, .01, .2), (.3, .25, .3), skin)
    a.ball(chest, (0, -.19, .19), (.2, .09, .22), belly)

def face(head, rig, eye_x, eye_y, eye_z, big, lid_col, iris, white=WHITE, blush=PINK, cheek_x=.28):
    for s in (-1, 1):
        x = s * eye_x
        a.ball(head, (x, eye_y, eye_z), (big, big * .62, big * 1.12), white)
        a.ball(head, (x, eye_y - .045, eye_z - .005), (big * .8, big * .35, big * .98), iris)
        a.ball(head, (x, eye_y - .062, eye_z), (big * .5, big * .22, big * .66), INK)
        a.ball(head, (x - s * .03, eye_y - .085, eye_z + .05), (big * .24, big * .12, big * .27), WHITE)
        a.ball(head, (x + s * .035, eye_y - .08, eye_z - .04), (big * .12, big * .08, big * .12), WHITE)
        lid = a.ball(head, (x, eye_y - .055, eye_z + .005), (big * 1.02, big * .22, big * .6), lid_col)
        lid.hide_render = True; rig["lids"].append(lid)
        a.ball(head, (s * cheek_x, eye_y + .02, eye_z - .15), (.08, .03, .05), blush)

def smile(head, y, z, w=.07):
    a.rod(head, (-w, y, z + .012), (0, y - .012, z - .008), .012, INK); a.rod(head, (0, y - .012, z - .008), (w, y, z + .012), .012, INK)

def build(species, dressed):
    return {"fox": fox, "mouse": mouse, "salamander": salamander, "beetle": beetle}[species](dressed)

def fox(D):
    f = (240, 140, 66); fd = (190, 92, 44); cream = CREAM; sock = (96, 62, 52)
    rig, root, chest = new_rig(); limbs(rig, root, chest, f, sock, sock, sx=.15)
    torso(chest, f, cream)
    tail = a.pivot(chest, (0, .22, .1)); rig["sway"].append((tail, "z", .3))
    a.ball(tail, (0, .2, .1), (.17, .22, .17), f); a.ball(tail, (0, .4, .16), (.2, .22, .19), fd); a.ball(tail, (0, .56, .22), (.14, .13, .12), cream)
    head = a.pivot(chest, (0, -.06, .4)); rig["head"] = head
    a.ball(head, (0, -.02, .28), (.47, .41, .38), f)
    for s in (-1, 1): a.ball(head, (s * .33, -.22, .15), (.15, .13, .12), cream)          # cheek ruffs
    a.ball(head, (0, -.36, .17), (.2, .12, .12), cream); a.ball(head, (0, -.46, .22), (.055, .04, .04), INK)
    for s in (-1, 1):
        a.cone(head, (s * .27, 0, .72), .19, .0, .46, f, (0, s * -.12, 0)); a.cone(head, (s * .27, -.05, .7), .11, .0, .34, PINK, (0, s * -.12, 0))
    face(head, rig, .19, -.37, .3, .115, f, (110, 66, 36), blush=PINK)
    smile(head, -.45, .14)
    if D:
        a.cone(chest, (0, .0, .1), .33, .26, .3, (84, 120, 150))                       # little blue coat skirt
        a.cone(chest, (0, -.02, .38), .22, .2, .09, (60, 170, 170)); a.box(chest, (.1, -.2, .26), (.1, .04, .26), (240, 200, 90), (.1, 0, -.15))
        a.box(chest, (0, -.25, .12), (.44, .05, .06), BROWN); a.ball(chest, (0, -.28, .12), (.05, .03, .05), BRASS)
        a.ball(chest, (-.3, .1, .14), (.1, .08, .12), BROWN)
        a.ball(chest, (0, -.28, .36), (.045, .02, .05), GLOW, True)                      # star charm
        a.rod(chest, (.28, -.22, .0), (.28, -.22, .46), .035, (236, 214, 160))
    return rig

def mouse(D):
    m = (196, 186, 190); md = (150, 138, 146); pink = (248, 178, 190); belly = (250, 240, 232)
    rig, root, chest = new_rig(); limbs(rig, root, chest, m, pink, m, sx=.14)
    torso(chest, m, belly)
    tail = a.pivot(chest, (0, .2, .06)); rig["sway"].append((tail, "z", .35))
    a.rod(tail, (0, .08, .02), (.1, .3, .02), .035, pink); a.rod(tail, (.1, .3, .02), (-.04, .5, .1), .03, pink); a.ball(tail, (-.04, .52, .12), (.05, .05, .05), pink)
    head = a.pivot(chest, (0, -.06, .4)); rig["head"] = head
    a.ball(head, (0, -.02, .28), (.46, .41, .38), m)
    a.ball(head, (0, -.34, .17), (.17, .12, .1), belly); a.ball(head, (0, -.45, .21), (.05, .04, .04), pink)
    for s in (-1, 1):
        a.ball(head, (s * .4, 0, .54), (.22, .06, .22), m); a.ball(head, (s * .4, -.045, .54), (.16, .045, .16), pink)
        for k in (0, 1): a.rod(head, (s * .1, -.43, .18 - k * .03), (s * .4, -.4, .22 - k * .1), .009, WHITE)
    face(head, rig, .19, -.37, .3, .115, m, (80, 56, 70), blush=pink)
    smile(head, -.45, .12, .06)
    if D:
        a.cone(chest, (0, .0, .1), .33, .27, .3, (150, 120, 160))                       # lilac smock
        a.box(chest, (0, -.24, .22), (.3, .05, .3), (104, 148, 110)); a.ball(chest, (-.08, -.28, .3), (.04, .02, .04), BRASS); a.ball(chest, (.08, -.28, .3), (.04, .02, .04), BRASS)
        a.box(chest, (0, -.25, .08), (.44, .05, .06), BROWN)
        a.box(head, (0, -.08, .56), (.6, .07, .07), (150, 102, 74))                     # goggle strap
        for s in (-1, 1): a.ball(head, (s * .15, -.1, .6), (.1, .05, .1), BRASS); a.ball(head, (s * .15, -.13, .6), (.07, .03, .07), SKYGLASS, True)
        a.rod(chest, (.28, -.2, -.04), (.3, -.2, .42), .03, (200, 206, 212)); a.ball(chest, (.3, -.2, .46), (.085, .04, .08), (200, 206, 212))
        a.ball(chest, (-.3, .12, .16), (.1, .08, .12), BROWN)
    return rig

def salamander(D):
    s_ = (236, 176, 206); sd = (206, 134, 178); belly = (254, 232, 226); gill = (255, 120, 140)
    rig, root, chest = new_rig(); limbs(rig, root, chest, s_, s_, s_, toe=(252, 214, 226), sx=.15)
    torso(chest, s_, belly)
    for x, z in ((-.16, .3), (.14, .36), (.02, .16), (-.06, .45)): a.ball(chest, (x, .22, z), (.05, .025, .05), (250, 210, 230))
    tail = a.pivot(chest, (0, .2, .08)); rig["sway"].append((tail, "z", .35))
    a.ball(tail, (0, .2, .06), (.15, .22, .14), s_); a.ball(tail, (0, .38, .06), (.12, .18, .11), sd); a.box(tail, (0, .36, .2), (.03, .3, .14), gill)
    head = a.pivot(chest, (0, -.06, .4)); rig["head"] = head
    a.ball(head, (0, -.02, .27), (.52, .42, .36), s_)
    a.ball(head, (0, -.34, .14), (.26, .1, .1), belly)
    for s in (-1, 1):
        g = a.pivot(head, (s * .42, .0, .3)); rig["sway"].append((g, "y", .14 * s))
        for k, ang in enumerate((-.7, 0, .7)):
            a.rod(g, (0, 0, 0), (s * .24, .06, .02 + .17 * ang), .03, gill); a.ball(g, (s * .28, .07, .03 + .19 * ang), (.07, .045, .07), (255, 170, 184))
    face(head, rig, .21, -.38, .28, .12, s_, (96, 60, 90), blush=(255, 140, 160), cheek_x=.33)
    smile(head, -.44, .1, .09)
    if D:
        a.cone(chest, (0, .0, .1), .33, .27, .28, (104, 196, 160))                      # leaf tunic
        for i in range(7):
            ang = math.pi * 2 * i / 7; a.cone(chest, (math.sin(ang) * .24, math.cos(ang) * -.2, .04), .09, .0, .18, (70, 160, 120), (math.pi, 0, 0))
        a.cone(chest, (0, 0, .4), .26, .2, .08, (255, 216, 120))
        arm = rig["arms"][1]
        a.rod(arm, (.14, -.2, -.28), (.16, -.2, .42), .028, BROWN); a.rod(arm, (.16, -.2, .42), (-.04, -.2, .5), .024, BROWN)
        a.box(arm, (-.06, -.2, .36), (.13, .13, .16), (120, 96, 80)); a.ball(arm, (-.06, -.2, .36), (.07, .07, .085), GLOW, True)
    return rig

def beetle(D):
    b = (150, 196, 132); bd = (98, 150, 102); belly = (252, 240, 196); shell = (96, 204, 180); sheen = (170, 240, 220)
    rig, root, chest = new_rig(); limbs(rig, root, chest, b, bd, b, toe=bd, sx=.15)
    torso(chest, b, belly)
    for s in (-1, 1):
        wing = a.pivot(chest, (s * .02, .17, .45)); rig["sway"].append((wing, "z", .05 * s))
        a.ball(wing, (s * .17, .06, -.24), (.2, .13, .36), shell); a.ball(wing, (s * .17, .14, -.24), (.17, .04, .31), sheen)
        for k, (x, z) in enumerate(((.08, -.12), (.2, -.22), (.1, -.33))): a.ball(wing, (s * x + s * .06, .19, z), (.055, .02, .055), CREAM)
    head = a.pivot(chest, (0, -.06, .4)); rig["head"] = head
    a.ball(head, (0, -.02, .28), (.46, .41, .38), b)
    a.ball(head, (0, -.35, .13), (.2, .1, .1), bd)
    for s in (-1, 1):
        a.cone(head, (s * .07, -.43, .1), .04, .0, .13, CREAM, (math.radians(100), 0, s * .5))
        ant = a.pivot(head, (s * .15, -.12, .5)); rig["sway"].append((ant, "y", .2 * s))
        a.rod(ant, (0, 0, 0), (s * .12, -.04, .2), .022, bd); a.rod(ant, (s * .12, -.04, .2), (s * .2, -.1, .3), .02, bd); a.ball(ant, (s * .21, -.11, .33), (.075, .07, .075), GLOW, True)
    face(head, rig, .19, -.37, .3, .125, b, (70, 100, 60), blush=(250, 170, 160), cheek_x=.3)
    smile(head, -.44, .12, .06)
    if D:
        a.box(chest, (0, -.23, .32), (.36, .05, .05), BROWN, (0, 0, .6)); a.box(chest, (0, -.23, .32), (.36, .05, .05), BROWN, (0, 0, -.6)); a.ball(chest, (0, -.27, .32), (.05, .03, .05), BRASS)
        a.cone(chest, (0, 0, .09), .31, .26, .2, (250, 210, 130)); a.box(chest, (0, -.25, .1), (.42, .05, .06), BROWN)
        arm = rig["arms"][1]
        a.rod(arm, (.14, -.2, -.24), (.17, -.2, .12), .03, BROWN); a.box(arm, (.17, -.2, .24), (.09, .03, .18), (200, 208, 214))
        a.box(chest, (-.3, .1, .14), (.14, .12, .16), (214, 170, 100))
    return rig

BUILD = {"rowan": "fox", "tuck": "mouse", "marl": "salamander", "brindle": "beetle"}

def pose(r, col):
    body = r["torso"]; head = r["head"]
    body.location = (0, 0, BODY_Z); body.rotation_euler = (0, 0, 0); head.rotation_euler = (0, 0, 0)
    for part in r["arms"] + r["legs"]: part.rotation_euler = (0, 0, 0)
    for i, foot in enumerate(r["legs"]): foot.location = (r["fx"][i], 0, LEG_Z)
    for lid in r["lids"]: lid.hide_render = True
    for p, ax, amp in r["sway"]: p.rotation_euler = (0, 0, 0)
    t = 0.0
    if col < 4:
        body.location.z += (0, .014, .007, -.009)[col]
        head.rotation_euler = ((0, 0, 0), (.03, -.05, .04), (.01, .03, -.03), (-.03, .05, -.04))[col]
        if col == 2:
            for lid in r["lids"]: lid.hide_render = False
        t = (0, .6, 0, -.6)[col]
    elif col < 10:
        ph = (col - 4) * 2 * math.pi / 6; s = math.sin(ph)
        body.location.z += abs(math.cos(ph)) * .04
        body.rotation_euler = (0, .015, .04 * s); head.rotation_euler = (0, -.03 * s, -.02 * s)
        r["legs"][0].rotation_euler.x = .33 * s; r["legs"][1].rotation_euler.x = -.33 * s
        for i, foot in enumerate(r["legs"]):
            adv = s if i == 0 else -s
            foot.location.z = LEG_Z + max(0.0, adv) * .06; foot.location.y = -max(0.0, adv) * .05
        r["arms"][0].rotation_euler.x = -.15 * s; r["arms"][1].rotation_euler.x = .15 * s
        t = s
    elif col < 14:
        i = col - 10
        body.rotation_euler.x = (-.09, -.2, .12, .06)[i]; head.rotation_euler.x = (.02, .08, -.06, 0)[i]
        r["arms"][0].rotation_euler.y = (.1, .3, -.2, 0)[i]; r["arms"][1].rotation_euler.y = (-.1, -.3, .2, 0)[i]
        t = (.2, .9, -.8, 0)[i]
    else:
        body.rotation_euler = (-.18, .08, -.13); head.rotation_euler = (-.12, 0, .08); r["arms"][0].rotation_euler.y = .4; t = -1
    for p, ax, amp in r["sway"]:
        if ax == "z": p.rotation_euler.z = amp * t
        else: p.rotation_euler.y = amp * t * 1.3

def render(name, preview, dressed):
    species = BUILD[name]
    sc = a.setup_scene(); sc.render.image_settings.file_format = "PNG"
    rig = build(species, dressed); temp = os.path.join(tempfile.gettempdir(), "bellroot_species_frame.png")
    sc.render.filepath = temp; sheet = np.zeros((640, 1200, 4), np.float32)
    dirs = (0, 2, 4, 6) if preview else range(8); cols = (0,) if preview else range(15)
    for d in dirs:
        rig["root"].rotation_euler = (0, 0, d * math.pi / 4)
        for col in cols:
            pose(rig, col); bpy.ops.render.render(write_still=True)
            img = bpy.data.images.load(temp, check_existing=False)
            pixels = np.empty(80 * 80 * 4, np.float32); img.pixels.foreach_get(pixels); bpy.data.images.remove(img)
            sheet[(7 - d) * 80:(8 - d) * 80, col * 80:(col + 1) * 80] = a.outline(pixels.reshape(80, 80, 4))
        print("SPECIES_RENDER", name, "dressed" if dressed else "base", d, flush=True)
    if preview:
        four = np.zeros((80, 320, 4), np.float32)
        for i, d in enumerate(dirs): four[:, i * 80:(i + 1) * 80] = sheet[(7 - d) * 80:(8 - d) * 80, :80]
        out = bpy.data.images.new("t", 320, 80, alpha=True); out.pixels.foreach_set(four.ravel())
        out.filepath_raw = os.path.join(ROOT, "art", "species", f"{species}_{name}{'' if dressed else '_base'}_turnaround.png")
    else:
        out = bpy.data.images.new("s", 1200, 640, alpha=True); out.pixels.foreach_set(sheet.ravel())
        out.filepath_raw = os.path.join(ROOT, "art", "heroes", f"{species}_{name}{'' if dressed else '_base'}.png")
    out.file_format = "PNG"; out.save(); bpy.data.images.remove(out)
    print("SPECIES_FINISHED", name, "dressed" if dressed else "base", flush=True)

if __name__ == "__main__":
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    preview = "--preview" in args
    names = [n for n in BUILD if n in args] or list(BUILD)
    for n in names:
        render(n, preview, True)
        if "--base" in args or not preview: render(n, preview, False)
