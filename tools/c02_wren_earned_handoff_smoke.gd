extends SceneTree
## C02: the first earned campaign handoff, driven by normal movement and interaction.
## Run headless with BELLROOT_QA_SAVE_ROOT set to a dedicated empty directory.
const Main = preload("res://main.tscn")

var game: Node
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> bool:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		failures += 1
	return ok

func walk_to(at: Vector3) -> bool:
	var until := Time.get_ticks_msec() + 10000
	while game.player.alive and Time.get_ticks_msec() < until:
		var displacement: Vector3 = at - game.player.global_position
		if displacement.length() < 0.55 or game.input_locked():
			break
		game.player.forced_input = Vector2(displacement.x, displacement.z).normalized()
		await physics_frame
	game.player.forced_input = Vector2.ZERO
	return game.player.alive and game.player.global_position.distance_to(at) < 0.85

func exercise_gate() -> void:
	if not check(game.player.level == 1 and not game.flags.talked and game.flags.kills == 0, "fresh Bow character"):
		return
	if not check(game.quest_info()[0] == "The Stopped Wheel", "hunt is unavailable before meeting Elder Wren"):
		return
	# Interacting away from the quest giver must not grant the next objective.
	game.interact()
	await process_frame
	if not check(not game.flags.talked and game.quest_info()[0] == "The Stopped Wheel", "ordinary interaction away from Wren does not skip the gate"):
		return
	if not check(await walk_to(Vector3(0.6, 0, -3.0)), "walk out of the starting square"):
		return
	if not check(await walk_to(Vector3(2.8, 0, -2.0)) and game.nearby_prompt().contains("Elder Wren"), "walk into range of Elder Wren"):
		return
	game.interact()
	await process_frame
	if not check(game.flags.talked and game.hud.dialog_panel.visible, "normal Elder Wren interaction grants the handoff"):
		return
	game.interact()
	await process_frame
	if not check(game.quest_info()[0] == "Into the Boughs" and game.flags.kills == 0, "earned hunt becomes the next objective without gifted kills"):
		return
	if not check(game.save_game() and game.load_game(), "save and reload the earned handoff"):
		return
	check(game.flags.talked and game.quest_info()[0] == "Into the Boughs" and game.player.level == 1, "the earned hunt survives a reload")

func _run() -> void:
	var scratch := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch) or not OS.get_environment("BELLROOT_WORLD_URL").is_empty():
		printerr("C02 needs a dedicated offline save directory")
		quit(2)
		return
	var save_path := scratch.path_join("c02-wren-earned-handoff.json")
	if FileAccess.file_exists(save_path):
		printerr("C02 requires a fresh save")
		quit(2)
		return
	var main := Main.instantiate()
	root.add_child(main)
	await process_frame
	game = main.game
	game.save_path = save_path
	game.new_game("bow")
	game.started = true
	# Dismiss the presentation only; the quest still needs the actual interaction.
	if game.world.arrival.locked():
		game.world.arrival.finish()
	game.world.arrival.story_available = false
	game.hud.close_menus()
	game.options.reduced_motion = true
	game.apply_options()
	Engine.time_scale = 2.0
	await exercise_gate()
	game.player.forced_input = Vector2.ZERO
	Engine.time_scale = 1.0
	main.process_mode = Node.PROCESS_MODE_DISABLED
	game.sfx.music_on = false
	game.sfx.set_process(false)
	for player in main.find_children("*", "AudioStreamPlayer", true, false):
		player.stop()
		player.stream = null
	await create_timer(0.25).timeout
	main.queue_free()
	await process_frame
	print("C02_WREN_EARNED_HANDOFF %d checks, %d failures" % [checks, failures])
	quit(0 if checks == 9 and failures == 0 else 1)