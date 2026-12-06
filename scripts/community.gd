extends RefCounted
## Local community works and repeatable Choruses built around restored heritage sites.
## Offline and save-local: these are NOT server events or an MMO shared world.

const Heritage := preload("res://scripts/heritage.gd")

const MAX_TIER := 3
const WORKS := {
	"orchard_marker": {
		"npc": "barley", "name": "The Resting Garden",
		"stages": ["Plant a ring of seedlings", "Raise a communal lantern", "Hang the harvest ribbons"],
		"reactions": [
			"Barley notices tiny seedlings at the old ring. Maybe the orchard can learn to rest again.",
			"Barley smiles at the new lantern. The neighbors have started taking turns watching the boughs.",
			"Barley says the harvest ribbons tell visitors there is room for every season here."
		]
	},
	"root_tablet": {
		"npc": "morel", "name": "The Memory Landing",
		"stages": ["Set out a dry stepping stone", "Light a safe reading lantern", "Mark the old inscriptions"],
		"reactions": [
			"Morel says the stepping stone keeps curious paws out of the deepest water.",
			"Morel thinks the lantern will help other travelers read the marks for themselves.",
			"Morel says the villagers are copying the inscriptions without deciding whose history is correct."
		]
	},
	"fog_milestone": {
		"npc": "wick", "name": "The Wayfarer's Watch",
		"stages": ["Clear the path marker", "Hang a guiding lamp", "Raise a traveler banner"],
		"reactions": [
			"Wick says the two old names can now be read without scraping away either one.",
			"Wick watches the lamp pierce the fog. More travelers might find their own way home.",
			"Wick says the banner carries both road names. Nobody had to choose which one to erase."
		]
	},
	"rime_reliquary": {
		"npc": "frost", "name": "The Listening Circle",
		"stages": ["Lay a sheltered stone", "Kindle a listening light", "Bind the wind-chime ribbons"],
		"reactions": [
			"Hoarwen says the stone gives weary listeners a place to sit.",
			"Hoarwen studies the light in the ice. The old peal still sounds different to everyone.",
			"Hoarwen says the chimes invite careful listening, not easy answers."
		]
	},
	"storm_lens": {
		"npc": "cog", "name": "The Skyglass Workshop",
		"stages": ["Brace the stormglass plinth", "Power the safety lantern", "Raise the observer banner"],
		"reactions": [
			"Cog says the plinth no longer sways when thunder rolls.",
			"Cog beams at the safety light. Now experiments can happen without burned whiskers.",
			"Cog says the banner lets distant observers gather here and compare what they saw."
		]
	}
}

static func tier(flags: Dictionary, id: String) -> int:
	if not WORKS.has(id):
		return 0
	return clampi(int(flags.get("community_tiers", {}).get(id, 0)), 0, MAX_TIER)

static func ready(flags: Dictionary, id: String) -> bool:
	return WORKS.has(id) and id in flags.get("restored_sites", [])

static func material(id: String) -> String:
	return str(Heritage.SITES[id].material) if WORKS.has(id) else ""

static func cost(flags: Dictionary, id: String) -> int:
	# Building gets more ambitious; a finished site can host repeatable gatherings.
	return 3 + tier(flags, id)

static func can_contribute(flags: Dictionary, id: String) -> bool:
	if not ready(flags, id):
		return false
	return int(flags.get("bag", {}).get(material(id), 0)) >= cost(flags, id)

static func contribute(flags: Dictionary, id: String) -> Dictionary:
	if not can_contribute(flags, id):
		return {}
	var item: String = material(id)
	var n: int = cost(flags, id)
	var current: int = tier(flags, id)
	flags.bag[item] = int(flags.bag.get(item, 0)) - n
	if flags.bag[item] == 0:
		flags.bag.erase(item)
	var title: String
	var gain: int
	if current < MAX_TIER:
		flags.community_tiers[id] = current + 1
		title = str(WORKS[id].stages[current])
		gain = 10
	else:
		flags.community_gatherings[id] = int(flags.community_gatherings.get(id, 0)) + 1
		title = "Community Chorus"
		gain = 3
	return {"title": title, "resonance": gain, "xp": 50 if current < MAX_TIER else 15, "gathering": current == MAX_TIER}

static func reaction(flags: Dictionary, npc: String) -> String:
	for id in WORKS:
		if WORKS[id].npc != npc:
			continue
		var n: int = tier(flags, id)
		if n > 0:
			return WORKS[id].reactions[n - 1]
	return ""

static func description(flags: Dictionary, id: String) -> String:
	if not ready(flags, id):
		return "Repair the historical monument first."
	var n: int = tier(flags, id)
	if n == MAX_TIER:
		return "Community works complete. The neighbors can gather here for another Chorus."
	return str(WORKS[id].stages[n])
