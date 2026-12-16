extends RefCounted
## Lantern Quay models: original Blender-baked GLBs in art/willowmere_quay.
const Kit=preload("res://scripts/lebellia_environment.gd")
const Quay=preload("res://scripts/willowmere_quay.gd")
const HUT_ROWS:=[["hut",Vector3(-6.5,0,4.2),Vector3(6.0,2,4.5),PI]]
const SHRINE:=[["shrine",Vector3(7.4,0,3.6),Vector3(1.9,1.8,1.9)]]
const LAMPS:=[["lantern",Vector3(-10.2,0,-3.2),Vector3(.5,.9,.5)],["lantern",Vector3(10.2,0,-3.2),Vector3(.5,.9,.5)],["lantern",Vector3(-10.2,0,3.2),Vector3(.5,.9,.5)],["lantern",Vector3(10.2,0,3.2),Vector3(.5,.9,.5)]]
const CRATES:=[["crate",Vector3(2.8,0,5.2),Vector3(1.1,1,1.15)],["crate",Vector3(6.0,0,-5.2),Vector3(1.1,1,1.15)]]
const BERTH:=[Vector3(5.2,0,11.0),Vector3(7.9,0,12.2)]
const KIT:=[["bed",Vector3(-4,0,-2.6),Vector3(1.57,1,2.19)],["oars",Vector3(4,0,-2.85),Vector3(1.7,1,.55)],["table",Vector3(0,0,-2.9),Vector3(1.76,1,1.02)]]
static func prop(world:Node3D,id:String,at:Vector3,yaw:float=0.0)->Node3D:
	var n:=Kit.prop(world,"quay_"+id,at,1.0,yaw,"willowmere_quay")
	if n!=null:
		n.remove_meta("capital_environment_id")
		n.set_meta("quay_asset",id)
	return n
static func place(world:Node3D,rows:Array,c:Vector3)->void:
	for row in rows:
		var at:Vector3=c+row[1]
		var size:Vector3=row[2]
		var yaw:float=float(row[3]) if row.size()>3 else 0.0
		if prop(world,row[0],at,yaw)!=null:world._collider(at+Vector3(0,size.y*.5,0),size)
static func decorate(world:Node3D,lite:bool)->void:
	var c:Vector3=Quay.QUAY
	place(world,HUT_ROWS,c)
	place(world,SHRINE,c)
	place(world,LAMPS.slice(0,2) if lite else LAMPS,c)
	place(world,CRATES if not lite else CRATES.slice(0,1),c)
	# The pier and the moored skiff sit over the water beyond the south rail.
	prop(world,"pier",c+BERTH[0])
	prop(world,"skiff",c+BERTH[1],.3)
static func furnish(world:Node3D,c:Vector3)->void:
	place(world,KIT,c)
	preload("res://scripts/swamp_deep.gd").ceiling_vines(world,c)
	preload("res://scripts/swamp_deep.gd").interior_dressing(world,c)
