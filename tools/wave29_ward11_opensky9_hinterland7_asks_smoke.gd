extends SceneTree
## Wave 29 story errands (slice A): Lebellia ward eleventh asks
## (12, eleven wards onward -- one ward back around the ring,
## the final unused pairing offset, chain-gated on each giver's
## tenth), Ch V open-sky neighbours ninth asks (9, home-side:
## the five Windgrass givers visit their last unvisited
## same-side door, completing that rotation; the four frontier
## givers have sent a kindness to every other neighbour and
## rotate once more among their own doors), and Inner Roads
## hinterland seventh asks (9, every pairing new, chain-gated
## on each resident's sixth). 30 new chain-gated errands; ward
## 120 -> 132, open-sky 72 -> 81, hinterland 54 -> 63, journal
## waymarks 614 -> 644. Targets are visited once per round,
## state lives only in flags.chests string keys (no
## save-format change), and nothing here settles a mystery.
## Chorlings come and go as they please; every errand ends on
## light/home/warm.
## Run: godot --headless --path . --script res://tools/wave29_ward11_opensky9_hinterland7_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const Ch3 = preload("res://scripts/ch3_lebellia_depth.gd")
const OpenSky = preload("res://scripts/ch5_open_sky_neighbours.gd")
const Hinterland = preload("res://scripts/hinterland_residents.gd")
const Waymarks = preload("res://scripts/journal_waymarks.gd")
var checks := 0
var failures := 0

# New ask -> [giver, target, chain prerequisite (giver's previous)].
const WARD_ELEVENTH := {
	"ilex_story_circle_dispatch_chair": ["lebellia-ilex", "lebellia-bramblette", "ilex_scout_petition_margin"],
	"sapphira_dispatch_ledger_lamp": ["lebellia-sapphira", "lebellia-ilex", "sapphira_story_circle_margin"],
	"tern_illuminators_knot_samples": ["lebellia-tern", "lebellia-sapphira", "tern_dispatch_lesson_page"],
	"anise_apprentice_seed_sorting": ["lebellia-anise", "lebellia-tern", "anise_illuminators_seed_labels"],
	"flint_seed_stall_steady_pane": ["lebellia-flint", "lebellia-anise", "flint_apprentice_bench_bell"],
	"roselle_glass_bench_orchid": ["lebellia-roselle", "lebellia-flint", "roselle_seed_stall_orchid"],
	"swift_conservatory_letter_corner": ["lebellia-swift", "lebellia-roselle", "swift_glass_bench_parcel_shelf"],
	"myrtle_post_counter_tea_flask": ["lebellia-myrtle", "lebellia-swift", "myrtle_conservatory_tea_tray"],
	"yarrow_tea_terrace_greetings": ["lebellia-yarrow", "lebellia-myrtle", "yarrow_post_yard_greetings"],
	"cask_pavilion_crate_bench": ["lebellia-cask", "lebellia-yarrow", "cask_lodge_terrace_crates"],
	"rime_freight_yard_road_chart": ["lebellia-rime", "lebellia-cask", "rime_pavilion_road_chart"],
	"bramblette_watch_chart_tale": ["lebellia-bramblette", "lebellia-rime", "bramblette_freight_tale_crate"],
}
const OPEN_SKY_NINTH := {
	"poppy_supper_for_bridgehead": ["plains-poppy", "plains-willa", "poppy_supper_for_milestone"],
	"hollis_weather_for_camp": ["plains-hollis", "plains-poppy", "hollis_slate_for_bridgehead"],
	"marlowe_kind_miles_for_lookout": ["plains-marlowe", "plains-hollis", "marlowe_miles_for_camp"],
	"willa_standard_for_milestone": ["plains-willa", "plains-marlowe", "willa_standard_for_lookout"],
	"otto_strap_for_streamers": ["windgrass-otto", "windgrass-sorrel", "otto_strap_for_kettle_bench"],
	"nessa_line_for_kettle_bench": ["windgrass-nessa", "windgrass-mabel", "nessa_line_for_saddle_bench"],
	"ivo_note_for_tower": ["windgrass-ivo", "windgrass-nessa", "ivo_note_for_streamers"],
	"mabel_tea_for_saddle_bench": ["windgrass-mabel", "windgrass-otto", "mabel_tea_for_note_board"],
	"sorrel_ribbon_for_note_board": ["windgrass-sorrel", "windgrass-ivo", "sorrel_ribbon_for_tower"],
}
# Hinterland seventh: giver room -> target room.
const HINTERLAND_SEVENTH := {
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

# Mock game for hinterland converse(game, room), mirroring the
# chain-integrity smoke's wrapper.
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
		push_error("WAVE29_ASKS_FAIL " + label)
		print("FAIL ", label)

func source_of(m, voice_id: String) -> String:
	for source in m.VOICE_BY_SOURCE:
		if m.VOICE_BY_SOURCE[source] == voice_id:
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

# Structural checks for a voice-keyed round: exact
# giver/target/after, targets once, reward real, dialogue
# substantive and guardrail-clean. Pairing novelty is checked
# by the caller where the rotation still allows it.
func structural(m, rounds: Array, fresh: Dictionary, label: String) -> void:
	var targets := {}
	for quest_id in fresh:
		var expect: Array = fresh[quest_id]
		var found := {}
		for round_quests in rounds:
			if round_quests.has(quest_id):
				found = round_quests[quest_id]
		check(not found.is_empty(), label + " ask exists: " + quest_id)
		if found.is_empty():
			continue
		check(found.giver == expect[0] and found.target == expect[1],
			label + " giver/target: " + quest_id)
		check(str(found.get("after", "")) == expect[2],
			label + " chain prerequisite: " + quest_id)
		check(not targets.has(found.target),
			label + " target once per round: " + str(found.target))
		targets[found.target] = quest_id
		check(found.giver != found.target, label + " giver != target: " + quest_id)
		check(source_of(m, str(found.giver)) != ""
			and source_of(m, str(found.target)) != "",
			label + " giver/target are residents: " + quest_id)
		check(Items.ITEMS.has(found.material) and int(found.count) > 0
			and int(found.coins) > 0, label + " reward valid: " + quest_id)
		dialogue_checks(found, label, quest_id)

func pairing_counts(rounds: Array) -> Dictionary:
	var pairings := {}
	for round_quests in rounds:
		for quest_id in round_quests:
			var q: Dictionary = round_quests[quest_id]
			var pairing := str(q.giver) + "->" + str(q.target)
			pairings[pairing] = int(pairings.get(pairing, 0)) + 1
	return pairings

# Play one new errand end to end on flags already seeded to the
# old-save shape (testimonies heard, every prior round done).
func play(m, quest: Dictionary, quest_id: String,
		state_fn: Callable, flags: Dictionary, label: String) -> void:
	var giver_source := source_of(m, str(quest.giver))
	var target_source := source_of(m, str(quest.target))
	check(str(state_fn.call(flags, quest_id)) == "offer",
		label + " offer before accept: " + quest_id)
	var accept: Dictionary = m.converse(flags, giver_source)
	check(accept.changed and str(accept.line).contains(str(quest.name)),
		label + " accept names errand: " + quest_id)
	check(str(state_fn.call(flags, quest_id)) == "seeking",
		label + " seeking: " + quest_id)
	var remind: Dictionary = m.converse(flags, giver_source)
	check(not remind.changed and str(remind.line).contains(str(quest.remind)),
		label + " remind without state change: " + quest_id)
	var met: Dictionary = m.converse(flags, target_source)
	check(met.changed and str(met.line).contains(str(quest.target_line)),
		label + " target reply: " + quest_id)
	check(str(state_fn.call(flags, quest_id)) == "ready",
		label + " ready: " + quest_id)
	var coins_before: int = flags.coins
	var done: Dictionary = m.converse(flags, giver_source)
	check(done.changed
		and str(state_fn.call(flags, quest_id)) == "complete",
		label + " complete on return: " + quest_id)
	check(flags.coins == coins_before + int(quest.coins),
		label + " coins once: " + quest_id)
	var again: Dictionary = m.converse(flags, giver_source)
	check(not again.changed and flags.coins == coins_before + int(quest.coins),
		label + " exactly-once, no next ask pressed: " + quest_id)

func _init() -> void:
	check(Ch3.QUESTS.size() == 132, "132 ward errands, got %d" % Ch3.QUESTS.size())
	check(OpenSky.QUESTS.size() + OpenSky.SECOND_QUESTS.size()
		+ OpenSky.THIRD_QUESTS.size() + OpenSky.FOURTH_QUESTS.size()
		+ OpenSky.FIFTH_QUESTS.size() + OpenSky.SIXTH_QUESTS.size()
		+ OpenSky.SEVENTH_QUESTS.size() + OpenSky.EIGHTH_QUESTS.size()
		+ OpenSky.NINTH_QUESTS.size() == 81,
		"81 open-sky errands")
	check(Hinterland.SEVENTH.size() == 9, "9 hinterland seventh asks")
	structural(Ch3, [Ch3.QUESTS], WARD_ELEVENTH, "ward eleventh")
	structural(OpenSky, [OpenSky.NINTH_QUESTS], OPEN_SKY_NINTH,
		"open-sky ninth")
	# Ward eleventh: every pairing new -- the ring is complete.
	var ward_pairings := pairing_counts([Ch3.QUESTS])
	for quest_id in WARD_ELEVENTH:
		var q: Dictionary = Ch3.QUESTS[quest_id]
		check(ward_pairings[str(q.giver) + "->" + str(q.target)] == 1,
			"ward eleventh pairing new for giver: " + quest_id)
	# Open-sky ninth: Windgrass pairings new (last unvisited
	# door); frontier givers have visited every door, so their
	# home-side rotation necessarily revisits one.
	var os_rounds := [OpenSky.QUESTS, OpenSky.SECOND_QUESTS,
		OpenSky.THIRD_QUESTS, OpenSky.FOURTH_QUESTS, OpenSky.FIFTH_QUESTS,
		OpenSky.SIXTH_QUESTS, OpenSky.SEVENTH_QUESTS, OpenSky.EIGHTH_QUESTS,
		OpenSky.NINTH_QUESTS]
	var os_pairings := pairing_counts(os_rounds)
	for quest_id in OPEN_SKY_NINTH:
		var q: Dictionary = OpenSky.NINTH_QUESTS[quest_id]
		var seen_count: int = os_pairings[str(q.giver) + "->" + str(q.target)]
		if str(q.giver).begins_with("windgrass-"):
			check(seen_count == 1,
				"open-sky ninth Windgrass pairing new: " + quest_id)
		else:
			check(seen_count >= 2,
				"open-sky ninth frontier rotation revisits: " + quest_id)
	# Hinterland seventh structural: exact targets, once each,
	# pairing new across every earlier round.
	var hl_targets := {}
	for room in HINTERLAND_SEVENTH:
		var quest: Dictionary = Hinterland.SEVENTH.get(room, {})
		check(not quest.is_empty(), "hinterland seventh exists: " + room)
		if quest.is_empty():
			continue
		check(quest.target == HINTERLAND_SEVENTH[room],
			"hinterland seventh target: " + room)
		check(not hl_targets.has(quest.target),
			"hinterland seventh target once: " + str(quest.target))
		hl_targets[quest.target] = room
		check(quest.target != room, "hinterland seventh giver != target: " + room)
		for earlier in [Hinterland.SECOND[room], Hinterland.THIRD[room],
				Hinterland.FOURTH[room], Hinterland.FIFTH[room],
				Hinterland.SIXTH[room]]:
			check(quest.target != earlier.target,
				"hinterland seventh pairing new: " + room)
		check(Items.ITEMS.has(quest.material) and int(quest.count) > 0
			and int(quest.coins) > 0,
			"hinterland seventh reward valid: " + room)
		dialogue_checks(quest, "hinterland seventh", room)

	# Ward eleventh playthrough from the pre-eleventh shape.
	var ward_flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var ward_keys: Array = ward_flags.keys()
	for source in Ch3.VOICE_BY_SOURCE:
		ward_flags.testimonies.append(Ch3.voice_for(source))
	for quest_id in WARD_ELEVENTH:
		check(Ch3.state(ward_flags, quest_id) == "locked",
			"ward eleventh chain-locked at start: " + quest_id)
		var cursor: String = WARD_ELEVENTH[quest_id][2]
		var depth := 0
		while cursor != "":
			ward_flags.chests.append(Ch3.done_key(cursor))
			cursor = str(Ch3.QUESTS[cursor].get("after", ""))
			depth += 1
		check(depth == 10, "ten-deep chain before eleventh: " + quest_id)
	for quest_id in WARD_ELEVENTH:
		play(Ch3, Ch3.QUESTS[quest_id], quest_id, Ch3.state,
			ward_flags, "ward eleventh")
	check(ward_flags.keys() == ward_keys, "ward: no new save fields")
	for key in ward_flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ch3_"),
			"ward chests-only state: " + str(key))

	# Open-sky ninth playthrough from the pre-ninth shape.
	var os_flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var os_keys: Array = os_flags.keys()
	for source in OpenSky.VOICE_BY_SOURCE:
		os_flags.testimonies.append(OpenSky.voice_for(source))
	for quest_id in OPEN_SKY_NINTH:
		check(OpenSky.ninth_state(os_flags, quest_id) == "locked",
			"open-sky ninth chain-locked at start: " + quest_id)
		var giver: String = OPEN_SKY_NINTH[quest_id][0]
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
	for quest_id in OPEN_SKY_NINTH:
		play(OpenSky, OpenSky.NINTH_QUESTS[quest_id], quest_id,
			OpenSky.ninth_state, os_flags, "open-sky ninth")
	check(os_flags.keys() == os_keys, "open-sky: no new save fields")
	for key in os_flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ch5os_"),
			"open-sky chests-only state: " + str(key))

	# Hinterland seventh playthrough from the pre-seventh shape.
	var hl_flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var hl_keys: Array = hl_flags.keys()
	for room in Hinterland.RESIDENTS:
		hl_flags.testimonies.append(Hinterland.voice_id(room))
		check(Hinterland.seventh_state(hl_flags, room) == "locked",
			"hinterland seventh chain-locked at start: " + room)
		hl_flags.chests.append(Hinterland.resolved(room))
		hl_flags.chests.append(Hinterland.second_done(room))
		hl_flags.chests.append(Hinterland.third_done(room))
		hl_flags.chests.append(Hinterland.fourth_done(room))
		hl_flags.chests.append(Hinterland.fifth_done(room))
		hl_flags.chests.append(Hinterland.sixth_done(room))
	var game := HinterlandGame.new(hl_flags)
	for room in HINTERLAND_SEVENTH:
		var quest: Dictionary = Hinterland.SEVENTH[room]
		check(Hinterland.seventh_state(hl_flags, room) == "offer",
			"hinterland seventh offer: " + room)
		check(Hinterland.converse(game, room)
			and game.spoken.contains(str(quest.title)),
			"hinterland seventh accept names errand: " + room)
		check(Hinterland.seventh_state(hl_flags, room) == "seeking",
			"hinterland seventh seeking: " + room)
		check(Hinterland.converse(game, room)
			and game.spoken.contains(str(quest.remind)),
			"hinterland seventh remind: " + room)
		check(Hinterland.converse(game, str(quest.target))
			and game.spoken.contains(str(quest.target_line)),
			"hinterland seventh target reply: " + room)
		check(Hinterland.seventh_state(hl_flags, room) == "ready",
			"hinterland seventh ready: " + room)
		var coins_before: int = hl_flags.coins
		check(Hinterland.converse(game, room)
			and Hinterland.seventh_state(hl_flags, room) == "complete",
			"hinterland seventh complete on return: " + room)
		check(hl_flags.coins == coins_before + int(quest.coins),
			"hinterland seventh coins once: " + room)
		check(Hinterland.converse(game, room)
			and hl_flags.coins == coins_before + int(quest.coins),
			"hinterland seventh exactly-once: " + room)
	check(hl_flags.keys() == hl_keys, "hinterland: no new save fields")
	for key in hl_flags.chests:
		check(typeof(key) == TYPE_STRING,
			"hinterland chests-only state: " + str(key))

	# Malformed / unknown inputs fail closed in all three modules.
	check(Ch3.state({}, "no_such_quest") == "", "ward unknown quest empty")
	check(OpenSky.ninth_state({}, "no_such_quest") == "",
		"open-sky unknown quest empty")
	check(Hinterland.seventh_state({"chests": []}, "no_such_room") == "",
		"hinterland unknown room empty")
	check(not Ch3.converse({}, "crown").changed, "ward malformed no-op")
	check(not OpenSky.converse({}, "camp_cook").changed,
		"open-sky malformed no-op")

	# Journal gathers the whole road: 644 errands, new rounds
	# listed under their families (132 / 81 / 63).
	var totals: Dictionary = Waymarks.summary({})
	check(totals.total == 644, "journal total 644, got %d" % totals.total)
	var seen := {}
	var family_rows := {}
	for row in Waymarks.entries({}):
		seen[row.family + "/" + row.id] = true
		family_rows[row.family] = int(family_rows.get(row.family, 0)) + 1
	check(family_rows.get("lebellia", 0) == 132, "lebellia journal rows 132")
	check(family_rows.get("open_sky", 0) == 81, "open_sky journal rows 81")
	check(family_rows.get("hinterland", 0) == 63, "hinterland journal rows 63")
	for quest_id in WARD_ELEVENTH:
		check(seen.has("lebellia/" + quest_id),
			"journal lists ward eleventh: " + quest_id)
	for quest_id in OPEN_SKY_NINTH:
		check(seen.has("open_sky/" + quest_id),
			"journal lists open-sky ninth: " + quest_id)
	print("wave29_ward11_opensky9_hinterland7_asks_smoke: %d checks, %d failures"
		% [checks, failures])
	quit(1 if failures > 0 else 0)
