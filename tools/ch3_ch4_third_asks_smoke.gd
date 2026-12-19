extends SceneTree
## Chapters III/IV depth (wave 13): third asks for Lebellia's twelve
## ward residents, the eight Lumenwater/Brass Archive residents and
## the nine Accord/Annex/Vault residents. Each already gave two
## chain-gated errands; now each gives a third, chain-gated on
## completing their own second and carrying the kindness to a new
## pairing (three wards onward in Lebellia, a new cross-region/area
## pairing in the Underroot). State is flags.chests keys only
## (ch3_/ch4lb_/ch4ava_); no save-format change, no new voices
## (lore.gd untouched), existing fields/rewards only. Cozy, ends on
## light, Chorlings never caged, no mystery answered. Rootside
## Refuge residents still give one own ask each (ch4_ch5_depth) and
## are untouched here.
## Run: godot --headless --path . --script res://tools/ch3_ch4_third_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const Ch3 = preload("res://scripts/ch3_lebellia_depth.gd")
const LumenBrass = preload("res://scripts/ch4_lumen_brass_depth.gd")
const AnnexVaultAccord = preload("res://scripts/ch4_annex_vault_accord_depth.gd")
var checks := 0
var failures := 0

# Third ask -> [giver, target, chain prerequisite (giver's second)].
const CH3_THIRD_ASKS := {
	"ilex_seed_stall_petitions": ["lebellia-ilex", "lebellia-anise", "ilex_titles_read_aloud"],
	"sapphira_bench_window_lamp": ["lebellia-sapphira", "lebellia-flint", "sapphira_seed_packet_labels"],
	"tern_conservatory_lesson": ["lebellia-tern", "lebellia-roselle", "tern_bench_pane"],
	"anise_parcel_seed_twist": ["lebellia-anise", "lebellia-swift", "anise_fern_corner_seedlings"],
	"flint_terrace_glass": ["lebellia-flint", "lebellia-myrtle", "flint_counter_bell"],
	"roselle_pavilion_orchid": ["lebellia-roselle", "lebellia-yarrow", "roselle_terrace_fern"],
	"swift_freight_waybills": ["lebellia-swift", "lebellia-cask", "swift_pavilion_parcel_shelf"],
	"myrtle_scout_tea": ["lebellia-myrtle", "lebellia-rime", "myrtle_freight_tea"],
	"yarrow_story_greetings": ["lebellia-yarrow", "lebellia-bramblette", "yarrow_scout_greeting"],
	"cask_dispatch_crate": ["lebellia-cask", "lebellia-ilex", "cask_story_circle_crates"],
	"rime_margin_chart": ["lebellia-rime", "lebellia-sapphira", "rime_dispatch_blanks"],
	"bramblette_bench_tale": ["lebellia-bramblette", "lebellia-tern", "bramblette_margin_lamp"],
}
const LB_THIRD_ASKS := {
	"sella_shelf_card_for_index": ["lumenwater-sella", "brass-willa", "sella_spring_stone_for_bench"],
	"odette_card_for_wheel_shed": ["brass-odette", "lumenwater-tobin", "odette_margin_cards_for_reeds"],
	"corin_reading_for_stacks": ["lumenwater-corin", "brass-hollis", "corin_silt_reading_for_index"],
	"ansel_cup_hook_for_spring": ["brass-ansel", "lumenwater-sella", "ansel_hinge_for_wheel"],
	"mab_reed_mat_for_plates": ["lumenwater-mab", "brass-odette", "mab_reed_shade_for_stacks"],
	"willa_card_for_silt_shelves": ["brass-willa", "lumenwater-corin", "willa_card_for_spring_shelf"],
	"tobin_pegs_for_bench": ["lumenwater-tobin", "brass-ansel", "tobin_wheel_pegs_for_plates"],
	"hollis_rung_for_reed_beds": ["brass-hollis", "lumenwater-mab", "hollis_rung_for_silt_shelves"],
}
const AVA_THIRD_ASKS := {
	"petra_cutting_for_lens": ["accord-petra", "annex-emrys", "petra_herbs_for_lanterns"],
	"noor_ribbon_for_stair": ["annex-noor", "accord-juno", "noor_ribbon_for_copies"],
	"basil_lantern_for_margins": ["vault-basil", "annex-cleo", "basil_lantern_for_lens"],
	"silas_rota_for_court": ["accord-silas", "vault-amos", "silas_rota_for_gallery"],
	"emrys_cloth_for_planters": ["annex-emrys", "accord-petra", "emrys_cloth_for_stair"],
	"rhea_pebble_for_shelves": ["vault-rhea", "annex-noor", "rhea_pebble_for_margins"],
	"juno_cushion_for_lanterns": ["accord-juno", "vault-basil", "juno_cushion_for_court"],
	"cleo_cards_for_copies": ["annex-cleo", "accord-silas", "cleo_cards_for_planters"],
	"amos_oil_for_margin_lamp": ["vault-amos", "annex-cleo", "amos_oil_for_shelf_lamp"],
}

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH3_CH4_THIRD_ASKS_FAIL " + label)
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

func run_group(depth, third_asks: Dictionary, residents: int,
		quest_total: int, key_prefix: String, label: String,
		cross_region: bool) -> void:
	# Coverage: three errands per resident, every giver->target
	# pairing in the module unique (no repeats across the chain).
	check(depth.QUESTS.size() == quest_total,
		"%s %d errands, got %d" % [label, quest_total, depth.QUESTS.size()])
	var per_giver := {}
	var pairings := {}
	for quest_id in depth.QUESTS:
		var quest: Dictionary = depth.QUESTS[quest_id]
		per_giver[quest.giver] = int(per_giver.get(quest.giver, 0)) + 1
		var pairing := str(quest.giver) + "->" + str(quest.target)
		check(not pairings.has(pairing), "pairing not repeated: " + pairing)
		pairings[pairing] = quest_id
	check(per_giver.size() == residents, label + " giver count")
	for giver in per_giver:
		check(per_giver[giver] >= 3, "at least three errands per resident: " + giver)
	for quest_id in third_asks:
		check(depth.QUESTS.has(quest_id), "third ask exists: " + quest_id)
		if not depth.QUESTS.has(quest_id):
			continue
		var quest: Dictionary = depth.QUESTS[quest_id]
		var expect: Array = third_asks[quest_id]
		check(quest.giver == expect[0] and quest.target == expect[1],
			"giver/target: " + quest_id)
		check(str(quest.get("after", "")) == expect[2],
			"chain prerequisite is second ask: " + quest_id)
		check(depth.QUESTS[expect[2]].giver == quest.giver,
			"kindness passed on (prerequisite is giver's own): " + quest_id)
		check(str(depth.QUESTS[expect[2]].get("after", "")) != "",
			"prerequisite is itself chain-gated (a second ask): " + quest_id)
		check(quest.giver != quest.target, "giver != target: " + quest_id)
		var giver_source := source_of(depth, str(quest.giver))
		var target_source := source_of(depth, str(quest.target))
		check(giver_source != "" and target_source != "",
			"giver/target are residents: " + quest_id)
		if cross_region:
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

	# Full playthrough on one save shape: testimonies first, third
	# asks locked until the giver's second errand completes, then
	# each opens and plays end to end. Completing a second errand
	# does not press the third ask into the same conversation.
	var flags := fresh_flags()
	var save_keys := flags.keys()
	for source in depth.VOICE_BY_SOURCE:
		var talk: Dictionary = depth.converse(flags, source)
		check(talk.testimony, "testimony recorded: " + source)
	for quest_id in third_asks:
		check(depth.state(flags, quest_id) == "locked",
			"third ask chain-locked at start: " + quest_id)
	for quest_id in third_asks:
		var second_id: String = third_asks[quest_id][2]
		var first_id := str(depth.QUESTS[second_id].get("after", ""))
		play_errand(depth, flags, first_id)
		check(depth.state(flags, quest_id) == "locked",
			"third ask still locked after first completes: " + quest_id)
		var done_line := play_errand(depth, flags, second_id)
		check(not done_line.contains(str(depth.QUESTS[quest_id].name)),
			"one thing per conversation: " + quest_id)
		check(depth.state(flags, quest_id) == "offer",
			"third ask opens after second completes: " + quest_id)
	for quest_id in third_asks:
		play_errand(depth, flags, quest_id)
	# Wave 20: a further talk may accept the giver's fourth ask
	# (or land a fourth ask carried to them); either way the
	# third ask must not pay out twice. Done after every third
	# ask plays, so an accepted fourth cannot shadow a third.
	for quest_id in third_asks:
		var giver_source := source_of(depth,
			str(depth.QUESTS[quest_id].giver))
		var coins_before: int = flags.coins
		var again: Dictionary = depth.converse(flags, giver_source)
		check(flags.coins == coins_before,
			"no double reward after third ask: " + quest_id)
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

	# Old-save shape: a save from before wave 13 (testimonies +
	# first/second done keys only) loads with third asks ready to
	# offer, and a save with neither stays locked, failing closed.
	var old := fresh_flags()
	for source in depth.VOICE_BY_SOURCE:
		old.testimonies.append(depth.voice_for(source))
	for quest_id in third_asks:
		var second_id: String = third_asks[quest_id][2]
		old.chests.append(depth.done_key(
			str(depth.QUESTS[second_id].get("after", ""))))
		old.chests.append(depth.done_key(second_id))
	for quest_id in third_asks:
		check(depth.state(old, quest_id) == "offer",
			"old save third ask offer: " + quest_id)
	var empty := fresh_flags()
	var any_third: String = third_asks.keys()[0]
	check(depth.state(empty, any_third) == "locked",
		label + " no testimony + no chain = locked")
	check(not depth.converse({}, depth.VOICE_BY_SOURCE.keys()[0]).changed,
		label + " malformed flags no-op")
	check(depth.state(empty, "no_such_quest") == "",
		label + " unknown quest state empty")

func _init() -> void:
	run_group(Ch3, CH3_THIRD_ASKS, 12, 48, "ch3_", "lebellia wards", false)
	run_group(LumenBrass, LB_THIRD_ASKS, 8, 32, "ch4lb_", "lumen/brass", true)
	run_group(AnnexVaultAccord, AVA_THIRD_ASKS, 9, 36, "ch4ava_",
		"accord/annex/vault", true)
	print("CH3_CH4_THIRD_ASKS_SMOKE checks=%d failures=%d" % [checks, failures])
	quit(1 if failures > 0 else 0)
