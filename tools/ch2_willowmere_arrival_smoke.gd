extends SceneTree
## Chapter II Willowmere arrival bundle: kettle sit-and-wait at the landing
## (two-step, walk-away-safe, never a gate), tide-letter scene with Bracken
## (either order), transactional saves with rollback, close-range rereads
## that leave ferry/market prompts intact, no reward, legacy save without
## the keys still loads.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/ch2_willowmere_arrival_smoke.gd
const Main = preload("res://main.tscn")
const Arrival = preload("res://scripts/willowmere_arrival.gd")
const Willow = preload("res://scripts/willowmere.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH2_WILLOWMERE_ARRIVAL_FAIL " + label)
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
	g.save_path = folder.path_join("ch2_willowmere_arrival.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)

	# Fresh arrival: kettle first in the objective, ferry unshadowed.
	check(Arrival.stage(g.flags) == "landing", "landing stage fresh")
	check(Arrival.objective(g.flags)[2] == Arrival.KETTLE_AT, "objective points at kettle")
	g.dungeon._move(Willow.landing())
	check(Willow.prompt(g).contains("Return to Chimecross"), "ferry prompt intact at landing")
	check(not g.nearby_prompt().contains("kettle"), "arrival does not shadow landing prompt")
	check(Arrival.prompt(g) == "", "no arrival prompt at ferry spot")

	# Sit, walk away, come back: waiting costs nothing, no key yet.
	g.dungeon._move(Arrival.KETTLE_AT)
	check(g.nearby_prompt().contains("Sit by the kettle"), "sit prompt at kettle")
	g.interact()
	check(g.hud.dialog_panel.visible, "sit dialogue shown")
	g.hud.dialog_panel.hide()
	check(not Arrival.KETTLE in g.flags.chests, "sitting writes no save key")
	check(g.nearby_prompt().contains("Wait for the kettle"), "wait prompt after sitting")
	g.dungeon._move(Willow.landing())
	check(Arrival.prompt(g) == "" and Willow.prompt(g).contains("Return to Chimecross"), "can walk away mid-wait to ferry")

	# Save fault on completion rolls back; retry commits.
	g.dungeon._move(Arrival.KETTLE_AT)
	check(g.save_game(), "pre-kettle checkpoint")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Arrival.KETTLE in g.flags.chests, "kettle rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Arrival.KETTLE in saved.flags.chests, "prior save intact after fault")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Arrival.KETTLE in g.flags.chests, "kettle committed on retry")
	check(g.hud.dialog_panel.visible, "kettle dialogue shown")
	g.hud.dialog_panel.hide()
	saved = Store.read(g.save_path)
	check(saved is Dictionary and Arrival.KETTLE in saved.flags.chests, "kettle durable in save")
	check(Arrival.stage(g.flags) == "tide", "tide stage after kettle")
	check(Arrival.objective(g.flags)[2] == Arrival.BOTTLE_AT, "objective points at bottles")

	# Tide-letters with Bracken; market record still reachable nearby.
	g.dungeon._move(Willow.CENTRE + Willow.SITES["willowmere_market"].at)
	check(g.nearby_prompt().contains("Market Memory"), "market record prompt intact")
	g.dungeon._move(Arrival.BOTTLE_AT)
	check(g.nearby_prompt().contains("tide-letters"), "tide prompt at bottle rack")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject tide save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Arrival.TIDE in g.flags.chests, "tide rolled back on save fault")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove tide save fault")
	g.interact()
	check(Arrival.TIDE in g.flags.chests, "tide committed on retry")
	check(g.hud.dialog_panel.visible, "tide dialogue shown")
	g.hud.dialog_panel.hide()
	check(Arrival.stage(g.flags) == "arrived", "arrived stage after both beats")
	check(Arrival.objective(g.flags).is_empty(), "no objective after arrival")

	# Repeat visits: close-range rereads, no duplicate keys, no reward.
	check(g.nearby_prompt().contains("tide-letter rack"), "tide reread prompt at rack")
	g.interact()
	check(g.hud.dialog_panel.visible, "tide reread dialogue shown")
	g.hud.dialog_panel.hide()
	g.dungeon._move(Arrival.KETTLE_AT)
	check(g.nearby_prompt().contains("landing kettle"), "kettle reread prompt")
	g.interact()
	check(g.hud.dialog_panel.visible, "kettle reread dialogue shown")
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Arrival.KETTLE) == 1, "no duplicate kettle key")
	check(g.flags.chests.count(Arrival.TIDE) == 1, "no duplicate tide key")
	check(int(g.flags.coins) == coins, "no coin reward")
	# Standing back from the kettle leaves the ferry reachable as usual.
	g.dungeon._move(Arrival.KETTLE_AT + Vector3(0, 0, 1.8))
	check(Arrival.prompt(g) == "", "no reread prompt at standing-back distance")

	# Either order: tide first on a fresh-shaped save still works.
	g.flags.chests.erase(Arrival.KETTLE)
	g.flags.chests.erase(Arrival.TIDE)
	check(Arrival.stage(g.flags) == "landing", "legacy-shaped stage")
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	g.dungeon._move(Arrival.BOTTLE_AT)
	g.interact()
	g.hud.dialog_panel.hide()
	check(Arrival.TIDE in g.flags.chests and not Arrival.KETTLE in g.flags.chests, "tide-first order commits")
	check(Arrival.stage(g.flags) == "kettle", "kettle still offered after tide-first")

	# Dialogue pins: chain of whispers + both-honest, no mystery answered.
	check(Arrival.TIDE_LINE.contains("frog to turtle"), "chain of whispers present")
	check(Arrival.TIDE_LINE.contains("Both honest"), "oral/written both honest present")
	check(Arrival.KETTLE_DONE.contains("landing lantern"), "ends on a light")

	print("ch2 willowmere arrival smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
