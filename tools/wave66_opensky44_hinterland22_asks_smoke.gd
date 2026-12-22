extends SceneTree
## Wave 66: open-sky forty-fourth asks (9, home-side ring
## next offset +2 plains / +3 windgrass, none repeats the
## giver's forty-third door, targets once) + hinterland
## twenty-second asks (9, third visits continue: each
## giver moves to the door their fourteenth ask visited,
## none repeats the twenty-first, targets once).
## Open-sky 387 -> 396, hinterland 189 -> 198,
## journal/chain 1363 -> 1381. State only in flags.chests
## string keys (ch5os_ask44_/ch2hr_ask22_ etc): no
## save-format change, no mystery answered.
## Run: godot --headless --path . --script res://tools/wave66_opensky44_hinterland22_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const OpenSky = preload("res://scripts/ch5_open_sky_neighbours.gd")
const Hinterland = preload("res://scripts/hinterland_residents.gd")
const Waymarks = preload("res://scripts/journal_waymarks.gd")
var checks := 0
var failures := 0

const OPEN_SKY_FORTY_FOURTH := {
	"poppy_supper_for_milestone_forty_fourth": ["plains-poppy", "plains-marlowe", "poppy_supper_for_lookout_forty_third"],
	"hollis_weather_for_bridgehead_forty_fourth": ["plains-hollis", "plains-willa", "hollis_weather_for_milestone_forty_third"],
	"marlowe_kind_miles_for_camp_forty_fourth": ["plains-marlowe", "plains-poppy", "marlowe_kind_miles_for_bridgehead_forty_third"],
	"willa_standard_for_lookout_forty_fourth": ["plains-willa", "plains-hollis", "willa_standard_for_camp_forty_third"],
	"otto_strap_for_kettle_forty_fourth": ["windgrass-otto", "windgrass-mabel", "otto_strap_for_note_board_forty_third"],
	"nessa_line_for_streamers_forty_fourth": ["windgrass-nessa", "windgrass-sorrel", "nessa_line_for_kettle_forty_third"],
	"ivo_note_for_courier_station_forty_fourth": ["windgrass-ivo", "windgrass-otto", "ivo_note_for_streamers_forty_third"],
	"mabel_tea_for_signal_tower_forty_fourth": ["windgrass-mabel", "windgrass-nessa", "mabel_tea_for_courier_station_forty_third"],
	"sorrel_ribbon_for_note_board_forty_fourth": ["windgrass-sorrel", "windgrass-ivo", "sorrel_ribbon_for_signal_tower_forty_third"],
}
const HINTERLAND_TWENTY_SECOND := {
	"bramble_cabin": "clover_pavilion",
	"clover_pavilion": "bramble_cabin",
	"oldroot_shrine": "aether_windhouse",
	"aether_windhouse": "shellsong_vault",
	"starweft_lens": "tideglass_lodge",
	"nimbus_camp": "starweft_lens",
	"moonreed_hut": "oldroot_shrine",
	"shellsong_vault": "moonreed_hut",
	"tideglass_lodge": "nimbus_camp",
}
class HinterlandGame:
	extends Node
	var flags: Dictionary
	var spoken := ""
	var shared_presence: Node
	func _init(f: Dictionary) -> void: flags = f
	func save_game() -> bool: return true
	func _deny(message: String) -> bool: spoken = message; return false
	func say(message: String) -> void: spoken = message
	func record_testimony(id: String) -> bool:
		if id in flags.testimonies: return false
		flags.testimonies.append(id); return true

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("WAVE66_FAIL " + label)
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
	# --- Open-sky forty_fourth structural ---
	check(OpenSky.FORTY_FOURTH_QUESTS.size() == 9, "9 open-sky forty_fourth asks")
	var os_rounds := [OpenSky.QUESTS, OpenSky.SECOND_QUESTS,
		OpenSky.THIRD_QUESTS, OpenSky.FOURTH_QUESTS, OpenSky.FIFTH_QUESTS,
		OpenSky.SIXTH_QUESTS, OpenSky.SEVENTH_QUESTS, OpenSky.EIGHTH_QUESTS,
		OpenSky.NINTH_QUESTS, OpenSky.TENTH_QUESTS,
		OpenSky.ELEVENTH_QUESTS, OpenSky.TWELFTH_QUESTS,
		OpenSky.THIRTEENTH_QUESTS, OpenSky.FOURTEENTH_QUESTS,
		OpenSky.FIFTEENTH_QUESTS, OpenSky.SIXTEENTH_QUESTS,
		OpenSky.SEVENTEENTH_QUESTS, OpenSky.EIGHTEENTH_QUESTS,
		OpenSky.NINETEENTH_QUESTS, OpenSky.TWENTIETH_QUESTS,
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
		OpenSky.FORTY_THIRD_QUESTS,
		OpenSky.FORTY_FOURTH_QUESTS]

	var os_total := 0
	var os_pairings := {}
	for round_quests in os_rounds:
		os_total += round_quests.size()
		for quest_id in round_quests:
			var q: Dictionary = round_quests[quest_id]
			var pairing := str(q.giver) + "->" + str(q.target)
			os_pairings[pairing] = int(os_pairings.get(pairing, 0)) + 1
	check(os_total == 396, "396 open-sky errands (387 -> 396), got %d" % os_total)
	# Every possible door was visited long ago (72 pairings);
	# forty-fourth is a home-side revisit round.
	check(os_pairings.size() == 72,
		"72 open-sky pairings all visited, got %d" % os_pairings.size())
	var os_targets := {}
	for quest_id in OPEN_SKY_FORTY_FOURTH:
		var expect: Array = OPEN_SKY_FORTY_FOURTH[quest_id]
		var quest: Dictionary = OpenSky.FORTY_FOURTH_QUESTS.get(quest_id, {})
		check(not quest.is_empty(), "open-sky forty_fourth exists: " + quest_id)
		if quest.is_empty():
			continue
		check(quest.giver == expect[0] and quest.target == expect[1],
			"open-sky forty_fourth giver/target: " + quest_id)
		check(str(quest.get("after", "")) == expect[2],
			"open-sky forty_fourth chain prerequisite: " + quest_id)
		check(not os_targets.has(quest.target),
			"open-sky forty_fourth target once: " + str(quest.target))
		os_targets[quest.target] = quest_id
		check(quest.giver != quest.target,
			"open-sky forty_fourth giver != target: " + quest_id)
		# Plains +2 doors now visited thirteen times home-side,
		# windgrass +3 doors ten times.
		check(os_pairings[str(quest.giver) + "->" + str(quest.target)]
				== (13 if str(quest.giver).begins_with("plains-") else 10),
			"open-sky forty_fourth home-side revisit: " + quest_id)
		check(str(OpenSky.FORTY_THIRD_QUESTS[expect[2]].target) != str(quest.target),
			"open-sky forty_fourth not forty-third door again: " + quest_id)
		check(os_source_of(str(quest.giver)) != ""
			and os_source_of(str(quest.target)) != "",
			"open-sky forty_fourth giver/target are residents: " + quest_id)
		check(Items.ITEMS.has(quest.material) and int(quest.count) > 0
			and int(quest.coins) > 0,
			"open-sky forty_fourth reward valid: " + quest_id)
		dialogue_checks(quest, "open-sky forty_fourth", quest_id)
	check(os_targets.size() == 9, "open-sky forty_fourth covers every resident")

	# --- Open-sky forty_fourth playthrough (pre-forty-fourth shape) ---
	var os_flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var os_keys: Array = os_flags.keys()
	for source in OpenSky.VOICE_BY_SOURCE:
		os_flags.testimonies.append(OpenSky.voice_for(source))
	for quest_id in OPEN_SKY_FORTY_FOURTH:
		check(OpenSky.forty_fourth_state(os_flags, quest_id) == "locked",
			"open-sky forty_fourth chain-locked at start: " + quest_id)
		var giver: String = OPEN_SKY_FORTY_FOURTH[quest_id][0]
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
		os_flags.chests.append(OpenSky.forty_third_done_key(
			OpenSky.forty_third_quest_of_giver(giver)))
	for quest_id in OPEN_SKY_FORTY_FOURTH:
		var quest: Dictionary = OpenSky.FORTY_FOURTH_QUESTS[quest_id]
		var giver_source := os_source_of(str(quest.giver))
		var target_source := os_source_of(str(quest.target))
		check(OpenSky.forty_fourth_state(os_flags, quest_id) == "offer",
			"open-sky forty_fourth offer: " + quest_id)
		var accept: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(accept.changed and str(accept.line).contains(str(quest.name)),
			"open-sky forty_fourth accept names errand: " + quest_id)
		check(OpenSky.forty_fourth_state(os_flags, quest_id) == "seeking",
			"open-sky forty_fourth seeking: " + quest_id)
		var remind: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(not remind.changed and str(remind.line).contains(str(quest.remind)),
			"open-sky forty_fourth remind: " + quest_id)
		var met: Dictionary = OpenSky.converse(os_flags, target_source)
		check(met.changed and str(met.line).contains(str(quest.target_line)),
			"open-sky forty_fourth target reply: " + quest_id)
		check(OpenSky.forty_fourth_state(os_flags, quest_id) == "ready",
			"open-sky forty_fourth ready: " + quest_id)
		var coins_before: int = os_flags.coins
		var done: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(done.changed
			and OpenSky.forty_fourth_state(os_flags, quest_id) == "complete",
			"open-sky forty_fourth complete on return: " + quest_id)
		check(os_flags.coins == coins_before + int(quest.coins),
			"open-sky forty_fourth coins once: " + quest_id)
		check(OpenSky.forty_fourth_state(os_flags, quest_id) == "complete"
			and os_flags.coins == coins_before + int(quest.coins),
			"open-sky forty_fourth exactly-once: " + quest_id)
	# Again-talk once the forty-fourth is complete repeats
	# the done line only, no reward twice.
	var os_coins_done: int = os_flags.coins
	var os_again: Dictionary = OpenSky.converse(os_flags,
		os_source_of("plains-poppy"))
	check(not os_again.changed and os_flags.coins == os_coins_done
		and str(os_again.line).contains(
			str(OpenSky.FORTY_FOURTH_QUESTS["poppy_supper_for_milestone_forty_fourth"].done)),
		"open-sky forty-fourth again-talk repeats done line only")
	check(os_flags.keys() == os_keys, "open-sky forty_fourth: no new save fields")
	for key in os_flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ch5os_"),
			"open-sky forty_fourth chests-only state: " + str(key))

	# --- Hinterland twenty-second structural: third visits continue ---
	check(Hinterland.TWENTY_SECOND.size() == 9, "9 hinterland twenty-second asks")
	var hl_rounds := [Hinterland.SECOND, Hinterland.THIRD,
		Hinterland.FOURTH, Hinterland.FIFTH, Hinterland.SIXTH,
		Hinterland.SEVENTH, Hinterland.EIGHTH, Hinterland.NINTH]
	# Rounds 2-9: every giver visited every other door once.
	for room in Hinterland.RESIDENTS:
		var visited := {}
		for round_quests in hl_rounds:
			visited[str(round_quests[room].target)] = true
		check(visited.size() == 8,
			"hinterland rounds 2-9 door-to-door complete: " + room)
	var hl_targets := {}
	for room in HINTERLAND_TWENTY_SECOND:
		var quest: Dictionary = Hinterland.TWENTY_SECOND.get(room, {})
		check(not quest.is_empty(), "hinterland twenty-second exists: " + room)
		if quest.is_empty():
			continue
		check(quest.target == HINTERLAND_TWENTY_SECOND[room],
			"hinterland twenty-second target: " + room)
		check(not hl_targets.has(quest.target),
			"hinterland twenty-second target once: " + str(quest.target))
		hl_targets[quest.target] = room
		check(quest.target != room,
			"hinterland twenty-second giver != target: " + room)
		check(quest.target == Hinterland.FOURTEENTH[room].target,
			"hinterland twenty-second returns to fourteenth-ask door: " + room)
		check(quest.target != Hinterland.TWENTY_FIRST[room].target,
			"hinterland twenty-second not twenty-first door again: " + room)
		check(Items.ITEMS.has(quest.material) and int(quest.count) > 0
			and int(quest.coins) > 0,
			"hinterland twenty-second reward valid: " + room)
		dialogue_checks(quest, "hinterland twenty-second", room)
	check(hl_targets.size() == 9, "hinterland twenty-second covers every resident")

	# --- Hinterland twenty-second playthrough (pre-twenty-second save shape) ---
	var hl_flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var hl_keys: Array = hl_flags.keys()
	for room in Hinterland.RESIDENTS:
		hl_flags.testimonies.append(Hinterland.voice_id(room))
		check(Hinterland.twenty_second_state(hl_flags, room) == "locked",
			"hinterland twenty-second chain-locked at start: " + room)
		hl_flags.chests.append(Hinterland.resolved(room))
		hl_flags.chests.append(Hinterland.second_done(room))
		hl_flags.chests.append(Hinterland.third_done(room))
		hl_flags.chests.append(Hinterland.fourth_done(room))
		hl_flags.chests.append(Hinterland.fifth_done(room))
		hl_flags.chests.append(Hinterland.sixth_done(room))
		hl_flags.chests.append(Hinterland.seventh_done(room))
		hl_flags.chests.append(Hinterland.eighth_done(room))
		hl_flags.chests.append(Hinterland.ninth_done(room))
		hl_flags.chests.append(Hinterland.tenth_done(room))
		hl_flags.chests.append(Hinterland.eleventh_done(room))
		hl_flags.chests.append(Hinterland.twelfth_done(room))
		hl_flags.chests.append(Hinterland.thirteenth_done(room))
		hl_flags.chests.append(Hinterland.fourteenth_done(room))
		hl_flags.chests.append(Hinterland.fifteenth_done(room))
		hl_flags.chests.append(Hinterland.sixteenth_done(room))
		hl_flags.chests.append(Hinterland.seventeenth_done(room))
		hl_flags.chests.append(Hinterland.eighteenth_done(room))
		hl_flags.chests.append(Hinterland.nineteenth_done(room))
		hl_flags.chests.append(Hinterland.twentieth_done(room))
		hl_flags.chests.append(Hinterland.twenty_first_done(room))
	var game := HinterlandGame.new(hl_flags)
	for room in HINTERLAND_TWENTY_SECOND:
		var quest: Dictionary = Hinterland.TWENTY_SECOND[room]
		check(Hinterland.twenty_second_state(hl_flags, room) == "offer",
			"hinterland twenty-second offer: " + room)
		check(Hinterland.converse(game, room)
			and game.spoken.contains(str(quest.title)),
			"hinterland twenty-second accept names errand: " + room)
		check(Hinterland.twenty_second_state(hl_flags, room) == "seeking",
			"hinterland twenty-second seeking: " + room)
		check(Hinterland.converse(game, room)
			and game.spoken.contains(str(quest.remind)),
			"hinterland twenty-second remind: " + room)
		check(Hinterland.converse(game, str(quest.target))
			and game.spoken.contains(str(quest.target_line)),
			"hinterland twenty-second target reply: " + room)
		check(Hinterland.twenty_second_state(hl_flags, room) == "ready",
			"hinterland twenty-second ready: " + room)
		var coins_before: int = hl_flags.coins
		check(Hinterland.converse(game, room)
			and Hinterland.twenty_second_state(hl_flags, room) == "complete",
			"hinterland twenty-second complete on return: " + room)
		check(hl_flags.coins == coins_before + int(quest.coins),
			"hinterland twenty-second coins once: " + room)
		check(Hinterland.converse(game, room)
			and hl_flags.coins == coins_before + int(quest.coins)
			and game.spoken.contains(str(quest.done)),
			"hinterland twenty-second exactly-once, done line: " + room)
	check(hl_flags.keys() == hl_keys, "hinterland twenty-second: no new save fields")
	for key in hl_flags.chests:
		check(typeof(key) == TYPE_STRING,
			"hinterland twenty-second chests-only state: " + str(key))

	# --- Journal registration ---
	var totals: Dictionary = Waymarks.summary({})
	check(totals.total == 1381,
		"journal total 1381 (1363 -> 1381), got %d" % totals.total)
	var os_rows := 0
	var hl_rows := 0
	for row in Waymarks.entries({}):
		if row.family == "open_sky":
			os_rows += 1
		if row.family == "hinterland":
			hl_rows += 1
	check(os_rows == 396, "journal open-sky rows 396, got %d" % os_rows)
	check(hl_rows == 198, "journal hinterland rows 198, got %d" % hl_rows)

	check(OpenSky.forty_fourth_state({}, "no_such_quest") == "",
		"open-sky forty_fourth unknown quest empty")
	check(Hinterland.twenty_second_state({"chests": []}, "no_such_room") == "",
		"hinterland twenty-second unknown room empty")
	check(not OpenSky.converse({}, "camp_cook").changed,
		"open-sky forty_fourth malformed no-op")
	print("wave66_opensky44_hinterland22_asks_smoke: %d checks, %d failures"
		% [checks, failures])
	quit(1 if failures > 0 else 0)
