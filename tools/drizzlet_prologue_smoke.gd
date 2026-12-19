extends SceneTree
## Drizzlet prologue join (backlog #2): first Dewberry offer in the
## Weeping Roots is a join scene that sets companion/chorlings exactly
## once transactionally; repeat offers never double-charge or replay;
## existing saves with Drizzlet already befriended (incl. the pre-
## Chorlings flags.drizzlet migration) are unaffected; other Chorlings
## keep the generic flow; a save fault rolls the whole join back.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/drizzlet_prologue_smoke.gd
const Main = preload("res://main.tscn")
const Join = preload("res://scripts/drizzlet_prologue.gd")
const Data = preload("res://scripts/data.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("DRIZZLET_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return

	# Module predicates: only Drizzlet's first, unseen offer is the join.
	var fresh := {"chorlings": [], "companion": "", "chests": []}
	check(Join.first_join(fresh, "drizzlet"), "fresh Drizzlet offer is the prologue join")
	check(not Join.first_join(fresh, "puffernote"), "other Chorlings keep generic flow")
	check(not Join.first_join({"chorlings": ["drizzlet"], "chests": []}, "drizzlet"),
		"already-befriended Drizzlet never replays the join")
	check(not Join.first_join({"chorlings": [], "chests": [Join.KEY]}, "drizzlet"),
		"seen join scene never replays")
	check(Join.wren_tower_line(fresh).contains("bring a dewberry to the Drizzlet"),
		"Wren still points a new Bellkeeper to Drizzlet")
	check(not Join.wren_tower_line({"chorlings": ["drizzlet"]}).contains("bring a dewberry"),
		"Wren stops asking once Drizzlet has joined")

	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("drizzlet_prologue.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")

	# Join once: named prompt, one Dewberry, companion set, scene shown.
	g.flags.dew = 2
	g.chorlings.drizzlet.global_position = Data.CHORLINGS.drizzlet.spot
	g.dungeon._move(Data.CHORLINGS.drizzlet.spot + Vector3(0.8, 0, 0))
	check(g.nearby_prompt() == "[E]  Offer a Dewberry to Drizzlet", "named prologue offer prompt")
	var coins: int = int(g.flags.coins)
	g.interact()
	check(g.flags.companion == "drizzlet", "companion set to Drizzlet on join")
	check(g.flags.chorlings.count("drizzlet") == 1, "Drizzlet befriended exactly once")
	check(int(g.flags.dew) == 1, "exactly one Dewberry offered")
	check(g.flags.chests.count(Join.KEY) == 1, "join key recorded exactly once")
	check(g.hud.dialog_panel.visible and g.hud.dialog_name.text == "Drizzlet"
		and g.hud.dialog_label.text == Join.JOIN_LINE, "join dialogue shown")
	check(int(g.flags.coins) == coins, "no coin reward on join")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and Join.KEY in saved.flags.chests
		and saved.flags.companion == "drizzlet" and "drizzlet" in saved.flags.chorlings,
		"join durable in save")
	g.hud.dialog_panel.hide()

	# Repeat offer: no double-befriend, no second Dewberry, no replay.
	g.chorlings.drizzlet.global_position = Data.CHORLINGS.drizzlet.spot
	g.dungeon._move(Data.CHORLINGS.drizzlet.spot + Vector3(0.8, 0, 0))
	check(not g.nearby_prompt().contains("Offer a Dewberry"), "no offer prompt after join")
	check(not g.befriend(), "repeat befriend refused")
	check(int(g.flags.dew) == 1 and g.flags.chorlings.count("drizzlet") == 1
		and g.flags.chests.count(Join.KEY) == 1, "repeat offer charges and records nothing")
	check(not g.hud.dialog_panel.visible, "join dialogue does not replay")

	# Other Chorlings unchanged: generic befriend, no join scene/key.
	g.chorlings.puffernote.global_position = Data.CHORLINGS.puffernote.spot
	g.dungeon._move(Data.CHORLINGS.puffernote.spot + Vector3(0.8, 0, 0))
	check(g.befriend(), "Puffernote still befriends generically")
	check(g.flags.companion == "puffernote" and int(g.flags.dew) == 0, "generic companion/dew flow")
	check(g.flags.chests.count(Join.KEY) == 1 and not g.hud.dialog_panel.visible,
		"generic befriend adds no join key or dialogue")

	# Existing save: Drizzlet owned, another companion walking, no key.
	# Loading and standing at the old spot must change nothing.
	g.flags.chorlings = ["drizzlet", "mossbell"]
	g.flags.companion = "mossbell"
	g.flags.chests.erase(Join.KEY)
	g.flags.dew = 1
	check(g.save_game(), "existing-save checkpoint writes")
	check(g.load_game(), "existing save loads")
	check(g.flags.companion == "mossbell" and g.flags.chorlings.count("drizzlet") == 1,
		"existing companion/ownership preserved on load")
	check(not Join.KEY in g.flags.chests, "no retroactive join key on existing save")
	g.chorlings.drizzlet.global_position = Data.CHORLINGS.drizzlet.spot
	g.dungeon._move(Data.CHORLINGS.drizzlet.spot + Vector3(0.8, 0, 0))
	check(not g.befriend() and int(g.flags.dew) == 1 and g.flags.companion == "mossbell",
		"existing save cannot double-befriend Drizzlet")

	# Legacy pre-Chorlings save: flags.drizzlet migration still lands
	# as befriended companion, without inventing the join scene.
	g.flags.chorlings = []
	g.flags.companion = ""
	g.flags["drizzlet"] = true
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy save loads")
	check(g.flags.chorlings == ["drizzlet"] and g.flags.companion == "drizzlet",
		"legacy drizzlet flag migrates to companion")
	check(not Join.KEY in g.flags.chests, "legacy migration adds no join key")

	# Rollback: a save fault undoes Dewberry, companion and key together;
	# the prior checkpoint stays intact and a retry joins exactly once.
	g.flags.chorlings = []
	g.flags.companion = ""
	g.flags.dew = 1
	check(g.save_game(), "pre-join checkpoint")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.chorlings.drizzlet.global_position = Data.CHORLINGS.drizzlet.spot
	g.dungeon._move(Data.CHORLINGS.drizzlet.spot + Vector3(0.8, 0, 0))
	check(not g.befriend(), "join refused when save fails")
	check(int(g.flags.dew) == 1 and g.flags.chorlings.is_empty()
		and g.flags.companion == "" and not Join.KEY in g.flags.chests,
		"failed join rolls back dew, chorlings, companion and key")
	check(not g.hud.dialog_panel.visible, "no join dialogue on rolled-back join")
	saved = Store.read(g.save_path)
	check(saved is Dictionary and saved.flags.chorlings.is_empty()
		and not Join.KEY in saved.flags.chests, "prior save intact after fault")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	check(g.befriend(), "join succeeds on retry")
	check(g.flags.companion == "drizzlet" and int(g.flags.dew) == 0
		and g.flags.chests.count(Join.KEY) == 1, "retry joins exactly once")
	g.hud.dialog_panel.hide()

	print("drizzlet prologue smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
