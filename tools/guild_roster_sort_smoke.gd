extends SceneTree
## Guild roster sort (client-only, session-only): online-first (default),
## name A-Z, and role-then-name over already-received member rows,
## composing with the #429 search/online-only filter. Sorting sends
## nothing, stores nothing, mutates no input, and never invents
## presence: unknown-presence rows sit between online and offline in
## online order and are never rendered as offline.
const SocialUI = preload("res://scripts/world_social_ui.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ROSTER_SORT_FAIL: " + message)
func _handles(rows: Array) -> Array:
	return rows.map(func(m): return str(m.get("handle", "")))
func _labels(node: Node, out: Array) -> Array:
	for child in node.get_children():
		if child is Label:
			out.append(child.text)
		_labels(child, out)
	return out
func _member_labels(ui: Variant) -> Array:
	return _labels(ui.body, []).filter(func(t): return (t.contains(" / owner") or t.contains(" / officer") or t.contains(" / member")) and not t.contains("Renown"))
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var members := [
		{"handle": "briar", "role": "member", "online": false},
		{"handle": "Moss", "role": "owner", "online": true},
		{"handle": "fern", "role": "officer"},
		{"handle": "Ash", "role": "member", "online": true},
		{"handle": "Clover", "role": "officer", "online": false},
	]
	# Pure sort orders.
	_check(_handles(SocialUI.roster_sorted(members, "online")) == ["Moss", "Ash", "fern", "briar", "Clover"], "online-first, unknown before offline, stable ties")
	_check(_handles(SocialUI.roster_sorted(members, "name")) == ["Ash", "briar", "Clover", "fern", "Moss"], "name A-Z case-insensitive")
	_check(_handles(SocialUI.roster_sorted(members, "role")) == ["Moss", "Clover", "fern", "Ash", "briar"], "role owner>officer>member, then name")
	_check(_handles(SocialUI.roster_sorted(members, "bogus")) == ["Moss", "Ash", "fern", "briar", "Clover"], "unknown mode falls back to online")
	_check(_handles(members) == ["briar", "Moss", "fern", "Ash", "Clover"], "input array not mutated")
	_check(SocialUI.roster_sorted([], "name").is_empty(), "empty roster sorts empty")
	_check(_handles(SocialUI.roster_sorted([{"handle": "Solo", "role": "member"}], "role")) == ["Solo"], "single row")
	var odd := [
		{"handle": "Zed", "role": "guest"},
		{"handle": "Amy", "role": "ally"},
		{"handle": "Moss", "role": "member"},
	]
	_check(_handles(SocialUI.roster_sorted(odd, "role")) == ["Moss", "Amy", "Zed"], "unknown roles after member, alphabetical")
	# Cycle + labels.
	_check(SocialUI.roster_next_sort("online") == "name", "cycle online->name")
	_check(SocialUI.roster_next_sort("name") == "role", "cycle name->role")
	_check(SocialUI.roster_next_sort("role") == "online", "cycle role->online")
	_check(SocialUI.roster_next_sort("bogus") == "online", "cycle unknown->online")
	_check(SocialUI.roster_sort_label("online") == "Sort: Online" and SocialUI.roster_sort_label("name") == "Sort: Name" and SocialUI.roster_sort_label("role") == "Sort: Role", "sort labels")
	# Composition with the existing filter, pure level.
	var filtered: Array = members.filter(func(m): return SocialUI.roster_matches(m, "member", false))
	_check(_handles(SocialUI.roster_sorted(filtered, "name")) == ["Ash", "briar"], "search then name sort composes")
	var online_only: Array = members.filter(func(m): return SocialUI.roster_matches(m, "", true))
	_check(_handles(SocialUI.roster_sorted(online_only, "role")) == ["Moss", "Ash"], "online-only then role sort composes")
	# UI: default online order, button cycles, filter still narrows.
	var ui: Variant = SocialUI.new()
	root.add_child(ui)
	await process_frame
	var sent: Array = []
	ui.requested.connect(func(packet: Dictionary): sent.append(packet))
	ui.apply_state({"friends": [], "blocks": [], "invites": [], "guild": {"name": "Root Guild", "role": "member", "renown": 9, "members": members}})
	ui.show_section("guild", false)
	_check(ui.roster_sort == "online" and ui.roster_sort_button.text == "Sort: Online", "default sort is online-first")
	var rows := _member_labels(ui)
	_check(rows.size() == 5 and rows[0].contains("Moss") and rows[1].contains("Ash"), "UI renders online members first by default")
	_check(not rows.any(func(t): return t.contains("fern") and t.contains("offline")), "unknown presence never rendered offline")
	ui.roster_sort_button.pressed.emit()
	rows = _member_labels(ui)
	_check(ui.roster_sort == "name" and ui.roster_sort_button.text == "Sort: Name", "button cycles to name")
	_check(rows[0].contains("Ash") and rows[4].contains("Moss"), "UI renders name order")
	ui.roster_sort_button.pressed.emit()
	rows = _member_labels(ui)
	_check(ui.roster_sort == "role" and rows[0].contains("Moss / owner") and rows[1].contains("Clover / officer"), "UI renders role order")
	# Search composes with the active sort in the UI.
	ui.roster_search.text = "officer"
	ui.roster_search.text_changed.emit("officer")
	rows = _member_labels(ui)
	_check(rows.size() == 2 and rows[0].contains("Clover") and rows[1].contains("fern"), "UI search narrows within role sort")
	_check("Showing 2 of 5 members" in _labels(ui.body, []), "showing count still reported")
	_check(sent.is_empty(), "sorting/filtering sends no packets")
	# Clear resets search, online-only, and sort together.
	for child in ui.roster_filter_row.get_children():
		if child is Button and child.text == "Clear":
			child.pressed.emit()
	_check(ui.roster_sort == "online" and ui.roster_query == "" and not ui.roster_online, "clear resets sort and filter")
	_check(_member_labels(ui).size() == 5, "clear restores full roster")
	# Empty roster renders without error in every sort mode.
	ui.apply_state({"friends": [], "blocks": [], "invites": [], "guild": {"name": "Root Guild", "role": "member", "renown": 0, "members": []}})
	for mode in ["online", "name", "role"]:
		ui.roster_sort = mode
		ui.apply_state(ui.state)
		_check(_member_labels(ui).is_empty(), "empty roster renders empty in " + mode + " sort")
	_check(sent.is_empty(), "empty-roster sorting sends no packets")
	print("GUILD_ROSTER_SORT_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
