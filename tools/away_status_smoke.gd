extends SceneTree
## Away status (away_status_v1 client half): /away + /back gating and
## help, ack/notice rendering, away in who/inspect rows, away_event
## nameplate store, and server refusals surface friendly with no raw
## codes. Server half: multiplayer/server/test/world_away.test.js
## (sanitized note, dedupe/cooldown, mute/block/hidden silence).
const World = preload("res://scripts/world_presence.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("AWAY_FAIL: " + message)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var world := World.new()
	root.add_child(world)
	world._attach_chat()
	await process_frame
	world.peer_id = "me"
	_check(world.chat_ui.lines.any(func(l): return l.contains("/away")), "command help lists away")
	# Without away_status_v1 the commands explain themselves, send nothing.
	world._submit_chat("nearby", "/away making tea")
	world._submit_chat("nearby", "/back")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Away status needs a newer")), "gated notice without away_status_v1")
	world.away_enabled = true
	var before: int = world.chat_ui.lines.size()
	world._submit_chat("nearby", "/away making tea")
	world._submit_chat("nearby", "/away")
	world._submit_chat("nearby", "/back")
	_check(world.chat_ui.lines.size() == before, "valid /away + /back forms send without notice")
	world._submit_chat("nearby", "/away " + "x".repeat(81))
	_check(world.chat_ui.lines.any(func(l): return l.contains("under 80 characters")), "overlong note refused client-side")
	# Ack + whisper notice rendering.
	world._receive({"type": "away", "away": true, "away_message": "making tea", "hidden": false})
	_check(world.chat_ui.lines.any(func(l): return l.contains("You are away: making tea")), "away ack line")
	world._receive({"type": "away", "away": true, "away_message": "making tea", "hidden": true})
	_check(world.chat_ui.lines.any(func(l): return l.contains("presence is hidden")), "hidden-presence caveat on ack")
	world._receive({"type": "away", "away": false, "away_message": "", "hidden": false})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Welcome back")), "back ack line")
	world._receive({"type": "away_notice", "name": "Alice", "message": "making tea"})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Alice is away: making tea")), "whisper away notice")
	# Away rides who + inspect rows.
	world._receive({"type": "who", "total": 1, "truncated": false, "players": [
		{"id": "a", "name": "Alice", "title": "", "away": true, "away_message": "making tea", "class_id": "bellstaff", "region": "chimecross", "in_party": false, "self": false}]})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Alice") and l.contains("(away: making tea)")), "who row shows away note")
	world._receive({"type": "inspect", "name": "Alice", "title": "", "away": true, "away_message": "making tea", "class_id": "bell_staff", "level": 12, "region": "chimecross", "companion": "", "in_party": false, "same_party": false, "looking_for_group": false, "self": false})
	_check(world.chat_ui.lines.any(func(l): return l.contains("away: making tea")), "inspect card shows away note")
	# away_event updates the nameplate store; clearing removes it.
	world._receive({"type": "away_event", "id": "a", "name": "Alice", "away": true})
	_check(world.peer_away.has("a"), "away_event stored for nameplate")
	world._receive({"type": "away_event", "id": "a", "name": "Alice", "away": false})
	_check(not world.peer_away.has("a"), "cleared away removed from store")
	# Server refusals are friendly, never raw codes.
	for code in ["invalid_away", "away_cooldown"]:
		world._receive({"type": "error", "code": code})
		_check(not world.chat_ui.lines.any(func(l): return l.contains(code)), "no raw %s shown" % code)
	_check(world.chat_ui.lines.any(func(l): return l.contains("Use /away note")), "invalid_away notice")
	print("AWAY_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
