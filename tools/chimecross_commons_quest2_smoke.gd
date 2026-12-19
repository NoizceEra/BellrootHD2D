extends SceneTree
## Chimecross commons quest depth, second five: first quests for
## hopper/ledger/reed/copper/fern, completing the #249 oral-history
## commons (first five landed in #288).
## Reuse existing givers, material
## targets and rewards only; no new quest fields (hence no save-format
## change). Neighbourly care only; each ask in giver voice, ending on light.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/chimecross_commons_quest2_smoke.gd
const Items = preload("res://scripts/items.gd")
const KNOWN_KEYS := ["giver", "name", "kind", "target", "count", "after",
	"coins", "xp", "reward", "ask", "rep", "region", "sky"]
const MATERIALS := ["bark", "mist", "pith", "feather", "spark"]
const LIGHT_WORDS := ["light", "home", "warm", "hearth", "lamp", "lantern", "glow"]
# Mystery-answering / guardrail phrases that must never appear in asks.
const BANNED := ["bell maker", "who made the bell", "cracked the bell",
	"energy source", "the listener is", "wall builder", "built the wall",
	"chorlings came from", "caged", "cage them", "own a chorling"]
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CHIMECROSS_COMMONS_QUEST2_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	# quest id -> [giver, voice hook that must appear in the ask]
	var chain := {
		"hopper_ribbon_waystone": ["hopper", "walk back"],
		"ledger_ribbon_latch": ["ledger", "ribbon on the latch"],
		"reed_quiet_sitting": ["reed-tamer", "choosing always belongs"],
		"copper_both_things": ["market-runner", "twice for every note"],
		"fern_roots_stay": ["street-gardener", "let the roots stay"],
	}
	# Commons first five (#288) must be untouched by this slice.
	for prior in ["marigold_porch_lantern", "miller_quiet_stones",
			"nettle_green_one", "flint_almost_tin", "sorrel_second_ledger"]:
		check(Items.QUESTS.has(prior), prior + " prior quest exists")
	# No duplicate quest ids anywhere in the table.
	var seen := {}
	for q in Items.QUESTS:
		check(not seen.has(q), "unique quest id " + str(q))
		seen[q] = true
	var order: Array = Items.QUESTS.keys()
	for q in chain:
		var giver: String = chain[q][0]
		var hook: String = chain[q][1]
		check(Items.QUESTS.has(q), q + " exists")
		if not Items.QUESTS.has(q):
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
		# First asks are ungated and are that giver's first offered quest
		# (town.quest_of returns the first match in table order).
		var after: Array = d.get("after", [])
		check(after.is_empty(), q + " first ask ungated")
		var first_for_giver := ""
		for other in order:
			if Items.QUESTS[other].get("giver", "") == giver:
				first_for_giver = other
				break
		check(first_for_giver == q, q + " is first offered quest for " + giver)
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
	print("chimecross commons quest2 smoke: %d checks, failures: %d" % [checks, failures])
	quit(0 if failures == 0 else 1)
