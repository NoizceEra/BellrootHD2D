"""Weeping Roots / Marsh Warden. Original models for Bellroot's modular cast rig."""
import math

PEAT = (29, 44, 50)
DEEP = (31, 72, 73)
MARSH = (39, 111, 107)
TIDE = (78, 167, 149)
FOAM = (169, 215, 174)
REED = (187, 161, 92)
PALE = (229, 207, 131)
RUST = (148, 81, 47)
RUST_HI = (209, 127, 67)
GLASS = (118, 241, 202)

def line(rh, parent, points, radius, colors):
    for i, (a, b) in enumerate(zip(points, points[1:])):
        rh.rod(parent, a, b, radius, colors[i % len(colors)])

def reed(rh, parent, start, end, width, palette):
    """Broad pleated reed blade; pinch at stem and tip, bevel on both faces."""
    import bpy
    from mathutils import Vector
    start, end = Vector(start), Vector(end)
    axis = end - start
    edge = Vector((axis.z, 0, -axis.x)).normalized() * width
    rise = Vector((0, -0.042, 0))
    mid = start + axis * .42
    shoulder = start + axis * .72 - edge * .31
    vertices = [start, mid + edge, shoulder + edge * .65, end,
                shoulder - edge * .62, mid - edge * .78,
                mid + rise, mid - rise]
    faces = [(i, (i + 1) % 6, 6) for i in range(6)]
    faces += [((i + 1) % 6, i, 7) for i in range(6)]
    mesh = bpy.data.meshes.new("Marsh reed blade")
    mesh.from_pydata(vertices, [], faces)
    mesh.update()
    ob = bpy.data.objects.new("Folded reed", mesh)
    bpy.context.collection.objects.link(ob)
    ob.parent = parent
    for c in palette:
        mesh.materials.append(rh.toon(c))
    for i, poly in enumerate(mesh.polygons):
        poly.material_index = (0, 0, 1, 1, 2, 2, 2, 2, 0, 0, 1, 1)[i]

def build(rig, label, rh):
    """Make independent upper, trouser, foot and held-object layers."""
    ball, box, cone, rod, pivot = rh.ball, rh.box, rh.cone, rh.rod, rh.pivot
    torso = rig["torso"]

    # REEDMANTLE: jaunty asymmetrical straw-and-teal rain mantle.
    cone(torso, (0, 0, .245), .369, .235, .463, DEEP)
    cone(torso, (0, 0, .065), .376, .360, .065, PEAT)
    cone(torso, (0, 0, .473), .316, .236, .077, REED)
    box(torso, (-.104, -.290, .276), (.20,.068,.254), MARSH, (-.22,-.29,-.16))
    box(torso, (-.106, -.322, .236), (.14,.027,.029), TIDE, (-.18,-.29,-.12))
    box(torso, (-.106, -.319, .162), (.14,.027,.030), TIDE, (-.18,-.29,-.12))
    line(rh, torso, [(-.30,-.178,.43),(-.20,-.290,.381),(-.04,-.326,.309),
                      (.125,-.31,.252),(.28,-.215,.154)], .025, (PALE, REED, PALE, RUST))
    ball(torso,(-.188,-.313,.375),(.072,.037,.070),RUST)
    ball(torso,(-.189,-.347,.376),(.048,.018,.048),PALE)
    ball(torso,(-.189,-.365,.382),(.030,.012,.031),GLASS,True)
    for s in (-1, 1):
        long = 1.0 if s == 1 else .77
        root = (s*.204, -.02, .493)
        reed(rh, torso, root, (s*(.224+.289*long),-.08,.404), .080, (REED, PALE, DEEP))
        reed(rh, torso, (s*.214,.097,.464), (s*(.206+.312*long),.128,.334), .089, (MARSH,TIDE,DEEP))
        reed(rh, torso, (s*.238,-.11,.437), (s*(.19+.269*long),-.225,.343), .069, (TIDE,FOAM,REED))
        arm = rig["arm_l" if s == 1 else "arm_r"]
        rod(arm,(0,0,-.035),(s*.080,-.030,-.168),.104,DEEP)
        ball(arm,(s*.076,-.038,-.159),(.102,.117,.050),TIDE)
    for j in range(5):
        x=(j-2)*.106
        reed(rh,torso,(x*.56,.230,.477),(x,.368,.06+.038*abs(j-2)),.072,
             (DEEP,MARSH,TIDE) if j%2 else (MARSH,TIDE,REED))
    label("reedmantle")

    # REED TROUSERS: deep blue canvas; pale cord wraps and exposed knees distinguish them at 1x.
    root=rig["root"]
    ball(root,(0,.014,.323),(.296,.170,.101),DEEP)
    for s,side in ((1,"l"),(-1,"r")):
        leg=rig["leg_"+side]
        ball(leg,(0,0,-.057),(.130,.138,.118),MARSH)
        rod(leg,(0,0,-.09),(s*.025,-.016,-.219),.116,DEEP)
        ball(leg,(s*.028,-.096,-.159),(.088,.049,.080),TIDE)
        line(rh,leg,[(s*.095,-.055,-.054),(s*.118,-.091,-.131),(s*.101,-.084,-.197)],
             .018,(REED,FOAM))
        for k in range(2):
            z=-.195-k*.034
            cone(leg,(s*.025,-.021,z),.119,.116,.026,REED, (0,s*.137,0))
    label("reed-trousers")

    # MUDSTEP BOOTS: warm smoked clay leather, wide frog-toe cap and brass pull tab.
    for s,side in ((1,"l"),(-1,"r")):
        leg=rig["leg_"+side]
        cone(leg,(s*.033,-.020,-.243),.127,.121,.112,RUST)
        cone(leg,(s*.036,-.024,-.205),.132,.130,.040,PEAT)
        ball(leg,(s*.044,-.148,-.297),(.169,.257,.090),RUST)
        ball(leg,(s*.045,-.158,-.335),(.171,.268,.045),PEAT)
        ball(leg,(s*.053,-.278,-.296),(.138,.138,.067),RUST_HI)
        box(leg,(s*.047,-.138,-.251),(.245,.067,.046),DEEP, (.12,.02,s*.045))
        box(leg,(s*.041,-.181,-.242),(.066,.039,.060),PALE,(.10,0,0))
        box(leg,(s*.04,-.204,-.242),(.031,.016,.029),PEAT,(.10,0,0))
    label("mudstep-boots")

    # TIDEBELL STAFF: offset heron's-beak crook with a swinging blue glass bell.
    w=rig["weapon"]
    line(rh,w,[(.029,.015,-.475),(-.029,0,-.287),(-.056,0,.063),
               (-.019,0,.390),(.008,0,.646),(-.04,0,.819),
               (-.003,0,.968),(.145,0,1.074),(.233,0,1.029),
               (.273,0,.956)], .046,(PEAT,DEEP,MARSH,DEEP,DEEP,MARSH,TIDE,FOAM,PALE))
    line(rh,w,[(-.014,-.042,-.189),(-.021,-.040,.105),(.007,-.037,.406)],.014,(TIDE,REED))
    for z in (-.29,-.244,.225,.268,.313,.576,.62):
        cone(w,(-.018,0,z),.050,.050,.028,PALE if z>.50 else REED)
    for k in range(2):
        reed(rh,w,(-.018, .007, .676+k*.111),(-.21+k*.011,.031,.895+k*.098),
             .064,(MARSH,TIDE,FOAM))
    rod(w,(.238,0,1.027),(.226,0,.800),.018,PEAT)
    ball(w,(.225,0,.816),(.043,)*3,PALE)
    cone(w,(.222,0,.728),.114,.067,.154,MARSH)
    cone(w,(.223,0,.651),.123,.111,.041,TIDE)
    ball(w,(.221,-.093,.710),(.049,.018,.056),GLASS,True)
    ball(w,(.222,0,.613),(.033,)*3,PALE)
    label("tidebell-staff")
