extends RefCounted
const Kit=preload("res://scripts/lebellia_environment.gd")
const Motion=preload("res://scripts/cloudgrove_ship_motion.gd")
const Flow=preload("res://scripts/cloudfall_flow.gd")
const HARBOR:=[["mooring",Vector3(-9,0,-3.8),Vector3(2,2,1.6)],["mooring",Vector3(9,0,-3.8),Vector3(2,2,1.6)],["cargo",Vector3(-8.5,0,3.8),Vector3(1.5,1,1.6)],["cargo",Vector3(8.5,0,3.8),Vector3(1.5,1,1.6)]]
const GARDEN:=[["hanging_planter",Vector3(-8,0,-2.6),Vector3(2.1,1,2.1)],["hanging_planter",Vector3(8,0,-2.6),Vector3(2.1,1,2.1)],["hanging_planter",Vector3(-8,0,3.5),Vector3(2.1,1,2.1)],["hanging_planter",Vector3(8,0,3.5),Vector3(2.1,1,2.1)],["trellis",Vector3(-4.8,0,3.5),Vector3(2.7,1,.86)],["trellis",Vector3(4.8,0,3.5),Vector3(2.7,1,.86)]]
static func prop(world:Node3D,id:String,at:Vector3,yaw:float=0.0)->Node3D:
 var n:=Kit.prop(world,"harbor_"+id,at,1.0,yaw,"cloudgrove_harbor")
 if n!=null:
  n.remove_meta("capital_environment_id")
  n.set_meta("harbor_asset",id)
 return n
static func place(world:Node3D,rows:Array,c:Vector3)->void:
 for row in rows:
  var at:Vector3=c+row[1]
  var size:Vector3=row[2]
  if prop(world,row[0],at)!=null:world._collider(at+Vector3(0,size.y*.5,0),size)
static func decorate(world:Node3D,c:Vector3,harbor:bool,lite:bool)->void:
 place(world,HARBOR if harbor else GARDEN,c)
 if harbor:
  var ship:=prop(world,"skyship",c+Vector3(-5,-.6,-8.0),.1)
  if ship!=null and not lite:Motion.attach(ship,world)
  if not lite:
   var second:=prop(world,"skyship",c+Vector3(5,-1.0,-9.5),-.18)
   if second!=null:Motion.attach(second,world)
 for x in [-8,8] if not lite else [-8]:
  prop(world,"root_suspension",c+Vector3(x,-.7,5.9))
 if not harbor:
  for x in [-8,8] if not lite else [-8]:
   var waterfall:=prop(world,"cascade",c+Vector3(x,.05,6.1))
   if waterfall!=null:Flow.attach(waterfall,world,lite)
   prop(world,"hanging_planter",c+Vector3(x,-2.1,7.5))
static func furnish(world:Node3D,c:Vector3,harbor:bool)->void:
 var rows:Array=[["cargo",Vector3(-4,0,-2.8),Vector3(1.5,1,1.6)],["cargo",Vector3(4,0,-2.8),Vector3(1.5,1,1.6)]] if harbor else [["hanging_planter",Vector3(-4,0,-2.8),Vector3(2.1,1,2.1)],["hanging_planter",Vector3(4,0,-2.8),Vector3(2.1,1,2.1)]]
 place(world,rows,c)
 preload("res://scripts/cloudgrove_civic_art.gd").place(world,[["dispatch",Vector3(0,0,-2.8)],["bench",Vector3(-4,0,1.4)],["bench",Vector3(4,0,1.4)]],c)
