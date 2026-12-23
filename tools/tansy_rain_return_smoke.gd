extends SceneTree
## Tansy crooked Rain Bell (I-04) + rain-return gathering (I-06):
## forge craft is transactional and optional (workbench path untouched),
## a bell crafted elsewhere still gets Tansy's moment, the gathering waits
## for the rain (flags.warden), no duplicates, no rewards, legacy saves
## without the keys still load, Tansy's shop prompt returns afterwards.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/tansy_rain_return_smoke.gd
const Main = preload("res://main.tscn")
const Beat = preload("res://scripts/tansy_rain_return.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("TANSY_RAIN_FAIL " + label)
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
	g.save_path = folder.path_join("tansy_rain_return.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)

	# Waiting: no materials, no forge prompt, Tansy's shop prompt intact,
	# and the gathering does not exist before the rain.
	check(Beat.forge_stage(g.flags) == "waiting", "waiting without materials")
	check(Beat.gathering_stage(g.flags) == "before", "gathering before rain")
	g.dungeon._move(Beat.FORGE_AT)
	check(not g.nearby_prompt().contains("Forge the Rain Bell"), "no forge prompt while waiting")
	g.dungeon._move(Beat.GATHERING_AT)
	check(not g.nearby_prompt().contains("Stand in the rain"), "no gathering prompt before rain")

	# Ready: forge prompt appears; save fault rolls back materials, bell,
	# and story key together, prior save intact.
	g.flags.wood = 5
	g.flags.silver = 4
	check(Beat.forge_stage(g.flags) == "ready", "ready with materials")
	g.dungeon._move(Beat.FORGE_AT)
	check(g.nearby_prompt().contains("Forge the Rain Bell with Tansy"), "forge prompt when ready")
	check(g.save_game(), "pre-forge checkpoint")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not g.flags.rain_bell, "bell rolled back on save fault")
	check(int(g.flags.wood) == 5 and int(g.flags.silver) == 4, "materials retained on save fault")
	check(not Beat.FORGED in g.flags.chests, "forge key rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not bool(saved.flags.rain_bell), "prior save intact after fault")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")

	# Retry: bell forged crooked, exact costs deducted, dialogue shown,
	# key durable, no coin reward.
	g.interact()
	check(g.flags.rain_bell, "rain bell forged with Tansy")
	check(int(g.flags.wood) == 2 and int(g.flags.silver) == 2, "exact material costs deducted")
	check(Beat.FORGED in g.flags.chests, "forge key committed")
	check(g.hud.dialog_panel.visible, "forge dialogue shown")
	g.hud.dialog_panel.hide()
	saved = Store.read(g.save_path)
	check(saved is Dictionary and Beat.FORGED in saved.flags.chests and bool(saved.flags.rain_bell), "forge durable in save")
	check(Beat.forge_stage(g.flags) == "after", "after stage post-forge")
	check(int(g.flags.coins) == coins, "no coin reward for forging")

	# Afterwards Tansy's normal prompt is back (shop not shadowed).
	g.dungeon._move(Vector3(-4.2, 0, 8.4))
	check(g.nearby_prompt().contains("Talk to Tansy"), "tansy shop prompt restored after beat")

	# Gathering: rain returns (warden), prompt on the green, save fault
	# rolls the key back, retry commits, reread adds no duplicate.
	g.flags.warden = true
	check(Beat.gathering_stage(g.flags) == "gathering", "gathering stage after rain")
	g.dungeon._move(Beat.GATHERING_AT)
	check(g.nearby_prompt().contains("Stand in the rain"), "gathering prompt after rain")
	check(g.save_game(), "pre-gathering checkpoint")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject gathering save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Beat.GATHERED in g.flags.chests, "gathering rolled back on save fault")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove gathering save fault")
	g.interact()
	check(Beat.GATHERED in g.flags.chests, "gathering committed on retry")
	check(g.hud.dialog_panel.visible, "gathering dialogue shown")
	g.hud.dialog_panel.hide()
	check(Beat.gathering_stage(g.flags) == "again", "again stage after gathering")
	g.dungeon._move(Vector3(2.0, 0, 7.0))
	check(not g.nearby_prompt().contains("village green"), "repeat line leaves the Lebellia gate alone")
	g.dungeon._move(Beat.GATHERING_AT)
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Beat.GATHERED) == 1, "no duplicate gathering key")
	check(g.flags.chests.count(Beat.FORGED) == 1, "no duplicate forge key")
	check(int(g.flags.coins) == coins, "no coin reward for gathering")

	# Bell crafted elsewhere (workbench path): Tansy still gets her moment,
	# and it costs no materials.
	g.flags.chests.erase(Beat.FORGED)
	check(Beat.forge_stage(g.flags) == "heard", "heard stage for workbench bell")
	g.dungeon._move(Beat.FORGE_AT)
	check(g.nearby_prompt().contains("Show Tansy the Rain Bell"), "heard prompt at forge")
	var wood_before: int = int(g.flags.wood)
	g.interact()
	g.hud.dialog_panel.hide()
	check(Beat.FORGED in g.flags.chests, "heard moment committed")
	check(int(g.flags.wood) == wood_before, "heard moment costs no materials")

	# Legacy save without either key loads; beats re-offer cleanly.
	g.flags.chests.erase(Beat.FORGED)
	g.flags.chests.erase(Beat.GATHERED)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(Beat.forge_stage(g.flags) == "heard", "legacy save re-offers heard moment")
	check(Beat.gathering_stage(g.flags) == "gathering", "legacy save re-offers gathering")

	# Bible wording pinned: crooked song, Mina, Bramble, ends on a light.
	check(Beat.FORGE_LINE.contains("sing a little crooked"), "forge line crooked wording")
	check(Beat.FORGE_LINE.contains("It sounds like us"), "forge line sounds-like-us wording")
	check(Beat.GATHERING_LINE.contains("It's been so long since I got wet"), "mina rain wording")
	check(Beat.GATHERING_LINE.contains("My stock will get soggy. Wonderful."), "bramble rain wording")
	check(Beat.GATHERING_LINE.contains("crooked and wonderful"), "gathering crooked-and-wonderful wording")

	print("tansy rain return smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
