extends SceneTree
## Wave 31 Slice A: ring eleventh asks (20, six pockets onward
## same circuit, audited new against rounds 1-10, targets
## once, no 2-cycles, four loops of five) + hinterland ninth
## asks (9, the final door: every resident has now sent a
## kindness to every other exactly once across rounds 2-9,
## targets once, no 2-cycles). Ring 200 -> 220, hinterland
## 72 -> 81, journal/chain 760 -> 789. State only in
## flags.chests string keys (ring_ask11_/ch2hr_ask9_ etc):
## no save-format change, no mystery answered.
## Run: godot --headless --path . --script res://tools/wave31_ring11_hinterland9_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const Ring = preload("res://scripts/ring_resident_depth.gd")
const Hinterland = preload("res://scripts/hinterland_residents.gd")
var checks := 0
var failures := 0

const RING_ELEVENTH := {
	"orrin_onward_fable_eleventh": ["ring-orrin", "ring-fable", "orrin_onward_tansy_tenth"],
	"rill_onward_ash_eleventh": ["ring-rill", "ring-ash", "rill_onward_bobbin_tenth"],
	"barley_onward_spindle_eleventh": ["ring-barley", "ring-spindle", "barley_onward_pollen_tenth"],
	"slate_onward_crabapple_eleventh": ["ring-slate", "ring-crabapple", "slate_onward_lark_tenth"],
	"clover_onward_orrin_eleventh": ["ring-clover", "ring-orrin", "clover_onward_pearl_tenth"],
	"copper_onward_rill_eleventh": ["ring-copper", "ring-rill", "copper_onward_honey_tenth"],
	"fable_onward_barley_eleventh": ["ring-fable", "ring-barley", "fable_onward_mica_tenth"],
	"ash_onward_slate_eleventh": ["ring-ash", "ring-slate", "ash_onward_sorrel_tenth"],
	"spindle_onward_clover_eleventh": ["ring-spindle", "ring-clover", "spindle_onward_juniper_tenth"],
	"crabapple_onward_copper_eleventh": ["ring-crabapple", "ring-copper", "crabapple_onward_inkwell_tenth"],
	"lark_onward_inkwell_eleventh": ["ring-lark", "ring-inkwell", "lark_onward_ash_tenth"],
	"pearl_onward_tansy_eleventh": ["ring-pearl", "ring-tansy", "pearl_onward_spindle_tenth"],
	"honey_onward_bobbin_eleventh": ["ring-honey", "ring-bobbin", "honey_onward_crabapple_tenth"],
	"mica_onward_pollen_eleventh": ["ring-mica", "ring-pollen", "mica_onward_orrin_tenth"],
	"sorrel_onward_lark_eleventh": ["ring-sorrel", "ring-lark", "sorrel_onward_rill_tenth"],
	"juniper_onward_pearl_eleventh": ["ring-juniper", "ring-pearl", "juniper_onward_barley_tenth"],
	"inkwell_onward_honey_eleventh": ["ring-inkwell", "ring-honey", "inkwell_onward_slate_tenth"],
	"tansy_onward_mica_eleventh": ["ring-tansy", "ring-mica", "tansy_onward_clover_tenth"],
	"bobbin_onward_sorrel_eleventh": ["ring-bobbin", "ring-sorrel", "bobbin_onward_copper_tenth"],
	"pollen_onward_juniper_eleventh": ["ring-pollen", "ring-juniper", "pollen_onward_fable_tenth"],
}
const HINTERLAND_NINTH := {
	"bramble_cabin": "tideglass_lodge",
	"clover_pavilion": "oldroot_shrine",
	"oldroot_shrine": "moonreed_hut",
	"aether_windhouse": "starweft_lens",
	"starweft_lens": "nimbus_camp",
	"nimbus_camp": "aether_windhouse",
	"moonreed_hut": "bramble_cabin",
	"shellsong_vault": "clover_pavilion",
	"tideglass_lodge": "shellsong_vault",
}

class HinterlandGame:
	extends Node
	var flags: Dictionary
	var spoken := ""
	var shared_presence: Node
	func _init(f: Dictionary) -> void: flags = f
	func save_game() -> bool: return true
	func _deny(message: String) -> bool: spoken = message; return false
	func say(message: String) -> void: spoken = message
	func record_testimony(_id: String) -> bool: return true

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("WAVE31_FAIL " + label)
		print("FAIL ", label)

func source_of(voice_id: String) -> String:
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
	# --- Ring eleventh structural ---
	check(Ring.ELEVENTH_QUESTS.size() == 20, "20 eleventh errands")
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
	for quest_id in RING_ELEVENTH:
		var expect: Array = RING_ELEVENTH[quest_id]
		check(Ring.ELEVENTH_QUESTS.has(quest_id), "eleventh exists: " + quest_id)
		if not Ring.ELEVENTH_QUESTS.has(quest_id):
			continue
		var q: Dictionary = Ring.ELEVENTH_QUESTS[quest_id]
		check(q.giver == expect[0] and q.target == expect[1],
			"eleventh giver/target: " + quest_id)
		check(str(q.get("after", "")) == expect[2],
			"eleventh prerequisite is giver's tenth: " + quest_id)
		check(not givers.has(q.giver), "one eleventh per giver: " + str(q.giver))
		givers[q.giver] = quest_id
		check(not targets.has(q.target), "eleventh target once: " + str(q.target))
		targets[q.target] = quest_id
		check(pairings[str(q.giver) + "->" + str(q.target)] == 1,
			"eleventh pairing new for giver: " + quest_id)
		check(q.giver != q.target, "eleventh giver != target: " + quest_id)
		check(Items.ITEMS.has(q.material) and int(q.count) > 0
			and int(q.coins) > 0, "eleventh reward valid: " + quest_id)
		dialogue_checks(q, "ring eleventh", quest_id)
	check(givers.size() == 20 and targets.size() == 20,
		"eleventh: every resident gives and receives once")
	for quest_id in RING_ELEVENTH:
		var q: Dictionary = Ring.ELEVENTH_QUESTS[quest_id]
		var reverse_id: String = givers.get(str(q.target), "")
		check(reverse_id == ""
			or str(Ring.ELEVENTH_QUESTS[reverse_id].target) != str(q.giver),
			"eleventh no 2-cycle: " + quest_id)
	# Six-pocket shift: four loops of five.
	var visited := {}
	for start in givers:
		if visited.has(start):
			continue
		var node: String = start
		var steps := 0
		while not visited.has(node) and steps <= 20:
			visited[node] = true
			node = str(Ring.ELEVENTH_QUESTS[givers[node]].target)
			steps += 1
		check(node == start and steps == 5,
			"eleventh loop of 5 closes at %s (steps %d)" % [start, steps])
	check(visited.size() == 20, "eleventh loops cover all 20 residents")

	# --- Ring eleventh playthrough (pre-eleventh save shape) ---
	var flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var flag_keys: Array = flags.keys()
	for source in Ring.VOICE_BY_SOURCE:
		flags.testimonies.append(Ring.voice_for(source))
	for quest_id in RING_ELEVENTH:
		check(Ring.eleventh_state(flags, quest_id) == "locked",
			"eleventh chain-locked before tenth done: " + quest_id)
		var giver: String = RING_ELEVENTH[quest_id][0]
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
	for quest_id in RING_ELEVENTH:
		var quest: Dictionary = Ring.ELEVENTH_QUESTS[quest_id]
		var giver_source := source_of(str(quest.giver))
		var target_source := source_of(str(quest.target))
		check(Ring.eleventh_state(flags, quest_id) == "offer",
			"eleventh offer once tenth complete: " + quest_id)
		var accept: Dictionary = Ring.converse(flags, giver_source)
		check(accept.changed and str(accept.line).contains(str(quest.name)),
			"eleventh accept names errand: " + quest_id)
		check(Ring.eleventh_state(flags, quest_id) == "seeking",
			"eleventh seeking: " + quest_id)
		var remind: Dictionary = Ring.converse(flags, giver_source)
		check(not remind.changed
			and str(remind.line).contains(str(quest.remind)),
			"eleventh remind without state change: " + quest_id)
		var met: Dictionary = Ring.converse(flags, target_source)
		check(met.changed and str(met.line).contains(str(quest.target_line)),
			"eleventh target reply: " + quest_id)
		check(Ring.eleventh_state(flags, quest_id) == "ready",
			"eleventh ready: " + quest_id)
		var snapshot: Dictionary = flags.duplicate(true)
		var coins_before: int = flags.coins
		var done: Dictionary = Ring.converse(flags, giver_source)
		check(done.changed
			and Ring.eleventh_state(flags, quest_id) == "complete",
			"eleventh complete on return: " + quest_id)
		check(flags.coins == coins_before + int(quest.coins),
			"eleventh coins once: " + quest_id)
		check(Ring.eleventh_state(snapshot, quest_id) == "ready"
			and int(snapshot.coins) == coins_before,
			"eleventh rollback snapshot unrewarded: " + quest_id)
		Ring.converse(snapshot, giver_source)
		check(int(snapshot.coins) == coins_before + int(quest.coins),
			"eleventh rollback replay grants once: " + quest_id)
	check(flags.keys() == flag_keys, "ring eleventh: no new save fields")
	for key in flags.chests:
		check(typeof(key) == TYPE_STRING and str(key).begins_with("ring_"),
			"ring eleventh chests-only state: " + str(key))

	# --- Hinterland ninth structural: the final door ---
	check(Hinterland.NINTH.size() == 9, "9 hinterland ninth asks")
	var hl_rounds := [Hinterland.SECOND, Hinterland.THIRD, Hinterland.FOURTH,
		Hinterland.FIFTH, Hinterland.SIXTH, Hinterland.SEVENTH,
		Hinterland.EIGHTH, Hinterland.NINTH]
	var hl_pairings := {}
	for round_quests in hl_rounds:
		for room in round_quests:
			var pairing: String = room + "->" + str(round_quests[room].target)
			hl_pairings[pairing] = int(hl_pairings.get(pairing, 0)) + 1
	check(hl_pairings.size() == 72,
		"72 unique hinterland pairings rounds 2-9, got %d" % hl_pairings.size())
	var hl_targets := {}
	for room in HINTERLAND_NINTH:
		var quest: Dictionary = Hinterland.NINTH.get(room, {})
		check(not quest.is_empty(), "hinterland ninth exists: " + room)
		if quest.is_empty():
			continue
		check(quest.target == HINTERLAND_NINTH[room],
			"hinterland ninth target: " + room)
		check(not hl_targets.has(quest.target),
			"hinterland ninth target once: " + str(quest.target))
		hl_targets[quest.target] = room
		check(quest.target != room, "hinterland ninth giver != target: " + room)
		check(hl_pairings[room + "->" + str(quest.target)] == 1,
			"hinterland ninth pairing new: " + room)
		# Final door: every other resident reached exactly once.
		for other in Hinterland.RESIDENTS:
			if other != room:
				check(hl_pairings.has(room + "->" + other),
					"hinterland %s has reached %s" % [room, other])
		var reverse_room: String = hl_targets.get(str(quest.target), "")
		check(reverse_room == ""
			or str(Hinterland.NINTH[reverse_room].target) != room,
			"hinterland ninth no 2-cycle: " + room)
		check(Items.ITEMS.has(quest.material) and int(quest.count) > 0
			and int(quest.coins) > 0, "hinterland ninth reward valid: " + room)
		dialogue_checks(quest, "hinterland ninth", room)
	check(hl_targets.size() == 9, "hinterland ninth covers every resident")

	# --- Hinterland ninth playthrough (pre-ninth save shape) ---
	var hl_flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 40}
	var hl_keys: Array = hl_flags.keys()
	for room in Hinterland.RESIDENTS:
		hl_flags.testimonies.append(Hinterland.voice_id(room))
		check(Hinterland.ninth_state(hl_flags, room) == "locked",
			"hinterland ninth chain-locked at start: " + room)
		hl_flags.chests.append(Hinterland.resolved(room))
		hl_flags.chests.append(Hinterland.second_done(room))
		hl_flags.chests.append(Hinterland.third_done(room))
		hl_flags.chests.append(Hinterland.fourth_done(room))
		hl_flags.chests.append(Hinterland.fifth_done(room))
		hl_flags.chests.append(Hinterland.sixth_done(room))
		hl_flags.chests.append(Hinterland.seventh_done(room))
		hl_flags.chests.append(Hinterland.eighth_done(room))
	var game := HinterlandGame.new(hl_flags)
	for room in HINTERLAND_NINTH:
		var quest: Dictionary = Hinterland.NINTH[room]
		check(Hinterland.ninth_state(hl_flags, room) == "offer",
			"hinterland ninth offer: " + room)
		check(Hinterland.converse(game, room)
			and game.spoken.contains(str(quest.title)),
			"hinterland ninth accept names errand: " + room)
		check(Hinterland.ninth_state(hl_flags, room) == "seeking",
			"hinterland ninth seeking: " + room)
		check(Hinterland.converse(game, room)
			and game.spoken.contains(str(quest.remind)),
			"hinterland ninth remind: " + room)
		check(Hinterland.converse(game, str(quest.target))
			and game.spoken.contains(str(quest.target_line)),
			"hinterland ninth target reply: " + room)
		check(Hinterland.ninth_state(hl_flags, room) == "ready",
			"hinterland ninth ready: " + room)
		var coins_before: int = hl_flags.coins
		check(Hinterland.converse(game, room)
			and Hinterland.ninth_state(hl_flags, room) == "complete",
			"hinterland ninth complete on return: " + room)
		check(hl_flags.coins == coins_before + int(quest.coins),
			"hinterland ninth coins once: " + room)
		# No extra talk here: it would offer the tenth ask
		# (wave 42 second visits) and shadow the next giver.
		check(Hinterland.ninth_state(hl_flags, room) == "complete"
			and hl_flags.coins == coins_before + int(quest.coins),
			"hinterland ninth exactly-once: " + room)
	# Again-talk once every ninth is complete opens the tenth.
	check(Hinterland.converse(game, "bramble_cabin")
		and game.spoken.contains(str(Hinterland.TENTH["bramble_cabin"].title)),
		"hinterland again-talk opens tenth, no reward twice")
	check(hl_flags.keys() == hl_keys, "hinterland ninth: no new save fields")
	for key in hl_flags.chests:
		check(typeof(key) == TYPE_STRING,
			"hinterland ninth chests-only state: " + str(key))

	check(Ring.eleventh_state({}, "no_such_quest") == "",
		"ring eleventh unknown quest empty")
	check(Hinterland.ninth_state({"chests": []}, "no_such_room") == "",
		"hinterland ninth unknown room empty")
	check(not Ring.converse({}, "crown_north:0").changed,
		"ring eleventh malformed no-op")
	print("wave31_ring11_hinterland9_asks_smoke: %d checks, %d failures"
		% [checks, failures])
	quit(1 if failures > 0 else 0)
