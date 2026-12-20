extends SceneTree
## Chapter V plains seventh asks (13): the thirteen Great Plains /
## Windgrass neighbours in ch4_ch5_depth each give a seventh
## errand, chain-gated ("after") on their own sixth.
## Audit at dispatch (origin/main 3f857505, after PR #467 Ch IV
## seventh + #473 registration): module total 134 errands; the
## eight Rootside residents at seven asks, all thirteen plains
## neighbours (Briar, Mapkeeper, Envoy, Rowan, Owl Liaison,
## Automaton Watch, Sable, Aster the courier, Reed, Quill, Signal
## Reader, Waystation Automaton, Owl Signal Keeper) at exactly
## six. After this slice: 147 total, plains at seven each.
## Pairings repeat no earlier giver->target pairing, never
## self-target, visit each plains target once, and form two
## homecoming cycles (ten doors, then three). State lives only
## in flags.chests string keys (ch45_ ask/met/done); no
## save-format change, old saves load untouched, Chorlings free,
## fixed plains wind, nothing settles a mystery.
## Journal/chain registration is the coordinator's follow-up.
## Run: godot --headless --path . --script res://tools/ch5_plains_seventh_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const Depth = preload("res://scripts/ch4_ch5_depth.gd")
var checks := 0
var failures := 0

const PLAINS := ["plains-briar", "plains-mapkeeper", "plains-envoy",
	"plains-rowan", "plains-owl-liaison", "plains-automaton-watch",
	"plains-sable", "windgrass-courier", "windgrass-reed",
	"windgrass-quill", "windgrass-signal", "windgrass-waystation",
	"windgrass-owl-watch"]

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH5_PLAINS_SEVENTH_FAIL " + label)
		print("FAIL ", label)

func source_of(voice_id: String) -> String:
	for source in Depth.VOICE_BY_SOURCE:
		if Depth.VOICE_BY_SOURCE[source] == voice_id:
			return source
	return ""

func asks_of(giver: String) -> Array:
	var ids: Array = []
	for quest_id in Depth.QUESTS:
		if Depth.QUESTS[quest_id].giver == giver:
			ids.append(quest_id)
	return ids

func _initialize() -> void:
	# Counts before/after: 134 -> 147 total; plains 6 -> 7 each.
	check(Depth.QUESTS.size() == 147,
		"module total 147 (was 134), got %d" % Depth.QUESTS.size())
	var fresh: Array = []
	for quest_id in Depth.QUESTS:
		if quest_id.ends_with("_seventh") \
				and Depth.QUESTS[quest_id].giver in PLAINS:
			fresh.append(quest_id)
	check(fresh.size() == 13,
		"plains seventh round size 13, got %d" % fresh.size())
	# Rootside seventh round untouched: still eight.
	var rootside_seventh := 0
	for quest_id in Depth.QUESTS:
		if quest_id.ends_with("_seventh") \
				and str(Depth.QUESTS[quest_id].giver).begins_with("underroot-"):
			rootside_seventh += 1
	check(rootside_seventh == 8,
		"rootside seventh still 8, got %d" % rootside_seventh)
	for giver in PLAINS:
		check(asks_of(giver).size() == 7,
			"plains giver now gives seven (was six): " + giver)
	# Pairing audit vs every earlier round.
	var used := {}
	for quest_id in Depth.QUESTS:
		if not quest_id in fresh:
			var quest: Dictionary = Depth.QUESTS[quest_id]
			used[str(quest.giver) + ">" + str(quest.target)] = true
	var givers := {}
	var targets := {}
	for quest_id in fresh:
		var quest: Dictionary = Depth.QUESTS[quest_id]
		var pair := str(quest.giver) + ">" + str(quest.target)
		check(not used.has(pair), "pairing new: " + pair)
		check(quest.giver != quest.target,
			"giver != target: " + quest_id)
		check(quest.target in PLAINS,
			"target is a plains door: " + quest_id)
		check(not givers.has(quest.giver),
			"one seventh per giver: " + quest_id)
		givers[quest.giver] = true
		check(not targets.has(quest.target),
			"target visited once: " + str(quest.target))
		targets[quest.target] = true
		check(str(quest.after).ends_with("_sixth")
			and Depth.QUESTS.has(str(quest.after))
			and str(Depth.QUESTS[str(quest.after)].giver)
				== str(quest.giver),
			"after is giver's own sixth: " + quest_id)
		for field in ["name", "ask", "remind", "target_line", "done"]:
			check(str(quest[field]).length() > 20,
				"%s authored: %s" % [field, quest_id])
		var blob := (str(quest.ask) + str(quest.remind)
			+ str(quest.target_line) + str(quest.done)).to_lower()
		for banned in ["cage", "caged", "captured", "owned",
				"listener", "bell maker", "who built", "xii",
				"crack", "sender", "wall builder",
				"chorling origin", "energy source"]:
			check(not blob.contains(banned),
				"no banned content %s: %s" % [banned, quest_id])
		var done_tail := str(quest.done).to_lower()
		check(done_tail.contains("light") or done_tail.contains("lamp")
			or done_tail.contains("lantern")
			or done_tail.contains("warm"),
			"ends on light: " + quest_id)
		check(Items.ITEMS.has(quest.material)
			and not quest.material in Items.STORY_ITEMS
			and int(quest.count) > 0 and int(quest.coins) > 0,
			"reward real and positive: " + quest_id)
	check(givers.size() == 13 and targets.size() == 13,
		"all 13 give and receive once")
	# Full converse flow per seventh errand.
	for quest_id in fresh:
		var quest: Dictionary = Depth.QUESTS[quest_id]
		var giver_source := source_of(str(quest.giver))
		var target_source := source_of(str(quest.target))
		check(giver_source != "" and target_source != "",
			"sources resolve: " + quest_id)
		var flags := {"chests": [],
			"testimonies": [quest.giver, quest.target],
			"bag": {}, "coins": 40}
		check(Depth.state(flags, quest_id) == "locked",
			"locked before sixth: " + quest_id)
		for prior_id in asks_of(str(quest.giver)):
			if prior_id != quest_id:
				flags.chests.append(Depth.done_key(prior_id))
		check(Depth.state(flags, quest_id) == "offer",
			"offers after sixth: " + quest_id)
		check(Depth.quest_of_giver(flags, str(quest.giver))
			== quest_id,
			"seventh is giver's current errand: " + quest_id)
		var accept: Dictionary = Depth.converse(flags, giver_source)
		check(accept.changed
			and str(accept.line).contains(str(quest.name))
			and Depth.state(flags, quest_id) == "seeking",
			"accept names errand: " + quest_id)
		check(Depth.ask_key(quest_id) in flags.chests,
			"ask key recorded: " + quest_id)
		var remind: Dictionary = Depth.converse(flags, giver_source)
		check(not remind.changed
			and str(remind.line).contains(str(quest.remind)),
			"remind without state change: " + quest_id)
		var met: Dictionary = Depth.converse(flags, target_source)
		check(met.changed
			and str(met.line).contains(str(quest.target_line))
			and Depth.state(flags, quest_id) == "ready",
			"target reply, ready: " + quest_id)
		# Save-rollback: completing pays exactly once, a repeat
		# talk pays nothing, replaying the snapshot pays once.
		var snapshot: Dictionary = flags.duplicate(true)
		var coins_before: int = flags.coins
		var done: Dictionary = Depth.converse(flags, giver_source)
		check(done.changed
			and Depth.state(flags, quest_id) == "complete"
			and flags.coins == coins_before + int(quest.coins),
			"complete pays once: " + quest_id)
		check(int(flags.bag.get(quest.material, 0))
			>= int(quest.count),
			"material granted: " + quest_id)
		var settled: Dictionary = Depth.converse(flags, giver_source)
		check(not settled.changed
			and flags.coins == coins_before + int(quest.coins),
			"no double reward: " + quest_id)
		var rolled: Dictionary = snapshot
		Depth.converse(rolled, giver_source)
		check(Depth.state(rolled, quest_id) == "complete"
			and rolled.coins == coins_before + int(quest.coins),
			"rollback replay pays once: " + quest_id)
		check(flags.keys().size() == 4,
			"no new save fields: " + quest_id)
		for key in flags.chests:
			check(typeof(key) == TYPE_STRING
				and str(key).begins_with("ch45_"),
				"ch45_ chest key: " + str(key))
	# Seventh opens on a later talk, not the sixth-completing one.
	var first_id := "briar_onward_waystation_seventh"
	var sixth_id := str(Depth.QUESTS[first_id].after)
	var flags2 := {"chests": [], "bag": {}, "coins": 0,
		"testimonies": ["plains-briar", "windgrass-waystation"]}
	for prior_id in asks_of("plains-briar"):
		if prior_id != first_id and prior_id != sixth_id:
			flags2.chests.append(Depth.done_key(prior_id))
	flags2.chests.append(Depth.ask_key(sixth_id))
	flags2.chests.append(Depth.met_key(sixth_id))
	Depth.converse(flags2, "briar")
	check(Depth.state(flags2, sixth_id) == "complete"
		and Depth.state(flags2, first_id) == "offer",
		"sixth-completing talk does not accept seventh")
	Depth.converse(flags2, "briar")
	check(Depth.state(flags2, first_id) == "seeking",
		"next talk offers seventh")
	check(Depth.state({"chests": [], "testimonies": []},
		"no_such_quest") == "", "unknown quest state empty")
	check(not Depth.converse({}, "briar").changed,
		"malformed flags no-op")
	print("CH5_PLAINS_SEVENTH_ASKS_SMOKE checks=%d failures=%d"
		% [checks, failures])
	quit(1 if failures > 0 else 0)
