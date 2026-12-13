extends RefCounted
const F=preload("res://scripts/underroot/great_plains_story.gd")
const KEY:="underroot_windgrass"
const ID:="great_plains_windgrass"
const NAME:="Windgrass Reach"
const CENTER:=Vector3(1450,0,400)
const ARRIVAL:=CENTER+Vector3(-45,0,0)
const FRONTIER_EXIT:=Vector3(1339,0,400)
const ORDER:=["courier","owl_watch","waystation"]
const SITES:={"courier":Vector3(-22,0,7),"owl_watch":Vector3(4,0,-8),"waystation":Vector3(28,0,5)}
static func eligible(flags:Dictionary)->bool:
	var state:Variant=flags.get(F.KEY)
	return F.valid(state,flags) and state.records==F.ORDER
static func holds(pos:Vector3)->bool:
	return pos.is_finite() and absf(pos.x-CENTER.x)<=50.7 and absf(pos.z-CENTER.z)<=30.7
static func at_site(pos:Vector3)->String:
	if not holds(pos):return ""
	for id in ORDER:
		if pos.distance_to(CENTER+SITES[id])<=1.8:return id
	return ""
static func valid(state:Variant,flags:Dictionary)->bool:
	if not eligible(flags) or not state is Dictionary or state.size()!=2 or state.get("schema")!=1 or state.get("schema") is bool:return false
	var records:Variant=state.get("records")
	if not records is Array or records.is_empty() or records.size()>ORDER.size():return false
	for i in records.size():
		if not records[i] is String or records[i]!=ORDER[i]:return false
	return true
static func propose(flags:Dictionary,id:String)->Dictionary:
	if not eligible(flags):return {}
	var state:Variant=flags.get(KEY,{})
	if not state is Dictionary or (not state.is_empty() and not valid(state,flags)):return {}
	var records:Array=state.get("records",[]).duplicate()
	if records.size()>=ORDER.size() or ORDER[records.size()]!=id:return {}
	records.append(id)
	return {"schema":1,"records":records}
static func speech(id:String,flags:Dictionary)->String:
	if not eligible(flags):return ""
	match id:
		"courier":return "Aster here. My satchel holds the western watch report. We carry more than supplies; every report helps the next traveler find their way home. Rowan says you came through the Vault. Take our report to the owl signal keeper. Let the records speak before we guess what lies beyond the horizon."
		"owl_watch":return "The western report agrees with our signal. Our colleagues inside the Tree work with the turtles; out here, the watch changes with the wind. Four restored bells, one reopened crossing, and now a route we can compare together. Carry this observation to the eastern automaton. The final report will finish your survey, not answer every mystery. Wherever you travel next, the watch will keep a lantern for the road home."
		"waystation":return "Outer Watch route confirmed. Western and eastern lanterns agree. UNAA-XII, record this surveyed road. From the first bell in Chimecross to the last lantern here, your journey holds together. The World Tree Saga is complete. Beyond this post, the Outer Realms await; the map is unfinished."
	return ""
static func objective(flags:Dictionary)->String:
	var records:Variant=flags.get(KEY,{})
	var count:int=records.records.size() if valid(records,flags) else 0
	return ["Meet the fox courier","Compare the owl watch signals","Confirm the automaton waystation","Windgrass surveyed — the eastern horizon awaits"][count]
static func goal(flags:Dictionary)->Vector3:
	var records:Variant=flags.get(KEY,{})
	var count:int=records.records.size() if valid(records,flags) else 0
	return CENTER+Vector3(45,0,0) if count==ORDER.size() else CENTER+SITES[ORDER[count]]
