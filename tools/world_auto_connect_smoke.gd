extends SceneTree
## Always-on web auto-connect contract (owner mandate 2026-12-18): baked
## default wss endpoint on web only, arg/env override, "off" opt-out,
## persistent capped reconnect backoff, proximity (Nearby) chat default.
## Never opens a WebSocket or touches saves.
func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var failures := 0
	var presence_script: GDScript = load("res://scripts/world_presence.gd")
	if presence_script == null:
		printerr("WORLD_AUTO_CONNECT_FAIL: world_presence.gd did not compile")
		quit(1)
		return
	var cases := [
		["", "", true, "wss://bellroot-coop-alpha.onrender.com/world"],
		["", "", false, ""],
		["wss://example.invalid/world", "", true, "wss://example.invalid/world"],
		["", "ws://127.0.0.1:8787/world", false, "ws://127.0.0.1:8787/world"],
		["off", "", true, ""],
		["", "off", true, ""],
		["wss://example.invalid/world", "off", true, "wss://example.invalid/world"],
	]
	for c in cases:
		var got: String = presence_script.resolve_endpoint(c[0], c[1], c[2])
		if got != c[3]:
			failures += 1
			printerr("WORLD_AUTO_CONNECT_FAIL: resolve(%s,%s,%s) = '%s', want '%s'" % [c[0], c[1], c[2], got, c[3]])
	if not presence_script.DEFAULT_WORLD_URL.begins_with("wss://"):
		failures += 1
		printerr("WORLD_AUTO_CONNECT_FAIL: default endpoint is not wss://")
	var presence = presence_script.new()
	for i in 12:
		presence._retry_later()
		if presence.retry_remaining <= 0.0 or presence.retry_remaining > 60.0:
			failures += 1
			printerr("WORLD_AUTO_CONNECT_FAIL: retry %d delay %f outside (0,60]" % [i, presence.retry_remaining])
	if presence.reconnect_attempts != 12:
		failures += 1
		printerr("WORLD_AUTO_CONNECT_FAIL: reconnect gave up at %d attempts" % presence.reconnect_attempts)
	presence.free()
	var chat = load("res://scripts/world_chat_ui.gd").new()
	root.add_child(chat)
	await process_frame
	if chat.channels == null or chat.channels.selected != 1:
		failures += 1
		printerr("WORLD_AUTO_CONNECT_FAIL: chat default channel is not Nearby")
	chat.free()
	if failures > 0:
		printerr("WORLD_AUTO_CONNECT_FAIL: %d failure(s)" % failures)
		quit(1)
	else:
		print("WORLD_AUTO_CONNECT_PASS: default wss on web, override/off, capped persistent reconnect, Nearby chat default")
		quit(0)
