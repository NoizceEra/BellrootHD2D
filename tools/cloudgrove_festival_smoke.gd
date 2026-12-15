extends SceneTree
const F=preload("res://scripts/cloudgrove_festival.gd")
const A=preload("res://scripts/cloudgrove_festival_art.gd")
const R=preload("res://scripts/interiors.gd")
const C=preload("res://scripts/cloudgrove.gd")
const I=preload("res://scripts/items.gd")
const Town=preload("res://scripts/town.gd")
const Sfx=preload("res://scripts/sfx.gd")
class Player extends Node3D:
 var alive:=true
class Stream extends RefCounted:
 var live:Dictionary={}
 func update(_p:Vector3)->void:pass
class W extends Node3D:
 var region_stream:=Stream.new()
 var room_stream:=Stream.new()
 var bounds:Array=[]
 func _collider(at:Vector3,size:Vector3)->void:
  bounds.append(Rect2(Vector2(at.x,at.z)-Vector2(size.x,size.z)*.5,Vector2(size.x,size.z)))
class Travel extends RefCounted:
 var player:Node3D
 var moved:Array=[]
 func _move(to:Vector3)->void:
  moved.append(to)
  player.global_position=to
class G extends Node:
 var player:=Player.new()
 var world:=W.new()
 var dungeon:=Travel.new()
 var shared_presence:Node
 var flags:Dictionary={"chests":[],"bag":{},"gear":{},"coins":100}
 var saves:Array=[]
 var combat:=false
 var message:=""
 func in_combat()->bool:return combat
 func save_game()->bool:
  return true if saves.is_empty() else bool(saves.pop_front())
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
 g.dungeon.player=g.player
 var door:Vector3=R.LIST[F.ROOM].door
 g.player.global_position=door
 check(R.action(g)==["enter",F.ROOM],"pavilion entrance")
 for x in range(253,275):
  check(C.walkable(float(x),-132),"east bridge")
 for z in range(-150,-131):
  check(C.walkable(274,float(z)),"royal bridge")
 check(not C.walkable(270,-141),"bridge side void")
 for p in [door,F.CHIMES,F.FEAST,F.STOPS.landing,F.STOPS.harbor,F.ARRIVAL.landing,F.ARRIVAL.harbor]:
  check(C.walkable(p.x,p.z),"walkable point")
 for lite in [true,false]:
  var host:=W.new()
  root.add_child(host)
  A.decorate(host,lite)
  check(host.get_child_count()==(9 if lite else 11),"outdoor props and suspension")
  check(host.bounds.size()==7,"collision count")
  for i in host.bounds.size():
   var b:Rect2=host.bounds[i]
   for j in range(i):check(not b.intersects(host.bounds[j]),"nonoverlap")
   if i<5:
    check(Rect2(264,-138,20,12).encloses(b),"festival island bounds")
   for point in [door,F.CHIMES,F.FEAST,F.STOPS.landing,F.STOPS.harbor,F.ARRIVAL.landing,F.ARRIVAL.harbor]:
    check(not b.grow(.32).has_point(Vector2(point.x,point.z)),"interaction has clearance")
  for model in host.get_children():
   var mesh:=model.find_children("*","MeshInstance3D",true,false)
   check(mesh.size()==1 and mesh[0].mesh.get_surface_count()==1,"imported mesh")
  host.free()
 var inner:=W.new()
 root.add_child(inner)
 A.furnish(inner,Vector3.ZERO)
 check(inner.get_child_count()==5,"interior props")
 for i in inner.bounds.size():
  var b:Rect2=inner.bounds[i]
  check(Rect2(-6,-4.5,12,9).encloses(b),"room bounds")
  check(not b.intersects(Rect2(-.75,-1.9,1.5,5)),"aisle clear")
  for j in range(i):check(not b.intersects(inner.bounds[j]),"room nonoverlap")
 inner.free()
 for id in ["sky-festival-luma","sky-festival-rill"]:
  var npc:Dictionary=I.NPCS[id]
  check(C.walkable(npc.at.x,npc.at.z),"resident ground")
  check(ResourceLoader.exists("res://art/capital_pixel/"+str(npc.sheet).trim_prefix("sky:")+".png"),"resident texture")
  for p in [F.CHIMES,F.FEAST,door]:
   check(npc.at.distance_to(p)>Town.REACH,"no interaction priority conflict")
  if Town.WALKS.has(id):
   for point in Town.WALKS[id].points:check(C.walkable(point.x,point.z),"resident route")
 var audio:=load("res://art/ambience/cloudgrove_wind_festival.ogg") as AudioStreamOggVorbis
 check(audio!=null and absf(audio.get_length()-24.0)<.15,"24s original loop imported")
 check(Sfx.theme_for("Festival of the Winds")=="cloudgrove_festival","music routing")
 g.player.global_position=F.CHIMES
 R.interact(g)
 check(g.flags.chests.is_empty(),"register prerequisite")
 g.player.global_position=R.inspect_spot(F.ROOM)
 check(R.action(g)==["festival_activity","register"],"register action")
 g.saves=[false]
 R.interact(g)
 check(g.flags.chests.is_empty(),"register rollback")
 R.interact(g)
 check(F.SIGNED in g.flags.chests,"signed")
 for point in [F.CHIMES,F.FEAST]:
  g.player.global_position=point
  var k:=F.CHIME if point==F.CHIMES else F.TABLE
  g.combat=true
  R.interact(g)
  check(not k in g.flags.chests,"combat gate")
  g.combat=false
  g.saves=[false]
  R.interact(g)
  check(not k in g.flags.chests,"activity rollback")
  R.interact(g)
  check(k in g.flags.chests,"activity recorded")
  R.interact(g)
  check(g.flags.chests.count(k)==1,"unique activity")
 g.player.global_position=R.inspect_spot(F.ROOM)
 g.saves=[false]
 R.interact(g)
 check(not F.COMPLETE in g.flags.chests and g.flags.coins==100,"payout rollback")
 R.interact(g)
 check(F.COMPLETE in g.flags.chests and g.flags.coins==320 and I.count(g.flags,"sky_dew")==2 and I.count(g.flags,"kite_silk")==2,"reward")
 R.interact(g)
 check(g.flags.coins==320 and I.count(g.flags,"sky_dew")==2,"no duplicate payout")
 for id in F.STOPS:
  g.player.global_position=F.STOPS[id]
  check(R.action(g)==["sky_shuttle",id],"boarding action")
  g.combat=true
  R.interact(g)
  check(g.player.global_position==F.STOPS[id],"combat blocks boarding")
  g.combat=false
  g.saves=[false]
  R.interact(g)
  check(g.player.global_position==F.STOPS[id],"departure save gate")
  g.saves=[true,false]
  R.interact(g)
  check(g.player.global_position==F.STOPS[id],"arrival rollback")
  R.interact(g)
  check(g.player.global_position==F.ARRIVAL["harbor" if id=="landing" else "landing"],"arrival")
  check(g.flags.coins==320,"free shuttle")
 g.free()
 print("WIND_FESTIVAL_SMOKE ",checks," checks; ",failures," failures")
 quit(0 if failures==0 else 1)
