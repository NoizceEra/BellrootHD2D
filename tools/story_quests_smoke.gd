extends SceneTree
## The longer quests told in scenes: each step is owed in order, a scene saves
## only when its last page closes, a save fault rolls back, progress survives a
## load, and a save already past the chapter is never asked.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/story_quests_smoke.gd -- --qa-underroot-charter --qa-underroot-routes --qa-great-plains
const Main := preload("res://main.tscn")
const L := preload("res://scripts/chapter_legwork.gd")

var checks := 0
var failures := 0
var g
var words := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _go(row: Dictionary) -> void:
	g.dungeon._move(row.at)
	if row.has("region"):
		g.world.region_stream.ensure(row.region)
	for i in 6000:
		await physics_frame
		await process_frame
		if i >= 3 and g.world.arrival.locked():
			g.world.arrival.finish()
		if i >= 3 and not g.input_locked():
			break
		g.hud.dialog_panel.hide()

## Turn every page, as a player pressing Continue would.
func _read() -> void:
	for i in 40:
		if not g.hud.dialog_panel.visible:
			return
		words += g.hud.dialog_label.text.split(" ", false).size()
		g.hud.advance_dialog()

func _press() -> void:
	L.interact(g)
	_read()

## One-off checks on the first scene met: nothing is saved until the last page,
## leaving early replays it, and a failed save keeps nothing.
var _scene_checked := false
func _check_scene(id: String, row: Dictionary) -> void:
	if _scene_checked or not row.has("pages"):
		return
	_scene_checked = true
	var before: Array = g.flags.chests.duplicate()
	g.interact()
	check(g.hud.dialog_panel.visible and g.flags.chests == before, id + " page one saves nothing")
	g.interact()
	check(g.hud.dialog_panel.visible and g.hud.dialog_label.text == row.pages[1][1], id + " E turns the page")
	g.hud.dialog_panel.hide()
	check(g.flags.chests == before, id + " leaving early saves nothing")
	g.interact()
	check(g.hud.dialog_label.text == row.pages[0][1], id + " the scene starts again")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	_read()
	check(g.flags.chests == before, id + " save fault keeps nothing")
	DirAccess.remove_absolute(g.save_path + ".tmp")

func _walk(id: String) -> void:
	var activity: Dictionary = L.ACTIVITIES[id]
	check(L.current(g) == id, "%s owed (now %s)" % [id, L.current(g)])
	if L.kind(id) == "hold":
		var row: Dictionary = activity.spots[0]
		await _go(row)
		for wave in row.waves.size():
			L.interact(g)
			for foe in L._foes:
				if foe.alive:
					foe.take_damage(999999, "none")
			await process_frame
		await _go(row)
		_press()
	elif L.kind(id) == "puzzle":
		await _go(activity.clue)
		_press()
		await _go(activity.spots[activity.order[1]])
		_press()
		check(L.count(g.flags, id) == 0, id + " a wrong note resets")
		for i in activity.order:
			await _go(activity.spots[i])
			check(g.nearby_prompt() == activity.spots[i].prompt, "%s prompt %d: %s" % [id, i, g.nearby_prompt()])
			_press()
	else:
		for row in activity.spots:
			await _go(row)
			check(g.nearby_prompt() == row.prompt, "%s prompt: %s" % [id, g.nearby_prompt()])
			_check_scene(id, row)
			_press()
	if activity.has("choices"):
		check(not L.done(g.flags, id) and L.deciding(g.flags, id), id + " waits for a choice")
		var pick: Dictionary = activity.choices[0]
		await _go(pick)
		check(g.nearby_prompt() == pick.prompt, "%s choice prompt: %s" % [id, g.nearby_prompt()])
		_press()
		check(L.choice(g.flags, id) == pick.id, id + " choice kept")
	check(L.done(g.flags, id), id + " done")

func _quest(ids: Array) -> void:
	words = 0
	_scene_checked = false
	for id in ids:
		check(L.next_line(g.flags, id) != "", id + " has an objective")
		await _walk(id)
		if id == ids[1]:
			check(g.save_game() and g.load_game(), id + " reload")
			await process_frame
			check(L.done(g.flags, id) and L.current(g) == ids[2], "%s survives a load, next is %s" % [id, L.current(g)])
	print("QUEST %s..%s words=%d" % [ids[0], ids[-1], words])

func _done(ids: Array) -> void:
	for id in ids:
		g.flags.chests.append(L.ACTIVITIES[id].done)

func _run() -> void:
	var main := Main.instantiate()
	root.add_child(main)
	await process_frame
	g = main.game
	g.save_path = OS.get_environment("BELLROOT_QA_SAVE_ROOT").path_join("underroot-wave03.json")
	g.new_game("bellstaff")
	g.started = true
	g.player.level = 26
	g.world.region_stream.registry.enable_underroot_preview()
	g.flags.quests["m24_lantern"] = {"n": 0, "done": true}
	g.flags.quests["m24_supper"] = {"n": 3, "done": true}
	g.flags.talked = true

	# Chapter I: the long table, after the field work and before the chorus.
	g.flags.done = true
	_done(["gauges", "ropes", "orchard"])
	await _quest(["table_ask", "table_memories", "table_lay", "table_seat", "table_supper"])
	check(not L.current(g) in L.CHAPTER_ONE, "chorus is free: " + L.current(g))
	g.flags.chorus = true
	g.flags.chests = g.flags.chests.filter(func(k): return not str(k).begins_with("chimecross_table"))
	check(not L.current(g).begins_with("table"), "an old save past the chorus is never asked")

	# Chapter IV: the night shift, before the warm pipes.
	g.flags.chests.append_array([preload("res://scripts/lebellia_northwatch.gd").DONE, "lebellia_underroot_lift_descended", L.LAMPS])
	g.flags.testimonies = ["lebellia_charter", "lebellia_council", "lebellia_records"]
	g.flags.underroot_charter = {"schema": "underroot-charter-v1", "accepted": true}
	g.flags.underroot_unaa = {"schema": 1, "records": ["boot", "accord_ledger", "memorial_register", "annex_index"]}
	g.flags.underroot_act = {"schema": 1, "stage": 1, "choice": ""}
	check(g.vault_ready(), "vault open")
	await _quest(["night_ask", "night_gather", "night_round", "night_stones", "night_draught", "night_watch", "night_hatch"])
	check(L.current(g) == "valves", "the pipes follow the night: " + L.current(g))
	g.flags.underroot_act.stage = 2
	check(not L.current(g).begins_with("night"), "a save past the relay is never asked")

	# Chapter V: the late scout, after the watch horns and before the bridge.
	g.flags.chests.append_array([L.HUSHERS, L.VOICES, L.POSTS, L.RELAY])
	_done(["tracks", "beacons", "picket", "horns"])
	g.flags.underroot_act = {"schema": 1, "stage": 4, "choice": "share"}
	var forest := preload("res://scripts/underroot/great_plains_story.gd")
	var wind := preload("res://scripts/underroot/windgrass_story.gd")
	g.flags[forest.KEY] = {"schema": 1, "records": forest.ORDER.duplicate()}
	g.flags[wind.KEY] = {"schema": 1, "records": ["courier", "owl_watch"]}
	var bridge := preload("res://scripts/plains_bridge_defence.gd")
	check(bridge.required_now(g.flags), "the bridge is owed")
	var scout := ["scout_ask", "scout_signs", "scout_whistle", "scout_hold", "scout_found", "scout_book", "scout_fire", "scout_lamp", "scout_fires", "scout_tally", "scout_edge"]
	await _quest(scout)
	check(L.plains_owed(g.flags) == "", "the bridge is free: " + L.plains_owed(g.flags))

	# The whole scout quest stays on the Outer Watch half: the eastern half is
	# only reached through its gate, which the waymarks do not route through.
	for id in L.PLAINS_OWED:
		if id.begins_with("scout_"):
			for row in L.ACTIVITIES[id].spots + L.ACTIVITIES[id].get("choices", []):
				check(row.at.x < 1400.0, id + " spot on one side of the gate")

	# Before the ending, nothing on the skyline and no last scene.
	g.world.region_stream.ensure("great_plains_frontier")
	await process_frame
	preload("res://scripts/chapter_legwork.gd").refresh(g)
	var far := get_nodes_in_group("beyond_the_ending")
	check(far.size() > 0 and far.all(func(n): return not n.visible), "far trees hidden before the ending (%d)" % far.size())
	check(not preload("res://scripts/underroot/campaign_epilogue.gd").glimpse_owed(g.flags), "no last scene before the ending")

	print("STORY_QUESTS checks=%d failures=%d" % [checks, failures])
	quit(1 if failures else 0)
