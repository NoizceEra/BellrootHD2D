extends SceneTree
## Chapter II Willowmere bundle: Quiet Chorus dusk choir with Cantor Lull
## (Hushcap stillness variant) + Lilychime memory/journal beat. Either
## order, transactional saves with rollback, close-range rereads, no
## reward, legacy save without the keys still loads.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/ch2_quiet_chorus_smoke.gd
const Main = preload("res://main.tscn")
const Chorus = preload("res://scripts/willowmere_chorus.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH2_QUIET_CHORUS_FAIL " + label)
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
	g.save_path = folder.path_join("ch2_quiet_chorus.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)

	check(Chorus.stage(g.flags) == "dusk", "dusk stage fresh")
	check(Chorus.objective(g.flags)[2] == Chorus.CHOIR_AT, "objective points at choir")

	# Choir without Hushcap; save fault rolls back, retry commits.
	g.dungeon._move(Chorus.CHOIR_AT)
	check(g.nearby_prompt().contains("dusk choir"), "choir prompt at cairn")
	check(g.save_game(), "pre-choir checkpoint")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Chorus.CHOIR in g.flags.chests, "choir rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Chorus.CHOIR in saved.flags.chests, "prior save intact after fault")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Chorus.CHOIR in g.flags.chests, "choir committed on retry")
	check(g.hud.dialog_panel.visible, "choir dialogue shown")
	g.hud.dialog_panel.hide()
	check(Chorus.stage(g.flags) == "lily", "lily stage after choir")
	check(Chorus.objective(g.flags)[2] == Chorus.LILY_AT, "objective points at lily pool")

	# Lilychime memory + journal line.
	g.dungeon._move(Chorus.LILY_AT)
	check(g.nearby_prompt().contains("lily pool"), "lily prompt at pool")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject lily save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Chorus.LILY in g.flags.chests, "lily rolled back on save fault")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove lily save fault")
	g.interact()
	check(Chorus.LILY in g.flags.chests, "lily committed on retry")
	g.hud.dialog_panel.hide()
	check(Chorus.stage(g.flags) == "remembered", "remembered stage after both")
	check(Chorus.objective(g.flags).is_empty(), "no objective after both")

	# Rereads close-range only, no duplicates, no reward.
	check(g.nearby_prompt().contains("remembering lily"), "lily reread prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	g.dungeon._move(Chorus.CHOIR_AT)
	check(g.nearby_prompt().contains("Cantor Lull"), "choir reread prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	g.dungeon._move(Chorus.CHOIR_AT + Vector3(0, 0, 1.8))
	check(Chorus.prompt(g) == "", "no reread prompt standing back")
	check(g.flags.chests.count(Chorus.CHOIR) == 1, "no duplicate choir key")
	check(g.flags.chests.count(Chorus.LILY) == 1, "no duplicate lily key")
	check(int(g.flags.coins) == coins, "no coin reward")

	# Either order + legacy-shaped save; Hushcap variant line pinned.
	g.flags.chests.erase(Chorus.CHOIR)
	g.flags.chests.erase(Chorus.LILY)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	g.dungeon._move(Chorus.LILY_AT)
	g.interact()
	g.hud.dialog_panel.hide()
	check(Chorus.LILY in g.flags.chests and not Chorus.CHOIR in g.flags.chests, "lily-first order commits")
	check(Chorus.stage(g.flags) == "choir", "choir still offered after lily-first")
	check(Chorus.CHOIR_LINE.contains("Hushcap goes very still"), "hushcap stillness variant")
	check(Chorus.CHOIR_LINE.contains("Cantor Lull"), "cantor named")
	check(Chorus.CHOIR_LINE.contains("cairn lantern"), "choir ends on a light")
	check(Chorus.LILY_LINE.contains("both honest"), "lily journal both-honest")
	check(Chorus.JOURNAL_LINE.contains("Quiet Chorus") or Chorus.JOURNAL_LINE.contains("Cantor Lull"), "journal record present")
	check(not Chorus.CHOIR_LINE.contains("Listener"), "no mystery answered")

	print("ch2 quiet chorus smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
