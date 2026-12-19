extends SceneTree
## Guild roster search/filter (client-only, session-only): handle/role
## substring search + online-only over already-received member rows.
## Filtering sends nothing, stores nothing, and never invents presence:
## rows with no online data (show_presence opt-out / older server) are
## excluded by online-only rather than shown as offline.
const SocialUI = preload("res://scripts/world_social_ui.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ROSTER_FILTER_FAIL: " + message)
func _labels(node: Node, out: Array) -> Array:
	for child in node.get_children():
		if child is Label:
			out.append(child.text)
		_labels(child, out)
	return out
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	# Pure matcher.
	_check(SocialUI.roster_matches({"handle": "Fern", "role": "officer", "online": true}, "fer", false), "handle substring, case-insensitive")
	_check(SocialUI.roster_matches({"handle": "Fern", "role": "officer"}, "OFFICER", false), "role substring")
	_check(not SocialUI.roster_matches({"handle": "Fern", "role": "member"}, "moss", false), "non-match excluded")
	_check(SocialUI.roster_matches({"handle": "Fern", "role": "member"}, "  ", false), "blank query matches all")
	_check(SocialUI.roster_matches({"handle": "Fern", "online": true}, "", true), "online row passes online-only")
	_check(not SocialUI.roster_matches({"handle": "Fern", "online": false}, "", true), "offline row excluded by online-only")
	_check(not SocialUI.roster_matches({"handle": "Fern"}, "", true), "no-presence row excluded, never shown offline")
	var ui: Variant = SocialUI.new()
	root.add_child(ui)
	await process_frame
	var sent: Array = []
	ui.requested.connect(func(packet: Dictionary): sent.append(packet))
	ui.apply_state({"friends": [], "blocks": [], "invites": [], "guild": {"name": "Root Guild", "role": "owner", "renown": 9, "members": [
		{"handle": "Moss", "role": "owner", "online": true},
		{"handle": "Fern", "role": "officer", "online": true},
		{"handle": "Briar", "role": "member", "online": false},
		{"handle": "Hidden", "role": "member"},
	]}})
	_check(not ui.roster_filter_row.visible, "filter row hidden outside guild section")
	ui.show_section("guild", false)
	_check(ui.roster_filter_row.visible, "filter row shown in guild section")
	var texts := _labels(ui.body, [])
	_check(texts.any(func(t): return t.contains("Moss / owner")) and texts.any(func(t): return t.contains("Hidden / member")), "all members listed unfiltered")
	# Search narrows rows and reports the count; sends nothing.
	ui.roster_search.text = "fer"
	ui.roster_search.text_changed.emit("fer")
	texts = _labels(ui.body, [])
	_check(texts.any(func(t): return t.contains("Fern / officer")), "search keeps match")
	_check(not texts.any(func(t): return t.contains("Briar")), "search hides non-match")
	_check("Showing 1 of 4 members" in texts, "showing count label")
	_check(sent.is_empty(), "filtering sends no packets")
	# No-match friendly empty state.
	ui.roster_search.text = "zzz"
	ui.roster_search.text_changed.emit("zzz")
	texts = _labels(ui.body, [])
	_check(texts.any(func(t): return t.contains("No guild members match")), "empty-state label")
	# Online-only: offline + no-presence rows excluded.
	ui.roster_search.text = ""
	ui.roster_search.text_changed.emit("")
	ui.roster_online_only.set_pressed(true)
	texts = _labels(ui.body, [])
	_check(texts.any(func(t): return t.contains("Moss")) and texts.any(func(t): return t.contains("Fern")), "online members shown")
	_check(not texts.any(func(t): return t.contains("Briar") or t.contains("Hidden")), "offline/no-presence hidden online-only")
	_check("Showing 2 of 4 members" in texts, "online-only count label")
	_check(sent.is_empty(), "online toggle sends no packets")
	print("GUILD_ROSTER_FILTER_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
