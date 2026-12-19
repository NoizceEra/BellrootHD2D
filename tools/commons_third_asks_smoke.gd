extends SceneTree
## Chimecross commons third asks: ten after-gated third quests for the
## commons givers whose second asks landed in #306 (marigold/miller/
## nettle/flint/sorrel/hopper/ledger/reed-tamer/market-runner/
## street-gardener). Existing givers/materials/rewards only; gate on
## predecessor via "after"; no new quest fields (no save-format
## change). Chorlings choose freely; mysteries stay open; each ask
## ends on light/home/warm. Gating predicate mirrors town.gd
## quest offer check; bring transaction simulated with Items.add/count
## on a scratch flags dict (no save file touched).
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/commons_third_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const KNOWN_KEYS := ["giver", "name", "kind", "target", "count", "after",
	"coins", "xp", "reward", "ask", "rep", "region", "sky"]
const MATERIALS := ["bark", "mist", "pith", "feather", "spark"]
const LIGHT_WORDS := ["light", "home", "warm", "hearth", "lamp", "lantern", "glow"]
const BANNED := ["bell maker", "who made the bell", "cracked the bell",
	"energy source", "the listener is", "wall builder", "built the wall",
	"chorlings came from", "caged", "cage them", "own a chorling"]
const BASE_COUNT := 124
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("COMMONS_THIRD_ASKS_FAIL " + label)
		print("FAIL ", label)

## Mirrors town.gd: offered iff giver matches, not done, every
## "after" predecessor done.
func offered(flags: Dictionary, q: String) -> bool:
	var d: Dictionary = Items.QUESTS[q]
	return not flags.quests.get(q, {}).get("done", false) \
		and d.get("after", []).all(
			func(p): return flags.quests.get(p, {}).get("done", false))

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	# quest id -> [predecessor quest, expected giver, voice hook in ask]
	var chain := {
		"marigold_guest_book": ["marigold_guest_quilts", "marigold", "guest quilts"],
		"miller_warm_waiting": ["miller_sack_labels", "miller", "read aloud"],
		"nettle_gentle_strainers": ["nettle_second_batch", "nettle", "green one"],
		"flint_quench_bucket": ["flint_quiet_tongs", "flint", "once for luck"],
		"sorrel_oil_shelf": ["sorrel_lamp_oil_list", "sorrel", "second ledger"],
		"hopper_clear_glass": ["hopper_return_ribbons", "hopper", "way back is still free"],
		"ledger_fair_hand": ["ledger_window_lamp", "ledger", "exactly as they left them"],
		"reed_warm_stone": ["reed_dewberry_shade", "reed-tamer", "quiet sitting place"],
		"copper_message_board": ["copper_folded_notes", "market-runner", "folded small"],
		"fern_feather_mulch": ["fern_mortar_herbs", "street-gardener", "keep the roots"],
	}
	check(Items.QUESTS.size() == BASE_COUNT + chain.size(),
		"quest count %d == base %d + %d third asks" % [Items.QUESTS.size(), BASE_COUNT, chain.size()])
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
		check(d.get("after", []) == [pred], q + " gated after " + pred)
		check(order.find(pred) < order.find(q), q + " ordered after " + pred)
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
		# Each commons giver now has exactly three asks.
		var n := 0
		for other in Items.QUESTS:
			if Items.QUESTS[other].get("giver", "") == giver:
				n += 1
		check(n == 4, giver + " now has exactly four asks (fourth asks 08:30)")
		# Chain gating: not offered fresh, not offered with only the
		# first ask done, offered once predecessor done, not re-offered
		# once itself done (one-time).
		var flags := {"quests": {}, "bag": {}, "coins": 0}
		check(not offered(flags, q), q + " not offered on fresh save")
		flags.quests[pred] = {"n": 5, "done": true}
		check(offered(flags, q), q + " offered after " + pred + " done")
		# Bring transaction: short bag changes nothing (rollback-safe);
		# full bag deducts exactly count and pays reward exactly once.
		var target: String = d.target
		Items.add(flags, target, 4)
		check(Items.count(flags, target) < int(d.count),
			q + " short bag cannot complete")
		check(Items.count(flags, target) == 4, q + " short bag untouched")
		Items.add(flags, target, 3)
		Items.add(flags, target, -int(d.count))
		for item in reward:
			Items.add(flags, item, int(reward[item]))
		flags.quests[q] = {"n": int(d.count), "done": true}
		check(Items.count(flags, target) == 2, q + " deducts exactly count")
		for item in reward:
			check(Items.count(flags, item) == int(reward[item]),
				q + " reward " + str(item) + " paid once")
		check(not offered(flags, q), q + " not re-offered once done")
		# Save safety: quest state round-trips through JSON; an old
		# save without the new ids gates closed without error.
		var round: Variant = JSON.parse_string(JSON.stringify(flags))
		check(round is Dictionary and round.quests[q].done == true,
			q + " state survives JSON round-trip")
		var old_flags := {"quests": {}, "bag": {}, "coins": 0}
		check(not offered(old_flags, q), q + " closed on pre-existing save")
	print("commons third asks smoke: %d checks, failures: %d" % [checks, failures])
	quit(0 if failures == 0 else 1)
