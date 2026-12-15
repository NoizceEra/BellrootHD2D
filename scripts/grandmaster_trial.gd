extends RefCounted
const Astral=preload("res://scripts/astral_proving.gd")
const Arts=preload("res://scripts/grandmaster_arts.gd")
const ROOM:="cloudgrove_grandmaster"
const NAME:="Grandmaster Sanctum"
const TRIALS:={
 "bellstaff":["wind","star","crown"],
 "bow":["star","wind","crown"],
 "blades":["crown","wind","star"],
 "hammer":["crown","star","wind"],
 "windhook":["wind","crown","star"]
}
const FORMS:={
 "wind":["cloudray","Zephyr Construct"],
 "crown":["echoburl","Crown Construct"],
 "star":["starspool","Astral Construct"]
}
const REWARDS:={"bellstaff":"w_grand_staff","bow":"w_grand_bow","blades":"w_grand_sword","hammer":"w_grand_hammer","windhook":"w_grand_hook"}
static func key(cls:String,n:int)->String:return "grandmaster_defeat_%s_%d"%[cls,n]
static func reward_key(cls:String)->String:return "grandmaster_weapon_"+cls
static func progress(flags:Dictionary,cls:String)->int:
 var n:=0
 while n<3 and key(cls,n) in flags.chests:n+=1
 return n
static func eligible(game:Node)->bool:
 var p:Node=game.player
 var b:Dictionary=p.build()
 return Astral.eligible(game) and p.level>=Arts.LEVEL and Astral.cleared(game.flags,p.class_id) and Astral.Orders.Skills.knows(b,str(Astral.Mastery.ID))
static func sync(game:Node,id:String,c:Vector3)->void:
 if not is_instance_valid(game):return
 var active:bool=id==ROOM and eligible(game)
 var cls:String=game.player.class_id
 var n:=progress(game.flags,cls) if active else -1
 var existing:=false
 for e in game.enemies.duplicate():
  if not is_instance_valid(e) or not e.has_meta("grand_trial"):continue
  if active and e.get_meta("grand_trial")==cls and int(e.get_meta("grand_index"))==n and e.alive:
   existing=true
   continue
  if game.target==e:game.target=null
  game.enemies.erase(e)
  e.queue_free()
 if not active or n>=3 or existing:return
 var form:String=TRIALS[cls][n]
 var e:Node3D=game._spawn(FORMS[form][0],c+Vector3(0,0,-.8),78+n*2,"grand_guardian_"+form)
 e.title=FORMS[form][1]
 e.set_meta("grand_trial",cls)
 e.set_meta("grand_index",n)
 e.local_pocket=Rect2(c.x-5.4,c.z-4,10.8,8)
 e.local_zone=NAME
static func defeat(game:Node,e:Node)->bool:
 var cls:String=e.get_meta("grand_trial","")
 var n:int=e.get_meta("grand_index",-1)
 if not eligible(game) or game.player.class_id!=cls or n<0 or n>=3 or e.alive:return false
 if not e.local_pocket.has_point(Vector2(game.player.global_position.x,game.player.global_position.z)):return false
 if key(cls,n) in game.flags.chests:return true
 if n!=progress(game.flags,cls):return false
 game.flags.chests.append(key(cls,n))
 if game.save_game():return true
 game.flags.chests.erase(key(cls,n))
 return false
static func claim(game:Node,c:Vector3)->bool:
 if not eligible(game) or game.in_combat():return false
 var cls:String=game.player.class_id
 var n:=progress(game.flags,cls)
 if n<3:
  sync(game,ROOM,c)
  game.say("Grandmaster trial "+str(n+1)+"/3: defeat the construct, then return to the reliquary.")
  return true
 var b:Dictionary=game.player.build()
 var old:Array=b.get("learned",[]).duplicate()
 var before:Dictionary=game.flags.duplicate(true)
 var id:=str(Arts.ID)
 if not id in old:
  if Astral.Orders.Skills.points(b,game.player.level)<1:
   game.say("Reserve one skill point for your grandmaster art.")
   return true
  b.learned.append(id)
 if not reward_key(cls) in game.flags.chests:
  game.flags.chests.append(reward_key(cls))
  Astral.Orders.Items.add(game.flags,REWARDS[cls],1)
 if not game.save_game():
  b.learned=old
  game.flags=before
  game._deny("Grandmaster reward could not be saved.")
  return true
 game.say("Grandmaster Ascension complete. Learned "+str(Arts.skill(cls).name)+". First completion awards your order weapon.")
 return true
