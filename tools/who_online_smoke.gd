extends SceneTree
## /who online list (client half): command gating, rendering with
## region/calling/party/self markers, truncation note, /w resolution
## from the listed names, friendly who errors (no raw codes).
## Server half: multiplayer/server/test/world_who.test.js (server-wide
## list, presence opt-out + mute/block silence, cap, filter, cooldown).
const World = preload("res://scripts/world_presence.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("WHO_ONLINE_FAIL: " + message)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var world := World.new()
	root.add_child(world)
	world._attach_chat()
	await process_frame
	world.peer_id = "me"
	_check(world.chat_ui.lines.any(func(l): return l.contains("/who")), "command help lists /who")
	# Without who_v1 the command explains itself instead of sending.
	world._submit_chat("nearby", "/who")
	_check(world.chat_ui.lines.any(func(l): return l.contains("newer shared-world server")), "who gated notice without feature")
	world.who_enabled = true
	# Over-long filter is a friendly usage notice, nothing sent.
	world._submit_chat("nearby", "/who " + "x".repeat(21))
	_check(world.chat_ui.lines.any(func(l): return l.contains("filter the online list")), "long filter usage notice")
	# Render: header count, self/party markers, region + calling labels.
	world._receive({"type": "who", "total": 3, "truncated": false, "players": [
		{"id": "me", "name": "Alice", "class_id": "bellstaff", "region": "chimecross", "in_party": false, "self": true},
		{"id": "b", "name": "Bob", "class_id": "rootwarden", "region": "cloudgrove", "in_party": true, "self": false},
		{"id": "c", "name": "Cara Fern", "class_id": "", "region": "willowmere_fen", "in_party": false, "self": false}]})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Online in the shared world (3):")), "who header with total")
	_check(world.chat_ui.lines.any(func(l): return l.ends_with("● Alice — Bellstaff · Chimecross (you)")), "self line marked")
	_check(world.chat_ui.lines.any(func(l): return l.ends_with("● Bob — Rootwarden · Cloudgrove (in a party)")), "party line marked")
	_check(world.chat_ui.lines.any(func(l): return l.ends_with("● Cara Fern · Willowmere Fen")), "region prettified, empty calling omitted")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Whisper anyone listed")), "whisper hint")
	# Listed names resolve for /w (including names with spaces), self excluded.
	_check(world.who_names == {"b": "Bob", "c": "Cara Fern"}, "who names armed for whisper, self excluded")
	_check(world._resolve_whisper("Cara Fern meet at the roots") == ["c", "meet at the roots"], "whisper resolves who-listed name with spaces")
	_check(world._resolve_whisper("Bob hello") == ["b", "hello"], "whisper resolves who-listed cross-region name")
	# Truncated list says so and teaches the filter.
	world._receive({"type": "who", "total": 80, "truncated": true, "players": [
		{"id": "me", "name": "Alice", "class_id": "bellstaff", "region": "chimecross", "in_party": false, "self": true}]})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Online in the shared world (80):")), "truncated header keeps true total")
	_check(world.chat_ui.lines.any(func(l): return l.contains("filter with /who name-or-region")), "truncation note")
	_check(world.who_names.is_empty(), "who names replaced by latest list")
	# Server refusals are friendly, never raw codes.
	for code in ["who_cooldown", "invalid_who"]:
		world._receive({"type": "error", "code": code})
		_check(not world.chat_ui.lines.any(func(l): return l.contains(code)), "no raw code shown: " + code)
	_check(world.chat_ui.lines.any(func(l): return l.contains("try /who again in a moment")), "cooldown notice friendly")
	# Wave 91: Who button in the chat filter row. Hidden until the
	# world layer refreshes with who_v1 on; tap sends bare /who
	# silently (list arrives as log lines); hiding follows the flag.
	var ui = world.chat_ui
	_check(not ui.who_button.visible, "who button hidden before refresh")
	world._refresh_who_button()
	_check(ui.who_button.visible and ui.who_button.text == "Who", "who button shows on who_v1")
	var tap_before: int = ui.lines.size()
	ui.who_button.pressed.emit()
	_check(ui.lines.size() == tap_before, "Who tap sends /who without notice")
	world.who_enabled = false
	world._refresh_who_button()
	_check(not ui.who_button.visible, "who button hides without who_v1")
	var hud_src := FileAccess.get_file_as_string("res://scripts/hud.gd")
	_check(hud_src.contains("Who button in chat"), "help lists Who button")
	print("WHO_ONLINE_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
