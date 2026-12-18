extends SceneTree
## Chapter IV Refuge / Marl welcome (backlog #34): gated on the lift
## descent, intro writes no state, welcome commit, Rook-aware variant,
## transactional save, idempotent re-interact, no reward, legacy
## loads, no mystery answered, two-schools argument not yet staged.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/ch4_underroot_refuge_smoke.gd
const Main = preload("res://main.tscn")
const Refuge = preload("res://scripts/lebellia_underroot_refuge.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH4_REFUGE_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	check(not Refuge.available({}), "empty flags unavailable")
	check(Refuge.objective({}).is_empty(), "empty flags no objective")
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("ch4_refuge.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)
	check(Refuge.objective(g.flags).is_empty(), "no objective before lift")
	check(not Refuge.welcome_line(g.flags).contains("Rook's edges"), "no rook note without rook")
	g.flags.chests.append(Refuge.ROOK)
	check(Refuge.welcome_line(g.flags).contains("got the welcome right"), "rook-aware variant")
	g.dungeon._move(Refuge.AT)
	check(Refuge.prompt(g) == "", "not offered before lift")
	check(not g.nearby_prompt().contains("Refuge below"), "no refuge prompt before lift")
	g.flags.chests.append(Refuge.LIFT)
	check(Refuge.objective(g.flags).size() == 3, "objective after lift")
	check(g.nearby_prompt().contains("The Refuge below"), "refuge prompt after lift")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Refuge.done(g.flags), "intro writes no state")
	check(g.nearby_prompt().contains("Go down to the Refuge"), "descend prompt after intro")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Refuge.done(g.flags), "rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Refuge.DONE in saved.flags.chests, "prior save intact")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Refuge.done(g.flags), "welcome committed")
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Refuge.DONE) == 1, "welcome recorded once")
	check(Refuge.objective(g.flags).is_empty(), "objective clears after welcome")
	check(g.nearby_prompt().contains("Marl, refuge-keeper"), "reread prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Refuge.DONE) == 1, "idempotent re-interact")
	check(int(g.flags.coins) == coins, "no coin reward")
	for key in [Refuge.DONE, Refuge.LIFT, Refuge.ROOK]:
		g.flags.chests.erase(key)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(Refuge.INTRO.contains("Welcome. Keep your hands warm."), "canon welcome line")
	check(Refuge.INTRO.contains("springkeeper's apron over a tool-roll"), "both schools in one person")
	check(Refuge.WELCOME.contains("preserve what we can't yet understand"), "chapter lesson")
	check(Refuge.WELCOME.contains("Your Chorling settles by the hearth"), "chorling moment")
	check(Refuge.WELCOME.contains("The hearth stays lit either way"), "ends on a light")
	check(Refuge.AGAIN.contains("except certainty"), "again variant")
	for word in ["Listener", "XII", "Hollow Hand", "Court of Listeners", "chalk hand", "energy", "Sedge", "Hob"]:
		check(not Refuge.INTRO.contains(word) and not Refuge.WELCOME.contains(word) and not Refuge.AGAIN.contains(word), "no mystery answer / later beat: " + word)
	print("ch4 underroot refuge smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
