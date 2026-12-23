extends SceneTree
## Chapter IV depth: Silt Accord + Mnemonic Annex + Lantern Vault
## residents (9 new neighbours in areas that had props, shelves,
## chambers and lamps but nobody simply living there). First talk
## records each oral history, later talks offer one after-gated
## errand per resident crossing between the three areas. State is
## flags.chests keys only; no save-format change. Cozy, ends on
## light, Chorlings never caged, ledgers/index stone/Vault
## chambers stay unexplained, no mystery answered.
## Run: godot --headless --path . --script res://tools/ch4_annex_vault_accord_depth_smoke.gd
const Lore = preload("res://scripts/lore.gd")
const Items = preload("res://scripts/items.gd")
const Depth = preload("res://scripts/ch4_annex_vault_accord_depth.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH4_AVA_FAIL " + label)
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
		# Accord/Annex catalog sites and the Vault sites/spawns/rest
		# by more than talk radius + site radius.
		var clear_of: Array = []
		if resident.region == "underroot_accord":
			clear_of = [Vector3(-8, 0, -3), Vector3(8, 0, -3), Vector3(0, 0, 5)]
		elif resident.region == "underroot_annex":
			clear_of = [Vector3(8, 0, -3), Vector3(0, 0, 0)]
		else:
			clear_of = [Vector3(-10, 0, -4), Vector3(0, 0, -4), Vector3(12, 0, 4),
				Vector3(-12, 0, 5), Vector3(0, 0, 5), Vector3(12, 0, -4),
				Vector3(-15, 0, -6)]
		for site_at in clear_of:
			check(Vector2(resident.at.x - site_at.x, resident.at.z - site_at.z).length() > 3.8,
				"clear of story site: " + source_id)
	check(int(per_region.get("underroot_accord", 0)) == 3, "3 Accord residents")
	check(int(per_region.get("underroot_annex", 0)) == 3, "3 Annex residents")
	check(int(per_region.get("underroot_vault", 0)) == 3, "3 Vault residents")
	check(Depth.nearby("underroot_accord", Vector3(0, 0, 0)) == "", "road centre empty")
	check(Depth.nearby("underroot_annex", Vector3(8, 0, -3)) == "", "index stone not a resident")
	check(Depth.nearby("underroot_vault", Vector3(12, 0, 4)) == "", "custodian court not a resident")
	check(Depth.nearby("underroot_vault", Vector3(-15, 0, -6)) == "", "rest shelter not a resident")
	check(Lore.VOICES.size() >= 164, "VOICES 155 -> 164+")
	# Two errands per resident (first ring + wave 10 second asks,
	# covered end to end by ch4_second_asks_smoke), targets are
	# residents in another area, rewards are real items, dialogue
	# ends on light, no mystery.
	check(Depth.QUESTS.size() == 72, "72 errands (eighth/final asks, pairing-exhausted)")
	var givers := {}
	for quest_id in Depth.QUESTS:
		var quest: Dictionary = Depth.QUESTS[quest_id]
		givers[quest.giver] = int(givers.get(quest.giver, 0)) + 1
		check(givers[quest.giver] <= 8, "at most eight errands per giver: " + quest_id)
		check(source_of(str(quest.giver)) != "", "giver is resident: " + quest_id)
		check(source_of(str(quest.target)) != "", "target is resident: " + quest_id)
		check(quest.giver != quest.target, "giver != target: " + quest_id)
		# Rounds 1-5 cross areas; the sixth round turns
		# home-side. Seventh is home-side too except the two
		# forced cross pairings (cleo -> rhea, amos -> emrys)
		# that keep every target visited once with pairings
		# still new for the giver.
		var home_side: bool = quest_id.ends_with("_sixth") or (quest_id.ends_with("_seventh") and quest_id not in ["cleo_onward_rhea_seventh", "amos_onward_emrys_seventh"]) or quest_id in ["cleo_onward_emrys_eighth", "amos_onward_rhea_eighth"]
		check((Depth.RESIDENTS[source_of(str(quest.giver))].region != Depth.RESIDENTS[source_of(str(quest.target))].region) == (not home_side), "errand area rule: " + quest_id)
		check(Items.ITEMS.has(quest.material), "material exists: " + quest_id)
		for field in ["name", "ask", "remind", "target_line", "done"]:
			check(str(quest[field]).length() > 20, field + " authored: " + quest_id)
		var blob := (str(quest.ask) + str(quest.target_line) + str(quest.done)).to_lower()
		for banned in ["cage", "caged", "listener is", "bell maker", "who built", "xii"]:
			check(not blob.contains(banned), "no banned content " + banned + ": " + quest_id)
		check(blob.contains("lamp") or blob.contains("lantern") or blob.contains("light")
			or blob.contains("glow") or blob.contains("warm"), "ends on light: " + quest_id)
	check(givers.size() == 9, "all 9 residents give errands")

	# Full playthrough: listen to all nine first (errands locked
	# until listened), then carry every errand across areas.
	var flags := fresh_flags()
	for quest_id in Depth.QUESTS:
		check(Depth.state(flags, quest_id) == "locked", "locked before listening: " + quest_id)
	for source in Depth.VOICE_BY_SOURCE:
		var first: Dictionary = Depth.converse(flags, source)
		check(first.changed and first.testimony, "first talk records testimony: " + source)
		check(str(first.line).contains("Oral history recorded"), "testimony line: " + source)
	check(flags.testimonies.size() == 10, "9 testimonies + seed")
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
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ch4ava_"),
			"ch4ava_ chest key: " + str(key))
	# Unknown / malformed inputs fail closed.
	var empty := fresh_flags()
	check(not Depth.converse(empty, "no_such_resident").changed, "unknown source no-op")
	check(Depth.state(empty, "no_such_quest") == "", "unknown quest state empty")
	check(not Depth.converse({}, "accord_planter").changed, "malformed flags no-op")

	# Residents actually placed: each area build carries 3 figures
	# with range-culled nameplates.
	var DeepRegions = preload("res://scripts/underroot/deep_regions.gd")
	for region_id in ["underroot_accord", "underroot_annex"]:
		var built: Node3D = DeepRegions.build(region_id, true)
		var group := built.get_node_or_null("AnnexVaultAccordResidents")
		check(group != null and group.get_child_count() == 3,
			"3 residents placed: " + region_id)
		if group != null:
			for figure in group.get_children():
				var plate := figure.get_child(figure.get_child_count() - 1) as Label3D
				check(plate != null and plate.visibility_range_end == 12.0,
					"nameplate range-culled: " + str(figure.name))
		built.free()
	var VaultRegion = preload("res://scripts/underroot/vault_region.gd")
	var vault_built: Node3D = VaultRegion.build(true)
	var vault_group := vault_built.get_node_or_null("AnnexVaultAccordResidents")
	check(vault_group != null and vault_group.get_child_count() == 3,
		"3 residents placed: underroot_vault")
	if vault_group != null:
		for figure in vault_group.get_children():
			var plate := figure.get_child(figure.get_child_count() - 1) as Label3D
			check(plate != null and plate.visibility_range_end == 12.0,
				"nameplate range-culled: " + str(figure.name))
	vault_built.free()
	print("CH4_ANNEX_VAULT_ACCORD_DEPTH_SMOKE checks=%d failures=%d" % [checks, failures])
	quit(1 if failures > 0 else 0)
