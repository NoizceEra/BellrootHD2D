extends SceneTree
## Chapter IV/V depth: module-NPC converse -> testimony wiring for the
## 21 Underroot refuge / Outer Watch / Windgrass neighbours (15 existing
## VOICES that were unreachable in play + 7 new Outer Watch/Windgrass
## settlement voices, VOICES 122 -> 129), plus 8 after-gated follow-up
## errands (4 Ch IV refuge, 4 Ch V plains/windgrass). Errand state is
## flags.chests keys only; testimonies use the existing
## flags.testimonies list, so no save-format change.
## Run: godot --headless --path . --script res://tools/ch4_ch5_depth_smoke.gd
const Lore = preload("res://scripts/lore.gd")
const Items = preload("res://scripts/items.gd")
const Depth = preload("res://scripts/ch4_ch5_depth.gd")
var checks := 0
var failures := 0

const NEW_VOICES := {
	"plains-rowan": "Rowan",
	"plains-owl-liaison": "Owl Liaison",
	"plains-automaton-watch": "Outer Watch Automaton",
	"plains-sable": "Sable",
	"windgrass-reed": "Reed",
	"windgrass-quill": "Quill",
	"windgrass-signal": "Owl Signal Reader",
}
const OLD_VOICES := 122

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH4_CH5_DEPTH_FAIL " + label)
		print("FAIL ", label)

func fresh_flags() -> Dictionary:
	return {"chests": [], "testimonies": ["bramble"], "bag": {}, "coins": 40}

func _initialize() -> void:
	check(Lore.VOICES.size() >= OLD_VOICES + NEW_VOICES.size(),
		"voices >= old %d + new %d, got %d" % [OLD_VOICES, NEW_VOICES.size(), Lore.VOICES.size()])
	var titles := {}
	for id in Lore.VOICES:
		var entry: Array = Lore.voice(id)
		check(entry.size() == 2, "entry pair: " + id)
		if entry.size() != 2:
			continue
		check(not str(entry[0]).is_empty() and not str(entry[1]).is_empty(), "non-empty: " + id)
		check(not titles.has(entry[0]), "unique title: " + str(entry[0]))
		titles[entry[0]] = id
	# New voices: substantive, named, cozy, ends on a light, no mystery
	# answered, Chorlings never caged/owned.
	var chorling_entries := 0
	for id in NEW_VOICES:
		check(Lore.VOICES.has(id), "new voice present: " + id)
		var body := str(Lore.voice(id)[1])
		check(body.length() >= 120, "substantive body: " + id)
		check(body.contains(NEW_VOICES[id]), "names speaker: " + id)
		var tail := body.to_lower()
		check(tail.contains("light") or tail.contains("lantern") or tail.contains("lamp")
			or tail.contains("home") or tail.contains("warm"),
			"ends on a light: " + id)
		for word in ["Listener", "XII", "Bell maker", "crack", "wall builder",
				"energy source", "Chorling origin", "caged", "owned", "captured"]:
			check(not body.contains(word) and not str(Lore.voice(id)[0]).contains(word),
				"no mystery answer (%s): %s" % [word, id])
		if body.contains("Chorling"):
			chorling_entries += 1
	check(chorling_entries >= 5, "Chorlings prominent: %d entries" % chorling_entries)
	# Wiring map: every source resolves to a real voice, voices unique.
	check(Depth.VOICE_BY_SOURCE.size() == 21, "21 module neighbours wired, got %d" % Depth.VOICE_BY_SOURCE.size())
	var wired := {}
	for source_id in Depth.VOICE_BY_SOURCE:
		var voice_id: String = Depth.voice_for(source_id)
		check(Lore.VOICES.has(voice_id), "wired voice exists: %s -> %s" % [source_id, voice_id])
		check(not wired.has(voice_id), "wired voice unique: " + voice_id)
		wired[voice_id] = source_id
	check(Depth.voice_for("no_such_neighbour") == "", "unknown source unwired")
	# Source keys really exist in their home modules (source-text check,
	# frontier-smoke pattern: those modules preload heavy chains).
	var refuge_src := FileAccess.get_file_as_string("res://scripts/underroot/refuge_life.gd")
	var settlement_src := FileAccess.get_file_as_string("res://scripts/underroot/plains_settlement.gd")
	var plains_src := FileAccess.get_file_as_string("res://scripts/underroot/great_plains_story.gd")
	var windgrass_src := FileAccess.get_file_as_string("res://scripts/underroot/windgrass_story.gd")
	var game_src := FileAccess.get_file_as_string("res://scripts/game.gd")
	for source_id in ["rest_hall", "provisions", "archive", "warden",
			"gardener", "weaver", "lamplighter", "stonemender"]:
		check(refuge_src.contains('"' + source_id + '":{"name":"'), "refuge npc exists: " + source_id)
	for source_id in ["briar", "mapkeeper", "envoy", "reed", "quill", "signal"]:
		check(settlement_src.contains('"' + source_id + '":{"name":"'), "settlement npc exists: " + source_id)
	for source_id in ["fox_scout", "owl_liaison", "automaton_watch", "fox_keeper"]:
		check(plains_src.contains('"' + source_id + '"'), "plains site exists: " + source_id)
	for source_id in ["courier", "owl_watch", "waystation"]:
		check(windgrass_src.contains('"' + source_id + '"'), "windgrass site exists: " + source_id)
	check(settlement_src.contains('"key":key'), "settlement exposes person key")
	# All four solo talk sites route through the wrapper; shared refuge
	# speech stays presentation-only (no ch45 call there).
	check(game_src.count("ch45_talk_line(") >= 5, "talk sites wired: %d" % game_src.count("ch45_talk_line("))
	check(game_src.contains("shared_presence.connected"), "shared sessions refused")
	# Quest data sanity.
	check(Depth.QUESTS.size() == 104, "104 follow-up errands, got %d" % Depth.QUESTS.size())
	var givers := {}
	for quest_id in Depth.QUESTS:
		var quest: Dictionary = Depth.QUESTS[quest_id]
		check(wired.has(quest.giver), "giver wired: " + quest_id)
		check(wired.has(quest.target), "target wired: " + quest_id)
		check(quest.giver != quest.target, "giver is not target: " + quest_id)
		givers[quest.giver] = int(givers.get(quest.giver, 0)) + 1
		check(str(quest.name).length() >= 10, "errand named: " + quest_id)
		check(Items.ITEMS.has(quest.material), "reward item exists: " + quest_id)
		check(int(quest.count) > 0 and int(quest.coins) > 0, "reward positive: " + quest_id)
		for field in ["ask", "remind", "target_line", "done"]:
			check(str(quest[field]).length() >= 20, "dialogue substantive (%s): %s" % [field, quest_id])
		var done_tail := str(quest.done).to_lower()
		check(done_tail.contains("light") or done_tail.contains("lantern")
			or done_tail.contains("lamp") or done_tail.contains("home")
			or done_tail.contains("warm"), "errand ends on a light: " + quest_id)
		for word in ["Listener", "XII", "crack", "caged", "owned", "captured"]:
			check(not str(quest.ask).contains(word) and not str(quest.done).contains(word),
				"errand answers no mystery (%s): %s" % [word, quest_id])
	# Full flow per errand on a fresh save shape: locked before the
	# giver's testimony, first talk records it once, second talk
	# accepts, target talk marks met, return completes exactly once.
	for quest_id in Depth.QUESTS:
		var quest: Dictionary = Depth.QUESTS[quest_id]
		var giver_source: String = wired[quest.giver]
		var target_source: String = wired[quest.target]
		var flags := fresh_flags()
		check(Depth.state(flags, quest_id) == "locked", "after-gated before testimony: " + quest_id)
		# Target first: their own testimony records, but no met mark
		# before the errand is accepted.
		var early: Dictionary = Depth.converse(flags, target_source)
		check(early.testimony, "target testimony recorded: " + quest_id)
		check(not Depth.met_key(quest_id) in flags.chests, "no met before accept: " + quest_id)
		var first: Dictionary = Depth.converse(flags, giver_source)
		check(first.testimony and first.changed, "first talk records testimony: " + quest_id)
		check(flags.testimonies.count(quest.giver) == 1, "testimony once: " + quest_id)
		check(not Depth.ask_key(quest_id) in flags.chests, "errand waits a talk: " + quest_id)
		# Chain-gated asks stay locked after testimony until their
		# prerequisite completes; seed the whole ancestor chain so
		# this errand is the giver's current one.
		var after := str(quest.get("after", ""))
		if after != "":
			check(Depth.state(flags, quest_id) == "locked", "chain-gated before prerequisite: " + quest_id)
			var ancestor := after
			while ancestor != "":
				flags.chests.append(Depth.done_key(ancestor))
				ancestor = str(Depth.QUESTS[ancestor].get("after", ""))
		check(Depth.state(flags, quest_id) == "offer", "offer after testimony: " + quest_id)
		var second: Dictionary = Depth.converse(flags, giver_source)
		check(not second.testimony and second.changed, "second talk accepts: " + quest_id)
		check(str(second.line).contains(str(quest.name)), "accept line names errand: " + quest_id)
		check(Depth.state(flags, quest_id) == "seeking", "seeking after accept: " + quest_id)
		var remind: Dictionary = Depth.converse(flags, giver_source)
		check(not remind.changed and str(remind.line) == str(quest.remind), "remind while seeking: " + quest_id)
		var met: Dictionary = Depth.converse(flags, target_source)
		check(met.changed and str(met.line).contains(str(quest.target_line)), "target reply + met: " + quest_id)
		check(Depth.state(flags, quest_id) == "ready", "ready after target: " + quest_id)
		var coins_before: int = flags.coins
		var done: Dictionary = Depth.converse(flags, giver_source)
		check(done.changed and Depth.state(flags, quest_id) == "complete", "complete on return: " + quest_id)
		check(flags.coins == coins_before + int(quest.coins), "coins granted once: " + quest_id)
		check(int(flags.bag.get(quest.material, 0)) == int(quest.count), "material granted: " + quest_id)
		var again: Dictionary = Depth.converse(flags, giver_source)
		# A refuge giver with a chain-gated next ask offers it on the
		# next talk; the reward for this errand is still paid once.
		check(flags.coins == coins_before + int(quest.coins)
			and Depth.state(flags, quest_id) == "complete",
			"no double reward: " + quest_id)
		check("bramble" in flags.testimonies, "existing save testimony untouched: " + quest_id)
		for key in flags.chests:
			check(str(key).begins_with("ch45_"), "chests-only errand state: " + str(key))
	# Unknown neighbour / malformed flags are inert.
	var flags := fresh_flags()
	var unknown: Dictionary = Depth.converse(flags, "no_such_neighbour")
	check(not unknown.changed and str(unknown.line) == "", "unknown neighbour inert")
	check(flags.testimonies.size() == 1 and flags.chests.is_empty(), "unknown neighbour mutates nothing")
	print("ch4 ch5 depth smoke: %d checks, failures: %d" % [checks, failures])
	quit(0 if failures == 0 else 1)
