"""Rimeshelf batch 6 kit (lean, compact): 12 NEW cozy snow props
complementing rimeshelf_story/batch2-5 without duplicating kinds.
Themes: Frozen Peal (sound stays in ice: frozen sound arcs,
icicle organ pipes, thaw-drip bells), whisper chain completed
(frog pond choir, turtle lantern sled; rat/salamander/owl/fox
came in batch 5), three cabals as hints only (moss bells Quiet
Chorus, chalk hands Hollow Hand, ring-of-ears Court of
Listeners), Chorlings on an open thaw bough (never caged),
thaw-and-lantern warmth, chapter light on a meltpond raft.
NEVER visual-answer mysteries: Bell maker/crack, energy source,
XII, Listener, wall builder, Chorling origins. No species-coded
villains, cozy never grim. Lean: avg <=700 tris, compact ~2.0 m
footprints for the densely dressed shelf.
Procedural low-poly GLBs, primitives only.
Run: blender --background --factory-startup --python tools/build_rimeshelf_batch6.py -- [--sheet /abs/sheet.png]
Writes art/models/rimeshelf_batch6/ (+MANIFEST.json).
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
random.seed(121906)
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
def ground(w=2.0, d=1.6):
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

# ---------------- Rimeshelf batch 6 kit (lean, compact) ----------------
def frog_frozen_pond_choir():
    ground()
    # frog (chain of whispers, first voice) singing on a frozen pond disc
    C((-.05, .12, .16), .62, .56, .1, 'ice2', 8)
    C((-.05, .12, .22), .5, .46, .04, 'ice', 8)
    x = -.12
    S((x, .14, .46), (.3, .24, .24), 'moss', 0)  # round frog body
    S((x, -.06, .42), (.2, .1, .18), 'cream', 0)  # pale belly
    for sx in (-1, 1):
        S((x+sx*.16, .1, .7), (.09, .08, .09), 'moss', 0)  # eye bumps
        S((x+sx*.16, .03, .72), (.05, .04, .05), 'amber2', 0)
        B((x+sx*.16, -.01, .72), (.035, .03, .035), 'dark')
        S((x+sx*.3, .22, .3), (.13, .16, .1), 'pine2', 0)  # folded legs
        L((x+sx*.2, .02, .38), (x+sx*.26, -.14, .24), .035, .03, 'moss', 5)
    B((x, -.13, .52), (.14, .03, .035), 'dark')  # singing smile
    S((x, -.16, .4), (.09, .05, .07), 'rose2', 0)  # throat puff
    for dx, dz in ((.34, .62), (.48, .84), (.3, 1.0)):  # song notes
        S((dx, -.05, dz), (.055, .045, .055), 'amber', 0)
        L((dx+.05, -.05, dz), (dx+.05, -.05, dz+.16), .012, .012, 'gold2', 4)
    for dx in (-.72, .58):  # reeds
        L((dx, .42, .1), (dx, .42, .72), .02, .014, 'pine2', 5)
        C((dx, .42, .8), .045, .02, .16, 'bark', 5)
    lantern_on_snow(.74, -.46, .8)

def turtle_lantern_sled():
    ground()
    # turtle (chain of whispers) hauling a tiny sled of lanterns and bells
    x, y = -.28, -.08
    S((x, y, .4), (.44, .36, .28), 'teal', 1)  # shell dome
    S((x, y, .55), (.34, .27, .17), 'pine', 1)
    for dx, dy in ((-.14, 0), (.12, -.1), (.12, .14)):
        C((x+dx, y+dy, .68), .09, .07, .05, 'gold2', 6)  # shell plates
    S((x-.56, y-.04, .38), (.17, .14, .14), 'pine2', 0)  # head
    S((x-.68, y-.1, .34), (.09, .08, .08), 'cream', 0)  # muzzle
    for sx in (-1, 1):
        B((x-.68, y-.1+sx*.07, .46), (.04, .035, .04), 'dark')
    ring((x-.42, y, .4), .13, .04, 'cushion', rot=(0, math.pi/2, 0), maj=7, mnr=3)  # scarf
    for dx, dy in ((-.3, -.3), (.28, -.3), (-.3, .3), (.28, .3)):
        L((x+dx, y+dy*.6, .3), (x+dx, y+dy, .1), .055, .05, 'pine2', 5)  # feet
    # sled behind (+x), rope to shell
    B((.52, .05, .2), (.62, .5, .07), 'wood2')
    for sy in (-1, 1):
        B((.52, .05+sy*.24, .1), (.7, .05, .06), 'darkwood')
        L((.18, sy*.12, .34), (.28, .05+sy*.18, .24), .014, .014, 'rope', 4)
    lantern(.42, -.08, .5, .72)
    bell(.66, .18, .42, .9, 'brass2')
    S((.68, -.16, .34), (.11, .1, .1), 'snow', 0)
    pine_sprig(.82, .55, .7)

def frozen_sound_arc_sculpture():
    ground()
    # sound stays in ice: concentric frozen arcs around one small bell
    C((0, .28, .18), .52, .44, .28, 'stone2', 7)
    B((0, .28, .35), (.9, .6, .07), 'snow')
    for r, c in ((.62, 'ice3'), (.47, 'ice'), (.32, 'ice2')):
        ring((0, .3, 1.02), r, .045, c, rot=(math.pi/2, 0, 0), maj=10, mnr=3)
    bell(0, .22, 1.02, 1.25, 'brass2')
    L((0, .28, 1.2), (0, .28, 1.34), .016, .016, 'rope', 4)
    S((0, .2, 1.42), (.07, .06, .07), 'amber', 0)  # held light inside the arcs
    for dx in (-.66, .66):
        C((dx, .34, .42), .09, .015, .62, 'ice2', 6)  # ice shards
        snowcap(dx, .34, .16, .16)
    lantern_on_snow(.74, -.46, .85); pine_sprig(-.8, .5, .8)

def icicle_organ_pipe_frame():
    ground()
    # graduated icicle organ pipes in a snow-capped frame (Frozen Peal music)
    for sx in (-1, 1):
        L((sx*.72, .32, .05), (sx*.72, .32, 1.5), .05, .042, 'darkwood', 6)
        B((sx*.72, .12, .16), (.16, .55, .26), 'stone2')
    B((0, .32, 1.54), (1.56, .16, .1), 'darkwood')
    B((0, .32, 1.63), (1.6, .18, .06), 'snow')
    B((0, .3, .34), (1.44, .34, .16), 'wood')  # wind chest
    for i, h in enumerate((.62, .88, 1.05, .88, .62)):
        x = -.52 + i*.26
        C((x, .28, 1.46-h/2), .075, .02, h, ('ice', 'ice2', 'ice3', 'ice2', 'ice')[i], 6,
          rot=(math.pi, 0, 0))  # icicle point down
        C((x, .28, 1.48), .085, .075, .07, 'brass', 6)  # pipe mouth collar
    bell(0, .12, .62, .85, 'brass2')
    lantern_on_snow(.74, -.46, .85); pine_sprig(-.8, .52, .75)

def thaw_drip_bell_basin():
    ground()
    # thaw: bells drip meltwater into a stone basin, sprouts at the rim
    C((0, .16, .3), .55, .42, .5, 'stone2', 8)
    C((0, .16, .57), .47, .47, .05, 'teal2', 8)  # meltwater
    ring((0, .16, .58), .52, .05, 'stone3', maj=9, mnr=3)
    for sx in (-1, 1):
        L((sx*.62, .44, .05), (sx*.62, .44, 1.28), .04, .034, 'darkwood', 6)
    L((-.62, .44, 1.24), (.62, .44, 1.24), .035, .035, 'wood2', 6)
    snowcap(-.62, .44, 1.36, .17); snowcap(.62, .44, 1.36, .17)
    for x, z in ((-.36, .98), (0, 1.06), (.36, .98)):
        L((x, .4, 1.22), (x, .34, z+.16), .011, .011, 'rope', 4)
        bell(x, .3, z, .95, 'brass2')
        S((x, .24, z-.28), (.035, .03, .06), 'ice2', 0)  # falling drip
        S((x, .12, .62), (.07, .05, .025), 'snow2', 0)  # ripple ring hint
    for dx in (-.5, -.28, .3, .52):  # thaw sprouts
        C((dx, -.3, .24), .05, .012, .2, 'moss', 5)
        S((dx, -.32, .36), (.04, .03, .04), 'rose2', 0)
    lantern_on_snow(.76, -.46, .8)

def moss_bell_thaw_cradle():
    ground()
    # moss bells resting in a wooden thaw cradle (Quiet Chorus hint only)
    for sx in (-1, 1):
        L((sx*.58, .3, .08), (sx*.66, .3, .78), .04, .034, 'darkwood', 6)
        L((sx*.58, -.24, .08), (sx*.66, -.1, .7), .034, .03, 'wood', 5)
    B((0, .1, .34), (1.3, .62, .09), 'wood2', (math.radians(8), 0, 0))  # cradle bed
    B((0, .08, .44), (1.2, .52, .06), 'moss')
    for x, s in ((-.4, 1.05), (0, 1.3), (.4, 1.05)):
        C((x, .1, .66*s), .11*s, .06*s, .1*s, 'moss', 6)  # moss cap
        bell(x, .02, .5*s, s*1.18, 'brass2')
        C((x+.12, -.12, .52), .04, .01, .16, 'pine2', 5)  # sprout
    for dx in (-.55, .55):
        S((dx, -.34, .2), (.14, .12, .12), 'snow', 0)
        C((dx, -.36, .34), .045, .01, .14, 'moss', 5)
    lantern_on_snow(.76, -.46, .85); pine_sprig(-.8, .52, .75)

def chalk_hand_ice_window():
    ground()
    # ice window with chalk-white handprints pressed in frost (Hollow Hand hint)
    for sx in (-1, 1):
        L((sx*.62, .34, .05), (sx*.62, .34, 1.52), .05, .042, 'darkwood', 6)
    B((0, .34, 1.02), (1.24, .09, 1.12), 'ice3')  # frozen pane
    B((0, .28, 1.02), (1.08, .05, .96), 'ice2')
    B((0, .32, 1.6), (1.38, .16, .09), 'darkwood')
    B((0, .32, 1.69), (1.42, .18, .06), 'snow')
    B((0, .26, .44), (1.34, .24, .08), 'wood2')  # sill
    B((0, .24, .52), (1.36, .26, .05), 'snow')
    for x, z, tilt in ((-.3, 1.14, -.15), (.28, .92, .18)):  # chalk hands
        B((x, .22, z), (.15, .035, .17), 'cream', (0, 0, tilt))
        for f in range(4):
            B((x-.06+f*.04, .22, z+.14), (.028, .03, .11), 'cream', (0, 0, tilt-.18+f*.12))
        B((x+.1, .22, z-.02), (.03, .03, .09), 'cream', (0, 0, .7))  # thumb
    S((-.42, .2, .68), (.06, .035, .06), 'cream', 0)  # frost glints
    S((.44, .2, 1.34), (.05, .035, .05), 'cream', 0)
    lantern_on_snow(.76, -.46, .85)

def ear_ring_thaw_wreath():
    ground()
    # thaw wreath ringed with small ears on a post (Court of Listeners hint)
    L((0, .34, .05), (0, .34, 1.06), .05, .042, 'darkwood', 6)
    C((0, .34, .14), .26, .2, .2, 'stone2', 6)
    snowcap(0, .34, .28, .2)
    ring((0, .26, 1.12), .42, .09, 'pine', rot=(math.pi/2, 0, 0), maj=9, mnr=3)
    ring((0, .24, 1.12), .42, .045, 'pine2', rot=(math.pi/2, 0, 0), maj=9, mnr=3)
    for i in range(8):
        a = i * math.pi / 4 + .2
        x, z = .42*math.cos(a), 1.12 + .42*math.sin(a)
        S((x, .16, z), (.07, .035, .1), 'rose2', 0)  # small ears
        S((x, .13, z), (.038, .02, .058), 'rose', 0)
    for x, z, c in ((-.3, .82, 'rose'), (.34, .86, 'gold2'), (-.38, 1.3, 'heather2'),
                    (.4, 1.36, 'rose2'), (0, 1.56, 'cream')):  # thaw blossoms
        S((x, .14, z), (.055, .04, .055), c, 0)
    bell(0, .16, 1.12, .95, 'brass2')
    lantern_on_snow(.74, -.46, .85); pine_sprig(-.8, .52, .75)

def chorling_thaw_bough_perch():
    ground()
    # open leaning bough, two song-lights resting on top, never caged
    L((-.55, .36, .05), (-.3, .3, 1.05), .07, .05, 'bark', 6)
    L((-.3, .3, 1.02), (.62, .24, 1.3), .06, .04, 'wood', 6)  # open bough
    L((-.05, .28, 1.14), (.1, .26, 1.52), .03, .02, 'wood', 5)
    snowcap(-.55, .36, .16, .24)
    for dx, dz in ((-.18, 1.34), (.42, 1.42), (.08, 1.6)):  # thaw blossom tufts
        S((dx, .2, dz), (.13, .1, .11), 'rose2', 0)
        S((dx+.08, .16, dz+.06), (.08, .06, .07), 'cream', 0)
    for x, z, c in ((.02, 1.36, 'amber'), (.48, 1.48, 'aurora')):  # Chorlings
        S((x, .18, z), (.13, .11, .15), c, 0)
        S((x, .1, z+.03), (.075, .055, .09), 'amber2', 0)
        for sx in (-1, 1):
            C((x+sx*.09, .2, z+.19), .038, .008, .12, c, 5)
            B((x+sx*.045, .06, z+.04), (.038, .028, .038), 'dark')
    lantern_on_snow(.76, -.46, .85); pine_sprig(-.82, .52, .7)

def lantern_meltpond_raft():
    ground()
    # chapter light afloat: lantern raft on a melt pond among reeds
    C((0, .1, .15), .72, .66, .1, 'teal', 8)
    C((0, .1, .21), .62, .58, .04, 'teal2', 8)
    for i in range(4):
        B((-.36+i*.24, .08, .3), (.2, .62, .06), 'wood2' if i % 2 else 'wood')
    B((0, .08, .36), (.92, .1, .05), 'darkwood')
    lantern(-.26, .02, .72, 1.05)
    lantern(.3, .14, .62, .8)
    bell(.34, -.16, .5, .8, 'brass2')
    for dx in (-.78, .74):  # reeds at the pond edge
        L((dx, .44, .1), (dx, .44, .66), .02, .014, 'pine2', 5)
        C((dx, .44, .74), .045, .02, .16, 'bark', 5)
        snowcap(dx, .44, .14, .14)
    S((-.55, -.4, .2), (.16, .13, .1), 'snow', 0)

def snowmelt_bridgelet():
    ground()
    # tiny plank bridge over a snowmelt stream, lantern at each end
    B((0, .05, .14), (.58, 1.5, .08), 'teal2')  # melt stream under the span
    B((0, .05, .19), (.4, 1.5, .03), 'ice2')
    for i in range(5):  # arched planks across
        x = -.56 + i*.28
        z = .34 + .14*(1 - (i-2)**2/4)
        B((x, .05, z), (.24, .78, .06), 'wood2' if i % 2 else 'wood',
          (0, (i-2)*.16, 0))
    for sy in (-1, 1):  # rope rails
        for x in (-.62, .62):
            L((x, .05+sy*.36, .3), (x, .05+sy*.36, .78), .03, .026, 'darkwood', 5)
        L((-.62, .05+sy*.36, .76), (0, .05+sy*.36, .88), .016, .016, 'rope', 4)
        L((0, .05+sy*.36, .88), (.62, .05+sy*.36, .76), .016, .016, 'rope', 4)
    for x in (-.8, .8):
        S((x, .42, .22), (.18, .14, .14), 'stone3', 0)
        snowcap(x, .42, .38, .15)
    lantern_on_snow(-.78, -.48, .75); lantern_on_snow(.78, -.48, .75)

def whisper_trail_signpost():
    ground()
    # whisper-trail signpost: blank arrow signs, pawprints in snow, bell
    L((0, .3, .05), (0, .3, 1.42), .055, .045, 'darkwood', 6)
    C((0, .3, .14), .28, .21, .2, 'stone2', 6)
    snowcap(0, .3, 1.5, .2)
    for z, sx, c in ((1.24, 1, 'wood2'), (1.02, -1, 'wood'), (.8, 1, 'wood2')):
        B((sx*.3, .26, z), (.62, .05, .16), c)  # blank sign board
        C((sx*.68, .26, z), .11, .01, .18, c, 4, rot=(0, sx*math.pi/2, 0))  # arrow tip
        B((sx*.3, .22, z), (.4, .02, .05), 'snow')  # snow line, nothing written
    bell(0, .16, .56, .9, 'brass2')
    ring((0, .3, 1.36), .12, .04, 'cushion', maj=7, mnr=3)  # scarf ring
    for i, (dx, dy) in enumerate(((-.55, -.42), (-.3, -.52), (-.05, -.42), (.2, -.52))):
        S((dx, dy, .13), (.07, .09, .025), 'snow2', 0)  # pawprints
        S((dx, dy-.09, .13), (.035, .04, .02), 'snow2', 0)
    lantern_on_snow(.76, -.46, .85); pine_sprig(-.8, .52, .75)

PROPS = [('frog_frozen_pond_choir', frog_frozen_pond_choir, 'Frog frozen pond choir: round frog (chain of whispers, first voice) singing on a frozen pond disc with song notes and reeds, lit lantern'),
         ('turtle_lantern_sled', turtle_lantern_sled, 'Turtle lantern sled: scarfed turtle (chain of whispers) hauling a tiny sled with a lit lantern and bell through the snow'),
         ('frozen_sound_arc_sculpture', frozen_sound_arc_sculpture, 'Frozen sound arc sculpture: concentric ice arcs holding a small brass bell and held light (sounds stay in ice, Frozen Peal), lit lantern'),
         ('icicle_organ_pipe_frame', icicle_organ_pipe_frame, 'Icicle organ pipe frame: five graduated icicle pipes with brass collars in a snow-capped frame over a wind chest, bell, lit lantern'),
         ('thaw_drip_bell_basin', thaw_drip_bell_basin, 'Thaw drip bell basin: three bells dripping meltwater into a stone basin with thaw sprouts at the rim, lit lantern'),
         ('moss_bell_thaw_cradle', moss_bell_thaw_cradle, 'Moss bell thaw cradle: three moss-capped bells resting in a wooden cradle with sprouts (Quiet Chorus hint only), lit lantern'),
         ('chalk_hand_ice_window', chalk_hand_ice_window, 'Chalk hand ice window: frozen window pane with two chalk-white handprints pressed in the frost (Hollow Hand hint only), lit lantern'),
         ('ear_ring_thaw_wreath', ear_ring_thaw_wreath, 'Ear ring thaw wreath: pine wreath ringed with eight small ear shapes and thaw blossoms around a centre bell (Court of Listeners hint only), lit lantern'),
         ('chorling_thaw_bough_perch', chorling_thaw_bough_perch, 'Chorling thaw bough perch: open leaning bough with blossom tufts and two warm song-lights resting on top (never caged, no door, no bars), lit lantern'),
         ('lantern_meltpond_raft', lantern_meltpond_raft, 'Lantern meltpond raft: plank raft carrying lit lanterns and a bell on a melt pond among reeds (every chapter ends on a light)'),
         ('snowmelt_bridgelet', snowmelt_bridgelet, 'Snowmelt bridgelet: tiny arched plank bridge with rope rails over a snowmelt stream, lit lantern at each end'),
         ('whisper_trail_signpost', whisper_trail_signpost, 'Whisper trail signpost: blank arrow signs (nothing written) with a bell, scarf ring and pawprints in the snow, lit lantern')]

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
kit, mat = 'rimeshelf_batch6', 'RimeshelfBatch6Vertex'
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
assert avg <= 700, ('lean avg', avg)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_rimeshelf_batch6.py',
         tri_budget=TRI_BUDGET, props=rows), indent=2) + '\n')
print('DONE', len(all_rows), flush=True)

if sheet_path:
    clear(); sheet_path.parent.mkdir(parents=True, exist_ok=True)
    for i, row in enumerate(all_rows):
        bpy.ops.import_scene.gltf(filepath=str(ROOT / 'art/models' / row['kit'] / (row['id'] + '.glb')))
        for ob in bpy.context.selected_objects:
            if ob.parent is None:
                ob.location = ((i % 4) * 3.6 - 5.4, -(i // 4) * 4.4 + 4.4, 0)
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
    cam = bpy.data.cameras.new('c'); cam.type = 'ORTHO'; cam.ortho_scale = 15.5
    co = bpy.data.objects.new('c', cam); co.location = (0, -28, 16)
    co.rotation_euler = (math.radians(62), 0, 0); sc.collection.objects.link(co); sc.camera = co
    sc.render.engine = 'CYCLES'; sc.cycles.samples = 8; sc.cycles.device = 'CPU'
    sc.render.resolution_x = 1900; sc.render.resolution_y = 1425
    sc.render.filepath = str(sheet_path); bpy.ops.render.render(write_still=True)
    print('SHEET', sheet_path, flush=True)
