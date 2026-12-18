extends SceneTree
## Guardian shrines (Ch I, I-07): Frozen Peal shrine + Hoarwen marker
## (Rimeshelf), Thunder Toll shrine + Cog marker (Storm Crown). Sad-keeper
## framing, after-restoration variants, transactional saves, no duplicate
## keys, no rewards, legacy save without the keys still loads.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/guardian_shrines_smoke.gd
const Main = preload("res://main.tscn")
const Shrines = preload("res://scripts/guardian_shrines.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("GUARDIAN_SHRINES_FAIL " + label)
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
	g.save_path = folder.path_join("guardian_shrines.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)

	# Frozen Peal shrine: prompt, save-fault rollback, durable commit.
	g.dungeon._move(Shrines.FROZEN_SHRINE_AT)
	check(g.nearby_prompt().contains("Frozen Peal"), "frozen shrine prompt")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Shrines.FROZEN_SHRINE_SEEN in g.flags.chests, "frozen shrine rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Shrines.FROZEN_SHRINE_SEEN in saved.flags.chests, "prior save intact after fault")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Shrines.FROZEN_SHRINE_SEEN in g.flags.chests, "frozen shrine committed on retry")
	check(g.hud.dialog_panel.visible, "frozen shrine dialogue shown")
	g.hud.dialog_panel.hide()
	saved = Store.read(g.save_path)
	check(saved is Dictionary and Shrines.FROZEN_SHRINE_SEEN in saved.flags.chests, "frozen shrine durable in save")
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Shrines.FROZEN_SHRINE_SEEN) == 1, "no duplicate frozen shrine key")

	# After-restoration variant on a fresh key.
	g.flags.chests.erase(Shrines.FROZEN_SHRINE_SEEN)
	g.flags.bells_restored = ["rimewarden"]
	check(Shrines.FROZEN_AFTER_LINE.contains("a little less cold"), "frozen after line exists")
	g.interact()
	check(Shrines.FROZEN_SHRINE_SEEN in g.flags.chests, "frozen shrine recommitted after restoration")
	g.hud.dialog_panel.hide()

	# Hoarwen marker line.
	g.dungeon._move(Shrines.HOARWEN_MARKER_AT)
	check(g.nearby_prompt().contains("Hoarwen"), "hoarwen marker prompt")
	g.interact()
	check(Shrines.HOARWEN_MARKER_SEEN in g.flags.chests, "hoarwen marker committed")
	g.hud.dialog_panel.hide()
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Shrines.HOARWEN_MARKER_SEEN) == 1, "no duplicate hoarwen key")

	# Thunder Toll shrine, then after-restoration variant.
	g.dungeon._move(Shrines.THUNDER_SHRINE_AT)
	check(g.nearby_prompt().contains("Thunder Toll"), "thunder shrine prompt")
	g.interact()
	check(Shrines.THUNDER_SHRINE_SEEN in g.flags.chests, "thunder shrine committed")
	g.hud.dialog_panel.hide()
	g.flags.chests.erase(Shrines.THUNDER_SHRINE_SEEN)
	g.flags.bells_restored = ["rimewarden", "stormwarden"]
	check(Shrines.THUNDER_AFTER_LINE.contains("a little less startled"), "thunder after line exists")
	g.interact()
	check(Shrines.THUNDER_SHRINE_SEEN in g.flags.chests, "thunder shrine recommitted after restoration")
	g.hud.dialog_panel.hide()
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Shrines.THUNDER_SHRINE_SEEN) == 1, "no duplicate thunder shrine key")

	# Cog marker line.
	g.dungeon._move(Shrines.COG_MARKER_AT)
	check(g.nearby_prompt().contains("Cog"), "cog marker prompt")
	g.interact()
	check(Shrines.COG_MARKER_SEEN in g.flags.chests, "cog marker committed")
	g.hud.dialog_panel.hide()
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Shrines.COG_MARKER_SEEN) == 1, "no duplicate cog key")
	check(int(g.flags.coins) == coins, "no coin reward from shrines")

	# Early visitor still gets the warmer hearing once the bell rings:
	# quiet visit first, then restoration, with a save fault on the
	# warmer moment rolling back state and leaving the prior save intact.
	for key in [Shrines.FROZEN_SHRINE_SEEN, Shrines.FROZEN_SHRINE_RESTORED,
			Shrines.THUNDER_SHRINE_SEEN, Shrines.THUNDER_SHRINE_RESTORED]:
		g.flags.chests.erase(key)
	g.flags.bells_restored = []
	g.dungeon._move(Shrines.FROZEN_SHRINE_AT)
	g.interact()
	g.hud.dialog_panel.hide()
	check(Shrines.FROZEN_SHRINE_SEEN in g.flags.chests and not Shrines.FROZEN_SHRINE_RESTORED in g.flags.chests, "early frozen visit is the quiet hearing")
	g.flags.bells_restored = ["rimewarden"]
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault at restored shrine")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Shrines.FROZEN_SHRINE_RESTORED in g.flags.chests, "warmer hearing rolled back on save fault")
	saved = Store.read(g.save_path)
	check(saved is Dictionary and not Shrines.FROZEN_SHRINE_RESTORED in saved.flags.chests, "prior save intact after warmer fault")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove restored save fault")
	g.interact()
	check(Shrines.FROZEN_SHRINE_RESTORED in g.flags.chests, "warmer hearing committed on retry")
	check(g.hud.dialog_panel.visible, "warmer dialogue shown")
	g.hud.dialog_panel.hide()
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Shrines.FROZEN_SHRINE_RESTORED) == 1, "no duplicate warmer key")
	check(g.flags.chests.count(Shrines.FROZEN_SHRINE_SEEN) == 1, "seen key still single after warmer hearing")

	# The Rime Bell alone must not warm the Thunder Toll shrine.
	g.dungeon._move(Shrines.THUNDER_SHRINE_AT)
	g.interact()
	g.hud.dialog_panel.hide()
	check(Shrines.THUNDER_SHRINE_SEEN in g.flags.chests and not Shrines.THUNDER_SHRINE_RESTORED in g.flags.chests, "rime bell does not warm thunder shrine")
	g.flags.bells_restored = ["rimewarden", "stormwarden"]
	g.interact()
	g.hud.dialog_panel.hide()
	check(Shrines.THUNDER_SHRINE_RESTORED in g.flags.chests, "thunder warmer hearing after storm bell")
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Shrines.THUNDER_SHRINE_RESTORED) == 1, "no duplicate thunder warmer key")
	check(int(g.flags.coins) == coins, "still no coin reward from shrines")

	# Legacy save without the keys loads and validates; shrines still available.
	for key in [Shrines.FROZEN_SHRINE_SEEN, Shrines.FROZEN_SHRINE_RESTORED,
			Shrines.HOARWEN_MARKER_SEEN, Shrines.THUNDER_SHRINE_SEEN,
			Shrines.THUNDER_SHRINE_RESTORED, Shrines.COG_MARKER_SEEN]:
		g.flags.chests.erase(key)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	g.dungeon._move(Shrines.FROZEN_SHRINE_AT)
	check(g.nearby_prompt().contains("Frozen Peal"), "shrine available on legacy save")

	print("guardian shrines smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
