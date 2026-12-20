extends SceneTree
## Witness third asks: ten after-gated third quests for witness NPCs
## whose second-ask chains had ended (ilex/neri/cinder/lyra/nima/orra/
## hesh/bram/venn/kell). Reuse existing givers/materials/rewards; gate
## on predecessor via "after"; no new quest fields (no save-format
## change). Witness claims stay unsettled; asks end on light/home/warm.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/third_ask_quests_smoke.gd
const Items = preload("res://scripts/items.gd")
const KNOWN_KEYS := ["giver", "name", "kind", "target", "count", "after",
	"coins", "xp", "reward", "ask", "rep", "region", "sky"]
const MATERIALS := ["bark", "mist", "pith", "feather", "spark"]
const LIGHT_WORDS := ["light", "home", "warm", "hearth", "lamp", "lantern", "glow"]
const BANNED := ["bell maker", "who made the bell", "cracked the bell",
	"energy source", "the listener is", "wall builder", "built the wall",
	"chorlings came from", "caged", "cage them", "own a chorling"]
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("THIRD_ASK_QUESTS_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	# quest id -> [predecessor quest, expected giver, voice hook in ask]
	var chain := {
		"ilex_possible_seasons": ["ilex_press", "ilex", "press leaves"],
		"neri_third_sketch": ["neri_second_shelf", "neri", "second shelf"],
		"cinder_warm_bench": ["cinder_cooling", "cinder", "cooling troughs"],
		"lyra_margin_kept": ["lyra_margin", "lyra", "blank margin"],
		"nima_bench_cushions": ["nima_second_cup", "nima", "listening-post bench"],
		"orra_crossing_bench": ["orra_far_bank_lantern", "orra", "far-bank lantern"],
		"hesh_gauge_shelter": ["hesh_rain_gauge", "hesh", "rain gauge"],
		"bram_shade_cloth": ["bram_field_shade", "bram", "sorting table"],
		"venn_workshop_shelf": ["venn_evening_panes", "venn", "evening light"],
		"kell_door_lantern": ["kell_bench_by_the_door", "kell", "listening door"],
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
		var hook: String = chain[q][2]
		check(Items.QUESTS.has(q), q + " exists")
		check(Items.QUESTS.has(pred), pred + " predecessor exists")
		if not Items.QUESTS.has(q) or not Items.QUESTS.has(pred):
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
		check(Items.QUESTS[pred].get("giver", "") == giver,
			q + " predecessor " + pred + " shares giver")
		var after: Array = d.get("after", [])
		check(after == [pred], q + " gated after " + pred)
		for p in after:
			check(Items.QUESTS.has(p), q + " after-target " + str(p) + " real")
			check(order.find(p) < order.find(q),
				q + " ordered after " + str(p))
		check(d.get("kind", "") == "bring", q + " kind is bring")
		check(int(d.get("count", 0)) == 5, q + " count is 5")
		check(d.get("target", "") in MATERIALS, q + " target is existing material")
		check(Items.ITEMS.has(d.get("target", "")), q + " bring target in ITEMS")
		var reward: Dictionary = d.get("reward", {})
		check(not reward.is_empty(), q + " reward non-empty")
		for item in reward:
			check(Items.ITEMS.has(item), q + " reward " + str(item) + " in ITEMS")
			check(int(reward[item]) > 0, q + " reward " + str(item) + " positive")
		check(int(d.get("coins", 0)) > int(Items.QUESTS[pred].get("coins", 0)),
			q + " coins step up from " + pred)
		check(int(d.get("xp", 0)) > int(Items.QUESTS[pred].get("xp", 0)),
			q + " xp steps up from " + pred)
	check(Items.QUESTS.size() >= 92, "quest table at least 92 (82 -> 92 witness third asks)")
	for q in chain:
		var giver2: String = chain[q][1]
		var n := 0
		for other in Items.QUESTS:
			if Items.QUESTS[other].get("giver", "") == giver2:
				n += 1
		check(n == 4, giver2 + " now has exactly four asks (fourth asks 08:30)")
	print("third ask quests smoke: %d checks, failures: %d" % [checks, failures])
	quit(0 if failures == 0 else 1)
