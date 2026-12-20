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
	print("PARTY_MARKERS_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
