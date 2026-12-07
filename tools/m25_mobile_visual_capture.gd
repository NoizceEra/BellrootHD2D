extends SceneTree
## M25 actual renderer evidence: portrait entry, swipeable calling selection,
## rotate prompt, and landscape in-game HUD. QA-only save path.
func _initialize() -> void:
	call_deferred("_run")

func _picture(path: String) -> bool:
	var picture: Image = root.get_texture().get_image()
	return picture != null and not picture.is_empty() and picture.save_png(path) == OK

func _frames(n: int) -> void:
	for i in n:
		await process_frame

func _run() -> void:
	DisplayServer.window_set_size(Vector2i(390, 844))
	await _frames(4)
	var main: Node = load("res://main.tscn").instantiate()
	root.add_child(main)
	await _frames(35)
	var game: Node = main.game
	game.save_path = "user://m25_mobile_visual_qa.json"
	if not _picture("D:/tmp/bellroot_m25_portrait_title.png"):
		push_error("M25_UI_FAIL portrait title image")
		quit(1)
		return
	game.hud.show_select()
	await _frames(35)
	if not _picture("D:/tmp/bellroot_m25_portrait_callings.png"):
		push_error("M25_UI_FAIL portrait calling image")
		quit(1)
		return
	game.new_game("bellstaff")
	game.hud.touch.seen_finger = true
	game.hud.touch.apply_mode()
	await _frames(25)
	if not game.hud.turn_card.visible or not _picture("D:/tmp/bellroot_m25_portrait_turn.png"):
		push_error("M25_UI_FAIL portrait rotate guidance")
		quit(1)
		return
	DisplayServer.window_set_size(Vector2i(844, 390))
	await _frames(40)
	if game.hud.turn_card.visible or not _picture("D:/tmp/bellroot_m25_landscape_hud.png"):
		push_error("M25_UI_FAIL landscape gameplay HUD")
		quit(1)
		return
	var game_path: String = ProjectSettings.globalize_path(game.save_path)
	for suffix in ["", ".bak", ".tmp", ".bak.tmp"]:
		if FileAccess.file_exists(game_path + suffix):
			DirAccess.remove_absolute(game_path + suffix)
	print("M25_UI_CAPTURE_PASS: readable portrait title, calling selector, rotate guidance and landscape HUD")
	quit(0)
