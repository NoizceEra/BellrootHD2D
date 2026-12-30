extends SceneTree
## Guild event board (guild_events_v1 client half): /events + /event
## gating, list/post/rsvp/cancel commands, board + announcement packets
## render as chat notices, index resolution from the last list, and
## server refusals surface friendly with no raw codes. Server half:
## multiplayer/server/test/world_guild_events.test.js.
const World = preload("res://scripts/world_presence.gd")
const SocialUI = preload("res://scripts/world_social_ui.gd")
func _texts(node: Node, out: Array) -> Array:
	for child in node.get_children():
		if child is Label or child is Button:
			out.append(child.text)
		_texts(child, out)
	return out
func _button(node: Node, text: String) -> Button:
	for child in node.get_children():
		if child is Button and child.text == text:
			return child
		var found := _button(child, text)
		if found != null:
			return found
	return null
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
	# In-panel board (guild_events_panel_v1): Guild tab renders the same
	# board packet and taps emit the same packets as the slash commands.
	_check(SocialUI.guild_event_packet("rsvp", {"id": 7}) == {"type": "guild_events", "action": "rsvp", "id": 7}, "rsvp packet shape")
	_check(SocialUI.guild_event_packet("rsvp", {"title": "No id"}).is_empty(), "no id, no packet")
	_check(SocialUI.guild_event_packet("post", {"id": 7}).is_empty(), "post is not a row op")
	_check(SocialUI.guild_event_post_packet(" Lantern run ", " Saturday dusk ", " bring tea ") == {"type": "guild_events", "action": "post", "title": "Lantern run", "when": "Saturday dusk", "note": "bring tea"}, "post packet shape")
	_check(SocialUI.guild_event_post_packet("", "dusk", "").is_empty(), "no title, no post")
	_check(SocialUI.guild_event_post_packet("Run", "  ", "").is_empty(), "no when, no post")
	var ui: Variant = SocialUI.new()
	root.add_child(ui)
	await process_frame
	var sent: Array = []
	ui.requested.connect(func(packet: Dictionary): sent.append(packet))
	ui.guild_events_enabled = true
	ui.guild_event_remind_enabled = true
	ui.show_section("guild", false)
	_check(sent == [{"type": "guild_events", "action": "list"}], "opening Guild tab requests the board")
	ui.apply_state({"guild": {"name": "Rootwardens", "role": "owner", "renown": 0, "members": [], "activity": [], "restoration": [], "festival": {}}})
	ui.apply_guild_events({"type": "guild_events", "action": "list", "name": "Rootwardens", "events": [
		{"id": 7, "title": "Lantern run", "when": "Saturday dusk", "note": "bring tea", "by": "Reed", "mine": true, "can_cancel": true, "can_remind": true, "rsvps": ["Fern"], "rsvped": false},
		{"id": 9, "title": "Root walk", "when": "dawn", "note": "", "by": "Moss", "mine": false, "can_cancel": false, "can_remind": false, "rsvps": [], "rsvped": true}]})
	var texts := _texts(ui.body, [])
	_check(texts.any(func(t): return t.contains("GUILD EVENTS")), "board heading in Guild tab")
	_check(texts.any(func(t): return t.contains("1. Lantern run — Saturday dusk (by Reed)") and t.contains("going: Fern")), "own event row renders")
	_check(texts.any(func(t): return t.contains("2. Root walk") and t.contains("you are signed up")), "signed-up row renders")
	_check(ui.event_post_row.visible, "post row visible in Guild tab")
	_check(_button(ui.body, "Sign up") != null and _button(ui.body, "Leave event") != null, "sign up / leave buttons by rsvped")
	_check(_button(ui.body, "Remind") != null and _button(ui.body, "Cancel event") != null, "remind/cancel gated buttons present")
	var sent_before: int = sent.size()
	_button(ui.body, "Sign up").pressed.emit()
	_check(sent.size() == sent_before + 1 and sent[sent.size() - 1] == {"type": "guild_events", "action": "rsvp", "id": 7}, "Sign up emits rsvp for that event")
	# Cancel needs confirm; first press sends nothing, Keep cancels.
	_button(ui.body, "Cancel event").pressed.emit()
	texts = _texts(ui.body, [])
	_check(texts.any(func(t): return t.contains("cannot be undone")), "cancel confirm prompt shown")
	_check(sent.size() == sent_before + 1, "first Cancel press sends nothing")
	_button(ui.body, "Keep event").pressed.emit()
	_check(_button(ui.body, "Confirm cancel") == null, "Keep event cancels the confirm")
	_button(ui.body, "Cancel event").pressed.emit()
	_button(ui.body, "Confirm cancel").pressed.emit()
	_check(sent[sent.size() - 1] == {"type": "guild_events", "action": "cancel", "id": 7}, "Confirm emits cancel")
	# Blank post sends nothing and explains itself.
	sent_before = sent.size()
	ui.event_title.text = ""
	ui.event_when.text = ""
	ui.event_post_button.pressed.emit()
	_check(sent.size() == sent_before, "blank post sends nothing")
	_check(ui.status.text.contains("title and a when"), "blank post shows hint")
	# Post emits the slash packet; draft kept until board shows it landed.
	ui.event_title.text = "Tea circle"
	ui.event_when.text = "Sunday noon"
	ui.event_note.text = ""
	ui.event_post_button.pressed.emit()
	_check(sent[sent.size() - 1] == {"type": "guild_events", "action": "post", "title": "Tea circle", "when": "Sunday noon", "note": ""}, "Post event emits post packet")
	_check(ui.event_title.text == "Tea circle", "draft kept until board confirms")
	ui.apply_guild_events({"type": "guild_events", "action": "list", "name": "Rootwardens", "events": [
		{"id": 11, "title": "Tea circle", "when": "Sunday noon", "note": "", "by": "Reed", "mine": true, "can_cancel": true, "can_remind": false, "rsvps": [], "rsvped": false}]})
	_check(ui.event_title.text.is_empty() and ui.event_when.text.is_empty(), "landed post clears draft")
	# Malformed board renders empty state, never aborts.
	ui.apply_guild_events({"events": "nope"})
	texts = _texts(ui.body, [])
	_check(texts.any(func(t): return t.contains("No guild events posted")), "malformed board renders empty state")
	print("GUILD_EVENTS_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
