extends SceneTree
## Wave 37 Slice A: ring seventeenth asks (20, one pocket
## back around the ring -- the first homeward round after
## sixteen onward ones -- crossed between circuits except
## Orrin and Lark, whose crossed back-doors were spent in
## rounds five and six; audited new against rounds 1-16,
## targets once, no two-cycles) + open-sky fifteenth asks
## (9, home-side ring next offset +3 plains/+2 windgrass,
## none repeats the giver's fourteenth door, targets once).
## Ring 320 -> 340, open-sky 126 -> 135, journal/chain
## 925 -> 954. State only in flags.chests string keys
## (ring_ask17_/ch5os_ask15_ etc): no save-format change, no
## mystery answered.
## Run: godot --headless --path . --script res://tools/wave37_ring17_opensky15_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const Ring = preload("res://scripts/ring_resident_depth.gd")
const OpenSky = preload("res://scripts/ch5_open_sky_neighbours.gd")
const Waymarks = preload("res://scripts/journal_waymarks.gd")
var checks := 0
var failures := 0

const RING_SEVENTEENTH := {
	"orrin_onward_crabapple_seventeenth": ["ring-orrin", "ring-crabapple", "orrin_onward_juniper_sixteenth"],
	"rill_onward_lark_seventeenth": ["ring-rill", "ring-lark", "rill_onward_inkwell_sixteenth"],
	"barley_onward_pearl_seventeenth": ["ring-barley", "ring-pearl", "barley_onward_tansy_sixteenth"],
	"slate_onward_honey_seventeenth": ["ring-slate", "ring-honey", "slate_onward_bobbin_sixteenth"],
	"clover_onward_mica_seventeenth": ["ring-clover", "ring-mica", "clover_onward_pollen_sixteenth"],
	"copper_onward_sorrel_seventeenth": ["ring-copper", "ring-sorrel", "copper_onward_lark_sixteenth"],
	"fable_onward_juniper_seventeenth": ["ring-fable", "ring-juniper", "fable_onward_pearl_sixteenth"],
	"ash_onward_inkwell_seventeenth": ["ring-ash", "ring-inkwell", "ash_onward_honey_sixteenth"],
	"spindle_onward_tansy_seventeenth": ["ring-spindle", "ring-tansy", "spindle_onward_mica_sixteenth"],
	"crabapple_onward_bobbin_seventeenth": ["ring-crabapple", "ring-bobbin", "crabapple_onward_sorrel_sixteenth"],
	"lark_onward_pollen_seventeenth": ["ring-lark", "ring-pollen", "lark_onward_copper_sixteenth"],
	"pearl_onward_orrin_seventeenth": ["ring-pearl", "ring-orrin", "pearl_onward_fable_sixteenth"],
	"honey_onward_rill_seventeenth": ["ring-honey", "ring-rill", "honey_onward_ash_sixteenth"],
	"mica_onward_barley_seventeenth": ["ring-mica", "ring-barley", "mica_onward_spindle_sixteenth"],
	"sorrel_onward_slate_seventeenth": ["ring-sorrel", "ring-slate", "sorrel_onward_crabapple_sixteenth"],
	"juniper_onward_clover_seventeenth": ["ring-juniper", "ring-clover", "juniper_onward_orrin_sixteenth"],
	"inkwell_onward_copper_seventeenth": ["ring-inkwell", "ring-copper", "inkwell_onward_rill_sixteenth"],
	"tansy_onward_fable_seventeenth": ["ring-tansy", "ring-fable", "tansy_onward_barley_sixteenth"],
	"bobbin_onward_ash_seventeenth": ["ring-bobbin", "ring-ash", "bobbin_onward_slate_sixteenth"],
	"pollen_onward_spindle_seventeenth": ["ring-pollen", "ring-spindle", "pollen_onward_clover_sixteenth"],
}
const OPEN_SKY_FIFTEENTH := {
	"poppy_supper_for_bridgehead_fifteenth": ["plains-poppy", "plains-willa", "poppy_supper_for_milestone_fourteenth"],
	"hollis_weather_for_camp_fifteenth": ["plains-hollis", "plains-poppy", "hollis_weather_for_bridgehead_fourteenth"],
	"marlowe_kind_miles_for_lookout_fifteenth": ["plains-marlowe", "plains-hollis", "marlowe_kind_miles_for_camp_fourteenth"],
	"willa_standard_for_milestone_fifteenth": ["plains-willa", "plains-marlowe", "willa_standard_for_lookout_fourteenth"],
	"otto_strap_for_note_board_fifteenth": ["windgrass-otto", "windgrass-ivo", "otto_strap_for_signal_tower_fourteenth"],
	"nessa_line_for_kettle_fifteenth": ["windgrass-nessa", "windgrass-mabel", "nessa_line_for_note_board_fourteenth"],
	"ivo_note_for_streamers_fifteenth": ["windgrass-ivo", "windgrass-sorrel", "ivo_note_for_kettle_fourteenth"],
	"mabel_tea_for_courier_station_fifteenth": ["windgrass-mabel", "windgrass-otto", "mabel_tea_for_streamers_fourteenth"],
	"sorrel_ribbon_for_signal_tower_fifteenth": ["windgrass-sorrel", "windgrass-nessa", "sorrel_ribbon_for_courier_station_fourteenth"],
}

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("WAVE37_FAIL " + label)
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
	# --- Ring seventeenth structural ---
	check(Ring.SEVENTEENTH_QUESTS.size() == 20, "20 seventeenth errands")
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
	for quest_id in RING_SEVENTEENTH:
		var expect: Array = RING_SEVENTEENTH[quest_id]
		check(Ring.SEVENTEENTH_QUESTS.has(quest_id), "seventeenth exists: " + quest_id)
		if not Ring.SEVENTEENTH_QUESTS.has(quest_id):
			continue
		var q: Dictionary = Ring.SEVENTEENTH_QUESTS[quest_id]
		check(q.giver == expect[0] and q.target == expect[1],
			"seventeenth giver/target: " + quest_id)
		check(str(q.get("after", "")) == expect[2],
			"seventeenth prerequisite is giver's sixteenth: " + quest_id)
		check(not givers.has(q.giver), "one seventeenth per giver: " + str(q.giver))
		givers[q.giver] = quest_id
		check(not targets.has(q.target), "seventeenth target once: " + str(q.target))
		targets[q.target] = quest_id
		check(pairings[str(q.giver) + "->" + str(q.target)] == 1,
			"seventeenth pairing new for giver: " + quest_id)
		check(q.giver != q.target, "seventeenth giver != target: " + quest_id)
		check(Items.ITEMS.has(q.material) and int(q.count) > 0
			and int(q.coins) > 0, "seventeenth reward valid: " + quest_id)
		dialogue_checks(q, "ring seventeenth", quest_id)
	check(givers.size() == 20 and targets.size() == 20,
		"seventeenth: every resident gives and receives once")
	for quest_id in RING_SEVENTEENTH:
		var q: Dictionary = Ring.SEVENTEENTH_QUESTS[quest_id]
		var reverse_id: String = givers.get(str(q.target), "")
		check(reverse_id != ""
			and str(Ring.SEVENTEENTH_QUESTS[reverse_id].target) != str(q.giver),
			"seventeenth no two-cycle: " + quest_id)

	# --- Ring seventeenth playthrough (pre-seventeenth save shape) ---
	var flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var flag_keys: Array = flags.keys()
	for source in Ring.VOICE_BY_SOURCE:
		flags.testimonies.append(Ring.voice_for(source))
	for quest_id in RING_SEVENTEENTH:
		check(Ring.seventeenth_state(flags, quest_id) == "locked",
			"seventeenth chain-locked before sixteenth done: " + quest_id)
		var giver: String = RING_SEVENTEENTH[quest_id][0]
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
	for quest_id in RING_SEVENTEENTH:
		var quest: Dictionary = Ring.SEVENTEENTH_QUESTS[quest_id]
		var giver_source := ring_source_of(str(quest.giver))
		var target_source := ring_source_of(str(quest.target))
		check(Ring.seventeenth_state(flags, quest_id) == "offer",
			"seventeenth offer once sixteenth complete: " + quest_id)
		var accept: Dictionary = Ring.converse(flags, giver_source)
		check(accept.changed and str(accept.line).contains(str(quest.name)),
			"seventeenth accept names errand: " + quest_id)
		check(Ring.seventeenth_state(flags, quest_id) == "seeking",
			"seventeenth seeking: " + quest_id)
		var remind: Dictionary = Ring.converse(flags, giver_source)
		check(not remind.changed
			and str(remind.line).contains(str(quest.remind)),
			"seventeenth remind without state change: " + quest_id)
		var met: Dictionary = Ring.converse(flags, target_source)
		check(met.changed and str(met.line).contains(str(quest.target_line)),
			"seventeenth target reply: " + quest_id)
		check(Ring.seventeenth_state(flags, quest_id) == "ready",
			"seventeenth ready: " + quest_id)
		var snapshot: Dictionary = flags.duplicate(true)
		var coins_before: int = flags.coins
		var done: Dictionary = Ring.converse(flags, giver_source)
		check(done.changed
			and Ring.seventeenth_state(flags, quest_id) == "complete",
			"seventeenth complete on return: " + quest_id)
		check(flags.coins == coins_before + int(quest.coins),
			"seventeenth coins once: " + quest_id)
		check(Ring.seventeenth_state(snapshot, quest_id) == "ready"
			and int(snapshot.coins) == coins_before,
			"seventeenth rollback snapshot unrewarded: " + quest_id)
		Ring.converse(snapshot, giver_source)
		check(int(snapshot.coins) == coins_before + int(quest.coins),
			"seventeenth rollback replay grants once: " + quest_id)
	check(flags.keys() == flag_keys, "ring seventeenth: no new save fields")
	for key in flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ring_"),
			"ring seventeenth chests-only state: " + str(key))

	# --- Open-sky fifteenth structural ---
	check(OpenSky.FIFTEENTH_QUESTS.size() == 9, "9 open-sky fifteenth asks")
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
	for quest_id in OPEN_SKY_FIFTEENTH:
		var expect: Array = OPEN_SKY_FIFTEENTH[quest_id]
		var quest: Dictionary = OpenSky.FIFTEENTH_QUESTS.get(quest_id, {})
		check(not quest.is_empty(), "open-sky fifteenth exists: " + quest_id)
		if quest.is_empty():
			continue
		check(quest.giver == expect[0] and quest.target == expect[1],
			"open-sky fifteenth giver/target: " + quest_id)
		check(str(quest.get("after", "")) == expect[2],
			"open-sky fifteenth chain prerequisite: " + quest_id)
		check(not os_targets.has(quest.target),
			"open-sky fifteenth target once: " + str(quest.target))
		os_targets[quest.target] = quest_id
		check(quest.giver != quest.target,
			"open-sky fifteenth giver != target: " + quest_id)
		check(os_pairings[str(quest.giver) + "->" + str(quest.target)]
				== (5 if str(quest.giver).begins_with("plains-") else 4),
			"open-sky fifteenth home-side revisit: " + quest_id)
		check(str(OpenSky.FOURTEENTH_QUESTS[expect[2]].target) != str(quest.target),
			"open-sky fifteenth not fourteenth door again: " + quest_id)
		check(os_source_of(str(quest.giver)) != ""
			and os_source_of(str(quest.target)) != "",
			"open-sky fifteenth giver/target are residents: " + quest_id)
		check(Items.ITEMS.has(quest.material) and int(quest.count) > 0
			and int(quest.coins) > 0,
			"open-sky fifteenth reward valid: " + quest_id)
		dialogue_checks(quest, "open-sky fifteenth", quest_id)
	check(os_targets.size() == 9, "open-sky fifteenth covers every resident")

	# --- Open-sky fifteenth playthrough (pre-fifteenth shape) ---
	var os_flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var os_keys: Array = os_flags.keys()
	for source in OpenSky.VOICE_BY_SOURCE:
		os_flags.testimonies.append(OpenSky.voice_for(source))
	for quest_id in OPEN_SKY_FIFTEENTH:
		check(OpenSky.fifteenth_state(os_flags, quest_id) == "locked",
			"open-sky fifteenth chain-locked at start: " + quest_id)
		var giver: String = OPEN_SKY_FIFTEENTH[quest_id][0]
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
	for quest_id in OPEN_SKY_FIFTEENTH:
		var quest: Dictionary = OpenSky.FIFTEENTH_QUESTS[quest_id]
		var giver_source := os_source_of(str(quest.giver))
		var target_source := os_source_of(str(quest.target))
		check(OpenSky.fifteenth_state(os_flags, quest_id) == "offer",
			"open-sky fifteenth offer: " + quest_id)
		var accept: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(accept.changed and str(accept.line).contains(str(quest.name)),
			"open-sky fifteenth accept names errand: " + quest_id)
		check(OpenSky.fifteenth_state(os_flags, quest_id) == "seeking",
			"open-sky fifteenth seeking: " + quest_id)
		var remind: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(not remind.changed and str(remind.line).contains(str(quest.remind)),
			"open-sky fifteenth remind: " + quest_id)
		var met: Dictionary = OpenSky.converse(os_flags, target_source)
		check(met.changed and str(met.line).contains(str(quest.target_line)),
			"open-sky fifteenth target reply: " + quest_id)
		check(OpenSky.fifteenth_state(os_flags, quest_id) == "ready",
			"open-sky fifteenth ready: " + quest_id)
		var coins_before: int = os_flags.coins
		var done: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(done.changed
			and OpenSky.fifteenth_state(os_flags, quest_id) == "complete",
			"open-sky fifteenth complete on return: " + quest_id)
		check(os_flags.coins == coins_before + int(quest.coins),
			"open-sky fifteenth coins once: " + quest_id)
		# No extra talk here: it could meet a seeking fifteenth
		# aimed at this giver and shadow the next accept.
		check(OpenSky.fifteenth_state(os_flags, quest_id) == "complete"
			and os_flags.coins == coins_before + int(quest.coins),
			"open-sky fifteenth exactly-once: " + quest_id)
	check(os_flags.keys() == os_keys, "open-sky fifteenth: no new save fields")
	for key in os_flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ch5os_"),
			"open-sky fifteenth chests-only state: " + str(key))

	var totals: Dictionary = Waymarks.summary({})
	check(totals.total == 1498,
		"journal total 1498 (1489 -> 1498), got %d" % totals.total)
	var ring_rows := 0
	var os_rows := 0
	for row in Waymarks.entries({}):
		if row.family == "ring":
			ring_rows += 1
		if row.family == "open_sky":
			os_rows += 1
	check(ring_rows == 380, "journal ring rows 380, got %d" % ring_rows)
	check(os_rows == 477, "journal open-sky rows 477, got %d" % os_rows)

	check(Ring.seventeenth_state({}, "no_such_quest") == "",
		"ring seventeenth unknown quest empty")
	check(OpenSky.fifteenth_state({}, "no_such_quest") == "",
		"open-sky fifteenth unknown quest empty")
	check(not Ring.converse({}, "crown_north:0").changed,
		"ring seventeenth malformed no-op")
	check(not OpenSky.converse({}, "camp_cook").changed,
		"open-sky fifteenth malformed no-op")
	print("wave37_ring17_opensky15_asks_smoke: %d checks, %d failures"
		% [checks, failures])
	quit(1 if failures > 0 else 0)
