"""TRUE Blender turtle rig -> original Bellroot 15x8 x 80px directional sprites.
Usage: blender -b --factory-startup -P tools/render_turtle_incumbents.py -- --preview
       blender -b --factory-startup -P tools/render_turtle_incumbents.py -- --full
No image-generation concept sheets are used as runtime pixels.
"""
import os,sys,math,tempfile
import bpy,numpy as np
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import render_heroes as a
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.makedirs(os.path.join(ROOT,"art","turtles"),exist_ok=True)
P={
"hesh_candidate":dict(skin=(126,161,111),belly=(231,214,165),shell=(127,96,64),rim=(81,59,46),plate=(174,134,87),robe=(80,117,133),trim=(208,173,104),cap=(78,97,112)),
"orra_candidate":dict(skin=(109,182,120),belly=(234,217,153),shell=(139,105,67),rim=(90,70,44),plate=(189,145,84),robe=(93,137,102),trim=(215,188,107),cap=(142,113,71))}
BROWN=(120,75,45); CREAM=(246,232,197); BRASS=(226,174,73); BOOK=(127,57,61); BLACK=(42,36,39)
def build(kind):
    c=P[kind]; root=a.pivot(None,(0,0,0)); chest=a.pivot(root,(0,0,.35))
    rig=dict(root=root,torso=chest,head=None,legs=[],arms=[],lids=[])
    for sign in (-1,1):
        leg=a.pivot(root,(sign*.22,0,.33)); rig["legs"].append(leg)
        a.ball(leg,(sign*.05,-.04,-.14),(.13,.15,.20),c["skin"])
        a.ball(leg,(sign*.07,-.14,-.265),(.16,.21,.096),c["skin"])
        for toe in (-1,0,1):
            a.ball(leg,(sign*.07+toe*.083,-.31,-.29),(.043,.045,.037),CREAM)
    a.ball(chest,(0,.02,.29),(.39,.32,.45),c["skin"])
    a.ball(chest,(0,-.27,.28),(.28,.12,.3),c["belly"])
    a.cone(chest,(0,-.015,.14),.39,.27,.44,c["robe"])
    a.box(chest,(0,-.35,.13),(.55,.06,.085),BROWN)
    a.box(chest,(0,-.39,.13),(.13,.04,.11),BRASS)
    # Full 3D carapace with raised segment plates; rear visible in turnarounds.
    a.ball(chest,(0,.30,.31),(.46,.36,.46),c["rim"])
    a.ball(chest,(0,.365,.32),(.425,.32,.44),c["shell"])
    for x,z,r in ((0,.57,.19),(-.24,.46,.17),(.24,.46,.17),(-.24,.21,.18),(.24,.21,.18),(0,.17,.19)):
        y=.65-abs(x)*.17
        a.ball(chest,(x,y,z),(r,.058,r*.85),c["plate"])
        a.ball(chest,(x,y+.035,z),(r*.72,.025,r*.63),c["shell"])
    for i in range(11):
        ang=2*math.pi*i/11
        a.ball(chest,(.38*math.sin(ang),.42,.32+.39*math.cos(ang)),(.072,.08,.067),c["rim"])
    # Raised alternating lower scutes: genuinely modelled detail, not a flat texture.
    for sign in (-1, 1):
        for z in (.12, .33, .54):
            a.ball(chest,(sign*.315,.55,z),(.09,.09,.09),c["plate"])
            a.ball(chest,(sign*.315,.602,z),(.057,.024,.057),c["shell"])
    for s in (-1,1):
        arm=a.pivot(chest,(s*.34,-.04,.47));rig["arms"].append(arm)
        a.ball(arm,(s*.11,-.06,-.16),(.16,.19,.28),c["skin"])
        a.ball(arm,(s*.19,-.15,-.34),(.12,.12,.12),c["skin"])
        a.box(arm,(s*.08,-.17,-.12),(.21,.045,.12),c["robe"])
    head=a.pivot(chest,(0,-.10,.67));rig["head"]=head
    a.ball(head,(0,-.03,.18),(.43,.37,.35),c["skin"])
    a.ball(head,(0,-.32,.07),(.33,.19,.16),c["belly"])
    a.ball(head,(0,-.42,.11),(.24,.075,.10),c["skin"])
    for x in (-.09,.09): a.ball(head,(x,-.48,.13),(.02,.012,.019),c["rim"])
    for s in (-1,1):
        x=s*.215
        a.ball(head,(x,-.285,.27),(.148,.095,.157),CREAM)
        a.ball(head,(x,-.355,.27),(.09,.046,.11),BLACK)
        a.ball(head,(x-.024,-.398,.31),(.025,.014,.03),CREAM)
        lid=a.ball(head,(x,-.410,.275),(.145,.024,.067),c["skin"])
        lid.hide_render=True; rig["lids"].append(lid)
    a.rod(head,(-.11,-.442,-.003),(0,-.463,-.024),.018,c["rim"])
    a.rod(head,(0,-.463,-.024),(.11,-.442,-.003),.018,c["rim"])
    if kind=="hesh_candidate":
        # Surveyor: weatherproof head covering, sight-glasses and open field chart.
        a.ball(head,(0,.04,.45),(.42,.32,.12),c["cap"])
        a.box(head,(0,-.21,.432),(.62,.22,.065),c["trim"])
        a.ball(head,(.34,.03,.43),(.075,.07,.09),BRASS)
        a.rod(head,(.34,.03,.42),(.40,-.02,.27),.028,BRASS)
        for x in (-.27,-.13,0,.13,.27):
            a.ball(head,(x,-.28,-.10),(.105,.115,.14),CREAM)
        for x in (-.215,.215):
            a.ball(head,(x,-.39,.27),(.154,.043,.158),BRASS)
            a.ball(head,(x,-.414,.27),(.116,.035,.123),CREAM)
            a.ball(head,(x,-.444,.27),(.087,.024,.10),BLACK)
        a.rod(head,(-.06,-.397,.26),(.06,-.397,.26),.025,BRASS)
        book=a.pivot(chest,(0,-.45,.29));rig["book"]=book
        a.box(book,(-.14,-.04,0),(.25,.095,.29),BOOK,(0,-.15,-.12))
        a.box(book,(.14,-.04,0),(.25,.095,.29),BOOK,(0,.15,.12))
        a.box(book,(0,-.109,0),(.043,.028,.28),BRASS)
        a.ball(book,(0,-.14,.045),(.04,.016,.06),BRASS)
        a.box(chest,(-.1,.665,.32),(.10,.055,.53),c["cap"],(0,0,-.18))
        a.rod(chest,(.31,.37,-.06),(.44,.37,.65),.045,BRASS)
        a.ball(chest,(.44,.37,.68),(.10,.065,.07),CREAM)
    else:
        # Ferry guide: braided sunhat, practical reedwork, and a river pole.
        a.ball(head,(0,.025,.44),(.42,.32,.105),c["cap"])
        a.box(head,(0,-.30,.417),(.55,.22,.061),c["cap"])
        a.ball(head,(0,-.435,.423),(.077,.024,.04),c["trim"])
        a.box(chest,(0,-.384,.28),(.38,.065,.43),BROWN)
        for x in (-.2,.2): a.box(chest,(x,-.442,.13),(.14,.042,.14),BROWN)
        a.rod(chest,(-.21,-.33,.49),(.18,-.38,.10),.032,BRASS)
        arm=rig["arms"][1]
        a.rod(arm,(.30,-.20,-.43),(.36,-.20,.74),.048,BROWN)
        a.ball(arm,(.36,-.20,.77),(.084,.080,.070),c["trim"])
        a.box(arm,(.35,-.23,-.18),(.14,.064,.10),c["trim"])
        a.box(chest,(.38,.55,.27),(.22,.17,.28),BROWN)
        a.box(chest,(.38,.45,.25),(.10,.033,.07),BRASS)
    return rig
def pose(r,col):
    body=r["torso"]; head=r["head"]
    body.location=(0,0,.35);body.rotation_euler=(0,0,0);head.rotation_euler=(0,0,0)
    for part in r["arms"]+r["legs"]:part.rotation_euler=(0,0,0)
    # Reset feet to fixed contact anchors before frame-specific walk lifts.
    for i,foot in enumerate(r["legs"]):
        foot.location=((-1 if i==0 else 1)*.22,0,.33)
    for lid in r["lids"]:lid.hide_render=True
    if "book" in r:r["book"].rotation_euler=(0,0,0)
    if col<4:
        body.location.z+=(0,.014,.007,-.009)[col]
        head.rotation_euler=((0,0,0),(.02,-.04,.03),(.01,.025,-.02),(-.02,.04,-.03))[col]
        if col==2:
            for lid in r["lids"]:lid.hide_render=False
    elif col<10:
        ph=(col-4)*2*math.pi/6;s=math.sin(ph)
        body.location.z+=abs(math.cos(ph))*.04
        body.rotation_euler=(0,.015,.035*s)
        head.rotation_euler=(0,-.025*s,-.016*s)
        r["legs"][0].rotation_euler.x=.33*s;r["legs"][1].rotation_euler.x=-.33*s
        # Lift only the advancing foot, leaving the planted foot on ground.
        for i,foot in enumerate(r["legs"]):
            advance=s if i==0 else -s
            foot.location.z=.33+max(0.0,advance)*.078
            foot.location.y=-max(0.0,advance)*.060
        r["arms"][0].rotation_euler.x=-.13*s;r["arms"][1].rotation_euler.x=.13*s
    elif col<14:
        i=col-10
        body.rotation_euler.x=(-.09,-.20,.12,.06)[i]
        head.rotation_euler.x=(.02,.08,-.06,0)[i]
        r["arms"][0].rotation_euler.y=(.1,.3,-.2,0)[i]
        r["arms"][1].rotation_euler.y=(-.1,-.3,.2,0)[i]
        if "book" in r:r["book"].rotation_euler.x=(0,.2,-.15,0)[i]
    else:
        body.rotation_euler=(-.18,.08,-.13);head.rotation_euler=(-.12,0,.08)
        r["arms"][0].rotation_euler.y=.4
def render(kind,preview):
    sc=a.setup_scene();sc.render.image_settings.file_format="PNG"
    rig=build(kind);temp=os.path.join(tempfile.gettempdir(),"bellroot_turtle_frame.png")
    sc.render.filepath=temp;sheet=np.zeros((640,1200,4),np.float32)
    dirs=(0,2,4,6) if preview else range(8)
    cols=(0,) if preview else range(15)
    for d in dirs:
        rig["root"].rotation_euler=(0,0,d*math.pi/4)
        for col in cols:
            pose(rig,col);bpy.ops.render.render(write_still=True)
            img=bpy.data.images.load(temp,check_existing=False)
            pixels=np.empty(80*80*4,np.float32);img.pixels.foreach_get(pixels);bpy.data.images.remove(img)
            sheet[(7-d)*80:(8-d)*80,col*80:(col+1)*80]=a.outline(pixels.reshape(80,80,4))
        print("TURTLE_RENDER",kind,"preview" if preview else "full",d,flush=True)
    if preview:
        four=np.zeros((80,320,4),np.float32)
        for i,d in enumerate(dirs):four[:,i*80:(i+1)*80]=sheet[(7-d)*80:(8-d)*80,:80]
        out=bpy.data.images.new("turtle_turnaround",320,80,alpha=True);out.pixels.foreach_set(four.ravel())
        out.filepath_raw=os.path.join(ROOT,"art","turtles",f"turtle_{kind}_turnaround.png")
    else:
        out=bpy.data.images.new("turtle_sheet",1200,640,alpha=True);out.pixels.foreach_set(sheet.ravel())
        out.filepath_raw=os.path.join(ROOT,"art","heroes",f"turtle_{kind}.png")
    out.file_format="PNG";out.save();bpy.data.images.remove(out)
    print("TURTLE_FINISHED",kind,flush=True)
if __name__=="__main__":
    args=sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else []
    preview="--preview" in args
    for name in ("hesh_candidate","orra_candidate"):
        if not any(k in args for k in ("hesh_candidate","orra_candidate")) or name in args:render(name,preview)
