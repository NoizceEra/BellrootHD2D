extends SceneTree
const T=preload("res://scripts/astral_proving.gd")
const S=preload("res://scripts/skills.gd")
const I=preload("res://scripts/items.gd")
const R=preload("res://scripts/interiors.gd")
const C=preload("res://scripts/cloudgrove.gd")
const A=preload("res://scripts/astral_proving_art.gd")
const Weather=preload("res://scripts/weather.gd")
const Data=preload("res://scripts/data.gd")
class P extends Node3D:
 var alive:=true
 var level:=60
 var class_id:="bellstaff"
 var b:=S.blank()
 func build()->Dictionary:return b
class E extends Node3D:
 var alive:=true
 var local_pocket:=Rect2()
 var local_zone:=""
 var kind:=""
 var level:=0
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
 func _spawn(kind:String,at:Vector3,lvl:int)->Node3D:
  var e:=E.new()
  e.kind=kind
  e.level=lvl
  world.add_child(e)
  e.global_position=at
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
 var art_host:=W.new()
 root.add_child(art_host)
 A.furnish(art_host,Vector3.ZERO)
 check(art_host.get_child_count()==12,"7 models and 5 colliders")
 for n in art_host.get_children():
  if n is StaticBody3D:
   var shape:BoxShape3D=n.get_child(0).shape
   var bounds:=Rect2(Vector2(n.position.x,n.position.z)-Vector2(shape.size.x,shape.size.z)*.5,Vector2(shape.size.x,shape.size.z))
   check(Rect2(-6,-4.5,12,9).encloses(bounds),"collider within room")
   check(not bounds.intersects(Rect2(-.8,-3,1.6,6)),"clear battle aisle")
  else:
   var mesh:=n.find_children("*","MeshInstance3D",true,false)
   check(mesh.size()==1 and mesh[0].mesh.get_surface_count()==1,"one mesh surface")
 art_host.free()
 check(Weather.zone_at(c)==T.NAME,"combat zone")
 for x in range(133,163):
  check(C.walkable(float(x),-133),"connected island bridge")
 check(not C.walkable(146,-130),"off bridge void")
 var sid:=str(T.Mastery.ID)
 for cls in S.KITS:
  g.player.class_id=cls
  g.player.level=60
  g.player.b=S.blank()
  g.flags={"chests":[],"bag":{},"gear":{},"coins":0}
  g.player.global_position=c
  var b:Dictionary=g.player.b
  check(not T.eligible(g),"certification gate")
  T.sync(g,T.ROOM,c)
  check(g.enemies.is_empty(),"no unqualified spawn")
  b[T.Orders.CERT]=cls
  g.player.level=59
  check(not T.eligible(g),"level gate")
  g.player.level=60
  check(T.eligible(g),"eligible")
  check(not S.can_learn(b,60,sid,cls),"no generic learning")
  T.sync(g,T.ROOM,c)
  check(g.enemies.size()==2,"two guardians")
  T.sync(g,T.ROOM,c)
  check(g.enemies.size()==2,"no duplicate spawn")
  T.claim(g)
  check(not S.knows(b,sid),"premature claim blocked")
  for i in range(2):
   var e:Node=g.enemies[i]
   check(e.kind==T.TRIALS[cls].foes[i] and Data.ENEMIES.has(e.kind),"correct calling guardian")
   check(e.level==58+2*i and e.local_zone==T.NAME,"level and zone")
   check(not T.defeat(g,e),"living guardian rejected")
   e.alive=false
   g.player.global_position=c+Vector3(0,0,10)
   check(not T.defeat(g,e),"out of bounds")
   g.player.global_position=c
   g.saves=false
   check(not T.defeat(g,e) and not T.key(cls,i) in g.flags.chests,"defeat rollback")
   g.saves=true
   check(T.defeat(g,e),"defeat recorded")
   check(T.defeat(g,e) and g.flags.chests.count(T.key(cls,i))==1,"idempotent defeat")
  check(T.cleared(g.flags,cls),"both defeated")
  g.player.global_position=c+Vector3(3,0,-1.95)
  check(R.action(g)==["astral_claim",T.ROOM],"claim interaction")
  var weapon:String=T.TRIALS[cls].weapon
  g.saves=false
  R.interact(g)
  check(not S.knows(b,sid) and I.count(g.flags,weapon)==0,"claim rollback")
  g.saves=true
  var points:=S.points(b,60)
  R.interact(g)
  check(S.knows(b,sid) and S.points(b,60)==points-1,"mastery purchase")
  check(I.count(g.flags,weapon)==1 and I.ITEMS[weapon].type==S.KITS[cls].weapon,"weapon reward")
  R.interact(g)
  check(I.count(g.flags,weapon)==1 and S.points(b,60)==points-1,"no duplicate reward")
  check(S.equip(b,60,sid,0),"equip mastery")
  check(S.rank_up(b,60,sid),"rank mastery")
  var skill:=S.effective(cls,b,sid)
  check(skill.name==T.Mastery.skill(cls).name,"class-specific skill")
  check(S.set_mod(b,60,cls,sid,S.KIND_MODS[skill.kind][0]),"mastery modifier")
  b.learned.erase(sid)
  R.interact(g)
  check(S.knows(b,sid) and I.count(g.flags,weapon)==1,"relearn after respec without duplicate weapon")
  T.sync(g,"",Vector3.ZERO)
  check(g.enemies.is_empty(),"leave cleans guardians")
  T.sync(g,T.ROOM,c)
  check(g.enemies.is_empty(),"completed guardians remain cleared")
 g.free()
 print("ASTRAL_PROVING ",checks," checks; ",failures," failures")
 quit(0 if failures==0 else 1)
