extends SceneTree
## QA shot: bark cavern joined dressing, hub + archive + nest rooms.
## Run: xvfb-run -a godot --rendering-method gl_compatibility \
##   --path . --script res://tools/bark_cavern_join_shot.gd -- <out.png>
const A := preload("res://scripts/bark_cavern_art.gd")
const ROOMS := ["seedroot_burrow", "starweft_orrery", "wickbun_nest"]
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
		var c := Vector3((i - 1) * 13.0, 0, 0)
		var label := Label3D.new()
		label.text = ROOMS[i]
		label.font_size = 64
		label.pixel_size = 0.01
		label.position = c + Vector3(0, 3.1, -4.2)
		world.add_child(label)
		A.build(world, ROOMS[i], c)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 15, 14)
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
