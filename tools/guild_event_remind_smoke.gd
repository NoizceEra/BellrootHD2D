extends SceneTree
## Guild event reminder (guild_event_remind_v1 client half): /event
## remind N gating + index resolution, board remind hint only when
## can_remind, reminder packet renders, refusals friendly, no raw
## codes. Server half: multiplayer/server/test/world_guild_events.test.js.
const World = preload("res://scripts/world_presence.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("GUILD_EVENT_REMIND_FAIL: " + message)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var world := World.new()
	root.add_child(world)
	world._attach_chat()
	await process_frame
	world.guild_events_enabled = true
	world.guild_event_ids = [7]
	# Without guild_event_remind_v1 the verb explains itself.
	world._submit_chat("nearby", "/event remind 1")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Event reminders need a newer")), "gated notice without guild_event_remind_v1")
	world.guild_event_remind_enabled = true
	var before: int = world.chat_ui.lines.size()
	world._submit_chat("nearby", "/event remind 1")
	_check(world.chat_ui.lines.size() == before, "valid remind by index sends without notice")
	world._submit_chat("nearby", "/event remind 5")
	_check(world.chat_ui.lines.any(func(l): return l.contains("No event #5")), "out-of-range index explained")
	# Board hint only on can_remind rows.
	world._receive({"type": "guild_events", "action": "list", "name": "Rootwardens", "role": "member",
		"events": [
			{"id": 7, "title": "Lantern run", "when": "Saturday dusk", "note": "", "by": "Reed",
				"mine": true, "can_cancel": true, "can_remind": true, "rsvps": ["Fern"], "rsvped": false},
			{"id": 9, "title": "Root walk", "when": "dawn", "note": "", "by": "Moss",
				"mine": false, "can_cancel": false, "can_remind": false, "rsvps": [], "rsvped": true}]})
	_check(world.chat_ui.lines.any(func(l): return l.contains("1. Lantern run") and l.contains("/event remind 1")), "poster row shows remind hint")
	_check(world.chat_ui.lines.any(func(l): return l.contains("2. Root walk") and not l.contains("/event remind 2")), "member row hides remind hint")
	# Reminder packet renders.
	world._receive({"type": "guild_event_reminder", "title": "Lantern run", "when": "Saturday dusk", "by": "Reed"})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Guild event reminder: Lantern run — Saturday dusk (from Reed)")), "reminder renders")
	# Refusals friendly, never raw codes.
	world._receive({"type": "error", "code": "guild_event_no_rsvps"})
	world._receive({"type": "error", "code": "guild_event_remind_cooldown"})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Nobody else is signed up")), "no-rsvps friendly")
	_check(world.chat_ui.lines.any(func(l): return l.contains("reminded recently")), "cooldown friendly")
	_check(not world.chat_ui.lines.any(func(l): return l.contains("guild_event_")), "no raw guild event codes shown")
	print("GUILD_EVENT_REMIND_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
