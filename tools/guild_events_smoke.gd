extends SceneTree
## Guild event board (guild_events_v1 client half): /events + /event
## gating, list/post/rsvp/cancel commands, board + announcement packets
## render as chat notices, index resolution from the last list, and
## server refusals surface friendly with no raw codes. Server half:
## multiplayer/server/test/world_guild_events.test.js.
const World = preload("res://scripts/world_presence.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("GUILD_EVENTS_FAIL: " + message)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var world := World.new()
	root.add_child(world)
	world._attach_chat()
	await process_frame
	# Without guild_events_v1 the command explains itself.
	world._submit_chat("nearby", "/events")
	_check(world.chat_ui.lines.any(func(l): return l.contains("guild event board needs a verified account")), "gated notice without guild_events_v1")
	world.guild_events_enabled = true
	var before: int = world.chat_ui.lines.size()
	world._submit_chat("nearby", "/events")
	world._submit_chat("nearby", "/event post Lantern run | Saturday dusk | bring tea")
	world._submit_chat("nearby", "/event post Root walk | dawn")
	_check(world.chat_ui.lines.size() == before, "valid list/post commands send without notice")
	# Malformed post explains the format.
	world._submit_chat("nearby", "/event post no separators here")
	_check(world.chat_ui.lines.any(func(l): return l.contains("/event post Title | when")), "malformed post explains format")
	# Board packet renders numbered rows and remembers ids for N.
	world._receive({"type": "guild_events", "action": "list", "name": "Rootwardens", "role": "member",
		"events": [
			{"id": 7, "title": "Lantern run", "when": "Saturday dusk", "note": "bring tea", "by": "Reed",
				"mine": true, "can_cancel": true, "rsvps": ["Fern"], "rsvped": false},
			{"id": 9, "title": "Root walk", "when": "dawn", "note": "", "by": "Moss",
				"mine": false, "can_cancel": false, "rsvps": [], "rsvped": true}]})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Guild events (Rootwardens):")), "board header renders")
	_check(world.chat_ui.lines.any(func(l): return l.contains("1. Lantern run — Saturday dusk (by Reed)") and l.contains("going: Fern") and l.contains("/event cancel 1")), "own row renders with rsvps + cancel hint")
	_check(world.chat_ui.lines.any(func(l): return l.contains("2. Root walk — dawn (by Moss)") and l.contains("you are signed up") and not l.contains("/event cancel 2")), "other row renders without cancel hint")
	_check(world.guild_event_ids == [7, 9], "board ids remembered in order")
	before = world.chat_ui.lines.size()
	world._submit_chat("nearby", "/event rsvp 2")
	world._submit_chat("nearby", "/event cancel 1")
	_check(world.chat_ui.lines.size() == before, "rsvp/cancel by index send without notice")
	world._submit_chat("nearby", "/event rsvp 5")
	_check(world.chat_ui.lines.any(func(l): return l.contains("No event #5")), "out-of-range index explained")
	# Empty board + announcement render.
	world._receive({"type": "guild_events", "action": "list", "name": "Rootwardens", "events": []})
	_check(world.chat_ui.lines.any(func(l): return l.contains("No guild events posted")), "empty board renders")
	_check(world.guild_event_ids.is_empty(), "empty board clears ids")
	world._receive({"type": "guild_event_notice", "title": "Lantern run", "when": "Saturday dusk", "by": "Reed"})
	_check(world.chat_ui.lines.any(func(l): return l.contains("New guild event: Lantern run — Saturday dusk (by Reed)")), "announcement renders")
	# Server refusals are friendly, never raw codes.
	world._receive({"type": "error", "code": "guild_event_invalid"})
	world._receive({"type": "error", "code": "guild_event_limit"})
	world._receive({"type": "error", "code": "guild_event_unavailable"})
	_check(world.chat_ui.lines.any(func(l): return l.contains("title under 60")), "invalid friendly")
	_check(world.chat_ui.lines.any(func(l): return l.contains("board is full")), "limit friendly")
	_check(world.chat_ui.lines.any(func(l): return l.contains("no longer on the board")), "unavailable friendly")
	_check(not world.chat_ui.lines.any(func(l): return l.contains("guild_event_")), "no raw guild event codes shown")
	print("GUILD_EVENTS_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
