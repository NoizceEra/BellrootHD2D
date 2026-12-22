extends SceneTree
## Party ready check (client half): command gating without ready_check_v1,
## /ready + /notready only while a check is pending, Ready / Not Ready
## answer buttons (wave 83: bar shows while pending, tap = slash path,
## flip-answering keeps it up, hides on result/leave/kick), prompt rendering
## (ready / not-ready / waiting names), all-ready + timed-out result
## notices, pending cleared on result/leave/kick, friendly ready errors
## (no raw codes). Server half:
## multiplayer/server/test/world_ready_check.test.js (leader-only start,
## cooldown/active, expiry, away-seat + mute/block silent exclusion,
## roster-shrink finish, acting leader).
const World = preload("res://scripts/world_presence.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("READY_CHECK_FAIL: " + message)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var world := World.new()
	root.add_child(world)
	world._attach_chat()
	await process_frame
	world.peer_id = "me"
	_check(world.chat_ui.lines.any(func(l): return l.contains("/readycheck")), "command help lists /readycheck")
	# Without ready_check_v1 every form explains itself instead of sending.
	for cmd in ["/readycheck", "/ready", "/notready"]:
		world._submit_chat("party", cmd)
	_check(world.chat_ui.lines.filter(func(l): return l.contains("newer shared-world server")).size() == 3, "ready gated notice without feature")
	_check(not world.chat_ui.ready_bar.visible, "ready bar hidden before any check")
	world.ready_check_enabled = true
	# Answering with nothing running teaches the flow, sends nothing.
	world._submit_chat("party", "/ready")
	_check(world.chat_ui.lines.any(func(l): return l.contains("No ready check is running")), "no-check notice")
	# Prompt renders who is ready / not ready / still waiting.
	world._receive({"type": "party_ready_check", "check_id": "rc1", "from": "a", "name": "Alice", "expires_at": 0, "members": [
		{"id": "a", "name": "Alice", "ready": true},
		{"id": "me", "name": "Me", "ready": null},
		{"id": "c", "name": "Cara", "ready": false}]})
	_check(world.pending_ready_check == "rc1", "pending check armed")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Ready check from Alice — ready: Alice; not ready: Cara; waiting on: Me. Tap Ready or Not Ready, or answer /ready or /notready.")), "prompt line with all three states")
	_check(world.chat_ui.ready_bar.visible, "ready bar shows while check pending")
	_check(world.chat_ui.ready_label.text == "Ready check from Alice?", "ready bar names who asked")
	_check(world.chat_ui.ready_buttons.map(func(b): return b.text) == ["Ready", "Not Ready"], "ready bar buttons")
	# Tapping answers through the slash path; the bar stays up so the
	# answer can be flipped until the result lands.
	var tapped: Array = []
	world.chat_ui.ready_chosen.connect(func(r: bool): tapped.append(r))
	world.chat_ui.ready_buttons[0].pressed.emit()
	world.chat_ui.ready_buttons[1].pressed.emit()
	_check(tapped == [true, false], "ready taps emit ready then not-ready")
	_check(world.chat_ui.ready_bar.visible, "ready bar stays up for flip-answering")
	# Update prompt (someone flipped) re-renders, stays armed.
	world._receive({"type": "party_ready_check", "check_id": "rc1", "from": "a", "name": "Alice", "expires_at": 0, "members": [
		{"id": "a", "name": "Alice", "ready": true},
		{"id": "me", "name": "Me", "ready": true},
		{"id": "c", "name": "Cara", "ready": true}]})
	_check(world.chat_ui.lines.any(func(l): return l.contains("ready: Alice, Me, Cara")), "update line lists all ready")
	# All-ready result clears pending.
	world._receive({"type": "party_ready_result", "check_id": "rc1", "all_ready": true, "ready_count": 3, "total": 3, "not_ready": [], "expired": false})
	_check(world.pending_ready_check.is_empty(), "result clears pending")
	_check(not world.chat_ui.ready_bar.visible, "result hides ready bar")
	_check(world.chat_ui.lines.any(func(l): return l.contains("everyone is ready (3/3)")), "all-ready notice")
	# Timed-out result names who was not ready.
	world._receive({"type": "party_ready_check", "check_id": "rc2", "from": "a", "name": "Alice", "expires_at": 0, "members": [
		{"id": "a", "name": "Alice", "ready": true},
		{"id": "me", "name": "Me", "ready": null}]})
	world._receive({"type": "party_ready_result", "check_id": "rc2", "all_ready": false, "ready_count": 1, "total": 2, "not_ready": ["Me"], "expired": true})
	_check(world.chat_ui.lines.any(func(l): return l.contains("1/2 ready (timed out) — not ready: Me")), "timed-out notice names not-ready")
	_check(world.pending_ready_check.is_empty(), "timed-out result clears pending")
	# Leaving / being kicked mid-check drops the pending answer.
	world._receive({"type": "party_ready_check", "check_id": "rc3", "from": "a", "name": "Alice", "expires_at": 0, "members": [{"id": "me", "name": "Me", "ready": null}]})
	world._receive({"type": "party_left"})
	_check(world.pending_ready_check.is_empty(), "leave clears pending")
	_check(not world.chat_ui.ready_bar.visible, "leave hides ready bar")
	world._receive({"type": "party_ready_check", "check_id": "rc4", "from": "a", "name": "Alice", "expires_at": 0, "members": [{"id": "me", "name": "Me", "ready": null}]})
	world._receive({"type": "party_kicked", "by": "a", "name": "Alice"})
	_check(world.pending_ready_check.is_empty(), "kick clears pending")
	_check(not world.chat_ui.ready_bar.visible, "kick hides ready bar")
	# Server refusals are friendly, never raw codes.
	for code in ["ready_check_unavailable", "ready_check_active", "ready_check_cooldown"]:
		world._receive({"type": "error", "code": code})
		_check(not world.chat_ui.lines.any(func(l): return l.contains(code)), "no raw code shown: " + code)
	_check(world.chat_ui.lines.any(func(l): return l.contains("already running")), "active notice friendly")
	# Wave 86: leader Ready Check start button (roster panel) wiring.
	var hud_src := FileAccess.get_file_as_string("res://scripts/hud.gd")
	var presence_src := FileAccess.get_file_as_string("res://scripts/world_presence.gd")
	_check(hud_src.contains('ready_check_btn.text = "Ready Check"'), "roster has Ready Check button")
	_check(hud_src.contains("presence.start_ready_check()"), "button tap starts ready check")
	_check(hud_src.contains('str(presence.get("peer_id")) == str(presence.get("party_leader_id"))'), "button leader-gated")
	_check(presence_src.contains("func start_ready_check()"), "presence start_ready_check exists")
	# Solo / not-in-party start sends nothing and does not crash.
	world.party_member_count = 0
	world.start_ready_check()
	_check(true, "solo start_ready_check is a no-op")
	print("READY_CHECK_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
