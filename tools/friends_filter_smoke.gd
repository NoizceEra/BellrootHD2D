extends SceneTree
## Friends search/filter (client-only, session-only, friends_filter_v1):
## handle/region/status substring search + online-only over the
## already-received friend/request rows. Filtering sends nothing,
## stores nothing, and never invents presence: rows with no online
## data are excluded by online-only rather than shown as offline.
## Ignored/blocked safety lists stay unfiltered.
const SocialUI = preload("res://scripts/world_social_ui.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("FRIENDS_FILTER_FAIL: " + message)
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
	_check(SocialUI.friend_matches({"handle": "Fern", "status": "friend", "region": "Willowmere", "online": true}, "fer", false), "handle substring, case-insensitive")
	_check(SocialUI.friend_matches({"handle": "Fern", "status": "friend", "region": "Willowmere"}, "WILLOW", false), "region substring")
	_check(SocialUI.friend_matches({"handle": "Briar", "status": "incoming"}, "request", false), "incoming matches rendered request words")
	_check(SocialUI.friend_matches({"handle": "Briar", "status": "outgoing"}, "sent", false), "outgoing matches rendered request words")
	_check(not SocialUI.friend_matches({"handle": "Fern", "status": "friend"}, "moss", false), "non-match excluded")
	_check(SocialUI.friend_matches({"handle": "Fern", "status": "friend"}, "  ", false), "blank query matches all")
	_check(SocialUI.friend_matches({"handle": "Fern", "status": "friend", "online": true}, "", true), "online row passes online-only")
	_check(not SocialUI.friend_matches({"handle": "Fern", "status": "friend", "online": false}, "", true), "offline row excluded by online-only")
	_check(not SocialUI.friend_matches({"handle": "Fern", "status": "friend"}, "", true), "no-presence row excluded, never shown offline")
	var ui: Variant = SocialUI.new()
	root.add_child(ui)
	await process_frame
	var sent: Array = []
	ui.requested.connect(func(packet: Dictionary): sent.append(packet))
	ui.ignore_enabled = true
	ui.apply_state({"friends": [
		{"handle": "Moss", "status": "friend", "region": "Chimecross", "online": true},
		{"handle": "Fern", "status": "friend", "region": "Willowmere", "online": true},
		{"handle": "Briar", "status": "friend", "region": "Fogwood", "online": false},
		{"handle": "Hidden", "status": "friend"},
		{"handle": "Wren", "status": "incoming"},
	], "blocks": ["Thorn"], "mutes": ["Nettle"], "invites": [], "guild": null})
	_check(ui.friend_filter_row.visible, "filter row shown in friends section with rows")
	var texts := _labels(ui.body, [])
	_check(texts.any(func(t): return t.contains("Moss")) and texts.any(func(t): return t.contains("Wren / wants to be friends")), "all people listed unfiltered")
	# Search narrows rows and reports the count; sends nothing.
	ui.friend_search.text = "fer"
	ui.friend_search.text_changed.emit("fer")
	texts = _labels(ui.body, [])
	_check(texts.any(func(t): return t.contains("Fern")), "search keeps match")
	_check(not texts.any(func(t): return t.contains("Briar")), "search hides non-match")
	_check("Showing 1 of 5 people" in texts, "showing count label")
	_check(texts.any(func(t): return t.contains("Unblock Thorn")), "blocked list stays visible under search")
	_check(texts.any(func(t): return t.contains("Unignore Nettle")), "ignored list stays visible under search")
	_check(sent.is_empty(), "filtering sends no packets")
	# Request search finds the incoming request only.
	ui.friend_search.text = "request"
	ui.friend_search.text_changed.emit("request")
	texts = _labels(ui.body, [])
	_check(texts.any(func(t): return t.contains("Wren")) and "Showing 1 of 5 people" in texts, "request search finds incoming request")
	# No-match friendly empty state.
	ui.friend_search.text = "zzz"
	ui.friend_search.text_changed.emit("zzz")
	texts = _labels(ui.body, [])
	_check(texts.any(func(t): return t.contains("No friends match")), "empty-state label")
	# Online-only: offline + no-presence + request rows excluded.
	ui.friend_search.text = ""
	ui.friend_search.text_changed.emit("")
	ui.friend_online_only.set_pressed(true)
	texts = _labels(ui.body, [])
	_check(texts.any(func(t): return t.contains("Moss")) and texts.any(func(t): return t.contains("Fern")), "online friends shown")
	_check(not texts.any(func(t): return t.contains("Briar") or t.contains("Hidden") or t.contains("Wren")), "offline/no-presence/request hidden online-only")
	_check("Showing 2 of 5 people" in texts, "online-only count label")
	_check(sent.is_empty(), "online toggle sends no packets")
	# Filter row hides outside the friends section.
	ui.show_section("guild", false)
	_check(not ui.friend_filter_row.visible, "filter row hidden outside friends section")
	print("FRIENDS_FILTER_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
