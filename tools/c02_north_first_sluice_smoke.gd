extends SceneTree
## C02: Controlled travel positions, real gathering, sluice interactions and reload.
const Main = preload("res://main.tscn")
var checks := 0
var failures := 0

func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	print("PASS " if ok else "FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func visit(g: Node, at: Vector3) -> void:
	g.hud.close_menus()
	g.hud.dialog_panel.hide()
	g.dungeon._move(at)
	g.interact()

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder) or not OS.get_environment("BELLROOT_WORLD_URL").is_empty():
		quit(2)
		return
	var main := Main.instantiate()
	root.add_child(main)
	await process_frame
	var g: Node = main.game
	g.save_path = folder.path_join("north-first.json")
	g.new_game("bow")
	g.started = true
	if g.world.arrival.locked():
		g.world.arrival.finish()
	g.world.arrival.story_available = false
	visit(g, g.villager.global_position + Vector3(0, 0, -1))
	for i in 4:
		g.enemies[i].take_damage(99999, "none")
	for id in ["wood1", "wood2", "wood3", "silver1", "silver2"]:
		visit(g, g._item_pos(id) + Vector3(0, 0, 0.8))
	visit(g, g.WORKBENCH)
	expect(g.flags.rain_bell and g.flags.sluices.is_empty() and not g.tower_open(), "crafted bell begins with the tower locked")
	visit(g, g._item_pos("north") + Vector3(0, 0, 0.8))
	expect(g.flags.sluices == ["north"] and not g.tower_open(), "opening north first cannot unlock the tower")
	expect(g.load_game() and g.flags.sluices == ["north"] and not g.tower_open(), "north-only progress and locked tower survive reload")
	expect(g.quest_info()[2] == g._item_pos("south"), "journal points to the remaining southern sluice")
	visit(g, g._item_pos("north") + Vector3(0, 0, 0.8))
	expect(g.flags.sluices == ["north"] and not g.tower_open(), "interacting again does not grant another activation")
	visit(g, g._item_pos("south") + Vector3(0, 0, 0.8))
	expect(g.flags.sluices == ["north", "south"] and g.tower_open(), "south completes the pair without order dependence")
	expect(g.load_game() and g.flags.sluices == ["north", "south"] and g.tower_open() and not g.flags.warden, "both sluices and gate survive reload before the Warden")
	main.process_mode = Node.PROCESS_MODE_DISABLED
	g.sfx.music_on = false
	g.sfx.set_process(false)
	for child in main.find_children("*", "AudioStreamPlayer", true, false):
		child.stop()
		child.stream = null
	await create_timer(0.25).timeout
	main.queue_free()
	await process_frame
	print("C02_NORTH_FIRST checks=", checks, " failures=", failures)
	quit(0 if failures == 0 else 1)
