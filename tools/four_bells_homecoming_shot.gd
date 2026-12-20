extends SceneTree
## QA shot: Four Bells Homecoming kit as placed in Chimecross
## (scenery FOUR_BELLS_HOMECOMING_PLAN), aerial panel with village
## walls; homecoming props labelled, market + picture-book props
## unlabelled context. Run:
## godot --path . --script res://tools/four_bells_homecoming_shot.gd -- <out.png>
const Scenery := preload("res://scripts/scenery.gd")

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
	e.background_color = Color("1a241c")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("e8e4d8")
	e.ambient_light_energy = 0.95
	env.environment = e
	world.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -30, 0)
	sun.light_energy = 1.1
	world.add_child(sun)
	# Chimecross rect x -24..8, z -25..27.
	_box(world, Vector3(-8, -0.11, 1), Vector3(34, 0.2, 54), "5c8a4a")
	# Village walls (chimecross_walls BOUNDS x -20.7..4.1, z -16.4..14).
	_box(world, Vector3(-8.3, 0.4, -16.4), Vector3(24.8, 0.8, 0.7), "9a958a")
	_box(world, Vector3(-8.3, 0.4, 14.0), Vector3(24.8, 0.8, 0.7), "9a958a")
	_box(world, Vector3(-20.7, 0.4, -1.2), Vector3(0.7, 0.8, 30.4), "9a958a")
	_box(world, Vector3(4.1, 0.4, -1.2), Vector3(0.7, 0.8, 30.4), "9a958a")
	# West cobble arrival path + mill pond.
	_box(world, Vector3(-8, 0.0, 1.2), Vector3(34, 0.09, 2.4), "b8ab8c")
	_box(world, Vector3(-11, 0.0, 18), Vector3(5.6, 0.09, 5.6), "6fa8b8")
	_label(world, "Chimecross - four bells homecoming placed",
		Vector3(-8, 2.0, -28.5), "ffe9b0", 64)
	for row in Scenery.CHIMECROSS_MARKET_PLAN:
		_prop(world, "chimecross_market", row[0],
			Vector3(row[1], 0, row[2]), row[3], row[4])
	for row in Scenery.PICTURE_BOOK_PLAN:
		_prop(world, "picture_book", row[0],
			Vector3(row[1], 0, row[2]), row[3], row[4])
	for row in Scenery.WREN_EPILOGUE_PLAN:
		_prop(world, "wren_epilogue", row[0],
			Vector3(row[1], 0, row[2]), row[3], row[4])
	for row in Scenery.FOUR_BELLS_HOMECOMING_PLAN:
		_prop(world, "four_bells_homecoming", row[0],
			Vector3(row[1], 0, row[2]), row[3], row[4])
		_label(world, row[0], Vector3(row[1], 4.2, row[2]), "fff3d6", 40)
	var cam := Camera3D.new()
	cam.position = Vector3(-9, 46, 42)
	cam.look_at_from_position(cam.position, Vector3(-9, 0, -1), Vector3.UP)
	cam.fov = 50
	world.add_child(cam)
	cam.current = true
	for n in 8:
		await process_frame
	var img := root.get_texture().get_image()
	img.save_png(OS.get_cmdline_user_args()[0])
	print("shot saved ", img.get_size())
	quit(0)
