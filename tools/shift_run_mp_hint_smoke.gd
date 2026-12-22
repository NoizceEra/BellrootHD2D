extends SceneTree
## Wave 62: Shift/touch-rim/pad run is clamped to walk speed in the
## authoritative shared world (server authorizes 4 units/s), so the game
## must say so once in the moment, animate at walk rate there, and qualify
## every run instruction as solo. Static checks, title_help_sound pattern.
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("SHIFT_RUN_MP_HINT_FAIL: " + message)
func _initialize() -> void:
	var player := FileAccess.get_file_as_string("res://scripts/player.gd")
	var hud := FileAccess.get_file_as_string("res://scripts/hud.gd")
	var gamepad := FileAccess.get_file_as_string("res://scripts/gamepad.gd")
	var readme := FileAccess.get_file_as_string("res://README.md")
	var server := FileAccess.get_file_as_string("res://multiplayer/server/world_movement.js")
	var sync := FileAccess.get_file_as_string("res://scripts/world_motion_sync.gd")
	_check(player.contains("var _mp_run_hinted := false"), "session-once hint flag")
	_check(player.contains("uses_authoritative_movement()"), "hint tied to authoritative movement")
	_check(player.contains("if run > 1.0 and input != Vector2.ZERO and can_act() and dodge_time <= 0.0 and not _mp_run_hinted:"), "hint fires only on capped run input, once")
	_check(player.contains('game.hud.toast("Shared world keeps an even pace'), "toast explains even pace")
	_check(player.contains('game.say("Shared world keeps an even pace'), "log line keeps the explanation readable")
	_check(player.contains("velocity=velocity.limit_length(SPEED)"), "authoritative cap unchanged")
	_check(player.contains("animate(delta, input != Vector2.ZERO, 8.0 * (1.0 if authoritative else run))"), "legs animate at walk rate when capped")
	_check(not player.contains("animate(delta, input != Vector2.ZERO, 8.0 * run)"), "no run-rate legs under the cap")
	_check(hud.contains("Shift    run (solo"), "help qualifies Shift run as solo")
	_check(not hud.contains("Shift    run\\n"), "no bare Shift run line in help")
	_check(hud.contains("type /help in chat for every command"), "help surfaces shared-world slash commands")
	_check(hud.contains("Party    Leave Party button under the party list (or /leave); leader clicks a member to Kick or Make Leader"), "help surfaces party commands + ready buttons")
	_check(gamepad.contains("push fully to run, solo"), "gamepad help qualifies run as solo")
	_check(readme.contains("Shift run (solo"), "README qualifies Shift run as solo")
	_check(readme.contains("push to the rim to run, solo"), "README qualifies touch rim-run as solo")
	_check(server.contains("const SPEED=4.0"), "server speed unchanged (no protocol drift)")
	_check(sync.contains("const MAX_SPEED := 4.0"), "motion sync cap unchanged")
	print("SHIFT_RUN_MP_HINT_SMOKE checks=%d failures=%d" % [checks, failures])
	quit(1 if failures > 0 else 0)
