extends SceneTree
const T=preload("res://scripts/grandmaster_trial.gd")
const S=preload("res://scripts/skills.gd")
const I=preload("res://scripts/items.gd")
const R=preload("res://scripts/interiors.gd")
const C=preload("res://scripts/cloudgrove.gd")
const A=preload("res://scripts/grandmaster_art.gd")
const Enemy=preload("res://scripts/enemy.gd")
const Weather=preload("res://scripts/weather.gd")
class P extends Node3D:
 var alive:=true
 var level:=80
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
 for x in range(153,183):
  check(C.walkable(float(x),-133),"island connected")
 check(not C.walkable(169,-130),"bridge side void")
 g.player.global_position=R.LIST[T.ROOM].door
 check(R.action(g)==["enter",T.ROOM],"entry interaction")
 var art_host:=W.new()
 root.add_child(art_host)
 A.furnish(art_host,Vector3.ZERO)
 check(art_host.get_child_count()==17,"twelve models and five colliders")
 for n in art_host.get_children():
  if n is StaticBody3D:
   var box:BoxShape3D=n.get_child(0).shape
   var b:=Rect2(Vector2(n.position.x,n.position.z)-Vector2(box.size.x,box.size.z)*.5,Vector2(box.size.x,box.size.z))
   check(Rect2(-6,-4.5,12,9).encloses(b),"collider room bounds")
   check(not b.intersects(Rect2(-.8,-3,1.6,6)),"clear aisle")
  else:
   var mesh:=n.find_children("*","MeshInstance3D",true,false)
   check(mesh.size()==1 and mesh[0].mesh.get_surface_count()==1,"one surface")
 art_host.free()
 for cls in S.KITS:
  g.player.class_id=cls
  g.player.level=80
  g.player.b=S.blank()
  g.flags={"chests":[],"bag":{},"gear":{},"coins":0}
  var b:Dictionary=g.player.b
  var id:=str(T.Arts.ID)
  g.player.global_position=c
  check(not T.eligible(g),"certification required")
  b[T.Astral.Orders.CERT]=cls
  b.learned.append(str(T.Astral.Mastery.ID))
  check(not T.eligible(g),"astral victories required")
  for i in 2:g.flags.chests.append(T.Astral.key(cls,i))
  g.player.level=79
  check(not T.eligible(g),"level gate")
  g.player.level=80
  check(T.eligible(g),"all prerequisites")
  check(not S.can_learn(b,80,id,cls),"no menu bypass")
  T.sync(g,T.ROOM,c)
  for n in 3:
   check(g.enemies.size()==1,"one guardian at a time")
   T.sync(g,T.ROOM,c)
   check(g.enemies.size()==1,"no duplicate")
   var e:Node=g.enemies[0]
   var form:String=T.TRIALS[cls][n]
   check(e.kind==T.FORMS[form][0] and e.visual_kind=="grand_guardian_"+form,"original atlas selected")
   check(e.level==78+n*2 and e.local_zone==T.NAME,"level and arena confinement")
   check(e.sprite.texture is AtlasTexture and e.sprite.texture.region.size.x==96,"real enemy initialized")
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
   check(R.action(g)==["grand_claim",T.ROOM],"reliquary")
   if n<2:
    R.interact(g)
    check(not S.knows(b,id),"no early mastery")
  var reward:String=T.REWARDS[cls]
  g.saves=false
  R.interact(g)
  check(not S.knows(b,id) and I.count(g.flags,reward)==0,"reward rollback")
  g.saves=true
  var points:=S.points(b,80)
  R.interact(g)
  check(S.knows(b,id) and S.points(b,80)==points-1,"mastery granted")
  check(I.count(g.flags,reward)==1 and I.ITEMS[reward].type==S.KITS[cls].weapon,"weapon awarded")
  R.interact(g)
  check(I.count(g.flags,reward)==1 and S.points(b,80)==points-1,"duplicate blocked")
  check(S.equip(b,80,id,0),"equip")
  check(S.rank_up(b,80,id),"rank")
  var skill:=S.effective(cls,b,id)
  check(skill.name==T.Arts.skill(cls).name,"calling specific")
  check(S.set_mod(b,80,cls,id,S.KIND_MODS[skill.kind][0]),"modifier")
  T.sync(g,"",Vector3.ZERO)
  check(g.enemies.is_empty(),"leave clears guardians")
  T.sync(g,T.ROOM,c)
  check(g.enemies.is_empty(),"completed encounters remain cleared")
  b.learned.erase(id)
  R.interact(g)
  check(S.knows(b,id) and I.count(g.flags,reward)==1,"respec relearning")
  await process_frame
 g.free()
 print("GRANDMASTER_SMOKE ",checks," checks; ",failures," failures")
 quit(0 if failures==0 else 1)
