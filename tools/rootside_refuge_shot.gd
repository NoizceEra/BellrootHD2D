extends SceneTree
## QA shot: Rootside Refuge kit as placed in underroot_refuge
## (story_kit_props UNDERROOT_PLANS), aerial panel with road,
## service blocks and glowcap row; rootside props labelled,
## story/brass/hollow props unlabelled context. Run:
## godot --path . --script res://tools/rootside_refuge_shot.gd -- <out.png>
const Props := preload("res://scripts/underroot/story_kit_props.gd")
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

func _initialize() -> void:
	root.size = Vector2i(1600, 1200)
	var world := Node3D.new()
	root.add_child(world)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("1a2320")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("d8e8d8")
	e.ambient_light_energy = 0.95
	env.environment = e
	world.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -30, 0)
	sun.light_energy = 1.1
	world.add_child(sun)
	_box(world, Vector3(0, -0.11, 0), Vector3(41, 0.2, 27), "3d4a42")
	_box(world, Vector3(0, 0.0, 0), Vector3(38, 0.09, 4.2), "9aa79b")
	for x in [-10.0, 0.0, 10.0]:
		_box(world, Vector3(x, 1.1, -7.2), Vector3(6, 2.2, 3.8), "8a7a5f")
		_box(world, Vector3(x, 0.03, -2.8), Vector3(2.4, 0.06, 5.0),
			"9aa79b")
	for i in 7:
		_box(world, Vector3(-16.0 + i * 5.2, 0.25, 8.7),
			Vector3(0.7, 0.5, 0.7), "7fd8b0")
	_label(world, "underroot_refuge (Rootside Refuge)",
		Vector3(0, 2.0, -14.5), "ffe9b0", 64)
	for row in Props.UNDERROOT_PLANS["underroot_refuge"]:
		var scene := load("res://art/models/" + row[0] + "/" +
			row[1] + ".glb") as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		node.position = Vector3(row[2], 0, row[3])
		node.rotation.y = row[4]
		node.scale = Vector3.ONE * row[5]
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if row[0] == "rootside_refuge":
			_label(world, row[1],
				Vector3(row[2], 4.0, row[3]), "fff3d6", 40)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 42, 34)
	cam.look_at_from_position(cam.position, Vector3(0, 0, 0), Vector3.UP)
	cam.fov = 50
	world.add_child(cam)
	cam.current = true
	for n in 8:
		await process_frame
	var img := root.get_texture().get_image()
	img.save_png(OS.get_cmdline_user_args()[0])
	print("shot saved ", img.get_size())
	quit(0)
