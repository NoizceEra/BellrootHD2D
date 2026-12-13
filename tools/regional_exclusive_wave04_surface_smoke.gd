extends SceneTree
const Profiles := preload("res://scripts/region_exclusive_wave04_surface.gd")
const Previous := preload("res://scripts/region_exclusive_surface.gd")
const Wave3 := preload("res://scripts/region_exclusive_wave03_surface.gd")
const Cloud := preload("res://scripts/cloudgrove.gd")
const Fen := preload("res://scripts/willowmere_fen.gd")
const Data := preload("res://scripts/data.gd")
const STEP := 0.25
const CARDINAL := [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]
var passes := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, note: String) -> void:
	if ok:
		passes += 1
		print("SURFACE PASS ", note)
	else:
		failures += 1
		push_error("SURFACE FAIL " + note)

func around(player: CharacterBody3D, at: Vector3) -> int:
	var free := 0
	for dir in CARDINAL:
		if not player.test_move(Transform3D(player.global_basis, at), dir * 0.35):
			free += 1
	return free

func on_ground(id: String, p: Vector3) -> bool:
	if id == "thundercomb_roc":
		return Cloud.walkable(p.x, p.z)
	if id == "cobblepeck":
		return Rect2(-22.7, 14.35, 17.1, 9.85).has_point(Vector2(p.x,p.z))
	var local := p - Fen.CENTRE
	return absf(local.x) < 23.6 and absf(local.z) < 20.6

# The traversal probe uses actual collision queries and then moves the live
# player along the found route. It is not the encounter/combat smoke.
func walk_to(player: CharacterBody3D, id: String, p: Dictionary) -> bool:
	var start: Vector3 = player.global_position
	# Stop just short of the monster's encounter anchor.
	var target: Vector3 = p.home + (start - p.home).normalized() * 1.45
	var goal := Vector2i(roundi((target.x - start.x) / STEP), roundi((target.z - start.z) / STEP))
	var steps := [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
	var q: Array[Vector2i] = [Vector2i.ZERO]
	var parent := {Vector2i.ZERO: Vector2i.ZERO}
	var i := 0
	while i < q.size() and not parent.has(goal):
		var v := q[i]
		i += 1
		for offset in steps:
			var nxt: Vector2i = v + offset
			if parent.has(nxt):
				continue
			var a := start + Vector3(v.x, 0, v.y) * STEP
			var b := start + Vector3(nxt.x, 0, nxt.y) * STEP
			if b.distance_to(start) > 15.0 or not on_ground(id, b):
				continue
			if player.test_move(Transform3D(player.global_basis, a), b - a):
				continue
			parent[nxt] = v
			q.append(nxt)
	if not parent.has(goal):
		print("SURFACE ROUTE ", id, " visited ", q.size(), " without reaching ", target)
		return false
	var path: Array[Vector2i] = []
	var cursor := goal
	while cursor != Vector2i.ZERO:
		path.push_front(cursor)
		cursor = parent[cursor]
	for v in path:
		var at := start + Vector3(v.x, 0, v.y) * STEP
		var obstacle := player.move_and_collide(at - player.global_position)
		if obstacle != null or player.global_position.distance_to(at) > 0.08:
			return false
	print("SURFACE ROUTE ", id, " walked ", path.size() * STEP, " units; final ", player.global_position)
	return player.global_position.distance_to(p.home) < p.aggro and p.pocket.has_point(Vector2(player.position.x, player.position.z))

func _run() -> void:
	var dir := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if not DirAccess.dir_exists_absolute(dir) or not OS.get_environment("BELLROOT_WORLD_URL").is_empty():
		push_error("Use an existing scratch directory with no shared endpoint")
		quit(1)
		return
	var world: Node = load("res://main.tscn").instantiate()
	root.add_child(world)
	await process_frame
	if world.get_script() == null:
		push_error("Could not load native Bellroot. Import the project first.")
		quit(1)
		return
	var game: Node = world.game
	game.save_path = dir.path_join("exclusive_wave04_surface_qa.json")
	game.new_game("bellstaff")
	var player: CharacterBody3D = game.player
	player.set_physics_process(false)
	var marks := {
		"cobblepeck": [Vector3(0.6,0,1.8), Vector3(2.8,0,-1.4), Vector3(-8.1,0,14.0), Vector3(-8.1,0,19.0), Vector3(-16,0,12)],
		"thundercomb_roc": [Cloud.landing(), Cloud.CENTRE, Cloud.CENTRE + Vector3(27, 0, -49.3), Cloud.CENTRE + Vector3(29,0,-72)],
		"lilyglass_lurker": [Fen.landing(), Fen.STATION, Fen.SHARED_DOCK, Fen.CENTRE + Vector3(8, 0, 14), Fen.CENTRE + Fen.SLUICES.east, Fen.CENTRE + Fen.CHOICES.share, Fen.CENTRE + Vector3(0, 0, -17)]
	}
	for id in Profiles.PROFILES:
		var p: Dictionary = Profiles.PROFILES[id]
		var home: Vector3 = p.home
		var start: Vector3 = p.start
		var pocket: Rect2 = p.pocket
		player.global_position = start
		if p.has("stream"):
			world.region_stream.ensure(p.stream)
		for foe in game.enemies:
			foe.set_physics_process(false)
		await physics_frame
		await physics_frame
		if p.has("stream"):
			check(world.region_stream.destination(start) == p.stream and world.region_stream.live.has(p.stream), id + " loads the precise native region")
		else:
			check(world.region_stream.destination(start).is_empty(), id + " is in the resident overworld")
		check(game.zone_at(home) == p.zone and game.zone_at(start) == p.zone, id + " is registered to the expected map zone")
		check(on_ground(id, home) and on_ground(id, start) and around(player, home) >= 3 and around(player, start) >= 2, id + " home and approach are clear, on the ground")
		check(not pocket.has_point(Vector2(start.x, start.z)) and start.distance_to(home) > p.aggro, id + " preview approaches outside its aggro")
		var interior_ground := true
		# A visible pocket must not strand a sidestep on a sky edge or fen rail.
		for vx in [0.25, 0.5, 0.75]:
			for vz in [0.25, 0.5, 0.75]:
				var at := pocket.position + Vector2(pocket.size.x * vx, pocket.size.y * vz)
				interior_ground = interior_ground and on_ground(id, Vector3(at.x, 0.0, at.y))
		check(interior_ground, id + " affords sidesteps on sampled authored terrain")
		var clear := true
		for m in marks[id]:
			clear = clear and not pocket.has_point(Vector2(m.x, m.z)) and m.distance_to(home) > p.radius
		check(clear, id + " keeps civic, bridge and quest marks outside both pocket and direct attack reach")
		var separate := true
		for earlier in Previous.PROFILES.values() + Wave3.PROFILES.values():
			separate = separate and not pocket.intersects(earlier.pocket)
		if id == "cobblepeck":
			separate = separate and not pocket.intersects(Rect2(-4.5, -23.8, 8.6, 4.3))
		if id == "thundercomb_roc":
			for bridge in Cloud.BRIDGES:
				var world_bridge := Rect2(bridge.position + Vector2(Cloud.CENTRE.x, Cloud.CENTRE.z), bridge.size)
				separate = separate and not pocket.intersects(world_bridge)
		check(separate, id + " never overlaps prior pilot pockets or any sky bridge")
		check(pocket.has_point(Vector2(home.x, home.z)) and Data.COLORS.has(p.element) and Data.COLORS.has(p.weak) and p.aggro <= p.radius and p.windup >= 1.25, id + " has valid elemental and pocket metadata")
		var entered := walk_to(player, id, p)
		check(entered, id + " is reachable through the native collision geometry")
		var current := player.global_position
		var bearing := (current - home).normalized()
		var flank := Vector3(-bearing.z, 0, bearing.x) * 0.8
		var both_flanks_clear := entered
		for side in [-1.0, 1.0]:
			var destination := current + flank * float(side)
			both_flanks_clear = both_flanks_clear and pocket.has_point(Vector2(destination.x, destination.z)) and on_ground(id, destination)
			both_flanks_clear = both_flanks_clear and not player.test_move(player.global_transform, flank * float(side))
		check(both_flanks_clear, id + " gives the approaching player two solid lateral escape lanes")
	print("SURFACE RESULT ", passes, " PASS / ", failures, " FAIL")
	quit(int(failures != 0))
