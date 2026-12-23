extends SceneTree
## The nine field activities (trail, rhyme puzzles, hold-the-ground fights):
## owed in story order, every spot keeps its own prompt, wrong notes reset,
## save faults roll back, fights are redone after a load, and saves already
## past a beat are never asked.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/field_trials_smoke.gd -- --qa-underroot-charter --qa-underroot-routes --qa-great-plains
const Main := preload("res://main.tscn")
const L := preload("res://scripts/chapter_legwork.gd")
const Chain := preload("res://scripts/story_chain.gd")
const Routes := preload("res://scripts/underroot/routes.gd")
const Petition := preload("res://scripts/lebellia_petition.gd")
const Ledger := preload("res://scripts/lebellia_ledger.gd")
const Northwatch := preload("res://scripts/lebellia_northwatch.gd")
const Forest := preload("res://scripts/underroot/great_plains_story.gd")
const Wind := preload("res://scripts/underroot/windgrass_story.gd")
const Bridge := preload("res://scripts/plains_bridge_defence.gd")

var checks := 0
var failures := 0
var g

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
	# Arriving in Lebellia holds input for a moment (capital transition).
	for i in 6000:
		await physics_frame
		await process_frame
		if i >= 3 and g.world.arrival.locked():
			g.world.arrival.finish()  # as a player would press Skip; headless film time can outlast this loop
		if i >= 3 and not g.input_locked():
			break
		g.hud.dialog_panel.hide()

func _press() -> void:
	L.interact(g)
	g.hud.dialog_panel.hide()

## Drive one activity to done, checking its own prompts on the way.
func _walk(id: String) -> void:
	var activity: Dictionary = L.ACTIVITIES[id]
	# Make the activity the current one by calling its own functions directly.
	if L.kind(id) == "weave":
		await _go(activity.clue)
		check(L.current(g) == id, "%s owed (%s)" % [id, L.current(g)])
		check(g.nearby_prompt() == activity.clue.prompt, "%s note prompt: %s locked=%s own=%s" % [id, g.nearby_prompt(), g.input_locked(), L.prompt(g)])
		_press()
		check(L.count(g.flags, id) == 0, id + " note writes nothing")
		var first: Dictionary = activity.spots[activity.solve[0]]
		await _go(first)
		_press()
		var lit := L.count(g.flags, id)
		check(lit > 1 and lit < activity.spots.size(), "%s one press turns several (%d)" % [id, lit])
		_press()
		check(L.count(g.flags, id) == 0, id + " pressing again undoes it")
		check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
		_press()
		check(L.count(g.flags, id) == 0, id + " turn rolled back on save fault")
		DirAccess.remove_absolute(g.save_path + ".tmp")
		for i in activity.solve:
			await _go(activity.spots[i])
			check(g.nearby_prompt() == activity.spots[i].prompt, "%s prompt %d: %s" % [id, i, g.nearby_prompt()])
			_press()
	elif L.kind(id) == "puzzle":
		await _go(activity.clue)
		check(L.current(g) == id, "%s owed (%s)" % [id, L.current(g)])
		check(g.nearby_prompt() == activity.clue.prompt, "%s rhyme prompt: %s" % [id, g.nearby_prompt()])
		_press()
		check(L.count(g.flags, id) == 0, id + " rhyme writes nothing")
		await _go(activity.spots[activity.order[0]])
		_press()
		check(L.count(g.flags, id) == 1, id + " first note held")
		await _go(activity.spots[activity.order[2]])
		_press()
		check(L.count(g.flags, id) == 0, id + " wrong note goes back to the start")
		for i in activity.order:
			await _go(activity.spots[i])
			check(g.nearby_prompt() == activity.spots[i].prompt, "%s prompt %d: %s" % [id, i, g.nearby_prompt()])
			_press()
	elif L.kind(id) == "hold":
		var row: Dictionary = activity.spots[0]
		await _go(row)
		check(L.current(g) == id, "%s owed (%s)" % [id, L.current(g)])
		check(g.nearby_prompt() == row.prompt, "%s prompt: %s" % [id, g.nearby_prompt()])
		_press()
		check(L.foes_left() == row.waves[0].size(), id + " first wave")
		check(g.nearby_prompt() != row.prompt, id + " no press mid-wave")
		check(L.wake_point(g) == row.at, id + " knockout wakes here")
		L.clear(g)
		check(L.foes_left() == 0 and not L.done(g.flags, id), id + " a load forgets the fight")
		for wave in row.waves.size():
			_press()
			check(L.foes_left() == row.waves[wave].size(), "%s wave %d" % [id, wave])
			for foe in L._foes:
				if foe.alive:
					foe.take_damage(999999, "none")
			await process_frame
			check(L.foes_left() == 0, id + " wave quieted")
		check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
		_press()
		check(not L.done(g.flags, id), id + " rolled back on save fault")
		DirAccess.remove_absolute(g.save_path + ".tmp")
		_press()
	else:
		for i in activity.spots.size():
			await _go(activity.spots[i])
			check(L.current(g) == id, "%s owed (%s)" % [id, L.current(g)])
			check(g.nearby_prompt() == activity.spots[i].prompt, "%s prompt %d: %s" % [id, i, g.nearby_prompt()])
			_press()
	check(L.done(g.flags, id), id + " done")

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

	# Chapter I, between the rain's return and the chorus
	g.flags.done = true
	g.flags.talked = true
	check(L.current(g) == "gauges", "chapter one: " + L.current(g))
	await _walk("gauges")
	await _walk("ropes")
	await _walk("orchard")
	for id in L.CHAPTER_ONE:
		if not L.done(g.flags, id):
			g.flags.chests.append(L.ACTIVITIES[id].done) # quest steps: tools/story_quests_smoke
	check(not L.current(g) in L.CHAPTER_ONE, "chorus is free: " + L.current(g))
	g.flags.chorus = true

	# Willowmere
	for key in [Chain.Pebble.RETURNED, Chain.Arrival.KETTLE, Chain.Arrival.TIDE, Chain.Activities.LETTERS, Chain.Activities.CROSSING, Chain.Chorus.CHOIR, Chain.Activities.COUNT]:
		if not key in g.flags.chests:
			g.flags.chests.append(key)
	check(Chain.willow_step(g.flags) == "reeds", "willow: " + Chain.willow_step(g.flags))
	await _walk("reeds")
	await _walk("mere")
	check(Chain.willow_step(g.flags) == "send", "willow hands on: " + Chain.willow_step(g.flags))

	# Cloudgrove
	g.flags.chests.append_array(["cg2b_post_delivered", "story_turtles_sent_to_owls"])
	g.flags.sky = "free"
	for quest in ["cg_watch", "cg_chimes", "cg_anchor"]:
		g.flags.quests[quest] = {"n": 5, "done": true}
	check(Chain.cloud_step(g.flags) == "perches", "cloud: " + Chain.cloud_step(g.flags))
	if Chain.cloudgrove_open(g.flags):
		await _walk("perches")
	else:
		g.flags.cloudgrove_intro_seen = true
		await _walk("perches")
	g.flags.chests.append("cloudgrove_owl_confession")
	check(Chain.cloud_step(g.flags) == "feathers", "cloud: " + Chain.cloud_step(g.flags))
	await _walk("feathers")
	check(Chain.cloud_step(g.flags) == "roost", "cloud: " + Chain.cloud_step(g.flags))
	await _walk("roost")
	g.flags.chests.append("cloudgrove_ring_of_ears_seal")
	check(Chain.cloud_step(g.flags) == "skylamps", "cloud: " + Chain.cloud_step(g.flags))
	await _walk("skylamps")

	# Lebellia
	g.flags.testimonies = ["lebellia_charter", "lebellia_council", "lebellia_records"]
	g.flags.chests.append_array(["cloudgrove_owl_wayfinder_ask", Petition.HEARD, L.COUNTS, Ledger.HEARING_ONE,
		Ledger.LEAF_READ, Ledger.LETTER_READ, L.RECORD, "lebellia_rat_post_seal_found", L.ROUNDS, "lebellia_rook_met", L.SURVEY])
	g.flags.chests.erase("lebellia_rat_post_seal_found")
	g.flags.chests.erase("lebellia_rook_met")
	check(Chain.city_step(g.flags) == "tubes", "city: " + Chain.city_step(g.flags))
	await _walk("tubes")
	g.flags.chests.append("lebellia_rat_post_seal_found")
	check(Chain.city_step(g.flags) == "marks", "city: " + Chain.city_step(g.flags))
	await _walk("marks")
	g.flags.chests.append("lebellia_rook_met")
	check(Chain.city_step(g.flags) == "bells", "city: " + Chain.city_step(g.flags))
	await _walk("bells")
	await _walk("gatehold")
	check(Chain.city_step(g.flags) == "northwatch", "city hands on to Northwatch: " + Chain.city_step(g.flags))

	# Under the roots, stage by stage
	g.flags.chests.append_array([Northwatch.DONE, "lebellia_underroot_lift_descended", L.LAMPS])
	g.flags.underroot_charter = {"schema": "underroot-charter-v1", "accepted": true}
	g.flags.underroot_unaa = {"schema": 1, "records": ["boot", "accord_ledger", "memorial_register", "annex_index"]}
	g.flags.underroot_act = {"schema": 1, "stage": 1, "choice": ""}
	check(g.vault_ready(), "vault open")
	for id in ["night_ask", "night_gather", "night_round", "night_stones", "night_draught", "night_watch", "night_hatch"]:
		g.flags.chests.append(L.ACTIVITIES[id].done) # walked by tools/story_quests_smoke
	await _walk("valves")
	check(L.current(g) == "names", "names follow the pipes: " + L.current(g))
	g.flags.chests.append(L.NAMES)
	g.flags.underroot_act.stage = 2
	await _walk("hushers")
	check(L.current(g) == "grates", "grates follow the hush: " + L.current(g))
	await _walk("grates")
	check(L.current(g) == "voices", "voices follow the grates: " + L.current(g))

	# Plains, on the way to the bridge
	g.flags.underroot_act = {"schema": 1, "stage": 4, "choice": "share"}
	g.flags[Forest.KEY] = {"schema": 1, "records": Forest.ORDER.duplicate()}
	g.flags[Wind.KEY] = {"schema": 1, "records": ["courier", "owl_watch"]}
	g.flags.chests.append_array([L.POSTS, L.RELAY])
	check(Bridge.required_now(g.flags), "bridge owed")
	check(L.plains_owed(g.flags) == "tracks", "plains: tracks next")
	var deck := {"at": Bridge.AT, "region": "great_plains"}
	await _go(deck)
	Bridge.interact(g)
	g.hud.dialog_panel.hide()
	check(Bridge.foes_left() == 0, "the deck waits for the field work")
	await _walk("tracks")
	await _walk("beacons")
	await _walk("picket")
	await _walk("horns")
	for id in L.PLAINS_OWED:
		if not L.done(g.flags, id):
			g.flags.chests.append(L.ACTIVITIES[id].done) # quest steps: tools/story_quests_smoke
	await _go(deck)
	Bridge.interact(g)
	g.hud.dialog_panel.hide()
	check(Bridge.foes_left() > 0, "the deck opens after the field work")
	Bridge.clear(g)
	check(L.current(g) == "", "nothing left owed: " + L.current(g))

	check(g.save_game() and g.load_game(), "progress persists")
	check(L.done(g.flags, "bells") and L.done(g.flags, "gatehold") and L.done(g.flags, "perches") and L.done(g.flags, "picket"), "flags kept")
	print("FIELD_TRIALS %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
