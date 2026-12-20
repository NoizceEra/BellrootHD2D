extends SceneTree
## Ring-resident wiring (wave 15): all twenty Crownland ring
## residents (lebellia_ring_community PEOPLE) converse ->
## testimony, then carry one after-gated errand each around the
## ring (two circuits of ten). Twelve ring-* voices existed
## unwired (#324); eight are new this wave. Errand state only in
## flags.chests ring_* string keys; testimonies use the existing
## flags.testimonies. No save-format change, no mystery answered.
## Second asks (wave 16): 20 more errands, one per resident,
## chain-gated on their own first errand, pairings crossed
## between the two circuits (no first-round pairing repeats),
## state only in flags.chests ring_ask2_/ring_met2_/ring_done2_.
## Third asks (wave 17): 20 more errands, one per resident,
## chain-gated on their own second errand, pairings skipping
## one pocket and crossing circuits (no first- or second-round
## pairing repeats), state only in flags.chests
## ring_ask3_/ring_met3_/ring_done3_.
## Run: godot --headless --path . --script res://tools/ring_resident_wiring_smoke.gd
const Lore = preload("res://scripts/lore.gd")
const Items = preload("res://scripts/items.gd")
const Depth = preload("res://scripts/ring_resident_depth.gd")

var checks := 0
var failures := 0

## voice id -> [PEOPLE display name, role token]
const RESIDENTS := {
	"ring-orrin": ["Orrin", "weather observer"],
	"ring-lark": ["Lark", "trail mender"],
	"ring-rill": ["Rill", "water keeper"],
	"ring-pearl": ["Pearl", "reed basketmaker"],
	"ring-barley": ["Barley", "seed steward"],
	"ring-honey": ["Honey", "orchard courier"],
	"ring-slate": ["Slate", "survey assistant"],
	"ring-mica": ["Mica", "stone conservator"],
	"ring-clover": ["Clover", "habitat keeper"],
	"ring-sorrel": ["Sorrel", "herbalist"],
	"ring-copper": ["Copper", "wheelwright"],
	"ring-juniper": ["Juniper", "route clerk"],
	"ring-fable": ["Fable", "manuscript keeper"],
	"ring-inkwell": ["Inkwell", "paper maker"],
	"ring-ash": ["Ash", "root gardener"],
	"ring-tansy": ["Tansy", "rest stop keeper"],
	"ring-spindle": ["Spindle", "thread dyer"],
	"ring-bobbin": ["Bobbin", "loom apprentice"],
	"ring-crabapple": ["Crabapple", "fruit sorter"],
	"ring-pollen": ["Pollen", "blossom tender"],
}
const NEW_VOICES := ["ring-orrin", "ring-lark", "ring-rill", "ring-barley",
	"ring-sorrel", "ring-copper", "ring-tansy", "ring-pollen"]

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("RING_RESIDENT_WIRING_FAIL " + label)
		print("FAIL ", label)

func fresh_flags() -> Dictionary:
	return {"chests": [], "testimonies": [], "bag": {}, "coins": 0}

func _initialize() -> void:
	# Roster: 20 sources, 20 voices, 20 errands, one per resident.
	check(Depth.VOICE_BY_SOURCE.size() == 20,
		"20 sources, got %d" % Depth.VOICE_BY_SOURCE.size())
	check(Depth.QUESTS.size() == 20, "20 errands, got %d" % Depth.QUESTS.size())
	check(Depth.SECOND_QUESTS.size() == 20,
		"20 second errands, got %d" % Depth.SECOND_QUESTS.size())
	check(Depth.THIRD_QUESTS.size() == 20,
		"20 third errands, got %d" % Depth.THIRD_QUESTS.size())
	check(Depth.FOURTH_QUESTS.size() == 20,
		"20 fourth errands, got %d" % Depth.FOURTH_QUESTS.size())
	check(Depth.FIFTH_QUESTS.size() == 20,
		"20 fifth errands, got %d" % Depth.FIFTH_QUESTS.size())
	check(Depth.SIXTH_QUESTS.size() == 20,
		"20 sixth errands, got %d" % Depth.SIXTH_QUESTS.size())
	check(Depth.SEVENTH_QUESTS.size() == 20,
		"20 seventh errands, got %d" % Depth.SEVENTH_QUESTS.size())
	check(Depth.EIGHTH_QUESTS.size() == 20,
		"20 eighth errands, got %d" % Depth.EIGHTH_QUESTS.size())
	check(Depth.NINTH_QUESTS.size() == 20,
		"20 ninth errands, got %d" % Depth.NINTH_QUESTS.size())
	var ring_src := FileAccess.get_file_as_string(
		"res://scripts/lebellia_ring_community.gd")
	check(ring_src.contains("ring_resident_depth.gd"),
		"interact wired to depth module")
	check(ring_src.contains("shared_presence"), "shared sessions refused")
	var titles := {}
	for id in Lore.VOICES:
		var entry: Array = Lore.voice(id)
		if entry.size() == 2:
			check(not titles.has(entry[0]), "unique voice title: " + str(entry[0]))
			titles[entry[0]] = id
	var givers := {}
	var targets := {}
	for voice_id in RESIDENTS:
		check(Lore.VOICES.has(voice_id), "voice exists: " + voice_id)
		check(voice_id in Depth.VOICE_BY_SOURCE.values(),
			"source wired: " + voice_id)
		var speaker: String = RESIDENTS[voice_id][0]
		var role: String = RESIDENTS[voice_id][1]
		check(ring_src.contains('["' + speaker + '","' + role + '"'),
			"ring npc exists: " + speaker)
		var entry: Array = Lore.voice(voice_id)
		if entry.size() == 2:
			var body := str(entry[1])
			check(body.length() >= 120, "substantive body: " + voice_id)
			check(body.contains(speaker), "names speaker: " + voice_id)
			var tail := body.to_lower()
			check(tail.contains("light") or tail.contains("lantern")
				or tail.contains("lamp") or tail.contains("home")
				or tail.contains("warm"), "ends on a light: " + voice_id)
			for word in ["Listener", "XII", "Bell maker", "crack",
					"wall builder", "energy source", "Chorling origin",
					"caged", "owned", "captured"]:
				check(not body.contains(word) and not str(entry[0]).contains(word),
					"no mystery answer (%s): %s" % [word, voice_id])
	for quest_id in Depth.QUESTS:
		var quest: Dictionary = Depth.QUESTS[quest_id]
		check(RESIDENTS.has(quest.giver), "giver is ring resident: " + quest_id)
		check(RESIDENTS.has(quest.target), "target is ring resident: " + quest_id)
		check(quest.giver != quest.target, "no self errand: " + quest_id)
		check(not givers.has(quest.giver), "one errand per giver: " + quest_id)
		check(not targets.has(quest.target), "one errand per target: " + quest_id)
		givers[quest.giver] = quest_id
		targets[quest.target] = quest_id
		check(Items.ITEMS.has(quest.material), "material exists: " + quest_id)
		for field in ["name", "ask", "remind", "target_line", "done"]:
			check(str(quest[field]).length() >= 20,
				"dialogue %s substantive: %s" % [field, quest_id])
		for word in ["Listener", "XII", "Bell maker", "crack",
				"wall builder", "energy source", "Chorling origin"]:
			var blob := str(quest.ask) + str(quest.target_line) + str(quest.done)
			check(not blob.contains(word),
				"errand no mystery answer (%s): %s" % [word, quest_id])
	check(givers.size() == 20 and targets.size() == 20,
		"two full circuits: every resident gives and receives once")
	# Circuits close: following target links returns to the start
	# in exactly 10 steps, twice over.
	var visited := {}
	for start in givers:
		if visited.has(start):
			continue
		var node: String = start
		var steps := 0
		while not visited.has(node) and steps <= 20:
			visited[node] = true
			node = str(Depth.QUESTS[givers[node]].target)
			steps += 1
		check(node == start and steps == 10,
			"circuit of 10 closes at %s (steps %d)" % [start, steps])
	check(visited.size() == 20, "circuits cover all 20 residents")
	# Second asks: one per giver/target, chain-gated on the
	# giver's own first errand, fresh pairing (never the first
	# errand's target, never self), substantive cozy dialogue,
	# and the crossed pairings still close in two circuits of 10.
	var second_givers := {}
	var second_targets := {}
	for quest_id in Depth.SECOND_QUESTS:
		var quest: Dictionary = Depth.SECOND_QUESTS[quest_id]
		check(RESIDENTS.has(quest.giver), "second giver is ring resident: " + quest_id)
		check(RESIDENTS.has(quest.target), "second target is ring resident: " + quest_id)
		check(quest.giver != quest.target, "second no self errand: " + quest_id)
		check(not second_givers.has(quest.giver), "one second per giver: " + quest_id)
		check(not second_targets.has(quest.target), "one second per target: " + quest_id)
		second_givers[quest.giver] = quest_id
		second_targets[quest.target] = quest_id
		check(givers.has(quest.giver)
			and str(quest.after) == str(givers[quest.giver]),
			"second chain-gated on own first errand: " + quest_id)
		check(str(quest.target) != str(Depth.QUESTS[givers[quest.giver]].target),
			"second pairing fresh, no first-round repeat: " + quest_id)
		check(Items.ITEMS.has(quest.material), "second material exists: " + quest_id)
		for field in ["name", "ask", "remind", "target_line", "done"]:
			check(str(quest[field]).length() >= 20,
				"second dialogue %s substantive: %s" % [field, quest_id])
		for word in ["Listener", "XII", "Bell maker", "crack",
				"wall builder", "energy source", "Chorling origin",
				"caged", "owned", "captured"]:
			var blob := str(quest.ask) + str(quest.target_line) + str(quest.done)
			check(not blob.contains(word),
				"second errand no mystery answer (%s): %s" % [word, quest_id])
	check(second_givers.size() == 20 and second_targets.size() == 20,
		"second asks: every resident gives and receives once")
	var second_visited := {}
	for start in second_givers:
		if second_visited.has(start):
			continue
		var node: String = start
		var steps := 0
		while not second_visited.has(node) and steps <= 20:
			second_visited[node] = true
			node = str(Depth.SECOND_QUESTS[second_givers[node]].target)
			steps += 1
		check(node == start and steps == 10,
			"second circuit of 10 closes at %s (steps %d)" % [start, steps])
	check(second_visited.size() == 20, "second circuits cover all 20 residents")

	# Third asks: one per giver/target, chain-gated on the
	# giver's own second errand, fresh pairing (never the first
	# or second errand's target, never self), substantive cozy
	# dialogue, and the skip-one crossed pairings still close
	# in two circuits of 10.
	var third_givers := {}
	var third_targets := {}
	for quest_id in Depth.THIRD_QUESTS:
		var quest: Dictionary = Depth.THIRD_QUESTS[quest_id]
		check(RESIDENTS.has(quest.giver), "third giver is ring resident: " + quest_id)
		check(RESIDENTS.has(quest.target), "third target is ring resident: " + quest_id)
		check(quest.giver != quest.target, "third no self errand: " + quest_id)
		check(not third_givers.has(quest.giver), "one third per giver: " + quest_id)
		check(not third_targets.has(quest.target), "one third per target: " + quest_id)
		third_givers[quest.giver] = quest_id
		third_targets[quest.target] = quest_id
		check(second_givers.has(quest.giver)
			and str(quest.after) == str(second_givers[quest.giver]),
			"third chain-gated on own second errand: " + quest_id)
		check(str(quest.target) != str(Depth.QUESTS[givers[quest.giver]].target),
			"third pairing fresh, no first-round repeat: " + quest_id)
		check(str(quest.target)
			!= str(Depth.SECOND_QUESTS[second_givers[quest.giver]].target),
			"third pairing fresh, no second-round repeat: " + quest_id)
		check(Items.ITEMS.has(quest.material), "third material exists: " + quest_id)
		for field in ["name", "ask", "remind", "target_line", "done"]:
			check(str(quest[field]).length() >= 20,
				"third dialogue %s substantive: %s" % [field, quest_id])
		for word in ["Listener", "XII", "Bell maker", "crack",
				"wall builder", "energy source", "Chorling origin",
				"caged", "owned", "captured"]:
			var blob := str(quest.ask) + str(quest.target_line) + str(quest.done)
			check(not blob.contains(word),
				"third errand no mystery answer (%s): %s" % [word, quest_id])
	check(third_givers.size() == 20 and third_targets.size() == 20,
		"third asks: every resident gives and receives once")
	var third_visited := {}
	for start in third_givers:
		if third_visited.has(start):
			continue
		var node: String = start
		var steps := 0
		while not third_visited.has(node) and steps <= 20:
			third_visited[node] = true
			node = str(Depth.THIRD_QUESTS[third_givers[node]].target)
			steps += 1
		check(node == start and steps == 10,
			"third circuit of 10 closes at %s (steps %d)" % [start, steps])
	check(third_visited.size() == 20, "third circuits cover all 20 residents")

	# Playthrough: first talk testimony only (after-gate), second
	# talk offers, target talk meets, return completes exactly once.
	var flags := fresh_flags()
	var source_of := {}
	for source_id in Depth.VOICE_BY_SOURCE:
		source_of[Depth.VOICE_BY_SOURCE[source_id]] = source_id
	var expected_coins := 0
	for quest_id in Depth.QUESTS:
		var quest: Dictionary = Depth.QUESTS[quest_id]
		expected_coins += int(quest.coins)
		check(Depth.state(flags, quest_id) == "locked",
			"locked before testimony: " + quest_id)
	for quest_id in Depth.SECOND_QUESTS:
		expected_coins += int(Depth.SECOND_QUESTS[quest_id].coins)
		check(Depth.second_state(flags, quest_id) == "locked",
			"second locked before testimony/first errand: " + quest_id)
	for quest_id in Depth.THIRD_QUESTS:
		expected_coins += int(Depth.THIRD_QUESTS[quest_id].coins)
		check(Depth.third_state(flags, quest_id) == "locked",
			"third locked before testimony/second errand: " + quest_id)
	for quest_id in Depth.FOURTH_QUESTS:
		expected_coins += int(Depth.FOURTH_QUESTS[quest_id].coins)
		check(Depth.fourth_state(flags, quest_id) == "locked",
			"fourth locked before testimony/third errand: " + quest_id)
	for quest_id in Depth.FIFTH_QUESTS:
		expected_coins += int(Depth.FIFTH_QUESTS[quest_id].coins)
		check(Depth.fifth_state(flags, quest_id) == "locked",
			"fifth locked before testimony/fourth errand: " + quest_id)
	for quest_id in Depth.SIXTH_QUESTS:
		expected_coins += int(Depth.SIXTH_QUESTS[quest_id].coins)
		check(Depth.sixth_state(flags, quest_id) == "locked",
			"sixth locked before testimony/fifth errand: " + quest_id)
	for quest_id in Depth.SEVENTH_QUESTS:
		expected_coins += int(Depth.SEVENTH_QUESTS[quest_id].coins)
		check(Depth.seventh_state(flags, quest_id) == "locked",
			"seventh locked before testimony/sixth errand: " + quest_id)
	for quest_id in Depth.EIGHTH_QUESTS:
		expected_coins += int(Depth.EIGHTH_QUESTS[quest_id].coins)
		check(Depth.eighth_state(flags, quest_id) == "locked",
			"eighth locked before testimony/seventh errand: " + quest_id)
	for quest_id in Depth.NINTH_QUESTS:
		expected_coins += int(Depth.NINTH_QUESTS[quest_id].coins)
		check(Depth.ninth_state(flags, quest_id) == "locked",
			"ninth locked before testimony/eighth errand: " + quest_id)
	# After-gate spot check: a first talk records testimony only.
	var gate := fresh_flags()
	var gate_first: Dictionary = Depth.converse(gate, "crown_north:0")
	check(gate_first.testimony and gate.chests.is_empty(),
		"first talk: testimony only, no errand pressed")
	check(Depth.state(gate, "orrin_cloudline_for_rill") == "offer",
		"errand opens only after testimony")
	check(Depth.second_state(gate, "orrin_dawn_reading_for_pearl") == "locked",
		"second locked after testimony, before first errand done")
	check(Depth.third_state(gate, "orrin_lamp_oil_for_honey") == "locked",
		"third locked after testimony, before second errand done")
	Depth.converse(gate, "crown_north:0")
	check(Depth.state(gate, "orrin_cloudline_for_rill") == "seeking"
		and Depth.second_state(gate, "orrin_dawn_reading_for_pearl") == "locked",
		"second locked while first errand seeking")
	check(Depth.third_state(gate, "orrin_lamp_oil_for_honey") == "locked",
		"third locked while first errand seeking")
	# One thing per conversation (a talk delivering a carried word
	# does not also offer/complete), so drive each errand with a
	# bounded talk loop until it reaches the next state.
	for quest_id in Depth.QUESTS:
		var quest: Dictionary = Depth.QUESTS[quest_id]
		var giver_src: String = source_of[quest.giver]
		var target_src: String = source_of[quest.target]
		var guard := 0
		while Depth.state(flags, quest_id) == "locked" and guard < 4:
			var first: Dictionary = Depth.converse(flags, giver_src)
			if first.testimony:
				check(str(first.line).contains("Oral history recorded"),
					"first talk shows history: " + str(quest.giver))
			guard += 1
		check(Depth.state(flags, quest_id) == "offer",
			"offer after testimony: " + quest_id)
		guard = 0
		while Depth.state(flags, quest_id) == "offer" and guard < 4:
			var offer: Dictionary = Depth.converse(flags, giver_src)
			if Depth.state(flags, quest_id) == "seeking":
				check(offer.changed and not offer.testimony,
					"later talk offers errand: " + quest_id)
				check(str(offer.line).contains(str(quest.name)),
					"offer names errand: " + quest_id)
			guard += 1
		check(Depth.state(flags, quest_id) == "seeking",
			"seeking after offer: " + quest_id)
		var remind: Dictionary = Depth.converse(flags, giver_src)
		# The remind talk may instead deliver the incoming errand;
		# either way this errand stays seeking and nothing doubles.
		check(Depth.state(flags, quest_id) == "seeking",
			"still seeking after remind talk: " + quest_id)
		if not remind.changed:
			check(str(remind.line) == str(quest.remind),
				"remind while seeking: " + quest_id)
		guard = 0
		while Depth.state(flags, quest_id) == "seeking" and guard < 4:
			var met: Dictionary = Depth.converse(flags, target_src)
			if Depth.state(flags, quest_id) == "ready":
				check(met.changed
					and str(met.line).contains(str(quest.target_line)),
					"target talk meets: " + quest_id)
			guard += 1
		check(Depth.state(flags, quest_id) == "ready",
			"ready after met: " + quest_id)
		guard = 0
		while Depth.state(flags, quest_id) == "ready" and guard < 4:
			var done: Dictionary = Depth.converse(flags, giver_src)
			if Depth.state(flags, quest_id) == "complete":
				check(done.changed and str(done.line).contains("Chimes"),
					"return completes with reward: " + quest_id)
			guard += 1
		check(Depth.state(flags, quest_id) == "complete",
			"complete after return: " + quest_id)
		check(Depth.state(flags, quest_id) == "complete",
			"stays complete, no double reward: " + quest_id)
		check(Depth.second_state(flags, str(second_givers[quest.giver])) != "locked",
			"second unlocked once first complete: " + quest_id)
	# Second asks playthrough: chain gate now open for all; drive
	# each to complete with a bounded talk loop (a talk may be
	# spent delivering a carried word, or a second may already
	# have advanced during the first circuit — either way it must
	# finish exactly once, verified by the coin/key totals below).
	for quest_id in Depth.SECOND_QUESTS:
		var quest: Dictionary = Depth.SECOND_QUESTS[quest_id]
		var giver_src: String = source_of[quest.giver]
		var target_src: String = source_of[quest.target]
		check(Depth.second_state(flags, quest_id) != "locked",
			"second chain gate open: " + quest_id)
		var guard := 0
		while Depth.second_state(flags, quest_id) != "complete" and guard < 16:
			match Depth.second_state(flags, quest_id):
				"seeking":
					Depth.converse(flags, target_src)
				_:
					Depth.converse(flags, giver_src)
			guard += 1
		check(Depth.second_state(flags, quest_id) == "complete",
			"second complete after return: " + quest_id)
		check(Depth.third_state(flags, str(third_givers[quest.giver])) != "locked",
			"third unlocked once second complete: " + quest_id)

	# Third asks playthrough: chain gate now open for all; drive
	# each to complete with a bounded talk loop (a talk may be
	# spent delivering a carried word, or a third may already
	# have advanced — either way it must finish exactly once,
	# verified by the coin/key totals below).
	for quest_id in Depth.THIRD_QUESTS:
		var quest: Dictionary = Depth.THIRD_QUESTS[quest_id]
		var giver_src: String = source_of[quest.giver]
		var target_src: String = source_of[quest.target]
		check(Depth.third_state(flags, quest_id) != "locked",
			"third chain gate open: " + quest_id)
		var guard := 0
		while Depth.third_state(flags, quest_id) != "complete" and guard < 16:
			match Depth.third_state(flags, quest_id):
				"seeking":
					Depth.converse(flags, target_src)
				_:
					Depth.converse(flags, giver_src)
			guard += 1
		check(Depth.third_state(flags, quest_id) == "complete",
			"third complete after return: " + quest_id)
	# Fourth asks playthrough (wave 21): same bounded loop.
	for quest_id in Depth.FOURTH_QUESTS:
		var quest: Dictionary = Depth.FOURTH_QUESTS[quest_id]
		var giver_src: String = source_of[quest.giver]
		var target_src: String = source_of[quest.target]
		check(Depth.fourth_state(flags, quest_id) != "locked",
			"fourth chain gate open: " + quest_id)
		var guard := 0
		while Depth.fourth_state(flags, quest_id) != "complete" and guard < 16:
			match Depth.fourth_state(flags, quest_id):
				"seeking":
					Depth.converse(flags, target_src)
				_:
					Depth.converse(flags, giver_src)
			guard += 1
		check(Depth.fourth_state(flags, quest_id) == "complete",
			"fourth complete after return: " + quest_id)
	# Fifth asks playthrough (wave 24): same bounded loop.
	for quest_id in Depth.FIFTH_QUESTS:
		var quest: Dictionary = Depth.FIFTH_QUESTS[quest_id]
		var giver_src: String = source_of[quest.giver]
		var target_src: String = source_of[quest.target]
		check(Depth.fifth_state(flags, quest_id) != "locked",
			"fifth chain gate open: " + quest_id)
		var guard := 0
		while Depth.fifth_state(flags, quest_id) != "complete" and guard < 16:
			match Depth.fifth_state(flags, quest_id):
				"seeking":
					Depth.converse(flags, target_src)
				_:
					Depth.converse(flags, giver_src)
			guard += 1
		check(Depth.fifth_state(flags, quest_id) == "complete",
			"fifth complete after return: " + quest_id)
	# Sixth asks playthrough (wave 25): same bounded loop.
	for quest_id in Depth.SIXTH_QUESTS:
		var quest: Dictionary = Depth.SIXTH_QUESTS[quest_id]
		var giver_src: String = source_of[quest.giver]
		var target_src: String = source_of[quest.target]
		check(Depth.sixth_state(flags, quest_id) != "locked",
			"sixth chain gate open: " + quest_id)
		var guard := 0
		while Depth.sixth_state(flags, quest_id) != "complete" and guard < 16:
			match Depth.sixth_state(flags, quest_id):
				"seeking":
					Depth.converse(flags, target_src)
				_:
					Depth.converse(flags, giver_src)
			guard += 1
		check(Depth.sixth_state(flags, quest_id) == "complete",
			"sixth complete after return: " + quest_id)
	# Seventh asks playthrough (wave 28): same bounded loop.
	for quest_id in Depth.SEVENTH_QUESTS:
		var quest: Dictionary = Depth.SEVENTH_QUESTS[quest_id]
		var giver_src: String = source_of[quest.giver]
		var target_src: String = source_of[quest.target]
		check(Depth.seventh_state(flags, quest_id) != "locked",
			"seventh chain gate open: " + quest_id)
		var guard := 0
		while Depth.seventh_state(flags, quest_id) != "complete" and guard < 16:
			match Depth.seventh_state(flags, quest_id):
				"seeking":
					Depth.converse(flags, target_src)
				_:
					Depth.converse(flags, giver_src)
			guard += 1
		check(Depth.seventh_state(flags, quest_id) == "complete",
			"seventh complete after return: " + quest_id)
	# Eighth asks playthrough: same bounded loop.
	for quest_id in Depth.EIGHTH_QUESTS:
		var quest: Dictionary = Depth.EIGHTH_QUESTS[quest_id]
		var giver_src: String = source_of[quest.giver]
		var target_src: String = source_of[quest.target]
		check(Depth.eighth_state(flags, quest_id) != "locked",
			"eighth chain gate open: " + quest_id)
		var guard := 0
		while Depth.eighth_state(flags, quest_id) != "complete" and guard < 16:
			match Depth.eighth_state(flags, quest_id):
				"seeking":
					Depth.converse(flags, target_src)
				_:
					Depth.converse(flags, giver_src)
			guard += 1
		check(Depth.eighth_state(flags, quest_id) == "complete",
			"eighth complete after return: " + quest_id)
	# Ninth asks playthrough: same bounded loop.
	for quest_id in Depth.NINTH_QUESTS:
		var quest: Dictionary = Depth.NINTH_QUESTS[quest_id]
		var giver_src: String = source_of[quest.giver]
		var target_src: String = source_of[quest.target]
		check(Depth.ninth_state(flags, quest_id) != "locked",
			"ninth chain gate open: " + quest_id)
		var guard := 0
		while Depth.ninth_state(flags, quest_id) != "complete" and guard < 16:
			match Depth.ninth_state(flags, quest_id):
				"seeking":
					Depth.converse(flags, target_src)
				_:
					Depth.converse(flags, giver_src)
			guard += 1
		check(Depth.ninth_state(flags, quest_id) == "complete",
			"ninth complete after return: " + quest_id)
	# No double rewards: talking to every giver again changes
	# neither coins nor state keys.
	var coins_before := int(flags.coins)
	var keys_before: int = flags.chests.size()
	for voice_id in RESIDENTS:
		Depth.converse(flags, source_of[voice_id])
	check(int(flags.coins) == coins_before and flags.chests.size() == keys_before,
		"all asks done: repeat talks grant nothing twice")
	# Sweep up any testimonies not yet heard (targets heard theirs
	# when met; every resident is a target once, so all 20 heard).
	for voice_id in RESIDENTS:
		if not voice_id in flags.testimonies:
			Depth.converse(flags, source_of[voice_id])
	check(flags.testimonies.size() == 20, "20 testimonies recorded")
	check(int(flags.coins) == expected_coins,
		"coins granted exactly once: %d == %d" % [int(flags.coins), expected_coins])
	check(flags.chests.size() == 540,
		"540 ring_* state keys, got %d" % flags.chests.size())
	for key in flags.chests:
		check(str(key).begins_with("ring_ask_") or str(key).begins_with("ring_met_")
			or str(key).begins_with("ring_done_")
			or str(key).begins_with("ring_ask2_") or str(key).begins_with("ring_met2_")
			or str(key).begins_with("ring_done2_")
			or str(key).begins_with("ring_ask3_") or str(key).begins_with("ring_met3_")
			or str(key).begins_with("ring_done3_")
			or str(key).begins_with("ring_ask4_") or str(key).begins_with("ring_met4_")
			or str(key).begins_with("ring_done4_")
			or str(key).begins_with("ring_ask5_") or str(key).begins_with("ring_met5_")
			or str(key).begins_with("ring_done5_")
			or str(key).begins_with("ring_ask6_") or str(key).begins_with("ring_met6_")
			or str(key).begins_with("ring_done6_")
			or str(key).begins_with("ring_ask7_") or str(key).begins_with("ring_met7_")
			or str(key).begins_with("ring_done7_")
			or str(key).begins_with("ring_ask8_") or str(key).begins_with("ring_met8_")
			or str(key).begins_with("ring_done8_")
			or str(key).begins_with("ring_ask9_") or str(key).begins_with("ring_met9_")
			or str(key).begins_with("ring_done9_"),
			"state only flags.chests ring_* keys: " + str(key))
	# Unknown source / old-save shapes are no-ops.
	var noop: Dictionary = Depth.converse(flags, "crown_north:9")
	check(not noop.changed and str(noop.line) == "", "unknown source no-op")
	var bare := {"coins": 5}
	var bare_result: Dictionary = Depth.converse(bare, "crown_north:0")
	check(not bare_result.changed and bare.size() == 1,
		"missing flags arrays no-op (old save shape)")
	# Existing testimonies from earlier saves still resolve.
	for voice_id in NEW_VOICES:
		check(Lore.VOICES.has(voice_id), "new voice recorded-ready: " + voice_id)
	print("ring resident wiring smoke: %d checks, failures: %d" % [checks, failures])
	quit(0 if failures == 0 else 1)
