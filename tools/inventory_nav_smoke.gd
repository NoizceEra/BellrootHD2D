extends SceneTree
## Inventory tightening + menu nav: live search, empty state, filter counts,
## tooltips, right-click use/equip, empty-slot focus skip, stack counts,
## keyboard menu focus (gamepad keeper shared with keyboard players),
## first-steps onboarding hint (controls taught in-flow, self-retiring).
func _initialize() -> void:
	var checks := 0
	var failures := 0
	var win := FileAccess.get_file_as_string("res://scripts/windows.gd")
	var hud := FileAccess.get_file_as_string("res://scripts/hud.gd")
	var pad := FileAccess.get_file_as_string("res://scripts/gamepad.gd")
	var touch := FileAccess.get_file_as_string("res://scripts/touch.gd")
	var town := FileAccess.get_file_as_string("res://scripts/town.gd")
	var game := FileAccess.get_file_as_string("res://scripts/game.gd")
	var items := FileAccess.get_file_as_string("res://scripts/items.gd")
	for pair in [[win, "search.text_changed.connect", "live search"], [win, "Nothing in the satchel matches", "empty state"], [win, "Clear search & filters", "clear filters"], [win, "tooltip_text = \"%s x%d", "slot tooltip"], [win, "Previous page", "paging tooltip"], [hud, "Inventory", "nav present"], [hud, "\"close\":\" (Esc)\"", "close shortcut tooltip"], [win, "MOUSE_BUTTON_RIGHT", "right-click slot action"], [win, "Right-click a slot to use or equip at once", "right-click hint"], [win, "b.focus_mode = Control.FOCUS_NONE", "empty slots skip focus"], [win, "Use (x%d left)", "use shows stack left"], [win, "\"%s  x%d\" % [it.name, owned]", "detail title count"], [pad, "keyboard_menu_focus = true", "key press enables menu focus"], [pad, "keyboard_menu_focus = false", "mouse/touch keeps click focus"], [pad, "pad_active or keyboard_menu_focus", "keeper runs for keyboard"], [pad, "shared.social_ui.panel", "social/mail panel gets focus"], [pad, "not list[i] is LineEdit", "first focus skips text fields"], [pad, "gui_release_focus()", "closed menu releases hidden focus"], [pad, '"journal", "options"', "frozen panels keep keyboard behaviour"], [hud, "part.gui_input.connect(open_map)", "minimap click opens map"], [hud, 'open_menu("journal")', "tracker click opens journal"], [hud, '"Help · H"', "corner help button"], [hud, '"Controls / Help"', "pause help button"], [hud, "Y    Chorling ability", "help text lists Y"], [hud, "Enter    chat (shared world)", "help text lists chat"], [hud, "Click / tap a player", "help text lists player menu"], [touch, 'hud.toggle_help()', "touch help disc"], [touch, 'out["help"]', "touch help layout"], [hud, 'nav_bar(map_nav, "map")', "map nav bar"], [hud, "map_nav.visible = on", "map nav toggles with map"], [pad, "hud.map_nav", "map nav focus roots"], [hud, "Close map (M / Esc)", "map close tooltip"], [hud, "side quest", "tracker side-quest hint"], [hud, "bag_label.visible = not side.is_empty()", "side quests visible by default"], [hud, "static func onboarding_hint", "onboarding hint exists"], [hud, "WASD / arrows move", "hint teaches movement"], [hud, "Tab / click target", "hint teaches targeting"], [hud, "Left stick moves", "hint touch/pad movement"], [hud, "LB target", "hint pad targeting"], [hud, "talked and kills >= 4", "hint retires after first quest"], [hud, 'prompt.text == "" and not blocking()', "hint never replaces real prompt"], [hud, "not windows.visible and not bigmap.visible", "hint hides under windows/map"], [town, "Already full — saved for later", "full-HP potion not wasted"], [town, "p.hp < p.max_hp", "heal guard"], [town, "p.mana < p.max_mana", "mana guard"], [town, "p.statuses.has(status)", "cleanse usable at full"], [game, "Skill point gained, %s%s", "level-up banner input-aware"], [items, '"tonic", "ember_salve", "windwake_draught", "rootguard_decoction", "stormsong_reserve"', "coin sink stocked at tinker"]]:
		checks += 1
		if not pair[0].contains(pair[1]):
			failures += 1
			push_error("INVENTORY_NAV_FAIL " + pair[2])
	print("inventory_nav_smoke: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
