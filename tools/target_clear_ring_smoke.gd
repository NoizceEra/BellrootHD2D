extends SceneTree
## Wave 43: targeted foe gets a gold ground ring, Esc / click-empty clear
## Wave 74: target frame also names who the foe is hunting.
## the target, vendor buy/sell announce, death banner says nothing is lost.
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("TARGET_CLEAR_RING_FAIL: " + message)
func _initialize() -> void:
	var hud := FileAccess.get_file_as_string("res://scripts/hud.gd")
	var game := FileAccess.get_file_as_string("res://scripts/game.gd")
	var town := FileAccess.get_file_as_string("res://scripts/town.gd")
	_check(game.contains("var target_ring: MeshInstance3D"), "single shared target ring")
	_check(game.contains('combat.glow(Color("ffd84a"), 1.4)'), "ring gold like selected nameplate")
	_check(game.contains("SHADOW_CASTING_SETTING_OFF"), "ring casts no shadow")
	_check(game.contains("target_ring.visible = false"), "ring hidden until targeted")
	_check(game.contains("target_ring.visible = target != null and is_instance_valid(target)"), "ring follows target validity")
	_check(game.contains("target_ring.global_position = target.global_position"), "ring tracks foe position")
	var pick := game.substr(game.find("func pick_target"), 700)
	_check(pick.contains("var picked: Node3D = null"), "pick starts empty")
	_check(pick.contains("target = picked"), "click-empty clears target")
	_check(not pick.contains("target = e"), "pick no longer leaves stale target")
	var esc := hud.substr(hud.find("func escape()"), 900)
	_check(esc.contains("elif game.target != null and not pause_menu.visible:"), "Esc clears target branch")
	_check(esc.find("elif game.target != null") > esc.find("elif windows.visible:"), "panel closing wins over target clear")
	_check(esc.find("elif game.target != null") < esc.find("set_paused(not pause_menu.visible)"), "target clear before pause")
	_check(hud.contains("select target (Esc or click ground clears)"), "help teaches clearing")
	_check(town.contains('game.say("Bought %s for %d Chimes" % [Items.ITEMS[id].name, price])'), "buy announces item and price")
	_check(town.contains('game.say("Sold %s for %d Chimes" % [Items.ITEMS[id].name, value])'), "sell announces item and value")
	_check(game.contains('hud.banner("Knocked out", "You will wake in Chimecross — nothing lost")'), "death banner says nothing lost")
	var enemy := FileAccess.get_file_as_string("res://scripts/enemy.gd")
	_check(enemy.contains("if selected or near:"), "nearby foes show nameplate before targeting")
	_check(enemy.contains('plate.text = "%s  Lv%d" % [title, level]'), "plate shows name and level")
	_check(enemy.contains('plate.text += "\\n" + "|".repeat(ceili(hp / max_hp * 12.0))'), "damaged foe keeps HP bars under name")
	_check(enemy.contains('plate.text = ""'), "far unselected foe plate stays empty")
	_check(hud.contains("var target_of: Label"), "target frame has a target-of-target line")
	_check(hud.contains('return "Hunting you"'), "foe on the player says so plainly")
	_check(hud.contains('return "Not hunting anyone yet"'), "idle foe says it is not hunting")
	_check(hud.contains('return "Hunting %s"'), "foe on a companion names them")
	_check(hud.contains("target_of.text = target_of_line(t)"), "target-of-target refreshes with the frame")
	_check(hud.contains('Color("ff8a7a") if target_of.text == "Hunting you"'), "hunting-you line is warning-coloured")
	print("TARGET_CLEAR_RING_SMOKE checks=%d failures=%d" % [checks, failures])
	quit(1 if failures > 0 else 0)
