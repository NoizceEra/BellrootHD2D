extends SceneTree
const R=preload("res://scripts/interiors.gd")
const C=preload("res://scripts/cloudgrove.gd")
const A=preload("res://scripts/cloudgrove_royal_art.gd")
const Royal=preload("res://scripts/cloudgrove_royal.gd")
const I=preload("res://scripts/items.gd")
const Town=preload("res://scripts/town.gd")
class P extends Node3D:
 var alive:=true
class Stream extends RefCounted:
 var live:Dictionary={}
 func update(_p:Vector3)->void:pass
class W extends Node3D:
 var room_stream:=Stream.new()
 var region_stream:=Stream.new()
 var bounds:Array=[]
 func _collider(at:Vector3,size:Vector3)->void:
  bounds.append(Rect2(Vector2(at.x,at.z)-Vector2(size.x,size.z)*.5,Vector2(size.x,size.z)))
class G extends Node:
 var player:=P.new()
 var world:=W.new()
 var shared_presence:Node
 var flags:Dictionary={"chests":[],"bag":{},"gear":{},"coins":100}
 var saves:=true
 var combat:=false
 var message:=""
 func in_combat()->bool:return combat
 func save_game()->bool:return saves
 func say(v:String)->void:message=v
 func _deny(v:String)->bool:
  message=v
  return false
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
 checks+=1
 if not ok:
  failures+=1
  push_error(label)
func _initialize()->void:call_deferred("run")
func clear(p:Vector2,boxes:Array)->bool:
 for box in boxes:
  if box.grow(.28).has_point(p):return false
 return true
func reachable(start:Vector2,target:Vector2,boxes:Array)->bool:
 var first:=Vector2i(roundi(start.x*2),roundi(start.y*2))
 var end:=Vector2i(roundi(target.x*2),roundi(target.y*2))
 var visited:Dictionary={first:true}
 var queue:Array[Vector2i]=[first]
 var head:=0
 while head<queue.size():
  var q:=queue[head]
  head+=1
  if q==end:return true
  for dir in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
   var n:Vector2i=q+dir
   if visited.has(n):continue
   var p:=Vector2(n)*.5
   if not Rect2(-15,-5.5,24.5,11).has_point(p):continue
   if not C.walkable(A.BASE.x+p.x,A.BASE.z+p.y) or not clear(p,boxes):continue
   visited[n]=true
   queue.append(n)
 return false
func run()->void:
 var g:=G.new()
 root.add_child(g)
 g.add_child(g.player)
 g.add_child(g.world)
 var door:Vector3=R.LIST[Royal.ROOM].door
 g.player.global_position=door
 check(R.action(g)==["enter",Royal.ROOM],"door interaction")
 for x in range(252,275):
  check(C.walkable(float(x),-150),"bridge connection")
 check(not C.walkable(260,-145),"void beside bridge")
 for lite in [true,false]:
  var host:=W.new()
  root.add_child(host)
  A.decorate(host,lite)
  check(host.get_child_count()==(9 if lite else 11),"district prop count")
  check(host.bounds.size()==7,"collider count")
  var boxes:Array=[]
  for i in host.bounds.size():
   var b:Rect2=host.bounds[i]
   b.position-=Vector2(A.BASE.x,A.BASE.z)
   boxes.append(b)
   check(Rect2(-10,-6,20,12).encloses(b),"island bounds")
   for j in range(i):check(not b.intersects(boxes[j]),"no overlap")
  check(reachable(Vector2(-13,0),Vector2(0,2.5),boxes),"walk from bridge around villa to door")
  for id in ["sky-royal-aldren","sky-royal-ceris"]:
   var npc:Dictionary=I.NPCS[id]
   var p:=Vector2(npc.at.x-A.BASE.x,npc.at.z-A.BASE.z)
   check(C.walkable(npc.at.x,npc.at.z) and clear(p,boxes),"resident safe")
   check(reachable(Vector2(-13,0),p,boxes),"resident reachable")
   check(ResourceLoader.exists("res://art/capital_pixel/"+str(npc.sheet).trim_prefix("sky:")+".png"),"resident art")
   if Town.WALKS.has(id):
    for point in Town.WALKS[id].points:
     check(clear(Vector2(point.x-A.BASE.x,point.z-A.BASE.z),boxes),"walk route clear")
  for n in host.get_children():
   var meshes:=n.find_children("*","MeshInstance3D",true,false)
   check(meshes.size()==1 and meshes[0].mesh.get_surface_count()==1,"single surface")
  host.free()
  var bridges:=W.new()
  root.add_child(bridges)
  A.bridges(bridges,C.CENTRE,C.BRIDGES,lite)
  var expected:=0
  for i in range(17,C.BRIDGES.size()):
   if not lite or i%3==0:expected+=1 if lite else 2
  check(bridges.get_child_count()==expected,"bridge detail budget")
  check(bridges.bounds.is_empty(),"no new bridge colliders")
  for n in bridges.get_children():
   check(n.position.y<0,"below deck")
  bridges.free()
 var interior:=W.new()
 root.add_child(interior)
 A.furnish(interior,Vector3.ZERO)
 check(interior.get_child_count()==8 and interior.bounds.size()==5,"salon furnishings")
 for i in interior.bounds.size():
  var b:Rect2=interior.bounds[i]
  check(Rect2(-6,-4.5,12,9).encloses(b),"room bounds")
  check(not b.intersects(Rect2(-.75,-1.9,1.5,5)),"clear aisle")
  for j in range(i):check(not b.intersects(interior.bounds[j]),"no overlap")
 interior.free()
 g.player.global_position=R.inspect_spot(Royal.ROOM)
 check(R.action(g)==["royal_register",Royal.ROOM],"register action")
 R.interact(g)
 check(not Royal.HONOR in g.flags.chests,"prerequisite")
 g.flags.chests.append(Royal.Civic.COMPLETE)
 R.interact(g)
 check(not Royal.HONOR in g.flags.chests,"both services required")
 g.flags.chests.append(Royal.Harbor.DONE)
 g.combat=true
 R.interact(g)
 check(not Royal.HONOR in g.flags.chests,"combat gate")
 g.combat=false
 g.saves=false
 R.interact(g)
 check(not Royal.HONOR in g.flags.chests and g.flags.coins==100 and I.count(g.flags,"driftglass")==0,"rollback")
 g.saves=true
 R.interact(g)
 check(Royal.HONOR in g.flags.chests and g.flags.coins==400 and I.count(g.flags,"driftglass")==3,"commendation")
 R.interact(g)
 check(g.flags.chests.count(Royal.HONOR)==1 and g.flags.coins==400 and I.count(g.flags,"driftglass")==3,"no duplicate")
 g.free()
 print("ROYAL_AERIE_SMOKE ",checks," checks; ",failures," failures")
 quit(0 if failures==0 else 1)
