extends SceneTree
## Verifies the actual Pause controls and both skin/accessibility transitions.
## Headless exercises the real theme; it is not a physical-device layout test.

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("PAUSE_READABILITY_FAIL: " + message)

func _toggles(node: Node) -> Array[CheckButton]:
	var found: Array[CheckButton] = []
	if node is CheckButton:
		found.append(node)
	for child in node.get_children():
		found.append_array(_toggles(child))
	return found

func _run() -> void:
	var main: Node = load("res://main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var game: Node = main.game
	var hud: Node = game.hud
	var toggles := _toggles(hud.pause_menu)
	_check(toggles.size() == 3, "exactly three pause toggles")
	var names: Array[String] = []
	for cb in toggles:
		names.append(cb.text)
		_check(cb.has_meta("ui_button") and cb.has_meta("readable_body"), cb.text + " uses shared skin and font metadata")
		_check(cb.focus_mode == Control.FOCUS_ALL and cb.has_theme_stylebox_override("focus"), cb.text + " supports keyboard focus")
	_check(names == ["Music", "Screen shake", "Damage numbers"], "original pause toggles retained")

	# Exercise both directions of reskin, starting with either installed option.
	var color_names := ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color", "font_disabled_color"]
	for skin in ["classic", "storybook", "classic", "storybook"]:
		hud.apply_ui_skin(skin)
		var light: bool = skin == "storybook"
		var expected := ["38291e", "1f392d", "193628", "254133", "1f392d", "5c4c34"] if light else ["ffeec2", "fff4d4", "fff6c8", "ffeec2", "fff4d4", "c9b99a"]
		for cb in toggles:
			for i in range(color_names.size()):
				var state: String = color_names[i]
				_check(cb.has_theme_color_override(state) and cb.get_theme_color(state) == Color(expected[i]), skin + " " + cb.text + " " + state)
			_check(cb.get_theme_constant("outline_size") == (0 if light else 2), skin + " " + cb.text + " correct text outline")
			var ring := cb.get_theme_stylebox("focus") as StyleBoxFlat
			_check(ring != null and ring.border_color == (Color("465a40") if light else preload("res://scripts/pixel_ui.gd").BELL_GOLD_BRIGHT), skin + " " + cb.text + " correct focus contrast")
			_check(cb.get_theme_icon("checked") != null and cb.get_theme_icon("unchecked") != null, skin + " " + cb.text + " toggle art preserved")
		for readable in [false, true]:
			game.options["readable_text"] = readable
			hud.apply_accessibility()
			for cb in toggles:
				_check(cb.get_theme_font("font") == (hud.readable_font if readable else hud.body_font), skin + " " + cb.text + " readability font")
	if DisplayServer.get_name() != "headless":
		hud.title_screen.hide()
		hud.set_paused(true)
		for view_size in [Vector2i(1280, 720), Vector2i(844, 390)]:
			DisplayServer.window_set_size(view_size)
			await process_frame
			await process_frame
			var logical: Rect2 = hud.root.get_viewport_rect()
			for cb in toggles:
				_check(cb.is_visible_in_tree() and logical.encloses(cb.get_global_rect().grow(-0.5)), str(view_size) + " " + cb.text + " within logical canvas")
			print("PAUSE_LAYOUT ", view_size, " logical ", logical, " first toggle ", toggles[0].get_global_rect())
		hud.set_paused(false)
	else:
		print("PAUSE_LAYOUT_SKIPPED: headless has no rendered viewport")
	print("PAUSE_READABILITY ", checks - failures, "/", checks, " failures=", failures)
	quit(0 if failures == 0 else 1)
