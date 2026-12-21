extends SceneTree
## QA shot: thin-room batch 18 second pass — lodge_amber,
## lodge_glass, lodge_ember, lodge_star, lodge_root, reeve, plus
## lodge_marsh with its pair relocated off the lodge b3 north
## flanks. PLAN + PLAN2 props and each lodge's b3 north pair
## (reeve: skyway toll desk) for overlap context.
## Run: xvfb-run -a godot --rendering-method gl_compatibility \
##   --path . --script res://tools/thin_rooms_b18_shot.gd -- <out.png>
const Props := preload("res://scripts/thin_room_interior_props.gd")
const Scenery := preload("res://scripts/scenery.gd")
const ROOMS := ["lodge_amber", "lodge_glass", "lodge_ember",
	"lodge_star", "lodge_root", "reeve", "lodge_marsh"]
const EXISTING := {
	"lodge_amber": [["lodge_interiors_b3", "amber_chime_tuning_fork_stand", -3.6, -3.8, 0.0, 0.75], ["lodge_interiors_b3", "amber_gust_chart_rack", 3.6, -3.72, 0.0, 0.75]],
	"lodge_glass": [["lodge_interiors_b3", "glass_bubble_annealing_stand", -3.6, -3.8, 0.0, 0.75], ["lodge_interiors_b3", "glass_shore_sand_sifter_table", 3.6, -3.8, 0.0, 0.75]],
	"lodge_ember": [["lodge_interiors_b3", "ember_firing_cone_shelf", -3.6, -3.8, 0.0, 0.75], ["lodge_interiors_b3", "ember_ember_bank_trough", 3.6, -3.8, 0.0, 0.75]],
	"lodge_star": [["lodge_interiors_b3", "star_astrolabe_calibration_stand", -3.6, -3.8, 0.0, 0.75], ["lodge_interiors_b3", "star_night_chart_rolling_rack", 3.6, -3.8, 0.0, 0.75]],
	"lodge_root": [["lodge_interiors_b3", "root_lamp_oil_filling_stand", -3.6, -3.8, 0.0, 0.75], ["lodge_interiors_b3", "root_wick_trimming_bench", 3.6, -3.8, 0.0, 0.75]],
	"reeve": [["cloudgrove_interiors_b2", "reeve_skyway_toll_desk", 0.0, -0.2, 0.0, 1.0]],
	"lodge_marsh": [["lodge_interiors_b3", "marsh_reed_seed_sorting_stand", -3.6, -3.8, 0.0, 0.75], ["lodge_interiors_b3", "marsh_lily_root_press", 3.6, -3.8, 0.0, 0.75]],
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
		for old in EXISTING[id]:
			_place(world, c, old[0], old[1], old[2], old[3], old[4], old[5])
		for row in Props.PLAN[id]:
			_place(world, c, row[0], row[1], row[2], row[3], row[4], row[5])
		for row in Props.PLAN2[id]:
			_place(world, c, row[0], row[1], row[2], row[3], row[4], row[5])
	var cam := Camera3D.new()
	cam.position = Vector3(0, 38, 33)
	cam.look_at_from_position(cam.position, Vector3(0, 0, 2), Vector3.UP)
	cam.fov = 42
	world.add_child(cam)
	cam.current = true
	for n in 8:
		await process_frame
	var args := OS.get_cmdline_user_args()
	var out := args[0] if args.size() > 0 else "/tmp/thin_rooms_b18.png"
	root.get_texture().get_image().save_png(out)
	print("thin rooms b18 shot: ", out)
	quit(0)
