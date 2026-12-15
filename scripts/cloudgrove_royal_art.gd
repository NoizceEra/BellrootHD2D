extends RefCounted
const Kit=preload("res://scripts/lebellia_environment.gd")
const ROOM:="cloudgrove_royal_aerie"
const BASE:=Vector3(274,0,-150)
const OUT:=[
 ["villa",Vector3(0,0,0),Vector3(6.4,2,4.0)],
 ["spire",Vector3(-7,0,-3.5),Vector3(1.6,2,1.7)],
 ["spire",Vector3(7,0,-3.5),Vector3(1.6,2,1.7)],
 ["lantern",Vector3(-4.7,0,3.1),Vector3(.92,1,.64)],
 ["lantern",Vector3(4.7,0,3.1),Vector3(.92,1,.64)],
 ["divan",Vector3(-7,0,3.7),Vector3(2.2,1,.85)],
 ["divan",Vector3(7,0,3.7),Vector3(2.2,1,.85)]
]
const IN:=[
 ["divan",Vector3(-3.8,0,-2.3),Vector3(2.2,1,.85)],
 ["divan",Vector3(3.8,0,-2.3),Vector3(2.2,1,.85)],
 ["lantern",Vector3(-4.8,0,1.5),Vector3(.92,1,.64)],
 ["lantern",Vector3(4.8,0,1.5),Vector3(.92,1,.64)]
]
static func prop(world:Node3D,id:String,at:Vector3,yaw:float=0.0)->Node3D:
 var n:=Kit.prop(world,"royal_"+id,at,1.0,yaw,"cloudgrove_royal")
 if n!=null:
  n.remove_meta("capital_environment_id")
  n.set_meta("royal_asset",id)
 return n
static func place(world:Node3D,rows:Array,c:Vector3)->void:
 for row in rows:
  var at:Vector3=c+row[1]
  var size:Vector3=row[2]
  if prop(world,row[0],at)!=null:world._collider(at+Vector3(0,size.y*.5,0),size)
static func decorate(world:Node3D,lite:bool)->void:
 place(world,OUT,BASE)
 var harbor=preload("res://scripts/cloudgrove_harbor_art.gd")
 for x in [-7.0,7.0] if not lite else [-7.0]:
  harbor.prop(world,"root_suspension",BASE+Vector3(x,-.7,5.9))
  harbor.prop(world,"hanging_planter",BASE+Vector3(x,-1.8,6.5))
static func furnish(world:Node3D,c:Vector3)->void:
 place(world,IN,c)
 for x in [-3.3,0,3.3]:
  prop(world,"tapestry",c+Vector3(x,0,-4.20))
 preload("res://scripts/cloudgrove_civic_art.gd").place(world,[["dispatch",Vector3(0,0,-2.8)]],c)
## Under-deck suspension detail: never adds a new walkable surface or collider.
static func bridges(world:Node3D,center:Vector3,rects:Array,lite:bool)->void:
 for i in range(17,rects.size()):
  if lite and i%3!=0:continue
  var r:Rect2=rects[i]
  var m:=r.get_center()
  var horizontal:=r.size.x>r.size.y
  var offset:=Vector3(0,0,r.size.y*.5-.22) if horizontal else Vector3(r.size.x*.5-.22,0,0)
  var base:=center+Vector3(m.x,-.31,m.y)
  prop(world,"bridge_brace",base+offset,0.0 if horizontal else PI*.5)
  if not lite:prop(world,"bridge_brace",base-offset,0.0 if horizontal else PI*.5)
