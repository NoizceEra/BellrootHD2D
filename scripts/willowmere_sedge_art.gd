extends RefCounted
## Sedgewater kiosk models: original Blender-baked GLBs in art/willowmere_sedge.
const Kit=preload("res://scripts/lebellia_environment.gd")
const Sedge=preload("res://scripts/willowmere_sedge.gd")
const KIOSK:=[["kiosk",Vector3(0.5,0,-5.0),Vector3(6.0,2,4.2)]]
const STALL:=[["stall",Vector3(6.2,0,-2.6),Vector3(2.4,1,1.5)]]
const ARBORS:=[Vector3(-6.0,0,0),Vector3(6.2,0,0)]
const URNS:=[["urn",Vector3(-8.0,0,-2.9),Vector3(.9,.9,.9)],["urn",Vector3(-8.0,0,2.9),Vector3(.9,.9,.9)],["urn",Vector3(8.0,0,-2.9),Vector3(.9,.9,.9)],["urn",Vector3(8.0,0,2.9),Vector3(.9,.9,.9)]]
const KIT:=[["counter",Vector3(-3.4,0,-2.6),Vector3(2.56,1,1.0)],["shelf",Vector3(3.4,0,-3.2),Vector3(2.14,1,.62)],["stool",Vector3(-3.6,0,-0.7),Vector3(.8,.8,.8)]]
static func prop(world:Node3D,id:String,at:Vector3,yaw:float=0.0)->Node3D:
	var n:=Kit.prop(world,"sedge_"+id,at,1.0,yaw,"willowmere_sedge")
	if n!=null:
		n.remove_meta("capital_environment_id")
		n.set_meta("sedge_asset",id)
	return n
static func place(world:Node3D,rows:Array,c:Vector3)->void:
	for row in rows:
		var at:Vector3=c+row[1]
		var size:Vector3=row[2]
		var yaw:float=float(row[3]) if row.size()>3 else 0.0
		if prop(world,row[0],at,yaw)!=null:world._collider(at+Vector3(0,size.y*.5,0),size)
static func decorate(world:Node3D,lite:bool)->void:
	var c:Vector3=Sedge.BASE
	place(world,KIOSK,c)
	place(world,STALL,c)
	for off in ARBORS:
		prop(world,"arbor",c+off,PI/2)
	place(world,URNS.slice(0,2) if lite else URNS,c)
static func furnish(world:Node3D,c:Vector3)->void:
	place(world,KIT,c)
	preload("res://scripts/swamp_deep.gd").ceiling_vines(world,c)
	preload("res://scripts/swamp_deep.gd").interior_dressing(world,c)
