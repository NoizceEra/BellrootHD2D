"""Original Chimecross wearable designs. Only the stock animation rig is reused.
Every named piece is modeled from new meshes/primitives, never recolored atlas pixels."""
import math
import bpy

ITEMS = {
    "top": {"chimecross-seedkeeper-vest":"Seedkeeper Vest",
            "chimecross-reedrunner-harness":"Reedrunner Harness",
            "chimecross-oakbell-cuirass":"Oakbell Cuirass"},
    "head":{"chimecross-bellflower-cap":"Bellflower Cap"},
    "cloak":{"chimecross-petalshawl":"Petalshawl"},
    "feet":{"chimecross-rootstep-shoes":"Rootstep Shoes"}
}
WEAPONS = {}
def build(rig,label,rh,pose):
    ball,box,cone,rod=rh.ball,rh.box,rh.cone,rh.rod
    t,h=rig["torso"],rig["head"]
    flax=(208,180,116); cream=(237,222,173); moss=(81,118,61)
    walnut=(77,50,38); russet=(158,88,48); ochre=(207,146,65)
    bronze=(165,111,61); brass=(239,192,93); jade=(75,141,102)
    lilac=(146,111,173); violet=(83,59,113); dark=(49,62,43)
    def surface(parent,name,verts,faces,colors,indices):
        mesh=bpy.data.meshes.new(name)
        mesh.from_pydata(verts,[],faces);mesh.update()
        ob=bpy.data.objects.new(name,mesh);bpy.context.collection.objects.link(ob);ob.parent=parent
        for c in colors:mesh.materials.append(rh.toon(c))
        for poly,i in zip(mesh.polygons,indices):poly.material_index=i
        return ob
    def chain(parent,pts,r,c):
        for a,b in zip(pts,pts[1:]):rod(parent,a,b,r,c)
    # Seedkeeper: open-front linen waistcoat, seed pockets, embroidery, short asymmetrical hem.
    cone(t,(0,0,.235),.30,.245,.46,cream)
    for s in (-1,1):
        surface(t,"seedkeeper split lapel",[(s*.025,-.273,.45),(s*.23,-.21,.46),(s*.29,-.245,.09),(s*.08,-.325,.04),(s*.075,-.34,.27)],
                [(0,1,4),(1,2,4),(2,3,4)],[moss,jade,flax],[0,1,0])
        ball(t,(s*.17,-.30,.10),(.095,.06,.10),russet)
        box(t,(s*.17,-.355,.14),(.14,.025,.041),flax)
        for k in range(3):ball(t,(s*(.13+k*.043),-.366,.10),(.018,.012,.024),ochre)
    chain(t,[(-.10,-.34,.29),(0,-.35,.24),(.10,-.34,.29)],.015,bronze)
    ball(t,(0,-.37,.24),(.04,.021,.055),brass)
    label("chimecross-seedkeeper-vest")
    # Reedrunner: diagonal shoulder harness, reinforced leather ribs, rear rolled field map.
    ball(t,(0,0,.24),(.315,.248,.245),walnut)
    for s in (-1,1):
        for i in range(3):
            z=.12+i*.095
            rod(t,(s*.08,-.27,z),(s*.268,-.15,z+.035),.043,russet)
    chain(t,[(-.23,-.13,.45),(-.12,-.28,.36),(.03,-.30,.25),(.22,-.21,.10)],.052,jade)
    box(t,(.025,-.35,.25),(.112,.042,.10),bronze,(0,.3,0))
    rod(t,(-.24,.255,.38),(.22,.255,.38),.069,flax)
    for x in [-.16,.13]:rod(t,(x,.255,.29),(x,.255,.46),.019,walnut)
    label("chimecross-reedrunner-harness")
    # Oakbell: fitted bark-lamellar breastplate with peaked shoulder guards and a suspended bronze bell.
    cone(t,(0,0,.23),.36,.265,.47,walnut)
    for s in (-1,1):
        for i in range(3):
            z=.13+i*.10;x=s*.145
            surface(t,"oak scallop plate",[(x-.13,-.27,z+.07),(x+.13,-.27,z+.07),(x+.115,-.31,z-.055),(x,-.345,z-.095),(x-.115,-.31,z-.055),(x,-.36,z+.015)],
                    [(0,1,5),(1,2,5),(2,3,5),(3,4,5),(4,0,5)],[russet,ochre,walnut],[0,1,0,1,2])
        surface(t,"oak peaked shoulder",[(s*.23,-.11,.44),(s*.40,-.045,.50),(s*.37,.19,.40),(s*.23,.19,.36),(s*.32,.02,.56)],[(0,1,4),(1,2,4),(2,3,4),(3,0,4)],[walnut,russet,ochre],[0,2,1,0])
    cone(t,(0,-.35,.27),.053,.032,.105,bronze)
    ball(t,(0,-.35,.205),(.024,.025,.023),brass)
    label("chimecross-oakbell-cuirass")
    # Bellflower cap: five separate curved petals surround a small stem; no full-face covering.
    cone(h,(0,.025,.625),.29,.21,.07,dark)
    for i in range(5):
        a=math.tau*i/5
        def at(r,z):return (r*math.cos(a),.035+r*math.sin(a),z)
        a1=a-.33;a2=a+.33
        surface(h,"bellflower petal",[at(.095,.735),(.24*math.cos(a1),.035+.24*math.sin(a1),.70),at(.335,.63),(.24*math.cos(a2),.035+.24*math.sin(a2),.70),at(.21,.765)],
                [(0,1,4),(1,2,4),(2,3,4),(3,0,4)],[violet,lilac,cream],[0,1,1,0])
    rod(h,(0,.035,.72),(.04,.07,.80),.025,moss)
    ball(h,(.055,.075,.795),(.041,.034,.033),jade)
    label("chimecross-bellflower-cap")
    # Independent petal shawl: overlapping back petals, two front clasps; never replaces chest armor.
    for i in range(5):
        x=(i-2)*.105;z=.44-abs(i-2)*.022
        surface(t,"petalshawl woven panel",[(x-.09,.20,z),(x+.09,.20,z),(x+.12,.335,.12),(x,.38,.015+abs(i-2)*.045),(x-.12,.335,.12),(x,.33,.22)],
                [(0,1,5),(1,2,5),(2,3,5),(3,4,5),(4,0,5)],[moss,jade,flax],[0,1,0,1,0])
        rod(t,(x,.345,.22),(x,.39,.055+abs(i-2)*.045),.012,flax)
    for s in (-1,1):
        rod(t,(s*.20,.10,.45),(s*.21,-.18,.43),.032,jade)
        ball(t,(s*.20,-.215,.43),(.042,.028,.04),brass)
    label("chimecross-petalshawl")
    # Rootstep: three-segment root cage around frog toes, woven heel cup, asymmetric knot.
    for s in (-1,1):
        leg=rig["leg_l" if s==1 else "leg_r"]
        ball(leg,(s*.032,-.139,-.305),(.157,.237,.061),walnut)
        ball(leg,(s*.032,-.025,-.253),(.123,.115,.073),russet)
        # Raised woven heel cup stays visible when facing away.
        ball(leg,(s*.032,.092,-.239),(.145,.105,.103),walnut)
        rod(leg,(s*.032-.105,.164,-.202),(s*.032+.105,.164,-.202),.029,ochre)
        for k in (-1,0,1):
            x=s*.032+k*.087
            chain(leg,[(x,-.035,-.238),(x,-.16,-.222),(x,-.28,-.245),(x,-.335,-.28)],.026,ochre)
        rod(leg,(s*.032-.11,-.19,-.231),(s*.032+.11,-.19,-.231),.025,moss)
        ball(leg,(s*.11,-.16,-.214),(.032,.028,.028),flax)
    label("chimecross-rootstep-shoes")
