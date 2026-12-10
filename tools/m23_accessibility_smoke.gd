extends SceneTree
## Focused M23 follow-up: keyboard entry focus and existing touch-target reachability.

func _initialize() -> void:
	call_deferred("_run")

func _fail(reason: String) -> void:
	push_error("M23_A11Y_FAIL: " + reason)
	quit(1)

func _run() -> void:
	var scene: PackedScene = load("res://main.tscn")
	var main: Node = scene.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	var game: Node = main.game
	var hud: CanvasLayer = game.hud
	var focused := root.get_window().gui_get_focus_owner()
	if focused == null or focused.get_parent() == null or not hud.title_screen.is_ancestor_of(focused):
		_fail("title screen does not choose an initial enabled control")
		return
	if focused is BaseButton and focused.disabled:
		_fail("title screen focused a disabled control")
		return

	hud.show_select()
	await process_frame
	focused = root.get_window().gui_get_focus_owner()
	if focused != hud.select_cards[0]:
		_fail("calling selection does not focus its first card")
		return

	game.new_game("bellstaff")
	await process_frame
	hud.set_paused(true)
	await process_frame
	focused = root.get_window().gui_get_focus_owner()
	if focused != hud.pause_resume_button:
		_fail("pause menu does not focus Resume")
		return
	var toggles: Array[Node] = hud.pause_menu.find_children("*", "CheckButton", true, false)
	if toggles.is_empty():
		_fail("pause accessibility toggles are missing")
		return
	for toggle in toggles:
		if toggle.focus_mode != Control.FOCUS_ALL or toggle.custom_minimum_size.y < 44.0:
			_fail("pause toggle is not keyboard reachable or touch sized")
			return
	hud.set_paused(false)

	hud.windows.open("bag")
	await process_frame
	focused = root.get_window().gui_get_focus_owner()
	if focused == null or not hud.windows.is_ancestor_of(focused):
		_fail("tabbed window does not choose an initial control")
		return
	if not focused is BaseButton or (focused as BaseButton).disabled:
		_fail("tabbed window initial focus is not an enabled button")
		return
	hud.windows.close()

	for id in hud.touch.buttons():
		var target: Array = hud.touch.buttons()[id]
		if (float(target[1]) + 8.0) * 2.0 < 48.0:
			_fail("touch target is smaller than 48 px: " + id)
			return

	print("M23_A11Y_PASS: title, calling, pause and tabbed windows enter keyboard focus; pause toggles and touch targets remain reachable")
	quit(0)
