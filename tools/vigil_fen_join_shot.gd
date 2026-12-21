extends SceneTree
## QA shot: LanternVigil + FenGather/FenRepair after in-place join
## (vigil 8 prims -> 2 meshes, gathers/repairs stamped 58+6
## shadow-off, same look, fixed authored-style camera, 2.5D frame).
## Run: xvfb-run -a godot --rendering-method gl_compatibility \
##   --path . --script res://tools/vigil_fen_join_shot.gd -- <out.png>
const StaticBatch := preload("res://scripts/static_batch.gd")
func _cyl(parent: Node3D, pos: Vector3, top: float, bottom: float,
		height: float, mat: Material) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = 12
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
func _label(parent: Node3D, text: String, pos: Vector3) -> void:
	var label := Label3D.new()
	label.text = text
	label.font_size = 48
	label.pixel_size = 0.01
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color("20304a")
	label.position = pos
	parent.add_child(label)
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
	gm.albedo_color = Color("7d9b6a")
	ground.material_override = gm
	world.add_child(ground)
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color("6e4628")
	wood.roughness = 0.9
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color("c5edac")
	glow.emission_enabled = true
	glow.emission = Color("c5edac")
	glow.emission_energy_multiplier = 0.5
	# LanternVigil as built in willowmere._vigil, joined in place.
	var vigil := Node3D.new()
	vigil.name = "LanternVigil"
	vigil.position = Vector3(-4.5, 0, 0)
	world.add_child(vigil)
	for off in [Vector3(-.75, 0, 0), Vector3(.75, 0, 0),
			Vector3(0, 0, -.75), Vector3(0, 0, .75)]:
		_cyl(vigil, off + Vector3(0, .55, 0), .13, .18, 1.1, wood)
		_cyl(vigil, off + Vector3(0, 1.22, 0), .19, .22, .24, glow)
	StaticBatch.join_toggle_holder(vigil)
	_label(world, "LanternVigil\n8 prims -> 2", Vector3(-4.5, 2.6, 0))
	# FenGather marker as built in willowmere_fen.build.
	var gather := Node3D.new()
	gather.name = "FenGather_fen_reeds"
	gather.position = Vector3(0.5, 0, 0)
	world.add_child(gather)
	_cyl(gather, Vector3(0, .3, 0), .21, .28, .6, wood)
	_cyl(gather, Vector3(0, .68, 0), .15, .22, .22, glow)
	StaticBatch.join_toggle_holder(gather)
	_label(world, "FenGather x5\nstamped 58+6", Vector3(0.5, 2.2, 0))
	# FenRepair sluice cap.
	var repair := Node3D.new()
	repair.position = Vector3(4.5, 0, 0)
	world.add_child(repair)
	_cyl(repair, Vector3(0, .17, 0), .38, .38, .34, glow)
	StaticBatch.join_toggle_holder(repair)
	_label(world, "FenRepair x2\nstamped 58+6", Vector3(4.5, 1.8, 0))
	var cam := Camera3D.new()
	cam.position = Vector3(0, 4.6, 7.2)
	cam.look_at_from_position(cam.position, Vector3(0, 0.6, 0), Vector3.UP)
	cam.fov = 46
	world.add_child(cam)
	cam.current = true
	for n in 10:
		await process_frame
	var args := OS.get_cmdline_user_args()
	var out := args[0] if args.size() > 0 else "/tmp/vigil_fen_join.png"
	root.get_texture().get_image().save_png(out)
	print("vigil fen join shot: ", out)
	quit(0)
