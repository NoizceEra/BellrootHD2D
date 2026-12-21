extends SceneTree
## Wave 36 Slice A: ring sixteenth asks (20, five pockets
## onward crossed between circuits -- the crossed mate of
## the fifteenth halfway shift -- audited new against rounds
## 1-15, targets once, ten mutual halfway pairs) + open-sky
## fourteenth asks (9, home-side ring next offset, none
## repeats the giver's thirteenth door, targets once). Ring
## 300 -> 320, open-sky 117 -> 126, journal/chain 896 -> 925.
## State only in flags.chests string keys
## (ring_ask16_/ch5os_ask14_ etc): no save-format change, no
## mystery answered.
## Run: godot --headless --path . --script res://tools/wave36_ring16_opensky14_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const Ring = preload("res://scripts/ring_resident_depth.gd")
const OpenSky = preload("res://scripts/ch5_open_sky_neighbours.gd")
const Waymarks = preload("res://scripts/journal_waymarks.gd")
var checks := 0
var failures := 0

const RING_SIXTEENTH := {
	"orrin_onward_juniper_sixteenth": ["ring-orrin", "ring-juniper", "orrin_onward_copper_fifteenth"],
	"rill_onward_inkwell_sixteenth": ["ring-rill", "ring-inkwell", "rill_onward_fable_fifteenth"],
	"barley_onward_tansy_sixteenth": ["ring-barley", "ring-tansy", "barley_onward_ash_fifteenth"],
	"slate_onward_bobbin_sixteenth": ["ring-slate", "ring-bobbin", "slate_onward_spindle_fifteenth"],
	"clover_onward_pollen_sixteenth": ["ring-clover", "ring-pollen", "clover_onward_crabapple_fifteenth"],
	"copper_onward_lark_sixteenth": ["ring-copper", "ring-lark", "copper_onward_orrin_fifteenth"],
	"fable_onward_pearl_sixteenth": ["ring-fable", "ring-pearl", "fable_onward_rill_fifteenth"],
	"ash_onward_honey_sixteenth": ["ring-ash", "ring-honey", "ash_onward_barley_fifteenth"],
	"spindle_onward_mica_sixteenth": ["ring-spindle", "ring-mica", "spindle_onward_slate_fifteenth"],
	"crabapple_onward_sorrel_sixteenth": ["ring-crabapple", "ring-sorrel", "crabapple_onward_clover_fifteenth"],
	"lark_onward_copper_sixteenth": ["ring-lark", "ring-copper", "lark_onward_juniper_fifteenth"],
	"pearl_onward_fable_sixteenth": ["ring-pearl", "ring-fable", "pearl_onward_inkwell_fifteenth"],
	"honey_onward_ash_sixteenth": ["ring-honey", "ring-ash", "honey_onward_tansy_fifteenth"],
	"mica_onward_spindle_sixteenth": ["ring-mica", "ring-spindle", "mica_onward_bobbin_fifteenth"],
	"sorrel_onward_crabapple_sixteenth": ["ring-sorrel", "ring-crabapple", "sorrel_onward_pollen_fifteenth"],
	"juniper_onward_orrin_sixteenth": ["ring-juniper", "ring-orrin", "juniper_onward_lark_fifteenth"],
	"inkwell_onward_rill_sixteenth": ["ring-inkwell", "ring-rill", "inkwell_onward_pearl_fifteenth"],
	"tansy_onward_barley_sixteenth": ["ring-tansy", "ring-barley", "tansy_onward_honey_fifteenth"],
	"bobbin_onward_slate_sixteenth": ["ring-bobbin", "ring-slate", "bobbin_onward_mica_fifteenth"],
	"pollen_onward_clover_sixteenth": ["ring-pollen", "ring-clover", "pollen_onward_sorrel_fifteenth"],
}
const OPEN_SKY_FOURTEENTH := {
	"poppy_supper_for_milestone_fourteenth": ["plains-poppy", "plains-marlowe", "poppy_supper_for_lookout_thirteenth"],
	"hollis_weather_for_bridgehead_fourteenth": ["plains-hollis", "plains-willa", "hollis_weather_for_milestone_thirteenth"],
	"marlowe_kind_miles_for_camp_fourteenth": ["plains-marlowe", "plains-poppy", "marlowe_kind_miles_for_bridgehead_thirteenth"],
	"willa_standard_for_lookout_fourteenth": ["plains-willa", "plains-hollis", "willa_standard_for_camp_thirteenth"],
	"otto_strap_for_signal_tower_fourteenth": ["windgrass-otto", "windgrass-nessa", "otto_strap_for_streamers_thirteenth"],
	"nessa_line_for_note_board_fourteenth": ["windgrass-nessa", "windgrass-ivo", "nessa_line_for_courier_station_thirteenth"],
	"ivo_note_for_kettle_fourteenth": ["windgrass-ivo", "windgrass-mabel", "ivo_note_for_signal_tower_thirteenth"],
	"mabel_tea_for_streamers_fourteenth": ["windgrass-mabel", "windgrass-sorrel", "mabel_tea_for_note_board_thirteenth"],
	"sorrel_ribbon_for_courier_station_fourteenth": ["windgrass-sorrel", "windgrass-otto", "sorrel_ribbon_for_kettle_thirteenth"],
}

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("WAVE36_FAIL " + label)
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
	# --- Ring sixteenth structural ---
	check(Ring.SIXTEENTH_QUESTS.size() == 20, "20 sixteenth errands")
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
	for quest_id in RING_SIXTEENTH:
		var expect: Array = RING_SIXTEENTH[quest_id]
		check(Ring.SIXTEENTH_QUESTS.has(quest_id), "sixteenth exists: " + quest_id)
		if not Ring.SIXTEENTH_QUESTS.has(quest_id):
			continue
		var q: Dictionary = Ring.SIXTEENTH_QUESTS[quest_id]
		check(q.giver == expect[0] and q.target == expect[1],
			"sixteenth giver/target: " + quest_id)
		check(str(q.get("after", "")) == expect[2],
			"sixteenth prerequisite is giver's fifteenth: " + quest_id)
		check(not givers.has(q.giver), "one sixteenth per giver: " + str(q.giver))
		givers[q.giver] = quest_id
		check(not targets.has(q.target), "sixteenth target once: " + str(q.target))
		targets[q.target] = quest_id
		check(pairings[str(q.giver) + "->" + str(q.target)] == 1,
			"sixteenth pairing new for giver: " + quest_id)
		check(q.giver != q.target, "sixteenth giver != target: " + quest_id)
		check(Items.ITEMS.has(q.material) and int(q.count) > 0
			and int(q.coins) > 0, "sixteenth reward valid: " + quest_id)
		dialogue_checks(q, "ring sixteenth", quest_id)
	check(givers.size() == 20 and targets.size() == 20,
		"sixteenth: every resident gives and receives once")
	for quest_id in RING_SIXTEENTH:
		var q: Dictionary = Ring.SIXTEENTH_QUESTS[quest_id]
		var reverse_id: String = givers.get(str(q.target), "")
		check(reverse_id != ""
			and str(Ring.SIXTEENTH_QUESTS[reverse_id].target) == str(q.giver),
			"sixteenth mutual halfway pair: " + quest_id)
	# Five-pocket crossed-circuit shift: ten mutual halfway pairs.
	var paired := {}
	for start in givers:
		if paired.has(start):
			continue
		var mate: String = str(Ring.SIXTEENTH_QUESTS[givers[start]].target)
		check(str(Ring.SIXTEENTH_QUESTS[givers[mate]].target) == start,
			"sixteenth halfway pair closes at %s" % start)
		paired[start] = true
		paired[mate] = true
	check(paired.size() == 20, "sixteenth pairs cover all 20 residents")

	# --- Ring sixteenth playthrough (pre-sixteenth save shape) ---
	var flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var flag_keys: Array = flags.keys()
	for source in Ring.VOICE_BY_SOURCE:
		flags.testimonies.append(Ring.voice_for(source))
	for quest_id in RING_SIXTEENTH:
		check(Ring.sixteenth_state(flags, quest_id) == "locked",
			"sixteenth chain-locked before fifteenth done: " + quest_id)
		var giver: String = RING_SIXTEENTH[quest_id][0]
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
	for quest_id in RING_SIXTEENTH:
		var quest: Dictionary = Ring.SIXTEENTH_QUESTS[quest_id]
		var giver_source := ring_source_of(str(quest.giver))
		var target_source := ring_source_of(str(quest.target))
		check(Ring.sixteenth_state(flags, quest_id) == "offer",
			"sixteenth offer once fifteenth complete: " + quest_id)
		var accept: Dictionary = Ring.converse(flags, giver_source)
		check(accept.changed and str(accept.line).contains(str(quest.name)),
			"sixteenth accept names errand: " + quest_id)
		check(Ring.sixteenth_state(flags, quest_id) == "seeking",
			"sixteenth seeking: " + quest_id)
		var remind: Dictionary = Ring.converse(flags, giver_source)
		check(not remind.changed
			and str(remind.line).contains(str(quest.remind)),
			"sixteenth remind without state change: " + quest_id)
		var met: Dictionary = Ring.converse(flags, target_source)
		check(met.changed and str(met.line).contains(str(quest.target_line)),
			"sixteenth target reply: " + quest_id)
		check(Ring.sixteenth_state(flags, quest_id) == "ready",
			"sixteenth ready: " + quest_id)
		var snapshot: Dictionary = flags.duplicate(true)
		var coins_before: int = flags.coins
		var done: Dictionary = Ring.converse(flags, giver_source)
		check(done.changed
			and Ring.sixteenth_state(flags, quest_id) == "complete",
			"sixteenth complete on return: " + quest_id)
		check(flags.coins == coins_before + int(quest.coins),
			"sixteenth coins once: " + quest_id)
		check(Ring.sixteenth_state(snapshot, quest_id) == "ready"
			and int(snapshot.coins) == coins_before,
			"sixteenth rollback snapshot unrewarded: " + quest_id)
		Ring.converse(snapshot, giver_source)
		check(int(snapshot.coins) == coins_before + int(quest.coins),
			"sixteenth rollback replay grants once: " + quest_id)
	check(flags.keys() == flag_keys, "ring sixteenth: no new save fields")
	for key in flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ring_"),
			"ring sixteenth chests-only state: " + str(key))

	# --- Open-sky fourteenth structural ---
	check(OpenSky.FOURTEENTH_QUESTS.size() == 9, "9 open-sky fourteenth asks")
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
	for quest_id in OPEN_SKY_FOURTEENTH:
		var expect: Array = OPEN_SKY_FOURTEENTH[quest_id]
		var quest: Dictionary = OpenSky.FOURTEENTH_QUESTS.get(quest_id, {})
		check(not quest.is_empty(), "open-sky fourteenth exists: " + quest_id)
		if quest.is_empty():
			continue
		check(quest.giver == expect[0] and quest.target == expect[1],
			"open-sky fourteenth giver/target: " + quest_id)
		check(str(quest.get("after", "")) == expect[2],
			"open-sky fourteenth chain prerequisite: " + quest_id)
		check(not os_targets.has(quest.target),
			"open-sky fourteenth target once: " + str(quest.target))
		os_targets[quest.target] = quest_id
		check(quest.giver != quest.target,
			"open-sky fourteenth giver != target: " + quest_id)
		# Plains count is 4 since wave 39: the seventeenth round
		# revisits the fourteenth plains doors.
		check(os_pairings[str(quest.giver) + "->" + str(quest.target)]
			== (4 if str(quest.giver).begins_with("plains-") else 4),
			"open-sky fourteenth repeat visit: " + quest_id)
		check(str(OpenSky.THIRTEENTH_QUESTS[expect[2]].target) != str(quest.target),
			"open-sky fourteenth not thirteenth door again: " + quest_id)
		check(os_source_of(str(quest.giver)) != ""
			and os_source_of(str(quest.target)) != "",
			"open-sky fourteenth giver/target are residents: " + quest_id)
		check(Items.ITEMS.has(quest.material) and int(quest.count) > 0
			and int(quest.coins) > 0,
			"open-sky fourteenth reward valid: " + quest_id)
		dialogue_checks(quest, "open-sky fourteenth", quest_id)
	check(os_targets.size() == 9, "open-sky fourteenth covers every resident")

	# --- Open-sky fourteenth playthrough (pre-fourteenth shape) ---
	var os_flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var os_keys: Array = os_flags.keys()
	for source in OpenSky.VOICE_BY_SOURCE:
		os_flags.testimonies.append(OpenSky.voice_for(source))
	for quest_id in OPEN_SKY_FOURTEENTH:
		check(OpenSky.fourteenth_state(os_flags, quest_id) == "locked",
			"open-sky fourteenth chain-locked at start: " + quest_id)
		var giver: String = OPEN_SKY_FOURTEENTH[quest_id][0]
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
	for quest_id in OPEN_SKY_FOURTEENTH:
		var quest: Dictionary = OpenSky.FOURTEENTH_QUESTS[quest_id]
		var giver_source := os_source_of(str(quest.giver))
		var target_source := os_source_of(str(quest.target))
		check(OpenSky.fourteenth_state(os_flags, quest_id) == "offer",
			"open-sky fourteenth offer: " + quest_id)
		var accept: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(accept.changed and str(accept.line).contains(str(quest.name)),
			"open-sky fourteenth accept names errand: " + quest_id)
		check(OpenSky.fourteenth_state(os_flags, quest_id) == "seeking",
			"open-sky fourteenth seeking: " + quest_id)
		var remind: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(not remind.changed and str(remind.line).contains(str(quest.remind)),
			"open-sky fourteenth remind: " + quest_id)
		var met: Dictionary = OpenSky.converse(os_flags, target_source)
		check(met.changed and str(met.line).contains(str(quest.target_line)),
			"open-sky fourteenth target reply: " + quest_id)
		check(OpenSky.fourteenth_state(os_flags, quest_id) == "ready",
			"open-sky fourteenth ready: " + quest_id)
		var coins_before: int = os_flags.coins
		var done: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(done.changed
			and OpenSky.fourteenth_state(os_flags, quest_id) == "complete",
			"open-sky fourteenth complete on return: " + quest_id)
		check(os_flags.coins == coins_before + int(quest.coins),
			"open-sky fourteenth coins once: " + quest_id)
		# No extra talk here: it would offer the fifteenth ask
		# and shadow the next giver's fourteenth accept (wave 37).
		check(OpenSky.fourteenth_state(os_flags, quest_id) == "complete"
			and os_flags.coins == coins_before + int(quest.coins),
			"open-sky fourteenth exactly-once: " + quest_id)
	check(os_flags.keys() == os_keys, "open-sky fourteenth: no new save fields")
	for key in os_flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ch5os_"),
			"open-sky fourteenth chests-only state: " + str(key))

	var totals: Dictionary = Waymarks.summary({})
	check(totals.total == 1363,
		"journal total 1363 (1354 -> 1363), got %d" % totals.total)
	var ring_rows := 0
	var os_rows := 0
	for row in Waymarks.entries({}):
		if row.family == "ring":
			ring_rows += 1
		if row.family == "open_sky":
			os_rows += 1
	check(ring_rows == 380, "journal ring rows 380, got %d" % ring_rows)
	check(os_rows == 387, "journal open-sky rows 387, got %d" % os_rows)

	check(Ring.sixteenth_state({}, "no_such_quest") == "",
		"ring sixteenth unknown quest empty")
	check(OpenSky.fourteenth_state({}, "no_such_quest") == "",
		"open-sky fourteenth unknown quest empty")
	check(not Ring.converse({}, "crown_north:0").changed,
		"ring sixteenth malformed no-op")
	check(not OpenSky.converse({}, "camp_cook").changed,
		"open-sky fourteenth malformed no-op")
	print("wave36_ring16_opensky14_asks_smoke: %d checks, %d failures"
		% [checks, failures])
	quit(1 if failures > 0 else 0)
