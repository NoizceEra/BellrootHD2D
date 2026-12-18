extends SceneTree
## QA shot: Lumenwater Silt kit as placed in Underroot Lumenwater
## (story_kit_props UNDERROOT_PLANS["underroot_lumenwater"]), aerial
## over the 40x26 region with cross roads, spring and south pools.
## Run: godot --path . --script res://tools/lumenwater_silt_shot.gd -- <out.png>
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

func _initialize() -> void:
	root.size = Vector2i(1600, 900)
	var world := Node3D.new()
	root.add_child(world)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("1d2b33")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("cfe8dd")
	e.ambient_light_energy = 0.95
	env.environment = e
	world.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -30, 0)
	sun.light_energy = 1.1
	world.add_child(sun)
	_box(world, Vector3(0, -0.11, 0), Vector3(41, 0.2, 27), "375c62")
	_box(world, Vector3(0, 0.0, 0), Vector3(37, 0.09, 3.7), "a4b7b0")
	_box(world, Vector3(0, 0.0, 0), Vector3(3.8, 0.09, 23), "a4b7b0")
	for side in [-1, 1]:
		for i in 6:
			var x: float = side * (3.6 + float(i) * 2.6)
			var z: float = 6.2 + sin(float(i) * 0.8) * 1.3
			_box(world, Vector3(x, 0.02, z), Vector3(3.0, 0.08, 4.0), "306d79")
	var spring := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 1.35
	cyl.bottom_radius = 1.65
	cyl.height = 0.4
	spring.mesh = cyl
	var smat := StandardMaterial3D.new()
	smat.albedo_color = Color("84dfc9")
	spring.material_override = smat
	spring.position = Vector3(0, 0.2, -4)
	world.add_child(spring)
	for row in Props.UNDERROOT_PLANS["underroot_lumenwater"]:
		var scene := load("res://art/models/" + row[0] + "/" + row[1] + ".glb") as PackedScene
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
		label.font_size = 40
		label.pixel_size = 0.008
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.modulate = Color("eafff5")
		label.outline_size = 8
		label.position = Vector3(row[2], 3.6, row[3])
		world.add_child(label)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 34, 30)
	cam.look_at_from_position(cam.position, Vector3(0, 0, -1), Vector3.UP)
	cam.fov = 46
	world.add_child(cam)
	cam.current = true
	for n in 8:
		await process_frame
	var img := root.get_texture().get_image()
	img.save_png(OS.get_cmdline_user_args()[0])
	print("shot saved ", img.get_size())
	quit(0)
