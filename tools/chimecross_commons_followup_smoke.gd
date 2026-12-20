extends SceneTree
## Chimecross commons follow-ups: after-gated second asks for all ten
## commons first quests (#288/#302). Existing givers/targets/rewards
## only; after chains only, no new save fields. Chorlings choose
## freely; mysteries stay open; each ask ends on light/home/warm.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/chimecross_commons_followup_smoke.gd
const Items = preload("res://scripts/items.gd")
const KNOWN_KEYS := ["giver", "name", "kind", "target", "count", "after",
	"coins", "xp", "reward", "ask", "rep", "region", "sky"]
const MATERIALS := ["bark", "mist", "pith", "feather", "spark"]
const LIGHT_WORDS := ["light", "home", "warm", "hearth", "lamp", "lantern", "glow"]
const BANNED := ["bell maker", "who made the bell", "cracked the bell",
	"energy source", "the listener is", "wall builder", "built the wall",
	"chorlings came from", "caged", "cage them", "own a chorling"]
const BASE_COUNT := 140
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CHIMECROSS_COMMONS_FOLLOWUP_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	# follow-up id -> [giver, first quest id, voice hook]
	var chain := {
		"marigold_guest_quilts": ["marigold", "marigold_porch_lantern", "porch lantern"],
		"miller_sack_labels": ["miller", "miller_quiet_stones", "read them aloud"],
		"nettle_second_batch": ["nettle", "nettle_green_one", "green one"],
		"flint_quiet_tongs": ["flint", "flint_almost_tin", "once for luck"],
		"sorrel_lamp_oil_list": ["sorrel", "sorrel_second_ledger", "second ledger"],
		"hopper_return_ribbons": ["hopper", "hopper_ribbon_waystone", "walk back is still free"],
		"ledger_window_lamp": ["ledger", "ledger_ribbon_latch", "exactly as it was left"],
		"reed_dewberry_shade": ["reed-tamer", "reed_quiet_sitting", "choosing always belongs"],
		"copper_folded_notes": ["market-runner", "copper_both_things", "twice across the square"],
		"fern_mortar_herbs": ["street-gardener", "fern_roots_stay", "keep the roots"],
	}
	check(Items.QUESTS.size() == BASE_COUNT + chain.size(),
		"quest count %d == base %d + %d follow-ups" % [Items.QUESTS.size(), BASE_COUNT, chain.size()])
	var seen := {}
	for q in Items.QUESTS:
		check(not seen.has(q), "unique quest id " + str(q))
		seen[q] = true
	var order: Array = Items.QUESTS.keys()
	for q in chain:
		var giver: String = chain[q][0]
		var first: String = chain[q][1]
		var hook: String = chain[q][2]
		check(Items.QUESTS.has(first), first + " first quest exists")
		check(Items.QUESTS.has(q), q + " exists")
		if not Items.QUESTS.has(q) or not Items.QUESTS.has(first):
			continue
		var d: Dictionary = Items.QUESTS[q]
		check(str(d.get("name", "")) != "", q + " named")
		var ask := str(d.get("ask", "")).strip_edges()
		check(ask.length() >= 80, q + " ask substantive")
		check(hook in ask.to_lower(), q + " ask carries giver voice hook: " + hook)
		var sentences := ask.split(". ")
		var last := str(sentences[sentences.size() - 1]).to_lower()
		var ends_on_light := false
		for w in LIGHT_WORDS:
			if w in last:
				ends_on_light = true
		check(ends_on_light, q + " ask ends on light/home/warm")
		for b in BANNED:
			check(not (b in ask.to_lower()), q + " ask free of banned phrase: " + b)
		for k in d:
			check(k in KNOWN_KEYS, q + " key " + str(k) + " is a known quest field")
		check(Items.NPCS.has(d.get("giver", "")), q + " giver in NPCS")
		check(d.get("giver", "") == giver, q + " giver is " + giver)
		check(Items.QUESTS[first].get("giver", "") == giver, q + " same giver as first quest")
		check(d.get("after", []) == [first], q + " after-gated on " + first)
		check(order.find(q) > order.find(first), q + " ordered after first quest")
		check(d.get("kind", "") == "bring", q + " kind is bring")
		check(int(d.get("count", 0)) == 5, q + " count is 5")
		check(d.get("target", "") in MATERIALS, q + " target is existing material")
		check(Items.ITEMS.has(d.get("target", "")), q + " bring target in ITEMS")
		var reward: Dictionary = d.get("reward", {})
		check(not reward.is_empty(), q + " reward non-empty")
		for item in reward:
			check(Items.ITEMS.has(item), q + " reward " + str(item) + " in ITEMS")
			check(int(reward[item]) > 0, q + " reward " + str(item) + " positive")
		check(int(d.get("coins", 0)) > 0 and int(d.get("xp", 0)) > 0,
			q + " pays coins and xp")
	print("chimecross commons followup smoke: %d checks, failures: %d" % [checks, failures])
	quit(0 if failures == 0 else 1)
