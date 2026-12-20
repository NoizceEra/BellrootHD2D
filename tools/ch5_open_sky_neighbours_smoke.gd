extends SceneTree
## Chapter V depth: Great Plains + Windgrass Reach open-sky
## neighbours (9 new residents by the fox camp, owl lookout,
## lantern-road milestone, Open Sky bridgehead, courier station,
## signal tower and Eastern Waystation camp, which had props and
## story contacts but nobody simply living there). First talk
## records each oral history, later talks offer one after-gated
## errand per resident crossing between frontier and Windgrass.
## State is flags.chests keys only; no save-format change. Cozy,
## ends on light, Chorlings never caged, Sedge alive east with
## his lantern half-full, no mystery answered.
## Run: godot --headless --path . --script res://tools/ch5_open_sky_neighbours_smoke.gd
const Lore = preload("res://scripts/lore.gd")
const Items = preload("res://scripts/items.gd")
const Depth = preload("res://scripts/ch5_open_sky_neighbours.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH5_OS_FAIL " + label)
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
	check(Depth.VOICE_BY_SOURCE.size() == 9, "9 resident sources")
	check(Depth.RESIDENTS.size() == 9, "9 residents")
	var per_region := {}
	var names := {}
	for source_id in Depth.RESIDENTS:
		var resident: Dictionary = Depth.RESIDENTS[source_id]
		per_region[resident.region] = int(per_region.get(resident.region, 0)) + 1
		check(not names.has(resident.name), "unique name: " + str(resident.name))
		names[resident.name] = true
		var voice_id := Depth.voice_for(source_id)
		check(voice_id != "", "resident mapped: " + source_id)
		check(Lore.VOICES.has(voice_id), "voice exists: " + voice_id)
		check(str(Lore.voice(voice_id)[1]).contains(str(resident.name).split(" ")[0]),
			"voice names resident: " + voice_id)
		check(Depth.nearby(str(resident.region), resident.at) == source_id,
			"nearby finds resident: " + source_id)
		# Residents never shadow a story interaction: clear of the
		# story sites, settlement people/rooms, roadwork benches,
		# arrivals/exits, shrine, bridge-defence and court-proof
		# prompts by more than talk radius + prompt radius.
		var clear_of: Array = []
		if resident.region == "great_plains_frontier":
			clear_of = [Vector3(-14, 0, 6), Vector3(0, 0, -8), Vector3(14, 0, 6),
				Vector3(28, 0, -6), Vector3(-24, 0, -8), Vector3(17, 0, -8),
				Vector3(-8, 0, 15), Vector3(-19, 0, -10), Vector3(12, 0, -10),
				Vector3(-25, 0, -3), Vector3(-5, 0, -3), Vector3(22, 0, 3),
				Vector3(-39, 0, 0), Vector3(39, 0, 0), Vector3(-10, 0, 10),
				Vector3(38, 0, -16)]
		else:
			clear_of = [Vector3(-22, 0, 7), Vector3(4, 0, -8), Vector3(28, 0, 5),
				Vector3(-21, 0, -10), Vector3(23, 0, -10), Vector3(9, 0, -10),
				Vector3(-16, 0, -12), Vector3(18, 0, -12),
				Vector3(-25, 0, -3), Vector3(-8, 0, -3), Vector3(25, 0, -3),
				Vector3(-45, 0, 0), Vector3(45, 0, 0), Vector3(21, 0, 11)]
		for site_at in clear_of:
			check(Vector2(resident.at.x - site_at.x, resident.at.z - site_at.z).length() > 3.8,
				"clear of story site: " + source_id)
	check(int(per_region.get("great_plains_frontier", 0)) == 4, "4 frontier residents")
	check(int(per_region.get("great_plains_windgrass", 0)) == 5, "5 windgrass residents")
	check(Depth.nearby("great_plains_frontier", Vector3(-14, 0, 6)) == "", "Rowan not a resident")
	check(Depth.nearby("great_plains_frontier", Vector3(38, 0, -16)) == "", "bridge defence not a resident")
	check(Depth.nearby("great_plains_windgrass", Vector3(21, 0, 11)) == "", "Sedge shrine not a resident")
	check(Depth.nearby("great_plains_windgrass", Vector3(28, 0, 5)) == "", "waystation automaton not a resident")
	check(Lore.VOICES.size() >= 173, "VOICES 164 -> 173+")
	# One errand per resident, targets are residents in the other
	# region, rewards are real items, dialogue ends on light, no mystery.
	check(Depth.QUESTS.size() == 9, "9 cross-region errands")
	var givers := {}
	for quest_id in Depth.QUESTS:
		var quest: Dictionary = Depth.QUESTS[quest_id]
		check(not givers.has(quest.giver), "one errand per giver: " + quest_id)
		givers[quest.giver] = true
		check(source_of(str(quest.giver)) != "", "giver is resident: " + quest_id)
		check(source_of(str(quest.target)) != "", "target is resident: " + quest_id)
		check(quest.giver != quest.target, "giver != target: " + quest_id)
		check(Depth.RESIDENTS[source_of(str(quest.giver))].region != Depth.RESIDENTS[source_of(str(quest.target))].region, "errand crosses regions: " + quest_id)
		check(Items.ITEMS.has(quest.material), "material exists: " + quest_id)
		for field in ["name", "ask", "remind", "target_line", "done"]:
			check(str(quest[field]).length() > 20, field + " authored: " + quest_id)
		var blob := (str(quest.ask) + str(quest.target_line) + str(quest.done)).to_lower()
		for banned in ["cage", "caged", "listener is", "bell maker", "who built", "xii"]:
			check(not blob.contains(banned), "no banned content " + banned + ": " + quest_id)
		check(blob.contains("lamp") or blob.contains("lantern") or blob.contains("light")
			or blob.contains("glow") or blob.contains("warm"), "ends on light: " + quest_id)
	check(givers.size() == 9, "all 9 residents give an errand")

	# Full playthrough: listen to all nine first (errands locked
	# until listened), then carry every errand across regions.
	var flags := fresh_flags()
	for quest_id in Depth.QUESTS:
		check(Depth.state(flags, quest_id) == "locked", "locked before listening: " + quest_id)
	for source in Depth.VOICE_BY_SOURCE:
		var first: Dictionary = Depth.converse(flags, source)
		check(first.changed and first.testimony, "first talk records testimony: " + source)
		check(str(first.line).contains("Oral history recorded"), "testimony line: " + source)
	check(flags.testimonies.size() == 10, "9 testimonies + seed")
	for quest_id in Depth.QUESTS:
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
		# Wave 12: the next talk offers the chain-gated second ask
		# instead of re-paying the first; complete it in passing so
		# later first-ring iterations stay undisturbed.
		var second_id := Depth.second_quest_of_giver(str(quest.giver))
		var again: Dictionary = Depth.converse(flags, giver_source)
		check(again.changed and Depth.second_state(flags, second_id) == "seeking",
			"second ask offered, first not re-paid: " + quest_id)
		check(flags.coins == coins_before + int(quest.coins), "coins still once: " + quest_id)
		Depth.converse(flags, source_of(str(Depth.SECOND_QUESTS[second_id].target)))
		Depth.converse(flags, giver_source)
		check(Depth.second_state(flags, second_id) == "complete",
			"second ask completes: " + quest_id)
		# Wave 13: the next talk offers the chain-gated third ask
		# instead of re-paying the second; complete it in passing
		# so later first-ring iterations stay undisturbed
		# (settled assertion updated by design).
		var third_id := Depth.third_quest_of_giver(str(quest.giver))
		var third_offer: Dictionary = Depth.converse(flags, giver_source)
		check(third_offer.changed
			and Depth.third_state(flags, third_id) == "seeking",
			"third ask offered, second not re-paid: " + quest_id)
		Depth.converse(flags, source_of(str(Depth.THIRD_QUESTS[third_id].target)))
		Depth.converse(flags, giver_source)
		check(Depth.third_state(flags, third_id) == "complete",
			"third ask completes: " + quest_id)
		# Wave 20: likewise the fourth ask; complete it in passing
		# so later first-ring iterations stay undisturbed.
		var fourth_id := Depth.fourth_quest_of_giver(str(quest.giver))
		var fourth_offer: Dictionary = Depth.converse(flags, giver_source)
		check(fourth_offer.changed
			and Depth.fourth_state(flags, fourth_id) == "seeking",
			"fourth ask offered, third not re-paid: " + quest_id)
		Depth.converse(flags, source_of(str(Depth.FOURTH_QUESTS[fourth_id].target)))
		Depth.converse(flags, giver_source)
		check(Depth.fourth_state(flags, fourth_id) == "complete",
			"fourth ask completes: " + quest_id)
		# Wave 22: likewise the fifth ask; complete it in passing
		# so later first-ring iterations stay undisturbed.
		var fifth_id := Depth.fifth_quest_of_giver(str(quest.giver))
		var fifth_offer: Dictionary = Depth.converse(flags, giver_source)
		check(fifth_offer.changed
			and Depth.fifth_state(flags, fifth_id) == "seeking",
			"fifth ask offered, fourth not re-paid: " + quest_id)
		Depth.converse(flags, source_of(str(Depth.FIFTH_QUESTS[fifth_id].target)))
		Depth.converse(flags, giver_source)
		check(Depth.fifth_state(flags, fifth_id) == "complete",
			"fifth ask completes: " + quest_id)
		# Wave 24: the next talk offers the sixth ask; complete it
		# in passing (seventh follows, settled check below).
		var sixth_id := Depth.sixth_quest_of_giver(str(quest.giver))
		var sixth_offer: Dictionary = Depth.converse(flags, giver_source)
		check(sixth_offer.changed
			and Depth.sixth_state(flags, sixth_id) == "seeking",
			"sixth ask offered, fifth not re-paid: " + quest_id)
		Depth.converse(flags, source_of(str(Depth.SIXTH_QUESTS[sixth_id].target)))
		Depth.converse(flags, giver_source)
		check(Depth.sixth_state(flags, sixth_id) == "complete",
			"sixth ask completes: " + quest_id)
		# Wave 2026-12-19: likewise the seventh ask; complete it
		# in passing (eighth follows, settled check below).
		var seventh_id := Depth.seventh_quest_of_giver(str(quest.giver))
		var seventh_offer: Dictionary = Depth.converse(flags, giver_source)
		check(seventh_offer.changed
			and Depth.seventh_state(flags, seventh_id) == "seeking",
			"seventh ask offered, sixth not re-paid: " + quest_id)
		Depth.converse(flags, source_of(str(Depth.SEVENTH_QUESTS[seventh_id].target)))
		Depth.converse(flags, giver_source)
		check(Depth.seventh_state(flags, seventh_id) == "complete",
			"seventh ask completes: " + quest_id)
		# Wave 28: likewise the eighth ask; complete it in
		# passing, then a repeat talk grants nothing twice.
		var eighth_id := Depth.eighth_quest_of_giver(str(quest.giver))
		var eighth_offer: Dictionary = Depth.converse(flags, giver_source)
		check(eighth_offer.changed
			and Depth.eighth_state(flags, eighth_id) == "seeking",
			"eighth ask offered, seventh not re-paid: " + quest_id)
		Depth.converse(flags, source_of(str(Depth.EIGHTH_QUESTS[eighth_id].target)))
		Depth.converse(flags, giver_source)
		check(Depth.eighth_state(flags, eighth_id) == "complete",
			"eighth ask completes: " + quest_id)
		# Wave 29: likewise the ninth ask; complete it in
		# passing, then a repeat talk grants nothing twice.
		var ninth_id := Depth.ninth_quest_of_giver(str(quest.giver))
		var ninth_offer: Dictionary = Depth.converse(flags, giver_source)
		check(ninth_offer.changed
			and Depth.ninth_state(flags, ninth_id) == "seeking",
			"ninth ask offered, eighth not re-paid: " + quest_id)
		Depth.converse(flags, source_of(str(Depth.NINTH_QUESTS[ninth_id].target)))
		Depth.converse(flags, giver_source)
		check(Depth.ninth_state(flags, ninth_id) == "complete",
			"ninth ask completes: " + quest_id)
		# Wave 30: likewise the tenth ask; complete it in
		# passing, then a repeat talk grants nothing twice.
		var tenth_id := Depth.tenth_quest_of_giver(str(quest.giver))
		var tenth_offer: Dictionary = Depth.converse(flags, giver_source)
		check(tenth_offer.changed
			and Depth.tenth_state(flags, tenth_id) == "seeking",
			"tenth ask offered, ninth not re-paid: " + quest_id)
		Depth.converse(flags, source_of(str(Depth.TENTH_QUESTS[tenth_id].target)))
		Depth.converse(flags, giver_source)
		check(Depth.tenth_state(flags, tenth_id) == "complete",
			"tenth ask completes: " + quest_id)
		var settled: Dictionary = Depth.converse(flags, giver_source)
		check(not settled.changed, "no double reward: " + quest_id)
	# State lives only in flags.chests string keys; no new fields.
	check(flags.keys().size() == 4, "no new save fields")
	for key in flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ch5os_"),
			"ch5os_ chest key: " + str(key))
	# Unknown / malformed inputs fail closed.
	var empty := fresh_flags()
	check(not Depth.converse(empty, "no_such_resident").changed, "unknown source no-op")
	check(Depth.state(empty, "no_such_quest") == "", "unknown quest state empty")
	check(not Depth.converse({}, "camp_cook").changed, "malformed flags no-op")

	# Residents actually placed: each region build carries its
	# figures with range-culled nameplates.
	var PlainsRegion = preload("res://scripts/underroot/great_plains_region.gd")
	var plains_built: Node3D = PlainsRegion.build(true)
	var plains_group := plains_built.get_node_or_null("OpenSkyNeighbours")
	check(plains_group != null and plains_group.get_child_count() == 4,
		"4 residents placed: great_plains_frontier")
	if plains_group != null:
		for figure in plains_group.get_children():
			var plate := figure.get_child(figure.get_child_count() - 1) as Label3D
			check(plate != null and plate.visibility_range_end == 12.0,
				"nameplate range-culled: " + str(figure.name))
	plains_built.free()
	var WindgrassRegion = preload("res://scripts/underroot/windgrass_region.gd")
	var wind_built: Node3D = WindgrassRegion.build(true)
	var wind_group := wind_built.get_node_or_null("OpenSkyNeighbours")
	check(wind_group != null and wind_group.get_child_count() == 5,
		"5 residents placed: great_plains_windgrass")
	if wind_group != null:
		for figure in wind_group.get_children():
			var plate := figure.get_child(figure.get_child_count() - 1) as Label3D
			check(plate != null and plate.visibility_range_end == 12.0,
				"nameplate range-culled: " + str(figure.name))
	wind_built.free()
	print("CH5_OPEN_SKY_NEIGHBOURS_SMOKE checks=%d failures=%d" % [checks, failures])
	quit(1 if failures > 0 else 0)
