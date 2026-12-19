extends SceneTree
## Cross-chapter chain integrity (QA, Ember cover): the Ch II
## hinterland residents plus the five resident-depth errand
## modules -- Ch III Lebellia wards, Ch IV
## Lumenwater/Brass, Ch IV Accord/Annex/Vault, Ch IV/V refuge +
## plains (ch4_ch5_depth) and Ch V Open Sky neighbours -- each
## have a per-module smoke that plays that module alone on fresh
## flags. Nobody checked the modules against each other, or on
## one shared save, which is how a real campaign meets them:
##
## - quest ids unique across all five modules and Items.QUESTS
##   (a collision would alias journal/save state across chapters);
## - resident voice wiring disjoint across modules and every
##   wired voice real in Lore.VOICES (two modules claiming one
##   voice would double-record testimony / shadow errands);
## - flags.chests state keys disjoint across modules;
## - every "after" chain prerequisite exists in its own module,
##   is personal (the giver's own first errand, or the errand
##   that first brought the player to the giver), and the chain
##   graph is acyclic -- no orphan or circular gating;
## - giver/target are wired residents of the same module with a
##   real voice, rewards are real non-story materials (so a
##   reward can never mint a new top-level save field);
## - behaviourally: all errands play to completion through the
##   real converse() on ONE shared flags dict, in forward and
##   reverse module order, each conversation advancing exactly
##   the one errand it should (plus chain unlocks it causes),
##   rewards paid exactly once, and a post-completion round of
##   talks changing nothing. Reverse order matters: modules
##   whose quest_of_giver() takes no flags return a giver's
##   first errand forever, so a second ask added there would
##   be silently unreachable -- this playthrough is the guard.
##
## Hinterland pattern differs and is checked as it is, not forced
## into the Ch III-V shape: first errands offer before testimony
## and complete by reading a record place (remember()), testimony
## is heard after the first errand, and the second ask (#354) is
## gated on that first errand plus testimony, keyed ch2hr_ by
## giver room. Its converse() takes the game node, so the shared
## save is driven through a mock game wrapping the same flags
## dict. The second-ask ring is a visiting permutation, not a
## gating cycle: each second ask gates only on its own giver.
##
## Tools-only; no save-format change, no mystery answered.
## Run: godot --headless --path . --script res://tools/ch345_chain_integrity_smoke.gd
const Lore = preload("res://scripts/lore.gd")
const Items = preload("res://scripts/items.gd")
const Hinterland = preload("res://scripts/hinterland_residents.gd")
const HinterlandSites = preload("res://scripts/hinterland_sites.gd")

# Mock game for hinterland converse(game, room): wraps the very
# flags dict the Ch III-V modules play on, so one shared save is
# exercised across all chapters. Solo (no shared presence).
class HinterlandGame:
	extends Node
	var shared_presence: Node
	var flags: Dictionary
	var spoken := ""
	func save_game() -> bool: return true
	func _deny(message: String) -> bool: spoken = message; return false
	func say(message: String) -> void: spoken = message
	func record_testimony(id: String) -> bool:
		if id in flags.testimonies: return false
		flags.testimonies.append(id); return true
# [label, module, quest floor at 2026-12-19, resident floor]
const MODULES := [
	["ch3-wards", preload("res://scripts/ch3_lebellia_depth.gd"), 24, 12],
	["ch4-lumen-brass", preload("res://scripts/ch4_lumen_brass_depth.gd"), 16, 8],
	["ch4-accord-annex-vault", preload("res://scripts/ch4_annex_vault_accord_depth.gd"), 18, 9],
	["ch45-refuge-plains", preload("res://scripts/ch4_ch5_depth.gd"), 28, 21],
	["ch5-open-sky", preload("res://scripts/ch5_open_sky_neighbours.gd"), 18, 9],
]
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH345_CHAIN_FAIL " + label)
		print("FAIL ", label)

func source_of(m, voice_id: String) -> String:
	for source in m.VOICE_BY_SOURCE:
		if m.VOICE_BY_SOURCE[source] == voice_id:
			return source
	return ""

# Ch V neighbours keep second asks in a separate SECOND_QUESTS
# table with second_state()/ask2 keys (#357), unlike the single
# QUESTS-with-after pattern of Ch III/IV. These accessors unify
# both patterns so neither can drift out of cross-chapter cover.
func second_quests(m) -> Dictionary:
	var v = m.get("SECOND_QUESTS")
	return v if v is Dictionary else {}

func all_quests(m) -> Dictionary:
	var merged: Dictionary = m.QUESTS.duplicate()
	for quest_id in second_quests(m):
		merged[quest_id] = second_quests(m)[quest_id]
	return merged

func state_of(m, flags: Dictionary, quest_id: String) -> String:
	if second_quests(m).has(quest_id):
		return m.second_state(flags, quest_id)
	return m.state(flags, quest_id)

func keys_of(m, quest_id: String) -> Array:
	if second_quests(m).has(quest_id):
		return [m.second_ask_key(quest_id), m.second_met_key(quest_id),
			m.second_done_key(quest_id)]
	return [m.ask_key(quest_id), m.met_key(quest_id), m.done_key(quest_id)]

func hinterland_state(flags: Dictionary, quest_id: String) -> String:
	var room := quest_id.split(":")[1]
	if quest_id.begins_with("first:"):
		return Hinterland.state(flags, room)
	if quest_id.begins_with("third:"):
		return Hinterland.third_state(flags, room)
	return Hinterland.second_state(flags, room)

func snapshot(flags: Dictionary) -> Dictionary:
	var states := {}
	for room in Hinterland.RESIDENTS:
		states["ch2-hinterland:first:" + room] = Hinterland.state(flags, room)
		states["ch2-hinterland:second:" + room] = \
			Hinterland.second_state(flags, room)
		states["ch2-hinterland:third:" + room] = \
			Hinterland.third_state(flags, room)
	for entry in MODULES:
		for quest_id in all_quests(entry[1]):
			states[entry[0] + ":" + quest_id] = state_of(entry[1], flags, quest_id)
	return states

# One conversation that should advance exactly played quest
# from_state -> to_state. The only other permitted transitions
# are chain unlocks (locked -> offer) of errands gated on the
# played errand completing. Anything else is cross-talk: a talk
# pressing a second errand on the player, or state leaking
# between chapters sharing one save.
func assert_transition(before: Dictionary, after: Dictionary,
		played_key: String, from_state: String, to_state: String) -> void:
	check(before.get(played_key, "") == from_state
		and after.get(played_key, "") == to_state,
		"transition %s %s->%s, got %s->%s" % [played_key, from_state,
			to_state, before.get(played_key, "?"), after.get(played_key, "?")])
	for key in before:
		if key == played_key or before[key] == after[key]:
			continue
		var unlock: bool = before[key] == "locked" and after[key] == "offer" \
			and to_state == "complete"
		check(unlock, "no cross-talk on %s talk: %s %s->%s" % [
			played_key, key, before[key], after[key]])

func talk(flags: Dictionary, m, source: String, played_key: String,
		from_state: String, to_state: String) -> Dictionary:
	var before := snapshot(flags)
	var result: Dictionary = m.converse(flags, source)
	assert_transition(before, snapshot(flags), played_key, from_state, to_state)
	return result

# One hinterland conversation (or record read) on the shared save,
# held to the same exactly-one-transition rule. The testimony talk
# is played as second: locked->offer; a first completion unlocks
# nothing else, since its second ask still needs testimony.
func talk_hinterland(game: HinterlandGame, room: String, played_key: String,
		from_state: String, to_state: String) -> void:
	var before := snapshot(game.flags)
	check(Hinterland.converse(game, room), "hinterland converse handles " + room)
	assert_transition(before, snapshot(game.flags), played_key,
		from_state, to_state)

func read_record(game: HinterlandGame, target: String, played_key: String) -> void:
	var before := snapshot(game.flags)
	check(Hinterland.remember(game, target), "record read lands: " + target)
	assert_transition(before, snapshot(game.flags), played_key,
		"seeking", "ready")

func structural() -> void:
	var quest_owner := {}
	var voice_owner := {}
	var key_owner := {}
	var prefixes := {}
	var total_quests := 0
	var total_residents := 0
	for entry in MODULES:
		var label: String = entry[0]
		var m = entry[1]
		check(all_quests(m).size() >= entry[2],
			"%s quest floor %d, got %d" % [label, entry[2], all_quests(m).size()])
		check(all_quests(m).size() == m.QUESTS.size() + second_quests(m).size(),
			label + " first/second quest ids disjoint")
		check(m.VOICE_BY_SOURCE.size() >= entry[3],
			"%s resident floor %d, got %d" % [label, entry[3],
				m.VOICE_BY_SOURCE.size()])
		total_quests += all_quests(m).size()
		total_residents += m.VOICE_BY_SOURCE.size()
		var prefix: String = m.ask_key("").trim_suffix("ask_")
		check(not prefixes.has(prefix),
			"chest-key prefix disjoint: " + label + " " + prefix)
		prefixes[prefix] = label
		for source in m.VOICE_BY_SOURCE:
			var voice: String = m.VOICE_BY_SOURCE[source]
			check(Lore.VOICES.has(voice),
				"wired voice real: %s %s -> %s" % [label, source, voice])
			check(not voice_owner.has(voice),
				"voice wired by one module only: %s (%s vs %s)" % [
					voice, voice_owner.get(voice, "?"), label])
			voice_owner[voice] = label
		for quest_id in all_quests(m):
			var quest: Dictionary = all_quests(m)[quest_id]
			var at: String = label + ":" + quest_id
			check(not quest_owner.has(quest_id),
				"quest id unique across chapters: %s (%s vs %s)" % [
					quest_id, quest_owner.get(quest_id, "?"), label])
			quest_owner[quest_id] = label
			check(not Items.QUESTS.has(quest_id),
				"quest id disjoint from Items.QUESTS: " + at)
			for key in keys_of(m, quest_id):
				check(not key_owner.has(key),
					"chest key disjoint: %s (%s vs %s)" % [
						key, key_owner.get(key, "?"), label])
				key_owner[key] = label
			check(quest.giver != quest.target, "giver != target: " + at)
			for role in ["giver", "target"]:
				check(Lore.VOICES.has(quest[role]),
					"%s voice real: %s %s" % [role, at, quest[role]])
				check(source_of(m, str(quest[role])) != "",
					"%s is a wired resident of its module: %s %s" % [
						role, at, quest[role]])
			check(Items.ITEMS.has(quest.material)
				and not quest.material in Items.STORY_ITEMS
				and int(quest.count) > 0 and int(quest.coins) > 0,
				"reward real, bag-only, positive: " + at)
			for field in ["name", "ask", "remind", "target_line", "done"]:
				check(not str(quest.get(field, "")).is_empty(),
					"field present (%s): %s" % [field, at])
			# Chain gate: prerequisite in-module, personal, acyclic.
			var after := str(quest.get("after", ""))
			if after == "":
				continue
			check(after != quest_id and all_quests(m).has(after),
				"after prerequisite exists in-module: %s -> %s" % [at, after])
			if not all_quests(m).has(after):
				continue
			var pre: Dictionary = all_quests(m)[after]
			check(pre.giver == quest.giver or pre.target == quest.giver,
				"after is personal (own first / kindness received): "
				+ at + " -> " + after)
			var seen := {quest_id: true}
			var cur := after
			var acyclic := true
			while cur != "":
				if seen.has(cur):
					acyclic = false
					break
				seen[cur] = true
				cur = str(all_quests(m)[cur].get("after", ""))
			check(acyclic, "after chain acyclic: " + at)
	# Ch II hinterland: same disjointness ledger, adapted shape.
	check(Hinterland.RESIDENTS.size() >= 9, "hinterland resident floor 9")
	check(Hinterland.SECOND.size() == Hinterland.RESIDENTS.size(),
		"every hinterland resident has exactly one second ask")
	check(Hinterland.THIRD.size() == Hinterland.RESIDENTS.size(),
		"every hinterland resident has exactly one third ask")
	check(Hinterland.VOICES.size() == Hinterland.RESIDENTS.size(),
		"every hinterland resident has exactly one voice")
	for prefix in ["hinterland_", "ch2hr_"]:
		check(not prefixes.has(prefix),
			"chest-key prefix disjoint: ch2-hinterland " + prefix)
		prefixes[prefix] = "ch2-hinterland"
	var record_targets := {}
	var second_targets := {}
	var third_targets := {}
	for room in Hinterland.RESIDENTS:
		var first: Dictionary = Hinterland.RESIDENTS[room]
		var at: String = "ch2-hinterland:" + room
		total_quests += 3
		total_residents += 1
		for quest_id in [room, "hinterland_first_" + room,
				"hinterland_second_" + room,
				"hinterland_third_" + room]:
			check(not quest_owner.has(quest_id),
				"quest id unique across chapters: " + quest_id)
			check(not Items.QUESTS.has(quest_id),
				"quest id disjoint from Items.QUESTS: " + quest_id)
			quest_owner[quest_id] = "ch2-hinterland"
		var voice: String = Hinterland.voice_id(room)
		check(Lore.VOICES.has(voice), "wired voice real: " + at + " " + voice)
		check(not voice_owner.has(voice),
			"voice wired by one module only: " + voice)
		voice_owner[voice] = "ch2-hinterland"
		for key in [Hinterland.accepted(room), Hinterland.resolved(room),
				Hinterland.record(str(first.target)),
				Hinterland.second_ask(room), Hinterland.second_met(room),
				Hinterland.second_done(room), Hinterland.third_ask(room),
				Hinterland.third_met(room), Hinterland.third_done(room)]:
			check(not key_owner.has(key), "chest key disjoint: " + key)
			key_owner[key] = "ch2-hinterland"
		check(first.target != room, "first target != giver: " + at)
		check(HinterlandSites.SITES.has(first.target)
			or HinterlandSites.PASSAGES.has(first.target),
			"first record place real: %s -> %s" % [at, first.target])
		check(not record_targets.has(first.target),
			"record place read by one resident: " + str(first.target))
		record_targets[first.target] = room
		for field in ["name", "role", "art", "title", "ask", "done"]:
			check(not str(first.get(field, "")).is_empty(),
				"field present (%s): %s" % [field, at])
		check(Items.ITEMS.has(first.material)
			and not first.material in Items.STORY_ITEMS
			and int(first.count) > 0 and int(first.coins) > 0,
			"reward real, bag-only, positive: " + at + ":first")
		check(Hinterland.SECOND.has(room), "second ask exists: " + at)
		if not Hinterland.SECOND.has(room):
			continue
		var second: Dictionary = Hinterland.SECOND[room]
		check(Hinterland.RESIDENTS.has(second.target),
			"second target is a resident: " + at)
		check(second.target != room, "second giver != target: " + at)
		check(second.target != first.target,
			"second pairing does not repeat first: " + at)
		check(not second_targets.has(second.target),
			"second ring visits target once: " + str(second.target))
		second_targets[second.target] = room
		for field in ["title", "ask", "remind", "target_line", "done"]:
			check(not str(second.get(field, "")).is_empty(),
				"field present (%s): %s" % [field, at])
		check(Items.ITEMS.has(second.material)
			and not second.material in Items.STORY_ITEMS
			and int(second.count) > 0 and int(second.coins) > 0,
			"reward real, bag-only, positive: " + at + ":second")
		var fresh := {"chests": [], "testimonies": []}
		check(Hinterland.state(fresh, room) == "offer",
			"first offers before testimony: " + at)
		check(Hinterland.second_state(fresh, room) == "locked",
			"second locked on fresh save: " + at)
		var first_done := {"chests": [Hinterland.resolved(room)],
			"testimonies": []}
		check(Hinterland.second_state(first_done, room) == "locked",
			"second locked until testimony heard: " + at)
		first_done.testimonies.append(voice)
		check(Hinterland.second_state(first_done, room) == "offer",
			"second offers after first + testimony: " + at)
		check(Hinterland.third_state(first_done, room) == "locked",
			"third locked until second complete: " + at)
		check(Hinterland.THIRD.has(room), "third ask exists: " + at)
		if Hinterland.THIRD.has(room):
			var third: Dictionary = Hinterland.THIRD[room]
			check(Hinterland.RESIDENTS.has(third.target),
				"third target is a resident: " + at)
			check(third.target != room, "third giver != target: " + at)
			check(third.target != first.target,
				"third pairing does not repeat first: " + at)
			check(third.target != second.target,
				"third pairing does not repeat second: " + at)
			check(not third_targets.has(third.target),
				"third ring visits target once: " + str(third.target))
			third_targets[third.target] = room
			for field in ["title", "ask", "remind", "target_line", "done"]:
				check(not str(third.get(field, "")).is_empty(),
					"field present (%s): %s" % [field, at])
			check(Items.ITEMS.has(third.material)
				and not third.material in Items.STORY_ITEMS
				and int(third.count) > 0 and int(third.coins) > 0,
				"reward real, bag-only, positive: " + at + ":third")
			var second_done := {"chests": [Hinterland.resolved(room),
				Hinterland.second_done(room)], "testimonies": [voice]}
			check(Hinterland.third_state(second_done, room) == "offer",
				"third offers after second complete: " + at)
	check(second_targets.size() == Hinterland.RESIDENTS.size(),
		"second ring covers every resident")
	check(third_targets.size() == Hinterland.RESIDENTS.size(),
		"third ring covers every resident")
	check(Hinterland.state({"chests": []}, "no_such_room") == ""
		and Hinterland.second_state({"chests": []}, "no_such_room") == ""
		and Hinterland.third_state({"chests": []}, "no_such_room") == "",
		"unknown hinterland room fails closed")
	check(total_quests >= 122,
		"errands across chapters >= 122, got %d" % total_quests)
	check(total_residents >= 68,
		"wired residents across chapters >= 68, got %d" % total_residents)
	# Items.QUESTS chain references resolve and cannot cycle, so
	# the board-quest graph the depth errands share ids-space
	# with is itself sound.
	for quest_id in Items.QUESTS:
		var seen := {quest_id: true}
		var stack: Array = Items.QUESTS[quest_id].get("after", []).duplicate()
		var sound := true
		while not stack.is_empty():
			var cur: String = stack.pop_back()
			if not Items.QUESTS.has(cur):
				sound = false
				break
			if seen.has(cur):
				continue
			seen[cur] = true
			stack.append_array(Items.QUESTS[cur].get("after", []))
		check(sound, "Items.QUESTS after refs resolve: " + quest_id)

func playthrough(reverse: bool) -> void:
	var order_label := "reverse" if reverse else "forward"
	var flags := {"chests": [], "testimonies": ["bramble"],
		"bag": {}, "coins": 40}
	var save_keys := flags.keys()
	var game := HinterlandGame.new()
	game.flags = flags
	check(is_same(game.flags, flags),
		order_label + " hinterland mock wraps the shared save")
	# Before any testimony, every Ch III-V errand is locked: the
	# after-gate fails closed on a fresh/old save. Hinterland
	# first errands offer instead (testimony follows them), while
	# their second asks stay locked.
	for room in Hinterland.RESIDENTS:
		check(Hinterland.state(flags, room) == "offer",
			"%s hinterland first offers: %s" % [order_label, room])
		check(Hinterland.second_state(flags, room) == "locked",
			"%s hinterland second locked: %s" % [order_label, room])
		check(Hinterland.third_state(flags, room) == "locked",
			"%s hinterland third locked: %s" % [order_label, room])
	for entry in MODULES:
		for quest_id in all_quests(entry[1]):
			check(state_of(entry[1], flags, quest_id) == "locked",
				"%s locked before testimony: %s:%s" % [
					order_label, entry[0], quest_id])
	# First talks record each resident's testimony exactly once
	# and accept no errand as a side effect.
	for entry in MODULES:
		for source in entry[1].VOICE_BY_SOURCE:
			var talk_result: Dictionary = entry[1].converse(flags, source)
			check(talk_result.testimony,
				"%s testimony recorded: %s %s" % [order_label, entry[0], source])
	check(flags.chests.is_empty(),
		order_label + " testimony talks accept no errand")
	var resident_total := 0
	for entry in MODULES:
		resident_total += entry[1].VOICE_BY_SOURCE.size()
	check(flags.testimonies.size() == resident_total + 1,
		"%s testimonies = residents + prior, got %d" % [
			order_label, flags.testimonies.size()])
	# With testimonies in, ungated errands offer and chain-gated
	# errands stay locked until their prerequisite completes.
	var refs: Array = []
	for room in Hinterland.RESIDENTS:
		refs.append(["ch2-hinterland", Hinterland, "first:" + room])
		refs.append(["ch2-hinterland", Hinterland, "second:" + room])
		refs.append(["ch2-hinterland", Hinterland, "third:" + room])
	for entry in MODULES:
		for quest_id in all_quests(entry[1]):
			refs.append([entry[0], entry[1], quest_id])
			var gated := str(all_quests(entry[1])[quest_id].get("after", "")) != ""
			check(state_of(entry[1], flags, quest_id)
				== ("locked" if gated else "offer"),
				"%s initial gate: %s:%s" % [order_label, entry[0], quest_id])
	if reverse:
		refs.reverse()
	# Play every errand end to end on this one save, always
	# taking the first offer in scan order. No progress in a
	# full pass means an orphan/circular/shadowed errand.
	var remaining := refs.size()
	var expected_coins := 40
	var expected_bag := {}
	var guard := 0
	while remaining > 0 and guard <= refs.size() + 1:
		guard += 1
		var progressed := false
		for ref in refs:
			var m = ref[1]
			var quest_id: String = ref[2]
			if ref[0] == "ch2-hinterland":
				if hinterland_state(flags, quest_id) != "offer":
					continue
				var room: String = quest_id.split(":")[1]
				var hkey: String = ref[0] + ":" + quest_id
				var hquest: Dictionary = Hinterland.RESIDENTS[room] \
					if quest_id.begins_with("first:") \
					else Hinterland.THIRD[room] \
					if quest_id.begins_with("third:") \
					else Hinterland.SECOND[room]
				talk_hinterland(game, room, hkey, "offer", "seeking")
				if quest_id.begins_with("first:"):
					read_record(game, str(hquest.target), hkey)
				else:
					talk_hinterland(game, str(hquest.target), hkey,
						"seeking", "ready")
				var hcoins: int = flags.coins
				var hbag: int = int(flags.bag.get(hquest.material, 0))
				talk_hinterland(game, room, hkey, "ready", "complete")
				check(flags.coins == hcoins + int(hquest.coins),
					"%s coins paid once: %s" % [order_label, hkey])
				check(int(flags.bag.get(hquest.material, 0))
					== hbag + int(hquest.count),
					"%s material paid once: %s" % [order_label, hkey])
				expected_coins += int(hquest.coins)
				expected_bag[hquest.material] = int(
					expected_bag.get(hquest.material, 0)) + int(hquest.count)
				if quest_id.begins_with("first:"):
					# Testimony talk unlocks exactly the second ask.
					talk_hinterland(game, room,
						"ch2-hinterland:second:" + room, "locked", "offer")
					check(Hinterland.voice_id(room) in flags.testimonies,
						"%s hinterland testimony heard: %s" % [
							order_label, room])
				remaining -= 1
				progressed = true
				continue
			if state_of(m, flags, quest_id) != "offer":
				continue
			var quest: Dictionary = all_quests(m)[quest_id]
			var key: String = ref[0] + ":" + quest_id
			talk(flags, m, source_of(m, str(quest.giver)), key,
				"offer", "seeking")
			talk(flags, m, source_of(m, str(quest.target)), key,
				"seeking", "ready")
			var coins_before: int = flags.coins
			var bag_before: int = int(flags.bag.get(quest.material, 0))
			talk(flags, m, source_of(m, str(quest.giver)), key,
				"ready", "complete")
			check(flags.coins == coins_before + int(quest.coins),
				"%s coins paid once: %s" % [order_label, key])
			check(int(flags.bag.get(quest.material, 0))
				== bag_before + int(quest.count),
				"%s material paid once: %s" % [order_label, key])
			expected_coins += int(quest.coins)
			expected_bag[quest.material] = int(
				expected_bag.get(quest.material, 0)) + int(quest.count)
			remaining -= 1
			progressed = true
		if not progressed:
			break
	check(remaining == 0,
		"%s all errands completable on one save, %d stuck" % [
			order_label, remaining])
	for ref in refs:
		var end_state: String = hinterland_state(flags, ref[2]) \
			if ref[0] == "ch2-hinterland" else state_of(ref[1], flags, ref[2])
		check(end_state == "complete",
			"%s complete at end: %s:%s" % [order_label, ref[0], ref[2]])
	check(flags.testimonies.size()
		== resident_total + Hinterland.RESIDENTS.size() + 1,
		"%s testimonies = all residents + prior, got %d" % [
			order_label, flags.testimonies.size()])
	for room in Hinterland.RESIDENTS:
		check(flags.testimonies.count(Hinterland.voice_id(room)) == 1,
			"%s hinterland testimony exactly once: %s" % [order_label, room])
	# Save shape: same top-level keys, errand state only in the
	# modules' chest keys, each exactly once, prior testimony kept.
	check(flags.keys() == save_keys, order_label + " no new save fields")
	check(flags.chests.size() == refs.size() * 3,
		"%s chest keys = 3 per errand, got %d" % [
			order_label, flags.chests.size()])
	var seen_keys := {}
	for key in flags.chests:
		check(not seen_keys.has(key),
			order_label + " chest key written once: " + str(key))
		seen_keys[key] = true
	check("bramble" in flags.testimonies,
		order_label + " prior testimony preserved")
	check(flags.coins == expected_coins and flags.bag == expected_bag,
		order_label + " reward totals exact")
	# A final round of talks with everyone changes nothing:
	# no double reward, no re-recorded testimony, in any chapter.
	for entry in MODULES:
		for source in entry[1].VOICE_BY_SOURCE:
			var talk_result: Dictionary = entry[1].converse(flags, source)
			check(not talk_result.changed and not talk_result.testimony,
				"%s post-complete talk is a no-op: %s %s" % [
					order_label, entry[0], source])
	for room in Hinterland.RESIDENTS:
		var before := snapshot(flags)
		var chests_before: int = flags.chests.size()
		check(Hinterland.converse(game, room),
			"%s hinterland post-complete talk handled: %s" % [
				order_label, room])
		check(snapshot(flags) == before and flags.chests.size() == chests_before,
			"%s hinterland post-complete talk is a no-op: %s" % [
				order_label, room])
	check(flags.coins == expected_coins and flags.bag == expected_bag,
		order_label + " no double reward after completion")
	game.free()

# Ordering edges the atomic playthrough cannot reach: a record
# read before its errand is accepted, and a seeking second ask
# landing on a resident whose own testimony is still unheard
# (the kindness lands first; the next talk hears the testimony --
# deferred, never lost or double-counted).
func hinterland_interleave() -> void:
	var flags := {"chests": [], "testimonies": ["bramble"],
		"bag": {}, "coins": 0}
	var game := HinterlandGame.new()
	game.flags = flags
	check(Hinterland.remember(game, "oldroot_shrine"),
		"interleave record read before accept")
	check(Hinterland.state(flags, "clover_pavilion") == "offer",
		"interleave pre-read errand still offers")
	Hinterland.converse(game, "clover_pavilion")
	check(Hinterland.state(flags, "clover_pavilion") == "ready",
		"interleave pre-read errand ready on accept")
	Hinterland.converse(game, "clover_pavilion")
	check(Hinterland.state(flags, "clover_pavilion") == "complete",
		"interleave pre-read errand completes")
	# Alder (bramble) first + testimony + second ask seeking
	# Cirrus (aether), whose first errand completes unheard.
	Hinterland.converse(game, "bramble_cabin")
	Hinterland.remember(game, "bramble_rootway")
	Hinterland.converse(game, "bramble_cabin")
	Hinterland.converse(game, "aether_windhouse")
	Hinterland.remember(game, "sky_rootway")
	Hinterland.converse(game, "aether_windhouse")
	check(Hinterland.state(flags, "aether_windhouse") == "complete"
		and not Hinterland.voice_id("aether_windhouse") in flags.testimonies,
		"interleave target first complete, testimony unheard")
	Hinterland.converse(game, "bramble_cabin") # testimony
	Hinterland.converse(game, "bramble_cabin") # accept second ask
	check(Hinterland.second_state(flags, "bramble_cabin") == "seeking",
		"interleave second ask seeking its target")
	Hinterland.converse(game, "aether_windhouse")
	check(Hinterland.second_state(flags, "bramble_cabin") == "ready",
		"interleave seeking kindness lands before testimony")
	check(not Hinterland.voice_id("aether_windhouse") in flags.testimonies,
		"interleave testimony deferred, not consumed")
	Hinterland.converse(game, "aether_windhouse")
	check(flags.testimonies.count(
		Hinterland.voice_id("aether_windhouse")) == 1,
		"interleave testimony heard on next talk, once")
	check(Hinterland.second_state(flags, "aether_windhouse") == "offer",
		"interleave target second ask then offers")
	Hinterland.converse(game, "bramble_cabin")
	check(Hinterland.second_state(flags, "bramble_cabin") == "complete",
		"interleave second ask completes")
	check(flags.coins == 20 + 24 + 60 + 44,
		"interleave coins exact, got %d" % flags.coins)
	check(int(flags.bag.get("wickthread", 0)) == 4,
		"interleave materials exact")
	var chests_before: int = flags.chests.size()
	check(not Hinterland.converse(game, "no_such_room")
		and flags.chests.size() == chests_before,
		"interleave unknown room converse is a no-op")
	game.free()

func _init() -> void:
	structural()
	hinterland_interleave()
	playthrough(false)
	playthrough(true)
	print("CH345_CHAIN_INTEGRITY_SMOKE checks=%d failures=%d" % [checks, failures])
	quit(1 if failures > 0 else 0)
