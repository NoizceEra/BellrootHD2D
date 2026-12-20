extends SceneTree
## QA shot: Weeping Roots batch 2 kit as placed in Weeping Roots
## (scenery WEEPING_ROOTS_BATCH2_PLAN), aerial panel with south +
## cross roads; batch 2 props labelled, story-kit props unlabelled
## context. Run:
## godot --path . --script res://tools/weeping_roots_batch2_shot.gd -- <out.png>
const Scenery := preload("res://scripts/scenery.gd")
const Biome := preload("res://scripts/biome.gd")
## weeping_roots_story placements (scenery _weeping_roots_story).
const STORY := [
	["morel_shelter", 12.0, 29.0], ["wet_root_arch", 38.0, 29.0],
	["old_root_doorframe", 58.0, 29.0], ["chorling_rain_perch", 72.0, 29.0],
	["rain_chain_post", -8.0, 31.0], ["rain_chain_post", 48.0, 31.0],
	["root_lantern_post", 16.0, 30.0], ["root_lantern_post", 64.0, 29.0],
	["drip_basin_cluster", -4.0, 42.0],
	["mushroom_umbrella_cluster", -14.0, 41.0],
	["root_bench_moss", 10.0, 42.0], ["sap_pool_rim", 27.0, 42.0],
	["rain_barrel_set", 52.0, 42.0],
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
	# Weeping Roots rect x -24..76, z 25..50.
	_box(world, Vector3(26, -0.11, 37.5), Vector3(102, 0.2, 27), "35584c")
	for i in 100:
		var x := -23.5 + i
		_box(world, Vector3(x, 0.0, Biome.road_z(x, 1.0)),
			Vector3(1.05, 0.09, 3.2), "8a9a8c")
	for i in 25:
		var z := 25.5 + i
		_box(world, Vector3(Biome.cross_x(22.0, z), 0.0, z),
			Vector3(3.2, 0.09, 1.05), "8a9a8c")
	_label(world, "Weeping Roots - batch 2 placed", Vector3(26, 2.0, 22.5),
		"ffe9b0", 64)
	for row in STORY:
		_prop(world, "weeping_roots_story", row[0],
			Vector3(row[1], 0, row[2]), 1.15, 0.0)
	for row in Scenery.WEEPING_ROOTS_BATCH2_PLAN:
		_prop(world, "weeping_roots_batch2", row[0],
			Vector3(row[1], 0, row[2]), row[3], row[4])
		_label(world, row[0], Vector3(row[1], 4.0, row[2]), "fff3d6", 40)
	var cam := Camera3D.new()
	cam.position = Vector3(26, 60, 86)
	cam.look_at_from_position(cam.position, Vector3(26, 0, 34), Vector3.UP)
	cam.fov = 44
	world.add_child(cam)
	cam.current = true
	for n in 8:
		await process_frame
	var img := root.get_texture().get_image()
	img.save_png(OS.get_cmdline_user_args()[0])
	print("shot saved ", img.get_size())
	quit(0)
