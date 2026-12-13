extends SceneTree
## Fast native contract for streaming authorization, without loading Main.
## Uses the actual RegionStream update/discard/ensure methods, with mock gate state
## and a stubbed position-to-region lookup. No gameplay or soak claims.
const Exterior = preload("res://scripts/underroot/exterior_story.gd")
const Routes = preload("res://scripts/underroot/routes.gd")

class GateGame extends Node:
	var allowed: bool = true
	var calls: int = 0
	func exterior_allowed(_id: String) -> bool:
		calls += 1
		return allowed
	func windgrass_allowed() -> bool:
		calls += 1
		return allowed
	func plains_allowed() -> bool:
		calls += 1
		return allowed
	func underroot_region_allowed(_id: String) -> bool:
		calls += 1
		return allowed

class GateWorld extends Node3D:
	var game: Node
	var lamps: Array = []

class ProbeStream extends "res://scripts/region_stream.gd":
	var next_id: String = ""
	func destination(_pos: Vector3) -> String:
		return next_id

var checks: int = 0
var failures: int = 0
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func seed_resident(stream: ProbeStream, world: GateWorld, id: String) -> void:
	var group := Node3D.new()
	world.add_child(group)
	var lamp := Node3D.new()
	group.add_child(lamp)
	world.lamps.append(lamp)
	stream.live[id] = {"root": group, "lamps": [lamp]}

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var world := GateWorld.new()
	root.add_child(world)
	var game := GateGame.new()
	world.add_child(game)
	world.game = game
	var stream := ProbeStream.new()
	stream.setup(world)
	var gates: Array = Exterior.ids().duplicate()
	gates.append_array(["great_plains_windgrass", "great_plains_frontier"])
	gates.append_array(Routes.IDS)
	check(not gates.is_empty(), "authored gated regions present")
	for eager_mode in [false, true]:
		stream.eager = eager_mode
		for id in gates:
			game.allowed = true
			game.calls = 0
			seed_resident(stream, world, id)
			stream.current = id
			stream.next_id = id
			stream.update(Vector3.ZERO)
			check(stream.live.has(id), "allowed resident retained " + id)
			check(game.calls == 1, "one resident decision " + id)
			game.allowed = false
			game.calls = 0
			var before := stream.unloads
			stream.update(Vector3.ZERO)
			check(not stream.live.has(id), "revoked resident evicted " + id)
			check(stream.current == "", "revoked destination cleared " + id)
			check(stream.unloads == before + 1, "one unload " + id)
			check(world.lamps.is_empty(), "lamp ownership cleared " + id)
			check(game.calls == 1, "one revoked decision " + id)
			stream.ensure(id)
			check(not stream.live.has(id), "direct ensure cannot bypass denial " + id)
			await process_frame
		# Check all stale gated residents even when another region stays current.
		game.allowed = false
		for id in gates:
			seed_resident(stream, world, id)
		seed_resident(stream, world, "cloudgrove")
		stream.current = "cloudgrove"
		stream.next_id = "cloudgrove"
		game.calls = 0
		stream.update(Vector3.ZERO)
		check(stream.live.size() == 1 and stream.live.has("cloudgrove"), "stale gates removed")
		check(game.calls == gates.size(), "each stale gate checked once")
		check(world.lamps.size() == 1, "only ungated lamp remains")
		stream._discard("cloudgrove")
		stream.current = ""
		await process_frame
	# A missing game object cannot grant permission.
	world.game = null
	for id in gates:
		seed_resident(stream, world, id)
		stream.current = id
		stream.next_id = id
		stream.update(Vector3.ZERO)
		check(stream.live.is_empty() and world.lamps.is_empty(), "missing game denies " + id)
		await process_frame
	# Ungated residency stays valid even without a game object.
	seed_resident(stream, world, "cloudgrove")
	stream.current = "cloudgrove"
	stream.next_id = "cloudgrove"
	stream.update(Vector3.ZERO)
	check(stream.live.has("cloudgrove"), "ungated region remains without game")
	check(world.lamps.size() == 1, "ungated lamp retained")
	# A denied destination that has never been resident must not be built.
	for id in gates:
		stream.next_id = id
		stream.update(Vector3.ZERO)
		check(not stream.live.has(id) and stream.current == "", "nonresident denied " + id)
		await process_frame
	if stream.live.has("cloudgrove"):
		stream._discard("cloudgrove")
	world.queue_free()
	await process_frame
	print("REGION_GATE_CONTRACT %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)
