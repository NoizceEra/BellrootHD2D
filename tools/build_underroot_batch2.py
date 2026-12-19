"""Underroot batch 2 kit (lean): 12 NEW cozy root-and-brass props
complementing underroot_story/underroot_brass without duplicating
those kinds (archive shelf, chalk switch/panel, Chorling perch,
cream-gold planter, hushbell post, lantern vault cluster/row,
lumenwater basin, warm lamp set/table, root lift, salamander
workbench/machine bench, silt accord table, core cradle, pipe
valve wheel, promise plinth).
Themes: Chapter IV Underroot (warm lamps nobody lit, Rootside
Refuge, Hushbell, Lumenwater, Silt Accord, Brass Archive,
Lantern Vault), whisper chain (frog pond, turtle rest, owl
letter stand, rat post nook, salamander warm pipe, fox trail
marker), three cabals as hints only (moss bells Quiet Chorus,
chalk hands Hollow Hand, ring-of-ears Court of Listeners),
Chorlings on an open root arch (never caged), chapter-light
cairn, glowcap tea cart. NEVER visual-answer mysteries: Bell
maker/crack, energy source, XII, Listener, wall builder,
Chorling origins. No species-coded villains, cozy never grim.
Lean: avg <=750 tris. Procedural low-poly GLBs, primitives only.
Run: blender --background --factory-startup --python tools/build_underroot_batch2.py -- [--sheet /abs/sheet.png]
Writes art/models/underroot_batch2/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh +
ONE vertex-colour material.
"""
import bpy, bmesh, math, json, sys, random
from pathlib import Path
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[1]
args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
sheet_path = None
if "--sheet" in args:
    i = args.index("--sheet"); sheet_path = Path(args[i + 1])
TRI_BUDGET = 1500
random.seed(121908)
PAL = dict(wood='8a6a48', wood2='a8845c', darkwood='5f4630', bark='6e5138',
           root='7a5a3e', root2='96714c', earth='5e4a36', earth2='75604a',
           pale='e8d3a8', cream='fff3d0', amber='ffb84e', amber2='ffe6a8',
           brass='b08a4c', brass2='d9b06a', copper='b87347', copper2='d99a6a',
           pine='3e6e5e', pine2='5e8a72', moss='4a7a52', moss2='6a9a62',
           gold='d9b84e', gold2='e8d078', lumen='6ae0c9', lumen2='a8f0dc',
           teal='2e7a7a', teal2='3e9a94', stone='9a948a', stone2='7d7a72',
           stone3='b8b2a4', rope='c8a878', rose='d98a7a', rose2='eab09a',
           cushion='b85e6a', dark='3a322a', russet='c96a3a', ceramic='7ab0c9',
           plum='7a4a7e', heather2='c09ad0', orange='e08a3e', frog='5e9a52',
           frog2='a8c98a', shell='6a7a4e', shell2='8a9a5e', chalk='f4efe2',
           glowcap='e8a87a', glowcap2='f4c9a0')

def lin(h):
    c = PAL.get(h, h)
    return tuple(((int(c[i:i+2], 16)/255) ** 2.2) for i in (0, 2, 4)) + (1.0,)

def paint(o, c):
    me = o.data
    attr = me.color_attributes.get('Col') or me.color_attributes.new(name='Col', type='FLOAT_COLOR', domain='CORNER')
    col = lin(c)
    for d in attr.data: d.color = col
    return o

def B(p, s, c, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=1, location=p, rotation=rot)
    o = bpy.context.object; o.scale = s
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return paint(o, c)

def C(p, r1, r2, h, c, n=6, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cone_add(vertices=n, radius1=r1, radius2=r2, depth=h, location=p, rotation=rot)
    return paint(bpy.context.object, c)

def S(p, s, c, detail=0):
    # Lean sphere: 6x3 UV sphere (24 tris) instead of ico (80).
    bpy.ops.mesh.primitive_uv_sphere_add(segments=6+3*detail, ring_count=3+detail, radius=1, location=p)
    o = bpy.context.object; o.scale = s
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return paint(o, c)

def L(a, b, r1, r2, c, n=6):
    a, b = Vector(a), Vector(b); d = b - a
    o = C((a+b)/2, r1, r2, d.length, c, n)
    o.rotation_euler = d.to_track_quat('Z', 'Y').to_euler()
    return o

def ring(p, r, t, c, rot=(0, 0, 0), maj=6, mnr=3):
    bpy.ops.mesh.primitive_torus_add(location=p, rotation=rot, major_radius=r, minor_radius=t,
                                     major_segments=maj, minor_segments=mnr)
    return paint(bpy.context.object, c)

# ---------------- shared helpers (lean) ----------------
def ground(w=2.6, d=1.9):
    for z, r, cc, h in ((.05, w/2, 'earth', .1), (.115, w/2-.3, 'earth2', .05)):
        o = C((0, 0, z), r, r-.1, h, cc, 6)
        o.scale = (1, d/w, 1)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    # root fingers curling over the earth edge
    for sx in (-1, 1):
        L((sx*w*.42, .55, .1), (sx*w*.3, .18, .16), .05, .03, 'root', 5)

def lantern(x, y, z, s=1.0):
    """Lean lit lantern; z is glass centre. Every chapter ends on a light."""
    C((x, y, z+.27*s), .19*s, .08*s, .15*s, 'brass', 6)
    S((x, y, z), (.15*s, .13*s, .18*s), 'amber', 0)
    B((x, y-.03*s, z), (.13*s, .11*s, .18*s), 'amber2', (0, 0, .5))
    C((x, y, z-.23*s), .13*s, .1*s, .09*s, 'brass', 6)
    for sx in (-1, 1):
        B((x+sx*.14*s, y, z), (.03*s, .03*s, .42*s), 'brass2')

def lantern_on_root(x, y, s=.9):
    C((x, y, .13), .22, .17, .1, 'root', 6)
    lantern(x, y, .46*s+.06, s)

def glowcap(x, y, s=1.0):
    L((x, y, .08), (x+.02*s, y, .3*s), .045*s, .035*s, 'cream', 5)
    C((x+.02*s, y, .4*s), .17*s, .05*s, .16*s, 'glowcap', 6)
    S((x+.02*s, y-.06*s, .34*s), (.09*s, .06*s, .06*s), 'glowcap2', 0)

def moss_cap(x, y, z, r=.3):
    o = C((x, y, z), r, r*.5, r*.6, 'moss', 6)
    o.scale = (1, .8, 1)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

def bell(x, y, z, s=1.0, c='brass2'):
    C((x, y, z), .13*s, .07*s, .2*s, c, 6)
    ring((x, y, z-.11*s), .12*s, .025*s, 'brass', maj=7, mnr=3)
    B((x, y, z-.15*s), (.07*s, .07*s, .07*s), 'dark', (0, 0, .5))

def bunting(a, b, n=5):
    a, b = Vector(a), Vector(b)
    prev = None
    cols = ('rose', 'gold2', 'teal2', 'cream', 'heather2')
    for i in range(n+1):
        t = i/n
        p = a.lerp(b, t); p.z -= math.sin(t*math.pi)*.2
        if prev is not None:
            L(prev, p, .013, .013, 'rope', 4)
            mid = (Vector(prev)+p)/2
            C((mid.x, mid.y, mid.z-.1), .08, .012, .18, cols[i % len(cols)], 4,
              rot=(0, 0, math.pi/4))
        prev = tuple(p)

def chalk_hand(x, y, z, s=1.0, tilt=0.0):
    """Flat chalk-white hand print: palm + three fingers (hint only)."""
    B((x, y, z), (.15*s, .035, .17*s), 'chalk', (0, 0, tilt))
    for f in range(3):
        B((x-.055*s+f*.055*s, y, z+.15*s), (.035*s, .03, .13*s), 'chalk',
          (0, 0, tilt-.14+f*.14))

# ---------------- Underroot batch 2 kit (lean, compact) ----------------
def frog_lumen_pond_stones():
    ground(2.4, 1.8)
    # frog (chain of whispers) on stones by a small Lumenwater pool
    C((.25, .25, .16), .62, .55, .12, 'stone2', 7)
    o = C((.25, .22, .23), .52, .48, .05, 'lumen', 7)
    o.scale = (1, .78, 1); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    for dx, dz in ((-.25, .3), (.15, .34), (.55, .3)):
        S((dx, -.08, dz-.06), (.07, .05, .045), 'lumen2', 0)  # glow ripples
    for dx in (-.45, .85):
        S((dx, .3, .3), (.22, .18, .2), 'stone', 0)
        moss_cap(dx, .3, .5, .16)
    x = -.55  # round frog sitting up on a flat stone
    C((x, -.05, .18), .3, .26, .14, 'stone3', 7)
    S((x, -.02, .44), (.24, .2, .22), 'frog', 1)
    S((x, -.18, .4), (.15, .08, .16), 'frog2', 0)
    for sx in (-1, 1):
        S((x+sx*.11, -.1, .64), (.075, .06, .075), 'frog', 0)  # eye bumps
        S((x+sx*.11, -.16, .66), (.04, .03, .04), 'amber2', 0)
        B((x+sx*.11, -.19, .66), (.03, .025, .03), 'dark')
        L((x+sx*.18, -.08, .36), (x+sx*.3, -.22, .18), .045, .035, 'frog', 5)
    lantern_on_root(.95, -.52, .85); glowcap(-1.0, .55, .9)

def turtle_silt_rest_stones():
    ground(2.4, 1.8)
    # turtle (chain of whispers) resting on warm silt stones, blank
    # tide-letter tube beside it (nothing written)
    for dx, r in ((-.6, .34), (0, .42), (.62, .34)):
        S((dx, .35, .26), (r, r*.75, .24), 'stone', 0)
        moss_cap(dx, .38, .46, r*.55)
    x, z = -.05, .62  # turtle shell + head + flippers
    S((x, .22, z), (.42, .32, .26), 'shell', 1)
    S((x, .18, z+.14), (.3, .23, .16), 'shell2', 0)
    for dx, dy in ((-.16, .1), (.14, .12), (0, .3)):
        B((x+dx, dy, z+.26), (.13, .1, .05), 'shell', (0, 0, .4))
    S((x+.52, .12, z-.02), (.13, .11, .11), 'frog2', 0)
    for sx in (-1, 1):
        B((x+.58, .12+sx*.07, z+.05), (.04, .035, .04), 'dark')
        L((x-.3, .22+sx*.26, z-.14), (x-.48, .22+sx*.38, .34), .06, .045, 'frog2', 5)
        L((x+.3, .22+sx*.26, z-.14), (x+.46, .22+sx*.38, .34), .06, .045, 'frog2', 5)
    L((-.45, -.45, .16), (.1, -.45, .16), .07, .07, 'ceramic', 6)  # blank tube
    C((.14, -.45, .16), .075, .075, .05, 'brass', 6, rot=(0, math.pi/2, 0))
    lantern_on_root(.95, -.52, .85); glowcap(-1.0, .58, .85)

def owl_root_letter_stand():
    ground(2.4, 1.8)
    # owl (chain of whispers) on a root branch over a letter stand
    B((-.2, .3, .58), (1.05, .5, .09), 'wood2')  # stand top
    for sx in (-1, 1):
        B((-.2+sx*.44, .3, .28), (.09, .44, .52), 'darkwood')
    B((-.32, .14, .68), (.44, .3, .03), 'cream', (math.radians(-10), 0, .08))  # blank letter
    C((-.32, .02, .7), .05, .05, .025, 'cushion', 6, rot=(math.pi/2, 0, 0))  # plain seal
    L((-.02, .1, .7), (.24, -.06, .8), .018, .012, 'heather2', 5)  # quill
    L((.68, .36, .05), (.62, .36, 1.25), .07, .055, 'root', 6)  # root post
    L((.62, .36, 1.2), (.18, .28, 1.42), .045, .032, 'root2', 6)  # branch
    moss_cap(.62, .36, 1.32, .16)
    x, z = .42, 1.62  # round owl
    S((x, .26, z), (.2, .17, .25), 'plum', 1)
    S((x, .12, z-.05), (.14, .07, .17), 'cream', 0)
    for sx in (-1, 1):
        C((x+sx*.12, .26, z+.27), .048, .01, .13, 'plum', 5)
        S((x+sx*.075, .1, z+.1), (.052, .03, .052), 'amber2', 0)
        S((x+sx*.075, .08, z+.1), (.026, .02, .026), 'dark', 0)
    C((x, .09, z+.02), .033, .008, .065, 'orange', 5, rot=(math.pi/2, 0, 0))
    lantern_on_root(-.95, -.52, .85); glowcap(1.0, .6, .8)

def rat_post_root_nook():
    ground(2.4, 1.8)
    # rat (chain of whispers) at a root post nook with mail sacks
    S((.38, .42, .55), (.68, .44, .52), 'root', 1)  # root mound
    S((.38, .08, .4), (.3, .15, .3), 'dark', 0)  # nook mouth
    ring((.38, -.02, .42), .33, .055, 'root2', rot=(math.pi/2, 0, 0), maj=7, mnr=3)
    moss_cap(.38, .42, 1.04, .36)
    x = -.55  # round rat, sitting up
    S((x, -.1, .36), (.24, .2, .3), 'stone3', 1)
    S((x, -.24, .32), (.15, .08, .2), 'cream', 0)
    S((x, -.12, .74), (.18, .16, .17), 'stone3', 1)
    C((x, -.34, .68), .08, .012, .2, 'rose2', 6, rot=(math.pi/2, 0, 0))
    B((x, -.44, .7), (.05, .045, .05), 'rose')
    for sx in (-1, 1):
        S((x+sx*.15, -.1, .9), (.09, .05, .09), 'stone2', 0)  # round ears
        S((x+sx*.15, -.14, .9), (.05, .03, .05), 'rose2', 0)
        B((x+sx*.07, -.28, .78), (.05, .035, .05), 'dark')
        L((x+sx*.12, -.24, .28), (x+sx*.14, -.36, .1), .04, .035, 'stone3', 5)
    L((x-.18, .04, .14), (x-.46, -.32, .1), .03, .014, 'rose2', 5)  # tail curl
    for dx, c in ((-.05, 'rope'), (.28, 'cushion')):  # mail sacks
        S((dx, -.48, .2), (.16, .13, .18), c, 0)
        C((dx, -.48, .4), .07, .045, .08, 'darkwood', 5)
    lantern_on_root(.98, -.5, .85); glowcap(-1.02, .55, .85)

def salamander_warm_pipe_perch():
    ground(2.4, 1.8)
    # salamander (chain of whispers) basking on a warm brass pipe;
    # what the pipe carries is never shown
    for sx in (-1, 1):
        B((sx*.72, .3, .3), (.16, .5, .56), 'stone2')  # pipe supports
        moss_cap(sx*.72, .3, .62, .15)
    L((-.85, .3, .68), (.85, .3, .68), .17, .17, 'copper', 7)  # warm pipe
    for dx in (-.5, 0, .5):
        ring((dx, .3, .68), .18, .035, 'brass', rot=(0, math.pi/2, 0), maj=7, mnr=3)
    for dx in (-.32, .3):
        S((dx, .12, .6), (.08, .05, .06), 'amber', 0)  # warm glow spots
    # salamander draped along the pipe: body, head, tail, legs, spots
    L((-.42, .24, .9), (.28, .22, .94), .11, .09, 'teal2', 6)
    S((.46, .2, .96), (.16, .13, .12), 'teal2', 0)
    for sx in (-1, 1):
        B((.54, .2+sx*.07, 1.04), (.045, .04, .045), 'dark')
    L((-.42, .24, .9), (-.74, .42, .78), .08, .02, 'teal', 6)  # tail
    for dx in (-.26, -.03, .18):
        S((dx, .14, 1.0), (.06, .04, .045), 'gold2', 0)  # sunny spots
    for dx, dy in ((-.28, .02), (.2, .02), (-.28, .44), (.2, .44)):
        L((dx, .24, .88), (dx, dy, .72), .035, .03, 'teal', 5)
    lantern_on_root(.95, -.52, .8); glowcap(-1.0, .58, .85)

def fox_root_trail_marker():
    ground(2.3, 1.8)
    # fox (chain of whispers) beside a ribbon trail marker post
    L((.62, .34, .05), (.62, .34, 1.42), .05, .042, 'darkwood', 6)
    C((.62, .34, .12), .24, .18, .18, 'stone2', 6)
    L((.3, .34, 1.3), (.94, .34, 1.3), .032, .032, 'wood2', 6)
    moss_cap(.62, .34, 1.5, .2)
    for dx, c in ((.42, 'rose'), (.62, 'gold2'), (.82, 'teal2')):  # trail ribbons
        B((dx, .26, 1.08), (.09, .03, .42), c, (0, 0, .1))
    bell(.62, .24, .82, .8, 'brass2')
    x = -.42  # sitting fox: body, chest, head, ears, tail wrap
    S((x, .05, .38), (.26, .22, .34), 'russet', 1)
    S((x, -.14, .36), (.16, .09, .24), 'cream', 0)
    S((x, .02, .82), (.19, .17, .18), 'russet', 1)
    C((x, -.24, .76), .085, .015, .22, 'cream', 6, rot=(math.pi/2, 0, 0))
    B((x, -.36, .78), (.05, .045, .05), 'dark')
    for sx in (-1, 1):
        C((x+sx*.13, .04, 1.04), .07, .012, .2, 'russet', 5, rot=(0, sx*.18, 0))
        B((x+sx*.08, -.14, .88), (.045, .035, .045), 'dark')
        L((x+sx*.14, -.12, .3), (x+sx*.15, -.28, .1), .045, .04, 'russet', 5)
    L((x-.2, .18, .16), (x-.44, -.3, .14), .09, .07, 'russet', 6)  # tail
    S((x-.46, -.34, .15), (.1, .08, .09), 'cream', 0)  # cream tip
    lantern_on_root(-.98, -.52, .8); glowcap(1.0, .58, .8)

def moss_bell_root_chime():
    ground(2.4, 1.8)
    # root A-frame hung with moss bells (Quiet Chorus hint only)
    for sx in (-1, 1):
        L((sx*.78, .3, .06), (sx*.3, .3, 1.72), .055, .042, 'root', 6)
        L((sx*.78, .3, .06), (sx*.62, -.28, .06), .042, .035, 'root2', 5)
    L((-.42, .3, 1.66), (.42, .3, 1.66), .04, .04, 'root', 6)
    moss_cap(0, .3, 1.78, .34)
    for x, z, s in ((-.34, 1.18, 1.15), (0, 1.02, 1.35), (.34, 1.18, 1.15)):
        L((x, .28, 1.64), (x, .24, z+.3*s), .012, .012, 'rope', 4)
        C((x, .22, z+.3*s), .12*s, .06*s, .1*s, 'moss', 6)  # moss cap
        bell(x, .2, z, s, 'brass2')
    for x in (-.62, .62):
        C((x, -.05, .2), .16, .12, .3, 'moss', 6)  # mossy foot stones
        moss_cap(x, -.05, .38, .14)
    lantern_on_root(.95, -.52, .85); glowcap(-1.0, .58, .85)

def chalk_hand_root_gate():
    ground(2.5, 1.8)
    # root gate with chalk-white hand prints (Hollow Hand hint only);
    # walk-under open, no door
    for sx in (-1, 1):
        L((sx*.72, .3, .05), (sx*.66, .3, 1.5), .09, .07, 'root', 6)
        moss_cap(sx*.66, .3, 1.56, .18)
        chalk_hand(sx*.7, .19, .95, 1.0, sx*.12)
        chalk_hand(sx*.72, .2, .52, .8, -sx*.1)
    L((-.72, .3, 1.48), (.72, .3, 1.48), .065, .065, 'root2', 6)  # lintel root
    moss_cap(0, .3, 1.6, .3)
    chalk_hand(0, .21, 1.48, .9, 0)
    bell(0, .22, 1.16, .85, 'brass2')
    for x in (-.38, .38):  # chalk buckets at the feet
        C((x, -.28, .17), .13, .1, .26, 'ceramic', 6)
        S((x, -.28, .32), (.1, .08, .05), 'chalk', 0)
    lantern_on_root(.98, -.52, .8); glowcap(-1.02, .58, .8)

def ear_ring_listening_bench():
    ground(2.5, 1.8)
    # bench under a ring of small ears (Court of Listeners hint only)
    for sx in (-1, 1):
        L((sx*.72, .42, .05), (sx*.72, .42, 1.58), .055, .045, 'root', 6)
        B((sx*.62, .05, .24), (.1, .62, .44), 'stone2')  # bench legs
        moss_cap(sx*.72, .42, 1.64, .18)
    L((-.72, .42, 1.52), (.72, .42, 1.52), .04, .04, 'root2', 6)
    ring((0, .34, 1.18), .36, .04, 'brass', rot=(math.pi/2, 0, 0), maj=9, mnr=3)
    for i in range(8):
        a = i * math.pi / 4
        x, z = .36*math.cos(a), 1.18 + .36*math.sin(a)
        S((x, .28, z), (.075, .035, .105), 'rose2', 0)
        S((x, .25, z), (.04, .02, .06), 'rose', 0)
    B((0, .05, .52), (1.5, .66, .09), 'wood2')  # bench seat
    B((0, .02, .6), (1.34, .56, .06), 'cushion')
    B((0, .36, .86), (1.5, .08, .42), 'wood')  # backrest
    B((0, .36, 1.1), (1.56, .14, .07), 'moss2')
    bell(0, .3, 1.18, .85, 'brass2')
    lantern_on_root(.98, -.52, .8); glowcap(-1.02, .58, .8)

def chorling_root_arch_perch():
    ground(2.4, 1.8)
    # open root arch, two song-lights resting on top, never caged
    for sx in (-1, 1):
        L((sx*.7, .3, .05), (sx*.62, .3, 1.3), .1, .075, 'root', 6)
        L((sx*.7, .3, .05), (sx*.9, -.2, .05), .06, .04, 'root2', 5)
        moss_cap(sx*.62, .3, 1.38, .2)
    L((-.66, .3, 1.34), (.66, .3, 1.34), .07, .07, 'root2', 6)  # arch lintel
    moss_cap(0, .3, 1.46, .32)
    L((-.55, .18, 1.52), (.55, .18, 1.52), .028, .028, 'wood2', 5)  # open perch bar
    for x, c in ((-.28, 'amber'), (.28, 'lumen')):  # Chorling song-lights
        S((x, .14, 1.7), (.14, .12, .16), c, 0)
        S((x, .06, 1.73), (.08, .06, .1), 'amber2', 0)
        for sx in (-1, 1):
            C((x+sx*.1, .16, 1.9), .04, .008, .13, c, 5)
            B((x+sx*.05, .02, 1.74), (.04, .03, .04), 'dark')
    bunting((-.66, .14, 1.18), (.66, .14, 1.18), 4)
    lantern_on_root(.95, -.52, .85); glowcap(-1.0, .58, .85)

def chapter_light_root_cairn():
    ground(2.3, 1.8)
    # stacked root-and-stone cairn carrying one big chapter light
    for i, (w, z) in enumerate(((1.15, .22), (.9, .6), (.66, .95), (.45, 1.26))):
        B((0, .3, z), (w, .62, .34), ('stone2', 'root', 'stone', 'root2')[i],
          (0, 0, .06 if i % 2 else -.05))
        B((0, .26, z+.19), (w+.05, .64, .05), 'moss2')
    lantern(0, .08, 1.78, 1.45)
    S((0, -.1, 1.78), (.19, .1, .24), 'amber', 1)
    S((0, -.17, 1.8), (.1, .05, .14), 'amber2', 0)
    for x in (-.68, .68):  # small candles on root stubs
        C((x, -.42, .14), .11, .09, .16, 'root', 6)
        C((x, -.42, .3), .06, .05, .16, 'cream', 6)
        S((x, -.42, .44), (.04, .036, .06), 'amber', 0)
    glowcap(-.98, .58, .9); glowcap(.98, .58, .85)

def glowcap_tea_cart():
    ground(2.4, 1.8)
    # cozy tea cart under glowcap mushrooms, warm lamp lit
    B((0, .25, .62), (1.35, .62, .08), 'wood2')  # cart top
    B((0, .25, .3), (1.2, .52, .5), 'darkwood')  # cart body
    for sx in (-1, 1):
        ring((sx*.55, -.08, .26), .24, .045, 'wood', rot=(0, math.pi/2, 0), maj=8, mnr=3)
        L((sx*.62, .5, .6), (sx*.62, .5, 1.3), .035, .03, 'root', 5)  # canopy posts
    B((0, .42, 1.38), (1.5, .7, .07), 'cushion', (math.radians(8), 0, 0))  # canopy
    B((0, .38, 1.44), (1.54, .74, .04), 'rose2', (math.radians(8), 0, 0))
    S((-.32, .18, .82), (.17, .14, .15), 'copper', 0)  # teapot
    C((-.32, .18, .99), .06, .04, .07, 'brass', 6)
    L((-.46, .12, .84), (-.6, .02, .94), .035, .02, 'copper2', 5)  # spout
    for dx in (.12, .38):  # cups with steam glow
        C((dx, .12, .72), .07, .05, .1, 'ceramic', 6)
        S((dx, .12, .84), (.045, .04, .07), 'cream', 0)
    glowcap(-.85, .55, 1.15); glowcap(.88, .5, .95)
    lantern_on_root(.95, -.52, .85)

PROPS = [('frog_lumen_pond_stones', frog_lumen_pond_stones, 'Frog lumen pond stones: round frog (chain of whispers) on a flat stone beside a small glowing Lumenwater pool with mossy rocks, lit lantern'),
         ('turtle_silt_rest_stones', turtle_silt_rest_stones, 'Turtle silt rest stones: turtle (chain of whispers) resting on warm mossy silt stones with a blank sealed tide-letter tube, lit lantern'),
         ('owl_root_letter_stand', owl_root_letter_stand, 'Owl root letter stand: round owl (chain of whispers) on a root branch over a little stand with a blank sealed letter and quill, nothing written, lit lantern'),
         ('rat_post_root_nook', rat_post_root_nook, 'Rat post root nook: friendly round rat (chain of whispers) at a root-mound post nook with mail sacks, lit lantern'),
         ('salamander_warm_pipe_perch', salamander_warm_pipe_perch, 'Salamander warm pipe perch: spotted salamander (chain of whispers) basking on a warm brass-banded copper pipe, what it carries never shown, lit lantern'),
         ('fox_root_trail_marker', fox_root_trail_marker, 'Fox root trail marker: sitting russet fox (chain of whispers) beside a ribbon trail-marker post with a bell, lit lantern'),
         ('moss_bell_root_chime', moss_bell_root_chime, 'Moss bell root chime: root A-frame hung with three moss-capped bells (Quiet Chorus hint only), mossy foot stones, lit lantern'),
         ('chalk_hand_root_gate', chalk_hand_root_gate, 'Chalk hand root gate: open walk-under root gate with chalk-white hand prints and chalk buckets (Hollow Hand hint only, no door), lit lantern'),
         ('ear_ring_listening_bench', ear_ring_listening_bench, 'Ear ring listening bench: cushioned bench under a brass ring of eight small ear shapes with a centre bell (Court of Listeners hint only), lit lantern'),
         ('chorling_root_arch_perch', chorling_root_arch_perch, 'Chorling root arch perch: open walk-under root arch with two warm song-lights resting on an open perch bar on top (never caged, no door, no bars), bunting, lit lantern'),
         ('chapter_light_root_cairn', chapter_light_root_cairn, 'Chapter light root cairn: stacked root-and-stone cairn carrying one big warm chapter lantern with small candles on root stubs (every chapter ends on a light)'),
         ('glowcap_tea_cart', glowcap_tea_cart, 'Glowcap tea cart: cozy wheeled tea cart with copper teapot and cups under a striped canopy and glowcap mushrooms, lit lantern')]


def clear():
    bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)
    for m in list(bpy.data.meshes): bpy.data.meshes.remove(m)

def finish(name, out, mat_name):
    objs = [o for o in bpy.context.scene.objects if o.type == 'MESH']
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs: o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.object.join(); obj = bpy.context.object
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    me = obj.data
    for old in list(bpy.data.materials):
        if old.name.startswith(mat_name): bpy.data.materials.remove(old)
    m = bpy.data.materials.new(mat_name); m.use_nodes = True
    bs = m.node_tree.nodes['Principled BSDF']; bs.inputs['Roughness'].default_value = .9
    v = m.node_tree.nodes.new('ShaderNodeVertexColor'); v.layer_name = 'Col'
    m.node_tree.links.new(v.outputs['Color'], bs.inputs['Base Color'])
    me.materials.clear(); me.materials.append(m)
    for p in me.polygons: p.material_index = 0
    me.color_attributes.active_color = me.color_attributes['Col']
    bm = bmesh.new(); bm.from_mesh(me)
    bmesh.ops.dissolve_degenerate(bm, dist=1e-5, edges=bm.edges); bm.to_mesh(me); bm.free()
    bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.triangulate(bm, faces=bm.faces[:]); bm.to_mesh(me); bm.free()
    me.calc_loop_triangles(); obj.name = name; me.name = name
    mn = [min(v.co[i] for v in me.vertices) for i in range(3)]
    mx = [max(v.co[i] for v in me.vertices) for i in range(3)]
    path = out / (name + '.glb')
    bpy.ops.object.select_all(action='DESELECT'); obj.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(path), export_format='GLB', use_selection=True,
                              export_materials='EXPORT', export_yup=True, export_apply=True)
    return dict(id=name, tris=len(me.loop_triangles), meshes=1, materials=[mat_name],
                size_m=[round(mx[0]-mn[0], 3), round(mx[2]-mn[2], 3), round(mx[1]-mn[1], 3)],
                aabb_min_godot=[round(mn[0], 3), round(mn[2], 3), round(-mx[1], 3)],
                bytes=path.stat().st_size)

all_rows = []
kit, mat = 'underroot_batch2', 'UnderrootBatch2Vertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
avg = sum(r['tris'] for r in rows) / len(rows)
print('AVG_TRIS', round(avg, 1), flush=True)
assert avg <= 750, ('lean avg', avg)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_underroot_batch2.py',
         tri_budget=TRI_BUDGET, props=rows), indent=2) + '\n')
print('DONE', len(all_rows), flush=True)

if sheet_path:
    clear(); sheet_path.parent.mkdir(parents=True, exist_ok=True)
    for i, row in enumerate(all_rows):
        bpy.ops.import_scene.gltf(filepath=str(ROOT / 'art/models' / row['kit'] / (row['id'] + '.glb')))
        for ob in bpy.context.selected_objects:
            if ob.parent is None:
                ob.location = ((i % 4) * 5.6 - 8.4, -(i // 4) * 7.2 + 7.2, 0)
    bpy.ops.mesh.primitive_plane_add(size=80, location=(0, 0, -.01))
    pl = bpy.context.object; pm = bpy.data.materials.new('g'); pm.use_nodes = True
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.24, .2, .18, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.3, .28, .3, 1); sc.world = w
    sun = bpy.data.lights.new('s', 'SUN'); sun.energy = 3.5
    so = bpy.data.objects.new('s', sun); so.rotation_euler = (math.radians(50), 0, math.radians(-30))
    sc.collection.objects.link(so)
    cam = bpy.data.cameras.new('c'); cam.type = 'ORTHO'; cam.ortho_scale = 24.5
    co = bpy.data.objects.new('c', cam); co.location = (0, -28, 16)
    co.rotation_euler = (math.radians(62), 0, 0); sc.collection.objects.link(co); sc.camera = co
    sc.render.engine = 'CYCLES'; sc.cycles.samples = 8; sc.cycles.device = 'CPU'
    sc.render.resolution_x = 1900; sc.render.resolution_y = 1425
    sc.render.filepath = str(sheet_path); bpy.ops.render.render(write_still=True)
    print('SHEET', sheet_path, flush=True)
