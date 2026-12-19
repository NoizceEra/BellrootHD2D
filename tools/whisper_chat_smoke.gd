extends SceneTree
## Whisper channel (client half): /w resolves nearby and online party-roster
## names (including names with spaces, longest match wins), unknown/empty
## whispers get a friendly notice, incoming whispers render and arm /r,
## own echoes label the recipient, and whisper_unavailable surfaces as a
## friendly notice. Server half: multiplayer/server/test/world_whisper.test.js
## (target-only delivery, mute/block silence, offline refusal, cooldown).
const World = preload("res://scripts/world_presence.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("WHISPER_FAIL: " + message)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var world := World.new()
	root.add_child(world)
	world._attach_chat()
	await process_frame
	world.peer_id = "me"
	_check(world.chat_ui.lines.any(func(l): return l.contains("/w Name message")), "command help lists whisper")
	# Resolution: spaced names, longest prefix, case-insensitive, party roster.
	world.peer_names = {"a": "Alice", "ab": "Alice Bough", "me": "Me"}
	world._receive({"type": "party_state", "id": "p1", "leader": "me", "members": [{"id": "me", "name": "Me", "online": true}, {"id": "c", "name": "Cara", "online": true}, {"id": "d", "name": "Dana", "online": false}]})
	_check(world._resolve_whisper("Alice Bough meet at the roots") == ["ab", "meet at the roots"], "longest spaced name wins")
	_check(world._resolve_whisper("alice hello there") == ["a", "hello there"], "case-insensitive nearby name")
	_check(world._resolve_whisper("Cara party whisper") == ["c", "party whisper"], "online party member resolves at distance")
	_check(world._resolve_whisper("Dana are you there").is_empty(), "away party member does not resolve")
	_check(world._resolve_whisper("Nobody hello").is_empty(), "unknown name does not resolve")
	_check(world._resolve_whisper("Alice").is_empty(), "name without message does not resolve")
	_check(world._resolve_whisper("Me talking to myself").is_empty(), "self whisper does not resolve")
	# Ambiguous duplicate names refuse rather than guess.
	world.peer_names["a2"] = "Alice"
	_check(world._resolve_whisper("Alice hello").is_empty(), "ambiguous name does not resolve")
	world.peer_names.erase("a2")
	# Unknown target: friendly notice, nothing sent (send is offline no-op).
	world._submit_chat("nearby", "/w Nobody hello")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Whisper not sent")), "unknown whisper notice")
	# /r before any whisper: friendly notice.
	world._submit_chat("nearby", "/r hello back")
	_check(world.chat_ui.lines.any(func(l): return l.contains("No whisper to reply to")), "empty reply notice")
	# Incoming whisper renders, records sender for /r and name resolution.
	world._receive({"type": "chat", "channel": "whisper", "id": "a", "name": "Alice", "target_id": "me", "target_name": "Me", "text": "quiet hello"})
	_check(world.chat_ui.lines.any(func(l): return l == "[whisper] Alice: quiet hello"), "incoming whisper rendered")
	_check(world.last_whisper_from_id == "a" and world.last_whisper_from_name == "Alice", "reply target armed")
	var lines_before: int = world.chat_ui.lines.size()
	world._submit_chat("nearby", "/r quiet reply")
	_check(world.chat_ui.lines.size() == lines_before, "reply sends without notice")
	# Own echo labels the recipient and does not re-arm /r to self.
	world._receive({"type": "chat", "channel": "whisper", "id": "me", "name": "Me", "target_id": "a", "target_name": "Alice", "text": "quiet reply"})
	_check(world.chat_ui.lines.any(func(l): return l == "[whisper] → Alice: quiet reply"), "own echo labels recipient")
	_check(world.last_whisper_from_id == "a", "echo does not re-arm reply to self")
	# Server refusal (target went offline) is a friendly notice, no raw code.
	world._receive({"type": "error", "code": "whisper_unavailable"})
	_check(world.chat_ui.lines.any(func(l): return l.contains("not available to whisper")), "whisper_unavailable notice")
	_check(not world.chat_ui.lines.any(func(l): return l.contains("whisper_unavailable")), "no raw whisper code shown")
	print("WHISPER_CHAT_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
