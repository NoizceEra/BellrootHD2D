extends SceneTree
## Wave 44 Slice A: open-sky twenty-second asks (9, home-side
## ring next offset +1 plains/+1 windgrass, none repeats
## the giver's twenty-first door, targets once) + hinterland
## eleventh asks (9, second visits continue: each giver
## moves to the door their third ask first sent you to,
## none repeats the tenth, targets once) + accord eighth/
## final asks (9, salvaged from stale PR #530: the one
## pairing no earlier round used per giver, family
## pairing-exhausted at 72). Open-sky 189 -> 198,
## hinterland 90 -> 99, accord 63 -> 72, journal/chain
## 1057 -> 1084. State only in flags.chests string keys
## (ch5os_ask22_/ch2hr_ask11_/ch4ava_ask_ etc): no
## save-format change, no mystery answered.
## Run: godot --headless --path . --script res://tools/wave44_opensky22_hinterland11_accord8_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const OpenSky = preload("res://scripts/ch5_open_sky_neighbours.gd")
const Hinterland = preload("res://scripts/hinterland_residents.gd")
const Accord = preload("res://scripts/ch4_annex_vault_accord_depth.gd")
const Waymarks = preload("res://scripts/journal_waymarks.gd")
var checks := 0
var failures := 0

const OPEN_SKY_TWENTY_SECOND := {
	"poppy_supper_for_lookout_twenty_second": ["plains-poppy", "plains-hollis", "poppy_supper_for_bridgehead_twenty_first"],
	"hollis_weather_for_milestone_twenty_second": ["plains-hollis", "plains-marlowe", "hollis_weather_for_camp_twenty_first"],
	"marlowe_kind_miles_for_bridgehead_twenty_second": ["plains-marlowe", "plains-willa", "marlowe_kind_miles_for_lookout_twenty_first"],
	"willa_standard_for_camp_twenty_second": ["plains-willa", "plains-poppy", "willa_standard_for_milestone_twenty_first"],
	"otto_strap_for_signal_tower_twenty_second": ["windgrass-otto", "windgrass-nessa", "otto_strap_for_streamers_twenty_first"],
	"nessa_line_for_note_board_twenty_second": ["windgrass-nessa", "windgrass-ivo", "nessa_line_for_courier_station_twenty_first"],
	"ivo_note_for_kettle_twenty_second": ["windgrass-ivo", "windgrass-mabel", "ivo_note_for_signal_tower_twenty_first"],
	"mabel_tea_for_streamers_twenty_second": ["windgrass-mabel", "windgrass-sorrel", "mabel_tea_for_note_board_twenty_first"],
	"sorrel_ribbon_for_courier_station_twenty_second": ["windgrass-sorrel", "windgrass-otto", "sorrel_ribbon_for_kettle_twenty_first"],
}
const HINTERLAND_ELEVENTH := {
	"bramble_cabin": "moonreed_hut",
	"clover_pavilion": "tideglass_lodge",
	"oldroot_shrine": "shellsong_vault",
	"aether_windhouse": "oldroot_shrine",
	"starweft_lens": "clover_pavilion",
	"nimbus_camp": "bramble_cabin",
	"moonreed_hut": "starweft_lens",
	"shellsong_vault": "nimbus_camp",
	"tideglass_lodge": "aether_windhouse",
}
const ACCORD_EIGHTH := {
	"petra_onward_amos_eighth": ["accord-petra", "vault-amos", "petra_onward_juno_seventh"],
	"noor_onward_rhea_eighth": ["annex-noor", "vault-rhea", "noor_onward_cleo_seventh"],
	"basil_onward_juno_eighth": ["vault-basil", "accord-juno", "basil_onward_amos_seventh"],
	"silas_onward_basil_eighth": ["accord-silas", "vault-basil", "silas_onward_petra_seventh"],
	"emrys_onward_silas_eighth": ["annex-emrys", "accord-silas", "emrys_onward_noor_seventh"],
	"rhea_onward_petra_eighth": ["vault-rhea", "accord-petra", "rhea_onward_basil_seventh"],
	"juno_onward_noor_eighth": ["accord-juno", "annex-noor", "juno_onward_silas_seventh"],
	"cleo_onward_emrys_eighth": ["annex-cleo", "annex-emrys", "cleo_onward_rhea_seventh"],
	"amos_onward_rhea_eighth": ["vault-amos", "vault-rhea", "amos_onward_emrys_seventh"],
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
		push_error("WAVE44_FAIL " + label)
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
	# --- Open-sky twenty-second structural ---
	check(OpenSky.TWENTY_SECOND_QUESTS.size() == 9, "9 open-sky twenty-second asks")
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
	# twenty-second is a home-side revisit round.
	check(os_pairings.size() == 72,
		"72 open-sky pairings all visited, got %d" % os_pairings.size())
	var os_targets := {}
	for quest_id in OPEN_SKY_TWENTY_SECOND:
		var expect: Array = OPEN_SKY_TWENTY_SECOND[quest_id]
		var quest: Dictionary = OpenSky.TWENTY_SECOND_QUESTS.get(quest_id, {})
		check(not quest.is_empty(), "open-sky twenty-second exists: " + quest_id)
		if quest.is_empty():
			continue
		check(quest.giver == expect[0] and quest.target == expect[1],
			"open-sky twenty-second giver/target: " + quest_id)
		check(str(quest.get("after", "")) == expect[2],
			"open-sky twenty-second chain prerequisite: " + quest_id)
		check(not os_targets.has(quest.target),
			"open-sky twenty-second target once: " + str(quest.target))
		os_targets[quest.target] = quest_id
		check(quest.giver != quest.target,
			"open-sky twenty-second giver != target: " + quest_id)
		# Plains +1 doors now visited six times home-side,
		# windgrass +1 doors five times.
		check(os_pairings[str(quest.giver) + "->" + str(quest.target)]
				== (7 if str(quest.giver).begins_with("plains-") else 6),
			"open-sky twenty-second home-side revisit: " + quest_id)
		check(str(OpenSky.TWENTY_FIRST_QUESTS[expect[2]].target) != str(quest.target),
			"open-sky twenty-second not twenty-first door again: " + quest_id)
		check(os_source_of(str(quest.giver)) != ""
			and os_source_of(str(quest.target)) != "",
			"open-sky twenty-second giver/target are residents: " + quest_id)
		check(Items.ITEMS.has(quest.material) and int(quest.count) > 0
			and int(quest.coins) > 0,
			"open-sky twenty-second reward valid: " + quest_id)
		dialogue_checks(quest, "open-sky twenty-second", quest_id)
	check(os_targets.size() == 9, "open-sky twenty-second covers every resident")

	# --- Open-sky twenty-second playthrough (pre-twenty-second shape) ---
	var os_flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var os_keys: Array = os_flags.keys()
	for source in OpenSky.VOICE_BY_SOURCE:
		os_flags.testimonies.append(OpenSky.voice_for(source))
	for quest_id in OPEN_SKY_TWENTY_SECOND:
		check(OpenSky.twenty_second_state(os_flags, quest_id) == "locked",
			"open-sky twenty-second chain-locked at start: " + quest_id)
		var giver: String = OPEN_SKY_TWENTY_SECOND[quest_id][0]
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
	for quest_id in OPEN_SKY_TWENTY_SECOND:
		var quest: Dictionary = OpenSky.TWENTY_SECOND_QUESTS[quest_id]
		var giver_source := os_source_of(str(quest.giver))
		var target_source := os_source_of(str(quest.target))
		check(OpenSky.twenty_second_state(os_flags, quest_id) == "offer",
			"open-sky twenty-second offer: " + quest_id)
		var accept: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(accept.changed and str(accept.line).contains(str(quest.name)),
			"open-sky twenty-second accept names errand: " + quest_id)
		check(OpenSky.twenty_second_state(os_flags, quest_id) == "seeking",
			"open-sky twenty-second seeking: " + quest_id)
		var remind: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(not remind.changed and str(remind.line).contains(str(quest.remind)),
			"open-sky twenty-second remind: " + quest_id)
		var met: Dictionary = OpenSky.converse(os_flags, target_source)
		check(met.changed and str(met.line).contains(str(quest.target_line)),
			"open-sky twenty-second target reply: " + quest_id)
		check(OpenSky.twenty_second_state(os_flags, quest_id) == "ready",
			"open-sky twenty-second ready: " + quest_id)
		var coins_before: int = os_flags.coins
		var done: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(done.changed
			and OpenSky.twenty_second_state(os_flags, quest_id) == "complete",
			"open-sky twenty-second complete on return: " + quest_id)
		check(os_flags.coins == coins_before + int(quest.coins),
			"open-sky twenty-second coins once: " + quest_id)
		check(OpenSky.twenty_second_state(os_flags, quest_id) == "complete"
			and os_flags.coins == coins_before + int(quest.coins),
			"open-sky twenty-second exactly-once: " + quest_id)
	# Again-talk once the twenty-second is complete opens the
	# twenty-third (wave 45), no reward twice.
	var os_coins_done: int = os_flags.coins
	var os_again: Dictionary = OpenSky.converse(os_flags,
		os_source_of("plains-poppy"))
	check(os_again.changed and os_flags.coins == os_coins_done
		and str(os_again.line).contains(
			str(OpenSky.TWENTY_THIRD_QUESTS["poppy_supper_for_milestone_twenty_third"].name)),
		"open-sky again-talk opens twenty-third, no reward twice")
	check(os_flags.keys() == os_keys, "open-sky twenty-second: no new save fields")
	for key in os_flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ch5os_"),
			"open-sky twenty-second chests-only state: " + str(key))

	# --- Hinterland eleventh structural: second visits continue ---
	check(Hinterland.ELEVENTH.size() == 9, "9 hinterland eleventh asks")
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
	for room in HINTERLAND_ELEVENTH:
		var quest: Dictionary = Hinterland.ELEVENTH.get(room, {})
		check(not quest.is_empty(), "hinterland eleventh exists: " + room)
		if quest.is_empty():
			continue
		check(quest.target == HINTERLAND_ELEVENTH[room],
			"hinterland eleventh target: " + room)
		check(not hl_targets.has(quest.target),
			"hinterland eleventh target once: " + str(quest.target))
		hl_targets[quest.target] = room
		check(quest.target != room,
			"hinterland eleventh giver != target: " + room)
		check(quest.target == Hinterland.THIRD[room].target,
			"hinterland eleventh returns to third-ask door: " + room)
		check(quest.target != Hinterland.TENTH[room].target,
			"hinterland eleventh not tenth door again: " + room)
		check(Items.ITEMS.has(quest.material) and int(quest.count) > 0
			and int(quest.coins) > 0,
			"hinterland eleventh reward valid: " + room)
		dialogue_checks(quest, "hinterland eleventh", room)
	check(hl_targets.size() == 9, "hinterland eleventh covers every resident")

	# --- Hinterland eleventh playthrough (pre-eleventh save shape) ---
	var hl_flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var hl_keys: Array = hl_flags.keys()
	for room in Hinterland.RESIDENTS:
		hl_flags.testimonies.append(Hinterland.voice_id(room))
		check(Hinterland.eleventh_state(hl_flags, room) == "locked",
			"hinterland eleventh chain-locked at start: " + room)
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
	var game := HinterlandGame.new(hl_flags)
	for room in HINTERLAND_ELEVENTH:
		var quest: Dictionary = Hinterland.ELEVENTH[room]
		check(Hinterland.eleventh_state(hl_flags, room) == "offer",
			"hinterland eleventh offer: " + room)
		check(Hinterland.converse(game, room)
			and game.spoken.contains(str(quest.title)),
			"hinterland eleventh accept names errand: " + room)
		check(Hinterland.eleventh_state(hl_flags, room) == "seeking",
			"hinterland eleventh seeking: " + room)
		check(Hinterland.converse(game, room)
			and game.spoken.contains(str(quest.remind)),
			"hinterland eleventh remind: " + room)
		check(Hinterland.converse(game, str(quest.target))
			and game.spoken.contains(str(quest.target_line)),
			"hinterland eleventh target reply: " + room)
		check(Hinterland.eleventh_state(hl_flags, room) == "ready",
			"hinterland eleventh ready: " + room)
		var coins_before: int = hl_flags.coins
		check(Hinterland.converse(game, room)
			and Hinterland.eleventh_state(hl_flags, room) == "complete",
			"hinterland eleventh complete on return: " + room)
		check(hl_flags.coins == coins_before + int(quest.coins),
			"hinterland eleventh coins once: " + room)
		# No again-talk here: it would accept the twelfth ask
		# (wave 46) and shadow a later eleventh target talk.
		check(Hinterland.eleventh_state(hl_flags, room) == "complete"
			and hl_flags.coins == coins_before + int(quest.coins),
			"hinterland eleventh exactly-once: " + room)
	check(hl_flags.keys() == hl_keys, "hinterland eleventh: no new save fields")
	for key in hl_flags.chests:
		check(typeof(key) == TYPE_STRING,
			"hinterland eleventh chests-only state: " + str(key))

	# --- Accord eighth/final structural (salvaged #530) ---
	check(Accord.QUESTS.size() == 72,
		"72 accord errands (63 -> 72), got %d" % Accord.QUESTS.size())
	var ac_pairings := {}
	var ac_givers := {}
	for quest_id in Accord.QUESTS:
		var q: Dictionary = Accord.QUESTS[quest_id]
		var pairing := str(q.giver) + "->" + str(q.target)
		check(not ac_pairings.has(pairing),
			"accord pairing unique, family exhausted: " + pairing)
		ac_pairings[pairing] = quest_id
		ac_givers[q.giver] = int(ac_givers.get(q.giver, 0)) + 1
	check(ac_pairings.size() == 72,
		"72 accord pairings (9 x 8), got %d" % ac_pairings.size())
	for giver in ac_givers:
		check(ac_givers[giver] == 8,
			"accord giver gives eight: " + str(giver))
	var ac_targets := {}
	for quest_id in ACCORD_EIGHTH:
		var expect: Array = ACCORD_EIGHTH[quest_id]
		var quest: Dictionary = Accord.QUESTS.get(quest_id, {})
		check(not quest.is_empty(), "accord eighth exists: " + quest_id)
		if quest.is_empty():
			continue
		check(quest.giver == expect[0] and quest.target == expect[1],
			"accord eighth giver/target: " + quest_id)
		check(str(quest.get("after", "")) == expect[2],
			"accord eighth chain prerequisite: " + quest_id)
		# Pairing-exhausted per giver, not a target permutation:
		# Rhea receives twice, Cleo not at all, this round.
		ac_targets[quest.target] = int(ac_targets.get(quest.target, 0)) + 1
		check(quest.giver != quest.target,
			"accord eighth giver != target: " + quest_id)
		check(Items.ITEMS.has(quest.material) and int(quest.count) > 0
			and int(quest.coins) > 0,
			"accord eighth reward valid: " + quest_id)
		dialogue_checks(quest, "accord eighth", quest_id)
	check(ac_targets.size() == 8 and ac_targets["vault-rhea"] == 2,
		"accord eighth targets: Rhea twice, eight doors")

	# --- Accord eighth playthrough (pre-eighth save shape) ---
	for quest_id in ACCORD_EIGHTH:
		var quest: Dictionary = Accord.QUESTS[quest_id]
		var giver_source := ""
		var target_source := ""
		for source in Accord.VOICE_BY_SOURCE:
			if Accord.VOICE_BY_SOURCE[source] == quest.giver:
				giver_source = source
			if Accord.VOICE_BY_SOURCE[source] == quest.target:
				target_source = source
		check(giver_source != "" and target_source != "",
			"accord eighth sources resolve: " + quest_id)
		var flags := {"chests": [],
			"testimonies": [quest.giver, quest.target],
			"bag": {}, "coins": 40}
		var flag_keys: Array = flags.keys()
		check(Accord.state(flags, quest_id) == "locked",
			"accord eighth chain-locked at start: " + quest_id)
		for prior_id in Accord.QUESTS:
			if prior_id != quest_id \
					and Accord.QUESTS[prior_id].giver == quest.giver:
				flags.chests.append(Accord.done_key(prior_id))
		check(Accord.state(flags, quest_id) == "offer",
			"accord eighth offer: " + quest_id)
		var accept: Dictionary = Accord.converse(flags, giver_source)
		check(accept.changed and str(accept.line).contains(str(quest.name)),
			"accord eighth accept names errand: " + quest_id)
		check(Accord.state(flags, quest_id) == "seeking",
			"accord eighth seeking: " + quest_id)
		var remind: Dictionary = Accord.converse(flags, giver_source)
		check(not remind.changed and str(remind.line).contains(str(quest.remind)),
			"accord eighth remind: " + quest_id)
		var met: Dictionary = Accord.converse(flags, target_source)
		check(met.changed and str(met.line).contains(str(quest.target_line)),
			"accord eighth target reply: " + quest_id)
		check(Accord.state(flags, quest_id) == "ready",
			"accord eighth ready: " + quest_id)
		var coins_before: int = flags.coins
		var done: Dictionary = Accord.converse(flags, giver_source)
		check(done.changed and Accord.state(flags, quest_id) == "complete",
			"accord eighth complete on return: " + quest_id)
		check(flags.coins == coins_before + int(quest.coins),
			"accord eighth coins once: " + quest_id)
		var settled: Dictionary = Accord.converse(flags, giver_source)
		check(not settled.changed
			and flags.coins == coins_before + int(quest.coins),
			"accord eighth exactly-once: " + quest_id)
		check(flags.keys() == flag_keys,
			"accord eighth: no new save fields: " + quest_id)
		for key in flags.chests:
			check(typeof(key) == TYPE_STRING
				and str(key).begins_with("ch4ava_"),
				"accord eighth chests-only state: " + str(key))

	# --- Journal registration ---
	var totals: Dictionary = Waymarks.summary({})
	check(totals.total == 1408,
		"journal total 1408 (1390 -> 1408), got %d" % totals.total)
	var os_rows := 0
	var hl_rows := 0
	var ac_rows := 0
	for row in Waymarks.entries({}):
		if row.family == "open_sky":
			os_rows += 1
		if row.family == "hinterland":
			hl_rows += 1
		if row.family == "accord_annex_vault":
			ac_rows += 1
	check(os_rows == 414, "journal open-sky rows 414, got %d" % os_rows)
	check(hl_rows == 207, "journal hinterland rows 207, got %d" % hl_rows)
	check(ac_rows == 72, "journal accord rows 72, got %d" % ac_rows)

	check(OpenSky.twenty_second_state({}, "no_such_quest") == "",
		"open-sky twenty-second unknown quest empty")
	check(Hinterland.eleventh_state({"chests": []}, "no_such_room") == "",
		"hinterland eleventh unknown room empty")
	check(Accord.state({}, "no_such_quest") == "",
		"accord eighth unknown quest empty")
	check(not OpenSky.converse({}, "camp_cook").changed,
		"open-sky twenty-second malformed no-op")
	print("wave44_opensky22_hinterland11_accord8_asks_smoke: %d checks, %d failures"
		% [checks, failures])
	quit(1 if failures > 0 else 0)
