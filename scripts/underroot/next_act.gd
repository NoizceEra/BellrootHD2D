extends RefCounted
const U=preload("res://scripts/underroot/unaa.gd")
const REGION:="underroot_vault"
const NAME:="Lantern Vault"
const SITES:={"listen":Vector3(-10,0,-4),"relay":Vector3(0,0,-4),"custodian":Vector3(12,0,4)}
const CHOICES:=["preserve","share"]
const REST:=Vector3(-15,0,-6)
const ENCOUNTERS:=["vault_listener","vault_relay","vault_custodian"]
const SPAWNS:={"vault_listener":Vector3(-12,0,5),"vault_relay":Vector3(0,0,5),"vault_custodian":Vector3(12,0,-4)}
static func encounter(stage:int)->String:
	return ENCOUNTERS[stage] if stage>=0 and stage<ENCOUNTERS.size() else ""
static func rest_at(local:Vector3)->bool:
	return local.is_finite() and local.distance_to(REST)<=1.8
static func ready(memory:Variant)->bool:
	return U.valid(memory) and memory.records.size()==U.ORDER.size()
static func valid(state:Variant,memory:Variant)->bool:
	if not ready(memory) or not state is Dictionary or state.size()!=3:return false
	if not (state.get("schema") is int or state.get("schema") is float) or state.schema!=1:return false
	if not (state.get("stage") is int or state.get("stage") is float):return false
	if not is_finite(float(state.stage)) or float(state.stage)!=floor(float(state.stage)) or float(state.stage)<1.0 or float(state.stage)>4.0:return false
	if not state.get("choice") is String:return false
	return state.choice in CHOICES if int(state.stage)==4 else state.choice==""
static func propose(state:Dictionary,step:String,memory:Variant)->Dictionary:
	if not ready(memory) or (not state.is_empty() and not valid(state,memory)):return {}
	var stage:int=int(state.get("stage",0))
	if stage==0 and step=="listen":return {"schema":1,"stage":1,"choice":""}
	if stage==1 and step=="relay":return {"schema":1,"stage":2,"choice":""}
	if stage==2 and step=="custodian":return {"schema":1,"stage":3,"choice":""}
	if stage==3 and step in CHOICES:return {"schema":1,"stage":4,"choice":step}
	return {}
static func site_at(pos:Vector3)->String:
	if not pos.is_finite():return ""
	for id in SITES:
		if pos.distance_to(SITES[id])<=1.8:return id
	return ""
static func objective(stage:int)->String:
	match stage:
		0:return "Read the Listening Hall inscription"
		1:return "Align the resonance relay"
		2:return "Resolve the Vault Custodian"
		3:return "Choose how to preserve the transcription"
	return "The Roads That Remember — future chapter"
