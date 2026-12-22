extends SceneTree
## Wave 27 story errands: Lebellia ward ninth asks (12, nine
## wards onward, chain-gated on each giver's eighth; the eighth
## round landed in #440 while this wave was in flight, so this
## slice does the next missing round) plus Ch I
## core fifth asks (tansy/puddle/barley/bramble) and guardian-road
## keepers fourth + fifth asks (morel/wick/frost/cog were one
## round behind at three, so both rounds land, level with the
## core at five). 24 new chain-gated errands; ward errands
## 96 -> 108, journal waymarks 552 -> 573 (564 ward ninth + 9 open-sky seventh registration), Items quests 138 -> 150.
## Every pairing is new for its giver, ninth-round targets are
## visited once, state lives only in flags.chests string keys
## (ward) / existing quest fields (core/keepers, no save-format
## change), and nothing here settles a mystery. Chorlings come
## and go as they please; every errand ends on light/home/warm.
## Run: godot --headless --path . --script res://tools/wave27_ward_ninth_core_keepers_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const Ch3 = preload("res://scripts/ch3_lebellia_depth.gd")
const Waymarks = preload("res://scripts/journal_waymarks.gd")
var checks := 0
var failures := 0

# Ninth ask -> [giver, target, chain prerequisite (giver's eighth)].
const NINTH_ASKS := {
	"ilex_freight_petition_box": ["lebellia-ilex", "lebellia-cask", "ilex_pavilion_petition_greeting"],
	"sapphira_chart_margin_lamps": ["lebellia-sapphira", "lebellia-rime", "sapphira_freight_name_plates"],
	"tern_story_bench_tale": ["lebellia-tern", "lebellia-bramblette", "tern_scout_bench_chart"],
	"anise_dispatch_seed_bowl": ["lebellia-anise", "lebellia-ilex", "anise_story_circle_seed_bowl"],
	"flint_archive_lamp_shade": ["lebellia-flint", "lebellia-sapphira", "flint_dispatch_lamp_shade"],
	"roselle_bench_fern": ["lebellia-roselle", "lebellia-tern", "roselle_archive_fern"],
	"swift_seed_stall_parcel_shelf": ["lebellia-swift", "lebellia-anise", "swift_lesson_bench_parcel_shelf"],
	"myrtle_glass_bench_tea": ["lebellia-myrtle", "lebellia-flint", "myrtle_seed_stall_tea_flask"],
	"yarrow_conservatory_greeting_cards": ["lebellia-yarrow", "lebellia-roselle", "yarrow_glass_bench_greeting_cards"],
	"cask_post_counter_crates": ["lebellia-cask", "lebellia-swift", "cask_conservatory_crate_bench"],
	"rime_terrace_road_chart": ["lebellia-rime", "lebellia-myrtle", "rime_post_counter_chart"],
	"bramblette_pavilion_tale": ["lebellia-bramblette", "lebellia-yarrow", "bramblette_terrace_tale"],
}

# Items ask -> [prerequisite, giver].
const ITEM_ASKS := {
	"tansy_bench_lantern": ["tansy_bench_cushions", "tansy"],
	"puddle_fifth_cup_shelf": ["puddle_fourth_chair", "puddle"],
	"barley_orchard_gate_lantern": ["barley_hollow_lantern", "barley"],
	"bramble_spare_glove_lantern": ["bramble_gloves_claimed", "bramble"],
	"morel_glowcap_path_stones": ["morel_glowcap_bed", "morel"],
	"wick_spare_wick_lantern": ["wick_lantern_bench", "wick"],
	"frost_doorstep_bench": ["frost_doorstep_windbreak", "frost"],
	"cog_village_lantern_round": ["cog_jar_crate", "cog"],
	"morel_hearth_steep_shelf": ["morel_glowcap_path_stones", "morel"],
	"wick_fog_bell_rope": ["wick_spare_wick_lantern", "wick"],
	"frost_hearth_kettle": ["frost_doorstep_bench", "frost"],
	"cog_bench_lantern_stand": ["cog_village_lantern_round", "cog"],
}

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("WAVE27_ASKS_FAIL " + label)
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
	# Coverage: 108 ward errands, nine per resident, no pairing
	# repeated, ninth-round targets unique within the round.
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
		check(per_giver[giver] == 11, "eleven errands per resident (eleventh asks): " + giver)
	var ninth_targets := {}
	for quest_id in NINTH_ASKS:
		var target: String = NINTH_ASKS[quest_id][1]
		check(not ninth_targets.has(target),
			"ninth-round target unique: " + target)
		ninth_targets[target] = quest_id
	for quest_id in NINTH_ASKS:
		check(Ch3.QUESTS.has(quest_id), "ninth ask exists: " + quest_id)
		if not Ch3.QUESTS.has(quest_id):
			continue
		var quest: Dictionary = Ch3.QUESTS[quest_id]
		var expect: Array = NINTH_ASKS[quest_id]
		check(quest.giver == expect[0] and quest.target == expect[1],
			"giver/target: " + quest_id)
		check(str(quest.get("after", "")) == expect[2],
			"chain prerequisite is eighth ask: " + quest_id)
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

	# Full playthrough: testimonies first, ninth asks locked until
	# the giver's eighth errand completes, then each plays end to end.
	var flags := fresh_flags()
	var save_keys := flags.keys()
	for source in Ch3.VOICE_BY_SOURCE:
		var talk: Dictionary = Ch3.converse(flags, source)
		check(talk.testimony, "testimony recorded: " + source)
	for quest_id in NINTH_ASKS:
		check(Ch3.state(flags, quest_id) == "locked",
			"ninth ask chain-locked at start: " + quest_id)
	for quest_id in NINTH_ASKS:
		var chain: Array = []
		var cursor: String = NINTH_ASKS[quest_id][2]
		while cursor != "":
			chain.push_front(cursor)
			cursor = str(Ch3.QUESTS[cursor].get("after", ""))
		check(chain.size() == 8, "eight-deep chain before ninth: " + quest_id)
		for i in chain.size():
			var done_line := play_errand(flags, chain[i])
			if i < chain.size() - 1:
				check(Ch3.state(flags, quest_id) == "locked",
					"ninth ask still locked mid-chain: " + quest_id)
			else:
				check(not done_line.contains(str(Ch3.QUESTS[quest_id].name)),
					"one thing per conversation: " + quest_id)
		check(Ch3.state(flags, quest_id) == "offer",
			"ninth ask opens after eighth completes: " + quest_id)
	for quest_id in NINTH_ASKS:
		play_errand(flags, quest_id)
		var giver_source := source_of(str(Ch3.QUESTS[quest_id].giver))
		var coins_before: int = flags.coins
		var again: Dictionary = Ch3.converse(flags, giver_source)
		check(flags.coins == coins_before
			and not str(again.line).contains(str(Ch3.QUESTS[quest_id].done)),
			"exactly-once coins (tenth ask may now offer, wave 28): " + quest_id)
	check(flags.keys() == save_keys, "no new save fields")
	for key in flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ch3_"),
			"chests-only state: " + str(key))
	check("bramble" in flags.testimonies, "existing testimony untouched")
	check(flags.testimonies.size() == 13, "testimonies + prior")

	# Old-save shape: testimonies + first-through-eighth done keys
	# only (a pre-ninth-asks save) offers the ninth asks; a save
	# with neither stays locked, failing closed; malformed flags no-op.
	var old := fresh_flags()
	for source in Ch3.VOICE_BY_SOURCE:
		old.testimonies.append(Ch3.voice_for(source))
	for quest_id in NINTH_ASKS:
		var cursor: String = NINTH_ASKS[quest_id][2]
		while cursor != "":
			old.chests.append(Ch3.done_key(cursor))
			cursor = str(Ch3.QUESTS[cursor].get("after", ""))
	for quest_id in NINTH_ASKS:
		check(Ch3.state(old, quest_id) == "offer",
			"old save ninth ask offer: " + quest_id)
	var empty := fresh_flags()
	check(Ch3.state(empty, "ilex_freight_petition_box") == "locked",
		"no testimony + no chain = locked")
	check(not Ch3.converse({}, "crown").changed, "malformed flags no-op")
	check(Ch3.state(empty, "no_such_quest") == "", "unknown quest state empty")

	# Ch I core fifth + keepers fourth/fifth asks in Items.QUESTS.
	check(Items.QUESTS.size() == 294,
		"Items quests 294, got %d" % Items.QUESTS.size())
	for quest_id in ITEM_ASKS:
		check(Items.QUESTS.has(quest_id), quest_id + " exists")
		if not Items.QUESTS.has(quest_id):
			continue
		var quest: Dictionary = Items.QUESTS[quest_id]
		check(str(quest.giver) == ITEM_ASKS[quest_id][1],
			quest_id + " giver")
		check(ITEM_ASKS[quest_id][0] in quest.get("after", []),
			quest_id + " after own previous")
		check(Items.QUESTS.has(ITEM_ASKS[quest_id][0])
			and str(Items.QUESTS[ITEM_ASKS[quest_id][0]].giver)
				== str(quest.giver),
			quest_id + " prerequisite is giver's own")
		check(str(quest.kind) == "bring"
			and str(quest.target) in ["bark", "mist", "pith", "feather", "spark"]
			and int(quest.count) == 5 and int(quest.coins) > 0
			and int(quest.xp) > 0,
			quest_id + " bring shape")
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
		check(count == 23, giver + " gives twenty-three asks, got %d" % count)

	# Journal gathers the whole road: 664 errands, ninth asks
	# listed under the lebellia family (132 after ward eleventh).
	var totals: Dictionary = Waymarks.summary({})
	check(totals.total == 1435, "journal total 1381, got %d" % totals.total)
	var seen := {}
	var lebellia_rows := 0
	for row in Waymarks.entries({}):
		seen[row.family + "/" + row.id] = true
		if row.family == "lebellia":
			lebellia_rows += 1
	check(lebellia_rows == 132, "lebellia journal rows 132, got %d" % lebellia_rows)
	for quest_id in NINTH_ASKS:
		check(seen.has("lebellia/" + quest_id),
			"journal lists ninth ask: " + quest_id)
	print("wave27_ward_ninth_core_keepers_asks_smoke: %d checks, %d failures"
		% [checks, failures])
	quit(1 if failures > 0 else 0)
