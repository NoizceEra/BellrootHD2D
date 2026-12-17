extends SceneTree
const CloudRealm := preload("res://scripts/cloudgrove.gd")
const Rooms := preload("res://scripts/interiors.gd")
class Walker extends Node3D:
	pass
class GameStub extends Node:
	var player: Node3D
	var flags: Dictionary = {"chests": []}
	var world: Dictionary = {"region_stream":{"live":{}}}

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var game := GameStub.new()
	game.player = Walker.new()
	root.add_child(game)
	game.add_child(game.player)
	var landmarks := [
		Vector2(0, 32), Vector2(0, -49), Vector2(72, -5),
		Vector2(-50, -28), Vector2(-50, -6), Vector2(50, -6)
	]
	var bridges := [Vector2(0, 23), Vector2(0, -38), Vector2(61, -4), Vector2(-50, -17)]
	for loc in landmarks + bridges:
		if not CloudRealm.walkable(CloudRealm.CENTRE.x + loc.x, CloudRealm.CENTRE.z + loc.y):
			push_error("CLOUD_WORLD_FAIL: disconnected Cloudgrove land at %s" % str(loc))
			quit(1)
			return
	print("CLOUD_WORLD_PASS: four expanded areas and bridges are traversable")
	for id in ["dewdrift", "cloudbell", "kitefen", "zephyr", "driftglass"]:
		var door: Vector3 = Rooms.LIST[id].door
		if not CloudRealm.walkable(door.x, door.z + 0.4):
			push_error("CLOUD_WORLD_FAIL: unreachable door for " + id)
			quit(1)
			return
		game.player.position = door + Vector3(0, 0, 0.4)
		if Rooms.action(game) != ["enter", id]:
			push_error("CLOUD_WORLD_FAIL: no enter interaction for " + id)
			quit(1)
			return
		game.player.position = Rooms.inspect_spot(id)
		# Academy rooms route the local lore spot to their research action (same rule as scripts/tests.gd).
		var lore_action: String = "academy_mastery_record" if id in Rooms.Orders.SOURCES else ("academy_research" if id in Rooms.Dissertation.SOURCES else "inspect")
		if Rooms.at(game.player.position) != id or Rooms.action(game) != [lore_action, id]:
			push_error("CLOUD_WORLD_FAIL: lore records cannot be inspected for " + id)
			quit(1)
			return
		print("CLOUD_WORLD_PASS: enterable room and readable records " + id)
	# The old open-sky probe at (84,-4) now belongs to the Silverwind bridge.
	if not CloudRealm.walkable(CloudRealm.CENTRE.x + 84, CloudRealm.CENTRE.z - 4):
		push_error("CLOUD_WORLD_FAIL: Silverwind bridge disconnected")
		quit(1)
		return
	if CloudRealm.walkable(CloudRealm.CENTRE.x + 84, CloudRealm.CENTRE.z + 4):
		push_error("CLOUD_WORLD_FAIL: east outer edge became walkable")
		quit(1)
		return
	print("CLOUD_WORLD_PASS: open sky remains impassable")
	quit(0)
