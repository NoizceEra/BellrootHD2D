extends RefCounted
## Chapter IV/V playable depth: module-NPC converse -> testimony wiring
## plus after-gated follow-up errands for the Underroot refuge (Ch IV)
## and the Great Plains / Windgrass Reach (Ch V).
##
## These neighbours live in region modules (refuge_life PEOPLE,
## plains_settlement PEOPLE, great_plains_story / windgrass_story sites),
## not in Items.NPCS, so the talk window's "Ask about the ages" button
## never reached them: their Lore.VOICES oral histories existed but could
## not be recorded in play. converse() is the missing wire. The first
## talk records the testimony (existing flags.testimonies list, same as
## game.record_testimony); only a later talk offers that neighbour's
## follow-up errand, so every errand is after-gated on having listened
## first. Errand state lives only in flags.chests string keys
## (ch45_ask_/ch45_met_/ch45_done_), the hinterland-resident pattern:
## no new save fields, no schema change, old saves load untouched.
## Solo play only; the game.gd wrapper refuses shared sessions.
## Cozy errands between neighbours, Chorlings come and go as they
## please, and nothing here settles an old mystery.
const Lore = preload("res://scripts/lore.gd")
const Items = preload("res://scripts/items.gd")

## Module source key -> Lore.VOICES id. Source keys are unique across
## refuge_life PEOPLE, plains_settlement PEOPLE and the two plains
## story site lists, so one flat map is unambiguous.
const VOICE_BY_SOURCE := {
	# Chapter IV: Rootside Refuge residents (refuge_life.gd PEOPLE).
	"rest_hall": "underroot-fen",
	"provisions": "underroot-tiller",
	"archive": "underroot-vale",
	"warden": "underroot-pip",
	"gardener": "underroot-jun",
	"weaver": "underroot-nell",
	"lamplighter": "underroot-orrin",
	"stonemender": "underroot-bram",
	# Chapter V: Outer Watch story sites (great_plains_story.gd).
	"fox_scout": "plains-rowan",
	"owl_liaison": "plains-owl-liaison",
	"automaton_watch": "plains-automaton-watch",
	"fox_keeper": "plains-sable",
	# Chapter V: frontier settlement neighbours (plains_settlement.gd).
	"briar": "plains-briar",
	"mapkeeper": "plains-mapkeeper",
	"envoy": "plains-envoy",
	# Chapter V: Windgrass story sites (windgrass_story.gd ORDER).
	"courier": "windgrass-courier",
	"owl_watch": "windgrass-owl-watch",
	"waystation": "windgrass-waystation",
	# Chapter V: Windgrass settlement neighbours (plains_settlement.gd).
	"reed": "windgrass-reed",
	"quill": "windgrass-quill",
	"signal": "windgrass-signal",
}

## After-gated follow-ups: giver/target are VOICES ids. Talk to the
## giver once their testimony is recorded to accept, carry the word to
## the target neighbour, then return to the giver. Rewards are existing
## materials plus Chimes, granted exactly once.
const QUESTS := {
	"fen_second_cot": {
		"giver": "underroot-fen", "target": "underroot-tiller",
		"name": "A Cot by the Hearth",
		"ask": "One more thing, since you listened so kindly: tell Tiller the rest hall could use an extra twist of lamp oil for the cot by the hearth. Whoever arrives too tired to choose deserves to arrive to light.",
		"remind": "Tiller keeps the provision shelves, just across the refuge. A word about lamp oil for the hearth cot, whenever your road bends that way.",
		"target_line": "Fen sent you? Then the hearth cot gets its extra oil, and a twist more for your own pack. Keep a lamp close, and listen for the running water.",
		"done": "Tiller already sent the oil over, with a note that said only 'for whoever is tiredest.' The cot is made, the lamp is lit, and the lower roads can wait until morning.",
		"material": "lantern_amber", "count": 2, "coins": 90,
	},
	"vale_wide_margin": {
		"giver": "underroot-vale", "target": "underroot-nell",
		"name": "A Margin Wide Enough",
		"ask": "Since you heard me out: ask Nell whether her reed strip of old marks may be copied into the survey archive, both readings side by side. Measures or route marks, the margin should be wide enough for either.",
		"remind": "Nell weaves at the refuge edge. Ask her about copying the old marks into the archive, both readings kept.",
		"target_line": "Vale wants my marks copied, both readings? Then tell Vale yes, gladly. A basket rim can hold two truths; so can a shelf. Mind the Chorlings in the finished baskets on your way out.",
		"done": "The copy is shelved spine to spine with the survey maps, both readings in the same careful hand. The archive lamp stays lit a little later tonight, for whoever comes looking.",
		"material": "wickthread", "count": 2, "coins": 95,
	},
	"pip_last_lantern": {
		"giver": "underroot-pip", "target": "underroot-orrin",
		"name": "The Last Lantern on the Round",
		"ask": "You walk kindly, so here is a warden's errand: tell Orrin the last lantern on my round is burning low and leaning, just past the next gate. Quiet is not the same as empty, and neither is dim.",
		"remind": "Orrin lights the refuge lanterns in the same order every evening. The leaning one past the next gate is the word to carry.",
		"target_line": "Pip's last lantern, leaning and low? I will walk the round backwards tonight and start with that one. Tell Pip the water will sound louder, and we will write down both observations.",
		"done": "Orrin walked the round backwards and the last lantern stands straight and bright. Follow the lanterns home, and if the road is quiet, listen for the stream.",
		"material": "lantern_amber", "count": 2, "coins": 95,
	},
	"jun_smaller_caps": {
		"giver": "underroot-jun", "target": "underroot-bram",
		"name": "Pebbles for the Cap Beds",
		"ask": "Since you listened: ask Bram for a handful of pale pebbles to edge the glowcap beds, so late pickers can see where the smaller caps were left standing. A garden that feeds only today is just a pantry.",
		"remind": "Bram mends the refuge paving seam by seam. Pale pebbles for the cap-bed edges, if his barrow can spare them.",
		"target_line": "Pebbles for Jun's beds? Take the pale ones from beside my older-looking seam; I edged that question so nobody trips on it, and the beds deserve the same kindness.",
		"done": "The beds are edged in pale pebbles and the smaller caps stand untouched for the next traveller. Jun left a soft lamp by the beds, so late pickers find their way home.",
		"material": "mist", "count": 3, "coins": 90,
	},
	"briar_empty_bench": {
		"giver": "plains-briar", "target": "plains-envoy",
		"name": "Supplies for the Empty Bench",
		"ask": "You heard the bench story, so carry this one: tell the Quartermaster the hearth could use one more crate of road supplies, for whoever the wind brings in late. A warm meal belongs on every long road.",
		"remind": "The Turtle Quartermaster loads every cart as if a friend were waiting at the far end. One more crate for the hearth, whenever you pass.",
		"target_line": "Briar's empty bench? Then the crate goes on top, where it cannot be forgotten. The same patient hands that keep the roots safe help keep these roads supplied.",
		"done": "The crate arrived before the evening wind, and the bench was filled by a courier too tired for questions. The hearth lamp stayed lit until the last name on the road was home.",
		"material": "stew", "count": 1, "coins": 110,
	},
	"mapkeeper_pale_pencil": {
		"giver": "plains-mapkeeper", "target": "plains-rowan",
		"name": "Edged in Pale Pencil",
		"ask": "Since you listened without asking the blank to confess: ask Rowan which stretch of the eastern road they have actually walked this season, so I may ink only that much and leave the rest honestly blank.",
		"remind": "Rowan scouts the eastern road from the Outer Watch. Ask which stretch they have truly walked, no more than that.",
		"target_line": "Tell the Mapkeeper I walked as far as the split windgrass and no farther, and the lanterns beyond are other people's kindness, not my surveying. Ink that much, and keep the pencil pale.",
		"done": "Only the walked stretch is inked, edged in pale pencil, and the rest of the chart stays an honest question. The archive lamp glows warm over every road drawn true.",
		"material": "feather", "count": 3, "coins": 120,
	},
	"aster_ribbon_patch": {
		"giver": "windgrass-courier", "target": "windgrass-quill",
		"name": "A Ribbon for the Satchel",
		"ask": "You carry reports kindly, so carry this small one: tell Quill my satchel strap is fraying where the ribbons patch it, and ask whether the report office has a spare length of strong thread before the western run.",
		"remind": "Quill keeps the western reports beside the owl observations. A spare length of strong thread for the satchel strap, if the office can spare it.",
		"target_line": "Aster's strap fraying again? Take the waxed thread and a ribbon from the office drawer; every report helps the next traveler find their way home, and so does a strap that holds.",
		"done": "The strap is mended with waxed thread and one new ribbon, bright as a flag. The courier-station lantern waits warm at the end of every run, including this one.",
		"material": "wickthread", "count": 2, "coins": 115,
	},
	"reed_boots_by_mat": {
		"giver": "windgrass-reed", "target": "windgrass-signal",
		"name": "A Steady Light for the Shelter",
		"ask": "Since you rested a moment and listened: ask the Signal Reader whether tonight's watch light can burn steady a little longer, so couriers caught by the rising wind can find the shelter door. Boots by the mat, kettle on.",
		"remind": "The Owl Signal Reader keeps the tower light. A steady light a little longer tonight, for couriers in the rising wind.",
		"target_line": "Reed asks for a longer steady light? Gladly. We record changes, but we do not guess why a signal changes, and a light kept for travellers needs no guessing at all.",
		"done": "The watch light burned steady past the wind's worst hour, and three couriers found the shelter door by it. The kettle was still warm, and every boot was by the mat.",
		"material": "lantern_amber", "count": 2, "coins": 115,
	},
}

static func voice_for(source_id: String) -> String:
	return str(VOICE_BY_SOURCE.get(source_id, ""))

static func ask_key(quest_id: String) -> String:
	return "ch45_ask_" + quest_id

static func met_key(quest_id: String) -> String:
	return "ch45_met_" + quest_id

static func done_key(quest_id: String) -> String:
	return "ch45_done_" + quest_id

static func quest_of_giver(voice_id: String) -> String:
	for quest_id in QUESTS:
		if QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

static func state(flags: Dictionary, quest_id: String) -> String:
	if not QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if done_key(quest_id) in chests:
		return "complete"
	if ask_key(quest_id) in chests:
		return "ready" if met_key(quest_id) in chests else "seeking"
	# After-gate: the errand opens only once the giver's oral history
	# has been recorded by an earlier conversation.
	if not QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	return "offer"

## One conversation with a module neighbour. Mutates flags in place
## (testimonies / chests / bag / coins only) and returns
## {line, changed, testimony}: line is extra dialogue to append to the
## neighbour's own speech, changed tells the caller to save (and to
## roll back on save failure), testimony marks a fresh oral history.
static func converse(flags: Dictionary, source_id: String) -> Dictionary:
	var result := {"line": "", "changed": false, "testimony": false}
	var voice_id := voice_for(source_id)
	if voice_id == "" or not Lore.VOICES.has(voice_id):
		return result
	if not flags.has("chests") or not flags.has("testimonies"):
		return result
	var lines: Array = []
	# Carrying a word: talking to an accepted errand's target neighbour
	# marks it met, once, and earns their reply line.
	for quest_id in QUESTS:
		if QUESTS[quest_id].target != voice_id:
			continue
		if state(flags, quest_id) == "seeking":
			flags.chests.append(met_key(quest_id))
			result.changed = true
			lines.append(str(QUESTS[quest_id].target_line))
	# First talk: record the oral history, exactly once. The errand
	# waits for a later conversation (after-gate).
	if not voice_id in flags.testimonies:
		flags.testimonies.append(voice_id)
		result.changed = true
		result.testimony = true
		lines.append("\n\n%s: %s (Oral history recorded in your journal.)" % [str(Lore.voice(voice_id)[0]), str(Lore.voice(voice_id)[1])])
		result.line = " ".join(lines)
		return result
	# Later talks: this neighbour's own follow-up errand, if any.
	var quest_id := quest_of_giver(voice_id)
	if quest_id != "":
		var quest: Dictionary = QUESTS[quest_id]
		match state(flags, quest_id):
			"offer":
				flags.chests.append(ask_key(quest_id))
				result.changed = true
				lines.append("%s — %s" % [str(quest.name), str(quest.ask)])
			"seeking":
				lines.append(str(quest.remind))
			"ready":
				flags.chests.append(done_key(quest_id))
				Items.add(flags, str(quest.material), int(quest.count))
				flags.coins = int(flags.get("coins", 0)) + int(quest.coins)
				result.changed = true
				lines.append("%s (+%d %s, +%d Chimes)" % [str(quest.done),
					int(quest.count), str(Items.ITEMS[quest.material].name),
					int(quest.coins)])
			_:
				pass
	result.line = " ".join(lines)
	return result
