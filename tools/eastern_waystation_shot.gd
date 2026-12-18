extends SceneTree
## QA shot: Eastern Waystation kit as placed in Windgrass Reach
## (story_kit_props PLAINS_PLANS["windgrass"]), SE terrace camp +
## north roadside markers, with road/platform/shrine markers.
## Run: godot --path . --script res://tools/eastern_waystation_shot.gd -- <out.png>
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
	# Windgrass east ground, road band, waystation platform, shrine.
	_box(world, Vector3(31, -0.11, 10), Vector3(42, 0.2, 42), "a0a257")
	_box(world, Vector3(31, 0.0, 0.5), Vector3(42, 0.09, 4.5), "b08a5a")
	_box(world, Vector3(28, 0.35, 13), Vector3(7, 0.7, 5), "858376")
	_box(world, Vector3(21, 0.8, 11), Vector3(1.2, 1.6, 1.2), "a77c48")
	for row in Props.PLAINS_PLANS["windgrass"]:
		if row[0] != "eastern_waystation":
			continue
		var scene := load("res://art/models/eastern_waystation/%s.glb"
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
		label.pixel_size = 0.008
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.modulate = Color("fff6d8")
		label.outline_size = 8
		label.position = Vector3(row[2], 3.6, row[3])
		world.add_child(label)
	var cam := Camera3D.new()
	cam.position = Vector3(31, 34, 52)
	cam.look_at_from_position(cam.position, Vector3(31, 0, 12), Vector3.UP)
	cam.fov = 42
	world.add_child(cam)
	cam.current = true
	for n in 8:
		await process_frame
	var img := root.get_texture().get_image()
	img.save_png(OS.get_cmdline_user_args()[0])
	print("shot saved ", img.get_size())
	quit(0)
