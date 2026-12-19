extends SceneTree
## Wave 25 plains third/fourth + sixth asks: the nine Great
## Plains / Windgrass neighbours who became givers in wave 22
## (two asks each) give a third and a fourth errand each (18),
## and every group that had reached a fifth ask gives a sixth:
## Crownland ring (20), hinterland (9), Rootside Refuge (8),
## Lumenwater/Brass (8) and Accord/Annex/Vault (9) -- 72 new
## chain-gated errands, journal 446 -> 518 (540 after wave 26) (434 at dispatch, +12 ward seventh on main). Every new pairing
## is one the giver never used in an earlier round (the
## Lumenwater/Brass and Accord/Annex/Vault sixth asks turn
## home-side, their cross-area rotations being spent), targets
## are visited once per round, state lives only in
## flags.chests string keys, and nothing here settles a
## mystery. The four original plains givers (Briar, Mapkeeper,
## Aster, Reed) stay at five asks this wave.
## Run: godot --headless --path . --script res://tools/wave25_plains_sixth_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const Hinterland = preload("res://scripts/hinterland_residents.gd")
const LumenBrass = preload("res://scripts/ch4_lumen_brass_depth.gd")
const Accord = preload("res://scripts/ch4_annex_vault_accord_depth.gd")
const Rootside = preload("res://scripts/ch4_ch5_depth.gd")
const Ring = preload("res://scripts/ring_resident_depth.gd")
const Waymarks = preload("res://scripts/journal_waymarks.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("WAVE25_ASKS_FAIL " + label)
		print("FAIL ", label)

# Assert the fresh round repeats no pairing the earlier
# dictionaries used for that giver and visits each target once.
func check_round(label: String, earlier: Array, fresh: Dictionary,
		expected: int) -> void:
	check(fresh.size() == expected,
		"%s new round size %d == %d" % [label, fresh.size(), expected])
	var used := {}
	for dict in earlier:
		for quest_id in dict:
			var quest: Dictionary = dict[quest_id]
			used[str(quest.giver) + ">" + str(quest.target)] = true
	var targets := {}
	for quest_id in fresh:
		var quest: Dictionary = fresh[quest_id]
		var pair := str(quest.giver) + ">" + str(quest.target)
		check(not used.has(pair), "%s pairing new: %s" % [label, pair])
		check(quest.giver != quest.target,
			"%s giver != target: %s" % [label, quest_id])
		check(not targets.has(quest.target),
			"%s target visited once: %s" % [label, quest.target])
		targets[quest.target] = true
		for field in ["name", "ask", "remind", "target_line", "done"]:
			check(not str(quest.get(field, "")).is_empty(),
				"%s field %s present: %s" % [label, field, quest_id])
		check(Items.ITEMS.has(quest.material)
			and not quest.material in Items.STORY_ITEMS
			and int(quest.count) > 0 and int(quest.coins) > 0,
			"%s reward real and positive: %s" % [label, quest_id])
		var done_tail := str(quest.done).to_lower()
		check(done_tail.contains("light") or done_tail.contains("lamp")
			or done_tail.contains("lantern") or done_tail.contains("warm"),
			"%s ends on light: %s" % [label, quest_id])
		for word in ["Listener", "XII", "crack", "caged", "captured"]:
			check(not str(quest.ask).contains(word)
				and not str(quest.done).contains(word),
				"%s answers no mystery (%s): %s" % [label, word, quest_id])

# Split a single-dictionary family by id suffix.
func split_suffix(quests: Dictionary, suffix: String) -> Array:
	var earlier := {}
	var fresh := {}
	for quest_id in quests:
		if quest_id.ends_with(suffix):
			fresh[quest_id] = quests[quest_id]
		else:
			earlier[quest_id] = quests[quest_id]
	return [earlier, fresh]

# Chain gate for single-dictionary families: locked on a fresh
# save, offer once the giver's own previous errand (the
# "after") is done and their testimony heard.
func check_gates(label: String, module, quests: Dictionary,
		fresh: Dictionary) -> void:
	for quest_id in fresh:
		var quest: Dictionary = fresh[quest_id]
		check(quests.has(str(quest.after)),
			"%s after exists: %s" % [label, quest_id])
		check(str(quests[str(quest.after)].giver) == str(quest.giver),
			"%s after is giver's own: %s" % [label, quest_id])
		var flags := {"chests": [], "testimonies": [quest.giver]}
		check(module.state(flags, quest_id) == "locked",
			"%s locked before previous: %s" % [label, quest_id])
		flags.chests.append(module.done_key(str(quest.after)))
		check(module.state(flags, quest_id) == "offer",
			"%s offers after previous: %s" % [label, quest_id])

func _initialize() -> void:
	# Plains nine third + fourth asks, Rootside sixth asks all
	# ride the ch4_ch5 single dictionary (78 -> 104).
	check(Rootside.QUESTS.size() == 126,
		"ch45 module total 126, got %d" % Rootside.QUESTS.size())
	var plains_third := split_suffix(Rootside.QUESTS, "_third")
	# Earlier rounds for the third-ask pairing check exclude
	# the fourth/sixth rounds added alongside it.
	var before_third := {}
	for quest_id in plains_third[0]:
		if not quest_id.ends_with("_fourth") \
				and not quest_id.ends_with("_sixth"):
			before_third[quest_id] = plains_third[0][quest_id]
	check_round("plains third", [before_third], plains_third[1], 9)
	check_gates("plains third", Rootside, Rootside.QUESTS, plains_third[1])
	var plains_fourth := split_suffix(Rootside.QUESTS, "_fourth")
	var before_fourth := {}
	for quest_id in plains_fourth[0]:
		if not quest_id.ends_with("_sixth"):
			before_fourth[quest_id] = plains_fourth[0][quest_id]
	check_round("plains fourth", [before_fourth], plains_fourth[1], 9)
	check_gates("plains fourth", Rootside, Rootside.QUESTS, plains_fourth[1])
	# Each plains-nine giver now gives exactly six asks (wave 26), each
	# chained on their own previous one.
	var plains_nine := ["plains-envoy", "plains-rowan",
		"plains-owl-liaison", "plains-automaton-watch", "plains-sable",
		"windgrass-quill", "windgrass-signal", "windgrass-waystation",
		"windgrass-owl-watch"]
	for giver in plains_nine:
		var ids: Array = []
		for quest_id in Rootside.QUESTS:
			if Rootside.QUESTS[quest_id].giver == giver:
				ids.append(quest_id)
		check(ids.size() == 6, giver + " gives six asks, got %d" % ids.size())
		if ids.size() == 6:
			check(str(Rootside.QUESTS[ids[2]].after) == ids[1],
				giver + " third gated on own second")
			check(str(Rootside.QUESTS[ids[3]].after) == ids[2],
				giver + " fourth gated on own third")
	var rootside_sixth := split_suffix(Rootside.QUESTS, "_sixth")
	check_round("rootside-plains sixth", [rootside_sixth[0]], rootside_sixth[1], 21)
	check_gates("rootside-plains sixth", Rootside, Rootside.QUESTS, rootside_sixth[1])
	# Lumenwater/Brass and Accord/Annex/Vault sixth asks.
	for family in [["lumen-brass sixth", LumenBrass, 8, 48],
			["accord sixth", Accord, 9, 54]]:
		var module = family[1]
		check(module.QUESTS.size() == family[3],
			"%s module total %d" % [family[0], family[3]])
		var split := split_suffix(module.QUESTS, "_sixth")
		check_round(family[0], [split[0]], split[1], family[2])
		check_gates(family[0], module, module.QUESTS, split[1])
	# Crownland ring sixth asks.
	check_round("ring sixth",
		[Ring.QUESTS, Ring.SECOND_QUESTS, Ring.THIRD_QUESTS,
			Ring.FOURTH_QUESTS, Ring.FIFTH_QUESTS],
		Ring.SIXTH_QUESTS, 20)
	for quest_id in Ring.SIXTH_QUESTS:
		var quest: Dictionary = Ring.SIXTH_QUESTS[quest_id]
		check(Ring.FIFTH_QUESTS.has(str(quest.after)),
			"ring sixth after is a fifth ask: " + quest_id)
		var flags := {"chests": [], "testimonies": [quest.giver]}
		check(Ring.sixth_state(flags, quest_id) == "locked",
			"ring sixth locked before fifth: " + quest_id)
		flags.chests.append(Ring.fifth_done_key(str(quest.after)))
		check(Ring.sixth_state(flags, quest_id) == "offer",
			"ring sixth offers after fifth: " + quest_id)
	# Hinterland sixth asks (room-keyed).
	check(Hinterland.SIXTH.size() == 9, "hinterland sixth size 9")
	var hinterland_targets := {}
	for room in Hinterland.SIXTH:
		var quest: Dictionary = Hinterland.SIXTH[room]
		check(quest.target != room, "hinterland giver != target: " + room)
		check(not hinterland_targets.has(quest.target),
			"hinterland target once: " + str(quest.target))
		hinterland_targets[quest.target] = true
		for earlier in [Hinterland.SECOND[room], Hinterland.THIRD[room],
				Hinterland.FOURTH[room], Hinterland.FIFTH[room]]:
			check(quest.target != earlier.target,
				"hinterland pairing new: " + room)
		for field in ["title", "ask", "remind", "target_line", "done"]:
			check(not str(quest.get(field, "")).is_empty(),
				"hinterland field %s present: %s" % [field, room])
		var flags := {"chests": [], "testimonies": []}
		check(Hinterland.sixth_state(flags, room) == "locked",
			"hinterland sixth locked fresh: " + room)
		flags.chests = [Hinterland.fifth_done(room)]
		check(Hinterland.sixth_state(flags, room) == "offer",
			"hinterland sixth offers after fifth: " + room)
	# Journal gathers the whole road: 540 errands, with the new
	# rounds listed under their families.
	var totals: Dictionary = Waymarks.summary({})
	check(totals.total == 614, "journal total 614, got %d" % totals.total)
	var seen := {}
	for row in Waymarks.entries({}):
		seen[row.family + "/" + row.id] = true
	for quest_id in plains_third[1]:
		check(seen.has("rootside/" + quest_id),
			"journal lists plains third: " + quest_id)
	for quest_id in Ring.SIXTH_QUESTS:
		check(seen.has("ring/" + quest_id),
			"journal lists ring sixth: " + quest_id)
	print("wave25_plains_sixth_asks_smoke: %d checks, %d failures"
		% [checks, failures])
	quit(1 if failures > 0 else 0)
