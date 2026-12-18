extends SceneTree
## Epilogue (backlog #43): gated on Court proof, intro writes no
## state, letter commit transactional, bridge-held variant read-only
## both ways, idempotent, no reward, legacy loads, callbacks staged,
## mysteries unanswered, ends on dawn/home light.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/ch5_wren_epilogue_smoke.gd
const Main = preload("res://main.tscn")
const Epi = preload("res://scripts/wren_epilogue.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH5_WREN_EPILOGUE_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	check(not Epi.available({}), "empty flags unavailable")
	check(Epi.objective({}).is_empty(), "empty flags no objective")
	check(Epi.available({"chests": [Epi.GATE]}), "court proof gate available")
	check(not Epi.letter({"chests": [Epi.GATE]}).contains("the bridge held"), "no bridge line without bridge key")
	check(Epi.letter({"chests": [Epi.GATE, Epi.BRIDGE]}).contains("the bridge held"), "bridge line with bridge key")
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("ch5_wren_epilogue.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)
	g.dungeon._move(Epi.AT)
	check(Epi.prompt(g) == "", "not offered before gate")
	g.flags.chests.append(Epi.GATE)
	g.flags.chests.append(Epi.BRIDGE)
	check(Epi.objective(g.flags).size() == 3, "objective after gate")
	check(g.quest_info()[0] == "The Second Lantern", "quest_info shows epilogue at home")
	check(g.nearby_prompt().contains("A letter for Wren"), "letter prompt after gate, not swallowed")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Epi.done(g.flags), "intro writes no state")
	check(g.nearby_prompt().contains("Wren reads your letter"), "read prompt after intro")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Epi.done(g.flags), "rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Epi.DONE in saved.flags.chests, "prior save intact")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Epi.done(g.flags), "second lantern committed")
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Epi.DONE) == 1, "recorded once")
	check(g.flags.chests.count(Epi.BRIDGE) == 1, "bridge key read-only, not rewritten")
	check(Epi.objective(g.flags).is_empty(), "objective clears")
	check(g.nearby_prompt().contains("Both lanterns lit"), "reread prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Epi.DONE) == 1, "idempotent re-interact")
	check(int(g.flags.coins) == coins, "no coin reward")
	for key in [Epi.DONE, Epi.GATE, Epi.BRIDGE]:
		g.flags.chests.erase(key)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(Epi.INTRO.contains("second lantern"), "second lantern staged unlit")
	check(Epi.INTRO.contains("my letters waited in mailboxes"), "mailbox motif reversed")
	check(Epi.LETTER_OPEN.contains("The Rain Bell rang"), "rain bell callback")
	check(Epi.LETTER_OPEN.contains("garden wall opened"), "garden wall callback")
	check(Epi.LETTER_OPEN.contains("gentle cage"), "gentle cage callback")
	check(Epi.LETTER_OPEN.contains("Chorlings were never ours"), "chorlings free, never owned")
	check(Epi.BRIDGE_LINE.contains("rivals decided"), "bridge rivals become neighbours")
	check(Epi.LETTER_CLOSE.contains("lights it beside the first"), "second lantern lit beside first")
	check(Epi.LETTER_CLOSE.contains("sun comes up over Chimecross"), "dawn ending")
	check(Epi.LETTER_CLOSE.contains("Go where you like"), "free-roam-after warmth")
	check(Epi.AGAIN.contains("road goes both ways"), "again reread variant")
	var all_text := Epi.INTRO + Epi.letter({"chests": [Epi.GATE, Epi.BRIDGE]}) + Epi.AGAIN
	for word in ["the Listener is", "Listener's name", "XII made", "energy source", "Bell maker", "wall builder", "who built the wall", "caged Chorling", "owns the Chorling"]:
		check(not all_text.contains(word), "no mystery answer: " + word)
	print("ch5 wren epilogue smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
