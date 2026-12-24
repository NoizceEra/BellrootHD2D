extends SceneTree
## Every chapter and witness region has a side quest that can be finished on
## foot: each step can be walked to from the region's way in, shows its own
## prompt there, and whoever speaks can be seen beside it.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script
## res://tools/side_quest_coverage_smoke.gd -- --qa-underroot-charter
## --qa-underroot-routes --qa-great-plains
const Main = preload("res://main.tscn")
const T = preload("res://scripts/side_tales.gd")
const Nine = preload("res://scripts/side_nine_days.gd")
const Items = preload("res://scripts/items.gd")
const Routes = preload("res://scripts/underroot/routes.gd")
const Cloud = preload("res://scripts/cloudgrove.gd")
const REGIONS := ["Chimecross", "Willowmere", "Cloudgrove", "Lebellia", "Underroot", "Great Plains",
	"Amber Fields", "Glasswater Shore", "Emberdeep", "Starfall Heights", "Silent Root"]
const STEP := 0.7
var checks := 0
var failures := 0
var g

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _solid(at: Vector3) -> bool:
	var shape := SphereShape3D.new()
	shape.radius = 0.3
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform = Transform3D(Basis(), at + Vector3(0, 0.6, 0))
	if Cloud.holds(at) and not Cloud.walkable(at.x, at.z):
		return true
	for hit in g.player.get_world_3d().direct_space_state.intersect_shape(query, 4):
		if hit.collider is StaticBody3D:
			return true
	return false

## Breadth-first walk over open ground, ending within reach of the goal.
func _walkable(from: Vector3, to: Vector3) -> bool:
	var low := Vector2(minf(from.x, to.x), minf(from.z, to.z)) - Vector2(35, 35)
	var high := Vector2(maxf(from.x, to.x), maxf(from.z, to.z)) + Vector2(35, 35)
	var seen := {Vector2i.ZERO: true}
	var queue: Array[Vector2i] = [Vector2i.ZERO]
	var head := 0
	while head < queue.size():
		var cell := queue[head]
		head += 1
		var at := from + Vector3(cell.x * STEP, 0, cell.y * STEP)
		if Vector2(at.x - to.x, at.z - to.z).length() <= 1.2:
			return true
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var next: Vector2i = cell + d
			if seen.has(next):
				continue
			seen[next] = true
			var p := from + Vector3(next.x * STEP, 0, next.y * STEP)
			if p.x < low.x or p.x > high.x or p.z < low.y or p.z > high.y or _solid(p):
				continue
			queue.append(next)
	return false

func _go(at: Vector3) -> void:
	g.dungeon._move(at)
	if Routes.at(at) != "":
		g.world.region_stream.ensure(Routes.at(at))
	for i in 3:
		await physics_frame
	# A district still streaming in holds input, as it does in play.
	for i in 600:
		g.hud.close_menus()
		g.hud.dialog_panel.hide()
		# Skip a district arrival film, as a player can.
		if is_instance_valid(g.world.arrival) and g.world.arrival.locked():
			g.world.arrival.finish()
		if not g.input_locked():
			break
		await physics_frame
	g.hud.close_menus()
	g.hud.dialog_panel.hide()

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	g = main.game
	g.save_path = folder.path_join("underroot-wave03.json")
	g.new_game("bellstaff")
	g.started = true
	g.process_mode = Node.PROCESS_MODE_DISABLED
	await process_frame
	var regions := {"Lebellia": true}
	for q in T.QUESTS:
		regions[q.region] = true
	for region in REGIONS:
		check(regions.has(region), "a side quest in " + region)
	# Unlock flags must be ones ordinary play writes.
	var source := ""
	for path in ["willowmere_main", "cloudgrove_seal_wayfinder", "lebellia_underroot_lift", "plains_bridge_defence",
			"witness_amber_glasswater", "witness_ember_star_silent"]:
		source += FileAccess.get_file_as_string("res://scripts/%s.gd" % path)
	for q in T.QUESTS:
		for key in q.needs:
			check(source.contains("\"%s\"" % key), "%s unlock is written by play: %s" % [q.id, key])
	g.flags.quests["m24_lantern"] = {"n": 1, "done": true}
	for q in T.QUESTS:
		g.flags.chests.append_array(q.needs)
	g.flags.testimonies = ["lebellia_charter", "lebellia_council", "lebellia_records"]
	g.flags.chests.append(Nine.Petition.HEARD)
	g.flags.underroot_charter = {"schema": "underroot-charter-v1", "accepted": true}
	check(g.save_game(), "fixture save")
	g.world.region_stream.registry.enable_underroot_preview()
	# The way in for each region: where ordinary travel or the story puts you.
	var ways := {"Chimecross": g.WAYSTONES.Chimecross, "Willowmere": Vector3(-113.2, 0, -69.5), "Cloudgrove": Cloud.landing(),
		"Underroot": Vector3(742, 0, 408), "Great Plains": Vector3(1286, 0, 398)}
	for name in ["Amber Fields", "Glasswater Shore", "Emberdeep", "Starfall Heights"]:
		ways[name] = g.WAYSTONES[name]
	ways["Silent Root"] = g.WAYSTONES["The Silent Root"]
	for q in T.QUESTS:
		var from: Vector3 = ways[q.region]
		for i in q.steps.size():
			var at: Vector3 = q.steps[i][0]
			await _go(at)
			g.sfx.stop_all() if g.sfx.has_method("stop_all") else null
			check(_walkable(from, at), "%s step %d walkable from %s to %s" % [q.id, i + 1, from, at])
			check(T.prompt(g) != "" and g.nearby_prompt() == T.prompt(g), "%s step %d prompt: %s" % [q.id, i + 1, g.nearby_prompt()])
			var speaker: String = q.steps[i][2]
			var gap := INF
			for id in Items.NPCS:
				var named: String = Items.NPCS[id].name
				if (speaker == named or speaker.begins_with(named + ",")) and Items.NPCS[id].sheet != "":
					gap = minf(gap, at.distance_to(g.town.npc_position(id)))
			if gap != INF:
				check(gap <= 4.0, "%s step %d: %s stands %.1f m away" % [q.id, i + 1, speaker, gap])
				check(gap > 1.6, "%s step %d leaves %s free to talk to" % [q.id, i + 1, speaker])
			if q.get("figures", {}).has(speaker):
				var figure: Node = g.world.get_node_or_null("SideTales/Figure_" + speaker.validate_node_name())
				check(figure != null, "%s step %d: %s can be seen" % [q.id, i + 1, speaker])
			from = at
			g.interact()
			check(T.stage(g.flags, q) == i + 1, "%s step %d taken" % [q.id, i + 1])
			g.hud.dialog_panel.hide()
		check(T.done(g.flags, q), q.id + " finished")
	from_nine = ways.get("Lebellia", Nine.TALLA_AT + Vector3(0, 0, 3))
	for spot in [Nine.TALLA_AT, Nine.WAYBILL_AT, Nine.GATELOG_AT, Nine.TALLA_AT]:
		await _go(spot)
		check(_walkable(from_nine, spot), "nine days walkable from %s to %s" % [from_nine, spot])
		check(Nine.prompt(g) != "" and g.nearby_prompt() == Nine.prompt(g), "nine days prompt at %s stage %s: [%s] [%s]" % [spot, Nine.stage(g.flags), Nine.prompt(g), g.nearby_prompt()])
		g.interact()
		g.hud.dialog_panel.hide()
		from_nine = spot
	check(Nine.done(g.flags), "nine days finished")
	check(g.load_game() and T.done_count(g.flags) == T.QUESTS.size() and Nine.done(g.flags), "all survives reload")
	print("side quest coverage smoke: %d checks, failures: %d" % [checks, failures])
	quit(1 if failures else 0)

var from_nine := Vector3.ZERO
