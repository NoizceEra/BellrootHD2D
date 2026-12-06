"""Original Orchard and Fogwood geometry for the stock Bellroot rig."""
import math, bpy

def build(rig,label,rh):
    ball, box, cone, rod, pivot = rh.ball, rh.box, rh.cone, rh.rod, rh.pivot
    BARK=(103,61,37); WALNUT=(66,45,36); PECAN=(144,89,49); HONEY=(176,115,62)
    LEAF=(102,138,56); MOSS=(66,108,49); VEIN=(150,175,72); FERN=(43,74,57)
    BRASS=(208,142,62); OCHRE=(149,87,42); SUN=(255,205,98); SAP=(251,134,54)
    CORD=(216,191,126); CLOTH=(73,62,57)

    def line(p, pts, radius, colors):
        for k,(a,b) in enumerate(zip(pts,pts[1:])):
            rod(p,a,b,radius,colors[k%len(colors)])

    def relief(p, verts, faces, palette, mats):
        mesh=bpy.data.meshes.new("Orchard hand-authored surface")
        mesh.from_pydata(verts,[],faces)
        mesh.update()
        ob=bpy.data.objects.new("Orchard plate",mesh)
        bpy.context.collection.objects.link(ob)
        ob.parent=p
        for c in palette: mesh.materials.append(rh.toon(c))
        for f,m in zip(mesh.polygons,mats): f.material_index=m
        return ob

    def leaf(parent,pos, length,width,roll, shades=(MOSS,LEAF,FERN)):
        p=pivot(parent,pos)
        p.rotation_euler=roll
        vs=[(0,0,0),(-width,-.002,length*.34),(-width*.77,.002,length*.72),
            (0,.012,length),(width*.68,.004,length*.72),(width,.002,length*.30),(0,-.065,length*.47)]
        fs=[(i,(i+1)%6,6) for i in range(6)]
        relief(p,vs,fs,shades,[0,0,1,0,1,2])
        line(p,[(0,-.005,0),(0,-.067,length*.47),(0,.006,length*.92)],.013,[shades[1],VEIN])

    def shingle(parent, p, w,h,rot, shade):
        pivot0=pivot(parent,p); pivot0.rotation_euler=rot
        vs=[(-w*.42,0,h*.42),(w*.46,0,h*.48),(w*.53,.015,-h*.18),
            (w*.15,.02,-h*.52),(-w*.43,.018,-h*.44),(0,-.072,0)]
        fs=[(i,(i+1)%5,5) for i in range(5)]
        relief(pivot0,vs,fs,shade,[1,0,2,0,1])
        line(pivot0,[(-w*.19,-.037,h*.35),(-w*.09,-.065,h*.01),(-w*.23,-.027,-h*.28)],.014,[shade[2],shade[1]])

    # Barkplate: overlapping cedar shingles, leaf pauldrons, split green coattails.
    t=rig["torso"]
    cone(t,(0,0,.22),.36,.25,.49,WALNUT)
    cone(t,(0,0,.10),.374,.36,.079,CLOTH)
    cone(t,(0,0,.49),.32,.23,.080,OCHRE)
    for sign in (-1,1):
        for k in range(3):
            x=sign*(.10+k*.07)
            shingle(t,(x,-.280+k*.035,.31-k*.086),.23,.23,(.02,sign*(k-1)*.14,sign*(.11+k*.09)),(BARK,PECAN,WALNUT))
        leaf(t,(sign*.272,-.025,.41),.33,.112,(.58,sign*1.04,sign*.40),(MOSS,LEAF,FERN))
        leaf(t,(sign*.30,.102,.45),.29,.10,(-.52,sign*1.30,sign*.13),(FERN,MOSS,WALNUT))
        leaf(t,(sign*.13,.30,.43),.53,.17,(math.pi-.26,sign*.23,sign*.2),(FERN,MOSS,LEAF))
        leaf(t,(sign*.17,.35,.35),.44,.13,(math.pi-.24,sign*.33,-sign*.27),(MOSS,LEAF,FERN))
        rod(rig["arm_l" if sign==1 else "arm_r"],(0,0,-.06),(sign*.11,-.04,-.23),.096,BARK)
        ball(t,(sign*.265,-.254,.414),(.047,.031,.046),BRASS)
    line(t,[(-.32,-.21,.30),(-.18,-.31,.24),(-.02,-.34,.18),(.18,-.30,.14),(.33,-.19,.12)],.027,[CORD,OCHRE])
    ball(t,(0,-.369,.208),(.081,.030,.067),OCHRE)
    ball(t,(0,-.392,.215),(.052,.017,.045),BRASS)
    ball(t,(-.008,-.405,.229),(.025,.009,.026),SAP,True)
    label("barkplate")

    # Acorn circlet: low twig band, two alternating side leaves and an amber seed.
    head=rig["head"]
    angles=[j*math.tau/16 for j in range(17)]
    line(head,[(.338*math.cos(a),.23*math.sin(a)+.014,.603+.045*math.sin(a)) for a in angles],.033,[BARK,PECAN,BARK,OCHRE])
    for s in (-1,1):
        leaf(head,(s*.253,-.105,.598),.22,.079,(.24,s*.86,s*.28),(MOSS,LEAF,FERN))
        leaf(head,(s*.282,.078,.599),.18,.062,(-.53,s*.82,-s*.27),(FERN,MOSS,BARK))
    ball(head,(0,-.229,.619),(.085,.043,.075),OCHRE)
    ball(head,(0,-.265,.627),(.057,.024,.061),SAP,True)
    ball(head,(-.016,-.283,.649),(.021,.011,.022),SUN,True)
    label("acorn-circlet")

    # Rootbound Staff: crooked grain, brass ties and an amber bell suspended in a fork.
    w=rig["weapon"]
    line(w,[(.015,.0,-.48),(-.035,.0,-.34),(-.022,0,.06),(.018,0,.44),(0,0,.65)],.037,[WALNUT,BARK,PECAN,BARK])
    line(w,[(.017,-.037,-.43),(-.007,-.04,-.29),(-.002,-.042,.06),(.028,-.036,.40)],.012,[HONEY,PECAN])
    for z in (-.30,-.27,.23,.265,.30,.56,.60):
        cone(w,(0,0,z),.046,.046,.023,BRASS if z>.54 else CORD)
    left=[(0,0,.59),(-.115,-.008,.73),(-.184,0,.89),(-.16,.0,1.035),(-.082,0,1.119),(.015,0,1.123)]
    right=[(0,0,.62),(.115,.014,.72),(.182,.018,.86),(.164,.012,1.015),(.084,.0,1.092),(.015,0,1.123)]
    line(w,left,.044,[WALNUT,BARK,PECAN,HONEY,BRASS]); line(w,right,.037,[BARK,PECAN,LEAF,MOSS,OCHRE])
    rod(w,(.015,0,1.121),(.006,0,1.015),.018,CORD)
    cone(w,(.006,0,.919),.094,.043,.159,BRASS)
    cone(w,(.006,0,.839),.101,.086,.043,OCHRE)
    ball(w,(.006,-.076,.919),(.033,.018,.044),SAP,True)
    ball(w,(.006,0,.805),(.027,)*3,SUN,True)
    leaf(w,(-.163,0,.933),.179,.060,(-.14,-.76,0),(MOSS,LEAF,FERN))
    leaf(w,(.171,0,.866),.175,.061,(.20,.96,0),(FERN,MOSS,BARK))
    label("rootbound-staff")


    # Orchard lower half: patched breeches and broad frog-fit toe boots.
    for s in (-1,1):
        leg=rig["leg_l" if s==1 else "leg_r"]
        ball(leg,(s*.018,-.006,-.097),(.122,.126,.17),(92,64,45))
        ball(leg,(s*.031,-.095,-.128),(.074,.046,.090),(142,94,58))
        line(leg,[(s*.08,-.096,.027),(s*.115,-.081,-.09),(s*.104,-.086,-.18)],.015,[HONEY,PECAN])
        for k in range(3):
            box(leg,(s*(.058+k*.016),-.129,-.133-k*.018),(.028,.015,.014),CORD,(0,s*.28,0))
        cone(leg,(s*.021,-.01,-.221),.108,.111,.057,MOSS)
    label("orchard-breeches")
    for s in (-1,1):
        leg=rig["leg_l" if s==1 else "leg_r"]
        ball(leg,(s*.036,-.132,-.304),(.164,.247,.077),WALNUT)
        ball(leg,(s*.038,-.142,-.274),(.149,.218,.066),PECAN)
        box(leg,(s*.031,-.139,-.235),(.237,.088,.057),MOSS)
        for k in (-1,0,1):
            ball(leg,(s*.035+k*.093,-.322,-.289),(.048,.058,.043),BARK)
        ball(leg,(s*.035,-.191,-.229),(.053,.017,.034),BRASS)
    label("acorn-boots")

    # Fogwood Wayfinder: plum waxcloth, silver edges and eerie cold spores.
    INK=(49,41,75); TWILIGHT=(74,56,111); PLUM=(112,80,146)
    LILAC=(168,136,190); SILVER=(193,201,215); ICE=(129,208,210)
    TEAL=(48,122,128); SLATE=(49,55,76); PALE=(203,240,229)
    t=rig["torso"]; h=rig["head"]; w=rig["weapon"]
    cone(t,(0,0,.24),.39,.26,.51,TWILIGHT)
    cone(t,(0,0,.482),.382,.266,.10,LILAC)
    cone(t,(0,0,.078),.407,.385,.075,INK)
    for s in (-1,1):
        # Jagged overlapping panels break up the fabric silhouette.
        p=pivot(t,(s*.17,.247,.32)); p.rotation_euler=(.13,s*.12,0)
        v=[(-.15,-.048,.16),(.14,-.018,.16),(.218,.11,-.28),(.12,.137,-.39),(.015,.127,-.33),(-.16,.098,-.36),(0,.04,-.12)]
        faces=[(i,(i+1)%6,6) for i in range(6)]
        relief(p,v,faces,(INK,PLUM,TWILIGHT,LILAC),[1,2,1,2,0,0])
        line(p,[v[2],v[3],v[4],v[5]],.026,[LILAC,SILVER,PLUM])
        rod(rig["arm_l" if s==1 else "arm_r"],(0,0,.00),(s*.12,-.045,-.22),.102,TWILIGHT)
        ball(t,(s*.316,-.122,.48),(.098,.085,.063),PLUM)
        box(t,(s*.251,-.253,.392),(.06,.027,.052),SILVER,(0,s*.4,0))
    box(t,(0,-.327,.271),(.162,.074,.364),SLATE,(-.19,0,0))
    line(t,[(-.209,-.242,.45),(-.12,-.305,.365),(0,-.35,.32),(.12,-.305,.365),(.209,-.242,.45)],.022,[LILAC,SILVER,ICE,PLUM])
    ball(t,(0,-.385,.318),(.069,.038,.061),TEAL)
    ball(t,(-.009,-.415,.33),(.041,.018,.034),ICE,True)
    for x,z in ((-.10,.215),(.08,.17),(-.09,.125)):
        ball(t,(x,-.359,z),(.014,.013,.015),SILVER,True)
    label("mistward-mantle")

    for s in (-1,1):
        leg=rig["leg_l" if s==1 else "leg_r"]
        ball(leg,(s*.02,-.014,-.10),(.127,.118,.158),SLATE)
        ball(leg,(s*.03,-.087,-.145),(.082,.049,.080),TWILIGHT)
        for k in range(3):
            box(leg,(s*.091,-.093,-.068-.037*k),(.027,.032,.018),ICE if k==0 else LILAC, (0,s*.23,0))
        cone(leg,(s*.021,-.01,-.225),.108,.113,.072,INK)
    label("dusk-trousers")

    for s in (-1,1):
        leg=rig["leg_l" if s==1 else "leg_r"]
        ball(leg,(s*.037,-.145,-.305),(.165,.250,.073),INK)
        ball(leg,(s*.039,-.151,-.273),(.15,.208,.070),TWILIGHT)
        ball(leg,(s*.044,-.255,-.27),(.147,.103,.055),SLATE)
        for y in (-.12,-.21):
            box(leg,(s*.036,y,-.225),(.222,.037,.035),SILVER)
        ball(leg,(s*.109,-.201,-.228),(.032,.024,.030),ICE,True)
    label("lantern-treads")

    # Lean traveler headpiece with asymmetric upturned brim and a luminous spore pin.
    hat=pivot(h,(0,.055,.605)); hat.rotation_euler=(-.11,-.10,0)
    cone(hat,(0,0,.039),.442,.416,.070,PLUM)
    cone(hat,(0,0,.099),.32,.270,.107,TWILIGHT)
    cone(hat,(.05,.025,.24),.271,.115,.205,INK,(.09,.24,0))
    cone(hat,(.105,.02,.374),.131,0,.160,TWILIGHT,(-.06,.36,0))
    cone(hat,(0,0,.106),.328,.304,.044,LILAC)
    ball(hat,(-.194,-.232,.12),(.083,.039,.054),TEAL)
    ball(hat,(-.206,-.259,.135),(.048,.019,.035),ICE,True)
    ball(hat,(-.275,-.230,.188),(.029,.022,.027),PALE,True)
    label("mistcap")

    # Foxfire lantern staff: inverted crook, hanging blue cage at a visible offset.
    line(w,[(.0,0,-.49),(.008,0,-.26),(-.01,0,.19),(.04,0,.55),(.07,0,.82),(.195,0,1.015),(.349,0,.987),(.373,0,.885)],.035,[INK,SLATE,PLUM,TWILIGHT,LILAC,SILVER,TEAL])
    for z in (-.35,-.31,.19,.225,.56,.60):
        cone(w,(.005 if z<.3 else .046,0,z),.043,.043,.026,SILVER if z>.3 else LILAC)
    rod(w,(.373,0,.885),(.368,0,.815),.019,ICE)
    lan=pivot(w,(.365,0,.675))
    ball(lan,(0,0,0),(.101,.076,.119),ICE,True)
    ball(lan,(-.032,-.056,.041),(.040,.025,.050),PALE,True)
    cone(lan,(0,0,.123),.128,.071,.065,SILVER)
    cone(lan,(0,0,-.118),.070,.127,.064,SLATE)
    for x,y in ((-.105,0),(.105,0),(0,-.078),(0,.078)):
        rod(lan,(x,y,-.11),(x,y,.108),.012,TEAL)
    label("foxfire-staff")
