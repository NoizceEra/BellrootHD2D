extends SceneTree
## Friends/ignore UI (friends_ignore_v1 client half): presence dots +
## last-seen, online count, incoming/outgoing labels, ignore/blocked
## sections with unignore/unblock, Ignore-by-name confirm flow, whisper
## arming from an online friend, /ignore command gating, friendly social
## errors (no raw codes). Server half:
## multiplayer/server/test/world_friends_ignore.test.js.
const World = preload("res://scripts/world_presence.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("FRIENDS_IGNORE_FAIL: " + message)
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
func _button(ui: Variant, label: String) -> Button:
	for child in ui.body.get_children():
		if child is Button and child.text == label:
			return child
		if child is HBoxContainer:
			for b in child.get_children():
				if b is Button and b.text == label:
					return b
	return null
func _run() -> void:
	var world := World.new()
	root.add_child(world)
	world._attach_chat()
	world.ignore_enabled = true
	world._attach_social()
	await process_frame
	var ui: Variant = world.social_ui
	_check(ui.ignore_enabled, "ignore flag reaches panel")
	ui.show_panel()
	var sent: Array = []
	ui.requested.connect(func(packet: Dictionary): sent.append(packet))
	var now_ms := int(Time.get_unix_time_from_system() * 1000.0)
	world._receive({"type": "social_state", "show_presence": true, "mutes": ["Reed"], "blocks": ["Bramble"], "invites": [],
		"friends": [
			{"handle": "Fern", "status": "friend", "online": true, "region": "cloudgrove"},
			{"handle": "Lily", "status": "friend", "online": false, "region": null, "last_seen": now_ms - 7200000},
			{"handle": "Ash", "status": "incoming", "online": false},
			{"handle": "Wren", "status": "outgoing", "online": false}]})
	var texts := _texts(ui)
	_check("FRIENDS (1 online)" in texts, "online count header")
	_check(texts.any(func(t): return t.contains("Fern / cloudgrove")), "online friend region row")
	_check(texts.any(func(t): return t.contains("Lily / offline / last seen 2h ago")), "offline friend last-seen")
	_check("Ash / wants to be friends" in texts, "incoming label friendly")
	_check("Wren / request sent" in texts, "outgoing label friendly")
	_check("IGNORED" in texts and "BLOCKED" in texts, "ignore and blocked sections")
	_check(_button(ui, "Unignore Reed") != null, "unignore control")
	_check(_button(ui, "Unblock Bramble") != null, "unblock control")
	# Unignore emits the mute action by handle.
	_button(ui, "Unignore Reed").pressed.emit()
	_check(sent.any(func(p): return p.get("action") == "unmute" and p.get("handle") == "Reed"), "unignore packet")
	# Whisper arms /w in chat and closes the panel.
	_button(ui, "Whisper").pressed.emit()
	_check(not ui.panel.visible, "whisper closes panel")
	_check(world.chat_ui.entry.text == "/w Fern ", "whisper prefilled")
	# Ignore by name needs the same two-press confirm as Block.
	ui.show_panel()
	ui.entry.text = "Reed"
	ui.ignore_button.pressed.emit()
	_check(not sent.any(func(p): return p.get("action") == "mute"), "ignore waits for confirm")
	_check(ui.status.text.contains("confirm"), "confirm notice shown")
	ui.ignore_button.pressed.emit()
	_check(sent.any(func(p): return p.get("action") == "mute" and p.get("handle") == "Reed"), "ignore packet after confirm")
	# Empty states teach the next step.
	world._receive({"type": "social_state", "show_presence": false, "friends": [], "mutes": [], "blocks": [], "invites": []})
	texts = _texts(ui)
	_check(texts.any(func(t): return t.contains("No friends yet")), "friends empty state")
	_check(texts.any(func(t): return t.contains("Nobody ignored")), "ignored empty state")
	_check(texts.any(func(t): return t.contains("Nobody blocked")), "blocked empty state")
	_check(_button(ui, "Presence: Hidden") != null, "presence opt-out toggle reflects state")
	# Older server without friends_ignore_v1: no ignore controls.
	ui.ignore_enabled = false
	ui.apply_state(ui.state)
	_check(not ui.ignore_button.visible, "ignore button gated off")
	_check(not ("IGNORED" in _texts(ui)), "ignored section gated off")
	ui.ignore_enabled = true
	# /ignore command: gated notice, then packet via chat submit path.
	world.ignore_enabled = false
	world._submit_chat("nearby", "/ignore Reed")
	_check(world.chat_ui.lines.any(func(l): return l.contains("newer shared-world server")), "ignore command gated notice")
	world.ignore_enabled = true
	# Friendly social errors, never raw codes, panel closed or open.
	ui.panel.hide()
	for code in ["social_target_unavailable", "social_mute_limit", "social_account_required", "guild_full"]:
		world._receive({"type": "error", "code": code})
		_check(not world.chat_ui.lines.any(func(l): return l.contains(code)), "no raw code in chat: " + code)
		_check(not ui.status.text.contains(code), "no raw code in panel: " + code)
	_check(world.chat_ui.lines.any(func(l): return l.contains("No known player by that name")), "friendly unknown-name notice")
	print("FRIENDS_IGNORE_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
