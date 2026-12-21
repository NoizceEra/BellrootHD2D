extends SceneTree
## Player-chosen name: validation, fallback, MP handle, wiring.
## Run: godot --headless --path . --script res://tools/player_name_smoke.gd
const PlayerName := preload("res://scripts/player_name.gd")
var checks := 0
var failures := 0
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("PLAYER_NAME_FAIL " + label)
		print("FAIL ", label)
func _initialize() -> void:
	check(PlayerName.valid("Pond"), "simple name valid")
	check(PlayerName.valid("Mary-Jane O'Pond"), "hyphen apostrophe valid")
	check(not PlayerName.valid(""), "empty rejected")
	check(not PlayerName.valid("P"), "too short rejected")
	check(not PlayerName.valid("PondPondPondPondP"), "too long rejected")
	check(not PlayerName.valid("Pond!"), "symbol rejected")
	check(not PlayerName.valid("9Pond"), "leading digit rejected")
	check(not PlayerName.valid("admin"), "reserved rejected")
	check(not PlayerName.valid("xXfuckXx"), "profanity rejected")
	check(PlayerName.clean("  Pond   Lily ") == "Pond Lily", "spaces collapsed")
	check(PlayerName.display("") == "Bellkeeper", "empty falls back")
	check(PlayerName.display(null) == "Bellkeeper", "null falls back")
	check(PlayerName.display("Fern") == "Fern", "chosen name shown")
	check(PlayerName.handle("Mary-Jane O'Pond") == "Mary-Jane_OPond", "mp handle folded")
	check(PlayerName.handle("").is_valid_identifier(), "fallback handle valid")
	var game := FileAccess.get_file_as_string("res://scripts/game.gd")
	check(game.contains('"player_name": ""'), "fresh flags carry player_name")
	check(game.contains("func hero_name()"), "game exposes hero_name")
	var hud := FileAccess.get_file_as_string("res://scripts/hud.gd")
	check(hud.contains("name_entry"), "name entry on character select")
	check(hud.contains("game.hero_name()"), "hud shows chosen name")
	var wp := FileAccess.get_file_as_string("res://scripts/world_presence.gd")
	check(wp.contains('player_name.gd").handle(game.flags.get("player_name"'), "mp identity uses chosen name")
	# Continue clarity: title + replace dialog name the saved journey
	# (name/level/region) from one read-only summary, never a bare button.
	check(game.contains("func save_summary()"), "game exposes save_summary")
	check(game.contains("SaveStore.read(save_path)"), "summary reads without loading")
	check(hud.contains("game.save_summary()"), "hud reads save summary")
	check(hud.contains("Lv %d"), "continue shows saved level")
	check(hud.contains("is saved on this device"), "replace dialog names saved journey")
	# Rename later + quiet autosave notice (wave 30): pause menu only,
	# frozen panels untouched; notice throttled, manual saves skip it.
	check(hud.contains("Rename your frog"), "pause menu offers rename")
	check(hud.contains("game.set_player_name(rename_entry.text)"), "rename reuses validated setter")
	check(hud.contains("You are %s now."), "rename confirms new name")
	check(game.contains("func save_game(manual := false)"), "save distinguishes manual")
	check(game.contains('hud.add_line("Progress saved")'), "checkpoint notice in log")
	check(game.contains("last_save_notice_msec"), "save notice throttled")
	check(hud.contains("game.save_game(true)"), "manual save skips log notice")
	# Onboarding leftovers (wave 38): pre-talk calms count, Wren's call
	# waits behind menus and re-arms on Continue, Enter in the name box
	# advances, a failed first save warns instead of vanishing.
	check(not game.contains("elif flags.talked and e.kind"), "pre-talk calms count toward 4")
	check(game.contains("flags.kills = mini(flags.kills + 1, 4)"), "calm count capped at goal")
	check(game.contains("wren_call_left = WREN_CALL_AFTER if not flags.talked"), "wren call re-armed on load")
	check(game.contains("hud.blocking() or hud.windows.visible"), "wren call waits behind menus")
	check(hud.contains("name_entry.text_submitted.connect"), "name entry Enter wired")
	check(hud.contains("Now choose your calling below."), "name Enter advances to callings")
	check(hud.contains("func _start_new_journey(id: String)"), "one new-journey start path")
	check(hud.contains("if not game.save_game():"), "first-save failure checked")
	check(hud.contains("Saving failed. Use pause-menu Save game"), "first-save failure warns player")
	check(not hud.contains("\n\t\tgame.save_game()\n"), "no bare ignored save in hud")
	print("player_name_smoke: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
