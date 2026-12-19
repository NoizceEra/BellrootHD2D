extends SceneTree
## Wave 26 plains fifth/sixth + Ch I ashen/fen third/fourth:
## the nine Great Plains / Windgrass neighbours who reached a
## fourth ask in wave 25 give a fifth and a sixth errand each
## (18), the four original plains givers (Briar, Mapkeeper,
## Aster, Reed) give a sixth (4), and ashen/fen -- left at two
## Items.QUESTS asks since the commons/witness fourth round --
## give a third and a fourth (4), level with kell. 26 new
## chain-gated errands; journal waymarks 518 -> 540 (the 22
## plains errands; Items quests surface in the Story tab).
## Every pairing is new for its giver, combined fifth/sixth
## rounds visit each target once, state lives only in
## flags.chests string keys (plains) / existing quest fields
## (ashen/fen, no save-format change), and nothing here
## settles a mystery. Chorlings come and go as they please.
## Run: godot --headless --path . --script res://tools/wave26_plains_ashen_fen_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const Plains = preload("res://scripts/ch4_ch5_depth.gd")
const Waymarks = preload("res://scripts/journal_waymarks.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("WAVE26_ASKS_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	check(Plains.QUESTS.size() == 126,
		"ch45 module total 126, got %d" % Plains.QUESTS.size())
	# No pairing repeats anywhere in the module, and every one
	# of the 21 wired residents now gives exactly six asks,
	# each chained on their own previous one where the chain
	# is personal (rounds two and up for the plains thirteen).
	var pairings := {}
	var per_giver := {}
	for quest_id in Plains.QUESTS:
		var quest: Dictionary = Plains.QUESTS[quest_id]
		var pair := str(quest.giver) + ">" + str(quest.target)
		check(not pairings.has(pair), "pairing new: " + pair)
		pairings[pair] = quest_id
		if not per_giver.has(quest.giver):
			per_giver[quest.giver] = []
		per_giver[quest.giver].append(quest_id)
	check(per_giver.size() == 21, "21 givers, got %d" % per_giver.size())
	for giver in per_giver:
		check(per_giver[giver].size() == 6,
			giver + " gives six asks, got %d" % per_giver[giver].size())
	# The 22 wave-26 plains errands: fields, rewards, light,
	# no mystery, chain gates locked -> offer.
	var fresh := {}
	for quest_id in Plains.QUESTS:
		if quest_id.ends_with("_fifth") or quest_id.ends_with("_sixth"):
			var giver := str(Plains.QUESTS[quest_id].giver)
			if giver.begins_with("plains-") \
					or giver.begins_with("windgrass-"):
				# Rootside fifth/sixth are earlier waves; the
				# plains fifth (9) + plains sixth (13) are new.
				if quest_id.ends_with("_sixth") \
						or not giver in ["plains-briar",
						"plains-mapkeeper", "windgrass-courier",
						"windgrass-reed"]:
					fresh[quest_id] = Plains.QUESTS[quest_id]
	check(fresh.size() == 22, "22 new plains errands, got %d" % fresh.size())
	for quest_id in fresh:
		var quest: Dictionary = fresh[quest_id]
		check(quest.giver != quest.target, "giver != target: " + quest_id)
		for field in ["name", "ask", "remind", "target_line", "done"]:
			check(not str(quest.get(field, "")).is_empty(),
				"field %s present: %s" % [field, quest_id])
		check(Items.ITEMS.has(quest.material)
			and not quest.material in Items.STORY_ITEMS
			and int(quest.count) > 0 and int(quest.coins) > 0,
			"reward real and positive: " + quest_id)
		var done_tail := str(quest.done).to_lower()
		check(done_tail.contains("light") or done_tail.contains("lamp")
			or done_tail.contains("lantern") or done_tail.contains("warm"),
			"ends on light: " + quest_id)
		for word in ["Listener", "XII", "crack", "caged", "captured"]:
			check(not str(quest.ask).contains(word)
				and not str(quest.done).contains(word),
				"answers no mystery (%s): %s" % [word, quest_id])
		check(Plains.QUESTS.has(str(quest.after)),
			"after exists: " + quest_id)
		check(str(Plains.QUESTS[str(quest.after)].giver) == str(quest.giver),
			"after is giver's own: " + quest_id)
		var flags := {"chests": [], "testimonies": [quest.giver]}
		check(Plains.state(flags, quest_id) == "locked",
			"locked before previous: " + quest_id)
		flags.chests.append(Plains.done_key(str(quest.after)))
		check(Plains.state(flags, quest_id) == "offer",
			"offers after previous: " + quest_id)
	# Combined rounds visit each target exactly once.
	for suffix in ["_fifth", "_sixth"]:
		var targets := {}
		var round_size := 0
		for quest_id in Plains.QUESTS:
			if quest_id.ends_with(suffix):
				round_size += 1
				var target := str(Plains.QUESTS[quest_id].target)
				check(not targets.has(target),
					"%s target visited once: %s" % [suffix, target])
				targets[target] = true
		check(round_size == 21, "%s round size 21, got %d"
			% [suffix, round_size])
	# Ashen/fen third + fourth asks in Items.QUESTS.
	check(Items.QUESTS.size() == 150,
		"Items quests 150, got %d" % Items.QUESTS.size())
	var chain := {
		"ashen_spoon_rest_row": ["ashen_hook_row", "ashen"],
		"ashen_warm_tray_row": ["ashen_spoon_rest_row", "ashen"],
		"fen_margin_lantern": ["fen_kettle_chart", "fen"],
		"fen_cloud_margin_book": ["fen_margin_lantern", "fen"],
	}
	for quest_id in chain:
		check(Items.QUESTS.has(quest_id), quest_id + " exists")
		if not Items.QUESTS.has(quest_id):
			continue
		var quest: Dictionary = Items.QUESTS[quest_id]
		check(str(quest.giver) == chain[quest_id][1],
			quest_id + " giver")
		check(chain[quest_id][0] in quest.get("after", []),
			quest_id + " after own previous")
		check(str(quest.kind) == "bring"
			and str(quest.target) in ["bark", "mist", "pith", "feather", "spark"]
			and int(quest.count) == 5 and int(quest.coins) > 0
			and int(quest.xp) > 0,
			quest_id + " bring shape")
		var ask := str(quest.ask).to_lower()
		check(ask.contains("light") or ask.contains("warm")
			or ask.contains("lamp") or ask.contains("home"),
			quest_id + " ends on light/home/warm")
		for word in ["listener", "xii", "caged", "crack"]:
			check(not ask.contains(word),
				quest_id + " answers no mystery: " + word)
	for giver in ["ashen", "fen"]:
		var count := 0
		for quest_id in Items.QUESTS:
			if str(Items.QUESTS[quest_id].giver) == giver:
				count += 1
		check(count == 4, giver + " gives four asks, got %d" % count)
	# Journal gathers the whole road: 540 errands, new plains
	# rounds listed under their family.
	var totals: Dictionary = Waymarks.summary({})
	check(totals.total == 614, "journal total 614, got %d" % totals.total)
	var seen := {}
	for row in Waymarks.entries({}):
		seen[row.family + "/" + row.id] = true
	for quest_id in fresh:
		check(seen.has("rootside/" + quest_id),
			"journal lists wave26 plains: " + quest_id)
	print("wave26_plains_ashen_fen_asks_smoke: %d checks, %d failures"
		% [checks, failures])
	quit(1 if failures > 0 else 0)
