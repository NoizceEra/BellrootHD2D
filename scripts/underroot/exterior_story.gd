extends RefCounted
## Data-driven post-campaign route catalog. No ordinary rewards or species unlocks.
const F=preload("res://scripts/underroot/great_plains_story.gd")
const W=preload("res://scripts/underroot/windgrass_story.gd")
const KEY:="exterior_expansion"
static var _catalog:Dictionary={}
static func catalog()->Dictionary:
	if _catalog.is_empty():
		var raw:Variant=JSON.parse_string(FileAccess.get_file_as_string("res://content/regions/exterior_expansion.json"))
		if raw is Dictionary and raw.get("schema")==1:_catalog=raw
	return _catalog
static func regions()->Array:return catalog().get("regions",[])
static func ids()->Array:return regions().map(func(r):return r.id)
static func region(id:String)->Dictionary:
	for r in regions():
		if r.id==id:return r
	return {}
static func vector(v:Array)->Vector3:return Vector3(float(v[0]),0,float(v[1]))
static func center(id:String)->Vector3:return vector(region(id).center)
static func point(id:String,local:Array)->Vector3:return center(id)+vector(local)
static func arrival(id:String)->Vector3:return point(id,region(id).arrival)
static func exit_at(id:String)->Vector3:return point(id,region(id).exit)
static func holds(id:String,pos:Vector3)->bool:
	var r:=region(id)
	if r.is_empty() or not pos.is_finite():return false
	var d:=pos-center(id)
	return absf(d.x)<=float(r.half[0])+.7 and absf(d.z)<=float(r.half[1])+.7
static func at(pos:Vector3)->String:
	if not pos.is_finite():return ""
	# The ordered catalog is already cached. Classify in one pass without
	# allocating an ID array and searching the catalog again for each ID.
	for r in regions():
		var dx:=pos.x-float(r.center[0])
		var dz:=pos.z-float(r.center[1])
		if absf(dx)<=float(r.half[0])+.7 and absf(dz)<=float(r.half[1])+.7:return str(r.id)
	return ""
static func base_ready(flags:Dictionary)->bool:
	var state:Variant=flags.get(W.KEY)
	return W.valid(state,flags) and state.records==W.ORDER
static func order(id:String)->Array:return region(id).get("sites",[]).map(func(s):return s.id)
static func valid(state:Variant,flags:Dictionary)->bool:
	if not base_ready(flags) or not state is Dictionary or state.size()!=2 or state.get("schema")!=1 or state.get("schema") is bool:return false
	var records:Variant=state.get("records")
	if not records is Dictionary or records.is_empty() or records.size()>ids().size():return false
	var prev_complete:=true
	for id in ids():
		if not records.has(id):
			prev_complete=false
			continue
		if not prev_complete:return false
		var row:Variant=records[id]
		var expected:=order(id)
		if not row is Array or row.is_empty() or row.size()>expected.size():return false
		for i in row.size():
			if not row[i] is String or row[i]!=expected[i]:return false
		prev_complete=row==expected
	for id in records:
		if id not in ids():return false
	return true
static func eligible(id:String,flags:Dictionary)->bool:
	if not base_ready(flags) or id not in ids():return false
	var state:Variant=flags.get(KEY,{})
	if not state is Dictionary or (not state.is_empty() and not valid(state,flags)):return false
	var i:=ids().find(id)
	if i==0:return true
	var prior:String=ids()[i-1]
	return state.get("records",{}).get(prior,[])==order(prior)
static func site_at(id:String,pos:Vector3)->Dictionary:
	if not holds(id,pos):return {}
	for site in region(id).sites:
		if pos.distance_to(point(id,site.at))<=1.8:return site
	return {}
static func propose(flags:Dictionary,id:String,site:String)->Dictionary:
	if not eligible(id,flags):return {}
	var records:Dictionary=flags.get(KEY,{}).get("records",{}).duplicate(true)
	var row:Array=records.get(id,[])
	var expected:=order(id)
	if row.size()>=expected.size() or expected[row.size()]!=site:return {}
	row.append(site)
	records[id]=row
	return {"schema":1,"records":records}
static func complete(flags:Dictionary,id:String)->bool:
	var state:Variant=flags.get(KEY)
	return valid(state,flags) and state.records.get(id,[])==order(id)
static func next_id(id:String)->String:
	var i:=ids().find(id)
	return str(ids()[i+1]) if i>=0 and i+1<ids().size() else ""
static func goal(flags:Dictionary,id:String)->Array:
	var records:Array=flags.get(KEY,{}).get("records",{}).get(id,[])
	var r:=region(id)
	if records.size()<r.sites.size():
		var s:Dictionary=r.sites[records.size()]
		return [r.name,("Survey " if s.kind=="survey" else "Meet ")+str(s.title),point(id,s.at)]
	var next:=next_id(id)
	return [r.name,"Continue to "+str(region(next).get("name","the eastern horizon")),exit_at(id)]
