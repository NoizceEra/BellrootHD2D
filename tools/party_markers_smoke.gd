extends SceneTree
## Party markers (party_markers_v1 client half): /mark gating and help,
## roster name resolution (incl. names with spaces), unknown marker/member
## notices, party_markers rendering + nameplate tag, and server refusals
## surface friendly with no raw codes. Server half:
## multiplayer/server/test/world_party_markers.test.js (leader-only set,
## unique/moving markers, own-clear, mute/block silence, cooldown/dedupe,
## leave/disconnect cleanup, no coords/account ids).
const World = preload("res://scripts/world_presence.gd")
const Visual = preload("res://scripts/online_visual.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("PARTY_MARKERS_FAIL: " + message)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var world := World.new()
	root.add_child(world)
	world._attach_chat()
	await process_frame
	world.peer_id = "me"
	_check(world.chat_ui.lines.any(func(l): return l.contains("/mark Name bell")), "command help lists markers")
	# Without party_markers_v1 the command explains itself, sends nothing.
	world._submit_chat("nearby", "/mark Alice bell")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Party markers need a newer")), "gated notice without party_markers_v1")
	world.markers_enabled = true
	world.party_members = [{"id": "a", "name": "Alice", "online": true}, {"id": "m", "name": "Mary Jane", "online": true}, {"id": "me", "name": "Me", "online": true}]
	world._submit_chat("nearby", "/mark help")
	_check(world.chat_ui.lines.any(func(l): return l.contains("follow the bell")), "help lists markers")
	world._submit_chat("nearby", "/mark Alice skull")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Markers are bell, leaf")), "unknown marker notice")
	world._submit_chat("nearby", "/mark Nobody bell")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Party member not found")), "unknown member notice")
	# Valid sends are silent offline (socket closed): plain, spaced name,
	# clear, clearall, list.
	var before: int = world.chat_ui.lines.size()
	for cmd in ["/mark Alice bell", "/mark Mary Jane moon", "/mark Alice clear", "/mark clearall", "/marks"]:
		world._submit_chat("nearby", cmd)
	_check(world.chat_ui.lines.size() == before, "valid marker commands send without notice")
	# Rendering: rows notice + stored map + nameplate tag on remote actor.
	var actor := Visual.new()
	root.add_child(actor)
	actor.presence_only = true
	actor.label_name = "Alice"
	world.peers = {"a": actor}
	world._receive({"type": "party_markers", "markers": [{"id": "a", "name": "Alice", "marker": "bell"}, {"id": "m", "name": "Mary Jane", "marker": "moon"}]})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Party markers: [bell] Alice, [moon] Mary Jane")), "markers notice line")
	_check(str(world.party_markers.get("a", "")) == "bell", "marker map stored")
	_check(actor.plate.text == "[bell] Alice", "nameplate tagged")
	world._receive({"type": "party_markers", "markers": []})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Party markers: none")), "empty markers notice")
	_check(actor.plate.text == "Alice", "nameplate untagged")
	# Server refusals are friendly, never raw codes.
	for code in ["party_marker_unavailable", "party_marker_cooldown"]:
		world._receive({"type": "error", "code": code})
		_check(not world.chat_ui.lines.any(func(l): return l.contains(code)), "no raw %s shown" % code)
	_check(world.chat_ui.lines.any(func(l): return l.contains("Only the party leader can tag")), "unavailable notice")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Give markers a breath")), "cooldown notice")
	# Wave 89: leader Mark... picker. Menu state gates the row to
	# the leader + online member + party_markers_v1; picker lists
	# the six markers (current labelled) + Clear + Back; picks send
	# the exact-id packet silently offline, refusals stay friendly.
	world.party_leader_id = "me"
	world.party_markers = {"a": "bell"}
	var mark_state: Dictionary = world._player_menu_state("a", "Alice")
	_check(bool(mark_state.get("party_mark", false)) and str(mark_state.get("marker", "")) == "bell", "leader menu state offers Mark with current tag")
	world.chat_ui.player_menu_state = mark_state
	_check(world.chat_ui._player_menu_entries("main").any(func(r): return r[1] == "mark"), "main menu has Mark... row for leader")
	var picker: Array = world.chat_ui._player_menu_entries("mark")
	_check(picker.size() == 8 and str(picker[0][0]) == "Mark bell (current)" and str(picker[6][1]) == "mark:clear", "picker lists markers + clear + back")
	world.chat_ui.player_menu_state = {}
	_check(not world.chat_ui._player_menu_entries("main").any(func(r): return r[1] == "mark"), "no Mark row without leader state")
	world.picked_peer_id = "a"
	world.peer_names = {"a": "Alice"}
	before = world.chat_ui.lines.size()
	world._on_player_action("mark:moon", "Alice")
	world._on_player_action("mark:clear", "Alice")
	_check(world.chat_ui.lines.size() == before, "mark picks send without notice")
	world._on_player_action("mark:skull", "Alice")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Markers are bell, leaf")), "unknown picker marker notice")
	world.picked_peer_id = "zz"
	world.peer_names = {"zz": "Zed"}
	world._on_player_action("mark:bell", "Zed")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Party member not found")), "non-member mark notice")
	world.markers_enabled = false
	world.picked_peer_id = "a"
	world.peer_names = {"a": "Alice"}
	var gated_before: int = world.chat_ui.lines.filter(func(l): return l.contains("Party markers need a newer")).size()
	world._on_player_action("mark:bell", "Alice")
	_check(world.chat_ui.lines.filter(func(l): return l.contains("Party markers need a newer")).size() == gated_before + 1, "mark pick gated without party_markers_v1")
	var hud_src := FileAccess.get_file_as_string("res://scripts/hud.gd")
	_check(hud_src.contains("or Mark them with a bell/leaf/star tag"), "help lists Mark picker")
	print("PARTY_MARKERS_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
