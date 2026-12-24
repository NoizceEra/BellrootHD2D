extends SceneTree
## One of two real game clients for party_story.js (do not run alone).
## Both walk the chapters in order and report what the other can see. A place is
## reached by moving the hero there; the client then joins that map as in play.
const Game := preload("res://scripts/game.gd")
const L := preload("res://scripts/chapter_legwork.gd")
const Chain := preload("res://scripts/story_chain.gd")
const Petition := preload("res://scripts/lebellia_petition.gd")
const Ledger := preload("res://scripts/lebellia_ledger.gd")
const Northwatch := preload("res://scripts/lebellia_northwatch.gd")
const Forest := preload("res://scripts/underroot/great_plains_story.gd")
const Wind := preload("res://scripts/underroot/windgrass_story.gd")
const Bridge := preload("res://scripts/plains_bridge_defence.gd")

var w: Node
var g: Node
var net: Node
var role := ""
var sync := ""
var checks := 0
var failures := 0

func _arg(key: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--" + key + "="):
			return a.trim_prefix("--" + key + "=")
	return ""

var _frame_at := 0

func _initialize() -> void:
	# A long gap between frames stops the socket being read; say when it happens.
	process_frame.connect(func():
		var now := Time.get_ticks_msec()
		if _frame_at > 0 and now - _frame_at > 3000:
			print("E2E %s note: no frame for %d ms @%d" % [role, now - _frame_at, int(Time.get_unix_time_from_system() * 1000.0) % 1000000])
		_frame_at = now)
	call_deferred("_run")

func _check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	print("E2E %s %s %s @%d" % [role, "ok  " if ok else "FAIL", what, int(Time.get_unix_time_from_system() * 1000.0) % 1000000])

func _until(condition: Callable, seconds := 20.0) -> bool:
	var end := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < end:
		if condition.call():
			return true
		await process_frame
	return condition.call()

## Both clients wait here, so one never checks for something not done yet.
func _meet(step: String) -> void:
	FileAccess.open(sync.path_join(role + "." + step), FileAccess.WRITE).store_string("x")
	var other := sync.path_join(("bo" if role == "ada" else "ada") + "." + step)
	if not await _until(func(): return FileAccess.file_exists(other), 90.0):
		_check(false, "other client never reached " + step)

func _online(map: String) -> bool:
	return net.connected and net.joined and net.joined_map == map and not net.awaiting_character

func _mate() -> bool:
	var other := "bo" if role == "ada" else "ada"
	return net.peers.values().any(func(a): return is_instance_valid(a)) and str(net.peer_names.values()).to_lower().contains(other)

func _sees(label: String) -> void:
	var seen: bool = await _until(func(): return net.peers.size() == 1)
	_check(seen, label + ": the friend is visible" + ("" if seen else " (peers=%d connected=%s joined=%s awaiting=%s)" % [net.peers.size(), net.connected, net.joined_map, net.awaiting_character]))

func _go(map: String, at: Vector3, label: String) -> void:
	await _meet("leave_" + label)
	g.dungeon._move(at)
	if map.is_empty():
		_check(await _until(func(): return not net.connected, 15.0), label + ": no shared map here (you play it alone)")
		return
	_check(await _until(func(): return _online(map), 30.0), label + ": joined the shared map")
	await _meet("in_" + label)
	await _sees(label)

## A story map: the hero stays where they are (the server does not steer them),
## and the friend sees them move.
func _walks_together(spot: Vector3, label: String) -> void:
	await _meet("still_" + label)
	await create_timer(1.5).timeout
	_check(g.player.global_position.distance_to(spot) < 2.0, label + ": the hero was left where the story put them (%s)" % g.player.global_position)
	if role == "ada":
		g.player.global_position = spot + Vector3(5, 0, 0)
	await _meet("moved_" + label)
	if role == "bo":
		var there := spot + Vector3(5, 0, 0)
		_check(await _until(func(): return net.peers.values().any(func(a): return Vector2(a.global_position.x - there.x, a.global_position.z - there.z).length() < 1.5), 8.0), label + ": the friend is seen to move")
	await _meet("seen_" + label)
	g.player.global_position = spot

## Walks one field activity of #825 the way its own smoke does, in this client's
## save, while the friend does the same beside it.
func _activity(id: String) -> void:
	var activity: Dictionary = L.ACTIVITIES[id]
	var back: Vector3 = g.player.global_position
	_check(L.current(g) == id, "%s: owed (now %s)" % [id, L.current(g)])
	if L.kind(id) == "puzzle":
		for i in activity.order:
			await _use(activity.spots[i])
	elif L.kind(id) == "hold":
		var row: Dictionary = activity.spots[0]
		for wave in row.waves.size():
			await _use(row)
			for foe in L._foes:
				if foe.alive:
					foe.take_damage(999999, "none")
			await process_frame
		await _use(row)
	else:
		for spot in activity.spots:
			await _use(spot)
	_check(L.done(g.flags, id), id + ": done")
	g.dungeon._move(back)
	await create_timer(0.5).timeout

func _use(row: Dictionary) -> void:
	g.dungeon._move(row.at)
	if row.has("region"):
		g.world.region_stream.ensure(row.region)
	for i in 3:
		await process_frame
	L.interact(g)
	g.hud.dialog_panel.hide()

func _party_intact(label: String) -> void:
	var intact: bool = await _until(func(): return net.party_member_count == 2, 30.0)
	_check(intact, label + ": still in a party of two (saw %d)" % net.party_member_count)
	if not intact and net.chat_ui != null:
		# Server refusals arrive as chat notices.
		print("E2E %s note: last chat lines %s" % [role, str(net.chat_ui.lines.slice(-4))])

## The leader defeats a foe; the friend's open quest must count it.
func _credit(quest: String, kind: String, discord: bool, aloft: bool, label: String) -> void:
	g.flags.quests[quest] = {"n": 0, "done": false}
	await _meet("deed_ready_" + label)
	await create_timer(1.5).timeout
	if role == "ada":
		g.town.deed_done.emit(kind, discord, aloft)
		g.town.credit_kill(kind, discord, aloft)
		await _meet("deed_done_" + label)
		return
	_check(await _until(func(): return int(g.flags.quests[quest].n) == 1, 8.0), label + ": the friend's defeat counted for " + quest)
	await _meet("deed_done_" + label)

func _run() -> void:
	role = _arg("role")
	sync = _arg("sync")
	var spawns: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(sync.path_join("spawns.json")))
	var at := func(map: String) -> Vector3: return Vector3(spawns[map].x, 0, spawns[map].z)
	w = load("res://main.tscn").instantiate()
	root.add_child(w)
	g = w.game
	g.save_path = OS.get_environment("BELLROOT_QA_SAVE_ROOT").path_join("save.json")
	g.new_game("bow", role.capitalize())
	net = g.shared_presence

	_check(await _until(func(): return _online("chimecross"), 40.0), "Chapter I Chimecross: signed in and in the shared town")
	await _meet("town")
	await _sees("Chapter I Chimecross")
	if role == "ada":
		await create_timer(1.0).timeout
		if not net.peers.is_empty():
			net._send({"type": "party_invite", "target_id": net.peers.keys()[0]})
	# The 20s wait below starts only once the invite has gone out: a slow client
	# on a busy machine otherwise sends it after the other has given up.
	await _meet("invited")
	if role == "bo":
		_check(await _until(func(): return not net.pending_party_invite.is_empty(), 30.0), "party invite arrived")
		net._submit_chat("nearby", "/accept")
	await _party_intact("Chapter I")
	await _credit("m24_watch", "slime", true, false, "Chapter I")

	await _go("willowmere", Vector3(-100, 0, -75), "Chapter II-A Willowmere")
	await _party_intact("Chapter II-A Willowmere")
	await _walks_together(Vector3(-100, 0, -75), "Chapter II-A Willowmere")
	await _credit("m24_watch", "slime", true, false, "Chapter II-A Willowmere")
	await _go("chimecross", at.call("chimecross"), "back from Willowmere")
	await _party_intact("back from Willowmere")

	await _go("cloudgrove", at.call("cloudgrove"), "Chapter II-B Cloudgrove")
	await _party_intact("Chapter II-B Cloudgrove")
	await _credit("cg_watch", "bat", false, true, "Chapter II-B Cloudgrove")
	g.player.level = 26
	g.flags.chests.append_array(["cg2b_post_delivered", "story_turtles_sent_to_owls"])
	g.flags.sky = "free"
	g.flags.cloudgrove_intro_seen = true
	for quest in ["cg_watch", "cg_chimes", "cg_anchor"]:
		g.flags.quests[quest] = {"n": 5, "done": true}
	await _activity("perches")
	g.flags.chests.append("cloudgrove_owl_confession")
	g.flags.chests.append(L.FEATHERS)
	await _activity("roost")
	await _party_intact("after the Cloudgrove activities")

	await _go("lebellia", at.call("lebellia"), "Chapter III Lebellia")
	await _party_intact("Chapter III Lebellia")
	await _credit("m24_watch", "slime", true, false, "Chapter III Lebellia")
	g.flags.quests["m24_lantern"] = {"n": 0, "done": true}
	g.flags.quests["m24_supper"] = {"n": 3, "done": true}
	g.flags.testimonies = ["lebellia_charter", "lebellia_council", "lebellia_records"]
	g.flags.chests.append_array(["cloudgrove_seal_found", "cloudgrove_owl_wayfinder_ask", Petition.HEARD, L.COUNTS, Ledger.HEARING_ONE,
		Ledger.LEAF_READ, Ledger.LETTER_READ, L.RECORD, "lebellia_rat_post_seal_found", L.ROUNDS, "lebellia_rook_met", L.SURVEY, L.TUBES, L.MARKS])
	await _activity("bells")
	await _activity("gatehold")
	await _party_intact("after the Lebellia activities")

	# One goes ahead: the party and its chat must reach across maps.
	await _meet("split")
	if role == "ada":
		g.dungeon._move(at.call("cloudgrove"))
		_check(await _until(func(): return _online("cloudgrove"), 30.0), "split: went ahead to Cloudgrove")
	await _meet("apart")
	await create_timer(2.0).timeout
	await _party_intact("split up")
	if role == "ada":
		net._send({"type": "chat", "channel": "party", "text": "I am up with the owls"})
	else:
		_check(await _until(func(): return net.chat_ui != null and net.chat_ui.lines.any(func(l): return l.contains("with the owls"))), "split up: party chat crossed maps")
	await _meet("chatted")

	# Chapter V, walked: rooms are far apart and joined by doors and lifts.
	g.world.region_stream.registry.enable_underroot_preview()
	g.flags.chests.append_array([Northwatch.DONE, "lebellia_underroot_lift_descended", L.LAMPS])
	g.flags.underroot_charter = {"schema": "underroot-charter-v1", "accepted": true}
	g.flags.underroot_unaa = {"schema": 1, "records": ["boot", "accord_ledger", "memorial_register", "annex_index"]}
	g.flags.underroot_act = {"schema": 1, "stage": 1, "choice": ""}
	await _go("underroot", Vector3(750, 0, 300), "Chapter V Underroot")
	await _party_intact("Chapter V Underroot")
	await _walks_together(Vector3(750, 0, 300), "Chapter V Underroot")
	await _go("underroot", Vector3(850, 0, 300), "Chapter V a door away")
	for id in ["night_ask", "night_gather", "night_round", "night_stones", "night_draught", "night_watch", "night_hatch"]:
		g.flags.chests.append(L.ACTIVITIES[id].done) # walked solo in tools/story_quests_smoke
	await _activity("valves")
	g.flags.chests.append(L.NAMES)
	g.flags.underroot_act.stage = 2
	g.flags.chests.append(L.GRATES)
	await _activity("hushers")
	await _party_intact("after the Underroot activities")

	# Chapter VI, walked: two far halves of the plains are one shared map.
	g.flags.underroot_act = {"schema": 1, "stage": 4, "choice": "share"}
	g.flags[Forest.KEY] = {"schema": 1, "records": Forest.ORDER.duplicate()}
	g.flags[Wind.KEY] = {"schema": 1, "records": ["courier", "owl_watch"]}
	g.flags.chests.append_array([L.HUSHERS, L.VOICES, L.POSTS, L.RELAY])
	_check(Bridge.required_now(g.flags), "Chapter VI: the bridge is owed")
	await _go("great_plains", Vector3(1300, 0, 400), "Chapter VI Great Plains")
	await _party_intact("Chapter VI Great Plains")
	await _walks_together(Vector3(1300, 0, 400), "Chapter VI Great Plains")
	await _go("great_plains", Vector3(1450, 0, 400), "Chapter VI Windgrass")
	await _activity("tracks")
	await _activity("beacons")
	await _activity("picket")
	await _party_intact("after the Great Plains activities")

	await _meet("done")
	print("E2E %s RESULT %d/%d" % [role, checks - failures, checks])
	net._clear()
	quit(1 if failures else 0)
