extends SceneTree
## Chapter V open-sky neighbours seventh asks (9): chain-gated
## on each giver's own sixth errand (sixth landed wave 24, #422).
## Cross-region pairings were exhausted in five rounds and the
## sixth passed kindness home-side; the seventh continues
## home-side to a same-side neighbour no earlier round used,
## each target visited once. State lives only in flags.chests
## string keys (ch5os_ask7_/met7_/done7_); no save-format
## change, old saves load untouched, nothing settles a mystery.
## Run: godot --headless --path . --script res://tools/ch5_open_sky_seventh_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const Depth = preload("res://scripts/ch5_open_sky_neighbours.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH5_OS7_FAIL " + label)
		print("FAIL ", label)

func source_of(voice_id: String) -> String:
	for source in Depth.VOICE_BY_SOURCE:
		if Depth.VOICE_BY_SOURCE[source] == voice_id:
			return source
	return ""

# Done keys for rounds 1-6 of one giver's chain, walking "after".
func prior_done_keys(seventh_id: String) -> Array:
	var rounds := [Depth.QUESTS, Depth.SECOND_QUESTS, Depth.THIRD_QUESTS,
		Depth.FOURTH_QUESTS, Depth.FIFTH_QUESTS, Depth.SIXTH_QUESTS]
	var done_fns := [Depth.done_key, Depth.second_done_key,
		Depth.third_done_key, Depth.fourth_done_key,
		Depth.fifth_done_key, Depth.sixth_done_key]
	var keys: Array = []
	var after := str(Depth.SEVENTH_QUESTS[seventh_id].after)
	for round_idx in range(5, -1, -1):
		keys.append(done_fns[round_idx].call(after))
		if round_idx > 0:
			after = str(rounds[round_idx][after].after)
	return keys

func _init() -> void:
	check(Depth.SEVENTH_QUESTS.size() == 9, "9 seventh errands")
	# Pairing audit: no repeat of any earlier round, same-side,
	# each target once, one errand per giver.
	var used := {}
	for dict in [Depth.QUESTS, Depth.SECOND_QUESTS, Depth.THIRD_QUESTS,
			Depth.FOURTH_QUESTS, Depth.FIFTH_QUESTS, Depth.SIXTH_QUESTS]:
		for quest_id in dict:
			var quest: Dictionary = dict[quest_id]
			used[str(quest.giver) + ">" + str(quest.target)] = true
	var givers := {}
	var targets := {}
	for quest_id in Depth.SEVENTH_QUESTS:
		var quest: Dictionary = Depth.SEVENTH_QUESTS[quest_id]
		var pair := str(quest.giver) + ">" + str(quest.target)
		check(not used.has(pair), "pairing new: " + pair)
		check(quest.giver != quest.target, "giver != target: " + quest_id)
		check(not givers.has(quest.giver), "one per giver: " + quest_id)
		givers[quest.giver] = true
		check(not targets.has(quest.target), "target once: " + str(quest.target))
		targets[quest.target] = true
		check(Depth.RESIDENTS[source_of(str(quest.giver))].region
			== Depth.RESIDENTS[source_of(str(quest.target))].region,
			"home-side pairing: " + quest_id)
		check(Depth.SIXTH_QUESTS.has(str(quest.after))
			and str(Depth.SIXTH_QUESTS[str(quest.after)].giver) == str(quest.giver),
			"after is giver's own sixth: " + quest_id)
		for field in ["name", "ask", "remind", "target_line", "done"]:
			check(str(quest[field]).length() > 20,
				field + " authored: " + quest_id)
		var blob := (str(quest.ask) + str(quest.target_line)
			+ str(quest.done)).to_lower()
		for banned in ["cage", "caged", "listener is", "bell maker",
				"who built", "xii", "sender"]:
			check(not blob.contains(banned),
				"no banned content " + banned + ": " + quest_id)
		check(blob.contains("lamp") or blob.contains("lantern")
			or blob.contains("light") or blob.contains("glow")
			or blob.contains("warm"), "ends on light: " + quest_id)
		check(Items.ITEMS.has(quest.material)
			and not quest.material in Items.STORY_ITEMS
			and int(quest.count) > 0 and int(quest.coins) > 0,
			"reward real and positive: " + quest_id)
	check(givers.size() == 9 and targets.size() == 9,
		"all 9 give and receive once")

	for quest_id in Depth.SEVENTH_QUESTS:
		var quest: Dictionary = Depth.SEVENTH_QUESTS[quest_id]
		var giver_source := source_of(str(quest.giver))
		var target_source := source_of(str(quest.target))
		# Locked before sixth done (existing-save shape: no
		# seventh keys at all), offer once sixth is complete.
		var flags := {"chests": [], "testimonies": [quest.giver, quest.target],
			"bag": {}, "coins": 40}
		check(Depth.seventh_state(flags, quest_id) == "locked",
			"locked before sixth: " + quest_id)
		flags.chests = prior_done_keys(quest_id)
		check(Depth.seventh_state(flags, quest_id) == "offer",
			"offer after sixth: " + quest_id)
		# Offer / accept / remind / meet / complete via converse.
		var accept: Dictionary = Depth.converse(flags, giver_source)
		check(accept.changed and str(accept.line).contains(str(quest.name))
			and Depth.seventh_state(flags, quest_id) == "seeking",
			"accept names errand: " + quest_id)
		check(Depth.seventh_ask_key(quest_id) in flags.chests,
			"ask7 key recorded: " + quest_id)
		var remind: Dictionary = Depth.converse(flags, giver_source)
		check(not remind.changed and str(remind.line).contains(str(quest.remind)),
			"remind without state change: " + quest_id)
		var met: Dictionary = Depth.converse(flags, target_source)
		check(met.changed and str(met.line).contains(str(quest.target_line))
			and Depth.seventh_state(flags, quest_id) == "ready",
			"target reply, ready: " + quest_id)
		# Save-rollback: snapshot before completion; completing
		# from the snapshot pays exactly once, and a repeat talk
		# after completion pays nothing again.
		var snapshot: Dictionary = flags.duplicate(true)
		var coins_before: int = flags.coins
		var done: Dictionary = Depth.converse(flags, giver_source)
		check(done.changed and Depth.seventh_state(flags, quest_id) == "complete"
			and flags.coins == coins_before + int(quest.coins),
			"complete pays once: " + quest_id)
		check(int(flags.bag.get(quest.material, 0)) >= int(quest.count),
			"material granted: " + quest_id)
		var settled: Dictionary = Depth.converse(flags, giver_source)
		check(flags.coins == coins_before + int(quest.coins)
			and Depth.eighth_state(flags,
				Depth.eighth_quest_of_giver(str(quest.giver))) == "seeking",
			"no double reward, eighth ask opens (wave 28): " + quest_id)
		var rolled: Dictionary = snapshot
		Depth.converse(rolled, giver_source)
		check(Depth.seventh_state(rolled, quest_id) == "complete"
			and rolled.coins == coins_before + int(quest.coins),
			"rollback replay pays once: " + quest_id)
		# No new save fields; keys are ch5os_ strings only.
		check(flags.keys().size() == 4, "no new save fields: " + quest_id)
		for key in flags.chests:
			check(typeof(key) == TYPE_STRING and str(key).begins_with("ch5os_"),
				"ch5os_ chest key: " + str(key))

	# Seventh opens on a later talk, not the sixth-completing one.
	var first_id := Depth.seventh_quest_of_giver("plains-poppy")
	var sixth_id := str(Depth.SEVENTH_QUESTS[first_id].after)
	var flags2 := {"chests": prior_done_keys(first_id),
		"testimonies": ["plains-poppy", "plains-willa"], "bag": {}, "coins": 0}
	flags2.chests.erase(Depth.sixth_done_key(sixth_id))
	flags2.chests.append(Depth.sixth_ask_key(sixth_id))
	flags2.chests.append(Depth.sixth_met_key(sixth_id))
	Depth.converse(flags2, "camp_cook")
	check(Depth.sixth_state(flags2, sixth_id) == "complete"
		and Depth.seventh_state(flags2, first_id) == "offer",
		"sixth-completing talk does not accept seventh")
	Depth.converse(flags2, "camp_cook")
	check(Depth.seventh_state(flags2, first_id) == "seeking",
		"next talk offers seventh")

	# Unknown / malformed inputs fail closed.
	check(Depth.seventh_state({"chests": [], "testimonies": []},
		"no_such_quest") == "", "unknown quest state empty")
	check(not Depth.converse({}, "camp_cook").changed, "malformed flags no-op")
	print("CH5_OPEN_SKY_SEVENTH_ASKS_SMOKE checks=%d failures=%d"
		% [checks, failures])
	quit(1 if failures > 0 else 0)
