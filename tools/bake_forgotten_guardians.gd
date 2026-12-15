extends SceneTree
## Offline atlas baker: actual Blender GLBs, rendered in 3D at original 80px cell scale.
const CitizenShader=preload("res://shaders/capital_species_3d.gdshader")
const CELL=96
const COLS=15
const PITCH=PI*24.0/180.0
var vp:SubViewport
var stage:Node3D
var material:ShaderMaterial
func _initialize()->void:call_deferred("run")
func pose(body:Node3D,col:int)->void:
	var skeletons:=body.find_children("*","Skeleton3D",true,false)
	if skeletons.is_empty():
		body.rotation.x=.012*sin(float(col%4)*TAU/4.0)
		return
	var sk:Skeleton3D=skeletons[0]
	var walk:=col>=4
	var phase:=float(col-4)*TAU/6.0 if walk else float(col)*TAU/4.0
	var stride:=sin(phase)*(.48 if walk else .035)
	for key in ["Leg0","Leg1","Arm0","Arm1","Torso","Head"]:
		var i:=sk.find_bone(key)
		if i<0:continue
		var angle:=0.0
		match key:
			"Leg0":angle=stride if walk else 0.0
			"Leg1":angle=-stride if walk else 0.0
			"Arm0":angle=-stride*.8
			"Arm1":angle=stride*.8
			"Torso":angle=.035*sin(phase*2.0) if walk else .018*sin(phase)
			"Head":angle=.04*cos(phase)
		sk.set_bone_pose_rotation(i,sk.get_bone_rest(i).basis.get_rotation_quaternion()*Quaternion(Vector3.RIGHT,angle))
func run()->void:
	var destination:=OS.get_environment("BELLROOT_PIXEL_BAKE_DIR")
	if destination.is_empty() or DisplayServer.get_name()=="headless":quit(2);return
	var manifest:Variant=JSON.parse_string(FileAccess.get_file_as_string("res://art/cloudgrove_forgotten/manifest.json"))
	vp=SubViewport.new()
	vp.size=Vector2i(CELL*COLS,CELL*8)
	vp.transparent_bg=true
	vp.own_world_3d=true
	vp.msaa_3d=Viewport.MSAA_DISABLED
	vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var cam:=Camera3D.new();vp.add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=16.0
	cam.position=Vector3(0,sin(PITCH),cos(PITCH))*24.0
	cam.look_at(Vector3.ZERO);cam.current=true
	var env:=WorldEnvironment.new();env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color(0,0,0,0)
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("ded7e9")
	env.environment.ambient_light_energy=.62
	vp.add_child(env)
	var sun:=DirectionalLight3D.new();vp.add_child(sun)
	sun.rotation_degrees=Vector3(-46,-32,0);sun.light_energy=1.1
	var fill:=DirectionalLight3D.new();vp.add_child(fill)
	fill.rotation_degrees=Vector3(-25,145,0);fill.light_energy=.32
	material=ShaderMaterial.new();material.shader=CitizenShader
	var up:=Vector3(0,cos(PITCH),-sin(PITCH))
	var count:=0
	var only:=OS.get_environment("BELLROOT_PIXEL_BAKE_ONLY")
	for row in manifest:
		var id:String=row.id
		if not id.begins_with("forgotten_guardian_"):continue
		if only!="" and id!=only and not (only.ends_with("*") and id.begins_with(only.trim_suffix("*"))):continue
		stage=Node3D.new();vp.add_child(stage)
		var scene:=load("res://art/cloudgrove_forgotten/"+id+".glb") as PackedScene
		if scene==null:push_error("Missing "+id);quit(3);return
		for direction in 8:
			for col in COLS:
				var body:=scene.instantiate() as Node3D
				stage.add_child(body)
				body.rotation.y=direction*PI/4.0
				body.scale=Vector3.ONE*.76
				body.position=Vector3((col-7.0)*2.0,0,0)+up*((3.5-direction)*2.0-.70)
				for m in body.find_children("*","MeshInstance3D",true,false):
					m.material_override=material
					m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				body.rotation.x=.07*sin(float(col)*TAU/5.0)
				body.position.y+=.045*sin(float(col)*TAU/5.0)
				if col>=10:body.rotation.z=.12*sin(float(col-10)*PI/4.0)
		await process_frame
		await RenderingServer.frame_post_draw
		var image:=vp.get_texture().get_image()
		if image.is_empty() or image.save_png(destination.path_join(id+".png"))!=OK:quit(4);return
		stage.free()
		count+=1
		print("PIXEL_ATLAS ",id," ",count)
	print("PIXEL_BAKE_PASS ",count)
	quit(0)
