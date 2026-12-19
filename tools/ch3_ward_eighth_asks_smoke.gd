extends SceneTree
## Chapter III depth (story wave 2026-12-19 09:30): eighth asks for
## Lebellia's twelve ward residents. Each already gave seven
## chain-gated errands (one to seven wards onward); now each gives
## an eighth, chain-gated on completing their own eighth and
## carrying the kindness eight wards onward, a pairing no earlier
## circuit used and no target repeated within the round. State is
## flags.chests keys only (ch3_ask_/ch3_met_/ch3_done_); no
## save-format change, no new voices (lore.gd untouched), existing
## materials/Chimes exactly once. Cozy, ends on light, Chorlings
## never caged or owned, no mystery answered. Journal waymarks
## registration intentionally skipped this wave (journal_waymarks.gd
## owned by in-flight wave 26; coordinator reconciles after merge).
## Run: godot --headless --path . --script res://tools/ch3_ward_eighth_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const Ch3 = preload("res://scripts/ch3_lebellia_depth.gd")
var checks := 0
var failures := 0

# Eighth ask -> [giver, target, chain prerequisite (giver's seventh)].
const EIGHTH_ASKS := {
	"ilex_pavilion_petition_greeting": ["lebellia-ilex", "lebellia-yarrow", "ilex_terrace_dispatch_cup"],
	"sapphira_freight_name_plates": ["lebellia-sapphira", "lebellia-cask", "sapphira_greeting_index_lamps"],
	"tern_scout_bench_chart": ["lebellia-tern", "lebellia-rime", "tern_freight_stencil_lesson"],
	"anise_story_circle_seed_bowl": ["lebellia-anise", "lebellia-bramblette", "anise_scout_waypoint_seeds"],
	"flint_dispatch_lamp_shade": ["lebellia-flint", "lebellia-ilex", "flint_story_circle_lamp_shade"],
	"roselle_archive_fern": ["lebellia-roselle", "lebellia-sapphira", "roselle_dispatch_table_orchid"],
	"swift_lesson_bench_parcel_shelf": ["lebellia-swift", "lebellia-tern", "swift_illuminators_parcel_shelf"],
	"myrtle_seed_stall_tea_flask": ["lebellia-myrtle", "lebellia-anise", "myrtle_lesson_bench_tea_flask"],
	"yarrow_glass_bench_greeting_cards": ["lebellia-yarrow", "lebellia-flint", "yarrow_seed_stall_greeting_cards"],
	"cask_conservatory_crate_bench": ["lebellia-cask", "lebellia-roselle", "cask_glass_bench_offcut_crates"],
	"rime_post_counter_chart": ["lebellia-rime", "lebellia-swift", "rime_conservatory_road_chart"],
	"bramblette_terrace_tale": ["lebellia-bramblette", "lebellia-myrtle", "bramblette_post_counter_tale"],
}

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH3_WARD_EIGHTH_ASKS_FAIL " + label)
		print("FAIL ", label)

func fresh_flags() -> Dictionary:
	return {"chests": [], "testimonies": ["bramble"], "bag": {}, "coins": 40}

func source_of(voice_id: String) -> String:
	for source in Ch3.VOICE_BY_SOURCE:
		if Ch3.VOICE_BY_SOURCE[source] == voice_id:
			return source
	return ""

func play_errand(flags: Dictionary, quest_id: String) -> String:
	var quest: Dictionary = Ch3.QUESTS[quest_id]
	var giver_source := source_of(str(quest.giver))
	var target_source := source_of(str(quest.target))
	check(Ch3.state(flags, quest_id) == "offer", "offer before accept: " + quest_id)
	var accept: Dictionary = Ch3.converse(flags, giver_source)
	check(accept.changed and str(accept.line).contains(str(quest.name)),
		"accept names errand: " + quest_id)
	check(Ch3.state(flags, quest_id) == "seeking", "seeking: " + quest_id)
	var remind: Dictionary = Ch3.converse(flags, giver_source)
	check(not remind.changed and str(remind.line).contains(str(quest.remind)),
		"remind without state change: " + quest_id)
	var met: Dictionary = Ch3.converse(flags, target_source)
	check(met.changed and str(met.line).contains(str(quest.target_line)),
		"target reply: " + quest_id)
	check(Ch3.state(flags, quest_id) == "ready", "ready: " + quest_id)
	var coins_before: int = flags.coins
	var done: Dictionary = Ch3.converse(flags, giver_source)
	check(done.changed and Ch3.state(flags, quest_id) == "complete",
		"complete on return: " + quest_id)
	check(flags.coins == coins_before + int(quest.coins), "coins once: " + quest_id)
	return str(done.line)

func _init() -> void:
	# Coverage: 96 errands, eight per resident, no pairing repeated
	# (so no eighth-round target repeats a round 1-7 target), and
	# eighth-round targets are unique within the round.
	check(Ch3.QUESTS.size() == 132, "132 ward errands, got %d" % Ch3.QUESTS.size())
	var per_giver := {}
	var pairings := {}
	for quest_id in Ch3.QUESTS:
		var quest: Dictionary = Ch3.QUESTS[quest_id]
		per_giver[quest.giver] = int(per_giver.get(quest.giver, 0)) + 1
		var pairing := str(quest.giver) + "->" + str(quest.target)
		check(not pairings.has(pairing), "pairing not repeated: " + pairing)
		pairings[pairing] = quest_id
	check(per_giver.size() == 12, "12 givers")
	for giver in per_giver:
		check(per_giver[giver] == 11, "eleven errands per resident (eleventh asks wave 29): " + giver)
	var eighth_targets := {}
	for quest_id in EIGHTH_ASKS:
		var target: String = EIGHTH_ASKS[quest_id][1]
		check(not eighth_targets.has(target),
			"eighth-round target unique: " + target)
		eighth_targets[target] = quest_id
	for quest_id in EIGHTH_ASKS:
		check(Ch3.QUESTS.has(quest_id), "eighth ask exists: " + quest_id)
		if not Ch3.QUESTS.has(quest_id):
			continue
		var quest: Dictionary = Ch3.QUESTS[quest_id]
		var expect: Array = EIGHTH_ASKS[quest_id]
		check(quest.giver == expect[0] and quest.target == expect[1],
			"giver/target: " + quest_id)
		check(str(quest.get("after", "")) == expect[2],
			"chain prerequisite is seventh ask: " + quest_id)
		check(Ch3.QUESTS[expect[2]].giver == quest.giver,
			"kindness passed on (prerequisite is giver's own): " + quest_id)
		check(quest.giver != quest.target, "giver != target: " + quest_id)
		check(source_of(str(quest.giver)) != ""
			and source_of(str(quest.target)) != "",
			"giver/target are residents: " + quest_id)
		check(Items.ITEMS.has(quest.material) and int(quest.count) > 0
			and int(quest.coins) > 0, "reward valid: " + quest_id)
		for field in ["ask", "remind", "target_line", "done"]:
			var line := str(quest[field])
			check(line.length() >= 60,
				"dialogue substantive (%s): %s" % [field, quest_id])
			for word in ["Listener", "XII", "Bell maker", "crack",
					"wall builder", "energy source", "Chorling origin",
					"caged", "owned", "captured",
					"Sedge is dead", "Sedge died"]:
				check(not line.contains(word),
					"guardrail (%s/%s): %s" % [word, field, quest_id])
		var tail := str(quest.done).to_lower()
		check(tail.contains("light") or tail.contains("lantern")
			or tail.contains("lamp") or tail.contains("warm"),
			"ends on a light: " + quest_id)

	# Full playthrough: testimonies first, eighth asks locked until
	# the giver's seventh errand completes, then each plays end to end.
	var flags := fresh_flags()
	var save_keys := flags.keys()
	for source in Ch3.VOICE_BY_SOURCE:
		var talk: Dictionary = Ch3.converse(flags, source)
		check(talk.testimony, "testimony recorded: " + source)
	for quest_id in EIGHTH_ASKS:
		check(Ch3.state(flags, quest_id) == "locked",
			"eighth ask chain-locked at start: " + quest_id)
	for quest_id in EIGHTH_ASKS:
		var chain: Array = []
		var cursor: String = EIGHTH_ASKS[quest_id][2]
		while cursor != "":
			chain.push_front(cursor)
			cursor = str(Ch3.QUESTS[cursor].get("after", ""))
		check(chain.size() == 7, "seven-deep chain before eighth: " + quest_id)
		for i in chain.size():
			var done_line := play_errand(flags, chain[i])
			if i < chain.size() - 1:
				check(Ch3.state(flags, quest_id) == "locked",
					"eighth ask still locked mid-chain: " + quest_id)
			else:
				check(not done_line.contains(str(Ch3.QUESTS[quest_id].name)),
					"one thing per conversation: " + quest_id)
		check(Ch3.state(flags, quest_id) == "offer",
			"eighth ask opens after seventh completes: " + quest_id)
	for quest_id in EIGHTH_ASKS:
		play_errand(flags, quest_id)
		var giver_source := source_of(str(Ch3.QUESTS[quest_id].giver))
		var coins_before: int = flags.coins
		var again: Dictionary = Ch3.converse(flags, giver_source)
		check(flags.coins == coins_before,
			"exactly-once coins (ninth ask may now offer, wave 27): " + quest_id)
	check(flags.keys() == save_keys, "no new save fields")
	for key in flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ch3_"),
			"chests-only state: " + str(key))
	check("bramble" in flags.testimonies, "existing testimony untouched")
	check(flags.testimonies.size() == 13, "testimonies + prior")

	# Save-rollback shape: a snapshot taken before accepting a
	# eighth ask restores cleanly (accept state is chests-only, so
	# rolling back the array undoes accept/met/complete and the
	# one-time reward together).
	var snap := fresh_flags()
	for source in Ch3.VOICE_BY_SOURCE:
		snap.testimonies.append(Ch3.voice_for(source))
	var cursor2: String = EIGHTH_ASKS["ilex_pavilion_petition_greeting"][2]
	while cursor2 != "":
		snap.chests.append(Ch3.done_key(cursor2))
		cursor2 = str(Ch3.QUESTS[cursor2].get("after", ""))
	var before_chests: Array = snap.chests.duplicate()
	var before_coins: int = snap.coins
	play_errand(snap, "ilex_pavilion_petition_greeting")
	check(snap.coins > before_coins, "reward granted before rollback")
	snap.chests = before_chests
	snap.coins = before_coins
	check(Ch3.state(snap, "ilex_pavilion_petition_greeting") == "offer",
		"rollback restores offer state")

	# Old-save shape: testimonies + first-through-seventh done keys
	# only (a pre-eighth-asks save) offers the eighth asks; a save
	# with neither stays locked, failing closed; malformed flags no-op.
	var old := fresh_flags()
	for source in Ch3.VOICE_BY_SOURCE:
		old.testimonies.append(Ch3.voice_for(source))
	for quest_id in EIGHTH_ASKS:
		var cursor: String = EIGHTH_ASKS[quest_id][2]
		while cursor != "":
			old.chests.append(Ch3.done_key(cursor))
			cursor = str(Ch3.QUESTS[cursor].get("after", ""))
	for quest_id in EIGHTH_ASKS:
		check(Ch3.state(old, quest_id) == "offer",
			"old save eighth ask offer: " + quest_id)
	var empty := fresh_flags()
	check(Ch3.state(empty, "ilex_pavilion_petition_greeting") == "locked",
		"no testimony + no chain = locked")
	check(not Ch3.converse({}, "crown").changed, "malformed flags no-op")
	check(Ch3.state(empty, "no_such_quest") == "", "unknown quest state empty")
	print("CH3_WARD_EIGHTH_ASKS_SMOKE checks=%d failures=%d" % [checks, failures])
	quit(1 if failures > 0 else 0)
