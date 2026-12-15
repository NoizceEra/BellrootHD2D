extends SceneTree
const Court=preload("res://scripts/settlement_quiet_corner.gd")
const Lite=preload("res://scripts/lite.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var qa:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if qa.is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="" or DisplayServer.get_name()=="headless":quit(2);return
	Lite.cached=0
	var host:=Node3D.new();root.add_child(host)
	var env:=WorldEnvironment.new();env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("24373c")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("e0e2ce")
	env.environment.ambient_light_energy=.7
	host.add_child(env)
	var sun:=DirectionalLight3D.new();sun.rotation_degrees=Vector3(-50,-28,0);sun.light_color=Color("fff0c8");sun.light_energy=1.3;host.add_child(sun)
	var camera:=Camera3D.new();host.add_child(camera)
	camera.position=Vector3(3.0,3.6,5.7);camera.look_at(Vector3(0,.7,0));camera.projection=Camera3D.PROJECTION_ORTHOGONAL;camera.size=4.6;camera.current=true
	var ground:=MeshInstance3D.new();var floor_mesh:=BoxMesh.new();floor_mesh.size=Vector3(5,.12,4);ground.mesh=floor_mesh;ground.position.y=-.065
	var mat:=StandardMaterial3D.new();mat.albedo_color=Color("566f60");ground.material_override=mat;host.add_child(ground)
	for id in Court.PROFILES:
		var group:=Court.attach(host,id,false);group.position=Vector3.ZERO;group.animate_at(7.0,false)
		for j in 6:await process_frame
		await RenderingServer.frame_post_draw
		if root.get_texture().get_image().save_png(qa.path_join("retreat_"+id+".png"))!=OK:quit(3);return
		print("RETREAT_CAPTURE ",id)
		group.free()
	print("RETREAT_VISUAL_PASS")
	quit(0)
