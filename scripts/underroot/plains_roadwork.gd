extends RefCounted
## Native campaign services, with one-time durable receipts. Existing gear catalog
## is reused rather than introducing incompatible shared item identifiers.
const F=preload("res://scripts/underroot/great_plains_story.gd")
const W=preload("res://scripts/underroot/windgrass_story.gd")
const Watch=preload("res://scripts/underroot/plains_watch.gd")
const Items=preload("res://scripts/items.gd")
const P=preload("res://scripts/underroot/props.gd")
const H=preload("res://scripts/underroot/hushbell.gd")
const KEY:="plains_roadwork"
const RECIPES={
	"rushclaw_grazer":{"name":"Roadworthy striders","material":"rushbarb","item":"boots_1","price":45,"region":F.ID},
	"thistlebeard_bison":{"name":"Weather-lined cloak","material":"thistle_fleece","item":"cloak_1","price":60,"region":F.ID},
	"prairie_dustcloak":{"name":"Windwoven charm","material":"sunseed_floss","item":"gale_thread","price":50,"region":W.ID}}
const SITES={
	F.ID:[Vector3(-25,0,-3),Vector3(-5,0,-3),Vector3(22,0,3)],
	W.ID:[Vector3(-25,0,-3),Vector3(-8,0,-3),Vector3(25,0,-3)]}
const LABELS:=["Road service bench","Check lantern glass","Check route marker"]
static func center(id:String)->Vector3:return F.CENTER if id==F.ID else W.CENTER
static func eligible(flags:Dictionary,id:String)->bool:
	return F.first_contact(flags) if id==F.ID else W.eligible(flags) if id==W.ID else false
static func valid(state:Variant,flags:Dictionary)->bool:
	if not state is Dictionary or state.size()!=3 or state.get("schema")!=1 or state.get("schema") is bool:return false
	var stages:Variant=state.get("stages")
	var made:Variant=state.get("made")
	if not stages is Dictionary or not made is Array or stages.size()>2 or made.size()>3:return false
	if stages.is_empty() and made.is_empty():return false
	for id in stages:
		var stage:Variant=stages[id]
		if not id is String or not eligible(flags,id) or not (stage is int or stage is float) or not is_finite(float(stage)) or floorf(float(stage))!=float(stage) or int(stage) not in [1,2,3,4]:return false
	var seen:Dictionary={}
	for id in made:
		if not id is String or not RECIPES.has(id) or seen.has(id) or not id in Watch.cleared(flags):return false
		seen[id]=true
	return true
static func state(flags:Dictionary)->Dictionary:
	var row:Variant=flags.get(KEY)
	return row.duplicate(true) if valid(row,flags) else {"schema":1,"stages":{},"made":[]}
static func stage(flags:Dictionary,id:String)->int:return int(state(flags).stages.get(id,0))
static func at(flags:Dictionary,pos:Vector3)->Dictionary:
	for id in SITES:
		if not eligible(flags,id):continue
		for i in 3:
			if pos.distance_to(center(id)+SITES[id][i])<=1.3:return {"region":id,"site":i}
	return {}
static func next_site(flags:Dictionary,id:String)->int:
	var s:=stage(flags,id)
	return 0 if s in [0,3,4] else s
static func task(flags:Dictionary,id:String)->String:
	return ["Accept the road inspection","Check the lantern glass","Check the route marker","Return to the service bench","Inspection complete"][stage(flags,id)]
static func inspect(flags:Dictionary,id:String,site:int)->Dictionary:
	if not eligible(flags,id) or stage(flags,id)==4 or site!=next_site(flags,id) or (flags.has(KEY) and not valid(flags[KEY],flags)):return {}
	var row:=state(flags)
	row.stages[id]=stage(flags,id)+1
	return row
static func can_craft(flags:Dictionary,id:String,region:String)->bool:
	if not RECIPES.has(id) or (flags.has(KEY) and not valid(flags[KEY],flags)):return false
	var r:Dictionary=RECIPES[id]
	return r.region==region and eligible(flags,region) and id in Watch.cleared(flags) and not id in state(flags).made and Items.count(flags,r.material)>=1 and int(flags.coins)>=r.price and Items.count(flags,r.item)<99
static func craft(flags:Dictionary,id:String,region:String)->bool:
	if not can_craft(flags,id,region):return false
	var r:Dictionary=RECIPES[id]
	var row:=state(flags)
	row.made.append(id)
	flags[KEY]=row
	Items.add(flags,r.material,-1)
	Items.add(flags,r.item,1)
	flags.coins-=r.price
	return true
static func build(parent:Node3D,id:String)->void:
	for i in 3:
		var at:Vector3=SITES[id][i]
		var mat:=P.material(Color("#956c47"))
		P.box(parent,at+Vector3(0,.45,-.8),Vector3(1.5,.9,.6),mat)
		P.lantern(parent,at+Vector3(1.2,0,-.8),true)
		H.label(parent,at+Vector3(0,2.1,-.8),LABELS[i])
