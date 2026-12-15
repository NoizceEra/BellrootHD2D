extends SceneTree
const T=preload("res://scripts/cloudgrove_forgotten.gd")
const S=preload("res://scripts/skills.gd")
const I=preload("res://scripts/items.gd")
const R=preload("res://scripts/interiors.gd")
const C=preload("res://scripts/cloudgrove.gd")
const A=preload("res://scripts/cloudgrove_forgotten_art.gd")
const Enemy=preload("res://scripts/enemy.gd")
const Weather=preload("res://scripts/weather.gd")
class P extends Node3D:
 var alive:=true
 var level:=24
 var class_id:="bellstaff"
 var b:=S.blank()
 func build()->Dictionary:return b
class Stream extends RefCounted:
 var live:Dictionary={}
 func update(_p:Vector3)->void:pass
class W extends Node3D:
 var room_stream:=Stream.new()
 var region_stream:=Stream.new()
 func _collider(at:Vector3,size:Vector3)->void:
  var b:=StaticBody3D.new()
  b.position=at
  var s:=CollisionShape3D.new()
  var box:=BoxShape3D.new()
  box.size=size
  s.shape=box
  b.add_child(s)
  add_child(b)
class Game extends Node:
 var player:=P.new()
 var world:=W.new()
 var shared_presence:Node
 var enemies:Array=[]
 var target:Node
 var flags:Dictionary={"chests":[],"bag":{},"gear":{},"coins":0}
 var saves:=true
 var combat:=false
 var message:=""
 func in_combat()->bool:return combat
 func save_game()->bool:return saves
 func say(v:String)->void:message=v
 func _deny(v:String)->bool:
  message=v
  return false
 func _spawn(kind:String,at:Vector3,lvl:int,art:String)->Node3D:
  var e:=Enemy.new()
  e.game=self
  e.process_mode=Node.PROCESS_MODE_DISABLED
  world.add_child(e)
  e.init(kind,at,lvl,art)
  enemies.append(e)
  return e
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
 checks+=1
 if not ok:
  failures+=1
  push_error(label)
func _initialize()->void:call_deferred("run")
func run()->void:
 var g:=Game.new()
 root.add_child(g)
 g.add_child(g.player)
 g.add_child(g.world)
 var c:=R.centre(T.ROOM)
 var door:Vector3=R.LIST[T.ROOM].door
 check(Weather.zone_at(c)==T.NAME,"correct zone")
 g.player.global_position=door
 check(R.action(g)==["enter",T.ROOM],"door action")
 check(not T.eligible(g),"archive prerequisite")
 R.interact(g)
 check(g.message.contains("level 24"),"entry denied")
 for z in range(-241,-222):
  check(C.walkable(5,float(z)),"connected route")
 check(not C.walkable(9,-233),"bridge side void")
 for lite in [true,false]:
  var host:=W.new()
  root.add_child(host)
  A.decorate(host,lite)
  var count:=0
  for n in host.get_children():
   if n is StaticBody3D:
    count+=1
    var box:BoxShape3D=n.get_child(0).shape
    var b:=Rect2(Vector2(n.position.x,n.position.z)-Vector2(box.size.x,box.size.z)*.5,Vector2(box.size.x,box.size.z))
    check(Rect2(-3,-248,16,12).encloses(b),"island bounds")
    check(not b.grow(.35).has_point(Vector2(door.x,door.z)),"door clear")
   else:
    var mesh:=n.find_children("*","MeshInstance3D",true,false)
    check(mesh.size()==1 and mesh[0].mesh.get_surface_count()==1,"actual imported model")
  check(count==3,"three colliders")
  host.free()
 var art:=W.new()
 root.add_child(art)
 A.furnish(art,Vector3.ZERO)
 check(art.get_child_count()==5,"engine statues and label")
 art.free()
 for id in T.Archive.SOURCES:g.flags.chests.append(T.Archive.Bark.claim_key(id))
 check(not T.eligible(g),"resonance required")
 g.flags.chests.append(T.Archive.SOLVED)
 g.player.level=23
 check(not T.eligible(g),"level gate")
 g.player.level=24
 check(T.eligible(g),"unlocked")
 g.player.global_position=c
 T.sync(g,T.ROOM,c)
 for n in 2:
  check(g.enemies.size()==1,"single construct")
  T.sync(g,T.ROOM,c)
  check(g.enemies.size()==1,"no duplicate")
  var e:Node=g.enemies[0]
  var row:Array=T.PHASES[n]
  check(e.kind==row[0] and e.visual_kind==row[2],"original atlas")
  check(e.level==row[3] and e.local_zone==T.NAME,"level and arena")
  check(e.sprite.texture is AtlasTexture and e.sprite.texture.region.size.x==96,"actual enemy")
  check(not T.defeat(g,e),"alive rejected")
  e.alive=false
  g.player.global_position=c+Vector3(0,0,10)
  check(not T.defeat(g,e),"outside rejected")
  g.player.global_position=c
  g.saves=false
  check(not T.defeat(g,e) and T.progress(g.flags)==n,"defeat rollback")
  g.saves=true
  check(T.defeat(g,e) and T.progress(g.flags)==n+1,"saved defeat")
  check(T.defeat(g,e),"idempotent")
  g.player.global_position=c+Vector3(3.8,0,-1.55)
  check(R.action(g)==["forgotten_engine",T.ROOM],"engine action")
  if n==0:
   R.interact(g)
   check(not T.COMPLETE in g.flags.chests,"no early reward")
 g.combat=true
 R.interact(g)
 check(not T.COMPLETE in g.flags.chests,"combat gate")
 g.combat=false
 g.saves=false
 R.interact(g)
 check(not T.COMPLETE in g.flags.chests and g.flags.coins==0 and I.count(g.flags,"driftglass")==0,"reward rollback")
 g.saves=true
 R.interact(g)
 check(T.COMPLETE in g.flags.chests and g.flags.coins==360 and I.count(g.flags,"driftglass")==5 and I.count(g.flags,"kite_silk")==3,"reward")
 R.interact(g)
 check(g.flags.coins==360 and I.count(g.flags,"driftglass")==5,"no duplicate reward")
 T.sync(g,"",Vector3.ZERO)
 check(g.enemies.is_empty(),"exit cleanup")
 T.sync(g,T.ROOM,c)
 check(g.enemies.is_empty(),"completion persists")
 await process_frame
 g.free()
 print("FORGOTTEN_SMOKE ",checks," checks; ",failures," failures")
 quit(0 if failures==0 else 1)
