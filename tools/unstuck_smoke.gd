extends SceneTree
## Wave 69: a frog wedged on scenery had no way out but quit/reload,
## and the save could restore the wedge. Unstuck hops back to the last
## ground the frog demonstrably walked to while safe: session-only
## anchor, solo/out-of-combat/out-of-dungeon gates, 40 m cap so it can
## never stand in for a paid ferry, no heal, Chimes untouched. Static
## checks, shop_buyback pattern; runtime asserts in tests.gd.
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("UNSTUCK_FAIL: " + message)
func _initialize() -> void:
	var game := FileAccess.get_file_as_string("res://scripts/game.gd")
	var hud := FileAccess.get_file_as_string("res://scripts/hud.gd")
	var tests := FileAccess.get_file_as_string("res://scripts/tests.gd")
	_check(game.contains("var last_safe_ground := HOME"), "session-only safe-ground anchor, no save-schema change")
	_check(game.contains("player.global_position.distance_to(last_safe_ground) >= 1.5"), "sampler records only movement-proven ground, never a standstill wedge")
	_check(game.contains("func unstuck_blocker() -> String:"), "plain-words blocker verb exists")
	_check(game.contains("func unstuck() -> String:"), "unstuck verb exists")
	var body := game.substr(game.find("func unstuck_blocker("), game.find("func respawn_player(") - game.find("func unstuck_blocker("))
	_check(body.contains("shared_presence.connected or shared_presence.connecting or shared_presence.home_active()"), "shared world gated, solo-only v1")
	_check(body.contains("online.connected or online.connecting or online.reconnecting"), "legacy online preview gated too")
	_check(body.contains("dungeon.inside()"), "dungeon gated, stair is the way out")
	_check(body.contains("Interiors.at(player.global_position)"), "interior gated")
	_check(body.contains("in_combat()"), "combat gated like the ferry")
	_check(body.contains("distance_to(last_safe_ground) > 40.0"), "40 m cap, cannot stand in for a ferry")
	_check(body.contains("Time.get_ticks_msec() - _unstuck_at_msec < 10000"), "10 s cooldown against hop chains")
	_check(body.contains("dungeon._move(last_safe_ground)"), "hop reuses the travel move primitive")
	_check(body.count("save_game()") == 1 and body.contains("dungeon._move(previous)"), "one save, rollback to the wedge on failure")
	_check(not body.contains("flags.coins") and not body.contains("player.hp"), "no Chimes, no heal")
	_check(game.contains("last_safe_ground = saved_position"), "anchor resets to the loaded position")
	_check(hud.contains('_button(pv, "I\'m stuck — safe ground"'), "pause-menu button in plain words")
	_check(hud.contains("unstuck_hint.text = reason"), "refusal reason shown inside the pause menu")
	_check(hud.contains("save, rename your frog, and unstuck live there"), "help text points at unstuck")
	_check(tests.contains('"unstuck returns the frog to safe ground"'), "runtime hop assert in tests.gd")
	_check(tests.contains('"unstuck cannot stand in for a ferry"'), "runtime ferry-cap assert in tests.gd")
	print("UNSTUCK_SMOKE checks=%d failures=%d" % [checks, failures])
	quit(1 if failures > 0 else 0)
