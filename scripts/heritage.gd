extends RefCounted
## Small in-world historical sites for the first frog lands.
## Inspection yields a testimony, not objective proof about the Fracture or the ages.

const SITES := {
	"bramblebrook_ring":{"zone":"Chimecross","at":Vector3(-77,0,-3),"name":"Bramblebrook Ring","material":"bark","count":2,"color":Color("a4bd77"),"record":"A ring of bark tablets records seedlings given to travellers. The last tablet is blank; the keeper says it was left for whoever comes next."},
	"cloverbell_stone":{"zone":"Chimecross","at":Vector3(-29,0,-17),"name":"Clover Sower’s Stone","material":"mist","count":2,"color":Color("e6bd79"),"record":"The planting dates disagree with the bell calendar. A note suggests that the meadow once kept its own seasons."},
	"oldroot_ledger":{"zone":"Chimecross","at":Vector3(-31,0,17),"name":"Oldroot Offering","material":"bark","count":2,"color":Color("d5a5c9"),"record":"A weathered tally lists gifts rather than taxes. Whether it belonged to a shrine or a communal storehouse is uncertain."},
	"orchard_marker": {
		"zone": "Orchard Boughs", "at": Vector3(38, 0, 9.5), "name": "The Resting Ring",
		"material": "bark", "count": 2, "color": Color("d8ad5c"),
		"record": "Roots spiral around a stone inscribed with alternating fruit and bare branches. Barley says orchards once rested. A younger keeper insists this was a harvest blessing."
	},
	"root_tablet": {
		"zone": "Weeping Roots", "at": Vector3(36, 0, 42), "name": "Rain-Worn Tablet",
		"material": "mist", "count": 2, "color": Color("64c8bc"),
		"record": "The old marks run beneath the waterline. One carving resembles a bell; another might be a doorway. Nothing here proves which people made it."
	},
	"fog_milestone": {
		"zone": "Fogwood", "at": Vector3(47, 0, -33), "name": "The Twice-Named Path",
		"material": "mist", "count": 2, "color": Color("bd99ed"),
		"record": "Two names are cut into a single milestone in different hands. One seems newer, but the stone beneath it has not weathered. Perhaps the route was renamed; perhaps the records are out of order."
	},
	"rime_reliquary": {
		"zone": "Rimeshelf", "at": Vector3(-13, 0, -42), "name": "The Listening Stone",
		"material": "bark", "count": 2, "color": Color("a7dfff"),
		"record": "A bell-shaped cavity is sealed with ice. The marks around it repeat at uneven intervals, as if the maker counted time without the usual years."
	},
	"storm_lens": {
		"zone": "Storm Crown", "at": Vector3(92, 0, 18), "name": "The Stormglass Stand",
		"material": "spark", "count": 2, "color": Color("f4d47e"),
		"record": "This frame points toward an unseen branch. Cog believes a city appears during lightning, but the scratched coordinates could also mark a far-off weather front."
	}
}

static func site_at(point: Vector3, reach := 2.1) -> String:
	for id in SITES:
		if point.distance_to(SITES[id].at) <= reach:
			return id
	return ""

static func for_region(region: String) -> Array:
	var out: Array = []
	for id in SITES:
		if SITES[id].zone == region:
			out.append(id)
	return out

static func site_state(flags: Dictionary, id: String) -> String:
	if id in flags.get("restored_sites", []):
		return "Restored"
	if id in flags.get("inspected_sites", []):
		return "Discovered"
	return "Unknown"

static func can_restore(flags: Dictionary, id: String) -> bool:
	if not SITES.has(id) or not id in flags.get("inspected_sites", []) or id in flags.get("restored_sites", []):
		return false
	var s: Dictionary = SITES[id]
	return int(flags.get("bag", {}).get(s.material, 0)) >= int(s.count)

static func restore(flags: Dictionary, id: String) -> bool:
	if not can_restore(flags, id):
		return false
	var s: Dictionary = SITES[id]
	flags.bag[s.material] = int(flags.bag[s.material]) - int(s.count)
	if flags.bag[s.material] == 0:
		flags.bag.erase(s.material)
	flags.restored_sites.append(id)
	return true
