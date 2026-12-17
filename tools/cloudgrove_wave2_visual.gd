extends SceneTree
## Captures Cloudgrove wave 2 (decor, life, props, moved satellites) from fixed perspective views.
## Not headless: godot --rendering-method gl_compatibility --resolution 1280x720 --path . --script res://tools/cloudgrove_wave2_visual.gd
## Needs BELLROOT_QA_SAVE_ROOT; PNGs land in <root>/wave2_shots/.
const Main := preload("res://main.tscn")
const City := preload("res://scripts/cloudgrove.gd")
## [name, stand (walkable, local to centre; streams the area), look-at (local), camera offset]
const VIEWS := [
	["01_landing", Vector3(0, 0, 15), Vector3(0, 0, 14), Vector3(8, 7, 14)],
	["02_market", Vector3(0, 0, -5), Vector3(0, 0, -5), Vector3(10, 8, 13)],
	["03_netters_rest", Vector3(-28, 0, -5), Vector3(-28, 0, -5), Vector3(9, 8, 13)],
	["04_silverwind", Vector3(99, 0, -3), Vector3(99, 0, -3), Vector3(10, 8, 14)],
	["05_larkglass_edge", Vector3(128, 0, 0), Vector3(136, -1, 8), Vector3(0, 6, 14)],
	["06_academy", Vector3(128, 0, 20), Vector3(128, 0, 20), Vector3(10, 9, 15)],
	["07_aerie_windwright", Vector3(190, 0, 28), Vector3(190, 0, 30), Vector3(10, 10, 16)],
	["08_hanging_gardens", Vector3(216, 0, 38), Vector3(216, 0, 38), Vector3(10, 9, 15)],
	["09_festival", Vector3(244, 0, 38), Vector3(244, 0, 38), Vector3(10, 9, 15)],
	["10_silkwind_row", Vector3(270, 0, 20), Vector3(270, 0, 20), Vector3(10, 8, 14)],
	["11_satellites_south", Vector3(128, 0, 20), Vector3(124, -4, 48), Vector3(0, 12, 22)],
	["12_crown_grove", Vector3(0, 0, -68), Vector3(0, 0, -68), Vector3(10, 8, 14)],
	["13_palace_court", Vector3(0, 0, -27), Vector3(0, 0, -27), Vector3(10, 8, 14)],
	["14_lantern_closeup", Vector3(0, 0, -27), Vector3(-10.2, 1.6, -30.5), Vector3(6, 2.5, 8)],
]

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var qa := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if qa.is_empty() or OS.get_environment("BELLROOT_WORLD_URL") != "" or DisplayServer.get_name() == "headless":
		quit(2)
		return
	var out := qa.path_join("wave2_shots")
	DirAccess.make_dir_recursive_absolute(out)
	var world = Main.instantiate()
	root.add_child(world)
	await process_frame
	var game = world.game
	game.save_path = qa.path_join("wave2_visual_scratch.json")
	game.new_game("hammer")
	game.started = true
	game.hud.close_menus()
	if world.arrival.locked():
		world.arrival.finish()
	world.arrival.set_process(false)
	game.hud.visible = false
	var camera := Camera3D.new()
	world.add_child(camera)
	camera.fov = 45.0
	camera.current = true
	var shots := 0
	for v in VIEWS:
		game.dungeon._move(City.CENTRE + v[1])
		for i in 40:
			await process_frame
		camera.position = City.CENTRE + v[2] + v[3]
		camera.look_at(City.CENTRE + v[2])
		camera.current = true
		for i in 10:
			await process_frame
		await RenderingServer.frame_post_draw
		var path: String = out.path_join(str(v[0]) + ".png")
		if root.get_texture().get_image().save_png(path) == OK:
			shots += 1
			print("SHOT ", path)
	print("WAVE2_VISUAL shots=%d/%d" % [shots, VIEWS.size()])
	quit(0 if shots == VIEWS.size() else 3)
