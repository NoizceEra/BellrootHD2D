extends SceneTree
## Exercise the live-session isolation boundary with a fake solo player.
## No Bellroot save files or quest flags are opened.
class FakePlayer extends CharacterBody3D:
	var class_id := "bellstaff"
class FakeGame extends Node:
	var player: CharacterBody3D
	var hud: Node

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var game := FakeGame.new()
	var p := FakePlayer.new()
	game.player = p
	root.add_child(game)
	game.add_child(p)
	p.set_physics_process(true)
	var net_script: GDScript = load("res://scripts/online.gd")
	var net: Variant = net_script.new()
	net.game = game
	net.process_mode = Node.PROCESS_MODE_ALWAYS
	net.room = "lifecycle-smoke"
	root.add_child(net)
	var original_pause: bool = paused
	net.toggle()
	var until := Time.get_ticks_msec() + 9000
	while Time.get_ticks_msec() < until:
		if net.connected and net.players.has(net.peer_id):
			if not paused or p.visible or p.is_physics_processing():
				push_error("LIFECYCLE_SMOKE_FAIL: solo player was not frozen and hidden")
				net.disconnect_online(false)
				quit(1)
				return
			print("LIFECYCLE_SMOKE_PASS: online session freezes isolated solo gameplay")
			var f9 := InputEventKey.new()
			f9.pressed = true
			f9.physical_keycode = KEY_F9
			Input.parse_input_event(f9)
			await process_frame
			if not net.chat_typing():
				push_error("LIFECYCLE_SMOKE_FAIL: F9 chat hotkey did not work while solo simulation paused")
				net.disconnect_online(false)
				quit(1)
				return
			print("LIFECYCLE_SMOKE_PASS: F9 chat works during paused online preview")
			net.close_chat()
			net.disconnect_online(false)
			if paused != original_pause or not p.visible or not p.is_physics_processing() or net.connected:
				push_error("LIFECYCLE_SMOKE_FAIL: solo state not restored on disconnect")
				quit(1)
				return
			print("LIFECYCLE_SMOKE_PASS: offline player and pause state restored")
			quit(0)
			return
		await process_frame
	push_error("LIFECYCLE_SMOKE_FAIL: no live server connection")
	net.disconnect_online(false)
	quit(1)
