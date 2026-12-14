extends RefCounted
## Deterministic cosmetic turn-taking. No quest, inventory, navigation or saved state.
const Hero=preload("res://scripts/hero.gd")
const Models=preload("res://scripts/capital_species_3d.gd")
static func conversation(seconds:float,place:int,side:int,paired:bool)->Vector3i:
	var phase:=fposmod(seconds+float(place)*3.7,18.0)
	var inward:=6 if side==0 else 2
	if phase<6.0 or (phase<12.0 and paired):
		var speaking:bool=not paired or (side==0 if phase<6.0 else side==1)
		return Vector3i(inward,posmod(int(seconds*3.0),4) if speaking else 0,1 if speaking else 2)
	if phase<15.0:return Vector3i(inward,0,3)
	return Vector3i(0,posmod(int(seconds*1.5),4),0)
static func work(seconds:float,index:int,work_direction:int,visitor_direction:int=-1)->Vector3i:
	if visitor_direction>=0:return Vector3i(visitor_direction,posmod(int(seconds*1.7),4),2)
	var phase:=fposmod(seconds+float(index)*2.3,14.0)
	if phase<9.0:return Vector3i(work_direction,posmod(int(seconds*3.0),4),1)
	if phase<12.0:return Vector3i(0,0,3)
	return Vector3i(0,posmod(int(seconds*1.5),4),0)
static func apply(actor:Sprite3D,sheet:String,sample:Vector3i)->void:
	if not Models.select_frame(actor,sample.x,sample.y):
		actor.texture=Hero.sheet_frame(sheet,sample.x,sample.y)
	actor.set_meta("civic_activity",sample.z)
