extends SceneTree
## Main story order: Willowmere -> Cloudgrove -> Lebellia gates for a new
## save, the whole chain walked through real interactions, mid-saves, old
## saves (never locked out), the choice echoes and save faults.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/story_chain_smoke.gd
const Main = preload("res://main.tscn")
const Chain = preload("res://scripts/story_chain.gd")
const M24 = preload("res://scripts/m24_finale.gd")
const Pebble = preload("res://scripts/pebble_return.gd")
const Arrival = preload("res://scripts/willowmere_arrival.gd")
const Chorus = preload("res://scripts/willowmere_chorus.gd")
const Row = preload("res://scripts/willowmere_row.gd")
const Post = preload("res://scripts/cloudgrove_post_road.gd")
const Skyway = preload("res://scripts/cloudgrove_skyway.gd")
const Seal = preload("res://scripts/cloudgrove_seal_wayfinder.gd")
const Mail = preload("res://scripts/inn_mailbox.gd")
const City = preload("res://scripts/lebellia.gd")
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

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	g = main.game
	g.save_path = folder.path_join("story_chain.json")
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
	g.player.level = 9
	check(str(g.quest_info()[1]).contains("level 12"), "level need is told")
	g.player.level = 20

	_go(load("res://scripts/willowmere.gd").landing())
	g.world.region_stream.update(g.player.global_position)
	await process_frame
	check(g.quest_info()[2] == Arrival.KETTLE_AT, "marker: kettle")
	_go(Arrival.KETTLE_AT)
	_use()
	_use()
	check(Chain.willow_step(g.flags) == "row", "kettle done")
	# The Reedlight errand itself is Willowmere's, covered by its own smoke.
	check(g.quest_info()[2] == Chain.REED_DOOR, "marker: Reedsmith cottage")
	g.flags.chests.append(Row.COMPLETE)
	_go(Arrival.BOTTLE_AT)
	_use()
	check(Chain.willow_step(g.flags) == "choir", "tide letters heard")
	_go(Chorus.CHOIR_AT)
	_use()
	check(Chain.willow_step(g.flags) == "send" and not Chain.cloudgrove_open(g.flags), "handoff still owed")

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
	for spot in [Skyway.OWL_AT, Skyway.OWL_AT, Seal.SEAL_AT]:
		_go(spot)
		_use()
	check(Skyway.owl_done(g.flags) and Seal.seal_done(g.flags), "owl and seal")
	_go(Seal.WAYFINDER_AT)
	_use()
	g.interact()
	check(g.hud.dialog_label.text.contains("Go down") and g.hud.dialog_label.text.contains("rats"), "owls send you to the rats")
	g.hud.dialog_panel.hide()
	check(Chain.lebellia_open(g.flags) and Chain.next_line(g.flags) == "", "Lebellia opens")
	check(Chain.objective(g).is_empty(), "chain hands the marker on")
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

	# Old saves: whatever they already reached stays open, judged from old data.
	for old in [
		{"testimonies": ["lebellia_charter"]},
		{"discovered_regions": ["Lebellia"]},
		{"chests": ["lebellia_rook_met"]},
		{"underroot_charter": {}},
	]:
		check(Chain.lebellia_open(old) and Chain.cloudgrove_open(old), "past Chapter III stays open %s" % [old])
		check(Chain.beat_ready(old, "wayfinder"), "old save plays in any order %s" % [old])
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
