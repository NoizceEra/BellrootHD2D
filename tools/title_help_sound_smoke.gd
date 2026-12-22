extends SceneTree
## Wave 42: title screen answers first questions (Controls/Help + Sound
## On/Off, help raised above title, Esc/H work pre-game) and pressing an
## ability on cooldown gives deny feedback instead of silence.
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("TITLE_HELP_SOUND_FAIL: " + message)
func _initialize() -> void:
	var hud := FileAccess.get_file_as_string("res://scripts/hud.gd")
	var game := FileAccess.get_file_as_string("res://scripts/game.gd")
	var title := hud.substr(hud.find("func _build_title"), hud.find("func _build_select") - hud.find("func _build_title"))
	_check(title.contains('"Controls / Help"'), "title has Controls/Help button")
	_check(title.contains("toggle_sound()"), "title has Sound toggle button")
	_check(title.contains("_sync_sound_label()"), "sound label synced from saved volume at build")
	_check(hud.contains('title_sound_button.text = "Sound: Off" if float(game.options.volume) <= 0.0 else "Sound: On"'), "label reflects actual volume")
	_check(hud.contains("pre_mute_volume = float(game.options.volume)"), "mute remembers prior volume")
	_check(hud.contains('game.set_audio_option("volume", 0.0)'), "mute persists via audio settings")
	_check(hud.contains("pre_mute_volume if pre_mute_volume > 0.0 else 0.7"), "unmute restores (0.7 fallback if saved muted)")
	var help_fn := hud.substr(hud.find("func toggle_help"), 400)
	_check(help_fn.contains("help_panel.reparent(root)"), "help raised out of hud_root")
	_check(help_fn.contains("root.move_child(help_panel, -1)"), "help above title/select screens")
	var esc := hud.substr(hud.find("func escape()"), 700)
	_check(esc.find("elif help_panel.visible:") >= 0 and esc.find("elif help_panel.visible:") < esc.find("elif title_screen.visible:"), "Esc closes help before title early-return")
	_check(game.contains("elif k == KEY_H and not started:"), "H opens help on title")
	_check(game.find("elif k == KEY_H and not started:") < game.find("elif not started or get_tree().paused:"), "title H branch before not-started gate")
	_check(game.contains('return _deny("%s ready in %.1fs" % [a.name, player.cooldowns[i]])'), "cooldown press deny-toast with seconds")
	_check(not game.contains("if player.cooldowns[i] > 0.0:\n\t\treturn false"), "cooldown no longer silent")
	var pause := hud.substr(hud.find("func _build_pause"), hud.find("func _skill_kind") - hud.find("func _build_pause"))
	_check(pause.contains('"Save and quit"') and pause.contains("get_tree().quit()"), "desktop pause keeps Save and quit")
	_check(pause.contains('"Save and return to title"'), "web pause offers return to title")
	_check(pause.find("if game.save_game(true):") < pause.find('JavaScriptBridge.eval("location.reload()")'), "web title return saves before reload")
	_check(pause.count('toast("Save failed. Your journey is still open.")') == 2, "both exits stay open on save failure")
	_check(not pause.contains("reload_current_scene"), "no in-place scene reload (stale title/MP state)")
	print("TITLE_HELP_SOUND_SMOKE checks=%d failures=%d" % [checks, failures])
	quit(1 if failures > 0 else 0)
