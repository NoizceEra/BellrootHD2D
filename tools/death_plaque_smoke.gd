extends SceneTree
## Wave 45: death countdown plaque. The banner counts 3-2-1 while down,
## names where you wake, that nothing is lost, and that your party wakes
## with you; the target frame drops at death, not only at respawn.
const DeathPlaque := preload("res://scripts/death_plaque.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("DEATH_PLAQUE_FAIL: " + message)
func _initialize() -> void:
	_check(DeathPlaque.line(3.0).contains("in 3s"), "full wait shows 3s")
	_check(DeathPlaque.line(2.1).contains("in 3s"), "ceil keeps 3 until 2.0")
	_check(DeathPlaque.line(2.0).contains("in 2s"), "2.0 shows 2s")
	_check(DeathPlaque.line(0.2).contains("in 1s"), "last fraction shows 1s")
	_check(DeathPlaque.line(0.0).contains("in 1s"), "never shows 0s")
	_check(DeathPlaque.line(-1.0).contains("in 1s"), "negative clamps to 1s")
	_check(DeathPlaque.line(3.0).contains("Chimecross"), "names waking place")
	_check(DeathPlaque.line(3.0).contains("nothing lost"), "keeps W43 truth")
	_check(DeathPlaque.line(3.0).contains("party wakes with you"), "party reset told")
	var hud := FileAccess.get_file_as_string("res://scripts/hud.gd")
	var game := FileAccess.get_file_as_string("res://scripts/game.gd")
	_check(hud.contains('const DeathPlaque := preload("res://scripts/death_plaque.gd")'), "hud preloads plaque")
	_check(hud.contains("banner_sub.text = DeathPlaque.line(game.death_timer)"), "plaque counts live")
	_check(hud.contains("banner_time = maxf(banner_time, 1.0)"), "plaque stays opaque")
	_check(hud.contains("elif death_plaque:"), "plaque clears on waking")
	var died := game.substr(game.find("func _on_player_died"), 300)
	_check(died.contains("death_timer = 3.0"), "wait unchanged at 3s")
	_check(died.contains("target = null"), "target drops at death")
	print("DEATH_PLAQUE_SMOKE checks=%d failures=%d" % [checks, failures])
	quit(1 if failures > 0 else 0)
