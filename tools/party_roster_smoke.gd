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
	var hud := FileAccess.get_file_as_string("res://scripts/hud.gd")
	_check(hud.contains("PartyRoster.rows("), "hud feeds live presence into roster rows")
	_check(hud.contains("roster_panel.visible = not rows.is_empty()"), "roster panel hides when solo")
	_check(hud.contains("PartyRoster.ally_state("), "ally frame tint uses shared low/down state")
	_check(hud.contains("shared_presence"), "hud reads roster from shared presence")
	print("PARTY_ROSTER_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
