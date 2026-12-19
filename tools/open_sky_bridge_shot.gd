extends SceneTree
## QA shot: Open Sky Bridge kit as placed in Great Plains
## (story_kit_props PLAINS_PLANS["great_plains"]), aerial over the
## east bridgehead + south-east muster green with the winding road
## and existing outerwatch bridgehead props as unlabelled context.
## Run: godot --path . --script res://tools/open_sky_bridge_shot.gd -- <out.png>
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

func _prop(world: Node3D, kit: String, kind: String, at: Vector3,
		scale: float, yaw: float, label_text: String) -> void:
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
	if label_text != "":
		var label := Label3D.new()
		label.text = label_text
		label.font_size = 44
		label.pixel_size = 0.011
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.modulate = Color("fff6d8")
		label.outline_size = 8
		label.position = at + Vector3(0, 4.8, 0)
		world.add_child(label)

func _initialize() -> void:
	root.size = Vector2i(1600, 1200)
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
	var title := Label3D.new()
	title.text = "Great Plains east - open sky bridge placed"
	title.font_size = 64
	title.pixel_size = 0.016
	title.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	title.modulate = Color("5a4310")
	title.outline_size = 8
	title.position = Vector3(28, 3.0, -30.5)
	world.add_child(title)
	for row in Props.PLAINS_PLANS["great_plains"]:
		var labelled: bool = row[0] == "open_sky_bridge"
		_prop(world, row[0], row[1], Vector3(row[2], 0, row[3]),
			row[5], row[4], row[1] if labelled else "")
	var cam := Camera3D.new()
	cam.position = Vector3(27, 36, 27)
	cam.look_at_from_position(cam.position, Vector3(27, 0, -3), Vector3.UP)
	cam.fov = 50
	world.add_child(cam)
	cam.current = true
	for n in 8:
		await process_frame
	var img := root.get_texture().get_image()
	img.save_png(OS.get_cmdline_user_args()[0])
	print("shot saved ", img.get_size())
	quit(0)
