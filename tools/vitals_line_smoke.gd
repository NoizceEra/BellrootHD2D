extends SceneTree
## Wave 46: low-health drink prompt + status/buff seconds. The vignette
## pulsed but never told a new player to drink or which input does it;
## the status row named effects with no time left and never showed the
## Thunder Cordial buff. Display only — heal/economy unchanged.
const VitalsLine := preload("res://scripts/vitals_line.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("VITALS_LINE_FAIL: " + message)
func _initialize() -> void:
	_check(VitalsLine.low_hp_line(20.0, 100.0, true, 3, true, true, "press R") == "Low health — press R to drink (x3)", "desktop prompt names key and count")
	_check(VitalsLine.low_hp_line(20.0, 100.0, true, 1, true, true, "tap the red potion button").contains("tap the red potion button"), "touch prompt names the button")
	_check(VitalsLine.low_hp_line(29.9, 100.0, true, 2, true, true, "press ◀").contains("press ◀"), "pad prompt names the glyph")
	_check(VitalsLine.low_hp_line(30.0, 100.0, true, 3, true, true, "press R") == "", "at vignette threshold no prompt")
	_check(VitalsLine.low_hp_line(90.0, 100.0, true, 3, true, true, "press R") == "", "healthy no prompt")
	_check(VitalsLine.low_hp_line(20.0, 100.0, false, 3, true, true, "press R") == "", "dead no prompt, plaque owns it")
	_check(VitalsLine.low_hp_line(20.0, 100.0, true, 0, true, true, "press R") == "", "no drink in bag no false prompt")
	_check(VitalsLine.low_hp_line(20.0, 100.0, true, 3, false, true, "press R") == "", "drink cooldown no false prompt")
	_check(VitalsLine.low_hp_line(20.0, 0.0, true, 3, true, true, "press R") == "", "zero max hp safe")
	_check(VitalsLine.low_hp_line(20.0, 100.0, true, 3, true, false, "press R") == "", "safe regen out of combat no wasted potion")
	_check(VitalsLine.low_hp_line(15.0, 100.0, true, 3, true, false, "press R") != "", "emergency health prompts even out of combat")
	_check(VitalsLine.status_line({}, 0.0) == "", "no effects empty row")
	_check(VitalsLine.status_line({"burn": 2.1}, 0.0) == "Burn 3s", "status seconds ceil")
	_check(VitalsLine.status_line({"slow": 0.2}, 0.0) == "Slow 1s", "status never 0s while up")
	_check(VitalsLine.status_line({}, 12.0) == "Thunder Cordial 12s", "cordial buff finally shown")
	_check(VitalsLine.status_line({"burn": 2.0, "freeze": 5.0}, 9.5) == "Thunder Cordial 10s  Burn 2s  Freeze 5s", "statuses and buff together")
	_check(VitalsLine.status_line({"mystery": 0.0}, -1.0) == "Mystery", "non-positive keeps bare name, no invented time")
	var hud := FileAccess.get_file_as_string("res://scripts/hud.gd")
	_check(hud.contains('const VitalsLine := preload("res://scripts/vitals_line.gd")'), "hud preloads vitals line")
	_check(hud.contains("me_status.text = VitalsLine.status_line(p.statuses, p.buff_time)"), "status row shows seconds and buff")
	_check(hud.contains('Items.count(game.flags, "potion_red") + Items.count(game.flags, "stew")'), "prompt counts the R-slot drinks")
	_check(hud.contains("game.town.use_cd <= 0.0"), "prompt respects drink cooldown")
	_check(hud.contains("game.gamepad.QUICK_GLYPHS[0]"), "pad prompt uses quick glyph")
	_check(hud.contains('"%s %d / %d" % [c.resource, int(p.mana), int(p.max_mana)]'), "resource bar shows its max like health")
	_check(hud.contains("VitalsLine.status_line(t.statuses, 0.0)"), "target frame shows status seconds too")
	_check(hud.contains("hud_combat, drink_action"), "prompt gated on combat or emergency")
	_check(hud.find("VitalsLine.low_hp_line") < hud.find("prompt.text = onboarding_hint"), "low health outranks onboarding hint")
	# Wave 48: potion/quick slots show cooldown seconds like abilities.
	_check(hud.contains('s.cool.text = ("%d" % ceili(game.town.use_cd))'), "desktop potion slot shows seconds")
	var touch := FileAccess.get_file_as_string("res://scripts/touch.gd")
	_check(touch.contains('"%d" % ceili(game.town.use_cd)'), "touch potion disc shows seconds")
	print("VITALS_LINE_SMOKE checks=%d failures=%d" % [checks, failures])
	quit(1 if failures > 0 else 0)
