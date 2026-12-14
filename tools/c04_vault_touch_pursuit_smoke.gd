extends SceneTree
## C04: exercise actual player physics when pursuit releases touch and switches input.
const Main := preload("res://main.tscn")
const Lite := preload("res://scripts/lite.gd")
var failures := 0
var checks := 0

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

func run() -> void:
	var save_root := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if not DirAccess.dir_exists_absolute(save_root) or not OS.get_environment("BELLROOT_WORLD_URL").is_empty():
		quit(2)
		return
	var main := Main.instantiate()
	root.add_child(main)
	await process_frame
	var game: Node = main.game
	game.save_path = save_root.path_join("c04-touch.json")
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
	var player: Node = game.player
	await settle(2)
	var start: Vector3 = player.global_position
	player.forced_input = Vector2.ZERO
	var pad: Control = game.hud.touch
	var thumb := Vector2(90, pad.size.y - 100)
	check(pad.finger_down(7, thumb), "finger owns the real touch stick after arrival")
	pad.finger_move(7, thumb + Vector2(54, 0))
	await settle(8)
	var touch_end: Vector3 = player.global_position
	check(touch_end.x - start.x > 0.1 and absf(touch_end.z - start.z) < 0.06, "touch-only pursuit moves on requested axis")
	pad.finger_up(7)
	player.forced_input = Vector2.ZERO
	await settle(5)
	check(player.global_position.distance_to(touch_end) < 0.04 and player.velocity.length() < 0.04, "release leaves no held pursuit movement")
	var keyboard_start: Vector3 = player.global_position
	player.forced_input = Vector2(0.0, 0.55)
	await settle(8)
	var keyboard_end: Vector3 = player.global_position
	check(keyboard_end.z - keyboard_start.z > 0.1 and absf(keyboard_end.x - keyboard_start.x) < 0.06, "keyboard-only pursuit does not inherit a touch axis")
	player.touch_input = Vector2.ZERO
	player.forced_input = Vector2.ZERO
	await settle(4)
	check(player.global_position.distance_to(keyboard_end) < 0.04, "keyboard release leaves no movement")
	print("C04_TOUCH_PURSUIT ", "LITE" if Lite.on() else "STANDARD", " checks=", checks, " failures=", failures)
	quit(0 if failures == 0 else 1)
