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
	# Ping buttons (wave 82): hidden solo / without the feature, shown
	# in a party; a tap sends silently through the slash path and
	# closes the bar, so touch players can call for help.
	var ui = world.chat_ui
	_check(not ui.ping_button.visible, "ping toggle hidden without party_ping_v1")
	_check(not ui.ping_bar.visible, "ping bar starts hidden")
	_check(ui.ping_buttons.size() == 6, "six ping buttons")
	_check(ui.PING_WORDS == world.PARTY_PING_KINDS, "button words match ping kinds")
	_check(ui.ping_buttons[0].text == "Here" and ui.ping_buttons[5].text == "Go", "ping button labels")
	world.ping_enabled = true
	world.party_members = [{"id": "a", "name": "Alice", "online": true}, {"id": "me", "name": "Me", "online": true}]
	world.party_member_count = 2
	world._refresh_ping_button()
	_check(ui.ping_button.visible, "ping toggle shows in a party")
	ui.emote_bar.visible = true
	ui.ping_button.pressed.emit()
	_check(ui.ping_bar.visible and not ui.emote_bar.visible, "Ping toggle opens bar, closes emote bar")
	var ping_before: int = ui.lines.size()
	ui.ping_buttons[1].pressed.emit()
	_check(not ui.ping_bar.visible, "picking a ping closes bar")
	_check(ui.lines.size() == ping_before, "ping button sends without notice")
	world.party_member_count = 1
	world._refresh_ping_button()
	_check(not ui.ping_button.visible, "ping toggle hides solo")
	world.party_member_count = 2
	world._submit_chat("nearby", "/ping ?")
	_check(world.chat_ui.lines.any(func(l): return l.contains("preset signal to your party")), "help lists kinds")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Ping button beside Chat")), "/ping help mentions the button")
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
	# Match real peer construction: configure owns both sprite and plate.
	actor.presence_only = true
	actor.configure("Alice", "bellstaff")
	root.add_child(actor)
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
	# Release the fixture-owned peer visual and chat tree before renderer shutdown.
	world.peers.clear()
	actor.queue_free()
	world.queue_free()
	await process_frame
	await process_frame
	quit(1 if failures > 0 else 0)
