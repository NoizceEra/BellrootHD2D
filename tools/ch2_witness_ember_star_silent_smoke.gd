extends SceneTree
## Chapter II witness speaking scenes, second set: Emberdeep (Cinder/Ashen),
## Starfall Heights (Lyra/Fen, maker never answered), Silent Root (Nima/Kell,
## no sound claim settled). Any order, transactional saves, rereads, no
## reward, no objective, legacy save loads.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/ch2_witness_ember_star_silent_smoke.gd
const Main = preload("res://main.tscn")
const Witness = preload("res://scripts/witness_ember_star_silent.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH2_WITNESS2_FAIL " + label)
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
	g.save_path = folder.path_join("ch2_witness2.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)
	check(Witness.stage(g.flags) == "unheard", "unheard stage fresh")
	check(Witness.objective(g.flags).is_empty(), "optional beats carry no objective")

	# Silent Root first: any order.
	g.dungeon._move(Witness.SILENT_AT)
	check(g.nearby_prompt().contains("listening bench"), "silent prompt")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Witness.SILENT in g.flags.chests, "silent rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Witness.SILENT in saved.flags.chests, "prior save intact")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Witness.SILENT in g.flags.chests, "silent committed on retry")
	g.hud.dialog_panel.hide()
	check(Witness.stage(g.flags) == "partly_heard", "partly heard after one")

	g.dungeon._move(Witness.EMBER_AT)
	check(g.nearby_prompt().contains("forge-heart"), "ember prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	check(Witness.EMBER in g.flags.chests, "ember committed")

	g.dungeon._move(Witness.STAR_AT)
	check(g.nearby_prompt().contains("fallen shard"), "star prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	check(Witness.STAR in g.flags.chests, "star committed")
	check(Witness.stage(g.flags) == "all_heard", "all heard after three")

	check(g.nearby_prompt().contains("Seen from here"), "star reread prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	g.dungeon._move(Witness.EMBER_AT)
	check(g.nearby_prompt().contains("Banked and patient"), "ember reread prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	g.dungeon._move(Witness.SILENT_AT)
	check(g.nearby_prompt().contains("keeps its counsel"), "silent reread prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	g.dungeon._move(Witness.SILENT_AT + Vector3(0, 0, 1.8))
	check(Witness.prompt(g) == "", "no reread prompt standing back")
	for key in [Witness.EMBER, Witness.STAR, Witness.SILENT]:
		check(g.flags.chests.count(key) == 1, "no duplicate key " + key)
	check(int(g.flags.coins) == coins, "no coin reward")

	for key in [Witness.EMBER, Witness.STAR, Witness.SILENT]:
		g.flags.chests.erase(key)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(Witness.stage(g.flags) == "unheard", "legacy save unheard")
	check(Witness.EMBER_LINE.contains("hand on lit"), "ember ends on a light")
	check(Witness.STAR_LINE.contains("MAKER NOT SEEN"), "star maker unanswered")
	check(Witness.SILENT_LINE.contains("not saying nothing happened"), "silent claim unsettled")
	check(Witness.SILENT_LINE.contains("bench lantern"), "silent ends on a light")

	print("ch2 witness ember/star/silent smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
