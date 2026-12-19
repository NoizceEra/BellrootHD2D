extends SceneTree
## Road-keeper quest-chain depth: four follow-ups (bramble_second_shelf
## after stall, morel_rain_caps after medicine, wick_fog_lamps after
## lanterns, cog_storm_jars after salvage) reuse existing givers,
## material targets and rewards only, gate on their predecessor via
## "after", and pay a step above their predecessor. Pure data check;
## no scene, no save, no new quest fields (hence no save-format change).
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/road_keeper_quest_chain_smoke.gd
const Items = preload("res://scripts/items.gd")
const Data = preload("res://scripts/data.gd")
# Every key any existing quest entry may carry; a new key would mean
# new state handling, so the follow-ups must stay inside this set.
const KNOWN_KEYS := ["giver", "name", "kind", "target", "count", "after",
	"coins", "xp", "reward", "ask", "rep", "region", "sky"]
const MATERIALS := ["bark", "mist", "pith", "feather", "spark"]
const LIGHT_WORDS := ["light", "home", "warm", "hearth", "lamp", "lantern", "glow"]
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ROAD_KEEPER_QUEST_CHAIN_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	# quest id -> [predecessor quest, expected giver]
	var chain := {
		"bramble_second_shelf": ["stall", "bramble"],
		"morel_rain_caps": ["medicine", "morel"],
		"wick_fog_lamps": ["lanterns", "wick"],
		"cog_storm_jars": ["salvage", "cog"],
	}
	# Predecessors must be unchanged by this slice.
	var predecessors := {
		"stall": ["bramble", "bring", "pith", 5, 80, 150],
		"medicine": ["morel", "bring", "bark", 6, 120, 260],
		"lanterns": ["wick", "bring", "mist", 6, 90, 320],
		"salvage": ["cog", "kill", "beetle", 6, 260, 460],
	}
	for pred in predecessors:
		check(Items.QUESTS.has(pred), pred + " predecessor exists")
		if not Items.QUESTS.has(pred):
			continue
		var p: Dictionary = Items.QUESTS[pred]
		var want: Array = predecessors[pred]
		check(p.get("giver", "") == want[0], pred + " giver unchanged")
		check(p.get("kind", "") == want[1], pred + " kind unchanged")
		check(p.get("target", "") == want[2], pred + " target unchanged")
		check(int(p.get("count", 0)) == int(want[3]), pred + " count unchanged")
		check(int(p.get("coins", 0)) == int(want[4]), pred + " coins unchanged")
		check(int(p.get("xp", 0)) == int(want[5]), pred + " xp unchanged")
	check(Data.ENEMIES.has("beetle"), "salvage kill target beetle in ENEMIES")
	# No duplicate quest ids anywhere in the table.
	var seen := {}
	for q in Items.QUESTS:
		check(not seen.has(q), "unique quest id " + str(q))
		seen[q] = true
	var order: Array = Items.QUESTS.keys()
	for q in chain:
		var pred: String = chain[q][0]
		var giver: String = chain[q][1]
		check(Items.QUESTS.has(q), q + " exists")
		if not Items.QUESTS.has(q):
			continue
		var d: Dictionary = Items.QUESTS[q]
		check(str(d.get("name", "")) != "", q + " named")
		var ask := str(d.get("ask", "")).strip_edges()
		check(ask.length() >= 80, q + " ask substantive")
		# Ask ends on a light/home/warm note (last sentence).
		var sentences := ask.split(". ")
		var last := str(sentences[sentences.size() - 1]).to_lower()
		var ends_on_light := false
		for w in LIGHT_WORDS:
			if w in last:
				ends_on_light = true
		check(ends_on_light, q + " ask ends on light/home/warm")
		# No new fields, flags or save state: known keys only.
		for k in d:
			check(k in KNOWN_KEYS, q + " key " + str(k) + " is a known quest field")
		# Giver is a real NPC and the same neighbour who gave the first ask.
		check(Items.NPCS.has(d.get("giver", "")), q + " giver in NPCS")
		check(d.get("giver", "") == giver, q + " giver is " + giver)
		check(Items.QUESTS.has(pred)
			and Items.QUESTS[pred].get("giver", "") == giver,
			q + " predecessor " + pred + " shares giver")
		# "after" gate references the real predecessor, listed before it
		# so town.quest_of offers the first ask before the follow-up.
		var after: Array = d.get("after", [])
		check(after == [pred], q + " gated after " + pred)
		for p in after:
			check(Items.QUESTS.has(p), q + " after-target " + str(p) + " real")
			check(order.find(p) < order.find(q),
				q + " ordered after " + str(p))
		# Follow-up shape: bring five of an existing material.
		check(d.get("kind", "") == "bring", q + " kind is bring")
		check(int(d.get("count", 0)) == 5, q + " count is 5")
		check(d.get("target", "") in MATERIALS, q + " target is existing material")
		check(Items.ITEMS.has(d.get("target", "")), q + " bring target in ITEMS")
		# Every reward is a real item in a positive amount.
		var reward: Dictionary = d.get("reward", {})
		check(not reward.is_empty(), q + " reward non-empty")
		for item in reward:
			check(Items.ITEMS.has(item), q + " reward " + str(item) + " in ITEMS")
			check(int(reward[item]) > 0, q + " reward " + str(item) + " positive")
		# Pay steps up from the predecessor, in line with neighbours.
		check(int(d.get("coins", 0)) > int(Items.QUESTS[pred].get("coins", 0)),
			q + " coins step up from " + pred)
		check(int(d.get("xp", 0)) > int(Items.QUESTS[pred].get("xp", 0)),
			q + " xp steps up from " + pred)
	print("road keeper quest chain smoke: %d checks, failures: %d" % [checks, failures])
	quit(0 if failures == 0 else 1)
