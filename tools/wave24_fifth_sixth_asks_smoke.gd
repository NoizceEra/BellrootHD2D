extends SceneTree
## Wave 24 fifth/sixth asks: open-sky sixth asks (9) plus fifth
## asks for every remaining journal resident group that had
## reached a fourth ask -- hinterland (9), Crownland ring (20),
## Lumenwater/Brass (8), Accord/Annex/Vault (9) and the twelve
## Rootside/plains fourth-round givers -- 67 new chain-gated
## errands, journal 367 -> 434 (518 after wave 25, 540 after wave 26). Every new pairing is one the
## giver never used in an earlier round (open-sky and
## Lumenwater/Brass pass kindness home-side, their cross-region
## rotations being exhausted), targets are visited once per
## round, state lives only in flags.chests string keys, and
## nothing here settles a mystery.
## Run: godot --headless --path . --script res://tools/wave24_fifth_sixth_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const Hinterland = preload("res://scripts/hinterland_residents.gd")
const LumenBrass = preload("res://scripts/ch4_lumen_brass_depth.gd")
const Accord = preload("res://scripts/ch4_annex_vault_accord_depth.gd")
const Rootside = preload("res://scripts/ch4_ch5_depth.gd")
const OpenSky = preload("res://scripts/ch5_open_sky_neighbours.gd")
const Ring = preload("res://scripts/ring_resident_depth.gd")
const Waymarks = preload("res://scripts/journal_waymarks.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("WAVE24_ASKS_FAIL " + label)
		print("FAIL ", label)

# Every giver->target pairing in a list of quest dictionaries,
# asserting the last dictionary (the new round) repeats none of
# the pairings the earlier dictionaries used for that giver and
# visits each target once.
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

func _initialize() -> void:
	# Open-sky sixth asks.
	check_round("open-sky sixth",
		[OpenSky.QUESTS, OpenSky.SECOND_QUESTS, OpenSky.THIRD_QUESTS,
			OpenSky.FOURTH_QUESTS, OpenSky.FIFTH_QUESTS],
		OpenSky.SIXTH_QUESTS, 9)
	# Crownland ring fifth asks.
	check_round("ring fifth",
		[Ring.QUESTS, Ring.SECOND_QUESTS, Ring.THIRD_QUESTS,
			Ring.FOURTH_QUESTS],
		Ring.FIFTH_QUESTS, 20)
	# Single-dictionary families: split off the wave-24 entries
	# (ids ending _fifth) from the earlier rounds.
	for family in [["lumen-brass fifth", LumenBrass.QUESTS, 8, 48],
			["accord fifth", Accord.QUESTS, 9, 54],
			["rootside-plains fifth", Rootside.QUESTS, 21, 126]]:
		var earlier := {}
		var fresh := {}
		for quest_id in family[1]:
			if quest_id.ends_with("_fifth"):
				fresh[quest_id] = family[1][quest_id]
			else:
				earlier[quest_id] = family[1][quest_id]
		check(family[1].size() == family[3],
			"%s module total %d" % [family[0], family[3]])
		check_round(family[0], [earlier], fresh, family[2])
		# Chain gate: locked on a fresh save, offer once the
		# giver's fourth errand (the "after") is done and their
		# testimony heard.
		var module = LumenBrass if family[0].begins_with("lumen") \
			else Accord if family[0].begins_with("accord") else Rootside
		for quest_id in fresh:
			var quest: Dictionary = fresh[quest_id]
			check(earlier.has(str(quest.after)),
				"%s after exists: %s" % [family[0], quest_id])
			check(str(earlier[str(quest.after)].giver) == str(quest.giver),
				"%s after is giver's own: %s" % [family[0], quest_id])
			var flags := {"chests": [], "testimonies": [quest.giver]}
			check(module.state(flags, quest_id) == "locked",
				"%s locked before fourth: %s" % [family[0], quest_id])
			flags.chests.append(module.done_key(str(quest.after)))
			check(module.state(flags, quest_id) == "offer",
				"%s offers after fourth: %s" % [family[0], quest_id])
	# Hinterland fifth asks (room-keyed).
	check(Hinterland.FIFTH.size() == 9, "hinterland fifth size 9")
	var hinterland_targets := {}
	for room in Hinterland.FIFTH:
		var quest: Dictionary = Hinterland.FIFTH[room]
		check(quest.target != room, "hinterland giver != target: " + room)
		check(not hinterland_targets.has(quest.target),
			"hinterland target once: " + str(quest.target))
		hinterland_targets[quest.target] = true
		for earlier in [Hinterland.RESIDENTS[room], Hinterland.SECOND[room],
				Hinterland.THIRD[room], Hinterland.FOURTH[room]]:
			check(quest.target != earlier.target,
				"hinterland pairing new: " + room)
		var flags := {"chests": [], "testimonies": []}
		check(Hinterland.fifth_state(flags, room) == "locked",
			"hinterland fifth locked fresh: " + room)
		flags.chests = [Hinterland.fourth_done(room)]
		check(Hinterland.fifth_state(flags, room) == "offer",
			"hinterland fifth offers after fourth: " + room)
	# Multi-dictionary chain gates.
	for quest_id in OpenSky.SIXTH_QUESTS:
		var quest: Dictionary = OpenSky.SIXTH_QUESTS[quest_id]
		check(OpenSky.FIFTH_QUESTS.has(str(quest.after)),
			"open-sky sixth after is a fifth ask: " + quest_id)
		var flags := {"chests": [], "testimonies": [quest.giver]}
		check(OpenSky.sixth_state(flags, quest_id) == "locked",
			"open-sky sixth locked before fifth: " + quest_id)
		flags.chests.append(OpenSky.fifth_done_key(str(quest.after)))
		check(OpenSky.sixth_state(flags, quest_id) == "offer",
			"open-sky sixth offers after fifth: " + quest_id)
	for quest_id in Ring.FIFTH_QUESTS:
		var quest: Dictionary = Ring.FIFTH_QUESTS[quest_id]
		check(Ring.FOURTH_QUESTS.has(str(quest.after)),
			"ring fifth after is a fourth ask: " + quest_id)
		var flags := {"chests": [], "testimonies": [quest.giver]}
		check(Ring.fifth_state(flags, quest_id) == "locked",
			"ring fifth locked before fourth: " + quest_id)
		flags.chests.append(Ring.fourth_done_key(str(quest.after)))
		check(Ring.fifth_state(flags, quest_id) == "offer",
			"ring fifth offers after fourth: " + quest_id)
	# Journal gathers the whole road: 540 errands (wave 26).
	var totals: Dictionary = Waymarks.summary({})
	check(totals.total == 644, "journal total 644, got %d" % totals.total)
	print("wave24_fifth_sixth_asks_smoke: %d checks, %d failures"
		% [checks, failures])
	quit(1 if failures > 0 else 0)
