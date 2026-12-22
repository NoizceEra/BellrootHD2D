extends SceneTree
## Wave 38 Slice A: ring eighteenth asks (20, second
## homeward round to a still-unvisited door; audited new
## against rounds 1-17, targets once, no two-cycles) +
## open-sky sixteenth asks (9, home-side ring next offset
## +1 plains/+3 windgrass, none repeats the giver's
## fifteenth door, targets once). Ring 340 -> 360,
## open-sky 135 -> 144, journal/chain 954 -> 983. State
## only in flags.chests string keys
## (ring_ask18_/ch5os_ask16_ etc): no save-format change,
## no mystery answered.
## Run: godot --headless --path . --script res://tools/wave38_ring18_opensky16_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const Ring = preload("res://scripts/ring_resident_depth.gd")
const OpenSky = preload("res://scripts/ch5_open_sky_neighbours.gd")
const Waymarks = preload("res://scripts/journal_waymarks.gd")
var checks := 0
var failures := 0

const RING_EIGHTEENTH := {
	"orrin_onward_mica_eighteenth": ["ring-orrin", "ring-mica", "orrin_onward_crabapple_seventeenth"],
	"rill_onward_clover_eighteenth": ["ring-rill", "ring-clover", "rill_onward_lark_seventeenth"],
	"barley_onward_copper_eighteenth": ["ring-barley", "ring-copper", "barley_onward_pearl_seventeenth"],
	"slate_onward_fable_eighteenth": ["ring-slate", "ring-fable", "slate_onward_honey_seventeenth"],
	"clover_onward_slate_eighteenth": ["ring-clover", "ring-slate", "clover_onward_mica_seventeenth"],
	"copper_onward_spindle_eighteenth": ["ring-copper", "ring-spindle", "copper_onward_sorrel_seventeenth"],
	"fable_onward_pollen_eighteenth": ["ring-fable", "ring-pollen", "fable_onward_juniper_seventeenth"],
	"ash_onward_lark_eighteenth": ["ring-ash", "ring-lark", "ash_onward_inkwell_seventeenth"],
	"spindle_onward_rill_eighteenth": ["ring-spindle", "ring-rill", "spindle_onward_tansy_seventeenth"],
	"crabapple_onward_honey_eighteenth": ["ring-crabapple", "ring-honey", "crabapple_onward_bobbin_seventeenth"],
	"lark_onward_orrin_eighteenth": ["ring-lark", "ring-orrin", "lark_onward_pollen_seventeenth"],
	"pearl_onward_sorrel_eighteenth": ["ring-pearl", "ring-sorrel", "pearl_onward_orrin_seventeenth"],
	"honey_onward_barley_eighteenth": ["ring-honey", "ring-barley", "honey_onward_rill_seventeenth"],
	"mica_onward_inkwell_eighteenth": ["ring-mica", "ring-inkwell", "mica_onward_barley_seventeenth"],
	"sorrel_onward_tansy_eighteenth": ["ring-sorrel", "ring-tansy", "sorrel_onward_slate_seventeenth"],
	"juniper_onward_bobbin_eighteenth": ["ring-juniper", "ring-bobbin", "juniper_onward_clover_seventeenth"],
	"inkwell_onward_juniper_eighteenth": ["ring-inkwell", "ring-juniper", "inkwell_onward_copper_seventeenth"],
	"tansy_onward_ash_eighteenth": ["ring-tansy", "ring-ash", "tansy_onward_fable_seventeenth"],
	"bobbin_onward_pearl_eighteenth": ["ring-bobbin", "ring-pearl", "bobbin_onward_ash_seventeenth"],
	"pollen_onward_crabapple_eighteenth": ["ring-pollen", "ring-crabapple", "pollen_onward_spindle_seventeenth"],
}
const OPEN_SKY_SIXTEENTH := {
	"poppy_supper_for_lookout_sixteenth": ["plains-poppy", "plains-hollis", "poppy_supper_for_bridgehead_fifteenth"],
	"hollis_weather_for_milestone_sixteenth": ["plains-hollis", "plains-marlowe", "hollis_weather_for_camp_fifteenth"],
	"marlowe_kind_miles_for_bridgehead_sixteenth": ["plains-marlowe", "plains-willa", "marlowe_kind_miles_for_lookout_fifteenth"],
	"willa_standard_for_camp_sixteenth": ["plains-willa", "plains-poppy", "willa_standard_for_milestone_fifteenth"],
	"otto_strap_for_kettle_sixteenth": ["windgrass-otto", "windgrass-mabel", "otto_strap_for_note_board_fifteenth"],
	"nessa_line_for_streamers_sixteenth": ["windgrass-nessa", "windgrass-sorrel", "nessa_line_for_kettle_fifteenth"],
	"ivo_note_for_courier_station_sixteenth": ["windgrass-ivo", "windgrass-otto", "ivo_note_for_streamers_fifteenth"],
	"mabel_tea_for_signal_tower_sixteenth": ["windgrass-mabel", "windgrass-nessa", "mabel_tea_for_courier_station_fifteenth"],
	"sorrel_ribbon_for_note_board_sixteenth": ["windgrass-sorrel", "windgrass-ivo", "sorrel_ribbon_for_signal_tower_fifteenth"],
}

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("WAVE38_FAIL " + label)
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
	# --- Ring eighteenth structural ---
	check(Ring.EIGHTEENTH_QUESTS.size() == 20, "20 eighteenth errands")
	var rounds := [Ring.QUESTS, Ring.SECOND_QUESTS, Ring.THIRD_QUESTS,
		Ring.FOURTH_QUESTS, Ring.FIFTH_QUESTS, Ring.SIXTH_QUESTS,
		Ring.SEVENTH_QUESTS, Ring.EIGHTH_QUESTS, Ring.NINTH_QUESTS,
		Ring.TENTH_QUESTS, Ring.ELEVENTH_QUESTS, Ring.TWELFTH_QUESTS,
		Ring.THIRTEENTH_QUESTS, Ring.FOURTEENTH_QUESTS,
		Ring.FIFTEENTH_QUESTS, Ring.SIXTEENTH_QUESTS,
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
	for quest_id in RING_EIGHTEENTH:
		var expect: Array = RING_EIGHTEENTH[quest_id]
		check(Ring.EIGHTEENTH_QUESTS.has(quest_id), "eighteenth exists: " + quest_id)
		if not Ring.EIGHTEENTH_QUESTS.has(quest_id):
			continue
		var q: Dictionary = Ring.EIGHTEENTH_QUESTS[quest_id]
		check(q.giver == expect[0] and q.target == expect[1],
			"eighteenth giver/target: " + quest_id)
		check(str(q.get("after", "")) == expect[2],
			"eighteenth prerequisite is giver's seventeenth: " + quest_id)
		check(not givers.has(q.giver), "one eighteenth per giver: " + str(q.giver))
		givers[q.giver] = quest_id
		check(not targets.has(q.target), "eighteenth target once: " + str(q.target))
		targets[q.target] = quest_id
		check(pairings[str(q.giver) + "->" + str(q.target)] == 1,
			"eighteenth pairing new for giver: " + quest_id)
		check(q.giver != q.target, "eighteenth giver != target: " + quest_id)
		check(Items.ITEMS.has(q.material) and int(q.count) > 0
			and int(q.coins) > 0, "eighteenth reward valid: " + quest_id)
		dialogue_checks(q, "ring eighteenth", quest_id)
	check(givers.size() == 20 and targets.size() == 20,
		"eighteenth: every resident gives and receives once")
	for quest_id in RING_EIGHTEENTH:
		var q: Dictionary = Ring.EIGHTEENTH_QUESTS[quest_id]
		var reverse_id: String = givers.get(str(q.target), "")
		check(reverse_id != ""
			and str(Ring.EIGHTEENTH_QUESTS[reverse_id].target) != str(q.giver),
			"eighteenth no two-cycle: " + quest_id)

	# --- Ring eighteenth playthrough (pre-eighteenth save shape) ---
	var flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var flag_keys: Array = flags.keys()
	for source in Ring.VOICE_BY_SOURCE:
		flags.testimonies.append(Ring.voice_for(source))
	for quest_id in RING_EIGHTEENTH:
		check(Ring.eighteenth_state(flags, quest_id) == "locked",
			"eighteenth chain-locked before seventeenth done: " + quest_id)
		var giver: String = RING_EIGHTEENTH[quest_id][0]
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
		flags.chests.append(Ring.fifteenth_done_key(Ring.fifteenth_quest_of_giver(giver)))
		flags.chests.append(Ring.sixteenth_done_key(Ring.sixteenth_quest_of_giver(giver)))
		flags.chests.append(Ring.seventeenth_done_key(Ring.seventeenth_quest_of_giver(giver)))
	for quest_id in RING_EIGHTEENTH:
		var quest: Dictionary = Ring.EIGHTEENTH_QUESTS[quest_id]
		var giver_source := ring_source_of(str(quest.giver))
		var target_source := ring_source_of(str(quest.target))
		check(Ring.eighteenth_state(flags, quest_id) == "offer",
			"eighteenth offer once seventeenth complete: " + quest_id)
		var accept: Dictionary = Ring.converse(flags, giver_source)
		check(accept.changed and str(accept.line).contains(str(quest.name)),
			"eighteenth accept names errand: " + quest_id)
		check(Ring.eighteenth_state(flags, quest_id) == "seeking",
			"eighteenth seeking: " + quest_id)
		var remind: Dictionary = Ring.converse(flags, giver_source)
		check(not remind.changed
			and str(remind.line).contains(str(quest.remind)),
			"eighteenth remind without state change: " + quest_id)
		var met: Dictionary = Ring.converse(flags, target_source)
		check(met.changed and str(met.line).contains(str(quest.target_line)),
			"eighteenth target reply: " + quest_id)
		check(Ring.eighteenth_state(flags, quest_id) == "ready",
			"eighteenth ready: " + quest_id)
		var snapshot: Dictionary = flags.duplicate(true)
		var coins_before: int = flags.coins
		var done: Dictionary = Ring.converse(flags, giver_source)
		check(done.changed
			and Ring.eighteenth_state(flags, quest_id) == "complete",
			"eighteenth complete on return: " + quest_id)
		check(flags.coins == coins_before + int(quest.coins),
			"eighteenth coins once: " + quest_id)
		check(Ring.eighteenth_state(snapshot, quest_id) == "ready"
			and int(snapshot.coins) == coins_before,
			"eighteenth rollback snapshot unrewarded: " + quest_id)
		Ring.converse(snapshot, giver_source)
		check(int(snapshot.coins) == coins_before + int(quest.coins),
			"eighteenth rollback replay grants once: " + quest_id)
	check(flags.keys() == flag_keys, "ring eighteenth: no new save fields")
	for key in flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ring_"),
			"ring eighteenth chests-only state: " + str(key))

	# --- Open-sky sixteenth structural ---
	check(OpenSky.SIXTEENTH_QUESTS.size() == 9, "9 open-sky sixteenth asks")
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
	for quest_id in OPEN_SKY_SIXTEENTH:
		var expect: Array = OPEN_SKY_SIXTEENTH[quest_id]
		var quest: Dictionary = OpenSky.SIXTEENTH_QUESTS.get(quest_id, {})
		check(not quest.is_empty(), "open-sky sixteenth exists: " + quest_id)
		if quest.is_empty():
			continue
		check(quest.giver == expect[0] and quest.target == expect[1],
			"open-sky sixteenth giver/target: " + quest_id)
		check(str(quest.get("after", "")) == expect[2],
			"open-sky sixteenth chain prerequisite: " + quest_id)
		check(not os_targets.has(quest.target),
			"open-sky sixteenth target once: " + str(quest.target))
		os_targets[quest.target] = quest_id
		check(quest.giver != quest.target,
			"open-sky sixteenth giver != target: " + quest_id)
		check(os_pairings[str(quest.giver) + "->" + str(quest.target)]
				== (5 if str(quest.giver).begins_with("plains-") else 3),
			"open-sky sixteenth home-side revisit: " + quest_id)
		check(str(OpenSky.FIFTEENTH_QUESTS[expect[2]].target) != str(quest.target),
			"open-sky sixteenth not fourteenth door again: " + quest_id)
		check(os_source_of(str(quest.giver)) != ""
			and os_source_of(str(quest.target)) != "",
			"open-sky sixteenth giver/target are residents: " + quest_id)
		check(Items.ITEMS.has(quest.material) and int(quest.count) > 0
			and int(quest.coins) > 0,
			"open-sky sixteenth reward valid: " + quest_id)
		dialogue_checks(quest, "open-sky sixteenth", quest_id)
	check(os_targets.size() == 9, "open-sky sixteenth covers every resident")

	# --- Open-sky sixteenth playthrough (pre-sixteenth shape) ---
	var os_flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var os_keys: Array = os_flags.keys()
	for source in OpenSky.VOICE_BY_SOURCE:
		os_flags.testimonies.append(OpenSky.voice_for(source))
	for quest_id in OPEN_SKY_SIXTEENTH:
		check(OpenSky.sixteenth_state(os_flags, quest_id) == "locked",
			"open-sky sixteenth chain-locked at start: " + quest_id)
		var giver: String = OPEN_SKY_SIXTEENTH[quest_id][0]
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
		os_flags.chests.append(OpenSky.thirteenth_done_key(
			OpenSky.thirteenth_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.fourteenth_done_key(
			OpenSky.fourteenth_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.fifteenth_done_key(
			OpenSky.fifteenth_quest_of_giver(giver)))
	for quest_id in OPEN_SKY_SIXTEENTH:
		var quest: Dictionary = OpenSky.SIXTEENTH_QUESTS[quest_id]
		var giver_source := os_source_of(str(quest.giver))
		var target_source := os_source_of(str(quest.target))
		check(OpenSky.sixteenth_state(os_flags, quest_id) == "offer",
			"open-sky sixteenth offer: " + quest_id)
		var accept: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(accept.changed and str(accept.line).contains(str(quest.name)),
			"open-sky sixteenth accept names errand: " + quest_id)
		check(OpenSky.sixteenth_state(os_flags, quest_id) == "seeking",
			"open-sky sixteenth seeking: " + quest_id)
		var remind: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(not remind.changed and str(remind.line).contains(str(quest.remind)),
			"open-sky sixteenth remind: " + quest_id)
		var met: Dictionary = OpenSky.converse(os_flags, target_source)
		check(met.changed and str(met.line).contains(str(quest.target_line)),
			"open-sky sixteenth target reply: " + quest_id)
		check(OpenSky.sixteenth_state(os_flags, quest_id) == "ready",
			"open-sky sixteenth ready: " + quest_id)
		var coins_before: int = os_flags.coins
		var done: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(done.changed
			and OpenSky.sixteenth_state(os_flags, quest_id) == "complete",
			"open-sky sixteenth complete on return: " + quest_id)
		check(os_flags.coins == coins_before + int(quest.coins),
			"open-sky sixteenth coins once: " + quest_id)
		# No extra talk here: it could meet a seeking sixteenth
		# aimed at this giver and shadow the next accept.
		check(OpenSky.sixteenth_state(os_flags, quest_id) == "complete"
			and os_flags.coins == coins_before + int(quest.coins),
			"open-sky sixteenth exactly-once: " + quest_id)
	check(os_flags.keys() == os_keys, "open-sky sixteenth: no new save fields")
	for key in os_flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ch5os_"),
			"open-sky sixteenth chests-only state: " + str(key))

	var totals: Dictionary = Waymarks.summary({})
	check(totals.total == 1381,
		"journal total 1381 (1363 -> 1381), got %d" % totals.total)
	var ring_rows := 0
	var os_rows := 0
	for row in Waymarks.entries({}):
		if row.family == "ring":
			ring_rows += 1
		if row.family == "open_sky":
			os_rows += 1
	check(ring_rows == 380, "journal ring rows 380, got %d" % ring_rows)
	check(os_rows == 396, "journal open-sky rows 396, got %d" % os_rows)

	check(Ring.eighteenth_state({}, "no_such_quest") == "",
		"ring eighteenth unknown quest empty")
	check(OpenSky.sixteenth_state({}, "no_such_quest") == "",
		"open-sky sixteenth unknown quest empty")
	check(not Ring.converse({}, "crown_north:0").changed,
		"ring eighteenth malformed no-op")
	check(not OpenSky.converse({}, "camp_cook").changed,
		"open-sky sixteenth malformed no-op")
	print("wave38_ring18_opensky16_asks_smoke: %d checks, %d failures"
		% [checks, failures])
	quit(1 if failures > 0 else 0)
