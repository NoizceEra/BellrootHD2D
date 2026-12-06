extends SceneTree
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> void:
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		failures += 1

func _run() -> void:
	var scratch := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty():
		push_error("Use an isolated BELLROOT_QA_SAVE_ROOT")
		quit(2)
		return
	var world: Node = load("res://main.tscn").instantiate()
	root.add_child(world)
	var game: Node = world.game
	var hud: Node = game.hud
	game.save_path = scratch.path_join("founding-%d.json" % OS.get_process_id())
	hud.show_select()
	hud.select_calling("bellstaff")
	_check(game.started and game.player.class_id == "bellstaff" and not hud.replace_save_panel.visible, "first-time calling starts without a warning")
	game.flags.coins = 321
	game.save_game()
	var first := FileAccess.get_file_as_string(game.save_path)
	hud.title_screen.visible = true
	hud.show_select()
	hud.select_calling("hammer")
	_check(hud.replace_save_panel.visible and not hud.select_panel.visible and hud.replace_save_back.has_focus(), "existing save requires confirmation with focus on the safe choice")
	_check(FileAccess.get_file_as_string(game.save_path) == first and game.player.class_id == "bellstaff", "confirmation changes neither the calling nor the save")
	hud.escape()
	_check(hud.select_panel.visible and not hud.replace_save_panel.visible and hud.pending_calling == "", "Escape cancels and restores the calling picker")
	_check(FileAccess.get_file_as_string(game.save_path) == first and game.load_game() and game.flags.coins == 321, "the original journey still loads with its progress")
	hud.title_screen.visible = true
	hud.show_select()
	hud.select_calling("hammer")
	hud.resolve_new_journey(true)
	_check(game.player.class_id == "hammer" and game.player.level == 1 and not hud.replace_save_panel.visible, "explicit confirmation starts the new journey")
	DirAccess.remove_absolute(game.save_path)
	quit(1 if failures else 0)
