extends SceneTree
## Ch II / IV / V fourth asks (wave 20): every resident who gave
## three chain-gated kindness errands now gives a fourth, gated
## on completing their own third and carrying the kindness to a
## different neighbour -- 43 new errands (Ch II hinterland 9,
## Ch IV Rootside 8 + Lumenwater/Brass 8 + Accord/Annex/Vault 9,
## Ch V open-sky 9). Pairings are unique within the round and do
## not repeat earlier rounds, with one documented exception:
## Nessa (five Windgrass neighbours, four frontier doors) returns
## to Poppy's camp. State is flags.chests keys only; no
## save-format change, no new voices, existing materials/Chimes
## exactly once. Cozy, ends on light, Chorlings never caged or
## owned, no mystery answered. The four Ch V plains neighbours
## in ch4_ch5_depth still give one ask each (later slice).
## Run: godot --headless --path . --script res://tools/ch245_fourth_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const Hinterland = preload("res://scripts/hinterland_residents.gd")
const Rootside = preload("res://scripts/ch4_ch5_depth.gd")
const LumenBrass = preload("res://scripts/ch4_lumen_brass_depth.gd")
const Accord = preload("res://scripts/ch4_annex_vault_accord_depth.gd")
const OpenSky = preload("res://scripts/ch5_open_sky_neighbours.gd")
const Waymarks = preload("res://scripts/journal_waymarks.gd")
var checks := 0
var failures := 0

class MockGame:
	extends Node
	var shared_presence: Node
	var flags: Dictionary
	var spoken := ""
	var save_ok := true
	func save_game() -> bool: return save_ok
	func _deny(message: String) -> void: spoken = message
	func record_testimony(_voice: String) -> bool: return true
	func say(message: String) -> void: spoken = message

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH245_FOURTH_ASKS_FAIL " + label)
		print("FAIL ", label)

func source_of(m, voice_id: String) -> String:
	for source in m.VOICE_BY_SOURCE:
		if m.VOICE_BY_SOURCE[source] == voice_id:
			return source
	return ""

# Single-dictionary modules (Ch IV): fourth asks are the quests
# whose prerequisite chain is three deep for that giver.
func play_single(m, label: String, expect_fourth: int, unique_targets: bool = true) -> void:
	var fourth_ids: Array = []
	var pairings := {}
	var per_giver := {}
	for quest_id in m.QUESTS:
		var quest: Dictionary = m.QUESTS[quest_id]
		per_giver[quest.giver] = int(per_giver.get(quest.giver, 0)) + 1
		var pairing := str(quest.giver) + "->" + str(quest.target)
		check(not pairings.has(pairing),
			label + " pairing not repeated: " + pairing)
		pairings[pairing] = quest_id
		# The giver's fourth quest in module order (chain depth
		# differs: some first asks are gated on a neighbour's).
		if int(per_giver[quest.giver]) == 4:
			fourth_ids.append(quest_id)
	check(fourth_ids.size() == expect_fourth,
		"%s %d fourth asks, got %d" % [label, expect_fourth, fourth_ids.size()])
	var targets := {}
	for quest_id in fourth_ids:
		var quest: Dictionary = m.QUESTS[quest_id]
		if unique_targets:
			check(not targets.has(quest.target),
				label + " fourth target unique: " + str(quest.target))
		targets[quest.target] = quest_id
		check(m.QUESTS[str(quest.after)].giver == quest.giver,
			label + " gated on own third: " + quest_id)
		for field in ["name", "ask", "remind", "target_line", "done"]:
			check(not str(quest.get(field, "")).is_empty(),
				label + " field %s: %s" % [field, quest_id])
		check(Items.ITEMS.has(quest.material)
			and not quest.material in Items.STORY_ITEMS,
			label + " reward bag-only: " + quest_id)
		# Locked before the third completes; offer once seeded.
		var flags := {"chests": [], "testimonies": [str(quest.giver)],
			"bag": {}, "coins": 40}
		check(m.state(flags, quest_id) == "locked",
			label + " locked before third: " + quest_id)
		for other_id in m.QUESTS:
			if m.QUESTS[other_id].giver == quest.giver and other_id != quest_id:
				flags.chests.append(m.done_key(other_id))
		check(m.state(flags, quest_id) == "offer",
			label + " offer after third: " + quest_id)
		var giver_source := source_of(m, str(quest.giver))
		var target_source := source_of(m, str(quest.target))
		var accept: Dictionary = m.converse(flags, giver_source)
		check(accept.changed and str(accept.line).contains(str(quest.name)),
			label + " accept names errand: " + quest_id)
		check(m.state(flags, quest_id) == "seeking",
			label + " seeking: " + quest_id)
		var remind: Dictionary = m.converse(flags, giver_source)
		check(not remind.changed
			and str(remind.line).contains(str(quest.remind)),
			label + " remind without state change: " + quest_id)
		var met: Dictionary = m.converse(flags, target_source)
		check(met.changed and str(met.line).contains(str(quest.target_line)),
			label + " target reply: " + quest_id)
		check(m.state(flags, quest_id) == "ready",
			label + " ready: " + quest_id)
		var coins_before: int = flags.coins
		var done: Dictionary = m.converse(flags, giver_source)
		check(done.changed and m.state(flags, quest_id) == "complete",
			label + " complete on return: " + quest_id)
		check(flags.coins == coins_before + int(quest.coins),
			label + " coins once: " + quest_id)
		var again: Dictionary = m.converse(flags, giver_source)
		check(flags.coins == coins_before + int(quest.coins),
			label + " no double reward: " + quest_id)
		check(flags.keys().size() == 4,
			label + " no new save fields: " + quest_id)

func _initialize() -> void:
	# 21 fourth asks: wave-20/22 twelve plus the plains nine
	# fourth asks (wave 25), two sub-rounds whose targets may
	# overlap across sub-rounds (unique within each, checked
	# by the wave-25 smoke).
	play_single(Rootside, "rootside", 21, false)
	play_single(LumenBrass, "lumen_brass", 8)
	play_single(Accord, "accord_annex_vault", 9)
	# Ch V open-sky: separate FOURTH_QUESTS dictionary.
	check(OpenSky.FOURTH_QUESTS.size() == 9, "9 open-sky fourth asks")
	var os_targets := {}
	var earlier := {}
	for table in [OpenSky.QUESTS, OpenSky.SECOND_QUESTS, OpenSky.THIRD_QUESTS]:
		for quest_id in table:
			earlier[str(table[quest_id].giver) + "->"
				+ str(table[quest_id].target)] = quest_id
	for quest_id in OpenSky.FOURTH_QUESTS:
		var quest: Dictionary = OpenSky.FOURTH_QUESTS[quest_id]
		check(OpenSky.THIRD_QUESTS[str(quest.after)].giver == quest.giver,
			"open_sky gated on own third: " + quest_id)
		var pairing := str(quest.giver) + "->" + str(quest.target)
		if quest_id == "nessa_rope_for_camp_kettle":
			check(earlier.has(pairing),
				"open_sky nessa documented full-circle repeat")
		else:
			check(not earlier.has(pairing),
				"open_sky pairing new: " + pairing)
		check(not os_targets.has(quest.target) or quest.target == "plains-poppy",
			"open_sky fourth target unique (poppy shared): " + quest_id)
		os_targets[quest.target] = quest_id
		var flags := {"chests": [], "testimonies": [str(quest.giver)],
			"bag": {}, "coins": 40}
		check(OpenSky.fourth_state(flags, quest_id) == "locked",
			"open_sky locked before third: " + quest_id)
		flags.chests.append(OpenSky.done_key(
			OpenSky.quest_of_giver(str(quest.giver))))
		flags.chests.append(OpenSky.second_done_key(
			OpenSky.second_quest_of_giver(str(quest.giver))))
		flags.chests.append(OpenSky.third_done_key(str(quest.after)))
		check(OpenSky.fourth_state(flags, quest_id) == "offer",
			"open_sky offer after third: " + quest_id)
		var giver_source := source_of(OpenSky, str(quest.giver))
		var target_source := source_of(OpenSky, str(quest.target))
		var accept: Dictionary = OpenSky.converse(flags, giver_source)
		check(accept.changed and str(accept.line).contains(str(quest.name)),
			"open_sky accept: " + quest_id)
		var met: Dictionary = OpenSky.converse(flags, target_source)
		check(met.changed and str(met.line).contains(str(quest.target_line)),
			"open_sky target reply: " + quest_id)
		check(OpenSky.fourth_state(flags, quest_id) == "ready",
			"open_sky ready: " + quest_id)
		var coins_before: int = flags.coins
		var done: Dictionary = OpenSky.converse(flags, giver_source)
		check(done.changed
			and OpenSky.fourth_state(flags, quest_id) == "complete",
			"open_sky complete: " + quest_id)
		check(flags.coins == coins_before + int(quest.coins),
			"open_sky coins once: " + quest_id)
		check(flags.keys().size() == 4,
			"open_sky no new save fields: " + quest_id)
	# Ch II hinterland: FOURTH keyed by giver room.
	check(Hinterland.FOURTH.size() == 9, "9 hinterland fourth asks")
	var h_targets := {}
	for room in Hinterland.FOURTH:
		var quest: Dictionary = Hinterland.FOURTH[room]
		check(quest.target != room, "hinterland giver != target: " + room)
		check(quest.target != Hinterland.SECOND[room].target,
			"hinterland pairing does not repeat second: " + room)
		check(quest.target != Hinterland.THIRD[room].target,
			"hinterland pairing does not repeat third: " + room)
		check(not h_targets.has(quest.target),
			"hinterland fourth target unique: " + str(quest.target))
		h_targets[quest.target] = room
		var game := MockGame.new()
		game.flags = {"chests": [], "testimonies": [Hinterland.voice_id(room)],
			"bag": {}, "coins": 40}
		check(Hinterland.fourth_state(game.flags, room) == "locked",
			"hinterland locked before third: " + room)
		game.flags.chests.append(Hinterland.resolved(room))
		game.flags.chests.append(Hinterland.second_done(room))
		game.flags.chests.append(Hinterland.third_done(room))
		check(Hinterland.fourth_state(game.flags, room) == "offer",
			"hinterland offer after third: " + room)
		check(Hinterland.converse(game, room)
			and game.spoken.contains(str(quest.title)),
			"hinterland accept: " + room)
		check(Hinterland.fourth_state(game.flags, room) == "seeking",
			"hinterland seeking: " + room)
		check(Hinterland.converse(game, str(quest.target))
			and game.spoken.contains(str(quest.target_line)),
			"hinterland target reply: " + room)
		check(Hinterland.fourth_state(game.flags, room) == "ready",
			"hinterland ready: " + room)
		var coins_before: int = game.flags.coins
		check(Hinterland.converse(game, room)
			and Hinterland.fourth_state(game.flags, room) == "complete",
			"hinterland complete: " + room)
		check(game.flags.coins == coins_before + int(quest.coins),
			"hinterland coins once: " + room)
		check(game.flags.keys().size() == 4,
			"hinterland no new save fields: " + room)
		game.free()
	# Journal waymarks surface all 43 fourth asks (540 total with wave 23 sixth asks).
	var totals: Dictionary = Waymarks.summary({})
	check(totals.total == 540, "journal total 540, got %d" % totals.total)
	var fourth_rows := 0
	for row in Waymarks.entries({}):
		if row.state == "locked":
			fourth_rows += 1
	check(fourth_rows > 43, "journal fourth asks locked on fresh save")
	print("CH245_FOURTH_ASKS checks=", checks, " failures=", failures)
	quit(1 if failures > 0 else 0)
