extends SceneTree
## Wave 42 Slice A: open-sky twentieth asks (9, home-side
## ring next offset +2 plains/+3 windgrass, none repeats
## the giver's nineteenth door, targets once) + hinterland
## tenth asks (9, second visits: rounds 2-9 covered every
## door exactly once, so each giver returns to the door
## their second ask first sent you to, none repeats the
## ninth, targets once). Open-sky 171 -> 180, hinterland
## 81 -> 90, journal/chain 1030 -> 1048. State only in
## flags.chests string keys (ch5os_ask20_/ch2hr_ask10_
## etc): no save-format change, no mystery answered.
## Run: godot --headless --path . --script res://tools/wave42_opensky20_hinterland10_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const OpenSky = preload("res://scripts/ch5_open_sky_neighbours.gd")
const Hinterland = preload("res://scripts/hinterland_residents.gd")
const Waymarks = preload("res://scripts/journal_waymarks.gd")
var checks := 0
var failures := 0

const OPEN_SKY_TWENTIETH := {
	"poppy_supper_for_milestone_twentieth": ["plains-poppy", "plains-marlowe", "poppy_supper_for_lookout_nineteenth"],
	"hollis_weather_for_bridgehead_twentieth": ["plains-hollis", "plains-willa", "hollis_weather_for_milestone_nineteenth"],
	"marlowe_kind_miles_for_camp_twentieth": ["plains-marlowe", "plains-poppy", "marlowe_kind_miles_for_bridgehead_nineteenth"],
	"willa_standard_for_lookout_twentieth": ["plains-willa", "plains-hollis", "willa_standard_for_camp_nineteenth"],
	"otto_strap_for_kettle_twentieth": ["windgrass-otto", "windgrass-mabel", "otto_strap_for_note_board_nineteenth"],
	"nessa_line_for_streamers_twentieth": ["windgrass-nessa", "windgrass-sorrel", "nessa_line_for_kettle_nineteenth"],
	"ivo_note_for_courier_station_twentieth": ["windgrass-ivo", "windgrass-otto", "ivo_note_for_streamers_nineteenth"],
	"mabel_tea_for_signal_tower_twentieth": ["windgrass-mabel", "windgrass-nessa", "mabel_tea_for_courier_station_nineteenth"],
	"sorrel_ribbon_for_note_board_twentieth": ["windgrass-sorrel", "windgrass-ivo", "sorrel_ribbon_for_signal_tower_nineteenth"],
}
const HINTERLAND_TENTH := {
	"bramble_cabin": "aether_windhouse",
	"clover_pavilion": "starweft_lens",
	"oldroot_shrine": "nimbus_camp",
	"aether_windhouse": "moonreed_hut",
	"starweft_lens": "shellsong_vault",
	"nimbus_camp": "tideglass_lodge",
	"moonreed_hut": "clover_pavilion",
	"shellsong_vault": "oldroot_shrine",
	"tideglass_lodge": "bramble_cabin",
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
		push_error("WAVE42_FAIL " + label)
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
	# --- Open-sky twentieth structural ---
	check(OpenSky.TWENTIETH_QUESTS.size() == 9, "9 open-sky twentieth asks")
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
		OpenSky.TWENTY_SIXTH_QUESTS]
	var os_total := 0
	var os_pairings := {}
	for round_quests in os_rounds:
		os_total += round_quests.size()
		for quest_id in round_quests:
			var q: Dictionary = round_quests[quest_id]
			var pairing := str(q.giver) + "->" + str(q.target)
			os_pairings[pairing] = int(os_pairings.get(pairing, 0)) + 1
	check(os_total == 234, "234 open-sky errands (225 -> 234), got %d" % os_total)
	# Every possible door was visited long ago (72 pairings);
	# twentieth is a home-side revisit round.
	check(os_pairings.size() == 72,
		"72 open-sky pairings all visited, got %d" % os_pairings.size())
	var os_targets := {}
	for quest_id in OPEN_SKY_TWENTIETH:
		var expect: Array = OPEN_SKY_TWENTIETH[quest_id]
		var quest: Dictionary = OpenSky.TWENTIETH_QUESTS.get(quest_id, {})
		check(not quest.is_empty(), "open-sky twentieth exists: " + quest_id)
		if quest.is_empty():
			continue
		check(quest.giver == expect[0] and quest.target == expect[1],
			"open-sky twentieth giver/target: " + quest_id)
		check(str(quest.get("after", "")) == expect[2],
			"open-sky twentieth chain prerequisite: " + quest_id)
		check(not os_targets.has(quest.target),
			"open-sky twentieth target once: " + str(quest.target))
		os_targets[quest.target] = quest_id
		check(quest.giver != quest.target,
			"open-sky twentieth giver != target: " + quest_id)
		# Plains +2 doors now visited six times home-side
		# (the twenty-third round, wave 45, is +2 again),
		# windgrass +3 doors five times (wave 46 twenty-fourth
		# round is +3 again).
		check(os_pairings[str(quest.giver) + "->" + str(quest.target)]
				== (7 if str(quest.giver).begins_with("plains-") else 5),
			"open-sky twentieth home-side revisit: " + quest_id)
		check(str(OpenSky.NINETEENTH_QUESTS[expect[2]].target) != str(quest.target),
			"open-sky twentieth not nineteenth door again: " + quest_id)
		check(os_source_of(str(quest.giver)) != ""
			and os_source_of(str(quest.target)) != "",
			"open-sky twentieth giver/target are residents: " + quest_id)
		check(Items.ITEMS.has(quest.material) and int(quest.count) > 0
			and int(quest.coins) > 0,
			"open-sky twentieth reward valid: " + quest_id)
		dialogue_checks(quest, "open-sky twentieth", quest_id)
	check(os_targets.size() == 9, "open-sky twentieth covers every resident")

	# --- Open-sky twentieth playthrough (pre-twentieth shape) ---
	var os_flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var os_keys: Array = os_flags.keys()
	for source in OpenSky.VOICE_BY_SOURCE:
		os_flags.testimonies.append(OpenSky.voice_for(source))
	for quest_id in OPEN_SKY_TWENTIETH:
		check(OpenSky.twentieth_state(os_flags, quest_id) == "locked",
			"open-sky twentieth chain-locked at start: " + quest_id)
		var giver: String = OPEN_SKY_TWENTIETH[quest_id][0]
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
	for quest_id in OPEN_SKY_TWENTIETH:
		var quest: Dictionary = OpenSky.TWENTIETH_QUESTS[quest_id]
		var giver_source := os_source_of(str(quest.giver))
		var target_source := os_source_of(str(quest.target))
		check(OpenSky.twentieth_state(os_flags, quest_id) == "offer",
			"open-sky twentieth offer: " + quest_id)
		var accept: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(accept.changed and str(accept.line).contains(str(quest.name)),
			"open-sky twentieth accept names errand: " + quest_id)
		check(OpenSky.twentieth_state(os_flags, quest_id) == "seeking",
			"open-sky twentieth seeking: " + quest_id)
		var remind: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(not remind.changed and str(remind.line).contains(str(quest.remind)),
			"open-sky twentieth remind: " + quest_id)
		var met: Dictionary = OpenSky.converse(os_flags, target_source)
		check(met.changed and str(met.line).contains(str(quest.target_line)),
			"open-sky twentieth target reply: " + quest_id)
		check(OpenSky.twentieth_state(os_flags, quest_id) == "ready",
			"open-sky twentieth ready: " + quest_id)
		var coins_before: int = os_flags.coins
		var done: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(done.changed
			and OpenSky.twentieth_state(os_flags, quest_id) == "complete",
			"open-sky twentieth complete on return: " + quest_id)
		check(os_flags.coins == coins_before + int(quest.coins),
			"open-sky twentieth coins once: " + quest_id)
		check(OpenSky.twentieth_state(os_flags, quest_id) == "complete"
			and os_flags.coins == coins_before + int(quest.coins),
			"open-sky twentieth exactly-once: " + quest_id)
	# Again-talk once the twentieth is complete opens the
	# twenty-first (wave 43), no reward twice.
	var os_coins_done: int = os_flags.coins
	var os_again: Dictionary = OpenSky.converse(os_flags,
		os_source_of("plains-poppy"))
	check(os_again.changed and os_flags.coins == os_coins_done
		and str(os_again.line).contains(
			str(OpenSky.TWENTY_FIRST_QUESTS["poppy_supper_for_bridgehead_twenty_first"].name)),
		"open-sky again-talk opens twenty-first, no reward twice")
	check(os_flags.keys() == os_keys, "open-sky twentieth: no new save fields")
	for key in os_flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ch5os_"),
			"open-sky twentieth chests-only state: " + str(key))

	# --- Hinterland tenth structural: second visits ---
	check(Hinterland.TENTH.size() == 9, "9 hinterland tenth asks")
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
	for room in HINTERLAND_TENTH:
		var quest: Dictionary = Hinterland.TENTH.get(room, {})
		check(not quest.is_empty(), "hinterland tenth exists: " + room)
		if quest.is_empty():
			continue
		check(quest.target == HINTERLAND_TENTH[room],
			"hinterland tenth target: " + room)
		check(not hl_targets.has(quest.target),
			"hinterland tenth target once: " + str(quest.target))
		hl_targets[quest.target] = room
		check(quest.target != room,
			"hinterland tenth giver != target: " + room)
		check(quest.target == Hinterland.SECOND[room].target,
			"hinterland tenth returns to second-ask door: " + room)
		check(quest.target != Hinterland.NINTH[room].target,
			"hinterland tenth not ninth door again: " + room)
		check(Items.ITEMS.has(quest.material) and int(quest.count) > 0
			and int(quest.coins) > 0,
			"hinterland tenth reward valid: " + room)
		dialogue_checks(quest, "hinterland tenth", room)
	check(hl_targets.size() == 9, "hinterland tenth covers every resident")

	# --- Hinterland tenth playthrough (pre-tenth save shape) ---
	var hl_flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var hl_keys: Array = hl_flags.keys()
	for room in Hinterland.RESIDENTS:
		hl_flags.testimonies.append(Hinterland.voice_id(room))
		check(Hinterland.tenth_state(hl_flags, room) == "locked",
			"hinterland tenth chain-locked at start: " + room)
		hl_flags.chests.append(Hinterland.resolved(room))
		hl_flags.chests.append(Hinterland.second_done(room))
		hl_flags.chests.append(Hinterland.third_done(room))
		hl_flags.chests.append(Hinterland.fourth_done(room))
		hl_flags.chests.append(Hinterland.fifth_done(room))
		hl_flags.chests.append(Hinterland.sixth_done(room))
		hl_flags.chests.append(Hinterland.seventh_done(room))
		hl_flags.chests.append(Hinterland.eighth_done(room))
		hl_flags.chests.append(Hinterland.ninth_done(room))
	var game := HinterlandGame.new(hl_flags)
	for room in HINTERLAND_TENTH:
		var quest: Dictionary = Hinterland.TENTH[room]
		check(Hinterland.tenth_state(hl_flags, room) == "offer",
			"hinterland tenth offer: " + room)
		check(Hinterland.converse(game, room)
			and game.spoken.contains(str(quest.title)),
			"hinterland tenth accept names errand: " + room)
		check(Hinterland.tenth_state(hl_flags, room) == "seeking",
			"hinterland tenth seeking: " + room)
		check(Hinterland.converse(game, room)
			and game.spoken.contains(str(quest.remind)),
			"hinterland tenth remind: " + room)
		check(Hinterland.converse(game, str(quest.target))
			and game.spoken.contains(str(quest.target_line)),
			"hinterland tenth target reply: " + room)
		check(Hinterland.tenth_state(hl_flags, room) == "ready",
			"hinterland tenth ready: " + room)
		var coins_before: int = hl_flags.coins
		check(Hinterland.converse(game, room)
			and Hinterland.tenth_state(hl_flags, room) == "complete",
			"hinterland tenth complete on return: " + room)
		check(hl_flags.coins == coins_before + int(quest.coins),
			"hinterland tenth coins once: " + room)
		# No again-talk here: it would accept the eleventh ask
		# (wave 44) and shadow later tenth target talks. The
		# eleventh offer waiting is the exactly-once proof.
		check(hl_flags.coins == coins_before + int(quest.coins)
			and Hinterland.eleventh_state(hl_flags, room) == "offer",
			"hinterland tenth exactly-once, eleventh offer waits: " + room)
	check(hl_flags.keys() == hl_keys, "hinterland tenth: no new save fields")
	for key in hl_flags.chests:
		check(typeof(key) == TYPE_STRING,
			"hinterland tenth chests-only state: " + str(key))

	# --- Journal registration ---
	var totals: Dictionary = Waymarks.summary({})
	check(totals.total == 1489,
		"journal total 1489 (1471 -> 1489), got %d" % totals.total)
	var os_rows := 0
	var hl_rows := 0
	for row in Waymarks.entries({}):
		if row.family == "open_sky":
			os_rows += 1
		if row.family == "hinterland":
			hl_rows += 1
	check(os_rows == 468, "journal open-sky rows 468, got %d" % os_rows)
	check(hl_rows == 234, "journal hinterland rows 234, got %d" % hl_rows)

	check(OpenSky.twentieth_state({}, "no_such_quest") == "",
		"open-sky twentieth unknown quest empty")
	check(Hinterland.tenth_state({"chests": []}, "no_such_room") == "",
		"hinterland tenth unknown room empty")
	check(not OpenSky.converse({}, "camp_cook").changed,
		"open-sky twentieth malformed no-op")
	print("wave42_opensky20_hinterland10_asks_smoke: %d checks, %d failures"
		% [checks, failures])
	quit(1 if failures > 0 else 0)
