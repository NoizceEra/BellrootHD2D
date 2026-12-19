extends SceneTree
## Chapter III depth (wave 9): Lebellia ward second asks. All twelve
## ward residents already gave one after-gated errand to the next
## ward (wave 4); now each gives a second, chain-gated on completing
## their own first errand and carrying the kindness two wards
## onward, so the ring gains new pairings. State is flags.chests
## keys only; no save-format change, no new voices (lore.gd
## untouched). Cozy, ends on light, Chorlings never caged, the
## calendar quarrel stays a human argument, no mystery answered.
## Run: godot --headless --path . --script res://tools/ch3_ward_second_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const Depth = preload("res://scripts/ch3_lebellia_depth.gd")
var checks := 0
var failures := 0

# Second ask -> [giver, target, chain prerequisite (giver's first)].
const SECOND_ASKS := {
	"ilex_titles_read_aloud": ["lebellia-ilex", "lebellia-tern", "ilex_petition_margin"],
	"sapphira_seed_packet_labels": ["lebellia-sapphira", "lebellia-anise", "sapphira_apprentice_page"],
	"tern_bench_pane": ["lebellia-tern", "lebellia-flint", "tern_seed_lesson"],
	"anise_fern_corner_seedlings": ["lebellia-anise", "lebellia-roselle", "anise_lantern_pane"],
	"flint_counter_bell": ["lebellia-flint", "lebellia-swift", "flint_conservatory_glass"],
	"roselle_terrace_fern": ["lebellia-roselle", "lebellia-myrtle", "roselle_post_orchid"],
	"swift_pavilion_parcel_shelf": ["lebellia-swift", "lebellia-yarrow", "swift_tea_for_couriers"],
	"myrtle_freight_tea": ["lebellia-myrtle", "lebellia-cask", "myrtle_greeting_cup"],
	"yarrow_scout_greeting": ["lebellia-yarrow", "lebellia-rime", "yarrow_freight_greeting"],
	"cask_story_circle_crates": ["lebellia-cask", "lebellia-bramblette", "cask_chart_weight"],
	"rime_dispatch_blanks": ["lebellia-rime", "lebellia-ilex", "rime_story_chart"],
	"bramblette_margin_lamp": ["lebellia-bramblette", "lebellia-sapphira", "bramblette_petition_tale"],
}

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH3_WARD_SECOND_ASKS_FAIL " + label)
		print("FAIL ", label)

func fresh_flags() -> Dictionary:
	return {"chests": [], "testimonies": ["bramble"], "bag": {}, "coins": 40}

func source_of(voice_id: String) -> String:
	for source in Depth.VOICE_BY_SOURCE:
		if Depth.VOICE_BY_SOURCE[source] == voice_id:
			return source
	return ""

# Play one errand end to end through converse(): accept at the giver,
# carry the word to the target, return for the reward exactly once.
# Returns the completion line so callers can assert what it did not
# also do (one thing per conversation).
func play_errand(flags: Dictionary, quest_id: String) -> String:
	var quest: Dictionary = Depth.QUESTS[quest_id]
	var giver_source := source_of(str(quest.giver))
	var target_source := source_of(str(quest.target))
	check(Depth.state(flags, quest_id) == "offer", "offer before accept: " + quest_id)
	var accept: Dictionary = Depth.converse(flags, giver_source)
	check(accept.changed and str(accept.line).contains(str(quest.name)),
		"accept names errand: " + quest_id)
	check(Depth.state(flags, quest_id) == "seeking", "seeking: " + quest_id)
	var remind: Dictionary = Depth.converse(flags, giver_source)
	check(not remind.changed and str(remind.line).contains(str(quest.remind)),
		"remind without state change: " + quest_id)
	var met: Dictionary = Depth.converse(flags, target_source)
	check(met.changed and str(met.line).contains(str(quest.target_line)),
		"target reply: " + quest_id)
	check(Depth.state(flags, quest_id) == "ready", "ready: " + quest_id)
	var coins_before: int = flags.coins
	var done: Dictionary = Depth.converse(flags, giver_source)
	check(done.changed and Depth.state(flags, quest_id) == "complete",
		"complete on return: " + quest_id)
	check(flags.coins == coins_before + int(quest.coins), "coins once: " + quest_id)
	return str(done.line)

func _init() -> void:
	# Coverage: 24 errands, exactly two per resident, second asks are
	# new pairings (target differs from the first ring's target).
	check(Depth.QUESTS.size() == 132, "132 ward errands (eleventh asks wave 29), got %d" % Depth.QUESTS.size())
	var per_giver := {}
	for quest_id in Depth.QUESTS:
		var giver: String = Depth.QUESTS[quest_id].giver
		per_giver[giver] = int(per_giver.get(giver, 0)) + 1
	check(per_giver.size() == 12, "12 ward givers")
	for giver in per_giver:
		check(per_giver[giver] == 11, "eleven errands per resident (eleventh asks wave 29): " + giver)
	for quest_id in SECOND_ASKS:
		check(Depth.QUESTS.has(quest_id), "second ask exists: " + quest_id)
		if not Depth.QUESTS.has(quest_id):
			continue
		var quest: Dictionary = Depth.QUESTS[quest_id]
		var expect: Array = SECOND_ASKS[quest_id]
		check(quest.giver == expect[0] and quest.target == expect[1],
			"giver/target: " + quest_id)
		check(str(quest.get("after", "")) == expect[2], "chain prerequisite: " + quest_id)
		check(Depth.QUESTS[expect[2]].giver == quest.giver,
			"kindness passed on (prerequisite is giver's first): " + quest_id)
		check(Depth.QUESTS[expect[2]].target != quest.target,
			"new pairing, not first-ring repeat: " + quest_id)
		check(quest.giver != quest.target, "giver != target: " + quest_id)
		check(source_of(str(quest.target)) != "", "target is ward resident: " + quest_id)
		check(Items.ITEMS.has(quest.material) and int(quest.count) > 0
			and int(quest.coins) > 0, "reward valid: " + quest_id)
		for field in ["ask", "remind", "target_line", "done"]:
			var line := str(quest[field])
			check(line.length() >= 60, "dialogue substantive (%s): %s" % [field, quest_id])
			for word in ["Listener", "XII", "Bell maker", "crack", "wall builder",
					"energy source", "Chorling origin", "caged", "owned", "captured",
					"Sedge is dead", "Sedge died"]:
				check(not line.contains(word),
					"guardrail (%s/%s): %s" % [word, field, quest_id])
		var tail := str(quest.done).to_lower()
		check(tail.contains("light") or tail.contains("lantern") or tail.contains("lamp")
			or tail.contains("home") or tail.contains("warm"),
			"ends on a light: " + quest_id)

	# Full playthrough on one save shape: testimonies first, second
	# asks locked until the giver's first errand completes, then each
	# opens and plays end to end. Completing a first errand does not
	# press the second ask into the same conversation.
	var flags := fresh_flags()
	var save_keys := flags.keys()
	for source in Depth.VOICE_BY_SOURCE:
		var talk: Dictionary = Depth.converse(flags, source)
		check(talk.testimony, "testimony recorded: " + source)
	for quest_id in SECOND_ASKS:
		check(Depth.state(flags, quest_id) == "locked",
			"second ask chain-locked at start: " + quest_id)
	for quest_id in SECOND_ASKS:
		var first_id: String = SECOND_ASKS[quest_id][2]
		var done_line := play_errand(flags, first_id)
		check(not done_line.contains(str(Depth.QUESTS[quest_id].name)),
			"one thing per conversation: " + quest_id)
		check(Depth.state(flags, quest_id) == "offer",
			"second ask opens after first completes: " + quest_id)
	for quest_id in SECOND_ASKS:
		play_errand(flags, quest_id)
		var giver_source := source_of(str(Depth.QUESTS[quest_id].giver))
		var coins_before: int = flags.coins
		var again: Dictionary = Depth.converse(flags, giver_source)
		# Wave 13: talking again now offers the third ask; it must
		# not re-pay the second ask's reward.
		check(flags.coins == coins_before
			and not str(again.line).contains(str(Depth.QUESTS[quest_id].done)),
			"no double reward after second ask: " + quest_id)
	# Save shape untouched: same top-level keys, errand state only in
	# ch3_ chest keys, prior testimony preserved.
	check(flags.keys() == save_keys, "no new save fields")
	for key in flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ch3_"),
			"chests-only state: " + str(key))
	check("bramble" in flags.testimonies, "existing testimony untouched")
	check(flags.testimonies.size() == 13, "12 ward testimonies + prior")

	# Old-save shape: a save from before wave 9 (testimonies + first
	# errand done keys only) loads with second asks ready to offer,
	# and a save with neither stays locked and fails closed.
	var old := fresh_flags()
	for source in Depth.VOICE_BY_SOURCE:
		old.testimonies.append(Depth.voice_for(source))
	for quest_id in SECOND_ASKS:
		old.chests.append(Depth.done_key(str(SECOND_ASKS[quest_id][2])))
	for quest_id in SECOND_ASKS:
		check(Depth.state(old, quest_id) == "offer",
			"old save second ask offer: " + quest_id)
	var empty := fresh_flags()
	check(Depth.state(empty, "ilex_titles_read_aloud") == "locked",
		"no testimony + no chain = locked")
	check(not Depth.converse({}, "crown").changed, "malformed flags no-op")
	check(Depth.state(empty, "no_such_quest") == "", "unknown quest state empty")

	print("CH3_WARD_SECOND_ASKS_SMOKE checks=%d failures=%d" % [checks, failures])
	quit(1 if failures > 0 else 0)
