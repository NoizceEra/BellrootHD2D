extends SceneTree
## Wave 44: touch skill/potion discs explain themselves. A tap uses the
## slot on release; holding 0.35s shows the shared tooltip and uses
## nothing; sliding off cancels. Desktop quick slots gain hover tips
## naming the drink that will actually be consumed (stew preference).
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("TOUCH_INSPECT_FAIL: " + message)
func _initialize() -> void:
	var hud := FileAccess.get_file_as_string("res://scripts/hud.gd")
	var touch := FileAccess.get_file_as_string("res://scripts/touch.gd")
	_check(touch.contains("const HOLD_INSPECT := 0.35"), "hold threshold named")
	_check(touch.contains("var pending := {}"), "deferred tap state")
	var down := touch.substr(touch.find("func finger_down"), 600)
	_check(down.contains('pending[finger] = {"id": id, "held_for": 0.0, "inspected": false}'), "skill/potion tap deferred, not cast on finger-down")
	_check(down.contains("else:\n\t\t\tpress(id)"), "other buttons still act instantly")
	var proc := touch.substr(touch.find("func _process"), 700)
	_check(proc.contains("entry.held_for >= HOLD_INSPECT"), "hold timer fires inspect")
	_check(proc.contains("hud.show_slot_tip(int(entry.id.substr(1)))"), "hold shows skill tip")
	_check(proc.contains("hud.show_quick_tip(int(entry.id.substr(1)))"), "hold shows potion tip")
	var up := touch.substr(touch.find("func finger_up"), 500)
	_check(up.contains("if entry.inspected:"), "inspected hold uses nothing on release")
	_check(up.contains("elif not _controls_blocked():\n\t\t\tpress(entry.id)"), "quick tap uses slot on release")
	var move := touch.substr(touch.find("func finger_move"), 500)
	_check(move.contains("button_at(at) != pending[finger].id"), "sliding off disc cancels")
	var rel := touch.substr(touch.find("func release"), 300)
	_check(rel.contains("pending.clear()"), "release drops pending taps")
	_check(hud.contains("func slot_tip(i: int) -> String:"), "shared slot tip")
	_check(hud.contains('return "Empty slot %d. Equip a skill in Skills [K]." % (i + 1)'), "empty slot explains itself")
	_check(hud.contains("func quick_tip(i: int) -> String:"), "shared quick tip")
	_check(hud.contains('return "Next drink: %s (x%d)\\n%s" % [item.name, have, item.desc]'), "quick tip names actual next drink")
	_check(hud.contains("s.panel.mouse_entered.connect(func(): show_quick_tip(i))"), "desktop potion hover tip")
	_check(hud.contains("s.panel.mouse_entered.connect(func(): show_slot_tip(i))"), "desktop skill hover uses shared tip")
	_check(hud.contains("Hold a skill or potion button to read it; tap to use it."), "help teaches hold-to-read")
	print("TOUCH_INSPECT_SMOKE checks=%d failures=%d" % [checks, failures])
	quit(1 if failures > 0 else 0)
