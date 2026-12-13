extends SceneTree
## Real authored builders and region registry, isolated from Main/game startup.
## Mock permissions and enemy callbacks; this is not actual player movement or combat.
const Stream=preload("res://scripts/region_stream.gd")
const Routes=preload("res://scripts/underroot/routes.gd")
const Life=preload("res://scripts/underroot/refuge_life.gd")

class MockHud extends Node:
	var access_motion: bool = true

class MockFoe extends Node3D:
	var alive: bool = true
	var target: Node = null

class MockGame extends Node:
	var hud: Node
	var refuge_shift: int = 0
	var refuge_shift_timer: float = 0.0
	var enemies: Array = []
	var target: Node = null
	var allowed: bool = true
	func underroot_region_allowed(_id: String) -> bool:
		return allowed
	func exterior_allowed(_id: String) -> bool:
		return false
	func windgrass_allowed() -> bool:
		return false
	func plains_allowed() -> bool:
		return false
	func spawn_deep_foes(id: String, group: Node3D) -> void:
		var foe := MockFoe.new()
		foe.set_meta("deep_foe", id)
		group.add_child(foe)
		enemies.append(foe)
		target = foe

class MockWorld extends Node3D:
	var game: Node
	var lamps: Array = []

var checks := 0
var failures := 0
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("GEOMETRY_FAIL " + label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	if not Routes.enabled():
		push_error("Required Underroot preview flags missing")
		quit(2)
		return
	var world := MockWorld.new()
	root.add_child(world)
	var game := MockGame.new()
	world.add_child(game)
	game.hud = MockHud.new()
	game.add_child(game.hud)
	world.game = game
	var stream := Stream.new()
	stream.setup(world)
	check(stream.registry.enable_underroot_preview(), "registered routes")
	var walk := ["underroot_landing", "underroot_refuge", "underroot_hushbell", "underroot_accord", "underroot_archive", "underroot_annex", "underroot_vault", "underroot_annex", "underroot_archive", "underroot_lumenwater", "underroot_refuge", "underroot_landing"]
	var tour_count := clampi(int(OS.get_environment("BELLROOT_QA_GEOMETRY_TOURS")), 1, 8) if OS.has_environment("BELLROOT_QA_GEOMETRY_TOURS") else 1
	var segment := walk.slice(1)
	for i in range(1, tour_count):
		walk.append_array(segment)
	var tour_nodes: int = -1
	var tour_orphans: int = -1
	var refuge_textures: Dictionary = {}
	var previous: String = ""
	var started := Time.get_ticks_msec()
	for id in walk:
		print("GEOMETRY_BEGIN ", id, " elapsed_ms=", Time.get_ticks_msec()-started)
		var old: Node = null
		var old_foe: Node = null
		if previous != "":
			old = stream.live[previous].root
			old_foe = game.target
			var port := Routes.arrival(previous, id)
			check(port.is_finite() and Routes.next_at(port) == id, "reciprocal source port " + id)
			var entry := Routes.arrival(id, previous)
			check(entry.is_finite() and stream.destination(entry) == id, "real arrival classification " + id)
		var begin := Time.get_ticks_msec()
		stream.update(Routes.CENTERS[id])
		check(stream.current == id and stream.live.size() == 1 and stream.live.has(id), "single resident " + id)
		if not stream.live.has(id):
			quit(1)
			return
		var group: Node3D = stream.live[id].root
		check(group.get_child_count() >= 2, "real built geometry " + id)
		check(game.enemies.size() == 1 and game.target == game.enemies[0], "actor ownership " + id)
		if id == "underroot_refuge":
			var residents := group.find_child("RefugeLife", true, false)
			check(is_instance_valid(residents), "resident group present")
			for person in Life.PEOPLE:
				var actor := residents.get_node("Resident_" + person)
				var sprite := actor.get_node("RegionalGarment") as Sprite3D
				var key := JSON.stringify(Life.CLOTHES[person])
				check(sprite.texture != null, "resident texture " + person)
				if refuge_textures.has(key):
					check(sprite.texture == refuge_textures[key], "immutable shared idle texture " + person)
				else:
					refuge_textures[key] = sprite.texture
				check(actor.get_meta("pose_cache").get("0:0") == sprite.texture, "resident pose initialized " + person)
			check(Life.idle_outfits.size() == refuge_textures.size() and refuge_textures.size() <= Life.PEOPLE.size(), "bounded authored idle outfits")
			if "--qa-refuge-animation-contract" in OS.get_cmdline_user_args():
				Life.update_shift(group, 0, 42.2, false)
				for person in Life.PEOPLE:
					var actor := residents.get_node("Resident_" + person) as Node3D
					var sprite := actor.get_node("RegionalGarment") as Sprite3D
					var key := JSON.stringify(Life.CLOTHES[person])
					check(actor.get_meta("pose_key") != "0:0" and sprite.texture != refuge_textures[key], "independent moving pose " + person)
					check(actor.position.is_equal_approx(Life.position_for(person, 0, 42.2)), "moving resident position " + person)
				Life.update_shift(group, 0, 0.0, false)
				for person in Life.PEOPLE:
					var actor := residents.get_node("Resident_" + person) as Node3D
					var sprite := actor.get_node("RegionalGarment") as Sprite3D
					var key := JSON.stringify(Life.CLOTHES[person])
					check(actor.get_meta("pose_key") == "0:0" and sprite.texture == refuge_textures[key], "shared idle restored " + person)
				check(Life.idle_outfits.size() == 5, "animation cannot grow idle cache")


		await process_frame
		await process_frame
		if previous != "":
			check(not is_instance_valid(old), "old root freed " + previous)
			check(not is_instance_valid(old_foe), "old mock foe freed " + previous)
		check(stream.loads-stream.unloads == 1, "balanced ownership " + id)
		print("GEOMETRY_END ", id, " wall_ms=", Time.get_ticks_msec()-begin, " nodes=", int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), " static_bytes=", int(Performance.get_monitor(Performance.MEMORY_STATIC)))
		if id == "underroot_landing" and previous != "":
			var nodes := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
			var orphans := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
			if tour_nodes < 0:
				tour_nodes = nodes
				tour_orphans = orphans
			else:
				check(nodes == tour_nodes, "same landing node count after revisit")
				check(orphans <= tour_orphans, "no additional orphan nodes after revisit")
			print("GEOMETRY_TOUR nodes=", nodes, " orphans=", orphans, " resources=", int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)), " static_bytes=", int(Performance.get_monitor(Performance.MEMORY_STATIC)))
		previous = id
	game.allowed = false
	stream.update(Routes.CENTERS[previous])
	await process_frame
	await process_frame
	check(stream.live.is_empty() and stream.current == "", "permission revocation evicts last root")
	check(game.enemies.is_empty() and game.target == null, "last actor released")
	check(world.lamps.is_empty(), "no retained lamps")
	check(stream.loads == stream.unloads, "all builds evicted")
	world.queue_free()
	await process_frame
	print("UNDERROOT_GEOMETRY_CONTRACT %d checks, %d failures; %d builds; elapsed_ms=%d" % [checks, failures, walk.size(), Time.get_ticks_msec()-started])
	quit(0 if failures == 0 else 1)
