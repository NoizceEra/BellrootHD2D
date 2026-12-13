extends RefCounted
## Native campaign continuity after the crossing. Never authorizes travel.
const City=preload("res://scripts/lebellia.gd")
const Charter=preload("res://scripts/underroot/charter.gd")
const Routes=preload("res://scripts/underroot/routes.gd")
const Plains=preload("res://scripts/underroot/great_plains_story.gd")
static func npc_at(id:String)->Vector3:
	var row:=City.npc(id)
	return City.at(float(row.x),float(row.z)) if not row.is_empty() else City.ARRIVAL
static func goal(flags:Dictionary,pos:Vector3)->Array:
	if not City.Story.M24.complete(flags):return []
	if preload("res://scripts/underroot/campaign_completion.gd").complete(flags):
		return ["World Tree Saga — Complete","The Great Plains route is surveyed. Explore freely or continue into the Outer Realms.",pos]
	if not City.holds(pos):
		return ["The Charter of Open Roads","Return to Chimecross and enter the Lebellia wayfarer gate.",City.GATE]
	for id in ["guide","crown","archive"]:
		if not City.Story.VOICES[id] in flags.get("testimonies",[]):
			return ["The Charter of Open Roads","Hear the "+str(City.npc(id).role)+" testimony (%d/3 recorded)." % City.Story.count(flags),npc_at(id)]
	if Charter.state(flags)!="accepted":
		return ["Underroot — Survey Charter","Speak to Scout Mica at Northwatch and accept the survey charter.",npc_at("watch")]
	return ["Underroot — The Lower Roads","Enter or resume the survey from Scout Mica at Northwatch.",npc_at("watch")]
