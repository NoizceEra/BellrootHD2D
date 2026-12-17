extends SceneTree
const Rooms := preload("res://scripts/interiors.gd")
const Items := preload("res://scripts/items.gd")

class PlayerStub extends Node3D:
	pass
class SoundStub extends Node:
	func play(_id: String) -> void:
		pass
class StreamStub extends RefCounted:
	var live: Dictionary = {}
class RoomStreamStub extends RefCounted:
	func update(_p: Vector3) -> void:
		pass
	func ensure(_id: String) -> void:
		pass
	func refresh_home() -> void:
		pass
class WorldStub extends RefCounted:
	var region_stream := StreamStub.new()
	var room_stream := RoomStreamStub.new()
class GameStub extends Node:
	var player: Node3D
	var sfx: Node
	var world := WorldStub.new()
	var flags: Dictionary = {"chests": [], "bag": {}, "coins": 0}
	var save_count := 0
	var messages: Array[String] = []
	func save_game() -> void:
		save_count += 1
	func say(t: String) -> void:
		messages.append(t)
	func in_combat() -> bool:
		return false

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var game := GameStub.new()
	game.player = PlayerStub.new()
	game.sfx = SoundStub.new()
	root.add_child(game)
	game.add_child(game.player)
	game.add_child(game.sfx)
	for id in ["dewdrift", "kitefen", "driftglass"]:
		if not Rooms.FINDS.has(id):
			push_error("CLOUD_GATHER_FAIL: no loot mapping for "+id)
			quit(1)
			return
		var item: String = Rooms.FINDS[id][0]
		var previous := Items.count(game.flags, item)
		for n in 2:
			game.player.position = Rooms.gather_spot(id, n)
			if Rooms.action(game) != ["gather", id, n]:
				push_error("CLOUD_GATHER_FAIL: missing gather prompt "+id)
				quit(1)
				return
			if not Rooms.interact(game):
				push_error("CLOUD_GATHER_FAIL: couldn't gather "+id)
				quit(1)
				return
			if Items.count(game.flags, item) != previous + n + 1 or not game.flags.chests.has(Rooms.gather_key(id, n)):
				push_error("CLOUD_GATHER_FAIL: cache or item not persisted "+id)
				quit(1)
				return
			if Rooms.action(game) == ["gather", id, n]:
				push_error("CLOUD_GATHER_FAIL: cache reharvestable "+id)
				quit(1)
				return
		print("CLOUD_GATHER_PASS: two persistent one-time finds in "+id)
	if game.save_count != 6:
		push_error("CLOUD_GATHER_FAIL: expected six persisted discoveries")
		quit(1)
		return
	for key in ["cg_nursery", "cg_silks", "cg_routes", "cg_bellhouse", "cg_stargap"]:
		if not Items.QUESTS.has(key) or not Items.NPCS.has(Items.QUESTS[key].giver):
			push_error("CLOUD_GATHER_FAIL: missing quest giver for "+key)
			quit(1)
			return
	print("CLOUD_GATHER_PASS: five quest givers registered and six discoveries saved")
	for material_id in ["sky_dew", "kite_silk", "driftglass"]:
		var refinements: Array = Items.RECIPES.filter(func(r): return r[1] == material_id)
		if refinements.size() != 1:
			push_error("CLOUD_GATHER_FAIL: missing renewable refinement for " + material_id)
			quit(1)
			return
		var recipe: Array = refinements[0]
		var supplies := {"bag": {}, "coins": 500}
		for ingredient in recipe[3]:
			Items.add(supplies, ingredient, int(recipe[3][ingredient]))
		if not Items.craft(supplies, recipe) or Items.count(supplies, material_id) != recipe[2]:
			push_error("CLOUD_GATHER_FAIL: refinement not craftable for " + material_id)
			quit(1)
			return
		print("CLOUD_GATHER_PASS: renewable refinement for " + material_id)
	quit(0)
