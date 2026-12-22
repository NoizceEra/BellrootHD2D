extends SceneTree
## Wave 35 Slice A: ring fifteenth asks (20, five pockets
## onward in the same circuit -- halfway round, the one shift
## no earlier round used -- audited new against rounds 1-14,
## targets once, ten mutual halfway pairs) + open-sky
## thirteenth asks (9, home-side ring next offset, none
## repeats the giver's twelfth door, targets once). Ring
## 280 -> 300, open-sky 108 -> 117, journal/chain 867 -> 896.
## State only in flags.chests string keys
## (ring_ask15_/ch5os_ask13_ etc): no save-format change, no
## mystery answered.
## Run: godot --headless --path . --script res://tools/wave35_ring15_opensky13_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const Ring = preload("res://scripts/ring_resident_depth.gd")
const OpenSky = preload("res://scripts/ch5_open_sky_neighbours.gd")
const Waymarks = preload("res://scripts/journal_waymarks.gd")
var checks := 0
var failures := 0

const RING_FIFTEENTH := {
	"orrin_onward_copper_fifteenth": ["ring-orrin", "ring-copper", "orrin_onward_bobbin_fourteenth"],
	"rill_onward_fable_fifteenth": ["ring-rill", "ring-fable", "rill_onward_pollen_fourteenth"],
	"barley_onward_ash_fifteenth": ["ring-barley", "ring-ash", "barley_onward_lark_fourteenth"],
	"slate_onward_spindle_fifteenth": ["ring-slate", "ring-spindle", "slate_onward_pearl_fourteenth"],
	"clover_onward_crabapple_fifteenth": ["ring-clover", "ring-crabapple", "clover_onward_honey_fourteenth"],
	"copper_onward_orrin_fifteenth": ["ring-copper", "ring-orrin", "copper_onward_mica_fourteenth"],
	"fable_onward_rill_fifteenth": ["ring-fable", "ring-rill", "fable_onward_sorrel_fourteenth"],
	"ash_onward_barley_fifteenth": ["ring-ash", "ring-barley", "ash_onward_juniper_fourteenth"],
	"spindle_onward_slate_fifteenth": ["ring-spindle", "ring-slate", "spindle_onward_inkwell_fourteenth"],
	"crabapple_onward_clover_fifteenth": ["ring-crabapple", "ring-clover", "crabapple_onward_tansy_fourteenth"],
	"lark_onward_juniper_fifteenth": ["ring-lark", "ring-juniper", "lark_onward_spindle_fourteenth"],
	"pearl_onward_inkwell_fifteenth": ["ring-pearl", "ring-inkwell", "pearl_onward_crabapple_fourteenth"],
	"honey_onward_tansy_fifteenth": ["ring-honey", "ring-tansy", "honey_onward_orrin_fourteenth"],
	"mica_onward_bobbin_fifteenth": ["ring-mica", "ring-bobbin", "mica_onward_rill_fourteenth"],
	"sorrel_onward_pollen_fifteenth": ["ring-sorrel", "ring-pollen", "sorrel_onward_barley_fourteenth"],
	"juniper_onward_lark_fifteenth": ["ring-juniper", "ring-lark", "juniper_onward_slate_fourteenth"],
	"inkwell_onward_pearl_fifteenth": ["ring-inkwell", "ring-pearl", "inkwell_onward_clover_fourteenth"],
	"tansy_onward_honey_fifteenth": ["ring-tansy", "ring-honey", "tansy_onward_copper_fourteenth"],
	"bobbin_onward_mica_fifteenth": ["ring-bobbin", "ring-mica", "bobbin_onward_fable_fourteenth"],
	"pollen_onward_sorrel_fifteenth": ["ring-pollen", "ring-sorrel", "pollen_onward_ash_fourteenth"],
}
const OPEN_SKY_THIRTEENTH := {
	"poppy_supper_for_lookout_thirteenth": ["plains-poppy", "plains-hollis", "poppy_supper_for_bridgehead_twelfth"],
	"hollis_weather_for_milestone_thirteenth": ["plains-hollis", "plains-marlowe", "hollis_weather_for_camp_twelfth"],
	"marlowe_kind_miles_for_bridgehead_thirteenth": ["plains-marlowe", "plains-willa", "marlowe_kind_miles_for_lookout_twelfth"],
	"willa_standard_for_camp_thirteenth": ["plains-willa", "plains-poppy", "willa_standard_for_milestone_twelfth"],
	"otto_strap_for_streamers_thirteenth": ["windgrass-otto", "windgrass-sorrel", "otto_strap_for_kettle"],
	"nessa_line_for_courier_station_thirteenth": ["windgrass-nessa", "windgrass-otto", "nessa_line_for_streamers"],
	"ivo_note_for_signal_tower_thirteenth": ["windgrass-ivo", "windgrass-nessa", "ivo_note_for_courier_station"],
	"mabel_tea_for_note_board_thirteenth": ["windgrass-mabel", "windgrass-ivo", "mabel_tea_for_signal_tower"],
	"sorrel_ribbon_for_kettle_thirteenth": ["windgrass-sorrel", "windgrass-mabel", "sorrel_ribbon_for_note_board_twelfth"],
}

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("WAVE35_FAIL " + label)
		print("FAIL ", label)

func ring_source_of(voice_id: String) -> String:
	for source in Ring.VOICE_BY_SOURCE:
		if Ring.VOICE_BY_SOURCE[source] == voice_id:
			return source
	return ""

func os_source_of(voice_id: String) -> String:
	for source in OpenSky.VOICE_BY_SOURCE:
		if OpenSky.VOICE_BY_SOURCE[source] == voice_id:
			return source
	return ""

func dialogue_checks(quest: Dictionary, label: String, at: String) -> void:
	for field in ["ask", "remind", "target_line", "done"]:
		var line := str(quest[field])
		check(line.length() >= 60,
			"%s dialogue substantive (%s): %s" % [label, field, at])
		for word in ["Listener", "XII", "Bell maker", "crack",
				"wall builder", "energy source", "Chorling origin",
				"caged", "owned", "captured"]:
			check(not line.contains(word),
				"%s guardrail (%s/%s): %s" % [label, word, field, at])
	var tail := str(quest.done).to_lower()
	check(tail.contains("light") or tail.contains("lantern")
		or tail.contains("lamp") or tail.contains("warm"),
		label + " ends on a light: " + at)

func _init() -> void:
	# --- Ring fifteenth structural ---
	check(Ring.FIFTEENTH_QUESTS.size() == 20, "20 fifteenth errands")
	var rounds := [Ring.QUESTS, Ring.SECOND_QUESTS, Ring.THIRD_QUESTS,
		Ring.FOURTH_QUESTS, Ring.FIFTH_QUESTS, Ring.SIXTH_QUESTS,
		Ring.SEVENTH_QUESTS, Ring.EIGHTH_QUESTS, Ring.NINTH_QUESTS,
		Ring.TENTH_QUESTS, Ring.ELEVENTH_QUESTS, Ring.TWELFTH_QUESTS,
		Ring.THIRTEENTH_QUESTS, Ring.FOURTEENTH_QUESTS,
		Ring.FIFTEENTH_QUESTS,
		Ring.SIXTEENTH_QUESTS,
		Ring.SEVENTEENTH_QUESTS,
		Ring.EIGHTEENTH_QUESTS,
		Ring.NINETEENTH_QUESTS]
	var total := 0
	var pairings := {}
	for round_quests in rounds:
		total += round_quests.size()
		for quest_id in round_quests:
			var q: Dictionary = round_quests[quest_id]
			var pairing := str(q.giver) + "->" + str(q.target)
			pairings[pairing] = int(pairings.get(pairing, 0)) + 1
	check(total == 380, "380 ring errands (360 -> 380), got %d" % total)
	check(pairings.size() == 380, "380 unique ring pairings")
	var givers := {}
	var targets := {}
	for quest_id in RING_FIFTEENTH:
		var expect: Array = RING_FIFTEENTH[quest_id]
		check(Ring.FIFTEENTH_QUESTS.has(quest_id), "fifteenth exists: " + quest_id)
		if not Ring.FIFTEENTH_QUESTS.has(quest_id):
			continue
		var q: Dictionary = Ring.FIFTEENTH_QUESTS[quest_id]
		check(q.giver == expect[0] and q.target == expect[1],
			"fifteenth giver/target: " + quest_id)
		check(str(q.get("after", "")) == expect[2],
			"fifteenth prerequisite is giver's fourteenth: " + quest_id)
		check(not givers.has(q.giver), "one fifteenth per giver: " + str(q.giver))
		givers[q.giver] = quest_id
		check(not targets.has(q.target), "fifteenth target once: " + str(q.target))
		targets[q.target] = quest_id
		check(pairings[str(q.giver) + "->" + str(q.target)] == 1,
			"fifteenth pairing new for giver: " + quest_id)
		check(q.giver != q.target, "fifteenth giver != target: " + quest_id)
		check(Items.ITEMS.has(q.material) and int(q.count) > 0
			and int(q.coins) > 0, "fifteenth reward valid: " + quest_id)
		dialogue_checks(q, "ring fifteenth", quest_id)
	check(givers.size() == 20 and targets.size() == 20,
		"fifteenth: every resident gives and receives once")
	for quest_id in RING_FIFTEENTH:
		var q: Dictionary = Ring.FIFTEENTH_QUESTS[quest_id]
		var reverse_id: String = givers.get(str(q.target), "")
		check(reverse_id != ""
			and str(Ring.FIFTEENTH_QUESTS[reverse_id].target) == str(q.giver),
			"fifteenth mutual halfway pair: " + quest_id)
	# Five-pocket same-circuit shift: ten mutual halfway pairs.
	var paired := {}
	for start in givers:
		if paired.has(start):
			continue
		var mate: String = str(Ring.FIFTEENTH_QUESTS[givers[start]].target)
		check(str(Ring.FIFTEENTH_QUESTS[givers[mate]].target) == start,
			"fifteenth halfway pair closes at %s" % start)
		paired[start] = true
		paired[mate] = true
	check(paired.size() == 20, "fifteenth pairs cover all 20 residents")

	# --- Ring fifteenth playthrough (pre-fifteenth save shape) ---
	var flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var flag_keys: Array = flags.keys()
	for source in Ring.VOICE_BY_SOURCE:
		flags.testimonies.append(Ring.voice_for(source))
	for quest_id in RING_FIFTEENTH:
		check(Ring.fifteenth_state(flags, quest_id) == "locked",
			"fifteenth chain-locked before fourteenth done: " + quest_id)
		var giver: String = RING_FIFTEENTH[quest_id][0]
		flags.chests.append(Ring.done_key(Ring.quest_of_giver(flags, giver)))
		flags.chests.append(Ring.second_done_key(Ring.second_quest_of_giver(giver)))
		flags.chests.append(Ring.third_done_key(Ring.third_quest_of_giver(giver)))
		flags.chests.append(Ring.fourth_done_key(Ring.fourth_quest_of_giver(giver)))
		flags.chests.append(Ring.fifth_done_key(Ring.fifth_quest_of_giver(giver)))
		flags.chests.append(Ring.sixth_done_key(Ring.sixth_quest_of_giver(giver)))
		flags.chests.append(Ring.seventh_done_key(Ring.seventh_quest_of_giver(giver)))
		flags.chests.append(Ring.eighth_done_key(Ring.eighth_quest_of_giver(giver)))
		flags.chests.append(Ring.ninth_done_key(Ring.ninth_quest_of_giver(giver)))
		flags.chests.append(Ring.tenth_done_key(Ring.tenth_quest_of_giver(giver)))
		flags.chests.append(Ring.eleventh_done_key(Ring.eleventh_quest_of_giver(giver)))
		flags.chests.append(Ring.twelfth_done_key(Ring.twelfth_quest_of_giver(giver)))
		flags.chests.append(Ring.thirteenth_done_key(Ring.thirteenth_quest_of_giver(giver)))
		flags.chests.append(Ring.fourteenth_done_key(Ring.fourteenth_quest_of_giver(giver)))
	for quest_id in RING_FIFTEENTH:
		var quest: Dictionary = Ring.FIFTEENTH_QUESTS[quest_id]
		var giver_source := ring_source_of(str(quest.giver))
		var target_source := ring_source_of(str(quest.target))
		check(Ring.fifteenth_state(flags, quest_id) == "offer",
			"fifteenth offer once fourteenth complete: " + quest_id)
		var accept: Dictionary = Ring.converse(flags, giver_source)
		check(accept.changed and str(accept.line).contains(str(quest.name)),
			"fifteenth accept names errand: " + quest_id)
		check(Ring.fifteenth_state(flags, quest_id) == "seeking",
			"fifteenth seeking: " + quest_id)
		var remind: Dictionary = Ring.converse(flags, giver_source)
		check(not remind.changed
			and str(remind.line).contains(str(quest.remind)),
			"fifteenth remind without state change: " + quest_id)
		var met: Dictionary = Ring.converse(flags, target_source)
		check(met.changed and str(met.line).contains(str(quest.target_line)),
			"fifteenth target reply: " + quest_id)
		check(Ring.fifteenth_state(flags, quest_id) == "ready",
			"fifteenth ready: " + quest_id)
		var snapshot: Dictionary = flags.duplicate(true)
		var coins_before: int = flags.coins
		var done: Dictionary = Ring.converse(flags, giver_source)
		check(done.changed
			and Ring.fifteenth_state(flags, quest_id) == "complete",
			"fifteenth complete on return: " + quest_id)
		check(flags.coins == coins_before + int(quest.coins),
			"fifteenth coins once: " + quest_id)
		check(Ring.fifteenth_state(snapshot, quest_id) == "ready"
			and int(snapshot.coins) == coins_before,
			"fifteenth rollback snapshot unrewarded: " + quest_id)
		Ring.converse(snapshot, giver_source)
		check(int(snapshot.coins) == coins_before + int(quest.coins),
			"fifteenth rollback replay grants once: " + quest_id)
	check(flags.keys() == flag_keys, "ring fifteenth: no new save fields")
	for key in flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ring_"),
			"ring fifteenth chests-only state: " + str(key))

	# --- Open-sky thirteenth structural ---
	check(OpenSky.THIRTEENTH_QUESTS.size() == 9, "9 open-sky thirteenth asks")
	check(OpenSky.QUESTS.size() + OpenSky.SECOND_QUESTS.size()
		+ OpenSky.THIRD_QUESTS.size() + OpenSky.FOURTH_QUESTS.size()
		+ OpenSky.FIFTH_QUESTS.size() + OpenSky.SIXTH_QUESTS.size()
		+ OpenSky.SEVENTH_QUESTS.size() + OpenSky.EIGHTH_QUESTS.size()
		+ OpenSky.NINTH_QUESTS.size() + OpenSky.TENTH_QUESTS.size()
		+ OpenSky.ELEVENTH_QUESTS.size()
		+ OpenSky.TWELFTH_QUESTS.size()
		+ OpenSky.THIRTEENTH_QUESTS.size()
		+ OpenSky.FOURTEENTH_QUESTS.size()
		+ OpenSky.FIFTEENTH_QUESTS.size()
		+ OpenSky.SIXTEENTH_QUESTS.size()
		+ OpenSky.SEVENTEENTH_QUESTS.size()
		+ OpenSky.EIGHTEENTH_QUESTS.size()
		+ OpenSky.NINETEENTH_QUESTS.size()
		+ OpenSky.TWENTIETH_QUESTS.size()
		+ OpenSky.TWENTY_FIRST_QUESTS.size()
		+ OpenSky.TWENTY_SECOND_QUESTS.size()
		+ OpenSky.TWENTY_THIRD_QUESTS.size()
		+ OpenSky.TWENTY_FOURTH_QUESTS.size() + OpenSky.TWENTY_FIFTH_QUESTS.size() + OpenSky.TWENTY_SIXTH_QUESTS.size() == 234,
		"234 open-sky errands (225 -> 234)")
	var os_rounds := [OpenSky.QUESTS, OpenSky.SECOND_QUESTS,
		OpenSky.THIRD_QUESTS, OpenSky.FOURTH_QUESTS, OpenSky.FIFTH_QUESTS,
		OpenSky.SIXTH_QUESTS, OpenSky.SEVENTH_QUESTS, OpenSky.EIGHTH_QUESTS,
		OpenSky.NINTH_QUESTS, OpenSky.TENTH_QUESTS, OpenSky.ELEVENTH_QUESTS,
		OpenSky.TWELFTH_QUESTS, OpenSky.THIRTEENTH_QUESTS,
		OpenSky.FOURTEENTH_QUESTS,
		OpenSky.FIFTEENTH_QUESTS,
		OpenSky.SIXTEENTH_QUESTS,
		OpenSky.SEVENTEENTH_QUESTS,
		OpenSky.EIGHTEENTH_QUESTS,
		OpenSky.NINETEENTH_QUESTS]
	var os_pairings := {}
	for round_quests in os_rounds:
		for quest_id in round_quests:
			var q: Dictionary = round_quests[quest_id]
			var pairing := str(q.giver) + "->" + str(q.target)
			os_pairings[pairing] = int(os_pairings.get(pairing, 0)) + 1
	var os_targets := {}
	for quest_id in OPEN_SKY_THIRTEENTH:
		var expect: Array = OPEN_SKY_THIRTEENTH[quest_id]
		var quest: Dictionary = OpenSky.THIRTEENTH_QUESTS.get(quest_id, {})
		check(not quest.is_empty(), "open-sky thirteenth exists: " + quest_id)
		if quest.is_empty():
			continue
		check(quest.giver == expect[0] and quest.target == expect[1],
			"open-sky thirteenth giver/target: " + quest_id)
		check(str(quest.get("after", "")) == expect[2],
			"open-sky thirteenth chain prerequisite: " + quest_id)
		check(not os_targets.has(quest.target),
			"open-sky thirteenth target once: " + str(quest.target))
		os_targets[quest.target] = quest_id
		check(quest.giver != quest.target,
			"open-sky thirteenth giver != target: " + quest_id)
		# Windgrass count is 3 since wave 39: the seventeenth
		# round revisits the thirteenth windgrass doors.
		# Plains count is 5 since wave 41: the nineteenth
		# round revisits the thirteenth plains doors.
		check(os_pairings[str(quest.giver) + "->" + str(quest.target)]
			== (5 if str(quest.giver).begins_with("plains-") else 3),
			"open-sky thirteenth repeat visit: " + quest_id)
		check(str(OpenSky.TWELFTH_QUESTS[expect[2]].target) != str(quest.target),
			"open-sky thirteenth not twelfth door again: " + quest_id)
		check(os_source_of(str(quest.giver)) != ""
			and os_source_of(str(quest.target)) != "",
			"open-sky thirteenth giver/target are residents: " + quest_id)
		check(Items.ITEMS.has(quest.material) and int(quest.count) > 0
			and int(quest.coins) > 0,
			"open-sky thirteenth reward valid: " + quest_id)
		dialogue_checks(quest, "open-sky thirteenth", quest_id)
	check(os_targets.size() == 9, "open-sky thirteenth covers every resident")

	# --- Open-sky thirteenth playthrough (pre-thirteenth shape) ---
	var os_flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var os_keys: Array = os_flags.keys()
	for source in OpenSky.VOICE_BY_SOURCE:
		os_flags.testimonies.append(OpenSky.voice_for(source))
	for quest_id in OPEN_SKY_THIRTEENTH:
		check(OpenSky.thirteenth_state(os_flags, quest_id) == "locked",
			"open-sky thirteenth chain-locked at start: " + quest_id)
		var giver: String = OPEN_SKY_THIRTEENTH[quest_id][0]
		os_flags.chests.append(OpenSky.done_key(OpenSky.quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.second_done_key(
			OpenSky.second_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.third_done_key(
			OpenSky.third_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.fourth_done_key(
			OpenSky.fourth_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.fifth_done_key(
			OpenSky.fifth_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.sixth_done_key(
			OpenSky.sixth_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.seventh_done_key(
			OpenSky.seventh_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.eighth_done_key(
			OpenSky.eighth_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.ninth_done_key(
			OpenSky.ninth_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.tenth_done_key(
			OpenSky.tenth_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.eleventh_done_key(
			OpenSky.eleventh_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.twelfth_done_key(
			OpenSky.twelfth_quest_of_giver(giver)))
	for quest_id in OPEN_SKY_THIRTEENTH:
		var quest: Dictionary = OpenSky.THIRTEENTH_QUESTS[quest_id]
		var giver_source := os_source_of(str(quest.giver))
		var target_source := os_source_of(str(quest.target))
		check(OpenSky.thirteenth_state(os_flags, quest_id) == "offer",
			"open-sky thirteenth offer: " + quest_id)
		var accept: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(accept.changed and str(accept.line).contains(str(quest.name)),
			"open-sky thirteenth accept names errand: " + quest_id)
		check(OpenSky.thirteenth_state(os_flags, quest_id) == "seeking",
			"open-sky thirteenth seeking: " + quest_id)
		var remind: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(not remind.changed and str(remind.line).contains(str(quest.remind)),
			"open-sky thirteenth remind: " + quest_id)
		var met: Dictionary = OpenSky.converse(os_flags, target_source)
		check(met.changed and str(met.line).contains(str(quest.target_line)),
			"open-sky thirteenth target reply: " + quest_id)
		check(OpenSky.thirteenth_state(os_flags, quest_id) == "ready",
			"open-sky thirteenth ready: " + quest_id)
		var coins_before: int = os_flags.coins
		var done: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(done.changed
			and OpenSky.thirteenth_state(os_flags, quest_id) == "complete",
			"open-sky thirteenth complete on return: " + quest_id)
		check(os_flags.coins == coins_before + int(quest.coins),
			"open-sky thirteenth coins once: " + quest_id)
		# No extra talk here: it would offer the fourteenth ask
		# and shadow the next giver's thirteenth accept (wave 36).
		check(OpenSky.thirteenth_state(os_flags, quest_id) == "complete"
			and os_flags.coins == coins_before + int(quest.coins),
			"open-sky thirteenth exactly-once: " + quest_id)
	check(os_flags.keys() == os_keys, "open-sky thirteenth: no new save fields")
	for key in os_flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ch5os_"),
			"open-sky thirteenth chests-only state: " + str(key))

	var totals: Dictionary = Waymarks.summary({})
	check(totals.total == 1525,
		"journal total 1525 (1516 -> 1525), got %d" % totals.total)
	var ring_rows := 0
	var os_rows := 0
	for row in Waymarks.entries({}):
		if row.family == "ring":
			ring_rows += 1
		if row.family == "open_sky":
			os_rows += 1
	check(ring_rows == 380, "journal ring rows 380, got %d" % ring_rows)
	check(os_rows == 495, "journal open-sky rows 495, got %d" % os_rows)

	check(Ring.fifteenth_state({}, "no_such_quest") == "",
		"ring fifteenth unknown quest empty")
	check(OpenSky.thirteenth_state({}, "no_such_quest") == "",
		"open-sky thirteenth unknown quest empty")
	check(not Ring.converse({}, "crown_north:0").changed,
		"ring fifteenth malformed no-op")
	check(not OpenSky.converse({}, "camp_cook").changed,
		"open-sky thirteenth malformed no-op")
	print("wave35_ring15_opensky13_asks_smoke: %d checks, %d failures"
		% [checks, failures])
	quit(1 if failures > 0 else 0)
