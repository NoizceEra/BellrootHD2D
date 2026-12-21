extends SceneTree
## QA shot: Lebellia festival seasons + caravan after merged join
## (22/29 prims -> 1 surface each, same look, fixed authored-style
## camera, 2.5D diorama frame).
## Run: xvfb-run -a godot --rendering-method gl_compatibility \
##   --path . --script res://tools/lebellia_festival_join_shot.gd -- <out.png>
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
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(30, 16)
	ground.mesh = plane
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color("8aa873")
	ground.material_override = gm
	world.add_child(ground)
	var city = preload("res://scripts/lebellia.gd")
	var names := ["Seedwake", "Highbough", "Harvestsong", "Stillwater"]
	for i in names.size():
		var node: Node3D = city._joined_model(
			"res://art/living_world/models/season_" + names[i].to_lower() + ".glb", names[i])
		node.position = Vector3(-7.5 + i * 5.0, 0, -2.5)
		world.add_child(node)
		var label := Label3D.new()
		label.text = names[i] + "\n22 prims -> 1"
		label.font_size = 48
		label.pixel_size = 0.01
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.modulate = Color("20304a")
		label.position = Vector3(-7.5 + i * 5.0, 3.4, -2.5)
		world.add_child(label)
	var caravan: Node3D = city._joined_model(
		"res://art/living_world/models/windwright_caravan.glb", "LebelliaParkedCaravan")
	caravan.position = Vector3(0, 0, 3.5)
	world.add_child(caravan)
	var clabel := Label3D.new()
	clabel.text = "windwright caravan\n29 prims -> 1"
	clabel.font_size = 48
	clabel.pixel_size = 0.01
	clabel.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	clabel.modulate = Color("20304a")
	clabel.position = Vector3(0, 2.6, 3.5)
	world.add_child(clabel)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 11, 15)
	cam.look_at_from_position(cam.position, Vector3(0, 0.8, 0), Vector3.UP)
	cam.fov = 46
	world.add_child(cam)
	cam.current = true
	for n in 10:
		await process_frame
	var args := OS.get_cmdline_user_args()
	var out := args[0] if args.size() > 0 else "/tmp/lebellia_festival_join.png"
	root.get_texture().get_image().save_png(out)
	print("lebellia festival join shot: ", out)
	quit(0)
