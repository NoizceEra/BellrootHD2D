extends SceneTree
## Chapter II quest-chain depth, fourth set: the remaining Cloudgrove givers
## (mira_route_copies after cg_routes, bellin_both_versions after
## cg_bellhouse, aster_gap_left_blank after cg_stargap,
## aurel_anchor_tended after cg_anchor) — every Cloudgrove quest
## giver now has a follow-up; tied-or-free and the missing year
## stay open in the ask text
## reuse existing givers, targets and
## rewards only, gate on their predecessor via "after", and pay in
## line with their neighbours. Pure data check; no scene, no save,
## no new quest fields (hence no save-format change).
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/ch2_quest_chain4_smoke.gd
const Items = preload("res://scripts/items.gd")
const Data = preload("res://scripts/data.gd")
# Every key any existing quest entry may carry; a new key would mean
# new state handling, so the follow-ups must stay inside this set.
const KNOWN_KEYS := ["giver", "name", "kind", "target", "count", "after",
	"coins", "xp", "reward", "ask", "rep", "region", "sky"]
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH2_QUEST_CHAIN4_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	# quest id -> [predecessor quest, expected giver]
	var chain := {
		"mira_route_copies": ["cg_routes", "mira"],
		"bellin_both_versions": ["cg_bellhouse", "bellin"],
		"aster_gap_left_blank": ["cg_stargap", "aster"],
		"aurel_anchor_tended": ["cg_anchor", "aurel"],
	}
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
		check(str(d.get("ask", "")).strip_edges() != "", q + " ask non-empty")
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
		# Target is a real item (bring) or enemy (kill); count positive.
		check(int(d.get("count", 0)) > 0, q + " count positive")
		if d.get("kind", "") == "bring":
			check(Items.ITEMS.has(d.get("target", "")),
				q + " bring target in ITEMS")
		elif d.get("kind", "") == "kill":
			check(Data.ENEMIES.has(d.get("target", "")),
				q + " kill target in ENEMIES")
		else:
			check(false, q + " kind is bring or kill")
		# Every reward is a real item in a positive amount.
		var reward: Dictionary = d.get("reward", {})
		check(not reward.is_empty(), q + " reward non-empty")
		for item in reward:
			check(Items.ITEMS.has(item), q + " reward " + str(item) + " in ITEMS")
			check(int(reward[item]) > 0, q + " reward " + str(item) + " positive")
		# Pay stays in the Chapter II neighbour band (Inner Roads
		# witnesses 180-380 coins/300-560 xp; Cloudgrove asks run to
		# cg_anchor 400/700), a step up from the predecessor without
		# leaving Chapter II behind.
		check(int(d.get("coins", 0)) >= 120 and int(d.get("coins", 0)) <= 400,
			q + " coins in neighbour band")
		check(int(d.get("xp", 0)) >= 260 and int(d.get("xp", 0)) <= 800,
			q + " xp in neighbour band")
		check(int(d.get("xp", 0)) > int(Items.QUESTS[pred].get("xp", 0)),
			q + " xp steps up from " + pred)
	print("ch2 quest chain4 smoke: %d checks, failures: %d" % [checks, failures])
	quit(0 if failures == 0 else 1)
