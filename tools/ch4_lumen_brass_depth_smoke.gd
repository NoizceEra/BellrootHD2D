extends SceneTree
## Chapter IV depth: Lumenwater + Brass Archive residents (8 new
## neighbours in regions that had props but nobody living there).
## First talk records each oral history, later talks offer one
## after-gated errand per resident crossing between the two regions.
## State is flags.chests keys only; no save-format change. Cozy,
## ends on light, Chorlings never caged, silt marks and the dormant
## navigator stay unexplained, no mystery answered.
## Run: godot --headless --path . --script res://tools/ch4_lumen_brass_depth_smoke.gd
const Lore = preload("res://scripts/lore.gd")
const Items = preload("res://scripts/items.gd")
const Depth = preload("res://scripts/ch4_lumen_brass_depth.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH4_LUMEN_BRASS_FAIL " + label)
		print("FAIL ", label)

func fresh_flags() -> Dictionary:
	return {"chests": [], "testimonies": ["bramble"], "bag": {}, "coins": 40}

func source_of(voice_id: String) -> String:
	for source in Depth.VOICE_BY_SOURCE:
		if Depth.VOICE_BY_SOURCE[source] == voice_id:
			return source
	return ""

func _init() -> void:
	# Every resident maps to a real voice, and vice versa.
	check(Depth.VOICE_BY_SOURCE.size() == 8, "8 resident sources")
	check(Depth.RESIDENTS.size() == 8, "8 residents")
	var per_region := {}
	for source_id in Depth.RESIDENTS:
		var resident: Dictionary = Depth.RESIDENTS[source_id]
		per_region[resident.region] = int(per_region.get(resident.region, 0)) + 1
		var voice_id := Depth.voice_for(source_id)
		check(voice_id != "", "resident mapped: " + source_id)
		check(Lore.VOICES.has(voice_id), "voice exists: " + voice_id)
		check(str(Lore.voice(voice_id)[1]).contains(str(resident.name).split(" ")[0]),
			"voice names resident: " + voice_id)
		check(Depth.nearby(str(resident.region), resident.at) == source_id,
			"nearby finds resident: " + source_id)
	check(int(per_region.get("underroot_lumenwater", 0)) == 4, "4 Lumenwater residents")
	check(int(per_region.get("underroot_archive", 0)) == 4, "4 Brass Archive residents")
	check(Depth.nearby("underroot_lumenwater", Vector3(0, 0, 0)) == "", "road centre empty")
	check(Depth.nearby("underroot_archive", Vector3(0, 0, -4)) == "", "navigator not a resident")
	check(Lore.VOICES.size() >= 155, "VOICES 147 -> 155+")
	# Two errands per resident (first ring + wave 10 second asks,
	# covered end to end by ch4_second_asks_smoke), targets are
	# residents in the other region, rewards are real items,
	# dialogue ends on light, no mystery.
	check(Depth.QUESTS.size() == 56, "56 errands (seventh asks, home-side)")
	var givers := {}
	for quest_id in Depth.QUESTS:
		var quest: Dictionary = Depth.QUESTS[quest_id]
		givers[quest.giver] = int(givers.get(quest.giver, 0)) + 1
		check(givers[quest.giver] <= 7, "at most seven errands per giver: " + quest_id)
		check(source_of(str(quest.giver)) != "", "giver is resident: " + quest_id)
		check(source_of(str(quest.target)) != "", "target is resident: " + quest_id)
		check(quest.giver != quest.target, "giver != target: " + quest_id)
		# Rounds 1-4 cross regions; fifth, sixth and seventh
		# rounds are home-side (cross rotation exhausted),
		# pairing still new for the giver.
		var same_region: bool = Depth.RESIDENTS[source_of(str(quest.giver))].region == Depth.RESIDENTS[source_of(str(quest.target))].region
		check(same_region == (quest_id.ends_with("_fifth") or quest_id.ends_with("_sixth") or quest_id.ends_with("_seventh")), "errand region rule: " + quest_id)
		check(Items.ITEMS.has(quest.material), "material exists: " + quest_id)
		for field in ["name", "ask", "remind", "target_line", "done"]:
			check(str(quest[field]).length() > 20, field + " authored: " + quest_id)
		var blob := (str(quest.ask) + str(quest.target_line) + str(quest.done)).to_lower()
		for banned in ["cage", "caged", "listener is", "bell maker", "who built"]:
			check(not blob.contains(banned), "no banned content " + banned + ": " + quest_id)
		check(blob.contains("lamp") or blob.contains("lantern") or blob.contains("light")
			or blob.contains("glow") or blob.contains("warm"), "ends on light: " + quest_id)
	check(givers.size() == 8, "all 8 residents give errands")

	# Full playthrough: listen to all eight first (errands locked
	# until listened), then carry every errand across regions.
	var flags := fresh_flags()
	for quest_id in Depth.QUESTS:
		check(Depth.state(flags, quest_id) == "locked", "locked before listening: " + quest_id)
	for source in Depth.VOICE_BY_SOURCE:
		var first: Dictionary = Depth.converse(flags, source)
		check(first.changed and first.testimony, "first talk records testimony: " + source)
		check(str(first.line).contains("Oral history recorded"), "testimony line: " + source)
	check(flags.testimonies.size() == 9, "8 testimonies + seed")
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
		# The next talk may offer the giver's second ask (wave 10);
		# what must never happen is a second reward for this errand.
		var again: Dictionary = Depth.converse(flags, giver_source)
		check(not str(again.line).contains(str(quest.done)),
			"no double reward: " + quest_id)
		check(flags.coins == coins_before + int(quest.coins), "coins still once: " + quest_id)
	# State lives only in flags.chests string keys; no new fields.
	check(flags.keys().size() == 4, "no new save fields")
	for key in flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ch4lb_"),
			"ch4lb_ chest key: " + str(key))
	# Unknown / malformed inputs fail closed.
	var empty := fresh_flags()
	check(not Depth.converse(empty, "no_such_resident").changed, "unknown source no-op")
	check(Depth.state(empty, "no_such_quest") == "", "unknown quest state empty")
	check(not Depth.converse({}, "lumen_spring").changed, "malformed flags no-op")

	# Residents actually placed: both region builds carry 4 figures.
	var DeepRegions = preload("res://scripts/underroot/deep_regions.gd")
	for region_id in ["underroot_lumenwater", "underroot_archive"]:
		var built: Node3D = DeepRegions.build(region_id, true)
		var group := built.get_node_or_null("LumenBrassResidents")
		check(group != null and group.get_child_count() == 4,
			"4 residents placed: " + region_id)
		built.free()
	print("CH4_LUMEN_BRASS_DEPTH_SMOKE checks=%d failures=%d" % [checks, failures])
	quit(1 if failures > 0 else 0)
