extends SceneTree
## Actual UI Control/CanvasLayer geometry; no protocol or game-save simulation.
const ChatUI = preload("res://scripts/world_chat_ui.gd")
var checks := 0
var failures := 0
func _initialize() -> void: call_deferred("_run")
func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("LOOT_GEOMETRY_FAIL: ", label)
func _frames() -> void:
	for _i in range(6): await process_frame
func _buttons(node: Node) -> Array[Button]:
	var found: Array[Button] = []
	for n in node.get_children():
		if n is Button: found.append(n)
		found.append_array(_buttons(n))
	return found
func _rect_checks(ui, viewport: Window, label: String, min_y: float) -> void:
	var rect: Rect2 = ui.loot_roll_bar.get_global_rect()
	var b := _buttons(ui.loot_roll_bar)
	print("LOOT_RECT ", label, " ", rect, " viewport ", viewport.size, " controls ",b.map(func(button: Button): return [button.text,button.get_global_rect().get_center()]))
	_check(ui.loot_roll_bar.visible, label + " roll controls visible")
	_check(viewport.get_visible_rect().encloses(rect), label + " roll panel contained")
	_check(rect.position.y >= min_y, label + " upper portrait band clear")
	_check(b.size() == 3, label + " all three controls retained")
	for button in b:
		_check(rect.encloses(button.get_global_rect()) and button.size.y >= 44.0, label + " " + button.text + " minimum reachable target")
		_check(ui.quick_control_at(button.get_global_rect().get_center()), label + " " + button.text + " reserves touch before world input")
		_check(button.focus_mode == Control.FOCUS_NONE, label + " " + button.text + " does not capture Enter")
func _run() -> void:
	var viewport := root
	viewport.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	viewport.size = Vector2i(1280,720)
	var ui := ChatUI.new()
	ui.start_collapsed = true
	viewport.add_child(ui)
	await _frames()
	_check(not ui.loot_roll_bar.visible, "no roll rule means no panel")
	ui.set_loot_roll_visible(true)
	await _frames()
	_rect_checks(ui, viewport, "desktop", 132.0)
	viewport.size = Vector2i(640,360)
	await _frames()
	_rect_checks(ui, viewport, "compact", 132.0)
	_check(not ui.quick_control_at(Vector2(630,130)), "outside point remains ordinary world input")
	# Mobile content-scale reflow, with the party dock open as it is after
	# chatting /accept. None of the standing roll controls obscure chat.
	viewport.size = Vector2i(1113,626)
	ui.show_panel()
	await _frames()
	_rect_checks(ui, viewport, "1113x626 open chat", 132.0)
	_check(not ui.loot_roll_bar.get_global_rect().intersects(ui.panel.get_global_rect()), "open chat remains separate from roll card")
	_check(ui.entry.has_focus(), "chat still owns text entry")
	ui.emote_button.pressed.emit()
	await _frames()
	_check(ui.quick_actions_open() and not ui.loot_roll_bar.visible, "modal emote palette temporarily owns input")
	ui.close_quick_actions()
	await _frames()
	_rect_checks(ui, viewport, "restore after palette", 132.0)
	_check(ui.panel.visible, "pre-palette open chat restored")
	ui.toggle_button.pressed.emit()
	viewport.size = Vector2i(640,360)
	await _frames()
	ui.set_ready_visible(true, "LongFixtureAdventurerHandle")
	await _frames()
	_rect_checks(ui, viewport, "compact with ready prompt", 132.0)
	_check(not ui.loot_roll_bar.get_global_rect().intersects(ui.ready_bar.get_global_rect()), "compact loot and ready do not overlap")
	ui.set_ready_visible(false)
	await _frames()
	ui.set_duel_visible(true, "Other long adventurer")
	await _frames()
	_rect_checks(ui, viewport, "compact with duel prompt",132.0)
	_check(not ui.loot_roll_bar.get_global_rect().intersects(ui.duel_bar.get_global_rect()), "compact loot and duel do not overlap")
	ui.set_ready_visible(true, "LongFixtureAdventurerHandle")
	await _frames()
	_check(not ui.loot_roll_bar.visible or (not ui.loot_roll_bar.get_global_rect().intersects(ui.ready_bar.get_global_rect()) and not ui.loot_roll_bar.get_global_rect().intersects(ui.duel_bar.get_global_rect())), "compact simultaneous prompts stay distinct")
	ui.set_ready_visible(false)
	ui.set_duel_visible(false)
	await _frames()
	viewport.size = Vector2i(320,240)
	await _frames()
	_rect_checks(ui, viewport, "320x240", 10.0)
	ui.set_ready_visible(true, "LongFixtureAdventurerHandle")
	ui.set_duel_visible(true, "Other long adventurer")
	await _frames()
	_check(not ui.loot_roll_bar.visible or (not ui.loot_roll_bar.get_global_rect().intersects(ui.ready_bar.get_global_rect()) and not ui.loot_roll_bar.get_global_rect().intersects(ui.duel_bar.get_global_rect())), "tiny simultaneous prompts never cover roll/ready/duel targets")
	ui.set_ready_visible(false)
	ui.set_duel_visible(false)
	await _frames()
	_rect_checks(ui, viewport, "restore after prompts", 10.0)
	var selected: Array[String] = []
	ui.loot_roll_chosen.connect(func(choice: String): selected.append(choice))
	for button in _buttons(ui.loot_roll_bar): button.pressed.emit()
	_check(selected == ["need", "greed", "pass"], "selected values once per ordinary press signal")
	# Actual GUI click dispatched through the root viewport, not emit():
	# Button.pressed should fire exactly once, and not retain keyboard focus.
	var click_button := _buttons(ui.loot_roll_bar)[0]
	var old_center: Vector2 = click_button.get_global_rect().get_center()
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.position = old_center
	down.global_position = old_center
	down.pressed = true
	root.push_input(down)
	await _frames()
	var up := down.duplicate() as InputEventMouseButton
	up.pressed = false
	root.push_input(up)
	await _frames()
	_check(selected == ["need","greed","pass","need"], "ordinary GUI pointer selects Need exactly once")
	_check(not click_button.has_focus(), "pointer does not leave roll action focused")

	ui.set_loot_roll_visible(false)
	await _frames()
	_check(not ui.loot_roll_bar.visible, "rule removal hides panel")
	_check(not ui.quick_control_at(old_center), "hidden panel no longer claims world point")
	ui.queue_free()
	await process_frame
	await process_frame
	print("LOOT_ROLL_GEOMETRY_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
