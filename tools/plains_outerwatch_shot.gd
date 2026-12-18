extends SceneTree
## QA shot: Plains Outer Watch kit as placed in Great Plains
## (story_kit_props PLAINS_PLANS["great_plains"]), aerial over the
## whole 88x56 region with the winding road for context.
## Run: godot --path . --script res://tools/plains_outerwatch_shot.gd -- <out.png>
const Props := preload("res://scripts/underroot/story_kit_props.gd")
const Scenery := preload("res://scripts/scenery.gd")
const ROAD := [Vector2(-43, 0), Vector2(-32, 1.5), Vector2(-22, 5),
	Vector2(-10, 3), Vector2(1, -3.5), Vector2(13, 1.5), Vector2(24, -3),
	Vector2(33, -1), Vector2(43, 0)]

func _box(world: Node3D, at: Vector3, size: Vector3, color: String,
		yaw := 0.0) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(color)
	mi.material_override = mat
	mi.position = at
	mi.rotation.y = yaw
	world.add_child(mi)

func _initialize() -> void:
	root.size = Vector2i(1600, 900)
	var world := Node3D.new()
	root.add_child(world)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("bcd3e8")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("fff2d8")
	e.ambient_light_energy = 0.9
	env.environment = e
	world.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -30, 0)
	sun.light_energy = 1.1
	world.add_child(sun)
	# Plains ground + winding road ribbon.
	_box(world, Vector3(0, -0.11, 0), Vector3(90, 0.2, 58), "c2b06a")
	for i in ROAD.size() - 1:
		var a: Vector2 = ROAD[i]
		var b: Vector2 = ROAD[i + 1]
		var mid := (a + b) / 2.0
		_box(world, Vector3(mid.x, 0.0, mid.y),
			Vector3(a.distance_to(b) + 1.0, 0.09, 4.2), "b39b72",
			-atan2(b.y - a.y, b.x - a.x))
	for row in Props.PLAINS_PLANS["great_plains"]:
		if row[0] != "plains_outerwatch":
			continue
		var scene := load("res://art/models/plains_outerwatch/%s.glb"
			% row[1]) as PackedScene
		var node := scene.instantiate() as Node3D
		node.position = Vector3(row[2], 0, row[3])
		node.rotation.y = row[4]
		node.scale = Vector3.ONE * row[5]
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var label := Label3D.new()
		label.text = row[1]
		label.font_size = 48
		label.pixel_size = 0.011
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.modulate = Color("fff6d8")
		label.outline_size = 8
		label.position = Vector3(row[2], 4.6, row[3])
		world.add_child(label)
	# Optional second arg: "east" frames the bridgehead/skyline trio,
	# default frames the west gate + rest camp + streamer pole.
	var args := OS.get_cmdline_user_args()
	var east: bool = args.size() > 1 and args[1] == "east"
	var cam := Camera3D.new()
	if east:
		cam.position = Vector3(34, 26, 12)
		cam.look_at_from_position(cam.position, Vector3(34, 0, -13), Vector3.UP)
	else:
		cam.position = Vector3(-20, 36, 36)
		cam.look_at_from_position(cam.position, Vector3(-20, 0, 2), Vector3.UP)
	cam.fov = 46
	world.add_child(cam)
	cam.current = true
	for n in 8:
		await process_frame
	var img := root.get_texture().get_image()
	img.save_png(OS.get_cmdline_user_args()[0])
	print("shot saved ", img.get_size())
	quit(0)
