extends SceneTree
## Chapter V depth (wave 13): third asks for the nine open-sky
## neighbours (Great Plains frontier + Windgrass Reach). Each
## already gave two chain-gated errands plus an oral history; now
## each gives a third errand, chain-gated on their second errand
## being complete AND their testimony heard, carrying a kindness
## across regions to a recipient different from both earlier
## errands (Marlowe receives twice; five Windgrass givers cross
## to four frontier neighbours). State is flags.chests keys only
## (ch5os_ask3_/met3_/done3_); no save-format change, no new
## voices (lore.gd untouched). Cozy, ends on light, Chorlings
## never caged, no mystery answered.
## Run: godot --headless --path . --script res://tools/ch5_third_asks_smoke.gd
const Lore = preload("res://scripts/lore.gd")
const Items = preload("res://scripts/items.gd")
const Depth = preload("res://scripts/ch5_open_sky_neighbours.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH5_THIRD_FAIL " + label)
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

## Drive one resident through their second errand via converse
## (first errand must already be complete).
func complete_second(flags: Dictionary, quest_id: String) -> void:
	var quest: Dictionary = Depth.SECOND_QUESTS[quest_id]
	Depth.converse(flags, source_of(str(quest.giver)))
	Depth.converse(flags, source_of(str(quest.target)))
	Depth.converse(flags, source_of(str(quest.giver)))

func _init() -> void:
	check(Depth.THIRD_QUESTS.size() == 9, "9 third asks")
	var givers := {}
	var targets := {}
	for quest_id in Depth.THIRD_QUESTS:
		var quest: Dictionary = Depth.THIRD_QUESTS[quest_id]
		check(not givers.has(quest.giver), "one third ask per giver: " + quest_id)
		givers[quest.giver] = true
		targets[quest.target] = int(targets.get(quest.target, 0)) + 1
		check(source_of(str(quest.giver)) != "", "giver is resident: " + quest_id)
		check(source_of(str(quest.target)) != "", "target is resident: " + quest_id)
		check(quest.giver != quest.target, "giver != target: " + quest_id)
		check(Depth.RESIDENTS[source_of(str(quest.giver))].region
			!= Depth.RESIDENTS[source_of(str(quest.target))].region,
			"third ask crosses regions: " + quest_id)
		check(Depth.SECOND_QUESTS.has(quest.after),
			"after is a second errand: " + quest_id)
		check(Depth.SECOND_QUESTS[quest.after].giver == quest.giver,
			"after is giver's own second: " + quest_id)
		check(Depth.SECOND_QUESTS[quest.after].target != quest.target,
			"second pairing not repeated: " + quest_id)
		var first_id := Depth.quest_of_giver(str(quest.giver))
		check(Depth.QUESTS[first_id].target != quest.target,
			"first pairing not repeated: " + quest_id)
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
	check(givers.size() == 9, "all 9 residents give a third ask")
	check(int(targets.get("plains-marlowe", 0)) == 2,
		"Marlowe visited twice in third ring")

	# Gating + full third-ask flow, one fresh save per resident.
	for quest_id in Depth.THIRD_QUESTS:
		var quest: Dictionary = Depth.THIRD_QUESTS[quest_id]
		var giver_source := source_of(str(quest.giver))
		var target_source := source_of(str(quest.target))
		var flags := fresh_flags()
		check(Depth.third_state(flags, quest_id) == "locked",
			"locked before testimony+second: " + quest_id)
		Depth.converse(flags, giver_source) # testimony only
		check(str(quest.giver) in flags.testimonies,
			"testimony heard: " + quest_id)
		check(Depth.third_state(flags, quest_id) == "locked",
			"locked before first complete: " + quest_id)
		complete_first(flags, Depth.quest_of_giver(str(quest.giver)))
		check(Depth.third_state(flags, quest_id) == "locked",
			"locked before second complete: " + quest_id)
		Depth.converse(flags, giver_source) # accept second
		check(Depth.third_state(flags, quest_id) == "locked",
			"locked while second seeking: " + quest_id)
		Depth.converse(flags, source_of(str(
			Depth.SECOND_QUESTS[quest.after].target))) # second met
		Depth.converse(flags, giver_source) # second complete
		check(Depth.second_state(flags, str(quest.after)) == "complete",
			"second complete: " + quest_id)
		check(Depth.third_state(flags, quest_id) == "offer",
			"third offered after second+testimony: " + quest_id)
		var accept: Dictionary = Depth.converse(flags, giver_source)
		check(accept.changed and str(accept.line).contains(str(quest.name)),
			"accept names third ask: " + quest_id)
		check(Depth.third_state(flags, quest_id) == "seeking",
			"third seeking: " + quest_id)
		var coins_before: int = flags.coins
		var remind: Dictionary = Depth.converse(flags, giver_source)
		check(not remind.changed
			and str(remind.line).contains(str(quest.remind)),
			"remind without state change: " + quest_id)
		check(flags.coins == coins_before, "no unearned payout: " + quest_id)
		var met: Dictionary = Depth.converse(flags, target_source)
		check(met.changed and str(met.line).contains(str(quest.target_line)),
			"target reply: " + quest_id)
		check(Depth.third_state(flags, quest_id) == "ready",
			"third ready: " + quest_id)
		var done: Dictionary = Depth.converse(flags, giver_source)
		check(done.changed
			and Depth.third_state(flags, quest_id) == "complete",
			"third complete on return: " + quest_id)
		check(flags.coins == coins_before + int(quest.coins),
			"coins once: " + quest_id)
		check(Items.count(flags, str(quest.material)) >= int(quest.count),
			"material paid: " + quest_id)
		# Wave 20: the next talk accepts the giver's fourth ask
		# instead of re-paying the third.
		var fourth_id := Depth.fourth_quest_of_giver(str(quest.giver))
		var again: Dictionary = Depth.converse(flags, giver_source)
		check(again.changed
			and Depth.fourth_state(flags, fourth_id) == "seeking",
			"fourth ask offered, third not re-paid: " + quest_id)
		check(flags.coins == coins_before + int(quest.coins),
			"coins still once (rollback-safe): " + quest_id)
		check(flags.keys().size() == 4, "no new save fields: " + quest_id)
		for key in flags.chests:
			check(typeof(key) == TYPE_STRING
				and str(key).begins_with("ch5os_"),
				"ch5os_ chest key: " + str(key))

	# Existing-save safety: a save with first+second ring state
	# (as shipped in #357) loads and offers third asks untouched.
	var old := fresh_flags()
	for quest_id in Depth.QUESTS:
		complete_first(old, quest_id)
	for quest_id in Depth.SECOND_QUESTS:
		complete_second(old, quest_id)
	for quest_id in Depth.THIRD_QUESTS:
		check(Depth.third_state(old, quest_id) == "offer",
			"old save offers third: " + quest_id)
	for quest_id in Depth.THIRD_QUESTS:
		var quest: Dictionary = Depth.THIRD_QUESTS[quest_id]
		Depth.converse(old, source_of(str(quest.giver)))
		Depth.converse(old, source_of(str(quest.target)))
		Depth.converse(old, source_of(str(quest.giver)))
		check(Depth.third_state(old, quest_id) == "complete",
			"ring complete: " + quest_id)
	check(old.keys().size() == 4, "old save shape kept")
	check(old.testimonies.size() == 10, "9 testimonies + seed kept")

	# Unknown / malformed inputs fail closed.
	var empty := fresh_flags()
	check(Depth.third_state(empty, "no_such_quest") == "",
		"unknown third state empty")
	check(Depth.third_quest_of_giver("no-such-voice") == "",
		"unknown giver no third ask")
	check(not Depth.converse({}, "camp_cook").changed,
		"malformed flags no-op")
	print("CH5_THIRD_ASKS_SMOKE checks=%d failures=%d" % [checks, failures])
	quit(1 if failures > 0 else 0)
