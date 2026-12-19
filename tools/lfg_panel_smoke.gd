extends SceneTree
## LFG panel (Group tab over lfg_v1): tab + guest access, board load
## request, seeker rendering (self marked, no Invite/Whisper for self),
## invite/whisper/list/clear packets, ack + friendly-error panel notices
## (no raw codes), note-entry length switching, /lfg panel command.
## Board logic itself: multiplayer/server/test/world_lfg.test.js;
## chat rendering: tools/lfg_smoke.gd.
const World = preload("res://scripts/world_presence.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("LFG_PANEL_FAIL: " + message)
func _labels(ui: Variant) -> Array:
	var texts := []
	for child in ui.body.get_children():
		if child is Label:
			texts.append(child.text)
	return texts
func _buttons(ui: Variant, label: String) -> Array:
	var found := []
	for child in ui.body.get_children():
		if child is Button and child.text == label:
			found.append(child)
		if child is HBoxContainer:
			for b in child.get_children():
				if b is Button and b.text == label:
					found.append(b)
	return found
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var world := World.new()
	root.add_child(world)
	world._attach_chat()
	world._attach_social()
	await process_frame
	var ui: Variant = world.social_ui
	var sent: Array = []
	ui.requested.connect(func(packet: Dictionary): sent.append(packet.duplicate()))
	_check(ui.section_buttons.has("group"), "group tab exists")
	# Without lfg_v1 the tab explains itself and sends nothing.
	ui.show_section("group")
	_check(_labels(ui).any(func(l): return l.contains("newer shared-world server")), "gated notice without lfg_v1")
	_check(sent.is_empty(), "no board request while gated")
	# Guests (no verified social storage) can still open the board.
	world.connected = true
	world.joined = true
	world.lfg_enabled = true
	ui.lfg_enabled = true
	world.social_enabled = false
	_check(world.open_social_section("group"), "guest opens group tab without social storage")
	_check(sent.any(func(p): return p.get("type") == "lfg" and p.get("action") == "list"), "opening requests board list")
	_check(_labels(ui).any(func(l): return l.contains("Loading the group board")), "loading state before first list")
	_check(ui.entry.max_length == 80, "note entry allows 80 chars")
	# Board packet renders seekers; self gets no action buttons.
	world.peer_id = "me"
	world._receive({"type": "lfg", "total": 80, "truncated": true, "self_listed": true, "players": [
		{"id": "me", "name": "Alice", "class_id": "bellstaff", "region": "chimecross", "level": 7, "note": "Harmony Bell run", "minutes_left": 29, "self": true},
		{"id": "b", "name": "Bob", "class_id": "rootwarden", "region": "cloudgrove", "level": null, "note": "", "minutes_left": 12, "self": false}]})
	_check(_labels(ui).any(func(l): return l == "Seekers (80):"), "seeker header keeps true total")
	_check(_labels(ui).any(func(l): return l.ends_with("● Alice — Bellstaff Lv7 · Chimecross — Harmony Bell run (29 min left) (you)")), "self seeker line")
	_check(_labels(ui).any(func(l): return l.ends_with("● Bob — Rootwarden · Cloudgrove — looking for a party (12 min left)")), "other seeker line, generic note")
	_check(_labels(ui).any(func(l): return l.contains("and more — filter")), "truncation hint")
	_check(_buttons(ui, "Invite").size() == 1 and _buttons(ui, "Whisper").size() == 1, "invite/whisper only for others")
	sent.clear()
	_buttons(ui, "Invite")[0].pressed.emit()
	_check(sent == [{"type": "party_invite", "target_id": "b"}], "invite packet targets seeker id")
	sent.clear()
	_buttons(ui, "Whisper")[0].pressed.emit()
	_check(sent == [{"type": "_whisper_arm", "handle": "Bob"}], "whisper arms chat prefill")
	# Listed self: update + clear; note text rides the set packet.
	_check(_buttons(ui, "Update listing").size() == 1 and _buttons(ui, "Clear listing").size() == 1, "listed controls")
	ui.entry.text = "fen vault, first time"
	sent.clear()
	_buttons(ui, "Update listing")[0].pressed.emit()
	_check(sent == [{"type": "lfg", "action": "set", "note": "fen vault, first time"}], "update listing packet with note")
	sent.clear()
	_buttons(ui, "Clear listing")[0].pressed.emit()
	_check(sent == [{"type": "lfg", "action": "clear"}], "clear listing packet")
	# Ack flips panel state + notice; hidden presence warns.
	world._receive({"type": "lfg_ack", "listed": false, "was_listed": true})
	_check(ui.status.text.contains("listing is cleared"), "cleared ack notice in panel")
	_check(_buttons(ui, "List me").size() == 1 and _buttons(ui, "Clear listing").is_empty(), "unlisted controls after ack")
	world._receive({"type": "lfg_ack", "listed": true, "note": "", "minutes_left": 30, "hidden": true})
	_check(ui.status.text.contains("presence is hidden"), "hidden-presence warning in panel")
	# Empty board teaches listing.
	world._receive({"type": "lfg", "total": 0, "truncated": false, "self_listed": false, "players": []})
	_check(_labels(ui).any(func(l): return l.contains("Nobody is looking for a group")), "empty board state")
	# Server refusals reach the panel friendly, never as raw codes.
	ui.show_section("group", false) # whisper hid the panel; reopen
	world._receive({"type": "error", "code": "lfg_in_party"})
	_check(ui.status.text.contains("already in a party") and not ui.status.text.contains("lfg_in_party"), "friendly panel error, no raw code")
	# Leaving the tab restores the handle entry.
	ui.entry.text = "x".repeat(40)
	ui.show_section("friends", false)
	_check(ui.entry.max_length == 24 and ui.entry.text.is_empty(), "handle entry restored off group tab")
	# /lfg panel opens the tab from chat.
	ui.panel.hide()
	world._submit_chat("nearby", "/lfg panel")
	_check(ui.panel.visible and ui.section == "group", "/lfg panel opens group tab")
	print("LFG_PANEL_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
