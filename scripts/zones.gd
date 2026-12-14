extends RefCounted
## The Far Reaches east of the Storm Crown, and every dungeon. Add a zone or a dungeon here.

const Biome := preload("res://scripts/biome.gd")
const WIDTH := 60.0
const DEPTH := 50.0
const EAST := 290.0                     # the map's eastern edge
const ROAD_Z := 36.0                    # the two long roads run at -36 and +36
const CROSS_ROADS := [140.0, 200.0, 260.0]

## "at" is the zone's north-west corner. "weather" is a key of Weather.INFO.
const LIST := [
	{"name": "Reedmarsh", "at": Vector2(110, -50), "level": 12, "weather": "rain", "mote": Color("b8e070"), "map": Color("4a6a3a"),
		"ground": ["4c6b38", "6e8a46", "d8f0a0"], "trees": ["willow", "mossy_rock"], "flora": ["fern", "flowers_gold", "lilypad"],
		"light": Color("d8f070"), "tint": Color(0.9, 1.15, 0.7), "prefix": "Marsh", "foes": ["imp", "golem", "bat", "imp", "golem", "wisp", "snarl", "imp", "golem"]},
	{"name": "Amber Fields", "at": Vector2(110, 0), "level": 17, "weather": "wind", "mote": Color("ffc060"), "map": Color("8a6a2a"),
		"ground": ["9a7a2a", "c09a3a", "ffe8a0"], "trees": ["gold_tree", "mossy_rock"], "flora": ["flowers_gold", "flowers_pink", "fern"],
		"light": Color("ffc060"), "tint": Color(1.2, 1.0, 0.65), "prefix": "Amber", "foes": ["beetle", "golem", "imp", "beetle", "bat", "golem", "knell", "beetle", "golem"]},
	{"name": "Glasswater Shore", "at": Vector2(170, -50), "level": 22, "weather": "frost", "mote": Color("a8e8ff"), "map": Color("5a8aa0"),
		"ground": ["7aa0b0", "a8ccd8", "ffffff"], "trees": ["snow_tree", "ice_spire"], "flora": ["flowers_blue", "ice_spire", "lilypad"],
		"light": Color("90e0ff"), "tint": Color(0.7, 1.05, 1.35), "prefix": "Glass", "foes": ["wisp", "bat", "golem", "wisp", "beetle", "bat", "shrill", "wisp", "golem"]},
	{"name": "Emberdeep", "at": Vector2(170, 0), "level": 28, "weather": "drought", "mote": Color("ff8a40"), "map": Color("7a3a2a"),
		"ground": ["4a2a26", "7a3e2a", "ff9a40"], "trees": ["dead_tree", "mossy_rock"], "flora": ["shroom_amber", "crystals"],
		"light": Color("ff7030"), "tint": Color(1.45, 0.75, 0.55), "prefix": "Ember", "foes": ["golem", "imp", "beetle", "golem", "bat", "imp", "knell", "golem", "snarl"]},
	{"name": "Starfall Heights", "at": Vector2(230, -50), "level": 34, "weather": "wind", "mote": Color("c8b0ff"), "map": Color("4a3a7a"),
		"ground": ["3a3468", "5a4e90", "ffffff"], "trees": ["ice_spire", "float_rock"], "flora": ["flowers_blue", "flowers_pink", "shroom_violet"],
		"light": Color("b090ff"), "tint": Color(1.05, 0.85, 1.45), "prefix": "Star", "foes": ["bat", "wisp", "beetle", "bat", "wisp", "golem", "shrill", "beetle", "knell"]},
	{"name": "The Silent Root", "at": Vector2(230, 0), "level": 42, "weather": "fog", "mote": Color("9090a8"), "map": Color("2a2a34"),
		"ground": ["23202c", "36323e", "8a80a8"], "trees": ["dead_tree", "root_arch"], "flora": ["shroom_violet", "fern"],
		"light": Color("8870c0"), "tint": Color(0.65, 0.6, 0.85), "prefix": "Hushed", "foes": ["golem", "wisp", "beetle", "knell", "snarl", "golem", "shrill", "golem", "knell"]},
]

## Where a zone's creatures stand, from its north-west corner. The ninth is an elder.
const SPOTS := [Vector2(8, 8), Vector2(18, 22), Vector2(14, 44), Vector2(42, 6), Vector2(46, 24), Vector2(46, 44), Vector2(10, 30), Vector2(52, 18), Vector2(40, 22),
	Vector2(24, 12), Vector2(30, 34), Vector2(52, 34), Vector2(32, 16), Vector2(22, 42), Vector2(36, 12)]
const ELDER := 8

# Replace three repeat encounters in each region without moving any spawn points.
const ROOTWILD := {
	"Emberdeep": {10: "kilnback", 11: "kilnback", 13: "kilnback"},
	"Starfall Heights": {10: "starspool", 11: "starspool", 13: "starspool"},
	"The Silent Root": {10: "hushbloom", 11: "hushbloom", 13: "hushbloom"},
	"Reedmarsh": {10: "lanternsnail", 11: "lanternsnail", 13: "lanternsnail"},
	"Glasswater Shore": {10: "rimehare", 11: "rimehare", 13: "rimehare"},
}

static func foe_at(zone: Dictionary, index: int) -> String:
	return ROOTWILD.get(zone.name, {}).get(index, zone.foes[index % zone.foes.size()])

## "floors" 0 climbs for ever. Arena n stands at x = 60n, far south of the map.
const DUNGEONS := {
	"frostbell":{"name":"Frostbell Spire","slot":8,"door":Vector3(430,0,-119),"floors":3,"level":20,"color":Color("9bbbe3"),"foes":["wisp","rimehare","bat","golem"],"boss":"rimewarden"},
	"silvercistern":{"name":"Silvervine Cistern","slot":9,"door":Vector3(530,0,-119),"floors":3,"level":24,"color":Color("75c9ba"),"foes":["rainwick","lanternsnail","wisp","golem"],"boss":"fogwarden"},
	"amberreliquary":{"name":"Amberdeep Reliquary","slot":10,"door":Vector3(330,0,-9),"floors":4,"level":28,"color":Color("dba65d"),"foes":["beetle","golem","kilnback","imp"],"boss":"stormwarden"},
	"severedroot":{"name":"The Severed Root","slot":11,"door":Vector3(430,0,221),"floors":4,"level":32,"color":Color("a995c9"),"foes":["echoburl","hushbloom","knell","golem"],"boss":"boss"},
	"belfry": {"name": "Hollow Belfry", "slot": 0, "door": Vector3(5.2, 0, 4.2), "floors": 0, "level": 1, "color": Color("7a4ad0"),
		"foes": ["imp", "bat", "golem", "beetle", "wisp"], "boss": ""},
	"sunken": {"name": "Sunken Hollow", "slot": 1, "door": Vector3(150, 0, -41), "floors": 3, "level": 12, "color": Color("4ab06a"),
		"foes": ["imp", "golem", "wisp"], "boss": "fogwarden"},
	"vault": {"name": "Amber Vault", "slot": 2, "door": Vector3(150, 0, 31), "floors": 4, "level": 18, "color": Color("d09a30"),
		"foes": ["beetle", "golem", "imp"], "boss": "boss"},
	"caverns": {"name": "Glass Caverns", "slot": 3, "door": Vector3(210, 0, -41), "floors": 4, "level": 24, "color": Color("50b0e0"),
		"foes": ["wisp", "bat", "golem"], "boss": "rimewarden"},
	"forge": {"name": "Cinder Forge", "slot": 4, "door": Vector3(210, 0, 31), "floors": 5, "level": 31, "color": Color("e06030"),
		"foes": ["golem", "imp", "beetle"], "boss": "boss"},
	"undercroft": {"name": "Skyroot Undercroft", "slot": 6, "door": Vector3(22, 0, -195), "floors": 4, "level": 10, "color": Color("60c8e0"),
		"foes": ["bat", "wisp", "golem"], "boss": "rimewarden"},
	"siltvault":{"name":"Siltbound Vault","slot":7,"door":Vector3(-100,0,-157),"floors":3,"level":14,"color":Color("67b7ac"),"foes":["rainwick","echoburl","lanternsnail"],"boss":"fogwarden"},
	"deep": {"name": "Unrung Deep", "slot": 5, "door": Vector3(270, 0, 31), "floors": 6, "level": 44, "color": Color("6a50a0"),
		"foes": ["golem", "wisp", "beetle", "bat"], "boss": "stormwarden"},
}

static func rect(z: Dictionary) -> Rect2:
	return Rect2(z.at, Vector2(WIDTH, DEPTH))

## The far zone holding this point, or {}.
static func at(p: Vector3) -> Dictionary:
	if p.x <= 100.0 or p.z > 80.0:
		return {}
	return named(Biome.land(p))

static func named(name: String) -> Dictionary:
	for z in LIST:
		if z.name == name:
			return z
	return {}

static func road_z(z: Dictionary) -> float:
	return -ROAD_Z if z.at.y < 0.0 else ROAD_Z

static func waystone(z: Dictionary) -> Vector3:
	return Vector3(z.at.x + 25.0, 0, road_z(z) - 1.8)

static func spawn_at(z: Dictionary, i: int) -> Vector3:
	return Vector3(z.at.x + SPOTS[i].x, 0, z.at.y + SPOTS[i].y)

static func spawn_level(z: Dictionary, i: int) -> int:
	return z.level + (2 if SPOTS[i].x > 30.0 else 0)

static func arena(id: String) -> Vector3:
	return Vector3(60.0 * DUNGEONS[id].slot, 0, 110)

## Which arena a point south of the map belongs to.
static func arena_name(p: Vector3) -> String:
	var slot := roundi(p.x / 60.0)
	for id in DUNGEONS:
		if DUNGEONS[id].slot == slot:
			return DUNGEONS[id].name
	return DUNGEONS.belfry.name
