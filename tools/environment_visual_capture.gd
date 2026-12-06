extends SceneTree
const Zones := preload("res://scripts/zones.gd")
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var main: Node3D = load("res://main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var game: Node = main.game
	game.save_path = "D:/tmp/bellroot_env_qa_scratch.json"
	game.new_game("bellstaff")
	game.options.ui_skin = "storybook"
	game.apply_options()
	for zone in Zones.LIST:
		game.player.global_position = Vector3(zone.at.x + 30.0, 0.0, zone.at.y + 26.0)
		main._follow(1.0)
		main._update_weather(0.016)
		game.hud.refresh(0.016)
		for i in 5:
			await process_frame
		var shot: Image = root.get_texture().get_image()
		var path: String = "D:/tmp/bellroot-env-" + str(zone.name).to_lower().replace(" ", "-") + ".png"
		if shot.is_empty() or shot.save_png(path) != OK:
			push_error("ENV_SHOT_FAIL: " + path)
			quit(1)
			return
		print("ENV_SHOT: " + path + " " + str(shot.get_size()))
	print("ENV_SHOT_PASS")
	quit(0)
