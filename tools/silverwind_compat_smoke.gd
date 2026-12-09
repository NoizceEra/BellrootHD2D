extends SceneTree
const Shared=preload("res://scripts/world_presence.gd")
class TestGame extends Node:
	var player:=CharacterBody3D.new()
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var game:=TestGame.new()
	root.add_child(game)
	game.add_child(game.player)
	var world:=Shared.new()
	world.game=game
	game.add_child(world)
	world.set_process(false)
	game.player.global_position=Vector3(124,0,-174)
	world.joined_map="cloudgrove"
	if world._map_id()!="cloudgrove":
		quit(1)
		return
	world._receive({"type":"welcome","map":"cloudgrove","id":"old","movement_protocol":"input_v1","features":[],"spawn":{"x":30,"z":-155}})
	if world.connected or not world.regional_suspended or world._map_id()!="" or game.player.global_position!=Vector3(124,0,-174):
		push_error("Old backend pulled player off Silverwind")
		quit(1)
		return
	game.player.global_position=Vector3(108,0,-174)
	if world._map_id()!="cloudgrove":
		quit(1)
		return
	world.silverwind_support=1
	game.player.global_position=Vector3(124,0,-174)
	if world._map_id()!="cloudgrove":
		quit(1)
		return
	print("SILVERWIND_COMPAT_PASS")
	game.queue_free()
	await process_frame
	quit(0)
