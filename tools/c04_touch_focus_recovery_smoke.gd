extends SceneTree
## C04: an OS interruption cannot leave stuck movement or a held action.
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
	game.save_path = save_root.path_join("c04-touch-focus.json")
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
	for i in range(2):
		var move_index := 20 + i * 3
		var button_index := move_index + 1
		var start: Vector3 = player.global_position
		finger(pad, move_index, thumb, true)
		drag(pad, move_index, aim)
		finger(pad, button_index, pad.buttons()["page"][0], true)
		await settle(7)
		check(pad.owned_fingers.has(move_index) and pad.held.has(button_index) and player.global_position.x > start.x + 0.08, "two fingers active before OS interruption %d" % i)
		pad.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT if i == 0 else Node.NOTIFICATION_APPLICATION_PAUSED)
		await settle(3)
		check(pad.stick_finger < 0 and pad.owned_fingers.is_empty() and pad.held.is_empty() and player.touch_input == Vector2.ZERO, "OS interruption clears stick and both finger records %d" % i)
		var stopped: Vector3 = player.global_position
		drag(pad, move_index, aim)
		await settle(4)
		check(player.global_position.distance_to(stopped) < 0.04 and player.touch_input == Vector2.ZERO, "orphaned drag cannot move player %d" % i)
		finger(pad, move_index, aim, false)
		finger(pad, button_index, aim, false)
		finger(pad, move_index + 2, thumb, true)
		drag(pad, move_index + 2, aim)
		await settle(7)
		check(player.global_position.x > stopped.x + 0.08, "fresh finger restores movement %d" % i)
		finger(pad, move_index + 2, aim, false)
		await settle(3)
		check(pad.owned_fingers.is_empty() and player.touch_input == Vector2.ZERO, "fresh finger lifts normally %d" % i)
	print("C04_TOUCH_FOCUS ", "LITE" if LITE.on() else "STANDARD", " checks=", checks, " failures=", failures)
	quit(0 if failures == 0 else 1)
