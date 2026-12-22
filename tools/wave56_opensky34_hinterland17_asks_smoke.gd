extends SceneTree
## Wave 56: open-sky thirty-fourth asks (9, home-side
## ring next offset +1 plains/+1 windgrass, none repeats
## the giver's thirty-third door, targets once) + hinterland
## seventeenth asks (9, second visits continue: each giver
## moves to the door their ninth ask first sent you to,
## none repeats the sixteenth, targets once). Open-sky
## 297 -> 306, hinterland 144 -> 153, journal/chain
## 1228 -> 1246. State only in flags.chests string keys
## (ch5os_ask34_/ch2hr_ask17_ etc): no save-format change,
## no mystery answered.
## Run: godot --headless --path . --script res://tools/wave56_opensky34_hinterland17_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const OpenSky = preload("res://scripts/ch5_open_sky_neighbours.gd")
const Hinterland = preload("res://scripts/hinterland_residents.gd")
const Waymarks = preload("res://scripts/journal_waymarks.gd")
var checks := 0
var failures := 0

const OPEN_SKY_THIRTY_FOURTH := {
	"poppy_supper_for_lookout_thirty_fourth": ["plains-poppy", "plains-hollis", "poppy_supper_for_bridgehead_thirty_third"],
	"hollis_weather_for_milestone_thirty_fourth": ["plains-hollis", "plains-marlowe", "hollis_weather_for_camp_thirty_third"],
	"marlowe_kind_miles_for_bridgehead_thirty_fourth": ["plains-marlowe", "plains-willa", "marlowe_kind_miles_for_lookout_thirty_third"],
	"willa_standard_for_camp_thirty_fourth": ["plains-willa", "plains-poppy", "willa_standard_for_milestone_thirty_third"],
	"otto_strap_for_signal_tower_thirty_fourth": ["windgrass-otto", "windgrass-nessa", "otto_strap_for_streamers_thirty_third"],
	"nessa_line_for_note_board_thirty_fourth": ["windgrass-nessa", "windgrass-ivo", "nessa_line_for_courier_station_thirty_third"],
	"ivo_note_for_kettle_thirty_fourth": ["windgrass-ivo", "windgrass-mabel", "ivo_note_for_signal_tower_thirty_third"],
	"mabel_tea_for_streamers_thirty_fourth": ["windgrass-mabel", "windgrass-sorrel", "mabel_tea_for_note_board_thirty_third"],
	"sorrel_ribbon_for_courier_station_thirty_fourth": ["windgrass-sorrel", "windgrass-otto", "sorrel_ribbon_for_kettle_thirty_third"],
}
const HINTERLAND_SEVENTEENTH := {
	"bramble_cabin": "tideglass_lodge",
	"clover_pavilion": "oldroot_shrine",
	"oldroot_shrine": "moonreed_hut",
	"aether_windhouse": "starweft_lens",
	"starweft_lens": "nimbus_camp",
	"nimbus_camp": "aether_windhouse",
	"moonreed_hut": "bramble_cabin",
	"shellsong_vault": "clover_pavilion",
	"tideglass_lodge": "shellsong_vault",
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
		push_error("WAVE56_FAIL " + label)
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
	# --- Open-sky thirty-fourth structural ---
	check(OpenSky.THIRTY_FOURTH_QUESTS.size() == 9, "9 open-sky thirty-fourth asks")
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
		OpenSky.THIRTY_FOURTH_QUESTS]
	var os_total := 0
	var os_pairings := {}
	for round_quests in os_rounds:
		os_total += round_quests.size()
		for quest_id in round_quests:
			var q: Dictionary = round_quests[quest_id]
			var pairing := str(q.giver) + "->" + str(q.target)
			os_pairings[pairing] = int(os_pairings.get(pairing, 0)) + 1
	check(os_total == 306, "306 open-sky errands (297 -> 306), got %d" % os_total)
	# Every possible door was visited long ago (72 pairings);
	# thirty-fourth is a home-side revisit round.
	check(os_pairings.size() == 72,
		"72 open-sky pairings all visited, got %d" % os_pairings.size())
	var os_targets := {}
	for quest_id in OPEN_SKY_THIRTY_FOURTH:
		var expect: Array = OPEN_SKY_THIRTY_FOURTH[quest_id]
		var quest: Dictionary = OpenSky.THIRTY_FOURTH_QUESTS.get(quest_id, {})
		check(not quest.is_empty(), "open-sky thirty-fourth exists: " + quest_id)
		if quest.is_empty():
			continue
		check(quest.giver == expect[0] and quest.target == expect[1],
			"open-sky thirty-fourth giver/target: " + quest_id)
		check(str(quest.get("after", "")) == expect[2],
			"open-sky thirty-fourth chain prerequisite: " + quest_id)
		check(not os_targets.has(quest.target),
			"open-sky thirty-fourth target once: " + str(quest.target))
		os_targets[quest.target] = quest_id
		check(quest.giver != quest.target,
			"open-sky thirty-fourth giver != target: " + quest_id)
		# Plains +1 doors now visited ten times home-side,
		# windgrass +1 doors eight times.
		check(os_pairings[str(quest.giver) + "->" + str(quest.target)]
				== (10 if str(quest.giver).begins_with("plains-") else 8),
			"open-sky thirty-fourth home-side revisit: " + quest_id)
		check(str(OpenSky.THIRTY_THIRD_QUESTS[expect[2]].target) != str(quest.target),
			"open-sky thirty-fourth not thirty-third door again: " + quest_id)
		check(os_source_of(str(quest.giver)) != ""
			and os_source_of(str(quest.target)) != "",
			"open-sky thirty-fourth giver/target are residents: " + quest_id)
		check(Items.ITEMS.has(quest.material) and int(quest.count) > 0
			and int(quest.coins) > 0,
			"open-sky thirty-fourth reward valid: " + quest_id)
		dialogue_checks(quest, "open-sky thirty-fourth", quest_id)
	check(os_targets.size() == 9, "open-sky thirty-fourth covers every resident")

	# --- Open-sky thirty-fourth playthrough (pre-thirty-fourth shape) ---
	var os_flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var os_keys: Array = os_flags.keys()
	for source in OpenSky.VOICE_BY_SOURCE:
		os_flags.testimonies.append(OpenSky.voice_for(source))
	for quest_id in OPEN_SKY_THIRTY_FOURTH:
		check(OpenSky.thirty_fourth_state(os_flags, quest_id) == "locked",
			"open-sky thirty-fourth chain-locked at start: " + quest_id)
		var giver: String = OPEN_SKY_THIRTY_FOURTH[quest_id][0]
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
	for quest_id in OPEN_SKY_THIRTY_FOURTH:
		var quest: Dictionary = OpenSky.THIRTY_FOURTH_QUESTS[quest_id]
		var giver_source := os_source_of(str(quest.giver))
		var target_source := os_source_of(str(quest.target))
		check(OpenSky.thirty_fourth_state(os_flags, quest_id) == "offer",
			"open-sky thirty-fourth offer: " + quest_id)
		var accept: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(accept.changed and str(accept.line).contains(str(quest.name)),
			"open-sky thirty-fourth accept names errand: " + quest_id)
		check(OpenSky.thirty_fourth_state(os_flags, quest_id) == "seeking",
			"open-sky thirty-fourth seeking: " + quest_id)
		var remind: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(not remind.changed and str(remind.line).contains(str(quest.remind)),
			"open-sky thirty-fourth remind: " + quest_id)
		var met: Dictionary = OpenSky.converse(os_flags, target_source)
		check(met.changed and str(met.line).contains(str(quest.target_line)),
			"open-sky thirty-fourth target reply: " + quest_id)
		check(OpenSky.thirty_fourth_state(os_flags, quest_id) == "ready",
			"open-sky thirty-fourth ready: " + quest_id)
		var coins_before: int = os_flags.coins
		var done: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(done.changed
			and OpenSky.thirty_fourth_state(os_flags, quest_id) == "complete",
			"open-sky thirty-fourth complete on return: " + quest_id)
		check(os_flags.coins == coins_before + int(quest.coins),
			"open-sky thirty-fourth coins once: " + quest_id)
		check(OpenSky.thirty_fourth_state(os_flags, quest_id) == "complete"
			and os_flags.coins == coins_before + int(quest.coins),
			"open-sky thirty-fourth exactly-once: " + quest_id)
	# Again-talk once the thirty-fourth is complete opens the
	# thirty-fifth (wave 57), no reward twice.
	var os_coins_done: int = os_flags.coins
	var os_again: Dictionary = OpenSky.converse(os_flags,
		os_source_of("plains-poppy"))
	check(os_again.changed and os_flags.coins == os_coins_done
		and str(os_again.line).contains(
			str(OpenSky.THIRTY_FIFTH_QUESTS["poppy_supper_for_milestone_thirty_fifth"].name)),
		"open-sky again-talk opens thirty-fifth, no reward twice")
	check(os_flags.keys() == os_keys, "open-sky thirty-fourth: no new save fields")
	for key in os_flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ch5os_"),
			"open-sky thirty-fourth chests-only state: " + str(key))

	# --- Hinterland seventeenth structural: second visits continue ---
	check(Hinterland.SEVENTEENTH.size() == 9, "9 hinterland seventeenth asks")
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
	for room in HINTERLAND_SEVENTEENTH:
		var quest: Dictionary = Hinterland.SEVENTEENTH.get(room, {})
		check(not quest.is_empty(), "hinterland seventeenth exists: " + room)
		if quest.is_empty():
			continue
		check(quest.target == HINTERLAND_SEVENTEENTH[room],
			"hinterland seventeenth target: " + room)
		check(not hl_targets.has(quest.target),
			"hinterland seventeenth target once: " + str(quest.target))
		hl_targets[quest.target] = room
		check(quest.target != room,
			"hinterland seventeenth giver != target: " + room)
		check(quest.target == Hinterland.NINTH[room].target,
			"hinterland seventeenth returns to ninth-ask door: " + room)
		check(quest.target != Hinterland.SIXTEENTH[room].target,
			"hinterland seventeenth not sixteenth door again: " + room)
		check(Items.ITEMS.has(quest.material) and int(quest.count) > 0
			and int(quest.coins) > 0,
			"hinterland seventeenth reward valid: " + room)
		dialogue_checks(quest, "hinterland seventeenth", room)
	check(hl_targets.size() == 9, "hinterland seventeenth covers every resident")

	# --- Hinterland seventeenth playthrough (pre-seventeenth save shape) ---
	var hl_flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var hl_keys: Array = hl_flags.keys()
	for room in Hinterland.RESIDENTS:
		hl_flags.testimonies.append(Hinterland.voice_id(room))
		check(Hinterland.seventeenth_state(hl_flags, room) == "locked",
			"hinterland seventeenth chain-locked at start: " + room)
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
	var game := HinterlandGame.new(hl_flags)
	for room in HINTERLAND_SEVENTEENTH:
		var quest: Dictionary = Hinterland.SEVENTEENTH[room]
		check(Hinterland.seventeenth_state(hl_flags, room) == "offer",
			"hinterland seventeenth offer: " + room)
		check(Hinterland.converse(game, room)
			and game.spoken.contains(str(quest.title)),
			"hinterland seventeenth accept names errand: " + room)
		check(Hinterland.seventeenth_state(hl_flags, room) == "seeking",
			"hinterland seventeenth seeking: " + room)
		check(Hinterland.converse(game, room)
			and game.spoken.contains(str(quest.remind)),
			"hinterland seventeenth remind: " + room)
		check(Hinterland.converse(game, str(quest.target))
			and game.spoken.contains(str(quest.target_line)),
			"hinterland seventeenth target reply: " + room)
		check(Hinterland.seventeenth_state(hl_flags, room) == "ready",
			"hinterland seventeenth ready: " + room)
		var coins_before: int = hl_flags.coins
		check(Hinterland.converse(game, room)
			and Hinterland.seventeenth_state(hl_flags, room) == "complete",
			"hinterland seventeenth complete on return: " + room)
		check(hl_flags.coins == coins_before + int(quest.coins),
			"hinterland seventeenth coins once: " + room)
		# No again-talk: it would accept the eighteenth ask
		# (wave 58) and shadow later target talks.
		check(hl_flags.coins == coins_before + int(quest.coins)
			and Hinterland.eighteenth_state(hl_flags, room) == "offer",
			"hinterland seventeenth exactly-once, eighteenth offered: " + room)
	check(hl_flags.keys() == hl_keys, "hinterland seventeenth: no new save fields")
	for key in hl_flags.chests:
		check(typeof(key) == TYPE_STRING,
			"hinterland seventeenth chests-only state: " + str(key))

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

	check(OpenSky.thirty_fourth_state({}, "no_such_quest") == "",
		"open-sky thirty-fourth unknown quest empty")
	check(Hinterland.seventeenth_state({"chests": []}, "no_such_room") == "",
		"hinterland seventeenth unknown room empty")
	check(not OpenSky.converse({}, "camp_cook").changed,
		"open-sky thirty-fourth malformed no-op")
	print("wave56_opensky34_hinterland17_asks_smoke: %d checks, %d failures"
		% [checks, failures])
	quit(1 if failures > 0 else 0)
