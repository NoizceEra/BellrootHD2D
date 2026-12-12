extends RefCounted
## The Roads That Remember: bounded observations, separate from the four Vault keys.
const Act=preload("res://scripts/underroot/next_act.gd")
const Willow=preload("res://scripts/willowmere.gd")
const Cloud=preload("res://scripts/cloudgrove.gd")
const City=preload("res://scripts/lebellia.gd")
const ORDER:=["waterway","signal","ledger"]
const RECORDS:={
	"waterway":{"region":"willowmere","title":"The Forgotten Inscription","source":"Willowmere conservatory record","observed":"A repeated navigation mark is scratched beside the record of a lantern seed.","uncertainty":"No evidence establishes whether the mark and the seed record share an author."},
	"signal":{"region":"cloudgrove","title":"The Unanswered Signal","source":"Cloudgrove landing","observed":"UNAA-XII detects three faint pulses at the landing, separated by an irregular interval.","uncertainty":"The pulses may be machinery, wind resonance or interference."},
	"ledger":{"region":"lebellia","title":"The Missing Ledger","source":"Northwatch survey desk","observed":"The survey index references a ledger leaf absent from the available copy.","uncertainty":"The leaf may have been moved, misfiled or never copied."}}
static func ready(act:Variant,memory:Variant)->bool:
	return Act.valid(act,memory) and int(act.stage)==4
static func valid(state:Variant,act:Variant,memory:Variant)->bool:
	if not ready(act,memory) or not state is Dictionary or state.size()!=2:return false
	if not (state.get("schema") is int or state.get("schema") is float) or state.schema!=1:return false
	var ids:Variant=state.get("records")
	if not ids is Array or ids.is_empty() or ids.size()>ORDER.size():return false
	for id in ids:
		if not id is String or id not in ORDER or ids.count(id)!=1:return false
	return true
static func add(state:Dictionary,id:String,act:Variant,memory:Variant)->Dictionary:
	if not ready(act,memory) or id not in ORDER or (not state.is_empty() and not valid(state,act,memory)):return {}
	var ids:Array=state.get("records",[]).duplicate()
	if id in ids:return {}
	ids.append(id)
	return {"schema":1,"records":ids}
static func location(id:String)->Vector3:
	match id:
		"waterway":return Willow.CENTRE+Willow.SITES.willowmere_glass.at
		"signal":return Cloud.landing()+Vector3(-3,0,-1)
		"ledger":
			var desk:=City.npc("watch")
			if not desk.is_empty():return City.at(float(desk.x),float(desk.z))
	return Vector3.INF
static func near(region:String,pos:Vector3)->String:
	if not pos.is_finite():return ""
	for id in ORDER:
		if RECORDS[id].region==region and pos.distance_to(location(id))<=1.8:return id
	return ""
static func next_record(state:Dictionary)->String:
	for id in ORDER:
		if not id in state.get("records",[]):return id
	return ""
static func response(choice:String)->String:
	return "The Accord witnesses can compare their copy with these notes." if choice=="share" else "I will keep these notes beside the transcription until you choose to share them."
