"""Storm Crown batch 6 kit (lean): 12 cozy storm-keeper props
complementing stormcrown_story/batch2/batch3/batch4/batch5 without
duplicating those kinds. Lean batch: average <=800 tris, packed
average <=40KB target. Storm Crown thunderstorm dressing: lightning
rod garden post, Cog tool cart, Thunder Toll bowl stand, storm bell
rope pulley, charged stones. Whisper chain + cabal motifs in new
forms: fox signpost, turtle pond stones, rat tunnel door, moss bell
wind frame (Quiet Chorus), chalk hand cairn (Hollow Hand), ring-of-
ears notice ring (Court of Listeners mark only). Chorling open song
ring is an open ring, never caged. Chapter ends on a light: dawn
lantern gateposts, lit lanterns throughout. Cozy, never grim, no
species-coded villains. NEVER visual-answer open mysteries: no Bell
maker/crack, no energy source, no XII, no Listener, no wall
builder, no Chorling origins. Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_stormcrown_batch6.py -- [--sheet /abs/sheet.png]
Writes art/models/stormcrown_batch6/ (+MANIFEST.json). Pack after build:
GLTFPACK=~/workspace/studio-tools/bin/gltfpack python3 tools/pack_kit_glbs.py art/models/stormcrown_batch6
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE
vertex-colour material.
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

# ---------------- Storm Crown batch 6 kit (lean) ----------------
def lightning_rod_garden_post():
    ground(2.6, 1.9)
    C((0, .35, .18), .42, .34, .3, 'stone2', 7)
    L((0, .35, .3), (0, .35, 2.15), .045, .032, 'copper', 6)  # tall rod
    S((0, .35, 2.28), (.13, .13, .13), 'copper2', 0)  # copper ball tip
    C((0, .35, 2.48), .02, .1, .22, 'brass2', 5)  # point above ball (inverted cone tip up via r swap check in preview)
    for z in (.8, 1.35, 1.85):
        ring((0, .35, z), .16, .03, 'brass2', maj=7, mnr=3)  # insulator rings
    for x, c in ((-.72, 'sky2'), (-.45, 'gold2'), (.55, 'heather2'), (.82, 'sky')):
        C((x, -.25, .3), .17, .08, .42, c, 5)  # charged stones at the feet (plain pretty stones)
        S((x, -.38, .55), (.06, .05, .06), 'amber2', 0)
    B((.62, .45, .55), (.7, .4, .07), 'wood2')  # keeper bench seat
    for sx in (-1, 1):
        B((.62+sx*.26, .45, .28), (.09, .32, .44), 'darkwood')
    lantern_on_stone(-1.05, -.55, .85); heather(1.05, .62, 2); puddle(-.55, -.68, .34, .22)

def cog_tool_cart():
    ground(2.8, 1.9)
    B((0, .25, .72), (1.7, .78, .5), 'teal')  # cart body, Cog the Storm Tinker's spare tools
    B((0, .25, 1.02), (1.82, .88, .1), 'darkwood')
    for sx in (-1, 1):  # gear wheels facing camera
        ring((sx*.62, -.18, .42), .34, .09, 'brass', rot=(math.pi/2, 0, 0), maj=8, mnr=3)
        S((sx*.62, -.2, .42), (.11, .07, .11), 'copper2', 0)
        for k in range(4):
            a = k*math.pi/2 + .4
            B((sx*.62+.34*math.cos(a), -.18, .42+.34*math.sin(a)), (.13, .07, .13), 'brass2', (0, -a, 0))
    L((-.85, -.1, .62), (-1.25, -.42, .3), .035, .03, 'wood2', 5)  # handles
    L((.85, -.1, .62), (1.25, -.42, .3), .035, .03, 'wood2', 5)
    for x, c in ((-.5, 'copper2'), (-.12, 'brass2'), (.28, 'slate2')):  # tools poking up
        L((x, .25, 1.05), (x+.12, .18, 1.5), .028, .02, 'wood', 5)
        B((x+.15, .16, 1.56), (.2, .07, .12), c, (0, 0, .5))
    ring((.68, .3, 1.28), .19, .045, 'copper', rot=(math.pi/2, 0, 0), maj=8, mnr=3)  # spare gear
    C((-.68, .32, 1.22), .16, .13, .3, 'ceramic', 6)  # oil jar
    lantern(.95, -.45, .78, .8); heather(-1.12, .62, 2)

def thunder_toll_bowl_stand():
    ground(2.6, 1.9)
    C((0, .3, .2), .55, .44, .34, 'stone2', 7)  # plinth
    L((0, .3, .35), (0, .3, .95), .09, .07, 'darkwood', 6)
    C((0, .3, 1.12), .62, .3, .34, 'brass', 8)  # wide offering bowl (Thunder Toll, plain neighbourly toll)
    ring((0, .3, 1.3), .6, .045, 'brass2', maj=8, mnr=3)
    for x, c in ((-.3, 'gold2'), (0, 'sky2'), (.3, 'rose2'), (-.15, 'heather2'), (.16, 'cream')):
        S((x, .22, 1.34), (.12, .1, .08), c, 0)  # smooth toll stones in bowl
    for sx in (-1, 1):  # two small storm bells flanking, clappers still
        L((sx*.88, .35, .05), (sx*.88, .35, 1.15), .04, .035, 'darkwood', 6)
        C((sx*.88, .3, 1.32), .26, .11, .44, 'brass2', 7)
        S((sx*.88, .3, 1.06), (.07, .07, .08), 'copper', 0)
        C((sx*.88, .35, .12), .2, .15, .18, 'stone2', 6)
    bunting((-.88, .26, 1.5), (.88, .26, 1.5), 4)
    lantern_on_stone(0, -.62, .9); heather(-1.1, .62, 2); puddle(.78, -.62, .32, .2)

def fox_whisper_signpost():
    ground(2.6, 1.9)
    L((-.35, .35, .05), (-.35, .35, 1.95), .055, .045, 'darkwood', 6)
    C((-.35, .35, .14), .3, .23, .22, 'stone2', 6)
    for z, dx, c in ((1.72, .42, 'wood2'), (1.32, -.4, 'teal2'), (.94, .38, 'rose2')):
        B((-.35+dx, .3, z), (.95, .07, .26), c, (0, 0, .06 if dx > 0 else -.06))  # blank direction boards
        C((-.35+dx+(.58 if dx > 0 else -.58), .3, z), .13, .02, .26, c, 4, rot=(0, math.pi/2 if dx > 0 else -math.pi/2, 0))
    # round fox sitting at the foot, whisper chain's next runner
    x, y = .62, -.28
    S((x, y, .4), (.3, .26, .35), 'fox', 0)
    S((x, y-.16, .34), (.19, .11, .25), 'cream', 0)
    S((x, y-.05, .84), (.26, .24, .24), 'fox', 0)
    C((x, y-.3, .76), .11, .03, .24, 'fox2', 6, rot=(math.pi/2, 0, 0))
    S((x, y-.42, .76), (.045, .04, .045), 'dark', 0)
    for sx in (-1, 1):
        C((x+sx*.15, y-.02, 1.1), .09, .015, .26, 'fox', 5, rot=(0, sx*.18, 0))
        S((x+sx*.1, y-.24, .9), (.04, .03, .04), 'dark', 0)
        S((x+sx*.2, y-.2, .13), (.11, .14, .08), 'fox', 0)
    L((x+.26, y+.12, .28), (x+.55, y-.02, .16), .12, .08, 'fox', 6)
    S((x+.58, y-.05, .16), (.12, .11, .1), 'cream', 0)
    lantern(-.35, .12, 2.18, .75); heather(-1.08, .6, 2); tuft(1.05, .55, .9)

def turtle_whisper_pond_stones():
    ground(2.8, 1.9)
    o = C((0, .15, .15), 1.05, .98, .07, 'puddle', 7)  # shallow pond
    o.scale = (1, .66, 1); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    ring((.62, -.05, .2), .18, .015, 'puddle2', maj=7, mnr=3)
    for x, z in ((-.85, .24), (-.3, .3), (.35, .26), (.9, .22)):
        C((x, -.42, z), .3, .25, .16, 'stone3', 6)  # stepping stones
    # turtle basking mid-pond, whisper chain's slow steady link
    S((-.1, .28, .5), (.78, .56, .4), 'shell', 1)
    S((-.1, .28, .66), (.56, .4, .28), 'shell2', 1)
    for dx, dy in ((-.38, .12), (.22, .42)):
        B((dx, dy, .88), (.32, .28, .05), 'moss', (0, 0, dx))
    S((-.92, -.08, .46), (.32, .28, .26), 'frog2', 1)  # head
    for sx in (-1, 1):
        S((-.92+sx*.13, -.33, .56), (.05, .035, .05), 'dark', 0)
        S((-.55, -.28, .24), (.17, .15, .13), 'frog2', 0) if sx < 0 else S((.38, -.28, .24), (.17, .15, .13), 'frog2', 0)
    sprout(.15, .3, .92, 1.1)  # sprout growing on shell
    for x in (-1.12, 1.12):
        L((x, .62, .1), (x+.05, .62, .72), .02, .008, 'moss', 4)
        S((x+.06, .62, .78), (.04, .04, .07), 'bark', 0)
    lantern_on_stone(1.08, -.58, .85); heather(-1.12, -.5, 2)

def rat_whisper_tunnel_door():
    ground(2.7, 1.9)
    S((-.2, .45, .52), (1.0, .6, .52), 'grass', 0)  # grass mound
    S((-.2, .5, .68), (.76, .46, .38), 'grass2', 0)
    C((-.2, -.02, .5), .4, .4, .28, 'wood2', 8, rot=(math.pi/2, 0, 0))  # round tunnel door, ajar-friendly
    ring((-.2, -.15, .5), .4, .055, 'darkwood', rot=(math.pi/2, 0, 0), maj=8, mnr=3)
    S((.08, -.2, .5), (.055, .045, .055), 'brass2', 0)  # knob
    B((-.2, -.18, .78), (.34, .04, .2), 'cream')  # blank name plate
    for x in (-.55, -.2, .15):
        C((x, -.55, .14), .26, .22, .08, 'stone3', 6)  # path stones
    # little rat with a letter, whisper chain carrier at the door
    x, y, z = .8, -.42, .44
    S((x, y, z), (.4, .27, .27), 'slate2', 1)
    S((x-.4, y-.04, z+.06), (.21, .18, .18), 'slate2', 1)
    C((x-.52, y-.06, z+.01), .075, .016, .2, 'pink', 5, rot=(0, math.pi/2, 0))
    for sx in (-1, 1):
        S((x-.36, y+sx*.11, z+.2), (.08, .04, .08), 'pink', 0)
    S((x-.46, y-.14, z+.1), (.035, .03, .035), 'dark', 0)
    L((x+.25, y+.07, z-.04), (x+.56, y+.26, z-.2), .032, .011, 'pink', 5)
    B((x-.28, y-.24, z-.12), (.36, .03, .24), 'cream', (0, 0, .18))  # letter carried
    lantern_on_stone(-1.1, -.55, .85); heather(.95, .62, 2); tuft(-1.05, .55, .9)

def moss_bell_wind_frame():
    ground(2.7, 1.9)
    for sx in (-1, 1):
        L((sx*.95, .35, .05), (sx*.95, .35, 1.95), .05, .042, 'darkwood', 6)
        C((sx*.95, .35, .13), .22, .17, .2, 'stone2', 6)
        S((sx*.95, .3, 1.62), (.15, .12, .14), 'moss', 0)
    L((-1.0, .35, 1.9), (1.0, .35, 1.9), .04, .04, 'wood2', 6)
    for i, x in enumerate((-.62, 0, .62)):  # moss bells hanging to ring soft in wind (Quiet Chorus)
        L((x, .33, 1.9), (x, .33, 1.62), .014, .014, 'rope', 4)
        C((x, .3, 1.34), .27, .11, .5, 'moss' if i % 2 else 'grass', 7)
        ring((x, .3, 1.13), .25, .045, 'leaf', maj=7, mnr=3)
        S((x, .3, 1.04), (.07, .07, .09), 'brass2', 0)
        S((x-.14, .16, 1.5), (.09, .07, .08), 'heather2', 0)
    B((0, -.3, .3), (1.15, .45, .09), 'wood2')  # listening bench
    for sx in (-1, 1):
        B((sx*.44, -.3, .14), (.1, .36, .24), 'darkwood')
    lantern_on_stone(-1.12, -.55, .85); heather(1.12, .6, 2); puddle(.62, -.68, .34, .22)

def chalk_hand_storm_cairn():
    ground(2.6, 1.9)
    for z, r, c in ((.28, .62, 'stone2'), (.68, .5, 'stone'), (1.02, .38, 'stone3')):
        C((0, .32, z), r, r-.08, .36, c, 7)  # stacked cairn stones
    B((0, -.08, .72), (.72, .14, .78), 'slate')  # flat face stone toward camera
    # one chalk hand pressed on the face (Hollow Hand mark, plain chalk)
    cx, cz, s = 0, .66, 1.05
    B((cx, -.17, cz), (.34*s, .05, .4*s), 'chalk', (0, 0, .1))
    for i, dx in enumerate((-.15, -.05, .05, .15)):
        h = (.34 - abs(i-1.5)*.05) * s
        B((cx+dx*s, -.17, cz+.2*s+h/2), (.07*s, .05, h), 'chalk', (0, 0, dx*.8))
    B((cx+.25*s, -.17, cz+.02), (.07*s, .05, .26*s), 'chalk', (0, 0, -.8))
    S((0, .32, 1.32), (.16, .14, .13), 'moss', 0)  # moss cap
    for sx in (-1, 1):
        S((sx*.72, .15, .24), (.28, .2, .2), 'moss', 0)
        C((sx*.95, -.4, .2), .2, .16, .26, 'stone3', 6)
    lantern_on_stone(-1.05, -.55, .85); heather(1.08, .58, 2); puddle(.55, -.68, .34, .22)

def ring_of_ears_notice_ring():
    ground(2.6, 1.9)
    for sx in (-1, 1):
        C((sx*.62, .35, .2), .3, .24, .34, 'stone2', 6)  # stone feet
        L((sx*.62, .35, .35), (sx*.45, .35, 1.05), .04, .035, 'darkwood', 6)
    ring((0, .3, 1.55), .66, .06, 'wood2', rot=(math.pi/2, 0, 0), maj=9, mnr=3)  # standing seal ring
    ring((0, .24, 1.55), .52, .035, 'brass2', rot=(math.pi/2, 0, 0), maj=9, mnr=3)
    for i in range(8):  # little ears around the ring (Court of Listeners mark only)
        a = i * math.tau / 8 + .2
        x, z = .59*math.cos(a), 1.55 + .59*math.sin(a)
        C((x, .2, z), .085, .02, .17, 'cream', 5, rot=(0, -a+math.pi/2, 0))
        C((x, .16, z), .04, .01, .1, 'rose2', 5, rot=(0, -a+math.pi/2, 0))
    B((0, .26, 1.5), (.52, .04, .4), 'cream')  # blank notice in the ring, nothing written
    S((0, .2, 1.82), (.07, .05, .07), 'gold2', 0)  # pin
    lantern_on_stone(.98, -.55, .85); heather(-1.02, .58, 2); puddle(-.55, -.62, .36, .24)

def chorling_open_song_ring():
    ground(2.6, 1.9)
    C((0, .3, .32), .52, .44, .56, 'bark', 7)  # broad stump
    C((0, .3, .63), .46, .46, .08, 'pale', 7)  # cut top
    ring((0, .26, 1.5), .62, .055, 'wood2', rot=(math.pi/2, 0, 0), maj=8, mnr=3)  # open ring, never caged
    for sx in (-1, 1):
        L((sx*.4, .3, .62), (sx*.55, .3, 1.25), .035, .03, 'bark', 5)  # branch supports
        S((sx*.58, .3, 1.32), (.14, .11, .11), 'leaf', 0)
    for i in range(5):
        a = math.pi * (0.15 + i*0.175)
        B((.62*math.cos(a), .2, 1.5+.62*math.sin(a)), (.09, .06, .09),
          ('rose', 'gold2', 'teal2', 'cream', 'heather2')[i], (0, 0, a))
    S((0, .2, 1.08), (.17, .14, .2), 'amber', 0)  # warm song-light resting in ring
    S((0, .14, 1.13), (.1, .07, .12), 'amber2', 0)
    B((0, .28, .88), (.52, .32, .07), 'cushion')
    for x, c in ((-.85, 'rose'), (.85, 'gold2')):
        sprout(x, -.4, .12, 1.0); S((x, -.42, .48), (.11, .09, .1), c, 0)
    lantern_on_stone(1.02, -.55, .85); heather(-1.05, .58, 2); puddle(-.6, -.66, .34, .22)

def dawn_lantern_gateposts():
    ground(2.8, 1.9)
    for sx in (-1, 1):  # twin gateposts, chapter ends on a light (twice, answering)
        C((sx*.92, .3, .22), .34, .27, .38, 'stone2', 7)
        L((sx*.92, .3, .4), (sx*.92, .3, 1.55), .055, .045, 'darkwood', 6)
        lantern(sx*.92, .3, 1.88, 1.15)
        ring((sx*.92, .3, 2.32), .12, .028, 'brass2', maj=7, mnr=3)
    bunting((-.92, .2, 1.62), (.92, .2, 1.62), 5)
    for x in (-.5, 0, .5):
        C((x, -.18, .14), .3, .26, .08, 'stone3', 6)  # stepping stones through the gate
    for sx in (-1, 1):
        heather(sx*1.18, .68, 2)
    puddle(.72, -.68, .32, .2); tuft(-.72, -.6, .9)

def storm_bell_rope_pulley():
    ground(2.7, 1.9)
    for sx in (-1, 1):
        L((sx*.9, .35, .05), (sx*.9, .35, 2.0), .055, .045, 'darkwood', 6)
        C((sx*.9, .35, .13), .23, .18, .2, 'stone2', 6)
    L((-0.98, .35, 1.96), (.98, .35, 1.96), .045, .045, 'wood2', 6)  # cross beam
    ring((0, .3, 1.82), .17, .04, 'brass', rot=(math.pi/2, 0, 0), maj=8, mnr=3)  # pulley wheel
    S((0, .24, 1.82), (.07, .05, .07), 'copper2', 0)
    L((-.14, .28, 1.82), (-.3, .2, .95), .016, .016, 'rope', 4)  # rope to bell
    L((.14, .28, 1.82), (.62, .18, .55), .016, .016, 'rope', 4)  # rope to hand coil
    C((-.32, .22, .78), .34, .14, .52, 'brass2', 8)  # storm bell hanging clear
    ring((-.32, .22, .55), .32, .045, 'brass', maj=8, mnr=3)
    S((-.32, .22, .44), (.08, .08, .1), 'copper', 0)  # clapper
    ring((.68, .12, .42), .2, .045, 'rope', rot=(math.pi/2, 0, 0), maj=7, mnr=3)  # rope coil
    B((.68, .3, .18), (.55, .42, .2), 'wood')  # crate under coil
    lantern_on_stone(-1.12, -.55, .85); heather(1.12, .6, 2); puddle(.3, -.68, .36, .24)

PROPS = [('lightning_rod_garden_post', lightning_rod_garden_post, 'Lightning rod garden post: tall copper rod with ball tip and insulator rings over charged stones and a keeper bench, lit lantern'),
         ('cog_tool_cart', cog_tool_cart, 'Cog tool cart: teal tinker cart on brass gear wheels with tools, spare gear and oil jar (Cog the Storm Tinker), lit lantern'),
         ('thunder_toll_bowl_stand', thunder_toll_bowl_stand, 'Thunder Toll bowl stand: wide brass toll bowl of smooth stones on a plinth between two small storm bells, bunting, lit lantern'),
         ('fox_whisper_signpost', fox_whisper_signpost, 'Fox whisper signpost: blank direction boards on a post with a round fox sitting at its foot ready to run a whisper on, lit lantern'),
         ('turtle_whisper_pond_stones', turtle_whisper_pond_stones, 'Turtle whisper pond stones: friendly turtle basking in a shallow pond with stepping stones, reeds and a sprout on its shell, lit lantern'),
         ('rat_whisper_tunnel_door', rat_whisper_tunnel_door, 'Rat whisper tunnel door: round wooden door in a grass mound with path stones and a little rat carrying a letter, lit lantern'),
         ('moss_bell_wind_frame', moss_bell_wind_frame, 'Moss bell wind frame: three moss-wrapped quiet bells hanging in a wooden frame over a listening bench (Quiet Chorus), lit lantern'),
         ('chalk_hand_storm_cairn', chalk_hand_storm_cairn, 'Chalk hand storm cairn: stacked stone cairn with a flat face bearing one chalk hand (Hollow Hand mark), moss cap, lit lantern'),
         ('ring_of_ears_notice_ring', ring_of_ears_notice_ring, 'Ring-of-ears notice ring: standing wooden seal ring of eight small ears holding a blank notice (Court of Listeners mark only), lit lantern'),
         ('chorling_open_song_ring', chorling_open_song_ring, 'Chorling open song ring: open wooden ring on a broad stump with cushion and warm song-light resting in it (never caged, no door, no bars), lit lantern'),
         ('dawn_lantern_gateposts', dawn_lantern_gateposts, 'Dawn lantern gateposts: twin lit lantern gateposts with bunting and stepping stones through the gate (chapter ends on a light)'),
         ('storm_bell_rope_pulley', storm_bell_rope_pulley, 'Storm bell rope pulley: storm bell hanging from a pulley frame with rope coil on a crate, lit lantern')]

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
kit, mat = 'stormcrown_batch6', 'StormCrownBatch6Vertex'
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
assert avg <= 800, ('lean avg', avg)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_stormcrown_batch6.py',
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
