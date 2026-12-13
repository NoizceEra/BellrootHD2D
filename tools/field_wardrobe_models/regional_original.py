"""Eighteen original regional frog wearables. Shared stock rig only; all clothing meshes newly authored."""
import math
import bpy

ITEMS={
 "top":{
 "innerroads-kiteweaver-tunic":"Kiteweaver Tunic","innerroads-rimeglass-jack":"Rimeglass Jack","innerroads-thunderkeel-plate":"Thunderkeel Plate",
 "lebellia-inkscribe-coat":"Inkscribe Coat","lebellia-chorusmarshal-doublet":"Chorusmarshal Doublet","lebellia-council-aegis":"Council Aegis",
 "underroot-mothlight-smock":"Mothlight Smock","underroot-archive-spine-harness":"Archive-Spine Harness","underroot-veinlight-bastion":"Veinlight Bastion"},
 "head":{"innerroads-kitecrest":"Kitecrest","lebellia-quill-circlet":"Quill Circlet","underroot-lenswarden-hood":"Lenswarden Hood"},
 "cloak":{"innerroads-sailwing":"Sailwing","lebellia-banner-drape":"Banner Drape","underroot-lanternfold":"Lanternfold"},
 "feet":{"innerroads-rimeclasp-sandals":"Rimeclasp Sandals","lebellia-procession-sabots":"Procession Sabots","underroot-boregrip-boots":"Boregrip Boots"}
}
WEAPONS={}
def build(rig,label,rh,pose):
    ball,box,cone,rod=rh.ball,rh.box,rh.cone,rh.rod
    t,h=rig["torso"],rig["head"]
    ink=(45,51,73); sky=(98,163,181); ice=(199,226,221); blue=(59,103,159); flax=(221,195,142); silver=(181,205,208)
    burg=(123,48,80); violet=(91,55,128); ivory=(239,223,187); gold=(222,166,63); lapis=(52,81,152); bronze=(161,108,66)
    coal=(45,52,58); slate=(84,105,111); copper=(180,100,55); teal=(53,137,130); mint=(145,223,171); amber=(243,160,61)
    def panel(parent,name,verts,faces,colors,indices):
        mesh=bpy.data.meshes.new(name);mesh.from_pydata(verts,[],faces);mesh.update()
        obj=bpy.data.objects.new(name,mesh);bpy.context.collection.objects.link(obj);obj.parent=parent
        for c in colors:mesh.materials.append(rh.toon(c))
        for poly,i in zip(mesh.polygons,indices):poly.material_index=i
        return obj
    def strip(parent,pts,r,c):
        for a,b in zip(pts,pts[1:]):rod(parent,a,b,r,c)
    def fan(parent,name,verts,center,colors):
        n=len(verts);return panel(parent,name,verts+[center],[(i,(i+1)%n,n) for i in range(n)],colors,[i%len(colors) for i in range(n)])
    # INNER ROADS — Cloudgrove windcraft and Rimeshelf materials.
    # An asymmetric open tunic: kite-cut sailcloth, knotted side, free arm.
    cone(t,(0,0,.23),.32,.246,.46,sky)
    fan(t,"kiteweaver diagonal cloth",[(-.26,-.20,.46),(.07,-.29,.45),(.29,-.28,.22),(.16,-.35,.035),(-.22,-.30,.13)],(-.05,-.37,.27),[ice,sky,blue])
    strip(t,[(-.23,-.24,.43),(-.09,-.33,.30),(.10,-.34,.20),(.26,-.27,.11)],.024,flax)
    ball(t,(.27,-.25,.11),(.060,.035,.06),flax)
    for z in [.11,.16,.21]:rod(t,(.26,-.28,z),(.35,-.25,z-.06),.013,ice)
    label("innerroads-kiteweaver-tunic")
    # Rimeglass jack: cold translucent-looking ribs, padded elbows, side buckles.
    ball(t,(0,0,.24),(.325,.268,.25),ink)
    for s in (-1,1):
        for i in range(3):
            x=s*(.10+.073*i)
            fan(t,"rime glass rib",[(x-.045,-.28,.39),(x+.045,-.28,.40),(x+.065,-.30,.15),(x,-.35,.10),(x-.065,-.30,.15)],(x,-.365,.27),[sky,ice,blue])
        ball(rig["arm_l" if s==1 else "arm_r"],(0,-.02,-.17),(.13,.115,.10),blue)
        box(t,(s*.30,-.11,.18),(.065,.11,.10),silver)
    label("innerroads-rimeglass-jack")
    # Thunderkeel plate: central keeled breastplate, wing-shaped flanks and broad storm pauldrons.
    cone(t,(0,0,.23),.36,.27,.48,ink)
    fan(t,"thunder keel", [(-.25,-.25,.44),(0,-.24,.49),(.25,-.25,.44),(.24,-.29,.15),(0,-.34,.04),(-.24,-.29,.15)],(0,-.43,.29),[silver,blue,ice])
    for s in (-1,1):
        fan(t,"thunder wing guard",[(s*.23,-.11,.43),(s*.41,-.045,.48),(s*.40,.16,.40),(s*.26,.22,.37)],(s*.31,.01,.56),[blue,silver,sky])
        for z in [.10,.18]:rod(t,(s*.10,-.36,z),(s*.28,-.22,z+.03),.037,silver)
    ball(t,(0,-.435,.29),(.052,.021,.05),ice,True)
    label("innerroads-thunderkeel-plate")
    # Kitecrest: an angular open crown and two short swept fins, no reused hats.
    cone(h,(0,.035,.608),.30,.27,.05,ink)
    for s in (-1,1):
        fan(h,"kitecrest fin",[(s*.12,-.08,.62),(s*.33,-.09,.61),(s*.31,.14,.78),(s*.13,.17,.67)],(s*.25,.055,.74),[sky,ice,blue])
    ball(h,(0,-.27,.637),(.056,.022,.042),silver)
    label("innerroads-kitecrest")
    # Sailwing: bifurcated triangular cape, sail battens and diagonal shoulder buckle.
    for s in (-1,1):
        fan(t,"sailwing cut",[(s*.04,.22,.46),(s*.28,.17,.45),(s*.37,.32,.12),(s*.12,.42,-.055),(s*.04,.29,.16)],(s*.19,.37,.22),[sky,ice,blue])
        rod(t,(s*.09,.27,.42),(s*.12,.43,-.045),.018,flax)
        rod(t,(s*.21,.12,.45),(s*.22,-.20,.43),.027,blue)
    box(t,(.22,-.235,.43),(.11,.055,.065),silver)
    label("innerroads-sailwing")
    # Open sandals: wrapped ankle, faceted frost sole and heel fin.
    for s in (-1,1):
        leg=rig["leg_l" if s==1 else "leg_r"]
        ball(leg,(s*.03,-.14,-.315),(.173,.25,.055),blue)
        rod(leg,(s*.03-.13,-.22,-.235),(s*.03+.13,-.08,-.205),.037,ice)
        rod(leg,(s*.03+.13,-.22,-.235),(s*.03-.13,-.08,-.205),.031,sky)
        ball(leg,(s*.03,.09,-.239),(.148,.11,.105),blue)
        rod(leg,(s*.03-.11,.17,-.20),(s*.03+.11,.17,-.20),.03,silver)
    label("innerroads-rimeclasp-sandals")
    # LEBELLIA — archive ink, civic insignia, drumskin and brass.
    # Long split scholar coat with scroll pockets, crossed writing sash and layered collar.
    cone(t,(0,0,.25),.33,.248,.49,burg)
    for s in (-1,1):
        fan(t,"inkscribe split tail",[(s*.035,-.31,.27),(s*.29,-.22,.30),(s*.32,-.25,-.035),(s*.08,-.37,-.07)],(s*.18,-.36,.10),[violet,burg,ivory])
        rod(t,(s*.20,-.18,.46),(s*.04,-.31,.30),.035,ivory)
        rod(t,(s*.22,-.23,.14),(s*.22,-.23,.33),.055,flax)
        rod(t,(s*.22,-.23,.15),(s*.22,-.23,.19),.064,gold)
    strip(t,[(-.23,-.26,.39),(0,-.36,.23),(.22,-.24,.12)],.026,lapis)
    label("lebellia-inkscribe-coat")
    # Marshal doublet: alternating quilted diamonds, epaulette, civic badge and split sash.
    ball(t,(0,0,.24),(.335,.259,.248),lapis)
    for s in (-1,1):
        for z in [.15,.30]:
            for x in [.08,.20]:
                fan(t,"marshal quilt",[(s*x,-.29,z+.085),(s*(x+.075),-.28,z),(s*x,-.33,z-.085),(s*(x-.075),-.30,z)],(s*x,-.36,z),[lapis,ivory,violet])
        box(t,(s*.28,-.015,.47),(.17,.26,.075),gold)
        for z in [.42,.46]:rod(t,(s*.31,-.13,z),(s*.37,-.12,z-.05),.018,ivory)
    ball(t,(-.13,-.37,.32),(.07,.025,.06),gold)
    cone(t,(0,0,.12),.35,.35,.07,burg)
    label("lebellia-chorusmarshal-doublet")
    # Council aegis: architectural arch plates, fluted brass pauldrons, enamel medallion.
    cone(t,(0,0,.23),.37,.27,.48,bronze)
    for s in (-1,1):
        fan(t,"council arch",[(s*.025,-.33,.12),(s*.26,-.26,.12),(s*.26,-.25,.35),(s*.15,-.28,.46),(s*.025,-.33,.35)],(s*.145,-.39,.26),[gold,ivory,bronze])
        for x in [.27,.34]:
            rod(t,(s*x,-.12,.46),(s*x,.15,.46),.07,bronze if x>.30 else gold)
        box(t,(s*.25,-.29,.075),(.15,.07,.09),lapis)
    ball(t,(0,-.43,.28),(.08,.035,.08),lapis)
    ball(t,(0,-.46,.28),(.035,.014,.038),ivory)
    label("lebellia-council-aegis")
    # Quill circlet: pen-nib crest plus horizontal beaded collar.
    cone(h,(0,.018,.611),.33,.30,.044,bronze)
    for i in range(7):
        ang=math.pi+math.pi*i/6
        ball(h,(.30*math.cos(ang),.245*math.sin(ang),.635),(.045,.035,.04),gold)
    fan(h,"quill nib",[(.10,-.17,.62),(.225,-.14,.68),(.245,-.12,.82),(.155,-.14,.74)],(.19,-.19,.72),[ivory,gold,lapis])
    ball(h,(0,-.27,.642),(.055,.024,.043),lapis)
    label("lebellia-quill-circlet")
    # Civic banner drape: squared back panel with notch, gold hem and independent front chain.
    fan(t,"civic banner", [(-.25,.22,.44),(.25,.22,.44),(.29,.37,-.04),(0,.40,.06),(-.29,.37,-.04)],(0,.39,.24),[burg,lapis,violet])
    strip(t,[(-.29,.38,-.035),(0,.41,.065),(.29,.38,-.035)],.023,gold)
    fan(t,"banner diamond",[(0,.41,.36),(.09,.42,.25),(0,.43,.14),(-.09,.42,.25)],(0,.45,.25),[gold,ivory])
    for s in (-1,1):
        rod(t,(s*.21,.11,.45),(s*.23,-.20,.43),.028,burg)
        ball(t,(s*.23,-.235,.43),(.048,.024,.045),gold)
    label("lebellia-banner-drape")
    # Procession sabots: carved wood heel, lapis enamel toe cap, gilded strap.
    for s in (-1,1):
        leg=rig["leg_l" if s==1 else "leg_r"]
        ball(leg,(s*.03,-.15,-.303),(.17,.25,.075),bronze)
        box(leg,(s*.03,-.23,-.257),(.235,.18,.07),lapis,(.08,0,0))
        rod(leg,(s*.03-.13,-.14,-.22),(s*.03+.13,-.14,-.22),.033,gold)
        ball(leg,(s*.03,.092,-.235),(.15,.11,.11),burg)
        rod(leg,(s*.03-.108,.17,-.195),(s*.03+.108,.17,-.195),.034,gold)
    label("lebellia-procession-sabots")
    # UNDERROOT — expedition salvage, fossil seams, light-bearing machinery.
    # Mothlight smock: folded cloth bib, shuttered chest lamp and dust pockets.
    cone(t,(0,0,.23),.34,.25,.48,coal)
    fan(t,"mothlight dust bib",[(-.20,-.25,.43),(.20,-.25,.43),(.25,-.34,.10),(0,-.38,.045),(-.25,-.34,.10)],(0,-.405,.27),[slate,teal,coal])
    for s in (-1,1):
        box(t,(s*.23,-.27,.15),(.13,.10,.17),slate)
        box(t,(s*.23,-.34,.20),(.14,.035,.05),copper)
    box(t,(0,-.43,.34),(.13,.055,.115),coal)
    ball(t,(0,-.465,.34),(.045,.024,.04),amber,True)
    label("underroot-mothlight-smock")
    # Archive-spine harness: fossil-frond ribs, frame on back, carved record clasp.
    ball(t,(0,0,.23),(.335,.26,.25),coal)
    for s in (-1,1):
        strip(t,[(s*.21,-.19,.45),(s*.16,-.31,.32),(s*.10,-.36,.13)],.042,copper)
        for k in range(3):
            z=.15+k*.09
            rod(t,(s*.08,-.35,z),(s*.28,-.19,z+.045),.037,slate)
            rod(t,(s*.10,-.376,z),(s*.24,-.25,z+.035),.014,mint)
    box(t,(0,.28,.27),(.26,.13,.32),slate)
    for z in [.18,.27,.36]:box(t,(0,.36,z),(.21,.028,.052),teal)
    box(t,(0,-.40,.18),(.12,.04,.09),copper)
    label("underroot-archive-spine-harness")
    # Veinlight bastion: interlocking angular slate blocks, lit seams and shoulder cages.
    cone(t,(0,0,.235),.37,.28,.49,coal)
    for s in (-1,1):
        fan(t,"veinlight mineral plate",[(s*.02,-.34,.43),(s*.24,-.25,.43),(s*.30,-.23,.25),(s*.20,-.32,.085),(s*.02,-.38,.12)],(s*.15,-.43,.28),[slate,coal,teal])
        strip(t,[(s*.03,-.40,.38),(s*.15,-.45,.29),(s*.22,-.35,.14)],.022,mint)
        box(t,(s*.32,.025,.465),(.18,.23,.13),coal)
        rod(t,(s*.25,-.10,.53),(s*.37,.12,.53),.035,copper)
    box(t,(0,-.46,.24),(.10,.04,.17),slate)
    ball(t,(0,-.49,.27),(.035,.016,.053),mint,True)
    label("underroot-veinlight-bastion")
    # Lenswarden hood: open face with cap shell, asymmetrical inspection lens.
    ball(h,(0,.075,.68),(.30,.225,.12),coal)
    cone(h,(0,.04,.602),.32,.28,.05,slate)
    rod(h,(.22,-.14,.64),(.30,-.23,.68),.035,copper)
    ball(h,(.28,-.25,.675),(.07,.037,.06),copper)
    ball(h,(.28,-.282,.675),(.047,.016,.042),amber,True)
    label("underroot-lenswarden-hood")
    # Lanternfold: two segmented pleated protective panels, copper hinge strips and lamp clasps.
    for s in (-1,1):
        fan(t,"lanternfold shield cloth",[(s*.04,.22,.45),(s*.25,.20,.44),(s*.31,.34,.19),(s*.24,.40,-.015),(s*.045,.39,.02)],(s*.16,.40,.26),[coal,teal,slate])
        for z in [.17,.28]:rod(t,(s*.08,.405,z),(s*.25,.37,z),.019,copper)
        rod(t,(s*.21,.10,.45),(s*.22,-.20,.43),.029,coal)
        ball(t,(s*.22,-.24,.43),(.044,.025,.045),amber,True)
    label("underroot-lanternfold")
    # Boregrip: cleated toe, independent heel armor, reinforced ankle band.
    for s in (-1,1):
        leg=rig["leg_l" if s==1 else "leg_r"]
        ball(leg,(s*.03,-.14,-.303),(.175,.245,.075),coal)
        for x in [-.10,0,.10]:
            box(leg,(s*.03+x,-.27,-.28),(.063,.105,.064),slate,(.16,0,0))
        rod(leg,(s*.03-.13,-.16,-.225),(s*.03+.13,-.16,-.225),.036,copper)
        ball(leg,(s*.03,.094,-.235),(.15,.11,.105),slate)
        rod(leg,(s*.03-.11,.17,-.197),(s*.03+.11,.17,-.197),.034,teal)
        box(leg,(s*.10,.17,-.238),(.05,.039,.065),mint)
    label("underroot-boregrip-boots")
