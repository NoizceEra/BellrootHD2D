extends SceneTree
## Chapter IV Lantern Vault (backlog #39): gated on survey note,
## intro writes no state, reveal commit, Preserve/Share echo reads
## flags.underroot_act and never writes it, transactional save,
## idempotent re-interact, no reward, legacy loads, route-promise
## carving, ends on light, no mystery answered.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/ch4_lantern_vault_smoke.gd
const Main = preload("res://main.tscn")
const Vault = preload("res://scripts/underroot_lantern_vault.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH4_VAULT_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	check(not Vault.available({}), "empty flags unavailable")
	check(Vault.objective({}).is_empty(), "empty flags no objective")
	check(Vault.vault_choice({}) == "", "no choice empty flags")
	check(Vault.vault_choice({"underroot_act": {"schema": 1, "stage": 3, "choice": ""}}) == "", "no choice before stage 4")
	check(Vault.vault_choice({"underroot_act": {"schema": 1, "stage": 4, "choice": "preserve"}}) == "preserve", "reads preserve")
	check(Vault.vault_choice({"underroot_act": {"schema": 1, "stage": 4, "choice": "share"}}) == "share", "reads share")
	check(Vault.vault_choice({"underroot_act": {"schema": 1, "stage": 4, "choice": "bogus"}}) == "", "rejects bogus choice")
	check(Vault.reveal_line({}).contains("Both rows are lit"), "neutral reveal")
	check(Vault.reveal_line({"underroot_act": {"stage": 4, "choice": "preserve"}}).contains("sealed, exact, and lit"), "preserve echo")
	check(Vault.reveal_line({"underroot_act": {"stage": 4, "choice": "share"}}).contains("the pattern travels"), "share echo")
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("ch4_vault.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)
	check(Vault.objective(g.flags).is_empty(), "no objective before survey note")
	g.dungeon._move(Vault.AT)
	check(Vault.prompt(g) == "", "not offered before survey note")
	g.flags.chests.append(Vault.SURVEY)
	check(Vault.objective(g.flags).size() == 3, "objective after survey note")
	check(g.nearby_prompt().contains("The Lantern Vault"), "vault prompt after survey note")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Vault.done(g.flags), "intro writes no state")
	check(g.nearby_prompt().contains("Preserve, or share"), "choice prompt after intro")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Vault.done(g.flags), "rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Vault.DONE in saved.flags.chests, "prior save intact")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Vault.done(g.flags), "reveal committed")
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Vault.DONE) == 1, "reveal recorded once")
	check(not g.flags.has("underroot_act"), "choice state never written")
	check(Vault.objective(g.flags).is_empty(), "objective clears after reveal")
	check(g.nearby_prompt().contains("Two rows of lanterns"), "reread prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Vault.DONE) == 1, "idempotent re-interact")
	check(int(g.flags.coins) == coins, "no coin reward")
	for key in [Vault.DONE, Vault.SURVEY]:
		g.flags.chests.erase(key)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(Vault.INTRO.contains("two rows of lanterns"), "two rows staged")
	check(Vault.INTRO.contains("Your Chorling walks the gap"), "chorling moment")
	check(Vault.REVEAL.contains("preserve the transcription"), "preserve framed")
	check(Vault.REVEAL.contains("share it, copy it out"), "share framed")
	check(Vault.REVEAL.contains("Both keepers were right"), "neither villain")
	check(Vault.REVEAL.contains("A route is not a place. A route is a promise."), "route promise carving")
	check(Vault.REVEAL.contains("both flames stand up"), "ends on a light")
	check(Vault.AGAIN.contains("route is a promise"), "again variant")
	for word in ["Listener", "XII", "Court of Listeners", "energy source", "Hollow Hand made", "the rats did", "the owls did", "the salamanders did", "caged", "Bell maker", "wall builder"]:
		check(not Vault.INTRO.contains(word) and not Vault.REVEAL.contains(word) and not Vault.AGAIN.contains(word), "no mystery answer: " + word)
	print("ch4 lantern vault smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
