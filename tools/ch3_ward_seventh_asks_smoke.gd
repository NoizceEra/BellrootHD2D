extends SceneTree
## Chapter III depth (story wave 2026-12-19): seventh asks for
## Lebellia's twelve ward residents. Each already gave six
## chain-gated errands (next ward, two onward, three, four, five,
## six across the ring); now each gives a seventh, chain-gated on
## completing their own sixth and carrying the kindness seven
## wards onward, a pairing no earlier circuit used and no target
## repeated within the round. State is flags.chests keys only
## (ch3_ask_/ch3_met_/ch3_done_); no save-format change, no new
## voices (lore.gd untouched), existing materials/Chimes exactly
## once. Cozy, ends on light, Chorlings never caged or owned, no
## mystery answered. Journal waymarks registration intentionally
## skipped this wave (journal_waymarks.gd owned by in-flight
## wave 24; coordinator/next wave reconciles the 367 -> 379 total).
## Run: godot --headless --path . --script res://tools/ch3_ward_seventh_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const Ch3 = preload("res://scripts/ch3_lebellia_depth.gd")
var checks := 0
var failures := 0

# Seventh ask -> [giver, target, chain prerequisite (giver's sixth)].
const SEVENTH_ASKS := {
	"ilex_terrace_dispatch_cup": ["lebellia-ilex", "lebellia-myrtle", "ilex_post_petition_shelf"],
	"sapphira_greeting_index_lamps": ["lebellia-sapphira", "lebellia-yarrow", "sapphira_terrace_margin_book"],
	"tern_freight_stencil_lesson": ["lebellia-tern", "lebellia-cask", "tern_pavilion_lesson_greeting"],
	"anise_scout_waypoint_seeds": ["lebellia-anise", "lebellia-rime", "anise_freight_seed_crate"],
	"flint_story_circle_lamp_shade": ["lebellia-flint", "lebellia-bramblette", "flint_chart_glass_cover"],
	"roselle_dispatch_table_orchid": ["lebellia-roselle", "lebellia-ilex", "roselle_story_circle_orchid"],
	"swift_illuminators_parcel_shelf": ["lebellia-swift", "lebellia-sapphira", "swift_dispatch_parcel_shelf"],
	"myrtle_lesson_bench_tea_flask": ["lebellia-myrtle", "lebellia-tern", "myrtle_archive_tea_book"],
	"yarrow_seed_stall_greeting_cards": ["lebellia-yarrow", "lebellia-anise", "yarrow_bench_greeting_cards"],
	"cask_glass_bench_offcut_crates": ["lebellia-cask", "lebellia-flint", "cask_seed_stall_crate_lid"],
	"rime_conservatory_road_chart": ["lebellia-rime", "lebellia-roselle", "rime_glass_bench_road_chart"],
	"bramblette_post_counter_tale": ["lebellia-bramblette", "lebellia-swift", "bramblette_conservatory_tale"],
}

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH3_WARD_SEVENTH_ASKS_FAIL " + label)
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
	# (so no seventh-round target repeats a round 1-6 target), and
	# seventh-round targets are unique within the round.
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
	var seventh_targets := {}
	for quest_id in SEVENTH_ASKS:
		var target: String = SEVENTH_ASKS[quest_id][1]
		check(not seventh_targets.has(target),
			"seventh-round target unique: " + target)
		seventh_targets[target] = quest_id
	for quest_id in SEVENTH_ASKS:
		check(Ch3.QUESTS.has(quest_id), "seventh ask exists: " + quest_id)
		if not Ch3.QUESTS.has(quest_id):
			continue
		var quest: Dictionary = Ch3.QUESTS[quest_id]
		var expect: Array = SEVENTH_ASKS[quest_id]
		check(quest.giver == expect[0] and quest.target == expect[1],
			"giver/target: " + quest_id)
		check(str(quest.get("after", "")) == expect[2],
			"chain prerequisite is sixth ask: " + quest_id)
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

	# Full playthrough: testimonies first, seventh asks locked until
	# the giver's sixth errand completes, then each plays end to end.
	var flags := fresh_flags()
	var save_keys := flags.keys()
	for source in Ch3.VOICE_BY_SOURCE:
		var talk: Dictionary = Ch3.converse(flags, source)
		check(talk.testimony, "testimony recorded: " + source)
	for quest_id in SEVENTH_ASKS:
		check(Ch3.state(flags, quest_id) == "locked",
			"seventh ask chain-locked at start: " + quest_id)
	for quest_id in SEVENTH_ASKS:
		var chain: Array = []
		var cursor: String = SEVENTH_ASKS[quest_id][2]
		while cursor != "":
			chain.push_front(cursor)
			cursor = str(Ch3.QUESTS[cursor].get("after", ""))
		check(chain.size() == 6, "six-deep chain before seventh: " + quest_id)
		for i in chain.size():
			var done_line := play_errand(flags, chain[i])
			if i < chain.size() - 1:
				check(Ch3.state(flags, quest_id) == "locked",
					"seventh ask still locked mid-chain: " + quest_id)
			else:
				check(not done_line.contains(str(Ch3.QUESTS[quest_id].name)),
					"one thing per conversation: " + quest_id)
		check(Ch3.state(flags, quest_id) == "offer",
			"seventh ask opens after sixth completes: " + quest_id)
	for quest_id in SEVENTH_ASKS:
		play_errand(flags, quest_id)
		var giver_source := source_of(str(Ch3.QUESTS[quest_id].giver))
		var coins_before: int = flags.coins
		var again: Dictionary = Ch3.converse(flags, giver_source)
		check(flags.coins == coins_before,
			"exactly-once coins (eighth ask may now offer): " + quest_id)
	check(flags.keys() == save_keys, "no new save fields")
	for key in flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ch3_"),
			"chests-only state: " + str(key))
	check("bramble" in flags.testimonies, "existing testimony untouched")
	check(flags.testimonies.size() == 13, "testimonies + prior")

	# Save-rollback shape: a snapshot taken before accepting a
	# seventh ask restores cleanly (accept state is chests-only, so
	# rolling back the array undoes accept/met/complete and the
	# one-time reward together).
	var snap := fresh_flags()
	for source in Ch3.VOICE_BY_SOURCE:
		snap.testimonies.append(Ch3.voice_for(source))
	var cursor2: String = SEVENTH_ASKS["ilex_terrace_dispatch_cup"][2]
	while cursor2 != "":
		snap.chests.append(Ch3.done_key(cursor2))
		cursor2 = str(Ch3.QUESTS[cursor2].get("after", ""))
	var before_chests: Array = snap.chests.duplicate()
	var before_coins: int = snap.coins
	play_errand(snap, "ilex_terrace_dispatch_cup")
	check(snap.coins > before_coins, "reward granted before rollback")
	snap.chests = before_chests
	snap.coins = before_coins
	check(Ch3.state(snap, "ilex_terrace_dispatch_cup") == "offer",
		"rollback restores offer state")

	# Old-save shape: testimonies + first-through-sixth done keys
	# only (a pre-seventh-asks save) offers the seventh asks; a save
	# with neither stays locked, failing closed; malformed flags no-op.
	var old := fresh_flags()
	for source in Ch3.VOICE_BY_SOURCE:
		old.testimonies.append(Ch3.voice_for(source))
	for quest_id in SEVENTH_ASKS:
		var cursor: String = SEVENTH_ASKS[quest_id][2]
		while cursor != "":
			old.chests.append(Ch3.done_key(cursor))
			cursor = str(Ch3.QUESTS[cursor].get("after", ""))
	for quest_id in SEVENTH_ASKS:
		check(Ch3.state(old, quest_id) == "offer",
			"old save seventh ask offer: " + quest_id)
	var empty := fresh_flags()
	check(Ch3.state(empty, "ilex_terrace_dispatch_cup") == "locked",
		"no testimony + no chain = locked")
	check(not Ch3.converse({}, "crown").changed, "malformed flags no-op")
	check(Ch3.state(empty, "no_such_quest") == "", "unknown quest state empty")
	print("CH3_WARD_SEVENTH_ASKS_SMOKE checks=%d failures=%d" % [checks, failures])
	quit(1 if failures > 0 else 0)
