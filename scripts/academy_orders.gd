extends RefCounted
## Faculty certification is a build review, not a combat trial.
const Thesis=preload("res://scripts/academy_dissertation.gd")
const Skills=preload("res://scripts/skills.gd")
const Items=preload("res://scripts/items.gd")
const LEVEL:=40
const KEY:="academy_mastery_records"
const CERT:="academy_mastery_certified"
const SOURCES:=["dewdrift","cloudbell","silverwind_herbarium"]
const NAMES:=["Dewdrift Conservatory","Cloudbell Bellhouse","Silverwind Herbarium"]
const NOTES:=[
	"Seeds in the earliest suspension baskets continued growing toward the roots. The gardeners could not agree why.",
	"An old bell-maker recorded harmonics that seemed to arrive from below the cloud sea. The faculty requires a second observation before drawing conclusions.",
	"A pressed leaf from the first garden bears the same vein pattern as a specimen below. Similarity alone cannot date the separation."
]
const RECIPES:={
	"bellstaff":["a_order_arcanist",{"kite_silk":4,"sky_dew":3,"driftglass":2},250],
	"bow":["a_order_ranger",{"feather":6,"kite_silk":4,"driftglass":2},250],
	"blades":["a_order_windblade",{"kite_silk":4,"wickthread":4,"driftglass":2},250],
	"hammer":["a_order_knight",{"shard":5,"driftglass":4,"wickthread":3},250],
	"windhook":["a_order_skywarden",{"kite_silk":5,"sky_dew":3,"driftglass":2},250]
}
static func notes(b:Dictionary)->Array:
	var raw:Variant=b.get(KEY,[])
	var valid:Array=[]
	if raw is Array:
		for room in SOURCES:
			if room in raw:valid.append(room)
	return valid
static func record(b:Dictionary,room:String)->bool:
	if not room in SOURCES or room in notes(b):return false
	var result:=notes(b)
	result.append(room)
	b[KEY]=result
	return true
static func missing(b:Dictionary)->String:
	var out:=PackedStringArray()
	for i in SOURCES.size():
		if not SOURCES[i] in notes(b):out.append(NAMES[i])
	return ", ".join(out)
static func certified(b:Dictionary,cls:String)->bool:
	return str(b.get(CERT,""))==cls and RECIPES.has(cls)
static func requirements(b:Dictionary,cls:String,level:int)->String:
	if not RECIPES.has(cls):return "Choose a calling."
	if level<LEVEL:return "Reach level 40."
	var id:=str(Thesis.ID)
	if not Skills.knows(b,id):return "Complete your faculty dissertation first."
	if not missing(b).is_empty():return "Study "+missing(b)+"."
	if int(b.ranks.get(id,0))<2:return "Upgrade your dissertation art to rank 2."
	if not b.mods.get(id,"") in Skills.KIND_MODS[Thesis.skill(cls).kind]:return "Assign a valid skill modifier."
	if not id in b.get("loadout",[]):return "Equip the dissertation art in your loadout."
	return ""
static func certify(b:Dictionary,cls:String,level:int)->bool:
	if certified(b,cls) or not requirements(b,cls,level).is_empty():return false
	b[CERT]=cls
	return true
static func recipe_text(cls:String)->String:
	if not RECIPES.has(cls):return ""
	var recipe:Array=RECIPES[cls]
	var text:=PackedStringArray()
	for item in recipe[1]:
		text.append(str(recipe[1][item])+" "+str(Items.ITEMS[item].name))
	return ", ".join(text)+"; "+str(recipe[2])+" Chimes."
static func can_craft(b:Dictionary,flags:Dictionary,cls:String,level:int)->bool:
	if not certified(b,cls) or level<LEVEL:return false
	var r:Array=RECIPES[cls]
	if Items.count(flags,r[0])>0 or r[0] in flags.get("gear",{}).values() or int(flags.coins)<int(r[2]):return false
	for id in r[1]:
		if Items.count(flags,id)<int(r[1][id]):return false
	return true
static func craft(b:Dictionary,flags:Dictionary,cls:String,level:int)->bool:
	if not can_craft(b,flags,cls,level):return false
	var r:Array=RECIPES[cls]
	for id in r[1]:Items.add(flags,id,-int(r[1][id]))
	flags.coins-=int(r[2])
	Items.add(flags,r[0],1)
	return true
