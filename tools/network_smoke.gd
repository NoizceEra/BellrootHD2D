extends SceneTree
## Headless multiplayer protocol smoke test: requires Node server running locally.
## godot --headless --path . --script res://tools/network_smoke.gd
func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var client_script: GDScript = load("res://scripts/online.gd")
	if client_script == null:
		push_error("Godot multiplayer client did not compile")
		quit(1)
		return
	var url: String = OS.get_environment("BELLROOT_MULTIPLAYER_URL")
	if url == "":
		url = "ws://127.0.0.1:3000/ws"
	var socket := WebSocketPeer.new()
	if socket.connect_to_url(url) != OK:
		push_error("Could not connect to test server")
		quit(1)
		return
	var deadline := Time.get_ticks_msec() + 6000
	var sent_join := false
	var welcomed := false
	var saw_snapshot := false
	while Time.get_ticks_msec() < deadline:
		socket.poll()
		if socket.get_ready_state() == WebSocketPeer.STATE_CLOSED:
			break
		if socket.get_ready_state() == WebSocketPeer.STATE_OPEN and not sent_join:
			socket.send_text(JSON.stringify({"type": "join", "room": "smoke", "name": "GodotSmoke", "class_id": "bellstaff"}))
			sent_join = true
		while socket.get_available_packet_count() > 0:
			var msg: Variant = JSON.parse_string(socket.get_packet().get_string_from_utf8())
			if msg is Dictionary:
				if msg.get("type", "") == "welcome":
					welcomed = true
				if msg.get("type", "") == "snapshot" and msg.get("players", []) is Array:
					saw_snapshot = true
		if welcomed and saw_snapshot:
			print("NETWORK_SMOKE_PASS: Godot joined room and received server state")
			socket.close()
			quit(0)
			return
		await process_frame
	push_error("NETWORK_SMOKE_FAIL: no welcome/snapshot from server")
	socket.close()
	quit(1)
