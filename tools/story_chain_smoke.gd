extends SceneTree
## Main story order: Willowmere -> Cloudgrove -> Lebellia gates for a new
## save, the whole chain walked through real interactions, mid-saves, old
## saves (never locked out), the choice echoes and save faults.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/story_chain_smoke.gd -- --qa-underroot-charter
const Main = preload("res://main.tscn")
const Chain = preload("res://scripts/story_chain.gd")
const M24 = preload("res://scripts/m24_finale.gd")
const Pebble = preload("res://scripts/pebble_return.gd")
const Arrival = preload("res://scripts/willowmere_arrival.gd")
const Chorus = preload("res://scripts/willowmere_chorus.gd")
const Row = preload("res://scripts/willowmere_row.gd")
const Activities = preload("res://scripts/willowmere_main.gd")
const Post = preload("res://scripts/cloudgrove_post_road.gd")
const Skyway = preload("res://scripts/cloudgrove_skyway.gd")
const Seal = preload("res://scripts/cloudgrove_seal_wayfinder.gd")
const Mail = preload("res://scripts/inn_mailbox.gd")
const City = preload("res://scripts/lebellia.gd")
const Petition = preload("res://scripts/lebellia_petition.gd")
const Hearing = preload("res://scripts/lebellia_hearing.gd")
const Ledger = preload("res://scripts/lebellia_ledger.gd")
const Legwork = preload("res://scripts/chapter_legwork.gd")
const RatPost = preload("res://scripts/lebellia_rat_post.gd")
const Rook = preload("res://scripts/lebellia_rook.gd")
const Northwatch = preload("res://scripts/lebellia_northwatch.gd")
const Lift = preload("res://scripts/lebellia_underroot_lift.gd")
const Nine = preload("res://scripts/side_nine_days.gd")
const Items = preload("res://scripts/items.gd")
var checks := 0
var failures := 0
var g

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("STORY_CHAIN_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _go(at: Vector3) -> void:
	g.dungeon._move(at)

func _use() -> void:
	g.interact()
	g.hud.dialog_panel.hide()

func _finish_chapter_one() -> void:
	g.flags.talked = true
	g.flags.done = true
	g.flags.chorus = true
	g.flags.bells_restored.assign(load("res://scripts/data.gd").GUARDIANS.keys())
	g.flags.quests[M24.FIRST] = {"n": 3, "done": true}
	g.flags.quests[M24.LAST] = {"n": 0, "done": true}

func _ride_up() -> bool:
	_go(Items.NPCS.hopper.at + Vector3(0.4, 0, 1.2))
	g.player.level = 20
	g.flags.coins = 500
	return g.sky_ferry(true)

func _twice(at: Vector3) -> void:
	_go(at)
	_use()
	_use()

func _legwork(id: String) -> void:
	if Legwork.kind(id) != "" and Legwork.kind(id) != "trail":
		_field(id)
		return
	for row in Legwork.ACTIVITIES[id].spots:
		_go(row.at)
		_use()
	if Legwork.ACTIVITIES[id].has("choices"):
		_go(Legwork.ACTIVITIES[id].choices[0].at)
		_use()
	check(Legwork.done(g.flags, id), "legwork done: " + id)

## Turning puzzles are pressed by their solution, rhyme puzzles in order; fights are resolved by quieting foes.
func _field(id: String) -> void:
	var activity: Dictionary = Legwork.ACTIVITIES[id]
	if Legwork.kind(id) in ["puzzle", "weave"]:
		for i in activity["solve" if Legwork.kind(id) == "weave" else "order"]:
			_go(activity.spots[i].at)
			_use()
	else:
		_go(activity.spots[0].at)
		for attempt in 8:
			_use()
			for foe in Legwork._foes:
				foe.alive = false
			if Legwork.done(g.flags, id):
				break
	check(Legwork.done(g.flags, id), "legwork done: " + id)

func _lebellia() -> void:
	var fee_free: int = g.flags.coins
	check(not Chain.underroot_open(g.flags) and Chain.city_step(g.flags) == "testimonies", "Lebellia beats owed")
	for spot in [Petition.AT, RatPost.AT, Rook.AT, Northwatch.AT, Lift.AT]:
		_twice(spot)
	check(not Petition.heard(g.flags) and not RatPost.done(g.flags), "petition waits for the testimonies")
	for id in ["guide", "crown", "archive"]:
		var row: Dictionary = City.npc(id)
		_go(City.at(float(row.x), float(row.z)))
		City.interact(g)
		g.hud.close_menus()
	g.hud.dialog_panel.hide()
	for i in 120:
		if g.world.arrival.locked():
			g.world.arrival.finish()
		await process_frame
	g.hud.close_menus()
	check(not g.input_locked(), "arrival film done")
	check(Chain.city_step(g.flags) == "petition" and g.quest_info()[2] == Petition.AT, "marker: petition %s" % [g.quest_info()])
	_go(City.at(float(City.npc("watch").x), float(City.npc("watch").z)))
	check(not g.underroot_charter_available(), "charter waits for Chapter III")
	_twice(Petition.AT)
	check(Petition.heard(g.flags) and Chain.city_step(g.flags) == "counts" and g.quest_info()[2] == Legwork.ACTIVITIES.counts.spots[0].at, "marker: road notices")
	_twice(Hearing.ONE_AT)
	check(Hearing.spoke(g.flags) == "", "hearing waits for the notices")
	_go(Legwork.ACTIVITIES.counts.spots[0].at)
	check(g.nearby_prompt().contains("road notice"), "notice prompt: " + g.nearby_prompt())
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	_use()
	check(Legwork.count(g.flags, "counts") == 0, "notice rolled back")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	_legwork("counts")
	check(g.quest_info()[2] == (Hearing.ONE_AT + Hearing.MANY_AT) * 0.5, "marker: hearing")

	# Side quest, never required: finished here, before the hearing.
	check(Nine.stage(g.flags) == "ask", "side quest offered")
	_go(Nine.TALLA_AT)
	check(g.nearby_prompt().contains("Side quest"), "side prompt is labelled: " + g.nearby_prompt())
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	_use()
	check(not Nine.ASKED in g.flags.chests, "side rolled back")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	for spot in [Nine.TALLA_AT, Nine.WAYBILL_AT, Nine.GATELOG_AT, Nine.TALLA_AT]:
		_go(spot)
		_use()
	check(Nine.done(g.flags) and g.flags.coins == fee_free, "side quest done, no coin")
	check(Chain.city_step(g.flags) == "hearing", "side quest moves no main step")
	check(Legwork.done({"chests": [Legwork.COUNTS]}, "counts"), "done reads the flag")
	check(" ".join(Hearing.evidence(g.flags)).contains("narrow way"), "council hears the side quest")

	_twice(Hearing.ONE_AT)
	check(Hearing.spoke(g.flags) == "one" and g.quest_info()[2] == Ledger.AT, "marker: ledger")
	_twice(Ledger.AT)
	check(Chain.city_step(g.flags) == "letter", "leaf found")
	_go(Ledger.AT)
	_use()
	check(Chain.city_step(g.flags) == "record", "two copies of one night owed")
	_twice(RatPost.AT)
	check(not RatPost.done(g.flags), "tunnels wait for the record")
	_legwork("record")
	_legwork("tubes")
	check(Chain.city_step(g.flags) == "tunnels" and g.quest_info()[2] == RatPost.AT, "marker: tunnels")
	_twice(Rook.AT)
	check(not Rook.done(g.flags), "Rook waits for the tunnels")
	_twice(RatPost.AT)
	check(RatPost.done(g.flags) and Chain.city_step(g.flags) == "rounds", "marker: rounds")
	_twice(Rook.AT)
	check(not Rook.done(g.flags), "Rook waits for the rounds")
	_legwork("rounds")
	_legwork("marks")
	check(g.quest_info()[2] == Rook.AT, "marker: Rook")
	_twice(Rook.AT)
	check(Rook.done(g.flags) and Chain.city_step(g.flags) == "survey", "marker: survey")
	_go(Legwork.ACTIVITIES.survey.spots[2].at)
	_use()
	check(Legwork.count(g.flags, "survey") == 0, "survey stones go in order")
	_legwork("survey")
	check(Chain.city_step(g.flags) == "bells", "bells follow the survey")
	_legwork("bells")
	_legwork("gatehold")
	check(g.quest_info()[2] == Northwatch.AT, "marker: Northwatch")
	var older := {"chests": ["lebellia_talla_petition_heard", "lebellia_hearing_spoke_one", "lebellia_ledger_leaf_read", "lebellia_ledger_letter_read", "lebellia_rat_post_seal_found", "lebellia_rook_met", "lebellia_northwatch_seen", "lebellia_underroot_lift_descended"], "testimonies": g.flags.testimonies}
	check(Chain.underroot_open(older), "an older save is never sent back for legwork")
	_twice(Northwatch.AT)
	check(Northwatch.done(g.flags) and g.quest_info()[2] == Lift.AT, "marker: lift")
	check(not Chain.underroot_open(g.flags), "lift still owed")
	_twice(Lift.AT)
	check(Chain.underroot_open(g.flags) and Chain.objective(g).is_empty(), "rats hand you to the salamanders")
	check(g.load_game() and Chain.underroot_open(g.flags), "Chapter III progress persists")
	_go(City.at(float(City.npc("watch").x), float(City.npc("watch").z)))
	await process_frame
	check(g.accept_underroot_charter(), "Scout Mica signs the charter")

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	g = main.game
	g.save_path = folder.path_join("underroot-wave03.json") # the charter QA gate wants this name
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")

	# New save: both roads closed, Chapter I first.
	check(not Chain.cloudgrove_open(g.flags) and not Chain.lebellia_open(g.flags), "new save gated")
	check(not _ride_up() and g.flags.coins == 500, "seed-pod waits, no fee")
	_go(Items.NPCS.hopper.at + Vector3(0.4, 0, 1.2))
	check(not City.ferry_to_city(g), "charter passage waits")
	_go(City.WILLOW_GATE)
	check(City.interact(g) and not City.holds(g.player.global_position), "wayfarer gate waits")
	g.hud.dialog_panel.hide()
	check(Chain.wren_line(g.flags).contains("lantern crossing"), "Wren points home first")

	# Chapter I done: the marker leads to the turtles.
	_finish_chapter_one()
	g.player.level = 20
	_go(Vector3(3, 0, 3))
	var info: Array = g.quest_info()
	check(info[0].contains("Garden Wall") and info[2] == Pebble.HATCHLING_AT, "marker: Pebble first %s" % [info])
	_go(Pebble.HATCHLING_AT)
	_use()
	_go(Pebble.GATE_AT)
	_use()
	check(Chain.willow_step(g.flags) == "kettle", "Pebble home")
	check(g.quest_info()[2] == load("res://scripts/willowmere.gd").FERRY, "marker: Willowmere ferry")
	# Story only: Chapter I opens the ferry at any level; older level 12 saves keep it.
	var Willow: GDScript = load("res://scripts/willowmere.gd")
	check(Willow.open(g.flags, 1) and not Willow.open({}, 11), "ferry opens with Chapter I, not before")
	check(Willow.open({}, 12) and Willow.open({"discovered_regions": ["Willowmere"]}, 1) and Willow.open({"chests": ["willow_kettle_sat"]}, 1), "old routes to Willowmere kept")
	g.player.level = 6
	_go(Willow.FERRY)
	check(g.nearby_prompt() == "[E]  Willowmere ferry", "low level boards: " + g.nearby_prompt())
	_use()
	check(Willow.holds(g.player.global_position), "ferry crosses at level 6")
	g.player.level = 20
	_go(Vector3(3, 0, 3))

	_go(load("res://scripts/willowmere.gd").landing())
	g.world.region_stream.update(g.player.global_position)
	await process_frame
	check(g.quest_info()[2] == Arrival.KETTLE_AT, "marker: kettle")
	_go(Arrival.KETTLE_AT)
	_use()
	_use()
	check(Chain.willow_step(g.flags) == "tide", "kettle done, Reedlight is not required")
	check(not Row.COMPLETE in g.flags.chests and g.quest_info()[2] == Arrival.BOTTLE_AT, "marker: tide letters")
	_go(Arrival.BOTTLE_AT)
	_use()
	check(Chain.willow_step(g.flags) == "letters", "tide letters heard")
	check(g.quest_info()[2] == Activities.NETS[0].at, "marker: first net")
	for i in Activities.NETS.size():
		_go(Activities.NETS[i].at)
		check(g.nearby_prompt().contains("Check the net"), "net prompt %d: %s" % [i, g.nearby_prompt()])
		_use()
	check(Activities.letters_found(g.flags) == 7 and Chain.willow_step(g.flags) == "crossing", "seven letters")
	_go(Activities.POSTS.lily.at)
	check(not g.nearby_prompt().contains("Light the"), "no lantern before the mast")
	_go(Activities.MAST)
	_use()
	_go(Activities.POSTS.reed.at)
	_use()
	check(Chain.willow_step(g.flags) == "crossing", "wrong lantern only asks again")
	for signal_row in Activities.SIGNALS:
		check(g.quest_info()[2] == Activities.POSTS[signal_row[0]].at or signal_row[0] != "", "marker: signalled post")
		_go(Activities.POSTS[signal_row[0]].at)
		_use()
	check(Activities.CROSSING in g.flags.chests and Chain.willow_step(g.flags) == "choir", "clan is across")
	check(g.quest_info()[1].contains("Fen skiff"), "choir objective names the skiff")
	_go(Chorus.CHOIR_AT)
	_use()
	check(Chain.willow_step(g.flags) == "waits", "choir heard")
	for i in Activities.WAITS.size():
		_go(Activities.WAITS[i].at)
		_use()
		check(not Activities.wait_key(i) in g.flags.chests, "sitting writes nothing")
		_use()
	_go(Activities.CHOICES[1])
	check(g.nearby_prompt().contains("second count first"), "choice prompt: " + g.nearby_prompt())
	_use()
	check(Activities.echo(g.flags) == Activities.ECHO[1], "choice remembered")
	check(Chain.willow_step(g.flags) == "reeds", "reed knots follow the count")
	_legwork("reeds")
	_legwork("mere")
	check(Chain.willow_step(g.flags) == "send" and not Chain.cloudgrove_open(g.flags), "handoff still owed")
	var sent_save := {"chests": [Activities.Row.COMPLETE, "pebble_returned"]}
	sent_save.chests = [Chain.Pebble.RETURNED, Arrival.KETTLE, Arrival.TIDE, Chorus.CHOIR, Chain.SENT]
	check(Chain.willow_step(sent_save) == "", "a sent save is never asked for the new activities")

	# Turtles -> owls handoff, with a save fault first.
	_go(Arrival.BOTTLE_AT)
	check(g.nearby_prompt().contains("worried"), "handoff prompt: " + g.nearby_prompt())
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	_use()
	check(not Chain.SENT in g.flags.chests, "rolled back")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	_use()
	check(Chain.SENT in g.flags.chests and Chain.cloudgrove_open(g.flags), "turtles send you to the owls")
	check(g.load_game() and Chain.cloudgrove_open(g.flags), "mid-save keeps the road open")
	check(not Chain.lebellia_open(g.flags), "Lebellia still waits")

	# Cloudgrove, in order.
	_go(Vector3(3, 0, 3))
	check(g.quest_info()[2] == Items.NPCS.hopper.at, "marker: seed-pod")
	check(_ride_up(), "seed-pod flies")
	g.world.region_stream.update(g.player.global_position)
	await process_frame
	check(g.quest_info()[0] == Post.TITLE, "marker: post road")
	for spot in [Seal.SEAL_AT, Seal.WAYFINDER_AT, Skyway.OWL_AT]:
		_go(spot)
		_use()
		_use()
	check(not Seal.seal_done(g.flags) and not Seal.wayfinder_done(g.flags) and not Skyway.owl_done(g.flags), "later beats wait their turn")
	for spot in [Post.NETTER_AT, Post.RIGGER_AT, Post.PYLON_AT, Post.PYLON_AT]:
		_go(spot)
		_use()
	check(Post.complete(g.flags), "post delivered")
	check(Chain.cloud_step(g.flags) == "choice" and str(g.quest_info()[1]).contains("Hale"), "marker: the Regent's chain")
	_go(Skyway.OWL_AT)
	_use()
	check(not Skyway.owl_done(g.flags), "owl waits for the choice")
	for quest in ["cg_watch", "cg_chimes", "cg_anchor"]:
		g.flags.quests[quest] = {"n": 5, "done": true}
	check(str(g.quest_info()[1]).contains("tie the branch"), "marker: answer Aurel")
	check(g.town.choose_sky("free"), "choice made")
	check(Chain.cloud_step(g.flags) == "perches", "perches before the owl")
	_legwork("perches")
	_twice(Skyway.OWL_AT)
	_legwork("feathers")
	check(Chain.cloud_step(g.flags) == "roost", "roost before the seal")
	_legwork("roost")
	for spot in [Seal.SEAL_AT]:
		_go(spot)
		_use()
	check(Skyway.owl_done(g.flags) and Seal.seal_done(g.flags), "owl and seal")
	_legwork("skylamps")
	_go(Seal.WAYFINDER_AT)
	_use()
	g.interact()
	check(g.hud.dialog_label.text.contains("Go down") and g.hud.dialog_label.text.contains("rats"), "owls send you to the rats")
	g.hud.dialog_panel.hide()
	check(Chain.lebellia_open(g.flags) and Chain.next_line(g.flags) == "", "Lebellia opens")
	check(Chain.objective(g)[2] == City.GATE, "marker: on to Lebellia")
	check(g.load_game() and Chain.lebellia_open(g.flags), "opened road persists")
	_go(Items.NPCS.hopper.at + Vector3(0.4, 0, 1.2))
	check(City.ferry_to_city(g), "charter passage runs")

	# Choice echoes: crews, car, Wren's words and Wren's parcel.
	check(Post.again_line(g.flags).contains("sail"), "crew line follows the choice")
	var car: Node = g.world.get_node("PostRoad/PostCar")
	Post.apply(g)
	check(car.get_node("Sail").visible and not car.get_node("Tether").visible, "car wears the sail")
	_go(Mail.MAILBOX_AT)
	_use()
	check(Mail.LETTER_READ in g.flags.chests and Mail.owl_letter_waiting(g.flags), "first letter, then the parcel")
	var tonics: int = Items.count(g.flags, "tonic")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	_use()
	check(Items.count(g.flags, "tonic") == tonics and not Mail.OWL_LETTER_READ in g.flags.chests, "parcel rolled back")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	_use()
	check(Items.count(g.flags, "tonic") == tonics + 2 and Mail.OWL_LETTER_READ in g.flags.chests, "parcel once")
	_use()
	check(Items.count(g.flags, "tonic") == tonics + 2, "parcel never repeats")

	_go(Items.NPCS.hopper.at + Vector3(0.4, 0, 1.2))
	check(City.ferry_to_city(g), "back to Lebellia")
	await process_frame
	await _lebellia()

	# Old saves: whatever they already reached stays open, judged from old data.
	for old in [
		{"testimonies": ["lebellia_charter"]},
		{"discovered_regions": ["Lebellia"]},
		{"chests": ["lebellia_rook_met"]},
		{"underroot_charter": {}},
	]:
		check(Chain.lebellia_open(old) and Chain.cloudgrove_open(old), "past Chapter III stays open %s" % [old])
		check(Chain.beat_ready(old, "wayfinder"), "old save plays in any order %s" % [old])
	for old in [{"underroot_charter": {}}, {"underroot_unaa": {}}, {"chests": ["lebellia_underroot_lift_descended"]}, {"chests": ["rootside_test"]}]:
		check(Chain.underroot_open(old) and Chain.city_ready(old, "petition"), "already below the Tree stays open %s" % [old])
	for old in [{"chests": ["lebellia_northwatch_road_open"]}, {"testimonies": ["lebellia_charter"], "chests": []}]:
		check(Chain.lebellia_open(old) and not Chain.underroot_open(old), "in Lebellia, not below: beats still owed %s" % [old])
	for old in [{"sky": "tie"}, {"discovered_regions": ["Cloudgrove"]}, {"cloudgrove_intro_seen": true},
			{"quests": {"cg_watch": {"n": 1, "done": false}}}, {"chests": ["cloudgrove_owl_confession"]}]:
		check(Chain.cloudgrove_open(old) and not Chain.lebellia_open(old), "been to Cloudgrove: kept, III still follows II-B %s" % [old])
	check(not Chain.cloudgrove_open({"chests": [], "discovered_regions": ["Willowmere"]}), "Willowmere alone is not Cloudgrove")

	# A real old save that had visited Lebellia, through the file.
	g.new_game("bellstaff")
	g.started = true
	g.flags.discovered_regions.append("Lebellia")
	check(g.save_game() and g.load_game(), "old save loads")
	_go(Items.NPCS.hopper.at + Vector3(0.4, 0, 1.2))
	check(City.ferry_to_city(g), "old save travels to Lebellia")

	print("STORY_CHAIN checks=%d failures=%d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
