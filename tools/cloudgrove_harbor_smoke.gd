extends SceneTree
const H=preload("res://scripts/cloudgrove_harbor.gd")
const A=preload("res://scripts/cloudgrove_harbor_art.gd")
const R=preload("res://scripts/interiors.gd")
const C=preload("res://scripts/cloudgrove.gd")
const I=preload("res://scripts/items.gd")
const Town=preload("res://scripts/town.gd")
class P extends Node3D:
 var alive:=true
class Stream extends RefCounted:
 var live:Dictionary={}
 func update(_p:Vector3)->void:pass
class W extends Node3D:
 var game:Node
 var room_stream:=Stream.new()
 var region_stream:=Stream.new()
 var bounds:Array=[]
 func _collider(at:Vector3,size:Vector3)->void:
  bounds.append(Rect2(Vector2(at.x,at.z)-Vector2(size.x,size.z)*.5,Vector2(size.x,size.z)))
class G extends Node:
 var player:=P.new()
 var world:=W.new()
 var shared_presence:Node
 var options:Dictionary={"reduced_motion":false}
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
 g.world.game=g
 for room in [H.HARBOR,H.GARDENS]:
  var door:Vector3=R.LIST[room].door
  g.player.global_position=door
  check(C.walkable(door.x,door.z),"door ground")
  check(R.action(g)==["enter",room],"entry")
  g.player.global_position=R.inspect_spot(room)
  check(R.action(g)==["harbor_manifest",room],"manifest")
 for z in [-150.,-133.]:
  for x in range(220,247):
   check(C.walkable(float(x),z),"east bridge")
 for z in range(-150,-129):
  check(C.walkable(246,float(z)),"north south bridge")
 check(not C.walkable(241,-141),"bridge side void")
 for id in ["sky-harbor-soren","sky-harbor-elara","sky-garden-iona","sky-garden-tess"]:
  var npc:Dictionary=I.NPCS[id]
  check(C.walkable(npc.at.x,npc.at.z),"npc ground")
  check(ResourceLoader.exists("res://art/capital_pixel/"+str(npc.sheet).trim_prefix("sky:")+".png"),"npc texture")
  if Town.WALKS.has(id):
   for point in Town.WALKS[id].points:check(C.walkable(point.x,point.z),"npc route")
 for harbor in [true,false]:
  for lite in [true,false]:
   var host:=W.new()
   host.game=g
   root.add_child(host)
   A.decorate(host,Vector3.ZERO,harbor,lite)
   var expected: int=(6 if lite else 8) if harbor else (9 if lite else 12)
   check(host.get_child_count()==expected,"outdoor model count")
   check(host.bounds.size()==(4 if harbor else 6),"collision count")
   for i in host.bounds.size():
    var b:Rect2=host.bounds[i]
    check(Rect2(-12,-6,24,12).encloses(b),"island bounds")
    check(not b.intersects(Rect2(-3.5,-1.7,7,3.4)),"house clear")
    for j in range(i):check(not b.intersects(host.bounds[j]),"no overlap")
   var ships:=0
   var cascades:=0
   for model in host.get_children():
    var meshes:=model.find_children("*","MeshInstance3D",true,false)
    check(meshes.size()==1 and meshes[0].mesh.get_surface_count()==1,"single surface asset")
    if model.get_meta("harbor_asset","")=="skyship":
     ships+=1
     if not lite:
      var driver:Node=model.get_child(model.get_child_count()-1)
      var origin:Vector3=model.position
      driver.sync_motion(.2,false)
      check(model.position!=origin,"ship moves")
      driver.sync_motion(.2,true)
      check(model.position==origin and model.rotation.z==0,"reduced motion restores")
    if model.get_meta("harbor_asset","")=="cascade":
     cascades+=1
     var driver:Node=model.get_node("CloudfallFlow")
     driver.sync_motion(.2,false)
     check(not driver.quiet,"waterfall active")
     driver.sync_motion(.2,true)
     check(driver.quiet,"waterfall reduced")
   check(ships==(1 if lite else 2) if harbor else ships==0,"ship count")
   check(cascades==0 if harbor else cascades==(1 if lite else 2),"cascade count")
   host.free()
  var interior:=W.new()
  root.add_child(interior)
  A.furnish(interior,Vector3.ZERO,harbor)
  check(interior.get_child_count()==5,"interior furnishing count")
  for i in interior.bounds.size():
   var b:Rect2=interior.bounds[i]
   check(Rect2(-6,-4.5,12,9).encloses(b),"room bounds")
   check(not b.intersects(Rect2(-.75,-1.9,1.5,5)),"clear aisle")
   for j in range(i):check(not b.intersects(interior.bounds[j]),"room no overlap")
  interior.free()
 g.player.global_position=R.inspect_spot(H.GARDENS)
 R.interact(g)
 check(H.phase(g.flags)==0,"no early delivery")
 g.player.global_position=R.inspect_spot(H.HARBOR)
 g.combat=true
 R.interact(g)
 check(H.phase(g.flags)==0,"combat gate")
 g.combat=false
 g.saves=false
 R.interact(g)
 check(H.phase(g.flags)==0,"dispatch rollback")
 g.saves=true
 R.interact(g)
 check(H.phase(g.flags)==1,"manifest accepted")
 R.interact(g)
 check(g.flags.chests.count(H.CONTRACT)==1,"unique manifest")
 g.player.global_position=R.inspect_spot(H.GARDENS)
 g.saves=false
 R.interact(g)
 check(H.phase(g.flags)==1,"delivery rollback")
 g.saves=true
 R.interact(g)
 check(H.phase(g.flags)==2,"delivery")
 g.player.global_position=R.inspect_spot(H.HARBOR)
 g.saves=false
 R.interact(g)
 check(H.phase(g.flags)==2 and g.flags.coins==100 and I.count(g.flags,"sky_dew")==0,"reward rollback")
 g.saves=true
 R.interact(g)
 check(H.phase(g.flags)==3 and g.flags.coins==280 and I.count(g.flags,"sky_dew")==3,"reward")
 R.interact(g)
 check(g.flags.coins==280 and I.count(g.flags,"sky_dew")==3,"no duplicate")
 g.free()
 print("SKY_HARBOR_SMOKE ",checks," checks; ",failures," failures")
 quit(0 if failures==0 else 1)
