extends SceneTree
## Inventory tightening + menu nav: live search, empty state, filter counts,
## tooltips, right-click use/equip, empty-slot focus skip, stack counts,
## keyboard menu focus (gamepad keeper shared with keyboard players).
func _initialize() -> void:
	var checks := 0
	var failures := 0
	var win := FileAccess.get_file_as_string("res://scripts/windows.gd")
	var hud := FileAccess.get_file_as_string("res://scripts/hud.gd")
	var pad := FileAccess.get_file_as_string("res://scripts/gamepad.gd")
	for pair in [[win, "search.text_changed.connect", "live search"], [win, "Nothing in the satchel matches", "empty state"], [win, "Clear search & filters", "clear filters"], [win, "tooltip_text = \"%s x%d", "slot tooltip"], [win, "Previous page", "paging tooltip"], [hud, "Inventory", "nav present"], [hud, "\"close\":\" (Esc)\"", "close shortcut tooltip"], [win, "MOUSE_BUTTON_RIGHT", "right-click slot action"], [win, "Right-click a slot to use or equip at once", "right-click hint"], [win, "b.focus_mode = Control.FOCUS_NONE", "empty slots skip focus"], [win, "Use (x%d left)", "use shows stack left"], [win, "\"%s  x%d\" % [it.name, owned]", "detail title count"], [pad, "keyboard_menu_focus = true", "key press enables menu focus"], [pad, "keyboard_menu_focus = false", "mouse/touch keeps click focus"], [pad, "pad_active or keyboard_menu_focus", "keeper runs for keyboard"], [pad, "shared.social_ui.panel", "social/mail panel gets focus"], [pad, "not list[i] is LineEdit", "first focus skips text fields"], [pad, "gui_release_focus()", "closed menu releases hidden focus"], [pad, '"journal", "options"', "frozen panels keep keyboard behaviour"]]:
		checks += 1
		if not pair[0].contains(pair[1]):
			failures += 1
			push_error("INVENTORY_NAV_FAIL " + pair[2])
	print("inventory_nav_smoke: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
