extends SceneTree
## Wave 52: MP party roster frames (who is in my party, who leads, who
## is away) + companion low/down name tint. Pure wording in
## scripts/party_roster.gd; hud.gd wiring checked by source.
const Roster = preload("res://scripts/party_roster.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("PARTY_ROSTER_FAIL: " + message)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	_check(Roster.rows([], "me", "", []).is_empty(), "solo: no roster rows")
	var members := [
		{"id": "me", "name": "Me", "online": true},
		{"id": "a", "name": "Alice", "online": true},
		{"id": "b", "name": "Bram", "online": true},
		{"id": "c", "name": "Clover", "online": false},
		{"id": "", "name": "Ghost", "online": true},
		"junk",
	]
	var rows: Array = Roster.rows(members, "me", "a", ["a"])
	_check(rows.size() == 3, "self/id-less/malformed excluded, others kept")
	_check(rows[0].text == "Alice (leader) — nearby" and rows[0].tone == "leader", "leader nearby row")
	_check(rows[1].text == "Bram — elsewhere" and rows[1].tone == "online", "online far row")
	_check(rows[2].text == "Clover — away" and rows[2].tone == "away", "offline row reads away")
	var no_leader: Array = Roster.rows(members, "me", "", ["a", "b"])
	_check(no_leader[0].text == "Alice — nearby" and no_leader[0].tone == "online", "no leader id: no leader tag/tone")
	_check(Roster.rows([{"id": "x", "name": "  ", "online": true}], "me", "", [])[0].text == "Adventurer — elsewhere", "blank name falls back, never empty row")
	_check(Roster.ally_state(0.0, 100.0, false) == "down", "dead ally is down")
	_check(Roster.ally_state(0.0, 100.0, true) == "down", "zero hp is down even if alive flag lags")
	_check(Roster.ally_state(29.0, 100.0, true) == "low", "under 30% is low")
	_check(Roster.ally_state(30.0, 100.0, true) == "ok", "exactly 30% is ok (vignette line)")
	_check(Roster.ally_state(80.0, 100.0, true) == "ok", "healthy ally ok")
	# Wave 73: rows carry id/name for clickable roster + Follow steering.
	_check(rows[0].id == "a" and rows[0].name == "Alice", "roster row carries member id and name")
	_check(Roster.follow_step(Vector2.ZERO, Vector2(10, 0)).state == "walk", "follow walks toward a member ahead")
	_check(Roster.follow_step(Vector2.ZERO, Vector2(10, 0)).input == Vector2.RIGHT, "follow direction points at the member")
	_check(Roster.follow_step(Vector2.ZERO, Vector2(0, 2.2)).state == "wait", "follow idles at stop distance")
	_check(Roster.follow_step(Vector2.ZERO, Vector2(0, 61)).state == "lost", "follow gives up past max distance (no ferry)")
	_check(Roster.follow_step(Vector2(5, 5), Vector2(5, 5)).input == Vector2.ZERO, "follow on top of member stands still")
	var hud := FileAccess.get_file_as_string("res://scripts/hud.gd")
	_check(hud.contains("PartyRoster.rows("), "hud feeds live presence into roster rows")
	_check(hud.contains("roster_panel.visible = not rows.is_empty()"), "roster panel hides when solo")
	_check(hud.contains("PartyRoster.ally_state("), "ally frame tint uses shared low/down state")
	_check(hud.contains("shared_presence"), "hud reads roster from shared presence")
	_check(hud.contains("_on_roster_row_pressed") and hud.contains("open_roster_menu"), "roster rows are clickable into the player menu")
	var chat_ui := FileAccess.get_file_as_string("res://scripts/world_chat_ui.gd")
	_check(chat_ui.contains("\"Follow\", \"follow\"") and chat_ui.contains("Stop Following"), "player menu offers Follow / Stop Following")
	var presence := FileAccess.get_file_as_string("res://scripts/world_presence.gd")
	_check(presence.contains("func open_roster_menu") and presence.contains("\"follow\":"), "presence opens roster menu and handles follow")
	# Wave 85: Leave Party button + leader Kick/Make Leader menu rows
	# (all three were slash-only: /leave, /kick Name, /promote Name).
	_check(hud.contains("\"Leave Party\"") and hud.contains("_on_leave_party_pressed"), "roster panel offers Leave Party")
	_check(chat_ui.contains("\"Kick from Party\", \"kick\"") and chat_ui.contains("\"Make Leader\", \"promote\""), "player menu offers Kick / Make Leader")
	_check(chat_ui.contains("party_leader"), "leader rows gated on menu state")
	_check(presence.contains("func leave_party") and presence.contains("\"kick\", \"promote\":"), "presence handles leave/kick/promote")
	_check(presence.contains("party_leader_id == peer_id"), "leader rows only when I lead")
	var player_src := FileAccess.get_file_as_string("res://scripts/player.gd")
	_check(player_src.contains("func toggle_follow") and player_src.contains("_follow_input"), "player steers follow client-side")
	print("PARTY_ROSTER_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
