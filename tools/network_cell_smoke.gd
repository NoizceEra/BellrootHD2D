extends SceneTree
## Integration contract: Godot draws server wall geometry, acknowledges movement,
## and casts the server-owned Bell Pulse. Requires localhost Node server.
func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var client_script: GDScript = load("res://scripts/online.gd")
	if client_script == null:
		push_error("CELL_SMOKE_FAIL: client script did not load")
		quit(1)
		return
	var client: Variant = client_script.new()
	client.room = "cell-smoke"
	root.add_child(client)
	client.toggle()
	var timeout := Time.get_ticks_msec() + 8500
	while Time.get_ticks_msec() < timeout and not (client.connected and client.players.has(client.peer_id)):
		await process_frame
	if not client.connected or not client.players.has(client.peer_id):
		push_error("CELL_SMOKE_FAIL: no joined player")
		quit(1)
		return
	if client.joined_cell != "chimecross-training-v1" or not is_instance_valid(client.cell_root):
		push_error("CELL_SMOKE_FAIL: unrecognized cell or missing geometry")
		client.disconnect_online(false)
		quit(1)
		return
	if client.cell_root.get_child_count() < 8:
		push_error("CELL_SMOKE_FAIL: expected visible cell walls")
		client.disconnect_online(false)
		quit(1)
		return
	print("CELL_SMOKE_PASS: versioned training cell walls built in Godot")
	client._send({"type": "input", "seq": 10000, "dx": 0.0, "dz": 0.0})
	timeout = Time.get_ticks_msec() + 3000
	while Time.get_ticks_msec() < timeout and client.acknowledged_input < 10000:
		await process_frame
	if client.acknowledged_input < 10000 or client.authoritative_tick < 1:
		push_error("CELL_SMOKE_FAIL: no authoritative tick/input acknowledgement")
		client.disconnect_online(false)
		quit(1)
		return
	print("CELL_SMOKE_PASS: Godot received server tick and input acknowledgement")
	client.event_action()
	timeout = Time.get_ticks_msec() + 3000
	while Time.get_ticks_msec() < timeout and client.enemies.is_empty():
		await process_frame
	if client.enemies.is_empty():
		push_error("CELL_SMOKE_FAIL: no server encounter enemy")
		client.disconnect_online(false)
		quit(1)
		return
	var id: String = str(client.enemies.keys()[0])
	var start_hp: int = int(client.enemies[id].get("hp", 0))
	client.bell_pulse()
	timeout = Time.get_ticks_msec() + 3500
	var hit := false
	while Time.get_ticks_msec() < timeout:
		if client.enemies.has(id) and int(client.enemies[id].hp) < start_hp:
			hit = true
			break
		await process_frame
	if not hit:
		push_error("CELL_SMOKE_FAIL: server did not apply Bell Pulse")
		client.disconnect_online(false)
		quit(1)
		return
	print("CELL_SMOKE_PASS: Godot Bell Pulse reduced server-owned enemy HP")
	var rings: Array = client.find_children("Network Bell Pulse", "MeshInstance3D", true, false)
	if rings.is_empty():
		push_error("CELL_SMOKE_FAIL: server Bell Pulse did not create visible ring")
		client.disconnect_online(false)
		quit(1)
		return
	print("CELL_SMOKE_PASS: server Bell Pulse created visible ring")
	client.disconnect_online(false)
	quit(0)
