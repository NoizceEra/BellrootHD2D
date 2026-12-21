extends SceneTree
## Wave 34 Slice A: ring fourteenth asks (20, eight pockets
## onward crossed between circuits -- the crossed mate the
## thirteenth round left clean -- audited new against rounds
## 1-13, targets once, no 2-cycles, two loops of ten) +
## open-sky twelfth asks (9, home-side ring next offset, none
## repeats the giver's eleventh door, targets once). Ring
## 260 -> 280, open-sky 99 -> 108, journal/chain 838 -> 867.
## State only in flags.chests string keys
## (ring_ask14_/ch5os_ask12_ etc): no save-format change, no
## mystery answered.
## Run: godot --headless --path . --script res://tools/wave34_ring14_opensky12_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const Ring = preload("res://scripts/ring_resident_depth.gd")
const OpenSky = preload("res://scripts/ch5_open_sky_neighbours.gd")
const Waymarks = preload("res://scripts/journal_waymarks.gd")
var checks := 0
var failures := 0

const RING_FOURTEENTH := {
	"orrin_onward_bobbin_fourteenth": ["ring-orrin", "ring-bobbin", "orrin_onward_spindle_thirteenth"],
	"rill_onward_pollen_fourteenth": ["ring-rill", "ring-pollen", "rill_onward_crabapple_thirteenth"],
	"barley_onward_lark_fourteenth": ["ring-barley", "ring-lark", "barley_onward_orrin_thirteenth"],
	"slate_onward_pearl_fourteenth": ["ring-slate", "ring-pearl", "slate_onward_rill_thirteenth"],
	"clover_onward_honey_fourteenth": ["ring-clover", "ring-honey", "clover_onward_barley_thirteenth"],
	"copper_onward_mica_fourteenth": ["ring-copper", "ring-mica", "copper_onward_slate_thirteenth"],
	"fable_onward_sorrel_fourteenth": ["ring-fable", "ring-sorrel", "fable_onward_clover_thirteenth"],
	"ash_onward_juniper_fourteenth": ["ring-ash", "ring-juniper", "ash_onward_copper_thirteenth"],
	"spindle_onward_inkwell_fourteenth": ["ring-spindle", "ring-inkwell", "spindle_onward_fable_thirteenth"],
	"crabapple_onward_tansy_fourteenth": ["ring-crabapple", "ring-tansy", "crabapple_onward_ash_thirteenth"],
	"lark_onward_spindle_fourteenth": ["ring-lark", "ring-spindle", "lark_onward_bobbin_thirteenth"],
	"pearl_onward_crabapple_fourteenth": ["ring-pearl", "ring-crabapple", "pearl_onward_pollen_thirteenth"],
	"honey_onward_orrin_fourteenth": ["ring-honey", "ring-orrin", "honey_onward_lark_thirteenth"],
	"mica_onward_rill_fourteenth": ["ring-mica", "ring-rill", "mica_onward_pearl_thirteenth"],
	"sorrel_onward_barley_fourteenth": ["ring-sorrel", "ring-barley", "sorrel_onward_honey_thirteenth"],
	"juniper_onward_slate_fourteenth": ["ring-juniper", "ring-slate", "juniper_onward_mica_thirteenth"],
	"inkwell_onward_clover_fourteenth": ["ring-inkwell", "ring-clover", "inkwell_onward_sorrel_thirteenth"],
	"tansy_onward_copper_fourteenth": ["ring-tansy", "ring-copper", "tansy_onward_juniper_thirteenth"],
	"bobbin_onward_fable_fourteenth": ["ring-bobbin", "ring-fable", "bobbin_onward_inkwell_thirteenth"],
	"pollen_onward_ash_fourteenth": ["ring-pollen", "ring-ash", "pollen_onward_tansy_thirteenth"],
}
const OPEN_SKY_TWELFTH := {
	"poppy_supper_for_bridgehead_twelfth": ["plains-poppy", "plains-willa", "poppy_supper_for_reading_stone"],
	"hollis_weather_for_camp_twelfth": ["plains-hollis", "plains-poppy", "hollis_weather_for_bridgehead"],
	"marlowe_kind_miles_for_lookout_twelfth": ["plains-marlowe", "plains-hollis", "marlowe_kind_miles_for_camp"],
	"willa_standard_for_milestone_twelfth": ["plains-willa", "plains-marlowe", "willa_standard_for_owl_lookout"],
	"otto_strap_for_kettle": ["windgrass-otto", "windgrass-mabel", "otto_strap_for_note_board"],
	"nessa_line_for_streamers": ["windgrass-nessa", "windgrass-sorrel", "nessa_line_for_kettle_cups"],
	"ivo_note_for_courier_station": ["windgrass-ivo", "windgrass-otto", "ivo_note_for_streamer_poles"],
	"mabel_tea_for_signal_tower": ["windgrass-mabel", "windgrass-nessa", "mabel_tea_for_courier_station"],
	"sorrel_ribbon_for_note_board_twelfth": ["windgrass-sorrel", "windgrass-ivo", "sorrel_ribbon_for_signal_tower"],
}

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("WAVE34_FAIL " + label)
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
	# --- Ring fourteenth structural ---
	check(Ring.FOURTEENTH_QUESTS.size() == 20, "20 fourteenth errands")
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
	for quest_id in RING_FOURTEENTH:
		var expect: Array = RING_FOURTEENTH[quest_id]
		check(Ring.FOURTEENTH_QUESTS.has(quest_id), "fourteenth exists: " + quest_id)
		if not Ring.FOURTEENTH_QUESTS.has(quest_id):
			continue
		var q: Dictionary = Ring.FOURTEENTH_QUESTS[quest_id]
		check(q.giver == expect[0] and q.target == expect[1],
			"fourteenth giver/target: " + quest_id)
		check(str(q.get("after", "")) == expect[2],
			"fourteenth prerequisite is giver's thirteenth: " + quest_id)
		check(not givers.has(q.giver), "one fourteenth per giver: " + str(q.giver))
		givers[q.giver] = quest_id
		check(not targets.has(q.target), "fourteenth target once: " + str(q.target))
		targets[q.target] = quest_id
		check(pairings[str(q.giver) + "->" + str(q.target)] == 1,
			"fourteenth pairing new for giver: " + quest_id)
		check(q.giver != q.target, "fourteenth giver != target: " + quest_id)
		check(Items.ITEMS.has(q.material) and int(q.count) > 0
			and int(q.coins) > 0, "fourteenth reward valid: " + quest_id)
		dialogue_checks(q, "ring fourteenth", quest_id)
	check(givers.size() == 20 and targets.size() == 20,
		"fourteenth: every resident gives and receives once")
	for quest_id in RING_FOURTEENTH:
		var q: Dictionary = Ring.FOURTEENTH_QUESTS[quest_id]
		var reverse_id: String = givers.get(str(q.target), "")
		check(reverse_id == ""
			or str(Ring.FOURTEENTH_QUESTS[reverse_id].target) != str(q.giver),
			"fourteenth no 2-cycle: " + quest_id)
	# Crossed eight-pocket shift: two loops of ten.
	var visited := {}
	for start in givers:
		if visited.has(start):
			continue
		var node: String = start
		var steps := 0
		while not visited.has(node) and steps <= 20:
			visited[node] = true
			node = str(Ring.FOURTEENTH_QUESTS[givers[node]].target)
			steps += 1
		check(node == start and steps == 10,
			"fourteenth loop of 10 closes at %s (steps %d)" % [start, steps])
	check(visited.size() == 20, "fourteenth loops cover all 20 residents")

	# --- Ring fourteenth playthrough (pre-fourteenth save shape) ---
	var flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var flag_keys: Array = flags.keys()
	for source in Ring.VOICE_BY_SOURCE:
		flags.testimonies.append(Ring.voice_for(source))
	for quest_id in RING_FOURTEENTH:
		check(Ring.fourteenth_state(flags, quest_id) == "locked",
			"fourteenth chain-locked before thirteenth done: " + quest_id)
		var giver: String = RING_FOURTEENTH[quest_id][0]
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
	for quest_id in RING_FOURTEENTH:
		var quest: Dictionary = Ring.FOURTEENTH_QUESTS[quest_id]
		var giver_source := ring_source_of(str(quest.giver))
		var target_source := ring_source_of(str(quest.target))
		check(Ring.fourteenth_state(flags, quest_id) == "offer",
			"fourteenth offer once thirteenth complete: " + quest_id)
		var accept: Dictionary = Ring.converse(flags, giver_source)
		check(accept.changed and str(accept.line).contains(str(quest.name)),
			"fourteenth accept names errand: " + quest_id)
		check(Ring.fourteenth_state(flags, quest_id) == "seeking",
			"fourteenth seeking: " + quest_id)
		var remind: Dictionary = Ring.converse(flags, giver_source)
		check(not remind.changed
			and str(remind.line).contains(str(quest.remind)),
			"fourteenth remind without state change: " + quest_id)
		var met: Dictionary = Ring.converse(flags, target_source)
		check(met.changed and str(met.line).contains(str(quest.target_line)),
			"fourteenth target reply: " + quest_id)
		check(Ring.fourteenth_state(flags, quest_id) == "ready",
			"fourteenth ready: " + quest_id)
		var snapshot: Dictionary = flags.duplicate(true)
		var coins_before: int = flags.coins
		var done: Dictionary = Ring.converse(flags, giver_source)
		check(done.changed
			and Ring.fourteenth_state(flags, quest_id) == "complete",
			"fourteenth complete on return: " + quest_id)
		check(flags.coins == coins_before + int(quest.coins),
			"fourteenth coins once: " + quest_id)
		check(Ring.fourteenth_state(snapshot, quest_id) == "ready"
			and int(snapshot.coins) == coins_before,
			"fourteenth rollback snapshot unrewarded: " + quest_id)
		Ring.converse(snapshot, giver_source)
		check(int(snapshot.coins) == coins_before + int(quest.coins),
			"fourteenth rollback replay grants once: " + quest_id)
	check(flags.keys() == flag_keys, "ring fourteenth: no new save fields")
	for key in flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ring_"),
			"ring fourteenth chests-only state: " + str(key))

	# --- Open-sky twelfth structural ---
	check(OpenSky.TWELFTH_QUESTS.size() == 9, "9 open-sky twelfth asks")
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
	for quest_id in OPEN_SKY_TWELFTH:
		var expect: Array = OPEN_SKY_TWELFTH[quest_id]
		var quest: Dictionary = OpenSky.TWELFTH_QUESTS.get(quest_id, {})
		check(not quest.is_empty(), "open-sky twelfth exists: " + quest_id)
		if quest.is_empty():
			continue
		check(quest.giver == expect[0] and quest.target == expect[1],
			"open-sky fourteenth giver/target: " + quest_id)
		check(str(quest.get("after", "")) == expect[2],
			"open-sky twelfth chain prerequisite: " + quest_id)
		check(not os_targets.has(quest.target),
			"open-sky fourteenth target once: " + str(quest.target))
		os_targets[quest.target] = quest_id
		check(quest.giver != quest.target,
			"open-sky fourteenth giver != target: " + quest_id)
		# Plains count is 4 since wave 37: the fifteenth round
		# revisits the twelfth plains doors.
		check(os_pairings[str(quest.giver) + "->" + str(quest.target)]
			== (5 if str(quest.giver).begins_with("plains-") else 3),
			"open-sky twelfth repeat visit: " + quest_id)
		check(str(OpenSky.ELEVENTH_QUESTS[expect[2]].target) != str(quest.target),
			"open-sky twelfth not eleventh door again: " + quest_id)
		check(os_source_of(str(quest.giver)) != ""
			and os_source_of(str(quest.target)) != "",
			"open-sky fourteenth giver/target are residents: " + quest_id)
		check(Items.ITEMS.has(quest.material) and int(quest.count) > 0
			and int(quest.coins) > 0,
			"open-sky fourteenth reward valid: " + quest_id)
		dialogue_checks(quest, "open-sky twelfth", quest_id)
	check(os_targets.size() == 9, "open-sky twelfth covers every resident")

	# --- Open-sky twelfth playthrough (pre-twelfth shape) ---
	var os_flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var os_keys: Array = os_flags.keys()
	for source in OpenSky.VOICE_BY_SOURCE:
		os_flags.testimonies.append(OpenSky.voice_for(source))
	for quest_id in OPEN_SKY_TWELFTH:
		check(OpenSky.twelfth_state(os_flags, quest_id) == "locked",
			"open-sky twelfth chain-locked at start: " + quest_id)
		var giver: String = OPEN_SKY_TWELFTH[quest_id][0]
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
	for quest_id in OPEN_SKY_TWELFTH:
		var quest: Dictionary = OpenSky.TWELFTH_QUESTS[quest_id]
		var giver_source := os_source_of(str(quest.giver))
		var target_source := os_source_of(str(quest.target))
		check(OpenSky.twelfth_state(os_flags, quest_id) == "offer",
			"open-sky twelfth offer: " + quest_id)
		var accept: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(accept.changed and str(accept.line).contains(str(quest.name)),
			"open-sky fourteenth accept names errand: " + quest_id)
		check(OpenSky.twelfth_state(os_flags, quest_id) == "seeking",
			"open-sky fourteenth seeking: " + quest_id)
		var remind: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(not remind.changed and str(remind.line).contains(str(quest.remind)),
			"open-sky twelfth remind: " + quest_id)
		var met: Dictionary = OpenSky.converse(os_flags, target_source)
		check(met.changed and str(met.line).contains(str(quest.target_line)),
			"open-sky fourteenth target reply: " + quest_id)
		check(OpenSky.twelfth_state(os_flags, quest_id) == "ready",
			"open-sky fourteenth ready: " + quest_id)
		var coins_before: int = os_flags.coins
		var done: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(done.changed
			and OpenSky.twelfth_state(os_flags, quest_id) == "complete",
			"open-sky fourteenth complete on return: " + quest_id)
		check(os_flags.coins == coins_before + int(quest.coins),
			"open-sky fourteenth coins once: " + quest_id)
		# No extra talk here: it would offer the thirteenth ask
		# and shadow the next giver's twelfth accept (wave 35).
		check(OpenSky.twelfth_state(os_flags, quest_id) == "complete"
			and os_flags.coins == coins_before + int(quest.coins),
			"open-sky twelfth exactly-once: " + quest_id)
	check(os_flags.keys() == os_keys, "open-sky twelfth: no new save fields")
	for key in os_flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ch5os_"),
			"open-sky twelfth chests-only state: " + str(key))

	var totals: Dictionary = Waymarks.summary({})
	check(totals.total == 1282,
		"journal total 1282 (1273 -> 1282), got %d" % totals.total)
	var ring_rows := 0
	var os_rows := 0
	for row in Waymarks.entries({}):
		if row.family == "ring":
			ring_rows += 1
		if row.family == "open_sky":
			os_rows += 1
	check(ring_rows == 380, "journal ring rows 380, got %d" % ring_rows)
	check(os_rows == 333, "journal open-sky rows 333, got %d" % os_rows)

	check(Ring.fourteenth_state({}, "no_such_quest") == "",
		"ring fourteenth unknown quest empty")
	check(OpenSky.twelfth_state({}, "no_such_quest") == "",
		"open-sky twelfth unknown quest empty")
	check(not Ring.converse({}, "crown_north:0").changed,
		"ring fourteenth malformed no-op")
	check(not OpenSky.converse({}, "camp_cook").changed,
		"open-sky twelfth malformed no-op")
	print("wave34_ring14_opensky12_asks_smoke: %d checks, %d failures"
		% [checks, failures])
	quit(1 if failures > 0 else 0)
