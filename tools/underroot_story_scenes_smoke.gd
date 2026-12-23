extends SceneTree
## Round 21: the Chapter IV scenes are reachable inside the Underroot with a
## real survey session: not inside scenery, not swallowed by region talk or
## travel, and Marl can still be asked along.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script
## res://tools/underroot_story_scenes_smoke.gd -- --qa-underroot-charter
## --qa-underroot-routes
const Main = preload("res://main.tscn")
const S = preload("res://scripts/underroot/story_scenes.gd")
const Routes = preload("res://scripts/underroot/routes.gd")
const Data = preload("res://scripts/data.gd")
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
	g.flags.quests["m24_lantern"] = {"n": 1, "done": true}
	g.flags.testimonies = ["lebellia_charter", "lebellia_council", "lebellia_records"]
	g.flags.underroot_charter = {"schema": "underroot-charter-v1", "accepted": true}
	g.flags.chests.append("lebellia_underroot_lift_descended")
	check(g.underroot_route_allowed(), "survey session open")
	check(g.world.region_stream.registry.enable_underroot_preview(), "region registry")
	# Chain order, not list order.
	var order := ["rootside_marl_records", "underroot_hushbell", "underroot_two_schools",
		"underroot_chalk_hand", "underroot_survey_note", "underroot_lantern_vault",
		"underroot_hob_wickerby", "underroot_unaa_wakes", "underroot_lift_up"]
	for name in order:
		var scene: GDScript = load("res://scripts/%s.gd" % name)
		var region := Routes.at(scene.AT)
		check(region != "", name + " stands in the Underroot")
		g.dungeon._move(scene.AT + Vector3(0, 0, 0.5))
		g.world.region_stream.ensure(region)
		for i in 4:
			await physics_frame
			await process_frame
		g.hud.close_menus()
		g.hud.dialog_panel.hide()
		check(Routes.at(g.player.global_position) == region, name + " region stays open")
		check(not _solid(g, scene.AT), name + " spot is clear of scenery")
		var wanted: String = scene.prompt(g)
		check(wanted != "" and g.nearby_prompt() == wanted, "%s prompt wins: %s / %s" % [name, wanted, g.nearby_prompt()])
		for press in 2:
			g.interact()
			g.hud.dialog_panel.hide()
		check(scene.done(g.flags), name + " completes")
	var marl: Node = null
	for a in g.allies:
		if a.class_id == "marl":
			marl = a
	check(marl != null and Routes.at(marl.home) == "underroot_refuge", "Marl waits in the refuge")
	if marl != null:
		g.dungeon._move(marl.home + Vector3(0, 0, 0.5))
		for i in 4:
			await physics_frame
			await process_frame
		g.hud.close_menus()
		g.hud.dialog_panel.hide()
		check(g.nearby_prompt().contains("Marl"), "Marl prompt: " + g.nearby_prompt())
		g.interact()
		await process_frame
		check(marl.recruited, "Marl joins")
	print("underroot story scenes smoke: %d checks, failures: %d" % [checks, failures])
	quit(1 if failures else 0)
