"""Bellroot head-rig cosmetic geometry. No external assets or image models."""
import math
import bpy


def build(rig, label, rh):
    from mathutils import Vector

    head = rig["head"]
    ball, box, rod, pivot, cone = rh.ball, rh.box, rh.rod, rh.pivot, rh.cone
    bark0, bark1, bark2 = (60, 37, 41), (112, 62, 39), (171, 113, 57)
    moss0, moss1, moss2 = (43, 85, 61), (92, 132, 62), (170, 185, 77)
    rim0, rim1, rim2 = (94, 49, 35), (181, 110, 49), (236, 177, 87)
    ivory0, ivory1, ivory2 = (115, 136, 151), (187, 210, 208), (224, 237, 204)

    def mesh(name, points, faces, shades, indices):
        data = bpy.data.meshes.new(name)
        data.from_pydata(points, [], faces)
        data.update()
        obj = bpy.data.objects.new(name, data)
        bpy.context.collection.objects.link(obj)
        obj.parent = head
        for rgb in shades:
            data.materials.append(rh.toon(rgb))
        for poly, ix in zip(data.polygons, indices):
            poly.material_index = ix
        return obj

    def trail(points, r, colors):
        for i in range(len(points) - 1):
            rod(head, points[i], points[i+1], r, colors[i % len(colors)])

    # An asymmetrical half-mask with a large hollow eye socket. The opposite
    # eye and the mouth remain uncovered. Head anchors follow the stock rig.
    outer = [(-.44,-.25,.48),(-.42,-.25,.57),(-.35,-.27,.66),
             (-.22,-.29,.64),(-.11,-.31,.69),(-.055,-.35,.60),
             (-.064,-.37,.49),(-.086,-.37,.37),(-.21,-.36,.30),
             (-.35,-.30,.35)]
    cx, cz = -.212, .474
    inner = []
    for x,y,z in outer:
        theta = math.atan2((z-cz) / .105, (x-cx) / .112)
        inner.append((cx+.112*math.cos(theta),-.335,cz+.110*math.sin(theta)))
    faces = []
    for i in range(len(outer)):
        j=(i+1)%len(outer)
        faces.append((i,j,j+len(outer),i+len(outer)))
    mesh("Moss-carved lignin", outer+inner, faces, [bark0,bark1,bark2,moss0], [1,2,1,3,3,2,1,0,1,0])
    trail([outer[i] for i in (0,1,2,3,4,5)], .021, [bark1,bark2,moss1,moss0,moss1])
    trail([(-.352,-.31,.595),(-.325,-.332,.620),(-.298,-.333,.603)], .014, [moss2,moss1])
    for x,y,z,sz in ((-.35,-.29,.628,.040),(-.125,-.33,.65,.038),(-.093,-.367,.581,.026)):
        ball(head,(x,y,z),(sz,.022,sz*.63),moss1)
    trail([(-.417,-.236,.50),(-.435,-.111,.47),(-.415,.038,.467),(-.382,.130,.461)], .017, [bark0,bark0,bark1])
    ball(head,(-.358,-.309,.380),(.025,.016,.024),rim2)
    label("moss-carver-mask")

    # Open brass glasses. Move forward of the eyes and hollow the rims rather
    # than filling them, so the real eyes and blinks remain intact.
    for s in (-1,1):
        center=s*.208
        coords=[]
        for j in range(13):
            theta=j*math.tau/12
            coords.append((center+.133*math.cos(theta),
                           -.368+.021*s*math.cos(theta),
                           .474+.120*math.sin(theta)))
        for j in range(12):
            top=coords[j][2]+coords[j+1][2] > .955
            rod(head, coords[j], coords[j+1], .019 if top else .016, rim2 if top else rim1)
        trail([(s*.326,-.362,.493),(s*.405,-.287,.49),(s*.425,-.133,.444),
               (s*.383,.035,.429)], .015, [rim1,rim0,rim0])
        ball(head,(s*.323,-.374,.490),(.025,.015,.023),rim2)
    trail([(-.083,-.371,.478),(-.046,-.391,.517),(.046,-.391,.517),
           (.083,-.371,.478)], .016, [rim1,rim2,rim1])
    label("brass-spectacles")

    # Reed whistle projects diagonally in world X and forward Y so it reads
    # in both the south and profile angles. Contrasting fipple/window.
    origin=(.087,-.385,.187)
    end=(.413,-.602,.154)
    rod(head,origin,end,.036,moss2)
    rod(head,(.096,-.393,.185),(.18,-.448,.179),.039,(132,81,44))
    rod(head,(.222,-.476,.175),(.257,-.498,.170),.039,rim1)
    rod(head,(.372,-.575,.156),(.400,-.594,.153),.041,(134,98,48))
    rod(head,(.398,-.596,.153),(.420,-.611,.151),.032,(44,47,33))
    trail([(.250,-.495,.210),(.335,-.548,.201),(.378,-.577,.193)], .013, [(250,214,122),(219,176,76)])
    box(head,(.313,-.546,.192),(.055,.025,.019),(58,57,33),(0,.03,-.60))
    label("reed-whistle")

    # One broad tapered blade with a downturned end and raised midrib.
    mid=[(.105,-.389,.187),(.208,-.474,.222),
         (.349,-.516,.255),(.481,-.536,.213),(.552,-.545,.136)]
    points=[]
    for (x,y,z),w in zip(mid,[.006,.028,.041,.032,.002]):
        points += [(x,y+w*.29,z+w),(x,y-.012,z),(x,y-w*.25,z-w*.76)]
    faces=[]
    mat=[]
    for j in range(len(mid)-1):
        i=j*3
        faces += [(i,i+3,i+4,i+1),(i+1,i+4,i+5,i+2)]
        mat += [j%2,2]
    mesh("Grass blade",points,faces,[(180,208,67),(136,188,65),(69,128,40)],mat)
    trail(mid[:4],.009,[(116,162,41),(162,198,48),(218,228,101)])
    label("grass-blade")

    # A contrasting ceramic domino, independently removable; socket-shaped
    # islets are open and the glazed nose bridge stops well above the mouth.
    for s in (-1,1):
        c=s*.205
        outer2=[]; inner2=[]
        for j in range(8):
            a=j*math.tau/8
            outer2.append((c+.193*math.cos(a),
                           -.348+.057*s*math.cos(a),.475+.159*math.sin(a)))
            inner2.append((c+.113*math.cos(a), -.377+.028*s*math.cos(a),
                           .478+.104*math.sin(a)))
        faces2=[(j,(j+1)%8,(j+1)%8+8,j+8) for j in range(8)]
        mesh("Porcelain domino",outer2+inner2,faces2,[ivory0,ivory1,ivory2],
             [1,2,2,1,0,1,0,0])
        trail([(s*.321,-.31,.58),(s*.363,-.295,.533),(s*.382,-.284,.484)],.014,[(74,130,147),(95,151,160)])
        ball(head,(s*.327,-.32,.399),(.022,.012,.021),rim2)
    mesh("Porcelain bridge",[(-.105,-.362,.40),(-.074,-.403,.528),(0,-.425,.56),
                             (.074,-.403,.528),(.105,-.362,.40),(0,-.434,.348)],
        [(0,1,2,5),(2,3,4,5)],[ivory1,ivory2],[1,0])
    label("porcelain-mask")
