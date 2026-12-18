extends SceneTree
## Chapter II witness speaking scenes: Amber Fields (Ilex/Bram, seed-or-stone
## unsettled) + Glasswater Shore (Neri/Venn, seen not settled). Either order,
## transactional saves, rereads, no reward, no objective, legacy save loads.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/ch2_witness_amber_glasswater_smoke.gd
const Main = preload("res://main.tscn")
const Witness = preload("res://scripts/witness_amber_glasswater.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH2_WITNESS_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("ch2_witness.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)
	check(Witness.stage(g.flags) == "unheard", "unheard stage fresh")
	check(Witness.objective(g.flags).is_empty(), "optional beats carry no objective")

	g.dungeon._move(Witness.AMBER_AT)
	check(g.nearby_prompt().contains("seed shrine"), "amber prompt")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Witness.AMBER in g.flags.chests, "amber rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Witness.AMBER in saved.flags.chests, "prior save intact")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Witness.AMBER in g.flags.chests, "amber committed on retry")
	g.hud.dialog_panel.hide()
	check(Witness.stage(g.flags) == "glasswater", "glasswater stage after amber")

	g.dungeon._move(Witness.GLASS_AT)
	check(g.nearby_prompt().contains("mirror pool"), "glasswater prompt")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject glass save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Witness.GLASS in g.flags.chests, "glasswater rolled back on save fault")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove glass save fault")
	g.interact()
	check(Witness.GLASS in g.flags.chests, "glasswater committed on retry")
	g.hud.dialog_panel.hide()
	check(Witness.stage(g.flags) == "both_heard", "both heard after both")

	check(g.nearby_prompt().contains("Seen, not settled"), "glasswater reread prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	g.dungeon._move(Witness.AMBER_AT)
	check(g.nearby_prompt().contains("honest page"), "amber reread prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	g.dungeon._move(Witness.AMBER_AT + Vector3(0, 0, 1.8))
	check(Witness.prompt(g) == "", "no reread prompt standing back")
	check(g.flags.chests.count(Witness.AMBER) == 1, "no duplicate amber key")
	check(g.flags.chests.count(Witness.GLASS) == 1, "no duplicate glass key")
	check(int(g.flags.coins) == coins, "no coin reward")

	g.flags.chests.erase(Witness.AMBER)
	g.flags.chests.erase(Witness.GLASS)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	g.dungeon._move(Witness.GLASS_AT)
	g.interact()
	g.hud.dialog_panel.hide()
	check(Witness.GLASS in g.flags.chests and not Witness.AMBER in g.flags.chests, "glasswater-first order commits")
	check(Witness.stage(g.flags) == "amber", "amber still offered after glasswater-first")
	check(Witness.AMBER_LINE.contains("Bram said seed"), "amber pair speak")
	check(Witness.AMBER_LINE.contains("said nothing at all"), "seed-or-stone unsettled")
	check(Witness.GLASS_LINE.contains("different shelves"), "glasswater pair speak")
	check(Witness.GLASS_LINE.contains("neither pretending"), "ends on a light")

	print("ch2 witness amber/glasswater smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
