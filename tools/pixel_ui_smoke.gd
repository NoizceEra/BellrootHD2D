extends SceneTree
## Native pixel-UI guard: slot states, hover/focus ring, key cap,
## dialogue nameplate, inventory selected state. No third-party art.
const Main := preload("res://main.tscn")
const PixelUI := preload("res://scripts/pixel_ui.gd")
var checks := 0
var failures := 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("PIXEL_UI_FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scratch := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty():
		quit(2)
		return
	# Style primitives: square, hard-edged, gold selection.
	var sel: StyleBoxFlat = PixelUI.slot("selected")
	_check(sel.corner_radius_top_left == 0 and not sel.anti_aliasing, "selected square hard edge")
	_check(sel.border_color == PixelUI.BELL_GOLD_BRIGHT and sel.border_width_top == 4, "selected gold border")
	_check(PixelUI.slot("poor").bg_color != PixelUI.slot("ready").bg_color, "poor state distinct")
	_check(PixelUI.ring().bg_color.a == 0.0, "ring transparent fill")
	_check(PixelUI.nameplate().bg_color == PixelUI.PARCHMENT, "nameplate parchment")
	var world := Main.instantiate()
	root.add_child(world)
	var game: Node = world.game
	game.save_path = scratch.path_join("pixel_ui.json")
	game.new_game("bellstaff")
	game.started = true
	var hud: Node = game.hud
	hud.rebuild_hotbar()
	_check(hud.slots.size() == 6, "six hotbar slots")
	var s: Dictionary = hud.slots[0]
	_check(s.panel.focus_mode == Control.FOCUS_ALL, "slot focusable")
	_check(s.ring != null and not s.ring.visible, "ring hidden at rest")
	s.panel.mouse_entered.emit()
	_check(s.ring.visible, "ring shows on hover")
	s.panel.mouse_exited.emit()
	_check(not s.ring.visible, "ring hides after hover")
	_check(s.panel.get_node_or_null("KeyCap") != null, "key cap chip present")
	_check(s.cap.text == "1", "key cap glyph")
	# Slot frame is batched chrome since QA 2026-12-22 (canvas
	# runs); the panel stylebox stays empty, chrome layers exist.
	_check(s.panel.get_theme_stylebox("panel") is StyleBoxEmpty, "hotbar frame batched, panel empty")
	_check(hud.dock_chrome_back != null and hud.dock_chrome_front != null and hud.corner_chrome != null, "HUD chrome layers present")
	_check(hud.corner_buttons.size() == 7, "seven corner buttons batched")
	# Dialogue nameplate plaque wraps the speaker name.
	_check(hud.dialog_name.get_parent().name == "SpeakerNameplate", "speaker nameplate plaque")
	# Inventory slot states incl. gold selected.
	hud.windows.open("bag")
	var found_selected := false
	var stack: Array = [hud.windows]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is Button:
			var normal: StyleBox = n.get_theme_stylebox("normal")
			if normal is StyleBoxFlat and normal.border_color == PixelUI.BELL_GOLD_BRIGHT:
				found_selected = true
		for c in n.get_children():
			stack.append(c)
	_check(found_selected or hud.windows.selected == "", "selected inventory slot gold or none selected")
	hud.windows.close()
	print("PIXEL_UI_SMOKE checks=%d failures=%d" % [checks, failures])
	world.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
