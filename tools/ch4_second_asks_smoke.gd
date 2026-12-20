extends SceneTree
## Chapter IV depth (wave 10): second asks for the Lumenwater/Brass
## Archive residents (8) and the Accord/Annex/Vault residents (9).
## Each already gave one after-gated errand; now each gives a
## second, chain-gated on completing their own first and carrying
## the kindness to a new cross-region/area pairing. State is
## flags.chests keys only (ch4lb_/ch4ava_); no save-format change,
## no new voices (lore.gd untouched). Cozy, ends on light,
## Chorlings never caged, no mystery answered. Rootside Refuge
## second asks (wave 3) are a different module and untouched here.
## Run: godot --headless --path . --script res://tools/ch4_second_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const LumenBrass = preload("res://scripts/ch4_lumen_brass_depth.gd")
const AnnexVaultAccord = preload("res://scripts/ch4_annex_vault_accord_depth.gd")
var checks := 0
var failures := 0

# Second ask -> [giver, target, chain prerequisite (giver's first)].
const LB_SECOND_ASKS := {
	"sella_spring_stone_for_bench": ["lumenwater-sella", "brass-ansel", "sella_jar_for_plates"],
	"odette_margin_cards_for_reeds": ["brass-odette", "lumenwater-mab", "odette_label_for_silt"],
	"corin_silt_reading_for_index": ["lumenwater-corin", "brass-willa", "corin_coil_for_bench"],
	"ansel_hinge_for_wheel": ["brass-ansel", "lumenwater-tobin", "ansel_clasp_for_reeds"],
	"mab_reed_shade_for_stacks": ["lumenwater-mab", "brass-hollis", "mab_mat_for_index"],
	"willa_card_for_spring_shelf": ["brass-willa", "lumenwater-sella", "willa_card_for_wheel"],
	"tobin_wheel_pegs_for_plates": ["lumenwater-tobin", "brass-odette", "tobin_oil_for_stacks"],
	"hollis_rung_for_silt_shelves": ["brass-hollis", "lumenwater-corin", "hollis_cup_for_spring"],
}
const AVA_SECOND_ASKS := {
	"petra_herbs_for_lanterns": ["accord-petra", "vault-basil", "petra_cutting_for_shelves"],
	"noor_ribbon_for_copies": ["annex-noor", "accord-silas", "noor_ribbon_for_lanterns"],
	"basil_lantern_for_lens": ["vault-basil", "annex-emrys", "basil_oil_for_copies"],
	"silas_rota_for_gallery": ["accord-silas", "vault-rhea", "silas_sheet_for_lens"],
	"emrys_cloth_for_stair": ["annex-emrys", "accord-juno", "emrys_cloth_for_gallery"],
	"rhea_pebble_for_margins": ["vault-rhea", "annex-cleo", "rhea_stone_for_stair"],
	"juno_cushion_for_court": ["accord-juno", "vault-amos", "juno_note_for_margins"],
	"cleo_cards_for_planters": ["annex-cleo", "accord-petra", "cleo_markers_for_court"],
	"amos_oil_for_shelf_lamp": ["vault-amos", "annex-noor", "amos_ash_for_planters"],
}

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH4_SECOND_ASKS_FAIL " + label)
		print("FAIL ", label)

func fresh_flags() -> Dictionary:
	return {"chests": [], "testimonies": ["bramble"], "bag": {}, "coins": 40}

func source_of(depth, voice_id: String) -> String:
	for source in depth.VOICE_BY_SOURCE:
		if depth.VOICE_BY_SOURCE[source] == voice_id:
			return source
	return ""

# Play one errand end to end through converse(): accept at the giver,
# carry the word to the target, return for the reward exactly once.
# Returns the completion line so callers can assert what it did not
# also do (one thing per conversation).
func play_errand(depth, flags: Dictionary, quest_id: String) -> String:
	var quest: Dictionary = depth.QUESTS[quest_id]
	var giver_source := source_of(depth, str(quest.giver))
	var target_source := source_of(depth, str(quest.target))
	check(depth.state(flags, quest_id) == "offer", "offer before accept: " + quest_id)
	var accept: Dictionary = depth.converse(flags, giver_source)
	check(accept.changed and str(accept.line).contains(str(quest.name)),
		"accept names errand: " + quest_id)
	check(depth.state(flags, quest_id) == "seeking", "seeking: " + quest_id)
	var remind: Dictionary = depth.converse(flags, giver_source)
	check(not remind.changed and str(remind.line).contains(str(quest.remind)),
		"remind without state change: " + quest_id)
	var met: Dictionary = depth.converse(flags, target_source)
	check(met.changed and str(met.line).contains(str(quest.target_line)),
		"target reply: " + quest_id)
	check(depth.state(flags, quest_id) == "ready", "ready: " + quest_id)
	var coins_before: int = flags.coins
	var done: Dictionary = depth.converse(flags, giver_source)
	check(done.changed and depth.state(flags, quest_id) == "complete",
		"complete on return: " + quest_id)
	check(flags.coins == coins_before + int(quest.coins), "coins once: " + quest_id)
	return str(done.line)

func run_group(depth, second_asks: Dictionary, residents: int,
		quest_total: int, key_prefix: String, label: String) -> void:
	# Coverage: two errands per resident, second asks are new
	# pairings (target differs from the first ring's target) and
	# still cross to another region/area.
	check(depth.QUESTS.size() == quest_total,
		"%s %d errands, got %d" % [label, quest_total, depth.QUESTS.size()])
	var per_giver := {}
	for quest_id in depth.QUESTS:
		var giver: String = depth.QUESTS[quest_id].giver
		per_giver[giver] = int(per_giver.get(giver, 0)) + 1
	check(per_giver.size() == residents, label + " giver count")
	for giver in per_giver:
		check(per_giver[giver] == 4, "four errands per resident (wave 20): " + giver)
	for quest_id in second_asks:
		check(depth.QUESTS.has(quest_id), "second ask exists: " + quest_id)
		if not depth.QUESTS.has(quest_id):
			continue
		var quest: Dictionary = depth.QUESTS[quest_id]
		var expect: Array = second_asks[quest_id]
		check(quest.giver == expect[0] and quest.target == expect[1],
			"giver/target: " + quest_id)
		check(str(quest.get("after", "")) == expect[2],
			"chain prerequisite: " + quest_id)
		check(depth.QUESTS[expect[2]].giver == quest.giver,
			"kindness passed on (prerequisite is giver's first): " + quest_id)
		check(depth.QUESTS[expect[2]].target != quest.target,
			"new pairing, not first-ring repeat: " + quest_id)
		check(quest.giver != quest.target, "giver != target: " + quest_id)
		var giver_source := source_of(depth, str(quest.giver))
		var target_source := source_of(depth, str(quest.target))
		check(giver_source != "" and target_source != "",
			"giver/target are residents: " + quest_id)
		check(depth.RESIDENTS[giver_source].region
			!= depth.RESIDENTS[target_source].region,
			"errand crosses regions/areas: " + quest_id)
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
			or tail.contains("lamp") or tail.contains("home")
			or tail.contains("warm"), "ends on a light: " + quest_id)

	# Full playthrough on one save shape: testimonies first, second
	# asks locked until the giver's first errand completes, then
	# each opens and plays end to end. Completing a first errand
	# does not press the second ask into the same conversation.
	var flags := fresh_flags()
	var save_keys := flags.keys()
	for source in depth.VOICE_BY_SOURCE:
		var talk: Dictionary = depth.converse(flags, source)
		check(talk.testimony, "testimony recorded: " + source)
	for quest_id in second_asks:
		check(depth.state(flags, quest_id) == "locked",
			"second ask chain-locked at start: " + quest_id)
	for quest_id in second_asks:
		var first_id: String = second_asks[quest_id][2]
		var done_line := play_errand(depth, flags, first_id)
		check(not done_line.contains(str(depth.QUESTS[quest_id].name)),
			"one thing per conversation: " + quest_id)
		check(depth.state(flags, quest_id) == "offer",
			"second ask opens after first completes: " + quest_id)
	for quest_id in second_asks:
		play_errand(depth, flags, quest_id)
		var giver_source := source_of(depth,
			str(depth.QUESTS[quest_id].giver))
		var coins_before: int = flags.coins
		var again: Dictionary = depth.converse(flags, giver_source)
		# Wave 13: talking again now offers the third ask; it must
		# not re-pay the second ask's reward.
		check(flags.coins == coins_before
			and not str(again.line).contains(str(depth.QUESTS[quest_id].done)),
			"no double reward after second ask: " + quest_id)
	# Save shape untouched: same top-level keys, errand state only
	# in this module's chest keys, prior testimony preserved.
	check(flags.keys() == save_keys, label + " no new save fields")
	for key in flags.chests:
		check(typeof(key) == TYPE_STRING
			and str(key).begins_with(key_prefix),
			"chests-only state: " + str(key))
	check("bramble" in flags.testimonies,
		label + " existing testimony untouched")
	check(flags.testimonies.size() == residents + 1,
		label + " testimonies + prior")

	# Old-save shape: a save from before wave 10 (testimonies +
	# first errand done keys only) loads with second asks ready to
	# offer, and a save with neither stays locked, failing closed.
	var old := fresh_flags()
	for source in depth.VOICE_BY_SOURCE:
		old.testimonies.append(depth.voice_for(source))
	for quest_id in second_asks:
		old.chests.append(depth.done_key(str(second_asks[quest_id][2])))
	for quest_id in second_asks:
		check(depth.state(old, quest_id) == "offer",
			"old save second ask offer: " + quest_id)
	var empty := fresh_flags()
	var any_second: String = second_asks.keys()[0]
	check(depth.state(empty, any_second) == "locked",
		label + " no testimony + no chain = locked")
	check(not depth.converse({}, depth.VOICE_BY_SOURCE.keys()[0]).changed,
		label + " malformed flags no-op")
	check(depth.state(empty, "no_such_quest") == "",
		label + " unknown quest state empty")

func _init() -> void:
	run_group(LumenBrass, LB_SECOND_ASKS, 8, 32, "ch4lb_", "lumen/brass")
	run_group(AnnexVaultAccord, AVA_SECOND_ASKS, 9, 36, "ch4ava_",
		"accord/annex/vault")
	print("CH4_SECOND_ASKS_SMOKE checks=%d failures=%d" % [checks, failures])
	quit(1 if failures > 0 else 0)
