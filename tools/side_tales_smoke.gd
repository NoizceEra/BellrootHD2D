extends SceneTree
## Optional side quests: each unlocks only when it should, its prompt wins at
## its spot, pays its reward exactly once, survives save/load and leaves a town
## change. A failed save gives nothing. Old saves are unaffected.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script
## res://tools/side_tales_smoke.gd -- --qa-underroot-charter
## --qa-underroot-routes --qa-great-plains
const Main = preload("res://main.tscn")
const T = preload("res://scripts/side_tales.gd")
const Items = preload("res://scripts/items.gd")
const Routes = preload("res://scripts/underroot/routes.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _solid(g: Node, at: Vector3) -> bool:
	var shape := SphereShape3D.new()
	shape.radius = 0.45
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform = Transform3D(Basis(), at + Vector3(0, 0.6, 0))
	return g.player.get_world_3d().direct_space_state.intersect_shape(query, 4).any(func(h): return h.collider is StaticBody3D)

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("underroot-wave03.json")
	g.new_game("bellstaff")
	g.started = true
	g.process_mode = Node.PROCESS_MODE_DISABLED
	await process_frame
	check(T.journal_lines(g.flags).is_empty(), "nothing offered on a new game")
	check(g.world.get_node_or_null("SideTales") != null, "marker root built")
	var chart: Control = load("res://scripts/minimap.gd").new()
	chart.game = g
	check(chart.side_marks().is_empty(), "no side marks on a new game")
	g.flags.quests["m24_lantern"] = {"n": 1, "done": true}
	check(T.QUESTS[0].steps[0][0] in chart.side_marks(), "map marks the open side quest's next step")
	g.flags.quests.erase("m24_lantern")
	for q in T.QUESTS:
		check(not T.unlocked(g.flags, q), q.id + " locked at start")
		for item in q.reward:
			check(Items.ITEMS.has(item), q.id + " reward exists: " + item)
	g.flags.quests["m24_lantern"] = {"n": 1, "done": true}
	for q in T.QUESTS:
		g.flags.chests.append_array(q.needs)
	g.flags.testimonies = ["lebellia_charter", "lebellia_council", "lebellia_records"]
	g.flags.underroot_charter = {"schema": "underroot-charter-v1", "accepted": true}
	check(g.save_game(), "fixture save")
	g.world.region_stream.registry.enable_underroot_preview()
	check(T.journal_lines(g.flags).size() == T.QUESTS.size(), "all listed in the journal")
	for q in T.QUESTS:
		for i in q.steps.size():
			var at: Vector3 = q.steps[i][0]
			g.dungeon._move(at)
			if Routes.at(at) != "":
				g.world.region_stream.ensure(Routes.at(at))
			await physics_frame
			g.hud.close_menus()
			g.hud.dialog_panel.hide()
			var wanted: String = T.prompt(g)
			check(wanted != "" and g.nearby_prompt() == wanted, "%s %d prompt: %s / %s" % [q.id, i, wanted, g.nearby_prompt()])
			var before := {}
			for item in q.reward:
				before[item] = int(g.flags.bag.get(item, 0))
			if i == 0:
				DirAccess.make_dir_absolute(g.save_path + ".tmp")
				T.interact(g)
				check(T.stage(g.flags, q) == 0, q.id + " failed save keeps nothing")
				DirAccess.remove_absolute(g.save_path + ".tmp")
			g.interact()
			check(T.stage(g.flags, q) == i + 1, "%s step %d taken" % [q.id, i])
			g.hud.dialog_panel.hide()
			if i == q.steps.size() - 1:
				for item in q.reward:
					check(int(g.flags.bag.get(item, 0)) == before[item] + q.reward[item], q.id + " paid " + item)
				g.interact()
				g.hud.dialog_panel.hide()
				for item in q.reward:
					check(int(g.flags.bag.get(item, 0)) == before[item] + q.reward[item], q.id + " paid once " + item)
	check(T.done_count(g.flags) == T.QUESTS.size(), "all finished")
	var changes: Node = g.world.get_node("SideTales")
	check(changes.find_children("*", "Label3D", false, false).size() == T.QUESTS.size(), "a change stands for each")
	for q in T.QUESTS:
		var made: Node = changes.get_node_or_null("Built_" + str(q.id))
		check(made != null and made.get_child_count() == q.built.size(), q.id + " builds its town change")
		check(made != null and made.find_children("*", "CollisionObject3D", true, false).is_empty(), q.id + " change blocks nothing")
	# Forge recipes and home keepsakes are earned, never bought early.
	var Home = load("res://scripts/renaissance_journeys.gd")
	var learned := Items.RECIPES.filter(func(r): return r.size() > 5)
	check(learned.size() == 3, "three learned recipes")
	for r in learned:
		check(Items.ITEMS.has(r[1]) and not Items.recipe_known({"chests": []}, r) and Items.recipe_known(g.flags, r), "recipe learned " + str(r[1]))
		for mat in r[3]:
			check(Items.ITEMS.has(mat), "recipe material " + str(mat))
		check(Items.sell_price(r[1]) < r[4], "crafting to sell never profits " + str(r[1]))
	var kept: Dictionary = g.flags.duplicate(true)
	g.flags.renaissance = {"home": true}
	for id in Home.GIFTS:
		check(not Home.furnish({"renaissance": {"home": true}, "chests": []}, id), "keepsake waits for its quest " + id)
		var coins: int = g.flags.coins
		check(Home.furnish(g.flags, id) and g.flags.coins == coins, "keepsake is free " + id)
		check(id in Home.placed(g.flags), "keepsake placed " + id)
	check(g.save_game() and g.load_game(), "keepsakes pass save validation")
	check(Home.placed(g.flags).size() == Home.GIFTS.size(), "keepsakes persist")
	g.flags = kept
	g.save_game()
	var H = load("res://scripts/treehouse.gd")
	check(H.missing(g.flags).is_empty(), "treehouse parts gathered")
	g.dungeon._move(H.SITES[0].at)
	await physics_frame
	g.hud.close_menus()
	g.hud.dialog_panel.hide()
	check(H.prompt(g) != "" and g.nearby_prompt() == H.prompt(g), "treehouse prompt: " + g.nearby_prompt())
	g.interact()
	check(H.raised(g.flags), "treehouse raised")
	g.hud.dialog_panel.hide()
	for move in H.SITES.size():
		g.player.hp = 1
		g.dungeon._move(H.at(g.flags))
		await physics_frame
		for spot in [H.at(g.flags), H.at(g.flags) + Vector3(4, 0, 0)]:
			check(not _solid(g, spot), "clear spot %s" % spot)
		check(g.nearby_prompt() == "[E]  Rest in the treehouse", "rest prompt %d: %s" % [move, g.nearby_prompt()])
		g.interact()
		check(g.player.hp == g.player.max_hp, "rested %d" % move)
		g.hud.dialog_panel.hide()
		g.dungeon._move(H.at(g.flags) + Vector3(4, 0, 0))
		await physics_frame
		check(g.nearby_prompt().begins_with("[E]  Ask the treehouse"), "travel prompt %d: %s" % [move, g.nearby_prompt()])
		var was: int = H.site(g.flags)
		g.interact()
		g.hud.dialog_panel.hide()
		check(H.site(g.flags) == (was + 1) % H.SITES.size(), "travelled %d" % move)
	check(g.load_game(), "reload")
	check(H.raised(g.flags) and H.site(g.flags) == 0, "treehouse survives reload")
	check(T.done_count(g.flags) == T.QUESTS.size(), "progress survives reload")
	var after: Control = load("res://scripts/minimap.gd").new()
	after.game = g
	check(after.side_marks().is_empty(), "finished quests and a raised treehouse leave no mark")
	after.free()
	chart.free()
	print("side tales smoke: %d checks, failures: %d" % [checks, failures])
	quit(1 if failures else 0)
