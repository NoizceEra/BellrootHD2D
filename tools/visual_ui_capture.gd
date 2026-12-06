extends SceneTree
## Native screenshot QA for storybook HUD, parchment journal and compact layout.
func _initialize() -> void:
	call_deferred("_run")

func _shot(tag: String) -> bool:
	var img: Image = root.get_texture().get_image()
	if img == null or img.is_empty():
		push_error("ART_QA_FAIL: no image for " + tag)
		return false
	var path := "D:/tmp/bellroot-visual-%s.png" % tag
	if img.save_png(path) != OK:
		push_error("ART_QA_FAIL: save " + path)
		return false
	print("ART_QA: " + path + " " + str(img.get_size()))
	return true

func _run() -> void:
	var main: Node3D = load("res://main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var game: Node = main.game
	var hud: CanvasLayer = game.hud
	for i in 4:
		await process_frame
	if not _shot("title"):
		quit(1)
		return
	game.save_path = "D:/tmp/bellroot_visual_qa_temporary.json"
	game.new_game("bellstaff")
	game.options.ui_skin = "storybook"
	game.apply_options()
	for i in 7:
		await process_frame
	if not _shot("hud"):
		quit(1)
		return
	hud.windows.open("journal", "", 1)
	for i in 8:
		await process_frame
	if not _shot("field-notes"):
		quit(1)
		return
	hud.windows.open("bag")
	for i in 8:
		await process_frame
	if not _shot("inventory"):
		quit(1)
		return
	root.get_window().size = Vector2i(960, 540)
	game.options.compact_hud = true
	game.apply_options()
	hud.windows.open("journal", "", 1)
	for i in 8:
		await process_frame
	if not _shot("compact-journal"):
		quit(1)
		return
	print("ART_QA_PASS: title, HUD, journal, inventory and compact journal captures")
	quit(0)
