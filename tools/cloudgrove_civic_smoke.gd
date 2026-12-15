extends SceneTree
const Civic=preload("res://scripts/cloudgrove_civic.gd")
const Art=preload("res://scripts/cloudgrove_civic_art.gd")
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
 for room in [Civic.COMMONS,Civic.EXCHANGE]:
  var door:Vector3=Rooms.LIST[room].door
  g.player.global_position=door
  check(Cloud.walkable(door.x,door.z),"door has ground")
  check(Rooms.action(g)==["enter",room],"door entry")
  g.player.global_position=Rooms.inspect_spot(room)
  check(Rooms.action(g)==["civic_dispatch",room],"dispatch interaction")
 for z in [-150.0,-133.0]:
  for x in range(195,222):
   check(Cloud.walkable(float(x),z),"east-west bridge route")
 for z in range(-150,-131):
  check(Cloud.walkable(220,float(z)),"north-south bridge route")
 check(not Cloud.walkable(216,-141),"bridge side void")
 for id in ["sky-aerie-maris","sky-aerie-vey","sky-exchange-orrin","sky-exchange-nella"]:
  var npc:Dictionary=Items.NPCS[id]
  check(Cloud.walkable(npc.at.x,npc.at.z),"resident ground")
  check(ResourceLoader.exists("res://art/capital_pixel/"+str(npc.sheet).trim_prefix("sky:")+".png"),"resident texture")
  if Town.WALKS.has(id):
   for p in Town.WALKS[id].points:
    check(Cloud.walkable(p.x,p.z),"resident walk ground")
 for inside in [true,false]:
  for commons in [true,false]:
   var host:=W.new()
   root.add_child(host)
   if inside:Art.furnish(host,Vector3.ZERO,commons)
   else:Art.decorate(host,Vector3.ZERO,commons)
   check(host.get_child_count()==(5 if inside and commons else 4),"authored props loaded")
   check(host.bounds.size()==host.get_child_count(),"collision count")
   for i in host.bounds.size():
    var box:Rect2=host.bounds[i]
    check((Rect2(-6,-4.5,12,9) if inside else Rect2(-8,-6,16,12)).encloses(box),"prop fits island or room")
    for j in range(i):
     check(not box.intersects(host.bounds[j]),"no collider overlap")
    if inside:check(not box.intersects(Rect2(-.75,-1.9,1.5,5)),"clear central aisle")
   for model in host.get_children():
    var meshes:=model.find_children("*","MeshInstance3D",true,false)
    check(meshes.size()==1 and meshes[0].mesh.get_surface_count()==1,"one surface mesh")
   host.free()
 g.player.global_position=Rooms.inspect_spot(Civic.EXCHANGE)
 Rooms.interact(g)
 check(Civic.phase(g.flags)==0,"delivery prerequisite")
 g.player.global_position=Rooms.centre(Civic.EXCHANGE)+Vector3(3.7,0,-1.35)
 check(Rooms.action(g)==["civic_purchase",Civic.EXCHANGE],"supplier action")
 Rooms.interact(g)
 check(g.flags.coins==100,"shop locked")
 g.player.global_position=Rooms.inspect_spot(Civic.COMMONS)
 g.combat=true
 Rooms.interact(g)
 check(Civic.phase(g.flags)==0,"combat gate")
 g.combat=false
 g.saves=false
 Rooms.interact(g)
 check(Civic.phase(g.flags)==0,"dispatch rollback")
 g.saves=true
 Rooms.interact(g)
 check(Civic.phase(g.flags)==1,"dispatch accepted")
 Rooms.interact(g)
 check(g.flags.chests.count(Civic.DISPATCH)==1,"dispatch unique")
 g.player.global_position=Rooms.inspect_spot(Civic.EXCHANGE)
 g.saves=false
 Rooms.interact(g)
 check(Civic.phase(g.flags)==1,"delivery rollback")
 g.saves=true
 Rooms.interact(g)
 check(Civic.phase(g.flags)==2,"delivery recorded")
 g.player.global_position=Rooms.inspect_spot(Civic.COMMONS)
 g.saves=false
 Rooms.interact(g)
 check(Civic.phase(g.flags)==2 and g.flags.coins==100 and Items.count(g.flags,"kite_silk")==0,"reward rollback")
 g.saves=true
 Rooms.interact(g)
 check(Civic.phase(g.flags)==3 and g.flags.coins==250 and Items.count(g.flags,"kite_silk")==2,"reward awarded")
 Rooms.interact(g)
 check(g.flags.coins==250 and Items.count(g.flags,"kite_silk")==2,"no duplicate reward")
 g.player.global_position=Rooms.centre(Civic.EXCHANGE)+Vector3(3.7,0,-1.35)
 g.saves=false
 Rooms.interact(g)
 check(g.flags.coins==250 and Items.count(g.flags,"kite_silk")==2,"purchase rollback")
 g.saves=true
 Rooms.interact(g)
 check(g.flags.coins==208 and Items.count(g.flags,"kite_silk")==3,"purchase")
 g.flags.coins=41
 Rooms.interact(g)
 check(g.flags.coins==41 and Items.count(g.flags,"kite_silk")==3,"insufficient funds")
 g.free()
 print("CIVIC_COMMONS_SMOKE ",checks," checks; ",failures," failures")
 quit(0 if failures==0 else 1)
