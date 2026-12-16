extends SceneTree
const Main=preload("res://main.tscn")
const C=preload("res://scripts/cloudgrove.gd")
const Atlas=preload("res://scripts/realm_atlas.gd")
const Lite=preload("res://scripts/lite.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
 checks+=1
 if not ok:
  failures+=1
  push_error("CROWN_GROVE_FAIL "+label)
func _initialize()->void:call_deferred("run")
func clear_ground(p:Vector2,boxes:Array)->bool:
 for delta in [Vector2.ZERO,Vector2(.28,0),Vector2(-.28,0),Vector2(0,.28),Vector2(0,-.28)]:
  if not C.walkable(p.x+delta.x,p.y+delta.y):return false
 for box:Rect2 in boxes:
  if box.grow(.28).has_point(p):return false
 return true
func run()->void:
 if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":quit(2);return
 var world=Main.instantiate()
 root.add_child(world)
 var g=world.game
 g.choose_class("bellstaff")
 g.ensure_gear()
 world.region_stream.ensure("cloudgrove")
 check(world.region_stream.live.has("cloudgrove"),"actual Cloudgrove stream")
 if not world.region_stream.live.has("cloudgrove"):
  world.free();quit(1);return
 var grove:Node3D=world.region_stream.live.cloudgrove.root
 var boxes:Array=[]
 for raw in grove.find_children("*","CollisionShape3D",true,false):
  var c:=raw as CollisionShape3D
  var box_shape:=c.shape as BoxShape3D
  if c.disabled or box_shape==null:continue
  var size:Vector3=box_shape.size
  var aabb:AABB=c.global_transform*AABB(-size*.5,size)
  if aabb.end.y<=0 or aabb.position.y>=1.5:continue
  boxes.append(Rect2(Vector2(aabb.position.x,aabb.position.z),Vector2(aabb.size.x,aabb.size.z)))
 var origin:=Vector2(C.CENTRE.x,C.CENTRE.z)
 # Verify both visible bypasses, then the bridge and the complete promenade.
 for side in [-1.0,1.0]:
  var points:Array[Vector2]=[Vector2(0,-46.25),Vector2(side*5.5,-46.25),Vector2(side*5.5,-54.65),Vector2(0,-54.65),Vector2(0,-68),Vector2(0,-74)]
  for i in range(points.size()-1):
   var a:Vector2=points[i]
   var b:Vector2=points[i+1]
   var steps:=ceili(a.distance_to(b)*4.0)
   for j in range(steps+1):
    var q:=a.lerp(b,float(j)/maxi(1,steps))
    check(clear_ground(origin+q,boxes),"walkable and collider-clear path "+str(q))
 check(not C.walkable(33,-228),"bridge side is void")
 check(not C.walkable(30,-247),"north boundary is void")
 var labels:=0
 for raw in grove.find_children("*","Label3D",true,false):
  if raw.text=="Crown Grove":labels+=1
 check(labels==1,"one streamed sanctuary sign")
 for row in C.FOES:
  check(not Rect2(-12,-76,24,16).has_point(Vector2(row[1],row[2])),"no hostile spawn in sanctuary")
 world.free()
 print("CROWN_GROVE_SMOKE ",checks," checks; ",failures," failures; lite=",Lite.on())
 quit(0 if failures==0 else 1)
