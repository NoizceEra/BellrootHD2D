"""Rimeshelf batch 5 kit (lean): 12 NEW cozy snow props complementing
rimeshelf_story/batch2/batch3/batch4 without duplicating those kinds.
Themes: snow/ice shelf, whisper chain (rat tunnel, salamander, owl desk, fox scarf),
three cabals as hints only (moss bells Quiet Chorus, chalk hands
Hollow Hand, ring-of-ears Court of Listeners), Chorlings on an
open snow arch (never caged), chapter-light beacon, warm-against-
cold cozy. NEVER visual-answer mysteries: Bell maker/crack, energy
source, XII, Listener, wall builder, Chorling origins. No
species-coded villains, cozy never grim. Lean: avg <=750 tris.
Procedural low-poly GLBs, primitives only.
Run: blender --background --factory-startup --python tools/build_rimeshelf_batch5.py -- [--sheet /abs/sheet.png]
Writes art/models/rimeshelf_batch5/ (+MANIFEST.json).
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
random.seed(121905)
PAL = dict(wood='8a6a48', wood2='a8845c', darkwood='5f4630', bark='6e5138',
           pale='e8d3a8', cream='fff3d0', amber='ffb84e', amber2='ffe6a8',
           brass='b08a4c', brass2='d9b06a', copper='b87347', copper2='d99a6a',
           pine='3e6e5e', pine2='5e8a72', moss='4a7a52', gold='d9b84e',
           gold2='e8d078', ice='9cd0f0', ice2='c8e8f8', ice3='6ab4d9',
           snow='f4f8fc', snow2='dceaf4', stone='9a948a', stone2='7d7a72',
           stone3='b8b2a4', slate='5e6e7e', rope='c8a878', rose='d98a7a',
           rose2='eab09a', cushion='b85e6a', teal='2e7a7a', teal2='3e9a94',
           dark='3a322a', russet='c96a3a', ceramic='7ab0c9', plum='7a4a7e',
           heather='9a6ab0', heather2='c09ad0', orange='e08a3e',
           aurora='6ae0b0', aurora2='9a7ae0', sand='d9c08a', seed='c9a45e')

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
    for z, r, cc, h in ((.05, w/2, 'snow2', .1), (.115, w/2-.3, 'snow', .05)):
        o = C((0, 0, z), r, r-.1, h, cc, 6)
        o.scale = (1, d/w, 1)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

def lantern(x, y, z, s=1.0):
    """Lean lit lantern; z is glass centre. Every chapter ends on a light."""
    C((x, y, z+.27*s), .19*s, .08*s, .15*s, 'brass', 6)
    S((x, y, z), (.15*s, .13*s, .18*s), 'amber', 0)
    B((x, y-.03*s, z), (.13*s, .11*s, .18*s), 'amber2', (0, 0, .5))
    C((x, y, z-.23*s), .13*s, .1*s, .09*s, 'brass', 6)
    for sx in (-1, 1):
        B((x+sx*.14*s, y, z), (.03*s, .03*s, .42*s), 'brass2')

def lantern_on_snow(x, y, s=.9):
    C((x, y, .13), .22, .17, .1, 'stone2', 6)
    lantern(x, y, .46*s+.06, s)

def snowcap(x, y, z, r=.3):
    o = C((x, y, z), r, r*.5, r*.65, 'snow', 6)
    o.scale = (1, .8, 1)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

def pine_sprig(x, y, s=1.0):
    L((x, y, .08), (x+.03*s, y, .42*s), .03*s, .02*s, 'bark', 5)
    C((x+.03*s, y, .52*s), .24*s, .05*s, .42*s, 'pine', 6)
    snowcap(x+.03*s, y, .66*s, .15*s)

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

# ---------------- Rimeshelf batch 5 kit (lean, compact) ----------------
def rat_snow_tunnel_gate():
    ground(2.4, 1.8)
    # friendly rat at a snow tunnel mouth, blank scroll tube (whisper chain)
    S((.3, .4, .55), (.75, .48, .5), 'snow', 1)
    S((.3, .05, .38), (.32, .16, .3), 'dark', 0)
    ring((.3, -.04, .4), .34, .06, 'snow2', rot=(math.pi/2, 0, 0), maj=7, mnr=3)
    snowcap(.3, .4, 1.02, .38)
    x = -.58  # round rat, sitting up
    S((x, -.12, .36), (.24, .2, .3), 'stone3', 1)
    S((x, -.26, .32), (.15, .08, .2), 'cream', 0)
    S((x, -.14, .74), (.18, .16, .17), 'stone3', 1)
    C((x, -.36, .68), .08, .012, .2, 'rose2', 6, rot=(math.pi/2, 0, 0))
    B((x, -.46, .7), (.05, .045, .05), 'rose')
    for sx in (-1, 1):
        S((x+sx*.15, -.12, .9), (.09, .05, .09), 'stone2', 0)  # round ears
        S((x+sx*.15, -.16, .9), (.05, .03, .05), 'rose2', 0)
        B((x+sx*.07, -.3, .78), (.05, .035, .05), 'dark')
        L((x+sx*.12, -.26, .28), (x+sx*.14, -.38, .1), .04, .035, 'stone3', 5)
    L((x-.18, .02, .14), (x-.46, -.34, .1), .03, .014, 'rose2', 5)  # tail curl
    L((-.08, -.44, .16), (.34, -.44, .16), .07, .07, 'ceramic', 6)  # blank scroll tube
    C((.38, -.44, .16), .075, .075, .05, 'brass', 6, rot=(0, math.pi/2, 0))
    lantern_on_snow(.95, -.52, .85); pine_sprig(-1.0, .55, .8)

def salamander_ember_rock_nook():
    ground(2.4, 1.8)
    # salamander basking on a warm ember rock in the snow (whisper chain)
    S((0, .3, .34), (.72, .42, .3), 'stone2', 1)
    S((0, .18, .52), (.55, .34, .2), 'stone', 0)
    for dx in (-.3, .05, .38):
        S((dx, -.08, .42), (.09, .06, .07), 'amber', 0)  # warm ember glow spots
    snowcap(-.55, .45, .58, .24); snowcap(.6, .45, .55, .2)
    # salamander: long body, head, tail curl, four little legs, spots
    L((-.42, .12, .68), (.3, .1, .72), .11, .09, 'teal2', 6)
    S((.48, .08, .74), (.16, .13, .12), 'teal2', 0)
    for sx in (-1, 1):
        B((.56, .08+sx*.07, .82), (.045, .04, .045), 'dark')
    L((-.42, .12, .68), (-.72, .3, .6), .08, .02, 'teal', 6)  # tail
    for dx in (-.28, -.05, .18):
        S((dx, .02, .78), (.06, .04, .045), 'gold2', 0)  # sunny spots
    for dx, dy in ((-.3, -.06), (.22, -.06), (-.3, .3), (.22, .3)):
        L((dx, .12, .66), (dx, dy, .52), .035, .03, 'teal', 5)
    lantern_on_snow(.95, -.52, .8); pine_sprig(-1.0, .58, .8)

def moss_bell_snow_chime_frame():
    ground(2.4, 1.8)
    # A-frame of poles hung with moss bells (Quiet Chorus hint only)
    for sx in (-1, 1):
        L((sx*.78, .3, .06), (sx*.3, .3, 1.72), .05, .04, 'darkwood', 6)
        L((sx*.78, .3, .06), (sx*.62, -.28, .06), .04, .035, 'wood', 5)
    L((-.42, .3, 1.66), (.42, .3, 1.66), .04, .04, 'darkwood', 6)
    snowcap(0, .3, 1.78, .34)
    for x, z, s in ((-.34, 1.18, 1.15), (0, 1.02, 1.35), (.34, 1.18, 1.15)):
        L((x, .28, 1.64), (x, .24, z+.3*s), .012, .012, 'rope', 4)
        C((x, .22, z+.3*s), .12*s, .06*s, .1*s, 'moss', 6)  # moss cap
        bell(x, .2, z, s, 'brass2')
    for x in (-.62, .62):
        C((x, -.05, .2), .16, .12, .3, 'moss', 6)  # mossy foot stones
        snowcap(x, -.05, .36, .14)
    lantern_on_snow(.95, -.52, .85); pine_sprig(-1.0, .58, .8)

def chalk_hand_snowman_pair():
    ground(2.4, 1.8)
    # two snow figures waving chalk-white hands (Hollow Hand hint only)
    for x, s, hat in ((-.42, 1.0, 'cushion'), (.45, .82, 'teal')):
        S((x, .25, .34*s), (.34*s, .28*s, .34*s), 'snow', 1)
        S((x, .22, .82*s), (.24*s, .2*s, .26*s), 'snow', 1)
        S((x, .2, 1.24*s), (.17*s, .15*s, .17*s), 'snow', 0)
        C((x, -.02, 1.22*s), .035*s, .008, .16*s, 'orange', 5, rot=(math.pi/2, 0, 0))
        for sx in (-1, 1):
            B((x+sx*.06*s, .06, 1.3*s), (.04, .03, .04), 'dark')
            # twig arm raised, chalk hand at the end: palm + fingers
            hx, hz = x+sx*.52*s, 1.28*s
            L((x+sx*.2*s, .2, .92*s), (hx, .14, hz), .025, .018, 'bark', 5)
            B((hx, .08, hz+.08*s), (.13, .035, .15), 'cream')
            for f in range(3):
                B((hx-.045+f*.045, .08, hz+.2*s), (.03, .03, .11), 'cream', (0, 0, -.12+f*.12))
        C((x, .2, 1.44*s), .17*s, .17*s, .05, hat, 7)  # hat brim
        C((x, .2, 1.56*s), .12*s, .1*s, .2*s, hat, 7)
        ring((x, .2, 1.06*s), .16*s, .045*s, hat, maj=7, mnr=3)  # scarf
    lantern_on_snow(-.98, -.52, .8); pine_sprig(1.0, .58, .8)

def ear_ring_snow_bench():
    ground(2.5, 1.8)
    # bench under a ring of small ears (Court of Listeners hint only)
    for sx in (-1, 1):
        L((sx*.72, .42, .05), (sx*.72, .42, 1.58), .05, .042, 'darkwood', 6)
        B((sx*.62, .05, .24), (.1, .62, .44), 'stone2')  # bench legs
    L((-.72, .42, 1.52), (.72, .42, 1.52), .04, .04, 'darkwood', 6)
    snowcap(-.72, .42, 1.64, .2); snowcap(.72, .42, 1.64, .2)
    ring((0, .34, 1.18), .36, .04, 'brass', rot=(math.pi/2, 0, 0), maj=9, mnr=3)
    for i in range(8):
        a = i * math.pi / 4
        x, z = .36*math.cos(a), 1.18 + .36*math.sin(a)
        S((x, .28, z), (.075, .035, .105), 'rose2', 0)
        S((x, .25, z), (.04, .02, .06), 'rose', 0)
    B((0, .05, .52), (1.5, .66, .09), 'wood2')  # bench seat
    B((0, .02, .6), (1.34, .56, .06), 'cushion')
    B((0, .36, .86), (1.5, .08, .42), 'wood')  # backrest
    B((0, .36, 1.1), (1.56, .14, .07), 'snow')
    bell(0, .3, 1.18, .85, 'brass2')
    lantern_on_snow(.98, -.52, .8); pine_sprig(-1.02, .58, .75)

def chorling_snow_arch_perch():
    ground(2.4, 1.8)
    # open snow arch, two song-lights resting on top, never caged
    for sx in (-1, 1):
        B((sx*.68, .3, .55), (.42, .5, 1.05), 'ice3' if sx < 0 else 'ice')
        snowcap(sx*.68, .28, 1.12, .26)
    B((0, .3, 1.28), (1.75, .52, .34), 'ice2')  # arch lintel, walk-under open
    B((0, .26, 1.5), (1.82, .56, .08), 'snow')
    L((-.6, .18, 1.58), (.6, .18, 1.58), .028, .028, 'wood2', 5)  # open perch bar
    for x, c in ((-.3, 'amber'), (.3, 'aurora')):  # Chorling song-lights
        S((x, .14, 1.76), (.14, .12, .16), c, 0)
        S((x, .06, 1.79), (.08, .06, .1), 'amber2', 0)
        for sx in (-1, 1):
            C((x+sx*.1, .16, 1.96), .04, .008, .13, c, 5)
            B((x+sx*.05, .02, 1.8), (.04, .03, .04), 'dark')
    bunting((-.68, .02, 1.05), (.68, .02, 1.05), 4)
    lantern_on_snow(.95, -.52, .85); pine_sprig(-1.0, .58, .8)

def snow_light_beacon_cairn():
    ground(2.3, 1.8)
    # stacked-stone cairn carrying one big chapter light
    for i, (w, z) in enumerate(((1.15, .22), (.9, .6), (.66, .95), (.45, 1.26))):
        B((0, .3, z), (w, .62, .34), ('stone2', 'stone', 'stone3', 'stone')[i],
          (0, 0, .06 if i % 2 else -.05))
        B((0, .26, z+.19), (w+.05, .64, .05), 'snow')
    lantern(0, .08, 1.78, 1.45)
    S((0, -.1, 1.78), (.19, .1, .24), 'amber', 1)
    S((0, -.17, 1.8), (.1, .05, .14), 'amber2', 0)
    for x in (-.68, .68):  # small candles in snow
        C((x, -.42, .2), .085, .065, .22, 'cream', 6)
        S((x, -.42, .36), (.042, .038, .065), 'amber', 0)
    pine_sprig(-.98, .58, .85); pine_sprig(.98, .58, .8)

def owl_letter_snow_desk():
    ground(2.4, 1.8)
    # owl at a little snow desk with a blank letter (chain of whispers)
    B((-.15, .3, .62), (1.15, .55, .09), 'wood2')  # desk top
    for sx in (-1, 1):
        B((-.15+sx*.48, .3, .3), (.09, .48, .56), 'darkwood')
    B((-.15, .28, .7), (.72, .44, .04), 'snow')
    B((-.28, .12, .74), (.44, .3, .03), 'cream', (math.radians(-10), 0, .08))  # blank letter
    C((-.28, .0, .76), .05, .05, .025, 'cushion', 6, rot=(math.pi/2, 0, 0))  # plain seal
    L((.02, .08, .76), (.3, -.08, .86), .018, .012, 'heather2', 5)  # quill
    L((.66, .34, .05), (.66, .34, 1.3), .05, .04, 'bark', 6)
    L((.66, .34, 1.26), (.24, .26, 1.46), .038, .028, 'wood', 6)
    x, z = .46, 1.64  # round owl
    S((x, .24, z), (.2, .17, .25), 'plum', 1)
    S((x, .1, z-.05), (.14, .07, .17), 'snow2', 0)
    for sx in (-1, 1):
        C((x+sx*.12, .24, z+.27), .048, .01, .13, 'plum', 5)
        S((x+sx*.075, .08, z+.1), (.052, .03, .052), 'amber2', 0)
        S((x+sx*.075, .06, z+.1), (.026, .02, .026), 'dark', 0)
    C((x, .07, z+.02), .033, .008, .065, 'orange', 5, rot=(math.pi/2, 0, 0))
    lantern_on_snow(-.95, -.52, .85); pine_sprig(1.0, .6, .75)

def fox_scarf_snow_stand():
    ground(2.3, 1.8)
    # scarf-and-mitten stand with a fox-tail scarf (low, south row)
    L((0, .3, .05), (0, .3, 1.34), .05, .042, 'darkwood', 6)
    C((0, .3, .12), .26, .19, .18, 'stone2', 6)
    L((-.55, .3, 1.24), (.55, .3, 1.24), .035, .035, 'wood2', 6)
    snowcap(0, .3, 1.42, .24)
    # russet fox-tail scarf draped on the bar, cream tip
    L((-.38, .2, 1.22), (-.42, .14, .62), .09, .075, 'russet', 6)
    S((-.43, .12, .52), (.1, .08, .13), 'cream', 0)
    L((-.2, .2, 1.22), (-.16, .14, .78), .085, .07, 'russet', 6)
    # teal scarf + mittens
    L((.3, .2, 1.22), (.34, .14, .7), .08, .07, 'teal2', 6)
    for dx in (.2, .46):
        S((dx, .12, .58), (.09, .06, .13), 'cushion', 0)
        L((dx, .16, .68), (dx, .2, 1.2), .012, .012, 'rope', 4)
    bell(0, .16, 1.02, .8, 'brass2')
    lantern_on_snow(.92, -.52, .85); pine_sprig(-.98, .58, .8)

def ice_mirror_aurora_panel():
    ground(2.4, 1.8)
    # polished ice panel catching aurora colours, lantern lit
    for sx in (-1, 1):
        L((sx*.66, .34, .05), (sx*.66, .34, 1.5), .05, .042, 'darkwood', 6)
        B((sx*.66, .1, .18), (.16, .6, .3), 'stone2')
    B((0, .32, 1.0), (1.3, .1, 1.15), 'ice3')  # panel
    B((0, .26, 1.0), (1.14, .05, .99), 'ice2')
    for i, (c, dx, tilt) in enumerate((('aurora', -.3, .5), ('aurora2', .05, .42), ('teal2', .36, .55))):
        B((dx, .2, 1.02), (.16, .04, .82), c, (0, tilt, 0))  # aurora streaks
    S((-.38, .18, 1.36), (.07, .04, .07), 'cream', 0)  # star glints
    S((.42, .18, .68), (.06, .04, .06), 'cream', 0)
    B((0, .3, 1.62), (1.44, .18, .09), 'darkwood')
    B((0, .3, 1.7), (1.48, .2, .06), 'snow')
    lantern_on_snow(.95, -.52, .85); pine_sprig(-1.0, .58, .8)

def snowball_bunting_stack():
    ground(2.4, 1.8)
    # pyramid of snowballs with bunting and a bell on top
    rows = [(-.52, 0, .26), (0, 0, .26), (.52, 0, .26),
            (-.27, .55, .24), (.27, .55, .24), (0, 1.05, .22)]
    for x, zoff, r in rows:
        S((x, .28, .3+zoff), (r, r*.85, r), 'snow', 1)
        S((x-r*.4, .28-r*.7, .3+zoff+r*.55), (r*.32, r*.2, r*.3), 'snow2', 0)
    bell(0, .16, 1.62, 1.0, 'brass2')
    L((0, .24, 1.78), (0, .24, 1.9), .014, .014, 'rope', 4)
    S((0, .24, 1.94), (.07, .06, .07), 'amber', 0)  # little light on top
    for sx in (-1, 1):
        L((sx*.85, .3, .05), (sx*.85, .3, .95), .035, .028, 'bark', 5)
        snowcap(sx*.85, .3, 1.0, .14)
    bunting((-.85, .22, .92), (.85, .22, .92), 5)
    lantern_on_snow(-.98, -.52, .8); pine_sprig(1.0, .58, .8)

def frozen_berry_bush_lantern():
    ground(2.3, 1.8)
    # berry bush in snow, berries like small lights, lantern beside
    C((0, .32, .18), .4, .32, .3, 'stone2', 7)
    B((0, .32, .36), (.76, .56, .07), 'snow')
    for dx, dz, r in ((0, .78, .42), (-.38, .58, .3), (.38, .58, .3), (0, 1.12, .3)):
        S((dx, .3, dz), (r, r*.8, r), 'pine', 1)
        snowcap(dx, .3, dz+r*.8, r*.62)
    berries = [(-.3, .72), (-.08, .95), (.22, .8), (.42, .6), (-.45, .5),
               (.05, 1.22), (-.2, 1.1), (.3, 1.05)]
    for x, z in berries:
        S((x, -.02, z), (.055, .045, .055), 'cushion', 0)
        S((x-.02, -.06, z+.025), (.02, .015, .02), 'cream', 0)
    for x, z in ((-.55, .95), (.55, .9)):
        C((x, .18, z), .07, .028, .16, 'bark', 6, rot=(math.pi/2, 0, 0))  # pinecones
    lantern_on_snow(.92, -.52, .9); pine_sprig(-.98, .58, .8)

PROPS = [('rat_snow_tunnel_gate', rat_snow_tunnel_gate, 'Rat snow tunnel gate: friendly round rat (chain of whispers) at a snow tunnel mouth with a blank sealed scroll tube, lit lantern'),
         ('salamander_ember_rock_nook', salamander_ember_rock_nook, 'Salamander ember rock nook: spotted salamander (chain of whispers) basking on a warm ember-glowing rock in the snow, lit lantern'),
         ('moss_bell_snow_chime_frame', moss_bell_snow_chime_frame, 'Moss bell snow chime frame: A-frame hung with three moss-capped bells (Quiet Chorus hint only), mossy foot stones, lit lantern'),
         ('chalk_hand_snowman_pair', chalk_hand_snowman_pair, 'Chalk hand snowman pair: two hatted snow figures waving chalk-white hands (Hollow Hand hint only), lit lantern'),
         ('ear_ring_snow_bench', ear_ring_snow_bench, 'Ear ring snow bench: cushioned bench under a brass ring of eight small ear shapes with a centre bell (Court of Listeners hint only), lit lantern'),
         ('chorling_snow_arch_perch', chorling_snow_arch_perch, 'Chorling snow arch perch: open walk-under ice arch with two warm song-lights resting on an open perch bar on top (never caged, no door, no bars), bunting, lit lantern'),
         ('snow_light_beacon_cairn', snow_light_beacon_cairn, 'Snow light beacon cairn: stacked-stone cairn carrying one big warm chapter lantern with small candles in the snow (every chapter ends on a light)'),
         ('owl_letter_snow_desk', owl_letter_snow_desk, 'Owl letter snow desk: round owl on a branch over a little desk with a blank sealed letter and quill (chain of whispers, nothing written), lit lantern'),
         ('fox_scarf_snow_stand', fox_scarf_snow_stand, 'Fox scarf snow stand: russet fox-tail scarf with cream tip, teal scarf and mittens on a snow stand, bell, lit lantern'),
         ('ice_mirror_aurora_panel', ice_mirror_aurora_panel, 'Ice mirror aurora panel: polished ice panel with aurora streaks and star glints between snow-capped posts, lit lantern'),
         ('snowball_bunting_stack', snowball_bunting_stack, 'Snowball bunting stack: pyramid of snowballs with bunting, brass bell and a little light on top, lit lantern'),
         ('frozen_berry_bush_lantern', frozen_berry_bush_lantern, 'Frozen berry bush lantern: snow-capped berry bush with pinecones and berries like small lights, lit lantern')]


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
kit, mat = 'rimeshelf_batch5', 'RimeshelfBatch5Vertex'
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
    dict(kit=kit, generator='tools/build_rimeshelf_batch5.py',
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
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.3, .34, .42, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.36, .42, .52, 1); sc.world = w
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
