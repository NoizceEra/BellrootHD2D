extends SceneTree
## Wave 70: long walks meant holding W the whole way. Auto-run latches
## the current hand direction (or facing standing still) on X / NumLock /
## left-stick click and keeps walking it hands-free, chat included.
## Manual input, menus/dialog/pause, death, dodge and interact cancel;
## speed rules unchanged (Shift solo, shared-world cap), and the shared
## world syncs it free because it already sends input direction.
## Static checks, unstuck pattern; runtime asserts in tests.gd.
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("AUTO_RUN_FAIL: " + message)
func _initialize() -> void:
	var player := FileAccess.get_file_as_string("res://scripts/player.gd")
	var game := FileAccess.get_file_as_string("res://scripts/game.gd")
	var hud := FileAccess.get_file_as_string("res://scripts/hud.gd")
	var pad := FileAccess.get_file_as_string("res://scripts/gamepad.gd")
	var tests := FileAccess.get_file_as_string("res://scripts/tests.gd")
	_check(player.contains("var auto_run := Vector2.ZERO"), "session-only latch, no save-schema change")
	_check(player.contains("func toggle_auto_run() -> void:"), "toggle verb exists")
	_check(player.contains("func manual_input() -> Vector2:"), "hand-direction chain shared by toggle and physics")
	_check(player.contains("auto_run = dir.normalized()"), "latch is unit length, speed rules unchanged")
	var phys := player.substr(player.find("func _physics_process("))
	_check(phys.contains("auto_run = Vector2.ZERO\n\t\t\tstop_follow()\n\t\telif not game.chat_typing():"), "menu/dialog opening clears the latch, no silent resume")
	_check(phys.contains("elif not game.chat_typing():"), "chat typing neither cancels nor steers the latch")
	_check(phys.contains("if input != Vector2.ZERO:\n\t\t\t\tauto_run = Vector2.ZERO"), "manual input cancels the latch")
	_check(phys.contains("input = auto_run"), "latch drives movement hands-free")
	_check(phys.contains("KEY_SHIFT) and not game.chat_typing()"), "typing a capital cannot sprint the latch")
	_check(player.contains("if not alive:\n\t\tauto_run = Vector2.ZERO"), "death clears the latch")
	_check(game.contains("(k == KEY_X or k == KEY_NUMLOCK) and not input_locked() and not chat_typing()"), "X / NumLock toggle, never while typing or in a menu")
	_check(game.contains("player.auto_run = Vector2.ZERO\n\t\t\tplayer.stop_follow()\n\t\t\tinteract()"), "interact cancels the latch")
	_check(game.contains("player.auto_run = Vector2.ZERO\n\tplayer.stop_follow()\n\tdungeon.leave(false)"), "respawn clears the latch")
	_check(game.contains("Physics is halted, so the auto-run latch cannot clear itself"), "pause clears the latch while physics is halted")
	_check(pad.contains("JOY_BUTTON_LEFT_STICK: game.player.toggle_auto_run()"), "left-stick click toggles on pad")
	_check(pad.contains("Press left stick    auto-run on/off"), "pad help teaches auto-run")
	_check(hud.contains("X / NumLock    auto-run on/off"), "keyboard help teaches auto-run")
	_check(tests.contains('"auto-run walks with no hands on the keys"'), "runtime walk assert in tests.gd")
	_check(tests.contains('"pause clears auto-run so it cannot resume itself"'), "runtime pause assert in tests.gd")
	# Wave 76 hide-HUD: Alt+Z screenshot mode, same input/help surfaces.
	var presence := FileAccess.get_file_as_string("res://scripts/world_presence.gd")
	_check(game.contains("k == KEY_Z and event.alt_pressed and not chat_typing()"), "Alt+Z toggle, never while typing")
	_check(hud.contains("var hud_hidden := false"), "session-only hidden state, no save-schema change")
	_check(hud.contains("func toggle_hud() -> void:"), "toggle verb exists")
	_check(hud.count("hud_root.visible = not hud_hidden") == 2, "toggle and close_menus both respect hidden state")
	_check(hud.contains("touch.active and game.started and not hud_hidden"), "refresh cannot resurrect touch controls while hidden")
	_check(hud.contains("presence.chat_ui.visible = not hud_hidden"), "chat dock layer flips with the HUD")
	_check(presence.contains("chat_ui.visible = not game.hud.hud_hidden"), "connecting while hidden does not resurrect the dock")
	_check(hud.contains("Alt+Z    hide/show the HUD for screenshots"), "keyboard help teaches hide-HUD")
	# Wave 77 screenshot key: F12/F10 capture, same input/help surfaces.
	_check(game.contains("(k == KEY_F12 or k == KEY_F10) and not chat_typing()"), "F12/F10 capture, never while typing")
	_check(game.contains("func capture_screenshot() -> void:"), "capture verb exists")
	_check(game.contains("await RenderingServer.frame_post_draw"), "toast cannot land in the shot")
	_check(game.contains('"user://screenshots"') and game.contains("make_dir_recursive_absolute"), "screenshots folder created")
	_check(game.contains("img.save_png(path) == OK"), "save error is checked, not fire-and-forget")
	_check(game.contains("JavaScriptBridge.force_fs_sync()"), "web storage flushed")
	_check(game.contains("downloads coming later"), "web limitation stated honestly")
	_check(hud.contains("F12 / F10    save a screenshot"), "keyboard help teaches screenshot key")
	# Wave 79 nameplates: Alt+V toggle, independent of Alt+Z hide-HUD.
	var cull := FileAccess.get_file_as_string("res://scripts/label_cull.gd")
	var unit := FileAccess.get_file_as_string("res://scripts/unit.gd")
	var enemy := FileAccess.get_file_as_string("res://scripts/enemy.gd")
	var ally := FileAccess.get_file_as_string("res://scripts/ally.gd")
	var town := FileAccess.get_file_as_string("res://scripts/town.gd")
	var chorling := FileAccess.get_file_as_string("res://scripts/chorling.gd")
	var visual := FileAccess.get_file_as_string("res://scripts/online_visual.gd")
	_check(cull.contains("static var plates_shown := true"), "nameplates shown by default, session-only flag")
	_check(game.contains("k == KEY_V and event.alt_pressed and not chat_typing()"), "Alt+V toggle, never while typing")
	_check(game.find("hud.toggle_nameplates()") < game.find('hud.windows.toggle("wardrobe")'), "Alt+V branch before plain V or wardrobe wins")
	_check(hud.contains("func toggle_nameplates() -> void:"), "toggle verb exists")
	_check(hud.contains('get_nodes_in_group("nameplate")'), "hiding sweeps every plate now")
	_check(hud.contains('plate.has_meta("plate_always")'), "showing restores only always-on peer plates at once")
	var hud_toggle := hud.substr(hud.find("func toggle_hud()"), hud.find("func toggle_nameplates()") - hud.find("func toggle_hud()"))
	_check(not hud_toggle.contains("plates_shown") and not hud_toggle.contains("\"nameplate\""), "Alt+Z hide-HUD stays independent of nameplates")
	_check(unit.contains('plate.add_to_group("nameplate")') and visual.contains('plate.add_to_group("nameplate")') and town.contains('names[id].add_to_group("nameplate")') and chorling.contains('plate.add_to_group("nameplate")'), "every plate family joins the sweep group")
	_check(enemy.contains("plate.visible = LabelCull.plates_shown and not plate.text.is_empty()"), "foe writer cannot resurrect a hidden plate")
	_check(ally.contains("plate.visible = LabelCull.plates_shown and (recruited"), "ally writer cannot resurrect a hidden plate")
	_check(town.contains("names[id].visible = LabelCull.plates_shown and show_actor"), "town writer cannot resurrect a hidden plate")
	_check(chorling.contains("plate.visible=LabelCull.plates_shown and not following()"), "Chorling writer cannot resurrect a hidden plate")
	_check(visual.contains("plate.visible = LabelCull.plates_shown"), "peer spawning while hidden stays hidden")
	_check(hud.contains("Alt+V    show/hide nameplates"), "keyboard help teaches nameplate toggle")
	print("AUTO_RUN_SMOKE checks=%d failures=%d" % [checks, failures])
	quit(1 if failures > 0 else 0)
