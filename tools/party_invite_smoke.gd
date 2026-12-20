extends SceneTree
## Party invite lifecycle (client half): a lapsed server invite (30s TTL)
## is refused locally with a clear notice instead of a doomed round-trip,
## a live invite still accepts, /decline consumes a live invite, /kick
## resolves roster names (including away members), kicked/declined
## notices land, and party error codes surface as friendly chat notices.
## Server half: multiplayer/server/test/world_parties.test.js.
const World = preload("res://scripts/world_presence.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("PARTY_INVITE_FAIL: " + message)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var world := World.new()
	root.add_child(world)
	world._attach_chat()
	await process_frame
	var now_ms := Time.get_unix_time_from_system() * 1000.0
	# Expired invite: stored with its expiry, /accept refuses and clears it.
	world._receive({"type": "party_invite", "invite_id": "old", "name": "Alice", "expires_at": now_ms - 1000.0})
	_check(world.pending_party_invite == "old", "invite stored")
	_check(world.pending_party_invite_expires_at > 0.0, "expiry stored")
	world._submit_chat("party", "/accept")
	_check(world.pending_party_invite.is_empty(), "expired invite cleared on accept")
	_check(world.chat_ui.lines.any(func(l): return l.contains("invitation has expired")), "expiry notice shown")
	# Live invite: /accept consumes it (send is a no-op while offline).
	world._receive({"type": "party_invite", "invite_id": "fresh", "name": "Bob", "expires_at": now_ms + 30000.0})
	world._submit_chat("party", "/accept")
	_check(world.pending_party_invite.is_empty() and world.pending_party_invite_expires_at == 0.0, "live invite consumed")
	# No invite pending: clear notice, no crash.
	world._submit_chat("party", "/accept")
	_check(world.chat_ui.lines.any(func(l): return l.contains("No pending party invitation")), "empty accept notice")
	# Party error codes become friendly chat notices, not generic warnings.
	world._receive({"type": "error", "code": "party_full"})
	_check(world.chat_ui.lines.any(func(l): return l.contains("That party is full")), "party_full notice")
	world._receive({"type": "error", "code": "party_invite_cooldown"})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Invitation already pending")), "cooldown notice")
	world._receive({"type": "error", "code": "invalid_party_invite"})
	_check(world.chat_ui.lines.any(func(l): return l.contains("no longer valid")), "invalid invite notice")
	# /decline consumes a live invite and confirms locally.
	world._receive({"type": "party_invite", "invite_id": "decline-me", "name": "Carol", "expires_at": now_ms + 30000.0})
	_check(world.chat_ui.lines.any(func(l): return l.contains("/accept or /decline")), "invite notice offers decline")
	world._submit_chat("party", "/decline")
	_check(world.pending_party_invite.is_empty() and world.pending_party_invite_expires_at == 0.0, "decline consumes invite")
	_check(world.chat_ui.lines.any(func(l): return l.contains("invitation declined")), "decline notice shown")
	world._submit_chat("party", "/decline")
	_check(world.chat_ui.lines.any(func(l): return l.contains("No pending party invitation")), "empty decline notice")
	# Inviter-side decline notice.
	world._receive({"type": "party_invite_declined", "by": "x", "name": "Carol"})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Carol declined your party invitation")), "declined notice shown")
	# Roster is stored from party_state; /kick resolves away members too.
	world._receive({"type": "party_state", "id": "p1", "leader": "me", "members": [{"id": "me", "name": "Me", "online": true}, {"id": "b", "name": "Bob", "online": true}, {"id": "c", "name": "Carol", "online": false}]})
	_check(world.party_member_count == 3 and world.party_members.size() == 3, "roster stored")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Carol (away)")), "away roster notice")
	world._submit_chat("party", "/kick Carol")
	_check(not world.chat_ui.lines.any(func(l): return l.contains("Party member not found")), "kick resolves away member")
	world._submit_chat("party", "/kick Nobody")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Party member not found")), "kick unknown member notice")
	world._receive({"type": "party_kick_sent", "target": "c", "name": "Carol"})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Removed Carol from the party")), "kick sent notice")
	# Being kicked clears party state with a clear notice.
	world._receive({"type": "party_kicked", "by": "me", "name": "Me"})
	_check(world.party_member_count == 0 and world.party_members.is_empty(), "kicked clears party state")
	_check(world.chat_ui.lines.any(func(l): return l.contains("removed from the party by Me")), "kicked notice shown")
	world._receive({"type": "error", "code": "party_kick_unavailable"})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Only the party leader")), "kick error notice")
	# Leadership handover: roster marks the leader, /promote resolves from
	# the roster, promote ack + refusal surface as friendly notices.
	world._receive({"type": "party_state", "id": "p1", "leader": "me", "members": [{"id": "me", "name": "Me", "online": true}, {"id": "b", "name": "Bob", "online": true}]})
	_check(world.party_leader_id == "me", "leader id stored")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Me (leader)")), "leader marked in roster notice")
	var lines_before: int = world.chat_ui.lines.size()
	world._submit_chat("party", "/promote Bob")
	_check(world.chat_ui.lines.size() == lines_before, "promote resolves roster member")
	world._receive({"type": "party_promote_sent", "target": "b", "name": "Bob"})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Bob now leads the party")), "promote sent notice")
	world._receive({"type": "error", "code": "party_promote_unavailable"})
	_check(world.chat_ui.lines.any(func(l): return l.contains("hand over leadership")), "promote error notice")
	# Chat duplicate suppression + cooldown surface as friendly notices,
	# never raw error codes (server half: chat_dedupe.test.js).
	world._receive({"type": "error", "code": "chat_duplicate"})
	_check(world.chat_ui.lines.any(func(l): return l.contains("You just said that")), "duplicate chat notice")
	world._receive({"type": "error", "code": "chat_cooldown"})
	_check(world.chat_ui.lines.any(func(l): return l.contains("chat is cooling down")), "chat cooldown notice")
	world._receive({"type": "error", "code": "party_required"})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Join a party before using party chat")), "party_required notice")
	_check(not world.chat_ui.lines.any(func(l): return l.contains("chat_duplicate") or l.contains("chat_cooldown")), "no raw chat codes shown")
	print("PARTY_INVITE_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
