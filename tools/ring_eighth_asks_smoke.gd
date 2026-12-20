extends SceneTree
## Ring eighth asks: Crownland ring residents, one more
## chain-gated errand each (20), pairings four pockets onward
## around the ring and crossed between the two circuits --
## the crossed mate of the seventh round's shift, so every
## pairing is new for its giver, targets are visited once,
## and the ring still closes in two circuits of ten.
## Ring errands 140 -> 160. State lives only in flags.chests
## string keys (ring_ask8_/ring_met8_/ring_done8_): no
## save-format change, no mystery answered, Chorlings never
## caged or owned, every errand ends on light/home/warm.
## Journal/chain registration follows in the coordinator PR.
## Run: godot --headless --path . --script res://tools/ring_eighth_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const Ring = preload("res://scripts/ring_resident_depth.gd")
var checks := 0
var failures := 0

# New ask -> [giver, target, chain prerequisite (giver's seventh)].
const RING_EIGHTH := {
	"orrin_onward_sorrel_eighth": ["ring-orrin", "ring-sorrel", "orrin_onward_clover_seventh"],
	"rill_onward_juniper_eighth": ["ring-rill", "ring-juniper", "rill_onward_copper_seventh"],
	"barley_onward_inkwell_eighth": ["ring-barley", "ring-inkwell", "barley_onward_fable_seventh"],
	"slate_onward_tansy_eighth": ["ring-slate", "ring-tansy", "slate_onward_ash_seventh"],
	"clover_onward_bobbin_eighth": ["ring-clover", "ring-bobbin", "clover_onward_spindle_seventh"],
	"copper_onward_pollen_eighth": ["ring-copper", "ring-pollen", "copper_onward_crabapple_seventh"],
	"fable_onward_lark_eighth": ["ring-fable", "ring-lark", "fable_onward_orrin_seventh"],
	"ash_onward_pearl_eighth": ["ring-ash", "ring-pearl", "ash_onward_rill_seventh"],
	"spindle_onward_honey_eighth": ["ring-spindle", "ring-honey", "spindle_onward_barley_seventh"],
	"crabapple_onward_mica_eighth": ["ring-crabapple", "ring-mica", "crabapple_onward_slate_seventh"],
	"lark_onward_clover_eighth": ["ring-lark", "ring-clover", "lark_onward_sorrel_seventh"],
	"pearl_onward_copper_eighth": ["ring-pearl", "ring-copper", "pearl_onward_juniper_seventh"],
	"honey_onward_fable_eighth": ["ring-honey", "ring-fable", "honey_onward_inkwell_seventh"],
	"mica_onward_ash_eighth": ["ring-mica", "ring-ash", "mica_onward_tansy_seventh"],
	"sorrel_onward_spindle_eighth": ["ring-sorrel", "ring-spindle", "sorrel_onward_bobbin_seventh"],
	"juniper_onward_crabapple_eighth": ["ring-juniper", "ring-crabapple", "juniper_onward_pollen_seventh"],
	"inkwell_onward_orrin_eighth": ["ring-inkwell", "ring-orrin", "inkwell_onward_lark_seventh"],
	"tansy_onward_rill_eighth": ["ring-tansy", "ring-rill", "tansy_onward_pearl_seventh"],
	"bobbin_onward_barley_eighth": ["ring-bobbin", "ring-barley", "bobbin_onward_honey_seventh"],
	"pollen_onward_slate_eighth": ["ring-pollen", "ring-slate", "pollen_onward_mica_seventh"],
}

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("RING_EIGHTH_FAIL " + label)
		print("FAIL ", label)

func source_of(voice_id: String) -> String:
	for source in Ring.VOICE_BY_SOURCE:
		if Ring.VOICE_BY_SOURCE[source] == voice_id:
			return source
	return ""

func _init() -> void:
	check(Ring.EIGHTH_QUESTS.size() == 20,
		"20 eighth errands, got %d" % Ring.EIGHTH_QUESTS.size())
	check(Ring.QUESTS.size() + Ring.SECOND_QUESTS.size()
		+ Ring.THIRD_QUESTS.size() + Ring.FOURTH_QUESTS.size()
		+ Ring.FIFTH_QUESTS.size() + Ring.SIXTH_QUESTS.size()
		+ Ring.SEVENTH_QUESTS.size() + Ring.EIGHTH_QUESTS.size() == 160,
		"160 ring errands (140 -> 160)")
	# Pairing uniqueness across all eight rounds.
	var pairings := {}
	for round_quests in [Ring.QUESTS, Ring.SECOND_QUESTS, Ring.THIRD_QUESTS,
			Ring.FOURTH_QUESTS, Ring.FIFTH_QUESTS, Ring.SIXTH_QUESTS,
			Ring.SEVENTH_QUESTS, Ring.EIGHTH_QUESTS]:
		for quest_id in round_quests:
			var q: Dictionary = round_quests[quest_id]
			var pairing := str(q.giver) + "->" + str(q.target)
			pairings[pairing] = int(pairings.get(pairing, 0)) + 1
	var givers := {}
	var targets := {}
	for quest_id in RING_EIGHTH:
		var expect: Array = RING_EIGHTH[quest_id]
		check(Ring.EIGHTH_QUESTS.has(quest_id), "eighth ask exists: " + quest_id)
		if not Ring.EIGHTH_QUESTS.has(quest_id):
			continue
		var q: Dictionary = Ring.EIGHTH_QUESTS[quest_id]
		check(q.giver == expect[0] and q.target == expect[1],
			"eighth giver/target: " + quest_id)
		check(str(q.get("after", "")) == expect[2],
			"eighth chain prerequisite is giver's seventh: " + quest_id)
		check(not givers.has(q.giver), "one eighth per giver: " + str(q.giver))
		givers[q.giver] = quest_id
		check(not targets.has(q.target),
			"eighth target once per round: " + str(q.target))
		targets[q.target] = quest_id
		check(pairings[str(q.giver) + "->" + str(q.target)] == 1,
			"eighth pairing new for giver: " + quest_id)
		check(q.giver != q.target, "eighth giver != target: " + quest_id)
		check(source_of(str(q.giver)) != "" and source_of(str(q.target)) != "",
			"eighth giver/target are residents: " + quest_id)
		check(Items.ITEMS.has(q.material) and int(q.count) > 0
			and int(q.coins) > 0, "eighth reward valid: " + quest_id)
		for field in ["ask", "remind", "target_line", "done"]:
			var line := str(q[field])
			check(line.length() >= 60,
				"eighth dialogue substantive (%s): %s" % [field, quest_id])
			for word in ["Listener", "XII", "Bell maker", "crack",
					"wall builder", "energy source", "Chorling origin",
					"caged", "owned", "captured"]:
				check(not line.contains(word),
					"eighth guardrail (%s/%s): %s" % [word, field, quest_id])
		var tail := str(q.done).to_lower()
		check(tail.contains("light") or tail.contains("lantern")
			or tail.contains("lamp") or tail.contains("warm"),
			"eighth ends on a light: " + quest_id)
	check(givers.size() == 20 and targets.size() == 20,
		"eighth: every resident gives and receives once")
	# Circuits close in two loops of ten.
	var visited := {}
	for start in givers:
		if visited.has(start):
			continue
		var node: String = start
		var steps := 0
		while not visited.has(node) and steps <= 20:
			visited[node] = true
			node = str(Ring.EIGHTH_QUESTS[givers[node]].target)
			steps += 1
		check(node == start and steps == 10,
			"eighth circuit of 10 closes at %s (steps %d)" % [start, steps])
	check(visited.size() == 20, "eighth circuits cover all 20 residents")

	# Playthrough from the pre-eighth old-save shape: testimonies
	# heard, rounds one to seven done, no ring_*8_ keys yet.
	var flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var flag_keys: Array = flags.keys()
	for source in Ring.VOICE_BY_SOURCE:
		flags.testimonies.append(Ring.voice_for(source))
	for quest_id in RING_EIGHTH:
		check(Ring.eighth_state(flags, quest_id) == "locked",
			"eighth chain-locked before seventh done: " + quest_id)
		var giver: String = RING_EIGHTH[quest_id][0]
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
	for quest_id in RING_EIGHTH:
		var quest: Dictionary = Ring.EIGHTH_QUESTS[quest_id]
		var giver_source := source_of(str(quest.giver))
		var target_source := source_of(str(quest.target))
		check(Ring.eighth_state(flags, quest_id) == "offer",
			"eighth offer once seventh complete: " + quest_id)
		# Ninth asks now exist: a giver talk may first deliver a
		# carried ninth word addressed to this giver (one thing
		# per conversation). Such talks grant no coins; keep
		# talking until the eighth itself is accepted.
		var coins_at_offer: int = flags.coins
		var accept: Dictionary = Ring.converse(flags, giver_source)
		var accept_guard := 0
		while Ring.eighth_state(flags, quest_id) == "offer" and accept_guard < 8:
			check(accept.changed and int(flags.coins) == coins_at_offer,
				"ninth delivery before eighth accept grants nothing: " + quest_id)
			accept = Ring.converse(flags, giver_source)
			accept_guard += 1
		check(accept.changed and str(accept.line).contains(str(quest.name)),
			"eighth accept names errand: " + quest_id)
		check(Ring.eighth_state(flags, quest_id) == "seeking",
			"eighth seeking: " + quest_id)
		var remind: Dictionary = Ring.converse(flags, giver_source)
		var remind_guard := 0
		while not str(remind.line).contains(str(quest.remind)) and remind_guard < 8:
			check(remind.changed and int(flags.coins) == coins_at_offer,
				"ninth delivery before eighth remind grants nothing: " + quest_id)
			remind = Ring.converse(flags, giver_source)
			remind_guard += 1
		check(not remind.changed
			and str(remind.line).contains(str(quest.remind)),
			"eighth remind without state change: " + quest_id)
		var met: Dictionary = Ring.converse(flags, target_source)
		check(met.changed and str(met.line).contains(str(quest.target_line)),
			"eighth target reply: " + quest_id)
		check(Ring.eighth_state(flags, quest_id) == "ready",
			"eighth ready: " + quest_id)
		# Save-rollback: snapshot before completion; restoring it
		# (save failure) leaves the errand ready, reward ungranted,
		# and completing from the snapshot grants exactly once.
		var snapshot: Dictionary = flags.duplicate(true)
		var coins_before: int = flags.coins
		var done: Dictionary = Ring.converse(flags, giver_source)
		var done_guard := 0
		while Ring.eighth_state(flags, quest_id) != "complete" and done_guard < 8:
			check(done.changed and int(flags.coins) == coins_before,
				"ninth delivery before eighth return grants nothing: " + quest_id)
			done = Ring.converse(flags, giver_source)
			done_guard += 1
		check(done.changed
			and Ring.eighth_state(flags, quest_id) == "complete",
			"eighth complete on return: " + quest_id)
		check(flags.coins == coins_before + int(quest.coins),
			"eighth coins once: " + quest_id)
		check(Ring.eighth_state(snapshot, quest_id) == "ready"
			and int(snapshot.coins) == coins_before,
			"eighth rollback snapshot unrewarded: " + quest_id)
		var replay_guard := 0
		while Ring.eighth_state(snapshot, quest_id) != "complete" and replay_guard < 8:
			Ring.converse(snapshot, giver_source)
			replay_guard += 1
		check(int(snapshot.coins) == coins_before + int(quest.coins),
			"eighth rollback replay grants once: " + quest_id)
		# The next giver talk opens the ninth ask (changed, but
		# no coins); the talk after is its remind, unchanged.
		# Neither may re-grant the eighth reward.
		var ninth_id := Ring.ninth_quest_of_giver(str(quest.giver))
		var again: Dictionary = Ring.converse(flags, giver_source)
		var again_guard := 0
		while Ring.ninth_state(flags, ninth_id) == "offer" and again_guard < 8:
			check(again.changed
				and flags.coins == coins_before + int(quest.coins),
				"ninth delivery after eighth grants nothing: " + quest_id)
			again = Ring.converse(flags, giver_source)
			again_guard += 1
		check(again.changed and Ring.ninth_state(flags, ninth_id) == "seeking"
			and str(again.line).contains(str(Ring.NINTH_QUESTS[ninth_id].name))
			and flags.coins == coins_before + int(quest.coins),
			"eighth exactly-once, ninth opens instead: " + quest_id)
		var again2: Dictionary = Ring.converse(flags, giver_source)
		var again2_guard := 0
		while not str(again2.line).contains(str(Ring.NINTH_QUESTS[ninth_id].remind)) and again2_guard < 8:
			check(again2.changed
				and flags.coins == coins_before + int(quest.coins),
				"ninth delivery after eighth grants nothing: " + quest_id)
			again2 = Ring.converse(flags, giver_source)
			again2_guard += 1
		check(not again2.changed
			and flags.coins == coins_before + int(quest.coins),
			"eighth exactly-once, no repeat reward: " + quest_id)
	check(flags.keys() == flag_keys, "ring eighth: no new save fields")
	for key in flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ring_"),
			"ring eighth chests-only state: " + str(key))
	check(Ring.eighth_state({}, "no_such_quest") == "",
		"ring eighth unknown quest empty")
	check(not Ring.converse({}, "crown_north:0").changed,
		"ring eighth malformed no-op")
	print("ring_eighth_asks_smoke: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
