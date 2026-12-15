extends RefCounted
const Kit=preload("res://scripts/lebellia_environment.gd")
const LAYOUTS={
	"cloudgrove_laboratory":[
		["alchemy",Vector3(-3.8,0,-2.6),Vector3(1.62,1,.88)],
		["alchemy",Vector3(3.8,0,-2.6),Vector3(1.62,1,.88)],
		["astrolabe",Vector3(0,0,-3.1),Vector3(1.2,1,1.2)],
		["garden",Vector3(-4.8,0,1.8),Vector3(1.2,1,1.2)],
		["garden",Vector3(4.8,0,1.8),Vector3(1.2,1,1.2)]],
	"cloudgrove_scriptorium":[
		["scrollrack",Vector3(-3.5,0,-3.4),Vector3(1.55,1,.68)],
		["scrollrack",Vector3(3.5,0,-3.4),Vector3(1.55,1,.68)],
		["scriptorium",Vector3(-2.8,0,-.8),Vector3(1.6,1,.82)],
		["scriptorium",Vector3(2.8,0,-.8),Vector3(1.6,1,.82)],
		["scriptorium",Vector3(-2.8,0,1.5),Vector3(1.6,1,.82)],
		["scriptorium",Vector3(2.8,0,1.5),Vector3(1.6,1,.82)]]
}
static func prop(world:Node3D,kind:String,at:Vector3)->Node3D:
	var n:=Kit.prop(world,"academy_"+kind,at,1.0,0.0,"cloudgrove_academy_depth")
	if n!=null:
		n.remove_meta("capital_environment_id")
		n.set_meta("academy_depth_asset",kind)
	return n
static func furnish(world:Node3D,id:String,c:Vector3)->void:
	for row in LAYOUTS.get(id,[]):
		if prop(world,row[0],c+row[1])!=null:
			world._collider(c+row[1]+Vector3(0,.5,0),row[2])
static func courtyard(world:Node3D,c:Vector3)->void:
	for x in [-5.0,5.0]:
		if prop(world,"garden",c+Vector3(x,0,-3.0))!=null:
			world._collider(c+Vector3(x,.5,-3.0),Vector3(1.2,1,1.2))
	for x in [-2.2,2.2]:
		if prop(world,"banner",c+Vector3(x,0,3.1))!=null:
			world._collider(c+Vector3(x,.5,3.1),Vector3(.56,1,.50))
