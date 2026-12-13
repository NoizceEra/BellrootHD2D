"""Original accessory suites completing three four-piece sets per existing saga region.
All mesh constructions are new. Only the stock frog rig, primitives and renderer are shared."""
import math
import bpy
ITEMS={
 "head":{
 "chimecross-reedrunner-browband":"Reedrunner Browband","chimecross-oakbell-helm":"Oakbell Helm",
 "innerroads-rimeglass-visor":"Rimeglass Visor","innerroads-thunderkeel-crest":"Thunderkeel Crest",
 "lebellia-marshal-beret":"Marshal Beret","lebellia-council-diadem":"Council Diadem",
 "underroot-mothlight-cap":"Mothlight Cap","underroot-bastion-cage":"Bastion Cage"},
 "cloak":{
 "chimecross-reedrunner-rollcape":"Reedrunner Rollcape","chimecross-oakbell-backshield":"Oakbell Backshield",
 "innerroads-rimeglass-frostveil":"Rimeglass Frostveil","innerroads-thunderkeel-stormtail":"Thunderkeel Stormtail",
 "lebellia-marshal-pennant":"Marshal Pennant","lebellia-council-velvettrain":"Council Velvettrain",
 "underroot-mothlight-dustveil":"Mothlight Dustveil","underroot-bastion-shuttercape":"Bastion Shuttercape"},
 "feet":{
 "chimecross-reedrunner-striders":"Reedrunner Striders","chimecross-oakbell-sabatons":"Oakbell Sabatons",
 "innerroads-rimeglass-treads":"Rimeglass Treads","innerroads-thunderkeel-boots":"Thunderkeel Boots",
 "lebellia-marshal-marchers":"Marshal Marchers","lebellia-council-greaves":"Council Greaves",
 "underroot-mothlight-slippers":"Mothlight Slippers","underroot-bastion-crushers":"Bastion Crushers"}
}
WEAPONS={}
def build(rig,label,rh,pose):
    ball,box,cone,rod=rh.ball,rh.box,rh.cone,rh.rod
    t,h=rig["torso"],rig["head"]
    bark=(107,66,39); oak=(156,99,53); leaf=(86,137,74); flax=(219,188,123); walnut=(64,47,39); gold=(229,173,71)
    ice=(185,221,232); blue=(64,109,163); ink=(43,54,83); sky=(110,176,191); steel=(164,186,195); violet=(112,77,150)
    burg=(130,49,81); lapis=(54,87,152); ivory=(240,225,186); bronze=(157,106,66)
    coal=(47,56,64); slate=(84,105,112); teal=(56,133,126); mint=(139,216,166); amber=(246,160,62); copper=(182,105,64)
    def fan(parent,name,verts,center,colors):
        n=len(verts)
        mesh=bpy.data.meshes.new(name);mesh.from_pydata(verts+[center],[],[(i,(i+1)%n,n) for i in range(n)]);mesh.update()
        ob=bpy.data.objects.new(name,mesh);bpy.context.collection.objects.link(ob);ob.parent=parent
        for c in colors:mesh.materials.append(rh.toon(c))
        for i,p in enumerate(mesh.polygons):p.material_index=i%len(colors)
    def chain(parent,pts,r,c):
        for a,b in zip(pts,pts[1:]):rod(parent,a,b,r,c)
    def legs():
        return [(s,rig["leg_l" if s==1 else "leg_r"]) for s in (-1,1)]
    # Chimecross: leaf braid and woodcraft, not variants of the Bellflower Cap.
    # A bent twig circlet with asymmetric reed knot.
    for i in range(9):
        a=math.tau*i/9;b=math.tau*(i+1)/9
        rod(h,(.31*math.cos(a),.24*math.sin(a)+.03,.603),(.31*math.cos(b),.24*math.sin(b)+.03,.603),.028,bark)
    fan(h,"reed knot leaf",[(.19,-.22,.61),(.32,-.19,.62),(.30,-.15,.79),(.20,-.19,.69)],(.26,-.245,.70),[leaf,flax,oak])
    rod(h,(.24,-.25,.62),(.34,-.22,.72),.019,flax)
    label("chimecross-reedrunner-browband")
    # Open-face oak crest assembled from timber ribs, crown bell and brass rivets.
    cone(h,(0,.04,.638),.33,.235,.115,walnut)
    for s in (-1,1):
        fan(h,"oak helm cheeks",[(s*.19,-.11,.61),(s*.32,-.06,.60),(s*.34,.11,.70),(s*.22,.13,.75)],(s*.32,.005,.70),[oak,bark,walnut])
        ball(h,(s*.28,-.17,.635),(.039,.021,.039),gold)
    cone(h,(0,.05,.744),.06,.035,.105,gold)
    label("chimecross-oakbell-helm")
    # Rolled diagonal travel cloak with lashings and uneven drape.
    fan(t,"reedrunner split cloth",[(-.25,.21,.43),(.21,.25,.43),(.32,.34,.04),(.07,.39,.10),(-.28,.36,-.03)],(-.08,.39,.24),[leaf,bark,flax])
    rod(t,(-.24,.30,.38),(.22,.31,.27),.066,flax)
    for x in [-.13,.12]:rod(t,(x,.36,.25),(x,.36,.44),.019,walnut)
    rod(t,(-.21,.11,.45),(-.22,-.21,.43),.03,leaf)
    ball(t,(-.22,-.24,.43),(.045,.025,.04),gold)
    label("chimecross-reedrunner-rollcape")
    # Three overlapping carved wood plates shield the spine, leather neck fastener.
    for i in range(3):
        z=.42-i*.14;w=.25+i*.015
        fan(t,"oak backshield shingle",[(-w,.27,z+.06),(w,.27,z+.06),(w*.85,.34,z-.08),(0,.40,z-.12),(-w*.85,.34,z-.08)],(0,.43,z),[oak,bark,walnut])
        rod(t,(-w*.65,.36,z),(w*.65,.36,z),.019,flax)
    for s in (-1,1):
        rod(t,(s*.22,.12,.46),(s*.24,-.20,.43),.04,bark)
        ball(t,(s*.24,-.24,.43),(.048,.025,.043),gold)
    label("chimecross-oakbell-backshield")
    # Flexible crossed straps and stitched heel cuffs, not root-rib shoes.
    for s,leg in legs():
        ball(leg,(s*.03,-.14,-.305),(.17,.243,.06),walnut)
        for x in [-.10,.10]:rod(leg,(s*.03+x,-.25,-.24),(s*.03-x,-.09,-.205),.033,leaf)
        ball(leg,(s*.03,.093,-.235),(.151,.112,.106),bark)
        chain(leg,[(s*.03-.11,.16,-.19),(s*.03,.19,-.19),(s*.03+.11,.16,-.19)],.028,flax)
    label("chimecross-reedrunner-striders")
    # Broad two-piece wooden toe armor and riveted heel plate.
    for s,leg in legs():
        ball(leg,(s*.03,-.14,-.31),(.173,.247,.07),walnut)
        fan(leg,"oak toe cap",[(s*.03-.14,-.20,-.23),(s*.03+.14,-.20,-.23),(s*.03+.12,-.34,-.29),(s*.03-.12,-.34,-.29)],(s*.03,-.30,-.21),[oak,bark,flax])
        ball(leg,(s*.03,.09,-.235),(.15,.112,.105),oak)
        for x in [-.09,.09]:ball(leg,(s*.03+x,.18,-.225),(.028,.023,.028),gold)
        rod(leg,(s*.03-.13,-.08,-.20),(s*.03+.13,-.08,-.20),.035,bark)
    label("chimecross-oakbell-sabatons")
    # Inner Roads: open eye frames and wind-shaped fittings.
    cone(h,(0,.03,.614),.315,.27,.054,ink)
    for s in (-1,1):
        fan(h,"rimeglass visor brow",[(s*.03,-.25,.62),(s*.27,-.20,.62),(s*.32,-.12,.69),(s*.08,-.24,.70)],(s*.18,-.30,.66),[ice,sky,steel])
    rod(h,(-.14,-.29,.62),(.14,-.29,.62),.018,blue)
    label("innerroads-rimeglass-visor")
    cone(h,(0,.035,.65),.32,.24,.12,ink)
    for s in (-1,1):
        fan(h,"thunder swept crest",[(s*.09,.025,.67),(s*.25,-.06,.70),(s*.32,.14,.78),(s*.13,.18,.70)],(s*.21,.08,.81),[steel,blue,ice])
    ball(h,(0,-.275,.65),(.05,.023,.042),sky,True)
    label("innerroads-thunderkeel-crest")
    # Frostveil: staggered icicle panels hanging from a crescent shoulder loop.
    for i in range(4):
        x=(i-1.5)*.14
        fan(t,"frostveil long shard",[(x-.08,.23,.45),(x+.08,.23,.45),(x+.09,.35,.14),(x,.40,-.015+abs(i-1.5)*.04),(x-.085,.35,.14)],(x,.37,.25),[ice,sky,blue])
    chain(t,[(-.24,-.17,.43),(0,-.31,.40),(.24,-.17,.43)],.025,steel)
    label("innerroads-rimeglass-frostveil")
    # Stormtail: two plated vanes rather than cloth, narrow central hinge.
    for s in (-1,1):
        fan(t,"stormtail keel vane",[(s*.05,.23,.46),(s*.24,.18,.45),(s*.36,.29,.28),(s*.23,.42,-.03),(s*.06,.39,.10)],(s*.20,.40,.25),[ink,steel,blue])
        chain(t,[(s*.09,.30,.42),(s*.22,.41,.26),(s*.23,.43,.015)],.022,sky)
        rod(t,(s*.22,.12,.45),(s*.23,-.20,.43),.032,ink)
        ball(t,(s*.23,-.24,.43),(.04,.023,.04),ice)
    label("innerroads-thunderkeel-stormtail")
    # Segmented glass tread: wide crystalline heel and front wedge.
    for s,leg in legs():
        ball(leg,(s*.03,-.145,-.305),(.173,.25,.068),ink)
        fan(leg,"rimeglass wedge",[(s*.03-.13,-.16,-.24),(s*.03+.13,-.16,-.24),(s*.03+.115,-.33,-.28),(s*.03-.115,-.33,-.28)],(s*.03,-.27,-.19),[ice,blue,sky])
        ball(leg,(s*.03,.095,-.235),(.153,.112,.107),sky)
        rod(leg,(s*.03-.12,.18,-.22),(s*.03+.12,.18,-.22),.032,ice)
    label("innerroads-rimeglass-treads")
    # Heavy keel boots: steel instep cage, dark thick sole, gold-free rivet heel.
    for s,leg in legs():
        ball(leg,(s*.03,-.14,-.305),(.18,.25,.072),ink)
        for z,y in [(-.24,-.26),(-.205,-.15)]:
            rod(leg,(s*.03-.13,y,z),(s*.03+.13,y,z),.043,steel)
        ball(leg,(s*.03,.094,-.231),(.155,.114,.11),blue)
        box(leg,(s*.03,.18,-.215),(.18,.053,.10),steel)
        ball(leg,(s*.03,.22,-.21),(.038,.018,.034),sky,True)
    label("innerroads-thunderkeel-boots")
    # Lebellia: civic marshal and council ceremonial work.
    ball(h,(0,.04,.66),(.32,.25,.11),lapis)
    cone(h,(0,.025,.602),.31,.30,.055,burg)
    ball(h,(-.19,-.17,.691),(.072,.034,.055),gold)
    rod(h,(-.20,-.15,.70),(-.30,-.10,.79),.025,ivory)
    label("lebellia-marshal-beret")
    cone(h,(0,.03,.615),.32,.28,.065,bronze)
    for s in (-1,1):
        fan(h,"council arch crown",[(s*.025,-.22,.63),(s*.22,-.19,.63),(s*.23,-.14,.74),(s*.10,-.20,.80)],(s*.13,-.25,.71),[gold,ivory,bronze])
    ball(h,(0,-.29,.675),(.055,.025,.052),lapis)
    label("lebellia-council-diadem")
    # Offset marshal pennant, shoulder epaulette and heraldic chevron.
    fan(t,"marshal asymmetric pennant",[(-.27,.22,.44),(.18,.23,.43),(.22,.38,-.02),(-.04,.42,.065),(-.28,.36,.08)],(-.03,.41,.24),[lapis,burg,ivory])
    chain(t,[(-.20,.41,.33),(-.03,.44,.23),(.15,.40,.33)],.023,gold)
    rod(t,(-.23,.10,.45),(-.25,-.19,.43),.036,lapis)
    box(t,(-.25,-.24,.43),(.10,.05,.07),gold)
    label("lebellia-marshal-pennant")
    # Council velvettrain: scalloped hem, separate chain and decorative gold panels.
    fan(t,"velvettrain scallops",[(-.26,.23,.46),(.26,.23,.46),(.32,.36,.12),(.23,.40,-.045),(0,.44,-.005),(-.23,.40,-.045),(-.32,.36,.12)],(0,.42,.24),[burg,violet,lapis])
    chain(t,[(-.30,.37,.12),(-.23,.41,-.03),(0,.45,.005),(.23,.41,-.03),(.30,.37,.12)],.025,gold)
    for s in (-1,1):
        fan(t,"velvettrain embroidered panel",[(s*.05,.43,.33),(s*.16,.43,.26),(s*.13,.45,.09),(s*.04,.44,.14)],(s*.10,.46,.22),[gold,ivory])
    chain(t,[(-.24,-.18,.43),(0,-.33,.39),(.24,-.18,.43)],.024,gold)
    label("lebellia-council-velvettrain")
    # Marcher's stiff gaiter and brass heel strap.
    for s,leg in legs():
        ball(leg,(s*.03,-.14,-.305),(.174,.246,.069),coal)
        ball(leg,(s*.03,-.04,-.20),(.14,.14,.10),lapis)
        for y in [-.10,-.22]:rod(leg,(s*.03-.125,y,-.23),(s*.03+.125,y,-.23),.028,ivory)
        ball(leg,(s*.03,.093,-.23),(.151,.114,.11),burg)
        box(leg,(s*.03,.182,-.21),(.16,.047,.061),gold)
    label("lebellia-marshal-marchers")
    # Council greaves: articulated gold arch guards, lapis cabochons at heels.
    for s,leg in legs():
        ball(leg,(s*.03,-.14,-.305),(.18,.25,.073),bronze)
        fan(leg,"council arch foot",[(s*.03-.13,-.15,-.205),(s*.03+.13,-.15,-.205),(s*.03+.12,-.31,-.27),(s*.03,-.34,-.30),(s*.03-.12,-.31,-.27)],(s*.03,-.27,-.18),[gold,bronze,ivory])
        ball(leg,(s*.03,.093,-.23),(.155,.112,.11),gold)
        ball(leg,(s*.03,.193,-.22),(.05,.024,.05),lapis)
    label("lebellia-council-greaves")
    # Underroot: lantern survey clothing vs heavy mineral protection.
    ball(h,(0,.04,.66),(.30,.235,.11),teal)
    cone(h,(0,.025,.603),.31,.29,.052,coal)
    for s in (-1,1):
        fan(h,"mothlight cap fin",[(s*.13,.00,.64),(s*.28,.08,.64),(s*.23,.14,.77),(s*.10,.11,.73)],(s*.20,.08,.74),[mint,slate,teal])
    ball(h,(0,-.27,.638),(.045,.025,.045),amber,True)
    label("underroot-mothlight-cap")
    # Open face cage: wide mineral band with rear bars and inset top prism.
    cone(h,(0,.04,.642),.33,.24,.105,coal)
    for s in (-1,1):
        rod(h,(s*.28,-.07,.61),(s*.24,.12,.75),.041,slate)
        rod(h,(s*.29,.13,.61),(s*.20,.19,.72),.036,copper)
    box(h,(0,.025,.74),(.14,.14,.08),slate)
    ball(h,(0,-.075,.75),(.042,.025,.035),mint,True)
    label("underroot-bastion-cage")
    # Thin mesh-like dust veil with irregular wing-shaped sections and sewn amber hems.
    for s in (-1,1):
        fan(t,"dustveil moth wing",[(s*.04,.20,.45),(s*.28,.19,.43),(s*.33,.34,.14),(s*.12,.41,.00),(s*.03,.35,.12)],(s*.18,.40,.24),[teal,slate,mint])
        chain(t,[(s*.06,.29,.41),(s*.18,.42,.24),(s*.12,.42,.025)],.017,copper)
    rod(t,(0,.27,.45),(0,.42,.12),.02,coal)
    chain(t,[(-.22,-.18,.43),(0,-.32,.40),(.22,-.18,.43)],.024,teal)
    label("underroot-mothlight-dustveil")
    # Heavy shutter cape: segmented mechanical slats and a central light.
    for i in range(3):
        z=.40-i*.12;w=.26-i*.015
        fan(t,"bastion shutter plate",[(-w,.26,z+.06),(w,.26,z+.06),(w,.37,z-.06),(-w,.37,z-.06)],(0,.43,z),[coal,slate,teal])
        rod(t,(-w*.84,.39,z),(w*.84,.39,z),.025,copper)
    ball(t,(0,.45,.29),(.07,.021,.045),mint,True)
    for s in (-1,1):
        rod(t,(s*.23,.11,.45),(s*.24,-.20,.43),.036,coal)
        ball(t,(s*.24,-.24,.43),(.04,.025,.04),amber)
    label("underroot-bastion-shuttercape")
    # Soft survey slippers: padded toe, dust-repellent flap and rear lamp-thread seam.
    for s,leg in legs():
        ball(leg,(s*.03,-.14,-.305),(.17,.245,.065),teal)
        fan(leg,"mothlight slipper flap",[(s*.03-.11,-.14,-.21),(s*.03+.11,-.14,-.21),(s*.03+.12,-.31,-.27),(s*.03-.12,-.31,-.27)],(s*.03,-.25,-.20),[slate,mint,teal])
        ball(leg,(s*.03,.095,-.235),(.151,.112,.107),teal)
        rod(leg,(s*.03-.11,.18,-.20),(s*.03+.11,.18,-.20),.029,copper)
    label("underroot-mothlight-slippers")
    # Heavy segmented mineral crushers: massive reinforced front, rear blocks and light seam.
    for s,leg in legs():
        ball(leg,(s*.03,-.14,-.305),(.18,.25,.074),coal)
        for x in [-.09,.09]:
            box(leg,(s*.03+x,-.25,-.235),(.145,.15,.115),slate,(.13,0,0))
        rod(leg,(s*.03-.13,-.15,-.19),(s*.03+.13,-.15,-.19),.039,copper)
        ball(leg,(s*.03,.093,-.23),(.156,.113,.111),slate)
        box(leg,(s*.03,.181,-.22),(.19,.05,.09),coal)
        rod(leg,(s*.03-.075,.216,-.205),(s*.03+.075,.216,-.205),.021,mint)
    label("underroot-bastion-crushers")
