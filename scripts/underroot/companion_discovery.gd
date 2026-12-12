extends RefCounted

## Describes possible Chorling encounters inferred from verified Lumenwater notes.
## This module never grants companions, items, currency, or other rewards.

const REGION := "underroot_lumenwater"
const Field=preload("res://scripts/underroot/field_notes.gd")

const CANDIDATES := [
	{
		"id": "chorling:gleamcoil",
		"name": "Gleamcoil",
		"description": "A shy, spiral-backed Chorling may be tracing the old waterline between the spring and the shell-shaped impression.",
		"observations": ["spring", "waterline", "shell_imprint"],
	},
	{
		"id": "chorling:wayroot",
		"name": "Wayroot",
		"description": "A moss-whiskered Chorling may be comparing the survey post's worn signs with the mark beyond the root crossing.",
		"observations": ["root_span", "survey_post", "weathered_mark"],
	},
]


static func discover(region: String, observations: Array) -> Array[Dictionary]:
	if region != REGION or observations.size()>64:
		return []

	var observed := {}
	for value in observations:
		if not value is String or not Field.RECORDS.has(value):
			return []
		observed[value] = true

	var result: Array[Dictionary] = []
	for candidate in CANDIDATES:
		var matches := true
		for required in candidate.observations:
			if not observed.has(required):
				matches = false
				break
		if matches:
			result.append({
				"id": candidate.id,
				"name": candidate.name,
				"description": candidate.description,
			})
	return result

## Only negotiated server snapshots may enter the shared view. Derived eligibility
## is checked for display consistency; the server still owns every mutation.
static func valid_shared_state(value:Variant)->bool:
	if not value is Dictionary or value.size()!=3 or value.get("scope")!="verified_character":return false
	var notes:Variant=value.get("observations")
	var owned:Variant=value.get("owned")
	if not notes is Array or notes.size()>Field.RECORDS.size() or not owned is Array or owned.size()>CANDIDATES.size():return false
	var seen:Dictionary={}
	for note in notes:
		if not note is String or not Field.RECORDS.has(note) or seen.has(note):return false
		seen[note]=true
	var eligible:Array=[]
	for row in discover(REGION,notes):eligible.append(row.id)
	seen.clear()
	for id in owned:
		if not id is String or not id in eligible or seen.has(id):return false
		seen[id]=true
	return true

static func shared_action(at:Vector3,state:Dictionary)->Dictionary:
	if not valid_shared_state(state):return {}
	var note:=Field.nearby(at)
	if note.is_empty():return {}
	if not note in state.observations:return {"operation":"observe","target":note,"label":"Record "+str(Field.RECORDS[note].name)}
	for row in discover(REGION,state.observations):
		var site:String="shell_imprint" if row.id=="chorling:gleamcoil" else "weathered_mark"
		if note==site and not row.id in state.owned:return {"operation":"befriend","target":row.id,"label":"Befriend "+str(row.name)}
	return {}
