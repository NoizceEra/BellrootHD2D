extends SceneTree
## C04: a live thumb drag must not carry movement through a menu round trip.
const MAIN := preload("res://main.tscn")
const LITE := preload("res://scripts/lite.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	print("PASS " if ok else "FAIL ", label)

func settle(frames: int) -> void:
	for i in range(frames):
		await physics_frame
	await process_frame

func finger(pad: Control, index: int, at: Vector2, down: bool) -> void:
	var ev := InputEventScreenTouch.new()
	ev.index = index
	ev.position = at
	ev.pressed = down
	pad._input(ev)

func drag(pad: Control, index: int, at: Vector2) -> void:
	var ev := InputEventScreenDrag.new()
	ev.index = index
	ev.position = at
	pad._input(ev)

func run() -> void:
	var save_root := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if not DirAccess.dir_exists_absolute(save_root) or not OS.get_environment("BELLROOT_WORLD_URL").is_empty():
		quit(2)
		return
	var main := MAIN.instantiate()
	root.add_child(main)
	await process_frame
	var game: Node = main.game
	game.save_path = save_root.path_join("c04-touch-menu.json")
	game.new_game("hammer")
	game.started = true
	game.hud.close_menus()
	await process_frame
	await process_frame
	if game.world.arrival.locked():
		game.world.arrival.finish()
	game.flags["chimecross_intro_seen"] = true
	game.world.arrival.story_available = false
	game.options.touch = "on"
	game.apply_options()
	await settle(2)
	var player: Node = game.player
	var hud: Node = game.hud
	var pad: Control = hud.touch
	var thumb := Vector2(90, pad.size.y - 100)
	var aim := thumb + Vector2(54, 0)
	var start: Vector3 = player.global_position
	finger(pad, 7, thumb, true)
	drag(pad, 7, aim)
	await settle(8)
	check(pad.stick_finger == 7 and player.touch_input.x > 0.18 and player.global_position.x > start.x + 0.1, "real drag moves before opening the bag")
	hud.open_menu("bag")
	await settle(3)
	check(hud.windows.visible and hud.windows.mode == "bag" and game.input_locked(), "bag is visible and locks movement")
	check(pad.stick_finger < 0 and player.touch_input == Vector2.ZERO, "opening bag clears held thumb movement without a lift")
	var blocked: Vector3 = player.global_position
	drag(pad, 7, aim)
	await settle(5)
	check(player.touch_input == Vector2.ZERO and player.global_position.distance_to(blocked) < 0.04, "dragging the old finger cannot move through open bag")
	hud.close_menu_pages()
	await settle(3)
	check(not game.input_locked(), "closing bag restores ordinary input")
	var reopened: Vector3 = player.global_position
	drag(pad, 7, aim)
	await settle(5)
	check(pad.stick_finger < 0 and player.touch_input == Vector2.ZERO and player.global_position.distance_to(reopened) < 0.04, "old drag cannot restart movement on return")
	finger(pad, 7, aim, false)
	finger(pad, 8, thumb, true)
	drag(pad, 8, aim)
	await settle(8)
	check(pad.stick_finger == 8 and player.global_position.x > reopened.x + 0.1, "a new finger resumes movement")
	finger(pad, 8, aim, false)
	await settle(3)
	check(pad.stick_finger < 0 and player.touch_input == Vector2.ZERO and player.velocity.length() < 0.04, "fresh finger release stops movement")
	print("C04_TOUCH_MENU ", "LITE" if LITE.on() else "STANDARD", " checks=", checks, " failures=", failures)
	quit(0 if failures == 0 else 1)
