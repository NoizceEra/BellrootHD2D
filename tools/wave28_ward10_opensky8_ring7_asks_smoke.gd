extends SceneTree
## Wave 28 story errands (slice A): Lebellia ward tenth asks
## (12, ten wards onward, chain-gated on each giver's ninth;
## only the eleventh offset remains), Ch V open-sky neighbours
## eighth asks (9, home-side -- cross-region pairings were
## spent by the fifth round; the four frontier givers visit
## their last unvisited same-side door, so frontier home-side
## rotation completes, Windgrass keeps one door each for a
## ninth), and Crownland ring seventh asks (20, four pockets
## onward in the same circuit, a shift no earlier round used).
## 41 new chain-gated errands; ward 108 -> 120, open-sky
## 63 -> 72, ring 120 -> 140, journal waymarks 573 -> 614.
## Every pairing is new for its giver, targets are visited
## once per round, state lives only in flags.chests string
## keys (no save-format change), and nothing here settles a
## mystery. Chorlings come and go as they please; every
## errand ends on light/home/warm.
## Run: godot --headless --path . --script res://tools/wave28_ward10_opensky8_ring7_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const Ch3 = preload("res://scripts/ch3_lebellia_depth.gd")
const OpenSky = preload("res://scripts/ch5_open_sky_neighbours.gd")
const Ring = preload("res://scripts/ring_resident_depth.gd")
const Waymarks = preload("res://scripts/journal_waymarks.gd")
var checks := 0
var failures := 0

# New ask -> [giver, target, chain prerequisite (giver's previous)].
const WARD_TENTH := {
	"ilex_scout_petition_margin": ["lebellia-ilex", "lebellia-rime", "ilex_freight_petition_box"],
	"sapphira_story_circle_margin": ["lebellia-sapphira", "lebellia-bramblette", "sapphira_chart_margin_lamps"],
	"tern_dispatch_lesson_page": ["lebellia-tern", "lebellia-ilex", "tern_story_bench_tale"],
	"anise_illuminators_seed_labels": ["lebellia-anise", "lebellia-sapphira", "anise_dispatch_seed_bowl"],
	"flint_apprentice_bench_bell": ["lebellia-flint", "lebellia-tern", "flint_archive_lamp_shade"],
	"roselle_seed_stall_orchid": ["lebellia-roselle", "lebellia-anise", "roselle_bench_fern"],
	"swift_glass_bench_parcel_shelf": ["lebellia-swift", "lebellia-flint", "swift_seed_stall_parcel_shelf"],
	"myrtle_conservatory_tea_tray": ["lebellia-myrtle", "lebellia-roselle", "myrtle_glass_bench_tea"],
	"yarrow_post_yard_greetings": ["lebellia-yarrow", "lebellia-swift", "yarrow_conservatory_greeting_cards"],
	"cask_lodge_terrace_crates": ["lebellia-cask", "lebellia-myrtle", "cask_post_counter_crates"],
	"rime_pavilion_road_chart": ["lebellia-rime", "lebellia-yarrow", "rime_terrace_road_chart"],
	"bramblette_freight_tale_crate": ["lebellia-bramblette", "lebellia-cask", "bramblette_pavilion_tale"],
}
const OPEN_SKY_EIGHTH := {
	"poppy_supper_for_milestone": ["plains-poppy", "plains-marlowe", "poppy_bowl_for_bridgehead"],
	"hollis_slate_for_bridgehead": ["plains-hollis", "plains-willa", "hollis_slate_for_camp"],
	"marlowe_miles_for_camp": ["plains-marlowe", "plains-poppy", "marlowe_miles_for_lookout"],
	"willa_standard_for_lookout": ["plains-willa", "plains-hollis", "willa_ribbon_for_reading_stone"],
	"otto_strap_for_kettle_bench": ["windgrass-otto", "windgrass-mabel", "otto_loop_for_note_board"],
	"nessa_line_for_saddle_bench": ["windgrass-nessa", "windgrass-otto", "nessa_guyline_for_streamers"],
	"ivo_note_for_streamers": ["windgrass-ivo", "windgrass-sorrel", "ivo_thanks_for_saddle_bench"],
	"mabel_tea_for_note_board": ["windgrass-mabel", "windgrass-ivo", "mabel_tea_for_tower"],
	"sorrel_ribbon_for_tower": ["windgrass-sorrel", "windgrass-nessa", "sorrel_ribbon_for_kettle"],
}
const RING_SEVENTH := {
	"orrin_onward_clover_seventh": ["ring-orrin", "ring-clover", "orrin_onward_slate_sixth"],
	"rill_onward_copper_seventh": ["ring-rill", "ring-copper", "rill_onward_orrin_sixth"],
	"barley_onward_fable_seventh": ["ring-barley", "ring-fable", "barley_onward_rill_sixth"],
	"slate_onward_ash_seventh": ["ring-slate", "ring-ash", "slate_onward_barley_sixth"],
	"clover_onward_spindle_seventh": ["ring-clover", "ring-spindle", "clover_onward_ash_sixth"],
	"copper_onward_crabapple_seventh": ["ring-copper", "ring-crabapple", "copper_onward_clover_sixth"],
	"fable_onward_orrin_seventh": ["ring-fable", "ring-orrin", "fable_onward_copper_sixth"],
	"ash_onward_rill_seventh": ["ring-ash", "ring-rill", "ash_onward_fable_sixth"],
	"spindle_onward_barley_seventh": ["ring-spindle", "ring-barley", "spindle_onward_pearl_sixth"],
	"crabapple_onward_slate_seventh": ["ring-crabapple", "ring-slate", "crabapple_onward_spindle_sixth"],
	"lark_onward_sorrel_seventh": ["ring-lark", "ring-sorrel", "lark_onward_crabapple_sixth"],
	"pearl_onward_juniper_seventh": ["ring-pearl", "ring-juniper", "pearl_onward_lark_sixth"],
	"honey_onward_inkwell_seventh": ["ring-honey", "ring-inkwell", "honey_onward_juniper_sixth"],
	"mica_onward_tansy_seventh": ["ring-mica", "ring-tansy", "mica_onward_honey_sixth"],
	"sorrel_onward_bobbin_seventh": ["ring-sorrel", "ring-bobbin", "sorrel_onward_mica_sixth"],
	"juniper_onward_pollen_seventh": ["ring-juniper", "ring-pollen", "juniper_onward_sorrel_sixth"],
	"inkwell_onward_lark_seventh": ["ring-inkwell", "ring-lark", "inkwell_onward_pollen_sixth"],
	"tansy_onward_pearl_seventh": ["ring-tansy", "ring-pearl", "tansy_onward_inkwell_sixth"],
	"bobbin_onward_honey_seventh": ["ring-bobbin", "ring-honey", "bobbin_onward_tansy_sixth"],
	"pollen_onward_mica_seventh": ["ring-pollen", "ring-mica", "pollen_onward_bobbin_sixth"],
}

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("WAVE28_ASKS_FAIL " + label)
		print("FAIL ", label)

func source_of(m, voice_id: String) -> String:
	for source in m.VOICE_BY_SOURCE:
		if m.VOICE_BY_SOURCE[source] == voice_id:
			return source
	return ""

# Structural checks shared by the three new rounds: exact
# giver/target/after, targets once, pairing new across every
# round of the module, reward real, dialogue substantive and
# guardrail-clean, done line ends on light/warm.
func structural(m, rounds: Array, fresh: Dictionary, label: String) -> void:
	var pairings := {}
	for round_quests in rounds:
		for quest_id in round_quests:
			var q: Dictionary = round_quests[quest_id]
			var pairing := str(q.giver) + "->" + str(q.target)
			pairings[pairing] = int(pairings.get(pairing, 0)) + 1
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
		check(pairings[str(found.giver) + "->" + str(found.target)] == 1,
			label + " pairing new for giver: " + quest_id)
		check(found.giver != found.target, label + " giver != target: " + quest_id)
		check(source_of(m, str(found.giver)) != ""
			and source_of(m, str(found.target)) != "",
			label + " giver/target are residents: " + quest_id)
		check(Items.ITEMS.has(found.material) and int(found.count) > 0
			and int(found.coins) > 0, label + " reward valid: " + quest_id)
		for field in ["ask", "remind", "target_line", "done"]:
			var line := str(found[field])
			check(line.length() >= 60,
				label + " dialogue substantive (%s): %s" % [field, quest_id])
			for word in ["Listener", "XII", "Bell maker", "crack",
					"wall builder", "energy source", "Chorling origin",
					"caged", "owned", "captured",
					"Sedge is dead", "Sedge died"]:
				check(not line.contains(word),
					label + " guardrail (%s/%s): %s" % [word, field, quest_id])
		var tail := str(found.done).to_lower()
		check(tail.contains("light") or tail.contains("lantern")
			or tail.contains("lamp") or tail.contains("warm"),
			label + " ends on a light: " + quest_id)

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
		+ OpenSky.SEVENTH_QUESTS.size() + OpenSky.EIGHTH_QUESTS.size() == 72,
		"72 open-sky errands")
	check(Ring.QUESTS.size() + Ring.SECOND_QUESTS.size()
		+ Ring.THIRD_QUESTS.size() + Ring.FOURTH_QUESTS.size()
		+ Ring.FIFTH_QUESTS.size() + Ring.SIXTH_QUESTS.size()
		+ Ring.SEVENTH_QUESTS.size() == 140, "140 ring errands")
	structural(Ch3, [Ch3.QUESTS], WARD_TENTH, "ward tenth")
	structural(OpenSky, [OpenSky.QUESTS, OpenSky.SECOND_QUESTS,
		OpenSky.THIRD_QUESTS, OpenSky.FOURTH_QUESTS, OpenSky.FIFTH_QUESTS,
		OpenSky.SIXTH_QUESTS, OpenSky.SEVENTH_QUESTS, OpenSky.EIGHTH_QUESTS],
		OPEN_SKY_EIGHTH, "open-sky eighth")
	structural(Ring, [Ring.QUESTS, Ring.SECOND_QUESTS, Ring.THIRD_QUESTS,
		Ring.FOURTH_QUESTS, Ring.FIFTH_QUESTS, Ring.SIXTH_QUESTS,
		Ring.SEVENTH_QUESTS], RING_SEVENTH, "ring seventh")

	# Ward tenth playthrough from the pre-tenth old-save shape.
	var ward_flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var ward_keys: Array = ward_flags.keys()
	for source in Ch3.VOICE_BY_SOURCE:
		ward_flags.testimonies.append(Ch3.voice_for(source))
	for quest_id in WARD_TENTH:
		check(Ch3.state(ward_flags, quest_id) == "locked",
			"ward tenth chain-locked at start: " + quest_id)
		var cursor: String = WARD_TENTH[quest_id][2]
		var depth := 0
		while cursor != "":
			ward_flags.chests.append(Ch3.done_key(cursor))
			cursor = str(Ch3.QUESTS[cursor].get("after", ""))
			depth += 1
		check(depth == 9, "nine-deep chain before tenth: " + quest_id)
	# Wave 29 eleventh asks seeded done so tenth playthrough
	# talks are not cross-talked by eleventh offers/met lines.
	for quest_id in Ch3.QUESTS:
		if WARD_TENTH.has(str(Ch3.QUESTS[quest_id].get("after", ""))):
			ward_flags.chests.append(Ch3.done_key(quest_id))
	for quest_id in WARD_TENTH:
		play(Ch3, Ch3.QUESTS[quest_id], quest_id, Ch3.state,
			ward_flags, "ward tenth")
	check(ward_flags.keys() == ward_keys, "ward: no new save fields")
	for key in ward_flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ch3_"),
			"ward chests-only state: " + str(key))

	# Open-sky eighth playthrough from the pre-eighth shape.
	var os_flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var os_keys: Array = os_flags.keys()
	for source in OpenSky.VOICE_BY_SOURCE:
		os_flags.testimonies.append(OpenSky.voice_for(source))
	for quest_id in OPEN_SKY_EIGHTH:
		check(OpenSky.eighth_state(os_flags, quest_id) == "locked",
			"open-sky eighth chain-locked at start: " + quest_id)
		var giver: String = OPEN_SKY_EIGHTH[quest_id][0]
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
	# Wave 29 ninth asks seeded done, same isolation as ward.
	for quest_id in OPEN_SKY_EIGHTH:
		os_flags.chests.append(OpenSky.ninth_done_key(
			OpenSky.ninth_quest_of_giver(OPEN_SKY_EIGHTH[quest_id][0])))
	for quest_id in OPEN_SKY_EIGHTH:
		play(OpenSky, OpenSky.EIGHTH_QUESTS[quest_id], quest_id,
			OpenSky.eighth_state, os_flags, "open-sky eighth")
	check(os_flags.keys() == os_keys, "open-sky: no new save fields")
	for key in os_flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ch5os_"),
			"open-sky chests-only state: " + str(key))

	# Ring seventh playthrough from the pre-seventh shape.
	var ring_flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var ring_keys: Array = ring_flags.keys()
	for source in Ring.VOICE_BY_SOURCE:
		ring_flags.testimonies.append(Ring.voice_for(source))
	for quest_id in RING_SEVENTH:
		check(Ring.seventh_state(ring_flags, quest_id) == "locked",
			"ring seventh chain-locked at start: " + quest_id)
		var giver: String = RING_SEVENTH[quest_id][0]
		ring_flags.chests.append(Ring.done_key(
			Ring.quest_of_giver(ring_flags, giver)))
		ring_flags.chests.append(Ring.second_done_key(
			Ring.second_quest_of_giver(giver)))
		ring_flags.chests.append(Ring.third_done_key(
			Ring.third_quest_of_giver(giver)))
		ring_flags.chests.append(Ring.fourth_done_key(
			Ring.fourth_quest_of_giver(giver)))
		ring_flags.chests.append(Ring.fifth_done_key(
			Ring.fifth_quest_of_giver(giver)))
		ring_flags.chests.append(Ring.sixth_done_key(
			Ring.sixth_quest_of_giver(giver)))
	for quest_id in RING_SEVENTH:
		play(Ring, Ring.SEVENTH_QUESTS[quest_id], quest_id,
			Ring.seventh_state, ring_flags, "ring seventh")
	check(ring_flags.keys() == ring_keys, "ring: no new save fields")
	for key in ring_flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ring_"),
			"ring chests-only state: " + str(key))

	# Malformed / unknown inputs fail closed in all three modules.
	check(Ch3.state({}, "no_such_quest") == "", "ward unknown quest empty")
	check(OpenSky.eighth_state({}, "no_such_quest") == "",
		"open-sky unknown quest empty")
	check(Ring.seventh_state({}, "no_such_quest") == "",
		"ring unknown quest empty")
	check(not Ch3.converse({}, "crown").changed, "ward malformed no-op")
	check(not OpenSky.converse({}, "camp_cook").changed,
		"open-sky malformed no-op")
	check(not Ring.converse({}, "crown_north:0").changed,
		"ring malformed no-op")

	# Journal gathers the whole road: 614 errands, new rounds
	# listed under their families (120 / 72 / 140).
	var totals: Dictionary = Waymarks.summary({})
	check(totals.total == 644, "journal total 644, got %d" % totals.total)
	var seen := {}
	var family_rows := {}
	for row in Waymarks.entries({}):
		seen[row.family + "/" + row.id] = true
		family_rows[row.family] = int(family_rows.get(row.family, 0)) + 1
	check(family_rows.get("lebellia", 0) == 132, "lebellia journal rows 132")
	check(family_rows.get("open_sky", 0) == 81, "open_sky journal rows 81")
	check(family_rows.get("ring", 0) == 140, "ring journal rows 140")
	for quest_id in WARD_TENTH:
		check(seen.has("lebellia/" + quest_id),
			"journal lists ward tenth: " + quest_id)
	for quest_id in OPEN_SKY_EIGHTH:
		check(seen.has("open_sky/" + quest_id),
			"journal lists open-sky eighth: " + quest_id)
	for quest_id in RING_SEVENTH:
		check(seen.has("ring/" + quest_id),
			"journal lists ring seventh: " + quest_id)
	print("wave28_ward10_opensky8_ring7_asks_smoke: %d checks, %d failures"
		% [checks, failures])
	quit(1 if failures > 0 else 0)
