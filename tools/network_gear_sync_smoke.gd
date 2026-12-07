extends SceneTree
## Verifies the equipped look is transmitted to other network players.
class EquippedPlayer extends CharacterBody3D:
	var class_id := "bellstaff"
	func look_id() -> String:
		return "look:boughwarden.boughcap.staff4"

class FakeGame extends Node:
	var player: EquippedPlayer
	var hud: Node

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var online_script: GDScript = load("res://scripts/online.gd")
	if online_script == null:
		push_error("SYNC_GEAR_FAIL: could not load networking code")
		quit(1)
		return
	var game := FakeGame.new()
	game.player = EquippedPlayer.new()
	root.add_child(game)
	game.add_child(game.player)
	var a: Variant = online_script.new()
	var b: Variant = online_script.new()
	a.game = game
	a.room = "gear-sync-smoke"
	b.room = "gear-sync-smoke"
	a.process_mode = Node.PROCESS_MODE_ALWAYS
	b.process_mode = Node.PROCESS_MODE_ALWAYS
	root.add_child(a)
	root.add_child(b)
	if a._equipped_look() != "look:boughwarden.boughcap.staff4":
		push_error("SYNC_GEAR_FAIL: player equipment did not serialize")
		quit(1)
		return
	a.toggle()
	b.toggle()
	var until := Time.get_ticks_msec() + 9500
	while Time.get_ticks_msec() < until:
		if a.connected and b.connected and a.players.size() == 2 and b.players.size() == 2 and b.ghosts.has(a.peer_id):
			if str(b.players[a.peer_id].get("look", "")) != "look:boughwarden.boughcap.staff4":
				push_error("SYNC_GEAR_FAIL: server did not replicate Boughwarden weapon")
				quit(1)
				return
			var other: Node3D = b.ghosts[a.peer_id]
			if other.look_id != "look:boughwarden.boughcap.staff4":
				push_error("SYNC_GEAR_FAIL: remote frog ignores equipped look")
				quit(1)
				return
			if other.sprite.texture == null or other.sprite.texture.get_width() != 80:
				push_error("SYNC_GEAR_FAIL: missing composite sprite texture")
				quit(1)
				return
			print("SYNC_GEAR_PASS: equipped Boughwarden staff and armor transmitted and rendered on remote frog")
			a.disconnect_online(false)
			b.disconnect_online(false)
			quit(0)
			return
		await process_frame
	push_error("SYNC_GEAR_FAIL: two clients did not synchronize")
	a.disconnect_online(false)
	b.disconnect_online(false)
	quit(1)
