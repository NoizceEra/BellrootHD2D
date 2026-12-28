extends SceneTree
## Tests the real title -> calling -> optional storybook flow, with an isolated save root.
var passed := 0
var failed := 0
func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else: failed += 1; push_error("OPTIONAL_PROLOGUE_FAIL " + label)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var scene := load("res://main.tscn") as PackedScene
	var main := scene.instantiate()
	root.size = Vector2i(390, 844) if "--mobile" in OS.get_cmdline_user_args() else Vector2i(1363, 936)
	root.add_child(main)
	await process_frame
	var hud: Node = main.game.hud
	var game: Node = main.game
	check(not ResourceLoader.has_cached(hud.PROLOGUE_PATH), "book script cold at title")
	check(not game.started and not hud.select_panel.visible, "initial title")
	hud.start_journey()
	await process_frame
	check(hud.select_panel.visible and not is_instance_valid(hud.prologue_book), "direct calling selection")
	check(not ResourceLoader.has_cached(hud.PROLOGUE_PATH), "book remains cold on direct entry")
	check(hud.prologue_button.visible and not hud.prologue_button.disabled, "optional prologue control available")
	check(not game.started and not game.has_save(), "no premature game or save")
	hud.name_entry.text = "Bellkeeper"
	hud.prologue_button.pressed.emit()
	await process_frame
	var book: Control = hud.prologue_book
	check(is_instance_valid(book) and not hud.select_panel.visible, "opens optional book only")
	check(book.art_rect.texture != null and book.art_rect.texture.resource_path == "res://art/prologue/page_1.jpg", "real page art retained")
	check(book.pages.size() == 6, "original six pages")
	hud.show_prologue()
	check(hud.prologue_book == book, "duplicate open prevented")
	book._finish(true)
	await process_frame
	check(not is_instance_valid(hud.prologue_book) and hud.select_panel.visible, "skip returns to calling selection")
	check(hud.name_entry.text == "Bellkeeper" and not game.started and not game.has_save(), "name preserved; no new save")
	hud.prologue_button.pressed.emit()
	await process_frame
	check(is_instance_valid(hud.prologue_book), "optional book may be revisited")
	hud.prologue_book._finish(true)
	await process_frame
	hud._close_select()
	check(hud.title_center.visible and not hud.select_panel.visible, "back to title")
	main.queue_free()
	await process_frame
	print("OPTIONAL_PROLOGUE_ENTRY ", passed, " passed; ", failed, " failures")
	quit(1 if failed else 0)
