extends SceneTree
## QA shot: the 9 hinterland domiciles (range-culled 62m/40m Lite,
## placement 2026-12-19) in a 3x3 grid, one row per region.
## Run: xvfb-run godot --resolution 1600x1200 --path . --script res://tools/hinterland_domiciles_shot.gd -- <out.png>
const Sites := preload("res://scripts/hinterland_sites.gd")
const Arch := preload("res://scripts/hinterland_architecture.gd")

func _initialize() -> void:
	root.size = Vector2i(1600, 1200)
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
	var ids := Sites.SITES.keys()
	for i in ids.size():
		var id: String = ids[i]
		var site: Dictionary = Sites.SITES[id].duplicate()
		var c := Vector3((i % 3) * 9.0 - 9.0, 0, (i / 3) * 10.0 - 10.0)
		site.door = c
		var floor_mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(8.4, 0.2, 9.4)
		floor_mi.mesh = bm
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("7d8a6f") if i % 2 == 0 else Color("6f7d8a")
		floor_mi.material_override = mat
		floor_mi.position = c + Vector3(0, -0.1, -1.2)
		world.add_child(floor_mi)
		var label := Label3D.new()
		label.text = id
		label.font_size = 72
		label.pixel_size = 0.008
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.modulate = Color("ffe9a8")
		label.position = c + Vector3(0, 4.1, -2.0)
		world.add_child(label)
		Arch.exterior(world, id, site, false)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 30, 30)
	cam.look_at_from_position(cam.position, Vector3(0, 0, -2), Vector3.UP)
	cam.fov = 42
	world.add_child(cam)
	cam.current = true
	for n in 8:
		await process_frame
	var img := root.get_texture().get_image()
	img.save_png(OS.get_cmdline_user_args()[0])
	print("shot saved ", img.get_size())
	quit(0)
