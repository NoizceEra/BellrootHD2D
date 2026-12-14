extends RefCounted
## Canonical descriptor catalog. Builders remain trusted core scripts;
## optional assets never decide collision, entry eligibility or progression.
const Cloud:=preload("res://scripts/cloudgrove.gd")
const Lebellia:=preload("res://scripts/lebellia.gd")
const Fen:=preload("res://scripts/willowmere_fen.gd")
const Willow:=preload("res://scripts/willowmere.gd")
const Zones:=preload("res://scripts/zones.gd")
const Rooms:=preload("res://scripts/interiors.gd")
const VERSION:=1
var entries:Dictionary={}
func _init()->void:
	entries["lebellia"]={"id":"lebellia","name":Lebellia.NAME,"kind":"kingdom","version":VERSION,"arrival":Lebellia.ARRIVAL,"entry_level":1,"entry_fee":0,"optional_packs":[],"builder":"lebellia","residency":"on_demand"}
	entries["cloudgrove"]={"id":"cloudgrove","name":Cloud.NAME,"kind":"kingdom","version":VERSION,"arrival":Cloud.landing(),"entry_level":Cloud.LEVEL,"entry_fee":Cloud.FEE,"optional_packs":["falling-leaves"],"builder":"cloudgrove","residency":"on_demand"}
	entries["willowmere"]={"id":"willowmere","name":Willow.NAME,"kind":"kingdom","version":VERSION,"arrival":Willow.landing(),"entry_level":Willow.LEVEL,"entry_fee":0,"optional_packs":["fog"],"builder":"willowmere","residency":"on_demand"}
	entries["willowmere_fen"]={"id":"willowmere_fen","name":"Lilyglass Fen","kind":"kingdom","version":VERSION,"arrival":Fen.landing(),"entry_level":Willow.LEVEL,"entry_fee":0,"optional_packs":["fog"],"builder":"willowmere_fen","residency":"on_demand"}
	var outer=load("res://scripts/lebellia_outskirts.gd")
	for id in outer.IDS:
		entries[id]={"id":id,"name":outer.name_of(id),"kind":"kingdom","version":VERSION,"arrival":outer.gate(id,-1)+Vector3(2.2,0,0),"entry_level":1,"entry_fee":0,"optional_packs":[],"builder":id,"residency":"on_demand"}
	var ring=load("res://scripts/lebellia_ring.gd")
	for id in ring.IDS:
		entries[id]={"id":id,"name":ring.name_of(id),"kind":"kingdom","version":VERSION,"arrival":ring.arrival(id,-1),"entry_level":1,"entry_fee":0,"optional_packs":[],"builder":id,"residency":"on_demand"}
	for id in Zones.DUNGEONS:
		var d:Dictionary=Zones.DUNGEONS[id]
		var key:String="dungeon:"+id
		entries[key]={"id":key,"name":d.name,"kind":"dungeon","version":VERSION,"arrival":Zones.arena(id),"entry_level":d.level,"entry_fee":0,"optional_packs":[],"builder":id,"residency":"on_demand"}
## Explicit native QA registration only; the default report remains unchanged.
func enable_underroot_preview()->bool:
	var routes=preload("res://scripts/underroot/routes.gd")
	if not routes.enabled():return false
	for id in routes.IDS:
		entries[id]={"id":id,"name":routes.NAMES[id],"kind":"qa_preview","version":VERSION,"arrival":routes.gate(id,false),"entry_level":1,"entry_fee":0,"optional_packs":[],"builder":id,"residency":"on_demand"}
	var plains=load("res://scripts/underroot/great_plains_story.gd")
	if plains.enabled():
		entries[plains.ID]={"id":plains.ID,"name":plains.NAME,"kind":"qa_preview","version":VERSION,"arrival":plains.ARRIVAL,"entry_level":1,"entry_fee":0,"optional_packs":[],"builder":plains.ID,"residency":"on_demand"}
		var wind=load("res://scripts/underroot/windgrass_story.gd")
		entries[wind.ID]={"id":wind.ID,"name":wind.NAME,"kind":"qa_preview","version":VERSION,"arrival":wind.ARRIVAL,"entry_level":1,"entry_fee":0,"optional_packs":[],"builder":wind.ID,"residency":"on_demand"}
		var exterior=load("res://scripts/underroot/exterior_story.gd")
		for r in exterior.regions():
			entries[r.id]={"id":r.id,"name":r.name,"kind":"qa_preview","version":VERSION,"arrival":exterior.arrival(r.id),"entry_level":1,"entry_fee":0,"optional_packs":[],"builder":r.id,"residency":"on_demand"}
	return true

func destination(pos:Vector3)->String:
	var exterior=load("res://scripts/underroot/exterior_story.gd")
	var beyond:String=exterior.at(pos)
	if beyond!="" and entries.has(beyond):return beyond
	var plains=load("res://scripts/underroot/great_plains_story.gd")
	var wind=load("res://scripts/underroot/windgrass_story.gd")
	if entries.has(wind.ID) and wind.holds(pos):return wind.ID
	if entries.has(plains.ID) and plains.holds(pos):return plains.ID
	var candidate:=preload("res://scripts/underroot/routes.gd").at(pos)
	if candidate!="" and entries.has(candidate):return candidate
	# Preserve legacy save and world coordinate classification.
	if Lebellia.holds(pos):return "lebellia"
	var outskirts:String=load("res://scripts/lebellia_outskirts.gd").at(pos)
	if outskirts!="":return outskirts
	var crownland:String=load("res://scripts/lebellia_ring.gd").at(pos)
	if crownland!="":return crownland
	if Fen.holds(pos):
		return "willowmere_fen"
	if Willow.holds(pos):
		return "willowmere"
	if Cloud.holds(pos):
		return "cloudgrove"
	if absf(pos.z-110.0)<=18.0:
		for id in entries:
			var d:Dictionary=entries[id]
			if d.kind=="dungeon" and absf(pos.x-d.arrival.x)<=23.0:
				return id
	var room:=Rooms.at(pos)
	if room!="" and Willow.reedgate_holds(Rooms.LIST[room].door):
		return "willowmere"
	if room!="" and Cloud.holds(Rooms.LIST[room].door):
		return "cloudgrove"
	return ""
func report()->Dictionary:
	var result:Array=[]
	for id in entries:
		var d:Dictionary=entries[id].duplicate(true)
		var pos:Vector3=d.arrival
		d.arrival=[pos.x,pos.y,pos.z]
		result.append(d)
	return {"schema":VERSION,"destinations":result,"mainland_residency":"resident","interiors":Rooms.LIST.size(),"layout_modules":["silverwind_gardens","willowmere_reedgate","willowmere_lilyglass"]}
