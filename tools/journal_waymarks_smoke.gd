extends SceneTree
## Journal waymarks (wave 18): the resident kindness errands
## (1039, accord final round; count asserted below)
## across seven neighbour modules become journal-visible. Ledger
## is read-only over existing flags.chests/testimonies, states are
## each module's own verdicts, malformed saves are safe, and a
## real converse() play-through moves seeking -> ready -> complete
## in the ledger exactly as it does in the world.
## Run: godot --headless --path . --script res://tools/journal_waymarks_smoke.gd
const Waymarks = preload("res://scripts/journal_waymarks.gd")
const Ring = preload("res://scripts/ring_resident_depth.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("JOURNAL_WAYMARKS_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	# Empty / malformed flags: full ledger, nothing in hand, no crash.
	for flags in [{}, {"chests": [], "testimonies": []},
			{"chests": "ring_done_x", "testimonies": 42},
			{"chests": [42, null, {}], "testimonies": [null]}]:
		var totals: Dictionary = Waymarks.summary(flags)
		check(totals.total == 1039, "total errands 1039, got %d" % totals.total)
		check(totals.complete == 0 and totals.seeking == 0 and totals.ready == 0,
			"empty save: nothing in hand")
		check(Waymarks.active(flags).is_empty(), "empty save: no active errands")
		check(totals.headline.length() > 20, "empty save: headline present")
	# Per-family totals match the modules' dictionary sizes.
	var expected := {
		"hinterland": 81, "lebellia": 132, "rootside": 147,
		"lumen_brass": 56, "accord_annex_vault": 72,
		"open_sky": 171, "ring": 380,
	}
	var families: Array = Waymarks.family_rows({})
	check(families.size() == expected.size(), "seven families")
	for row in families:
		check(row.total == expected[row.family],
			"family %s total %d == %d" % [row.family, row.total, expected[row.family]])
		check(row.label.length() > 3, "family %s labelled" % row.family)
	# Every row is journal-ready: named, attributed, stated.
	var valid_states := ["locked", "offer", "seeking", "ready", "complete"]
	var seen_ids := {}
	for row in Waymarks.entries({}):
		check(row.name.length() > 3, "errand named: " + row.id)
		check(row.giver.length() > 1 and not row.giver.contains("-"),
			"giver display name: " + row.giver)
		check(row.target.length() > 1 and not row.target.contains("-"),
			"target display name: " + row.target)
		check(row.state in valid_states, "valid state " + row.state)
		check(row.next_step.length() > 10, "next step present: " + row.id)
		var key: String = row.family + "/" + row.id
		check(not seen_ids.has(key), "unique row " + key)
		seen_ids[key] = true
	# Locked errands are never offered; offers name a waiting door.
	for row in Waymarks.offers({}):
		check(row.state == "offer", "offers are open asks only")
	# Display-name derivation.
	check(Waymarks.display_name("ring-orrin") == "Orrin", "ring-orrin -> Orrin")
	check(Waymarks.display_name("lebellia-ilex") == "Ilex", "lebellia-ilex -> Ilex")
	check(Waymarks.display_name("") == "", "empty id safe")
	# Read-only: ledger writes nothing back.
	var probe := {"chests": ["ring_ask_orrin_cloudline_for_rill"],
		"testimonies": ["ring-orrin"]}
	var snapshot := JSON.stringify(probe)
	Waymarks.entries(probe)
	Waymarks.summary(probe)
	Waymarks.active(probe)
	check(JSON.stringify(probe) == snapshot, "ledger read-only")
	# Seeking row carries the giver's own remind words.
	var seeking: Array = Waymarks.active(probe)
	check(seeking.size() == 1 and seeking[0].state == "seeking",
		"one seeking errand in hand")
	if seeking.size() == 1:
		check(seeking[0].name == "A Cloud Line for the Fountains", "seeking name")
		check(seeking[0].giver == "Orrin" and seeking[0].target == "Rill",
			"seeking giver/target")
		check(seeking[0].next_step == Ring.QUESTS["orrin_cloudline_for_rill"].remind,
			"seeking next step is the remind line")
	# Real play-through through converse(): testimony, ask, deliver,
	# report back -- ledger follows each step.
	var flags := {"chests": [], "testimonies": [], "bag": {}, "coins": 0}
	var giver_source := ""
	var target_source := ""
	for source in Ring.VOICE_BY_SOURCE:
		if Ring.VOICE_BY_SOURCE[source] == "ring-orrin":
			giver_source = source
		if Ring.VOICE_BY_SOURCE[source] == "ring-rill":
			target_source = source
	check(giver_source != "" and target_source != "", "ring sources found")
	Ring.converse(flags, giver_source)  # oral history recorded
	check(Waymarks.offers(flags).any(func(r): return r.id == "orrin_cloudline_for_rill"),
		"after listening, Orrin is waiting to ask")
	Ring.converse(flags, giver_source)  # errand offered + accepted
	var in_hand: Array = Waymarks.active(flags)
	check(in_hand.size() == 1 and in_hand[0].state == "seeking",
		"accepted errand seeking in ledger")
	Ring.converse(flags, target_source)  # kindness delivered
	in_hand = Waymarks.active(flags)
	check(in_hand.size() == 1 and in_hand[0].state == "ready",
		"delivered errand ready in ledger")
	if in_hand.size() == 1:
		check(in_hand[0].next_step.begins_with("Return to Orrin"),
			"ready next step sends you home to Orrin")
	check(Waymarks.summary(flags).ready == 1, "summary counts ready")
	Ring.converse(flags, giver_source)  # reported back, reward granted
	var after: Dictionary = Waymarks.summary(flags)
	check(after.complete == 1 and after.ready == 0, "reported errand complete")
	check(Waymarks.active(flags).is_empty(), "nothing left in hand")
	# Ready sorts ahead of seeking.
	var mixed := {"chests": [
			"ring_ask_orrin_cloudline_for_rill",
			"ring_ask_rill_first_water_for_barley",
			"ring_met_rill_first_water_for_barley"],
		"testimonies": ["ring-orrin", "ring-rill"]}
	var ordered: Array = Waymarks.active(mixed)
	check(ordered.size() == 2 and ordered[0].state == "ready"
		and ordered[1].state == "seeking", "ready before seeking")
	# A save with every errand done reads as a lit road.
	var done_flags := {"chests": [], "testimonies": []}
	for quest_id in Ring.QUESTS:
		done_flags.chests.append(Ring.done_key(quest_id))
	for quest_id in Ring.SECOND_QUESTS:
		done_flags.chests.append(Ring.second_done_key(quest_id))
	for quest_id in Ring.THIRD_QUESTS:
		done_flags.chests.append(Ring.third_done_key(quest_id))
	for quest_id in Ring.FOURTH_QUESTS:
		done_flags.chests.append(Ring.fourth_done_key(quest_id))
	for quest_id in Ring.FIFTH_QUESTS:
		done_flags.chests.append(Ring.fifth_done_key(quest_id))
	for quest_id in Ring.SIXTH_QUESTS:
		done_flags.chests.append(Ring.sixth_done_key(quest_id))
	for quest_id in Ring.SEVENTH_QUESTS:
		done_flags.chests.append(Ring.seventh_done_key(quest_id))
	for quest_id in Ring.EIGHTH_QUESTS:
		done_flags.chests.append(Ring.eighth_done_key(quest_id))
	for quest_id in Ring.NINTH_QUESTS:
		done_flags.chests.append(Ring.ninth_done_key(quest_id))
	for quest_id in Ring.TENTH_QUESTS:
		done_flags.chests.append(Ring.tenth_done_key(quest_id))
	for quest_id in Ring.ELEVENTH_QUESTS:
		done_flags.chests.append(Ring.eleventh_done_key(quest_id))
	for quest_id in Ring.TWELFTH_QUESTS:
		done_flags.chests.append(Ring.twelfth_done_key(quest_id))
	for quest_id in Ring.THIRTEENTH_QUESTS:
		done_flags.chests.append(Ring.thirteenth_done_key(quest_id))
	for quest_id in Ring.FOURTEENTH_QUESTS:
		done_flags.chests.append(Ring.fourteenth_done_key(quest_id))
	for quest_id in Ring.FIFTEENTH_QUESTS:
		done_flags.chests.append(Ring.fifteenth_done_key(quest_id))
	for quest_id in Ring.SIXTEENTH_QUESTS:
		done_flags.chests.append(Ring.sixteenth_done_key(quest_id))
	for quest_id in Ring.SEVENTEENTH_QUESTS:
		done_flags.chests.append(Ring.seventeenth_done_key(quest_id))
	for quest_id in Ring.EIGHTEENTH_QUESTS:
		done_flags.chests.append(Ring.eighteenth_done_key(quest_id))
	for quest_id in Ring.NINETEENTH_QUESTS:
		done_flags.chests.append(Ring.nineteenth_done_key(quest_id))
	check(Waymarks.summary(done_flags).complete == 380, "ring fully carried home")
	# No mystery-answering or caging language in ledger copy.
	var banned := ["Listener is", "XII means", "built the wall", "cage", "caged"]
	for row in Waymarks.entries(mixed):
		for word in banned:
			check(not row.next_step.contains(word), "no banned wording: " + word)
	# Windows wiring present.
	var windows_src := FileAccess.get_file_as_string("res://scripts/windows.gd")
	check(windows_src.contains('preload("res://scripts/journal_waymarks.gd")'),
		"windows preloads waymarks")
	check(windows_src.contains("Kindness Errands on the Road"),
		"journal section heading present")
	check(windows_src.contains("JournalWaymarks.active(game.flags)"),
		"journal lists active errands")
	check(windows_src.contains("JournalWaymarks.summary(game.flags)"),
		"journal shows ledger summary")
	print("journal_waymarks_smoke: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
