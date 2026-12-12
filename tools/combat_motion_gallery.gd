extends SceneTree
## Render the new actual game cues and hero frames in an isolated QA gallery.
const Cue=preload("res://scripts/combat_cue.gd")
const Motion=preload("res://scripts/combat_motion.gd")
const Hero=preload("res://scripts/hero.gd")
const Skills=preload("res://scripts/skills.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var output:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if output.is_empty() or not DirAccess.dir_exists_absolute(output):quit(2);return
	DisplayServer.window_set_size(Vector2i(1280,720))
	var stage:=Node3D.new()
	root.add_child(stage)
	var camera:=Camera3D.new()
	stage.add_child(camera)
	camera.position=Vector3(0,15,17)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=12.6
	camera.look_at(Vector3(0,0,0))
	camera.current=true
	var world:=WorldEnvironment.new()
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("#18292a")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color.WHITE
	env.ambient_light_energy=.8
	world.environment=env
	stage.add_child(world)
	var floor:=MeshInstance3D.new()
	var plane:=PlaneMesh.new()
	plane.size=Vector2(34,22)
	floor.mesh=plane
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=Color("#344b40")
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	floor.material_override=mat
	stage.add_child(floor)
	var ultimates:bool="--ultimates" in OS.get_cmdline_user_args()
	var cls:Array=Skills.KITS.keys()
	for i in cls.size():
		for j in 2:
			var x:=float(i-2)*3.8
			var z:=float(j)*4.8-2.4
			var at:=Vector3(x,0,z)
			var id:="48" if ultimates else str(49+j)
			var a:Dictionary=Skills.effective(cls[i],Skills.blank(),id)
			a.fx_tier=2
			var sprite:=Sprite3D.new()
			sprite.texture=Hero.sheet_frame(cls[i],0,11+j)
			sprite.pixel_size=.027
			sprite.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
			sprite.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
			sprite.position=at+Vector3(0,1.2,-.35)
			stage.add_child(sprite)
			var cue=Cue.spawn(stage,Motion.profile(cls[i],a),at+Vector3(0,0,.4),Vector3(0,0,1),"cast" if ultimates and j==0 else "impact",1.15,false,false)
			if cue==null:quit(1);return
			# Freeze the same actual rendered cue at a representative visible phase.
			cue.set_process(false)
			cue.scale=Vector3.ONE*1.15
			var label:=Label3D.new()
			label.text=cls[i].capitalize()+"\n"+str(a.name)+("\n"+("Cast" if j==0 else "Impact") if ultimates else "")
			label.font_size=36
			label.pixel_size=.008
			label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			label.outline_size=8
			label.position=at+Vector3(0,.1,1.95)
			stage.add_child(label)
	for i in 10:await process_frame
	await RenderingServer.frame_post_draw
	var img:Image=root.get_texture().get_image()
	if img==null or img.is_empty() or img.save_png(output.path_join("ultimate_motion_gallery.png" if ultimates else "combat_motion_gallery.png"))!=OK:
		push_error("COMBAT_MOTION_GALLERY capture unavailable")
		quit(1);return
	print("COMBAT_MOTION_GALLERY_PASS 10 native action samples")
	quit(0)
