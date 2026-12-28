extends SceneTree
## Chapter V letter beat (backlog #44, bible V-06): gated on
## Rowan's goodbye-and-hello, intro writes no state, commit
## transactional, idempotent, no reward, legacy loads, Wren
## reads the hero's letter at the mended crossing and lights a
## second lantern, Sedge's trace, Chorling present, ends
## on a light, no mystery answered, prompt clear of Wren/Mina.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/ch5_wren_letter_smoke.gd
const Main = preload("res://main.tscn")
const Letter = preload("res://scripts/chimecross_wren_letter.gd")
const Rowan = preload("res://scripts/plains_rowan_companion.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH5_WREN_LETTER_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	check(not Letter.available({}), "empty flags unavailable")
	check(Letter.objective({}).is_empty(), "empty flags no objective")
	check(not Letter.available({"chests": ["plains_court_proof_seen"]}), "court proof alone not enough")
	check(Letter.available({"chests": [Letter.GATE]}), "rowan gate available")
	check(Letter.AT.distance_to(Vector3(2.8, 0, -1.4)) > Letter.RADIUS + 2.2, "clear of wren talk radius")
	check(Letter.AT.distance_to(Vector3(3.0, 0, 1.4)) > Letter.RADIUS + 1.8, "clear of mina radius")
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("ch5_wren_letter.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)
	var bag: Dictionary = g.flags.bag.duplicate(true)
	var xp: int = g.player.xp
	g.dungeon._move(Letter.AT)
	check(Letter.prompt(g) == "", "not offered before gate")
	check(not Letter.interact(g), "interact refused before gate")
	g.flags.chests.append(Rowan.GATE)
	g.flags.chests.append(Letter.GATE)
	check(Letter.objective(g.flags).size() == 3, "objective after gate")
	check(Letter.objective(g.flags)[0] == "The Letter Home", "objective title")
	check(g.nearby_prompt().contains("kept it unopened"), "letter prompt after gate")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Letter.done(g.flags), "intro writes no state")
	check(g.nearby_prompt().contains("Hear the letter read"), "hear prompt after intro")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Letter.done(g.flags), "rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Letter.DONE in saved.flags.chests, "prior save intact")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Letter.done(g.flags), "beat committed")
	check(g.hud.dialog_label.text == Letter.main_text(g.flags), "HUD shows earned letter")
	check(not g.hud.dialog_label.text.contains("I helped the watch join"), "no premature route-complete claim")
	check(not g.hud.dialog_label.text.contains("Wren meets him"), "no premature reunion")
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Letter.DONE) == 1, "recorded once")
	check(Letter.objective(g.flags).is_empty(), "objective clears")
	check(g.nearby_prompt().contains("Two lanterns"), "reread prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Letter.DONE) == 1, "idempotent re-interact")
	check(int(g.flags.coins) == coins and g.flags.bag == bag and g.player.xp == xp, "no reward")
	check(g.load_game() and Letter.done(g.flags) and g.flags.chests.count(Letter.DONE) == 1, "completed letter survives reload once")
	g.dungeon._move(Letter.AT)
	check(Letter.prompt(g).contains("Two lanterns"), "reload preserves reread rather than repeating commit")
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Letter.DONE) == 1 and int(g.flags.coins) == coins, "reload reread cannot repeat reward")
	# Rowan again-prompt still reachable at its own site, unshadowed.
	g.dungeon._move(Rowan.AT)
	check(g.nearby_prompt().contains("East, then"), "rowan again prompt unshadowed")
	for key in [Letter.DONE, Letter.GATE, Rowan.GATE]:
		g.flags.chests.erase(key)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(Letter.INTRO.contains("kept it shut"), "letter saved unopened")
	check(Letter.INTRO.contains("mended crossing"), "at the mended crossing")
	check(Letter.INTRO.contains("Chorling"), "chorling in intro")
	var letter_flags := {"chests": [Letter.GATE]}
	var words := Letter.letter_words(letter_flags)
	var body := Letter.main_text(letter_flags)
	check(body.contains("reads your own words back"), "wren reads the letter")
	check(words.begins_with("I met Rowan"), "first-person letter")
	check(words.contains("I found Sedge's lantern"), "legacy Rowan gate implies earlier lantern")
	check(not Letter.letter_words({}).contains("I found"), "absent optional keys do not invent evidence")
	check(not Letter.letter_words({"chests": "malformed"}).contains("I met"), "malformed keys safe")
	check(words.split("\n").size() <= 5, "short letter")
	check(not body.contains("gone further east") and not body.contains("If he ever walks back"), "no superseded separation")
	check(body.contains("still lit at the eastern waystation"), "sedge lantern lit")
	check(body.contains("Out, not down"), "out not down")
	check(body.contains("second lantern"), "second lantern")
	check(body.contains("lights it with her own hands"), "wren lights it herself")
	check(body.contains("one for the road home and one for the road out"), "two lights, two roads")
	check(body.contains("filed under beginnings"), "trace not ending")
	check(body.contains("milestone bell"), "wren voice, ledger callback")
	check(Letter.AGAIN.contains("East is a direction"), "again variant")
	check(Letter.AGAIN.contains("small lights answer"), "chorling lights home")
	for word in ["the Listener is", "Listener's name", "XII made", "energy source", "caged", "Bell maker", "wall builder", "the foxes did", "the owls did", "Sedge is dead", "never came back"]:
		check(not Letter.INTRO.contains(word) and not body.contains(word) and not Letter.AGAIN.contains(word), "no mystery answer: " + word)
	print("ch5 wren letter smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
