extends SceneTree
## Party ping (party_ping_v1 client half): /ping gating, help, kind
## allowlist + aliases, incoming ping notice + nameplate flash resolved
## through the party roster (name + kind only on the wire), unknown kinds
## ignored, and server refusals surface friendly with no raw codes.
## Server half: multiplayer/server/test/world_party_ping.test.js (any
## member, cooldown/dedupe, mute/block + presence opt-out silence, away
## seats, no coords/account ids).
const World = preload("res://scripts/world_presence.gd")
const Visual = preload("res://scripts/online_visual.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("PARTY_PING_FAIL: " + message)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var world := World.new()
	root.add_child(world)
	world._attach_chat()
	await process_frame
	world.peer_id = "me"
	_check(world.chat_ui.lines.any(func(l): return l.contains("/ping help")), "command help lists ping")
	# Without party_ping_v1 the command explains itself, sends nothing.
	world._submit_chat("nearby", "/ping here")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Party pings need a newer")), "gated notice without party_ping_v1")
	world.ping_enabled = true
	world.party_members = [{"id": "a", "name": "Alice", "online": true}, {"id": "me", "name": "Me", "online": true}]
	world._submit_chat("nearby", "/ping ?")
	_check(world.chat_ui.lines.any(func(l): return l.contains("preset signal to your party")), "help lists kinds")
	world._submit_chat("nearby", "/ping skull")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Pings are here, help, look, ready, wait, or go")), "unknown kind notice")
	world._submit_chat("nearby", "/ping meet me at the bridge")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Pings are here")), "no free text")
	# Valid sends are silent offline (socket closed): plain, kinds, aliases.
	var before: int = world.chat_ui.lines.size()
	for cmd in ["/ping", "/ping here", "/ping help", "/ping look", "/ping ready", "/ping wait", "/ping go", "/ping sos", "/ping over"]:
		world._submit_chat("nearby", cmd)
	_check(world.chat_ui.lines.size() == before, "valid ping commands send without notice")
	# Incoming ping: notice line + nameplate flash on the roster actor.
	var actor := Visual.new()
	root.add_child(actor)
	actor.presence_only = true
	actor.label_name = "Alice"
	world.peers = {"a": actor}
	world._receive({"type": "party_ping", "name": "Alice", "kind": "help"})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Party ping: Alice — help, please")), "ping notice line")
	_check(actor.plate.text == "Alice [!help]", "nameplate flashes ping kind")
	actor.set_ping("")
	_check(actor.plate.text == "Alice", "ping flash clears")
	# Unknown kind on the wire is ignored entirely.
	before = world.chat_ui.lines.size()
	world._receive({"type": "party_ping", "name": "Alice", "kind": "skull"})
	_check(world.chat_ui.lines.size() == before, "unknown wire kind ignored")
	_check(actor.plate.text == "Alice", "unknown wire kind no flash")
	# Server refusals are friendly, never raw codes.
	for code in ["party_ping_unavailable", "party_ping_cooldown"]:
		world._receive({"type": "error", "code": code})
		_check(not world.chat_ui.lines.any(func(l): return l.contains(code)), "no raw %s shown" % code)
	_check(world.chat_ui.lines.any(func(l): return l.contains("Pings ring your party")), "unavailable notice")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Give pings a breath")), "cooldown notice")
	print("PARTY_PING_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
