"""Willowmere interiors kit batch 1: area-specific interior props for the
turtle reed/shell/marsh-trade rooms willow_reedmarket, willow_archive,
willow_row_reed, willow_row_heron, willow_quay_hut, willow_sedge_kiosk.
Weather is fixed per region; NO player weather bells. Blank plaques/labels
only (no text/numerals), no mystery answers, cozy, lantern-light motif.
Run: blender --background --factory-startup --python tools/build_willowmere_interiors.py -- [--sheet /abs/sheet.png]
Writes art/models/willowmere_interiors/ (+MANIFEST.json). Z up, -Y faces
game camera, pivot base centre, metres, interior scale (<=2.2m tall),
one mesh + ONE vertex-colour material (COLOR_0 only).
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
random.seed(1218)
PAL = dict(reed='7a9a4e', reed2='a8c46a', reeddark='4e6e38', sedge='5c8a5e',
           shell='efe3c2', shell2='d9c08e', amber='e8a84e', amber2='ffe2a0',
           teal='2e6e6a', teal2='4a9a92', marsh='3a7a72', wetwood='6a4e30',
           darkwood='4a3620', wood='8a6a42', cream='fff3d0', paper='fff8e6',
           lily='f2a8c0', lily2='e88aa8', leaf='4a7a3c', moss='6a9a4c',
           stone='9a948a', stone2='76705f', brass='b08a4c', iron='4a4f58',
           clay='b8704a', clay2='96563a', water='7fb8c9', rope='c8a878',
           straw='e3c46a', berry='7a4a6a', white='fdf6ec', russet='c96a3a')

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

def C(p, r1, r2, h, c, n=8, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cone_add(vertices=n, radius1=r1, radius2=r2, depth=h, location=p, rotation=rot)
    return paint(bpy.context.object, c)

def S(p, s, c, detail=0):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=detail, radius=1, location=p)
    o = bpy.context.object; o.scale = s
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return paint(o, c)

def L(a, b, r1, r2, c, n=6):
    a, b = Vector(a), Vector(b); d = b - a
    o = C((a+b)/2, r1, r2, d.length, c, n)
    o.rotation_euler = d.to_track_quat('Z', 'Y').to_euler()
    return o

def ring(p, r, t, c, rot=(0, 0, 0), maj=12, mnr=3):
    bpy.ops.mesh.primitive_torus_add(location=p, rotation=rot, major_radius=r, minor_radius=t,
                                     major_segments=maj, minor_segments=mnr)
    return paint(bpy.context.object, c)

# ---- shared willowmere helpers ----
def lantern(x, y, z, s=1.0):
    C((x, y, z+.26*s), .17*s, .08*s, .15*s, 'shell2', 6)
    S((x, y, z), (.15*s, .13*s, .18*s), 'amber2', 0)
    C((x, y, z-.24*s), .13*s, .1*s, .09*s, 'darkwood', 6)
    for sx in (-1, 1):
        L((x+sx*.14*s, y, z-.2*s), (x+sx*.14*s, y, z+.2*s), .016*s, .016*s, 'brass', 4)

def jar(x, y, z, c='teal', s=1.0):
    C((x, y, z+.12*s), .08*s, .07*s, .24*s, c, 7)
    C((x, y, z+.26*s), .085*s, .085*s, .04*s, 'shell', 7)
    B((x, y-.075*s, z+.12*s), (.09*s, .014, .11*s), 'paper')  # blank label

def basket(x, y, z, r=.3, h=.42, fill=None):
    C((x, y, z+h/2), r*.78, r, h, 'reed', 9)
    ring((x, y, z+h), r, .028, 'reeddark', maj=10, mnr=2)
    ring((x, y, z+h*.45), r*.9, .02, 'straw', maj=10, mnr=2)
    if fill:
        for i, (dx, dy) in enumerate(((-.12, -.06), (.1, .08), (.02, -.13))):
            S((x+dx, y+dy, z+h+.05), (.1, .09, .08), fill if i % 2 == 0 else 'lily', 0)

def reed_bundle(x, y, z, h=1.1, lean=0.0):
    for i, dx in enumerate((-.07, 0, .07)):
        L((x+dx, y, z), (x+dx+lean, y, z+h), .022, .014, 'reed' if i % 2 else 'reed2', 5)
        C((x+dx+lean, y, z+h+.09), .035, .02, .18, 'straw', 6)  # cattail head

def shell_disc(x, y, z, r=.22, c='shell', rot=(math.radians(90), 0, 0)):
    o = C((x, y, z), r, r*.92, .05, c, 10, rot)
    return o

def tablet(x, y, z, c='shell', w=.34, h=.44, lean=-.18):
    B((x, y, z+h/2), (w, .045, h), c, (lean, 0, 0))
    B((x, y-.035, z+h/2), (w*.72, .015, h*.7), 'paper', (lean, 0, 0))  # blank face

def lily(x, y, z, s=1.0):
    for i in range(5):
        a = i*math.tau/5
        S((x+.09*s*math.cos(a), y+.09*s*math.sin(a), z+.05*s), (.09*s, .06*s, .05*s), 'lily', 0)
    S((x, y, z+.08*s), (.055*s,)*3, 'amber', 0)

def stool(x, y, z, c='teal'):
    C((x, y, z+.44), .27, .27, .08, 'wetwood', 9)
    C((x, y, z+.5), .24, .24, .05, c, 9)
    for i in range(3):
        a = i*math.tau/3 + .4
        L((x+.17*math.cos(a), y+.17*math.sin(a), z+.42),
          (x+.22*math.cos(a), y+.22*math.sin(a), z), .032, .028, 'darkwood', 5)

# ---- 12 props ----
def reed_woven_counter():
    # willow_reedmarket: woven-reed front counter, shell inlay, stocked top
    B((0, .1, .5), (2.2, .62, .92), 'wetwood')
    for i, x in enumerate([-.9 + .225*k for k in range(9)]):  # woven verticals
        B((x, -.22, .5), (.1, .03, .8), 'reed' if i % 2 else 'reed2')
    for z in (.28, .5, .72):
        B((0, -.235, z), (2.05, .025, .07), 'reeddark')
    B((0, .08, 1.0), (2.36, .78, .09), 'shell2')               # shell-cream top
    B((0, -.3, 1.02), (2.36, .05, .05), 'brass')
    for sx in (-1, 1):
        shell_disc(sx*.72, -.26, .5, .17, 'shell')
        S((sx*.72, -.3, .5), (.06, .03, .06), 'amber', 0)
    jar(-.85, .18, 1.05, 'teal'); jar(-.6, .22, 1.05, 'clay', .9)
    basket(.62, .12, 1.05, .26, .3, 'lily2')
    B((-.05, -.08, 1.08), (.5, .34, .035), 'paper', (0, 0, .08))  # blank ledger
    B((-.05, -.08, 1.065), (.54, .38, .02), 'berry', (0, 0, .08))
    lantern(1.02, -.05, 1.42, .8)
    L((1.02, -.05, 1.05), (1.02, -.05, 1.2), .028, .025, 'darkwood', 5)
    reed_bundle(-1.25, .3, 0, 1.25, .1)
    basket(-1.2, -.25, 0, .3, .45, 'reed2')

def shell_tablet_shelf():
    # willow_archive: tall shelf of blank shell tablets + scroll tubes
    for sx in (-1, 1):
        B((sx*.85, .05, 1.0), (.09, .42, 2.0), 'darkwood')
    B((0, .24, 1.0), (1.78, .05, 2.0), 'wetwood')              # back
    B((0, .05, 2.04), (1.9, .5, .09), 'shell2')
    shell_disc(0, -.16, 2.04, .16, 'shell')
    for si, z in enumerate((.12, .62, 1.12, 1.58)):
        B((0, .05, z), (1.78, .44, .06), 'wood')
        if si % 2 == 0:
            for i, x in enumerate((-.62, -.22, .2, .6)):
                tablet(x, .02, z+.04, ('shell', 'shell2', 'cream', 'shell')[(i+si) % 4],
                       .32, .4 if si == 0 else .36)
        else:
            for i, x in enumerate((-.6, -.2, .22, .62)):       # scroll tubes
                C((x, .0, z+.16), .09, .09, .5, ('teal', 'clay', 'reeddark', 'berry')[i],
                  7, (math.radians(90), 0, 0))
                ring((x, -.24, z+.16), .09, .018, 'brass', maj=8, mnr=2)
            jar(.78, .05, z+.03, 'amber', .8)
    lantern(-1.08, -.25, .55, .85)
    L((-1.08, -.25, 0), (-1.08, -.25, .34), .03, .027, 'darkwood', 5)
    basket(1.12, -.2, 0, .28, .4, 'paper')

def marsh_tea_hearth():
    # willow_reedmarket / willow_row_reed: low clay hearth, kettle, tea things
    C((0, .12, .3), .72, .58, .6, 'clay', 10)
    ring((0, .12, .62), .6, .06, 'clay2', maj=11, mnr=2)
    C((0, .12, .6), .5, .5, .06, 'darkwood', 10)
    for i in range(5):                                          # fire glow coals
        a = i*1.35
        S((.24*math.cos(a), .12+.24*math.sin(a), .66), (.11, .1, .08),
          'amber' if i % 2 else 'russet', 0)
    B((0, -.48, .3), (.44, .06, .36), 'iron')                   # fire mouth
    S((0, -.52, .3), (.15, .03, .12), 'amber2', 0)
    # kettle on a tripod over the coals
    for i in range(3):
        a = i*math.tau/3 + .5
        L((.42*math.cos(a), .12+.42*math.sin(a), .58), (0, .12, 1.42), .026, .022, 'iron', 5)
    S((0, .12, 1.02), (.3, .27, .26), 'teal', 0)
    C((0, .12, 1.28), .13, .09, .1, 'brass', 7)
    L((.24, .12, 1.08), (.48, .12, 1.24), .045, .03, 'teal', 6)  # spout
    ring((0, .12, 1.34), .2, .022, 'iron', maj=9, mnr=2)
    # tea tray + cups + jars beside
    B((.95, -.3, .3), (.7, .5, .06), 'wetwood')
    for sx in (-1, 1):
        B((.95+sx*.3, -.3, .15), (.07, .42, .3), 'darkwood')
    for i, (dx, dy) in enumerate(((-.18, -.1), (.14, .08), (.2, -.16))):
        C((.95+dx, -.3+dy, .39), .065, .05, .11, ('shell', 'lily', 'teal2')[i], 7)
    jar(.78, .28, 0, 'reeddark'); jar(1.05, .3, 0, 'amber', .9)
    stool(-.95, -.42, 0, 'lily2')
    reed_bundle(-1.15, .38, 0, 1.0, -.08)

def turtle_shell_bed_nook():
    # willow_row_reed / willow_quay_hut: bed under a great curved shell canopy
    B((0, .05, .22), (2.1, 1.05, .34), 'wetwood')               # frame
    B((0, .05, .44), (1.98, .95, .16), 'cream')                 # mattress
    B((.28, .05, .55), (1.35, .98, .09), 'teal')                # marsh quilt
    for i, x in enumerate((-.15, .28, .7)):
        B((x, .05, .6), (.3, .9, .03), ('reed2', 'lily', 'amber2')[i])
    S((-.78, .05, .58), (.3, .36, .13), 'shell', 0)             # pillow
    # shell canopy: flattened dome segments over head half
    S((-.55, .12, 1.05), (.85, .62, .72), 'shell2', 1)
    S((-.55, .12, 1.12), (.72, .52, .6), 'shell', 1)
    for i, dx in enumerate((-.35, 0, .35)):                     # shell scute ridges
        ring((-.55+dx, .12, 1.32-abs(dx)*.35), .3-abs(dx)*.18, .035, 'amber',
             (0, math.radians(90), 0), maj=10, mnr=2)
    for sx in (-1, 1):
        L((-.55+sx*.78, .45, 0), (-.55+sx*.7, .4, .85), .045, .04, 'darkwood', 6)
    lantern(.95, -.62, .62, .8)
    L((.95, -.62, 0), (.95, -.62, .4), .03, .027, 'darkwood', 5)
    B((.55, -.72, .06), (1.1, .4, .04), 'reed')                 # bedside mat
    B((.4, -.72, .09), (.5, .3, .03), 'lily')
    jar(-1.15, -.5, 0, 'teal', .9)

def reed_basket_stack():
    # willow_sedge_kiosk / willow_reedmarket: stacked woven baskets, goods
    basket(-.45, .1, 0, .42, .55, 'reed2')
    basket(-.4, .08, .56, .36, .48, 'lily2')
    basket(-.42, .1, 1.05, .3, .4, 'amber')
    basket(.55, -.05, 0, .38, .5, 'teal2')
    basket(.6, .3, 0, .3, .42, None)
    reed_bundle(.62, .32, .4, .95, .12)
    for i, (x, y) in enumerate(((.15, -.55), (.5, -.6), (-.2, -.58))):
        S((x, y, .12), (.16, .14, .12), ('clay', 'shell', 'reeddark')[i], 0)  # gourds
        C((x, y, .27), .035, .05, .1, 'reeddark', 6)
    B((-.95, -.45, .35), (.06, .5, .7), 'wetwood', (0, 0, .1))  # leaning blank board
    B((-.98, -.45, .38), (.03, .38, .52), 'paper', (0, 0, .1))
    lantern(.98, -.5, .5, .75)
    L((.98, -.5, 0), (.98, -.5, .3), .028, .025, 'darkwood', 5)

def quay_ledger_desk():
    # willow_quay_hut: keeper's desk, blank ledger, tide shells, lantern
    B((0, .05, .82), (1.9, .8, .08), 'wetwood')
    B((0, -.32, .45), (1.7, .05, .62), 'teal')                  # front panel
    for i, x in enumerate((-.6, 0, .6)):
        shell_disc(x, -.36, .45, .15, 'shell')
    for sx in (-1, 1):
        B((sx*.85, .05, .4), (.1, .7, .8), 'darkwood')
    B((.62, .05, .55), (.5, .62, .42), 'wood')                  # drawer block
    B((.62, -.28, .62), (.4, .03, .16), 'shell2')
    S((.62, -.31, .62), (.04, .03, .04), 'brass', 0)
    B((-.35, -.05, .9), (.72, .5, .04), 'paper', (0, 0, -.06))  # open blank ledger
    B((-.35, -.05, .875), (.78, .56, .025), 'berry', (0, 0, -.06))
    B((-.35, -.05, .925), (.03, .48, .02), 'shell2', (0, 0, -.06))
    L((-.05, -.28, .92), (.18, -.42, .94), .018, .014, 'reeddark', 5)  # reed pen
    for i, x in enumerate((.28, .48, .68)):                     # tide-marker shells (blank)
        shell_disc(x, .28, .95, .11, ('shell', 'lily', 'amber2')[i],
                   (math.radians(70), 0, 0))
    jar(-.82, .28, .86, 'teal', .9)
    lantern(.85, -.18, 1.22, .8)
    L((.85, -.18, .86), (.85, -.18, 1.02), .026, .024, 'darkwood', 5)
    stool(-.3, -.85, 0, 'reed2')
    basket(-1.18, .25, 0, .28, .42, 'paper')                    # letter basket

def sedge_seed_cabinet():
    # willow_sedge_kiosk: pigeonhole seed cabinet, blank labels, seed jars
    B((0, .08, .95), (1.8, .44, 1.9), 'wetwood')
    B((0, -.15, .95), (1.66, .03, 1.76), 'reeddark')            # recessed face
    cols = ('teal', 'clay', 'amber', 'reed', 'lily2', 'berry')
    for r in range(4):
        z = .32 + r*.44
        B((0, -.16, z-.2), (1.7, .04, .05), 'wood')
        for cix in range(4):
            x = -.63 + cix*.42
            B((x-.2, -.16, z), (.04, .04, .4), 'wood')
            C((x, -.2, z-.02), .1, .085, .3, cols[(r*4+cix) % 6], 7)
            B((x, -.29, z-.02), (.11, .014, .13), 'paper')  # blank label
    B((0, .05, 1.95), (1.94, .54, .09), 'shell2')
    for i, x in enumerate((-.6, 0, .6)):                        # shell crest discs
        shell_disc(x, -.2, 1.95, .13, ('shell', 'lily', 'amber2')[i])
    B((0, -.2, .1), (1.7, .3, .14), 'darkwood')                 # plinth drawer
    S((0, -.37, .1), (.045, .03, .045), 'brass', 0)
    basket(-1.15, -.25, 0, .3, .45, 'straw')
    stool(1.15, -.35, 0, 'teal2')

def heron_feather_screen():
    # willow_row_heron: folding screen, heron-feather panels (abstract, blank)
    panels = [(-.78, .12, .5), (0, -.05, 0.0), (.78, .12, -.5)]
    for px, py, yaw in panels:
        B((px, py, .95), (.78, .05, 1.9), 'wetwood', (0, 0, yaw))
        B((px, py-.035, .95), (.64, .02, 1.72), 'cream', (0, 0, yaw))
        # feather motif: central quill + barbs, abstract shapes only
        ca, sa = math.cos(yaw), math.sin(yaw)
        def pt(dx, dz):
            return (px + dx*ca, py - .06 - dx*sa, dz)
        L(pt(0, .35), pt(0, 1.62), .02, .012, 'teal', 5)
        for k in range(5):
            z = .58 + k*.21; w = .24 - abs(k-2)*.04
            L(pt(0, z), pt(-w, z+.16), .014, .008, 'teal2' if k % 2 else 'marsh', 4)
            L(pt(0, z), pt(w, z+.16), .014, .008, 'marsh' if k % 2 else 'teal2', 4)
        S(pt(0, 1.7), (.07, .03, .1), 'lily', 0)
    for x in (-.42, .42):
        C((x, .02, 1.86), .035, .035, .12, 'brass', 6)
    lantern(0, -.72, .55, .85)
    L((0, -.72, 0), (0, -.72, .34), .03, .027, 'darkwood', 5)
    basket(-1.25, -.4, 0, .27, .4, 'lily2')
    stool(1.28, -.45, 0, 'lily')

def lily_lantern_stand():
    # any willow room: lily-pad lantern stand, basin, blooms
    C((0, 0, .09), .55, .45, .18, 'clay', 10)                   # basin
    C((0, 0, .19), .47, .47, .03, 'water', 10)
    for i, (x, y) in enumerate(((-.28, -.15), (.3, .12), (.05, -.32))):
        o = C((x, y, .22), .17, .17, .025, 'leaf' if i % 2 else 'moss', 9)
        o.scale = (1, .85, 1)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    lily(-.28, -.15, .24, .9); lily(.3, .12, .24, .75)
    L((0, .18, .15), (.06, .14, 1.5), .045, .036, 'reeddark', 7)  # reed stem post
    L((.06, .14, 1.5), (-.3, -.05, 1.72), .03, .024, 'reeddark', 6)
    lantern(-.34, -.08, 1.38, 1.05)
    L((-.32, -.06, 1.7), (-.34, -.08, 1.66), .014, .014, 'rope', 4)
    lantern(.42, -.3, .62, .8)
    L((.42, -.3, .1), (.42, -.3, .42), .028, .025, 'darkwood', 5)
    reed_bundle(-.62, .3, 0, 1.15, -.1)
    S((.62, .35, .14), (.2, .16, .13), 'stone', 0)
    S((-.55, -.42, .1), (.15, .12, .09), 'stone2', 0)

def woven_reed_rug_set():
    # floor dressing: layered woven rugs + cushions + low tea tray
    B((0, 0, .025), (2.3, 1.6, .05), 'reed')
    B((0, 0, .055), (2.05, 1.38, .02), 'reed2')
    for i, x in enumerate((-.8, -.4, 0, .4, .8)):
        B((x, 0, .07), (.16, 1.38, .015), ('teal', 'lily', 'amber2', 'marsh', 'berry')[i])
    B((.15, .05, .085), (1.15, .8, .02), 'cream', (0, 0, .12))
    B((.15, .05, .1), (.95, .62, .015), 'teal2', (0, 0, .12))
    for i, (x, y, c) in enumerate(((-.85, -.55, 'lily'), (-.85, .5, 'teal'),
                                   (.95, .55, 'amber2'), (1.0, -.5, 'reed2'))):
        S((x, y, .16), (.3, .28, .13), c, 0)                    # floor cushions
        ring((x, y, .16), .27, .025, 'shell', maj=10, mnr=2)
    B((.12, .02, .24), (.72, .48, .05), 'wetwood')              # low tray
    for sx in (-1, 1):
        B((.12+sx*.3, .02, .13), (.06, .4, .2), 'darkwood')
    C((-.05, -.05, .33), .11, .085, .14, 'clay', 8)             # teapot
    L((.05, -.05, .36), (.2, -.05, .42), .03, .02, 'clay', 5)
    for dx, dy in ((.28, .12), (.3, -.14)):
        C((.12+dx, .02+dy, .31), .055, .045, .09, 'shell', 7)
    lantern(-1.25, .75, .45, .75)
    L((-1.25, .75, 0), (-1.25, .75, .26), .026, .024, 'darkwood', 5)

def shell_chime_curtain():
    # doorway/window dressing: reed frame, hanging shell strands (not bells)
    for sx in (-1, 1):
        L((sx*.85, 0, 0), (sx*.85, 0, 2.05), .05, .042, 'reeddark', 7)
        C((sx*.85, 0, .09), .2, .15, .18, 'clay', 8)
        reed_bundle(sx*.85, .18, .12, .7, sx*.06)
    L((-0.92, 0, 2.08), (.92, 0, 2.08), .04, .04, 'wetwood', 7)
    cols = ('shell', 'lily', 'amber2', 'shell2', 'teal2')
    for i, x in enumerate([-.68 + .17*k for k in range(9)]):
        drop = 1.05 + .22*math.sin(i/6*math.pi)
        L((x, -.02, 2.06), (x, -.02, 2.06-drop), .011, .011, 'rope', 4)
        n = 3
        for k in range(n):
            z = 1.92 - k*(drop-.18)/(n-1)
            S((x, -.05, z), (.075, .025, .09), cols[(i+k) % 5], 0)  # shell drop
        S((x, -.05, 2.0-drop), (.045, .035, .06), 'amber', 0)
    lantern(-1.15, -.35, .55, .8); lantern(1.15, -.35, .55, .8)
    for sx in (-1, 1):
        L((sx*1.15, -.35, 0), (sx*1.15, -.35, .34), .028, .025, 'darkwood', 5)

def marsh_trade_scale():
    # willow_reedmarket / willow_sedge_kiosk: balance scale, shell pans, goods
    B((0, .05, .42), (1.5, .7, .78), 'wetwood')                 # trade table base
    B((0, -.28, .42), (1.34, .04, .58), 'teal')
    for i, x in enumerate((-.42, 0, .42)):
        B((x, -.31, .42), (.3, .02, .42), ('reed', 'reed2', 'reed')[i])
    B((0, .05, .85), (1.62, .8, .08), 'shell2')
    L((0, .12, .88), (0, .12, 1.98), .04, .032, 'brass', 7)    # pillar
    C((0, .12, .92), .2, .14, .1, 'darkwood', 9)
    S((0, .12, 2.04), (.07,)*3, 'amber', 0)
    L((-.72, .12, 1.92), (.72, .12, 1.98), .028, .028, 'brass', 6)  # beam, near level
    for sx, goods in ((-1, 'reed2'), (1, 'lily2')):
        x = sx*.68; ztop = 1.93 if sx < 0 else 1.97
        for dx, dy in ((-.16, 0), (.16, 0), (0, -.15)):
            L((x, .12, ztop), (x+dx, .12+dy, 1.38), .011, .011, 'rope', 4)
        C((x, .12, 1.34), .26, .15, .12, 'shell', 10)           # shell pan
        ring((x, .12, 1.41), .26, .024, 'amber', maj=10, mnr=2)
        for i, (dx, dy) in enumerate(((-.1, -.04), (.09, .07), (0, -.12))):
            S((x+dx, .12+dy, 1.48), (.085, .08, .075), goods if i % 2 == 0 else 'amber2', 0)
    for i, x in enumerate((-.55, -.32, .38, .6)):               # counterweights
        C((x, -.18, .95), .07, .055, .12, ('brass', 'iron', 'brass', 'stone2')[i], 7)
    jar(-.68, .3, .89, 'teal', .85)
    B((.15, -.22, .92), (.42, .3, .03), 'paper', (0, 0, .1))    # blank tally sheet
    lantern(.92, -.45, .6, .8)
    L((.92, -.45, 0), (.92, -.45, .4), .028, .025, 'darkwood', 5)
    basket(-1.05, -.35, 0, .3, .45, 'reed2')

PROPS = [
 ('reed_woven_counter', reed_woven_counter, 'Woven-reed market counter with shell inlay discs, shell-cream top, jars, basket, blank ledger and lantern (willow_reedmarket)'),
 ('shell_tablet_shelf', shell_tablet_shelf, 'Archive shelf of blank shell tablets and scroll tubes with shell crest and lantern (willow_archive)'),
 ('marsh_tea_hearth', marsh_tea_hearth, 'Low clay tea hearth with kettle on tripod, tea tray and cups, stool and reed bundle (willow_reedmarket, willow_row_reed)'),
 ('turtle_shell_bed_nook', turtle_shell_bed_nook, 'Bed nook under a great curved shell canopy with marsh quilt, bedside mat and lantern (willow_row_reed, willow_quay_hut)'),
 ('reed_basket_stack', reed_basket_stack, 'Stacked woven reed baskets with marsh goods, gourds, blank board and lantern (willow_sedge_kiosk, willow_reedmarket)'),
 ('quay_ledger_desk', quay_ledger_desk, 'Quay keeper desk with shell front discs, blank open ledger, tide shells, letter basket and lantern (willow_quay_hut)'),
 ('sedge_seed_cabinet', sedge_seed_cabinet, 'Pigeonhole seed cabinet of blank-labelled seed jars with reed seed-head finials (willow_sedge_kiosk)'),
 ('heron_feather_screen', heron_feather_screen, 'Three-panel folding screen with abstract heron-feather motifs, lantern and cushion stool (willow_row_heron)'),
 ('lily_lantern_stand', lily_lantern_stand, 'Lily basin lantern stand: water basin, lily pads and blooms, reed-stem hanging lantern'),
 ('woven_reed_rug_set', woven_reed_rug_set, 'Layered woven reed rugs with floor cushions, low tea tray and lantern'),
 ('shell_chime_curtain', shell_chime_curtain, 'Reed-frame doorway curtain of hanging shell strands (shells, not bells) with lanterns'),
 ('marsh_trade_scale', marsh_trade_scale, 'Marsh trade balance scale with shell pans, counterweights, blank tally sheet and goods basket (willow_reedmarket, willow_sedge_kiosk)'),
]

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
kit, mat = 'willowmere_interiors', 'WillowmereInteriorsVertex'
out = ROOT / 'art/models' / kit; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, mat); row['description'] = desc; row['kit'] = kit
    rows.append(row); all_rows.append(row)
    print('KIT', kit, name, row['tris'], row['size_m'], row['bytes'], flush=True)
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert row['size_m'][1] <= 2.2, ('height', name, row['size_m'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit=kit, generator='tools/build_willowmere_interiors.py',
         tri_budget=TRI_BUDGET, props=rows), indent=2) + '\n')
print('DONE', len(all_rows), flush=True)

if sheet_path:
    clear(); sheet_path.parent.mkdir(parents=True, exist_ok=True)
    for i, row in enumerate(all_rows):
        bpy.ops.import_scene.gltf(filepath=str(ROOT / 'art/models' / row['kit'] / (row['id'] + '.glb')))
        for ob in bpy.context.selected_objects:
            if ob.parent is None:
                ob.location = ((i % 4) * 4.4 - 6.6, -(i // 4) * 5.6 + 5.6, 0)
    bpy.ops.mesh.primitive_plane_add(size=60, location=(0, 0, -.01))
    pl = bpy.context.object; pm = bpy.data.materials.new('g'); pm.use_nodes = True
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.45, .52, .42, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.72, .8, .82, 1); sc.world = w
    sun = bpy.data.lights.new('s', 'SUN'); sun.energy = 3.5
    so = bpy.data.objects.new('s', sun); so.rotation_euler = (math.radians(50), 0, math.radians(-30))
    sc.collection.objects.link(so)
    cam = bpy.data.cameras.new('c'); cam.type = 'ORTHO'; cam.ortho_scale = 19.5
    co = bpy.data.objects.new('c', cam); co.location = (0, -26, 15)
    co.rotation_euler = (math.radians(62), 0, 0); sc.collection.objects.link(co); sc.camera = co
    sc.render.engine = 'CYCLES'; sc.cycles.samples = 8; sc.cycles.device = 'CPU'
    sc.render.resolution_x = 1900; sc.render.resolution_y = 1425
    sc.render.filepath = str(sheet_path); bpy.ops.render.render(write_still=True)
    print('SHEET', sheet_path, flush=True)
