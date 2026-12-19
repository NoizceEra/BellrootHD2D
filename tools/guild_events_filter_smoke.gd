extends SceneTree
## Guild event board search (client-only, session-only,
## guild_events_filter_v1): "/events <word>" narrows the
## already-received board by title/when/note/poster/going name, and
## "/events mine" by your sign-ups. The query is never sent (the same
## guild_events list packet goes out), nothing is stored, and shown
## events keep their original numbers so /event rsvp|remind|cancel N
## still points at the same event. Event ids are never matched.
const World = preload("res://scripts/world_presence.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("GUILD_EVENTS_FILTER_FAIL: " + message)
func _reset(world: Variant) -> void:
	world.chat_ui.entries.clear()
	world.chat_ui._render_lines()
func _board() -> Dictionary:
	return {"type": "guild_events", "action": "list", "name": "Rootwardens", "events": [
		{"id": 7, "title": "Lantern run", "when": "Saturday dusk", "note": "bring tea", "by": "Reed",
			"can_cancel": true, "rsvps": ["Fern"], "rsvped": false},
		{"id": 9, "title": "Root walk", "when": "dawn", "note": "", "by": "Moss",
			"can_cancel": false, "rsvps": [], "rsvped": true},
		{"id": 11, "title": "Lantern mending", "when": "Sunday", "note": "", "by": "Fern",
			"can_cancel": false, "rsvps": ["Moss"], "rsvped": true}]}
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	# Pure matcher.
	var ev := {"id": 4242, "title": "Lantern run", "when": "Saturday dusk", "note": "bring tea", "by": "Reed", "rsvps": ["Fern"], "rsvped": false}
	_check(World.guild_event_matches(ev, "lantern"), "title substring, case-insensitive")
	_check(World.guild_event_matches(ev, "DUSK"), "when substring")
	_check(World.guild_event_matches(ev, "tea"), "note substring")
	_check(World.guild_event_matches(ev, "reed"), "poster substring")
	_check(World.guild_event_matches(ev, "fern"), "going-name substring")
	_check(World.guild_event_matches(ev, "  "), "blank query matches all")
	_check(not World.guild_event_matches(ev, "mine"), "mine excludes not-signed-up")
	_check(not World.guild_event_matches(ev, "4242"), "event id never matched")
	_check(not World.guild_event_matches(ev, "vault"), "non-match excluded")
	var world := World.new()
	root.add_child(world)
	world._attach_chat()
	await process_frame
	world.peer_id = "me"
	world.guild_events_enabled = true
	# Filtered render: matches only, original numbers, ids all armed.
	world._submit_chat("nearby", "/events lantern")
	_check(world.guild_event_filter_query == "lantern", "query held locally for the list")
	_reset(world)
	world._receive(_board())
	_check(world.chat_ui.lines.any(func(l): return l.contains("Guild events (Rootwardens, 2 of 3 matching \"lantern\")")), "showing-count header")
	_check(world.chat_ui.lines.any(func(l): return l.contains("1. Lantern run") and l.contains("/event rsvp 1")), "match keeps number 1")
	_check(world.chat_ui.lines.any(func(l): return l.contains("3. Lantern mending") and l.contains("/event rsvp 3")), "match keeps original number 3")
	_check(not world.chat_ui.lines.any(func(l): return l.contains("Root walk")), "non-match hidden")
	_check(world.guild_event_ids == [7, 9, 11], "all ids armed, rsvp/cancel numbers stable")
	_check(world.guild_event_filter_query.is_empty(), "query consumed by its list")
	# "/event list <word>" form and the mine keyword.
	world._submit_chat("nearby", "/event list mine")
	_check(world.guild_event_filter_query == "mine", "list-form query held locally")
	_reset(world)
	world._receive(_board())
	_check(world.chat_ui.lines.any(func(l): return l.contains("2 of 3 matching \"mine\"")), "mine showing count")
	_check(world.chat_ui.lines.any(func(l): return l.contains("2. Root walk")), "signed-up event shown")
	_check(not world.chat_ui.lines.any(func(l): return l.contains("Lantern run")), "not-signed-up hidden by mine")
	# No-match friendly empty state; board itself is not empty.
	world._submit_chat("nearby", "/events zzz")
	_reset(world)
	world._receive(_board())
	_check(world.chat_ui.lines.any(func(l): return l.contains("0 of 3 matching")), "empty showing count")
	_check(world.chat_ui.lines.any(func(l): return l.contains("No guild events match")), "empty-state line")
	_check(world.guild_event_ids == [7, 9, 11], "ids still armed after no-match")
	# Bare verb still explains itself; plain list shows everyone again.
	_reset(world)
	world._submit_chat("nearby", "/event rsvp")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Guild events: /events [word|mine]")), "bare verb usage")
	world._submit_chat("nearby", "/events")
	_reset(world)
	world._receive(_board())
	_check(world.chat_ui.lines.any(func(l): return l.contains("Guild events (Rootwardens):")), "plain header restored")
	_check(world.chat_ui.lines.any(func(l): return l.contains("2. Root walk")), "everyone shown again")
	print("GUILD_EVENTS_FILTER_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
