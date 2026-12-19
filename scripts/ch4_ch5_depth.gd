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
##
## Wave 3 (Ch IV depth): the four refuge neighbours who were only
## errand targets (Tiller, Nell, Orrin, Bram) now have asks of their
## own, so all eight Rootside Refuge residents give one errand. Each
## second ask is chain-gated ("after") on completing the errand that
## first brought the player to them, on top of the testimony gate:
## kindness received becomes kindness passed on, still flags.chests
## keys only.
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
	"tiller_berry_twist": {
		"giver": "underroot-tiller", "target": "underroot-jun",
		"after": "fen_second_cot",
		"name": "Berries for the Late Pickers",
		"ask": "Fen's hearth cot has its oil, thanks to your carrying. Now one of mine: take word to Jun that the provision shelves have a twist of dried berries set by for the glowcap beds, for whoever picks late and forgets supper. Counted twice, once for the refuge and once for the road.",
		"remind": "Jun tends the glowcap beds by the damp roots. A twist of dried berries for the late pickers, whenever your road bends that way.",
		"target_line": "Tiller set berries by for my pickers? Then the smaller caps and the late hands both get looked after. Tell Tiller the beds send their thanks, and mind the Chorlings glowing faintly among the tall caps.",
		"done": "Jun shared the berries out cap by cap, and no late picker went home hungry. The soft lamp by the beds burned warm until the last basket was in.",
		"material": "stew", "count": 1, "coins": 100,
	},
	"nell_blanket_basket": {
		"giver": "underroot-nell", "target": "underroot-fen",
		"after": "vale_wide_margin",
		"name": "A Basket for the Folded Blankets",
		"ask": "Vale copied my marks both ways, so now I owe the refuge a kindness in return: tell Fen I have woven a wide basket for the rest hall's folded blankets, rim high enough that nothing spills when the Chorlings choose the warmest hollow. Ask where Fen wants it set.",
		"remind": "Fen keeps the rest hall and its hearth cot. Ask where the blanket basket should sit, so the beds are made before they are needed.",
		"target_line": "Nell wove us a blanket basket? Set it by the hearth cot, where tired arrivals can reach a folded blanket without choosing anything at all. Tell Nell the rest-hall lamp will thank her every evening.",
		"done": "The basket sits by the hearth cot, blankets folded neat and one warm hollow already claimed by a sleeping Chorling, free to leave whenever it wakes. The lamp stays lit for the next arrival.",
		"material": "wickthread", "count": 2, "coins": 100,
	},
	"orrin_both_observations": {
		"giver": "underroot-orrin", "target": "underroot-vale",
		"after": "pip_last_lantern",
		"name": "Both Observations, Shelved",
		"ask": "Pip's last lantern stands straight, so my book has a page worth keeping: ask Vale whether the archive will shelve a copy of the lamplighter's page, the rising water and Pip's doubt in the same careful hand. Both observations, neither tidied away.",
		"remind": "Vale shelves the survey archive by disagreement. Ask about copying the lamplighter's page, both observations kept side by side.",
		"target_line": "Orrin's page, water and doubt together? Gladly. It will stand spine to spine with the route maps, margin wide for the next reader. Tell Orrin the archive lamp is lit early for whoever comes looking.",
		"done": "The page is copied and shelved, rising water and honest doubt in one hand. Every lantern on the round burned steady tonight, and the water sounded exactly as loud as it pleased.",
		"material": "lantern_amber", "count": 2, "coins": 105,
	},
	"bram_pebbles_to_gate": {
		"giver": "underroot-bram", "target": "underroot-pip",
		"after": "jun_smaller_caps",
		"name": "Pale Pebbles to the Next Gate",
		"ask": "Jun's beds are edged, so my barrow has pale pebbles to spare: ask Pip which stretch of the dusk round is darkest between lanterns, and I will edge that seam pale so nobody trips on the quiet. A mender's job is a safe path, not a tidy story.",
		"remind": "Pip walks the refuge paths at dusk, lantern to lantern. Ask which stretch between lamps is darkest, so the seam there can be edged pale.",
		"target_line": "Bram wants the darkest stretch? Past the damp roots, where the stream sounds nearest. Tell Bram I will walk it twice tonight, and the last lantern will point everyone home.",
		"done": "The dark stretch is edged in pale pebbles that catch the lantern light, and Pip's round feels shorter for it. Follow the lanterns home; the path is safe, and the stream keeps its own counsel.",
		"material": "mist", "count": 3, "coins": 105,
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
	# Chain-gate (second asks): the errand that first brought the
	# player to this neighbour must be complete first.
	var after := str(QUESTS[quest_id].get("after", ""))
	if after != "" and not done_key(after) in chests:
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
