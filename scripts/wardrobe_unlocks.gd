extends RefCounted
const Wardrobe:=preload("res://scripts/field_wardrobe.gd")
const Prof:=preload("res://scripts/professions.gd")
const Willow:=preload("res://scripts/willowmere.gd")
const RULES:Dictionary={
	"reedmerchant-vest":"market","reedbrim-hat":"market","fishermans-oilcoat":"fishing","fisher-waders":"fishing","reedharvest-hook":"fishing","snowbough-parka":"winter","snowbough-bonnet":"winter","snowbough-boots":"winter","lantern-guard":"lantern","sunbell-diadem":"lantern","ember-sentinel":"ember","amberglass-sword":"ember","bellfoundry-maul":"ember","cloudpilgrim-mantle":"cloud","starbloom-scepter":"cloud","silverwing-bow":"cloud",
	"wayfarer-coat":"travel","wayfarer-hat":"travel",
	"hearth-apron":"cook","blossom-festival":"home","blossom-crown":"home",
	"archive-robe":"archive","lotus-oracle-staff":"archive",
	"marsh-scout":"marsh","thornsong-bow":"marsh",
	"rootwarden-mail":"roots","rootwarden-crest":"roots","galevine-hook":"roots",
	"shell-knight":"willow","shellguard-boots":"willow",
	"guard-greaves":"expedition","shellforge-hammer":"expedition",
	"royal-guardian":"royal","royal-laurel":"royal","briar-rapier":"royal"
}
const HINTS:Dictionary={
	"market":"Preserve 10 field copies","fishing":"Prepare 15 shore meals","winter":"Discover Rimeshelf and steep 5 tonics","lantern":"Own a cottage and read all Willowmere records","ember":"Clear Cinder Forge and prepare 5 ember resins","cloud":"Choose a Cloudgrove oath and earn 300 reputation",
	"travel":"Discover 3 regions",
	"cook":"Prepare 5 shore meals",
	"home":"Own a cottage",
	"archive":"Preserve 5 field copies",
	"marsh":"Discover Reedmarsh and clear Sunken Hollow",
	"roots":"Steep 5 root tonics",
	"willow":"Read all 3 Willowmere records",
	"expedition":"Claim 1 expedition reward",
	"royal":"Claim 3 expedition rewards and choose a Tree oath"
}
static func earned(flags:Dictionary,id:String)->bool:
	if id in Wardrobe.CAPITAL:
		var seen:Variant=flags.get("testimonies",[])
		return seen is Array and ["lebellia_charter","lebellia_council","lebellia_records"].all(func(v):return v in seen)
	var rule:String=RULES.get(id,"")
	var ren:Dictionary=flags.get("renaissance",{})
	match rule:
		"market":return Prof.count(flags,"archiving")>=10
		"fishing":return Prof.count(flags,"angling")>=15
		"winter":return "Rimeshelf" in flags.get("discovered_regions",[]) and Prof.count(flags,"herbalism")>=5
		"lantern":return ren.get("home",false)==true and Willow.complete(flags)
		"ember":return int(flags.get("dungeons",{}).get("forge",0))>=1 and Prof.count(flags,"artisan")>=5
		"cloud":return str(flags.get("sky","")) in ["tie","free"] and int(flags.get("sky_rep",0))>=300
		"": return true
		"travel":return flags.get("discovered_regions",[]).size()>=3
		"cook":return Prof.count(flags,"angling")>=5
		"home":return ren.get("home",false)==true
		"archive":return Prof.count(flags,"archiving")>=5
		"marsh":return "Reedmarsh" in flags.get("discovered_regions",[]) and int(flags.get("dungeons",{}).get("sunken",0))>=1
		"roots":return Prof.count(flags,"herbalism")>=5
		"willow":return Willow.complete(flags)
		"expedition":return int(ren.get("expeditions",0))>=1
		"royal":return int(ren.get("expeditions",0))>=3 and str(ren.get("pledge","")) in ["keepers","wayfarers"]
	return false
static func hint(id:String)->String:
	if id in Wardrobe.CAPITAL:return "Hear all three Lebellia charter testimonies"
	return HINTS.get(RULES.get(id,""),"")
static func preset_earned(flags:Dictionary,name:String)->bool:
	if name=="":
		return true
	if not Wardrobe.PRESETS.has(name):
		return false
	for id in Wardrobe.PRESETS[name].values():
		if not earned(flags,id):
			return false
	return true
static func count(flags:Dictionary)->int:
	var n:=0
	for id in RULES:
		if earned(flags,id):
			n+=1
	for id in Wardrobe.CAPITAL:
		if earned(flags,id):n+=1
	return n
