extends SceneTree
## Chapter IV seventh asks (25): the eight Rootside Refuge
## residents (ch4_ch5_depth), the eight Lumenwater/Brass Archive
## residents (ch4_lumen_brass_depth) and the nine Accord/Annex/
## Vault residents (ch4_annex_vault_accord_depth) each give a
## seventh errand, chain-gated ("after") on their own sixth.
## Audit at dispatch (origin/main 3739bca5): all 25 Ch IV
## residents stood at exactly six asks; the thirteen Ch V plains
## neighbours sharing ch4_ch5_depth also stand at six and are
## NOT part of this round (asserted below). Pairings repeat no
## earlier giver->target pairing within each module, never
## self-target, and visit each target once: Lumenwater/Brass
## pairings are forced (six rounds left each giver exactly one
## neighbour never sent to), Rootside carries the kindness home
## in one cycle, Accord/Annex/Vault likewise cycles once.
## State lives only in flags.chests string keys (ch45_/ch4lb_/
## ch4ava_ ask/met/done); no save-format change, old saves load
## untouched, Chorlings free, nothing settles a mystery.
## Journal/chain registration is the coordinator's follow-up.
## Run: godot --headless --path . --script res://tools/ch4_seventh_asks_smoke.gd
const Items = preload("res://scripts/items.gd")
const Rootside = preload("res://scripts/ch4_ch5_depth.gd")
const LumenBrass = preload("res://scripts/ch4_lumen_brass_depth.gd")
const Accord = preload("res://scripts/ch4_annex_vault_accord_depth.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH4_SEVENTH_FAIL " + label)
		print("FAIL ", label)

func source_of(module, voice_id: String) -> String:
	for source in module.VOICE_BY_SOURCE:
		if module.VOICE_BY_SOURCE[source] == voice_id:
			return source
	return ""

func seventh_ids(module) -> Array:
	var ids: Array = []
	for quest_id in module.QUESTS:
		if quest_id.ends_with("_seventh") and not (
				str(module.QUESTS[quest_id].giver).begins_with("plains-")
				or str(module.QUESTS[quest_id].giver).begins_with("windgrass-")):
			ids.append(quest_id)
	return ids

func asks_of(module, giver: String) -> Array:
	var ids: Array = []
	for quest_id in module.QUESTS:
		if module.QUESTS[quest_id].giver == giver:
			ids.append(quest_id)
	return ids

# One module's seventh round: counts, pairing audit, authored
# fields, gating, and the full converse flow with one-time
# reward and save-rollback replay, per seventh errand.
func check_module(label: String, module, prefix: String,
		expected_total: int, expected_seventh: int,
		expected_asks: int = 7) -> void:
	check(module.QUESTS.size() == expected_total,
		"%s module total %d, got %d" % [label, expected_total,
			module.QUESTS.size()])
	var fresh := seventh_ids(module)
	check(fresh.size() == expected_seventh,
		"%s seventh round size %d, got %d" % [label,
			expected_seventh, fresh.size()])
	var used := {}
	for quest_id in module.QUESTS:
		if not quest_id.ends_with("_seventh"):
			var quest: Dictionary = module.QUESTS[quest_id]
			used[str(quest.giver) + ">" + str(quest.target)] = true
	var givers := {}
	var targets := {}
	for quest_id in fresh:
		var quest: Dictionary = module.QUESTS[quest_id]
		var pair := str(quest.giver) + ">" + str(quest.target)
		check(not used.has(pair),
			"%s pairing new: %s" % [label, pair])
		check(quest.giver != quest.target,
			"%s giver != target: %s" % [label, quest_id])
		check(not givers.has(quest.giver),
			"%s one seventh per giver: %s" % [label, quest_id])
		givers[quest.giver] = true
		check(not targets.has(quest.target),
			"%s target visited once: %s" % [label, quest.target])
		targets[quest.target] = true
		check(asks_of(module, str(quest.giver)).size() == expected_asks,
			"%s giver now gives %d: %s" % [label, expected_asks, quest.giver])
		check(str(quest.after).ends_with("_sixth")
			and module.QUESTS.has(str(quest.after))
			and str(module.QUESTS[str(quest.after)].giver)
				== str(quest.giver),
			"%s after is giver's own sixth: %s" % [label, quest_id])
		for field in ["name", "ask", "remind", "target_line", "done"]:
			check(str(quest[field]).length() > 20,
				"%s %s authored: %s" % [label, field, quest_id])
		var blob := (str(quest.ask) + str(quest.target_line)
			+ str(quest.done)).to_lower()
		for banned in ["cage", "caged", "captured", "listener is",
				"bell maker", "who built", "xii", "sender"]:
			check(not blob.contains(banned),
				"%s no banned content %s: %s" % [label, banned,
					quest_id])
		var done_tail := str(quest.done).to_lower()
		check(done_tail.contains("light") or done_tail.contains("lamp")
			or done_tail.contains("lantern")
			or done_tail.contains("warm"),
			"%s ends on light: %s" % [label, quest_id])
		check(Items.ITEMS.has(quest.material)
			and not quest.material in Items.STORY_ITEMS
			and int(quest.count) > 0 and int(quest.coins) > 0,
			"%s reward real and positive: %s" % [label, quest_id])
	check(givers.size() == expected_seventh
		and targets.size() == expected_seventh,
		"%s all %d give and receive once" % [label, expected_seventh])

	for quest_id in fresh:
		var quest: Dictionary = module.QUESTS[quest_id]
		var giver_source := source_of(module, str(quest.giver))
		var target_source := source_of(module, str(quest.target))
		check(giver_source != "" and target_source != "",
			"%s sources resolve: %s" % [label, quest_id])
		# Locked before the sixth is done (existing-save shape:
		# no seventh keys at all); offer once it completes.
		var flags := {"chests": [],
			"testimonies": [quest.giver, quest.target],
			"bag": {}, "coins": 40}
		check(module.state(flags, quest_id) == "locked",
			"%s locked before sixth: %s" % [label, quest_id])
		for prior_id in asks_of(module, str(quest.giver)):
			if prior_id != quest_id:
				flags.chests.append(module.done_key(prior_id))
		check(module.state(flags, quest_id) == "offer",
			"%s offers after sixth: %s" % [label, quest_id])
		check(module.quest_of_giver(flags, str(quest.giver))
			== quest_id,
			"%s seventh is giver's current errand: %s"
				% [label, quest_id])
		# Accept / remind / meet / complete via converse.
		var accept: Dictionary = module.converse(flags, giver_source)
		check(accept.changed
			and str(accept.line).contains(str(quest.name))
			and module.state(flags, quest_id) == "seeking",
			"%s accept names errand: %s" % [label, quest_id])
		check(module.ask_key(quest_id) in flags.chests,
			"%s ask key recorded: %s" % [label, quest_id])
		var remind: Dictionary = module.converse(flags, giver_source)
		check(not remind.changed
			and str(remind.line).contains(str(quest.remind)),
			"%s remind without state change: %s" % [label, quest_id])
		var met: Dictionary = module.converse(flags, target_source)
		check(met.changed
			and str(met.line).contains(str(quest.target_line))
			and module.state(flags, quest_id) == "ready",
			"%s target reply, ready: %s" % [label, quest_id])
		# Save-rollback: snapshot before completion; completing
		# pays exactly once, a repeat talk pays nothing again,
		# and replaying from the snapshot pays once, not twice.
		var snapshot: Dictionary = flags.duplicate(true)
		var coins_before: int = flags.coins
		var done: Dictionary = module.converse(flags, giver_source)
		check(done.changed
			and module.state(flags, quest_id) == "complete"
			and flags.coins == coins_before + int(quest.coins),
			"%s complete pays once: %s" % [label, quest_id])
		check(int(flags.bag.get(quest.material, 0))
			>= int(quest.count),
			"%s material granted: %s" % [label, quest_id])
		var settled: Dictionary = module.converse(flags, giver_source)
		check(not settled.changed
			and flags.coins == coins_before + int(quest.coins),
			"%s no double reward: %s" % [label, quest_id])
		var rolled: Dictionary = snapshot
		module.converse(rolled, giver_source)
		check(module.state(rolled, quest_id) == "complete"
			and rolled.coins == coins_before + int(quest.coins),
			"%s rollback replay pays once: %s" % [label, quest_id])
		# No new save fields; chest keys are module strings only.
		check(flags.keys().size() == 4,
			"%s no new save fields: %s" % [label, quest_id])
		for key in flags.chests:
			check(typeof(key) == TYPE_STRING
				and str(key).begins_with(prefix),
				"%s %s chest key: %s" % [label, prefix, str(key)])

func _initialize() -> void:
	check_module("rootside", Rootside, "ch45_", 147, 8)
	check_module("lumen-brass", LumenBrass, "ch4lb_", 56, 8)
	check_module("accord-annex-vault", Accord, "ch4ava_", 72, 9, 8)
	# Audit guard: the thirteen Ch V plains neighbours sharing
	# ch4_ch5_depth have since gained their own seventh round
	# (tools/ch5_plains_seventh_asks_smoke.gd).
	var plains := ["plains-briar", "plains-mapkeeper", "plains-envoy",
		"plains-rowan", "plains-owl-liaison",
		"plains-automaton-watch", "plains-sable", "windgrass-courier",
		"windgrass-reed", "windgrass-quill", "windgrass-signal",
		"windgrass-waystation", "windgrass-owl-watch"]
	for giver in plains:
		check(asks_of(Rootside, giver).size() == 7,
			"ch5 plains giver now at seven: " + giver)
	# Seventh opens on a later talk, not the sixth-completing one.
	var first_id := "fen_onward_bram_seventh"
	var sixth_id := str(Rootside.QUESTS[first_id].after)
	var flags2 := {"chests": [], "bag": {}, "coins": 0,
		"testimonies": ["underroot-fen", "underroot-bram"]}
	for prior_id in asks_of(Rootside, "underroot-fen"):
		if prior_id != first_id and prior_id != sixth_id:
			flags2.chests.append(Rootside.done_key(prior_id))
	flags2.chests.append(Rootside.ask_key(sixth_id))
	flags2.chests.append(Rootside.met_key(sixth_id))
	Rootside.converse(flags2, "rest_hall")
	check(Rootside.state(flags2, sixth_id) == "complete"
		and Rootside.state(flags2, first_id) == "offer",
		"sixth-completing talk does not accept seventh")
	Rootside.converse(flags2, "rest_hall")
	check(Rootside.state(flags2, first_id) == "seeking",
		"next talk offers seventh")
	# Unknown / malformed inputs fail closed.
	check(Rootside.state({"chests": [], "testimonies": []},
		"no_such_quest") == "", "unknown quest state empty")
	check(not Rootside.converse({}, "rest_hall").changed,
		"malformed flags no-op")
	print("CH4_SEVENTH_ASKS_SMOKE checks=%d failures=%d"
		% [checks, failures])
	quit(1 if failures > 0 else 0)
