extends RefCounted
const Kit=preload("res://scripts/lebellia_environment.gd")
const Homes=preload("res://scripts/cloudgrove_residential.gd")
const OUT:=[["home_lapis",Vector3(-5,0,0),Vector3(5.9,2,5.66)],["home_sage",Vector3(5,0,0),Vector3(5.9,2,5.66)]]
const HEARTH:=[["bed",Vector3(-4,0,-2.5),Vector3(1.57,1,2.19)],["stove",Vector3(4,0,-2.8),Vector3(1.35,1,1.05)],["table",Vector3(0,0,-2.8),Vector3(1.76,1,1.02)]]
const LOOM:=[["bed",Vector3(-4,0,-2.5),Vector3(1.57,1,2.19)],["loom",Vector3(4,0,-2.8),Vector3(1.48,1,.8)],["table",Vector3(0,0,-2.8),Vector3(1.76,1,1.02)]]
static func prop(world:Node3D,id:String,at:Vector3)->Node3D:
 var n:=Kit.prop(world,"residential_"+id,at,1.0,0.0,"cloudgrove_residential")
 if n!=null:
  n.remove_meta("capital_environment_id")
  n.set_meta("residential_asset",id)
 return n
static func place(world:Node3D,rows:Array,c:Vector3)->void:
 for row in rows:
  var at:Vector3=c+row[1]
  var size:Vector3=row[2]
  if prop(world,row[0],at)!=null:world._collider(at+Vector3(0,size.y*.5,0),size)
static func decorate(world:Node3D,lite:bool)->void:
 place(world,OUT,Homes.BASE)
 var civic=preload("res://scripts/cloudgrove_civic_art.gd")
 civic.place(world,[["bench",Vector3(0,0,4.2)]],Homes.BASE)
 var harbor=preload("res://scripts/cloudgrove_harbor_art.gd")
 for x in [-6,6] if not lite else [-6]:
  harbor.prop(world,"root_suspension",Homes.BASE+Vector3(x,-.8,5.9))
  harbor.prop(world,"hanging_planter",Homes.BASE+Vector3(x,-1.8,7.0))
static func furnish(world:Node3D,c:Vector3,hearth:bool)->void:
 place(world,HEARTH if hearth else LOOM,c)
 preload("res://scripts/cloudgrove_civic_art.gd").place(world,[["bench",Vector3(-4,0,1.4)],["bench",Vector3(4,0,1.4)]],c)
 preload("res://scripts/cloudgrove_skyroot_art.gd").label(world,c+Vector3(0,0,-1.3),"Household table" if hearth else "Curtain work order")
