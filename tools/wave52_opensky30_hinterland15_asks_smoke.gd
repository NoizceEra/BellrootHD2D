extends SceneTree
## Wave 52 Slice A: open-sky thirtieth asks (9, home-side
## ring next offset +3 plains/+1 windgrass, none repeats
## the giver's twenty-ninth door, targets once) + hinterland
## fifteenth asks (9, second visits continue: each giver
## moves to the door their seventh ask first sent you to,
## none repeats the fifteenth, targets once). Open-sky
## 261 -> 270, hinterland 126 -> 135, journal/chain
## 1174 -> 1192. State only in flags.chests string keys
## (ch5os_ask30_/ch2hr_ask15_ etc): no save-format change,
## no mystery answered.
## Run: godot --headless --path . --script res://tools/wave52_opensky30_hinterland15_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const OpenSky = preload("res://scripts/ch5_open_sky_neighbours.gd")
const Hinterland = preload("res://scripts/hinterland_residents.gd")
const Waymarks = preload("res://scripts/journal_waymarks.gd")
var checks := 0
var failures := 0

const OPEN_SKY_THIRTIETH := {
	"poppy_supper_for_bridgehead_thirtieth": ["plains-poppy", "plains-willa", "poppy_supper_for_milestone_twenty_ninth"],
	"hollis_weather_for_camp_thirtieth": ["plains-hollis", "plains-poppy", "hollis_weather_for_bridgehead_twenty_ninth"],
	"marlowe_kind_miles_for_lookout_thirtieth": ["plains-marlowe", "plains-hollis", "marlowe_kind_miles_for_camp_twenty_ninth"],
	"willa_standard_for_milestone_thirtieth": ["plains-willa", "plains-marlowe", "willa_standard_for_lookout_twenty_ninth"],
	"otto_strap_for_signal_tower_thirtieth": ["windgrass-otto", "windgrass-nessa", "otto_strap_for_streamers_twenty_ninth"],
	"nessa_line_for_note_board_thirtieth": ["windgrass-nessa", "windgrass-ivo", "nessa_line_for_courier_station_twenty_ninth"],
	"ivo_note_for_kettle_thirtieth": ["windgrass-ivo", "windgrass-mabel", "ivo_note_for_signal_tower_twenty_ninth"],
	"mabel_tea_for_streamers_thirtieth": ["windgrass-mabel", "windgrass-sorrel", "mabel_tea_for_note_board_twenty_ninth"],
	"sorrel_ribbon_for_courier_station_thirtieth": ["windgrass-sorrel", "windgrass-otto", "sorrel_ribbon_for_kettle_twenty_ninth"],
}
const HINTERLAND_FIFTEENTH := {
	"bramble_cabin": "nimbus_camp",
	"clover_pavilion": "moonreed_hut",
	"oldroot_shrine": "tideglass_lodge",
	"aether_windhouse": "bramble_cabin",
	"starweft_lens": "oldroot_shrine",
	"nimbus_camp": "clover_pavilion",
	"moonreed_hut": "shellsong_vault",
	"shellsong_vault": "aether_windhouse",
	"tideglass_lodge": "starweft_lens",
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
		push_error("WAVE52_FAIL " + label)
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
	# --- Open-sky thirtieth structural ---
	check(OpenSky.THIRTIETH_QUESTS.size() == 9, "9 open-sky thirtieth asks")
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
		OpenSky.THIRTIETH_QUESTS]
	var os_total := 0
	var os_pairings := {}
	for round_quests in os_rounds:
		os_total += round_quests.size()
		for quest_id in round_quests:
			var q: Dictionary = round_quests[quest_id]
			var pairing := str(q.giver) + "->" + str(q.target)
			os_pairings[pairing] = int(os_pairings.get(pairing, 0)) + 1
	check(os_total == 270, "270 open-sky errands (261 -> 270), got %d" % os_total)
	# Every possible door was visited long ago (72 pairings);
	# thirtieth is a home-side revisit round.
	check(os_pairings.size() == 72,
		"72 open-sky pairings all visited, got %d" % os_pairings.size())
	var os_targets := {}
	for quest_id in OPEN_SKY_THIRTIETH:
		var expect: Array = OPEN_SKY_THIRTIETH[quest_id]
		var quest: Dictionary = OpenSky.THIRTIETH_QUESTS.get(quest_id, {})
		check(not quest.is_empty(), "open-sky thirtieth exists: " + quest_id)
		if quest.is_empty():
			continue
		check(quest.giver == expect[0] and quest.target == expect[1],
			"open-sky thirtieth giver/target: " + quest_id)
		check(str(quest.get("after", "")) == expect[2],
			"open-sky thirtieth chain prerequisite: " + quest_id)
		check(not os_targets.has(quest.target),
			"open-sky thirtieth target once: " + str(quest.target))
		os_targets[quest.target] = quest_id
		check(quest.giver != quest.target,
			"open-sky thirtieth giver != target: " + quest_id)
		# Plains +3 doors now visited nine times home-side,
		# windgrass +1 doors seven times.
		check(os_pairings[str(quest.giver) + "->" + str(quest.target)]
				== (9 if str(quest.giver).begins_with("plains-") else 7),
			"open-sky thirtieth home-side revisit: " + quest_id)
		check(str(OpenSky.TWENTY_NINTH_QUESTS[expect[2]].target) != str(quest.target),
			"open-sky thirtieth not twenty-ninth door again: " + quest_id)
		check(os_source_of(str(quest.giver)) != ""
			and os_source_of(str(quest.target)) != "",
			"open-sky thirtieth giver/target are residents: " + quest_id)
		check(Items.ITEMS.has(quest.material) and int(quest.count) > 0
			and int(quest.coins) > 0,
			"open-sky thirtieth reward valid: " + quest_id)
		dialogue_checks(quest, "open-sky thirtieth", quest_id)
	check(os_targets.size() == 9, "open-sky thirtieth covers every resident")

	# --- Open-sky thirtieth playthrough (pre-thirtieth shape) ---
	var os_flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var os_keys: Array = os_flags.keys()
	for source in OpenSky.VOICE_BY_SOURCE:
		os_flags.testimonies.append(OpenSky.voice_for(source))
	for quest_id in OPEN_SKY_THIRTIETH:
		check(OpenSky.thirtieth_state(os_flags, quest_id) == "locked",
			"open-sky thirtieth chain-locked at start: " + quest_id)
		var giver: String = OPEN_SKY_THIRTIETH[quest_id][0]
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
	for quest_id in OPEN_SKY_THIRTIETH:
		var quest: Dictionary = OpenSky.THIRTIETH_QUESTS[quest_id]
		var giver_source := os_source_of(str(quest.giver))
		var target_source := os_source_of(str(quest.target))
		check(OpenSky.thirtieth_state(os_flags, quest_id) == "offer",
			"open-sky thirtieth offer: " + quest_id)
		var accept: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(accept.changed and str(accept.line).contains(str(quest.name)),
			"open-sky thirtieth accept names errand: " + quest_id)
		check(OpenSky.thirtieth_state(os_flags, quest_id) == "seeking",
			"open-sky thirtieth seeking: " + quest_id)
		var remind: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(not remind.changed and str(remind.line).contains(str(quest.remind)),
			"open-sky thirtieth remind: " + quest_id)
		var met: Dictionary = OpenSky.converse(os_flags, target_source)
		check(met.changed and str(met.line).contains(str(quest.target_line)),
			"open-sky thirtieth target reply: " + quest_id)
		check(OpenSky.thirtieth_state(os_flags, quest_id) == "ready",
			"open-sky thirtieth ready: " + quest_id)
		var coins_before: int = os_flags.coins
		var done: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(done.changed
			and OpenSky.thirtieth_state(os_flags, quest_id) == "complete",
			"open-sky thirtieth complete on return: " + quest_id)
		check(os_flags.coins == coins_before + int(quest.coins),
			"open-sky thirtieth coins once: " + quest_id)
		check(OpenSky.thirtieth_state(os_flags, quest_id) == "complete"
			and os_flags.coins == coins_before + int(quest.coins),
			"open-sky thirtieth exactly-once: " + quest_id)
	# Again-talk once the thirtieth is complete opens the
	# thirty-first (wave 53), no reward twice.
	var os_coins_done: int = os_flags.coins
	var os_again: Dictionary = OpenSky.converse(os_flags,
		os_source_of("plains-poppy"))
	check(os_again.changed and os_flags.coins == os_coins_done
		and str(os_again.line).contains(
			str(OpenSky.THIRTY_FIRST_QUESTS["poppy_supper_for_lookout_thirty_first"].name)),
		"open-sky again-talk opens thirty-first, no reward twice")
	check(os_flags.keys() == os_keys, "open-sky thirtieth: no new save fields")
	for key in os_flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ch5os_"),
			"open-sky thirtieth chests-only state: " + str(key))

	# --- Hinterland fifteenth structural: second visits continue ---
	check(Hinterland.FIFTEENTH.size() == 9, "9 hinterland fifteenth asks")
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
	for room in HINTERLAND_FIFTEENTH:
		var quest: Dictionary = Hinterland.FIFTEENTH.get(room, {})
		check(not quest.is_empty(), "hinterland fifteenth exists: " + room)
		if quest.is_empty():
			continue
		check(quest.target == HINTERLAND_FIFTEENTH[room],
			"hinterland fifteenth target: " + room)
		check(not hl_targets.has(quest.target),
			"hinterland fifteenth target once: " + str(quest.target))
		hl_targets[quest.target] = room
		check(quest.target != room,
			"hinterland fifteenth giver != target: " + room)
		check(quest.target == Hinterland.SEVENTH[room].target,
			"hinterland fifteenth returns to seventh-ask door: " + room)
		check(quest.target != Hinterland.FOURTEENTH[room].target,
			"hinterland fifteenth not fourteenth door again: " + room)
		check(Items.ITEMS.has(quest.material) and int(quest.count) > 0
			and int(quest.coins) > 0,
			"hinterland fifteenth reward valid: " + room)
		dialogue_checks(quest, "hinterland fifteenth", room)
	check(hl_targets.size() == 9, "hinterland fifteenth covers every resident")

	# --- Hinterland fifteenth playthrough (pre-fifteenth save shape) ---
	var hl_flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var hl_keys: Array = hl_flags.keys()
	for room in Hinterland.RESIDENTS:
		hl_flags.testimonies.append(Hinterland.voice_id(room))
		check(Hinterland.fifteenth_state(hl_flags, room) == "locked",
			"hinterland fifteenth chain-locked at start: " + room)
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
	var game := HinterlandGame.new(hl_flags)
	for room in HINTERLAND_FIFTEENTH:
		var quest: Dictionary = Hinterland.FIFTEENTH[room]
		check(Hinterland.fifteenth_state(hl_flags, room) == "offer",
			"hinterland fifteenth offer: " + room)
		check(Hinterland.converse(game, room)
			and game.spoken.contains(str(quest.title)),
			"hinterland fifteenth accept names errand: " + room)
		check(Hinterland.fifteenth_state(hl_flags, room) == "seeking",
			"hinterland fifteenth seeking: " + room)
		check(Hinterland.converse(game, room)
			and game.spoken.contains(str(quest.remind)),
			"hinterland fifteenth remind: " + room)
		check(Hinterland.converse(game, str(quest.target))
			and game.spoken.contains(str(quest.target_line)),
			"hinterland fifteenth target reply: " + room)
		check(Hinterland.fifteenth_state(hl_flags, room) == "ready",
			"hinterland fifteenth ready: " + room)
		var coins_before: int = hl_flags.coins
		check(Hinterland.converse(game, room)
			and Hinterland.fifteenth_state(hl_flags, room) == "complete",
			"hinterland fifteenth complete on return: " + room)
		check(hl_flags.coins == coins_before + int(quest.coins),
			"hinterland fifteenth coins once: " + room)
		# No again-talk here: it would accept the sixteenth ask
		# (wave 54) and shadow later fifteenth target talks. The
		# sixteenth offer waiting is the exactly-once proof.
		check(hl_flags.coins == coins_before + int(quest.coins)
			and Hinterland.sixteenth_state(hl_flags, room) == "offer",
			"hinterland fifteenth exactly-once, sixteenth offer waits: " + room)
	check(hl_flags.keys() == hl_keys, "hinterland fifteenth: no new save fields")
	for key in hl_flags.chests:
		check(typeof(key) == TYPE_STRING,
			"hinterland fifteenth chests-only state: " + str(key))

	# --- Journal registration ---
	var totals: Dictionary = Waymarks.summary({})
	check(totals.total == 1228,
		"journal total 1228 (1219 -> 1228), got %d" % totals.total)
	var os_rows := 0
	var hl_rows := 0
	for row in Waymarks.entries({}):
		if row.family == "open_sky":
			os_rows += 1
		if row.family == "hinterland":
			hl_rows += 1
	check(os_rows == 297, "journal open-sky rows 297, got %d" % os_rows)
	check(hl_rows == 144, "journal hinterland rows 144, got %d" % hl_rows)

	check(OpenSky.thirtieth_state({}, "no_such_quest") == "",
		"open-sky thirtieth unknown quest empty")
	check(Hinterland.fifteenth_state({"chests": []}, "no_such_room") == "",
		"hinterland fifteenth unknown room empty")
	check(not OpenSky.converse({}, "camp_cook").changed,
		"open-sky thirtieth malformed no-op")
	print("wave52_opensky30_hinterland15_asks_smoke: %d checks, %d failures"
		% [checks, failures])
	quit(1 if failures > 0 else 0)
