extends SceneTree
## Prologue parcel beat: find at the stopped wheel, carry to Wren,
## transactional saves, no duplicate keys, Wren's ordinary talk is
## never shadowed, legacy save without the keys still loads.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/prologue_parcel_smoke.gd
const Main = preload("res://main.tscn")
const Parcel = preload("res://scripts/prologue_parcel.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("PARCEL_FAIL " + label)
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
	g.save_path = folder.path_join("parcel.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")

	# Opening untouched: no objective hijack, Wren talk prompt intact.
	check(Parcel.stage(g.flags) == "find", "find stage at start")
	check(Parcel.objective(g.flags).is_empty(), "no objective before find")
	g.dungeon._move(Parcel.WREN_AT)
	check(g.nearby_prompt().contains("Talk to Elder Wren"), "wren talk not shadowed before find")
	check(str(g.quest_info()[0]) == "The Stopped Wheel", "opening objective intact")

	# Find at the wheel; save fault rolls back, retry commits durably.
	g.dungeon._move(Parcel.PARCEL_AT)
	check(g.nearby_prompt().contains("parcel by the stopped wheel"), "parcel prompt at wheel")
	check(g.save_game(), "pre-find checkpoint")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Parcel.FOUND in g.flags.chests, "find rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Parcel.FOUND in saved.flags.chests, "prior save intact after fault")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Parcel.FOUND in g.flags.chests, "found committed on retry")
	check(g.hud.dialog_panel.visible, "find dialogue shown")
	g.hud.dialog_panel.hide()
	saved = Store.read(g.save_path)
	check(saved is Dictionary and Parcel.FOUND in saved.flags.chests, "found durable in save")
	check(Parcel.stage(g.flags) == "deliver", "deliver stage after find")
	check(Parcel.objective(g.flags)[2] == Parcel.WREN_AT, "objective points to Wren")

	# quest_info surfaces the carry only after the opening talk.
	g.flags.talked = true
	check(str(g.quest_info()[0]).contains("Parcel"), "quest_info points to Wren while carrying")

	# Deliver to Wren; prompt replaces talk only while carrying.
	g.dungeon._move(Parcel.WREN_AT)
	check(g.nearby_prompt().contains("Show Wren the parcel"), "delivery prompt at Wren")
	g.interact()
	check(Parcel.DELIVERED in g.flags.chests, "delivered committed")
	check(Parcel.stage(g.flags) == "delivered", "delivered stage")
	check(g.hud.dialog_panel.visible, "deliver dialogue shown")
	g.hud.dialog_panel.hide()
	saved = Store.read(g.save_path)
	check(saved is Dictionary and Parcel.DELIVERED in saved.flags.chests, "delivered durable in save")
	check(Parcel.objective(g.flags).is_empty(), "objective releases after delivery")
	check(g.nearby_prompt().contains("Talk to Elder Wren"), "wren talk restored after delivery")

	# Repeat visits: again-lines only, no duplicates, no rewards.
	var coins: int = int(g.flags.coins)
	g.dungeon._move(Parcel.PARCEL_AT)
	check(g.nearby_prompt().contains("little bell"), "again prompt at wheel")
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Parcel.FOUND) == 1, "no duplicate found key")
	check(g.flags.chests.count(Parcel.DELIVERED) == 1, "no duplicate delivered key")
	check(int(g.flags.coins) == coins, "no coin reward")

	# A save already past the rain can still play it as a keepsake.
	g.flags.chests.erase(Parcel.FOUND)
	g.flags.chests.erase(Parcel.DELIVERED)
	g.flags.done = true
	check(Parcel.stage(g.flags) == "find", "beat available after rain")
	g.interact()
	g.hud.dialog_panel.hide()
	check(Parcel.FOUND in g.flags.chests, "find works after rain")

	# Legacy save without the keys loads and validates.
	g.flags.chests.erase(Parcel.FOUND)
	g.flags.chests.erase(Parcel.DELIVERED)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(Parcel.stage(g.flags) == "find", "beat available on legacy save")

	print("prologue parcel smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
