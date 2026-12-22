extends SceneTree
## QA shot: hinterland district join (placement 2026-12-22) — the
## three fen districts after cluster primitives join per
## material/cell (72 -> 15 meshes, prims identical).
## Run: xvfb-run -a godot --rendering-method gl_compatibility \
##   --path . --script res://tools/hinterland_district_join_shot.gd -- <out.png>
const S := preload("res://scripts/hinterland_scenery.gd")
const D := preload("res://scripts/hinterland_data.gd")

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
	# District ground patches at authored rects, then districts().
	for row in D.FEN:
		var r: Rect2 = row[1]
		var c := r.get_center()
		var ground := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(r.size.x, 0.2, r.size.y)
		ground.mesh = bm
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(row[2])
		ground.material_override = mat
		ground.position = Vector3(c.x, -0.1, c.y)
		world.add_child(ground)
	S.districts(world, "willowmere", Vector3.ZERO, false, false)
	var cam := Camera3D.new()
	cam.position = Vector3(62, 17, 12)
	cam.look_at_from_position(cam.position, Vector3(62, 0, -7), Vector3.UP)
	cam.fov = 42
	world.add_child(cam)
	cam.current = true
	for n in 8:
		await process_frame
	var args := OS.get_cmdline_user_args()
	var out := args[0] if args.size() > 0 else "/tmp/hinterland_district_join.png"
	root.get_texture().get_image().save_png(out)
	print("hinterland district join shot: ", out)
	quit(0)
