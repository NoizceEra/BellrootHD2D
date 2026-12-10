extends SceneTree

const Climax := preload("res://scripts/climax.gd")
const WorldMoments := preload("res://scripts/world_moments.gd")

var passed := 0
var failed := 0

func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
		print("M24_PASS: " + label)
	else:
		failed += 1
		push_error("M24_FAIL: " + label)

func _initialize() -> void:
	check(Climax.journal_entry({}).is_empty(), "legacy and new saves hide the late-game foundation")
	var flags := {"chorus": true, "sky": "", "chests": []}
	check(Climax.journal_entry(flags).hook == "" and Climax.quest_info(flags).objective.contains("0/%d" % Climax.regional_total()), "local resolution exposes only non-spoiler optional progress")
	var tie: Dictionary = flags.duplicate(true)
	var free: Dictionary = flags.duplicate(true)
	tie.sky = "tie"
	free.sky = "free"
	check(Climax.cloudgrove_callback(tie) != Climax.cloudgrove_callback(free), "both existing Cloudgrove choices retain distinct callbacks")
	check(Climax.journal_entry(tie).hook == Climax.journal_entry(free).hook and Climax.journal_entry(tie).hook != "", "either choice leads to the same unresolved hook")
	for trail_id in WorldMoments.TRAILS:
		for index in WorldMoments.TRAILS[trail_id].steps.size():
			WorldMoments.take_clue(free, trail_id, index)
	check(Climax.regional_count(free) == Climax.regional_total(), "all optional regional accounts are counted from existing chest state")
	var loaded: Dictionary = JSON.parse_string(JSON.stringify(free))
	check(not loaded.has("climax") and Climax.journal_entry(loaded) == Climax.journal_entry(free), "JSON round-trip needs no migration or ending flag")
	check(Climax.cloudgrove_callback({"chorus": true, "sky": "future"}) == "", "unknown choice values cannot author new canon")
	print("M24_CLIMAX_RESULTS: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
