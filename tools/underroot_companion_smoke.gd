extends SceneTree

const Discovery = preload("res://scripts/underroot/companion_discovery.gd")

var failures := 0


func _init() -> void:
	_expect_ids("empty", Discovery.discover(Discovery.REGION, []), [])
	_expect_ids("partial", Discovery.discover(Discovery.REGION, ["spring", "waterline"]), [])
	_expect_ids("full", Discovery.discover(Discovery.REGION, ["spring", "waterline", "shell_imprint", "root_span", "survey_post", "weathered_mark"]), ["chorling:gleamcoil", "chorling:wayroot"])
	_expect_ids("duplicate", Discovery.discover(Discovery.REGION, ["spring", "waterline", "shell_imprint", "spring"]), ["chorling:gleamcoil"])
	_expect_ids("unknown", Discovery.discover(Discovery.REGION, ["spring", "waterline", "shell_imprint", "invented_note"]), [])
	_expect_ids("forged region", Discovery.discover("underroot_lumenwater_forged", ["spring", "waterline", "shell_imprint"]), [])
	_expect_ids("forged observation type", Discovery.discover(Discovery.REGION, ["spring", "waterline", "shell_imprint", {"id": "survey_post"}]), [])

	var empty:={"scope":"verified_character","observations":[],"owned":[]}
	var eligible:={"scope":"verified_character","observations":["spring","waterline","shell_imprint"],"owned":[]}
	var earned:={"scope":"verified_character","observations":["spring","waterline","shell_imprint"],"owned":["chorling:gleamcoil"]}
	for pair in [[empty,true],[eligible,true],[earned,true],[{"scope":"session_only","observations":[],"owned":[]},false],[{"scope":"verified_character","observations":[],"owned":["chorling:gleamcoil"]},false],[{"scope":"verified_character","observations":["spring","spring"],"owned":[]},false]]:
		if Discovery.valid_shared_state(pair[0])!=pair[1]:_fail("shared state validation")
	if Discovery.shared_action(Vector3(5,0,9),empty).get("operation")!="observe":_fail("empty state should observe")
	if Discovery.shared_action(Vector3(5,0,9),eligible).get("operation")!="befriend":_fail("eligible state should befriend")
	if not Discovery.shared_action(Vector3(5,0,9),earned).is_empty():_fail("owned candidate must not repeat")
	if not Discovery.shared_action(Vector3.ZERO,eligible).is_empty():_fail("remote action")
	if failures == 0:
		print("underroot_companion_smoke: 0 failures")
	else:
		push_error("underroot_companion_smoke: %d failures" % failures)
	quit(1 if failures else 0)


func _expect_ids(label: String, candidates: Array, expected: Array) -> void:
	var actual: Array[String] = []
	for candidate in candidates:
		if candidate.has("owner") or candidate.has("owned") or candidate.has("reward") or candidate.has("rewards"):
			_fail("%s returned ownership or reward data" % label)
			return
		actual.append(candidate.get("id", ""))
	if actual != expected:
		_fail("%s expected %s, got %s" % [label, expected, actual])


func _fail(message: String) -> void:
	failures += 1
	push_error(message)
