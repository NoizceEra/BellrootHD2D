extends SceneTree
## Friendly duel (duel_v1 client half): /duel gating and help, unknown-name
## notice, challenge/started/tap/ended packets render as cozy notices,
## accept/decline/tap commands track pending state, Accept / Decline
## answer buttons (wave 84: bar shows while pending, tap = slash path,
## hides on answer/withdrawn), and server refusals
## surface friendly with no raw codes. Server half:
## multiplayer/server/test/world_duel.test.js (opt-in challenge, first to
## 3 taps, mute/block/hidden-presence silence, auto-end rules).
const World = preload("res://scripts/world_presence.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("DUEL_FAIL: " + message)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var world := World.new()
	root.add_child(world)
	world._attach_chat()
	await process_frame
	world.peer_id = "me"
	_check(world.chat_ui.lines.any(func(l): return l.contains("/duel Name")), "command help lists duel")
	# Without duel_v1 the command explains itself, sends nothing.
	world._submit_chat("nearby", "/duel Alice")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Friendly duels need a newer")), "gated notice without duel_v1")
	_check(not world.chat_ui.duel_bar.visible, "duel bar hidden before any challenge")
	world.duel_enabled = true
	# Help, unknown target, and empty-state commands are friendly notices.
	world._submit_chat("nearby", "/duel")
	_check(world.chat_ui.lines.any(func(l): return l.contains("first to 3 gentle taps")), "duel help notice")
	world._submit_chat("nearby", "/duel Nobody")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Nearby player not found")), "unknown duel target notice")
	world._submit_chat("nearby", "/duel accept")
	_check(world.chat_ui.lines.any(func(l): return l.contains("No duel challenge is waiting")), "accept with none waiting")
	world._submit_chat("nearby", "/duel tap")
	_check(world.chat_ui.lines.any(func(l): return l.contains("No duel is running")), "tap with no duel")
	# Known nearby name challenges silently offline (socket closed).
	world.peer_names = {"a": "Alice", "me": "Me"}
	var before: int = world.chat_ui.lines.size()
	world._submit_chat("nearby", "/duel Alice")
	_check(world.chat_ui.lines.size() == before, "valid challenge sends without notice")
	world._receive({"type": "duel_challenge_sent", "name": "Alice"})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Duel challenge sent to Alice")), "challenge sent notice")
	# Incoming challenge arms accept; declining notices and clears it.
	world._receive({"type": "duel_challenge", "challenge_id": "c1", "name": "Alice", "expires_at": 0.0, "target_taps": 3})
	_check(world.pending_duel_challenge == "c1", "challenge armed")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Alice challenges you to a friendly tap-spar (first to 3 gentle taps, no harm done). Tap Accept or Decline")), "challenge notice mentions buttons")
	_check(world.chat_ui.duel_bar.visible, "duel bar shows while challenge pending")
	_check(world.chat_ui.duel_label.text == "Alice challenges you to a tap-spar?", "duel bar names challenger")
	_check(world.chat_ui.duel_buttons.map(func(b): return b.text) == ["Accept", "Decline"], "duel bar buttons")
	# Tapping Decline answers through the slash path and hides the bar.
	world.chat_ui.duel_buttons[1].pressed.emit()
	_check(world.pending_duel_challenge.is_empty(), "decline tap clears pending")
	_check(not world.chat_ui.duel_bar.visible, "decline tap hides duel bar")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Duel challenge declined")), "decline notice")
	world._receive({"type": "duel_declined", "name": "Alice"})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Alice declined the duel")), "declined-by notice")
	# Accept path, started/tap/ended rendering, opponent tracking.
	world._receive({"type": "duel_challenge", "challenge_id": "c2", "name": "Alice", "expires_at": 0.0, "target_taps": 3})
	_check(world.chat_ui.duel_bar.visible, "duel bar shows again for second challenge")
	world.chat_ui.duel_buttons[0].pressed.emit()
	_check(world.pending_duel_challenge.is_empty(), "accept tap clears pending")
	_check(not world.chat_ui.duel_bar.visible, "accept tap hides duel bar")
	# A withdrawn challenge hides the bar without an answer.
	world._receive({"type": "duel_challenge", "challenge_id": "c3", "name": "Alice", "expires_at": 0.0, "target_taps": 3})
	_check(world.chat_ui.duel_bar.visible, "duel bar shows for withdrawn challenge")
	world._receive({"type": "duel_left"})
	_check(world.pending_duel_challenge.is_empty(), "withdrawn clears pending")
	_check(not world.chat_ui.duel_bar.visible, "withdrawn hides duel bar")
	world._receive({"type": "duel_started", "opponent": "Alice", "target_taps": 3})
	_check(world.duel_opponent_name == "Alice", "opponent tracked")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Tap-spar with Alice begins")), "started notice")
	before = world.chat_ui.lines.size()
	world._submit_chat("nearby", "/duel tap")
	_check(world.chat_ui.lines.size() == before, "tap sends without notice while duelling")
	world._receive({"type": "duel_tap", "name": "Alice", "opponent": "Alice", "your_taps": 0, "opponent_taps": 1, "target_taps": 3})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Alice lands a gentle tap — you 0, Alice 1")), "tap notice")
	world._receive({"type": "duel_ended", "reason": "taps", "opponent": "Alice", "winner": "Alice", "your_taps": 1, "opponent_taps": 3})
	_check(world.duel_opponent_name.is_empty(), "ended clears opponent")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Alice wins 3–1")), "winner notice, winner score first")
	# Other endings render friendly too.
	world._receive({"type": "duel_started", "opponent": "Alice", "target_taps": 3})
	world._receive({"type": "duel_ended", "reason": "distance", "opponent": "Alice", "winner": null, "your_taps": 0, "opponent_taps": 0})
	_check(world.chat_ui.lines.any(func(l): return l.contains("wandered too far apart")), "distance ending notice")
	world._receive({"type": "duel_ended", "reason": "time", "opponent": "Alice", "winner": null, "your_taps": 2, "opponent_taps": 2})
	_check(world.chat_ui.lines.any(func(l): return l.contains("friendly draw at 2–2")), "draw ending notice")
	# Server refusals are friendly, never raw codes.
	for code in ["duel_unavailable", "duel_cooldown", "duel_too_far", "duel_tap_cooldown"]:
		world._receive({"type": "error", "code": code})
		_check(not world.chat_ui.lines.any(func(l): return l.contains(code)), "no raw %s shown" % code)
	_check(world.chat_ui.lines.any(func(l): return l.contains("That duel is not available")), "duel_unavailable notice")
	_check(world.chat_ui.lines.any(func(l): return l.contains("step closer to your sparring partner")), "duel_too_far notice")
	# Wave 87: Duel row in the player menu (state-gated) + dispatch by
	# exact picked id; absent without the duel state.
	world.chat_ui.show_player_menu("Alice", Vector2(10, 10), {"duel": true})
	var menu_texts: Array = []
	for child in world.chat_ui.player_menu_box.get_children():
		if child is Button:
			menu_texts.append(child.text)
	_check("Duel (tap-spar)" in menu_texts, "player menu has Duel row on duel server")
	world.chat_ui.show_player_menu("Alice", Vector2(10, 10), {})
	menu_texts.clear()
	for child in world.chat_ui.player_menu_box.get_children():
		if child is Button:
			menu_texts.append(child.text)
	_check(not ("Duel (tap-spar)" in menu_texts), "no Duel row without duel state")
	world.picked_peer_id = "a"
	before = world.chat_ui.lines.size()
	world._on_player_action("duel", "Alice")
	_check(world.chat_ui.lines.size() == before, "menu duel challenge sends without notice")
	world.duel_enabled = false
	world._on_player_action("duel", "Alice")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Friendly duels need a newer")), "menu duel gated notice without duel_v1")
	world.duel_enabled = true
	# Wave 87: running duel relabels the bar to Tap! / Leave; taps go
	# through the slash path; ending hides it and restores the labels.
	world._receive({"type": "duel_started", "opponent": "Alice", "target_taps": 3})
	_check(world.chat_ui.duel_bar.visible, "duel bar shows while duel running")
	_check(world.chat_ui.duel_buttons.map(func(b): return b.text) == ["Tap!", "Leave"], "running bar buttons are Tap!/Leave")
	_check(world.chat_ui.duel_label.text.contains("Alice"), "running bar names opponent")
	before = world.chat_ui.lines.size()
	world.chat_ui.duel_buttons[0].pressed.emit()
	_check(world.chat_ui.lines.size() == before, "Tap! button sends without notice")
	world.chat_ui.duel_buttons[1].pressed.emit()
	_check(world.chat_ui.lines.size() == before, "Leave button sends without notice")
	world._receive({"type": "duel_ended", "reason": "time", "opponent": "Alice", "winner": null, "your_taps": 1, "opponent_taps": 1})
	_check(not world.chat_ui.duel_bar.visible, "duel bar hides when duel ends")
	_check(world.chat_ui.duel_buttons.map(func(b): return b.text) == ["Accept", "Decline"], "bar labels restored after duel")
	var hud_src := FileAccess.get_file_as_string("res://scripts/hud.gd")
	_check(hud_src.contains("invite, whisper, inspect, trade, duel, follow"), "help lists duel in click/tap menu")
	print("DUEL_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
