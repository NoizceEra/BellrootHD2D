extends SceneTree
## LFG board search (client-only, session-only, lfg_filter_v1):
## name/calling/region/note substring search over the already-received
## seeker rows in the Group tab. Filtering sends nothing, stores
## nothing, and never invents presence: seekers the server withheld
## (presence opt-out) are absent from the packet and a search cannot
## surface or label them; your own listing always stays visible.
const SocialUI = preload("res://scripts/world_social_ui.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("LFG_FILTER_FAIL: " + message)
func _labels(node: Node, out: Array) -> Array:
	for child in node.get_children():
		if child is Label or child is Button:
			out.append(child.text)
		_labels(child, out)
	return out
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	# Pure matcher.
	var bob := {"id": "b", "name": "Bob", "class_id": "root_warden", "region": "cloudgrove", "level": 9, "note": "Harmony Bell run", "minutes_left": 12, "self": false}
	_check(SocialUI.seeker_matches(bob, "bob"), "name substring, case-insensitive")
	_check(SocialUI.seeker_matches(bob, "root warden"), "spaced calling matches rendered words")
	_check(SocialUI.seeker_matches(bob, "root_warden"), "raw calling id matches")
	_check(SocialUI.seeker_matches(bob, "CLOUD"), "region substring")
	_check(SocialUI.seeker_matches(bob, "harmony bell"), "note substring")
	_check(not SocialUI.seeker_matches(bob, "fen"), "non-match excluded")
	_check(SocialUI.seeker_matches(bob, "  "), "blank query matches all")
	# A row carries no presence fields; matching never needs or adds any.
	_check(not bob.has("online") and SocialUI.seeker_matches(bob, "bob"), "no-presence row matches by name, never labelled offline")
	var ui: Variant = SocialUI.new()
	root.add_child(ui)
	await process_frame
	var sent: Array = []
	ui.requested.connect(func(packet: Dictionary): sent.append(packet))
	ui.lfg_enabled = true
	ui.show_section("group", false)
	ui.apply_lfg({"total": 3, "truncated": false, "self_listed": true, "players": [
		{"id": "me", "name": "Alice", "class_id": "bellstaff", "region": "chimecross", "level": 7, "note": "fen vault", "minutes_left": 29, "self": true},
		bob,
		{"id": "c", "name": "Clover", "class_id": "moss_scout", "region": "willowmere", "level": null, "note": "", "minutes_left": 20, "self": false}]})
	_check(ui.lfg_filter_row.visible, "filter row shown in group section with seekers")
	var texts := _labels(ui.body, [])
	_check(texts.any(func(t): return t.contains("Alice")) and texts.any(func(t): return t.contains("Clover")), "all seekers listed unfiltered")
	# Search narrows rows and reports the count; sends nothing. Own
	# listing stays visible even though it does not match.
	ui.lfg_search.text = "harmony"
	ui.lfg_search.text_changed.emit("harmony")
	texts = _labels(ui.body, [])
	_check(texts.any(func(t): return t.contains("Bob")), "search keeps match")
	_check(not texts.any(func(t): return t.contains("Clover")), "search hides non-match")
	_check(texts.any(func(t): return t.contains("Alice") and t.contains("(you)")), "own listing stays visible under search")
	_check("Showing 2 of 3 seekers" in texts, "showing count label includes self")
	_check(sent.is_empty(), "filtering sends no packets")
	# Opted-out player was never in the packet: searching their name
	# finds nobody and labels nobody offline/online.
	ui.lfg_search.text = "hidden"
	ui.lfg_search.text_changed.emit("hidden")
	texts = _labels(ui.body, [])
	_check(not texts.any(func(t): return t.contains("Hidden")), "withheld seeker never surfaced by search")
	_check(not texts.any(func(t): return t.to_lower().contains("offline")), "no offline label invented")
	# No-match friendly empty state (self unlisted so nothing is kept).
	ui.apply_lfg({"total": 2, "truncated": false, "self_listed": false, "players": [
		bob,
		{"id": "c", "name": "Clover", "class_id": "moss_scout", "region": "willowmere", "level": null, "note": "", "minutes_left": 20, "self": false}]})
	ui.lfg_search.text = "zzz"
	ui.lfg_search.text_changed.emit("zzz")
	texts = _labels(ui.body, [])
	_check(texts.any(func(t): return t.contains("No seekers match")), "empty-state label")
	_check("Showing 0 of 2 seekers" in texts, "empty showing count label")
	# Clear restores everyone, still sending nothing.
	var clear_button: Button = null
	for child in ui.lfg_filter_row.get_children():
		if child is Button and child.text == "Clear":
			clear_button = child
	_check(clear_button != null, "clear button present")
	clear_button.pressed.emit()
	texts = _labels(ui.body, [])
	_check(texts.any(func(t): return t.contains("Bob")) and texts.any(func(t): return t.contains("Clover")), "clear restores all seekers")
	_check(ui.lfg_search.text.is_empty() and ui.lfg_query.is_empty(), "clear resets query")
	_check(sent.is_empty(), "clear sends no packets")
	# Filter row hides outside the group section and on an empty board.
	ui.show_section("friends", false)
	_check(not ui.lfg_filter_row.visible, "filter row hidden outside group section")
	ui.show_section("group", false)
	ui.apply_lfg({"total": 0, "truncated": false, "self_listed": false, "players": []})
	_check(not ui.lfg_filter_row.visible, "filter row hidden on empty board")
	print("LFG_FILTER_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
