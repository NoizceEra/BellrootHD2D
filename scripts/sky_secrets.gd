extends RefCounted
## Optional, one-time echoes in Cloudgrove's inhabited sky districts.
## The records contradict one another on purpose: none establishes universal history.
const Cloudgrove := preload("res://scripts/cloudgrove.gd")

const SITES := {
	"aetherfern_echo":{"name":"The Fern Compass","at":Vector3(151,0,-196),"item":"sky_dew","xp":25,"record":"A pilot tied a fern frond to her compass and claimed it pointed toward rain. A second pilot recorded only the wind."},
	"starweft_echo":{"name":"Starweft Fragment","at":Vector3(199,0,-211),"item":"kite_silk","xp":25,"record":"A fragment of silk bears constellations stitched from the underside. Its owner may have watched the sky from below the clouds."},
	"nimbus_echo":{"name":"The Unfinished Windbell","at":Vector3(198,0,-166),"item":"driftglass","xp":25,"record":"A bell without a clapper rests beside a sketch of a distant island. The maker left three possible names and no final choice."},
	"dewdrift": {
		"name": "The Unrung Seed", "at": Vector3(-24, 0, -173),
		"item": "sky_dew", "xp": 25,
		"record": "A gardener wrapped a seed in two calendars: one counted seasons since the branch took flight, the other since its last spring below. Both end on the same day. Neither agrees which day came first."
	},
	"cloudbell": {
		"name": "The Early Chime", "at": Vector3(83, 0, -173),
		"item": "feather", "xp": 25,
		"record": "A bellmaker etched a warning beside the wind vane: We heard the answer before we rang the question. A second hand scratched beneath it: Or the wind carried an old answer."
	},
	"kitefen": {
		"name": "The Two Windmaps", "at": Vector3(35, 0, -140),
		"item": "kite_silk", "xp": 25,
		"record": "Two kite pilots charted the same current. One named it the Homecoming Way; the other called it the Freedom Wind. They agreed on every turn and disagreed on where it led."
	},
	"zephyr": {
		"name": "The Missing Constellation", "at": Vector3(25, 0, -213),
		"item": "mist", "xp": 25,
		"record": "An observer sketched a star that appears only between two recorded years. At the margin: This might be a forgotten night, a misplaced date, or an instrument in need of repair."
	},
	"driftglass": {
		"name": "The Kinship Ledger", "at": Vector3(106, 0, -174),
		"item": "driftglass", "xp": 25,
		"record": "A quay ledger lists gifts sent to the roots and returned from the canopy. Two merchants signed the same delivery in different ages. Neither called the other a liar."
	}
}

static func key(id: String) -> String:
	return "sky_echo_" + id

static func claimed(flags: Dictionary, id: String) -> bool:
	return key(id) in flags.get("chests", [])

static func nearby(at: Vector3, flags: Dictionary, reach: float = 1.75) -> String:
	for id in SITES:
		if not claimed(flags, id) and at.distance_to(SITES[id].at) < reach:
			return id
	return ""

static func discover(flags: Dictionary, id: String) -> Dictionary:
	if not SITES.has(id) or claimed(flags, id):
		return {}
	if not flags.has("chests"):
		flags.chests = []
	flags.chests.append(key(id))
	return SITES[id]

static func discovered(flags: Dictionary) -> Array:
	return SITES.keys().filter(func(id): return claimed(flags, id))

static func valid_positions() -> bool:
	for site in SITES.values():
		if not Cloudgrove.walkable(site.at.x, site.at.z):
			return false
	return true

## Reactions belong to the speaker, not to a supposedly objective narrator.
const KEEPERS := {
	"luma": ["dewdrift", "My grandmother kept a spring-count, not a bell-count. Both served the garden. Why would I throw either away?"],
	"bellin": ["cloudbell", "The old bellhouse notes puzzle me too. Sometimes a warning is only the wind getting ahead of itself."],
	"finch": ["kitefen", "My teacher called that current our way home. The sailors called it a way out. We flew the same map."],
	"aster": ["zephyr", "The star chart is incomplete. I will not call a missing observation a vanished year without checking the glass."],
	"mira": ["driftglass", "Those deliveries crossed more than distance, I think. But old ledgers sometimes hide mistakes in beautiful handwriting."]
}

static func keeper_response(flags: Dictionary, npc: String) -> String:
	if not KEEPERS.has(npc) or not claimed(flags, KEEPERS[npc][0]):
		return ""
	return KEEPERS[npc][1]
