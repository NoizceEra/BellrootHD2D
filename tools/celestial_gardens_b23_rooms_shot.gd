extends SceneTree
## QA shot: celestial_harbor + hanging_gardens (6 b23 props each) per celestial_gardens_b23_interior_props PLAN, side by side.
## Run: xvfb-run godot --resolution 1600x1200 --path . --script res://tools/celestial_gardens_b23_rooms_shot.gd -- <out.png>
const Props := preload("res://scripts/celestial_gardens_b23_interior_props.gd")
const Scenery := preload("res://scripts/scenery.gd")

func _initialize() -> void:
	root.size = Vector2i(1600, 1000)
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
	var rooms := Props.PLAN.keys()
	for i in rooms.size():
		var id: String = rooms[i]
		var c := Vector3((i % 2) * 13.0 - 6.5, 0, 0)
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
		label.text = id.trim_prefix("cloudgrove_")
		label.font_size = 96
		label.pixel_size = 0.01
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.modulate = Color("ffe9a8")
		label.position = c + Vector3(0, 3.4, -4.5)
		world.add_child(label)
		for row in Props.PLAN[id]:
			var scene := load("res://art/models/celestial_gardens_interiors_b23/%s.glb" % row[0]) as PackedScene
			var node := scene.instantiate() as Node3D
			node.position = c + Vector3(row[1], row[5], row[2])
			node.rotation.y = row[3]
			node.scale = Vector3.ONE * row[4]
			world.add_child(node)
			for mesh in node.find_children("*", "MeshInstance3D", true, false):
				mesh.material_override = Scenery.vertex_material(false)
				mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var cam := Camera3D.new()
	cam.position = Vector3(0, 14.5, 17.5)
	cam.look_at_from_position(cam.position, Vector3(0, 0, -0.5), Vector3.UP)
	cam.fov = 50
	world.add_child(cam)
	cam.current = true
	for n in 8:
		await process_frame
	var img := root.get_texture().get_image()
	img.save_png(OS.get_cmdline_user_args()[0])
	print("shot saved ", img.get_size())
	quit(0)
