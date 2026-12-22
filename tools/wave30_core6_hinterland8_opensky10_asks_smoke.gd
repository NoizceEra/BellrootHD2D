extends SceneTree
## Wave 30 story errands (slice A): Chapter I core + guardian-
## road keepers sixth asks (8, chain-gated on each giver's
## fifth), Inner Roads hinterland eighth asks (9, every
## pairing new against rounds two to seven, targets once,
## chain-gated on each resident's seventh), and Ch V open-sky
## neighbours tenth asks (9, the home-side ring turns back to
## its first offset -- every door already visited, so each
## pairing is a second visit, none repeats the giver's ninth,
## targets once, chain-gated on each neighbour's ninth).
## 26 new chain-gated errands; Items quests 150 -> 158,
## hinterland 63 -> 72, open-sky 81 -> 90. State lives only
## in flags.chests string keys / existing quest fields (no
## save-format change), and nothing here settles a mystery.
## Chorlings come and go as they please; every errand ends on
## light/home/warm. Journal/chain registration follows in the
## coordinator PR.
## Run: godot --headless --path . --script res://tools/wave30_core6_hinterland8_opensky10_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const OpenSky = preload("res://scripts/ch5_open_sky_neighbours.gd")
const Hinterland = preload("res://scripts/hinterland_residents.gd")
var checks := 0
var failures := 0

# New ask -> [chain prerequisite (giver's fifth), giver].
const CORE_SIXTH := {
	"tansy_bench_brazier": ["tansy_bench_lantern", "tansy"],
	"puddle_cauldron_edge": ["puddle_fifth_cup_shelf", "puddle"],
	"barley_gate_lantern_kindling": ["barley_orchard_gate_lantern", "barley"],
	"bramble_glove_lining": ["bramble_spare_glove_lantern", "bramble"],
	"morel_hearth_shelf_rail": ["morel_hearth_steep_shelf", "morel"],
	"wick_fog_bell_glass": ["wick_fog_bell_rope", "wick"],
	"frost_kettle_lamp": ["frost_hearth_kettle", "frost"],
	"cog_lantern_stand_warmth": ["cog_bench_lantern_stand", "cog"],
}
# Hinterland eighth: giver room -> target room.
const HINTERLAND_EIGHTH := {
	"bramble_cabin": "shellsong_vault",
	"clover_pavilion": "nimbus_camp",
	"oldroot_shrine": "clover_pavilion",
	"aether_windhouse": "tideglass_lodge",
	"starweft_lens": "bramble_cabin",
	"nimbus_camp": "moonreed_hut",
	"moonreed_hut": "aether_windhouse",
	"shellsong_vault": "starweft_lens",
	"tideglass_lodge": "oldroot_shrine",
}
# New ask -> [giver, target, chain prerequisite (giver's ninth)].
const OPEN_SKY_TENTH := {
	"poppy_supper_for_lookout": ["plains-poppy", "plains-hollis", "poppy_supper_for_bridgehead"],
	"hollis_weather_for_milestone": ["plains-hollis", "plains-marlowe", "hollis_weather_for_camp"],
	"marlowe_kind_miles_for_bridgehead": ["plains-marlowe", "plains-willa", "marlowe_kind_miles_for_lookout"],
	"willa_standard_for_camp": ["plains-willa", "plains-poppy", "willa_standard_for_milestone"],
	"otto_strap_for_tower": ["windgrass-otto", "windgrass-nessa", "otto_strap_for_streamers"],
	"nessa_line_for_note_board": ["windgrass-nessa", "windgrass-ivo", "nessa_line_for_kettle_bench"],
	"ivo_note_for_kettle_bench": ["windgrass-ivo", "windgrass-mabel", "ivo_note_for_tower"],
	"mabel_tea_for_streamers": ["windgrass-mabel", "windgrass-sorrel", "mabel_tea_for_saddle_bench"],
	"sorrel_ribbon_for_saddle_bench": ["windgrass-sorrel", "windgrass-otto", "sorrel_ribbon_for_note_board"],
}

# Mock game for hinterland converse(game, room), mirroring the
# wave 29 smoke's wrapper.
class HinterlandGame:
	extends Node
	var flags: Dictionary
	var shared_presence: Node
	var spoken := ""
	func _init(f: Dictionary) -> void: flags = f
	func save_game() -> bool: return true
	func _deny(message: String) -> bool: spoken = message; return false
	func say(message: String) -> void: spoken = message

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("WAVE30_ASKS_FAIL " + label)
		print("FAIL ", label)

func source_of(voice_id: String) -> String:
	for source in OpenSky.VOICE_BY_SOURCE:
		if OpenSky.VOICE_BY_SOURCE[source] == voice_id:
			return source
	return ""

func dialogue_checks(quest: Dictionary, label: String, quest_id: String) -> void:
	for field in ["ask", "remind", "target_line", "done"]:
		var line := str(quest[field])
		check(line.length() >= 60,
			label + " dialogue substantive (%s): %s" % [field, quest_id])
		for word in ["Listener", "XII", "Bell maker", "crack",
				"wall builder", "energy source", "Chorling origin",
				"caged", "owned", "captured",
				"Sedge is dead", "Sedge died"]:
			check(not line.contains(word),
				label + " guardrail (%s/%s): %s" % [word, field, quest_id])
	var tail := str(quest.done).to_lower()
	check(tail.contains("light") or tail.contains("lantern")
		or tail.contains("lamp") or tail.contains("warm"),
		label + " ends on a light: " + quest_id)

func _init() -> void:
	# Ch I core + keepers sixth asks in Items.QUESTS.
	check(Items.QUESTS.size() == 334,
		"Items quests 334, got %d" % Items.QUESTS.size())
	for quest_id in CORE_SIXTH:
		check(Items.QUESTS.has(quest_id), quest_id + " exists")
		if not Items.QUESTS.has(quest_id):
			continue
		var quest: Dictionary = Items.QUESTS[quest_id]
		check(str(quest.giver) == CORE_SIXTH[quest_id][1],
			quest_id + " giver")
		check(CORE_SIXTH[quest_id][0] in quest.get("after", []),
			quest_id + " after own fifth")
		check(Items.QUESTS.has(CORE_SIXTH[quest_id][0])
			and str(Items.QUESTS[CORE_SIXTH[quest_id][0]].giver)
				== str(quest.giver),
			quest_id + " prerequisite is giver's own")
		check(str(quest.kind) == "bring"
			and str(quest.target) in ["bark", "mist", "pith", "feather", "spark"]
			and int(quest.count) == 5 and int(quest.coins) > 0
			and int(quest.xp) > 0,
			quest_id + " bring shape")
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
		check(count == 28, giver + " gives twenty-eight asks, got %d" % count)

	# Hinterland eighth structural: exact targets, once each,
	# pairing new across rounds two to seven.
	check(Hinterland.EIGHTH.size() == 9, "9 hinterland eighth asks")
	var hl_targets := {}
	for room in HINTERLAND_EIGHTH:
		var quest: Dictionary = Hinterland.EIGHTH.get(room, {})
		check(not quest.is_empty(), "hinterland eighth exists: " + room)
		if quest.is_empty():
			continue
		check(quest.target == HINTERLAND_EIGHTH[room],
			"hinterland eighth target: " + room)
		check(not hl_targets.has(quest.target),
			"hinterland eighth target once: " + str(quest.target))
		hl_targets[quest.target] = room
		check(quest.target != room, "hinterland eighth giver != target: " + room)
		for earlier in [Hinterland.SECOND[room], Hinterland.THIRD[room],
				Hinterland.FOURTH[room], Hinterland.FIFTH[room],
				Hinterland.SIXTH[room], Hinterland.SEVENTH[room]]:
			check(quest.target != earlier.target,
				"hinterland eighth pairing new: " + room)
		check(Items.ITEMS.has(quest.material) and int(quest.count) > 0
			and int(quest.coins) > 0,
			"hinterland eighth reward valid: " + room)
		dialogue_checks(quest, "hinterland eighth", room)

	# Open-sky tenth structural: exact giver/target/after,
	# targets once, every pairing a second visit (count 2
	# across all ten rounds) and never the giver's ninth door.
	check(OpenSky.TENTH_QUESTS.size() == 9, "9 open-sky tenth asks")
	check(OpenSky.QUESTS.size() + OpenSky.SECOND_QUESTS.size()
		+ OpenSky.THIRD_QUESTS.size() + OpenSky.FOURTH_QUESTS.size()
		+ OpenSky.FIFTH_QUESTS.size() + OpenSky.SIXTH_QUESTS.size()
		+ OpenSky.SEVENTH_QUESTS.size() + OpenSky.EIGHTH_QUESTS.size()
		+ OpenSky.NINTH_QUESTS.size() + OpenSky.TENTH_QUESTS.size()
		+ OpenSky.ELEVENTH_QUESTS.size() + OpenSky.TWELFTH_QUESTS.size() == 108,
		"108 open-sky errands (99 -> 108 with twelfth)")
	var os_rounds := [OpenSky.QUESTS, OpenSky.SECOND_QUESTS,
		OpenSky.THIRD_QUESTS, OpenSky.FOURTH_QUESTS, OpenSky.FIFTH_QUESTS,
		OpenSky.SIXTH_QUESTS, OpenSky.SEVENTH_QUESTS, OpenSky.EIGHTH_QUESTS,
		OpenSky.NINTH_QUESTS, OpenSky.TENTH_QUESTS, OpenSky.ELEVENTH_QUESTS, OpenSky.TWELFTH_QUESTS]
	var os_pairings := {}
	for round_quests in os_rounds:
		for quest_id in round_quests:
			var q: Dictionary = round_quests[quest_id]
			var pairing := str(q.giver) + "->" + str(q.target)
			os_pairings[pairing] = int(os_pairings.get(pairing, 0)) + 1
	var os_targets := {}
	for quest_id in OPEN_SKY_TENTH:
		var expect: Array = OPEN_SKY_TENTH[quest_id]
		var quest: Dictionary = OpenSky.TENTH_QUESTS.get(quest_id, {})
		check(not quest.is_empty(), "open-sky tenth exists: " + quest_id)
		if quest.is_empty():
			continue
		check(quest.giver == expect[0] and quest.target == expect[1],
			"open-sky tenth giver/target: " + quest_id)
		check(str(quest.get("after", "")) == expect[2],
			"open-sky tenth chain prerequisite: " + quest_id)
		check(not os_targets.has(quest.target),
			"open-sky tenth target once: " + str(quest.target))
		os_targets[quest.target] = quest_id
		check(quest.giver != quest.target,
			"open-sky tenth giver != target: " + quest_id)
		check(os_pairings[str(quest.giver) + "->" + str(quest.target)] == 2,
			"open-sky tenth second visit: " + quest_id)
		check(str(OpenSky.NINTH_QUESTS[expect[2]].target) != str(quest.target),
			"open-sky tenth not ninth door again: " + quest_id)
		check(source_of(str(quest.giver)) != ""
			and source_of(str(quest.target)) != "",
			"open-sky tenth giver/target are residents: " + quest_id)
		check(Items.ITEMS.has(quest.material) and int(quest.count) > 0
			and int(quest.coins) > 0,
			"open-sky tenth reward valid: " + quest_id)
		dialogue_checks(quest, "open-sky tenth", quest_id)

	# Hinterland eighth playthrough from the pre-eighth shape.
	var hl_flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var hl_keys: Array = hl_flags.keys()
	for room in Hinterland.RESIDENTS:
		hl_flags.testimonies.append(Hinterland.voice_id(room))
		check(Hinterland.eighth_state(hl_flags, room) == "locked",
			"hinterland eighth chain-locked at start: " + room)
		hl_flags.chests.append(Hinterland.resolved(room))
		hl_flags.chests.append(Hinterland.second_done(room))
		hl_flags.chests.append(Hinterland.third_done(room))
		hl_flags.chests.append(Hinterland.fourth_done(room))
		hl_flags.chests.append(Hinterland.fifth_done(room))
		hl_flags.chests.append(Hinterland.sixth_done(room))
		hl_flags.chests.append(Hinterland.seventh_done(room))
	var game := HinterlandGame.new(hl_flags)
	for room in HINTERLAND_EIGHTH:
		var quest: Dictionary = Hinterland.EIGHTH[room]
		check(Hinterland.eighth_state(hl_flags, room) == "offer",
			"hinterland eighth offer: " + room)
		check(Hinterland.converse(game, room)
			and game.spoken.contains(str(quest.title)),
			"hinterland eighth accept names errand: " + room)
		check(Hinterland.eighth_state(hl_flags, room) == "seeking",
			"hinterland eighth seeking: " + room)
		check(Hinterland.converse(game, room)
			and game.spoken.contains(str(quest.remind)),
			"hinterland eighth remind: " + room)
		check(Hinterland.converse(game, str(quest.target))
			and game.spoken.contains(str(quest.target_line)),
			"hinterland eighth target reply: " + room)
		check(Hinterland.eighth_state(hl_flags, room) == "ready",
			"hinterland eighth ready: " + room)
		var coins_before: int = hl_flags.coins
		check(Hinterland.converse(game, room)
			and Hinterland.eighth_state(hl_flags, room) == "complete",
			"hinterland eighth complete on return: " + room)
		check(hl_flags.coins == coins_before + int(quest.coins),
			"hinterland eighth coins once: " + room)
		# No repeat reward; the ninth ask now offers (wave 31)
		# but is not pressed by this check.
		check(hl_flags.coins == coins_before + int(quest.coins)
			and Hinterland.ninth_state(hl_flags, room) == "offer",
			"hinterland eighth exactly-once, ninth offers: " + room)
	check(hl_flags.keys() == hl_keys, "hinterland: no new save fields")
	for key in hl_flags.chests:
		check(typeof(key) == TYPE_STRING,
			"hinterland chests-only state: " + str(key))

	# Open-sky tenth playthrough from the pre-tenth shape.
	var os_flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var os_keys: Array = os_flags.keys()
	for source in OpenSky.VOICE_BY_SOURCE:
		os_flags.testimonies.append(OpenSky.voice_for(source))
	for quest_id in OPEN_SKY_TENTH:
		check(OpenSky.tenth_state(os_flags, quest_id) == "locked",
			"open-sky tenth chain-locked at start: " + quest_id)
		var giver: String = OPEN_SKY_TENTH[quest_id][0]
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
	for quest_id in OPEN_SKY_TENTH:
		var quest: Dictionary = OpenSky.TENTH_QUESTS[quest_id]
		var giver_source := source_of(str(quest.giver))
		var target_source := source_of(str(quest.target))
		check(OpenSky.tenth_state(os_flags, quest_id) == "offer",
			"open-sky tenth offer: " + quest_id)
		var accept: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(accept.changed and str(accept.line).contains(str(quest.name)),
			"open-sky tenth accept names errand: " + quest_id)
		check(OpenSky.tenth_state(os_flags, quest_id) == "seeking",
			"open-sky tenth seeking: " + quest_id)
		var remind: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(not remind.changed and str(remind.line).contains(str(quest.remind)),
			"open-sky tenth remind without state change: " + quest_id)
		var met: Dictionary = OpenSky.converse(os_flags, target_source)
		check(met.changed and str(met.line).contains(str(quest.target_line)),
			"open-sky tenth target reply: " + quest_id)
		check(OpenSky.tenth_state(os_flags, quest_id) == "ready",
			"open-sky tenth ready: " + quest_id)
		var coins_before: int = os_flags.coins
		var done: Dictionary = OpenSky.converse(os_flags, giver_source)
		check(done.changed
			and OpenSky.tenth_state(os_flags, quest_id) == "complete",
			"open-sky tenth complete on return: " + quest_id)
		check(os_flags.coins == coins_before + int(quest.coins),
			"open-sky tenth coins once: " + quest_id)
		# No repeat reward; the eleventh ask now offers (wave 32)
		# but is not pressed by this check.
		check(os_flags.coins == coins_before + int(quest.coins)
			and OpenSky.eleventh_state(os_flags,
				OpenSky.eleventh_quest_of_giver(str(quest.giver))) == "offer",
			"open-sky tenth exactly-once, eleventh offers next: " + quest_id)
	check(os_flags.keys() == os_keys, "open-sky: no new save fields")
	for key in os_flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ch5os_"),
			"open-sky chests-only state: " + str(key))

	# Malformed / unknown inputs fail closed.
	check(OpenSky.tenth_state({}, "no_such_quest") == "",
		"open-sky unknown quest empty")
	check(Hinterland.eighth_state({"chests": []}, "no_such_room") == "",
		"hinterland unknown room empty")
	check(not OpenSky.converse({}, "camp_cook").changed,
		"open-sky malformed no-op")
	print("wave30_core6_hinterland8_opensky10_asks_smoke: %d checks, %d failures"
		% [checks, failures])
	quit(1 if failures > 0 else 0)
