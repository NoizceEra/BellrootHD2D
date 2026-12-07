"""Item and skill icons, rendered in the same toon style as the heroes.
blender -b --factory-startup -P tools/render_icons.py"""
import bpy, math, os, sys, tempfile
import numpy as np
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
exec(open(os.path.join(HERE, "render_heroes.py")).read().split('if __name__ == "__main__":')[0])
ICONS = os.path.join(ROOT, "art", "icons")
os.makedirs(ICONS, exist_ok=True)
SIZE = 64

GOLD2, DARK, RED, BLUE, GREEN, LEAF = (255, 214, 90), (70, 52, 60), (226, 60, 76), (70, 130, 240), (110, 210, 120), (90, 160, 70)
SILVER, ICE, VIOLET, CREAM = (214, 228, 250), (150, 220, 255), (170, 110, 230), (250, 238, 200)

def ring(p, c, R, r, tilt=0.0):
    n = 22
    for i in range(n):
        a, b = i * math.tau / n, (i + 1) * math.tau / n
        rod(p, (math.cos(a) * R, 0, math.sin(a) * R + tilt), (math.cos(b) * R, 0, math.sin(b) * R + tilt), r, c)

def bottle(p, liquid):
    ball(p, (0, 0, -0.12), (0.34, 0.3, 0.34), liquid)
    cone(p, (0, 0, 0.26), 0.13, 0.12, 0.26, SILVER)
    cone(p, (0, 0, 0.45), 0.15, 0.15, 0.12, WOOD)
    ball(p, (-0.13, -0.29, 0.02), (0.07, 0.03, 0.11), WHITE, True)

def bell(p, c, s=1.0, z=0.0):
    cone(p, (0, 0, z - 0.04 * s), 0.36 * s, 0.2 * s, 0.46 * s, c)
    ball(p, (0, 0, z + 0.19 * s), (0.2 * s, 0.2 * s, 0.17 * s), c)
    cone(p, (0, 0, z - 0.29 * s), 0.43 * s, 0.38 * s, 0.1 * s, GOLD)
    ball(p, (0, -0.05, z - 0.4 * s), (0.1 * s, 0.1 * s, 0.1 * s), DARK)
    ring(p, GOLD, 0.1 * s, 0.035 * s, z + 0.42 * s)

def cloak(p, c, trim):
    cone(p, (0, 0, -0.06), 0.48, 0.16, 0.8, c)
    ball(p, (0, -0.02, 0.38), (0.24, 0.2, 0.14), c)
    box(p, (0, -0.32, -0.06), (0.07, 0.1, 0.7), trim, (-0.36, 0, 0))
    ball(p, (0, -0.24, 0.3), (0.09, 0.07, 0.09), GOLD)

def charm(p, c):
    ring(p, GOLD, 0.2, 0.03, 0.32)
    ball(p, (0, 0, -0.1), (0.3, 0.14, 0.34), GOLD)
    ball(p, (0, -0.12, -0.1), (0.19, 0.08, 0.22), c)
    ball(p, (-0.07, -0.21, 0.0), (0.05, 0.02, 0.07), WHITE, True)

def draw(name, p):
    if name == "coin":
        for dx, dz, dy in ((-0.16, -0.18, 0.12), (0.18, -0.06, 0.0), (-0.04, 0.16, -0.12)):
            cone(p, (dx, dy, dz), 0.27, 0.27, 0.09, GOLD, (math.pi / 2, 0, 0))
            cone(p, (dx, dy - 0.06, dz), 0.17, 0.17, 0.03, GOLD2, (math.pi / 2, 0, 0))
    elif name == "wood":
        for z, x in ((-0.2, -0.2), (-0.2, 0.22), (0.18, 0.0)):
            cone(p, (x, 0, z), 0.2, 0.2, 0.6, WOOD, (math.pi / 2 + 0.25, 0, 0))
            cone(p, (x, -0.32, z - 0.08), 0.14, 0.14, 0.04, CREAM, (math.pi / 2 + 0.25, 0, 0))
    elif name == "silver":
        for x, z, h, t in ((0, 0.05, 0.9, 0), (-0.26, -0.12, 0.55, -0.5), (0.28, -0.16, 0.5, 0.55)):
            cone(p, (x, 0, z), 0.17, 0.0, h, SILVER, (0, t, 0))
            cone(p, (x - math.sin(t) * h * 0.5, 0, z - math.cos(t) * h * 0.5 - 0.06), 0.0, 0.17, 0.16, ICE, (0, t, 0))
    elif name == "dew":
        for x, z in ((-0.2, -0.14), (0.2, -0.14), (0.0, 0.14)):
            ball(p, (x, 0, z), (0.23, 0.2, 0.23), (240, 80, 140))
            ball(p, (x - 0.07, -0.2, z + 0.08), (0.05, 0.02, 0.05), WHITE, True)
        ball(p, (0.14, 0, 0.42), (0.2, 0.06, 0.1), LEAF)
    elif name == "pith":
        ball(p, (0, 0, -0.05), (0.34, 0.28, 0.34), (240, 130, 60))
        cone(p, (0.05, 0, 0.36), 0.12, 0.0, 0.3, (255, 190, 60), (0, 0.4, 0))
        for x in (-0.14, 0.12):
            ball(p, (x, -0.27, 0.0), (0.07, 0.03, 0.09), (255, 220, 120), True)
    elif name == "bark":
        box(p, (0, 0, 0), (0.6, 0.18, 0.76), WOOD, (0, 0.18, 0))
        for x in (-0.16, 0.02, 0.18):
            box(p, (x, -0.11, 0), (0.06, 0.04, 0.6), DARK, (0, 0.18, 0))
        ball(p, (-0.16, -0.12, 0.28), (0.15, 0.06, 0.1), LEAF)
    elif name == "spark":
        pts = ((0.14, 0.46), (-0.2, 0.04), (0.08, 0.04), (-0.14, -0.46))
        for (x, z), (u, w) in zip(pts, pts[1:]):
            rod(p, (x, 0, z), (u, 0, w), 0.11, (255, 228, 70))
    elif name == "feather":
        rod(p, (-0.34, 0, -0.42), (0.34, 0, 0.42), 0.025, CREAM)
        for i in range(7):
            t = i / 6
            ball(p, (-0.18 + t * 0.52, 0, -0.18 + t * 0.58), (0.2 - t * 0.12, 0.05, 0.12 - t * 0.04), (140, 230, 190))
    elif name == "mist":
        ball(p, (0, 0, -0.12), (0.32, 0.26, 0.32), ICE)
        cone(p, (0, 0, 0.26), 0.26, 0.0, 0.46, ICE)
        ball(p, (-0.11, -0.25, -0.04), (0.07, 0.03, 0.1), WHITE, True)
    elif name == "shard":
        cone(p, (0, 0, 0.14), 0.24, 0.0, 0.66, VIOLET, (0, 0.3, 0))
        cone(p, (-0.11, 0, -0.3), 0.0, 0.24, 0.3, (100, 50, 140), (0, 0.3, 0))
        ball(p, (0.02, -0.22, 0.02), (0.07, 0.04, 0.07), (255, 90, 180), True)
    elif name == "potion_red":
        bottle(p, RED)
    elif name == "potion_blue":
        bottle(p, BLUE)
    elif name == "tonic":
        bottle(p, (250, 190, 50))
    elif name == "stew":
        ball(p, (0, 0, -0.18), (0.46, 0.4, 0.26), WOOD)
        ball(p, (0, -0.02, -0.02), (0.4, 0.34, 0.1), (230, 150, 60))
        for x, c in ((-0.18, LEAF), (0.06, RED), (0.22, CREAM)):
            ball(p, (x, -0.2, 0.04), (0.09, 0.07, 0.07), c)
        for x in (-0.12, 0.14):
            rod(p, (x, 0, 0.18), (x + 0.07, 0, 0.44), 0.03, WHITE)
    elif name.startswith("bell_"):
        tier = int(name[-1])
        bell(p, [(180, 110, 60), SILVER, GOLD2][tier], 0.9 + tier * 0.08)
        if tier == 2:
            ball(p, (0, -0.32, 0.06), (0.1, 0.06, 0.1), (110, 240, 220), True)
    elif name.startswith("cloak_"):
        tier = int(name[-1])
        cloak(p, [(120, 96, 70), (60, 120, 110), (110, 70, 170)][tier], [CREAM, SILVER, GOLD2][tier])
    elif name.startswith("charm_"):
        charm(p, [GREEN, BLUE, (240, 80, 150)][int(name[-1])])
    elif name.startswith(("head_", "gloves_", "boots_", "ring_", "amulet_")):
        kind, t = name.split("_")
        t = int(t)
        metal = [(180, 110, 60), SILVER, GOLD2][t]
        gem = [GREEN, ICE, VIOLET][t]
        hide = [(130, 90, 60), (90, 130, 190), (150, 90, 200)][t]
        if kind == "head":
            for i in range(14):
                a, b = i * math.tau / 14, (i + 1) * math.tau / 14
                rod(p, (math.cos(a) * 0.4, math.sin(a) * 0.16, math.sin(a) * 0.12 - 0.08), (math.cos(b) * 0.4, math.sin(b) * 0.16, math.sin(b) * 0.12 - 0.08), 0.055, metal)
            for x, h in ((-0.24, 0.2), (0.0, 0.34), (0.24, 0.2))[: 1 + t if t < 2 else 3]:
                cone(p, (x if t else 0.0, -0.14, -0.2 + h * 0.5), 0.08, 0.0, h, metal)
            ball(p, (0, -0.2, -0.2), (0.1, 0.07, 0.11), gem, True)
        elif kind == "gloves":
            for x, tilt in ((-0.22, -0.25), (0.22, 0.25)):
                ball(p, (x, 0, 0.06), (0.17, 0.12, 0.22), hide)
                ball(p, (x + (0.17 if x < 0 else -0.17), -0.02, 0.0), (0.07, 0.07, 0.11), hide)
                cone(p, (x, 0, -0.24), 0.2, 0.14, 0.2, metal, (0, tilt * 0.5, 0))
        elif kind == "boots":
            for x, y in ((-0.2, 0.12), (0.16, -0.1)):
                cone(p, (x, y, 0.08), 0.14, 0.17, 0.48, hide)
                ball(p, (x + 0.1, y - 0.02, -0.22), (0.24, 0.15, 0.13), hide)
                cone(p, (x, y, 0.34), 0.18, 0.18, 0.09, metal)
        elif kind == "ring":
            ring(p, metal, 0.3, 0.085, -0.1)
            ball(p, (0, -0.04, 0.24), (0.15, 0.11, 0.17), gem, True)
        else:
            rod(p, (-0.36, 0, 0.46), (0.0, 0, 0.04), 0.03, metal)
            rod(p, (0.36, 0, 0.46), (0.0, 0, 0.04), 0.03, metal)
            ball(p, (0, 0, -0.18), (0.24, 0.1, 0.27), metal)
            ball(p, (0, -0.09, -0.18), (0.15, 0.07, 0.17), gem, True)
    # ---- skills, drawn pale so the game can tint them by element ----
    elif name == "k_bolt":
        ball(p, (0.14, 0, 0.14), (0.26, 0.2, 0.26), WHITE)
        for dx in (-0.12, 0.1):
            rod(p, (-0.42 + dx, 0, -0.42 - dx), (0.02 + dx * 0.5, 0, 0.02 - dx * 0.5), 0.05, WHITE)
        rod(p, (-0.46, 0, -0.46), (0.1, 0, 0.1), 0.08, WHITE)
    elif name == "k_arrow":
        rod(p, (-0.4, 0, -0.4), (0.3, 0, 0.3), 0.05, WHITE)
        cone(p, (0.34, 0, 0.34), 0.17, 0.0, 0.3, WHITE, (0, math.pi / 4, 0))
        for d in (0.0, 0.14):
            rod(p, (-0.36 + d, 0, -0.36 + d), (-0.48 + d, 0, -0.18 + d), 0.035, WHITE)
            rod(p, (-0.36 + d, 0, -0.36 + d), (-0.18 + d, 0, -0.48 + d), 0.035, WHITE)
    elif name == "k_strike":
        box(p, (0.07, 0, 0.1), (0.13, 0.07, 0.82), WHITE, (0, math.pi / 4, 0))
        rod(p, (-0.4, 0, -0.12), (-0.04, 0, -0.46), 0.05, WHITE)
        rod(p, (-0.22, 0, -0.28), (-0.42, 0, -0.46), 0.07, WHITE)
    elif name == "k_charge":
        for x in (-0.24, 0.1):
            rod(p, (x - 0.1, 0, 0.36), (x + 0.28, 0, 0), 0.09, WHITE)
            rod(p, (x + 0.28, 0, 0), (x - 0.1, 0, -0.36), 0.09, WHITE)
    elif name == "k_nova":
        ring(p, WHITE, 0.4, 0.06)
        ball(p, (0, 0, 0), (0.15, 0.1, 0.15), WHITE)
        for i in range(8):
            a = i * math.tau / 8
            rod(p, (math.cos(a) * 0.22, 0, math.sin(a) * 0.22), (math.cos(a) * 0.32, 0, math.sin(a) * 0.32), 0.03, WHITE)
    elif name == "k_blast":
        ball(p, (-0.1, 0, -0.14), (0.28, 0.24, 0.28), WHITE)
        for d in (-0.16, 0.06, 0.28):
            rod(p, (d, 0, 0.02 + abs(d) * 0.2), (d + 0.24, 0, 0.42), 0.05, WHITE)
    elif name == "k_chain":
        for a, b in (((-0.38, 0.34), (-0.02, 0.1)), ((-0.02, 0.1), (-0.14, -0.1)), ((-0.14, -0.1), (0.38, -0.36))):
            rod(p, (a[0], 0, a[1]), (b[0], 0, b[1]), 0.07, WHITE)
        for x, z in ((-0.38, 0.34), (0.38, -0.36)):
            ball(p, (x, 0, z), (0.12, 0.1, 0.12), WHITE)
    elif name == "k_heal":
        box(p, (0, 0, 0), (0.26, 0.12, 0.84), WHITE)
        box(p, (0, 0, 0), (0.84, 0.12, 0.26), WHITE)
    elif name == "k_party_heal":
        for x, z, s in ((-0.16, 0.02, 1.0), (0.26, 0.24, 0.55), (0.24, -0.26, 0.55)):
            box(p, (x, 0, z), (0.16 * s, 0.1, 0.56 * s), WHITE)
            box(p, (x, 0, z), (0.56 * s, 0.1, 0.16 * s), WHITE)
    elif name in ("k_shield", "k_party_shield"):
        box(p, (0, 0, 0.14), (0.66, 0.14, 0.42), WHITE)
        cone(p, (0, 0, -0.24), 0.0, 0.34, 0.36, WHITE)
        ball(p, (0, -0.1, 0.06), (0.14, 0.06, 0.18), GOLD2)
        if name == "k_party_shield":
            ring(p, WHITE, 0.47, 0.03)
    elif name == "k_dash":
        for z, w in ((0.24, 0.5), (0.0, 0.7), (-0.24, 0.42)):
            rod(p, (0.3 - w, 0, z), (0.18, 0, z), 0.05, WHITE)
        cone(p, (0.28, 0, 0), 0.22, 0.0, 0.3, WHITE, (0, math.pi / 2, 0))
    elif name == "k_resonance":
        bell(p, WHITE, 0.8, -0.04)
        for x in (-0.44, 0.44):
            rod(p, (x, 0, -0.2), (x * 1.1, 0, 0.18), 0.03, WHITE)
    elif name == "k_pull":
        pts = [(0.3, -0.4), (0.3, 0.14), (0.12, 0.36), (-0.14, 0.36), (-0.3, 0.14), (-0.28, -0.04)]
        for a, b in zip(pts, pts[1:]):
            rod(p, (a[0], 0, a[1]), (b[0], 0, b[1]), 0.07, WHITE)
        cone(p, (-0.27, 0, -0.14), 0.15, 0.0, 0.24, WHITE, (math.pi, 0, 0))
    elif name == "k_leap":
        pts = [(-0.4, -0.3), (-0.24, 0.16), (0.04, 0.34), (0.26, 0.16), (0.3, -0.08)]
        for a, b in zip(pts, pts[1:]):
            rod(p, (a[0], 0, a[1]), (b[0], 0, b[1]), 0.06, WHITE)
        cone(p, (0.3, 0, -0.2), 0.17, 0.0, 0.26, WHITE, (math.pi, 0, 0))
        rod(p, (0.04, 0, -0.43), (0.5, 0, -0.43), 0.045, WHITE)
    elif name == "lantern_amber":
        for x,z,s in [(-.02,.015,1.0),(.20,-.23,.57)]:
            g=ball(p,(x,0,z),(.24*s,.17*s,.35*s),(228,140,44))
            g.rotation_euler.y=.38
            ball(p,(x-.046,-.12*s,z+.04),(.137*s,.075*s,.27*s),(255,205,86))
            ball(p,(x-.104,-.171*s,z+.12),(.052*s,.023*s,.12*s),(255,242,171),True)
        rod(p,(-.15,.02,-.23),(.18,.02,.25),.022,(142,88,48))
    elif name == "rime_quill":
        g=ball(p,(.025,0,.02),(.145,.058,.42),(150,224,241))
        g.rotation_euler.y=.58
        rod(p,(-.25,-.052,-.39),(.23,-.052,.345),.028,(63,126,171))
        for j in range(5):
            x,z=-.18+j*.077,-.25+j*.112
            rod(p,(x,-.060,z),(x-.085,-.059,z+.095),.015,CREAM)
            rod(p,(x,-.060,z),(x+.11,-.059,z+.016),.014,SILVER)
    elif name == "kite_membrane":
        rim=[(-.39,0,.13),(-.08,-.015,.35),(.33,0,.24),(.20,0,-.11),(.08,0,-.42),(-.08,0,-.17)]
        mid=(.02,-.088,.05)
        m=bpy.data.meshes.new("kitefin_veil")
        m.from_pydata(rim+[mid],[],[(6,i,(i+1)%len(rim)) for i in range(len(rim))])
        o=bpy.data.objects.new("kitefin_veil",m)
        bpy.context.collection.objects.link(o)
        o.parent=p
        for c in [(91,96,173),(149,156,217),(113,120,196)]:
            m.materials.append(toon(c,True))
        for poly in m.polygons:
            poly.material_index=poly.index % 3
        for q,w in zip(rim,rim[1:]+rim[:1]):
            rod(p,q,w,.019,(179,195,234))
        rod(p,(-.28,-.035,.16),(.08,-.1,.05),.018,CREAM)
        rod(p,(.08,-.1,.05),(.082,-.03,-.392),.014,CREAM)
        ball(p,(.11,-.095,.06),(.06,.025,.055),GOLD2)
    elif name == "lantern_broth":
        bottle(p,(249,163,64))
        for x in (-.17,.17):
            l=ball(p,(x,-.275,-.12),(.072,.03,.113),LEAF)
            l.rotation_euler.y=x*3.7
        ball(p,(0,-.31,-.13),(.06,.025,.065),CREAM,True)
    elif name == "rimeglass_loop":
        ring(p,(81,147,184),.26,.074,-.13)
        ring(p,SILVER,.244,.036,-.11)
        cone(p,(0,-.037,.236),.22,.092,.23,ICE,(0,.45,0))
        ball(p,(-.092,-.162,.27),(.063,.026,.095),CREAM,True)
    elif name == "gale_thread":
        charm(p,(131,153,235))
        rod(p,(-.22,-.20,.132),(.20,-.21,-.12),.031,CREAM)
        rod(p,(-.24,-.21,.022),(.128,-.21,-.21),.023,GOLD2)
    elif name == "kiln_pepper":
        for dx,dz,ang in ((-.105,-.05,.48),(.17,.04,-.52)):
            g=ball(p,(dx,0,dz),(.135,.082,.29),(225,83,38))
            g.rotation_euler.y=ang
            cone(p,(dx-.14*ang,0,dz+.26),.065,.035,.15,(129,156,71),(0,-ang,0))
            g=ball(p,(dx-.035,-.081,dz+.075),(.033,.026,.13),(255,180,74))
            g.rotation_euler.y=ang
    elif name == "star_silk":
        spool=cone(p,(0,0,0),.26,.23,.55,(164,112,78),(0,.36,0))
        for j in range(7):
            z=-.18+j*.062
            cone(p,(z*.34,0,z),.282,.282,.058,(177+j*7,181+j*5,226),(0,.36,0))
        for z in (-.27,.28):
            cone(p,(z*.34,0,z),.322,.32,.074,(130,84,104),(0,.36,0))
        rod(p,(.17,-.23,-.05),(.42,-.11,-.22),.021,CREAM)
        ball(p,(.42,-.11,-.22),(.062,.045,.053),GOLD2,True)
    elif name == "hush_pollen":
        for x,z,rad in [(-.18,-.12,.18),(.10,.14,.19),(.21,-.14,.13),(-.17,.21,.073),(.27,.27,.055)]:
            ball(p,(x,0,z),(rad,.12,rad),(172,127,209))
            ball(p,(x-.035,-.11,z+.028),(rad*.44,.04,rad*.44),(246,205,240),True)
    elif name == "kilnwake":
        bottle(p,(212,92,45))
        cone(p,(0,-.31,-.105),.094,.014,.294,(255,209,97),(0,-.19,0))
        ball(p,(.14,-.29,-.21),(.059,.035,.084),CREAM,True)
    elif name == "starweft_treads":
        for x,z in ((-.18,-.054),(.18,.051)):
            box(p,(x,.05,z+.15),(.20,.194,.33),(108,115,184),(0,0,.10))
            ball(p,(x,-.084,z-.075),(.126,.208,.12),(91,87,143))
            box(p,(x,-.092,z-.146),(.227,.30,.047),(48,52,91))
            rod(p,(x-.08,-.059,z+.21),(x+.09,-.067,z+.21),.034,(195,193,248))
            ball(p,(x+.04,-.199,z-.066),(.041,.028,.043),GOLD2,True)
    elif name == "hushbloom_mantle":
        cloak(p,(125,79,154),(220,159,200))
        for side in (-1,1):
            for j in range(3):
                g=ball(p,(side*(.17+j*.058),-.215,-.13+j*.15),(.072,.055,.109),(204,149,188))
                g.rotation_euler.y=side*.66
    elif name == "pealpetal":
        for i in range(5):
            ang=i*math.tau/5
            g=ball(p,(math.cos(ang)*.20,0,math.sin(ang)*.20),(.105,.073,.177),(230,129,167))
            g.rotation_euler.y=math.pi/2-ang
        ball(p,(0,-.046,0),(.111,.064,.109),(255,215,112),True)
    elif name == "wickthread":
        for i in range(3):
            ring(p,(116+24*i,195+12*i,173),.23,.045,-.13+.10*i)
        for a,b in [((-.10,-.04,-.21),(.31,-.073,.268)),((.13,0,-.25),(-.30,-.04,.229))]:
            rod(p,a,b,.032,CREAM)
        ball(p,(.30,-.081,.28),(.061,.05,.08),ICE)
    elif name == "echo_knot":
        for i in range(4):
            ring(p,[(110,78,75),(173,130,102),(208,172,132),(209,186,235)][i],.32-.064*i,.035,0.007*i)
        ball(p,(.025,-.02,.033),(.038,.06,.043),CREAM,True)
        cone(p,(-.274,0,.20),.06,.015,.20,LEAF,(0,-.55,0))
    elif name == "budbell_tea":
        bottle(p,(208,116,152))
        for i in range(3):
            g=ball(p,(-.095+.097*i,-.282,-.15+.042*(i%2)),(.065,.024,.084),(255,212,188))
            g.rotation_euler.y=(i-1)*.59
    elif name == "rainwick_wrap":
        cloak(p,(71,159,146),(183,224,187))
        for s in (-1,1):
            for y in (-.21,-.36):
                ball(p,(s*(.12-y*.45),-.28,y),(.062,.031,.045),ICE)
    elif name == "whisper_bell":
        bell(p,(126,112,179),.82)
        for s in (-1,1):
            rod(p,(s*.20,-.092,-.22),(s*.084,-.112,.19),.02,SILVER)
        ball(p,(0,-.283,-.06),(.078,.022,.098),(226,217,248),True)


NAMES = ["coin", "wood", "silver", "dew", "pith", "bark", "spark", "feather", "mist", "shard", "potion_red", "potion_blue", "tonic", "stew",
    "bell_0", "bell_1", "bell_2", "cloak_0", "cloak_1", "cloak_2", "charm_0", "charm_1", "charm_2"] + ["k_" + k for k in
    ("bolt", "arrow", "strike", "charge", "nova", "blast", "chain", "heal", "party_heal", "shield", "party_shield", "dash", "resonance", "pull", "leap")]

NAMES += ["lantern_amber", "rime_quill", "kite_membrane", "lantern_broth", "rimeglass_loop", "gale_thread"]
NAMES += ["kiln_pepper","star_silk","hush_pollen","kilnwake","starweft_treads","hushbloom_mantle"]
NAMES += ["pealpetal","wickthread","echo_knot","budbell_tea","rainwick_wrap","whisper_bell"]
NAMES += ["%s_%d" % (k, t) for k in ("head", "gloves", "boots", "ring", "amulet") for t in range(3)]
if "--" in sys.argv:      # render only the names starting with these
    NAMES = [n for n in NAMES if n.startswith(tuple(sys.argv[sys.argv.index("--") + 1:]))]

tmp = os.path.join(tempfile.gettempdir(), f"bellroot_icon_{os.getpid()}.png")
for name in NAMES:
    sc = setup_scene()
    sc.render.resolution_x = sc.render.resolution_y = SIZE
    sc.camera.data.ortho_scale = 1.16
    sc.camera.location = (0, -8, 0)
    sc.camera.rotation_euler = (math.pi / 2, 0, 0)
    root = pivot(None, (0, 0, 0))
    draw(name, root)
    if not name.startswith("k_"):
        root.rotation_euler = (0, 0, 0.3)
    sc.render.filepath = tmp
    bpy.ops.render.render(write_still=True)
    img = bpy.data.images.load(tmp, check_existing=False)
    px = np.empty(SIZE * SIZE * 4, dtype=np.float32)
    img.pixels.foreach_get(px)
    out = bpy.data.images.new("o", SIZE, SIZE, alpha=True)
    out.pixels.foreach_set(outline(px.reshape(SIZE, SIZE, 4)).ravel())
    out.filepath_raw = os.path.join(ICONS, name + ".png")
    out.file_format = "PNG"
    out.save()
    print("ICON", name, flush=True)
