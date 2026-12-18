extends SceneTree
## Mina after the crossing (Ch I, I-09 coda + I-08 Wren line): no prompt
## before the M24 lantern crossing is complete (her normal talk/quests
## unshadowed), one-time successor/resonance-mark moment after it,
## transactional save with rollback, close-range reread that leaves her
## ordinary talk reachable, no reward, legacy save without the key still
## loads. Also pins Wren's I-08 "heard it once before" line.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/mina_resonance_smoke.gd
const Main = preload("res://main.tscn")
const Mina = preload("res://scripts/mina_resonance.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("MINA_RESONANCE_FAIL " + label)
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
	g.save_path = folder.path_join("mina_resonance.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)

	# Before M24 complete: locked, no prompt, interact falls through.
	g.dungeon._move(Mina.MINA_AT)
	check(Mina.stage(g.flags) == "before", "before stage pre-crossing")
	check(Mina.prompt(g) == "", "no module prompt pre-crossing")
	check(not g.nearby_prompt().contains("after the crossing"), "normal prompt unshadowed pre-crossing")
	check(not Mina.interact(g), "interact falls through pre-crossing")
	# Halfway there (watch done, lantern quest open) is still locked.
	g.flags.done = true
	g.flags.chorus = true
	g.flags.quests["m24_watch"] = {"n": 3, "done": true}
	check(Mina.stage(g.flags) == "before", "still locked mid-M24")
	check(Mina.prompt(g) == "", "no prompt mid-M24")

	# Crossing complete: the moment waits; save fault rolls back.
	g.flags.quests["m24_lantern"] = {"n": 1, "done": true}
	check(Mina.stage(g.flags) == "waiting", "waiting stage after crossing")
	check(g.nearby_prompt().contains("Mina, after the crossing"), "moment prompt after crossing")
	check(g.save_game(), "pre-moment checkpoint")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Mina.SEEN in g.flags.chests, "moment rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Mina.SEEN in saved.flags.chests, "prior save intact after fault")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Mina.SEEN in g.flags.chests, "moment committed on retry")
	check(g.hud.dialog_panel.visible, "moment dialogue shown")
	g.hud.dialog_panel.hide()
	saved = Store.read(g.save_path)
	check(saved is Dictionary and Mina.SEEN in saved.flags.chests, "moment durable in save")
	check(Mina.stage(g.flags) == "again", "again stage after moment")

	# Reread right at the lamps; no duplicate key, no reward.
	check(g.nearby_prompt().contains("Mina's lanterns"), "reread prompt at the lamps")
	g.interact()
	check(g.hud.dialog_panel.visible, "reread dialogue shown")
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Mina.SEEN) == 1, "no duplicate key")
	check(int(g.flags.coins) == coins, "no coin reward")
	# At ordinary talk distance the reread steps aside for Mina herself.
	g.dungeon._move(Mina.MINA_AT + Vector3(0, 0, 1.8))
	check(Mina.prompt(g) == "", "no reread prompt at talk distance")
	check(not Mina.interact(g), "talk falls through at talk distance")

	# Wren's I-08 line: heard it once before, who/when unsaid.
	var game_src := FileAccess.get_file_as_string("res://scripts/game.gd")
	check(game_src.contains("I heard it once before. With someone else. We were younger."), "wren I-08 line present")
	check(game_src.contains("Four bells in chorus. I never thought I would hear it again."), "wren chorus line intact")

	# Legacy save without the key loads; moment still waiting.
	g.dungeon._move(Mina.MINA_AT)
	g.flags.chests.erase(Mina.SEEN)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(Mina.stage(g.flags) == "waiting", "moment waiting on legacy save")

	print("mina resonance smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
