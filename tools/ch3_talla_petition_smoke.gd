extends SceneTree
## Chapter III Talla petition (backlog #27, bible III-04): hear the
## stranded-caravan story, witness without endorsing, transactional
## save, reread, no reward, no objective, Talla's talk prompt unshadowed,
## legacy loads, no mystery answered.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/ch3_talla_petition_smoke.gd
const Main = preload("res://main.tscn")
const Petition = preload("res://scripts/lebellia_petition.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH3_PETITION_FAIL " + label)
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
	g.save_path = folder.path_join("ch3_petition.json")
	g.new_game("bellstaff")
	g.flags.chests.append("underroot_test_road_open") # beat order: story_chain_smoke
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)
	check(Petition.objective(g.flags).is_empty(), "no objective")
	g.dungeon._move(Vector3(420, 0, -33))
	check(g.nearby_prompt().contains("Steward Talla"), "Talla talk prompt not shadowed: " + g.nearby_prompt())
	check(not g.nearby_prompt().contains("petition desk"), "no desk prompt at Talla's spot")
	g.dungeon._move(Petition.AT)
	check(g.nearby_prompt().contains("petition desk"), "desk prompt at desk")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Petition.HEARD in g.flags.chests, "hearing the story writes no state")
	check(g.nearby_prompt().contains("Witness Talla's petition"), "witness prompt after story")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Petition.HEARD in g.flags.chests, "rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Petition.HEARD in saved.flags.chests, "prior save intact")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Petition.HEARD in g.flags.chests, "committed on retry")
	g.hud.dialog_panel.hide()
	check(g.nearby_prompt().contains("The petition desk"), "reread prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	g.dungeon._move(Petition.AT + Vector3(0, 0, 1.8))
	check(Petition.prompt(g) == "", "no reread prompt standing back")
	check(g.flags.chests.count(Petition.HEARD) == 1, "no duplicate key")
	check(int(g.flags.coins) == coins, "no coin reward")
	g.flags.chests.erase(Petition.HEARD)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(Petition.PETITION_LINE.contains("One calendar"), "one-calendar ask")
	check(Petition.PETITION_LINE.contains("waited nine days at a gate"), "stranded caravan story")
	check(Petition.PETITION_LINE.contains("Nobody was wicked"), "nobody wicked framing")
	check(Petition.PETITION_LINE.contains("counting the same days"), "sincere reason")
	check(Petition.WITNESS_LINE.contains("not for the petition, not against it"), "witness without endorsing")
	check(Petition.WITNESS_LINE.contains("queue-rope lantern"), "ends on a light")
	check(Petition.AGAIN.contains("heard, in full"), "reread witness line")
	for word in ["Listener", "XII", "Bell maker", "crack", "wall builder", "energy", "Court of Listeners"]:
		check(not Petition.PETITION_LINE.contains(word) and not Petition.WITNESS_LINE.contains(word), "no mystery/cabal answer: " + word)
	print("ch3 talla petition smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
