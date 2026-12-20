extends SceneTree
## Ring tenth asks: Crownland ring residents, one more
## chain-gated errand each (20), pairings seven pockets
## onward around the ring and crossed between the two
## circuits -- the crossed mate of the tenth round's shift.
## Audited against rounds one to nine: no giver->target
## pairing repeats across all ten rounds, no 2-cycles
## within this round, targets visited once, nobody sent to
## themselves; crossing each step weaves the two circuits
## into two mixed loops of ten. Ring errands 180 -> 200.
## State lives only in flags.chests string keys
## (ring_ask10_/ring_met10_/ring_done10_): no save-format
## change, no mystery answered, Chorlings never caged or
## owned, every errand ends on light/home/warm.
## Journal/chain registration follows in the coordinator PR.
## Run: godot --headless --path . --script res://tools/ring_tenth_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const Ring = preload("res://scripts/ring_resident_depth.gd")
var checks := 0
var failures := 0

# New ask -> [giver, target, chain prerequisite (giver's ninth)].
const RING_TENTH := {
	"orrin_onward_tansy_tenth": ["ring-orrin", "ring-tansy", "orrin_onward_ash_ninth"],
	"rill_onward_bobbin_tenth": ["ring-rill", "ring-bobbin", "rill_onward_spindle_ninth"],
	"barley_onward_pollen_tenth": ["ring-barley", "ring-pollen", "barley_onward_crabapple_ninth"],
	"slate_onward_lark_tenth": ["ring-slate", "ring-lark", "slate_onward_orrin_ninth"],
	"clover_onward_pearl_tenth": ["ring-clover", "ring-pearl", "clover_onward_rill_ninth"],
	"copper_onward_honey_tenth": ["ring-copper", "ring-honey", "copper_onward_barley_ninth"],
	"fable_onward_mica_tenth": ["ring-fable", "ring-mica", "fable_onward_slate_ninth"],
	"ash_onward_sorrel_tenth": ["ring-ash", "ring-sorrel", "ash_onward_clover_ninth"],
	"spindle_onward_juniper_tenth": ["ring-spindle", "ring-juniper", "spindle_onward_copper_ninth"],
	"crabapple_onward_inkwell_tenth": ["ring-crabapple", "ring-inkwell", "crabapple_onward_fable_ninth"],
	"lark_onward_ash_tenth": ["ring-lark", "ring-ash", "lark_onward_tansy_ninth"],
	"pearl_onward_spindle_tenth": ["ring-pearl", "ring-spindle", "pearl_onward_bobbin_ninth"],
	"honey_onward_crabapple_tenth": ["ring-honey", "ring-crabapple", "honey_onward_pollen_ninth"],
	"mica_onward_orrin_tenth": ["ring-mica", "ring-orrin", "mica_onward_lark_ninth"],
	"sorrel_onward_rill_tenth": ["ring-sorrel", "ring-rill", "sorrel_onward_pearl_ninth"],
	"juniper_onward_barley_tenth": ["ring-juniper", "ring-barley", "juniper_onward_honey_ninth"],
	"inkwell_onward_slate_tenth": ["ring-inkwell", "ring-slate", "inkwell_onward_mica_ninth"],
	"tansy_onward_clover_tenth": ["ring-tansy", "ring-clover", "tansy_onward_sorrel_ninth"],
	"bobbin_onward_copper_tenth": ["ring-bobbin", "ring-copper", "bobbin_onward_juniper_ninth"],
	"pollen_onward_fable_tenth": ["ring-pollen", "ring-fable", "pollen_onward_inkwell_ninth"],
}

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("RING_TENTH_FAIL " + label)
		print("FAIL ", label)

func source_of(voice_id: String) -> String:
	for source in Ring.VOICE_BY_SOURCE:
		if Ring.VOICE_BY_SOURCE[source] == voice_id:
			return source
	return ""

func _init() -> void:
	check(Ring.TENTH_QUESTS.size() == 20,
		"20 tenth errands, got %d" % Ring.TENTH_QUESTS.size())
	check(Ring.QUESTS.size() + Ring.SECOND_QUESTS.size()
		+ Ring.THIRD_QUESTS.size() + Ring.FOURTH_QUESTS.size()
		+ Ring.FIFTH_QUESTS.size() + Ring.SIXTH_QUESTS.size()
		+ Ring.SEVENTH_QUESTS.size() + Ring.EIGHTH_QUESTS.size()
		+ Ring.NINTH_QUESTS.size() + Ring.TENTH_QUESTS.size()
		+ Ring.ELEVENTH_QUESTS.size() + Ring.TWELFTH_QUESTS.size()
		+ Ring.THIRTEENTH_QUESTS.size() + Ring.FOURTEENTH_QUESTS.size()
		+ Ring.FIFTEENTH_QUESTS.size() + Ring.SIXTEENTH_QUESTS.size()
		+ Ring.SEVENTEENTH_QUESTS.size()
		+ Ring.EIGHTEENTH_QUESTS.size()
		+ Ring.NINETEENTH_QUESTS.size() == 380,
		"380 ring errands (360 -> 380 with nineteenth)")
	# Pairing uniqueness across all ten rounds.
	var pairings := {}
	for round_quests in [Ring.QUESTS, Ring.SECOND_QUESTS, Ring.THIRD_QUESTS,
			Ring.FOURTH_QUESTS, Ring.FIFTH_QUESTS, Ring.SIXTH_QUESTS,
			Ring.SEVENTH_QUESTS, Ring.EIGHTH_QUESTS,
			Ring.NINTH_QUESTS, Ring.TENTH_QUESTS, Ring.ELEVENTH_QUESTS,
			Ring.TWELFTH_QUESTS, Ring.THIRTEENTH_QUESTS, Ring.FOURTEENTH_QUESTS,
		Ring.FIFTEENTH_QUESTS, Ring.SIXTEENTH_QUESTS,
		Ring.SEVENTEENTH_QUESTS,
		Ring.EIGHTEENTH_QUESTS,
		Ring.NINETEENTH_QUESTS]:
		for quest_id in round_quests:
			var q: Dictionary = round_quests[quest_id]
			var pairing := str(q.giver) + "->" + str(q.target)
			pairings[pairing] = int(pairings.get(pairing, 0)) + 1
	var givers := {}
	var targets := {}
	for quest_id in RING_TENTH:
		var expect: Array = RING_TENTH[quest_id]
		check(Ring.TENTH_QUESTS.has(quest_id), "tenth ask exists: " + quest_id)
		if not Ring.TENTH_QUESTS.has(quest_id):
			continue
		var q: Dictionary = Ring.TENTH_QUESTS[quest_id]
		check(q.giver == expect[0] and q.target == expect[1],
			"tenth giver/target: " + quest_id)
		check(str(q.get("after", "")) == expect[2],
			"tenth chain prerequisite is giver's ninth: " + quest_id)
		check(not givers.has(q.giver), "one tenth per giver: " + str(q.giver))
		givers[q.giver] = quest_id
		check(not targets.has(q.target),
			"tenth target once per round: " + str(q.target))
		targets[q.target] = quest_id
		check(pairings[str(q.giver) + "->" + str(q.target)] == 1,
			"tenth pairing new for giver: " + quest_id)
		check(q.giver != q.target, "tenth giver != target: " + quest_id)
		check(source_of(str(q.giver)) != "" and source_of(str(q.target)) != "",
			"tenth giver/target are residents: " + quest_id)
		check(Items.ITEMS.has(q.material) and int(q.count) > 0
			and int(q.coins) > 0, "tenth reward valid: " + quest_id)
		for field in ["ask", "remind", "target_line", "done"]:
			var line := str(q[field])
			check(line.length() >= 60,
				"tenth dialogue substantive (%s): %s" % [field, quest_id])
			for word in ["Listener", "XII", "Bell maker", "crack",
					"wall builder", "energy source", "Chorling origin",
					"caged", "owned", "captured"]:
				check(not line.contains(word),
					"tenth guardrail (%s/%s): %s" % [word, field, quest_id])
		var tail := str(q.done).to_lower()
		check(tail.contains("light") or tail.contains("lantern")
			or tail.contains("lamp") or tail.contains("warm"),
			"tenth ends on a light: " + quest_id)
	check(givers.size() == 20 and targets.size() == 20,
		"tenth: every resident gives and receives once")
	# No 2-cycles within the tenth round.
	for quest_id in RING_TENTH:
		var q: Dictionary = Ring.TENTH_QUESTS[quest_id]
		var reverse_id: String = givers.get(str(q.target), "")
		check(reverse_id == ""
			or str(Ring.TENTH_QUESTS[reverse_id].target) != str(q.giver),
			"tenth no 2-cycle: " + quest_id)
	# Crossing circuits each step: two mixed loops of ten.
	var visited := {}
	for start in givers:
		if visited.has(start):
			continue
		var node: String = start
		var steps := 0
		while not visited.has(node) and steps <= 20:
			visited[node] = true
			node = str(Ring.TENTH_QUESTS[givers[node]].target)
			steps += 1
		check(node == start and steps == 10,
			"tenth mixed circuit of 10 closes at %s (steps %d)" % [start, steps])
	check(visited.size() == 20, "tenth circuits cover all 20 residents")

	# Playthrough from the pre-tenth old-save shape: testimonies
	# heard, rounds one to nine done, no ring_*10_ keys yet.
	var flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var flag_keys: Array = flags.keys()
	for source in Ring.VOICE_BY_SOURCE:
		flags.testimonies.append(Ring.voice_for(source))
	for quest_id in RING_TENTH:
		check(Ring.tenth_state(flags, quest_id) == "locked",
			"tenth chain-locked before ninth done: " + quest_id)
		var giver: String = RING_TENTH[quest_id][0]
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
		flags.chests.append(Ring.ninth_done_key(
			Ring.ninth_quest_of_giver(giver)))
	for quest_id in RING_TENTH:
		var quest: Dictionary = Ring.TENTH_QUESTS[quest_id]
		var giver_source := source_of(str(quest.giver))
		var target_source := source_of(str(quest.target))
		check(Ring.tenth_state(flags, quest_id) == "offer",
			"tenth offer once ninth complete: " + quest_id)
		var accept: Dictionary = Ring.converse(flags, giver_source)
		check(accept.changed and str(accept.line).contains(str(quest.name)),
			"tenth accept names errand: " + quest_id)
		check(Ring.tenth_state(flags, quest_id) == "seeking",
			"tenth seeking: " + quest_id)
		var remind: Dictionary = Ring.converse(flags, giver_source)
		check(not remind.changed
			and str(remind.line).contains(str(quest.remind)),
			"tenth remind without state change: " + quest_id)
		var met: Dictionary = Ring.converse(flags, target_source)
		check(met.changed and str(met.line).contains(str(quest.target_line)),
			"tenth target reply: " + quest_id)
		check(Ring.tenth_state(flags, quest_id) == "ready",
			"tenth ready: " + quest_id)
		# Save-rollback: snapshot before completion; restoring it
		# (save failure) leaves the errand ready, reward ungranted,
		# and completing from the snapshot grants exactly once.
		var snapshot: Dictionary = flags.duplicate(true)
		var coins_before: int = flags.coins
		var done: Dictionary = Ring.converse(flags, giver_source)
		check(done.changed
			and Ring.tenth_state(flags, quest_id) == "complete",
			"tenth complete on return: " + quest_id)
		check(flags.coins == coins_before + int(quest.coins),
			"tenth coins once: " + quest_id)
		check(Ring.tenth_state(snapshot, quest_id) == "ready"
			and int(snapshot.coins) == coins_before,
			"tenth rollback snapshot unrewarded: " + quest_id)
		Ring.converse(snapshot, giver_source)
		check(int(snapshot.coins) == coins_before + int(quest.coins),
			"tenth rollback replay grants once: " + quest_id)
		# No repeat reward; the eleventh ask now offers (wave 31)
		# but is not pressed by this check.
		check(flags.coins == coins_before + int(quest.coins)
			and Ring.eleventh_state(flags,
				Ring.eleventh_quest_of_giver(str(quest.giver))) == "offer",
			"tenth exactly-once, eleventh offers next: " + quest_id)
	check(flags.keys() == flag_keys, "ring tenth: no new save fields")
	for key in flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ring_"),
			"ring tenth chests-only state: " + str(key))
	check(Ring.tenth_state({}, "no_such_quest") == "",
		"ring tenth unknown quest empty")
	check(not Ring.converse({}, "crown_north:0").changed,
		"ring tenth malformed no-op")
	print("ring_tenth_asks_smoke: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
