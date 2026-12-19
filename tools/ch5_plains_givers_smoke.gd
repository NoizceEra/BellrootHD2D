extends SceneTree
## Ch V plains target-only voices become givers (wave 22): the
## nine Great Plains / Windgrass neighbours in ch4_ch5_depth who
## only ever received errands -- the Turtle Quartermaster, Rowan,
## Quill, the Signal Reader, the Signal Keeper, the Waystation
## Automaton -- or were never errand targets at all, only
## recorded testimonies -- the Owl Liaison, the Outer Watch
## Automaton, Sable -- now give two asks each (18 new errands).
## A first ask is chain-gated on the errand that first brought
## the player to that neighbour where one exists; the three
## never-targeted voices open on testimony alone. Each second
## ask is chain-gated on the giver's own first. Pairings unique
## within each round, no giver revisits a target, and every
## plains resident now both gives and receives. State is
## flags.chests string keys only; no save-format change, no new
## voices, existing materials/Chimes exactly once. Cozy, ends
## on light, Chorlings free, no mystery answered. Journal
## waymarks gather both rounds (337 -> 518 errands, incl. wave-22/23 ward fifth/sixth, plains fourth and open-sky fifth asks).
## Run: godot --headless --path . --script res://tools/ch5_plains_givers_smoke.gd
const Items = preload("res://scripts/items.gd")
const Plains = preload("res://scripts/ch4_ch5_depth.gd")
const Waymarks = preload("res://scripts/journal_waymarks.gd")
var checks := 0
var failures := 0

# New giver -> errand that first brought the player to them
# ("" = never targeted before wave 22, testimony gate only).
const INCOMING := {
	"plains-envoy": "briar_empty_bench",
	"plains-rowan": "mapkeeper_pale_pencil",
	"plains-owl-liaison": "",
	"plains-automaton-watch": "",
	"plains-sable": "",
	"windgrass-quill": "aster_ribbon_patch",
	"windgrass-signal": "reed_boots_by_mat",
	"windgrass-waystation": "aster_register_ribbon",
	"windgrass-owl-watch": "aster_signal_copy",
}

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH5_PLAINS_GIVERS_FAIL " + label)
		print("FAIL ", label)

func source_of(voice_id: String) -> String:
	for source in Plains.VOICE_BY_SOURCE:
		if Plains.VOICE_BY_SOURCE[source] == voice_id:
			return source
	return ""

func fresh() -> Dictionary:
	return {"chests": [], "testimonies": [], "bag": {}, "coins": 0}

func check_quest(quest: Dictionary, label: String) -> void:
	check(quest.giver != quest.target, label + " giver != target")
	for field in ["name", "ask", "remind", "target_line", "done"]:
		check(str(quest.get(field, "")).length() >= 20,
			label + " field substantive: " + field)
	check(Items.ITEMS.has(quest.material)
		and not quest.material in Items.STORY_ITEMS
		and int(quest.count) > 0 and int(quest.coins) > 0,
		label + " reward real, bag-only, positive")
	var done_tail := str(quest.done).to_lower()
	check(done_tail.contains("light") or done_tail.contains("lantern")
		or done_tail.contains("lamp") or done_tail.contains("home")
		or done_tail.contains("warm"), label + " ends on light")
	for word in ["Listener", "XII", "crack", "caged", "owned", "captured"]:
		check(not str(quest.ask).contains(word)
			and not str(quest.done).contains(word),
			label + " answers no mystery: " + word)

func _initialize() -> void:
	check(Plains.QUESTS.size() == 104,
		"104 ch45 errands, got %d" % Plains.QUESTS.size())
	# No pairing repeats anywhere in the module; tally plains
	# giving/receiving across all rounds.
	var pairings := {}
	var gives := {}
	var receives := {}
	var per_giver := {}
	for quest_id in Plains.QUESTS:
		var quest: Dictionary = Plains.QUESTS[quest_id]
		var pairing := str(quest.giver) + "->" + str(quest.target)
		check(not pairings.has(pairing),
			"pairing not repeated: " + pairing)
		pairings[pairing] = quest_id
		gives[quest.giver] = int(gives.get(quest.giver, 0)) + 1
		receives[quest.target] = int(receives.get(quest.target, 0)) + 1
		if INCOMING.has(quest.giver):
			if not per_giver.has(quest.giver):
				per_giver[quest.giver] = []
			per_giver[quest.giver].append(quest_id)
	# Every plains resident now both gives and receives.
	for source in Plains.VOICE_BY_SOURCE:
		var voice_id: String = Plains.VOICE_BY_SOURCE[source]
		if voice_id.begins_with("plains-") \
				or voice_id.begins_with("windgrass-"):
			check(int(gives.get(voice_id, 0)) >= 2,
				voice_id + " gives at least two asks")
			check(int(receives.get(voice_id, 0)) >= 1,
				voice_id + " receives at least one errand")

	# Rounds: targets unique within each round across new givers.
	var round_targets := [{}, {}]
	for giver in INCOMING:
		var ids: Array = per_giver.get(giver, [])
		check(ids.size() == 4, giver + " gives four asks (wave 25 third/fourth), got %d" % ids.size())
		if ids.size() != 4:
			continue
		var first: Dictionary = Plains.QUESTS[ids[0]]
		var second: Dictionary = Plains.QUESTS[ids[1]]
		check(str(first.get("after", "")) == str(INCOMING[giver]),
			giver + " first gated on incoming errand (or testimony)")
		check(str(second.get("after", "")) == ids[0],
			giver + " second gated on own first")
		check(first.target != second.target,
			giver + " target not revisited")
		for round_idx in 2:
			var quest: Dictionary = Plains.QUESTS[ids[round_idx]]
			check(not round_targets[round_idx].has(quest.target),
				"round %d target unique: %s" % [round_idx + 1, quest.target])
			round_targets[round_idx][quest.target] = ids[round_idx]
			check(source_of(str(quest.target)) != "",
				"target wired: " + ids[round_idx])
			check_quest(quest, ids[round_idx])

		# Play both rounds through converse() on fresh flags:
		# testimony first, incoming gate honoured, then
		# offer -> deliver -> return twice, rewards exactly once.
		var flags := fresh()
		var giver_src := source_of(giver)
		check(Plains.state(flags, ids[0]) == "locked"
			and Plains.state(flags, ids[1]) == "locked",
			giver + " asks locked before testimony")
		var first_talk: Dictionary = Plains.converse(flags, giver_src)
		check(first_talk.testimony and flags.chests.is_empty(),
			giver + " first talk records testimony only")
		if str(INCOMING[giver]) != "":
			check(Plains.state(flags, ids[0]) == "locked",
				giver + " first locked until incoming errand done")
			flags.chests.append(Plains.done_key(str(INCOMING[giver])))
		check(Plains.state(flags, ids[0]) == "offer"
			and Plains.state(flags, ids[1]) == "locked",
			giver + " second locked until first complete")
		var coins_expect := 0
		for quest_id in ids:
			var quest: Dictionary = Plains.QUESTS[quest_id]
			coins_expect += int(quest.coins)
			var guard := 0
			while Plains.state(flags, quest_id) != "complete" and guard < 12:
				if Plains.state(flags, quest_id) == "seeking":
					Plains.converse(flags, source_of(str(quest.target)))
				else:
					Plains.converse(flags, giver_src)
				guard += 1
			check(Plains.state(flags, quest_id) == "complete",
				"chain completes: " + quest_id)
			check(int(flags.bag.get(quest.material, 0)) >= int(quest.count),
				"material granted: " + quest_id)
		check(int(flags.coins) == coins_expect,
			giver + " coins exactly once: %d == %d"
			% [int(flags.coins), coins_expect])
		for key in flags.chests:
			check(str(key).begins_with("ch45_"),
				"state only ch45_ keys: " + str(key))
		var keys_before: int = flags.chests.size()
		Plains.converse(flags, giver_src)
		check(int(flags.coins) == coins_expect
			and flags.chests.size() == keys_before,
			giver + " repeat talk grants nothing twice")

	# Journal waymarks gather both new rounds.
	var totals: Dictionary = Waymarks.summary(fresh())
	check(totals.total == 518, "journal total 518, got %d" % totals.total)
	var seen := {}
	for row in Waymarks.entries(fresh()):
		seen[row.family + "/" + row.id] = true
	for giver in INCOMING:
		for quest_id in per_giver.get(giver, []):
			check(seen.has("rootside/" + quest_id),
				"journal lists plains giver ask: " + quest_id)
	print("ch5 plains givers smoke: %d checks, failures: %d"
		% [checks, failures])
	quit(0 if failures == 0 else 1)
