"""Frogfolk collection: original low-poly shapes, attached to stock animated pivots.
Concept boards guide silhouette, palette and motifs; geometry is deliberately
simplified for the native 80px sprite grid. No image cutouts or recolored sheets.
"""
import math
import bpy

WEAPONS={"lotus-oracle-staff":"cast","briar-rapier":"melee","galevine-hook":"melee","shellforge-hammer":"heavy","thornsong-bow":"shoot"}
ITEMS={
 "top":{"wayfarer-coat":"Wayfarer Coat","hearth-apron":"Hearth Apron","archive-robe":"Archive Robe","blossom-festival":"Blossom Festival","marsh-scout":"Marsh Scout","rootwarden-mail":"Rootwarden Mail","shell-knight":"Shell Knight","royal-guardian":"Royal Guardian"},
 "head":{"wayfarer-hat":"Wayfarer Hat","blossom-crown":"Blossom Crown","rootwarden-crest":"Rootwarden Crest","royal-laurel":"Royal Laurel"},
 "pants":{"guard-greaves":"Guard Greaves"},
 "feet":{"shellguard-boots":"Shellguard Boots"},
 "staff":{"lotus-oracle-staff":"Lotus Oracle Staff","briar-rapier":"Briar Rapier","galevine-hook":"Galevine Hook","shellforge-hammer":"Shellforge Hammer","thornsong-bow":"Thornsong Bow"}
}
def build(rig,label,rh,pose):
    ball,box,cone,rod,pivot=rh.ball,rh.box,rh.cone,rh.rod,rh.pivot
    t,h,w=rig["torso"],rig["head"],rig["weapon"]
    brass=(204,145,61); gold=(246,205,112); dark=(66,48,45)
    cream=(233,218,178); green=(66,113,62); leaf=(132,166,77)
    steel=(110,132,145); light=(183,200,206); ink=(49,51,78)
    rose=(178,72,85); pink=(246,165,164); teal=(59,126,123)
    blue=(65,84,142); violet=(109,79,149); brown=(125,82,48)
    def chain(parent,points,r,c):
        for a,b in zip(points,points[1:]): rod(parent,a,b,r,c)
    def petal(parent,loc,sizes,c,rot=(0,0,0)):
        o=ball(parent,loc,sizes,c);o.rotation_euler=rot
    def blossom(parent,loc,r,c):
        p=pivot(parent,loc)
        for i in range(5):
            a=i*math.tau/5
            petal(p,(r*.64*math.cos(a),-.015,r*.64*math.sin(a)),(r*.53,.025,r*.53),c)
        ball(p,(0,-.039,0),(r*.34,.022,r*.34),gold)
    def belt(c=dark):
        cone(t,(0,0,.105),.38,.37,.075,c)
        box(t,(0,-.36,.105),(.13,.05,.10),brass)
        box(t,(0,-.39,.105),(.065,.025,.05),dark)
    def sleeves(c,length=.20):
        for s in ("l","r"):
            rod(rig["arm_"+s],(0,0,-.015),(0,-.02,-length),.106,c)
    def coat(c,trim,hem=.02):
        cone(t,(0,0,.24),.37,.255,.49,c)
        cone(t,(0,0,hem),.395,.37,.065,trim)
        sleeves(c);belt()
    def panel(parent,verts,c):
        mesh=bpy.data.meshes.new("tailored panel")
        mesh.from_pydata(verts,[],[tuple(range(len(verts)))])
        mesh.update()
        ob=bpy.data.objects.new("tailored panel",mesh);bpy.context.collection.objects.link(ob)
        ob.parent=parent;mesh.materials.append(rh.toon(c))
        return ob
    def mantle(c,trim):
        for s in (-1,1):
            panel(t,[(0,.17,.47),(s*.30,.17,.45),(s*.43,.31,.13),(s*.29,.39,-.18),(0,.35,-.12)],c)
            chain(t,[(s*.30,.17,.45),(s*.43,.31,.13),(s*.29,.39,-.18)],.021,trim)
    # Traveler: padded coat, scarf tails, bedroll and strapped pack.
    coat(brown,cream)
    mantle(green,leaf)
    cone(t,(0,0,.48),.35,.25,.13,rose)
    panel(t,[(.18,.18,.48),(.32,.22,.42),(.43,.32,.07),(.29,.35,.12)],rose)
    box(t,(0,.29,.29),(.43,.19,.38),dark)
    rod(t,(-.22,.36,.49),(.22,.36,.49),.095,cream)
    for s in (-1,1):
        box(t,(s*.145,.395,.30),(.055,.045,.39),brown)
        rod(t,(s*.18,-.25,.46),(s*.25,-.31,.14),.028,brass)
    box(t,(.31,-.05,.12),(.18,.19,.17),brown)
    label("wayfarer-coat")
    # Villager: puff sleeves, linen pinafore and scalloped edge.
    coat((139,99,70),cream)
    for s in ("l","r"):ball(rig["arm_"+s],(0,0,-.07),(.14,.13,.13),cream)
    panel(t,[(-.19,-.30,.39),(.19,-.30,.39),(.28,-.37,-.035),(-.28,-.37,-.035)],cream)
    for x in (-.17,0,.17):blossom(t,(x,-.382,.10),.06,rose)
    box(t,(0,-.382,.23),(.24,.03,.105),brown)
    label("hearth-apron")
    # Scholar: long split tabard, broad contrasting collar, books and scroll tube.
    coat(blue,gold)
    mantle(ink,gold)
    for s in (-1,1):
        panel(t,[(s*.035,-.30,.40),(s*.20,-.29,.40),(s*.27,-.38,-.16),(s*.035,-.38,-.20)],cream)
        rod(t,(s*.18,-.32,.37),(s*.24,-.38,-.15),.02,gold)
    box(t,(.29,.19,.13),(.19,.16,.25),brown)
    box(t,(.31,.28,.13),(.17,.026,.20),cream)
    rod(t,(-.29,.22,.04),(-.29,.22,.40),.06,cream)
    ball(t,(0,-.36,.40),(.075,.035,.075),teal,True)
    label("archive-robe")
    # Festival: red/cream wrap, angled lapels, ribbon and floral panels.
    coat(rose,gold)
    for s in (-1,1):
        ball(rig["arm_l" if s==1 else "arm_r"],(0,0,-.12),(.14,.13,.17),cream)
        rod(t,(s*.24,-.22,.48),(0,-.36,.20),.049,cream)
        panel(t,[(s*.02,-.36,.16),(s*.23,-.30,.15),(s*.39,-.34,-.10),(s*.12,-.40,-.13)],rose)
        blossom(t,(s*.15,-.38,.06),.069,pink)
        ball(t,(s*.15,.34,.13),(.17,.065,.08),rose)
    ball(t,(0,.40,.15),(.075,.05,.07),gold)
    label("blossom-festival")
    # Scout: layered reed scales, short hoodless mantle, diagonal straps.
    coat(green,dark)
    for s in (-1,1):
        for j in range(3):
            x=s*(.12+j*.09)
            petal(t,(x,.02,.45-j*.06),(.12,.18,.055),leaf,(0,s*.40,0))
            petal(t,(x,-.25,.33-j*.065),(.086,.045,.095),green,(0,s*.25,0))
        box(t,(s*.29,-.10,.10),(.13,.16,.15),brown)
    rod(t,(-.22,-.26,.46),(.26,-.35,.14),.038,brown)
    mantle(dark,green)
    label("marsh-scout")
    # Rootwarden: layered angular bark lamellar and broad asymmetric shoulders.
    coat(dark,brown)
    for s in (-1,1):
        for j in range(3):
            box(t,(s*.15,-.275,.39-j*.105),(.28,.10,.115),brown,(.09,s*.16,0))
            ball(t,(s*.20,-.335,.40-j*.105),(.025,.017,.025),gold)
        petal(t,(s*.35,0,.45),(.16,.18,.11),green,(0,s*.25,0))
        box(rig["arm_l" if s==1 else "arm_r"],(0,-.03,-.18),(.19,.21,.14),brown)
    mantle(green,brass)
    label("rootwarden-mail")
    # Shell knight: rounded segmented shell armor with high shoulder plates.
    coat(steel,brass)
    ball(t,(0,-.18,.29),(.32,.18,.28),light)
    for s in (-1,1):
        ball(t,(s*.36,.01,.45),(.16,.19,.15),steel)
        ball(t,(s*.36,-.025,.50),(.13,.15,.105),light)
        for j in range(3):
            ball(t,(s*.18,-.27,.32-j*.095),(.16,.075,.075),steel)
        box(rig["arm_l" if s==1 else "arm_r"],(0,0,-.19),(.20,.21,.17),light)
    ball(t,(0,.23,.25),(.33,.16,.29),steel)
    for x in (-.15,0,.15):
        rod(t,(x,.38,.11),(x*.6,.385,.42),.020,brass)
    ball(t,(0,-.38,.36),(.063,.027,.063),gold)
    label("shell-knight")
    # Guardian: gilded breastplate, tall fur-like collar and split purple cloak.
    coat(ink,gold)
    ball(t,(0,-.19,.30),(.30,.17,.26),brass)
    for s in (-1,1):
        ball(t,(s*.33,.01,.45),(.16,.18,.105),gold)
        for j in range(3):
            petal(t,(s*(.14+j*.07),-.02,.49-j*.03),(.12,.15,.065),cream,(0,s*.25,0))
        panel(t,[(s*.035,-.34,.21),(s*.21,-.31,.21),(s*.25,-.38,-.13),(s*.04,-.38,-.15)],violet)
        rod(t,(s*.19,-.36,.19),(s*.23,-.39,-.12),.019,gold)
    mantle(violet,gold)
    ball(t,(0,-.38,.34),(.074,.031,.078),teal,True)
    label("royal-guardian")
    # Head pieces sit above the native eye line; no closed-head replacement.
    cone(h,(0,.02,.615),.53,.45,.055,brown)
    cone(h,(0,.035,.675),.31,.21,.15,cream)
    cone(h,(0,.025,.615),.32,.31,.055,rose)
    petal(h,(.31,.05,.66),(.10,.16,.045),green,(.5,.2,0))
    label("wayfarer-hat")
    for i in range(7):
        a=i*math.tau/7
        x=.32*math.cos(a);y=.22*math.sin(a)
        ball(h,(x,y,.603),(.10,.08,.065),green)
        blossom(h,(x,y-.04,.64),.082,pink if i%2 else cream)
    label("blossom-crown")
    for i in range(12):
        a=i*math.tau/12
        x=.34*math.cos(a);y=.22*math.sin(a)
        ball(h,(x,y,.596),(.085,.068,.045),brown)
        petal(h,(x,y,.675),(.072,.055,.13),leaf,(0,.23*math.cos(a),a))
    label("rootwarden-crest")
    for i in range(9):
        a=i*math.tau/9
        x=.33*math.cos(a);y=.21*math.sin(a)
        ball(h,(x,y,.60),(.083,.055,.041),brass)
        petal(h,(x,y,.666),(.066,.045,.10),gold,(0,.32*math.cos(a),a))
    ball(h,(0,-.25,.66),(.072,.035,.070),teal,True)
    label("royal-laurel")
    for s in (-1,1):
        leg=rig["leg_l" if s==1 else "leg_r"]
        ball(leg,(s*.02,0,-.12),(.122,.12,.17),ink)
        ball(leg,(s*.02,-.09,-.12),(.105,.055,.123),steel)
        box(leg,(s*.02,-.125,-.13),(.12,.03,.09),brass)
    label("guard-greaves")
    for s in (-1,1):
        leg=rig["leg_l" if s==1 else "leg_r"]
        ball(leg,(s*.032,-.15,-.30),(.16,.24,.075),steel)
        for j in (-1,0,1):
            ball(leg,(s*.035+j*.09,-.27,-.27),(.060,.10,.055),light)
        box(leg,(s*.02,-.13,-.22),(.23,.10,.05),brass)
    label("shellguard-boots")
    # Five weapons, attached to their existing family pose rig.
    if pose=="cast":
        rod(w,(0,0,-.45),(0,0,.59),.039,brown)
        for i in range(6):
            a=i*math.tau/6
            petal(w,(.13*math.cos(a),.13*math.sin(a),.66),(.075,.075,.15),violet,(0,.32,a))
        ball(w,(0,0,.75),(.10,.10,.12),teal,True)
        cone(w,(0,0,.49),.073,.065,.08,brass)
        label("lotus-oracle-staff")
    if pose=="melee":
        w.scale=(.76,.76,.76)
        rod(w,(0,0,-.14),(0,0,.18),.045,dark)
        ball(w,(0,0,-.18),(.072,.05,.065),gold)
        rod(w,(-.15,0,.16),(.15,0,.16),.045,brass)
        cone(w,(0,0,.56),.055,.006,.79,light)
        rod(w,(0,-.045,.20),(0,-.01,.90),.011,gold)
        label("briar-rapier")
        rod(w,(0,0,-.35),(0,0,.47),.052,brown)
        chain(w,[(0,0,.43),(.16,0,.61),(.23,0,.78),(.16,0,.91),(0,0,.93),(-.12,0,.83)],.052,brass)
        cone(w,(-.12,0,.80),.052,.004,.15,light,(0,-.4,0))
        for z in (-.18,-.10,.31):cone(w,(0,0,z),.062,.062,.035,teal)
        label("galevine-hook")
    if pose=="heavy":
        w.scale=(.69,.69,.69)
        rod(w,(0,0,-.52),(0,0,.57),.065,brown)
        box(w,(0,0,.62),(.50,.26,.32),steel)
        for x in (-.23,.23):
            ball(w,(x,0,.62),(.105,.17,.19),brass)
        for z in (.52,.72):box(w,(0,-.15,z),(.39,.035,.04),gold)
        ball(w,(0,-.16,.62),(.09,.045,.10),teal,True)
        label("shellforge-hammer")
    if pose=="shoot":
        bow=rig["bow"]
        points=[(0,.16-.24*math.cos(a),.58*math.sin(a)) for a in [-1.35+i*.45 for i in range(7)]]
        chain(bow,points,.040,brown)
        rod(bow,points[0],points[-1],.010,cream)
        for _,y,z in points[1:-1:2]:
            petal(bow,(0,y,z),(.035,.10,.06),leaf,(.5,0,0))
        cone(bow,(0,-.08,0),.055,.055,.20,brass)
        label("thornsong-bow")
