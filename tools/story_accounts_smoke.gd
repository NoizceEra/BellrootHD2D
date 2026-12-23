extends SceneTree
## The three "accounts" (record, names, posts): owed only in their own place,
## three accounts in any order, then a remembered choice; save faults roll
## back, saves already past a beat are never asked, and later lines and the
## epilogue echo the choice.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/story_accounts_smoke.gd -- --qa-underroot-charter --qa-underroot-routes --qa-great-plains
const Main := preload("res://main.tscn")
const Legwork := preload("res://scripts/chapter_legwork.gd")
const Chain := preload("res://scripts/story_chain.gd")
const Petition := preload("res://scripts/lebellia_petition.gd")
const Ledger := preload("res://scripts/lebellia_ledger.gd")
const Epilogue := preload("res://scripts/underroot/campaign_epilogue.gd")
const Plains := preload("res://scripts/underroot/great_plains_story.gd")
const Wind := preload("res://scripts/underroot/windgrass_story.gd")

var checks := 0
var failures := 0
var g

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("STORY_ACCOUNTS_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _use(at: Vector3) -> bool:
	g.dungeon._move(at)
	var used: bool = Legwork.interact(g)
	g.hud.dialog_panel.hide()
	return used

func _run() -> void:
	var main := Main.instantiate()
	root.add_child(main)
	await process_frame
	g = main.game
	g.save_path = OS.get_environment("BELLROOT_QA_SAVE_ROOT").path_join("underroot-wave03.json")
	g.new_game("bellstaff")
	g.started = true
	for id in ["record", "names", "posts"]:
		var activity: Dictionary = Legwork.ACTIVITIES[id]
		check(activity.spots.size() == 3 and activity.choices.size() == 2, id + " has three accounts and two choices")
		check(not _use(activity.spots[0].at), id + " is not offered before its time")
		check(Legwork.next_line(g.flags, id).contains("0 of 3"), id + " journal counts")
	# Lebellia: walk the record with a save fault on the choice.
	g.flags.quests["m24_lantern"] = {"n": 1, "done": true}
	g.flags.testimonies = ["lebellia_charter", "lebellia_council", "lebellia_records"]
	g.flags.chests.append_array(["story_turtles_sent_to_owls", Petition.HEARD, Legwork.COUNTS, Ledger.HEARING_ONE, Ledger.LEAF_READ, Ledger.LETTER_READ])
	check(Chain.city_step(g.flags) == "record", "record is the step owed (%s)" % Chain.city_step(g.flags))
	check(Legwork.current(g) == "record", "record current (%s)" % Legwork.current(g))
	var record: Dictionary = Legwork.ACTIVITIES.record
	check(not _use(record.choices[0].at), "no choice before the accounts")
	for row in [record.spots[2], record.spots[0], record.spots[1]]:
		check(_use(row.at), "account heard: " + str(row.speaker))
	check(not Legwork.done(g.flags, "record") and Legwork.deciding(g.flags, "record"), "accounts alone do not file it")
	check(Legwork.next_line(g.flags, "record") == record.decide + ".", "journal asks for a decision")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	_use(record.choices[1].at)
	check(not Legwork.done(g.flags, "record") and Legwork.choice(g.flags, "record") == "", "choice rolled back")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	check(_use(record.choices[1].at), "file the blank")
	check(Legwork.done(g.flags, "record") and Legwork.choice(g.flags, "record") == "blank", "blank remembered")
	check(not _use(record.choices[0].at), "a choice is made once")
	check(Chain.city_step(g.flags) == "tunnels", "the chapter moves on")
	check(g.save_game() and g.load_game() and Legwork.choice(g.flags, "record") == "blank", "choice persists")
	check(Legwork.echo_line(g.flags, "voices", Legwork.ACTIVITIES.voices.spots[0]).contains("blank"), "echo below the Tree")
	# A save already past the tunnels is never asked.
	var old := {"chests": ["lebellia_rat_post_seal_found"], "testimonies": g.flags.testimonies}
	check(Chain.city_step(old) != "record", "past saves skip the record")
	# Names and posts: the data reaches a choice and the echo and epilogue read it.
	for id in ["names", "posts"]:
		for i in 3:
			g.flags.chests.append(Legwork.key(id, i))
		check(Legwork.deciding(g.flags, id) and Legwork.open_spots(g.flags, id).size() == 2, id + " offers the choice")
		g.flags.chests.append_array(["%s_%s" % [Legwork.ACTIVITIES[id].done, Legwork.ACTIVITIES[id].choices[0].id], Legwork.ACTIVITIES[id].done])
	check(Legwork.echo_line(g.flags, "relay", Legwork.ACTIVITIES.relay.spots[0]).contains("pipe song"), "names echo on the relay")
	check(Legwork.echo_line(g.flags, "relay", Legwork.ACTIVITIES.relay.spots[2]).contains("two long"), "posts echo on the relay")
	check(Legwork.echo_line({"chests": "nope"}, "relay", Legwork.ACTIVITIES.relay.spots[0]) == "", "malformed chests safe")
	g.flags.underroot_charter = {"schema": "underroot-charter-v1", "accepted": true}
	g.flags.underroot_unaa = {"schema": 1, "records": ["boot", "accord_ledger", "memorial_register", "annex_index"]}
	g.flags.underroot_act = {"schema": 1, "stage": 4, "choice": "share"}
	g.flags[Plains.KEY] = {"schema": 1, "records": Plains.ORDER.duplicate()}
	g.flags[Wind.KEY] = {"schema": 1, "records": Wind.ORDER.duplicate()}
	var pages: Dictionary = Epilogue.pages(g.flags)
	check(not pages.is_empty(), "finished campaign has an ending")
	if not pages.is_empty():
		check(str(pages.journey[2].line).contains("blank"), "ending remembers the record")
		check(str(pages.journey[3].line).contains("pipe song"), "ending remembers the hum")
		check(str(pages.journey[4].line).contains("two long"), "ending remembers the reply")
	print("STORY_ACCOUNTS %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
