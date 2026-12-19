extends SceneTree
## Prologue second-cup beat: gated after dawn tending is done,
## notice the far side's green cup beside Fern's blue one, tell
## Fern, two-cup keepsake repeat. Transactional saves, one-time
## keys, no reward, ferry/pebble prompts never shadowed, legacy
## save without the keys still loads.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/prologue_second_cup_smoke.gd
const Main = preload("res://main.tscn")
const Cup = preload("res://scripts/prologue_second_cup.gd")
const Dawn = preload("res://scripts/prologue_dawn_tending.gd")
const Ferry = preload("res://scripts/prologue_ferry_bell.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CUP_FAIL " + label)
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
	g.save_path = folder.path_join("second_cup.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")

	# Locked until dawn tending is done: dawn keeps the sprig prompt.
	check(Cup.stage(g.flags) == "locked", "locked on fresh save")
	check(Cup.objective(g.flags).is_empty(), "no objective while locked")
	g.flags.chests.append(Ferry.ANSWERED)
	check(Cup.stage(g.flags) == "locked", "still locked before dawn tending")
	g.dungeon._move(Cup.SPRIG_AT)
	check(g.nearby_prompt().contains("Fern's sprig"), "dawn notice prompt unshadowed while locked")
	g.flags.chests.append(Dawn.NOTICED)
	check(Cup.stage(g.flags) == "locked", "still locked mid-dawn-beat")

	# Dawn done: notice stage takes the sprig prompt, discovery only.
	g.flags.chests.append(Dawn.TENDED)
	check(Cup.stage(g.flags) == "notice", "notice stage after dawn tended")
	check(Cup.objective(g.flags).is_empty(), "no objective before noticing")
	check(g.nearby_prompt().contains("second cup"), "notice prompt at sprig bed")

	# Save fault rolls the notice key back whole; prior save intact.
	check(g.save_game(), "pre-notice checkpoint")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Cup.NOTICED in g.flags.chests, "notice rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Cup.NOTICED in saved.flags.chests, "prior save intact after fault")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Cup.NOTICED in g.flags.chests, "notice committed on retry")
	check(g.hud.dialog_panel.visible, "notice dialogue shown")
	g.hud.dialog_panel.hide()
	saved = Store.read(g.save_path)
	check(saved is Dictionary and Cup.NOTICED in saved.flags.chests, "notice durable in save")
	check(Cup.stage(g.flags) == "tell", "tell stage after noticing")
	check(g.nearby_prompt().contains("Two cups"), "again prompt at sprig while carrying")

	# quest_info surfaces the errand only after the opening talk.
	g.flags.talked = true
	check(str(g.quest_info()[0]) == "The Second Cup", "quest_info points to Fern")

	# Tell Fern at her live (walking) position; no reward.
	var coins: int = int(g.flags.coins)
	g.dungeon._move(g.town.npc_position(Cup.FERN_ID))
	check(g.nearby_prompt().contains("Tell Fern about the second cup"), "tell prompt at Fern")
	g.interact()
	check(Cup.DONE in g.flags.chests, "done committed")
	check(Cup.stage(g.flags) == "done", "done stage")
	check(g.hud.dialog_panel.visible, "tell dialogue shown")
	g.hud.dialog_panel.hide()
	saved = Store.read(g.save_path)
	check(saved is Dictionary and Cup.DONE in saved.flags.chests, "done durable in save")
	check(Cup.objective(g.flags).is_empty(), "objective releases after telling")

	# Keepsake repeat: no duplicate keys, no coin reward.
	g.dungeon._move(Cup.SPRIG_AT)
	check(g.nearby_prompt().contains("blue cup and the green"), "keepsake prompt at sprig")
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Cup.NOTICED) == 1, "no duplicate noticed key")
	check(g.flags.chests.count(Cup.DONE) == 1, "no duplicate done key")
	check(int(g.flags.coins) == coins, "no coin reward")

	# Ferry and Pebble prompts are never shadowed.
	g.dungeon._move(Ferry.WALL_AT)
	check(g.nearby_prompt().contains("ferry bell"), "ferry prompt intact at emblem")
	g.flags.done = true
	g.dungeon._move(Vector3(-17.2, 0, -15.0))
	check(not g.nearby_prompt().contains("cup"), "cup prompt does not shadow pebble gate")

	# Legacy save without the keys loads and validates; beat locked
	# again until the dawn sequence is replayed on that save.
	for key in [Cup.NOTICED, Cup.DONE, Dawn.NOTICED, Dawn.TENDED, Ferry.ANSWERED]:
		g.flags.chests.erase(key)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(Cup.stage(g.flags) == "locked", "beat locked on legacy save")

	print("prologue second cup smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
