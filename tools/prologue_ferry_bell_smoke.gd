extends SceneTree
## Prologue ferry-bell beat: listen at the garden wall, carry the
## greeting to Fern, plant the sprig and knock twice. Transactional
## saves, testimony recorded once, opening/pebble prompts never
## shadowed, legacy save without the keys still loads.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/prologue_ferry_bell_smoke.gd
const Main = preload("res://main.tscn")
const Ferry = preload("res://scripts/prologue_ferry_bell.gd")
const Lore = preload("res://scripts/lore.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("FERRY_FAIL " + label)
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
	g.save_path = folder.path_join("ferry.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	check(Lore.VOICES.has(Ferry.VOICE_ID), "voice exists in lore")

	# Opening untouched: no objective hijack before listening.
	check(Ferry.stage(g.flags) == "listen", "listen stage at start")
	check(Ferry.objective(g.flags).is_empty(), "no objective before hearing")
	check(str(g.quest_info()[0]) == "The Stopped Wheel", "opening objective intact")

	# Listen at the wall; save fault rolls back key AND testimony.
	g.dungeon._move(Ferry.WALL_AT)
	check(g.nearby_prompt().contains("Listen at the garden wall"), "listen prompt at wall")
	check(g.save_game(), "pre-hear checkpoint")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Ferry.HEARD in g.flags.chests, "hear rolled back on save fault")
	check(not Ferry.VOICE_ID in g.flags.testimonies, "testimony rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Ferry.HEARD in saved.flags.chests, "prior save intact after fault")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Ferry.HEARD in g.flags.chests, "heard committed on retry")
	check(g.flags.testimonies.count(Ferry.VOICE_ID) == 1, "testimony recorded once")
	check(g.hud.dialog_panel.visible, "hear dialogue shown")
	g.hud.dialog_panel.hide()
	saved = Store.read(g.save_path)
	check(saved is Dictionary and Ferry.HEARD in saved.flags.chests, "heard durable in save")
	check(saved is Dictionary and Ferry.VOICE_ID in saved.flags.testimonies, "testimony durable in save")
	check(Ferry.stage(g.flags) == "greet", "greet stage after hearing")
	check(g.nearby_prompt().contains("ferry bell"), "again prompt at wall while carrying")

	# quest_info surfaces the errand only after the opening talk.
	g.flags.talked = true
	check(str(g.quest_info()[0]) == "The Ferry Bell", "quest_info points to Fern")

	# Greet Fern at her live (walking) position.
	g.dungeon._move(g.town.npc_position(Ferry.FERN_ID))
	check(g.nearby_prompt().contains("Tell Fern"), "greet prompt at Fern")
	g.interact()
	check(Ferry.GREETED in g.flags.chests, "greeted committed")
	check(Ferry.stage(g.flags) == "answer", "answer stage after greeting")
	check(g.hud.dialog_panel.visible, "greet dialogue shown")
	g.hud.dialog_panel.hide()
	check(Ferry.objective(g.flags)[2] == Ferry.WALL_AT, "objective points back to wall")

	# Answer at the wall; no reward, no duplicates on repeats.
	var coins: int = int(g.flags.coins)
	g.dungeon._move(Ferry.WALL_AT)
	check(g.nearby_prompt().contains("Plant the sprig"), "answer prompt at wall")
	g.interact()
	check(Ferry.ANSWERED in g.flags.chests, "answered committed")
	check(Ferry.stage(g.flags) == "answered", "answered stage")
	check(g.hud.dialog_panel.visible, "answer dialogue shown")
	g.hud.dialog_panel.hide()
	saved = Store.read(g.save_path)
	check(saved is Dictionary and Ferry.ANSWERED in saved.flags.chests, "answered durable in save")
	check(Ferry.objective(g.flags).is_empty(), "objective releases after answering")
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Ferry.HEARD) == 1, "no duplicate heard key")
	check(g.flags.chests.count(Ferry.GREETED) == 1, "no duplicate greeted key")
	check(g.flags.chests.count(Ferry.ANSWERED) == 1, "no duplicate answered key")
	check(g.flags.testimonies.count(Ferry.VOICE_ID) == 1, "no duplicate testimony")
	check(int(g.flags.coins) == coins, "no coin reward")

	# Pebble's gate prompt is never shadowed, even post-rain.
	g.flags.done = true
	g.dungeon._move(Vector3(-17.2, 0, -15.0))
	check(g.nearby_prompt().contains("wet grass") or g.nearby_prompt().contains("garden wall"), "pebble gate prompt intact")
	check(not g.nearby_prompt().contains("ferry"), "ferry prompt does not shadow pebble gate")

	# A save past Pebble's return can still hear the bell (keepsake),
	# and a legacy save without the keys loads and validates.
	for key in [Ferry.HEARD, Ferry.GREETED, Ferry.ANSWERED]:
		g.flags.chests.erase(key)
	g.flags.testimonies.erase(Ferry.VOICE_ID)
	g.flags.chests.append("pebble_returned")
	check(Ferry.stage(g.flags) == "listen", "beat available after pebble return")
	g.dungeon._move(Ferry.WALL_AT)
	g.interact()
	g.hud.dialog_panel.hide()
	check(Ferry.HEARD in g.flags.chests, "hear works after pebble return")
	for key in [Ferry.HEARD, "pebble_returned"]:
		g.flags.chests.erase(key)
	g.flags.testimonies.erase(Ferry.VOICE_ID)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(Ferry.stage(g.flags) == "listen", "beat available on legacy save")

	print("prologue ferry bell smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
