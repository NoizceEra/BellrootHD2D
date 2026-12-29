extends RefCounted
## Buildings you can walk into. Each room sits far south of the map; its door stands out in the world.

const LodgeLife := preload("res://scripts/lodge_life.gd")
const AcademyArts := preload("res://scripts/academy_arts.gd")
const AcademySkills := preload("res://scripts/skills.gd")
const Dissertation := preload("res://scripts/academy_dissertation.gd")
const Orders := preload("res://scripts/academy_orders.gd")
const Proving := preload("res://scripts/astral_proving.gd")
const Grand := preload("res://scripts/grandmaster_trial.gd")
const Eternal := preload("res://scripts/eternal_trial.gd")
const Civic := preload("res://scripts/cloudgrove_civic.gd")
const Harbor := preload("res://scripts/cloudgrove_harbor.gd")
const Royal := preload("res://scripts/cloudgrove_royal.gd")
const SkyFestival := preload("res://scripts/cloudgrove_festival.gd")
const Skyroot := preload("res://scripts/cloudgrove_skyroot.gd")
const Forgotten := preload("res://scripts/cloudgrove_forgotten.gd")
const Homes := preload("res://scripts/cloudgrove_residential.gd")
const Row := preload("res://scripts/willowmere_row.gd")
const Quay := preload("res://scripts/willowmere_quay.gd")
const Sedge := preload("res://scripts/willowmere_sedge.gd")
const Renaissance := preload("res://scripts/renaissance_journeys.gd")

const Ecology:=preload("res://scripts/bark_room_ecology.gd")
const Bark:=preload("res://scripts/bark_caverns.gd")
const Residents:=preload("res://scripts/hinterland_residents.gd")
const HiddenSites:=preload("res://scripts/hinterland_sites.gd")
const SPACING := 30.0
const ROOM_Z := 170.0
const W := 12.0
const D := 9.0

## kind decides the furniture. "house" means a new cabin is built at the door; village rooms use houses already there.
const LIST := {
	"inn": {"name": "The Drowsy Lily", "kind": "inn", "door": Vector3(-13.5, 0, -0.5)},
	"store": {"name": "Bramble's Storeroom", "kind": "store", "door": Vector3(-15.0, 0, 9.4)},
	"smithy": {"name": "Tansy's Smithy", "kind": "smithy", "door": Vector3(-5.0, 0, -10.9)},
	"brewery": {"name": "Puddle's Brewhouse", "kind": "brewery", "door": Vector3(-2.6, 0, -4.4)},
	"mill": {"name": "The Mill House", "kind": "mill", "door": Vector3(2.4, 0, -3.9)},
	"lodge_marsh": {"name": "Reedmarsh Lodge", "kind": "lodge", "door": Vector3(127, 0, -39), "chimes": 60, "house": true},
	"lodge_amber": {"name": "Amber Lodge", "kind": "lodge", "door": Vector3(127, 0, 33), "chimes": 90, "house": true},
	"lodge_glass": {"name": "Glasswater Lodge", "kind": "lodge", "door": Vector3(187, 0, -39), "chimes": 120, "house": true},
	"lodge_ember": {"name": "Emberdeep Lodge", "kind": "lodge", "door": Vector3(187, 0, 33), "chimes": 160, "house": true},
	"lodge_star": {"name": "Starfall Lodge", "kind": "lodge", "door": Vector3(247, 0, -39), "chimes": 200, "house": true},
	"lodge_root": {"name": "Last Lantern Lodge", "kind": "lodge", "door": Vector3(247, 0, 33), "chimes": 260, "house": true},
	"throne": {"name": "The Skyhall", "kind": "hall", "door": Vector3(30, 0, -198.6)},
	"guild": {"name": "Windwrights' Guild", "kind": "guild", "door": Vector3(21, 0, -177.4)},
	"perch": {"name": "The Perch Inn", "kind": "inn", "door": Vector3(39, 0, -177.4)},
	"reeve": {"name": "Reeve's Cottage", "kind": "home", "door": Vector3(-1, 0, -176.5)},
	"netmender": {"name": "Netmender's Cottage", "kind": "home", "door": Vector3(6, 0, -176.5)},
	"dewdrift": {"name": "Dewdrift Conservatory", "kind": "greenhouse", "door": Vector3(-20, 0, -176.5)},
	"cloudbell": {"name": "Cloudbell Bellhouse", "kind": "bellhouse", "door": Vector3(80, 0, -176.5)},
	"kitefen": {"name": "Kitefen Atelier", "kind": "atelier", "door": Vector3(30, 0, -138.5)},
	"zephyr": {"name": "Zephyr Observatory", "kind": "observatory", "door": Vector3(30, 0, -219)},
	"driftglass": {"name": "Driftglass Archive", "kind": "archive", "door": Vector3(102, 0, -176.5)},
	"sunleaf_tailor": {"name": "Sunleaf Tailor", "kind": "atelier", "door": Vector3(-16, 0, -7), "house": true},
	"moonweave_reading": {"name": "Moonweave Reading Room", "kind": "archive", "door": Vector3(41, 0, -170), "house": true},
	"reedwatch_house": {"name": "Reedwatch House", "kind": "bellhouse", "door": Vector3(134, 0, -43), "house": true},
	"amber_seedbank": {"name": "Amber Seedbank", "kind": "greenhouse", "door": Vector3(137, 0, 33), "house": true},
	"silverwind_herbarium": {"name":"Silverwind Herbarium","kind":"greenhouse","door":Vector3(124,0,-177),"house":true},
	"bellkeeper_cottage": {"name":"Bellkeeper Cottage","kind":"home","door":Vector3(-9,0,12),"house":true},
	"willow_reedmarket":{"name":"Reedmarket Rest","kind":"inn","door":Vector3(-112,0,-78.5),"streamed_door":true},
	"willow_archive":{"name":"Willow Archive","kind":"archive","door":Vector3(-88,0,-85.7),"streamed_door":true},
	# Append only: room indices are stable coordinates for legacy rooms.
	"lebellia_hearth":{"name":"The Hearthroot Inn","kind":"inn","door":Vector3(448,0,31.9),"streamed_door":true,"capital_local":true},
	"lebellia_guildhall":{"name":"Charter Hall","kind":"guild","door":Vector3(448,0,-40.1),"streamed_door":true,"capital_local":true},
	"lebellia_archive":{"name":"Rootsong Reading Hall","kind":"archive","door":Vector3(372,0,-40.1),"streamed_door":true,"capital_local":true},
	"bramble_cabin":{"name":"Bramblebrook Keeper's Cabin","kind":"home","door":Vector3(-80,0,6),"streamed_door":true,"hinterland_local":true},
	"clover_pavilion":{"name":"Cloverbell Seed Pavilion","kind":"greenhouse","door":Vector3(-48,0,-17),"streamed_door":true,"hinterland_local":true},
	"oldroot_shrine":{"name":"Oldroot Wayside Shrine","kind":"archive","door":Vector3(-49,0,18),"streamed_door":true,"hinterland_local":true},
	"aether_windhouse":{"name":"Aetherfern Windhouse","kind":"atelier","door":Vector3(151,0,-214),"streamed_door":true,"hinterland_local":true},
	"starweft_lens":{"name":"Starweft Lens Tower","kind":"observatory","door":Vector3(190,0,-213),"streamed_door":true,"hinterland_local":true},
	"nimbus_camp":{"name":"Nimbus Wayfarer's Camp","kind":"home","door":Vector3(183,0,-164),"streamed_door":true,"hinterland_local":true},
	"moonreed_hut":{"name":"Moonreed Reedweaver's Hut","kind":"atelier","door":Vector3(-65,0,-153),"streamed_door":true,"hinterland_local":true},
	"shellsong_vault":{"name":"Shellsong Shellhouse","kind":"archive","door":Vector3(-45,0,-153),"streamed_door":true,"hinterland_local":true},
	"tideglass_lodge":{"name":"Tideglass Stilt Retreat","kind":"home","door":Vector3(-43,0,-124),"streamed_door":true,"hinterland_local":true},
	"bramble_rootway":{"name":"The Seedroot Underway","kind":"root_chamber","door":Vector3(-80,0,6),"streamed_door":true,"hinterland_local":true},
	"sky_rootway":{"name":"The Suspended Root Gallery","kind":"root_chamber","door":Vector3(151,0,-214),"streamed_door":true,"hinterland_local":true},
	"fen_rootway":{"name":"The Tidebound Root Cellar","kind":"root_chamber","door":Vector3(-65,0,-153),"streamed_door":true,"hinterland_local":true},
	"seedroot_burrow":{"name":"Seedroot Burrow","kind":"bark_cavern","door":Vector3(-48,0,-17),"streamed_door":true,"hinterland_local":true},
	"starweft_crypt":{"name":"Starweft Echo Vault","kind":"bark_cavern","door":Vector3(190,0,-213),"streamed_door":true,"hinterland_local":true},
	"shellsong_grotto":{"name":"Shellsong Flood Grotto","kind":"bark_cavern","door":Vector3(-45,0,-153),"streamed_door":true,"hinterland_local":true},
	"bramble_archive":{"name":"Bramble Memory Archive","kind":"bark_cavern","door":Vector3(-48,0,-17),"streamed_door":true,"hinterland_local":true},
	"wickbun_nest":{"name":"Wickbun Sanctuary","kind":"bark_cavern","door":Vector3(-48,0,-17),"streamed_door":true,"hinterland_local":true},
	"starweft_orrery":{"name":"Starweft Sunken Orrery","kind":"bark_cavern","door":Vector3(190,0,-213),"streamed_door":true,"hinterland_local":true},
	"starpip_nest":{"name":"Starpip Observatory Nest","kind":"bark_cavern","door":Vector3(190,0,-213),"streamed_door":true,"hinterland_local":true},
	"shellsong_cistern":{"name":"Shellsong Ancient Cistern","kind":"bark_cavern","door":Vector3(-45,0,-153),"streamed_door":true,"hinterland_local":true},
	"inknewt_nest":{"name":"Inknewt Quiet Pool","kind":"bark_cavern","door":Vector3(-45,0,-153),"streamed_door":true,"hinterland_local":true},
	"lebellia_court":{"name":"Hall of the Crown","kind":"civic","door":Vector3(420,0,-38.1),"streamed_door":true,"capital_local":true},
	"lebellia_exchangehall":{"name":"Saffron Exchange","kind":"civic","door":Vector3(372,0,-4.1),"streamed_door":true,"capital_local":true},
	"lebellia_foundry":{"name":"Glassbell Foundry","kind":"civic","door":Vector3(468,0,-4.1),"streamed_door":true,"capital_local":true},
	"lebellia_conservatory":{"name":"Petalglass Conservatory","kind":"civic","door":Vector3(371,0,48.4),"streamed_door":true,"capital_local":true},
	"lebellia_embassyhall":{"name":"House of Many Banners","kind":"civic","door":Vector3(354,0,-12.6),"streamed_door":true,"capital_local":true},
	"lebellia_freighthall":{"name":"Golden Freight Hall","kind":"civic","door":Vector3(486,0,-12.6),"streamed_door":true,"capital_local":true},
	"lebellia_observatory":{"name":"Northwatch Observatory","kind":"civic","door":Vector3(393,0,-55.6),"streamed_door":true,"capital_local":true},
	"lebellia_posthouse":{"name":"Wayfarer Posthouse","kind":"civic","door":Vector3(407,0,48.9),"streamed_door":true,"capital_local":true},
	"cloudgrove_academy":{"name":"Grand Academy of Wisdom","kind":"academy","door":Vector3(158,0,-147.1)},
	"cloudgrove_laboratory":{"name":"Lenswright Laboratory","kind":"academy_depth","door":Vector3(138,0,-148.3)},
	"cloudgrove_scriptorium":{"name":"Windscript Scriptorium","kind":"academy_depth","door":Vector3(178,0,-148.3)},
	"cloudgrove_convocation":{"name":"Hall of the Five Orders","kind":"academy_orders","door":Vector3(158,0,-131.0)},
	"cloudgrove_proving":{"name":"Astral Proving Grounds","kind":"astral_proving","door":Vector3(138,0,-131.0)},
	"cloudgrove_grandmaster":{"name":"Grandmaster Sanctum","kind":"grandmaster_trial","door":Vector3(178,0,-131.0)},
	"cloudgrove_eternal_palace":{"name":"Palace of the Eternal Scholars","kind":"eternal_trial","door":Vector3(198,0,-130.5)},
	"cloudgrove_forbidden_library":{"name":"Forbidden Library","kind":"eternal_library","door":Vector3(198,0,-148.0)},
	"cloudgrove_aerie_commons":{"name":"Aerie Commons","kind":"cloudgrove_civic","door":Vector3(220,0,-148.1)},
	"cloudgrove_windwright_exchange":{"name":"Windwright Exchange","kind":"cloudgrove_civic","door":Vector3(220,0,-131.1)},
	"cloudgrove_celestial_harbor":{"name":"Celestial Harbor","kind":"cloudgrove_harbor","door":Vector3(246,0,-147.8)},
	"cloudgrove_hanging_gardens":{"name":"Hanging Gardens","kind":"cloudgrove_harbor","door":Vector3(246,0,-129.8)},
	"cloudgrove_royal_aerie":{"name":"Royal Aerie","kind":"cloudgrove_royal","door":Vector3(274,0,-147.7)},
	"cloudgrove_wind_festival":{"name":"Festival of the Winds","kind":"cloudgrove_festival","door":Vector3(274,0,-131.8)},
	"cloudgrove_skyroot_archive":{"name":"Skyroot Memory Archive","kind":"cloudgrove_skyroot","door":Vector3(5,0,-220.3)},
	"cloudgrove_forgotten_citadel":{"name":"Forgotten Citadel","kind":"cloudgrove_forgotten","door":Vector3(5,0,-239.2)},
	"cloudgrove_lapis_hearth":{"name":"Lapis Hearth","kind":"cloudgrove_residential","door":Vector3(295,0,-146.5)},
	"cloudgrove_sage_house":{"name":"Sage House","kind":"cloudgrove_residential","door":Vector3(305,0,-146.5)},
	"willow_row_reed":{"name":"Reedsmith Cottage","kind":"willow_row","door":Vector3(-145,0,-79.1),"streamed_door":true},
	"willow_row_heron":{"name":"Heron House","kind":"willow_row","door":Vector3(-135,0,-79.1),"streamed_door":true},
	"willow_quay_hut":{"name":"Quay Keeper's Hut","kind":"willow_quay","door":Vector3(-106.5,0,-108.6),"streamed_door":true},
	"willow_sedge_kiosk":{"name":"Sedgewater Seed Kiosk","kind":"willow_sedge","door":Vector3(-60.5,0,-131.35),"streamed_door":true},
}

## Small optional discoveries inside the new Cloudgrove rooms.
## Competing interpretations remain competing interpretations, not canon answers.
const INSCRIPTIONS := {
	"cloudgrove_academy":"A lecture slate preserves three accounts of the first flight. Beside each is a blank space for the next generation.",
	"bramble_cabin":"The keeper's notes say fallen branches belong to the forest until a traveler needs shelter.",
	"clover_pavilion":"A seed calendar has twelve seasons, with a thirteenth blank for the unexpected.",
	"oldroot_shrine":"Two carved roots touch beneath a bell. Pilgrims disagree on whether they mark departure or reunion.",
	"aether_windhouse":"A windwright's pattern charts a current that returns to the same branch from two directions.",
	"starweft_lens":"The lens points beneath the branch; an observer recorded stars there, but never named the season.",
	"nimbus_camp":"The camp log welcomes anyone who can find it. A map on the last page is drawn upside down.",
	"moonreed_hut":"A woven door bears a tide mark above the tallest turtle's head; its maker called it a memory, not a prediction.",
	"shellsong_vault":"Shell tablets count journeys rather than years. Several entries seem to describe the same crossing differently.",
	"tideglass_lodge":"A ledger lists visitors from both sides of the marsh. One guest left a drawing of a passage beneath the roots.",
	"bramble_rootway":"The roots join two familiar places without explaining how the tree folds its distances.",
	"sky_rootway":"A root runs sideways beneath the sky. The carved survey arrows point in opposing directions.",
	"fen_rootway":"A dry shelf beneath the marsh holds two accounts of the same flood; neither has a date.",

	"dewdrift": "An old grower's journal: When the branch lifted, the gardens still followed the bells below. Some say that proves the Tree never let go.",
	"cloudbell": "The bellmaker's notes describe tones that arrive before the wind. Is it an echo, a warning, or a song someone has not yet sung?",
	"kitefen": "A windwright sketch labels the same current two ways: THE FREEDOM WIND and THE HOMECOMING WAY. Neither name has been crossed out.",
	"zephyr": "A star chart sets Cloudgrove's first recorded drift beside a missing year. The astronomer wrote: Do not mistake the silence for an absence.",
	"driftglass": "A shipping ledger lists gifts sent to roots and gifts kept aloft. Both columns are marked debts of kinship.",
	"sunleaf_tailor": "The oldest patterns are stitched beside the newest. A keeper may change their colors without changing their oath.",
	"moonweave_reading": "The sky traders record each crossing in blue ink. Blank lines are left for travelers who have not yet returned.",
	"reedwatch_house": "Three bells mark rising water; the fourth is rung only when the last traveler is home.",
	"amber_seedbank": "Preserve the seeds, not the certainty. Every seed holds a possible season.",
	"silverwind_herbarium":"The earliest gardeners grew roots in suspended baskets. Their journals disagree on whether the wind carried the seeds or the seeds carried the wind.",
	"willow_archive":"The shellwrights preserved two accounts of the flood. One names a lost root; the other names a journey not yet taken.",
	"lebellia_guildhall":"The charter keeps an empty place at the table for travelers whose kingdom is not yet on the map. An invitation is not an oath of allegiance.",
	"lebellia_archive":"Two ledgers describe the same crossing, but their dates differ. The archivist has bound them side by side instead of correcting either.",
	"lebellia_hearth":"The innkeeper's guestbook is full of different hands and unfamiliar dates. Every page ends with the same wish: a safe road home.",
	"lebellia_court":"The public ledger lists petitions from every ward; a blank line is reserved for travelers without a home kingdom.",
	"lebellia_exchangehall":"The posted weights are checked by both stallholders and visitors. A margin reminds merchants that honest measures keep roads open.",
	"lebellia_foundry":"A glassmaker's pattern records the same bell shape in three different materials. The final design has not been chosen.",
	"lebellia_conservatory":"The register keeps seeds from distant settlements in separate trays, each named for the gardener who brought them.",
	"lebellia_embassyhall":"The banners mark visiting communities, not territories claimed by the Crown. Guests may keep their own customs.",
	"lebellia_freighthall":"The cargo ledger records seed baskets, lamp glass and woven cloth beside the names of their makers.",
	"lebellia_observatory":"The notebook sketches the southern root seal and marks Lower Survey Landing as a route requiring the official charter.",
	"lebellia_posthouse":"Letters wait in numbered pigeonholes for journeys along known roads. Uncharted destinations are left blank.",
}

# Optional resident conversations are local flavor, never a guild/quest/economy authority.
const CAPITAL_HOST_LINES := {
	"lebellia_hearth": "Set your pack down a moment. Travelers tell different stories of the roads, but everyone needs a warm seat and a safe return.",
	"lebellia_guildhall": "The empty place at our table is for any visitor. You need not join a guild to sit here. When a road is repaired, its neighbors decide where it leads.",
	"lebellia_archive": "Leave a little room in your notes for doubt. Two witnesses can remember a crossing differently, and both accounts deserve a shelf.",
	"lebellia_court":"Council clerk Alderwick: A council hearing begins with the citizen who has been waiting longest.",
	"lebellia_exchangehall":"Factor Cassia: The capital measures its wealth in safe roads as well as full baskets.",
	"lebellia_foundry":"Glasswright Opal: We polish a bell until it rings true. Nobody needs to rush the first lesson.",
	"lebellia_conservatory":"Seedkeeper Primrose: A kingdom is a garden tended by many hands; we keep some space for unfamiliar seeds.",
	"lebellia_embassyhall":"Interpreter Hazel: A greeting is a bridge, not a treaty.",
	"lebellia_freighthall":"Dispatcher Cinnabar: We check every seal before a caravan leaves; the road is long enough without lost cargo.",
	"lebellia_observatory":"Surveyor Vesper: Look at a chart before you trust a rumor. The charter desk still governs the descent.",
	"lebellia_posthouse":"Postkeeper Lint: Every letter has a home, even when its traveler is far away.",
}

static func capital_host_spot(id:String)->Vector3:
	return centre(id)+Vector3(-3.9,0,2.2)

# Two one-time gathering nooks per district. Existing save flags.chests
# records that the discovery was taken; no new save format is needed.
const FINDS := {
	"bramble_cabin":["bark","A small keepsake lies where a traveler left it."],
	"clover_pavilion":["wickthread","A small keepsake lies where a traveler left it."],
	"oldroot_shrine":["mist","A small keepsake lies where a traveler left it."],
	"aether_windhouse":["kite_silk","A small keepsake lies where a traveler left it."],
	"starweft_lens":["sky_dew","A small keepsake lies where a traveler left it."],
	"nimbus_camp":["driftglass","A small keepsake lies where a traveler left it."],
	"moonreed_hut":["wickthread","A small keepsake lies where a traveler left it."],
	"shellsong_vault":["lantern_amber","A small keepsake lies where a traveler left it."],
	"tideglass_lodge":["mist","A small keepsake lies where a traveler left it."],
	"bramble_rootway":["bark","A root-worn cache contains a useful fragment."],
	"sky_rootway":["driftglass","A root-worn cache contains a useful fragment."],
	"fen_rootway":["lantern_amber","A root-worn cache contains a useful fragment."],

	"dewdrift": ["sky_dew", "A sprouting seed bobs above the nursery tray."],
	"kitefen": ["kite_silk", "A spool of windwoven silk unfurls beneath the bench."],
	"driftglass": ["driftglass", "A forgotten route-shard shimmers behind a ledger."]
}

static func gather_spot(id: String, n: int) -> Vector3:
	return centre(id) + Vector3(-2.5 if n == 0 else 2.5, 0, 0.8)

static func gather_key(id: String, n: int) -> String:
	return "cloud_find_%s_%d" % [id, n]

static func dissertation_spot()->Vector3:
	return centre("cloudgrove_academy")+Vector3(4.65,0,.6)

static func inspect_spot(id: String) -> Vector3:
	return centre(id) + Vector3(0, 0, -1.3)

# Authored room order is also the legacy save-coordinate mapping. The
# immutable catalog can be indexed once; never key on mutable game flags.
static var _room_ids: Array = LIST.keys()
static var _room_indices: Dictionary = {}
static func centre(id: String) -> Vector3:
	if _room_indices.is_empty():
		for i in _room_ids.size():_room_indices[_room_ids[i]]=i
	return Vector3(SPACING * int(_room_indices.get(id,-1)), 0, ROOM_Z)

static func entry_spot(id: String) -> Vector3:
	return centre(id) + Vector3(0, 0, D / 2.0 - 1.4)

static func rest_spot(id: String) -> Vector3:
	return centre(id) + Vector3(-W / 2.0 + 2.2, 0, -D / 2.0 + 2.6)

static func chest_spot(id: String) -> Vector3:
	return centre(id) + Vector3(W / 2.0 - 1.6, 0, -D / 2.0 + 1.8)

## The room holding this point, or "".
static func at(p: Vector3) -> String:
	# Match the actual 12x9 room footprint, not an unbounded strip south of the world.
	# Otherwise remote coordinates can accidentally be classified as an interior.
	if not is_finite(p.x) or not is_finite(p.z) or absf(p.z-ROOM_Z)>D/2.0:
		return ""
	var i := roundi(p.x / SPACING)
	if i<0 or i>=LIST.size() or absf(p.x-float(i)*SPACING)>W/2.0:
		return ""
	return _room_ids[i]

static func named(name: String) -> bool:
	return LIST.values().any(func(r): return r.name == name)

static func _can_rest(id: String) -> bool:
	return LIST[id].kind in ["inn", "lodge"] or id == "bellkeeper_cottage"

static func counter_spot(id: String) -> Vector3:
	return centre(id) + LodgeLife.COUNTER_OFFSET

static func active_lodge_counter(game: Node) -> String:
	var p: Vector3 = game.player.global_position
	var id := at(p)
	if LodgeLife.LODGES.has(id) and p.distance_to(counter_spot(id)) < LodgeLife.COUNTER_REACH:
		return id
	return ""

## What E does here: ["enter"|"leave"|"rest"|"chest"|"lodge", room id], or [].
static func willow_counter(game:Node)->bool:
	if at(game.player.global_position)=="willow_reedmarket":
		return game.player.global_position.distance_to(centre("willow_reedmarket")+Vector3(2.8,0,-1.2))<1.8
	if game.world.region_stream.live.has("willowmere"):
		var group:Node3D=game.world.region_stream.live.willowmere.root
		var vendor:=group.get_node_or_null("reedtraveller") as Node3D
		return is_instance_valid(vendor) and vendor.global_position.distance_to(game.player.global_position)<1.8
	return false
static func sedge_counter(game:Node)->bool:
	if at(game.player.global_position)=="willow_sedge_kiosk":
		return game.player.global_position.distance_to(centre("willow_sedge_kiosk")+Vector3(-3.4,0,-1.7))<1.7
	return false
static func root_stair(id:String)->Vector3:
	return centre(id)+Vector3(3.0,0,2.15)

static func root_exit(id:String,n:int)->Vector3:
	return centre(id)+Vector3(-3.7 if n==0 else 3.7,0,2.7)

# The outdoor prompt runs frequently, even while crossing empty ground.
# Pre-index only the existing externally enterable doors by overlapping
# 4m cells. Each bucket retains LIST insertion order (coincident doors
# have the old priority). The final test remains the original strict 3D
# distance, not a coarse hit or a newly expanded interaction radius.
const DOOR_CELL := 4.0
const DOOR_REACH := 1.5
static var _door_cells: Dictionary = {}
static var _door_bounds := Rect2()
static func _build_outdoor_door_index()->void:
	for id in LIST:
		if HiddenSites.PASSAGES.has(id) or Bark.ROOMS.has(id):continue
		var door:Vector3=LIST[id].door
		var point:=Vector2(door.x,door.z)
		var reach:=Vector2.ONE*DOOR_REACH
		var footprint:=Rect2(point-reach,reach*2.0)
		_door_bounds=_door_bounds.merge(footprint) if _door_bounds.has_area() else footprint
		var lo:=Vector2i(floori((point.x-DOOR_REACH)/DOOR_CELL),floori((point.y-DOOR_REACH)/DOOR_CELL))
		var hi:=Vector2i(floori((point.x+DOOR_REACH)/DOOR_CELL),floori((point.y+DOOR_REACH)/DOOR_CELL))
		for x in range(lo.x,hi.x+1):
			for z in range(lo.y,hi.y+1):
				var cell:=Vector2i(x,z)
				if not _door_cells.has(cell):_door_cells[cell]=[]
				_door_cells[cell].append(id)
	# Conservative guard before any float-to-cell conversion, including
	# malformed or very remote saved coordinates.
	_door_bounds=_door_bounds.grow(1.0)

static func _outdoor_door_at(p:Vector3)->String:
	if not is_finite(p.x) or not is_finite(p.y) or not is_finite(p.z):return ""
	if _door_cells.is_empty():_build_outdoor_door_index()
	if not _door_bounds.has_point(Vector2(p.x,p.z)):return ""
	var cell:=Vector2i(floori(p.x/DOOR_CELL),floori(p.z/DOOR_CELL))
	if not _door_cells.has(cell):return ""
	for id in _door_cells[cell]:
		if p.distance_to(LIST[id].door)<DOOR_REACH:return id
	return ""

static func action(game: Node) -> Array:
	var p: Vector3 = game.player.global_position
	var inside := at(p)
	if inside == "":
		var sky_action:=SkyFestival.outdoor(p)
		if not sky_action.is_empty():return sky_action
		var door:=_outdoor_door_at(p)
		return ["enter",door] if door!="" else []
	if inside in [Homes.HEARTH,Homes.LOOM] and p.distance_to(inspect_spot(inside))<1.25:return ["household_visit",inside]
	if inside in [Row.REED,Row.HERON] and p.distance_to(inspect_spot(inside))<1.25:return ["willow_row_visit",inside]
	if inside==Quay.HUT and p.distance_to(inspect_spot(inside))<1.25:return ["willow_quay_visit",inside]
	if inside==Forgotten.ROOM and p.distance_to(centre(inside)+Vector3(3.8,0,-1.55))<1.15:return ["forgotten_engine",inside]
	var root_action:=Skyroot.action(p,inside,centre(inside))
	if not root_action.is_empty():return root_action
	if Bark.ROOMS.has(inside):
		for n in Bark.ROOMS[inside].links.size():
			if p.distance_to(Bark.exit_spot(centre(inside),n))<1.2:return ["bark_exit",inside,n]
		if Bark.TRADERS.has(inside) and p.distance_to(Bark.trade_spot(centre(inside)))<1.1:return ["bark_trade",inside]
		for i in 2:
			if not Ecology.key(inside,i) in game.flags.chests and p.distance_to(Ecology.spot(centre(inside),i))<1.05:return ["bark_gather",inside,i]
		if p.distance_to(Bark.cache(centre(inside)))<1.3:return ["bark_cache",inside]
		return []
	for id in Bark.ROOMS:
		if inside in Bark.ROOMS[id].links and p.distance_to(Bark.portal(centre(inside),HiddenSites.PASSAGES.has(inside)))<1.2:
			return ["bark_enter",id]
	if HiddenSites.PASSAGES.has(inside):
		for n in 2:
			if p.distance_to(root_exit(inside,n))<1.25:return ["root_exit",inside,n]
	else:
		for root_id in HiddenSites.PASSAGES:
			if inside in HiddenSites.PASSAGES[root_id] and p.distance_to(root_stair(inside))<1.25:return ["root_enter",root_id]
	if not HiddenSites.PASSAGES.has(inside) and p.distance_to(entry_spot(inside)) < 1.8:
		return ["leave", inside]
	if inside == "bellkeeper_cottage" and p.distance_to(centre(inside)+Vector3(0,0,-1.0)) < 2.0:
		return ["furnish", inside]
	if willow_counter(game):
		return ["willow_shop",inside]
	if sedge_counter(game):
		return ["sedge_shop",inside]
	if inside==Sedge.KIOSK and p.distance_to(inspect_spot(inside))<1.25:return ["willow_sedge_visit",inside]
	if _can_rest(inside) and p.distance_to(rest_spot(inside)) < 2.0:
		return ["rest", inside]
	if FINDS.has(inside):
		for n in 2:
			if not gather_key(inside, n) in game.flags.chests and p.distance_to(gather_spot(inside, n)) < 1.2:
				return ["gather", inside, n]
	if CAPITAL_HOST_LINES.has(inside) and p.distance_to(capital_host_spot(inside)) < 1.55:
		return ["capital_host", inside]
	if Residents.RESIDENTS.has(inside) and p.distance_to(Residents.spot(centre(inside)))<1.25:
		return ["resident_request",inside]
	if inside==SkyFestival.ROOM and p.distance_to(inspect_spot(inside))<1.25:
		return ["festival_activity","register"]
	if inside==Royal.ROOM and p.distance_to(inspect_spot(inside))<1.25:
		return ["royal_register",inside]
	if inside in [Harbor.HARBOR,Harbor.GARDENS] and p.distance_to(inspect_spot(inside))<1.25:
		return ["harbor_manifest",inside]
	if inside==Civic.EXCHANGE and p.distance_to(centre(inside)+Vector3(3.7,0,-1.35))<1.15:
		return ["civic_purchase",inside]
	if inside in [Civic.COMMONS,Civic.EXCHANGE] and p.distance_to(inspect_spot(inside))<1.25:
		return ["civic_dispatch",inside]
	if inside==Eternal.LIBRARY and p.distance_to(inspect_spot(inside))<1.25:
		return ["eternal_research",inside]
	if inside==Eternal.ROOM and p.distance_to(centre(inside)+Vector3(3,0,-1.95))<1.2:
		return ["eternal_claim",inside]
	if inside==Grand.ROOM and p.distance_to(centre(inside)+Vector3(3,0,-1.95))<1.2:
		return ["grand_claim",inside]
	if inside==Proving.ROOM and p.distance_to(centre(inside)+Vector3(3,0,-1.95))<1.2:
		return ["astral_claim",inside]
	if inside=="cloudgrove_convocation" and p.distance_to(inspect_spot(inside))<1.25:
		return ["academy_order",inside]
	if inside in Orders.SOURCES and p.distance_to(inspect_spot(inside))<1.25:
		return ["academy_mastery_record",inside]
	if inside=="cloudgrove_academy" and p.distance_to(dissertation_spot())<1.05:
		return ["academy_dissertation",inside]
	if inside in Dissertation.SOURCES and p.distance_to(inspect_spot(inside))<1.25:
		return ["academy_research",inside]
	if AcademyArts.lesson(inside)>=0 and p.distance_to(inspect_spot(inside))<1.25:
		return ["academy_study",inside]
	if INSCRIPTIONS.has(inside) and p.distance_to(inspect_spot(inside)) < 1.55:
		return ["inspect", inside]
	if LIST[inside].has("chimes") and not inside in game.flags.chests and p.distance_to(chest_spot(inside)) < 1.8:
		return ["chest", inside]
	if LodgeLife.LODGES.has(inside) and p.distance_to(counter_spot(inside)) < LodgeLife.COUNTER_REACH:
		return ["lodge", inside]
	return []

static func prompt(game: Node) -> String:
	var a := action(game)
	if a.is_empty():
		return ""
	if a[0]=="household_visit":return "[E]  Consult the household table"
	if a[0]=="willow_row_visit":return "[E]  "+("Consult the lantern braids" if a[1]==Row.REED else "Consult the heron hearth")
	if a[0]=="willow_quay_visit":return "[E]  Consult the lantern ledger"
	if a[0]=="willow_sedge_visit":return "[E]  Consult the seed ledger"
	if a[0]=="sedge_shop":return "[E]  Browse the seed kiosk"
	if a[0]=="forgotten_engine":return "[E]  Consult the anchor engine"
	if a[0]=="skyroot_read":return "[E]  Read the ancient survey"
	if a[0]=="skyroot_resonate":return "[E]  Sound "+str(a[1]).capitalize()+" resonator"
	if a[0]=="skyroot_cross":return "[E]  Enter the restored root passage"
	if a[0]=="sky_shuttle":return "[E]  Sky shuttle to "+("Celestial Harbor" if a[1]=="landing" else "Seed-pod Landing")
	if a[0]=="festival_activity":return {"register":"[E]  Festival register","chimes":"[E]  Ring the wind chimes","feast":"[E]  Prepare the communal feast"}[a[1]]
	if a[0]=="royal_register":return "[E]  Read the royal register of service"
	if a[0]=="harbor_manifest":return "[E]  Consult the nursery manifest"
	if a[0]=="civic_purchase":return "[E]  Windwright supplies (42 Chimes)"
	if a[0]=="civic_dispatch":return "[E]  Consult civic dispatch"
	if a[0]=="eternal_research":return "[E]  Read the suppressed folio"
	if a[0]=="eternal_claim":return "[E]  Advance final accord / claim reward"
	if a[0]=="grand_claim":return "[E]  Advance trial / claim grandmaster reward"
	if a[0]=="astral_claim":return "[E]  Claim Astral mastery"
	if a[0]=="academy_order":return "[E]  Consult convocation / commission regalia"
	if a[0]=="academy_mastery_record":return "[E]  Record advanced research"
	if a[0]=="academy_research":return "[E]  Read and record research"
	if a[0]=="academy_dissertation":return "[E]  Consult faculty / dissertation"
	if a[0]=="academy_study":
		var i:=AcademyArts.lesson(a[1])
		return "[E]  Read lesson: "+str(AcademyArts.skill(i).name) if AcademySkills.knows(game.player.build(),str(i)) else "[E]  Study "+str(AcademyArts.skill(i).name)+" (1 skill point)"
	if a[0]=="bark_enter":return "[E]  Enter "+LIST[a[1]].name
	if a[0]=="bark_exit":return "[E]  Return to "+LIST[Bark.ROOMS[a[1]].links[a[2]]].name
	if a[0]=="bark_gather":return "[E]  Gather "+Ecology.resource_name(a[1],a[2])
	if a[0]=="bark_trade":
		var trader:Dictionary=Bark.TRADERS[a[1]]
		return "[E]  Buy "+Bark.Items.ITEMS[trader.item].name+" ("+str(trader.price)+" Chimes)"
	if a[0]=="bark_cache":return "[E]  Inspect the discovery" if Bark.ROOMS[a[1]].foes.is_empty() else "[E]  Inspect the guarded cache"
	if a[0]=="resident_request":return "[E]  Talk to "+Residents.RESIDENTS[a[1]].name
	if a[0]=="root_enter":return "[E]  Descend through the roots"
	if a[0]=="root_exit":return "[E]  Emerge at "+LIST[HiddenSites.PASSAGES[a[1]][a[2]]].name
	if a[0] == "furnish":
		return "[E]  Furnish your cottage"
	if a[0] == "enter" and a[1] == "bellkeeper_cottage" and not Renaissance.home_owned(game.flags):
		return "[E]  View cottage deed (300 Chimes)"
	if a[0]=="willow_shop":
		return "[E]  Browse Reedmarket provisions"
	if a[0] == "capital_host":
		return "[E]  Talk to the resident"
	if a[0] == "lodge":
		return "[E]  Talk to %s" % LodgeLife.LODGES[a[1]].keeper
	return {"enter": "[E]  Enter %s" % LIST[a[1]].name, "leave": "[E]  Step outside", "rest": "[E]  Rest", "chest": "[E]  Open the chest", "inspect": "[E]  Read the local records", "gather": "[E]  Gather a local discovery"}[a[0]]

static func interact(game: Node) -> bool:
	var a := action(game)
	if a.is_empty():
		return false
	var id: String = a[1]
	if a[0]!="enter":
		game.world.room_stream.update(game.player.global_position)
	match a[0]:
		"household_visit":
			return Homes.visit(game,id)
		"willow_row_visit":
			return Row.visit(game,id)
		"willow_quay_visit":
			return Quay.visit(game)
		"willow_sedge_visit":
			return Sedge.visit(game)
		"sedge_shop":
			game.hud.windows.open("sedge_shop")
			return true
		"forgotten_engine":
			return Forgotten.inspect(game,centre(id))
		"skyroot_read":
			return Skyroot.read_record(game)
		"skyroot_resonate":
			return Skyroot.resonate(game,id)
		"skyroot_cross":
			return Skyroot.cross(game,id,centre(id),centre(Skyroot.ORRERY if id==Skyroot.ROOM else Skyroot.ROOM))
		"sky_shuttle":
			return SkyFestival.shuttle(game,id)
		"festival_activity":
			return SkyFestival.attend(game,id)
		"royal_register":
			return Royal.visit(game)
		"harbor_manifest":
			return Harbor.interact(game,id)
		"civic_dispatch":
			return Civic.visit(game,id)
		"civic_purchase":
			return Civic.purchase(game)
		"eternal_research":
			return Eternal.read_library(game)
		"eternal_claim":
			return Eternal.claim(game,centre(id))
		"grand_claim":
			return Grand.claim(game,centre(id))
		"astral_claim":
			return Proving.claim(game)
		"academy_order","academy_mastery_record":
			var p:Node=game.player
			var b:Dictionary=p.build()
			if game.in_combat():
				game._deny("Cannot study in combat.")
				return true
			var presence:Node=game.shared_presence
			if is_instance_valid(presence) and (presence.connected or presence.connecting or presence.home_active()):
				game._deny("Order commissions and advanced study are solo-only.")
				return true
			if a[0]=="academy_mastery_record":
				var before:=Orders.notes(b)
				if Orders.record(b,id) and not game.save_game():
					b[Orders.KEY]=before
					game._deny("Research could not be saved.")
					return true
				game.say(INSCRIPTIONS.get(id,"")+" "+Orders.NOTES[Orders.SOURCES.find(id)]+" Advanced records "+str(Orders.notes(b).size())+"/3.")
				return true
			var cls:String=p.class_id
			if not Orders.certified(b,cls):
				var why:=Orders.requirements(b,cls,p.level)
				if not why.is_empty():
					game.say("Faculty review: "+why+" Advanced records "+str(Orders.notes(b).size())+"/3.")
					return true
				if not Orders.certify(b,cls,p.level):return true
				if not game.save_game():
					b.erase(Orders.CERT)
					game._deny("Certification could not be saved.")
					return true
				game.say("Faculty certification awarded. Return to commission your ceremonial regalia: "+Orders.recipe_text(cls))
				return true
			var prior_bag:Dictionary=game.flags.bag.duplicate(true)
			var prior_coins:int=game.flags.coins
			if not Orders.craft(b,game.flags,cls,p.level):
				game.say("Commission requirements (level 40; one owned set at a time): "+Orders.recipe_text(cls))
				return true
			if not game.save_game():
				game.flags.bag=prior_bag
				game.flags.coins=prior_coins
				game._deny("Commission could not be saved.")
				return true
			game.say("Your order regalia is ready. Equip it from your bag.")
			return true
		"academy_research","academy_dissertation":
			var p:Node=game.player
			var b:Dictionary=p.build()
			if game.in_combat():
				game._deny("Cannot conduct research in combat.")
				return true
			var presence:Node=game.shared_presence
			if is_instance_valid(presence) and (presence.connected or presence.connecting or presence.home_active()):
				game._deny("Academy research is currently solo-only.")
				return true
			if a[0]=="academy_research":
				var note:String=INSCRIPTIONS.get(id,"")+" "+Dissertation.NOTES[Dissertation.SOURCES.find(id)]
				var previous:Array=Dissertation.notes(b)
				var changed:=Dissertation.record(b,id)
				# Preserve the original root-gallery resident request record in the same save.
				var legacy_key:=Residents.record(id)
				var legacy_added:bool=LIST[id].get("hinterland_local",false) and not legacy_key in game.flags.chests
				if legacy_added:game.flags.chests.append(legacy_key)
				if changed or legacy_added:
					if not game.save_game():
						b[Dissertation.KEY]=previous
						if legacy_added:game.flags.chests.erase(legacy_key)
						game._deny("Research could not be saved.")
						return true
				game.say(note+" Research: "+str(Dissertation.notes(b).size())+"/4.")
				return true
			var faculty:Dictionary=Dissertation.FACULTY.get(p.class_id,{})
			if faculty.is_empty():return true
			var heading:String=str(faculty.professor)+" | "+str(faculty.title)+": "
			if AcademySkills.knows(b,str(Dissertation.ID)):
				game.say(heading+" Your dissertation is complete. The surviving records do not settle the mystery of the first flight.")
				return true
			var why:=Dissertation.requirements(b,p.class_id,p.level,AcademySkills.points(b,p.level))
			if not why.is_empty():
				game.say(heading+" "+why+" Foundation: "+str(AcademyArts.skill(int(faculty.foundation)).name)+". Research "+str(Dissertation.notes(b).size())+"/4.")
				return true
			var old:Array=b.get("learned",[]).duplicate()
			if not Dissertation.grant(b,p.class_id,p.level,AcademySkills.points(b,p.level)):return true
			if not game.save_game():
				b.learned=old
				game._deny("Dissertation could not be saved.")
				return true
			game.say(heading+" Dissertation accepted. Learned "+str(Dissertation.skill(p.class_id).name)+". Equip it in Skills.")
			return true
		"academy_study":
			var i:=AcademyArts.lesson(id)
			var lore:String=AcademyArts.LORE[i-AcademyArts.FIRST]
			var p:Node=game.player
			var b:Dictionary=p.build()
			if AcademySkills.knows(b,str(i)):
				game.say(lore)
				return true
			if game.in_combat():
				game._deny("Cannot study while in combat")
				return true
			var presence:Node=game.shared_presence
			if is_instance_valid(presence) and (presence.connected or presence.connecting or presence.home_active()):
				game._deny("Academy training is currently solo-only.")
				return true
			var old:Array=b.get("learned",[]).duplicate()
			if not AcademyArts.grant(b,p.level,i,AcademySkills.points(b,p.level)):
				game.say(lore+" Study requires level "+str(AcademySkills.unlock_level(str(i)))+" and one available skill point.")
				return true
			if not game.save_game():
				b.learned=old
				game._deny("Lesson could not be saved.")
				return true
			game.say(lore+" Learned "+str(AcademyArts.skill(i).name)+". Equip it in Skills.")
			return true
		"bark_gather":
			return Ecology.gather(game,id,a[2],centre(id))
		"bark_trade":
			return Bark.trade(game,id)
		"bark_cache":
			return Bark.claim(game,id)
		"bark_enter","bark_exit":
			if game.in_combat():
				game._deny("Cannot travel while in combat")
				return true
			var presence:Node=game.shared_presence
			if is_instance_valid(presence) and (presence.connected or presence.connecting or presence.home_active()):
				game._deny("These caverns are local-only.")
				return true
			if not game.save_game():
				game._deny("Could not save before travel")
				return true
			var destination:String=id if a[0]=="bark_enter" else Bark.ROOMS[id].links[a[2]]
			var arrival:=centre(destination)+Vector3(0,0,3.0) if Bark.ROOMS.has(destination) else Bark.portal(centre(destination),HiddenSites.PASSAGES.has(destination))+Vector3(0,0,1.35 if HiddenSites.PASSAGES.has(destination) else -1.35)
			game.dungeon._move(arrival)
		"resident_request":
			return Residents.converse(game,id)
		"root_enter","root_exit":
			if game.in_combat():
				game._deny("Cannot travel while in combat")
				return true
			var presence:Node=game.shared_presence
			if is_instance_valid(presence) and (presence.connected or presence.connecting or presence.home_active()):
				game._deny("These root passages are local-only.")
				return true
			if not game.save_game():
				game._deny("Could not save before travel")
				return true
			var destination:String=id if a[0]=="root_enter" else HiddenSites.PASSAGES[id][a[2]]
			var arrival:=centre(destination)+Vector3(0,0,1.1) if a[0]=="root_enter" else root_stair(destination)+Vector3(-1.5,0,0)
			game.dungeon._move(arrival)
		"capital_host":
			game.say(CAPITAL_HOST_LINES[id])
			return true
		"willow_shop":
			game.hud.windows.open("willow_shop")
			return true
		"furnish":
			game.hud.windows.open("home")
			return true
		"lodge":
			game.sfx.play("ui")
			game.hud.windows.open("lodge")
			return true
		"enter":
			if id==Forgotten.ROOM and not Forgotten.eligible(game):
				game._deny("Restore the Skyroot archive and reach level 24 to enter in solo play.")
				return true
			if id==Eternal.ROOM and not Eternal.eligible(game):
				game._deny("Complete Grandmaster Ascension, both Starweft records and the Forbidden Library at level 100.")
				return true
			if id==Grand.ROOM and not Grand.eligible(game):
				game._deny("Grandmaster trials require level 80 and completed Astral mastery in solo play.")
				return true
			if id==Proving.ROOM and not Proving.eligible(game):
				game._deny("Astral trials require level 60, faculty certification and solo play.")
				return true
			if LIST[id].get("capital_local",false) or LIST[id].get("hinterland_local",false):
				var presence:Node=game.shared_presence
				if is_instance_valid(presence) and (presence.connected or presence.connecting or presence.home_active()):
					game._deny("This interior is currently local-only. Return to solo play to enter.")
					return true
				if not game.save_game():
					game._deny("Could not save before entering")
					return true
			if game.in_combat():
				game._deny("Cannot go in while in combat")
				return true
			if id == "bellkeeper_cottage" and not Renaissance.home_owned(game.flags):
				game.hud.windows.open("home")
				return true
			game.dungeon._move(entry_spot(id) + Vector3(0, 0, -0.6))
			if id == "bellkeeper_cottage":
				game.world.room_stream.refresh_home()
		"leave":
			game.dungeon._move(LIST[id].door + Vector3(0, 0, 0.7))
		"inspect":
			if LIST[id].get("hinterland_local",false):
				if not Residents.remember(game,id):
					game._deny("The record could not be saved.")
					return true
			game.say(INSCRIPTIONS[id])
		"gather":
			var n: int = int(a[2])
			var key: String = gather_key(id, n)
			if not game.flags.chests.has(key):
				var previous:Dictionary=game.flags.duplicate(true)
				game.flags.chests.append(key)
				var material_id: String = FINDS[id][0]
				load("res://scripts/items.gd").add(game.flags, material_id, 1)
				if LIST[id].get("hinterland_local",false) and not game.save_game():
					game.flags=previous
					game._deny("Discovery could not be saved")
					return true
				game.say("%s  (+1 %s)" % [FINDS[id][1], load("res://scripts/items.gd").ITEMS[material_id].name])
		"rest":
			for f in game.frogs():
				f.alive = true
				f.hp = f.max_hp
			game.player.mana = game.player.max_mana
			game.say("You rest. The party is restored.")
		"chest":
			game.flags.chests.append(id)
			game.flags.coins += LIST[id].chimes
			game.say("The chest holds %d Chimes." % LIST[id].chimes)
	game.sfx.play("treasure" if a[0]=="chest" else ("loot" if a[0]=="gather" else "quest"))
	game.save_game()
	return true

# ---------- building ----------

static func build_capital_doors(world:Node)->void:
	for id in LIST:
		if not LIST[id].get("capital_local",false):continue
		var pos:Vector3=LIST[id].door
		world._box(pos+Vector3(0,.04,0),Vector3(1.65,.06,.8),world._glow(Color("f2d297"),.65))
		var label:=Label3D.new()
		label.name="Door_"+id
		label.text=LIST[id].name
		label.position=pos+Vector3(0,1.98,.16)
		label.font_size=23
		label.pixel_size=.005
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		label.modulate=Color("ffe4b0")
		label.visibility_range_end=3.5
		world.add_child(label)

static func _capital_room(world:Node,id:String,c:Vector3)->void:
	var civic=load("res://scripts/lebellia_civic_interiors.gd")
	if civic.DETAILS.has(id):
		civic.build(world,id,c)
		return
	var accent:=Color("688d77") if id=="lebellia_hearth" else (Color("557f8b") if id=="lebellia_guildhall" else Color("8b729e"))
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=accent
	var gold:Material=world._glow(Color("efcf8e"),.35)

	for x in [-5.0,5.0]:
		world._box(c+Vector3(x,1.9,-4.15),Vector3(.95,1.35,.10),mat)
		world._box(c+Vector3(x,2.55,-4.07),Vector3(1.08,.12,.16),gold)
	# Wall planters, small lanterns, book/guestbook pedestal. Leave entrance and central aisle clear.
	for x in [-5.25,5.25]:
		world._prop(load("res://art/models/fern.glb"),c+Vector3(x,0,2.6),.65)
		world._prop(load("res://art/models/spirit_lantern.glb"),c+Vector3(x,0,-.2),.55)
	preload("res://scripts/lebellia_environment.gd").prop(world,"record_"+id.trim_prefix("lebellia_"),c+Vector3(0,0,-2.0),1.0,0.0,"royal_interiors")

	var sign:=Label3D.new()
	sign.name="CapitalRoomRecord"
	sign.text="Guestbook" if id=="lebellia_hearth" else ("Charter records" if id=="lebellia_guildhall" else "Disputed ledgers")
	sign.position=c+Vector3(0,1.65,-2)
	sign.font_size=28
	sign.pixel_size=.005
	sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	world.add_child(sign)
	# Individual room identity: hearth comforts, expedition table, or quiet reading.
	var wood:Material=world.mats.wood
	var plaster:Material=world.mats.plaster
	var dark:Material=world.mats.stone

	for x in [-4.6,4.6]:
		world._box(c+Vector3(x,.08,2.9),Vector3(1.8,.03,1.5),mat)
	if id=="lebellia_hearth":
		# Warm decorative hearth on the far side, teacups and benches; no shop.
		if preload("res://scripts/hospitality_detail.gd").architecture(world,"hearth_royal",c+Vector3(4.65,0,-3.52))==null:
			world._box(c+Vector3(4.65,.62,-3.52),Vector3(1.7,1.22,1.25),dark)
			world._box(c+Vector3(4.65,.48,-2.86),Vector3(1.08,.62,.06),world._glow(Color("eaa15f"),1.1))
			world._box(c+Vector3(4.65,1.31,-3.48),Vector3(1.92,.17,1.32),wood)
		world._prop(load("res://art/models/logs.glb"),c+Vector3(3.4,0,-3.25),.45)
		for z in [.36,2.02]:
			world._box(c+Vector3(2.6,.42,z),Vector3(1.25,.12,.34),wood)
			for x in [2.15,3.05]:world._box(c+Vector3(x,.18,z),Vector3(.12,.35,.28),wood)
		for x in [2.18,2.97]:world._cyl(c+Vector3(x,.85,1.2),.10,.12,.17,plaster,8)
		world._prop(load("res://art/models/flowers_gold.glb"),c+Vector3(-5.12,0,.9),.55)
	elif id=="lebellia_guildhall":
		# Chart cloth and brass markers on one table, dispatch folios on the other.
		world._box(c+Vector3(-3,.775,-1.8),Vector3(1.25,.035,.65),plaster)
		for i in 3:
			world._cyl(c+Vector3(-3.35+i*.33,.83,-1.8),.06,.09,.09,gold,6)
			world._box(c+Vector3(3.1,.78+i*.05,-1.85),Vector3(.57,.06,.4),mat)
		for x in [-3.0,3.0]:
			world._box(c+Vector3(x,.42,-.87),Vector3(1.28,.13,.40),wood)
			for dx in [-.43,.43]:world._box(c+Vector3(x+dx,.18,-.87),Vector3(.13,.35,.31),wood)
		world._prop(load("res://art/models/chest.glb"),c+Vector3(4.8,0,2.7),.6)
	else:
		# Colorful book spines and a reading table inside the quiet archive.
		var book_materials:Array[Material]=[]
		for tint in ["a87956","709985","a783b0","c6ac72"]:
			var book:=StandardMaterial3D.new()
			book.albedo_color=Color(tint)
			book_materials.append(book)
		for x in [-4.5,4.5]:
			for z in [-2.7,-.8,1.2]:
				for y in [.6,1.15,1.7]:
					for j in 4:
						world._box(c+Vector3(x-.31+j*.20,y,z+.68),Vector3(.16,.27,.14),book_materials[j])
		_table(world,c+Vector3(2.7,0,1.0))
		world._box(c+Vector3(2.7,.78,1.0),Vector3(.62,.05,.4),plaster)
		world._box(c+Vector3(2.7,.42,1.95),Vector3(1.2,.13,.38),wood)
	# Ambient residents are not shop or guild authorities.
	var resident:=load("res://scripts/willowmere.gd")
	var sheet:String="brewer" if id=="lebellia_hearth" else ("turtle_talla" if id=="lebellia_guildhall" else "owl_archivist")
	resident._resident(world,sheet,capital_host_spot(id),"Innkeeper" if id=="lebellia_hearth" else "Resident steward","CapitalRoomHost")
	var host:=world.get_node_or_null("CapitalRoomHost") as Sprite3D
	if host!=null:preload("res://scripts/capital_species_3d.gd").attach(host,id)


static func build(world: Node) -> void:
	for id in LIST:
		var r: Dictionary = LIST[id]
		if r.get("streamed_door",false):
			if "--qa-eager-rooms" in OS.get_cmdline_user_args():
				world.room_stream.ensure(id)
			continue
		if r.has("house"):
			var roof: Material=world.mats.roof_blue if id in ["moonweave_reading","reedwatch_house","silverwind_herbarium"] else world.mats.roof_red
			world._house(r.door + Vector3(0, 0, -1.9), 3.2, 2.6, 2.4, world.mats.plaster, roof)
			if id in ["sunleaf_tailor","moonweave_reading","reedwatch_house","amber_seedbank","silverwind_herbarium"]:
				world._box(r.door+Vector3(0,.025,1.0),Vector3(2.4,.04,2.6),world.mats.cobble)
				for side in [-1.0,1.0]:
					world._box(r.door+Vector3(side*1.35,.23,-.25),Vector3(.55,.45,.55),world.mats.wood)
					world._cyl(r.door+Vector3(side*1.35,.62,-.25),.18,.24,.38,world._glow(Color("a6d9a0"),.55),6)
				var sign:=Label3D.new()
				sign.text=r.name
				sign.font_size=28
				sign.pixel_size=.005
				sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
				sign.modulate=Color("f5dda4")
				sign.position=r.door+Vector3(0,2.6,-.45)
				world.add_child(sign)
		# a lit doormat marks every way in
		var accent: Color = LodgeLife.LODGES[id].accent if LodgeLife.LODGES.has(id) else Color("ffcf5e")
		world._box(r.door + Vector3(0, 0.03, -0.3), Vector3(1.1, 0.05, 0.6), world._glow(accent, 0.8))
		if LodgeLife.LODGES.has(id):
			world._box(r.door + Vector3(1.02, 1.45, -0.27), Vector3(0.20, 0.32, 0.18), world._glow(accent, 1.25))
		if "--qa-eager-rooms" in OS.get_cmdline_user_args():
			world.room_stream.ensure(id)

static func _room(world: Node, id: String) -> void:
	var c := centre(id)
	var m: Dictionary = world.mats
	var kind: String = LIST[id].kind
	if Bark.ROOMS.has(id):
		preload("res://scripts/bark_cavern_art.gd").build(world,id,c)
		if id==Skyroot.ORRERY:preload("res://scripts/cloudgrove_skyroot_art.gd").orrery(world as Node3D,c)
		# Thin-room props stream with bark rooms too (batch 9/10);
		# this branch returns before the shared prop builds below.
		preload("res://scripts/thin_room_interior_props.gd").build(world,id,c)
		preload("res://scripts/crypt_orrery_b30_interior_props.gd").build(world,id,c)
		return
	if id=="willow_reedmarket":
		var label:=Label3D.new()
		label.text="Reedmarket provisions"
		label.font_size=27
		label.pixel_size=.006
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		label.position=c+Vector3(2.8,1.8,-1.2)
		world.add_child(label)
		world._box(c+Vector3(2.8,.03,-1.2),Vector3(1.3,.06,1.3),world._glow(Color("b5dca0"),.3))
	world._box(c + Vector3(0, -0.5, 0), Vector3(W, 1, D), m.wood)
	world._box(c + Vector3(0, 1.4, -D / 2.0 - 0.25), Vector3(W + 1.0, 2.8, 0.5), m.plaster, true)
	for side in [-1.0, 1.0]:
		world._box(c + Vector3(side * (W / 2.0 + 0.25), 0.9, 0), Vector3(0.5, 1.8, D), m.brick, true)
		world._box(c + Vector3(side * (W / 4.0 + 0.7), 0.15, D / 2.0 + 0.2), Vector3(W / 2.0 - 1.4, 0.3, 0.4), m.brick)
	world._collider(c + Vector3(0, 1, D / 2.0 + 0.2), Vector3(W, 2, 0.4))
	var hospitality=preload("res://scripts/hospitality_detail.gd")
	for x in [-3.5,0.0,3.5]:
		if not hospitality.lodging_model(world,id,c+Vector3(x,1.3,-D/2.0+.07),"window"):
			world._box(c+Vector3(x,1.7,-D/2.0+.02),Vector3(.9,.8,.06),m.window)
	world._box(c + Vector3(0, 0.03, D / 2.0 - 0.7), Vector3(1.6, 0.05, 0.9), world._glow(Color("5ad08a"), 0.9))
	if not LIST[id].get("capital_local",false) and not hospitality.rug(world,id,c):
		world._box(c + Vector3(0, 0.02, 0.3), Vector3(4.2, 0.03, 2.6), m.roof_blue if kind == "lodge" else m.roof_red)

	for x in [-3.4, 3.4]:
		world._light(c + Vector3(x, 2.4, 0.4), Color("ffbe70"), 1.7, 7.5, false)
	if LIST[id].get("capital_local",false):
		preload("res://scripts/royal_room_detail.gd").build(world as Node3D,id,c)
		hospitality.wall_details(world,id,c)
	elif not hospitality.wall_details(world,id,c):
		# Generic shelves belong only to other non-capital rooms.
		for x in [-1.8, 1.8]:
			world._box(c + Vector3(x, 1.0, -D / 2.0 + 0.3), Vector3(1.3, 0.12, 0.45), m.wood)
			for n in 4:
				world._box(c + Vector3(x - 0.45 + n * 0.3, 1.22, -D / 2.0 + 0.3), Vector3(0.18, 0.3, 0.18), world._glow([Color("e0506a"), Color("50a0e0"), Color("e0c050"), Color("60c080")][n], 0.5))

	if AcademyArts.lesson(id)>=0:
		var art_id:=AcademyArts.lesson(id)
		var study_label:=Label3D.new()
		study_label.text=str(AcademyArts.skill(art_id).name)+" | Study at level "+str(AcademySkills.unlock_level(str(art_id)))
		study_label.font_size=26
		study_label.pixel_size=.0048
		study_label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		study_label.modulate=Color("ffe4a6")
		study_label.position=inspect_spot(id)+Vector3(0,1.6,0)
		study_label.visibility_range_end=7.5
		world.add_child(study_label)
	match kind:
		"academy":
			preload("res://scripts/cloudgrove_academy.gd").furnish(world as Node3D,c)
			var desk=preload("res://scripts/cloudgrove_academy_depth.gd").prop(world as Node3D,"scriptorium",c+Vector3(4.7,0,-.6))
			if desk!=null:
				world._collider(c+Vector3(4.7,.5,-.6),Vector3(1.6,1,.82))
			var faculty_label:=Label3D.new()
			faculty_label.text="Faculty correspondence | Dissertation"
			faculty_label.font_size=25
			faculty_label.pixel_size=.0048
			faculty_label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			faculty_label.modulate=Color("ffe4a6")
			faculty_label.position=dissertation_spot()+Vector3(0,1.6,-.5)
			faculty_label.visibility_range_end=7.5
			world.add_child(faculty_label)
		"cloudgrove_residential":
			preload("res://scripts/cloudgrove_residential_art.gd").furnish(world as Node3D,c,id==Homes.HEARTH)
		"willow_row":
			preload("res://scripts/willowmere_row_art.gd").furnish(world as Node3D,c,id==Row.REED)
			var row_sign:=Label3D.new()
			row_sign.text="Row lantern braids" if id==Row.REED else "Heron hearth"
			row_sign.font_size=25
			row_sign.pixel_size=.0048
			row_sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			row_sign.modulate=Color("ffe4a6")
			row_sign.position=inspect_spot(id)+Vector3(0,1.6,-.5)
			row_sign.visibility_range_end=7.5
			world.add_child(row_sign)
		"willow_quay":
			preload("res://scripts/willowmere_quay_art.gd").furnish(world as Node3D,c)
			var quay_sign:=Label3D.new()
			quay_sign.text="Quay lantern ledger"
			quay_sign.font_size=25
			quay_sign.pixel_size=.0048
			quay_sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			quay_sign.modulate=Color("ffe4a6")
			quay_sign.position=inspect_spot(id)+Vector3(0,1.6,-.5)
			quay_sign.visibility_range_end=7.5
			world.add_child(quay_sign)
		"willow_sedge":
			preload("res://scripts/willowmere_sedge_art.gd").furnish(world as Node3D,c)
			var sedge_sign:=Label3D.new()
			sedge_sign.text="Seed ledger"
			sedge_sign.font_size=25
			sedge_sign.pixel_size=.0048
			sedge_sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			sedge_sign.modulate=Color("ffe4a6")
			sedge_sign.position=inspect_spot(id)+Vector3(0,1.6,-.5)
			sedge_sign.visibility_range_end=7.5
			world.add_child(sedge_sign)
		"cloudgrove_forgotten":
			preload("res://scripts/cloudgrove_forgotten_art.gd").furnish(world as Node3D,c)
		"cloudgrove_skyroot":
			preload("res://scripts/cloudgrove_skyroot_art.gd").furnish(world as Node3D,c)
		"cloudgrove_festival":
			preload("res://scripts/cloudgrove_festival_art.gd").furnish(world as Node3D,c)
			var sign:=Label3D.new()
			sign.text="Festival register"
			sign.font_size=25
			sign.pixel_size=.0048
			sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			sign.modulate=Color("ffe4a6")
			sign.position=inspect_spot(id)+Vector3(0,1.6,-.5)
			sign.visibility_range_end=7.5
			world.add_child(sign)
		"cloudgrove_royal":
			preload("res://scripts/cloudgrove_royal_art.gd").furnish(world as Node3D,c)
			var sign:=Label3D.new()
			sign.text="Royal register of service"
			sign.font_size=25
			sign.pixel_size=.0048
			sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			sign.modulate=Color("ffe4a6")
			sign.position=inspect_spot(id)+Vector3(0,1.6,-.5)
			sign.visibility_range_end=7.5
			world.add_child(sign)
		"cloudgrove_harbor":
			preload("res://scripts/cloudgrove_harbor_art.gd").furnish(world as Node3D,c,id==Harbor.HARBOR)
			var sign:=Label3D.new()
			sign.text="Harbor manifest office" if id==Harbor.HARBOR else "Nursery dispatch desk"
			sign.font_size=25
			sign.pixel_size=.0048
			sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			sign.modulate=Color("ffe4a6")
			sign.position=inspect_spot(id)+Vector3(0,1.6,-.5)
			sign.visibility_range_end=7.5
			world.add_child(sign)
		"cloudgrove_civic":
			preload("res://scripts/cloudgrove_civic_art.gd").furnish(world as Node3D,c,id==Civic.COMMONS)
			for spot in [inspect_spot(id)] if id==Civic.COMMONS else [inspect_spot(id),c+Vector3(3.7,0,-1.35)]:
				var sign:=Label3D.new()
				sign.text="Civic dispatch" if spot==inspect_spot(id) else "Windwright supplies"
				sign.font_size=25
				sign.pixel_size=.0048
				sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
				sign.modulate=Color("ffe4a6")
				sign.position=spot+Vector3(0,1.6,-.5)
				sign.visibility_range_end=7.5
				world.add_child(sign)
		"eternal_trial","eternal_library":
			preload("res://scripts/eternal_art.gd").furnish(world as Node3D,c,kind=="eternal_library")
			var sign:=Label3D.new()
			sign.text="Suppressed folio" if kind=="eternal_library" else "Reliquary of the Final Accord"
			sign.font_size=26
			sign.pixel_size=.0048
			sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			sign.modulate=Color("ffe4a6")
			sign.position=(inspect_spot(id) if kind=="eternal_library" else c+Vector3(3,0,-1.95))+Vector3(0,1.6,-.5)
			sign.visibility_range_end=7.5
			world.add_child(sign)
		"grandmaster_trial":
			preload("res://scripts/grandmaster_art.gd").furnish(world as Node3D,c)
		"astral_proving":
			preload("res://scripts/astral_proving_art.gd").furnish(world as Node3D,c)
		"academy_orders":
			var depth=preload("res://scripts/cloudgrove_academy_depth.gd")
			for x in [-4.4,4.4]:
				depth.prop(world as Node3D,"scrollrack",c+Vector3(x,0,-3.2))
				world._collider(c+Vector3(x,.5,-3.2),Vector3(1.55,1,.68))
			for x in [-3.2,3.2]:
				depth.prop(world as Node3D,"banner",c+Vector3(x,0,.2))
				world._collider(c+Vector3(x,.5,.2),Vector3(.56,1,.50))
			depth.prop(world as Node3D,"scriptorium",c+Vector3(0,0,-2.7))
			world._collider(c+Vector3(0,.5,-2.7),Vector3(1.6,1,.82))
			var sign:=Label3D.new()
			sign.text="Faculty review | Order regalia commissions"
			sign.font_size=26
			sign.pixel_size=.0048
			sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			sign.modulate=Color("ffe4a6")
			sign.position=inspect_spot(id)+Vector3(0,1.6,-.5)
			sign.visibility_range_end=7.5
			world.add_child(sign)
		"academy_depth":
			preload("res://scripts/cloudgrove_academy_depth.gd").furnish(world as Node3D,id,c)
		"inn", "lodge":
			for n in (3 if kind == "inn" else 1):
				var bed := c + Vector3(-W / 2.0 + 1.1 + n * 1.5, 0, -D / 2.0 + 1.5)
				if not hospitality.lodging_model(world,id,bed,"bed"):
					world._box(bed+Vector3(0,.25,0),Vector3(1.1,.5,2),m.wood,true)
					world._box(bed+Vector3(0,.55,.15),Vector3(1,.14,1.5),m.roof_blue)
					world._box(bed+Vector3(0,.6,-.75),Vector3(.8,.18,.4),m.plaster)

			if not preload("res://scripts/hospitality_detail.gd").room(world,id,c+Vector3(2.6,0,1.2)):
				_table(world,c+Vector3(2.6,0,1.2))
			if kind == "lodge":
				LodgeLife.furnish(world, id, c)
			preload("res://scripts/lodging_patrons.gd").attach(world,id,c,preload("res://scripts/lite.gd").on())
		"store":
			world._box(c + Vector3(1.6, 0.5, -1.4), Vector3(3.4, 1.0, 0.8), m.wood, true)
			for p in [Vector3(-4.8, 0.4, -3.2), Vector3(-4.0, 0.4, -3.4), Vector3(-4.6, 1.2, -3.3), Vector3(4.9, 0.4, -3.2), Vector3(4.9, 0.4, 1.8)]:
				world._box(c + p, Vector3(0.75, 0.75, 0.75), m.wood, true)
		"smithy":
			world._box(c + Vector3(-3.8, 0.7, -3.2), Vector3(2.2, 1.4, 1.4), m.stone, true)
			world._box(c + Vector3(-3.8, 0.7, -2.45), Vector3(0.9, 0.6, 0.1), world._glow(Color("ff7020"), 3.0))
			world._box(c + Vector3(-1.2, 0.4, -1.2), Vector3(0.5, 0.8, 0.5), m.wood, true)
			world._box(c + Vector3(-1.2, 0.92, -1.2), Vector3(1.0, 0.24, 0.45), m.stone)
			_table(world, c + Vector3(3.6, 0, -1.6))
		"brewery":
			for x in [-3.8, -1.9]:
				world._cyl(c + Vector3(x, 0.55, -3.0), 0.75, 0.65, 1.1, m.stone, 12)
				world._cyl(c + Vector3(x, 1.12, -3.0), 0.6, 0.6, 0.04, world._glow(Color("60e0b0"), 1.6), 12)
				world._collider(c + Vector3(x, 0.5, -3.0), Vector3(1.4, 1, 1.4))
			for z in [-1.6, 0.2, 2.0]:
				world._cyl(c + Vector3(5.1, 0.55, z), 0.5, 0.5, 1.1, m.wood, 10)
				world._collider(c + Vector3(5.1, 0.5, z), Vector3(1.0, 1, 1.0))
		"hall":
			world._box(c + Vector3(0, 0.15, -3.3), Vector3(3.2, 0.3, 1.8), m.stone)
			world._box(c + Vector3(0, 1.1, -3.9), Vector3(1.4, 2.0, 0.4), world._glow(Color("ffd36a"), 0.6), true)
			for x in [-4.4, 4.4]:
				for z in [-2.6, 0.8]:
					world._cyl(c + Vector3(x, 1.3, z), 0.35, 0.4, 2.6, m.plaster, 10)
					world._collider(c + Vector3(x, 0.5, z), Vector3(0.8, 1, 0.8))
				world._box(c + Vector3(x * 0.55, 1.9, -D / 2.0 + 0.1), Vector3(0.7, 1.6, 0.06), world._glow(Color("5a8cff"), 0.8))
		"guild":
			_table(world, c + Vector3(-3.0, 0, -1.8))
			_table(world, c + Vector3(3.0, 0, -1.8))
			for p in [Vector3(-5.0, 0.4, -3.4), Vector3(5.0, 0.4, -3.4), Vector3(5.0, 0.4, 1.6)]:
				world._box(c + p, Vector3(0.75, 0.75, 0.75), m.wood, true)
		"home":
			var cot := c + Vector3(-4.6, 0, -3.0)
			world._box(cot + Vector3(0, 0.25, 0), Vector3(1.1, 0.5, 2.0), m.wood, true)
			world._box(cot + Vector3(0, 0.55, 0.15), Vector3(1.0, 0.14, 1.5), m.roof_blue)
			_table(world, c + Vector3(2.8, 0, -1.2))
			if id == "bellkeeper_cottage":
				var sign := Label3D.new()
				sign.text = "Furnishing bench"
				sign.position = c + Vector3(0,1.8,-1.0)
				sign.font_size = 32
				sign.pixel_size = 0.006
				sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
				world.add_child(sign)
		"greenhouse":
			# Terraced beds and gentle bioluminescent shoots.
			for x in [-4.8, 4.8]:
				for z in [-2.5, 0.2, 2.4]:
					world._box(c + Vector3(x, 0.4, z), Vector3(1.2, 0.65, 1.3), m.wood)
					for p in [-0.28, 0.28]:
						world._cyl(c + Vector3(x + p, 0.95, z), 0.18, 0.25, 0.5, world._glow(Color("97ddb9"), 0.7), 6)
			world._box(c + Vector3(0, 2.3, -3.9), Vector3(3.8, 0.35, 0.2), world._glow(Color("c1efbd"), 0.9))
		"bellhouse":
			# Instruments of sky-craft and a central tuning plinth.
			for x in [-3.8, 3.8]:
				world._cyl(c + Vector3(x, 1.3, -1.5), 0.14, 0.14, 2.6, m.wood, 6)
				world._cyl(c + Vector3(x, 2.05, -1.5), 0.45, 0.65, 0.75, world._glow(Color("f7d47a"), 0.65), 10)
			world._box(c + Vector3(0, 0.45, -3.35), Vector3(2.5, 0.9, 0.9), m.stone)
			world._box(c + Vector3(0, 1.15, -3.35), Vector3(1.7, 0.5, 0.65), m.roof_blue)
		"atelier":
			# Kite diagrams, finished sails, and a pair of workbenches.
			for x in [-3.9, 3.9]:
				_table(world, c + Vector3(x, 0, -1.8))
				for y in [1.3, 2.0]:
					world._box(c + Vector3(x * 0.7, y, -4.15), Vector3(1.2, 0.45, 0.05), world._glow(Color("c8b1ff") if x < 0 else Color("9fdfe8"), 0.5))
			for x in [-3.6, 3.6]:
				world._box(c + Vector3(x, 1.6, 3.45), Vector3(1.5, 2.2, 0.06), m.roof_blue)
		"observatory":
			# A brass sky-lens, radial star disks and hanging charts.
			world._cyl(c + Vector3(3.7, 0.55, -1.7), 1.0, 1.0, 1.1, m.stone, 12)
			world._cyl(c + Vector3(3.7, 1.55, -1.7), 0.3, 0.46, 0.7, world._glow(Color("a5d4ff"), 0.7), 12)
			for x in [-3.7, -2.2]:
				world._cyl(c + Vector3(x, 0.65, -2.8), 0.4, 0.55, 1.25, m.wood, 9)
			world._box(c + Vector3(-2.6, 2.0, -4.1), Vector3(3.1, 1.4, 0.08), m.roof_blue)
		"archive":
			# Sky ledgers, old routes, stacked books and a navigator's globe.
			for x in [-4.5, 4.5]:
				for z in [-2.7, -0.8, 1.2]:
					world._box(c + Vector3(x, 1.2, z), Vector3(1.0, 1.9, 1.1), m.wood)
					for y in [0.6, 1.15, 1.7]:
						world._box(c + Vector3(x, y, z + 0.58), Vector3(0.75, 0.3, 0.12), world._glow(Color("b1c6dc"), 0.25))
			world._cyl(c + Vector3(3, 0.65, -3), 0.8, 0.8, 1.2, m.stone, 10)
			world._cyl(c + Vector3(3, 1.55, -3), 0.5, 0.5, 0.3, world._glow(Color("b7e0ff"), 0.8), 10)
		"mill":
			world._cyl(c + Vector3(-3.4, 0.3, -2.2), 1.2, 1.3, 0.6, m.stone, 14)
			world._cyl(c + Vector3(-3.4, 0.75, -2.2), 1.0, 1.0, 0.3, m.stone, 14)
			world._cyl(c + Vector3(-3.4, 1.8, -2.2), 0.12, 0.12, 2.0, m.wood, 6)
			world._collider(c + Vector3(-3.4, 0.5, -2.2), Vector3(2.4, 1, 2.4))
			for p in [Vector3(3.8, 0.35, -3.2), Vector3(4.6, 0.35, -2.7), Vector3(4.2, 0.9, -3.1)]:
				world._box(c + p, Vector3(0.8, 0.65, 0.6), m.plaster, true)
	# QA 2026-12-22: room-kit hooks load() lazily, not preload() --
	# 44 kits parsed at title blew the startup closure ceiling
	# (369 gd > 345, main_startup_load_smoke). First room entry
	# loads+caches them; title/boot parses none.
	load("res://scripts/chimecross_interior_props.gd").build(world,id,c)
	load("res://scripts/willowmere_interior_props.gd").build(world,id,c)
	load("res://scripts/cloudgrove_interior_props.gd").build(world,id,c)
	load("res://scripts/lodge_interior_props.gd").build(world,id,c)
	load("res://scripts/cloudgrove_b2_interior_props.gd").build(world,id,c)
	load("res://scripts/sunleaf_interior_props.gd").build(world,id,c)
	load("res://scripts/hinterland_interior_props.gd").build(world,id,c)
	load("res://scripts/hinterland_b2_interior_props.gd").build(world,id,c)
	load("res://scripts/wardrobe_interior_props.gd").build(world,id,c)
	load("res://scripts/lebellia_civic_b2_props.gd").build(world,id,c)
	load("res://scripts/lebellia_civic_b3_props.gd").build(world,id,c)
	load("res://scripts/lebellia_civic_b4_props.gd").build(world,id,c)
	load("res://scripts/lebellia_civic_b5_props.gd").build(world,id,c)
	load("res://scripts/lebellia_civic_b6_props.gd").build(world,id,c)
	load("res://scripts/lebellia_civic_b7_props.gd").build(world,id,c)
	load("res://scripts/cloudgrove_b3_interior_props.gd").build(world,id,c)
	load("res://scripts/cloudgrove_academy_b4_props.gd").build(world,id,c)
	load("res://scripts/thin_room_interior_props.gd").build(world,id,c)
	load("res://scripts/willowmere_b2_interior_props.gd").build(world,id,c)
	load("res://scripts/willowmere_b3_interior_props.gd").build(world,id,c)
	load("res://scripts/willowmere_b4_interior_props.gd").build(world,id,c)
	load("res://scripts/cloudgrove_b5_interior_props.gd").build(world,id,c)
	load("res://scripts/cloudgrove_b6_interior_props.gd").build(world,id,c)
	load("res://scripts/cloudgrove_b7_interior_props.gd").build(world,id,c)
	load("res://scripts/cloudgrove_b8_interior_props.gd").build(world,id,c)
	load("res://scripts/cloudgrove_b9_interior_props.gd").build(world,id,c)
	load("res://scripts/cloudgrove_b10_interior_props.gd").build(world,id,c)
	load("res://scripts/driftglass_moonweave_b12_interior_props.gd").build(world,id,c)
	load("res://scripts/amber_dewdrift_b11_interior_props.gd").build(world,id,c)
	load("res://scripts/netmender_reedwatch_b13_interior_props.gd").build(world,id,c)
	load("res://scripts/smithy_throne_b14_interior_props.gd").build(world,id,c)
	load("res://scripts/silverwind_kitefen_b15_interior_props.gd").build(world,id,c)
	load("res://scripts/hearth_marsh_b16_interior_props.gd").build(world,id,c)
	load("res://scripts/bramble_clover_b17_interior_props.gd").build(world,id,c)
	load("res://scripts/oldroot_moonreed_b18_interior_props.gd").build(world,id,c)
	load("res://scripts/shellsong_tideglass_b19_interior_props.gd").build(world,id,c)
	load("res://scripts/perch_zephyr_b20_interior_props.gd").build(world,id,c)
	load("res://scripts/lapis_sage_b21_interior_props.gd").build(world,id,c)
	load("res://scripts/aerie_windwright_b22_interior_props.gd").build(world,id,c)
	load("res://scripts/celestial_gardens_b23_interior_props.gd").build(world,id,c)
	load("res://scripts/convocation_proving_b24_interior_props.gd").build(world,id,c)
	load("res://scripts/library_palace_b25_interior_props.gd").build(world,id,c)
	load("res://scripts/grandmaster_aerie_b26_interior_props.gd").build(world,id,c)
	load("res://scripts/festival_skyroot_b27_interior_props.gd").build(world,id,c)
	load("res://scripts/citadel_aether_b28_interior_props.gd").build(world,id,c)
	load("res://scripts/starweft_nimbus_b29_interior_props.gd").build(world,id,c)
	load("res://scripts/chimecross_b3_interior_props.gd").build(world,id,c)
	load("res://scripts/lodge_b2_interior_props.gd").build(world,id,c)
	load("res://scripts/lodge_b3_interior_props.gd").build(world,id,c)
	load("res://scripts/hinterland_b3_interior_props.gd").build(world,id,c)
	load("res://scripts/chimecross_interiors_b2_props.gd").build(world,id,c)
	if LIST[id].get("capital_local",false):_capital_room(world,id,c)
	if LIST[id].get("hinterland_local",false):
		preload("res://scripts/hinterland_architecture.gd").room_details(world,id,c)
		Residents.dress(world as Node3D,id,c)
		for cavern in Bark.ROOMS:
			if id in Bark.ROOMS[cavern].links:
				preload("res://scripts/bark_cavern_art.gd").entrance(world,Bark.portal(c,HiddenSites.PASSAGES.has(id)),Bark.ROOMS[cavern].name)


	if FINDS.has(id):
		for n in 2:
			var found_at: Vector3 = gather_spot(id, n)
			world._box(found_at + Vector3(0, 0.19, 0), Vector3(0.85, 0.34, 0.7), m.wood)
			world._box(found_at + Vector3(0, 0.42, 0), Vector3(0.42, 0.13, 0.4), world._glow(Color("9fdff4") if id == "driftglass" else Color("b6e6ae"), 0.8))
	if LIST[id].has("chimes"):
		var at_chest := chest_spot(id) + Vector3(0, 0, -0.7)
		world._box(at_chest + Vector3(0, 0.3, 0), Vector3(0.9, 0.55, 0.6), m.wood, true)
		world._box(at_chest + Vector3(0, 0.62, 0), Vector3(0.95, 0.14, 0.65), world._glow(Color("ffcf5e"), 1.2))

static func _table(world: Node, at: Vector3) -> void:
	world._box(at + Vector3(0, 0.7, 0), Vector3(1.6, 0.12, 1.0), world.mats.wood)
	for x in [-0.65, 0.65]:
		world._box(at + Vector3(x, 0.35, 0), Vector3(0.12, 0.7, 0.8), world.mats.wood)
	world._box(at + Vector3(0.1, 0.9, 0), Vector3(0.22, 0.28, 0.22), world._glow(Color("ffe29a"), 1.4))
	world._collider(at + Vector3(0, 0.5, 0), Vector3(1.6, 1, 1.0))
