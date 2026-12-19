extends SceneTree
## Chapter III depth (wave 22): fifth asks for Lebellia's twelve
## ward residents. Each already gave four chain-gated errands
## (next ward, two onward, three onward, four onward); now each
## gives a fifth, chain-gated on completing their own fourth and
## carrying the kindness five wards onward, a pairing no earlier
## circuit used and no target repeated within the round.
## State is flags.chests keys only (ch3_ask_/ch3_met_/ch3_done_);
## no save-format change, no new voices (lore.gd untouched),
## existing materials/Chimes exactly once. Cozy, ends on light,
## Chorlings never caged or owned, no mystery answered.
## Run: godot --headless --path . --script res://tools/ch3_ward_fifth_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const Ch3 = preload("res://scripts/ch3_lebellia_depth.gd")
var checks := 0
var failures := 0

# Fifth ask -> [giver, target, chain prerequisite (giver's fourth)].
const FIFTH_ASKS := {
	"ilex_conservatory_petition_bench": ["lebellia-ilex", "lebellia-roselle", "ilex_reading_pane"],
	"sapphira_parcel_margin_notes": ["lebellia-sapphira", "lebellia-swift", "sapphira_plant_labels"],
	"tern_terrace_mending_bench": ["lebellia-tern", "lebellia-myrtle", "tern_knot_lesson_post"],
	"anise_pavilion_seed_greeting": ["lebellia-anise", "lebellia-yarrow", "anise_terrace_herbs"],
	"flint_freight_lantern_glass": ["lebellia-flint", "lebellia-cask", "flint_pavilion_pane"],
	"roselle_chart_desk_fern": ["lebellia-roselle", "lebellia-rime", "roselle_freight_fern"],
	"swift_story_circle_waybills": ["lebellia-swift", "lebellia-bramblette", "swift_watch_weather_notes"],
	"myrtle_dispatch_tea_flask": ["lebellia-myrtle", "lebellia-ilex", "myrtle_story_circle_tea"],
	"yarrow_greeting_margin_cards": ["lebellia-yarrow", "lebellia-sapphira", "yarrow_petitioner_greetings"],
	"cask_lesson_bench_crates": ["lebellia-cask", "lebellia-tern", "cask_margin_paper"],
	"rime_seed_stall_road_notes": ["lebellia-rime", "lebellia-anise", "rime_chart_lesson"],
	"bramblette_bench_tale_lamp": ["lebellia-bramblette", "lebellia-flint", "bramblette_seed_stall_tale"],
}

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH3_WARD_FIFTH_ASKS_FAIL " + label)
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
	# Coverage: 60 errands, five per resident, no pairing repeated
	# (so no fifth-round target repeats a round 1-4 target), and
	# fifth-round targets are unique within the round.
	check(Ch3.QUESTS.size() == 132, "132 ward errands (eleventh asks wave 29), got %d" % Ch3.QUESTS.size())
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
	var fifth_targets := {}
	for quest_id in FIFTH_ASKS:
		var target: String = FIFTH_ASKS[quest_id][1]
		check(not fifth_targets.has(target),
			"fifth-round target unique: " + target)
		fifth_targets[target] = quest_id
	for quest_id in FIFTH_ASKS:
		check(Ch3.QUESTS.has(quest_id), "fifth ask exists: " + quest_id)
		if not Ch3.QUESTS.has(quest_id):
			continue
		var quest: Dictionary = Ch3.QUESTS[quest_id]
		var expect: Array = FIFTH_ASKS[quest_id]
		check(quest.giver == expect[0] and quest.target == expect[1],
			"giver/target: " + quest_id)
		check(str(quest.get("after", "")) == expect[2],
			"chain prerequisite is fourth ask: " + quest_id)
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

	# Full playthrough: testimonies first, fifth asks locked until
	# the giver's fourth errand completes, then each plays end to end.
	var flags := fresh_flags()
	var save_keys := flags.keys()
	for source in Ch3.VOICE_BY_SOURCE:
		var talk: Dictionary = Ch3.converse(flags, source)
		check(talk.testimony, "testimony recorded: " + source)
	for quest_id in FIFTH_ASKS:
		check(Ch3.state(flags, quest_id) == "locked",
			"fifth ask chain-locked at start: " + quest_id)
	for quest_id in FIFTH_ASKS:
		var fourth_id: String = FIFTH_ASKS[quest_id][2]
		var third_id := str(Ch3.QUESTS[fourth_id].get("after", ""))
		var second_id := str(Ch3.QUESTS[third_id].get("after", ""))
		var first_id := str(Ch3.QUESTS[second_id].get("after", ""))
		play_errand(flags, first_id)
		play_errand(flags, second_id)
		play_errand(flags, third_id)
		check(Ch3.state(flags, quest_id) == "locked",
			"fifth ask still locked after third completes: " + quest_id)
		var done_line := play_errand(flags, fourth_id)
		check(not done_line.contains(str(Ch3.QUESTS[quest_id].name)),
			"one thing per conversation: " + quest_id)
		check(Ch3.state(flags, quest_id) == "offer",
			"fifth ask opens after fourth completes: " + quest_id)
	for quest_id in FIFTH_ASKS:
		play_errand(flags, quest_id)
		var giver_source := source_of(str(Ch3.QUESTS[quest_id].giver))
		var coins_before: int = flags.coins
		var again: Dictionary = Ch3.converse(flags, giver_source)
		check(flags.coins == coins_before
			and not str(again.line).contains(str(Ch3.QUESTS[quest_id].done)),
			"exactly-once, sixth ask may open: " + quest_id)
	check(flags.keys() == save_keys, "no new save fields")
	for key in flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ch3_"),
			"chests-only state: " + str(key))
	check("bramble" in flags.testimonies, "existing testimony untouched")
	check(flags.testimonies.size() == 13, "testimonies + prior")

	# Old-save shape: testimonies + first/second/third/fourth done
	# keys only (a pre-wave-22 save) offers the fifth asks; a save with
	# neither stays locked, failing closed; malformed flags no-op.
	var old := fresh_flags()
	for source in Ch3.VOICE_BY_SOURCE:
		old.testimonies.append(Ch3.voice_for(source))
	for quest_id in FIFTH_ASKS:
		var fourth_id: String = FIFTH_ASKS[quest_id][2]
		var third_id := str(Ch3.QUESTS[fourth_id].get("after", ""))
		var second_id := str(Ch3.QUESTS[third_id].get("after", ""))
		old.chests.append(Ch3.done_key(str(Ch3.QUESTS[second_id].get("after", ""))))
		old.chests.append(Ch3.done_key(second_id))
		old.chests.append(Ch3.done_key(third_id))
		old.chests.append(Ch3.done_key(fourth_id))
	for quest_id in FIFTH_ASKS:
		check(Ch3.state(old, quest_id) == "offer",
			"old save fifth ask offer: " + quest_id)
	var empty := fresh_flags()
	check(Ch3.state(empty, "ilex_conservatory_petition_bench") == "locked",
		"no testimony + no chain = locked")
	check(not Ch3.converse({}, "crown").changed, "malformed flags no-op")
	check(Ch3.state(empty, "no_such_quest") == "", "unknown quest state empty")
	print("CH3_WARD_FIFTH_ASKS_SMOKE checks=%d failures=%d" % [checks, failures])
	quit(1 if failures > 0 else 0)
