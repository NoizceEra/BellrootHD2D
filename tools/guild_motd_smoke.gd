extends SceneTree
## Guild message of the day (guild_motd_v1 client half): /motd gating,
## read/set/clear commands send silently when enabled, login + broadcast
## packets render as chat notices, guild tab shows the MOTD with
## officer set/clear controls (members read-only), and server refusals
## surface friendly with no raw codes. Server half:
## multiplayer/server/test/world_guild_motd.test.js.
const World = preload("res://scripts/world_presence.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("GUILD_MOTD_FAIL: " + message)
func _texts(ui: Variant) -> Array:
	var out := []
	for child in ui.body.get_children():
		if child is Label:
			out.append(child.text)
	return out
func _button(ui: Variant, label: String) -> Button:
	for child in ui.body.get_children():
		if child is Button and child.text == label:
			return child
		if child is HBoxContainer:
			for b in child.get_children():
				if b is Button and b.text == label:
					return b
	return null
func _motd_entry(ui: Variant) -> LineEdit:
	for child in ui.body.get_children():
		if child is LineEdit and child.max_length == 160:
			return child
	return null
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
	# Without guild_motd_v1 the command explains itself, sends nothing.
	world._submit_chat("nearby", "/motd")
	_check(world.chat_ui.lines.any(func(l): return l.contains("message of the day needs a verified account")), "gated notice without guild_motd_v1")
	# Enabled: read, set, clear and the /guild motd alias all send
	# silently offline (socket closed, like the emote smoke).
	world.guild_motd_enabled = true
	ui.guild_motd_enabled = true
	var before: int = world.chat_ui.lines.size()
	world._submit_chat("nearby", "/motd")
	world._submit_chat("nearby", "/motd Lanterns at dusk")
	world._submit_chat("nearby", "/motd clear")
	world._submit_chat("nearby", "/guild motd Roots remember")
	_check(world.chat_ui.lines.size() == before, "valid /motd commands send without notice")
	# Login + broadcast packets render; clear renders as cleared.
	world._receive({"type": "guild_motd_event", "name": "Rootwardens", "text": "Lanterns at dusk, bring tea.", "by": "Fern", "login": true})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Guild message of the day: Lanterns at dusk, bring tea. — Fern")), "login MOTD notice renders with setter")
	world._receive({"type": "guild_motd_event", "text": "", "by": ""})
	_check(world.chat_ui.lines.any(func(l): return l.contains("message of the day was cleared")), "clear broadcast renders")
	# Guild tab: officer sees MOTD + set/clear controls with packets.
	ui.show_section("guild", false)
	world._receive({"type": "social_state", "show_presence": true, "friends": [], "blocks": [], "invites": [],
		"guild": {"name": "Rootwardens", "role": "officer", "renown": 10,
			"motd": "Lanterns at dusk, bring tea.", "motd_by": "Fern",
			"members": [{"handle": "Moss", "role": "owner"}, {"handle": "Fern", "role": "officer"}],
			"activity": []}})
	_check(_texts(ui).any(func(t): return t == "Message of the day: Lanterns at dusk, bring tea. — Fern"), "guild tab shows MOTD")
	var entry := _motd_entry(ui)
	_check(entry != null and entry.text == "Lanterns at dusk, bring tea.", "officer entry prefilled, 160 cap")
	entry.text = "Roots remember."
	sent.clear()
	_button(ui, "Set message of the day").pressed.emit()
	_check(sent == [{"type": "social_action", "action": "guild_motd", "text": "Roots remember."}], "set packet from panel")
	sent.clear()
	_button(ui, "Clear").pressed.emit()
	_check(sent == [{"type": "social_action", "action": "guild_motd", "text": ""}], "clear packet from panel")
	# Plain member: read-only, no controls; empty MOTD says so.
	world._receive({"type": "social_state", "show_presence": true, "friends": [], "blocks": [], "invites": [],
		"guild": {"name": "Rootwardens", "role": "member", "renown": 10,
			"motd": "", "motd_by": "",
			"members": [{"handle": "Reed", "role": "member"}], "activity": []}})
	_check(_texts(ui).any(func(t): return t == "Message of the day: none set yet."), "empty MOTD state")
	_check(_motd_entry(ui) == null and _button(ui, "Set message of the day") == null, "member gets no MOTD controls")
	# Without the capability the tab hides MOTD entirely (older server).
	ui.guild_motd_enabled = false
	ui.apply_state(ui.state)
	_check(not _texts(ui).any(func(t): return t.contains("Message of the day")), "MOTD hidden without guild_motd_v1")
	ui.guild_motd_enabled = true
	# Server refusals are friendly, never raw codes.
	ui.panel.hide()
	world._receive({"type": "error", "code": "guild_motd_invalid"})
	world._receive({"type": "error", "code": "guild_permission_denied"})
	_check(world.chat_ui.lines.any(func(l): return l.contains("under 160 characters")), "invalid MOTD friendly")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Your guild role cannot do that")), "permission friendly")
	_check(not world.chat_ui.lines.any(func(l): return l.contains("guild_motd_invalid") or l.contains("guild_permission_denied")), "no raw MOTD codes shown")
	print("GUILD_MOTD_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
