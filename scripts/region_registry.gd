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
# Script resources are trusted, immutable core code. Keep the existing lazy
# loads alive per registry instead of resolving resource paths every frame.
# These two coarse rectangles are unions of the authored constant layouts,
# not cached destinations; the original classifiers still decide inside.
var _outer_script
var _ring_script
var _exterior_script
var _plains_script
var _wind_script
var _outer_bounds:=Rect2()
var _ring_bounds:=Rect2()
func _init()->void:
	entries["lebellia"]={"id":"lebellia","name":Lebellia.NAME,"kind":"kingdom","version":VERSION,"arrival":Lebellia.ARRIVAL,"entry_level":1,"entry_fee":0,"optional_packs":[],"builder":"lebellia","residency":"on_demand"}
	entries["cloudgrove"]={"id":"cloudgrove","name":Cloud.NAME,"kind":"kingdom","version":VERSION,"arrival":Cloud.landing(),"entry_level":Cloud.LEVEL,"entry_fee":Cloud.FEE,"optional_packs":["falling-leaves"],"builder":"cloudgrove","residency":"on_demand"}
	entries["willowmere"]={"id":"willowmere","name":Willow.NAME,"kind":"kingdom","version":VERSION,"arrival":Willow.landing(),"entry_level":1,"entry_fee":0,"optional_packs":["fog"],"builder":"willowmere","residency":"on_demand"}
	entries["willowmere_fen"]={"id":"willowmere_fen","name":"Lilyglass Fen","kind":"kingdom","version":VERSION,"arrival":Fen.landing(),"entry_level":1,"entry_fee":0,"optional_packs":["fog"],"builder":"willowmere_fen","residency":"on_demand"}
	_outer_script=load("res://scripts/lebellia_outskirts.gd")
	var outer=_outer_script
	for id in outer.IDS:
		var bounds:Rect2=outer.bounds(id)
		_outer_bounds=_outer_bounds.merge(bounds) if _outer_bounds.has_area() else bounds
		entries[id]={"id":id,"name":outer.name_of(id),"kind":"kingdom","version":VERSION,"arrival":outer.gate(id,-1)+Vector3(2.2,0,0),"entry_level":1,"entry_fee":0,"optional_packs":[],"builder":id,"residency":"on_demand"}
	# Keep the rejection fence conservative around the half-open authored boxes.
	_outer_bounds=_outer_bounds.grow(1.0)
	_ring_script=load("res://scripts/lebellia_ring.gd")
	var ring=_ring_script
	for id in ring.IDS:
		var bounds:Rect2=ring.bounds(id)
		_ring_bounds=_ring_bounds.merge(bounds) if _ring_bounds.has_area() else bounds
		entries[id]={"id":id,"name":ring.name_of(id),"kind":"kingdom","version":VERSION,"arrival":ring.arrival(id,-1),"entry_level":1,"entry_fee":0,"optional_packs":[],"builder":id,"residency":"on_demand"}
	_ring_bounds=_ring_bounds.grow(1.0)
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
	if _plains_script==null:_plains_script=load("res://scripts/underroot/great_plains_story.gd")
	var plains=_plains_script
	if plains.enabled():
		entries[plains.ID]={"id":plains.ID,"name":plains.NAME,"kind":"qa_preview","version":VERSION,"arrival":plains.ARRIVAL,"entry_level":1,"entry_fee":0,"optional_packs":[],"builder":plains.ID,"residency":"on_demand"}
		if _wind_script==null:_wind_script=load("res://scripts/underroot/windgrass_story.gd")
		var wind=_wind_script
		entries[wind.ID]={"id":wind.ID,"name":wind.NAME,"kind":"qa_preview","version":VERSION,"arrival":wind.ARRIVAL,"entry_level":1,"entry_fee":0,"optional_packs":[],"builder":wind.ID,"residency":"on_demand"}
		if _exterior_script==null:_exterior_script=load("res://scripts/underroot/exterior_story.gd")
		var exterior=_exterior_script
		for r in exterior.regions():
			entries[r.id]={"id":r.id,"name":r.name,"kind":"qa_preview","version":VERSION,"arrival":exterior.arrival(r.id),"entry_level":1,"entry_fee":0,"optional_packs":[],"builder":r.id,"residency":"on_demand"}
	return true

func destination(pos:Vector3)->String:
	if _exterior_script==null:_exterior_script=load("res://scripts/underroot/exterior_story.gd")
	var exterior=_exterior_script
	var beyond:String=exterior.at(pos)
	if beyond!="" and entries.has(beyond):return beyond
	if _plains_script==null:_plains_script=load("res://scripts/underroot/great_plains_story.gd")
	var plains=_plains_script
	if _wind_script==null:_wind_script=load("res://scripts/underroot/windgrass_story.gd")
	var wind=_wind_script
	if entries.has(wind.ID) and wind.holds(pos):return wind.ID
	if entries.has(plains.ID) and plains.holds(pos):return plains.ID
	var candidate:=preload("res://scripts/underroot/routes.gd").at(pos)
	if candidate!="" and entries.has(candidate):return candidate
	# Preserve legacy save and world coordinate classification.
	if Lebellia.holds(pos):return "lebellia"
	var point:=Vector2(pos.x,pos.z)
	if _outer_bounds.has_point(point):
		var outskirts:String=_outer_script.at(pos)
		if outskirts!="":return outskirts
	if _ring_bounds.has_point(point):
		var crownland:String=_ring_script.at(pos)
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
