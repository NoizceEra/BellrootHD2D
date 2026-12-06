extends SceneTree
class StarterPlayer extends CharacterBody3D:
	var class_id := "bellstaff"
	func look_id() -> String:
		return "bellstaff"
	func weapon_item() -> String:
		return "w_staff0"
	func armour_item() -> String:
		return "a_light0"

class GameStub extends Node:
	var player: StarterPlayer
	var hud: Node

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var script: GDScript = load("res://scripts/online.gd")
	var game := GameStub.new()
	game.player = StarterPlayer.new()
	root.add_child(game)
	game.add_child(game.player)
	var net: Variant = script.new()
	net.game = game
	root.add_child(net)
	var look: String = net._equipped_look()
	if look != "look:robe0.hood.staff0":
		push_error("GEAR_DEFAULT_FAIL: starter look mismatch: " + look)
		quit(1)
		return
	print("GEAR_DEFAULT_PASS: starter gear has visible staff and hood")
	quit(0)
