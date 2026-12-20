extends SceneTree
## Frog allies retire (backlog #52): all five species companions
## exist (Orra/Rook/Rowan/Marl/Vega), so per the story bible's
## owner-confirmed party rules the old frog-calling recruits leave
## the Chimecross square. The five callings remain the hero's own
## starting kits; the one companion slot belongs to the species
## friends, each gated on their ask-to-walk. Old saves whose
## companion was a frog calling load with the slot open (or keep
## their species companion), never broken.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/companion_frog_retirement_smoke.gd
const Main = preload("res://main.tscn")
const Data = preload("res://scripts/data.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("FROG_RETIREMENT_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	check(Data.COMPANIONS.size() == 5, "five species companions exist")
	check(Data.PARTY_SIZE == 1, "party of two: one companion slot")
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("frog_retirement.json")
	g.new_game("bellstaff")
	g.started = true
	g.flags["lebellia_intro_seen"] = true
	g.flags["chimecross_intro_seen"] = true
	g.flags["cloudgrove_intro_seen"] = true
	# No frog-calling allies anywhere; allies are the five friends.
	check(g.allies.size() == 5, "exactly five allies")
	for a in g.allies:
		check(a.class_id in Data.COMPANIONS, "ally %s is a species companion" % a.class_id)
		check(not a.class_id in Data.CLASSES, "ally %s is not a frog calling" % a.class_id)
	# The square offers no recruit any more.
	for spot in g.RECRUIT_SPOTS:
		g.dungeon._move(spot)
		await process_frame
		check(not g.nearby_prompt().contains("Walk with"), "no square recruit prompt at %s" % spot)
	check(g.party_count() == 0, "companion slot starts open")
	# A species friend still joins after her ask-to-walk.
	g.flags.chests.append("orra_ask_promised")
	var orra: Node = null
	for a in g.allies:
		if a.class_id == "orra":
			orra = a
	for i in 60:
		await process_frame
		if orra != null and orra.visible:
			break
	check(orra != null and orra.visible, "orra waits after her promise")
	g.dungeon._move(orra.home)
	check(g.nearby_prompt().contains("Walk with Orra"), "walk-with prompt for orra")
	g.interact()
	g.hud.dialog_panel.hide()
	check(orra.recruited and g.party_count() == 1, "orra joins, party of two")
	check(g.save_game(), "save with orra")
	var saved: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(g.save_path))
	check(saved.get("party", []) == ["orra"], "saved party is species-only")
	# Old save: frog companion only -> loads, slot open, not broken.
	var old := FileAccess.open(g.save_path, FileAccess.WRITE)
	old.store_string(JSON.stringify({"class": "bellstaff", "level": 5, "xp": 0, "flags": {"chests": []}, "waystones": ["Chimecross"], "builds": {}, "pos": [0, 5], "party": ["hammer"], "options": {}}))
	old.close()
	check(g.load_game(), "old frog-companion save loads")
	check(g.party_count() == 0, "frog companion retired, slot open")
	check(g.current_companion() == null, "no phantom companion after migration")
	# Old save: frog + species -> species friend keeps the slot.
	old = FileAccess.open(g.save_path, FileAccess.WRITE)
	old.store_string(JSON.stringify({"class": "bellstaff", "level": 5, "xp": 0, "flags": {"chests": ["orra_ask_promised"]}, "waystones": ["Chimecross"], "builds": {}, "pos": [0, 5], "party": ["hammer", "orra"], "options": {}}))
	old.close()
	check(g.load_game(), "mixed old save loads")
	check(g.party_count() == 1 and g.current_companion() != null and g.current_companion().class_id == "orra", "species companion keeps the slot")
	# Re-saving after migration writes no frog ids back.
	check(g.save_game(), "re-save after migration")
	saved = JSON.parse_string(FileAccess.get_file_as_string(g.save_path))
	check(saved.get("party", []) == ["orra"], "migrated save stays species-only")
	print("frog retirement smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
