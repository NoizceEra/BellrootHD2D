extends SceneTree
## QA shot: Chimecross Market & Harvest kit as placed in the village
## (scenery CHIMECROSS_MARKET_PLAN), with cobbled square / west path /
## house markers for context.
## Run: godot --path . --script res://tools/chimecross_market_shot.gd -- <out.png>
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

func _initialize() -> void:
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
	# Village ground, cobbled square + west path, house blocks.
	_box(world, Vector3(-6, -0.11, -1), Vector3(34, 0.2, 36), "7fae5a")
	_box(world, Vector3(0, 0.0, 0.5), Vector3(9, 0.09, 7), "9a958c")
	_box(world, Vector3(-8, 0.0, 1.2), Vector3(8, 0.09, 1.4), "9a958c")
	for h in [[2.4, -5.8], [-2.6, -6.4], [-13.5, -2.5], [-15.0, 7.5], [-5.0, -13.0]]:
		_box(world, Vector3(h[0], 1.3, h[1]), Vector3(3.4, 2.6, 2.8), "e8dcc4")
		_box(world, Vector3(h[0], 2.9, h[1]), Vector3(3.8, 0.7, 3.2), "b5523c")
	for row in Scenery.CHIMECROSS_MARKET_PLAN:
		var scene := load("res://art/models/chimecross_market/%s.glb"
			% row[0]) as PackedScene
		var node := scene.instantiate() as Node3D
		node.position = Vector3(row[1], 0, row[2])
		node.rotation.y = row[4]
		node.scale = Vector3.ONE * row[3]
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var label := Label3D.new()
		label.text = row[0]
		label.font_size = 48
		label.pixel_size = 0.008
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.modulate = Color("fff6d8")
		label.outline_size = 8
		label.position = Vector3(row[1], 3.9, row[2])
		world.add_child(label)
	var cam := Camera3D.new()
	cam.position = Vector3(-6, 30, 34)
	cam.look_at_from_position(cam.position, Vector3(-6, 0, 0), Vector3.UP)
	cam.fov = 42
	world.add_child(cam)
	cam.current = true
	for n in 8:
		await process_frame
	var img := root.get_texture().get_image()
	img.save_png(OS.get_cmdline_user_args()[0])
	print("shot saved ", img.get_size())
	quit(0)
