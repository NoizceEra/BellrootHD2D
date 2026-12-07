"""TRUE Blender rigs for four new Bellroot species, rendered to the 15x8 x 80px directional sprite contract.
Fox (Rowan), Mouse (Tuck), Salamander (Marl), Beetle (Brindle). ART-ONLY: nothing here registers an NPC.
Usage: blender -b --factory-startup -P tools/render_species_r1.py -- --preview [names]
       blender -b --factory-startup -P tools/render_species_r1.py -- --full [names]
No image-generation concept art is used as runtime pixels.
"""
import os, sys, math, tempfile
import bpy, numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import render_heroes as a
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.makedirs(os.path.join(ROOT, "art", "species"), exist_ok=True)
CREAM = (246, 232, 197); BRASS = (226, 174, 73); BLACK = (42, 36, 39); BROWN = (120, 75, 45); BOOK = (127, 57, 61)
WHITE = (250, 246, 238)

def legs_arms(rig, root, chest, skin, foot, hand, leg_w=.13, arm_len=.28, sx=.22, toe=CREAM):
    for sign in (-1, 1):
        leg = a.pivot(root, (sign * sx, 0, .33)); rig["legs"].append(leg); rig.setdefault("fx", []).append(sign * sx)
        a.ball(leg, (sign * .05, -.04, -.14), (leg_w, leg_w * 1.1, .2), skin)
        a.ball(leg, (sign * .07, -.13, -.265), (leg_w * 1.2, .2, .095), foot)
        for t in (-1, 0, 1):
            a.ball(leg, (sign * .07 + t * .07, -.29, -.285), (.034, .04, .034), toe)
    for s in (-1, 1):
        arm = a.pivot(chest, (s * .34, -.04, .47)); rig["arms"].append(arm)
        a.ball(arm, (s * .11, -.06, -.16), (.14, .17, arm_len), skin)
        a.ball(arm, (s * .18, -.14, -.34), (.11, .11, .11), hand)

def eyes(head, rig, x, y, z, big, lid_col, iris=BLACK, white=CREAM, spread=1.0):
    for s in (-1, 1):
        xx = s * x * spread
        a.ball(head, (xx, y, z), (big, big * .62, big * 1.05), white)
        a.ball(head, (xx, y - .06, z), (big * .6, big * .3, big * .72), iris)
        a.ball(head, (xx - s * .01, y - .095, z + .035), (big * .17, big * .1, big * .2), WHITE)
        lid = a.ball(head, (xx, y - .07, z + .005), (big * .98, big * .2, big * .5), lid_col)
        lid.hide_render = True; rig["lids"].append(lid)

def new_rig(root_z=0):
    root = a.pivot(None, (0, 0, 0)); chest = a.pivot(root, (0, 0, .35))
    return dict(root=root, torso=chest, head=None, legs=[], arms=[], lids=[], sway=[], hold=None), root, chest

def build_fox():
    f = (222, 118, 48); fd = (156, 70, 30); cream = (250, 232, 200); sock = (74, 48, 40); scarf = (52, 154, 156); scarf2 = (232, 190, 84)
    rig, root, chest = new_rig()
    legs_arms(rig, root, chest, f, sock, sock, leg_w=.11, arm_len=.27, sx=.2, toe=sock)
    a.ball(chest, (0, .02, .29), (.34, .28, .44), f)
    a.ball(chest, (0, -.22, .28), (.24, .12, .32), cream)
    # long slim coat with a belt
    a.cone(chest, (0, -.01, .14), .35, .26, .42, (70, 104, 122))
    a.box(chest, (0, -.33, .15), (.5, .06, .08), BROWN); a.box(chest, (0, -.37, .15), (.11, .04, .1), BRASS)
    # scarf with trailing tail
    a.cone(chest, (0, -.05, .66), .27, .22, .12, scarf)
    a.box(chest, (.14, -.2, .5), (.12, .05, .3), scarf2, (.1, 0, -.15))
    tail = a.pivot(chest, (0, .26, .18)); rig["sway"].append((tail, "z", .22))
    a.ball(tail, (0, .24, .08), (.18, .27, .19), f); a.ball(tail, (0, .42, .16), (.16, .22, .16), fd)
    a.ball(tail, (0, .58, .22), (.13, .14, .12), cream)
    a.ball(chest, (-.34, .12, .22), (.13, .09, .16), BROWN)       # satchel
    a.box(chest, (-.1, -.1, .5), (.5, .04, .04), BROWN, (0, .55, 0))
    head = a.pivot(chest, (0, -.10, .67)); rig["head"] = head
    a.ball(head, (0, -.02, .18), (.37, .33, .31), f)
    a.ball(head, (0, -.3, .1), (.19, .22, .13), cream)            # muzzle
    a.ball(head, (0, -.47, .14), (.075, .06, .055), BLACK)        # nose
    a.ball(head, (0, -.22, .03), (.2, .12, .08), cream)
    for s in (-1, 1):                                             # tall triangular ears
        a.cone(head, (s * .22, 0, .42), .17, .0, .5, f, (0, s * -.12, 0))
        a.cone(head, (s * .22, -.04, .42), .1, .0, .38, (240, 170, 150), (0, s * -.12, 0))
    a.ball(head, (0, -.02, .38), (.2, .17, .09), fd)              # head-top fur
    eyes(head, rig, .14, -.26, .27, .082, f, iris=(60, 40, 20), white=cream)
    for s in (-1, 1):
        for k in (0, 1):
            a.rod(head, (s * .1, -.43, .08 - k * .03), (s * .36, -.4, .12 - k * .08), .012, WHITE)
    # rolled map held at the hip
    a.rod(chest, (-.28, -.3, .12), (-.28, -.3, .62), .05, (230, 208, 150)); a.ball(chest, (-.28, -.3, .64), (.06, .06, .03), BOOK)
    return rig

def build_mouse():
    m = (156, 142, 128); md = (110, 96, 86); pink = (236, 176, 176); belly = (232, 220, 200); apron = (94, 124, 96)
    rig, root, chest = new_rig()
    legs_arms(rig, root, chest, m, pink, m, leg_w=.1, arm_len=.25, sx=.18, toe=pink)
    a.ball(chest, (0, .02, .27), (.33, .27, .4), m)
    a.ball(chest, (0, -.22, .26), (.23, .1, .3), belly)
    a.cone(chest, (0, -.01, .12), .34, .24, .4, (136, 92, 70))
    a.box(chest, (0, -.34, .26), (.34, .06, .4), apron)                         # tinker apron
    for x in (-.14, .14): a.box(chest, (x, -.39, .16), (.12, .04, .12), BROWN)
    a.box(chest, (0, -.34, .08), (.5, .06, .07), BROWN)
    for i in range(3): a.rod(chest, (-.12 + i * .12, -.4, .36), (-.12 + i * .12, -.4, .44), .014, (190, 198, 204))  # pocket tools
    tail = a.pivot(chest, (0, .22, .12)); rig["sway"].append((tail, "z", .3))
    a.rod(tail, (0, .1, .02), (.08, .38, .02), .035, pink); a.rod(tail, (.08, .38, .02), (-.04, .62, .1), .03, pink)
    a.rod(tail, (-.04, .62, .1), (.1, .8, .22), .024, pink)
    head = a.pivot(chest, (0, -.10, .62)); rig["head"] = head
    a.ball(head, (0, -.03, .17), (.35, .31, .3), m)
    a.ball(head, (0, -.3, .1), (.17, .2, .13), belly)
    a.ball(head, (0, -.46, .13), (.06, .05, .05), pink)
    for s in (-1, 1):                                             # huge round ears
        a.ball(head, (s * .33, .02, .38), (.2, .06, .2), m)
        a.ball(head, (s * .33, -.03, .38), (.15, .04, .15), pink)
    eyes(head, rig, .13, -.26, .25, .078, m, iris=(30, 24, 28))
    for s in (-1, 1):
        for k in (0, 1, 2):
            a.rod(head, (s * .08, -.45, .08 - k * .02), (s * .38, -.42 + k * .02, .13 - k * .1), .01, WHITE)
    # goggles pushed up on the forehead
    a.box(head, (0, -.1, .5), (.62, .07, .08), (86, 64, 54))
    for s in (-1, 1):
        a.ball(head, (s * .16, -.14, .51), (.11, .05, .11), BRASS); a.ball(head, (s * .16, -.17, .51), (.075, .03, .075), (140, 232, 255), True)
    # wrench
    arm = rig["arms"][1]
    a.rod(arm, (.26, -.2, -.22), (.3, -.2, .26), .036, (176, 184, 190))
    a.ball(arm, (.3, -.2, .32), (.1, .05, .09), (176, 184, 190)); a.ball(arm, (.3, -.2, .36), (.05, .06, .05), (0, 0, 0, ) if False else m)
    a.box(chest, (.3, .3, .25), (.2, .16, .26), BROWN)           # pack
    return rig

def build_salamander():
    s_ = (88, 122, 168); sd = (60, 88, 134); belly = (236, 206, 150); orange = (236, 120, 56); gill = (240, 110, 120)
    rig, root, chest = new_rig()
    legs_arms(rig, root, chest, s_, s_, s_, leg_w=.12, arm_len=.28, sx=.2, toe=orange)
    a.ball(chest, (0, .02, .28), (.36, .3, .44), s_)
    a.ball(chest, (0, -.24, .27), (.25, .1, .32), belly)
    a.cone(chest, (0, -.01, .13), .37, .26, .4, (210, 186, 112))                # ranger tunic
    for x, z in ((-.22, .3), (.2, .4), (.05, .22), (-.1, .5), (.25, .2)):
        a.ball(chest, (x, .26, z), (.06, .03, .06), orange)                     # back spots
    a.box(chest, (0, -.35, .12), (.52, .06, .07), BROWN)
    tail = a.pivot(chest, (0, .24, .14)); rig["sway"].append((tail, "z", .28))
    a.ball(tail, (0, .22, .06), (.17, .28, .15), s_); a.ball(tail, (0, .44, .06), (.13, .22, .11), sd); a.ball(tail, (0, .6, .08), (.08, .14, .07), sd)
    for y in (.22, .42): a.ball(tail, (0, y, .16), (.05, .06, .04), orange)
    head = a.pivot(chest, (0, -.10, .64)); rig["head"] = head
    a.ball(head, (0, -.04, .16), (.44, .37, .27), s_)                            # broad flat head
    a.ball(head, (0, -.32, .08), (.3, .17, .12), s_); a.ball(head, (0, -.28, .0), (.26, .13, .06), belly)
    a.ball(head, (-.06, -.46, .12), (.02, .012, .018), sd); a.ball(head, (.06, -.46, .12), (.02, .012, .018), sd)
    for s in (-1, 1):                                                            # feathery external gills
        g = a.pivot(head, (s * .4, -.02, .2)); rig["sway"].append((g, "y", .12 * s))
        for k, ang in enumerate((-.6, -.05, .5)):
            a.rod(g, (0, 0, 0), (s * (.22 + .02 * k), .08, .07 + .15 * ang), .026, gill)
            a.ball(g, (s * (.25 + .02 * k), .09, .08 + .16 * ang), (.058, .035, .06), (250, 160, 170))
    eyes(head, rig, .21, -.27, .27, .1, s_, iris=(30, 24, 28), white=(238, 226, 160), spread=1.0)
    # lantern pole in hand
    arm = rig["arms"][1]
    a.rod(arm, (.28, -.2, -.26), (.3, -.2, .5), .03, BROWN)
    a.rod(arm, (.3, -.2, .5), (.12, -.2, .56), .026, BROWN)
    a.box(arm, (.1, -.2, .4), (.14, .14, .18), (90, 70, 60)); a.ball(arm, (.1, -.2, .4), (.07, .07, .09), (255, 220, 130), True)
    a.box(chest, (-.3, .24, .25), (.18, .16, .24), BROWN)
    return rig

def build_beetle():
    b = (60, 92, 70); bd = (38, 62, 52); shell = (46, 122, 96); sheen = (96, 176, 150); belly = (190, 170, 120); jaw = (214, 184, 110)
    rig, root, chest = new_rig()
    legs_arms(rig, root, chest, bd, bd, bd, leg_w=.11, arm_len=.27, sx=.21, toe=(30, 44, 38))
    a.ball(chest, (0, .02, .29), (.35, .29, .44), b)
    a.ball(chest, (0, -.24, .28), (.24, .1, .3), belly)
    # leather harness over the thorax
    a.box(chest, (0, -.31, .35), (.48, .06, .06), BROWN, (0, 0, .5)); a.box(chest, (0, -.31, .35), (.48, .06, .06), BROWN, (0, 0, -.5))
    a.ball(chest, (0, -.34, .35), (.06, .04, .06), BRASS)
    a.box(chest, (0, -.33, .1), (.5, .06, .08), BROWN)
    # elytra: two glossy wing-cases split down the back, slightly open at the base
    for s in (-1, 1):
        wing = a.pivot(chest, (s * .02, .2, .62)); rig["sway"].append((wing, "z", .05 * s))
        a.ball(wing, (s * .18, .08, -.3), (.21, .13, .44), shell)
        a.ball(wing, (s * .18, .17, -.3), (.19, .04, .4), sheen)
        for k in range(3): a.ball(wing, (s * .18, .21, -.1 - k * .17), (.07, .02, .05), (24, 74, 62))
    a.rod(chest, (0, .3, .08), (0, .3, .66), .018, (20, 52, 44))
    head = a.pivot(chest, (0, -.10, .66)); rig["head"] = head
    a.ball(head, (0, -.03, .15), (.37, .32, .3), b)
    a.ball(head, (0, -.27, .07), (.28, .13, .15), bd)
    for s in (-1, 1):                                                            # mandibles
        a.cone(head, (s * .09, -.42, .02), .06, .0, .24, jaw, (math.radians(100), 0, s * .5))
    for s in (-1, 1):                                                            # club antennae
        ant = a.pivot(head, (s * .13, -.2, .36)); rig["sway"].append((ant, "y", .18 * s))
        a.rod(ant, (0, 0, 0), (s * .12, -.08, .26), .024, bd); a.rod(ant, (s * .12, -.08, .3), (s * .2, -.1, .4), .022, bd)
        a.ball(ant, (s * .21, -.1, .43), (.07, .06, .09), (220, 170, 70))
    eyes(head, rig, .21, -.22, .22, .105, b, iris=(20, 20, 24), white=(210, 190, 90))
    # garden trowel + watering can on the hip
    arm = rig["arms"][1]
    a.rod(arm, (.27, -.2, -.2), (.3, -.2, .18), .032, BROWN)
    a.box(arm, (.3, -.2, .28), (.1, .03, .2), (176, 184, 190), (0, 0, .0))
    a.box(chest, (-.34, .1, .2), (.2, .18, .22), (120, 110, 70))
    return rig

BUILD = {"rowan": ("fox", build_fox), "tuck": ("mouse", build_mouse), "marl": ("salamander", build_salamander), "brindle": ("beetle", build_beetle)}

def pose(r, col):
    body = r["torso"]; head = r["head"]
    body.location = (0, 0, .35); body.rotation_euler = (0, 0, 0); head.rotation_euler = (0, 0, 0)
    for part in r["arms"] + r["legs"]: part.rotation_euler = (0, 0, 0)
    for i, foot in enumerate(r["legs"]): foot.location = (r["fx"][i], 0, .33)
    for lid in r["lids"]: lid.hide_render = True
    for p, ax, amp in r["sway"]: p.rotation_euler = (0, 0, 0)
    t = 0.0
    if col < 4:
        body.location.z += (0, .014, .007, -.009)[col]
        head.rotation_euler = ((0, 0, 0), (.02, -.04, .03), (.01, .025, -.02), (-.02, .04, -.03))[col]
        if col == 2:
            for lid in r["lids"]: lid.hide_render = False
        t = (0, .6, 0, -.6)[col]
    elif col < 10:
        ph = (col - 4) * 2 * math.pi / 6; s = math.sin(ph)
        body.location.z += abs(math.cos(ph)) * .04
        body.rotation_euler = (0, .015, .035 * s); head.rotation_euler = (0, -.025 * s, -.016 * s)
        r["legs"][0].rotation_euler.x = .33 * s; r["legs"][1].rotation_euler.x = -.33 * s
        for i, foot in enumerate(r["legs"]):
            adv = s if i == 0 else -s
            foot.location.z = .33 + max(0.0, adv) * .078; foot.location.y = -max(0.0, adv) * .06
        r["arms"][0].rotation_euler.x = -.13 * s; r["arms"][1].rotation_euler.x = .13 * s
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

def render(name, preview):
    species, builder = BUILD[name]
    sc = a.setup_scene(); sc.render.image_settings.file_format = "PNG"
    rig = builder(); temp = os.path.join(tempfile.gettempdir(), "bellroot_species_frame.png")
    sc.render.filepath = temp; sheet = np.zeros((640, 1200, 4), np.float32)
    dirs = (0, 2, 4, 6) if preview else range(8); cols = (0,) if preview else range(15)
    for d in dirs:
        rig["root"].rotation_euler = (0, 0, d * math.pi / 4)
        for col in cols:
            pose(rig, col); bpy.ops.render.render(write_still=True)
            img = bpy.data.images.load(temp, check_existing=False)
            pixels = np.empty(80 * 80 * 4, np.float32); img.pixels.foreach_get(pixels); bpy.data.images.remove(img)
            sheet[(7 - d) * 80:(8 - d) * 80, col * 80:(col + 1) * 80] = a.outline(pixels.reshape(80, 80, 4))
        print("SPECIES_RENDER", name, "preview" if preview else "full", d, flush=True)
    if preview:
        four = np.zeros((80, 320, 4), np.float32)
        for i, d in enumerate(dirs): four[:, i * 80:(i + 1) * 80] = sheet[(7 - d) * 80:(8 - d) * 80, :80]
        out = bpy.data.images.new("t", 320, 80, alpha=True); out.pixels.foreach_set(four.ravel())
        out.filepath_raw = os.path.join(ROOT, "art", "species", f"{species}_{name}_turnaround.png")
    else:
        out = bpy.data.images.new("s", 1200, 640, alpha=True); out.pixels.foreach_set(sheet.ravel())
        out.filepath_raw = os.path.join(ROOT, "art", "heroes", f"{species}_{name}.png")
    out.file_format = "PNG"; out.save(); bpy.data.images.remove(out)
    print("SPECIES_FINISHED", name, flush=True)

if __name__ == "__main__":
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    preview = "--preview" in args
    names = [n for n in BUILD if n in args] or list(BUILD)
    for n in names: render(n, preview)
