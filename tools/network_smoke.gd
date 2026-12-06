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
	# Keep this dynamic so the smoke can call helpers on the loaded script.
	var client: Variant = client_script.new()
	client.room = "smoke"
	root.add_child(client)
	client.toggle()
	var deadline := Time.get_ticks_msec() + 6000
	while Time.get_ticks_msec() < deadline:
		if client.connected and not client.peer_id.is_empty() and client.players.has(client.peer_id):
			client.disconnect_online(false)
			if client.connected or client.connecting or not client.players.is_empty():
				push_error("NETWORK_SMOKE_FAIL: client session did not reset after disconnect")
				quit(1)
				return
			print("NETWORK_SMOKE_PASS: real client joined, received state, and reset cleanly")
			quit(0)
			return
		await process_frame
	push_error("NETWORK_SMOKE_FAIL: no welcome/snapshot from server")
	client.disconnect_online(false)
	quit(1)
