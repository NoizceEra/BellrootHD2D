extends SceneTree
## Two real Godot WebSocket client instances against local Node server.
## Does not load the gameplay scene or mutate character saves.
func _find_frog(node: Node) -> Sprite3D:
	if node is Sprite3D:
		return node as Sprite3D
	for child in node.get_children():
		var found: Sprite3D = _find_frog(child)
		if found != null:
			return found
	return null

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var script: GDScript = load("res://scripts/online.gd")
	if script == null:
		push_error("PAIR_SMOKE_FAIL: client script not loadable")
		quit(1)
		return
	var a: Variant = script.new()
	var b: Variant = script.new()
	a.room = "pair-smoke"
	b.room = "pair-smoke"
	root.add_child(a)
	root.add_child(b)
	a.toggle()
	b.toggle()
	var deadline := Time.get_ticks_msec() + 9500
	while Time.get_ticks_msec() < deadline:
		if a.connected and b.connected and a.players.size() == 2 and b.players.size() == 2 and a.ghosts.size() == 1 and b.ghosts.size() == 1:
			if a.peer_id == b.peer_id or a.peer_id.is_empty():
				push_error("PAIR_SMOKE_FAIL: identities not unique")
				quit(1)
				return
			print("PAIR_SMOKE_PASS: two native Godot clients see each other in one room")
			var frog: Sprite3D = _find_frog(a.ghosts.values()[0])
			if frog == null or frog.texture == null:
				push_error("PAIR_SMOKE_FAIL: remote player is missing Bellroot sprite art")
				quit(1)
				return
			print("PAIR_SMOKE_PASS: remote player renders an actual Bellroot sprite")
			a._send({"type": "input", "seq": 10000, "dx": 1.0, "dz": 0.0})
			var moved := false
			var move_deadline := Time.get_ticks_msec() + 2400
			while Time.get_ticks_msec() < move_deadline:
				if b.players.has(a.peer_id) and float(b.players[a.peer_id].x) > 0.3:
					moved = true
					break
				await process_frame
			if not moved:
				push_error("PAIR_SMOKE_FAIL: remote player position never synchronized")
				quit(1)
				return
			print("PAIR_SMOKE_PASS: server movement synchronized across both clients")
			b.disconnect_online(false)
			var stop := Time.get_ticks_msec() + 3000
			while Time.get_ticks_msec() < stop:
				if a.players.size() == 1 and a.ghosts.is_empty():
					print("PAIR_SMOKE_PASS: disconnected player removed from room and scene")
					a.disconnect_online(false)
					quit(0)
					return
				await process_frame
			push_error("PAIR_SMOKE_FAIL: disconnected peer was not cleaned up")
			a.disconnect_online(false)
			quit(1)
			return
		await process_frame
	push_error("PAIR_SMOKE_FAIL: missing synced peer or remote visual")
	a.disconnect_online(false)
	b.disconnect_online(false)
	quit(1)
