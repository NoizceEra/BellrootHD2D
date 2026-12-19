extends SceneTree
## Friend notes (friend_notes_v1 client half): private note under the
## friend row, hint text, /note command gating + packets (set/read/
## clear/over-long), capability-off panel, friendly errors (no raw
## codes). Server half: multiplayer/server/test/world_friend_notes.test.js.
const World = preload("res://scripts/world_presence.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("FRIEND_NOTES_FAIL: " + message)
func _initialize() -> void:
	call_deferred("_run")
func _texts(ui: Variant) -> Array:
	var out := []
	for child in ui.body.get_children():
		if child is Label:
			out.append(child.text)
		if child is HBoxContainer:
			for b in child.get_children():
				if b is Label:
					out.append(b.text)
	return out
func _run() -> void:
	var world := World.new()
	root.add_child(world)
	world._attach_chat()
	world.ignore_enabled = true
	world.friend_notes_enabled = true
	world._attach_social()
	await process_frame
	var ui: Variant = world.social_ui
	_check(ui.friend_notes_enabled, "notes flag reaches panel")
	ui.show_panel()
	var sent: Array = []
	ui.requested.connect(func(packet: Dictionary): sent.append(packet))
	world._receive({"type": "social_state", "show_presence": true, "mutes": [], "blocks": [], "invites": [],
		"friends": [
			{"handle": "Fern", "status": "friend", "online": true, "region": "cloudgrove", "note": "healer, runs Fen Fridays"},
			{"handle": "Lily", "status": "friend", "online": false, "region": null, "note": ""},
			{"handle": "Ash", "status": "incoming", "online": false, "note": "should not render"}]})
	var texts := _texts(ui)
	_check(texts.any(func(t): return t.contains("Note (only you see it): healer, runs Fen Fridays")), "note under friend row")
	_check(not texts.any(func(t): return t.contains("should not render")), "pending rows show no note")
	_check(texts.any(func(t): return t.contains("/note Name your note")), "hint teaches the command")
	_check(str(world.friend_notes.get("Fern", "")) == "healer, runs Fen Fridays", "note cached for readback")
	_check(not world.friend_notes.has("Lily"), "empty notes not cached")
	# Older server without friend_notes_v1: no note rows or hint.
	ui.friend_notes_enabled = false
	ui.apply_state(ui.state)
	texts = _texts(ui)
	_check(not texts.any(func(t): return t.contains("healer, runs Fen")), "note row gated off")
	_check(not texts.any(func(t): return t.contains("/note Name")), "hint gated off")
	ui.friend_notes_enabled = true
	ui.apply_state(ui.state)
	# /note command: gated notice first, then packets via chat submit.
	world.friend_notes_enabled = false
	world._submit_chat("nearby", "/note Fern tank alt")
	_check(world.chat_ui.lines.any(func(l): return l.contains("newer shared-world server")), "note command gated notice")
	world.friend_notes_enabled = true
	world._submit_chat("nearby", "/note Fern tank alt, free Sundays")
	# Readback and usage are local notices; set/clear go to the server.
	# (Offline socket: _send drops, so assert the local halves + no crash;
	# packet shape is covered by the node controller test.)
	world._submit_chat("nearby", "/note Fern")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Note for Fern: healer, runs Fen Fridays")), "readback from cache")
	world._submit_chat("nearby", "/note Lily")
	_check(world.chat_ui.lines.any(func(l): return l.contains("No note for Lily yet")), "empty readback teaches set")
	world._submit_chat("nearby", "/note")
	_check(world.chat_ui.lines.any(func(l): return l.contains("/note Name your private note")), "bare /note usage")
	world._submit_chat("nearby", "/note Fern " + "x".repeat(121))
	_check(world.chat_ui.lines.any(func(l): return l.contains("120 characters")), "over-long refused locally")
	world._submit_chat("nearby", "/note Fern clear")
	_check(true, "clear submit does not crash")
	# Friendly social errors, never raw codes.
	ui.panel.hide()
	for code in ["social_note_invalid", "social_note_unavailable", "social_note_limit"]:
		world._receive({"type": "error", "code": code})
		_check(not world.chat_ui.lines.any(func(l): return l.contains(code)), "no raw code in chat: " + code)
		_check(not ui.status.text.contains(code), "no raw code in panel: " + code)
	_check(world.chat_ui.lines.any(func(l): return l.contains("Notes are for accepted friends")), "friendly not-friends notice")
	print("FRIEND_NOTES_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
