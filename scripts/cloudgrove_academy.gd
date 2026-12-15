extends RefCounted
## Academy furniture is cosmetic; the fixed clear centre aisle remains walkable.
const Kit=preload("res://scripts/lebellia_environment.gd")
const FURNITURE=[
	["lectern",Vector3(0,0,-2.5),1.0,0.0],
	["bench",Vector3(-2.6,0,-.4),1.0,PI],
	["bench",Vector3(2.6,0,-.4),1.0,PI],
	["bench",Vector3(-2.6,0,1.5),1.0,PI],
	["bench",Vector3(2.6,0,1.5),1.0,PI],
	["orrery",Vector3(4.3,0,-2.6),.82,0.0],
	["cabinet",Vector3(-4.5,0,-2.8),.82,0.0]
]
static func prop(world:Node3D,kind:String,at:Vector3,size:float=1.0,yaw:float=0.0)->Node3D:
	var n:=Kit.prop(world,"academy_"+kind,at,size,yaw,"cloudgrove_academy")
	if n!=null:
		n.remove_meta("capital_environment_id")
		n.set_meta("academy_asset",kind)
	return n
static func furnish(world:Node3D,c:Vector3)->void:
	for row in FURNITURE:
		var n:=prop(world,str(row[0]),c+row[1],float(row[2]),float(row[3]))
		if n!=null:
			var footprint:Vector3={"lectern":Vector3(1.05,1,.74),"bench":Vector3(2.1,1,.82),"orrery":Vector3(1.24,1,1.24),"cabinet":Vector3(1.48,1,.64)}[row[0]]
			world._collider(c+row[1]+Vector3(0,.5,0),footprint)
