extends RefCounted
const Orders=preload("res://scripts/academy_orders.gd")
const Mastery=preload("res://scripts/astral_mastery.gd")
const ROOM:="cloudgrove_proving"
const NAME:="Astral Proving Grounds"
const TRIALS:={
 "bellstaff":{"name":"Trial of Concord","foes":["cloudray","starspool"],"weapon":"w_order_staff"},
 "bow":{"name":"Trial of the Zenith","foes":["starspool","cloudray"],"weapon":"w_order_bow"},
 "blades":{"name":"Trial of the Tempest","foes":["echoburl","starspool"],"weapon":"w_order_sword"},
 "hammer":{"name":"Trial of the Crown","foes":["lanternsnail","echoburl"],"weapon":"w_order_hammer"},
 "windhook":{"name":"Trial of Convergence","foes":["hushbloom","cloudray"],"weapon":"w_order_hook"}
}
static func key(cls:String,n:int)->String:return "astral_defeat_%s_%d"%[cls,n]
static func reward_key(cls:String)->String:return "astral_weapon_"+cls
static func eligible(game:Node)->bool:
 var p:Node=game.player
 var presence:Node=game.shared_presence
 return p.alive and p.level>=Mastery.LEVEL and Orders.certified(p.build(),p.class_id) and (not is_instance_valid(presence) or not (presence.connected or presence.connecting or presence.home_active()))
static func cleared(flags:Dictionary,cls:String)->bool:
 return TRIALS.has(cls) and key(cls,0) in flags.chests and key(cls,1) in flags.chests
static func sync(game:Node,id:String,c:Vector3)->void:
 if not is_instance_valid(game):return
 var active:bool=id==ROOM and eligible(game)
 var cls:String=game.player.class_id
 var existing:Dictionary={}
 for e in game.enemies.duplicate():
  if not is_instance_valid(e) or not e.has_meta("astral_trial"):continue
  var n:int=e.get_meta("astral_index")
  if active and e.get_meta("astral_trial")==cls and (e.alive or key(cls,n) in game.flags.chests):
   existing[n]=true
   continue
  if game.target==e:game.target=null
  game.enemies.erase(e)
  e.queue_free()
 if not active:return
 for n in 2:
  if existing.has(n) or key(cls,n) in game.flags.chests:continue
  var e:Node3D=game._spawn(TRIALS[cls].foes[n],c+Vector3(-2.1 if n==0 else 2.1,0,-1.3),58+n*2)
  e.set_meta("astral_trial",cls)
  e.set_meta("astral_index",n)
  e.local_pocket=Rect2(c.x-5.4,c.z-4,10.8,8)
  e.local_zone=NAME
static func defeat(game:Node,e:Node)->bool:
 var cls:String=e.get_meta("astral_trial","")
 var n:int=e.get_meta("astral_index",-1)
 if not eligible(game) or game.player.class_id!=cls or not TRIALS.has(cls) or n<0 or n>=2 or e.alive:return false
 if not e.local_pocket.has_point(Vector2(game.player.global_position.x,game.player.global_position.z)):return false
 var k:=key(cls,n)
 if k in game.flags.chests:return true
 game.flags.chests.append(k)
 if game.save_game():return true
 game.flags.chests.erase(k)
 return false
static func claim(game:Node)->bool:
 if not eligible(game) or game.in_combat():return false
 var cls:String=game.player.class_id
 if not cleared(game.flags,cls):
  game.say(TRIALS[cls].name+": defeat both guardians before claiming mastery.")
  return true
 var b:Dictionary=game.player.build()
 var old:Array=b.get("learned",[]).duplicate()
 var before:Dictionary=game.flags.duplicate(true)
 var id:=str(Mastery.ID)
 if not id in old:
  if Orders.Skills.points(b,game.player.level)<1:
   game.say("Reserve one skill point to learn "+str(Mastery.skill(cls).name)+".")
   return true
  b.learned.append(id)
 if not reward_key(cls) in game.flags.chests:
  game.flags.chests.append(reward_key(cls))
  Orders.Items.add(game.flags,TRIALS[cls].weapon,1)
 if not game.save_game():
  b.learned=old
  game.flags=before
  game._deny("Mastery reward could not be saved.")
  return true
 game.say(TRIALS[cls].name+" complete. "+str(Mastery.skill(cls).name)+" is learned; your first completion awards a weapon.")
 return true
