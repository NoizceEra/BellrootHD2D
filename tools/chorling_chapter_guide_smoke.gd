extends SceneTree
## Chorling chapter guide commentary (backlog #45, partial):
## stage derives read-only from existing flags.chests beat keys,
## every Chorling has a distinct warm line per stage 1-5, unknown
## ids fall back, no mystery/ownership wording, swap hook present
## in game.gd, empty/malformed flags are safe (existing saves).
## Run: godot --headless --path . --script res://tools/chorling_chapter_guide_smoke.gd
const Guide = preload("res://scripts/chorling_guide.gd")
const Data = preload("res://scripts/data.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CHORLING_GUIDE_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	# Existing-save safety: empty / missing / malformed chests.
	check(Guide.chapter_stage({}) == 1, "empty flags -> stage 1")
	check(Guide.chapter_stage({"chests": []}) == 1, "no beats -> stage 1")
	check(Guide.chapter_stage({"chests": "plains_bridge_held"}) == 1, "malformed chests -> stage 1, no crash")
	check(Guide.chapter_stage({"chests": [42, null, {}]}) == 1, "junk chest entries safe")
	# Stage derivation monotonic as beat keys accumulate in order.
	var flags := {"chests": []}
	var seen: Array[int] = []
	for stage in [1, 2, 3, 4, 5]:
		flags.chests.append(Guide.STAGE_KEYS[stage][0])
		seen.append(Guide.chapter_stage(flags))
	check(seen == [1, 2, 3, 4, 5], "stage monotonic with beat keys: %s" % str(seen))
	# Later key alone outranks; earlier keys never pull it back.
	check(Guide.chapter_stage({"chests": ["plains_bridge_held"]}) == 5, "bridge key -> stage 5")
	check(Guide.chapter_stage({"chests": ["plains_bridge_held", "pebble_found"]}) == 5, "stage never regresses")
	check(Guide.chapter_stage({"chests": ["willowmere_kettle_wait", "lebellia_hearing_spoke_many"]}) == 3, "hearing outranks willowmere")
	# Read-only: derivation writes nothing.
	var snapshot := JSON.stringify(flags)
	Guide.chapter_stage(flags)
	check(JSON.stringify(flags) == snapshot, "chapter_stage read-only")
	# Every real beat key exists in the slice that writes it.
	var origins := {
		"pebble_found": "res://scripts/pebble_return.gd",
		"willowmere_kettle_wait": "res://scripts/lantern_frog_travellers.gd",
		"cloudgrove_stuck_skyway": "res://scripts/cloudgrove_skyway.gd",
		"lebellia_hearing_spoke_one": "res://scripts/lebellia_hearing.gd",
		"lebellia_northwatch_road_open": "res://scripts/lebellia_northwatch.gd",
		"lebellia_underroot_lift_descended": "res://scripts/lebellia_underroot_lift.gd",
		"underroot_lantern_vault_seen": "res://scripts/underroot_lantern_vault.gd",
		"plains_waystation_lantern_seen": "res://scripts/plains_waystation_lantern.gd",
		"plains_bridge_held": "res://scripts/plains_bridge_defence.gd",
	}
	for key in origins:
		check(FileAccess.get_file_as_string(origins[key]).contains('"%s"' % key),
			"beat key real in origin slice: " + key)
	# Coverage: all Chorling ids x stages 1-5, distinct per Chorling
	# and no line reused anywhere.
	var all_lines := {}
	for id in Data.CHORLINGS:
		var own := {}
		for stage in range(1, 6):
			var line: String = Guide.guide_line(id, stage)
			check(line.length() > 30, "%s stage %d line present" % [id, stage])
			check(not own.has(line), "%s stage %d distinct" % [id, stage])
			check(not all_lines.has(line), "%s stage %d globally unique" % [id, stage])
			own[line] = true
			all_lines[line] = true
	check(all_lines.size() == Data.CHORLINGS.size() * 5, "full id x stage coverage")
	# Fallback + clamping.
	check(Guide.guide_line("no_such_chorling", 3) == Guide.FALLBACK, "unknown id fallback")
	check(Guide.guide_line("", 1) == Guide.FALLBACK, "empty id fallback")
	check(Guide.guide_line("drizzlet", 0) == Guide.guide_line("drizzlet", 1), "stage clamps low")
	check(Guide.guide_line("drizzlet", 99) == Guide.guide_line("drizzlet", 5), "stage clamps high")
	# Heard hints per stage, distinct.
	var hints := {}
	for stage in range(1, 6):
		var hint: String = Guide.heard_hint(stage)
		check(hint.length() > 20 and not hints.has(hint), "heard_hint stage %d" % stage)
		hints[hint] = true
	# No mystery answers, no ownership/caging language anywhere.
	var banned := ["maker", "crack", "listener", "xii", "wall builder",
		"energy source", "origin", "cage", "caged", "owned", "owner",
		"pet ", "master", "belongs", "your chorling", "villain"]
	var corpus: String = Guide.FALLBACK
	for line in all_lines:
		corpus += " " + line
	for hint in hints:
		corpus += " " + hint
	corpus = corpus.to_lower()
	for word in banned:
		check(not corpus.contains(word), "no banned wording: " + word)
	# Swap hook present in game.gd, existing toast semantics kept.
	var game_src := FileAccess.get_file_as_string("res://scripts/game.gd")
	check(game_src.contains('preload("res://scripts/chorling_guide.gd")'), "game preloads guide")
	check(game_src.contains("ChorlingGuide.guide_line(id, ChorlingGuide.chapter_stage(flags))"), "swap hook calls guide")
	check(game_src.contains('"%s is following you"'), "existing toast kept")
	print("CHORLING_CHAPTER_GUIDE checks=%d failures=%d" % [checks, failures])
	quit(0 if failures == 0 else 1)
