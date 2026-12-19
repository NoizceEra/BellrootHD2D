extends SceneTree
## Ring ninth asks: Crownland ring residents, one more
## chain-gated errand each (20), pairings seven pockets
## onward around the ring in the same circuit -- a shift no
## earlier round used (three-pocket shifts were partly spent
## by rounds five and six), seven coprime with ten pockets
## so the ring still closes in two circuits of ten, every
## pairing new for its giver, targets visited once, nobody
## sent to themselves. Ring errands 160 -> 180. State lives
## only in flags.chests string keys
## (ring_ask9_/ring_met9_/ring_done9_): no save-format
## change, no mystery answered, Chorlings never caged or
## owned, every errand ends on light/home/warm.
## Journal/chain registration follows in the coordinator PR.
## Run: godot --headless --path . --script res://tools/ring_ninth_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const Ring = preload("res://scripts/ring_resident_depth.gd")
var checks := 0
var failures := 0

# New ask -> [giver, target, chain prerequisite (giver's eighth)].
const RING_NINTH := {
	"orrin_onward_ash_ninth": ["ring-orrin", "ring-ash", "orrin_onward_sorrel_eighth"],
	"rill_onward_spindle_ninth": ["ring-rill", "ring-spindle", "rill_onward_juniper_eighth"],
	"barley_onward_crabapple_ninth": ["ring-barley", "ring-crabapple", "barley_onward_inkwell_eighth"],
	"slate_onward_orrin_ninth": ["ring-slate", "ring-orrin", "slate_onward_tansy_eighth"],
	"clover_onward_rill_ninth": ["ring-clover", "ring-rill", "clover_onward_bobbin_eighth"],
	"copper_onward_barley_ninth": ["ring-copper", "ring-barley", "copper_onward_pollen_eighth"],
	"fable_onward_slate_ninth": ["ring-fable", "ring-slate", "fable_onward_lark_eighth"],
	"ash_onward_clover_ninth": ["ring-ash", "ring-clover", "ash_onward_pearl_eighth"],
	"spindle_onward_copper_ninth": ["ring-spindle", "ring-copper", "spindle_onward_honey_eighth"],
	"crabapple_onward_fable_ninth": ["ring-crabapple", "ring-fable", "crabapple_onward_mica_eighth"],
	"lark_onward_tansy_ninth": ["ring-lark", "ring-tansy", "lark_onward_clover_eighth"],
	"pearl_onward_bobbin_ninth": ["ring-pearl", "ring-bobbin", "pearl_onward_copper_eighth"],
	"honey_onward_pollen_ninth": ["ring-honey", "ring-pollen", "honey_onward_fable_eighth"],
	"mica_onward_lark_ninth": ["ring-mica", "ring-lark", "mica_onward_ash_eighth"],
	"sorrel_onward_pearl_ninth": ["ring-sorrel", "ring-pearl", "sorrel_onward_spindle_eighth"],
	"juniper_onward_honey_ninth": ["ring-juniper", "ring-honey", "juniper_onward_crabapple_eighth"],
	"inkwell_onward_mica_ninth": ["ring-inkwell", "ring-mica", "inkwell_onward_orrin_eighth"],
	"tansy_onward_sorrel_ninth": ["ring-tansy", "ring-sorrel", "tansy_onward_rill_eighth"],
	"bobbin_onward_juniper_ninth": ["ring-bobbin", "ring-juniper", "bobbin_onward_barley_eighth"],
	"pollen_onward_inkwell_ninth": ["ring-pollen", "ring-inkwell", "pollen_onward_slate_eighth"],
}

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("RING_NINTH_FAIL " + label)
		print("FAIL ", label)

func source_of(voice_id: String) -> String:
	for source in Ring.VOICE_BY_SOURCE:
		if Ring.VOICE_BY_SOURCE[source] == voice_id:
			return source
	return ""

func _init() -> void:
	check(Ring.NINTH_QUESTS.size() == 20,
		"20 ninth errands, got %d" % Ring.NINTH_QUESTS.size())
	check(Ring.QUESTS.size() + Ring.SECOND_QUESTS.size()
		+ Ring.THIRD_QUESTS.size() + Ring.FOURTH_QUESTS.size()
		+ Ring.FIFTH_QUESTS.size() + Ring.SIXTH_QUESTS.size()
		+ Ring.SEVENTH_QUESTS.size() + Ring.EIGHTH_QUESTS.size()
		+ Ring.NINTH_QUESTS.size() == 180,
		"180 ring errands (160 -> 180)")
	# Pairing uniqueness across all nine rounds.
	var pairings := {}
	for round_quests in [Ring.QUESTS, Ring.SECOND_QUESTS, Ring.THIRD_QUESTS,
			Ring.FOURTH_QUESTS, Ring.FIFTH_QUESTS, Ring.SIXTH_QUESTS,
			Ring.SEVENTH_QUESTS, Ring.EIGHTH_QUESTS,
			Ring.NINTH_QUESTS]:
		for quest_id in round_quests:
			var q: Dictionary = round_quests[quest_id]
			var pairing := str(q.giver) + "->" + str(q.target)
			pairings[pairing] = int(pairings.get(pairing, 0)) + 1
	var givers := {}
	var targets := {}
	for quest_id in RING_NINTH:
		var expect: Array = RING_NINTH[quest_id]
		check(Ring.NINTH_QUESTS.has(quest_id), "ninth ask exists: " + quest_id)
		if not Ring.NINTH_QUESTS.has(quest_id):
			continue
		var q: Dictionary = Ring.NINTH_QUESTS[quest_id]
		check(q.giver == expect[0] and q.target == expect[1],
			"ninth giver/target: " + quest_id)
		check(str(q.get("after", "")) == expect[2],
			"ninth chain prerequisite is giver's eighth: " + quest_id)
		check(not givers.has(q.giver), "one ninth per giver: " + str(q.giver))
		givers[q.giver] = quest_id
		check(not targets.has(q.target),
			"ninth target once per round: " + str(q.target))
		targets[q.target] = quest_id
		check(pairings[str(q.giver) + "->" + str(q.target)] == 1,
			"ninth pairing new for giver: " + quest_id)
		check(q.giver != q.target, "ninth giver != target: " + quest_id)
		check(source_of(str(q.giver)) != "" and source_of(str(q.target)) != "",
			"ninth giver/target are residents: " + quest_id)
		check(Items.ITEMS.has(q.material) and int(q.count) > 0
			and int(q.coins) > 0, "ninth reward valid: " + quest_id)
		for field in ["ask", "remind", "target_line", "done"]:
			var line := str(q[field])
			check(line.length() >= 60,
				"ninth dialogue substantive (%s): %s" % [field, quest_id])
			for word in ["Listener", "XII", "Bell maker", "crack",
					"wall builder", "energy source", "Chorling origin",
					"caged", "owned", "captured"]:
				check(not line.contains(word),
					"ninth guardrail (%s/%s): %s" % [word, field, quest_id])
		var tail := str(q.done).to_lower()
		check(tail.contains("light") or tail.contains("lantern")
			or tail.contains("lamp") or tail.contains("warm"),
			"ninth ends on a light: " + quest_id)
	check(givers.size() == 20 and targets.size() == 20,
		"ninth: every resident gives and receives once")
	# Circuits close in two loops of ten.
	var visited := {}
	for start in givers:
		if visited.has(start):
			continue
		var node: String = start
		var steps := 0
		while not visited.has(node) and steps <= 20:
			visited[node] = true
			node = str(Ring.NINTH_QUESTS[givers[node]].target)
			steps += 1
		check(node == start and steps == 10,
			"ninth circuit of 10 closes at %s (steps %d)" % [start, steps])
	check(visited.size() == 20, "ninth circuits cover all 20 residents")

	# Playthrough from the pre-ninth old-save shape: testimonies
	# heard, rounds one to eight done, no ring_*9_ keys yet.
	var flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var flag_keys: Array = flags.keys()
	for source in Ring.VOICE_BY_SOURCE:
		flags.testimonies.append(Ring.voice_for(source))
	for quest_id in RING_NINTH:
		check(Ring.ninth_state(flags, quest_id) == "locked",
			"ninth chain-locked before eighth done: " + quest_id)
		var giver: String = RING_NINTH[quest_id][0]
		flags.chests.append(Ring.done_key(Ring.quest_of_giver(flags, giver)))
		flags.chests.append(Ring.second_done_key(
			Ring.second_quest_of_giver(giver)))
		flags.chests.append(Ring.third_done_key(
			Ring.third_quest_of_giver(giver)))
		flags.chests.append(Ring.fourth_done_key(
			Ring.fourth_quest_of_giver(giver)))
		flags.chests.append(Ring.fifth_done_key(
			Ring.fifth_quest_of_giver(giver)))
		flags.chests.append(Ring.sixth_done_key(
			Ring.sixth_quest_of_giver(giver)))
		flags.chests.append(Ring.seventh_done_key(
			Ring.seventh_quest_of_giver(giver)))
		flags.chests.append(Ring.eighth_done_key(
			Ring.eighth_quest_of_giver(giver)))
	for quest_id in RING_NINTH:
		var quest: Dictionary = Ring.NINTH_QUESTS[quest_id]
		var giver_source := source_of(str(quest.giver))
		var target_source := source_of(str(quest.target))
		check(Ring.ninth_state(flags, quest_id) == "offer",
			"ninth offer once eighth complete: " + quest_id)
		var accept: Dictionary = Ring.converse(flags, giver_source)
		check(accept.changed and str(accept.line).contains(str(quest.name)),
			"ninth accept names errand: " + quest_id)
		check(Ring.ninth_state(flags, quest_id) == "seeking",
			"ninth seeking: " + quest_id)
		var remind: Dictionary = Ring.converse(flags, giver_source)
		check(not remind.changed
			and str(remind.line).contains(str(quest.remind)),
			"ninth remind without state change: " + quest_id)
		var met: Dictionary = Ring.converse(flags, target_source)
		check(met.changed and str(met.line).contains(str(quest.target_line)),
			"ninth target reply: " + quest_id)
		check(Ring.ninth_state(flags, quest_id) == "ready",
			"ninth ready: " + quest_id)
		# Save-rollback: snapshot before completion; restoring it
		# (save failure) leaves the errand ready, reward ungranted,
		# and completing from the snapshot grants exactly once.
		var snapshot: Dictionary = flags.duplicate(true)
		var coins_before: int = flags.coins
		var done: Dictionary = Ring.converse(flags, giver_source)
		check(done.changed
			and Ring.ninth_state(flags, quest_id) == "complete",
			"ninth complete on return: " + quest_id)
		check(flags.coins == coins_before + int(quest.coins),
			"ninth coins once: " + quest_id)
		check(Ring.ninth_state(snapshot, quest_id) == "ready"
			and int(snapshot.coins) == coins_before,
			"ninth rollback snapshot unrewarded: " + quest_id)
		Ring.converse(snapshot, giver_source)
		check(int(snapshot.coins) == coins_before + int(quest.coins),
			"ninth rollback replay grants once: " + quest_id)
		# The next giver talk opens the tenth ask instead (changed,
		# but no coins); close it by key so later ninth iterations
		# stay isolated. Neither talk may re-grant the ninth reward.
		var tenth_id := Ring.tenth_quest_of_giver(str(quest.giver))
		var again: Dictionary = Ring.converse(flags, giver_source)
		check(again.changed
			and Ring.tenth_state(flags, tenth_id) == "seeking"
			and flags.coins == coins_before + int(quest.coins),
			"ninth exactly-once, tenth opens instead: " + quest_id)
		flags.chests.append(Ring.tenth_met_key(tenth_id))
		flags.chests.append(Ring.tenth_done_key(tenth_id))
		var again2: Dictionary = Ring.converse(flags, giver_source)
		check(not again2.changed
			and flags.coins == coins_before + int(quest.coins),
			"ninth exactly-once, no repeat reward: " + quest_id)
	check(flags.keys() == flag_keys, "ring ninth: no new save fields")
	for key in flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ring_"),
			"ring ninth chests-only state: " + str(key))
	check(Ring.ninth_state({}, "no_such_quest") == "",
		"ring ninth unknown quest empty")
	check(not Ring.converse({}, "crown_north:0").changed,
		"ring ninth malformed no-op")
	print("ring_ninth_asks_smoke: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
