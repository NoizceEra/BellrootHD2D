extends SceneTree
## Chapter V bridge defence finale (backlog #41): gated on Court
## proof, three narrated waves write no state, dawn commit
## transactional, idempotent, no reward, legacy loads, cabal
## allies, dawn beacon + free roam, no mystery answered.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/ch5_bridge_defence_smoke.gd
const Main = preload("res://main.tscn")
const Bridge = preload("res://scripts/plains_bridge_defence.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH5_BRIDGE_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	check(Bridge.DONE == "plains_bridge_held", "done key exact")
	check(not Bridge.available({}), "empty flags unavailable")
	check(Bridge.objective({}).is_empty(), "empty flags no objective")
	check(Bridge.available({"chests": [Bridge.GATE]}), "court gate available")
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("ch5_bridge.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)
	g.dungeon._move(Bridge.AT)
	check(Bridge.prompt(g) == "", "not offered before gate")
	g.flags.chests.append(Bridge.GATE)
	check(Bridge.objective(g.flags).size() == 3, "objective after gate")
	var prompts := ["The long bridge", "Hold the deck", "Mind the switches", "Ring twice"]
	for i in 3:
		check(g.nearby_prompt().contains(prompts[i]), "stage prompt %d" % i)
		g.interact()
		g.hud.dialog_panel.hide()
		for foe in Bridge._foes.duplicate(): foe.take_damage(999999, "none") # quiet the wave
		check(not Bridge.done(g.flags), "wave %d writes no state" % i)
	check(g.nearby_prompt().contains(prompts[3]), "dawn prompt")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Bridge.done(g.flags), "rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Bridge.DONE in saved.flags.chests, "prior save intact")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Bridge.done(g.flags), "bridge held committed")
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Bridge.DONE) == 1, "recorded once")
	check(Bridge.objective(g.flags).is_empty(), "objective clears")
	check(g.nearby_prompt().contains("The crossing holds"), "again prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Bridge.DONE) == 1, "idempotent re-interact")
	check(int(g.flags.coins) == coins, "no coin reward")
	# Required-report route can finish without accepting optional Court proof.
	g.flags.chests.erase(Bridge.GATE)
	check(Bridge.available(g.flags), "earned bridge without optional Court proof remains available")
	check(Bridge.prompt(g).contains("The crossing holds"), "earned bridge without Court proof offers settled dialogue")
	var held_flags:Array = g.flags.chests.duplicate()
	check(Bridge.interact(g), "earned bridge repeat works without Court proof")
	g.hud.dialog_panel.hide()
	check(g.flags.chests == held_flags and int(g.flags.coins) == coins and Bridge.objective(g.flags).is_empty(), "repeat after required route has no reward or new state")
	for key in [Bridge.DONE, Bridge.GATE]:
		g.flags.chests.erase(key)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(not Bridge.INTRO.contains("other trees") and not Bridge.INTRO.contains("realms"), "no other trees named before the ending")
	check(Bridge.INTRO.contains("horizon that is all weather"), "the horizon keeps its secret")
	check(Bridge.WAVE_ONE.contains("Quiet Chorus"), "quiet chorus ally")
	check(Bridge.WAVE_ONE.contains("quiet bell"), "moss quiet bell oddity")
	check(Bridge.WAVE_TWO.contains("Hollow Hand"), "hollow hand ally")
	check(Bridge.WAVE_TWO.contains("chalk"), "chalk hand oddity")
	check(Bridge.WAVE_TWO.contains("not rivals tonight"), "rivals as allies")
	check(Bridge.DAWN.contains("ring of small ears"), "court seal ally")
	check(Bridge.DAWN.contains("a bell rings back"), "answered ringing")
	check(Bridge.DAWN.contains("lights the far beacon"), "ends on a light")
	check(Bridge.DAWN.contains("Wander where you like"), "free roam after")
	check(Bridge.AGAIN.contains("crossing holds"), "again variant")
	var all := Bridge.INTRO + Bridge.WAVE_ONE + Bridge.WAVE_TWO + Bridge.DAWN + Bridge.AGAIN
	for word in ["the Listener is", "Listener's name", "XII made", "energy source", "caged", "Bell maker", "wall builder", "built the bridge", "powers the bridge"]:
		check(not all.contains(word), "no mystery answer: " + word)
	print("ch5 bridge defence smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
