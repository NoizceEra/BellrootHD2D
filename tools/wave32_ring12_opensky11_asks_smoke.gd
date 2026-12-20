extends SceneTree
## Wave 32 Slice A: ring twelfth asks (20, six pockets onward
## crossed between circuits -- the crossed mate the eleventh
## round left clean -- audited new against rounds 1-11,
## targets once, no 2-cycles, two loops of ten) + open-sky
## eleventh asks (9, home-side ring next offset, every pairing
## a second visit, none repeats the giver's tenth door,
## targets once). Ring 220 -> 240, open-sky 90 -> 99,
## journal/chain 789 -> 818. State only in flags.chests
## string keys (ring_ask12_/ch5os_ask11_ etc): no
## save-format change, no mystery answered.
## Run: godot --headless --path . --script res://tools/wave32_ring12_opensky11_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const Ring = preload("res://scripts/ring_resident_depth.gd")
const OpenSky = preload("res://scripts/ch5_open_sky_neighbours.gd")
var checks := 0
var failures := 0

const RING_TWELFTH := {
	"orrin_onward_inkwell_twelfth": ["ring-orrin", "ring-inkwell", "orrin_onward_fable_eleventh"],
	"rill_onward_tansy_twelfth": ["ring-rill", "ring-tansy", "rill_onward_ash_eleventh"],
	"barley_onward_bobbin_twelfth": ["ring-barley", "ring-bobbin", "barley_onward_spindle_eleventh"],
	"slate_onward_pollen_twelfth": ["ring-slate", "ring-pollen", "slate_onward_crabapple_eleventh"],
	"clover_onward_lark_twelfth": ["ring-clover", "ring-lark", "clover_onward_orrin_eleventh"],
	"copper_onward_pearl_twelfth": ["ring-copper", "ring-pearl", "copper_onward_rill_eleventh"],
	"fable_onward_honey_twelfth": ["ring-fable", "ring-honey", "fable_onward_barley_eleventh"],
	"ash_onward_mica_twelfth": ["ring-ash", "ring-mica", "ash_onward_slate_eleventh"],
	"spindle_onward_sorrel_twelfth": ["ring-spindle", "ring-sorrel", "spindle_onward_clover_eleventh"],
	"crabapple_onward_juniper_twelfth": ["ring-crabapple", "ring-juniper", "crabapple_onward_copper_eleventh"],
	"lark_onward_fable_twelfth": ["ring-lark", "ring-fable", "lark_onward_inkwell_eleventh"],
	"pearl_onward_ash_twelfth": ["ring-pearl", "ring-ash", "pearl_onward_tansy_eleventh"],
	"honey_onward_spindle_twelfth": ["ring-honey", "ring-spindle", "honey_onward_bobbin_eleventh"],
	"mica_onward_crabapple_twelfth": ["ring-mica", "ring-crabapple", "mica_onward_pollen_eleventh"],
	"sorrel_onward_orrin_twelfth": ["ring-sorrel", "ring-orrin", "sorrel_onward_lark_eleventh"],
	"juniper_onward_rill_twelfth": ["ring-juniper", "ring-rill", "juniper_onward_pearl_eleventh"],
	"inkwell_onward_barley_twelfth": ["ring-inkwell", "ring-barley", "inkwell_onward_honey_eleventh"],
	"tansy_onward_slate_twelfth": ["ring-tansy", "ring-slate", "tansy_onward_mica_eleventh"],
	"bobbin_onward_clover_twelfth": ["ring-bobbin", "ring-clover", "bobbin_onward_sorrel_eleventh"],
	"pollen_onward_copper_twelfth": ["ring-pollen", "ring-copper", "pollen_onward_juniper_eleventh"],
}
const OPEN_SKY_ELEVENTH := {
	"poppy_supper_for_reading_stone": ["plains-poppy", "plains-marlowe", "poppy_supper_for_lookout"],
	"hollis_weather_for_bridgehead": ["plains-hollis", "plains-willa", "hollis_weather_for_milestone"],
	"marlowe_kind_miles_for_camp": ["plains-marlowe", "plains-poppy", "marlowe_kind_miles_for_bridgehead"],
	"willa_standard_for_owl_lookout": ["plains-willa", "plains-hollis", "willa_standard_for_camp"],
	"otto_strap_for_note_board": ["windgrass-otto", "windgrass-ivo", "otto_strap_for_tower"],
	"nessa_line_for_kettle_cups": ["windgrass-nessa", "windgrass-mabel", "nessa_line_for_note_board"],
	"ivo_note_for_streamer_poles": ["windgrass-ivo", "windgrass-sorrel", "ivo_note_for_kettle_bench"],
	"mabel_tea_for_courier_station": ["windgrass-mabel", "windgrass-otto", "mabel_tea_for_streamers"],
	"sorrel_ribbon_for_signal_tower": ["windgrass-sorrel", "windgrass-nessa", "sorrel_ribbon_for_saddle_bench"],
}

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("WAVE32_FAIL " + label)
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
	# --- Ring twelfth structural ---
	check(Ring.TWELFTH_QUESTS.size() == 20, "20 twelfth errands")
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
	check(total == 380, "380 ring errands (360 -> 380 with nineteenth), got %d" % total)
	check(pairings.size() == 380, "380 unique ring pairings")
	var givers := {}
	var targets := {}
	for quest_id in RING_TWELFTH:
		var expect: Array = RING_TWELFTH[quest_id]
		check(Ring.TWELFTH_QUESTS.has(quest_id), "twelfth exists: " + quest_id)
		if not Ring.TWELFTH_QUESTS.has(quest_id):
			continue
		var q: Dictionary = Ring.TWELFTH_QUESTS[quest_id]
		check(q.giver == expect[0] and q.target == expect[1],
			"twelfth giver/target: " + quest_id)
		check(str(q.get("after", "")) == expect[2],
			"twelfth prerequisite is giver's eleventh: " + quest_id)
		check(not givers.has(q.giver), "one twelfth per giver: " + str(q.giver))
		givers[q.giver] = quest_id
		check(not targets.has(q.target), "twelfth target once: " + str(q.target))
		targets[q.target] = quest_id
		check(pairings[str(q.giver) + "->" + str(q.target)] == 1,
			"twelfth pairing new for giver: " + quest_id)
		check(q.giver != q.target, "twelfth giver != target: " + quest_id)
		check(Items.ITEMS.has(q.material) and int(q.count) > 0
			and int(q.coins) > 0, "twelfth reward valid: " + quest_id)
		dialogue_checks(q, "ring twelfth", quest_id)
	check(givers.size() == 20 and targets.size() == 20,
		"twelfth: every resident gives and receives once")
	for quest_id in RING_TWELFTH:
		var q: Dictionary = Ring.TWELFTH_QUESTS[quest_id]
		var reverse_id: String = givers.get(str(q.target), "")
		check(reverse_id == ""
			or str(Ring.TWELFTH_QUESTS[reverse_id].target) != str(q.giver),
			"twelfth no 2-cycle: " + quest_id)
	# Crossed six-pocket shift: two loops of ten.
	var visited := {}
	for start in givers:
		if visited.has(start):
			continue
		var node: String = start
		var steps := 0
		while not visited.has(node) and steps <= 20:
			visited[node] = true
			node = str(Ring.TWELFTH_QUESTS[givers[node]].target)
			steps += 1
		check(node == start and steps == 10,
			"twelfth loop of 10 closes at %s (steps %d)" % [start, steps])
	check(visited.size() == 20, "twelfth loops cover all 20 residents")

	# --- Ring twelfth playthrough (pre-twelfth save shape) ---
	var flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var flag_keys: Array = flags.keys()
	for source in Ring.VOICE_BY_SOURCE:
		flags.testimonies.append(Ring.voice_for(source))
	for quest_id in RING_TWELFTH:
		check(Ring.twelfth_state(flags, quest_id) == "locked",
			"twelfth chain-locked before eleventh done: " + quest_id)
		var giver: String = RING_TWELFTH[quest_id][0]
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
	for quest_id in RING_TWELFTH:
		var quest: Dictionary = Ring.TWELFTH_QUESTS[quest_id]
		var giver_source := ring_source_of(str(quest.giver))
		var target_source := ring_source_of(str(quest.target))
		check(Ring.twelfth_state(flags, quest_id) == "offer",
			"twelfth offer once eleventh complete: " + quest_id)
		var accept: Dictionary = Ring.converse(flags, giver_source)
		check(accept.changed and str(accept.line).contains(str(quest.name)),
			"twelfth accept names errand: " + quest_id)
		check(Ring.twelfth_state(flags, quest_id) == "seeking",
			"twelfth seeking: " + quest_id)
		var remind: Dictionary = Ring.converse(flags, giver_source)
		check(not remind.changed
			and str(remind.line).contains(str(quest.remind)),
			"twelfth remind without state change: " + quest_id)
		var met: Dictionary = Ring.converse(flags, target_source)
		check(met.changed and str(met.line).contains(str(quest.target_line)),
			"twelfth target reply: " + quest_id)
		check(Ring.twelfth_state(flags, quest_id) == "ready",
			"twelfth ready: " + quest_id)
		var snapshot: Dictionary = flags.duplicate(true)
		var coins_before: int = flags.coins
		var done: Dictionary = Ring.converse(flags, giver_source)
		check(done.changed
			and Ring.twelfth_state(flags, quest_id) == "complete",
			"twelfth complete on return: " + quest_id)
		check(flags.coins == coins_before + int(quest.coins),
			"twelfth coins once: " + quest_id)
		check(Ring.twelfth_state(snapshot, quest_id) == "ready"
			and int(snapshot.coins) == coins_before,
			"twelfth rollback snapshot unrewarded: " + quest_id)
		Ring.converse(snapshot, giver_source)
		check(int(snapshot.coins) == coins_before + int(quest.coins),
			"twelfth rollback replay grants once: " + quest_id)
	check(flags.keys() == flag_keys, "ring twelfth: no new save fields")
	for key in flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ring_"),
			"ring twelfth chests-only state: " + str(key))

	# --- Open-sky eleventh structural ---
	check(OpenSky.ELEVENTH_QUESTS.size() == 9, "9 open-sky eleventh asks")
	check(OpenSky.QUESTS.size() + OpenSky.SECOND_QUESTS.size()
		+ OpenSky.THIRD_QUESTS.size() + OpenSky.FOURTH_QUESTS.size()
		+ OpenSky.FIFTH_QUESTS.size() + OpenSky.SIXTH_QUESTS.size()
		+ OpenSky.SEVENTH_QUESTS.size() + OpenSky.EIGHTH_QUESTS.size()
		+ OpenSky.NINTH_QUESTS.size() + OpenSky.TENTH_QUESTS.size()
		+ OpenSky.ELEVENTH_QUESTS.size() == 99,
		"99 open-sky errands (90 -> 99)")
	var os_rounds := [OpenSky.QUESTS, OpenSky.SECOND_QUESTS,
		OpenSky.THIRD_QUESTS, OpenSky.FOURTH_QUESTS, OpenSky.FIFTH_QUESTS,
		OpenSky.SIXTH_QUESTS, OpenSky.SEVENTH_QUESTS, OpenSky.EIGHTH_QUESTS,
		OpenSky.NINTH_QUESTS, OpenSky.TENTH_QUESTS, OpenSky.ELEVENTH_QUESTS]
	var os_pairings := {}
	for round_quests in os_rounds:
		for quest_id in round_quests:
			var q: Dictionary = round_quests[quest_id]
			var pairing := str(q.giver) + "->" + str(q.target)
			os_pairings[pairing] = int(os_pairings.get(pairing, 0)) + 1
	var os_targets := {}
	for quest_id in OPEN_SKY_ELEVENTH:
		var expect: Array = OPEN_SKY_ELEVENTH[quest_id]
		var quest: Dictionary = OpenSky.ELEVENTH_QUESTS.get(quest_id, {})
		check(not quest.is_empty(), "open-sky eleventh exists: " + quest_id)
		if quest.is_empty():
			continue
		check(quest.giver == expect[0] and quest.target == expect[1],
			"open-sky eleventh giver/target: " + quest_id)
		check(str(quest.get("after", "")) == expect[2],
			"open-sky eleventh chain prerequisite: " + quest_id)
		check(not os_targets.has(quest.target),
			"open-sky eleventh target once: " + str(quest.target))
		os_targets[quest.target] = quest_id
		check(quest.giver != quest.target,
			"open-sky eleventh giver != target: " + quest_id)
		check(os_pairings[str(quest.giver) + "->" + str(quest.target)] == 2,
			"open-sky eleventh second visit: " + quest_id)
		check(str(OpenSky.TENTH_QUESTS[expect[2]].target) != str(quest.target),
			"open-sky eleventh not tenth door again: " + quest_id)
		check(os_source_of(str(quest.giver)) != ""
			and os_source_of(str(quest.target)) != "",
			"open-sky eleventh giver/target are residents: " + quest_id)
		check(Items.ITEMS.has(quest.material) and int(quest.count) > 0
			and int(quest.coins) > 0,
			"open-sky eleventh reward valid: " + quest_id)
		dialogue_checks(quest, "open-sky eleventh", quest_id)
	check(os_targets.size() == 9, "open-sky eleventh covers every resident")

	# --- Open-sky eleventh playthrough (pre-eleventh shape) ---
	var os_flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var os_keys: Array = os_flags.keys()
	for source in OpenSky.VOICE_BY_SOURCE:
		os_flags.testimonies.append(OpenSky.voice_for(source))
	for quest_id in OPEN_SKY_ELEVENTH:
		check(OpenSky.eleventh_state(os_flags, quest_id) == "locked",
			"open-sky eleventh chain-locked at start: " + quest_id)
		var giver: String = OPEN_SKY_ELEVENTH[quest_id][0]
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
	for quest_id in OPEN_SKY_ELEVENTH:
		var quest: Dictionary = OpenSky.ELEVENTH_QUESTS[quest_id]
		var giver_source := os_source_of(str(quest.giver))
		var target_source := os_source_of(str(quest.target))
		check(OpenSky.eleventh_state(os_flags, quest_id) == "offer",
			"open-sky eleventh offer: " + quest_id)
		var accept: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(accept.changed and str(accept.line).contains(str(quest.name)),
			"open-sky eleventh accept names errand: " + quest_id)
		check(OpenSky.eleventh_state(os_flags, quest_id) == "seeking",
			"open-sky eleventh seeking: " + quest_id)
		var remind: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(not remind.changed and str(remind.line).contains(str(quest.remind)),
			"open-sky eleventh remind: " + quest_id)
		var met: Dictionary = OpenSky.converse(os_flags, target_source)
		check(met.changed and str(met.line).contains(str(quest.target_line)),
			"open-sky eleventh target reply: " + quest_id)
		check(OpenSky.eleventh_state(os_flags, quest_id) == "ready",
			"open-sky eleventh ready: " + quest_id)
		var coins_before: int = os_flags.coins
		var done: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(done.changed
			and OpenSky.eleventh_state(os_flags, quest_id) == "complete",
			"open-sky eleventh complete on return: " + quest_id)
		check(os_flags.coins == coins_before + int(quest.coins),
			"open-sky eleventh coins once: " + quest_id)
		var again: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(again.changed and os_flags.coins == coins_before + int(quest.coins),
			"open-sky eleventh exactly-once, twelfth offered next talk: " + quest_id)
	check(os_flags.keys() == os_keys, "open-sky eleventh: no new save fields")
	for key in os_flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ch5os_"),
			"open-sky eleventh chests-only state: " + str(key))

	check(Ring.twelfth_state({}, "no_such_quest") == "",
		"ring twelfth unknown quest empty")
	check(OpenSky.eleventh_state({}, "no_such_quest") == "",
		"open-sky eleventh unknown quest empty")
	check(not Ring.converse({}, "crown_north:0").changed,
		"ring twelfth malformed no-op")
	check(not OpenSky.converse({}, "camp_cook").changed,
		"open-sky eleventh malformed no-op")
	print("wave32_ring12_opensky11_asks_smoke: %d checks, %d failures"
		% [checks, failures])
	quit(1 if failures > 0 else 0)
