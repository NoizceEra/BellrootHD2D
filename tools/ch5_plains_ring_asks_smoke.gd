extends SceneTree
## Ch V plains second/third asks + Crownland ring fourth asks
## (wave 21): the four plains neighbours in ch4_ch5_depth who
## gave one ask each (Briar, the Mapkeeper, Aster the courier,
## Reed) now give a second and a third, each chain-gated on
## their own previous errand; the twenty Crownland ring
## residents now give a fourth, chain-gated on their own third.
## 28 new errands; pairings unique within each round and never
## repeating an earlier round for that giver. State is
## flags.chests string keys only; no save-format change, no new
## voices, existing materials/Chimes exactly once. Cozy, ends
## on light, Chorlings free, no mystery answered. Journal
## waymarks gather both rounds (284 -> 312 errands).
## Run: godot --headless --path . --script res://tools/ch5_plains_ring_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const Plains = preload("res://scripts/ch4_ch5_depth.gd")
const Ring = preload("res://scripts/ring_resident_depth.gd")
const Waymarks = preload("res://scripts/journal_waymarks.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH5_PLAINS_RING_ASKS_FAIL " + label)
		print("FAIL ", label)

func source_of(m, voice_id: String) -> String:
	for source in m.VOICE_BY_SOURCE:
		if m.VOICE_BY_SOURCE[source] == voice_id:
			return source
	return ""

func fresh() -> Dictionary:
	return {"chests": [], "testimonies": [], "bag": {}, "coins": 0}

func check_quest(quest: Dictionary, label: String) -> void:
	check(quest.giver != quest.target, label + " giver != target")
	for field in ["name", "ask", "remind", "target_line", "done"]:
		check(str(quest.get(field, "")).length() >= 20,
			label + " field substantive: " + field)
	check(Items.ITEMS.has(quest.material)
		and not quest.material in Items.STORY_ITEMS
		and int(quest.count) > 0 and int(quest.coins) > 0,
		label + " reward real, bag-only, positive")
	var done_tail := str(quest.done).to_lower()
	check(done_tail.contains("light") or done_tail.contains("lantern")
		or done_tail.contains("lamp") or done_tail.contains("home")
		or done_tail.contains("warm"), label + " ends on light")
	for word in ["Listener", "XII", "crack", "caged", "owned", "captured"]:
		check(not str(quest.ask).contains(word)
			and not str(quest.done).contains(word),
			label + " answers no mystery: " + word)

func _initialize() -> void:
	# --- Plains: 4 givers x 3 asks in the single QUESTS table ---
	var plains_givers := ["plains-briar", "plains-mapkeeper",
		"windgrass-courier", "windgrass-reed"]
	var per_giver := {}
	var pairings := {}
	for quest_id in Plains.QUESTS:
		var quest: Dictionary = Plains.QUESTS[quest_id]
		var pairing := str(quest.giver) + "->" + str(quest.target)
		check(not pairings.has(pairing),
			"plains/rootside pairing not repeated: " + pairing)
		pairings[pairing] = quest_id
		if quest.giver in plains_givers:
			if not per_giver.has(quest.giver):
				per_giver[quest.giver] = []
			per_giver[quest.giver].append(quest_id)
	check(Plains.QUESTS.size() == 126,
		"126 ch45 errands, got %d" % Plains.QUESTS.size())
	for giver in plains_givers:
		var ids: Array = per_giver.get(giver, [])
		check(ids.size() == 6, giver + " gives six asks, got %d" % ids.size())
		if ids.size() != 6:
			continue
		# Chain: second gated on own first, third on own second;
		# targets distinct across the three rounds.
		check(str(Plains.QUESTS[ids[1]].get("after", "")) == ids[0],
			giver + " second gated on own first")
		check(str(Plains.QUESTS[ids[2]].get("after", "")) == ids[1],
			giver + " third gated on own second")
		check(str(Plains.QUESTS[ids[3]].get("after", "")) == ids[2],
			giver + " fourth gated on own third")
		var targets := {}
		for quest_id in ids:
			var quest: Dictionary = Plains.QUESTS[quest_id]
			check(not targets.has(quest.target),
				giver + " target not revisited: " + str(quest.target))
			targets[quest.target] = quest_id
			check(source_of(Plains, str(quest.target)) != "",
				"plains target wired: " + quest_id)
			check_quest(quest, "plains " + quest_id)
		# Full chain through converse() on fresh flags: testimony,
		# then ask -> deliver -> return, three rounds in order;
		# each next ask stays locked until its prerequisite done.
		var flags := fresh()
		var giver_src := source_of(Plains, giver)
		check(Plains.state(flags, ids[1]) == "locked"
			and Plains.state(flags, ids[2]) == "locked",
			giver + " later asks locked before testimony")
		var first: Dictionary = Plains.converse(flags, giver_src)
		check(first.testimony and flags.chests.is_empty(),
			giver + " first talk records testimony only")
		check(Plains.state(flags, ids[0]) == "offer"
			and Plains.state(flags, ids[1]) == "locked",
			giver + " second locked until first complete")
		var coins_expect := 0
		for quest_id in ids:
			var quest: Dictionary = Plains.QUESTS[quest_id]
			coins_expect += int(quest.coins)
			var guard := 0
			while Plains.state(flags, quest_id) != "complete" and guard < 12:
				if Plains.state(flags, quest_id) == "seeking":
					Plains.converse(flags,
						source_of(Plains, str(quest.target)))
				else:
					Plains.converse(flags, giver_src)
				guard += 1
			check(Plains.state(flags, quest_id) == "complete",
				"plains chain completes: " + quest_id)
		check(int(flags.coins) == coins_expect,
			giver + " coins exactly once: %d == %d"
			% [int(flags.coins), coins_expect])
		for key in flags.chests:
			check(str(key).begins_with("ch45_"),
				"plains state only ch45_ keys: " + str(key))
		var keys_before: int = flags.chests.size()
		Plains.converse(flags, giver_src)
		check(int(flags.coins) == coins_expect
			and flags.chests.size() == keys_before,
			giver + " repeat talk grants nothing twice")

	# --- Ring: 20 fourth asks, new pairings, chain-gated ---
	check(Ring.FOURTH_QUESTS.size() == 20,
		"20 ring fourth asks, got %d" % Ring.FOURTH_QUESTS.size())
	var earlier := {}
	for table in [Ring.QUESTS, Ring.SECOND_QUESTS, Ring.THIRD_QUESTS]:
		for quest_id in table:
			var quest: Dictionary = table[quest_id]
			earlier[str(quest.giver) + "->" + str(quest.target)] = quest_id
	var fourth_givers := {}
	var fourth_targets := {}
	for quest_id in Ring.FOURTH_QUESTS:
		var quest: Dictionary = Ring.FOURTH_QUESTS[quest_id]
		var pairing := str(quest.giver) + "->" + str(quest.target)
		check(not earlier.has(pairing),
			"ring fourth pairing new: " + pairing)
		check(not fourth_givers.has(quest.giver),
			"ring fourth giver unique: " + str(quest.giver))
		check(not fourth_targets.has(quest.target),
			"ring fourth target unique: " + str(quest.target))
		fourth_givers[quest.giver] = quest_id
		fourth_targets[quest.target] = quest_id
		var after := str(quest.get("after", ""))
		check(Ring.THIRD_QUESTS.has(after)
			and Ring.THIRD_QUESTS[after].giver == quest.giver,
			"ring fourth gated on own third: " + quest_id)
		check(source_of(Ring, str(quest.giver)) != ""
			and source_of(Ring, str(quest.target)) != "",
			"ring fourth both wired: " + quest_id)
		check_quest(quest, "ring " + quest_id)
		# Play it: locked before testimony/third, then the full
		# offer -> deliver -> return through converse(), with the
		# earlier rounds seeded complete (old-save shape).
		var flags := fresh()
		check(Ring.fourth_state(flags, quest_id) == "locked",
			"ring fourth locked fresh: " + quest_id)
		flags.testimonies.append(quest.giver)
		check(Ring.fourth_state(flags, quest_id) == "locked",
			"ring fourth locked until third done: " + quest_id)
		flags.chests.append(Ring.done_key(
			str(Ring.SECOND_QUESTS[
				str(Ring.THIRD_QUESTS[after].after)].after)))
		flags.chests.append(Ring.second_done_key(
			str(Ring.THIRD_QUESTS[after].after)))
		flags.chests.append(Ring.third_done_key(after))
		check(Ring.fourth_state(flags, quest_id) == "offer",
			"ring fourth offers after third: " + quest_id)
		var giver_src := source_of(Ring, str(quest.giver))
		var target_src := source_of(Ring, str(quest.target))
		var guard := 0
		while Ring.fourth_state(flags, quest_id) != "complete" and guard < 12:
			if Ring.fourth_state(flags, quest_id) == "seeking":
				Ring.converse(flags, target_src)
			else:
				Ring.converse(flags, giver_src)
			guard += 1
		check(Ring.fourth_state(flags, quest_id) == "complete",
			"ring fourth completes: " + quest_id)
		check(int(flags.coins) == int(quest.coins),
			"ring fourth coins exactly once: " + quest_id)
		check(int(flags.bag.get(quest.material, 0)) == int(quest.count),
			"ring fourth material granted: " + quest_id)
		for key in flags.chests:
			check(str(key).begins_with("ring_"),
				"ring state only ring_ keys: " + str(key))
		# Wave 24: repeat talk opens the fifth ask instead of
		# re-paying the fourth; coins must not move.
		Ring.converse(flags, giver_src)
		var fifth_id := Ring.fifth_quest_of_giver(str(quest.giver))
		check(int(flags.coins) == int(quest.coins)
			and Ring.fifth_state(flags, fifth_id) == "seeking",
			"ring fourth no double reward, fifth opens: " + quest_id)

	# Journal waymarks gather both new rounds.
	var totals: Dictionary = Waymarks.summary(fresh())
	check(totals.total == 540, "journal total 540, got %d" % totals.total)
	var seen := {}
	for row in Waymarks.entries(fresh()):
		seen[row.family + "/" + row.id] = true
	for quest_id in Ring.FOURTH_QUESTS:
		check(seen.has("ring/" + quest_id),
			"journal lists ring fourth: " + quest_id)
	for giver in plains_givers:
		for quest_id in per_giver.get(giver, []):
			check(seen.has("rootside/" + quest_id),
				"journal lists plains ask: " + quest_id)
	print("ch5 plains + ring asks smoke: %d checks, failures: %d"
		% [checks, failures])
	quit(0 if failures == 0 else 1)
