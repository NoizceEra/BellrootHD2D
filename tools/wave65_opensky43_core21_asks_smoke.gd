extends SceneTree
## Wave 65: open-sky forty-third asks (9, home-side ring
## next offset +1 plains wrapping past the giver's own
## door / +2 windgrass, none repeats the giver's
## forty-second door, targets once) + Chapter I core /
## guardian-road keepers twenty-first asks (8, chain-gated
## on each giver's twentieth; the twentieth round landed
## in wave 63). Open-sky 378 -> 387, Items quests
## 270 -> 278, journal/chain 1354 -> 1363 (Items quests
## live on the Story tab, outside the journal ledger).
## State only in flags.chests string keys
## (ch5os_ask43_ etc) / existing quest fields: no
## save-format change, no mystery answered.
## Run: godot --headless --path . --script res://tools/wave65_opensky43_core21_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const OpenSky = preload("res://scripts/ch5_open_sky_neighbours.gd")
const Waymarks = preload("res://scripts/journal_waymarks.gd")
var checks := 0
var failures := 0

const OPEN_SKY_FORTY_THIRD := {
	"poppy_supper_for_lookout_forty_third": ["plains-poppy", "plains-hollis", "poppy_supper_for_bridgehead_forty_second"],
	"hollis_weather_for_milestone_forty_third": ["plains-hollis", "plains-marlowe", "hollis_weather_for_camp_forty_second"],
	"marlowe_kind_miles_for_bridgehead_forty_third": ["plains-marlowe", "plains-willa", "marlowe_kind_miles_for_lookout_forty_second"],
	"willa_standard_for_camp_forty_third": ["plains-willa", "plains-poppy", "willa_standard_for_milestone_forty_second"],
	"otto_strap_for_note_board_forty_third": ["windgrass-otto", "windgrass-ivo", "otto_strap_for_signal_tower_forty_second"],
	"nessa_line_for_kettle_forty_third": ["windgrass-nessa", "windgrass-mabel", "nessa_line_for_note_board_forty_second"],
	"ivo_note_for_streamers_forty_third": ["windgrass-ivo", "windgrass-sorrel", "ivo_note_for_kettle_forty_second"],
	"mabel_tea_for_courier_station_forty_third": ["windgrass-mabel", "windgrass-otto", "mabel_tea_for_streamers_forty_second"],
	"sorrel_ribbon_for_signal_tower_forty_third": ["windgrass-sorrel", "windgrass-nessa", "sorrel_ribbon_for_courier_station_forty_second"],
}
# New ask -> [chain prerequisite (giver's twentieth), giver].
const CORE_TWENTY_FIRST := {
	"tansy_brazier_stool_rail_hook_ties": ["tansy_brazier_stool_hook_rail_ties", "tansy"],
	"puddle_cauldron_wrap_hook_ties": ["puddle_cauldron_wrap_tie_hooks", "puddle"],
	"barley_gate_bench_rail_hook_ties": ["barley_gate_bench_hook_rail_ties", "barley"],
	"bramble_glove_rail_hook_ties": ["bramble_glove_rail_tie_hooks", "bramble"],
	"morel_hearth_shelf_hook_tie_rails": ["morel_hearth_shelf_rail_hook_ties", "morel"],
	"wick_fog_bell_rail_hook_ties": ["wick_fog_bell_hook_rail_ties", "wick"],
	"frost_kettle_tie_hook_rails": ["frost_kettle_tie_rail_hooks", "frost"],
	"cog_lantern_stand_tie_hook_rails": ["cog_lantern_stand_hook_tie_rail", "cog"],
}

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("WAVE65_FAIL " + label)
		print("FAIL ", label)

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
	# --- Open-sky forty-third structural ---
	check(OpenSky.FORTY_THIRD_QUESTS.size() == 9,
		"9 open-sky forty-third asks")
	var os_rounds := [OpenSky.QUESTS, OpenSky.SECOND_QUESTS,
		OpenSky.THIRD_QUESTS, OpenSky.FOURTH_QUESTS, OpenSky.FIFTH_QUESTS,
		OpenSky.SIXTH_QUESTS, OpenSky.SEVENTH_QUESTS, OpenSky.EIGHTH_QUESTS,
		OpenSky.NINTH_QUESTS, OpenSky.TENTH_QUESTS,
		OpenSky.ELEVENTH_QUESTS, OpenSky.TWELFTH_QUESTS,
		OpenSky.THIRTEENTH_QUESTS, OpenSky.FOURTEENTH_QUESTS,
		OpenSky.FIFTEENTH_QUESTS, OpenSky.SIXTEENTH_QUESTS,
		OpenSky.SEVENTEENTH_QUESTS, OpenSky.EIGHTEENTH_QUESTS,
		OpenSky.NINETEENTH_QUESTS, OpenSky.TWENTY_FIRST_QUESTS,
		OpenSky.TWENTY_FIRST_QUESTS,
		OpenSky.TWENTY_SECOND_QUESTS,
		OpenSky.TWENTY_THIRD_QUESTS,
		OpenSky.TWENTY_FOURTH_QUESTS,
		OpenSky.TWENTY_FIFTH_QUESTS,
		OpenSky.TWENTY_SIXTH_QUESTS,
		OpenSky.TWENTY_SEVENTH_QUESTS,
		OpenSky.TWENTY_EIGHTH_QUESTS,
		OpenSky.TWENTY_NINTH_QUESTS,
		OpenSky.THIRTIETH_QUESTS,
		OpenSky.THIRTY_FIRST_QUESTS,
		OpenSky.THIRTY_SECOND_QUESTS,
		OpenSky.THIRTY_THIRD_QUESTS,
		OpenSky.THIRTY_FOURTH_QUESTS,
		OpenSky.THIRTY_FIFTH_QUESTS,
		OpenSky.THIRTY_SIXTH_QUESTS,
		OpenSky.THIRTY_SEVENTH_QUESTS,
		OpenSky.THIRTY_EIGHTH_QUESTS,
		OpenSky.THIRTY_NINTH_QUESTS,
		OpenSky.FORTIETH_QUESTS,
		OpenSky.FORTY_FIRST_QUESTS,
		OpenSky.FORTY_SECOND_QUESTS,
		OpenSky.FORTY_THIRD_QUESTS]
	var os_total := 0
	var os_pairings := {}
	for round_quests in os_rounds:
		os_total += round_quests.size()
		for quest_id in round_quests:
			var q: Dictionary = round_quests[quest_id]
			var pairing := str(q.giver) + "->" + str(q.target)
			os_pairings[pairing] = int(os_pairings.get(pairing, 0)) + 1
	check(os_total == 387,
		"387 open-sky errands (378 -> 387), got %d" % os_total)
	# Every possible door was visited long ago (72 pairings);
	# forty-third is a home-side revisit round.
	check(os_pairings.size() == 72,
		"72 open-sky pairings all visited, got %d" % os_pairings.size())
	var os_targets := {}
	for quest_id in OPEN_SKY_FORTY_THIRD:
		var expect: Array = OPEN_SKY_FORTY_THIRD[quest_id]
		var quest: Dictionary = OpenSky.FORTY_THIRD_QUESTS.get(quest_id, {})
		check(not quest.is_empty(),
			"open-sky forty-third exists: " + quest_id)
		if quest.is_empty():
			continue
		check(quest.giver == expect[0] and quest.target == expect[1],
			"open-sky forty-third giver/target: " + quest_id)
		check(str(quest.get("after", "")) == expect[2],
			"open-sky forty-third chain prerequisite: " + quest_id)
		check(not os_targets.has(quest.target),
			"open-sky forty-third target once: " + str(quest.target))
		os_targets[quest.target] = quest_id
		check(quest.giver != quest.target,
			"open-sky forty-third giver != target: " + quest_id)
		# Plains +1 doors now visited thirteen times home-side,
		# windgrass +2 doors ten times.
		check(os_pairings[str(quest.giver) + "->" + str(quest.target)]
				== (13 if str(quest.giver).begins_with("plains-") else 10),
			"open-sky forty-third home-side revisit: " + quest_id)
		check(str(OpenSky.FORTY_SECOND_QUESTS[expect[2]].target)
				!= str(quest.target),
			"open-sky forty-third not forty-second door again: " + quest_id)
		check(os_source_of(str(quest.giver)) != ""
			and os_source_of(str(quest.target)) != "",
			"open-sky forty-third giver/target are residents: " + quest_id)
		check(Items.ITEMS.has(quest.material) and int(quest.count) > 0
			and int(quest.coins) > 0,
			"open-sky forty-third reward valid: " + quest_id)
		dialogue_checks(quest, "open-sky forty-third", quest_id)
	check(os_targets.size() == 9,
		"open-sky forty-third covers every resident")

	# --- Open-sky forty-third playthrough ---
	var os_flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var os_keys: Array = os_flags.keys()
	for source in OpenSky.VOICE_BY_SOURCE:
		os_flags.testimonies.append(OpenSky.voice_for(source))
	for quest_id in OPEN_SKY_FORTY_THIRD:
		check(OpenSky.forty_third_state(os_flags, quest_id) == "locked",
			"open-sky forty-third chain-locked at start: " + quest_id)
		var giver: String = OPEN_SKY_FORTY_THIRD[quest_id][0]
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
		os_flags.chests.append(OpenSky.seventeenth_done_key(
			OpenSky.seventeenth_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.eighteenth_done_key(
			OpenSky.eighteenth_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.nineteenth_done_key(
			OpenSky.nineteenth_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.twentieth_done_key(
			OpenSky.twentieth_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.twenty_first_done_key(
			OpenSky.twenty_first_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.twenty_second_done_key(
			OpenSky.twenty_second_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.twenty_third_done_key(
			OpenSky.twenty_third_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.twenty_fourth_done_key(
			OpenSky.twenty_fourth_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.twenty_fifth_done_key(
			OpenSky.twenty_fifth_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.twenty_sixth_done_key(
			OpenSky.twenty_sixth_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.twenty_seventh_done_key(
			OpenSky.twenty_seventh_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.twenty_eighth_done_key(
			OpenSky.twenty_eighth_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.twenty_ninth_done_key(
			OpenSky.twenty_ninth_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.thirtieth_done_key(
			OpenSky.thirtieth_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.thirty_first_done_key(
			OpenSky.thirty_first_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.thirty_second_done_key(
			OpenSky.thirty_second_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.thirty_third_done_key(
			OpenSky.thirty_third_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.thirty_fourth_done_key(
			OpenSky.thirty_fourth_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.thirty_fifth_done_key(
			OpenSky.thirty_fifth_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.thirty_sixth_done_key(
			OpenSky.thirty_sixth_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.thirty_seventh_done_key(
			OpenSky.thirty_seventh_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.thirty_eighth_done_key(
			OpenSky.thirty_eighth_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.thirty_ninth_done_key(
			OpenSky.thirty_ninth_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.fortieth_done_key(
			OpenSky.fortieth_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.forty_first_done_key(
			OpenSky.forty_first_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.forty_second_done_key(
			OpenSky.forty_second_quest_of_giver(giver)))
	for quest_id in OPEN_SKY_FORTY_THIRD:
		var quest: Dictionary = OpenSky.FORTY_THIRD_QUESTS[quest_id]
		var giver_source := os_source_of(str(quest.giver))
		var target_source := os_source_of(str(quest.target))
		check(OpenSky.forty_third_state(os_flags, quest_id) == "offer",
			"open-sky forty-third offer: " + quest_id)
		var accept: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(accept.changed and str(accept.line).contains(str(quest.name)),
			"open-sky forty-third accept names errand: " + quest_id)
		check(OpenSky.forty_third_state(os_flags, quest_id) == "seeking",
			"open-sky forty-third seeking: " + quest_id)
		var remind: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(not remind.changed and str(remind.line).contains(str(quest.remind)),
			"open-sky forty-third remind: " + quest_id)
		var met: Dictionary = OpenSky.converse(os_flags, target_source)
		check(met.changed and str(met.line).contains(str(quest.target_line)),
			"open-sky forty-third target reply: " + quest_id)
		check(OpenSky.forty_third_state(os_flags, quest_id) == "ready",
			"open-sky forty-third ready: " + quest_id)
		var coins_before: int = os_flags.coins
		var done: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(done.changed
			and OpenSky.forty_third_state(os_flags, quest_id) == "complete",
			"open-sky forty-third complete on return: " + quest_id)
		check(os_flags.coins == coins_before + int(quest.coins),
			"open-sky forty-third coins once: " + quest_id)
		check(OpenSky.forty_third_state(os_flags, quest_id) == "complete"
			and os_flags.coins == coins_before + int(quest.coins),
			"open-sky forty-third exactly-once: " + quest_id)
	# Again-talk once the forty-third is complete repeats
	# the done line only, no reward twice.
	var os_coins_done: int = os_flags.coins
	var os_again: Dictionary = OpenSky.converse(os_flags,
		os_source_of("plains-poppy"))
	check(not os_again.changed and os_flags.coins == os_coins_done
		and str(os_again.line).contains(
			str(OpenSky.FORTY_THIRD_QUESTS["poppy_supper_for_lookout_forty_third"].done)),
		"open-sky forty-third again-talk repeats done line only")
	check(os_flags.keys() == os_keys,
		"open-sky forty-third: no new save fields")
	for key in os_flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ch5os_"),
			"open-sky forty-third chests-only state: " + str(key))

	# --- Core/keepers twenty-first structural (Items.QUESTS) ---
	check(Items.QUESTS.size() == 278,
		"Items quests 278 (270 -> 278), got %d" % Items.QUESTS.size())
	for quest_id in CORE_TWENTY_FIRST:
		check(Items.QUESTS.has(quest_id), quest_id + " exists")
		if not Items.QUESTS.has(quest_id):
			continue
		var quest: Dictionary = Items.QUESTS[quest_id]
		var pred: String = CORE_TWENTY_FIRST[quest_id][0]
		check(str(quest.giver) == CORE_TWENTY_FIRST[quest_id][1],
			quest_id + " giver")
		check(pred in quest.get("after", []),
			quest_id + " after own twentieth")
		check(Items.QUESTS.has(pred)
			and str(Items.QUESTS[pred].giver) == str(quest.giver),
			quest_id + " prerequisite is giver's own")
		check(str(quest.kind) == "bring"
			and str(quest.target) in ["bark", "mist", "pith", "feather", "spark"]
			and int(quest.count) == 5 and int(quest.coins) > 0
			and int(quest.xp) > 0,
			quest_id + " bring shape")
		check(int(quest.coins) > int(Items.QUESTS[pred].coins)
			and int(quest.xp) > int(Items.QUESTS[pred].xp),
			quest_id + " reward steps up from twentieth")
		for reward_id in quest.get("reward", {}):
			check(Items.ITEMS.has(reward_id),
				quest_id + " reward exists: " + str(reward_id))
		var ask := str(quest.ask).to_lower()
		check(ask.length() >= 120, quest_id + " ask substantive")
		check(ask.contains("light") or ask.contains("warm")
			or ask.contains("lamp") or ask.contains("home"),
			quest_id + " ends on light/home/warm")
		for word in ["listener", "xii", "caged", "crack", "wall builder"]:
			check(not ask.contains(word),
				quest_id + " answers no mystery: " + word)
	for giver in ["tansy", "puddle", "barley", "bramble",
			"morel", "wick", "frost", "cog"]:
		var count := 0
		for quest_id in Items.QUESTS:
			if str(Items.QUESTS[quest_id].giver) == giver:
				count += 1
		check(count == 21, giver + " gives twenty-one asks, got %d" % count)

	# --- Journal registration ---
	var totals: Dictionary = Waymarks.summary({})
	check(totals.total == 1363,
		"journal total 1363 (1354 -> 1363), got %d" % totals.total)
	var os_rows := 0
	for row in Waymarks.entries({}):
		if row.family == "open_sky":
			os_rows += 1
	check(os_rows == 387, "journal open-sky rows 387, got %d" % os_rows)

	check(OpenSky.forty_third_state({}, "no_such_quest") == "",
		"open-sky forty-third unknown quest empty")
	check(not OpenSky.converse({}, "camp_cook").changed,
		"open-sky forty-third malformed no-op")
	print("wave65_opensky43_core21_asks_smoke: %d checks, %d failures"
		% [checks, failures])
	quit(1 if failures > 0 else 0)
