extends SceneTree
## QA shot: Orchard Boughs batch 2 kit as placed in Orchard Boughs
## (scenery ORCHARD_BOUGHS_BATCH2_PLAN), aerial panel with both
## roads; batch 2 props labelled, story-kit props unlabelled
## context. Run:
## godot --path . --script res://tools/orchard_boughs_batch2_shot.gd -- <out.png>
const Scenery := preload("res://scripts/scenery.gd")
const Biome := preload("res://scripts/biome.gd")
## orchard_boughs_story placements (scenery _orchard_boughs_story).
const STORY := [
	["streamer_pole_set", 14.0, -14.0], ["orchard_bell_post", 30.0, -15.0],
	["windbent_sapling", 37.0, -9.0], ["kind_scarecrow", 16.0, -8.0],
	["chorling_blossom_perch", 11.5, -16.0], ["wind_chime_post", 27.0, -7.0],
	["harvest_ladder_cart", 15.0, 6.0], ["cider_press", 29.0, 7.0],
	["fruit_crate_cluster", 17.0, 13.0], ["grafting_bench", 33.0, 4.0],
	["harvest_basket_cluster", 11.0, 15.0],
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
	e.background_color = Color("2a3324")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("e8f0d8")
	e.ambient_light_energy = 0.95
	env.environment = e
	world.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -30, 0)
	sun.light_energy = 1.1
	world.add_child(sun)
	# Orchard Boughs rect x 8..42, z -20..20.
	_box(world, Vector3(25, -0.11, 0), Vector3(36, 0.2, 42), "7c8a34")
	for i in 35:
		var x := 8.5 + i
		_box(world, Vector3(x, 0.0, Biome.middle_z(x)),
			Vector3(1.05, 0.09, 3.2), "cbb98a")
	for i in 41:
		var z := -19.5 + i
		_box(world, Vector3(Biome.cross_x(22.0, z), 0.0, z),
			Vector3(3.2, 0.09, 1.05), "cbb98a")
	_label(world, "Orchard Boughs - batch 2 placed", Vector3(25, 2.0, -22.5),
		"ffe9b0", 64)
	for row in STORY:
		_prop(world, "orchard_boughs_story", row[0],
			Vector3(row[1], 0, row[2]), 1.15, 0.0)
	for row in Scenery.ORCHARD_BOUGHS_BATCH2_PLAN:
		_prop(world, "orchard_boughs_batch2", row[0],
			Vector3(row[1], 0, row[2]), row[3], row[4])
		_label(world, row[0], Vector3(row[1], 4.0, row[2]), "fff3d6", 40)
	var cam := Camera3D.new()
	cam.position = Vector3(25, 52, 38)
	cam.look_at_from_position(cam.position, Vector3(25, 0, -2), Vector3.UP)
	cam.fov = 46
	world.add_child(cam)
	cam.current = true
	for n in 8:
		await process_frame
	var img := root.get_texture().get_image()
	img.save_png(OS.get_cmdline_user_args()[0])
	print("shot saved ", img.get_size())
	quit(0)
