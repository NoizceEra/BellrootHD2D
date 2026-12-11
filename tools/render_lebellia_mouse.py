"""Original Lebellia route-engineer costume on Bellroot's existing mouse rig.
Run with the studio Blender executable; art-only, no gameplay registration.
"""
import bpy, math, sys, os, tempfile
import numpy as np
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import render_heroes as a
import render_species_r1 as species
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/"art/reviews/lebellia_mouse"
OUT.mkdir(parents=True, exist_ok=True)
variant=sys.argv[-1] if "--" in sys.argv else "tuck"
assert variant in ("tuck","penny","mallow")
sc=a.setup_scene()
rig=species.mouse(False)
chest,head=rig["torso"],rig["head"]
navy=(57,95,108); gold=(225,180,81); leather=(120,75,45); cream=(237,225,192)
# Three distinct production costumes, each actual geometry, not recolors.
if variant=="tuck":
    # New actual meshes: split courier tunic, brass harness, survey lens, scroll case.
    a.cone(chest,(0,0,.10),.32,.26,.28,navy)
    a.box(chest,(0,-.235,.23),(.28,.05,.25),cream)
    a.box(chest,(0,-.27,.10),(.47,.06,.065),leather)
    a.box(chest,(0,-.31,.1),(.11,.045,.09),gold)
    a.box(chest,(-.14,-.24,.26),(.075,.045,.29),leather,(0,.32,-.18))
    a.ball(chest,(-.26,.13,.19),(.13,.12,.16),leather)
    a.rod(chest,(-.29,.16,.09),(-.29,.16,.42),.06,cream)
    a.box(head,(0,-.06,.57),(.48,.075,.06),leather)
    for s in [-1,1]:
        a.ball(head,(s*.14,-.10,.59),(.10,.05,.10),gold)
        a.ball(head,(s*.14,-.135,.59),(.07,.028,.07),(139,220,214),True)
    arm=rig["arms"][1]
    a.rod(arm,(.14,-.18,-.31),(.14,-.18,.19),.029,leather)
    a.ball(arm,(.14,-.18,.23),(.095,.055,.095),gold)
    a.ball(arm,(.14,-.22,.23),(.06,.024,.06),(122,208,210),True)
elif variant=="penny":
    linen=(244,229,199); berry=(161,89,83); caramel=(180,127,67)
    a.cone(chest,(0,0,.12),.33,.27,.30,berry)
    a.box(chest,(0,-.25,.18),(.34,.055,.29),linen)
    for x in [-.13,.13]:a.rod(chest,(x,-.22,.26),(x,-.10,.42),.028,linen)
    a.box(chest,(0,-.26,.075),(.35,.06,.07),caramel)
    a.ball(head,(0,.015,.65),(.23,.20,.11),linen)
    a.cone(head,(0,.01,.72),.19,.16,.18,linen)
    for x,y in [(-.12,-.045),(.12,-.045),(0,.10)]:a.ball(head,(x,y,.84),(.105,.11,.075),linen)
    arm=rig["arms"][1]
    a.rod(arm,(.15,-.18,-.24),(.15,-.18,.23),.055,caramel)
    for z in [-.28,.27]:a.ball(arm,(.15,-.18,z),(.039,.039,.055),leather)
    a.ball(chest,(-.24,.12,.12),(.13,.14,.11),caramel)
else:
    olive=(94,126,77); wine=(111,67,95)
    a.cone(chest,(0,0,.12),.32,.27,.30,olive)
    a.cone(chest,(0,-.01,.39),.27,.22,.095,wine)
    a.box(chest,(0,-.25,.11),(.45,.05,.06),leather)
    a.ball(chest,(0,-.29,.11),(.055,.025,.055),gold)
    a.box(chest,(-.12,-.22,.25),(.08,.05,.28),leather,(0,.30,-.18))
    a.box(chest,(-.25,.1,.15),(.20,.16,.23),wine)
    a.cone(head,(0,.03,.61),.23,.19,.13,olive)
    a.box(head,(0,-.15,.57),(.38,.20,.04),olive)
    a.rod(head,(.10,.09,.66),(.24,.06,.88),.022,gold)
    a.ball(head,(.24,.06,.88),(.055,.034,.10),cream)
    arm=rig["arms"][1]
    a.box(arm,(.12,-.20,-.1),(.22,.05,.16),cream)
    a.ball(arm,(.12,-.24,-.1),(.035,.025,.035),wine)
sheet=np.zeros((640,1200,4),np.float32)
temp=os.path.join(tempfile.gettempdir(),"bellroot_lebellia_mouse_"+variant+"_frame.png")
sc.render.filepath=temp
sc.render.image_settings.file_format="PNG"
for d in range(8):
    rig["root"].rotation_euler=(0,0,d*math.pi/4)
    for col in range(15):
        species.pose(rig,col)
        if 4<=col<10:
            # Original six-pose stride uses both cosine and sine plus asymmetric
            # foot lift; repeated sine-only positions no longer duplicate.
            ph=(col-4)*math.tau/6
            s,c=math.sin(ph),math.cos(ph)
            rig["torso"].location.z=species.BODY_Z+.018+.023*abs(c)
            rig["torso"].rotation_euler=(.055*c,.025*s,.05*s)
            rig["head"].rotation_euler=(.025*c,-.035*s,-.02*s)
            for i,foot in enumerate(rig["legs"]):
                f=ph+i*math.pi
                foot.rotation_euler.x=.42*math.sin(f)
                foot.location.y=-.13*math.sin(f)
                foot.location.z=species.LEG_Z+.085*max(0,math.cos(f))
                rig["arms"][i].rotation_euler.x=-.22*math.sin(f)
            for part,axis,amp in rig["sway"]:
                if axis=="z":part.rotation_euler.z=amp*math.sin(ph+.4)
        bpy.ops.render.render(write_still=True)
        img=bpy.data.images.load(temp,check_existing=False)
        pixels=np.empty(80*80*4,np.float32)
        img.pixels.foreach_get(pixels);bpy.data.images.remove(img)
        sheet[(7-d)*80:(8-d)*80,col*80:(col+1)*80]=a.outline(pixels.reshape(80,80,4))
    print("LEBELLIA_MOUSE_DIRECTION",d,flush=True)
out=bpy.data.images.new("LebelliaSurveyor",1200,640,alpha=True)
out.pixels.foreach_set(sheet.ravel())
out.filepath_raw=str(OUT/("mouse_"+variant+"_surveyor_r2.png"));out.file_format="PNG";out.save()
print("LEBELLIA_MOUSE_R2_RENDERED",flush=True)
