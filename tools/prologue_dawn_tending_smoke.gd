extends SceneTree
## Prologue dawn-tending beat: gated after the ferry bell is
## answered, notice Fern's sprig rooted/watered from the far side,
## tell Fern, blue-cup keepsake repeat. Transactional saves,
## one-time keys, no reward, ferry/pebble prompts never shadowed,
## legacy save without the keys still loads.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/prologue_dawn_tending_smoke.gd
const Main = preload("res://main.tscn")
const Dawn = preload("res://scripts/prologue_dawn_tending.gd")
const Ferry = preload("res://scripts/prologue_ferry_bell.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("DAWN_FAIL " + label)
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
	g.save_path = folder.path_join("dawn.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")

	# Locked before the ferry bell is answered: no prompt/objective.
	check(Dawn.stage(g.flags) == "locked", "locked before ferry answered")
	check(Dawn.objective(g.flags).is_empty(), "no objective while locked")
	g.dungeon._move(Dawn.SPRIG_AT)
	check(not g.nearby_prompt().contains("sprig"), "no sprig prompt while locked")
	g.flags.chests.append(Ferry.HEARD)
	g.flags.chests.append(Ferry.GREETED)
	check(Dawn.stage(g.flags) == "locked", "still locked mid-ferry-beat")

	# Answered: notice stage, discovery by prompt only.
	g.flags.chests.append(Ferry.ANSWERED)
	check(Dawn.stage(g.flags) == "notice", "notice stage after ferry answered")
	check(Dawn.objective(g.flags).is_empty(), "no objective before noticing")
	check(g.nearby_prompt().contains("Fern's sprig"), "notice prompt at sprig bed")

	# Save fault rolls the notice key back whole; prior save intact.
	check(g.save_game(), "pre-notice checkpoint")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Dawn.NOTICED in g.flags.chests, "notice rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Dawn.NOTICED in saved.flags.chests, "prior save intact after fault")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Dawn.NOTICED in g.flags.chests, "notice committed on retry")
	check(g.hud.dialog_panel.visible, "notice dialogue shown")
	g.hud.dialog_panel.hide()
	saved = Store.read(g.save_path)
	check(saved is Dictionary and Dawn.NOTICED in saved.flags.chests, "notice durable in save")
	check(Dawn.stage(g.flags) == "tell", "tell stage after noticing")
	check(g.nearby_prompt().contains("sprig at the wall"), "again prompt at sprig while carrying")

	# quest_info surfaces the errand only after the opening talk.
	g.flags.talked = true
	check(str(g.quest_info()[0]) == "Dawn Tending", "quest_info points to Fern")

	# Tell Fern at her live (walking) position; no reward.
	var coins: int = int(g.flags.coins)
	g.dungeon._move(g.town.npc_position(Dawn.FERN_ID))
	check(g.nearby_prompt().contains("Tell Fern about the sprig"), "tell prompt at Fern")
	g.interact()
	check(Dawn.TENDED in g.flags.chests, "tended committed")
	check(Dawn.stage(g.flags) == "tended", "tended stage")
	check(g.hud.dialog_panel.visible, "tell dialogue shown")
	g.hud.dialog_panel.hide()
	saved = Store.read(g.save_path)
	check(saved is Dictionary and Dawn.TENDED in saved.flags.chests, "tended durable in save")
	check(Dawn.objective(g.flags).is_empty(), "objective releases after telling")

	# Keepsake repeat: no duplicate keys, no coin reward.
	g.dungeon._move(Dawn.SPRIG_AT)
	check(g.nearby_prompt().contains("blue cup"), "keepsake prompt at sprig")
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Dawn.NOTICED) == 1, "no duplicate noticed key")
	check(g.flags.chests.count(Dawn.TENDED) == 1, "no duplicate tended key")
	check(int(g.flags.coins) == coins, "no coin reward")

	# Ferry and Pebble prompts are never shadowed.
	g.dungeon._move(Ferry.WALL_AT)
	check(g.nearby_prompt().contains("ferry bell"), "ferry prompt intact at emblem")
	g.flags.done = true
	g.dungeon._move(Vector3(-17.2, 0, -15.0))
	check(not g.nearby_prompt().contains("sprig"), "dawn prompt does not shadow pebble gate")

	# Legacy save without the keys loads and validates; beat locked
	# again until the ferry sequence is replayed on that save.
	for key in [Dawn.NOTICED, Dawn.TENDED, Ferry.HEARD, Ferry.GREETED, Ferry.ANSWERED]:
		g.flags.chests.erase(key)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(Dawn.stage(g.flags) == "locked", "beat locked on legacy save")

	print("prologue dawn tending smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
