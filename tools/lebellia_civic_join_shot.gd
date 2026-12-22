extends SceneTree
## QA shot: lebellia civic joined dressing, four rooms (post/embassy/hall/foundry).
## Run: xvfb-run -a godot --rendering-method gl_compatibility \
##   --path . --script res://tools/lebellia_civic_join_shot.gd -- <out.png>
const C := preload("res://scripts/lebellia_civic_interiors.gd")
const ROOMS := ["lebellia_posthouse", "lebellia_embassyhall", "lebellia_court", "lebellia_foundry"]
class World:
	extends Node3D
	func _collider(_pos: Vector3, _size: Vector3) -> void: pass

func _initialize() -> void:
	var world := World.new()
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
		var c := Vector3((i - 1.5) * 13.0, 0, 0)
		var floor_mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(12, 0.2, 9)
		floor_mi.mesh = bm
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("5d4a38")
		floor_mi.material_override = mat
		floor_mi.position = c + Vector3(0, -0.1, 0)
		world.add_child(floor_mi)
		var wall := MeshInstance3D.new()
		var wm := BoxMesh.new()
		wm.size = Vector3(12, 2.8, 0.4)
		wall.mesh = wm
		var wmat := StandardMaterial3D.new()
		wmat.albedo_color = Color("6b5138")
		wall.material_override = wmat
		wall.position = c + Vector3(0, 1.4, -4.5)
		world.add_child(wall)
		var label := Label3D.new()
		label.text = ROOMS[i]
		label.font_size = 64
		label.pixel_size = 0.01
		label.position = c + Vector3(0, 3.1, -4.2)
		world.add_child(label)
		C.build(world, ROOMS[i], c)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 20, 19)
	world.add_child(cam)
	cam.rotation_degrees = Vector3(-47, 0, 0)
	cam.current = true
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var out := OS.get_cmdline_user_args()[0]
	img.save_png(out)
	print("SHOT ", out, " ", img.get_size())
	quit(0)
