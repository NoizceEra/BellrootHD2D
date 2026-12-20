extends SceneTree
## QA shot: the four settlement fauna critters (enlarged x4 on plinths;
## in game they are <0.4 m and now range-cull 48 m / 32 m Lite).
## Run: godot --path . --script res://tools/settlement_fauna_shot.gd -- <out.png>
const Fauna := preload("res://scripts/settlement_fauna.gd")
const IDS := ["lebellia", "willowmere", "cloudgrove", "underroot"]
const NAMES := ["Lebellia finch", "Willowmere skater", "Cloudgrove moth", "Underroot beetle"]

func _initialize() -> void:
	var world := Node3D.new()
	root.add_child(world)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("1b2438")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("cfd9e8")
	e.ambient_light_energy = 0.9
	env.environment = e
	world.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -30, 0)
	sun.light_energy = 1.1
	world.add_child(sun)
	for i in IDS.size():
		var c := Vector3((i % 2) * 7.0 - 3.5, 0, (i / 2) * 6.0 - 3.0)
		var floor_mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(6, 0.2, 5)
		floor_mi.mesh = bm
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("8d7a5c") if i % 2 == 0 else Color("6f7d8a")
		floor_mi.material_override = mat
		floor_mi.position = c + Vector3(0, -0.1, 0)
		world.add_child(floor_mi)
		var host := Node3D.new()
		world.add_child(host)
		var fauna: Node3D = Fauna.attach(host, IDS[i], false)
		fauna.position = c
		for j in fauna.actors.size():
			var a: Node3D = fauna.actors[j]
			a.position = Vector3((j - 1) * 1.9, 0.55 if IDS[i] == "cloudgrove" else 0.05, 0)
			a.scale = Vector3.ONE * 4.0
			a.rotation.y = 0.5
		var label := Label3D.new()
		label.text = NAMES[i]
		label.font_size = 64
		label.pixel_size = 0.008
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.modulate = Color("ffe9a8")
		label.position = c + Vector3(0, 1.5, 2.9)
		world.add_child(label)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 13, 14)
	cam.look_at_from_position(cam.position, Vector3(0, 0, -0.5), Vector3.UP)
	cam.fov = 42
	world.add_child(cam)
	cam.current = true
	for n in 8:
		await process_frame
	var args := OS.get_cmdline_user_args()
	var out := args[0] if args.size() > 0 else "/tmp/settlement_fauna.png"
	root.get_texture().get_image().save_png(out)
	print("settlement fauna shot: ", out)
	quit(0)
