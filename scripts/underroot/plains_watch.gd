extends RefCounted
## Optional campaign watch duties. Existing native encounter art and patterns;
## never an entitlement in shared play and never required for the final report.
const F=preload("res://scripts/underroot/great_plains_story.gd")
const W=preload("res://scripts/underroot/windgrass_story.gd")
const A=preload("res://scripts/region_exclusive_outer.gd")
const B=preload("res://scripts/region_exclusive_wave03_outer.gd")
const D=preload("res://scripts/region_exclusive_wave04_outer.gd")
const Items=preload("res://scripts/items.gd")
const P=preload("res://scripts/underroot/props.gd")
const H=preload("res://scripts/underroot/hushbell.gd")
const KEY:="plains_watch"
const IDS:=["rushclaw_grazer","thistlebeard_bison","prairie_dustcloak"]
const XP:={"rushclaw_grazer":180,"thistlebeard_bison":240,"prairie_dustcloak":210}
const COINS:={"rushclaw_grazer":45,"thistlebeard_bison":60,"prairie_dustcloak":50}
static func region(id:String)->String:
	return W.ID if id=="prairie_dustcloak" else F.ID if id in IDS else ""
static func profile(id:String)->Dictionary:
	var source:Dictionary={}
	match id:
		"rushclaw_grazer":source=A.PROFILES[id]
		"thistlebeard_bison":source=B.PROFILES[id]
		"prairie_dustcloak":source=D.PROFILES[id]
		_:return {}
	var row:=source.duplicate(true)
	# The field variant in Windgrass uses the same authored visual/pattern;
	# developer-preview anchors and profiles remain untouched.
	if id=="prairie_dustcloak":
		row.home=W.CENTER+Vector3(12,0,24)
		row.start=W.CENTER+Vector3(12,0,17)
		row.zone=W.NAME
	row.stream=region(id)
	return row
static func eligible(flags:Dictionary,id:String)->bool:
	return id in IDS and F.first_contact(flags) and (region(id)==F.ID or W.eligible(flags))
static func valid(state:Variant,flags:Dictionary)->bool:
	if not state is Dictionary or state.size()!=2 or state.get("schema")!=1 or state.get("schema") is bool:return false
	var done:Variant=state.get("cleared")
	if not done is Array or done.is_empty() or done.size()>IDS.size():return false
	var seen:Dictionary={}
	for id in done:
		if not id is String or seen.has(id) or not eligible(flags,id):return false
		seen[id]=true
	return true
static func cleared(flags:Dictionary)->Array:
	var state:Variant=flags.get(KEY)
	return state.cleared.duplicate() if valid(state,flags) else []
static func proposal(flags:Dictionary,id:String)->Dictionary:
	if not eligible(flags,id) or (flags.has(KEY) and not valid(flags[KEY],flags)):return {}
	var done:=cleared(flags)
	if id in done:return {}
	done.append(id)
	return {"schema":1,"cleared":done}
static func reward_possible(flags:Dictionary,id:String)->bool:
	return not proposal(flags,id).is_empty() and Items.count(flags,profile(id).material)<99 and int(flags.coins)<=999999999-COINS[id]
static func title(id:String)->String:return str(profile(id).get("name",id))
static func build(parent:Node3D,rid:String)->void:
	var center:Vector3=F.CENTER if rid==F.ID else W.CENTER
	for id in IDS:
		if region(id)!=rid:continue
		var row:=profile(id)
		var group:=Node3D.new()
		group.name="WatchMarker_"+id
		parent.add_child(group)
		group.position=row.start-center
		P.lantern(group,Vector3(1.5,0,0),true)
		H.label(group,Vector3(0,2.1,0),"Watch duty • "+row.name)
		# Low boundary stakes, decorative only; combat footprint remains authoritative.
		var mat:=P.material(Color("#b78754"))
		var offset:Vector3=row.home-row.start
		var side:=offset.normalized().cross(Vector3.UP)
		for sign in [-1,1]:
			P.cylinder(group,side*sign*2.4+Vector3.UP*.34,.10,.16,.68,mat)
