extends SceneTree
## Party banner (party_banner_v1 client half): /banner gating, help,
## set/clear/list sends, incoming banner notice + roster line carry,
## silent sync storage, clear on leave, and server refusals surface
## friendly with no raw codes.
## Server half: multiplayer/server/test/world_party_banner.test.js
## (leader-only, sanitized <=80/no links, dedupe/cooldown, mute/block +
## presence opt-out silence, joiner sync, no coords/account ids).
const World = preload("res://scripts/world_presence.gd")
const PartyRoster = preload("res://scripts/party_roster.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("PARTY_BANNER_FAIL: " + message)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var world := World.new()
	root.add_child(world)
	world._attach_chat()
	await process_frame
	world.peer_id = "me"
	_check(world.chat_ui.lines.any(func(l): return l.contains("/banner goal")), "command help lists banner")
	# Without party_banner_v1 the command explains itself, sends nothing.
	world._submit_chat("nearby", "/banner Rootside errands")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Party banners need a newer")), "gated notice without party_banner_v1")
	world.banner_enabled = true
	world._submit_chat("nearby", "/banner help")
	_check(world.chat_ui.lines.any(func(l): return l.contains("leader's pinned goal")), "help explains banner")
	# Valid sends are silent offline (socket closed): list, set, clear.
	var before: int = world.chat_ui.lines.size()
	for cmd in ["/banner", "/banner show", "/banner Rootside errands, slow pace", "/banner clear"]:
		world._submit_chat("nearby", cmd)
	_check(world.chat_ui.lines.size() == before, "valid banner commands send without notice")
	# Silent sync stores the banner; the roster line carries it for joiners.
	world._receive({"type": "party_banner", "text": "Rootside errands, slow pace", "by_name": "Alice", "announce": false})
	_check(world.party_banner == "Rootside errands, slow pace", "sync stores banner")
	_check(world.chat_ui.lines.size() == before, "sync is silent")
	world._receive({"type": "party_state", "leader": "a", "members": [{"id": "a", "name": "Alice", "online": true}, {"id": "me", "name": "Me", "online": true}]})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Party: Alice (leader), Me — Banner: Rootside errands, slow pace")), "roster line carries banner")
	# Announced set/clear notice with setter name.
	world._receive({"type": "party_banner", "text": "Bell run at dusk", "by_name": "Alice", "announce": true})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Party banner: Bell run at dusk (pinned by Alice)")), "announced banner notice")
	world._receive({"type": "party_banner", "text": "", "by_name": "", "announce": true})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Party banner: none")), "cleared banner notice")
	_check(world.party_banner.is_empty(), "clear empties stored banner")
	# Leaving drops any stored banner.
	world._receive({"type": "party_banner", "text": "Bell run", "by_name": "Alice", "announce": false})
	world._receive({"type": "party_left"})
	_check(world.party_banner.is_empty() and world.party_banner_by.is_empty(), "leave clears banner")
	# Server refusals are friendly, never raw codes.
	for code in ["party_banner_unavailable", "party_banner_cooldown"]:
		world._receive({"type": "error", "code": code})
		_check(not world.chat_ui.lines.any(func(l): return l.contains(code)), "no raw %s shown" % code)
	_check(world.chat_ui.lines.any(func(l): return l.contains("Only the party leader can pin the banner")), "unavailable notice")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Give the banner a breath")), "cooldown notice")
	# Wave 92: persistent roster banner line + leader Set/Clear buttons.
	_check(PartyRoster.banner_line("Rootside errands", "Alice") == "Banner: Rootside errands — Alice", "banner line carries goal and setter")
	_check(PartyRoster.banner_line("Rootside errands", "") == "Banner: Rootside errands", "banner line without setter")
	_check(PartyRoster.banner_line("", "Alice") == "" and PartyRoster.banner_line("  ", "") == "", "no banner hides the label")
	var hud_src := FileAccess.get_file_as_string("res://scripts/hud.gd")
	_check(hud_src.contains("roster_banner_label") and hud_src.contains("PartyRoster.banner_line"), "hud shows persistent banner label")
	_check(hud_src.contains("Set Banner") and hud_src.contains("Clear Banner") and hud_src.contains("banner_enabled"), "hud leader banner buttons gated")
	_check(hud_src.contains("Set Banner under the party list"), "help mentions Set Banner")
	world.banner_enabled = true
	world._receive({"type": "party_banner", "text": "Bell run", "by_name": "Me", "announce": false})
	world.open_banner_entry()
	_check(world.chat_ui.entry.text == "/banner Bell run", "Set Banner prefills current goal")
	var lines_before: int = world.chat_ui.lines.size()
	world.party_member_count = 2
	world.clear_banner()
	_check(world.chat_ui.lines.size() == lines_before, "Clear Banner sends without notice")
	world.banner_enabled = false
	world.clear_banner()
	_check(world.chat_ui.lines.any(func(l): return l.contains("Party banners need a newer")), "Clear Banner gated without party_banner_v1")
	print("PARTY_BANNER_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
