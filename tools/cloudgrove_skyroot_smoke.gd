extends SceneTree
const S=preload("res://scripts/cloudgrove_skyroot.gd")
const A=preload("res://scripts/cloudgrove_skyroot_art.gd")
const R=preload("res://scripts/interiors.gd")
const C=preload("res://scripts/cloudgrove.gd")
const I=preload("res://scripts/items.gd")
const Weather=preload("res://scripts/weather.gd")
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
 func save_game()->bool:return true if saves.is_empty() else bool(saves.pop_front())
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
 var c:=R.centre(S.ROOM)
 var o:=R.centre(S.ORRERY)
 var door:Vector3=R.LIST[S.ROOM].door
 check(Weather.zone_at(c)==S.NAME,"room zone")
 check(C.walkable(door.x,door.z),"archive door ground")
 g.player.global_position=door
 check(R.action(g)==["enter",S.ROOM],"door action")
 for x in range(8,23):
  check(C.walkable(float(x),-218),"west bridge route")
 check(not C.walkable(16,-222),"bridge side void")
 var npc:Dictionary=I.NPCS["sky-root-theron"]
 check(C.walkable(npc.at.x,npc.at.z),"surveyor ground")
 check(ResourceLoader.exists("res://art/capital_pixel/sky_historian.png"),"surveyor texture")
 for lite in [true,false]:
  var host:=W.new()
  root.add_child(host)
  A.decorate(host,lite)
  check(host.get_child_count()==(6 if lite else 9),"model budget")
  check(host.bounds.size()==3,"three solid props")
  for i in host.bounds.size():
   var b:Rect2=host.bounds[i]
   check(Rect2(-3,-230,16,14).encloses(b),"ruin fits island")
   check(not b.grow(.35).has_point(Vector2(door.x,door.z)),"clear door approach")
   check(not b.has_point(Vector2(npc.at.x,npc.at.z)),"resident clearance")
   for j in range(i):check(not b.intersects(host.bounds[j]),"no overlap")
  for n in host.get_children():
   var meshes:=n.find_children("*","MeshInstance3D",true,false)
   check(meshes.size()==1 and meshes[0].mesh.get_surface_count()==1,"actual imported mesh")
   if n.get_meta("skyroot_asset","")=="rootmass":check(n.position.y<0,"suspended only")
  host.free()
 var interior:=W.new()
 root.add_child(interior)
 A.furnish(interior,Vector3.ZERO)
 check(interior.bounds.size()==4,"resonator and survey colliders")
 for i in interior.bounds.size():
  var b:Rect2=interior.bounds[i]
  check(Rect2(-6,-4.5,12,9).encloses(b),"room bounds")
  for j in range(i):check(not b.intersects(interior.bounds[j]),"room no overlap")
  for p in S.STATIONS.values()+[S.ARCHIVE_GATE,Vector3(-3.9,0,1.9),Vector3(3.2,0,2.4)]:
   check(not b.grow(.3).has_point(Vector2(p.x,p.z)),"interaction clearance")
 interior.free()
 var gate:=W.new()
 root.add_child(gate)
 A.orrery(gate,o)
 check(gate.get_child_count()==2 and gate.bounds.is_empty(),"orrery arch and label, no new collider")
 gate.free()
 g.player.global_position=c+S.ARCHIVE_GATE
 check(R.action(g)==["skyroot_cross",S.ROOM],"archive passage action")
 R.interact(g)
 check(g.dungeon.moved.is_empty(),"locked passage")
 g.player.global_position=c+S.STATIONS.root
 R.interact(g)
 check(S.progress(g.flags)==0,"read prerequisite")
 g.player.global_position=c+Vector3(-3.9,0,1.9)
 check(R.action(g)==["skyroot_read",S.ROOM],"read action")
 g.saves=[false]
 R.interact(g)
 check(not S.READ in g.flags.chests,"read rollback")
 R.interact(g)
 check(S.READ in g.flags.chests,"survey read")
 check(S.missing(g.flags).size()==2,"two existing records")
 g.player.global_position=c+S.STATIONS.root
 R.interact(g)
 check(S.progress(g.flags)==0,"records required")
 g.flags.chests.append(S.Bark.claim_key(S.SOURCES[0]))
 R.interact(g)
 check(S.progress(g.flags)==0,"both records required")
 g.flags.chests.append(S.Bark.claim_key(S.SOURCES[1]))
 check(S.missing(g.flags).is_empty(),"both recovered")
 for id in S.ORDER:
  g.player.global_position=c+S.STATIONS[id]
  check(R.action(g)==["skyroot_resonate",id],"station action")
  check(not R.prompt(g).is_empty(),"station prompt")
 g.player.global_position=c+S.STATIONS.root
 g.combat=true
 R.interact(g)
 check(S.progress(g.flags)==0,"combat gate")
 g.combat=false
 g.saves=[false]
 R.interact(g)
 check(S.progress(g.flags)==0,"resonance rollback")
 R.interact(g)
 check(S.progress(g.flags)==1,"first tone")
 g.player.global_position=c+S.STATIONS.star
 g.saves=[false]
 R.interact(g)
 check(S.progress(g.flags)==1,"reset rollback")
 R.interact(g)
 check(S.progress(g.flags)==0,"wrong tone resets")
 for id in S.ORDER:
  g.player.global_position=c+S.STATIONS[id]
  if id=="star":
   g.saves=[false]
   R.interact(g)
   check(S.progress(g.flags)==2 and not S.unlocked(g.flags) and g.flags.coins==100,"final reward rollback")
  R.interact(g)
 check(S.unlocked(g.flags) and S.progress(g.flags)==3,"passage restored")
 check(g.flags.coins==340 and I.count(g.flags,"driftglass")==4,"reward")
 R.interact(g)
 check(g.flags.coins==340 and I.count(g.flags,"driftglass")==4,"no duplicate reward")
 for room in [S.ROOM,S.ORRERY]:
  var src:=c+S.ARCHIVE_GATE if room==S.ROOM else o+S.ORRERY_GATE
  g.player.global_position=src
  check(R.action(g)==["skyroot_cross",room],"reciprocal action")
  g.combat=true
  R.interact(g)
  check(g.player.global_position==src,"combat blocks crossing")
  g.combat=false
  g.saves=[false]
  R.interact(g)
  check(g.player.global_position==src,"departure save gate")
  g.saves=[true,false]
  R.interact(g)
  check(g.player.global_position==src,"arrival rollback")
  R.interact(g)
  check(R.at(g.player.global_position)==(S.ORRERY if room==S.ROOM else S.ROOM),"crossing arrival")
  check(g.flags.coins==340,"free passage")
 for i in S.Bark.ROOMS[S.ORRERY].links.size():
  g.player.global_position=S.Bark.exit_spot(o,i)
  check(R.action(g)==["bark_exit",S.ORRERY,i],"existing exits preserved")
 g.player.global_position=S.Bark.cache(o)
 check(R.action(g)==["bark_cache",S.ORRERY],"existing cache preserved")
 g.free()
 print("SKYROOT_ARCHIVE_SMOKE ",checks," checks; ",failures," failures")
 quit(0 if failures==0 else 1)
