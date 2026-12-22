extends SceneTree
## Wave 39 Slice A: ring nineteenth asks (20, each to the
## giver's final unused door; audited new against rounds
## 1-18, completing all 380 unique pairings, targets once,
## no two-cycles) + open-sky seventeenth asks (9, home-side
## ring next offset +2 plains/+4 windgrass, none repeats
## the giver's sixteenth door, targets once). Ring
## 360 -> 380, open-sky 144 -> 153, journal/chain
## 983 -> 1012. State only in flags.chests string keys
## (ring_ask19_/ch5os_ask17_ etc): no save-format change,
## no mystery answered.
## Run: godot --headless --path . --script res://tools/wave39_ring19_opensky17_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const Ring = preload("res://scripts/ring_resident_depth.gd")
const OpenSky = preload("res://scripts/ch5_open_sky_neighbours.gd")
const Waymarks = preload("res://scripts/journal_waymarks.gd")
var checks := 0
var failures := 0

const RING_NINETEENTH := {
	"orrin_onward_pollen_nineteenth": ["ring-orrin", "ring-pollen", "orrin_onward_mica_eighteenth"],
	"rill_onward_sorrel_nineteenth": ["ring-rill", "ring-sorrel", "rill_onward_clover_eighteenth"],
	"barley_onward_juniper_nineteenth": ["ring-barley", "ring-juniper", "barley_onward_copper_eighteenth"],
	"slate_onward_inkwell_nineteenth": ["ring-slate", "ring-inkwell", "slate_onward_fable_eighteenth"],
	"clover_onward_tansy_nineteenth": ["ring-clover", "ring-tansy", "clover_onward_slate_eighteenth"],
	"copper_onward_bobbin_nineteenth": ["ring-copper", "ring-bobbin", "copper_onward_spindle_eighteenth"],
	"fable_onward_crabapple_nineteenth": ["ring-fable", "ring-crabapple", "fable_onward_pollen_eighteenth"],
	"ash_onward_orrin_nineteenth": ["ring-ash", "ring-orrin", "ash_onward_lark_eighteenth"],
	"spindle_onward_ash_nineteenth": ["ring-spindle", "ring-ash", "spindle_onward_rill_eighteenth"],
	"crabapple_onward_barley_nineteenth": ["ring-crabapple", "ring-barley", "crabapple_onward_honey_eighteenth"],
	"lark_onward_mica_nineteenth": ["ring-lark", "ring-mica", "lark_onward_orrin_eighteenth"],
	"pearl_onward_rill_nineteenth": ["ring-pearl", "ring-rill", "pearl_onward_sorrel_eighteenth"],
	"honey_onward_pearl_nineteenth": ["ring-honey", "ring-pearl", "honey_onward_barley_eighteenth"],
	"mica_onward_slate_nineteenth": ["ring-mica", "ring-slate", "mica_onward_inkwell_eighteenth"],
	"sorrel_onward_clover_nineteenth": ["ring-sorrel", "ring-clover", "sorrel_onward_tansy_eighteenth"],
	"juniper_onward_copper_nineteenth": ["ring-juniper", "ring-copper", "juniper_onward_bobbin_eighteenth"],
	"inkwell_onward_fable_nineteenth": ["ring-inkwell", "ring-fable", "inkwell_onward_juniper_eighteenth"],
	"tansy_onward_lark_nineteenth": ["ring-tansy", "ring-lark", "tansy_onward_ash_eighteenth"],
	"bobbin_onward_spindle_nineteenth": ["ring-bobbin", "ring-spindle", "bobbin_onward_pearl_eighteenth"],
	"pollen_onward_honey_nineteenth": ["ring-pollen", "ring-honey", "pollen_onward_crabapple_eighteenth"],
}
const OPEN_SKY_SEVENTEENTH := {
	"poppy_supper_for_milestone_seventeenth": ["plains-poppy", "plains-marlowe", "poppy_supper_for_lookout_sixteenth"],
	"hollis_weather_for_bridgehead_seventeenth": ["plains-hollis", "plains-willa", "hollis_weather_for_milestone_sixteenth"],
	"marlowe_kind_miles_for_camp_seventeenth": ["plains-marlowe", "plains-poppy", "marlowe_kind_miles_for_bridgehead_sixteenth"],
	"willa_standard_for_lookout_seventeenth": ["plains-willa", "plains-hollis", "willa_standard_for_camp_sixteenth"],
	"otto_strap_for_streamers_seventeenth": ["windgrass-otto", "windgrass-sorrel", "otto_strap_for_kettle_sixteenth"],
	"nessa_line_for_courier_station_seventeenth": ["windgrass-nessa", "windgrass-otto", "nessa_line_for_streamers_sixteenth"],
	"ivo_note_for_signal_tower_seventeenth": ["windgrass-ivo", "windgrass-nessa", "ivo_note_for_courier_station_sixteenth"],
	"mabel_tea_for_note_board_seventeenth": ["windgrass-mabel", "windgrass-ivo", "mabel_tea_for_signal_tower_sixteenth"],
	"sorrel_ribbon_for_kettle_seventeenth": ["windgrass-sorrel", "windgrass-mabel", "sorrel_ribbon_for_note_board_sixteenth"],
}

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("WAVE39_FAIL " + label)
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
	# --- Ring nineteenth structural ---
	check(Ring.NINETEENTH_QUESTS.size() == 20, "20 nineteenth errands")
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
	for quest_id in RING_NINETEENTH:
		var expect: Array = RING_NINETEENTH[quest_id]
		check(Ring.NINETEENTH_QUESTS.has(quest_id), "nineteenth exists: " + quest_id)
		if not Ring.NINETEENTH_QUESTS.has(quest_id):
			continue
		var q: Dictionary = Ring.NINETEENTH_QUESTS[quest_id]
		check(q.giver == expect[0] and q.target == expect[1],
			"nineteenth giver/target: " + quest_id)
		check(str(q.get("after", "")) == expect[2],
			"nineteenth prerequisite is giver's eighteenth: " + quest_id)
		check(not givers.has(q.giver), "one nineteenth per giver: " + str(q.giver))
		givers[q.giver] = quest_id
		check(not targets.has(q.target), "nineteenth target once: " + str(q.target))
		targets[q.target] = quest_id
		check(pairings[str(q.giver) + "->" + str(q.target)] == 1,
			"nineteenth pairing new for giver: " + quest_id)
		check(q.giver != q.target, "nineteenth giver != target: " + quest_id)
		check(Items.ITEMS.has(q.material) and int(q.count) > 0
			and int(q.coins) > 0, "nineteenth reward valid: " + quest_id)
		dialogue_checks(q, "ring nineteenth", quest_id)
	check(givers.size() == 20 and targets.size() == 20,
		"nineteenth: every resident gives and receives once")
	for quest_id in RING_NINETEENTH:
		var q: Dictionary = Ring.NINETEENTH_QUESTS[quest_id]
		var reverse_id: String = givers.get(str(q.target), "")
		check(reverse_id != ""
			and str(Ring.NINETEENTH_QUESTS[reverse_id].target) != str(q.giver),
			"nineteenth no two-cycle: " + quest_id)

	# --- Ring nineteenth playthrough (pre-nineteenth save shape) ---
	var flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var flag_keys: Array = flags.keys()
	for source in Ring.VOICE_BY_SOURCE:
		flags.testimonies.append(Ring.voice_for(source))
	for quest_id in RING_NINETEENTH:
		check(Ring.nineteenth_state(flags, quest_id) == "locked",
			"nineteenth chain-locked before eighteenth done: " + quest_id)
		var giver: String = RING_NINETEENTH[quest_id][0]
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
		flags.chests.append(Ring.eighteenth_done_key(Ring.eighteenth_quest_of_giver(giver)))
	for quest_id in RING_NINETEENTH:
		var quest: Dictionary = Ring.NINETEENTH_QUESTS[quest_id]
		var giver_source := ring_source_of(str(quest.giver))
		var target_source := ring_source_of(str(quest.target))
		check(Ring.nineteenth_state(flags, quest_id) == "offer",
			"nineteenth offer once eighteenth complete: " + quest_id)
		var accept: Dictionary = Ring.converse(flags, giver_source)
		check(accept.changed and str(accept.line).contains(str(quest.name)),
			"nineteenth accept names errand: " + quest_id)
		check(Ring.nineteenth_state(flags, quest_id) == "seeking",
			"nineteenth seeking: " + quest_id)
		var remind: Dictionary = Ring.converse(flags, giver_source)
		check(not remind.changed
			and str(remind.line).contains(str(quest.remind)),
			"nineteenth remind without state change: " + quest_id)
		var met: Dictionary = Ring.converse(flags, target_source)
		check(met.changed and str(met.line).contains(str(quest.target_line)),
			"nineteenth target reply: " + quest_id)
		check(Ring.nineteenth_state(flags, quest_id) == "ready",
			"nineteenth ready: " + quest_id)
		var snapshot: Dictionary = flags.duplicate(true)
		var coins_before: int = flags.coins
		var done: Dictionary = Ring.converse(flags, giver_source)
		check(done.changed
			and Ring.nineteenth_state(flags, quest_id) == "complete",
			"nineteenth complete on return: " + quest_id)
		check(flags.coins == coins_before + int(quest.coins),
			"nineteenth coins once: " + quest_id)
		check(Ring.nineteenth_state(snapshot, quest_id) == "ready"
			and int(snapshot.coins) == coins_before,
			"nineteenth rollback snapshot unrewarded: " + quest_id)
		Ring.converse(snapshot, giver_source)
		check(int(snapshot.coins) == coins_before + int(quest.coins),
			"nineteenth rollback replay grants once: " + quest_id)
	# Again-talk after the final door: done line, no reward twice.
	var ring_coins_done: int = flags.coins
	var ring_again: Dictionary = Ring.converse(flags,
		ring_source_of("ring-orrin"))
	check(not ring_again.changed and flags.coins == ring_coins_done
		and str(ring_again.line).contains(
			str(Ring.NINETEENTH_QUESTS["orrin_onward_pollen_nineteenth"].done)),
		"ring nineteenth again-talk repeats done line only")
	check(flags.keys() == flag_keys, "ring nineteenth: no new save fields")
	for key in flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ring_"),
			"ring nineteenth chests-only state: " + str(key))

	# --- Open-sky seventeenth structural ---
	check(OpenSky.SEVENTEENTH_QUESTS.size() == 9, "9 open-sky seventeenth asks")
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
	for quest_id in OPEN_SKY_SEVENTEENTH:
		var expect: Array = OPEN_SKY_SEVENTEENTH[quest_id]
		var quest: Dictionary = OpenSky.SEVENTEENTH_QUESTS.get(quest_id, {})
		check(not quest.is_empty(), "open-sky seventeenth exists: " + quest_id)
		if quest.is_empty():
			continue
		check(quest.giver == expect[0] and quest.target == expect[1],
			"open-sky seventeenth giver/target: " + quest_id)
		check(str(quest.get("after", "")) == expect[2],
			"open-sky seventeenth chain prerequisite: " + quest_id)
		check(not os_targets.has(quest.target),
			"open-sky seventeenth target once: " + str(quest.target))
		os_targets[quest.target] = quest_id
		check(quest.giver != quest.target,
			"open-sky seventeenth giver != target: " + quest_id)
		check(os_pairings[str(quest.giver) + "->" + str(quest.target)]
				== (4 if str(quest.giver).begins_with("plains-") else 3),
			"open-sky seventeenth home-side revisit: " + quest_id)
		check(str(OpenSky.SIXTEENTH_QUESTS[expect[2]].target) != str(quest.target),
			"open-sky seventeenth not sixteenth door again: " + quest_id)
		check(os_source_of(str(quest.giver)) != ""
			and os_source_of(str(quest.target)) != "",
			"open-sky seventeenth giver/target are residents: " + quest_id)
		check(Items.ITEMS.has(quest.material) and int(quest.count) > 0
			and int(quest.coins) > 0,
			"open-sky seventeenth reward valid: " + quest_id)
		dialogue_checks(quest, "open-sky seventeenth", quest_id)
	check(os_targets.size() == 9, "open-sky seventeenth covers every resident")

	# --- Open-sky seventeenth playthrough (pre-seventeenth shape) ---
	var os_flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var os_keys: Array = os_flags.keys()
	for source in OpenSky.VOICE_BY_SOURCE:
		os_flags.testimonies.append(OpenSky.voice_for(source))
	for quest_id in OPEN_SKY_SEVENTEENTH:
		check(OpenSky.seventeenth_state(os_flags, quest_id) == "locked",
			"open-sky seventeenth chain-locked at start: " + quest_id)
		var giver: String = OPEN_SKY_SEVENTEENTH[quest_id][0]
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
		os_flags.chests.append(OpenSky.sixteenth_done_key(
			OpenSky.sixteenth_quest_of_giver(giver)))
	for quest_id in OPEN_SKY_SEVENTEENTH:
		var quest: Dictionary = OpenSky.SEVENTEENTH_QUESTS[quest_id]
		var giver_source := os_source_of(str(quest.giver))
		var target_source := os_source_of(str(quest.target))
		check(OpenSky.seventeenth_state(os_flags, quest_id) == "offer",
			"open-sky seventeenth offer: " + quest_id)
		var accept: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(accept.changed and str(accept.line).contains(str(quest.name)),
			"open-sky seventeenth accept names errand: " + quest_id)
		check(OpenSky.seventeenth_state(os_flags, quest_id) == "seeking",
			"open-sky seventeenth seeking: " + quest_id)
		var remind: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(not remind.changed and str(remind.line).contains(str(quest.remind)),
			"open-sky seventeenth remind: " + quest_id)
		var met: Dictionary = OpenSky.converse(os_flags, target_source)
		check(met.changed and str(met.line).contains(str(quest.target_line)),
			"open-sky seventeenth target reply: " + quest_id)
		check(OpenSky.seventeenth_state(os_flags, quest_id) == "ready",
			"open-sky seventeenth ready: " + quest_id)
		var coins_before: int = os_flags.coins
		var done: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(done.changed
			and OpenSky.seventeenth_state(os_flags, quest_id) == "complete",
			"open-sky seventeenth complete on return: " + quest_id)
		check(os_flags.coins == coins_before + int(quest.coins),
			"open-sky seventeenth coins once: " + quest_id)
		# No extra talk here: it could meet a seeking seventeenth
		# aimed at this giver and shadow the next accept.
		check(OpenSky.seventeenth_state(os_flags, quest_id) == "complete"
			and os_flags.coins == coins_before + int(quest.coins),
			"open-sky seventeenth exactly-once: " + quest_id)
	# Again-talk once the seventeenth is complete: the
	# eighteenth ask opens (wave 40), no seventeenth reward twice.
	var os_coins_done: int = os_flags.coins
	var os_again: Dictionary = OpenSky.converse(os_flags,
		os_source_of("plains-poppy"))
	check(os_again.changed and os_flags.coins == os_coins_done
		and str(os_again.line).contains(
			str(OpenSky.EIGHTEENTH_QUESTS["poppy_supper_for_bridgehead_eighteenth"].name)),
		"open-sky again-talk opens eighteenth, no reward twice")
	check(os_flags.keys() == os_keys, "open-sky seventeenth: no new save fields")
	for key in os_flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ch5os_"),
			"open-sky seventeenth chests-only state: " + str(key))

	var totals: Dictionary = Waymarks.summary({})
	check(totals.total == 1417,
		"journal total 1417 (1408 -> 1417), got %d" % totals.total)
	var ring_rows := 0
	var os_rows := 0
	for row in Waymarks.entries({}):
		if row.family == "ring":
			ring_rows += 1
		if row.family == "open_sky":
			os_rows += 1
	check(ring_rows == 380, "journal ring rows 380, got %d" % ring_rows)
	check(os_rows == 423, "journal open-sky rows 423, got %d" % os_rows)

	check(Ring.nineteenth_state({}, "no_such_quest") == "",
		"ring nineteenth unknown quest empty")
	check(OpenSky.seventeenth_state({}, "no_such_quest") == "",
		"open-sky seventeenth unknown quest empty")
	check(not Ring.converse({}, "crown_north:0").changed,
		"ring nineteenth malformed no-op")
	check(not OpenSky.converse({}, "camp_cook").changed,
		"open-sky seventeenth malformed no-op")
	print("wave39_ring19_opensky17_asks_smoke: %d checks, %d failures"
		% [checks, failures])
	quit(1 if failures > 0 else 0)
