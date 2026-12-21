extends SceneTree
## QA shot: thin-room batch 15 second pass — amber_seedbank,
## reedwatch_house, driftglass, moonweave_reading,
## silverwind_herbarium, kitefen
## with PLAN + PLAN2 props and each room's existing bespoke prop.
## Run: xvfb-run -a godot --rendering-method gl_compatibility \
##   --path . --script res://tools/thin_rooms_b15_shot.gd -- <out.png>
const Props := preload("res://scripts/thin_room_interior_props.gd")
const Scenery := preload("res://scripts/scenery.gd")
const ROOMS := ["amber_seedbank", "reedwatch_house", "driftglass",
	"moonweave_reading", "silverwind_herbarium", "kitefen"]
const EXISTING := {
	"amber_seedbank": ["sunleaf_satellites", "amber_seed_vault", 3.0, -3.75, 0.0, 1.0],
	"reedwatch_house": ["sunleaf_satellites", "reedwatch_water_bells", -3.2, -3.8, 0.0, 1.0],
	"driftglass": ["cloudgrove_interiors", "driftglass_route_shelf", 0.0, -3.6, 0.0, 1.0],
	"moonweave_reading": ["cloudgrove_interiors", "moonweave_reading_nook", 0.0, -3.2, 0.0, 1.0],
	"silverwind_herbarium": ["cloudgrove_interiors", "silverwind_herbarium_baskets", 0.0, -3.5, 0.0, 1.0],
	"kitefen": ["cloudgrove_interiors", "kitefen_kite_workbench", -5.0, 0.8, PI / 2.0, 1.0],
}

func _place(world: Node3D, c: Vector3, kit: String, kind: String,
		x: float, z: float, yaw: float, s: float) -> void:
	var scene := load("res://art/models/%s/%s.glb" % [kit, kind]) as PackedScene
	if scene == null:
		return
	var node := scene.instantiate() as Node3D
	node.position = c + Vector3(x, 0, z)
	node.rotation.y = yaw
	node.scale = Vector3.ONE * s
	world.add_child(node)
	for mesh in node.find_children("*", "MeshInstance3D", true, false):
		mesh.material_override = Scenery.vertex_material(false)
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _initialize() -> void:
	var world := Node3D.new()
	root.add_child(world)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("1b2438")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("cfd9e8")
	e.ambient_light_energy = 0.9
	env.environment = e
	world.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -30, 0)
	sun.light_energy = 1.1
	world.add_child(sun)
	for i in ROOMS.size():
		var id: String = ROOMS[i]
		var c := Vector3((i % 3) * 14.5 - 14.5, 0, (i / 3) * 12.5 - 6.25)
		var floor_mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(12, 0.2, 9)
		floor_mi.mesh = bm
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("8d7a5c") if i % 2 == 0 else Color("6f7d8a")
		floor_mi.material_override = mat
		floor_mi.position = c + Vector3(0, -0.1, 0)
		world.add_child(floor_mi)
		var wall := MeshInstance3D.new()
		var wm := BoxMesh.new()
		wm.size = Vector3(12, 2.8, 0.4)
		wall.mesh = wm
		var wmat := StandardMaterial3D.new()
		wmat.albedo_color = Color("c3cbd8")
		wall.material_override = wmat
		wall.position = c + Vector3(0, 1.4, -4.7)
		world.add_child(wall)
		var label := Label3D.new()
		label.text = id
		label.font_size = 64
		label.pixel_size = 0.01
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.modulate = Color("ffe9a8")
		label.position = c + Vector3(0, 3.4, -4.5)
		world.add_child(label)
		var old: Array = EXISTING[id]
		_place(world, c, old[0], old[1], old[2], old[3], old[4], old[5])
		for row in Props.PLAN[id]:
			_place(world, c, row[0], row[1], row[2], row[3], row[4], row[5])
		for row in Props.PLAN2[id]:
			_place(world, c, row[0], row[1], row[2], row[3], row[4], row[5])
	var cam := Camera3D.new()
	cam.position = Vector3(0, 52, 44)
	cam.look_at_from_position(cam.position, Vector3(0, 0, 2), Vector3.UP)
	cam.fov = 42
	world.add_child(cam)
	cam.current = true
	for n in 8:
		await process_frame
	var args := OS.get_cmdline_user_args()
	var out := args[0] if args.size() > 0 else "/tmp/thin_rooms_b15.png"
	root.get_texture().get_image().save_png(out)
	print("thin rooms b15 shot: ", out)
	quit(0)
