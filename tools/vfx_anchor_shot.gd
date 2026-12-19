extends SceneTree
## QA shot: the 12 VFX anchors at an animated pose (t=2.5 s of
## vfx_anchor_motion pose_at: spin/sway + pulse applied).
## Run: godot --path . --script res://tools/vfx_anchor_shot.gd -- <out.png>
const Scenery := preload("res://scripts/scenery.gd")
const Motion := preload("res://scripts/vfx_anchor_motion.gd")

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
	var scenery = Scenery.new()
	for i in Scenery.VFX_PLAN.size():
		var row: Array = Scenery.VFX_PLAN[i]
		var kind: String = row[0]
		var c := Vector3((i % 4) * 4.2 - 6.3, 0, (i / 4) * 4.6 - 4.6)
		var floor_mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(3.8, 0.2, 4.2)
		floor_mi.mesh = bm
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("5d6b52") if i % 2 == 0 else Color("6f7d8a")
		floor_mi.material_override = mat
		floor_mi.position = c + Vector3(0, -0.1, 0)
		world.add_child(floor_mi)
		var mi := MeshInstance3D.new()
		mi.mesh = scenery.mesh_of("vfx/" + kind)
		mi.material_override = Scenery.vertex_material(false)
		var pose := Motion.pose_at(kind, 2.5, float(i) * 1.7)
		mi.position = c
		mi.rotation.y = row[4] + pose.x
		mi.scale = Vector3.ONE * row[3] * pose.y
		world.add_child(mi)
		var label := Label3D.new()
		label.text = kind
		label.font_size = 48
		label.pixel_size = 0.006
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.modulate = Color("ffe9a8")
		label.position = c + Vector3(0, 0.35, 2.0)
		world.add_child(label)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 15, 16)
	cam.look_at_from_position(cam.position, Vector3(0, 0, -0.5), Vector3.UP)
	cam.fov = 42
	world.add_child(cam)
	cam.current = true
	for n in 8:
		await process_frame
	var args := OS.get_cmdline_user_args()
	var out := args[0] if args.size() > 0 else "/tmp/vfx_anchors.png"
	root.get_texture().get_image().save_png(out)
	print("vfx anchor shot: ", out)
	quit(0)
