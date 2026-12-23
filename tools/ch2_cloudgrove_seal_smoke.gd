extends SceneTree
## Chapter II Cloudgrove bundle: ring-of-ears seal match (Court of Listeners
## named, nothing more) + young owl wayfinder ask (two-step hear-then-answer,
## walk-away-safe, promise recorded, no roster change). Either order,
## transactional saves, rereads, no reward, legacy save loads.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/ch2_cloudgrove_seal_smoke.gd
const Main = preload("res://main.tscn")
const Seal = preload("res://scripts/cloudgrove_seal_wayfinder.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH2_CLOUDGROVE_SEAL_FAIL " + label)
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
	g.save_path = folder.path_join("ch2_cloudgrove_seal.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)
	# Story order: the post road, the choice and the old owl come first.
	g.flags.sky = "tie"
	g.flags.chests.append_array(["cg2b_post_delivered", "cloudgrove_owl_confession"])
	check(Seal.stage(g.flags) == "unnamed", "unnamed stage fresh")
	check(Seal.objective(g.flags)[2] == Seal.SEAL_AT, "objective points at seal desk")

	g.dungeon._move(Seal.SEAL_AT)
	check(g.nearby_prompt().contains("sender-less"), "seal prompt at desk")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Seal.SEAL in g.flags.chests, "seal rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Seal.SEAL in saved.flags.chests, "prior save intact")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Seal.SEAL in g.flags.chests, "seal committed on retry")
	g.hud.dialog_panel.hide()
	check(Seal.stage(g.flags) == "wayfinder", "wayfinder stage after seal")
	check(Seal.objective(g.flags)[2] == Seal.WAYFINDER_AT, "objective points at roost")

	g.dungeon._move(Seal.WAYFINDER_AT)
	check(g.nearby_prompt().contains("wayfinder"), "wayfinder prompt at roost")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Seal.WAYFINDER in g.flags.chests, "hearing ask writes no save key")
	check(g.nearby_prompt().contains("Answer"), "answer prompt after hearing")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject wayfinder save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Seal.WAYFINDER in g.flags.chests, "wayfinder rolled back on save fault")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove wayfinder save fault")
	g.interact()
	check(Seal.WAYFINDER in g.flags.chests, "wayfinder committed on retry")
	g.hud.dialog_panel.hide()
	check(Seal.stage(g.flags) == "named", "named stage after both")
	check(Seal.objective(g.flags).is_empty(), "no objective after both")

	check(g.nearby_prompt().contains("lantern"), "wayfinder reread prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	g.dungeon._move(Seal.SEAL_AT)
	check(g.nearby_prompt().contains("ring of small ears"), "seal reread prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	g.dungeon._move(Seal.SEAL_AT + Vector3(0, 0, 1.8))
	check(Seal.prompt(g) == "", "no reread prompt standing back")
	check(g.flags.chests.count(Seal.SEAL) == 1, "no duplicate seal key")
	check(g.flags.chests.count(Seal.WAYFINDER) == 1, "no duplicate wayfinder key")
	check(int(g.flags.coins) == coins, "no coin reward")

	g.flags.chests.append("lebellia_rook_met") # already beyond: any order
	g.flags.chests.erase(Seal.SEAL)
	g.flags.chests.erase(Seal.WAYFINDER)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	g.dungeon._move(Seal.WAYFINDER_AT)
	g.interact()
	g.hud.dialog_panel.hide()
	g.interact()
	g.hud.dialog_panel.hide()
	check(Seal.WAYFINDER in g.flags.chests and not Seal.SEAL in g.flags.chests, "wayfinder-first order commits")
	check(Seal.stage(g.flags) == "seal", "seal still offered after wayfinder-first")
	check(Seal.SEAL_LINE.contains("Court of Listeners"), "Court named")
	check(Seal.SEAL_LINE.contains("ring of small ears"), "ring of ears seal")
	check(Seal.ASK_LINE.contains("may I walk with you"), "wayfinder ask")
	check(Seal.ASK_YES.contains("see us coming"), "ends on a light")

	print("ch2 cloudgrove seal smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
