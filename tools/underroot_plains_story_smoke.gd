extends SceneTree

const Plains = preload("res://scripts/underroot/great_plains_story.gd")

const COMPLETED_ACT := {"schema": 1, "stage": 4, "choice": "preserve"}
const ACCEPTED_CHARTER := {"schema": "underroot-charter-v1", "accepted": true}

var failures := 0
var checks := 0


func _init() -> void:
	_test_identity_and_enablement()
	_test_eligibility()
	_test_progression_and_choices()
	_test_invalid_states_and_replay()
	_test_purity()
	_test_narrative()
	_test_geometry()
	if failures == 0:
		print("underroot_plains_story_smoke: %d checks, 0 failures" % checks)
	else:
		push_error("underroot_plains_story_smoke: %d failure(s)" % failures)
	quit(1 if failures else 0)


func _check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(message)


func _flags(choice: String = "preserve") -> Dictionary:
	return {
		"underroot_act": {"schema": 1, "stage": 4, "choice": choice},
		"underroot_charter": ACCEPTED_CHARTER.duplicate(true),
		"quests":{"m24_lantern":{"n":1,"done":true}},
		"testimonies":["lebellia_charter","lebellia_council","lebellia_records"],
		"underroot_unaa":{"schema":1,"records":["boot","accord_ledger","memorial_register","annex_index"]},
	}


func _test_identity_and_enablement() -> void:
	_check(Plains.KEY == "underroot_plains", "story key must remain stable")
	_check(Plains.ID == "great_plains_frontier", "region id must remain stable")
	_check(Plains.NAME is String and not Plains.NAME.is_empty(), "region must have a display name")
	_check(Plains.CENTER == Vector3(1300, 0, 400), "region center must remain fixed")
	_check(Plains.ARRIVAL is Vector3 and Plains.ARRIVAL.is_finite(), "arrival must be a finite position")
	_check(Plains.VAULT_EXIT == Vector3(1166, 0, 400), "Vault exit must remain fixed")
	_check(not Plains.enabled([]), "ordinary native launch must keep candidate story disabled")
	for argument in ["--qa-underroot-charter", "--qa-underroot-routes", "--qa-great-plains"]:
		_check(not Plains.enabled([argument]), "%s alone must not enable the candidate story" % argument)
	_check(Plains.enabled(["--qa-underroot-charter","--qa-underroot-routes","--qa-great-plains"]),"All flags enable the candidate")
	_check(not Plains.enabled(["--qa-underroot", "--qa-plains", "--editor"]), "unrelated arguments must not enable the story")


func _test_eligibility() -> void:
	_check(Plains.eligible(_flags()), "completed Vault act and accepted charter must be eligible")
	_check(Plains.eligible(_flags("share")), "both Vault choices must have equal eligibility")
	for flags in [
		{},
		{"underroot_act": COMPLETED_ACT.duplicate(true)},
		{"underroot_charter": ACCEPTED_CHARTER.duplicate(true)},
		{"underroot_act": {"schema": 1, "stage": 3, "choice": ""}, "underroot_charter": ACCEPTED_CHARTER.duplicate(true)},
		{"underroot_act": {"schema": 1, "stage": 4, "choice": "forged"}, "underroot_charter": ACCEPTED_CHARTER.duplicate(true)},
		{"underroot_act": COMPLETED_ACT.duplicate(true), "underroot_charter": {"schema": "underroot-charter-v1", "accepted": false}},
		{"underroot_act": COMPLETED_ACT.duplicate(true), "underroot_charter": {"schema": "wrong", "accepted": true}},
	]:
		_check(not Plains.eligible(flags), "ineligible prerequisites must be rejected: %s" % [flags])


func _test_progression_and_choices() -> void:
	var flags := _flags()
	var state: Dictionary = {}
	var records: Array = []
	for id in Plains.ORDER:
		var next := Plains.propose(flags, id)
		_check(next is Dictionary and not next.is_empty(), "ordered site %s must propose a state" % id)
		_check(Plains.valid(next, flags), "proposal for %s must be valid" % id)
		_check(next.get("records") is Array, "proposal must contain bounded records")
		if next.get("records") is Array:
			records = next.records
			_check(records.size() == state.get("records", []).size() + 1, "proposal must append exactly one record")
			_check(records.back() == id, "proposal must append %s in order" % id)
		flags[Plains.KEY] = next
		state = next
	_check(records == Plains.ORDER, "completed records must exactly match ORDER")
	_check(Plains.objective(flags) is String and not Plains.objective(flags).is_empty(), "completed story must retain an objective string")
	_check(Plains.goal(flags).is_finite(), "completed story must retain a goal string")


func _test_invalid_states_and_replay() -> void:
	var eligible := _flags()
	for state in [
		null, [], {"schema": 1}, {"schema": 2, "records": []},
		{"schema": 1, "records": "fox_scout"},
		{"schema": 1, "records": []},
		{"schema": 1, "records": ["owl_liaison"]},
		{"schema": 1, "records": ["fox_scout", "fox_scout"]},
		{"schema": 1, "records": ["fox_scout", "unknown"]},
		{"schema": 1, "records": Plains.ORDER.duplicate(), "extra": true},
	]:
		_check(not Plains.valid(state, eligible), "malformed or forged state must be rejected: %s" % [state])
	var first := Plains.propose(eligible, Plains.ORDER[0])
	eligible[Plains.KEY] = first
	_check(Plains.propose(eligible, Plains.ORDER[0]).is_empty(), "completed record must not replay")
	_check(Plains.propose(eligible, Plains.ORDER[2]).is_empty(), "records must not be accepted out of order")
	var progressed := eligible.duplicate(true)
	for index in range(1, Plains.ORDER.size()):
		var next := Plains.propose(progressed, Plains.ORDER[index])
		progressed[Plains.KEY] = next
	for id in Plains.ORDER:
		_check(Plains.propose(progressed, id).is_empty(), "completed story must reject replay of %s" % id)


func _test_purity() -> void:
	var flags := _flags()
	var before := flags.duplicate(true)
	var proposed := Plains.propose(flags, Plains.ORDER[0])
	_check(flags == before, "propose must not mutate caller flags")
	_check(not proposed.is_empty(), "purity test requires a proposal")
	if proposed.get("records") is Array:
		proposed.records.append("forged")
	_check(flags == before, "proposal mutation must not alias caller flags")


func _test_narrative() -> void:
	var flags := _flags()
	var combined := ""
	for id in Plains.ORDER:
		var line: Variant = Plains.speech(id, flags)
		_check(line is String and not line.is_empty(), "site %s must provide dialogue" % id)
		combined += " " + str(line)
		var next := Plains.propose(flags, id)
		if not next.is_empty():
			flags[Plains.KEY] = next
	var lower := combined.to_lower()
	for fact in ["fox", "owl", "automaton", "turtles", "great plains", "vault"]:
		_check(lower.contains(fact), "dialogue must establish narrative fact: %s" % fact)
	for forbidden in ["bell origin", "origin of the bell", "bell was made", "bell was forged", "bell was created"]:
		_check(not lower.contains(forbidden), "dialogue must not reveal the bell origin: %s" % forbidden)


func _test_geometry() -> void:
	var expected := {
		"fox_scout": Vector3(-14, 0, 6),
		"owl_liaison": Vector3(0, 0, -8),
		"automaton_watch": Vector3(14, 0, 6),
		"fox_keeper": Vector3(28, 0, -6),
	}
	_check(Plains.ORDER == ["fox_scout", "owl_liaison", "automaton_watch", "fox_keeper"], "site order must remain canonical")
	_check(Plains.SITES == expected, "site local geometry must remain canonical")
	for id in Plains.ORDER:
		var world_pos: Vector3 = Plains.CENTER + expected[id]
		_check(Plains.holds(world_pos), "site %s must lie inside the region" % id)
		_check(Plains.at_site(world_pos) == id, "site center must resolve %s" % id)
		_check(Plains.at_site(world_pos + Vector3(1.799, 0, 0)) == id, "site proximity must include its bounded interior")
		_check(Plains.at_site(world_pos + Vector3(1.801, 0, 0)) == "", "site proximity must exclude points beyond its bound")
	_check(not Plains.holds(Vector3(INF, 0, 0)), "holds must reject non-finite positions")
	_check(Plains.at_site(Vector3(NAN, 0, 0)) == "", "at_site must reject non-finite positions")
	_check(Plains.holds(Plains.CENTER), "region must contain its center")
	_check(not Plains.holds(Plains.CENTER + Vector3(1000, 0, 1000)), "region containment must be bounded")
