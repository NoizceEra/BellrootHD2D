extends SceneTree
## Chapter III depth (wave 4): Lebellia's twelve ward residents.
## First talk records each oral history (6 pre-existing VOICES were
## unreachable in play, 6 voices added this wave), later talks offer
## one after-gated errand per resident carrying a kindness to the
## next ward. State is flags.chests keys only; no save-format
## change. Cozy, ends on light, Chorlings never caged, sender-less
## letters and the calendar quarrel stay unsettled, no mystery
## answered.
## Run: godot --headless --path . --script res://tools/ch3_lebellia_ward_depth_smoke.gd
const Lore = preload("res://scripts/lore.gd")
const Items = preload("res://scripts/items.gd")
const Depth = preload("res://scripts/ch3_lebellia_depth.gd")
const WardLife = preload("res://scripts/lebellia_ward_life.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH3_WARD_DEPTH_FAIL " + label)
		print("FAIL ", label)

func fresh_flags() -> Dictionary:
	return {"chests": [], "testimonies": ["bramble"], "bag": {}, "coins": 40}

func source_of(voice_id: String) -> String:
	for source in Depth.VOICE_BY_SOURCE:
		if Depth.VOICE_BY_SOURCE[source] == voice_id:
			return source
	return ""

func _init() -> void:
	# Every ward resident maps to a real voice, and vice versa.
	check(Depth.VOICE_BY_SOURCE.size() == 12, "12 ward sources")
	check(WardLife.WARDS.size() == 12, "12 ward residents")
	for row in WardLife.WARDS:
		var voice_id := Depth.voice_for(str(row[0]))
		check(voice_id != "", "ward mapped: " + str(row[0]))
		check(Lore.VOICES.has(voice_id), "voice exists: " + voice_id)
		check(str(Lore.voice(voice_id)[1]).contains(str(row[3]).split(" ")[0]),
			"voice names resident: " + voice_id)
	check(Lore.VOICES.size() >= 147, "VOICES 141 -> 147+")
	# Two errands per resident (wave 4 first ring + wave 9 second
	# asks, covered end to end by ch3_ward_second_asks_smoke),
	# targets are other ward residents, rewards are real items,
	# dialogue ends on light, no mystery.
	check(Depth.QUESTS.size() == 132, "132 ward errands (eleventh asks wave 29)")
	var givers := {}
	for quest_id in Depth.QUESTS:
		var quest: Dictionary = Depth.QUESTS[quest_id]
		givers[quest.giver] = int(givers.get(quest.giver, 0)) + 1
		check(givers[quest.giver] <= 11, "at most eleven errands per giver (eleventh asks wave 29): " + quest_id)
		check(source_of(str(quest.giver)) != "", "giver is ward resident: " + quest_id)
		check(source_of(str(quest.target)) != "", "target is ward resident: " + quest_id)
		check(quest.giver != quest.target, "giver != target: " + quest_id)
		check(Items.ITEMS.has(quest.material), "material exists: " + quest_id)
		for field in ["name", "ask", "remind", "target_line", "done"]:
			check(str(quest[field]).length() > 20, field + " authored: " + quest_id)
		var blob := (str(quest.ask) + str(quest.target_line) + str(quest.done)).to_lower()
		for banned in ["cage", "caged", "listener is", "bell maker", "who built"]:
			check(not blob.contains(banned), "no banned content " + banned + ": " + quest_id)
		check(blob.contains("lamp") or blob.contains("lantern") or blob.contains("light")
			or blob.contains("glow") or blob.contains("warm"), "ends on light: " + quest_id)
	check(givers.size() == 12, "all 12 residents give errands")

	# Full playthrough: listen to all twelve first (errands locked
	# until listened), then carry every first-ring errand ward to
	# ward (second asks play through in their own smoke).
	var flags := fresh_flags()
	for quest_id in Depth.QUESTS:
		check(Depth.state(flags, quest_id) == "locked", "locked before listening: " + quest_id)
	for source in Depth.VOICE_BY_SOURCE:
		var first: Dictionary = Depth.converse(flags, source)
		check(first.changed and first.testimony, "first talk records testimony: " + source)
		check(str(first.line).contains("Oral history recorded"), "testimony line: " + source)
	check(flags.testimonies.size() == 13, "12 testimonies + seed")
	# Re-talking before accepting an errand offers it exactly once.
	for quest_id in Depth.QUESTS:
		if str(Depth.QUESTS[quest_id].get("after", "")) != "":
			continue
		var quest: Dictionary = Depth.QUESTS[quest_id]
		var giver_source := source_of(str(quest.giver))
		var target_source := source_of(str(quest.target))
		check(Depth.state(flags, quest_id) == "offer", "offer after listening: " + quest_id)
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
		# The next talk may offer the giver's second ask (wave 9);
		# what must never happen is a second reward for this errand.
		var again: Dictionary = Depth.converse(flags, giver_source)
		check(not str(again.line).contains(str(quest.done)),
			"no double reward: " + quest_id)
		check(flags.coins == coins_before + int(quest.coins), "coins still once: " + quest_id)
	# State lives only in flags.chests string keys; no new fields.
	check(flags.keys().size() == 4, "no new save fields")
	for key in flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ch3_"),
			"ch3_ chest key: " + str(key))
	# Unknown / malformed inputs fail closed.
	var empty := fresh_flags()
	check(not Depth.converse(empty, "no_such_ward").changed, "unknown source no-op")
	check(Depth.state(empty, "no_such_quest") == "", "unknown quest state empty")
	check(not Depth.converse({}, "crown").changed, "malformed flags no-op")

	print("CH3_LEBELLIA_WARD_DEPTH_SMOKE checks=%d failures=%d" % [checks, failures])
	quit(1 if failures > 0 else 0)
