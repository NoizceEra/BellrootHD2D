extends SceneTree
## Round 21: the long bridge is the required final challenge. Two waves,
## knockout wakes at the bridgehead, waystation waits for it, closed saves
## stay closed. Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path .
## --script res://tools/ch5_bridge_finale_smoke.gd -- --qa-underroot-charter
## --qa-underroot-routes --qa-great-plains
const Main = preload("res://main.tscn")
const B = preload("res://scripts/plains_bridge_defence.gd")
const F = preload("res://scripts/underroot/great_plains_story.gd")
const W = preload("res://scripts/underroot/windgrass_story.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _quiet(g: Node) -> void:
	for foe in B._foes.duplicate():
		if foe.alive:
			foe.take_damage(999999, "none")
	await process_frame

func _press(g: Node) -> void:
	g.dungeon._move(B.AT)
	g.interact()
	g.hud.dialog_panel.hide()

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("underroot-wave03.json")
	g.new_game("bellstaff")
	g.started = true
	check(not B.required_now({}), "not required at the start")
	# Fixture is the completed Vault story and the four Outer Watch records.
	g.flags.quests["m24_lantern"] = {"n": 1, "done": true}
	g.flags.testimonies = ["lebellia_charter", "lebellia_council", "lebellia_records"]
	g.flags.underroot_charter = {"schema": "underroot-charter-v1", "accepted": true}
	g.flags.underroot_unaa = {"schema": 1, "records": ["boot", "accord_ledger", "memorial_register", "annex_index"]}
	g.flags.underroot_act = {"schema": 1, "stage": 4, "choice": "share"}
	g.flags[F.KEY] = {"schema": 1, "records": F.ORDER.duplicate()}
	g.flags[W.KEY] = {"schema": 1, "records": ["courier"]}
	if not W.eligible(g.flags):
		print("FAIL windgrass fixture not eligible")
		quit(1)
		return
	check(not B.required_now(g.flags), "not required after one report")
	g.flags[W.KEY] = {"schema": 1, "records": ["courier", "owl_watch"]}
	check(B.required_now(g.flags) and B.available(g.flags), "required after two reports, without the Court proof")
	check(B.objective(g.flags).size() == 3, "objective shown")
	var closed: Dictionary = g.flags.duplicate(true)
	closed[W.KEY] = {"schema": 1, "records": W.ORDER.duplicate()}
	check(not B.required_now(closed), "a closed saga is never asked")
	check(preload("res://scripts/underroot/campaign_completion.gd").complete(closed), "closed saga stays complete without the bridge")

	_press(g)
	check(B.foes_left() == 0, "the bridge waits for the watch relay")
	var L: GDScript = load("res://scripts/chapter_legwork.gd")
	check(g.quest_info()[2] == W.FRONTIER_EXIT or not g.plains_allowed(), "journal points at the relay %s" % [g.quest_info()])
	g.dungeon._move(L.ACTIVITIES.relay.spots[0].at)
	g.interact()
	check(L.count(g.flags, "relay") == 0, "the relay waits for the watch posts' accounts")
	for row in L.ACTIVITIES.posts.spots + [L.ACTIVITIES.posts.choices[0]]:
		g.dungeon._move(row.at)
		check(g.nearby_prompt() == row.prompt, "posts prompt at %s: %s" % [row.at, g.nearby_prompt()])
		g.interact()
		g.hud.dialog_panel.hide()
	check(L.done(g.flags, "posts"), "accounts compared")
	g.dungeon._move(L.ACTIVITIES.relay.spots[1].at)
	g.interact()
	check(L.count(g.flags, "relay") == 0, "relay posts light in order")
	for row in L.ACTIVITIES.relay.spots:
		g.dungeon._move(row.at)
		check(g.nearby_prompt().contains("relay post"), "relay prompt at %s: %s" % [row.at, g.nearby_prompt()])
		g.interact()
		g.hud.dialog_panel.hide()
	check(L.done(g.flags, "relay"), "relay lit")
	_press(g)
	check(B.foes_left() == 0 and L.plains_owed(g.flags) == "tracks", "the deck waits for the field work")
	for id in L.PLAINS_OWED:
		g.flags.chests.append(L.ACTIVITIES[id].done) # walked in field_trials_smoke
	_press(g)
	check(B.foes_left() == B.WAVES[0].size(), "first wave on the deck")
	check(B._foes[0].level <= maxi(1, g.player.level - B.LEVELS_UNDER) or B._foes[0].level == 1, "foes sit under the hero")
	check(B.prompt(g) == "", "no press while the wave stands")
	check(B.wake_point(g) == B.WAKE, "knockout wakes at the bridgehead")
	g.dungeon._move(B.AT)
	B._foes[0].take_damage(999999, "none")
	await process_frame
	g.player.alive = false
	g.respawn_player()
	check(Vector2(g.player.global_position.x - B.WAKE.x, g.player.global_position.z - B.WAKE.z).length() < 1.0, "woke at the bridgehead %s" % g.player.global_position)
	check(B.foes_left() == B.WAVES[0].size() - 1, "quieted foe stays quiet")
	await _quiet(g)
	g.player.hp = 1.0
	_press(g)
	check(g.player.hp == g.player.max_hp, "health restored between stages")
	check(B.foes_left() == B.WAVES[1].size(), "second wave")
	await _quiet(g)
	_press(g)
	check(B.foes_left() == 0 and not B.done(g.flags), "switches minded, not yet committed")
	_press(g)
	check(B.done(g.flags), "bridge held")
	check(not g.enemies.any(func(e): return is_instance_valid(e) and e.has_meta("bridge_wave")), "deck foes removed")
	check(not B.required_now(g.flags), "not required once held")
	check(not B.wake_point(g).is_finite(), "normal wake afterwards")
	_press(g)
	g.new_game("bellstaff")
	check(B._stage == 0 and B._foes.is_empty(), "new game clears the night")
	print("ch5 bridge finale smoke: %d checks, failures: %d" % [checks, failures])
	quit(1 if failures else 0)
