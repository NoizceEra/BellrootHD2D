extends SceneTree
## Ring-resident wiring (wave 15): all twenty Crownland ring
## residents (lebellia_ring_community PEOPLE) converse ->
## testimony, then carry one after-gated errand each around the
## ring (two circuits of ten). Twelve ring-* voices existed
## unwired (#324); eight are new this wave. Errand state only in
## flags.chests ring_* string keys; testimonies use the existing
## flags.testimonies. No save-format change, no mystery answered.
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
	# After-gate spot check: a first talk records testimony only.
	var gate := fresh_flags()
	var gate_first: Dictionary = Depth.converse(gate, "crown_north:0")
	check(gate_first.testimony and gate.chests.is_empty(),
		"first talk: testimony only, no errand pressed")
	check(Depth.state(gate, "orrin_cloudline_for_rill") == "offer",
		"errand opens only after testimony")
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
		var again: Dictionary = Depth.converse(flags, giver_src)
		check(Depth.state(flags, quest_id) == "complete",
			"stays complete, no double reward: " + quest_id)
	# Sweep up any testimonies not yet heard (targets heard theirs
	# when met; every resident is a target once, so all 20 heard).
	for voice_id in RESIDENTS:
		if not voice_id in flags.testimonies:
			Depth.converse(flags, source_of[voice_id])
	check(flags.testimonies.size() == 20, "20 testimonies recorded")
	check(int(flags.coins) == expected_coins,
		"coins granted exactly once: %d == %d" % [int(flags.coins), expected_coins])
	check(flags.chests.size() == 60,
		"60 ring_* state keys, got %d" % flags.chests.size())
	for key in flags.chests:
		check(str(key).begins_with("ring_ask_") or str(key).begins_with("ring_met_")
			or str(key).begins_with("ring_done_"),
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
