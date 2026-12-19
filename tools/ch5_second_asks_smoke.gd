extends SceneTree
## Chapter V depth (wave 12): second asks for the nine open-sky
## neighbours (Great Plains frontier + Windgrass Reach). Each
## already gave one after-gated errand plus an oral history; now
## each gives a second errand, chain-gated on their first errand
## being complete AND their testimony heard, carrying a kindness
## across regions to a new recipient (skip-one ring; Nessa, never
## visited in the first ring, is visited here). State is
## flags.chests keys only (ch5os_ask2_/met2_/done2_); no
## save-format change, no new voices (lore.gd untouched).
## Cozy, ends on light, Chorlings never caged, no mystery answered.
## Run: godot --headless --path . --script res://tools/ch5_second_asks_smoke.gd
const Lore = preload("res://scripts/lore.gd")
const Items = preload("res://scripts/items.gd")
const Depth = preload("res://scripts/ch5_open_sky_neighbours.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH5_SECOND_FAIL " + label)
		print("FAIL ", label)

func fresh_flags() -> Dictionary:
	return {"chests": [], "testimonies": ["bramble"], "bag": {}, "coins": 40}

func source_of(voice_id: String) -> String:
	for source in Depth.VOICE_BY_SOURCE:
		if Depth.VOICE_BY_SOURCE[source] == voice_id:
			return source
	return ""

## Drive one resident through testimony + first errand via converse.
func complete_first(flags: Dictionary, quest_id: String) -> void:
	var quest: Dictionary = Depth.QUESTS[quest_id]
	Depth.converse(flags, source_of(str(quest.giver)))
	Depth.converse(flags, source_of(str(quest.giver)))
	Depth.converse(flags, source_of(str(quest.target)))
	Depth.converse(flags, source_of(str(quest.giver)))

func _init() -> void:
	check(Depth.SECOND_QUESTS.size() == 9, "9 second asks")
	var givers := {}
	var targets := {}
	for quest_id in Depth.SECOND_QUESTS:
		var quest: Dictionary = Depth.SECOND_QUESTS[quest_id]
		check(not givers.has(quest.giver), "one second ask per giver: " + quest_id)
		givers[quest.giver] = true
		targets[quest.target] = int(targets.get(quest.target, 0)) + 1
		check(source_of(str(quest.giver)) != "", "giver is resident: " + quest_id)
		check(source_of(str(quest.target)) != "", "target is resident: " + quest_id)
		check(quest.giver != quest.target, "giver != target: " + quest_id)
		check(Depth.RESIDENTS[source_of(str(quest.giver))].region
			!= Depth.RESIDENTS[source_of(str(quest.target))].region,
			"second ask crosses regions: " + quest_id)
		check(Depth.QUESTS.has(quest.after), "after is a first errand: " + quest_id)
		check(Depth.QUESTS[quest.after].giver == quest.giver,
			"after is giver's own first: " + quest_id)
		check(Depth.QUESTS[quest.after].target != quest.target,
			"pairing not repeated: " + quest_id)
		check(Items.ITEMS.has(quest.material), "material exists: " + quest_id)
		check(int(quest.count) > 0 and int(quest.coins) > 0,
			"positive reward: " + quest_id)
		for field in ["name", "ask", "remind", "target_line", "done"]:
			check(str(quest[field]).length() > 20, field + " authored: " + quest_id)
		var blob := (str(quest.ask) + str(quest.target_line)
			+ str(quest.done)).to_lower()
		for banned in ["cage", "caged", "listener is", "bell maker",
				"who built", "xii"]:
			check(not blob.contains(banned),
				"no banned content " + banned + ": " + quest_id)
		check(blob.contains("lamp") or blob.contains("lantern")
			or blob.contains("light") or blob.contains("glow")
			or blob.contains("warm"), "ends on light: " + quest_id)
	check(givers.size() == 9, "all 9 residents give a second ask")
	check(int(targets.get("windgrass-nessa", 0)) == 1,
		"Nessa visited in second ring")

	# Gating + full second-ask flow, one fresh save per resident.
	for quest_id in Depth.SECOND_QUESTS:
		var quest: Dictionary = Depth.SECOND_QUESTS[quest_id]
		var giver_source := source_of(str(quest.giver))
		var target_source := source_of(str(quest.target))
		var flags := fresh_flags()
		check(Depth.second_state(flags, quest_id) == "locked",
			"locked before testimony+first: " + quest_id)
		Depth.converse(flags, giver_source) # testimony only
		check(str(quest.giver) in flags.testimonies,
			"testimony heard: " + quest_id)
		check(Depth.second_state(flags, quest_id) == "locked",
			"locked before first complete: " + quest_id)
		Depth.converse(flags, giver_source) # accept first
		check(Depth.second_state(flags, quest_id) == "locked",
			"locked while first seeking: " + quest_id)
		Depth.converse(flags, source_of(str(
			Depth.QUESTS[quest.after].target))) # first met
		Depth.converse(flags, giver_source) # first complete
		check(Depth.state(flags, str(quest.after)) == "complete",
			"first complete: " + quest_id)
		check(Depth.second_state(flags, quest_id) == "offer",
			"second offered after first+testimony: " + quest_id)
		var accept: Dictionary = Depth.converse(flags, giver_source)
		check(accept.changed and str(accept.line).contains(str(quest.name)),
			"accept names second ask: " + quest_id)
		check(Depth.second_state(flags, quest_id) == "seeking",
			"second seeking: " + quest_id)
		var coins_before: int = flags.coins
		var remind: Dictionary = Depth.converse(flags, giver_source)
		check(not remind.changed
			and str(remind.line).contains(str(quest.remind)),
			"remind without state change: " + quest_id)
		check(flags.coins == coins_before, "no unearned payout: " + quest_id)
		var met: Dictionary = Depth.converse(flags, target_source)
		check(met.changed and str(met.line).contains(str(quest.target_line)),
			"target reply: " + quest_id)
		check(Depth.second_state(flags, quest_id) == "ready",
			"second ready: " + quest_id)
		var done: Dictionary = Depth.converse(flags, giver_source)
		check(done.changed
			and Depth.second_state(flags, quest_id) == "complete",
			"second complete on return: " + quest_id)
		check(flags.coins == coins_before + int(quest.coins),
			"coins once: " + quest_id)
		check(Items.count(flags, str(quest.material)) >= int(quest.count),
			"material paid: " + quest_id)
		# Wave 13: the next talk offers the chain-gated third ask
		# instead of re-paying the second (assertion updated by
		# design; third-ask flow is covered by its own smoke).
		var third_id := Depth.third_quest_of_giver(str(quest.giver))
		var again: Dictionary = Depth.converse(flags, giver_source)
		check(again.changed
			and Depth.third_state(flags, third_id) == "seeking"
			and str(again.line).contains(
				str(Depth.THIRD_QUESTS[third_id].name)),
			"third ask offered, second not re-paid: " + quest_id)
		check(flags.coins == coins_before + int(quest.coins),
			"coins still once (rollback-safe): " + quest_id)
		check(flags.keys().size() == 4, "no new save fields: " + quest_id)
		for key in flags.chests:
			check(typeof(key) == TYPE_STRING
				and str(key).begins_with("ch5os_"),
				"ch5os_ chest key: " + str(key))

	# Existing-save safety: a save with only first-ring state (as
	# shipped in #340) loads and offers second asks untouched.
	var old := fresh_flags()
	for quest_id in Depth.QUESTS:
		complete_first(old, quest_id)
	for quest_id in Depth.SECOND_QUESTS:
		check(Depth.second_state(old, quest_id) == "offer",
			"old save offers second: " + quest_id)
	for quest_id in Depth.SECOND_QUESTS:
		var quest: Dictionary = Depth.SECOND_QUESTS[quest_id]
		Depth.converse(old, source_of(str(quest.giver)))
		Depth.converse(old, source_of(str(quest.target)))
		Depth.converse(old, source_of(str(quest.giver)))
		check(Depth.second_state(old, quest_id) == "complete",
			"ring complete: " + quest_id)
	check(old.keys().size() == 4, "old save shape kept")
	check(old.testimonies.size() == 10, "9 testimonies + seed kept")

	# Unknown / malformed inputs fail closed.
	var empty := fresh_flags()
	check(Depth.second_state(empty, "no_such_quest") == "",
		"unknown second state empty")
	check(Depth.second_quest_of_giver("no-such-voice") == "",
		"unknown giver no second ask")
	check(not Depth.converse({}, "camp_cook").changed,
		"malformed flags no-op")
	print("CH5_SECOND_ASKS_SMOKE checks=%d failures=%d" % [checks, failures])
	quit(1 if failures > 0 else 0)
