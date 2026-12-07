"""Modular outfit and hat layers for the four R1 species (fox Rowan, mouse Tuck, salamander Marl, beetle Brindle).
Each species gets a body layer, three outfit layers and three hat layers. Every layer is its own 15x8 x 80px sheet.
Layers are rendered with the bare body as a *holdout*: the body still hides the parts of a garment that sit behind it,
but only the garment's own pixels are written. Stacking body, outfit, hat in that order is then occlusion-correct.
Layers carry no outline; tools/build_species_looks.py composites them and outlines the result once.
Usage: blender -b --factory-startup -P tools/render_species_layers.py -- [--preview] [--tools] [rowan tuck marl brindle]
(--tools renders only the carried-tool layers)
"""
import os, sys, math, tempfile
import bpy, numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import render_heroes as a
import render_species_r1 as s
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "art", "species", "layers"); os.makedirs(OUT, exist_ok=True)
BROWN, CREAM, BRASS, WHITE, GLOW, INK = s.BROWN, s.CREAM, s.BRASS, s.WHITE, s.GLOW, s.INK
SILVER = (196, 206, 220); GOLD = (240, 196, 80); PINK = s.PINK

# ---- shared garment helpers -------------------------------------------------------------------------------------------
def tunic(R, col, trim=None, hem=.34, sleeve=None, arms=True):
    c = R["torso"]
    a.ball(c, (0, .01, .2), (.318, .268, .285), col)
    a.cone(c, (0, 0, .02), hem + .02, .28, .22, col)
    if trim: a.cone(c, (0, 0, -.08), hem + .03, hem + .025, .035, trim)
    if arms:
        for i, arm in enumerate(R["arms"]):
            sg = -1 if i == 0 else 1
            a.ball(arm, (sg * .075, -.04, -.085), (.118, .128, .15), sleeve or col)
            if trim: a.ball(arm, (sg * .09, -.07, -.17), (.108, .108, .04), trim)

def belt(R, col, buckle=BRASS, z=.04):
    c = R["torso"]
    a.cone(c, (0, 0, z), .325, .315, .06, col); a.ball(c, (0, -.31, z), (.055, .03, .05), buckle)

def cape(R, col, trim=None, length=.6):
    c = R["torso"]
    a.box(c, (0, .27, .22 - length / 2 + .1), (.62, .05, length), col, (.12, 0, 0))
    a.ball(c, (0, .24, .45), (.3, .12, .09), col)
    if trim: a.box(c, (0, .31, -.14 + .1), (.64, .05, .05), trim, (.12, 0, 0))

def collar(R, col, r=.3):
    c = R["torso"]
    a.cone(c, (0, -.01, .43), r, r - .04, .07, col)

def foot_wraps(R, col):
    for leg, sx in zip(R["legs"], R["fx"]):
        sg = -1 if sx < 0 else 1
        a.ball(leg, (sg * .03, -.1, -.18), (.14, .185, .095), col)

def pants(R, col):
    for leg, sx in zip(R["legs"], R["fx"]):
        sg = -1 if sx < 0 else 1
        a.ball(leg, (sg * .02, -.03, -.085), (.125, .135, .125), col)

def ring(parent, centre, rx, ry, z, n, size, col, glow=False):
    for i in range(n):
        t = math.tau * i / n
        a.ball(parent, (centre[0] + math.sin(t) * rx, centre[1] - math.cos(t) * ry, z), size, col, glow)

def lift(R):
    """Hats sit on the crown: a pivot a little above the head so they clear the head surface."""
    return a.pivot(R["head"], (0, 0, .08))

# ---- FOX ------------------------------------------------------------------------------------------------------------------
def fox_courier(R):
    c = R["torso"]; tunic(R, (84, 120, 150), (240, 200, 90)); belt(R, BROWN)
    a.cone(c, (0, -.02, .4), .24, .21, .09, (60, 170, 170)); a.box(c, (.1, -.22, .26), (.1, .04, .28), (240, 200, 90), (.1, 0, -.15))
    a.ball(c, (-.32, .1, .12), (.1, .08, .12), BROWN); a.ball(c, (0, -.28, .3), (.045, .02, .05), GLOW, True)
def fox_woodland(R):
    c = R["torso"]; tunic(R, (216, 176, 104), (120, 90, 60), sleeve=(150, 112, 70)); belt(R, (96, 70, 48), (120, 190, 110))
    cape(R, (92, 152, 90), (60, 110, 70), .62); collar(R, (92, 152, 90), .31)
    a.ball(c, (0, -.3, .42), (.05, .03, .06), (126, 214, 110), True)
def fox_festival(R):
    c = R["torso"]; tunic(R, (210, 70, 84), (246, 206, 96)); belt(R, (246, 206, 96), (255, 255, 255), .05)
    a.box(c, (0, .3, .06), (.3, .05, .22), (246, 206, 96), (0, 0, .5)); a.box(c, (0, .3, .06), (.3, .05, .22), (246, 206, 96), (0, 0, -.5))
    for arm in R["arms"]: a.ball(arm, (0, -.1, -.19), (.04, .04, .05), GLOW, True)
    for sg in (-1, 1): a.rod(c, (sg * .12, -.3, .0), (sg * .12, -.3, -.16), .015, (246, 206, 96)); a.ball(c, (sg * .12, -.3, -.18), (.04, .04, .045), GLOW, True)
def fox_cap(R):
    h = lift(R); a.ball(h, (0, -.12, .6), (.27, .23, .09), (70, 110, 160)); a.box(h, (0, -.31, .57), (.29, .14, .03), (50, 84, 130))
    a.rod(h, (.14, -.02, .62), (.3, .1, .9), .028, CREAM); a.rod(h, (.3, .1, .9), (.32, .12, .98), .02, PINK)
def fox_flowers(R):
    h = lift(R)
    for i, col in enumerate(((255, 160, 190), WHITE, (255, 214, 120), (255, 160, 190), WHITE)):
        t = math.pi * (0.18 + 0.64 * i / 4)
        x, y, z = math.cos(t) * -.18 * -1, -math.sin(t) * .3 + .0, .6 + .02 * math.sin(t)
        a.ball(h, (x, y - .02, z), (.085, .05, .085), col); a.ball(h, (x, y - .06, z), (.035, .02, .035), (250, 200, 60))
    a.ball(h, (0, -.02, .66), (.09, .06, .08), (255, 214, 120))
def fox_circlet(R):
    h = lift(R); ring(h, (0, -.02, 0), .31, .27, .52, 14, (.04, .04, .035), GOLD)
    a.ball(h, (0, -.3, .54), (.07, .045, .08), (255, 244, 170), True); a.ball(h, (0, -.34, .54), (.03, .02, .04), WHITE)

# ---- MOUSE ----------------------------------------------------------------------------------------------------------------
def mouse_tinker(R):
    c = R["torso"]; tunic(R, (150, 120, 160), (104, 148, 110)); belt(R, BROWN)
    a.box(c, (0, -.26, .2), (.3, .05, .3), (104, 148, 110)); [a.ball(c, (x, -.295, .3), (.04, .02, .04), BRASS) for x in (-.08, .08)]
    a.rod(c, (.28, -.2, -.04), (.3, -.2, .42), .03, SILVER); a.ball(c, (.3, -.2, .46), (.085, .04, .08), SILVER); a.ball(c, (-.32, .12, .14), (.1, .08, .12), BROWN)
def mouse_baker(R):
    c = R["torso"]; tunic(R, (250, 240, 224), (110, 150, 214)); belt(R, (110, 150, 214), WHITE)
    a.box(c, (0, -.27, .14), (.34, .05, .36), WHITE)
    for z in (.0, .12, .24): a.box(c, (0, -.3, z), (.34, .02, .035), (110, 150, 214))
    a.box(c, (0, .27, .02), (.1, .05, .18), (110, 150, 214), (0, 0, .5)); a.box(c, (0, .27, .02), (.1, .05, .18), (110, 150, 214), (0, 0, -.5))
def mouse_squire(R):
    c = R["torso"]; tunic(R, (206, 214, 226), (150, 160, 176), sleeve=(100, 130, 196)); belt(R, (110, 84, 60), GOLD)
    a.box(c, (0, -.27, .17), (.26, .05, .4), (206, 214, 226)); a.ball(c, (0, -.3, .24), (.07, .02, .08), (214, 70, 80), True)
    for i, arm in enumerate(R["arms"]): a.ball(arm, ((-1 if i == 0 else 1) * .06, -.03, .02), (.14, .14, .08), SILVER)
    cape(R, (80, 106, 190), GOLD, .55)
def mouse_goggles(R):
    h = lift(R); a.box(h, (0, -.08, .56), (.6, .07, .07), (150, 102, 74))
    for sg in (-1, 1): a.ball(h, (sg * .15, -.1, .6), (.1, .05, .1), BRASS); a.ball(h, (sg * .15, -.13, .6), (.07, .03, .07), s.SKYGLASS, True)
def mouse_toque(R):
    h = lift(R); a.cone(h, (0, -.06, .62), .2, .2, .08, WHITE)
    for x, y, z, r in ((0, -.06, .8, .19), (-.13, -.04, .76, .12), (.13, -.04, .76, .12), (0, .0, .9, .12)): a.ball(h, (x, y, z), (r, r, r * .9), WHITE)
def mouse_acorn(R):
    h = lift(R); a.ball(h, (0, -.06, .62), (.3, .28, .17), (176, 120, 70)); a.cone(h, (0, -.06, .56), .32, .3, .07, (140, 92, 56))
    a.rod(h, (0, -.06, .76), (.03, -.06, .88), .03, (110, 84, 52))

# ---- SALAMANDER -----------------------------------------------------------------------------------------------------------
def sal_leaf(R):
    c = R["torso"]; tunic(R, (104, 196, 160), None)
    for i in range(7):
        t = math.tau * i / 7; a.cone(c, (math.sin(t) * .26, -math.cos(t) * .22, -.04), .09, .0, .2, (70, 160, 120), (math.pi, 0, 0))
    a.cone(c, (0, 0, .4), .26, .2, .08, (255, 216, 120))
    arm = R["arms"][1]; a.rod(arm, (.14, -.2, -.28), (.16, -.2, .42), .028, BROWN); a.rod(arm, (.16, -.2, .42), (-.04, -.2, .5), .024, BROWN)
    a.box(arm, (-.06, -.2, .36), (.13, .13, .16), (120, 96, 80)); a.ball(arm, (-.06, -.2, .36), (.07, .07, .085), GLOW, True)
def sal_star(R):
    c = R["torso"]; tunic(R, (72, 84, 168), GOLD, hem=.35); cape(R, (126, 92, 190), GOLD, .6); collar(R, (126, 92, 190), .32)
    for x, z in ((-.14, .3), (.12, .2), (0, .38), (.16, .02), (-.1, .06)): a.ball(c, (x, -.285 + abs(x) * .3, z), (.04, .018, .04), (255, 240, 150), True)
def sal_shell(R):
    c = R["torso"]; tunic(R, (90, 190, 200), (250, 240, 226), sleeve=(70, 160, 180))
    for i in range(7):
        t = math.pi * (0.12 + 0.76 * i / 6); a.ball(c, (math.cos(t) * -.29, -math.sin(t) * .25, .44), (.1, .05, .09), (252, 226, 214))
    for z in (.3, .18, .06): a.ball(c, (0, -.285, z), (.045, .025, .045), (255, 252, 246))
def sal_lily(R):
    h = lift(R); a.cone(h, (0, -.02, .64), .3, .33, .05, (92, 176, 92), (.15, 0, 0))
    for i in range(5):
        t = math.tau * i / 5; a.ball(h, (math.sin(t) * .06, -.04 - math.cos(t) * .05, .72), (.05, .05, .1), (255, 170, 200))
    a.ball(h, (0, -.04, .74), (.04, .04, .05), (255, 232, 140), True)
def sal_tiara(R):
    h = lift(R)
    for i in range(9):
        t = math.pi * (0.1 + 0.8 * i / 8); x = math.cos(t) * -.25; y = -math.sin(t) * .27 + .0
        a.ball(h, (x, y - .02, .56 + .05 * math.sin(t) + .08 * (1 - abs(i - 4) / 4)), (.045, .045, .045), GOLD)
    a.ball(h, (0, -.3, .7), (.07, .045, .09), (255, 252, 246), True)
    for sg in (-1, 1): a.ball(h, (sg * .17, -.26, .64), (.045, .035, .05), (255, 214, 232), True)
def sal_mushroom(R):
    h = lift(R); a.ball(h, (0, -.02, .64), (.34, .31, .14), (214, 70, 74)); a.cone(h, (0, -.02, .6), .36, .33, .05, (240, 226, 206))
    for x, y in ((-.14, -.1), (.12, -.14), (0, .1), (.2, .02), (-.2, .05)): a.ball(h, (x, y, .72), (.05, .05, .02), WHITE)

# ---- BEETLE ---------------------------------------------------------------------------------------------------------------
def bee_garden(R):
    c = R["torso"]; tunic(R, (250, 210, 130), BROWN, sleeve=(250, 210, 130), arms=False); belt(R, BROWN)
    a.box(c, (0, -.23, .32), (.36, .05, .05), BROWN, (0, 0, .6)); a.box(c, (0, -.23, .32), (.36, .05, .05), BROWN, (0, 0, -.6)); a.ball(c, (0, -.27, .32), (.05, .03, .05), BRASS)
    arm = R["arms"][1]; a.rod(arm, (.14, -.2, -.24), (.17, -.2, .12), .03, BROWN); a.box(arm, (.17, -.2, .24), (.09, .03, .18), SILVER)
def bee_knight(R):
    c = R["torso"]; tunic(R, (190, 200, 214), (150, 160, 176), arms=False); belt(R, (110, 84, 60), GOLD)
    a.ball(c, (0, -.22, .26), (.26, .1, .22), SILVER); a.ball(c, (0, -.3, .3), (.05, .02, .09), (150, 160, 176))
    for i, arm in enumerate(R["arms"]): a.ball(arm, ((-1 if i == 0 else 1) * .06, -.03, .02), (.14, .14, .09), SILVER)
def bee_herald(R):
    c = R["torso"]; tunic(R, (130, 84, 170), GOLD, arms=False); a.box(c, (0, -.27, .13), (.14, .05, .42), GOLD)
    cape(R, (110, 70, 150), GOLD, .5); a.ball(c, (0, -.3, .32), (.06, .02, .06), (255, 250, 220), True)
    for i, arm in enumerate(R["arms"]): a.ball(arm, ((-1 if i == 0 else 1) * .075, -.04, -.085), (.118, .128, .15), (130, 84, 170))
def bee_straw(R):
    h = lift(R); a.cone(h, (0, -.04, .6), .5, .3, .06, (236, 206, 120)); a.ball(h, (0, -.04, .7), (.26, .24, .15), (236, 206, 120)); a.cone(h, (0, -.04, .68), .27, .26, .05, (214, 88, 96))
def bee_helm(R):
    h = lift(R); a.ball(h, (0, -.04, .6), (.34, .31, .22), SILVER); a.cone(h, (0, -.04, .5), .36, .34, .06, (150, 160, 176)); a.box(h, (0, -.04, .84), (.05, .3, .09), (214, 70, 80))
    a.ball(h, (0, -.34, .54), (.04, .02, .07), (130, 140, 156))
def bee_petals(R):
    h = lift(R)
    for i in range(8):
        t = math.tau * i / 8; a.ball(h, (math.sin(t) * .22, -.02 - math.cos(t) * .2, .64), (.1, .05, .06), (255, 176, 206) if i % 2 else (255, 214, 232))
    a.ball(h, (0, -.02, .7), (.09, .09, .06), (255, 220, 120), True)


# ---- TOOLS (carried weapons; they hang off an arm pivot so they swing with the attack frames) ------------------------------
WOOD = (186, 140, 90)
def hand(R, i=1, tilt=.6):
    """Tools are tilted outward about the hand so the big chibi head does not hide them. Returns (parent, side)."""
    arm = R["arms"][i]; sg = -1 if i == 0 else 1
    g = a.pivot(arm, (sg * .1, -.1, -.22)); g.rotation_euler = (0, sg * tilt, 0)
    h = a.pivot(g, (-sg * .1, .1, .22))
    return h, sg
def fox_wand(R):
    arm, sg = hand(R); a.rod(arm, (sg * .1, -.1, -.3), (sg * .14, -.13, .26), .024, WOOD)
    a.ball(arm, (sg * .14, -.13, .34), (.08, .05, .08), GLOW, True)
    for r in (0, math.pi / 2): a.box(arm, (sg * .14, -.13, .34), (.2, .03, .03), GOLD, (0, 0, r))
def fox_sword(R):
    arm, sg = hand(R); a.box(arm, (sg * .11, -.12, .08), (.05, .025, .4), SILVER, (0, 0, 0)); a.cone(arm, (sg * .11, -.12, .31), .03, .0, .1, SILVER)
    a.box(arm, (sg * .1, -.1, -.14), (.2, .045, .04), GOLD); a.rod(arm, (sg * .1, -.1, -.14), (sg * .1, -.1, -.28), .026, BROWN); a.ball(arm, (sg * .1, -.1, -.3), (.04, .04, .04), GOLD)
def fox_crook(R):
    arm, sg = hand(R); a.rod(arm, (sg * .1, -.1, -.3), (sg * .13, -.12, .36), .024, WOOD)
    pts = [(sg * .13, -.12, .36), (sg * .19, -.12, .46), (sg * .27, -.12, .46), (sg * .31, -.12, .38), (sg * .27, -.12, .32)]
    for p, q in zip(pts, pts[1:]): a.rod(arm, p, q, .024, WOOD)
    a.ball(arm, (sg * .27, -.12, .27), (.045, .045, .06), GLOW, True)
def mouse_wrench(R):
    arm, sg = hand(R); a.rod(arm, (sg * .1, -.1, -.28), (sg * .12, -.12, .26), .034, SILVER); a.ball(arm, (sg * .12, -.12, .32), (.1, .05, .09), SILVER); a.ball(arm, (sg * .12, -.12, .36), (.045, .06, .045), (90, 90, 100))
def mouse_needle(R):
    arm, sg = hand(R); a.rod(arm, (sg * .1, -.1, -.26), (sg * .12, -.12, .38), .016, SILVER); a.cone(arm, (sg * .12, -.12, .43), .02, .0, .08, SILVER)
    a.cone(arm, (sg * .1, -.1, -.1), .1, .08, .03, BRASS); a.ball(arm, (sg * .1, -.1, -.28), (.045, .045, .045), PINK)
    a.ball(arm, (sg * .22, -.12, .02), (.05, .03, .05), PINK, True)
def mouse_mallet(R):
    arm, sg = hand(R); a.rod(arm, (sg * .1, -.1, -.3), (sg * .12, -.12, .24), .03, WOOD); a.box(arm, (sg * .12, -.12, .32), (.22, .14, .14), (166, 116, 70))
    for x in (-.09, .09): a.box(arm, (sg * .12 + x, -.12, .32), (.03, .15, .15), BRASS)
def sal_lantern(R):
    arm, sg = hand(R); a.rod(arm, (sg * .14, -.2, -.28), (sg * .16, -.2, .42), .028, BROWN); a.rod(arm, (sg * .16, -.2, .42), (sg * .06, -.2, .5), .024, BROWN)
    a.box(arm, (sg * .05, -.2, .38), (.13, .13, .16), (120, 96, 80)); a.ball(arm, (sg * .05, -.2, .38), (.07, .07, .085), GLOW, True)
def sal_trident(R):
    arm, sg = hand(R); a.rod(arm, (sg * .1, -.1, -.3), (sg * .13, -.12, .34), .026, (120, 190, 200))
    for x in (-.1, 0, .1): a.cone(arm, (sg * .13 + x, -.12, .46), .03, .0, .16, SILVER)
    a.box(arm, (sg * .13, -.12, .36), (.26, .035, .035), SILVER)
def sal_flute(R):
    arm, sg = hand(R); a.rod(arm, (sg * .08, -.1, -.14), (sg * .2, -.15, .3), .03, (140, 210, 150))
    for k in range(3): a.ball(arm, (sg * (.11 + .035 * k), -.145, -.06 + .12 * k), (.02, .02, .02), (50, 70, 50))
    for x, z in ((.3, .4), (.38, .5)): a.ball(arm, (sg * x, -.15, z), (.05, .035, .05), GLOW, True)
def bee_trowel(R):
    arm, sg = hand(R); a.rod(arm, (sg * .12, -.1, -.26), (sg * .14, -.12, .12), .03, BROWN); a.box(arm, (sg * .14, -.12, .24), (.1, .03, .18), SILVER)
def bee_spear(R):
    arm, sg = hand(R); a.rod(arm, (sg * .1, -.1, -.34), (sg * .13, -.12, .5), .026, WOOD); a.cone(arm, (sg * .13, -.12, .62), .06, .0, .2, SILVER)
    a.ball(arm, (sg * .13, -.12, .46), (.05, .05, .07), (214, 70, 80))
def bee_buckler(R):
    arm, sg = hand(R, 0, 0.0); a.cone(arm, (sg * .12, -.2, -.12), .24, .24, .05, (190, 200, 214), (math.pi / 2, 0, 0))
    a.cone(arm, (sg * .12, -.25, -.12), .16, .16, .03, (214, 70, 80), (math.pi / 2, 0, 0)); a.ball(arm, (sg * .12, -.28, -.12), (.06, .04, .06), GOLD)

LAYERS = {
    "rowan": [("outfit", "courier", fox_courier), ("outfit", "woodland", fox_woodland), ("outfit", "festival", fox_festival), ("hat", "cap", fox_cap), ("hat", "flowers", fox_flowers), ("hat", "circlet", fox_circlet), ("tool", "wand", fox_wand), ("tool", "sword", fox_sword), ("tool", "crook", fox_crook)],
    "tuck": [("outfit", "tinker", mouse_tinker), ("outfit", "baker", mouse_baker), ("outfit", "squire", mouse_squire), ("hat", "goggles", mouse_goggles), ("hat", "toque", mouse_toque), ("hat", "acorn", mouse_acorn), ("tool", "wrench", mouse_wrench), ("tool", "needle", mouse_needle), ("tool", "mallet", mouse_mallet)],
    "marl": [("outfit", "leaf", sal_leaf), ("outfit", "star", sal_star), ("outfit", "shell", sal_shell), ("hat", "lily", sal_lily), ("hat", "tiara", sal_tiara), ("hat", "mushroom", sal_mushroom), ("tool", "lantern", sal_lantern), ("tool", "trident", sal_trident), ("tool", "flute", sal_flute)],
    "brindle": [("outfit", "garden", bee_garden), ("outfit", "knight", bee_knight), ("outfit", "herald", bee_herald), ("hat", "straw", bee_straw), ("hat", "helm", bee_helm), ("hat", "petals", bee_petals), ("tool", "trowel", bee_trowel), ("tool", "spear", bee_spear), ("tool", "buckler", bee_buckler)],
}

def holdout_material():
    m = bpy.data.materials.new("holdout"); m.use_nodes = True
    n = m.node_tree.nodes; n.clear()
    out, h = n.new("ShaderNodeOutputMaterial"), n.new("ShaderNodeHoldout")
    m.node_tree.links.new(h.outputs[0], out.inputs[0]); return m

def meshes():
    return {o for o in bpy.data.objects if o.type == "MESH"}

def render_species(name, preview, tools_only=False):
    species = s.BUILD[name]
    sc = a.setup_scene(); sc.render.image_settings.file_format = "PNG"
    rig = s.build(species, False)
    body = meshes(); groups = {}
    for kind, vid, fn in LAYERS[name]:
        before = meshes(); fn(rig); groups[(kind, vid)] = list(meshes() - before)
    hold = holdout_material(); original = {o: o.data.materials[0] for o in body}
    temp = os.path.join(tempfile.gettempdir(), "bellroot_species_layer.png")
    sc.render.filepath = temp
    keys = ([] if tools_only else [("body", "body")]) + [(k, v) for k, v, _ in LAYERS[name] if not tools_only or k == "tool"]
    sheets = {k: np.zeros((640, 1200, 4), np.float32) for k in keys}
    dirs = (0, 4) if preview else range(8); cols = (0,) if preview else range(15)
    for d in dirs:
        rig["root"].rotation_euler = (0, 0, d * math.pi / 4)
        for col in cols:
            s.pose(rig, col)
            for key in keys:
                for g, objs in groups.items():
                    for o in objs: o.hide_render = g != key
                for o in body: o.data.materials[0] = original[o] if key == ("body", "body") else hold
                bpy.ops.render.render(write_still=True)
                img = bpy.data.images.load(temp, check_existing=False)
                px = np.empty(80 * 80 * 4, np.float32); img.pixels.foreach_get(px); bpy.data.images.remove(img)
                px = px.reshape(80, 80, 4); solid = px[..., 3] > 0.5; px[~solid] = 0; px[solid, 3] = 1
                sheets[key][(7 - d) * 80:(8 - d) * 80, col * 80:(col + 1) * 80] = px
        print("LAYER_RENDER", name, d, flush=True)
    for (kind, vid), sheet in sheets.items():
        out = bpy.data.images.new("l", 1200, 640, alpha=True); out.pixels.foreach_set(sheet.ravel())
        stem = f"{species}_{name}_{'body' if kind == 'body' else kind + '_' + vid}"
        out.filepath_raw = os.path.join(OUT, stem + ("_preview" if preview else "") + ".png"); out.file_format = "PNG"; out.save(); bpy.data.images.remove(out)
    print("LAYER_FINISHED", name, flush=True)

if __name__ == "__main__":
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    for n in [n for n in s.BUILD if n in args] or list(s.BUILD): render_species(n, "--preview" in args, "--tools" in args)
