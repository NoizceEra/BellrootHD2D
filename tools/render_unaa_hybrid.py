"""Original UNAA-XII three-dimensional character rig.
Uses the Bellroot render_heroes scene, primitive, toon and hard-alpha pipeline.
80px, 8 directions, four idle and six walk/stride frames; non-combat.
Run with Blender -b --factory-startup -t 2 --python-exit-code 1 -P ... -- REPO OUT
"""
import bpy, math, sys, tempfile
from pathlib import Path
import numpy as np
from mathutils import Vector
repo,out=map(Path,sys.argv[sys.argv.index("--")+1:])
sys.path.insert(0,str(repo/"tools"))
import render_heroes as a
out.mkdir(parents=True,exist_ok=True)
BRASS=(184,132,65); GOLD=(240,198,112); COPPER=(161,88,52)
INK=(45,40,53); STEEL=(75,92,100); TEAL=(65,116,111)
GLOW=(132,239,213); IVORY=(232,224,185); LEATHER=(112,72,44)
sc=a.setup_scene()
sc.render.threads_mode="FIXED";sc.render.threads=2
sc.render.resolution_percentage=100
root=a.pivot(None,(0,0,0));body=a.pivot(root,(0,0,.49))
head=a.pivot(body,(0,0,.64))
# Compass-bell head, sculpted brass shell, inset dark face, friendly glass eyes.
a.ball(head,(0,.015,.22),(.425,.345,.325),BRASS)
a.cone(head,(0,0,.035),.35,.39,.075,GOLD)
a.ball(head,(0,-.273,.20),(.332,.104,.209),INK)
for sign in [-1,1]:
 x=sign*.145
 a.ball(head,(x,-.355,.235),(.103,.046,.101),TEAL)
 a.ball(head,(x,-.390,.245),(.066,.025,.075),GLOW,True)
 a.ball(head,(x-.017,-.411,.271),(.019,.009,.021),IVORY,True)
 a.ball(head,(sign*.396,0,.19),(.079,.139,.144),COPPER)
 a.ball(head,(sign*.442,-.01,.19),(.027,.102,.103),GOLD)
# Delicate head crown, carved crest and compass sensor, not a weapon.
a.cone(head,(0,0,.51),.22,.13,.065,GOLD)
# Root-grown living crown: a small cream bellflower on a copper collar.
a.ball(head,(0,.015,.545),(.122,.105,.043),(64,111,66))
a.rod(head,(0,.015,.55),(-.035,.015,.675),.024,(73,138,70))
a.rod(head,(-.035,.015,.675),(-.015,.015,.75),.021,(99,164,83))
a.ball(head,(-.092,.012,.638),(.105,.042,.049),(86,154,72))
a.ball(head,(.070,.025,.675),(.093,.040,.047),(121,181,80))
for i in range(5):
 t=i*math.tau/5
 a.ball(head,(-.015+.062*math.cos(t),.015+.062*math.sin(t),.755),(.052,.052,.038),(248,223,153))
a.ball(head,(-.015,.015,.785),(.042,.042,.032),(231,157,56))

a.rod(head,(-.085,-.265,.09),(.085,-.265,.09),.013,GOLD)
# Torso: ribbed enamel shell, gold trim, visible luminous resonant heart.
a.ball(body,(0,.025,.25),(.36,.28,.36),TEAL)
a.cone(body,(0,0,-.015),.32,.35,.08,BRASS)
a.cone(body,(0,0,.49),.29,.22,.09,GOLD)
a.ball(body,(0,-.252,.27),(.248,.093,.25),BRASS)
a.ball(body,(0,-.331,.27),(.198,.05,.196),INK)
a.ball(body,(0,-.373,.27),(.151,.026,.151),GLOW,True)
needle=a.pivot(body,(0,-.407,.27))
a.rod(needle,(0,0,-.075),(0,0,.105),.018,INK)
a.ball(needle,(0,-.01,0),(.027,.018,.027),GOLD)
for i in range(8):
 t=i*math.tau/8
 a.ball(body,(.21*math.sin(t),-.337,.27+.21*math.cos(t)),(.023,.021,.023),GOLD)
# Condenser backpack: two copper chambers, teal sightglass and pipes.
a.box(body,(0,.255,.27),(.45,.29,.48),LEATHER)
for sign in [-1,1]:
 x=sign*.18
 a.cone(body,(x,.35,.26),.095,.095,.44,COPPER)
 for z in [.075,.44]:a.cone(body,(x,.35,z),.111,.111,.05,GOLD)
 a.rod(body,(x,.35,.48),(x,.32,.60),.036,BRASS)
 a.rod(body,(x,.32,.60),(sign*.30,.14,.60),.035,BRASS)
 a.rod(body,(sign*.30,.14,.60),(sign*.30,.10,.41),.035,BRASS)
 a.box(body,(x,.447,.27),(.062,.026,.22),TEAL)
 a.rod(body,(x,.468,.19),(x,.468,.34),.017,GLOW)
a.ball(body,(0,.43,.26),(.115,.042,.115),GOLD)
a.ball(body,(0,.47,.26),(.075,.019,.075),INK)
a.rod(body,(0,.494,.21),(.05,.494,.29),.012,IVORY)
# Decorated shoulders, piston forearms, walking legs, broad boots.
arms=[];legs=[]
for sign in [-1,1]:
 arm=a.pivot(body,(sign*.36,0,.39));arms.append(arm)
 a.ball(arm,(sign*.055,0,0),(.14,.145,.12),BRASS)
 a.cone(arm,(sign*.09,-.006,-.15),.062,.075,.22,STEEL)
 a.ball(arm,(sign*.095,-.01,-.26),(.095,.09,.095),GOLD)
 a.rod(arm,(sign*.14,.05,-.075),(sign*.14,.05,-.24),.028,COPPER)
 a.ball(arm,(sign*.11,-.035,-.37),(.115,.10,.10),BRASS)
 for j in [-1,0,1]:
  a.box(arm,(sign*.11+j*.047,-.08,-.425),(.03,.07,.06),STEEL)
 leg=a.pivot(root,(sign*.19,0,.48));legs.append(leg)
 a.cone(leg,(0,0,-.12),.073,.083,.23,STEEL)
 a.ball(leg,(0,-.012,-.24),(.095,.105,.092),BRASS)
 a.rod(leg,(sign*.06,.045,-.05),(sign*.06,.045,-.31),.031,COPPER)
 a.cone(leg,(0,0,-.33),.089,.07,.16,COPPER)
 a.ball(leg,(0,-.102,-.403),(.157,.205,.075),BRASS)
 a.box(leg,(0,-.14,-.446),(.26,.29,.04),INK)
 a.box(leg,(0,-.228,-.38),(.19,.06,.048),GOLD)
# Cartographer's leather map case, hanging engraved medallion and folded scroll.
a.box(body,(.31,.07,.085),(.17,.24,.25),LEATHER,(0,.12,-.1))
a.box(body,(.31,-.06,.16),(.16,.045,.10),BRASS)
a.cone(body,(-.30,.19,.10),.065,.065,.34,IVORY,(0,.25,0))
a.cone(body,(-.34,.19,.26),.076,.076,.04,GOLD,(0,.25,0))
a.box(body,(0,-.266,-.016),(.16,.035,.075),GOLD)
for x in [-.046,.005,.052]:a.box(body,(x,-.288,-.016),(.013,.02,.039),INK,(0,.18,0))
# True 3D directional frames; familiar orthographic camera and pixel outline.
def pose(col):
 body.location=(0,0,.49);body.rotation_euler=(0,0,0);head.rotation_euler=(0,0,0)
 for j,(arm,leg) in enumerate(zip(arms,legs)):
  arm.rotation_euler=(0,0,0);leg.rotation_euler=(0,0,0);leg.location=((-1 if j==0 else 1)*.19,0,.48)
 if col<4:
  t=col*math.tau/4
  body.location.z+=.018*math.sin(t);head.rotation_euler.z=.065*math.sin(t)
  arms[0].rotation_euler.x=.05*math.sin(t);arms[1].rotation_euler.x=-.05*math.sin(t)
 else:
  t=(col-4)*math.tau/6;v=math.sin(t)
  body.location.z+=.035*abs(math.cos(t));body.rotation_euler.y=.045*v
  head.rotation_euler.z=-.035*v
  for j,(arm,leg) in enumerate(zip(arms,legs)):
   sign=-1 if j==0 else 1
   leg.rotation_euler.x=.47*v*sign
   leg.location.z+=max(0.,math.cos(t)*sign)*.06
   arm.rotation_euler.x=-.36*v*sign
 needle.rotation_euler.y=t*.5
sc.render.image_settings.file_format="PNG"
# Save editable source with idle pose and camera, not a static illustration.
pose(0)
bpy.ops.wm.save_as_mainfile(filepath=str(out/"unaa_hybrid.blend"))
sheet=np.zeros((640,800,4),np.float32)
mesh_objects=[o for o in sc.objects if o.type=="MESH"]
tile_width=sc.camera.data.ortho_scale
sc.camera.data.ortho_scale=tile_width*10
sc.render.resolution_x=800
sc.render.resolution_y=80
for o in mesh_objects:o.hide_render=True
with tempfile.TemporaryDirectory(prefix="unaa-pixel-strips-") as tmp:
 sc.render.filepath=str(Path(tmp)/"row.png")
 for direction in range(8):
  root.rotation_euler.z=direction*math.pi/4
  clones=[]
  for col in range(10):
   pose(col);bpy.context.view_layer.update()
   for o in mesh_objects:
    world=o.matrix_world.copy()
    world.translation.x+=(col-4.5)*tile_width
    clone=o.copy();clone.parent=None;sc.collection.objects.link(clone);clone.matrix_world=world;clone.hide_render=False
    clones.append(clone)
  bpy.context.view_layer.update()
  bpy.ops.render.render(write_still=True)
  img=bpy.data.images.load(sc.render.filepath,check_existing=False)
  px=np.empty(80*800*4,np.float32);img.pixels.foreach_get(px);bpy.data.images.remove(img)
  row=px.reshape(80,800,4)
  for col in range(10):
   sheet[(7-direction)*80:(8-direction)*80,col*80:(col+1)*80]=a.outline(row[:,col*80:(col+1)*80].copy())
  for o in clones:bpy.data.objects.remove(o,do_unlink=True)
  print("UNAA_DIRECTION",direction,flush=True)
im=bpy.data.images.new("UNAA-XII 8x10",800,640,alpha=True)
im.pixels.foreach_set(sheet.ravel());im.filepath_raw=str(out/"unaa_hybrid.png");im.file_format="PNG";im.save()
print("UNAA_RENDER_COMPLETE",flush=True)
