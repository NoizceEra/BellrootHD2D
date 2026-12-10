extends RefCounted
## Local journey progress. All mutations use the existing solo save transaction.
const Items := preload("res://scripts/items.gd")
const HOME_PRICE := 300
const FURNISHINGS := {
	"lantern": {"name":"Amber Lantern", "cost":60, "item":"spark", "qty":2},
	"planter": {"name":"Living Root Planter", "cost":80, "item":"bark", "qty":3},
	"relic": {"name":"Chime Relic", "cost":100, "item":"shard", "qty":3},
	"rug": {"name":"Reedwoven Rug", "cost":45, "item":"bark", "qty":2},
	"archive": {"name":"Keeper's Bookshelf", "cost":90, "item":"bark", "qty":4},
	"chime": {"name":"Willow Windchime", "cost":75, "item":"mist", "qty":2}
}
const CONTRACTS := {
	"siltvault":{"name":"Siltbound Survey","level":14,"reward":140,"modifier":"lanes"},
	"sunken":{"name":"Marshward Survey","level":12,"reward":100,"modifier":"runes"},
	"forge":{"name":"Ember Trial","level":31,"reward":220,"modifier":"lanes"},
	"deep":{"name":"The Last Toll","level":44,"reward":320,"modifier":"pincer"}
}
const STORY_REGIONS := ["Reedmarsh", "Emberdeep", "Cloudgrove"]
static func state(flags: Dictionary) -> Dictionary:
	if not flags.get("renaissance", null) is Dictionary:
		flags.renaissance = {}
	return flags.renaissance
static func home_owned(flags: Dictionary) -> bool:
	return flags.get("renaissance", {}).get("home", false) == true
static func buy_home(flags: Dictionary) -> bool:
	if home_owned(flags) or int(flags.get("coins",0)) < HOME_PRICE:
		return false
	flags.coins -= HOME_PRICE
	state(flags).home = true
	return true
static func furnishings(flags: Dictionary) -> Array:
	var v: Variant = flags.get("renaissance", {}).get("furniture", [])
	return v if v is Array else []
static func furnish(flags: Dictionary, id: String) -> bool:
	if not home_owned(flags) or not FURNISHINGS.has(id) or id in furnishings(flags):
		return false
	var d: Dictionary = FURNISHINGS[id]
	if flags.coins < d.cost or Items.count(flags,d.item) < d.qty:
		return false
	flags.coins -= d.cost
	Items.add(flags,d.item,-d.qty)
	var installed := furnishings(flags).duplicate()
	installed.append(id)
	state(flags).furniture = installed
	return true
static func stored(flags:Dictionary)->Array:
	return flags.get("renaissance",{}).get("furniture_stored",[])
static func placed(flags:Dictionary)->Array:
	return furnishings(flags).filter(func(id):return FURNISHINGS.has(id) and not id in stored(flags))
static func layout_slot(flags:Dictionary,id:String)->int:
	return int(flags.get("renaissance",{}).get("furniture_layout",{}).get(id,0))
static func set_placed(flags:Dictionary,id:String,value:bool)->bool:
	if not home_owned(flags) or not id in furnishings(flags) or not FURNISHINGS.has(id):
		return false
	var rest:=stored(flags).duplicate()
	if value:
		if not id in rest:return false
		rest.erase(id)
	else:
		if id in rest:return false
		rest.append(id)
	state(flags).furniture_stored=rest
	return true
static func move_furniture(flags:Dictionary,id:String)->bool:
	if not home_owned(flags) or not id in placed(flags):
		return false
	var layout:Dictionary=state(flags).get("furniture_layout",{}).duplicate()
	layout[id]=1-layout_slot(flags,id)
	state(flags).furniture_layout=layout
	return true
static func active(flags: Dictionary) -> String:
	return str(flags.get("renaissance", {}).get("contract",""))
static func ready(flags: Dictionary) -> bool:
	return flags.get("renaissance", {}).get("contract_ready",false) == true
static func accept(flags: Dictionary, id: String, level: int) -> bool:
	if not CONTRACTS.has(id) or active(flags) != "" or level < CONTRACTS[id].level:
		return false
	if id=="siltvault" and int(flags.get("willowmere_journey",{}).get("phase",0))!=3:
		return false
	var s := state(flags)
	s.contract = id
	s.contract_ready = false
	return true
static func abandon(flags: Dictionary) -> bool:
	if active(flags) == "" or ready(flags):
		return false
	state(flags).contract = ""
	return true
static func modifier(flags: Dictionary, id: String) -> String:
	return str(CONTRACTS[id].modifier) if CONTRACTS.has(id) and active(flags) == id and not ready(flags) else ""
static func complete(flags: Dictionary, id: String, applied: String) -> bool:
	if applied == "" or modifier(flags,id) != applied:
		return false
	state(flags).contract_ready = true
	return true
static func claim(flags: Dictionary) -> bool:
	var id := active(flags)
	if not CONTRACTS.has(id) or not ready(flags):
		return false
	var s := state(flags)
	flags.coins += CONTRACTS[id].reward
	s.contract = ""
	s.contract_ready = false
	s.expeditions = int(s.get("expeditions",0))+1
	return true
static func record(flags: Dictionary, kind: String) -> void:
	var s := state(flags)
	if not s.get("creatures",null) is Dictionary:
		s.creatures = {}
	s.creatures[kind] = int(s.creatures.get(kind,0))+1
static func kills(flags: Dictionary, kind: String) -> int:
	return int(flags.get("renaissance",{}).get("creatures",{}).get(kind,0))
static func story_count(flags: Dictionary) -> int:
	var n := 0
	for region in STORY_REGIONS:
		if region in flags.get("discovered_regions",[]):
			n += 1
	return n
static func pledge(flags: Dictionary, choice: String) -> bool:
	if not choice in ["keepers","wayfarers"] or story_count(flags) != STORY_REGIONS.size() or flags.get("renaissance",{}).get("pledge","") != "":
		return false
	state(flags).pledge = choice
	return true
