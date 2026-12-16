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

## zone_at runs for every awake actor each physics frame; look the story scripts up once.
## (load, not preload: these scripts reach back to this one.)
static var _scripts := {}
static func _script(path: String) -> GDScript:
	if not _scripts.has(path):
		_scripts[path] = load(path)
	return _scripts[path]

static func zone_at(p: Vector3) -> String:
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
static func of_zone(zone: String, restored: bool) -> String:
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
