extends SceneTree
const Homes=preload("res://scripts/cloudgrove_residential.gd")
const Art=preload("res://scripts/cloudgrove_residential_art.gd")
const Rooms=preload("res://scripts/interiors.gd")
const Cloud=preload("res://scripts/cloudgrove.gd")
const Items=preload("res://scripts/items.gd")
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
func run()->void:
 var g:=G.new()
 root.add_child(g)
 g.add_child(g.player)
 g.add_child(g.world)
 for room in [Homes.HEARTH,Homes.LOOM]:
  var door:Vector3=Rooms.LIST[room].door
  g.player.global_position=door
  check(Cloud.walkable(door.x,door.z),"door ground")
  check(Rooms.action(g)==["enter",room],"door entry")
  g.player.global_position=Rooms.inspect_spot(room)
  check(Rooms.action(g)==["household_visit",room],"table action")
 for x in range(280,294):
  check(Cloud.walkable(float(x),-150),"connected bridge")
 check(not Cloud.walkable(287,-145),"bridge side void")
 for id in ["sky-silkwind-mira","sky-silkwind-lyra"]:
  var npc:Dictionary=Items.NPCS[id]
  check(Cloud.walkable(npc.at.x,npc.at.z),"resident ground")
  check(ResourceLoader.exists("res://art/capital_pixel/"+str(npc.sheet).trim_prefix("sky:")+".png"),"resident texture")
  if Town.WALKS.has(id):
   for p in Town.WALKS[id].points:check(Cloud.walkable(p.x,p.z),"walking route")
 for lite in [true,false]:
  var host:=W.new()
  root.add_child(host)
  Art.decorate(host,lite)
  check(host.get_child_count()==(5 if lite else 7),"outdoor models")
  check(host.bounds.size()==3,"outdoor collisions")
  for i in host.bounds.size():
   var b:Rect2=host.bounds[i]
   check(Rect2(290,-156,20,12).encloses(b),"island fit")
   for room in [Homes.HEARTH,Homes.LOOM]:
    var door:Vector3=Rooms.LIST[room].door
    check(not b.grow(.3).has_point(Vector2(door.x,door.z)),"door clearance")
   for j in range(i):check(not b.intersects(host.bounds[j]),"no overlap")
  for node in host.get_children():
   var meshes:=node.find_children("*","MeshInstance3D",true,false)
   check(meshes.size()==1 and meshes[0].mesh.get_surface_count()==1,"actual imported GLB")
  host.free()
 for hearth in [true,false]:
  var host:=W.new()
  root.add_child(host)
  Art.furnish(host,Vector3.ZERO,hearth)
  check(host.get_child_count()==6,"interior furnishing and sign")
  check(host.bounds.size()==5,"furniture colliders")
  for i in host.bounds.size():
   var b:Rect2=host.bounds[i]
   check(Rect2(-6,-4.5,12,9).encloses(b),"room fit")
   check(not b.intersects(Rect2(-.75,-1.9,1.5,5)),"aisle clear")
   for j in range(i):check(not b.intersects(host.bounds[j]),"no overlap")
  host.free()
 g.player.global_position=Rooms.inspect_spot(Homes.LOOM)
 Rooms.interact(g)
 check(Homes.phase(g.flags)==0,"request prerequisite")
 g.player.global_position=Rooms.inspect_spot(Homes.HEARTH)
 g.combat=true
 Rooms.interact(g)
 check(Homes.phase(g.flags)==0,"combat gate")
 g.combat=false
 g.saves=false
 Rooms.interact(g)
 check(Homes.phase(g.flags)==0,"request rollback")
 g.saves=true
 Rooms.interact(g)
 check(Homes.phase(g.flags)==1,"request recorded")
 g.player.global_position=Rooms.inspect_spot(Homes.LOOM)
 Rooms.interact(g)
 check(Homes.phase(g.flags)==1,"insufficient silk")
 Items.add(g.flags,"kite_silk",3)
 g.saves=false
 Rooms.interact(g)
 check(Homes.phase(g.flags)==1 and Items.count(g.flags,"kite_silk")==3,"delivery rollback")
 g.saves=true
 Rooms.interact(g)
 check(Homes.phase(g.flags)==2 and Items.count(g.flags,"kite_silk")==1,"delivery consumes exactly two")
 Rooms.interact(g)
 check(Items.count(g.flags,"kite_silk")==1,"no duplicate consumption")
 g.player.global_position=Rooms.inspect_spot(Homes.HEARTH)
 g.saves=false
 Rooms.interact(g)
 check(Homes.phase(g.flags)==2 and g.flags.coins==100 and Items.count(g.flags,"driftglass")==0,"reward rollback")
 g.saves=true
 Rooms.interact(g)
 check(Homes.phase(g.flags)==3 and g.flags.coins==300 and Items.count(g.flags,"driftglass")==2,"reward")
 Rooms.interact(g)
 check(g.flags.coins==300 and Items.count(g.flags,"driftglass")==2,"no duplicate reward")
 g.free()
 print("SILKWIND_SMOKE ",checks," checks; ",failures," failures")
 quit(0 if failures==0 else 1)
