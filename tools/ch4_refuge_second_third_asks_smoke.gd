extends SceneTree
## Chapter IV depth (wave 14): Rootside Refuge second + third asks.
## Audit (wave 13) found the eight refuge residents gave one own
## ask each while Lebellia/Lumenwater/Brass/Accord residents gave
## three. Now every refuge resident gives three errands: the second
## chain-gated on completing their own first, the third on their
## own second, each carrying the kindness to a new pairing (never
## the neighbour an earlier errand sent them to; each round's
## targets are all eight residents exactly once). State is
## flags.chests keys only (ch45_); no save-format change, no new
## voices. Cozy, ends on light, Chorlings never caged, no mystery
## answered.
## Run: godot --headless --path . --script res://tools/ch4_refuge_second_third_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const Depth = preload("res://scripts/ch4_ch5_depth.gd")
var checks := 0
var failures := 0

# Second ask -> [giver, target, chain prerequisite (giver's first)].
const SECOND_ASKS := {
	"fen_quiet_corner_list": ["underroot-fen", "underroot-vale", "fen_second_cot"],
	"tiller_dusk_round_snack": ["underroot-tiller", "underroot-pip", "tiller_berry_twist"],
	"vale_shelf_for_baskets": ["underroot-vale", "underroot-bram", "vale_wide_margin"],
	"pip_woven_lantern_sleeve": ["underroot-pip", "underroot-nell", "pip_last_lantern"],
	"jun_lamp_by_the_beds": ["underroot-jun", "underroot-orrin", "jun_smaller_caps"],
	"nell_rim_for_the_shelves": ["underroot-nell", "underroot-tiller", "nell_blanket_basket"],
	"orrin_rest_hall_lamp": ["underroot-orrin", "underroot-fen", "orrin_both_observations"],
	"bram_pebbles_for_the_beds_path": ["underroot-bram", "underroot-jun", "bram_pebbles_to_gate"],
}
# Third ask -> [giver, target, chain prerequisite (giver's second)].
const THIRD_ASKS := {
	"fen_suppers_for_the_round": ["underroot-fen", "underroot-jun", "fen_quiet_corner_list"],
	"tiller_thread_for_the_loom": ["underroot-tiller", "underroot-nell", "tiller_dusk_round_snack"],
	"vale_lamp_page_for_orrin": ["underroot-vale", "underroot-orrin", "vale_shelf_for_baskets"],
	"pip_quiet_corner_check": ["underroot-pip", "underroot-fen", "pip_woven_lantern_sleeve"],
	"jun_marks_for_the_archive": ["underroot-jun", "underroot-vale", "jun_lamp_by_the_beds"],
	"nell_sleeve_for_the_round": ["underroot-nell", "underroot-pip", "nell_rim_for_the_shelves"],
	"orrin_flat_stones_for_bram": ["underroot-orrin", "underroot-bram", "orrin_rest_hall_lamp"],
	"bram_shelf_stone_for_tiller": ["underroot-bram", "underroot-tiller", "bram_pebbles_for_the_beds_path"],
}
const FIRST_ASKS := ["fen_second_cot", "vale_wide_margin", "pip_last_lantern",
	"jun_smaller_caps", "tiller_berry_twist", "nell_blanket_basket",
	"orrin_both_observations", "bram_pebbles_to_gate"]
const REFUGE_SOURCES := {
	"underroot-fen": "rest_hall", "underroot-tiller": "provisions",
	"underroot-vale": "archive", "underroot-pip": "warden",
	"underroot-jun": "gardener", "underroot-nell": "weaver",
	"underroot-orrin": "lamplighter", "underroot-bram": "stonemender",
}

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH4_REFUGE_23_ASKS_FAIL " + label)
		print("FAIL ", label)

func fresh_flags() -> Dictionary:
	return {"chests": [], "testimonies": ["bramble"], "bag": {}, "coins": 40}

# Play one errand end to end through converse(): accept at the giver,
# carry the word to the target, return for the reward exactly once.
func play_errand(flags: Dictionary, quest_id: String) -> void:
	var quest: Dictionary = Depth.QUESTS[quest_id]
	var giver_source: String = REFUGE_SOURCES[quest.giver]
	var target_source: String = REFUGE_SOURCES[quest.target]
	check(Depth.state(flags, quest_id) == "offer", "offer before accept: " + quest_id)
	check(Depth.quest_of_giver(flags, str(quest.giver)) == quest_id,
		"current errand is this ask: " + quest_id)
	var accept: Dictionary = Depth.converse(flags, giver_source)
	check(accept.changed and str(accept.line).contains(str(quest.name)),
		"accept names errand: " + quest_id)
	check(Depth.state(flags, quest_id) == "seeking", "seeking: " + quest_id)
	var remind: Dictionary = Depth.converse(flags, giver_source)
	check(not remind.changed and str(remind.line).contains(str(quest.remind)),
		"remind while seeking: " + quest_id)
	var met: Dictionary = Depth.converse(flags, target_source)
	check(met.changed and str(met.line).contains(str(quest.target_line)),
		"target reply: " + quest_id)
	check(Depth.state(flags, quest_id) == "ready", "ready: " + quest_id)
	var coins_before: int = flags.coins
	var done: Dictionary = Depth.converse(flags, giver_source)
	check(done.changed and Depth.state(flags, quest_id) == "complete",
		"complete on return: " + quest_id)
	check(flags.coins == coins_before + int(quest.coins), "coins once: " + quest_id)

func _initialize() -> void:
	# Coverage: every refuge resident gives exactly three errands,
	# module total 12 -> 28 (plains errands untouched).
	check(Depth.QUESTS.size() == 36, "36 module errands, got %d" % Depth.QUESTS.size())
	var per_giver := {}
	var targets_by_giver := {}
	for quest_id in Depth.QUESTS:
		var giver: String = Depth.QUESTS[quest_id].giver
		if not REFUGE_SOURCES.has(giver):
			continue
		per_giver[giver] = int(per_giver.get(giver, 0)) + 1
		var seen: Array = targets_by_giver.get(giver, [])
		check(not Depth.QUESTS[quest_id].target in seen,
			"new pairing, no repeat target: " + quest_id)
		seen.append(Depth.QUESTS[quest_id].target)
		targets_by_giver[giver] = seen
	check(per_giver.size() == 8, "all 8 refuge residents give errands")
	for voice_id in REFUGE_SOURCES:
		check(int(per_giver.get(voice_id, 0)) == 4,
			"four errands per refuge giver (wave 20): " + voice_id)
	# Round targets: each round visits all eight residents once.
	for round_asks in [SECOND_ASKS, THIRD_ASKS]:
		var round_targets := {}
		for quest_id in round_asks:
			round_targets[round_asks[quest_id][1]] = quest_id
		check(round_targets.size() == 8, "round targets all 8 residents")
	# Ask data: chain points at the giver's own previous errand,
	# dialogue substantive, cozy, ends on light, answers no mystery,
	# Chorlings never caged/owned, reward grows along the chain.
	for asks in [SECOND_ASKS, THIRD_ASKS]:
		for quest_id in asks:
			check(Depth.QUESTS.has(quest_id), "ask exists: " + quest_id)
			if not Depth.QUESTS.has(quest_id):
				continue
			var quest: Dictionary = Depth.QUESTS[quest_id]
			var expect: Array = asks[quest_id]
			check(quest.giver == expect[0] and quest.target == expect[1],
				"giver/target: " + quest_id)
			check(str(quest.get("after", "")) == expect[2],
				"chain prerequisite: " + quest_id)
			check(Depth.QUESTS[expect[2]].giver == quest.giver,
				"prerequisite is giver's own previous ask: " + quest_id)
			check(int(quest.coins) > int(Depth.QUESTS[expect[2]].coins),
				"reward grows along chain: " + quest_id)
			check(Items.ITEMS.has(quest.material)
				and not quest.material in Items.STORY_ITEMS
				and int(quest.count) > 0, "reward valid: " + quest_id)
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
	# Full refuge playthrough on one save shape: testimonies first,
	# second asks locked until the giver's first completes, third
	# asks locked until the second completes, then all 24 play end
	# to end in chain order.
	var flags := fresh_flags()
	var save_keys := flags.keys()
	for voice_id in REFUGE_SOURCES:
		var talk: Dictionary = Depth.converse(flags, REFUGE_SOURCES[voice_id])
		check(talk.testimony, "testimony recorded: " + voice_id)
	for quest_id in SECOND_ASKS:
		check(Depth.state(flags, quest_id) == "locked",
			"second ask chain-locked at start: " + quest_id)
	for quest_id in THIRD_ASKS:
		check(Depth.state(flags, quest_id) == "locked",
			"third ask chain-locked at start: " + quest_id)
	for quest_id in FIRST_ASKS:
		play_errand(flags, quest_id)
	for quest_id in THIRD_ASKS:
		check(Depth.state(flags, quest_id) == "locked",
			"third ask still locked before second: " + quest_id)
	for quest_id in SECOND_ASKS:
		play_errand(flags, quest_id)
	for quest_id in THIRD_ASKS:
		play_errand(flags, quest_id)
	# Wave 20: further talks accept each giver's fourth ask (or
	# land one carried to them); no third-ask reward repeats.
	var coins_settled: int = flags.coins
	for voice_id in REFUGE_SOURCES:
		var talk: Dictionary = Depth.converse(flags, REFUGE_SOURCES[voice_id])
		check(str(talk.line).length() > 0, "fourth ask talk: " + voice_id)
	check(flags.coins == coins_settled, "no double reward after settling")
	# Save shape untouched: same top-level keys, errand state only in
	# ch45_ chest keys, prior testimony preserved.
	check(flags.keys() == save_keys, "no new save fields")
	for key in flags.chests:
		check(str(key).begins_with("ch45_"), "chests-only state: " + str(key))
	check(flags.chests.size() == 80,
		"24 errands x ask/met/done keys + 8 fourth-ask keys, got %d" % flags.chests.size())
	check("bramble" in flags.testimonies, "existing testimony untouched")
	check(flags.testimonies.size() == 9,
		"8 refuge testimonies + prior, got %d" % flags.testimonies.size())
	print("ch4 refuge second+third asks smoke: %d checks, failures: %d" % [checks, failures])
	quit(0 if failures == 0 else 1)
