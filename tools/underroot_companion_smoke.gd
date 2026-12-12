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

	if failures == 0:
		print("underroot_companion_smoke: 0 failures")
	else:
		push_error("underroot_companion_smoke: %d failures" % failures)
	quit(failures)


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
