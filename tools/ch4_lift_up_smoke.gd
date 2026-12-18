extends SceneTree
## Chapter IV ending image, the lift going up (backlog #42): gated
## on UNAA-XII wakes, intro writes no state, ascent commit,
## Vault-aware variant, transactional save, idempotent re-interact,
## no reward, legacy loads, Chapter V not opened, no mystery
## answered, ends on a light.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/ch4_lift_up_smoke.gd
const Main = preload("res://main.tscn")
const LiftUp = preload("res://scripts/underroot_lift_up.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH4_LIFT_UP_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	check(not LiftUp.available({}), "empty flags unavailable")
	check(LiftUp.objective({}).is_empty(), "empty flags no objective")
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("ch4_lift_up.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)
	check(LiftUp.objective(g.flags).is_empty(), "no objective before UNAA")
	check(not LiftUp.ascent_line(g.flags).contains("both rows"), "no vault note without vault")
	g.flags.chests.append(LiftUp.VAULT)
	check(LiftUp.ascent_line(g.flags).contains("Preserve or share"), "vault-aware variant")
	g.dungeon._move(LiftUp.AT)
	check(LiftUp.prompt(g) == "", "not offered before UNAA")
	check(not g.nearby_prompt().contains("second lever"), "no lever prompt before UNAA")
	g.flags.chests.append(LiftUp.GATE)
	check(LiftUp.objective(g.flags).size() == 3, "objective after UNAA")
	check(g.nearby_prompt().contains("second lever"), "lever prompt after UNAA")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not LiftUp.done(g.flags), "intro writes no state")
	check(g.nearby_prompt().contains("Ride the lift up"), "ride prompt after intro")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not LiftUp.done(g.flags), "rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not LiftUp.DONE in saved.flags.chests, "prior save intact")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(LiftUp.done(g.flags), "ascent committed")
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(LiftUp.DONE) == 1, "ascent recorded once")
	check(LiftUp.objective(g.flags).is_empty(), "objective clears after ascent")
	check(g.nearby_prompt().contains("halt lamp"), "reread prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(LiftUp.DONE) == 1, "idempotent re-interact")
	check(int(g.flags.coins) == coins, "no coin reward")
	for key in [LiftUp.DONE, LiftUp.GATE, LiftUp.VAULT]:
		g.flags.chests.erase(key)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(LiftUp.INTRO.contains("second brake lever"), "second lever staged")
	check(LiftUp.INTRO.contains("We listen first"), "hero listens first")
	check(LiftUp.INTRO.contains("Out, not down"), "sedge direction echoed")
	check(LiftUp.ASCENT.contains("Nobody in the Tree has ever walked"), "canon ending image")
	check(LiftUp.ASCENT.contains("offers the third"), "chorling third note")
	check(LiftUp.ASCENT.contains("Preserve what you cannot yet understand"), "chapter lesson")
	check(LiftUp.ASCENT.contains("halt lamp burns on"), "ends on a light")
	check(LiftUp.AGAIN.contains("still lit"), "again variant")
	for word in ["Great Plains", "Rowan", "Court of Listeners", "Sedge is alive", "the Hollow Hand is", "springs are the answer", "machines are the answer", "open sky", "other trees"]:
		check(not LiftUp.INTRO.contains(word) and not LiftUp.ASCENT.contains(word) and not LiftUp.AGAIN.contains(word), "no mystery answer: " + word)
	print("ch4 lift up smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
