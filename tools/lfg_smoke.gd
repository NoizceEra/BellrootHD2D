extends SceneTree
## Looking-for-group board (client half): command gating + usage notices,
## seeker rendering (calling/level/region/note/minutes/self, generic note,
## empty + truncated states), ack notices incl. presence-hidden warning,
## /invite + /w name resolution from the listed seekers, friendly lfg
## errors (no raw codes). Server half:
## multiplayer/server/test/world_lfg.test.js (board, expiry, shared chat
## cooldown/dedupe, presence opt-out + mute/block silence, caps, bounds).
const World = preload("res://scripts/world_presence.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("LFG_FAIL: " + message)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var world := World.new()
	root.add_child(world)
	world._attach_chat()
	await process_frame
	world.peer_id = "me"
	_check(world.chat_ui.lines.any(func(l): return l.contains("/lfg")), "command help lists /lfg")
	# Without lfg_v1 every form explains itself instead of sending.
	for cmd in ["/lfg", "/lfg list", "/lfg bell run", "/lfg off", "/lfglist"]:
		world._submit_chat("nearby", cmd)
	_check(world.chat_ui.lines.filter(func(l): return l.contains("newer shared-world server")).size() == 5, "lfg gated notice without feature")
	world.lfg_enabled = true
	# Over-long note/filter are friendly usage notices, nothing sent.
	world._submit_chat("nearby", "/lfg " + "x".repeat(81))
	_check(world.chat_ui.lines.any(func(l): return l.contains("under 80 characters")), "long note usage notice")
	world._submit_chat("nearby", "/lfg list " + "x".repeat(21))
	_check(world.chat_ui.lines.any(func(l): return l.contains("filter seekers")), "long filter usage notice")
	# Render: header, self/generic-note/level lines, hints.
	world._receive({"type": "lfg", "total": 3, "truncated": false, "self_listed": true, "players": [
		{"id": "me", "name": "Alice", "class_id": "bellstaff", "region": "chimecross", "level": 7, "note": "Harmony Bell run", "minutes_left": 29, "self": true},
		{"id": "b", "name": "Bob", "class_id": "rootwarden", "region": "cloudgrove", "level": null, "note": "", "minutes_left": 12, "self": false},
		{"id": "c", "name": "Cara Fern", "class_id": "", "region": "willowmere_fen", "level": 3, "note": "fen vault, first time", "minutes_left": 4, "self": false}]})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Looking for a group (3):")), "lfg header with total")
	_check(world.chat_ui.lines.any(func(l): return l.ends_with("● Alice — Bellstaff Lv7 · Chimecross — Harmony Bell run (29 min left) (you)")), "self line with level/note/minutes")
	_check(world.chat_ui.lines.any(func(l): return l.ends_with("● Bob — Rootwarden · Cloudgrove — looking for a party (12 min left)")), "generic note, no level when unknown")
	_check(world.chat_ui.lines.any(func(l): return l.ends_with("● Cara Fern Lv3 · Willowmere Fen — fen vault, first time (4 min left)")), "region prettified, empty calling omitted")
	_check(world.chat_ui.lines.any(func(l): return l.contains("/invite Name when you are nearby")), "invite/whisper hint")
	_check(not world.chat_ui.lines.any(func(l): return l.contains("List yourself with")), "no list-yourself hint when already listed")
	# Listed seekers resolve for /invite and /w (spaces included), self excluded.
	_check(world.lfg_names == {"b": "Bob", "c": "Cara Fern"}, "lfg names armed, self excluded")
	_check(world._peer_id_for_name("Cara Fern") == "c", "invite resolves lfg-listed name with spaces")
	_check(world._peer_id_for_name("bob") == "b", "invite resolves lfg-listed name case-insensitively")
	_check(world._resolve_whisper("Cara Fern vault in five?") == ["c", "vault in five?"], "whisper resolves lfg-listed name")
	# Empty board teaches listing; truncated board teaches the filter.
	world._receive({"type": "lfg", "total": 0, "truncated": false, "self_listed": false, "players": []})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Nobody is looking for a group")), "empty board notice")
	_check(world.lfg_names.is_empty(), "lfg names replaced by latest list")
	world._receive({"type": "lfg", "total": 80, "truncated": true, "self_listed": false, "players": [
		{"id": "b", "name": "Bob", "class_id": "rootwarden", "region": "cloudgrove", "level": null, "note": "", "minutes_left": 12, "self": false}]})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Looking for a group (80):")), "truncated header keeps true total")
	_check(world.chat_ui.lines.any(func(l): return l.contains("filter with /lfg list")), "truncation note")
	_check(world.chat_ui.lines.any(func(l): return l.contains("List yourself with /lfg")), "list-yourself hint when unlisted")
	# Acks: listed (with note + expiry), presence-hidden warning, cleared, not-listed.
	world._receive({"type": "lfg_ack", "listed": true, "note": "bell run", "minutes_left": 30, "hidden": false})
	_check(world.chat_ui.lines.any(func(l): return l.contains("listed as looking for a group — bell run for 30 minutes")), "listed ack with note + minutes")
	world._receive({"type": "lfg_ack", "listed": true, "note": "", "minutes_left": 30, "hidden": true})
	_check(world.chat_ui.lines.any(func(l): return l.contains("presence is set to hidden")), "hidden-presence warning on ack")
	world._receive({"type": "lfg_ack", "listed": false, "was_listed": true})
	_check(world.chat_ui.lines.any(func(l): return l.contains("listing is cleared")), "cleared ack")
	world._receive({"type": "lfg_ack", "listed": false, "was_listed": false})
	_check(world.chat_ui.lines.any(func(l): return l.contains("were not listed")), "not-listed ack")
	# Server refusals are friendly, never raw codes.
	for code in ["lfg_cooldown", "invalid_lfg", "lfg_in_party", "lfg_busy"]:
		world._receive({"type": "error", "code": code})
		_check(not world.chat_ui.lines.any(func(l): return l.contains(code)), "no raw code shown: " + code)
	_check(world.chat_ui.lines.any(func(l): return l.contains("already in a party")), "in-party notice friendly")
	print("LFG_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
