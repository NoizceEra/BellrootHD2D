extends SceneTree
const T=preload("res://scripts/eternal_trial.gd")
const S=preload("res://scripts/skills.gd")
const I=preload("res://scripts/items.gd")
const R=preload("res://scripts/interiors.gd")
const C=preload("res://scripts/cloudgrove.gd")
const A=preload("res://scripts/eternal_art.gd")
const Enemy=preload("res://scripts/enemy.gd")
const Weather=preload("res://scripts/weather.gd")
class P extends Node3D:
 var alive:=true
 var level:=100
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
 check(Weather.zone_at(c)==T.NAME,"correct zone")
 for x in range(173,205):
  check(C.walkable(float(x),-133),"palace island connected")
 for z in range(-155,-129):
  check(C.walkable(198,float(z)),"library bridge connected")
 check(not C.walkable(187,-130),"bridge side void")
 check(not C.walkable(194,-141),"library bridge side void")
 for room in [T.ROOM,T.LIBRARY]:
  g.player.global_position=R.LIST[room].door
  check(R.action(g)==["enter",room],"entry interaction")
 for library in [true,false]:
  var art_host:=W.new()
  root.add_child(art_host)
  A.furnish(art_host,Vector3.ZERO,library)
  check(art_host.get_child_count()==(10 if library else 14),"furnishings and collision")
  var colliders:Array=[]
  for n in art_host.get_children():
   if n is StaticBody3D:
    var box:BoxShape3D=n.get_child(0).shape
    var b:=Rect2(Vector2(n.position.x,n.position.z)-Vector2(box.size.x,box.size.z)*.5,Vector2(box.size.x,box.size.z))
    check(Rect2(-6,-4.5,12,9).encloses(b),"collider bounds")
    check(not b.intersects(Rect2(-.8,-1.9,1.6,5)),"clear aisle")
    for prior in colliders:check(not b.intersects(prior),"no overlapping colliders")
    colliders.append(b)
   else:
    var mesh:=n.find_children("*","MeshInstance3D",true,false)
    check(mesh.size()==1 and mesh[0].mesh.get_surface_count()==1,"one surface")
  art_host.free()
 var palace_host:=W.new()
 root.add_child(palace_host)
 var palace:=A.prop(palace_host,"palace",Vector3.ZERO)
 check(palace!=null,"original palace model")
 palace_host.free()
 for cls in S.KITS:
  g.player.class_id=cls
  g.player.level=100
  g.player.b=S.blank()
  g.flags={"chests":[],"bag":{},"gear":{},"coins":0}
  var b:Dictionary=g.player.b
  var id:=str(T.Arts.ID)
  g.player.global_position=R.inspect_spot(T.LIBRARY)
  check(not T.eligible(g),"initially locked")
  check(R.action(g)==["eternal_research",T.LIBRARY],"folio interaction")
  R.interact(g)
  check(not T.research_key(cls) in g.flags.chests,"missing records blocked")
  b[T.Grand.Astral.Orders.CERT]=cls
  b.learned.append(str(T.Grand.Astral.Mastery.ID))
  b.learned.append(str(T.Grand.Arts.ID))
  for i in 2:g.flags.chests.append(T.Grand.Astral.key(cls,i))
  for i in 3:g.flags.chests.append(T.Grand.key(cls,i))
  check(T.foundation(g),"prerequisite mastery")
  for source in T.SOURCES:g.flags.chests.append(T.Bark.claim_key(source))
  check(T.missing_records(g.flags).is_empty(),"actual guarded records")
  g.player.level=99
  R.interact(g)
  check(not T.eligible(g) and not T.research_key(cls) in g.flags.chests,"level gate")
  g.player.level=100
  g.saves=false
  R.interact(g)
  check(not T.eligible(g),"folio save rollback")
  g.saves=true
  R.interact(g)
  check(T.eligible(g),"folio opens palace")
  R.interact(g)
  check(g.flags.chests.count(T.research_key(cls))==1,"folio idempotent")
  check(not S.can_learn(b,100,id,cls),"no menu bypass")
  g.player.global_position=c
  T.sync(g,T.ROOM,c)
  for n in 2:
   check(g.enemies.size()==1,"one guardian")
   T.sync(g,T.ROOM,c)
   check(g.enemies.size()==1,"no duplicate")
   var e:Node=g.enemies[0]
   var row:Array=T.PHASES[n]
   check(e.kind==row[0] and e.visual_kind==row[2],"real original enemy atlas")
   check(e.level==row[3] and e.local_zone==T.NAME,"level and arena confinement")
   check(e.sprite.texture is AtlasTexture and e.sprite.texture.region.size.x==96,"actual enemy initialized")
   check(not T.defeat(g,e),"alive rejected")
   e.alive=false
   g.player.global_position=c+Vector3(0,0,10)
   check(not T.defeat(g,e),"outside rejected")
   g.player.global_position=c
   g.saves=false
   check(not T.defeat(g,e) and T.progress(g.flags,cls)==n,"defeat rollback")
   g.saves=true
   check(T.defeat(g,e) and T.progress(g.flags,cls)==n+1,"defeat saved")
   check(T.defeat(g,e) and T.progress(g.flags,cls)==n+1,"idempotent")
   g.player.global_position=c+Vector3(3,0,-1.95)
   check(R.action(g)==["eternal_claim",T.ROOM],"reliquary")
   if n<1:
    R.interact(g)
    check(not S.knows(b,id),"no early reward")
  var reward:String=T.REWARDS[cls]
  g.saves=false
  R.interact(g)
  check(not S.knows(b,id) and I.count(g.flags,reward)==0,"reward rollback")
  g.saves=true
  var points:=S.points(b,100)
  R.interact(g)
  check(S.knows(b,id) and S.points(b,100)==points-1,"mastery learned")
  check(I.count(g.flags,reward)==1 and I.ITEMS[reward].type==S.KITS[cls].weapon,"weapon awarded")
  R.interact(g)
  check(I.count(g.flags,reward)==1 and S.points(b,100)==points-1,"duplicate blocked")
  check(S.equip(b,100,id,0),"equip")
  check(S.rank_up(b,100,id),"rank")
  var skill:=S.effective(cls,b,id)
  check(skill.name==T.Arts.skill(cls).name,"calling specific")
  check(S.set_mod(b,100,cls,id,S.KIND_MODS[skill.kind][0]),"modifier")
  T.sync(g,"",Vector3.ZERO)
  check(g.enemies.is_empty(),"leave cleans guardians")
  T.sync(g,T.ROOM,c)
  check(g.enemies.is_empty(),"completed remains cleared")
  b.learned.erase(id)
  R.interact(g)
  check(S.knows(b,id) and I.count(g.flags,reward)==1,"respec relearning")
  await process_frame
 g.free()
 print("ETERNAL_SMOKE ",checks," checks; ",failures," failures")
 quit(0 if failures==0 else 1)
