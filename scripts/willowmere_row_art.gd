extends RefCounted
## Lilygate Row models: original Blender-baked GLBs in art/willowmere_row.
const Kit=preload("res://scripts/lebellia_environment.gd")
const Row=preload("res://scripts/willowmere_row.gd")
const HOMES:=[["home_reed",Vector3(-5,0,-7.0),Vector3(5.9,2,4.5)],["home_heron",Vector3(5,0,-7.0),Vector3(5.9,2,4.5)]]
const LAMPS:=[["lantern",Vector3(-10.4,0,2.9),Vector3(.5,.9,.5)],["lantern",Vector3(10.2,0,2.9),Vector3(.5,.9,.5)],["lantern",Vector3(-10.4,0,-3.5),Vector3(.5,.9,.5)],["lantern",Vector3(10.2,0,-3.5),Vector3(.5,.9,.5)]]
const PLANTERS:=[["planter",Vector3(-9.4,0,7.6),Vector3(1.7,.9,1.7)],["planter",Vector3(9.4,0,7.6),Vector3(1.7,.9,1.7)]]
const SEATS:=[["bench",Vector3(0,0,7.4),Vector3(2.05,.9,.6)]]
const REED_KIT:=[["bed",Vector3(-4,0,-2.6),Vector3(1.57,1,2.19)],["loom",Vector3(4,0,-2.8),Vector3(1.48,1,.8)],["table",Vector3(0,0,-2.9),Vector3(1.76,1,1.02)]]
const HERON_KIT:=[["bed",Vector3(-4,0,-2.6),Vector3(1.57,1,2.19)],["hearth",Vector3(4,0,-2.8),Vector3(1.36,1,1.1)],["table",Vector3(0,0,-2.9),Vector3(1.76,1,1.02)]]
static func prop(world:Node3D,id:String,at:Vector3,yaw:float=0.0)->Node3D:
	var n:=Kit.prop(world,"row_"+id,at,1.0,yaw,"willowmere_row")
	if n!=null:
		n.remove_meta("capital_environment_id")
		n.set_meta("row_asset",id)
	return n
static func place(world:Node3D,rows:Array,c:Vector3)->void:
	for row in rows:
		var at:Vector3=c+row[1]
		var size:Vector3=row[2]
		if prop(world,row[0],at)!=null:world._collider(at+Vector3(0,size.y*.5,0),size)
static func decorate(world:Node3D,lite:bool)->void:
	place(world,HOMES,Row.BASE)
	place(world,LAMPS.slice(0,2) if lite else LAMPS,Row.BASE)
	place(world,PLANTERS.slice(0,1) if lite else PLANTERS,Row.BASE)
	place(world,SEATS,Row.BASE)
static func furnish(world:Node3D,c:Vector3,reed:bool)->void:
	place(world,REED_KIT if reed else HERON_KIT,c)
	preload("res://scripts/swamp_deep.gd").ceiling_vines(world,c)
	preload("res://scripts/swamp_deep.gd").interior_dressing(world,c)
