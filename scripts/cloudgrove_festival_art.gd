extends RefCounted
const Kit=preload("res://scripts/lebellia_environment.gd")
const F=preload("res://scripts/cloudgrove_festival.gd")
const OUT:=[
 ["stage",Vector3(0,0,-3),Vector3(5.3,1,5.3)],
 ["chimes",Vector3(-6,0,-2),Vector3(1.5,1,1.5)],
 ["feast",Vector3(6,0,0),Vector3(2.4,1,1.1)],
 ["banner",Vector3(-6,0,4),Vector3(4.0,1,.7)],
 ["banner",Vector3(6,0,4),Vector3(4.0,1,.7)]
]
const IN:=[
 ["chimes",Vector3(-4,0,-2.8),Vector3(1.5,1,1.5)],
 ["feast",Vector3(3.8,0,-2.8),Vector3(2.4,1,1.1)]
]
static func prop(world:Node3D,id:String,at:Vector3)->Node3D:
 var n:=Kit.prop(world,"festival_"+id,at,1.0,0.0,"cloudgrove_festival")
 if n!=null:
  n.remove_meta("capital_environment_id")
  n.set_meta("wind_festival_asset",id)
 return n
static func place(world:Node3D,rows:Array,c:Vector3)->void:
 for row in rows:
  var at:Vector3=c+row[1]
  var size:Vector3=row[2]
  if prop(world,row[0],at)!=null:world._collider(at+Vector3(0,size.y*.5,0),size)
static func decorate(world:Node3D,lite:bool)->void:
 place(world,OUT,F.BASE)
 for id in F.STOPS:
  var at:Vector3=F.STOPS[id]+Vector3(0,0,-1.25)
  if prop(world,"ticket",at)!=null:world._collider(at+Vector3(0,.5,0),Vector3(1,1,1))
 var harbor=preload("res://scripts/cloudgrove_harbor_art.gd")
 for x in [-7,7] if not lite else [-7]:
  harbor.prop(world,"root_suspension",F.BASE+Vector3(x,-.75,5.9))
  harbor.prop(world,"hanging_planter",F.BASE+Vector3(x,-2.0,7.0))
static func furnish(world:Node3D,c:Vector3)->void:
 place(world,IN,c)
 preload("res://scripts/cloudgrove_civic_art.gd").place(world,[["dispatch",Vector3(0,0,-2.8)],["bench",Vector3(-4,0,1.4)],["bench",Vector3(4,0,1.4)]],c)
