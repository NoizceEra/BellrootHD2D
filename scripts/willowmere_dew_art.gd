extends RefCounted
## Dewfall Garden models: original Blender-baked GLBs in art/willowmere_dew.
const Kit=preload("res://scripts/lebellia_environment.gd")
const Garden=preload("res://scripts/willowmere_garden.gd")
const ARCHES:=[Vector3(-7.6,0,0),Vector3(7.6,0,0)]
const BEDS:=[["bed",Vector3(-7.2,0,-4.4),Vector3(2.4,1,1.3)],["bed",Vector3(7.2,0,-4.4),Vector3(2.4,1,1.3)],["bed",Vector3(-7.2,0,4.4),Vector3(2.4,1,1.3)],["bed",Vector3(7.2,0,4.4),Vector3(2.4,1,1.3)]]
const BENCHES:=[["bench",Vector3(-3.8,0,4.5),Vector3(2.05,1,.7),PI],["bench",Vector3(3.8,0,4.5),Vector3(2.05,1,.7),PI]]
const LAMPS:=[["lamp",Vector3(-9.6,0,-2.8),Vector3(.55,.9,.55)],["lamp",Vector3(9.6,0,-2.8),Vector3(.55,.9,.55)],["lamp",Vector3(-9.6,0,2.8),Vector3(.55,.9,.55)],["lamp",Vector3(9.6,0,2.8),Vector3(.55,.9,.55)]]
const SHRINE:=[["shrine",Vector3(0,0,-8.2),Vector3(1.9,1.2,1.9)]]
static func prop(world:Node3D,id:String,at:Vector3,yaw:float=0.0)->Node3D:
	var n:=Kit.prop(world,"dew_"+id,at,1.0,yaw,"willowmere_dew")
	if n!=null:
		n.remove_meta("capital_environment_id")
		n.set_meta("dew_asset",id)
	return n
static func place(world:Node3D,rows:Array,c:Vector3)->void:
	for row in rows:
		var at:Vector3=c+row[1]
		var size:Vector3=row[2]
		var yaw:float=float(row[3]) if row.size()>3 else 0.0
		if prop(world,row[0],at,yaw)!=null:world._collider(at+Vector3(0,size.y*.5,0),size)
static func decorate(world:Node3D,lite:bool)->void:
	var c:Vector3=Garden.BASE
	for off in ARCHES:
		prop(world,"arch",c+off,PI/2)
	place(world,SHRINE,c)
	place(world,BEDS.slice(0,2) if lite else BEDS,c)
	place(world,BENCHES,c)
	place(world,LAMPS.slice(0,2) if lite else LAMPS,c)
