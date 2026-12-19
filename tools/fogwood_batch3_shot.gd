extends SceneTree
## QA shot: Fogwood batch 3 kit as placed in Fogwood
## (scenery FOGWOOD_BATCH3_PLAN), aerial panel with north +
## cross roads and pond; batch 3 props labelled, wave1/wave2
## props unlabelled context. Run:
## godot --path . --script res://tools/fogwood_batch3_shot.gd -- <out.png>
const Scenery := preload("res://scripts/scenery.gd")
const Biome := preload("res://scripts/biome.gd")
## fogwood wave1/wave2 placements (scenery _fogwood_wave1/2).
const CONTEXT := [
	["fogwood_wave2", "veiled_chime_shrine", 48.0, -47.5],
	["fogwood_wave2", "spiderweb_arch", 16.0, -43.0],
	["fogwood_wave2", "quiet_bell_moss", 63.0, -45.0],
	["fogwood_wave2", "wick_lantern_workbench", 27.0, -30.5],
	["fogwood_wave2", "drowned_signpost", 56.0, -30.5],
	["fogwood_wave1", "hollow_log", 36.0, -46.0],
	["fogwood_wave1", "hollow_log", 66.0, -46.5],
	["fogwood_wave1", "echo_stone", 39.0, -27.0],
	["fogwood_wave1", "root_bench", 58.0, -27.5],
]

func _box(world: Node3D, at: Vector3, size: Vector3, color: String) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(color)
	mi.material_override = mat
	mi.position = at
	world.add_child(mi)

func _label(world: Node3D, text: String, at: Vector3, color: String,
		size: int) -> void:
	var label := Label3D.new()
	label.text = text
	label.font_size = size
	label.pixel_size = 0.016
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color(color)
	label.outline_size = 8
	label.position = at
	world.add_child(label)

func _prop(world: Node3D, kit: String, kind: String, at: Vector3,
		scale: float, yaw: float) -> void:
	var scene := load("res://art/models/" + kit + "/" + kind + ".glb") \
		as PackedScene
	if scene == null:
		return
	var node := scene.instantiate() as Node3D
	node.position = at
	node.rotation.y = yaw
	node.scale = Vector3.ONE * scale
	world.add_child(node)
	for mesh in node.find_children("*", "MeshInstance3D", true, false):
		mesh.material_override = Scenery.vertex_material(false)
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _initialize() -> void:
	root.size = Vector2i(1600, 1200)
	var world := Node3D.new()
	root.add_child(world)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("16211d")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("d8e8dc")
	e.ambient_light_energy = 0.95
	env.environment = e
	world.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -30, 0)
	sun.light_energy = 1.1
	world.add_child(sun)
	# Fogwood rect x 9..75, z -49.5..-20.5; pond at (48,-45).
	_box(world, Vector3(42, -0.11, -35), Vector3(70, 0.2, 31), "2e4a44")
	_box(world, Vector3(48, 0.0, -45), Vector3(5.6, 0.09, 5.6), "4a7a8c")
	for i in 70:
		var x := 7.5 + i
		_box(world, Vector3(x, 0.0, Biome.road_z(x, -1.0)),
			Vector3(1.05, 0.09, 3.2), "8a9a8c")
	for i in 28:
		var z := -49.5 + i
		_box(world, Vector3(Biome.cross_x(22.0, z), 0.0, z),
			Vector3(3.2, 0.09, 1.05), "8a9a8c")
	_label(world, "Fogwood - batch 3 placed", Vector3(42, 2.0, -17.5),
		"ffe9b0", 64)
	for row in CONTEXT:
		_prop(world, row[0], row[1],
			Vector3(row[2], 0, row[3]), 1.15, 0.0)
	for row in Scenery.FOGWOOD_BATCH3_PLAN:
		_prop(world, "fogwood_batch3", row[0],
			Vector3(row[1], 0, row[2]), row[3], row[4])
		_label(world, row[0], Vector3(row[1], 4.0, row[2]), "fff3d6", 40)
	var cam := Camera3D.new()
	cam.position = Vector3(42, 58, 14)
	cam.look_at_from_position(cam.position, Vector3(42, 0, -36), Vector3.UP)
	cam.fov = 44
	world.add_child(cam)
	cam.current = true
	for n in 8:
		await process_frame
	var img := root.get_texture().get_image()
	img.save_png(OS.get_cmdline_user_args()[0])
	print("shot saved ", img.get_size())
	quit(0)
