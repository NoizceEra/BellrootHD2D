extends SceneTree
## Headless native-client integration: server-owned enemy damage and attack results.
## Requires the local Node WebSocket server; does not load or change solo saves.
func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var online_script: GDScript = load("res://scripts/online.gd")
	if online_script == null:
		push_error("COMBAT_SMOKE_FAIL: online.gd unavailable")
		quit(1)
		return
	var client: Variant = online_script.new()
	client.room = "combat-smoke"
	root.add_child(client)
	client.toggle()
	var until := Time.get_ticks_msec() + 7500
	while Time.get_ticks_msec() < until and not client.connected:
		await process_frame
	if not client.connected:
		push_error("COMBAT_SMOKE_FAIL: cannot join")
		quit(1)
		return
	client.event_action()
	until = Time.get_ticks_msec() + 6500
	while Time.get_ticks_msec() < until and client.enemies.is_empty():
		await process_frame
	if client.enemies.is_empty():
		push_error("COMBAT_SMOKE_FAIL: server did not spawn echoes")
		client.disconnect_online(false)
		quit(1)
		return
	var first_enemy_id: String = str(client.enemies.keys()[0])
	var first_hp: int = int(client.enemies[first_enemy_id].hp)
	client.attack_echo()
	until = Time.get_ticks_msec() + 3500
	var hit := false
	while Time.get_ticks_msec() < until:
		if client.enemies.has(first_enemy_id) and int(client.enemies[first_enemy_id].hp) < first_hp:
			hit = true
			break
		await process_frame
	if not hit:
		push_error("COMBAT_SMOKE_FAIL: attack did not reduce server enemy HP")
		client.disconnect_online(false)
		quit(1)
		return
	print("COMBAT_SMOKE_PASS: Godot attack reduced server-owned enemy HP")
	var health_start: int = 100
	if client.players.has(client.peer_id):
		health_start = int(client.players[client.peer_id].get("hp", 100))
	until = Time.get_ticks_msec() + 9500
	var hurt := false
	while Time.get_ticks_msec() < until:
		if client.players.has(client.peer_id):
			var h: int = int(client.players[client.peer_id].get("hp", health_start))
			if h < health_start:
				hurt = true
				break
		await process_frame
	if not hurt:
		push_error("COMBAT_SMOKE_FAIL: server enemy never damaged player")
		client.disconnect_online(false)
		quit(1)
		return
	print("COMBAT_SMOKE_PASS: server-controlled enemy attack reduced player HP")
	client.disconnect_online(false)
	quit(0)
