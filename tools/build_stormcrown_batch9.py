"""Storm Crown batch 9 kit (lean): 12 cozy thunder-toll reply / dawn-after-storm props complementing stormcrown_story/batches2-8 without duplicating kinds. Whisper-chain reply forms, cabal reply marks (Quiet Chorus moss bells, Hollow Hand chalk hand, Court of Listeners ring-of-ears mark only), Chorling open blanket nest (never caged). Cozy, never grim. NEVER visual-answer mysteries. Procedural primitives only.
Run: blender --background --factory-startup --python tools/build_stormcrown_batch9.py -- [--sheet /abs/sheet.png]
Writes art/models/stormcrown_batch9/ (+MANIFEST.json). Pack: GLTFPACK=~/workspace/studio-tools/bin/gltfpack python3 tools/pack_kit_glbs.py art/models/stormcrown_batch9
Z up, -Y faces camera, pivot base centre, metres, one mesh + ONE vertex-colour material.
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
random.seed(121909)
PAL = dict(wood='8a6a48', wood2='a8845c', darkwood='5f4630', bark='6e5138',
           pale='e8d3a8', cream='fff3d0', amber='ffb84e', amber2='ffe6a8',
           brass='b08a4c', brass2='d9b06a', copper='b87347', copper2='d99a6a',
           grass='5e8a4a', grass2='86b25e', moss='4a7a52', leaf='5e9448',
           gold='d9b84e', gold2='e8d078', sky='6ab4d9', sky2='c4e2ee',
           puddle='7ab8d9', puddle2='a8d4ec', stone='9a948a', stone2='7d7a72',
           stone3='b8b2a4', slate='5e6e7e', slate2='7e92a4', rope='c8a878',
           heather='9a6ab0', heather2='c09ad0', rose='d98a7a', rose2='eab09a',
           cushion='b85e6a', cushion2='e3c46a', teal='2e7a7a', teal2='3e9a94',
           dark='3a322a', russet='c96a3a', ceramic='7ab0c9', plum='7a4a7e',
           frog='6fae4e', frog2='9ac25e', cloud='eef2f4', cloud2='c9d4dc',
           orange='e08a3e', canvas='e8dcc0', canvas2='d9c8a0', soil='5a4632',
           red='c94e4e', violet='8a6ac9')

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
    for z, r, cc, h in ((.05, w/2, 'grass', .1), (.115, w/2-.32, 'grass2', .05)):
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

def lantern_on_stone(x, y, s=.9):
    C((x, y, .13), .22, .17, .1, 'stone2', 6)
    lantern(x, y, .46*s+.06, s)

def tuft(x, y, s=1.0):
    for dx, h, c in ((0, .4, 'grass'), (.1, .32, 'gold2')):
        L((x+dx*s, y, .1), (x+(dx+.13)*s, y, (.1+h)*s), .032*s, .008*s, c, 4)

def heather(x, y, n=2):
    for i in range(n):
        a = i*2.1 + x
        fx, fy = x+.14*math.cos(a), y+.11*math.sin(a)
        B((fx, fy, .2), (.2, .18, .16), 'moss', (0, 0, a))
        B((fx, fy, .32), (.13, .12, .11), 'heather' if i % 2 else 'heather2', (0, 0, a+.6))

def puddle(x, y, rx=.42, ry=.3):
    o = C((x, y, .145), rx, rx, .03, 'puddle', 6)
    o.scale = (1, ry/rx, 1)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    ring((x-.08, y, .165), .13, .014, 'puddle2', maj=6, mnr=3)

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

def sprout(x, y, z, s=1.0, c='leaf'):
    L((x, y, z), (x, y, z+.18*s), .018*s, .012*s, 'moss', 4)
    S((x, y, z+.24*s), (.13*s, .07*s, .07*s), c, 0)


PAL.update(chalk='f4f1e6', shell='6e8a52', shell2='8aa868', pink='e8a8a8',
           fox='d97a3e', fox2='f0c9a0')

# ---------------- Storm Crown batch 9 kit (lean, thunder-toll replies) ----------------
def lantern_reply_mirror_post():
    ground(2.6, 1.9)
    C((0, .3, .2), .42, .34, .34, 'stone2', 7)
    L((0, .3, .3), (0, .3, 2.2), .055, .042, 'darkwood', 6)
    ring((0, .22, 1.78), .42, .045, 'brass', rot=(math.pi/2, 0, 0), maj=9, mnr=3)
    C((0, .24, 1.78), .38, .38, .05, 'sky2', 9, rot=(math.pi/2, 0, 0))  # reply mirror catching dawn
    S((-.14, .18, 1.92), (.13, .04, .09), 'cloud', 0)
    for sx in (-1, 1):
        L((0, .3, 1.28), (sx*.66, .3, 1.14), .028, .024, 'wood2', 5)
        lantern(sx*.7, .22, .88, .72)
    lantern(0, .16, .62, .85)
    heather(-1.0, .62, 2); heather(1.0, .62, 2); puddle(.6, -.6, .34, .22)

def thunder_toll_token_tray_table():
    ground(2.7, 1.9)
    B((0, .22, .72), (1.5, .66, .09), 'wood2')
    for sx in (-1, 1):
        B((sx*.62, .22, .34), (.1, .5, .66), 'darkwood')
    B((-.38, .16, .82), (.62, .46, .07), 'brass')  # token tray
    for i, dx in enumerate((-.56, -.38, -.2)):
        C((dx, .1, .9), .075, .075, .035, 'gold2' if i % 2 else 'copper2', 7)
    B((.42, .18, .86), (.5, .4, .16), 'canvas')  # blank toll ledger block
    B((.42, .14, .96), (.42, .32, .04), 'cream', (0, 0, .12))
    lantern(.92, -.42, .6, .8); lantern_on_stone(-1.02, -.55, .85)
    heather(-1.08, .62, 2); tuft(1.08, .6, .9)

def dawn_rainbow_ribbon_archlet():
    ground(2.7, 1.9)
    for sx in (-1, 1):
        L((sx*.95, .32, .05), (sx*.95, .32, 1.55), .045, .038, 'darkwood', 6)
        C((sx*.95, .32, .13), .23, .18, .2, 'stone2', 6)
    cols = ('rose', 'gold2', 'leaf', 'sky', 'heather2')
    for j, c in enumerate(cols):  # rainbow ribbon bands over the archlet
        r = .95 - j*.09
        for i in range(5):
            a1 = math.pi*(i/5); a2 = math.pi*((i+1)/5)
            L((r*math.cos(a1), .3, 1.55+r*math.sin(a1)*.72),
              (r*math.cos(a2), .3, 1.55+r*math.sin(a2)*.72), .035, .035, c, 4)
    bunting((-.95, .18, 1.45), (.95, .18, 1.45), 4)
    lantern_on_stone(-1.08, -.55, .85); lantern_on_stone(1.08, -.55, .85)
    heather(-.55, .66, 2); heather(.55, .66, 2)

def chorling_dawn_blanket_nest():
    ground(2.6, 1.9)
    C((0, .28, .24), .66, .56, .4, 'bark', 8)  # broad low nest stump, open to the sky
    C((0, .28, .48), .58, .58, .09, 'pale', 8)
    B((0, .24, .58), (.78, .52, .1), 'cushion')  # folded dawn blanket
    B((0, .2, .66), (.62, .4, .08), 'cushion2', (0, 0, .15))
    S((0, .18, .86), (.16, .13, .19), 'amber', 0)  # warm song-light resting open, never caged
    S((0, .12, .91), (.095, .07, .11), 'amber2', 0)
    for sx in (-1, 1):  # two low posts, no door, no bars, no roof
        L((sx*.92, .4, .05), (sx*.92, .4, 1.25), .04, .034, 'darkwood', 6)
        lantern(sx*.92, .3, 1.05, .72)
    heather(-1.05, .62, 2); heather(1.05, .62, 2); puddle(-.6, -.62, .34, .22)

def owl_reply_scroll_rack():
    ground(2.6, 1.9)
    for sx in (-1, 1):
        L((sx*.72, .38, .05), (sx*.72, .38, 1.7), .045, .038, 'darkwood', 6)
        C((sx*.72, .38, .12), .22, .17, .18, 'stone2', 6)
    for z in (1.62, 1.08, .54):
        L((-.8, .38, z), (.8, .38, z), .032, .032, 'wood2', 6)
    for i, (dx, z) in enumerate(((-.45, 1.44), (0, 1.44), (.45, 1.44), (-.3, .9), (.25, .9))):
        C((dx, .3, z), .09, .09, .42, 'cream' if i % 2 else 'canvas', 7, rot=(0, math.pi/2, 0))  # blank reply scrolls
        ring((dx, .3, z), .095, .018, 'rose', rot=(0, math.pi/2, 0), maj=7, mnr=3)
    x, y, z = .95, -.3, .72  # round owl keeper of replies
    L((.95, -.22, .05), (.95, -.22, .42), .035, .03, 'bark', 6)
    S((x, y, z), (.27, .23, .33), 'bark', 1)
    S((x, y-.14, z-.05), (.18, .1, .23), 'cream', 0)
    for sx in (-1, 1):
        S((x+sx*.11, y-.18, z+.14), (.09, .045, .09), 'cream', 0)
        S((x+sx*.11, y-.22, z+.14), (.04, .028, .04), 'dark', 0)
        C((x+sx*.15, y, z+.38), .06, .012, .18, 'bark', 5, rot=(0, sx*.25, 0))
    C((x, y-.24, z+.04), .045, .012, .11, 'gold', 5, rot=(math.pi/2, 0, 0))
    lantern_on_stone(-1.02, -.55, .85); heather(-1.08, .64, 2)

def frog_dawn_dew_cup_stand():
    ground(2.6, 1.9)
    puddle(.25, -.35, .7, .42)
    L((-.55, .3, .05), (-.55, .3, 1.35), .045, .038, 'darkwood', 6)
    C((-.55, .3, .12), .24, .19, .18, 'stone2', 6)
    for z, dx in ((1.28, .42), (.88, .3)):
        L((-.55, .3, z), (-.55+dx, .26, z-.06), .028, .024, 'wood2', 5)
        C((-.55+dx+.08, .22, z-.02), .17, .07, .16, 'ceramic', 7)  # dew cup
        S((-.55+dx+.08, .22, z+.08), (.11, .09, .045), 'puddle2', 0)
    x, y, z = .62, .18, .4  # round frog at the dew stand
    S((x, y, z), (.32, .26, .26), 'frog', 1)
    S((x, y-.16, z-.07), (.2, .11, .17), 'cream', 0)
    for sx in (-1, 1):
        S((x+sx*.14, y-.09, z+.24), (.085, .075, .085), 'frog2', 0)
        S((x+sx*.14, y-.16, z+.26), (.042, .028, .042), 'dark', 0)
        S((x+sx*.28, y-.11, z-.18), (.12, .15, .085), 'frog', 0)
    lantern_on_stone(-1.05, -.55, .85); heather(1.08, .62, 2)

def turtle_sunrise_tea_stone():
    ground(2.7, 1.9)
    C((.45, .3, .26), .62, .52, .44, 'stone', 8)  # flat tea stone
    C((.45, .3, .52), .55, .55, .09, 'stone3', 8)
    C((.25, .18, .66), .13, .1, .18, 'ceramic', 7)  # teapot
    S((.25, .18, .78), (.07, .06, .05), 'teal2', 0)
    L((.36, .14, .68), (.5, .06, .74), .03, .016, 'ceramic', 5)
    for dx in (.58, .78):
        C((dx, .12, .62), .075, .05, .09, 'cream', 7)  # tea cups
    x, y = -.68, -.22  # turtle come for sunrise tea
    S((x, y, .4), (.48, .37, .29), 'shell', 1)
    S((x, y, .54), (.35, .26, .19), 'shell2', 1)
    S((x+.52, y-.08, .34), (.2, .17, .16), 'frog2', 1)
    for sx in (-1, 1):
        S((x+.6, y-.24, .42), (.038, .028, .038), 'dark', 0)
    sprout(x-.05, y, .7, .8)
    lantern_on_stone(1.08, -.58, .85); heather(-1.1, .62, 2)

def fox_dawn_map_table():
    ground(2.7, 1.9)
    B((-.2, .24, .74), (1.45, .7, .09), 'wood2', (0.16, 0, 0))  # sloped map table, blank map
    for sx in (-1, 1):
        B((-.2+sx*.6, .26, .34), (.1, .52, .66), 'darkwood')
    B((-.2, .16, .86), (1.2, .52, .035), 'canvas', (0.16, 0, 0))
    for dx, c in ((-.65, 'rose'), (-.2, 'teal2'), (.25, 'gold2')):  # plain route pins, no writing
        S((dx, .1, .95), (.055, .045, .055), c, 0)
    x, y = .88, -.32  # round fox reading the dawn road
    S((x, y, .38), (.28, .24, .33), 'fox', 0)
    S((x, y-.14, .32), (.17, .1, .23), 'cream', 0)
    S((x, y-.04, .8), (.24, .22, .22), 'fox', 0)
    C((x, y-.27, .72), .1, .028, .22, 'fox2', 6, rot=(math.pi/2, 0, 0))
    for sx in (-1, 1):
        C((x+sx*.14, y-.02, 1.04), .08, .014, .24, 'fox', 5, rot=(0, sx*.18, 0))
        S((x+sx*.09, y-.22, .86), (.038, .028, .038), 'dark', 0)
    L((x+.24, y+.1, .26), (x+.48, y-.02, .15), .11, .075, 'fox', 6)
    S((x+.5, y-.04, .15), (.11, .1, .09), 'cream', 0)
    lantern_on_stone(-1.05, -.58, .85); heather(-1.08, .64, 2)

def salamander_ember_keeper_brazier():
    ground(2.7, 1.9)
    for a in (0, 2.1, 4.2):
        L((-.4+.3*math.cos(a), .28+.22*math.sin(a), .05), (-.4+.16*math.cos(a), .28+.12*math.sin(a), .62), .035, .028, 'darkwood', 5)
    C((-.4, .28, .72), .46, .26, .3, 'copper', 8)  # ember brazier bowl
    S((-.4, .28, .9), (.3, .24, .12), 'amber', 0)
    for dx, dz in ((-.14, .98), (.05, 1.04), (.16, .96)):
        C((-.4+dx, .26, dz), .07, .012, .22, 'gold2', 5)  # little flames
    x, y, z = .68, -.26, .3  # salamander keeper of the embers
    S((x, y, z), (.44, .21, .15), 'orange', 1)
    S((x-.46, y-.04, z+.02), (.21, .18, .14), 'orange', 1)
    for sx in (-1, 1):
        S((x-.53, y-.17, z+.08), (.038, .028, .038), 'dark', 0)
        S((x-.24, y+sx*.23, z-.08), (.1, .085, .055), 'russet', 0)
        S((x+.26, y+sx*.23, z-.08), (.1, .085, .055), 'russet', 0)
    for dx in (-.18, .05, .26):
        S((x+dx, y, z+.14), (.055, .045, .042), 'gold2', 0)
    L((x+.38, y+.04, z), (x+.78, y+.22, z-.1), .075, .016, 'orange', 6)
    lantern_on_stone(1.08, -.6, .8); heather(-1.1, .62, 2)

def moss_bell_reply_chime_ladder():
    ground(2.6, 1.9)
    for sx in (-1, 1):
        L((sx*.62, .4, .05), (sx*.5, .4, 2.05), .045, .036, 'darkwood', 6)
        C((sx*.62, .4, .12), .22, .17, .18, 'stone2', 6)
    for i, z in enumerate((1.95, 1.5, 1.05, .62)):  # ladder rungs of moss bells (Quiet Chorus reply)
        L((-.58, .4, z), (.58, .4, z), .03, .03, 'wood2', 6)
        for dx in (-.32, .32):
            C((dx, .34, z-.2), .15, .065, .28, 'moss' if i % 2 else 'grass', 6)
            ring((dx, .34, z-.35), .14, .028, 'leaf', maj=6, mnr=3)
            S((dx, .34, z-.41), (.045, .045, .06), 'brass2', 0)
    lantern(0, .05, .55, .85)
    heather(-1.05, .64, 2); heather(1.05, .64, 2)

def chalk_hand_dawn_notice_easel():
    ground(2.6, 1.9)
    for sx in (-1, 1):
        L((sx*.58, .42, .05), (sx*.42, .3, 1.78), .042, .034, 'darkwood', 6)
    L((0, .62, .05), (0, .34, 1.7), .04, .032, 'darkwood', 6)
    B((0, .26, 1.12), (1.05, .07, .95), 'slate', (0.14, 0, 0))  # notice board
    B((0, .21, 1.14), (.3, .04, .34), 'chalk', (0.14, 0, .1))  # one chalk hand (Hollow Hand mark)
    for i, dx in enumerate((-.12, -.04, .04, .12)):
        h = .28 - abs(i-1.5)*.04
        B((dx, .2, 1.32+h/2), (.06, .04, h), 'chalk', (0.14, 0, dx*.8))
    B((.22, .2, 1.16), (.06, .04, .2), 'chalk', (0.14, 0, -.8))
    B((-.62, -.32, .22), (.34, .3, .3), 'wood')  # chalk box
    S((-.62, -.36, .42), (.11, .09, .07), 'chalk', 0)
    lantern_on_stone(.85, -.5, .85); heather(-1.05, .62, 2); heather(1.08, .62, 2)

def ring_of_ears_answer_token_wreath_post():
    ground(2.6, 1.9)
    C((0, .32, .2), .4, .32, .34, 'stone2', 7)
    L((0, .32, .3), (0, .32, 1.95), .055, .042, 'darkwood', 6)
    ring((0, .24, 1.62), .5, .05, 'wood2', rot=(math.pi/2, 0, 0), maj=9, mnr=3)  # seal wreath (Court mark only)
    for i in range(8):  # small ears + answer tokens around the ring
        a = i * math.tau / 8 + .2
        x, z = .46*math.cos(a), 1.62 + .46*math.sin(a)
        C((x, .17, z), .07, .016, .14, 'cream', 5, rot=(0, -a+math.pi/2, 0))
        C((x, .15, z), .032, .009, .08, 'rose2', 5, rot=(0, -a+math.pi/2, 0))
    for dx in (-.3, 0, .3):
        C((dx, .14, .78), .07, .07, .035, 'gold2', 7, rot=(math.pi/2, 0, 0))  # hanging answer tokens
        L((dx, .2, .82), (dx, .26, 1.15), .012, .012, 'rope', 4)
    lantern(0, .12, .5, .85)
    heather(-1.02, .62, 2); heather(1.02, .62, 2); puddle(.6, -.6, .34, .22)

PROPS = [('lantern_reply_mirror_post', lantern_reply_mirror_post, 'Lantern reply mirror post: brass-ringed dawn mirror on a tall post with three lit lanterns answering below'),
         ('thunder_toll_token_tray_table', thunder_toll_token_tray_table, 'Thunder toll token tray table: brass tray of plain toll tokens and a blank ledger block, lit lanterns'),
         ('dawn_rainbow_ribbon_archlet', dawn_rainbow_ribbon_archlet, 'Dawn rainbow ribbon archlet: five ribbon bands arcing between two posts with bunting and lit lanterns'),
         ('chorling_dawn_blanket_nest', chorling_dawn_blanket_nest, 'Chorling dawn blanket nest: folded blankets on a broad open stump with warm song-light resting open (never caged, no door, no bars, no roof), lit lanterns'),
         ('owl_reply_scroll_rack', owl_reply_scroll_rack, 'Owl reply scroll rack: round owl keeper beside a rack of blank tied reply scrolls, whisper chain night watch, lit lantern'),
         ('frog_dawn_dew_cup_stand', frog_dawn_dew_cup_stand, 'Frog dawn dew cup stand: round frog by a post of ceramic dew cups over a dawn puddle, whisper chain first voice, lit lantern'),
         ('turtle_sunrise_tea_stone', turtle_sunrise_tea_stone, 'Turtle sunrise tea stone: turtle come to a flat stone set with teapot and cups at sunrise, whisper chain steady link, lit lantern'),
         ('fox_dawn_map_table', fox_dawn_map_table, 'Fox dawn map table: round fox at a sloped table with a blank map and plain route pins, whisper chain runner, lit lantern'),
         ('salamander_ember_keeper_brazier', salamander_ember_keeper_brazier, 'Salamander ember keeper brazier: orange salamander tending a copper ember brazier with little flames, whisper chain warm link, lit lantern'),
         ('moss_bell_reply_chime_ladder', moss_bell_reply_chime_ladder, 'Moss bell reply chime ladder: ladder of eight moss-wrapped quiet bells in reply pairs (Quiet Chorus), lit lantern'),
         ('chalk_hand_dawn_notice_easel', chalk_hand_dawn_notice_easel, 'Chalk hand dawn notice easel: slate notice easel bearing one chalk hand with a chalk box beside it (Hollow Hand mark), lit lantern'),
         ('ring_of_ears_answer_token_wreath_post', ring_of_ears_answer_token_wreath_post, 'Ring-of-ears answer token wreath post: standing seal wreath of eight small ears with hanging answer tokens (Court of Listeners mark only), lit lantern')]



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
kit, mat = 'stormcrown_batch9', 'StormCrownBatch9Vertex'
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
    dict(kit=kit, generator='tools/build_stormcrown_batch9.py',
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
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.3, .36, .34, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.38, .44, .5, 1); sc.world = w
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
