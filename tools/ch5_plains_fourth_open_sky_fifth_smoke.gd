extends SceneTree
## Ch V depth (wave 22): plains neighbours' fourth asks +
## open-sky neighbours' fifth asks -- 13 new chain-gated
## errands. Briar, the Mapkeeper, Aster the courier and Reed
## (ch4_ch5_depth) each give a fourth ask gated on their own
## third, pairings unique within the round and never repeating
## an earlier round for that giver. The nine open-sky residents
## (ch5_open_sky_neighbours) each give a fifth ask gated on
## their own fourth, still crossing between frontier and
## Windgrass; after four rounds the five Windgrass givers have
## visited all four frontier doors, so Otto, Ivo, Mabel and
## Sorrel return full-circle to their first-round neighbours
## (wave-20 Nessa precedent), Nessa reaches her last unvisited
## door (Hollis), and Poppy and Marlowe share Otto, the only
## door either has left. State is flags.chests string keys
## only; no save-format change, no new voices, existing
## materials/Chimes exactly once. Cozy, ends on light,
## Chorlings free, no mystery answered.
## Run: godot --headless --path . --script res://tools/ch5_plains_fourth_open_sky_fifth_smoke.gd
const Items = preload("res://scripts/items.gd")
const Plains = preload("res://scripts/ch4_ch5_depth.gd")
const OpenSky = preload("res://scripts/ch5_open_sky_neighbours.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH5_PLAINS4_OS5_FAIL " + label)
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
	# --- Plains fourth asks: 4 givers x 4 asks, one QUESTS table ---
	check(Plains.QUESTS.size() == 104,
		"66 ch45 errands, got %d" % Plains.QUESTS.size())
	var plains_givers := ["plains-briar", "plains-mapkeeper",
		"windgrass-courier", "windgrass-reed"]
	var per_giver := {}
	var pairings := {}
	for quest_id in Plains.QUESTS:
		var quest: Dictionary = Plains.QUESTS[quest_id]
		var pairing := str(quest.giver) + "->" + str(quest.target)
		check(not pairings.has(pairing),
			"ch45 pairing not repeated: " + pairing)
		pairings[pairing] = quest_id
		if quest.giver in plains_givers:
			if not per_giver.has(quest.giver):
				per_giver[quest.giver] = []
			per_giver[quest.giver].append(quest_id)
	var fourth_targets := {}
	for giver in plains_givers:
		var ids: Array = per_giver.get(giver, [])
		check(ids.size() == 5, giver + " gives five asks, got %d" % ids.size())
		if ids.size() != 5:
			continue
		for round_idx in range(1, 5):
			check(str(Plains.QUESTS[ids[round_idx]].get("after", ""))
				== ids[round_idx - 1],
				giver + " ask %d gated on own previous" % (round_idx + 1))
		var targets := {}
		for quest_id in ids:
			var quest: Dictionary = Plains.QUESTS[quest_id]
			check(not targets.has(quest.target),
				giver + " target not revisited: " + str(quest.target))
			targets[quest.target] = quest_id
		var fourth: Dictionary = Plains.QUESTS[ids[3]]
		check(not fourth_targets.has(fourth.target),
			"plains fourth target unique: " + str(fourth.target))
		fourth_targets[fourth.target] = ids[3]
		check(source_of(Plains, str(fourth.target)) != "",
			"plains fourth target wired: " + ids[3])
		check_quest(fourth, "plains fourth " + ids[3])
		# Gating: locked fresh, locked after testimony, locked
		# while the third is merely seeking; offered once done.
		var flags := fresh()
		var giver_src := source_of(Plains, giver)
		check(Plains.state(flags, ids[3]) == "locked",
			giver + " fourth locked before testimony")
		var first: Dictionary = Plains.converse(flags, giver_src)
		check(first.testimony and flags.chests.is_empty(),
			giver + " first talk records testimony only")
		check(Plains.state(flags, ids[3]) == "locked",
			giver + " fourth locked until third complete")
		# Play the whole chain in order through converse().
		var coins_expect := 0
		for quest_id in ids:
			var quest: Dictionary = Plains.QUESTS[quest_id]
			coins_expect += int(quest.coins)
			var guard := 0
			while Plains.state(flags, quest_id) != "complete" and guard < 12:
				if Plains.state(flags, quest_id) == "seeking":
					if quest_id == ids[3]:
						check(Plains.state(flags, quest_id) == "seeking",
							giver + " fourth seeking after accept")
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
		check(flags.keys().size() == 4, giver + " no new save fields")
		for key in flags.chests:
			check(str(key).begins_with("ch45_"),
				"plains state only ch45_ keys: " + str(key))
		var keys_before: int = flags.chests.size()
		var settled: Dictionary = Plains.converse(flags, giver_src)
		check(not settled.changed and int(flags.coins) == coins_expect
			and flags.chests.size() == keys_before,
			giver + " repeat talk grants nothing twice")

	# --- Open-sky fifth asks: 9, chain-gated on own fourth ---
	check(OpenSky.QUESTS.size() == 9 and OpenSky.SECOND_QUESTS.size() == 9
		and OpenSky.THIRD_QUESTS.size() == 9
		and OpenSky.FOURTH_QUESTS.size() == 9
		and OpenSky.FIFTH_QUESTS.size() == 9,
		"open-sky 9 residents x 5 asks = 45 errands")
	var earlier := {}
	for table in [OpenSky.QUESTS, OpenSky.SECOND_QUESTS,
			OpenSky.THIRD_QUESTS, OpenSky.FOURTH_QUESTS]:
		for quest_id in table:
			var quest: Dictionary = table[quest_id]
			earlier[str(quest.giver) + "->" + str(quest.target)] = quest_id
	# Documented full-circle repeats (see header): the four
	# Windgrass givers who exhausted the frontier doors return
	# to their first-round neighbours; everyone else is new.
	var full_circle := ["otto_strap_for_camp_gate",
		"ivo_thanks_for_bridgehead", "mabel_cushion_for_milestone",
		"sorrel_ribbon_for_lookout"]
	var fifth_givers := {}
	var fifth_targets := {}
	for quest_id in OpenSky.FIFTH_QUESTS:
		var quest: Dictionary = OpenSky.FIFTH_QUESTS[quest_id]
		check(not fifth_givers.has(quest.giver),
			"fifth giver unique: " + str(quest.giver))
		fifth_givers[quest.giver] = quest_id
		# Targets unique except the two documented shares:
		# Otto (Poppy+Marlowe's only unvisited door) and
		# Hollis (Nessa's new door, Sorrel's full circle).
		if str(quest.target) in ["windgrass-otto", "plains-hollis"]:
			check(int(fifth_targets.get(quest.target, 0)) < 2,
				"fifth documented shared target: " + quest_id)
		else:
			check(not fifth_targets.has(quest.target),
				"fifth target unique: " + quest_id)
		fifth_targets[quest.target] = int(fifth_targets.get(quest.target, 0)) + 1
		var pairing := str(quest.giver) + "->" + str(quest.target)
		if quest_id in full_circle:
			check(earlier.has(pairing)
				and str(OpenSky.QUESTS[earlier[pairing]].giver) == str(quest.giver),
				"fifth full-circle repeat is first round: " + quest_id)
		else:
			check(not earlier.has(pairing),
				"fifth pairing new: " + pairing)
		var after := str(quest.get("after", ""))
		check(OpenSky.FOURTH_QUESTS.has(after)
			and OpenSky.FOURTH_QUESTS[after].giver == quest.giver,
			"fifth gated on own fourth: " + quest_id)
		var giver_src := source_of(OpenSky, str(quest.giver))
		var target_src := source_of(OpenSky, str(quest.target))
		check(giver_src != "" and target_src != "",
			"fifth both wired: " + quest_id)
		check(OpenSky.RESIDENTS[giver_src].region
			!= OpenSky.RESIDENTS[target_src].region,
			"fifth crosses regions: " + quest_id)
		check_quest(quest, "open-sky fifth " + quest_id)
		# Gating + playthrough on an old-save shape: testimony
		# heard, first three rounds done, fourth not yet.
		var flags := fresh()
		flags.testimonies.append(str(quest.giver))
		check(OpenSky.fifth_state(flags, quest_id) == "locked",
			"fifth locked before fourth: " + quest_id)
		flags.chests.append(OpenSky.done_key(
			OpenSky.quest_of_giver(str(quest.giver))))
		flags.chests.append(OpenSky.second_done_key(
			OpenSky.second_quest_of_giver(str(quest.giver))))
		flags.chests.append(OpenSky.third_done_key(
			str(OpenSky.FOURTH_QUESTS[after].after)))
		check(OpenSky.fifth_state(flags, quest_id) == "locked",
			"fifth locked while fourth pending: " + quest_id)
		# Complete the fourth through converse(); the fifth must
		# not open on the completing talk, only the next one.
		OpenSky.converse(flags, giver_src) # accept fourth
		OpenSky.converse(flags, source_of(OpenSky,
			str(OpenSky.FOURTH_QUESTS[after].target)))
		OpenSky.converse(flags, giver_src) # complete fourth
		check(OpenSky.fourth_state(flags, after) == "complete",
			"fourth completes: " + quest_id)
		check(OpenSky.fifth_state(flags, quest_id) == "offer",
			"fifth offered after fourth: " + quest_id)
		check(not OpenSky.fifth_ask_key(quest_id) in flags.chests,
			"fifth not auto-accepted: " + quest_id)
		var accept: Dictionary = OpenSky.converse(flags, giver_src)
		check(accept.changed and str(accept.line).contains(str(quest.name)),
			"fifth accept names errand: " + quest_id)
		check(OpenSky.fifth_state(flags, quest_id) == "seeking",
			"fifth seeking: " + quest_id)
		var coins_before: int = flags.coins
		var remind: Dictionary = OpenSky.converse(flags, giver_src)
		check(not remind.changed
			and str(remind.line).contains(str(quest.remind)),
			"fifth remind without state change: " + quest_id)
		var met: Dictionary = OpenSky.converse(flags, target_src)
		check(met.changed and str(met.line).contains(str(quest.target_line)),
			"fifth target reply: " + quest_id)
		check(OpenSky.fifth_state(flags, quest_id) == "ready",
			"fifth ready: " + quest_id)
		# Save-rollback: snapshot the ready state, complete,
		# roll back to the snapshot (failed save), complete
		# again -- the reward is paid once per saved state.
		var snapshot: Dictionary = flags.duplicate(true)
		OpenSky.converse(flags, giver_src)
		check(OpenSky.fifth_state(flags, quest_id) == "complete"
			and int(flags.coins) == coins_before + int(quest.coins),
			"fifth complete, coins once: " + quest_id)
		flags = snapshot
		check(OpenSky.fifth_state(flags, quest_id) == "ready"
			and int(flags.coins) == coins_before,
			"rollback restores ready state unpaid: " + quest_id)
		OpenSky.converse(flags, giver_src)
		check(OpenSky.fifth_state(flags, quest_id) == "complete"
			and int(flags.coins) == coins_before + int(quest.coins),
			"fifth re-complete after rollback pays once: " + quest_id)
		check(int(flags.bag.get(quest.material, 0)) >= int(quest.count),
			"fifth material granted: " + quest_id)
		# Wave 24: repeat talk opens the sixth ask instead of
		# re-paying the fifth; coins must not move.
		var settled: Dictionary = OpenSky.converse(flags, giver_src)
		var sixth_id := OpenSky.sixth_quest_of_giver(str(quest.giver))
		check(settled.changed
			and OpenSky.sixth_state(flags, sixth_id) == "seeking"
			and int(flags.coins) == coins_before + int(quest.coins),
			"fifth no double reward, sixth opens: " + quest_id)
		check(flags.keys().size() == 4,
			"fifth no new save fields: " + quest_id)
		for key in flags.chests:
			check(typeof(key) == TYPE_STRING
				and str(key).begins_with("ch5os_"),
				"ch5os_ chest key: " + str(key))
	check(fifth_givers.size() == 9, "all 9 residents give a fifth ask")

	# Unknown / malformed inputs fail closed.
	var empty := fresh()
	check(OpenSky.fifth_state(empty, "no_such_quest") == "",
		"unknown fifth state empty")
	check(OpenSky.fifth_quest_of_giver("no-such-voice") == "",
		"unknown giver no fifth ask")
	check(not OpenSky.converse({}, "camp_cook").changed,
		"malformed flags no-op")
	print("ch5 plains fourth + open-sky fifth smoke: %d checks, failures: %d"
		% [checks, failures])
	quit(0 if failures == 0 else 1)
