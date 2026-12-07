extends SceneTree
## Real Godot peers: equip changes should update remote textures without reconnecting.
class EquippedPlayer extends CharacterBody3D:
	var class_id := "bellstaff"
	var equip_look := "look:robe0.hood.staff0"
	func look_id() -> String:
		return equip_look
	func weapon_item() -> String:
		return "w_staff0"
	func armour_item() -> String:
		return "a_light0"
class FakeGame extends Node:
	var player: EquippedPlayer
	var hud: Node

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var net_script: GDScript = load("res://scripts/online.gd")
	if net_script == null:
		push_error("LIVE_GEAR_FAIL: online script failed to load")
		quit(1)
		return
	var game := FakeGame.new()
	game.player = EquippedPlayer.new()
	root.add_child(game)
	game.add_child(game.player)
	var a: Variant = net_script.new()
	a.game = game
	a.room = "live-gear-smoke"
	a.process_mode = Node.PROCESS_MODE_ALWAYS
	var b: Variant = net_script.new()
	b.room = "live-gear-smoke"
	b.process_mode = Node.PROCESS_MODE_ALWAYS
	root.add_child(a)
	root.add_child(b)
	a.toggle()
	b.toggle()
	var limit := Time.get_ticks_msec() + 9000
	while Time.get_ticks_msec() < limit:
		if a.connected and b.connected and b.ghosts.has(a.peer_id) and a.players.has(a.peer_id):
			if not is_instance_valid(a.status_label) or "Bellkeepers: 2/4" not in a.status_label.text:
				push_error("LIVE_GEAR_FAIL: no live status panel")
				quit(1)
				return
			print("LIVE_GEAR_PASS: online HUD shows player count and encounter controls")
			game.player.equip_look = "look:boughwarden.boughcap.staff4"
			break
		await process_frame
	var synced := false
	limit = Time.get_ticks_msec() + 6000
	while Time.get_ticks_msec() < limit:
		if b.players.has(a.peer_id) and str(b.players[a.peer_id].get("look", "")) == game.player.equip_look:
			var remote: Node3D = b.ghosts[a.peer_id]
			if remote.look_id == game.player.equip_look and remote.sprite.texture != null:
				synced = true
				break
		await process_frame
	if not synced:
		push_error("LIVE_GEAR_FAIL: equip change not visible to other Godot client")
		a.disconnect_online(false)
		b.disconnect_online(false)
		quit(1)
		return
	print("LIVE_GEAR_PASS: equipped staff and armor update on remote frog without reconnection")
	a.disconnect_online(false)
	b.disconnect_online(false)
	quit(0)
