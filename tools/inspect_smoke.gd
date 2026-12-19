extends SceneTree
## Player inspect (inspect_v1 client half): /inspect gating and help,
## unknown-name notice, party-roster name resolution, card rendering
## (calling/level/region/companion/party/LFG), and server refusals
## surface friendly with no raw codes. Server half:
## multiplayer/server/test/world_inspect.test.js (nearby/party/self,
## mute/block/hidden-presence silence, cooldown, no coords/account ids).
const World = preload("res://scripts/world_presence.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("INSPECT_FAIL: " + message)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var world := World.new()
	root.add_child(world)
	world._attach_chat()
	await process_frame
	world.peer_id = "me"
	_check(world.chat_ui.lines.any(func(l): return l.contains("/inspect Name")), "command help lists inspect")
	# Without inspect_v1 the command explains itself, sends nothing.
	world._submit_chat("nearby", "/inspect Alice")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Player profiles need a newer")), "gated notice without inspect_v1")
	world.inspect_enabled = true
	world._submit_chat("nearby", "/inspect Nobody")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Player not found or name ambiguous")), "unknown inspect target notice")
	# Known nearby + party-roster names send silently offline (socket closed).
	world.peer_names = {"a": "Alice", "me": "Me"}
	world.party_members = [{"id": "c", "name": "Cara", "online": true}]
	var before: int = world.chat_ui.lines.size()
	world._submit_chat("nearby", "/inspect Alice")
	_check(world.chat_ui.lines.size() == before, "valid nearby inspect sends without notice")
	world._submit_chat("nearby", "/profile Cara")
	_check(world.chat_ui.lines.size() == before, "party member resolves via roster alias")
	world._submit_chat("nearby", "/inspect")
	_check(world.chat_ui.lines.size() == before, "bare /inspect sends self card request")
	# Card rendering: full card, then bare card.
	world._receive({"type": "inspect", "name": "Alice", "class_id": "bell_staff", "level": 12, "region": "chimecross", "companion": "mossbell", "in_party": true, "same_party": false, "looking_for_group": true, "self": false})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Alice — Bell Staff Lv12 · Chimecross")), "card header line")
	_check(world.chat_ui.lines.any(func(l): return l.contains("companion Mossbell") and l.contains("in a party") and l.contains("looking for a group")), "card detail line")
	world._receive({"type": "inspect", "name": "Me", "class_id": "", "level": null, "region": "", "companion": "", "in_party": false, "same_party": false, "looking_for_group": false, "self": true})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Me (you)")), "self card marked")
	_check(world.chat_ui.lines.any(func(l): return l.contains("wandering the roots")), "bare card detail line")
	# Server refusals are friendly, never raw codes.
	for code in ["inspect_unavailable", "inspect_cooldown"]:
		world._receive({"type": "error", "code": code})
		_check(not world.chat_ui.lines.any(func(l): return l.contains(code)), "no raw %s shown" % code)
	_check(world.chat_ui.lines.any(func(l): return l.contains("That profile is not available")), "inspect_unavailable notice")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Give profiles a breath")), "inspect_cooldown notice")
	print("INSPECT_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
