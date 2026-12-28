extends RefCounted
## Each region of the map has its own weather. You walk into it; nobody switches it.

const Zones := preload("res://scripts/zones.gd")
const Biome := preload("res://scripts/biome.gd")
const Interiors := preload("res://scripts/interiors.gd")
const Cloudgrove := preload("res://scripts/cloudgrove.gd")
const Willowmere := preload("res://scripts/willowmere.gd")

const INFO := {
	"clear": {"name": "Clear dusk", "tip": "Calm. Healing +25%.", "color": Color("ffe08a")},
	"drought": {"name": "Drought", "tip": "Parched air around the tower.", "color": Color("ffb060")},
	"wind": {"name": "Wind", "tip": "Shots reach 25% farther. Fliers falter.", "color": Color("8af0c0")},
	"rain": {"name": "Rain", "tip": "Thunder +40%, fire -35%.", "color": Color("7ac8ff")},
	"fog": {"name": "Fog", "tip": "Creatures notice you late.", "color": Color("c8b8ff")},
	"frost": {"name": "Snow", "tip": "Frost and Echo +25%.", "color": Color("cfeaff")},
	"storm": {"name": "Thunderstorm", "tip": "Rain and gales together.", "color": Color("6aa0ff")},
}

## pixelfx sprite sheets per weather (art/vfx). Used by main.gd for weathers that have no particles.
const FX := {
	"clear": "weather/god-rays/god-rays",
	"drought": "weather/fireflies/fireflies",
	"wind": "weather/falling-leaves/falling-leaves",
	"fog": "weather/fog/fog",
	"rain": "weather/rain/rain",
	"frost": "weather/snow/snow",
	"storm": "weather/storm/storm",
}

static func fx_sheet(w: String) -> String:
	var id: String=FX.get(w,"")
	if OS.has_feature("web") and w in ["fog","wind"]:
		return "optional/fog" if w=="fog" else "optional/falling-leaves"
	if OS.has_feature("web") and w in ["clear","drought"]:
		return "optional/god-rays" if w=="clear" else "optional/fireflies"
	return id

## Sky, fog, sun and particles for each weather:
## ambient colour, ambient energy, sun colour, sun energy, fog density, fog albedo.
const LOOKS := {
	"clear": [Color("5a6cc4"), 0.7, Color("ffc7a6"), 0.85, 0.008, Color("8f93c4")],
	"drought": [Color("a07a70"), 0.7, Color("ffc080"), 1.3, 0.007, Color("d8a878")],
	"wind": [Color("6a86b4"), 0.75, Color("eef2d0"), 1.1, 0.006, Color("a8c8a8")],
	"rain": [Color("5a70b8"), 1.1, Color("aac4f0"), 0.7, 0.016, Color("6a80b0")],
	"fog": [Color("7a78a8"), 0.85, Color("c8c0ff"), 0.4, 0.045, Color("b8b4d8")],
	"frost": [Color("8aa8d8"), 0.8, Color("e0f0ff"), 0.8, 0.014, Color("c0d4f0")],
	"storm": [Color("5058a0"), 1.2, Color("a0b4f0"), 0.65, 0.022, Color("50609a")],
}
## Cosmetic zone variants over the same fixed weather. Willowmere's fog is murkier and
## greener than the upland fog banks; the fog mechanic (creatures notice you late) is unchanged.
const ZONE_LOOKS := {
	"Willowmere|fog": [Color("9bbba0"), 1.28, Color("fff0c8"), 1.0, 0.047, Color("d2e4c6")],
}
static func look(w: String, zone: String) -> Array:
	var key:=zone+"|"+w
	if ZONE_LOOKS.has(key):
		return ZONE_LOOKS[key]
	return LOOKS.get(w,LOOKS["clear"])
## zone_at runs for every awake actor each physics frame; look the story scripts up once.
## (load, not preload: these scripts reach back to this one.)
static var _scripts := {}
static func _script(path: String) -> GDScript:
	if not _scripts.has(path):
		_scripts[path] = load(path)
	return _scripts[path]

## The full standalone Windows export has immutable core geography and
## resident region catalog. Never reuse a classification across a different
## exact Vector3 or in browser/deferred-pack sessions. This is not a rounded
## spatial cache: arbitrarily close points at a boundary remain distinct.
const ZONE_CACHE_LIMIT := 512
static var _zone_cache: Dictionary = {}
static var _zone_cache_keys: Array[Vector3] = []
static var _zone_cache_next := 0
static var _zone_cache_policy_checked := false
static var _zone_cache_allowed := false

static func _can_use_zone_cache() -> bool:
	if _zone_cache_policy_checked:
		return _zone_cache_allowed
	_zone_cache_policy_checked = true
	if not OS.has_feature("standalone_saga") or OS.has_feature("web"):
		return false
	# A native QA deferred mount can introduce a not-yet-resident resource.
	# Stay on the uncached source path for the entire such process.
	for arg in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		if arg.begins_with("--later-pack=") or arg.begins_with("--optional-packs="):
			return false
	var exterior = _script("res://scripts/underroot/exterior_story.gd")
	_zone_cache_allowed = not exterior.catalog().is_empty()
	return _zone_cache_allowed

static func zone_at(p: Vector3) -> String:
	if _can_use_zone_cache():
		return _zone_at_cached(p)
	return _zone_at_uncached(p)

static func _zone_at_cached(p: Vector3) -> String:
	if not p.is_finite():
		return _zone_at_uncached(p)
	if _zone_cache.has(p):
		return _zone_cache[p]
	var result := _zone_at_uncached(p)
	# Bounded FIFO eviction: a walk cannot grow a session-wide position map.
	# Stationary actors retain exact hits; eviction changes performance only.
	if _zone_cache_keys.size() < ZONE_CACHE_LIMIT:
		_zone_cache_keys.append(p)
	else:
		_zone_cache.erase(_zone_cache_keys[_zone_cache_next])
		_zone_cache_keys[_zone_cache_next] = p
		_zone_cache_next = (_zone_cache_next + 1) % ZONE_CACHE_LIMIT
	_zone_cache[p] = result
	return result

static func _zone_at_uncached(p: Vector3) -> String:
	var plains=_script("res://scripts/underroot/great_plains_story.gd")
	var exterior=_script("res://scripts/underroot/exterior_story.gd")
	var beyond:String=exterior.at(p)
	if plains.enabled() and beyond!="":return exterior.region(beyond).name
	var wind=_script("res://scripts/underroot/windgrass_story.gd")
	if plains.enabled() and wind.holds(p):return wind.NAME
	if plains.enabled() and plains.holds(p):return plains.NAME
	var routes=preload("res://scripts/underroot/routes.gd")
	var candidate:=routes.at(p)
	if candidate!="" and routes.enabled():return routes.NAMES[candidate]
	if preload("res://scripts/lebellia.gd").holds(p):return "Lebellia"
	var outer=_script("res://scripts/lebellia_outskirts.gd")
	var id:String=outer.at(p)
	if id!="":return outer.name_of(id)
	var ring=_script("res://scripts/lebellia_ring.gd")
	var rid:String=ring.at(p)
	if rid!="":return ring.name_of(rid)
	if Willowmere.holds(p):
		return Willowmere.NAME
	if Cloudgrove.holds(p):
		return Cloudgrove.NAME
	var room := Interiors.at(p)
	if room != "":
		return Interiors.LIST[room].name
	if p.z > 80.0:
		return Zones.arena_name(p)
	if preload("res://scripts/hinterland_data.gd").home_holds(p):return "Chimecross"
	return Biome.land(p)

## `restored` is true once the Parched Warden has fallen: the drought ends.
## of_zone is pure: map names/catalogue are static, and restored is the
## complete gameplay input. Separate caches keep the drought/rain transition
## immediate and save/profile independent. Unknown names retain the fallback.
const OF_ZONE_CACHE_LIMIT := 128
static var _weather_before: Dictionary = {}
static var _weather_after: Dictionary = {}

static func of_zone(zone: String, restored: bool) -> String:
	# Game-generated labels are short. Do not retain arbitrary oversized keys.
	if zone.length() > 128:
		return _of_zone_uncached(zone, restored)
	var cache: Dictionary = _weather_after if restored else _weather_before
	if cache.has(zone):
		return cache[zone]
	var result := _of_zone_uncached(zone, restored)
	if cache.size() >= OF_ZONE_CACHE_LIMIT:
		cache.clear()
	cache[zone] = result
	return result

static func _of_zone_uncached(zone: String, restored: bool) -> String:
	if Interiors.named(zone):
		return "clear"
	var far := Zones.named(zone)
	if not far.is_empty():
		return far.weather
	for id in Zones.DUNGEONS:
		if Zones.DUNGEONS[id].name == zone:
			return "clear"
	match zone:
		"Lower Survey Landing","Rootside Refuge": return "clear"
		"Hushbell Hollow","Brass Archive","Mnemonic Annex","Lantern Vault": return "fog"
		"Silt Accord","Lumenwater Trail": return "clear"
		"Great Plains — Outer Watch","Windgrass Reach","Highwind Ridge": return "wind"
		"Briarwood Commons": return "clear"
		"Lebellia","Heartroot Walk","Silkweaver Terrace","Crownseed Orchards": return "clear"
		"Northwatch Highlands": return "frost"
		"Silvervine Cascades": return "rain"
		"Moonquill Woods": return "fog"
		"Goldenbough Fields","Deepbark Hollow","Mossveil Grove","Amberway Crossing": return "clear"
		"Willowmere": return "fog"
		"Cloudgrove": return "wind"
		"Orchard Boughs": return "wind"
		"Weeping Roots": return "rain"
		"Fogwood": return "fog"
		"Rimeshelf": return "frost"
		"Storm Crown": return "storm"
		"Bell Tower": return "rain" if restored else "drought"
	return "rain" if restored else "clear"

static func at(p: Vector3, restored: bool) -> String:
	return of_zone(zone_at(p), restored)

static func _wet(w: String) -> bool:
	return w == "rain" or w == "storm"

static func _windy(w: String) -> bool:
	return w == "wind" or w == "storm"

static func damage_mult(w: String, element: String) -> float:
	if _wet(w):
		if element == "fire":
			return 0.65
		if element == "lightning":
			return 1.4
	if w == "frost" and (element == "ice" or element == "steel"):
		return 1.25
	return 1.0

static func heal_mult(w: String) -> float:
	return 1.25 if w == "clear" else 1.0

static func range_mult(w: String, ability: Dictionary) -> float:
	return 1.25 if _windy(w) and ability.kind in ["bolt", "chain", "blast"] else 1.0

static func aggro_mult(w: String) -> float:
	return 0.45 if w == "fog" else 1.0

static func fly_mult(w: String) -> float:
	return 0.5 if _windy(w) else 1.0
