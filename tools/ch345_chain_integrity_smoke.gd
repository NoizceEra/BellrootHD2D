extends SceneTree
## Cross-chapter chain integrity (QA, Ember cover): the five
## resident-depth errand modules -- Ch III Lebellia wards, Ch IV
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
## Tools-only; no save-format change, no mystery answered.
## Run: godot --headless --path . --script res://tools/ch345_chain_integrity_smoke.gd
const Lore = preload("res://scripts/lore.gd")
const Items = preload("res://scripts/items.gd")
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

func snapshot(flags: Dictionary) -> Dictionary:
	var states := {}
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
func talk(flags: Dictionary, m, source: String, played_key: String,
		from_state: String, to_state: String) -> Dictionary:
	var before := snapshot(flags)
	var result: Dictionary = m.converse(flags, source)
	var after := snapshot(flags)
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
	return result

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
	check(total_quests >= 104, "errands across chapters >= 104, got %d" % total_quests)
	check(total_residents >= 59,
		"wired residents across chapters >= 59, got %d" % total_residents)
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
	# Before any testimony, every errand in every chapter is
	# locked: the after-gate fails closed on a fresh/old save.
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
		check(state_of(ref[1], flags, ref[2]) == "complete",
			"%s complete at end: %s:%s" % [order_label, ref[0], ref[2]])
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
	check(flags.coins == expected_coins and flags.bag == expected_bag,
		order_label + " no double reward after completion")

func _init() -> void:
	structural()
	playthrough(false)
	playthrough(true)
	print("CH345_CHAIN_INTEGRITY_SMOKE checks=%d failures=%d" % [checks, failures])
	quit(1 if failures > 0 else 0)
