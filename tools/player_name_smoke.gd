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
	check(wp.contains("PlayerName.handle"), "mp identity uses chosen name")
	print("player_name_smoke: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
