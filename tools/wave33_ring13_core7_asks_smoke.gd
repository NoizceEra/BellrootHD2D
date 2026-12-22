extends SceneTree
## Wave 33 Slice A: ring thirteenth asks (20, eight pockets
## onward in the same circuit -- a shift no earlier round
## used -- audited new against rounds 1-12, targets once,
## no 2-cycles, four loops of five) + Chapter I core /
## guardian-road keepers seventh asks (8, chain-gated on
## each giver's sixth; the sixth round landed in wave 30).
## Ring 240 -> 260, Items quests 158 -> 166,
## journal/chain 818 -> 838. State only in flags.chests
## string keys (ring_ask13_ etc) / existing quest fields:
## no save-format change, no mystery answered.
## Run: godot --headless --path . --script res://tools/wave33_ring13_core7_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const Ring = preload("res://scripts/ring_resident_depth.gd")
const Waymarks = preload("res://scripts/journal_waymarks.gd")
var checks := 0
var failures := 0

const RING_THIRTEENTH := {
	"orrin_onward_spindle_thirteenth": ["ring-orrin", "ring-spindle", "orrin_onward_inkwell_twelfth"],
	"rill_onward_crabapple_thirteenth": ["ring-rill", "ring-crabapple", "rill_onward_tansy_twelfth"],
	"barley_onward_orrin_thirteenth": ["ring-barley", "ring-orrin", "barley_onward_bobbin_twelfth"],
	"slate_onward_rill_thirteenth": ["ring-slate", "ring-rill", "slate_onward_pollen_twelfth"],
	"clover_onward_barley_thirteenth": ["ring-clover", "ring-barley", "clover_onward_lark_twelfth"],
	"copper_onward_slate_thirteenth": ["ring-copper", "ring-slate", "copper_onward_pearl_twelfth"],
	"fable_onward_clover_thirteenth": ["ring-fable", "ring-clover", "fable_onward_honey_twelfth"],
	"ash_onward_copper_thirteenth": ["ring-ash", "ring-copper", "ash_onward_mica_twelfth"],
	"spindle_onward_fable_thirteenth": ["ring-spindle", "ring-fable", "spindle_onward_sorrel_twelfth"],
	"crabapple_onward_ash_thirteenth": ["ring-crabapple", "ring-ash", "crabapple_onward_juniper_twelfth"],
	"lark_onward_bobbin_thirteenth": ["ring-lark", "ring-bobbin", "lark_onward_fable_twelfth"],
	"pearl_onward_pollen_thirteenth": ["ring-pearl", "ring-pollen", "pearl_onward_ash_twelfth"],
	"honey_onward_lark_thirteenth": ["ring-honey", "ring-lark", "honey_onward_spindle_twelfth"],
	"mica_onward_pearl_thirteenth": ["ring-mica", "ring-pearl", "mica_onward_crabapple_twelfth"],
	"sorrel_onward_honey_thirteenth": ["ring-sorrel", "ring-honey", "sorrel_onward_orrin_twelfth"],
	"juniper_onward_mica_thirteenth": ["ring-juniper", "ring-mica", "juniper_onward_rill_twelfth"],
	"inkwell_onward_sorrel_thirteenth": ["ring-inkwell", "ring-sorrel", "inkwell_onward_barley_twelfth"],
	"tansy_onward_juniper_thirteenth": ["ring-tansy", "ring-juniper", "tansy_onward_slate_twelfth"],
	"bobbin_onward_inkwell_thirteenth": ["ring-bobbin", "ring-inkwell", "bobbin_onward_clover_twelfth"],
	"pollen_onward_tansy_thirteenth": ["ring-pollen", "ring-tansy", "pollen_onward_copper_twelfth"],
}
# New ask -> [chain prerequisite (giver's sixth), giver].
const CORE_SEVENTH := {
	"tansy_brazier_stools": ["tansy_bench_brazier", "tansy"],
	"puddle_cauldron_rinse_basin": ["puddle_cauldron_edge", "puddle"],
	"barley_gate_lantern_step": ["barley_gate_lantern_kindling", "barley"],
	"bramble_glove_wash_basin": ["bramble_glove_lining", "bramble"],
	"morel_hearth_shelf_padding": ["morel_hearth_shelf_rail", "morel"],
	"wick_fog_bell_cloth_box": ["wick_fog_bell_glass", "wick"],
	"frost_kettle_wood_box": ["frost_kettle_lamp", "frost"],
	"cog_lantern_stand_second_lamp": ["cog_lantern_stand_warmth", "cog"],
}

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("WAVE33_FAIL " + label)
		print("FAIL ", label)

func ring_source_of(voice_id: String) -> String:
	for source in Ring.VOICE_BY_SOURCE:
		if Ring.VOICE_BY_SOURCE[source] == voice_id:
			return source
	return ""

func dialogue_checks(quest: Dictionary, label: String, at: String) -> void:
	for field in ["ask", "remind", "target_line", "done"]:
		var line := str(quest[field])
		check(line.length() >= 60,
			"%s dialogue substantive (%s): %s" % [label, field, at])
		for word in ["Listener", "XII", "Bell maker", "crack",
				"wall builder", "energy source", "Chorling origin",
				"caged", "owned", "captured"]:
			check(not line.contains(word),
				"%s guardrail (%s/%s): %s" % [label, word, field, at])
	var tail := str(quest.done).to_lower()
	check(tail.contains("light") or tail.contains("lantern")
		or tail.contains("lamp") or tail.contains("warm"),
		label + " ends on a light: " + at)

func _init() -> void:
	# --- Ring thirteenth structural ---
	check(Ring.THIRTEENTH_QUESTS.size() == 20, "20 thirteenth errands")
	var rounds := [Ring.QUESTS, Ring.SECOND_QUESTS, Ring.THIRD_QUESTS,
		Ring.FOURTH_QUESTS, Ring.FIFTH_QUESTS, Ring.SIXTH_QUESTS,
		Ring.SEVENTH_QUESTS, Ring.EIGHTH_QUESTS, Ring.NINTH_QUESTS,
		Ring.TENTH_QUESTS, Ring.ELEVENTH_QUESTS, Ring.TWELFTH_QUESTS,
		Ring.THIRTEENTH_QUESTS, Ring.FOURTEENTH_QUESTS,
		Ring.FIFTEENTH_QUESTS,
		Ring.SIXTEENTH_QUESTS,
		Ring.SEVENTEENTH_QUESTS,
		Ring.EIGHTEENTH_QUESTS,
		Ring.NINETEENTH_QUESTS]
	var total := 0
	var pairings := {}
	for round_quests in rounds:
		total += round_quests.size()
		for quest_id in round_quests:
			var q: Dictionary = round_quests[quest_id]
			var pairing := str(q.giver) + "->" + str(q.target)
			pairings[pairing] = int(pairings.get(pairing, 0)) + 1
	check(total == 380, "380 ring errands (360 -> 380 with nineteenth), got %d" % total)
	check(pairings.size() == 380, "380 unique ring pairings")
	var givers := {}
	var targets := {}
	for quest_id in RING_THIRTEENTH:
		var expect: Array = RING_THIRTEENTH[quest_id]
		check(Ring.THIRTEENTH_QUESTS.has(quest_id), "thirteenth exists: " + quest_id)
		if not Ring.THIRTEENTH_QUESTS.has(quest_id):
			continue
		var q: Dictionary = Ring.THIRTEENTH_QUESTS[quest_id]
		check(q.giver == expect[0] and q.target == expect[1],
			"thirteenth giver/target: " + quest_id)
		check(str(q.get("after", "")) == expect[2],
			"thirteenth prerequisite is giver's twelfth: " + quest_id)
		check(not givers.has(q.giver), "one thirteenth per giver: " + str(q.giver))
		givers[q.giver] = quest_id
		check(not targets.has(q.target), "thirteenth target once: " + str(q.target))
		targets[q.target] = quest_id
		check(pairings[str(q.giver) + "->" + str(q.target)] == 1,
			"thirteenth pairing new for giver: " + quest_id)
		check(q.giver != q.target, "thirteenth giver != target: " + quest_id)
		check(Items.ITEMS.has(q.material) and int(q.count) > 0
			and int(q.coins) > 0, "thirteenth reward valid: " + quest_id)
		dialogue_checks(q, "ring thirteenth", quest_id)
	check(givers.size() == 20 and targets.size() == 20,
		"thirteenth: every resident gives and receives once")
	for quest_id in RING_THIRTEENTH:
		var q: Dictionary = Ring.THIRTEENTH_QUESTS[quest_id]
		var reverse_id: String = givers.get(str(q.target), "")
		check(reverse_id == ""
			or str(Ring.THIRTEENTH_QUESTS[reverse_id].target) != str(q.giver),
			"thirteenth no 2-cycle: " + quest_id)
	# Eight-pocket same-circuit shift: four loops of five.
	var visited := {}
	var loops := 0
	for start in givers:
		if visited.has(start):
			continue
		loops += 1
		var node: String = start
		var steps := 0
		while not visited.has(node) and steps <= 20:
			visited[node] = true
			node = str(Ring.THIRTEENTH_QUESTS[givers[node]].target)
			steps += 1
		check(node == start and steps == 5,
			"thirteenth loop of 5 closes at %s (steps %d)" % [start, steps])
	check(visited.size() == 20 and loops == 4,
		"thirteenth four loops cover all 20 residents")

	# --- Ring thirteenth playthrough (pre-thirteenth save shape) ---
	var flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var flag_keys: Array = flags.keys()
	for source in Ring.VOICE_BY_SOURCE:
		flags.testimonies.append(Ring.voice_for(source))
	for quest_id in RING_THIRTEENTH:
		check(Ring.thirteenth_state(flags, quest_id) == "locked",
			"thirteenth chain-locked before twelfth done: " + quest_id)
		var giver: String = RING_THIRTEENTH[quest_id][0]
		flags.chests.append(Ring.done_key(Ring.quest_of_giver(flags, giver)))
		flags.chests.append(Ring.second_done_key(Ring.second_quest_of_giver(giver)))
		flags.chests.append(Ring.third_done_key(Ring.third_quest_of_giver(giver)))
		flags.chests.append(Ring.fourth_done_key(Ring.fourth_quest_of_giver(giver)))
		flags.chests.append(Ring.fifth_done_key(Ring.fifth_quest_of_giver(giver)))
		flags.chests.append(Ring.sixth_done_key(Ring.sixth_quest_of_giver(giver)))
		flags.chests.append(Ring.seventh_done_key(Ring.seventh_quest_of_giver(giver)))
		flags.chests.append(Ring.eighth_done_key(Ring.eighth_quest_of_giver(giver)))
		flags.chests.append(Ring.ninth_done_key(Ring.ninth_quest_of_giver(giver)))
		flags.chests.append(Ring.tenth_done_key(Ring.tenth_quest_of_giver(giver)))
		flags.chests.append(Ring.eleventh_done_key(Ring.eleventh_quest_of_giver(giver)))
		flags.chests.append(Ring.twelfth_done_key(Ring.twelfth_quest_of_giver(giver)))
	for quest_id in RING_THIRTEENTH:
		var quest: Dictionary = Ring.THIRTEENTH_QUESTS[quest_id]
		var giver_source := ring_source_of(str(quest.giver))
		var target_source := ring_source_of(str(quest.target))
		check(Ring.thirteenth_state(flags, quest_id) == "offer",
			"thirteenth offer once twelfth complete: " + quest_id)
		var accept: Dictionary = Ring.converse(flags, giver_source)
		check(accept.changed and str(accept.line).contains(str(quest.name)),
			"thirteenth accept names errand: " + quest_id)
		check(Ring.thirteenth_state(flags, quest_id) == "seeking",
			"thirteenth seeking: " + quest_id)
		var remind: Dictionary = Ring.converse(flags, giver_source)
		check(not remind.changed
			and str(remind.line).contains(str(quest.remind)),
			"thirteenth remind without state change: " + quest_id)
		var met: Dictionary = Ring.converse(flags, target_source)
		check(met.changed and str(met.line).contains(str(quest.target_line)),
			"thirteenth target reply: " + quest_id)
		check(Ring.thirteenth_state(flags, quest_id) == "ready",
			"thirteenth ready: " + quest_id)
		var snapshot: Dictionary = flags.duplicate(true)
		var coins_before: int = flags.coins
		var done: Dictionary = Ring.converse(flags, giver_source)
		check(done.changed
			and Ring.thirteenth_state(flags, quest_id) == "complete",
			"thirteenth complete on return: " + quest_id)
		check(flags.coins == coins_before + int(quest.coins),
			"thirteenth coins once: " + quest_id)
		check(Ring.thirteenth_state(snapshot, quest_id) == "ready"
			and int(snapshot.coins) == coins_before,
			"thirteenth rollback snapshot unrewarded: " + quest_id)
		Ring.converse(snapshot, giver_source)
		check(int(snapshot.coins) == coins_before + int(quest.coins),
			"thirteenth rollback replay grants once: " + quest_id)
	check(flags.keys() == flag_keys, "ring thirteenth: no new save fields")
	for key in flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ring_"),
			"ring thirteenth chests-only state: " + str(key))

	# --- Core/keepers seventh structural (Items.QUESTS) ---
	check(Items.QUESTS.size() == 294,
		"Items quests 286 (270 -> 278), got %d" % Items.QUESTS.size())
	for quest_id in CORE_SEVENTH:
		check(Items.QUESTS.has(quest_id), quest_id + " exists")
		if not Items.QUESTS.has(quest_id):
			continue
		var quest: Dictionary = Items.QUESTS[quest_id]
		var pred: String = CORE_SEVENTH[quest_id][0]
		check(str(quest.giver) == CORE_SEVENTH[quest_id][1],
			quest_id + " giver")
		check(pred in quest.get("after", []),
			quest_id + " after own sixth")
		check(Items.QUESTS.has(pred)
			and str(Items.QUESTS[pred].giver) == str(quest.giver),
			quest_id + " prerequisite is giver's own")
		check(str(quest.kind) == "bring"
			and str(quest.target) in ["bark", "mist", "pith", "feather", "spark"]
			and int(quest.count) == 5 and int(quest.coins) > 0
			and int(quest.xp) > 0,
			quest_id + " bring shape")
		check(int(quest.coins) > int(Items.QUESTS[pred].coins)
			and int(quest.xp) > int(Items.QUESTS[pred].xp),
			quest_id + " reward steps up from sixth")
		for reward_id in quest.get("reward", {}):
			check(Items.ITEMS.has(reward_id),
				quest_id + " reward exists: " + str(reward_id))
		var ask := str(quest.ask).to_lower()
		check(ask.length() >= 120, quest_id + " ask substantive")
		check(ask.contains("light") or ask.contains("warm")
			or ask.contains("lamp") or ask.contains("home"),
			quest_id + " ends on light/home/warm")
		for word in ["listener", "xii", "caged", "crack", "wall builder"]:
			check(not ask.contains(word),
				quest_id + " answers no mystery: " + word)
	for giver in ["tansy", "puddle", "barley", "bramble",
			"morel", "wick", "frost", "cog"]:
		var count := 0
		for quest_id in Items.QUESTS:
			if str(Items.QUESTS[quest_id].giver) == giver:
				count += 1
		check(count == 23, giver + " gives twenty-three asks, got %d" % count)

	# --- Journal registration ---
	var totals: Dictionary = Waymarks.summary({})
	check(totals.total == 1417,
		"journal total 1417 (1408 -> 1417), got %d" % totals.total)
	var ring_rows := 0
	for row in Waymarks.entries({}):
		if row.family == "ring":
			ring_rows += 1
	check(ring_rows == 380, "journal ring rows 380, got %d" % ring_rows)

	check(Ring.thirteenth_state({}, "no_such_quest") == "",
		"ring thirteenth unknown quest empty")
	check(not Ring.converse({}, "crown_north:0").changed,
		"ring thirteenth malformed no-op")
	print("wave33_ring13_core7_asks_smoke: %d checks, %d failures"
		% [checks, failures])
	quit(1 if failures > 0 else 0)
