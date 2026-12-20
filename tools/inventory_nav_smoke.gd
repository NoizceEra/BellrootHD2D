extends SceneTree
## Inventory tightening + menu nav: live search, empty state, filter counts, tooltips.
func _initialize() -> void:
	var checks := 0
	var failures := 0
	var win := FileAccess.get_file_as_string("res://scripts/windows.gd")
	var hud := FileAccess.get_file_as_string("res://scripts/hud.gd")
	for pair in [[win, "search.text_changed.connect", "live search"], [win, "Nothing in the satchel matches", "empty state"], [win, "Clear search & filters", "clear filters"], [win, "tooltip_text = \"%s x%d", "slot tooltip"], [win, "Previous page", "paging tooltip"], [hud, "Inventory", "nav present"], [hud, "\"close\":\" (Esc)\"", "close shortcut tooltip"]]:
		checks += 1
		if not pair[0].contains(pair[1]):
			failures += 1
			push_error("INVENTORY_NAV_FAIL " + pair[2])
	print("inventory_nav_smoke: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
