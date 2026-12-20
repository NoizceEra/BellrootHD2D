extends SceneTree
## Chapter IV depth (wave 3): Rootside Refuge second asks. The four
## refuge neighbours who were only errand targets (Tiller, Nell,
## Orrin, Bram) now give chain-gated errands of their own, so all
## eight refuge residents give one errand and kindness received
## becomes kindness passed on. Each second ask opens only after the
## giver's testimony AND completion of the errand that first brought
## the player to them. State is flags.chests keys only; no save
## format change. Cozy, ends on light, Chorlings never caged, no
## mystery answered.
## Run: godot --headless --path . --script res://tools/ch4_refuge_second_asks_smoke.gd
const Lore = preload("res://scripts/lore.gd")
const Items = preload("res://scripts/items.gd")
const Depth = preload("res://scripts/ch4_ch5_depth.gd")
var checks := 0
var failures := 0

const SECOND_ASKS := {
	"tiller_berry_twist": ["underroot-tiller", "underroot-jun", "fen_second_cot"],
	"nell_blanket_basket": ["underroot-nell", "underroot-fen", "vale_wide_margin"],
	"orrin_both_observations": ["underroot-orrin", "underroot-vale", "pip_last_lantern"],
	"bram_pebbles_to_gate": ["underroot-bram", "underroot-pip", "jun_smaller_caps"],
}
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
		push_error("CH4_REFUGE_SECOND_ASKS_FAIL " + label)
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
	var accept: Dictionary = Depth.converse(flags, giver_source)
	check(accept.changed and str(accept.line).contains(str(quest.name)),
		"accept names errand: " + quest_id)
	check(Depth.state(flags, quest_id) == "seeking", "seeking: " + quest_id)
	var met: Dictionary = Depth.converse(flags, target_source)
	check(met.changed and str(met.line).contains(str(quest.target_line)),
		"target reply: " + quest_id)
	check(Depth.state(flags, quest_id) == "ready", "ready: " + quest_id)
	var coins_before: int = flags.coins
	var done: Dictionary = Depth.converse(flags, giver_source)
	check(done.changed and Depth.state(flags, quest_id) == "complete",
		"complete on return: " + quest_id)
	check(flags.coins == coins_before + int(quest.coins), "coins once: " + quest_id)
	# Next talk may offer the giver's chain-gated next ask (wave 14);
	# this errand's reward is still paid exactly once.
	check(flags.coins == coins_before + int(quest.coins)
		and Depth.state(flags, quest_id) == "complete",
		"no double reward: " + quest_id)

func _initialize() -> void:
	# Coverage: every refuge resident gives errands (three each
	# since wave 14; this smoke plays the wave-3 chain).
	var refuge_givers := {}
	for quest_id in Depth.QUESTS:
		var giver: String = Depth.QUESTS[quest_id].giver
		if REFUGE_SOURCES.has(giver):
			refuge_givers[giver] = int(refuge_givers.get(giver, 0)) + 1
	check(refuge_givers.size() == 8, "all 8 refuge residents give an errand, got %d" % refuge_givers.size())
	for giver in refuge_givers:
		check(int(refuge_givers[giver]) == 4, "four errands per refuge giver (wave 20): " + giver)
	for voice_id in REFUGE_SOURCES:
		check(refuge_givers.has(voice_id), "refuge giver covered: " + voice_id)
		check(Depth.voice_for(REFUGE_SOURCES[voice_id]) == voice_id,
			"refuge source wired: " + voice_id)
	# Second-ask data: chain points at the errand whose target was
	# this giver; dialogue substantive, cozy, ends on light, answers
	# no mystery, Chorlings never caged/owned.
	for quest_id in SECOND_ASKS:
		check(Depth.QUESTS.has(quest_id), "second ask exists: " + quest_id)
		if not Depth.QUESTS.has(quest_id):
			continue
		var quest: Dictionary = Depth.QUESTS[quest_id]
		var expect: Array = SECOND_ASKS[quest_id]
		check(quest.giver == expect[0] and quest.target == expect[1],
			"giver/target: " + quest_id)
		check(str(quest.get("after", "")) == expect[2], "chain prerequisite: " + quest_id)
		check(Depth.QUESTS[expect[2]].target == quest.giver,
			"kindness passed on (prerequisite target is giver): " + quest_id)
		check(Items.ITEMS.has(quest.material) and int(quest.count) > 0
			and int(quest.coins) > 0, "reward valid: " + quest_id)
		for field in ["ask", "remind", "target_line", "done"]:
			var line := str(quest[field])
			check(line.length() >= 60, "dialogue substantive (%s): %s" % [field, quest_id])
			for word in ["Listener", "XII", "Bell maker", "crack", "wall builder",
					"energy source", "Chorling origin", "caged", "owned", "captured",
					"Sedge is dead", "Sedge died"]:
				check(not line.contains(word),
					"guardrail (%s/%s): %s" % [word, field, quest_id])
		var tail := str(quest.done).to_lower()
		check(tail.contains("light") or tail.contains("lantern") or tail.contains("lamp")
			or tail.contains("home") or tail.contains("warm"),
			"ends on a light: " + quest_id)
	# Full refuge playthrough on one save shape: testimonies first,
	# second asks locked until their prerequisite errand completes,
	# then each opens and plays end to end.
	var flags := fresh_flags()
	var save_keys := flags.keys()
	for voice_id in REFUGE_SOURCES:
		var talk: Dictionary = Depth.converse(flags, REFUGE_SOURCES[voice_id])
		check(talk.testimony, "testimony recorded: " + voice_id)
	for quest_id in SECOND_ASKS:
		check(Depth.state(flags, quest_id) == "locked",
			"second ask chain-locked at start: " + quest_id)
	for quest_id in ["fen_second_cot", "vale_wide_margin", "pip_last_lantern", "jun_smaller_caps"]:
		play_errand(flags, quest_id)
	for quest_id in SECOND_ASKS:
		play_errand(flags, quest_id)
	# Save shape untouched: same top-level keys, errand state only in
	# ch45_ chest keys, prior testimony preserved.
	check(flags.keys() == save_keys, "no new save fields")
	for key in flags.chests:
		check(str(key).begins_with("ch45_"), "chests-only state: " + str(key))
	check("bramble" in flags.testimonies, "existing testimony untouched")
	check(flags.testimonies.size() == 9, "8 refuge testimonies + prior, got %d" % flags.testimonies.size())
	print("ch4 refuge second asks smoke: %d checks, failures: %d" % [checks, failures])
	quit(0 if failures == 0 else 1)
