extends SceneTree
## QA shot: Willowmere batch 2 kit as placed in Reedmarsh
## (scenery WILLOWMERE_BATCH2_PLAN), aerial panel over the
## Reedmarsh rect; batch2 props labelled, north-strip story set
## unlabelled context. Run:
## godot --path . --script res://tools/willowmere_batch2_shot.gd -- <out.png>
const Scenery := preload("res://scripts/scenery.gd")

## North-strip willowmere_story context (scenery _willowmere_story).
const CONTEXT := [
	["reedgate_arch", 118.0, -44.0, 1.2, 0.3],
	["lilygate_sign", 121.0, -41.0, 1.15, -0.2],
	["stilt_cottage_cluster", 128.0, -46.0, 1.2, 0.1],
	["lantern_quay_post", 133.0, -42.0, 1.2, 0.0],
	["quay_desk", 135.5, -44.0, 1.15, -0.4],
	["kettle_landing_set", 131.0, -39.5, 1.1, 0.5],
	["ferry_bell_post", 146.0, -43.0, 1.2, 0.2],
	["choir_stone", 154.0, -45.0, 1.25, 0.0],
	["dew_basin", 160.0, -41.0, 1.15, -0.3],
	["waterline_marker", 150.0, -29.0, 1.15, 0.4],
	["chorling_lily_perch", 157.0, -27.0, 1.1, 0.0],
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
	# Reedmarsh rect x 110..170, z -50..0.
	_box(world, Vector3(140, -0.11, -25), Vector3(62, 0.2, 52), "5c7a44")
	# Long road (z~-35) + cross road (x~137 at mid-marsh) + ponds.
	_box(world, Vector3(140, 0.0, -35), Vector3(62, 0.09, 2.6), "b8ab8c")
	_box(world, Vector3(137, 0.0, -25), Vector3(2.6, 0.09, 52), "b8ab8c")
	for pond in [[125.0, -14.0, 8.4], [146.0, -17.0, 5.2],
			[162.0, -15.0, 7.2], [122.0, -34.0, 5.6]]:
		_box(world, Vector3(pond[0], 0.0, pond[1]),
			Vector3(pond[2], 0.09, pond[2]), "6fa8b8")
	_label(world, "Reedmarsh - willowmere batch 2 placed",
		Vector3(140, 2.0, -52.5), "ffe9b0", 64)
	for row in CONTEXT:
		_prop(world, "willowmere_story", row[0],
			Vector3(row[1], 0, row[2]), row[3], row[4])
	for row in Scenery.WILLOWMERE_BATCH2_PLAN:
		_prop(world, "willowmere_batch2", row[0],
			Vector3(row[1], 0, row[2]), row[3], row[4])
		_label(world, row[0], Vector3(row[1], 4.2, row[2]), "fff3d6", 40)
	var cam := Camera3D.new()
	cam.position = Vector3(139, 52, 14)
	cam.look_at_from_position(cam.position, Vector3(139, 0, -27), Vector3.UP)
	cam.fov = 50
	world.add_child(cam)
	cam.current = true
	for n in 8:
		await process_frame
	var img := root.get_texture().get_image()
	img.save_png(OS.get_cmdline_user_args()[0])
	print("shot saved ", img.get_size())
	quit(0)
