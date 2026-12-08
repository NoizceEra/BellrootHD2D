extends SceneTree
## A dropped connection must re-attach to the same server seat without rebuilding the scene,
## losing the avatar, or re-pausing the solo game. Needs the local server (see run_multiplayer_local.ps1).
class FakePlayer extends CharacterBody3D:
	var class_id := "bellstaff"
class FakeGame extends Node:
	var player: CharacterBody3D
	var hud: Node

func _initialize() -> void:
	call_deferred("_run")

func _fail(reason: String, net: Variant = null) -> void:
	push_error("RESUME_SMOKE_FAIL: " + reason)
	if net != null:
		net.disconnect_online(false)
	quit(1)

func _run() -> void:
	var game := FakeGame.new()
	var p := FakePlayer.new()
	game.player = p
	root.add_child(game)
	game.add_child(p)
	var net: Variant = load("res://scripts/online.gd").new()
	net.game = game
	net.process_mode = Node.PROCESS_MODE_ALWAYS
	net.room = "resume-smoke"
	root.add_child(net)
	net.toggle()
	var until := Time.get_ticks_msec() + 9000
	while Time.get_ticks_msec() < until and not (net.connected and net.players.has(net.peer_id)):
		await process_frame
	if not (net.connected and net.players.has(net.peer_id)):
		return _fail("no live server connection", net)
	if str(net.resume_token).is_empty():
		return _fail("welcome carried no resume token", net)
	var seat: String = net.peer_id
	var cell: Node = net.cell_root
	var panel: Node = net.status_panel
	# Abnormal close (not 1000): the server must hold the seat rather than free it.
	net.socket.close(4000, "smoke drop")
	until = Time.get_ticks_msec() + 3000
	while Time.get_ticks_msec() < until and not net.reconnecting:
		await process_frame
	if not net.reconnecting:
		return _fail("client did not start reconnecting after the drop", net)
	if not paused or p.visible:
		return _fail("solo game was released during a reconnect", net)
	print("RESUME_SMOKE_PASS: drop detected, reconnecting with the solo game still paused")
	until = Time.get_ticks_msec() + 15000
	while Time.get_ticks_msec() < until and not (net.connected and not net.reconnecting):
		await process_frame
	if not net.connected or net.reconnecting:
		return _fail("never reconnected", net)
	if net.peer_id != seat:
		return _fail("reconnected into a different seat", net)
	if net.cell_root != cell or net.status_panel != panel:
		return _fail("scene was rebuilt on resume", net)
	# A snapshot must arrive on the new socket and still contain us.
	until = Time.get_ticks_msec() + 4000
	var base: int = net.authoritative_tick
	while Time.get_ticks_msec() < until and net.authoritative_tick <= base:
		await process_frame
	if not net.players.has(seat):
		return _fail("seat missing from post-resume snapshots", net)
	print("RESUME_SMOKE_PASS: same seat, same scene, snapshots flowing after resume")
	net.disconnect_online(false)
	if net.reconnecting or not str(net.resume_token).is_empty():
		return _fail("leaving did not clear resume state")
	print("RESUME_SMOKE_PASS: leaving clears the resume token")
	quit(0)
