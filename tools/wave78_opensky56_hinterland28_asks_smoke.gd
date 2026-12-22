extends SceneTree
## Wave 78: open-sky fifty-sixth asks (9, home-side ring
## next offset +2 plains / +3 windgrass, none repeats the
## giver's fifty-fifth door, targets once) + hinterland
## twenty-eighth asks (9, third visits continue: each
## giver moves to the door their twentieth ask visited,
## none repeats the twenty-eighth, targets once).
## Open-sky 495 -> 504, hinterland 243 -> 252,
## journal/chain 1525 -> 1543. State only in flags.chests
## string keys (ch5os_ask56_/ch2hr_ask28_ etc): no
## save-format change, no mystery answered.
## Run: godot --headless --path . --script res://tools/wave78_opensky56_hinterland28_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const OpenSky = preload("res://scripts/ch5_open_sky_neighbours.gd")
const Hinterland = preload("res://scripts/hinterland_residents.gd")
const Waymarks = preload("res://scripts/journal_waymarks.gd")
var checks := 0
var failures := 0

const OPEN_SKY_FIFTY_SIXTH := {
	"poppy_supper_for_milestone_fifty_sixth": ["plains-poppy", "plains-marlowe", "poppy_supper_for_lookout_fifty_fifth"],
	"hollis_weather_for_bridgehead_fifty_sixth": ["plains-hollis", "plains-willa", "hollis_weather_for_milestone_fifty_fifth"],
	"marlowe_kind_miles_for_camp_fifty_sixth": ["plains-marlowe", "plains-poppy", "marlowe_kind_miles_for_bridgehead_fifty_fifth"],
	"willa_standard_for_lookout_fifty_sixth": ["plains-willa", "plains-hollis", "willa_standard_for_camp_fifty_fifth"],
	"otto_strap_for_kettle_fifty_sixth": ["windgrass-otto", "windgrass-mabel", "otto_strap_for_note_board_fifty_fifth"],
	"nessa_line_for_streamers_fifty_sixth": ["windgrass-nessa", "windgrass-sorrel", "nessa_line_for_kettle_fifty_fifth"],
	"ivo_note_for_courier_station_fifty_sixth": ["windgrass-ivo", "windgrass-otto", "ivo_note_for_streamers_fifty_fifth"],
	"mabel_tea_for_signal_tower_fifty_sixth": ["windgrass-mabel", "windgrass-nessa", "mabel_tea_for_courier_station_fifty_fifth"],
	"sorrel_ribbon_for_note_board_fifty_sixth": ["windgrass-sorrel", "windgrass-ivo", "sorrel_ribbon_for_signal_tower_fifty_fifth"],
}
const HINTERLAND_TWENTY_EIGHTH := {
	"bramble_cabin": "starweft_lens",
	"clover_pavilion": "shellsong_vault",
	"oldroot_shrine": "bramble_cabin",
	"aether_windhouse": "clover_pavilion",
	"starweft_lens": "aether_windhouse",
	"nimbus_camp": "oldroot_shrine",
	"moonreed_hut": "nimbus_camp",
	"shellsong_vault": "tideglass_lodge",
	"tideglass_lodge": "moonreed_hut",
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
		push_error("WAVE78_FAIL " + label)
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
	# --- Open-sky fifty-sixth structural ---
	check(OpenSky.FIFTY_SIXTH_QUESTS.size() == 9, "9 open-sky fifty-sixth asks")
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
		OpenSky.FORTY_FOURTH_QUESTS,
		OpenSky.FORTY_FIFTH_QUESTS,
		OpenSky.FORTY_SIXTH_QUESTS,
		OpenSky.FORTY_SEVENTH_QUESTS,
		OpenSky.FORTY_EIGHTH_QUESTS,
		OpenSky.FORTY_NINTH_QUESTS,
		OpenSky.FIFTIETH_QUESTS,
		OpenSky.FIFTY_FIRST_QUESTS,
		OpenSky.FIFTY_SECOND_QUESTS,
		OpenSky.FIFTY_THIRD_QUESTS,
		OpenSky.FIFTY_FOURTH_QUESTS,
		OpenSky.FIFTY_FIFTH_QUESTS,
		OpenSky.FIFTY_SIXTH_QUESTS]

	var os_total := 0
	var os_pairings := {}
	for round_quests in os_rounds:
		os_total += round_quests.size()
		for quest_id in round_quests:
			var q: Dictionary = round_quests[quest_id]
			var pairing := str(q.giver) + "->" + str(q.target)
			os_pairings[pairing] = int(os_pairings.get(pairing, 0)) + 1
	check(os_total == 504, "504 open-sky errands (495 -> 504), got %d" % os_total)
	# Every possible door was visited long ago (72 pairings);
	# fifty-sixth is a home-side revisit round.
	check(os_pairings.size() == 72,
		"72 open-sky pairings all visited, got %d" % os_pairings.size())
	var os_targets := {}
	for quest_id in OPEN_SKY_FIFTY_SIXTH:
		var expect: Array = OPEN_SKY_FIFTY_SIXTH[quest_id]
		var quest: Dictionary = OpenSky.FIFTY_SIXTH_QUESTS.get(quest_id, {})
		check(not quest.is_empty(), "open-sky fifty-sixth exists: " + quest_id)
		if quest.is_empty():
			continue
		check(quest.giver == expect[0] and quest.target == expect[1],
			"open-sky fifty-sixth giver/target: " + quest_id)
		check(str(quest.get("after", "")) == expect[2],
			"open-sky fifty-sixth chain prerequisite: " + quest_id)
		check(not os_targets.has(quest.target),
			"open-sky fifty-sixth target once: " + str(quest.target))
		os_targets[quest.target] = quest_id
		check(quest.giver != quest.target,
			"open-sky fifty-sixth giver != target: " + quest_id)
		# Plains +2 doors now visited seventeen times home-side,
		# windgrass +3 doors thirteen times.
		check(os_pairings[str(quest.giver) + "->" + str(quest.target)]
				== (17 if str(quest.giver).begins_with("plains-") else 13),
			"open-sky fifty-sixth home-side revisit: " + quest_id)
		check(str(OpenSky.FIFTY_FIFTH_QUESTS[expect[2]].target) != str(quest.target),
			"open-sky fifty-sixth not fifty-fifth door again: " + quest_id)
		check(os_source_of(str(quest.giver)) != ""
			and os_source_of(str(quest.target)) != "",
			"open-sky fifty-sixth giver/target are residents: " + quest_id)
		check(Items.ITEMS.has(quest.material) and int(quest.count) > 0
			and int(quest.coins) > 0,
			"open-sky fifty-sixth reward valid: " + quest_id)
		dialogue_checks(quest, "open-sky fifty-sixth", quest_id)
	check(os_targets.size() == 9, "open-sky fifty-sixth covers every resident")

	# --- Open-sky fifty-sixth playthrough (pre-fifty-sixth shape) ---
	var os_flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var os_keys: Array = os_flags.keys()
	for source in OpenSky.VOICE_BY_SOURCE:
		os_flags.testimonies.append(OpenSky.voice_for(source))
	for quest_id in OPEN_SKY_FIFTY_SIXTH:
		check(OpenSky.fifty_sixth_state(os_flags, quest_id) == "locked",
			"open-sky fifty-sixth chain-locked at start: " + quest_id)
		var giver: String = OPEN_SKY_FIFTY_SIXTH[quest_id][0]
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
		os_flags.chests.append(OpenSky.forty_fourth_done_key(
			OpenSky.forty_fourth_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.forty_fifth_done_key(
			OpenSky.forty_fifth_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.forty_sixth_done_key(
			OpenSky.forty_sixth_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.forty_seventh_done_key(
			OpenSky.forty_seventh_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.forty_eighth_done_key(
			OpenSky.forty_eighth_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.forty_ninth_done_key(
			OpenSky.forty_ninth_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.fiftieth_done_key(
			OpenSky.fiftieth_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.fifty_first_done_key(
			OpenSky.fifty_first_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.fifty_second_done_key(
			OpenSky.fifty_second_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.fifty_third_done_key(
			OpenSky.fifty_third_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.fifty_fourth_done_key(
			OpenSky.fifty_fourth_quest_of_giver(giver)))
		os_flags.chests.append(OpenSky.fifty_fifth_done_key(
			OpenSky.fifty_fifth_quest_of_giver(giver)))
	for quest_id in OPEN_SKY_FIFTY_SIXTH:
		var quest: Dictionary = OpenSky.FIFTY_SIXTH_QUESTS[quest_id]
		var giver_source := os_source_of(str(quest.giver))
		var target_source := os_source_of(str(quest.target))
		check(OpenSky.fifty_sixth_state(os_flags, quest_id) == "offer",
			"open-sky fifty-sixth offer: " + quest_id)
		var accept: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(accept.changed and str(accept.line).contains(str(quest.name)),
			"open-sky fifty-sixth accept names errand: " + quest_id)
		check(OpenSky.fifty_sixth_state(os_flags, quest_id) == "seeking",
			"open-sky fifty-sixth seeking: " + quest_id)
		var remind: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(not remind.changed and str(remind.line).contains(str(quest.remind)),
			"open-sky fifty-sixth remind: " + quest_id)
		var met: Dictionary = OpenSky.converse(os_flags, target_source)
		check(met.changed and str(met.line).contains(str(quest.target_line)),
			"open-sky fifty-sixth target reply: " + quest_id)
		check(OpenSky.fifty_sixth_state(os_flags, quest_id) == "ready",
			"open-sky fifty-sixth ready: " + quest_id)
		var coins_before: int = os_flags.coins
		var done: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(done.changed
			and OpenSky.fifty_sixth_state(os_flags, quest_id) == "complete",
			"open-sky fifty-sixth complete on return: " + quest_id)
		check(os_flags.coins == coins_before + int(quest.coins),
			"open-sky fifty-sixth coins once: " + quest_id)
		check(OpenSky.fifty_sixth_state(os_flags, quest_id) == "complete"
			and os_flags.coins == coins_before + int(quest.coins),
			"open-sky fifty-sixth exactly-once: " + quest_id)
	# Again-talk once the fifty-sixth is complete: repeats
	# the done line only, no reward twice.
	var os_coins_done: int = os_flags.coins
	var os_again: Dictionary = OpenSky.converse(os_flags,
		os_source_of("plains-poppy"))
	check(not os_again.changed and os_flags.coins == os_coins_done
		and str(os_again.line).contains(
			str(OpenSky.FIFTY_SIXTH_QUESTS["poppy_supper_for_milestone_fifty_sixth"].done)),
		"open-sky fifty-sixth again-talk repeats done line only")
	check(os_flags.keys() == os_keys, "open-sky fifty-sixth: no new save fields")
	for key in os_flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ch5os_"),
			"open-sky fifty-sixth chests-only state: " + str(key))

	# --- Hinterland twenty-eighth structural: third visits continue ---
	check(Hinterland.TWENTY_EIGHTH.size() == 9, "9 hinterland twenty-eighth asks")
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
	for room in HINTERLAND_TWENTY_EIGHTH:
		var quest: Dictionary = Hinterland.TWENTY_EIGHTH.get(room, {})
		check(not quest.is_empty(), "hinterland twenty-eighth exists: " + room)
		if quest.is_empty():
			continue
		check(quest.target == HINTERLAND_TWENTY_EIGHTH[room],
			"hinterland twenty-eighth target: " + room)
		check(not hl_targets.has(quest.target),
			"hinterland twenty-eighth target once: " + str(quest.target))
		hl_targets[quest.target] = room
		check(quest.target != room,
			"hinterland twenty-eighth giver != target: " + room)
		check(quest.target == Hinterland.TWENTIETH[room].target,
			"hinterland twenty-eighth returns to twentieth-ask door: " + room)
		check(quest.target != Hinterland.TWENTY_SEVENTH[room].target,
			"hinterland twenty-eighth not twenty-seventh door again: " + room)
		check(Items.ITEMS.has(quest.material) and int(quest.count) > 0
			and int(quest.coins) > 0,
			"hinterland twenty-eighth reward valid: " + room)
		dialogue_checks(quest, "hinterland twenty-eighth", room)
	check(hl_targets.size() == 9, "hinterland twenty-eighth covers every resident")

	# --- Hinterland twenty-eighth playthrough (pre-twenty-eighth save shape) ---
	var hl_flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var hl_keys: Array = hl_flags.keys()
	for room in Hinterland.RESIDENTS:
		hl_flags.testimonies.append(Hinterland.voice_id(room))
		check(Hinterland.twenty_eighth_state(hl_flags, room) == "locked",
			"hinterland twenty-eighth chain-locked at start: " + room)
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
		hl_flags.chests.append(Hinterland.twenty_second_done(room))
		hl_flags.chests.append(Hinterland.twenty_third_done(room))
		hl_flags.chests.append(Hinterland.twenty_fourth_done(room))
		hl_flags.chests.append(Hinterland.twenty_fifth_done(room))
		hl_flags.chests.append(Hinterland.twenty_sixth_done(room))
		hl_flags.chests.append(Hinterland.twenty_seventh_done(room))
	var game := HinterlandGame.new(hl_flags)
	for room in HINTERLAND_TWENTY_EIGHTH:
		var quest: Dictionary = Hinterland.TWENTY_EIGHTH[room]
		check(Hinterland.twenty_eighth_state(hl_flags, room) == "offer",
			"hinterland twenty-eighth offer: " + room)
		check(Hinterland.converse(game, room)
			and game.spoken.contains(str(quest.title)),
			"hinterland twenty-eighth accept names errand: " + room)
		check(Hinterland.twenty_eighth_state(hl_flags, room) == "seeking",
			"hinterland twenty-eighth seeking: " + room)
		check(Hinterland.converse(game, room)
			and game.spoken.contains(str(quest.remind)),
			"hinterland twenty-eighth remind: " + room)
		check(Hinterland.converse(game, str(quest.target))
			and game.spoken.contains(str(quest.target_line)),
			"hinterland twenty-eighth target reply: " + room)
		check(Hinterland.twenty_eighth_state(hl_flags, room) == "ready",
			"hinterland twenty-eighth ready: " + room)
		var coins_before: int = hl_flags.coins
		check(Hinterland.converse(game, room)
			and Hinterland.twenty_eighth_state(hl_flags, room) == "complete",
			"hinterland twenty-eighth complete on return: " + room)
		check(hl_flags.coins == coins_before + int(quest.coins),
			"hinterland twenty-eighth coins once: " + room)
		check(Hinterland.converse(game, room)
			and hl_flags.coins == coins_before + int(quest.coins)
			and game.spoken.contains(str(quest.done)),
			"hinterland twenty-eighth exactly-once, done line: " + room)
	check(hl_flags.keys() == hl_keys, "hinterland twenty-eighth: no new save fields")
	for key in hl_flags.chests:
		check(typeof(key) == TYPE_STRING,
			"hinterland twenty-eighth chests-only state: " + str(key))

	# --- Journal registration ---
	var totals: Dictionary = Waymarks.summary({})
	check(totals.total == 1543,
		"journal total 1543 (1525 -> 1543), got %d" % totals.total)
	var os_rows := 0
	var hl_rows := 0
	for row in Waymarks.entries({}):
		if row.family == "open_sky":
			os_rows += 1
		if row.family == "hinterland":
			hl_rows += 1
	check(os_rows == 504, "journal open-sky rows 504, got %d" % os_rows)
	check(hl_rows == 252, "journal hinterland rows 252, got %d" % hl_rows)

	check(OpenSky.fifty_sixth_state({}, "no_such_quest") == "",
		"open-sky fifty-sixth unknown quest empty")
	check(Hinterland.twenty_eighth_state({"chests": []}, "no_such_room") == "",
		"hinterland twenty-eighth unknown room empty")
	check(not OpenSky.converse({}, "camp_cook").changed,
		"open-sky fifty-sixth malformed no-op")
	print("wave78_opensky56_hinterland28_asks_smoke: %d checks, %d failures"
		% [checks, failures])
	quit(1 if failures > 0 else 0)
