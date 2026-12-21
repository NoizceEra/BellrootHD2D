extends SceneTree
## QA shot: streamed nested-prim join — Great Plains frontier after
## region_stream._join_streamed (245 -> ~140 surfaces, same look,
## fixed authored-style camera, 2.5D diorama frame).
## Run: xvfb-run -a godot --rendering-method gl_compatibility \
##   --path . --script res://tools/streamed_join_shot.gd -- <out.png>
func _initialize() -> void:
	var world := Node3D.new()
	root.add_child(world)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("a8c8e0")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("e8f0f8")
	e.ambient_light_energy = 0.85
	env.environment = e
	world.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -32, 0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	world.add_child(sun)
	var frontier: Node3D = load("res://scripts/underroot/great_plains_region.gd").build(false)
	var group := Node3D.new()
	group.name = "Region_frontier"
	world.add_child(group)
	group.add_child(frontier)
	preload("res://scripts/static_batch.gd").merge(group)
	var stream = preload("res://scripts/region_stream.gd").new()
	stream._join_streamed(group)
	var meshes := group.find_children("*", "MeshInstance3D", true, false).size()
	var label := Label3D.new()
	label.text = "frontier joined: %d surfaces (was 245)" % meshes
	label.font_size = 64
	label.pixel_size = 0.012
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color("20304a")
	label.position = Vector3(0, 13, -6)
	world.add_child(label)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 26, 34)
	cam.look_at_from_position(cam.position, Vector3(0, 0, -4), Vector3.UP)
	cam.fov = 46
	world.add_child(cam)
	cam.current = true
	for n in 10:
		await process_frame
	var args := OS.get_cmdline_user_args()
	var out := args[0] if args.size() > 0 else "/tmp/streamed_join.png"
	root.get_texture().get_image().save_png(out)
	print("streamed join shot: ", out, " meshes=", meshes)
	quit(0)
