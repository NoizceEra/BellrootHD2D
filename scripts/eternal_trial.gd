extends RefCounted
const Grand=preload("res://scripts/grandmaster_trial.gd")
const Arts=preload("res://scripts/eternal_arts.gd")
const Bark=preload("res://scripts/bark_caverns.gd")
const LIBRARY:="cloudgrove_forbidden_library"
const ROOM:="cloudgrove_eternal_palace"
const NAME:="Palace of the Eternal Scholars"
const SOURCES:=["starweft_crypt","starweft_orrery"]
const REWARDS:={"bellstaff":"w_eternal_staff","bow":"w_eternal_bow","blades":"w_eternal_sword","hammer":"w_eternal_hammer","windhook":"w_eternal_hook"}
const PHASES:=[["cloudray","Echo of the First Flight","eternal_guardian_echo",98],["echoburl","Keeper of the Hidden Root","eternal_guardian_root",100]]
static func research_key(cls:String)->String:return "eternal_archive_"+cls
static func key(cls:String,n:int)->String:return "eternal_defeat_%s_%d"%[cls,n]
static func reward_key(cls:String)->String:return "eternal_weapon_"+cls
static func progress(flags:Dictionary,cls:String)->int:
 var n:=0
 while n<2 and key(cls,n) in flags.chests:n+=1
 return n
static func missing_records(flags:Dictionary)->Array:
 var missing:Array=[]
 for id in SOURCES:
  if not Bark.claim_key(id) in flags.chests:missing.append(Bark.ROOMS[id].name)
 return missing
static func foundation(game:Node)->bool:
 var p:Node=game.player
 return Grand.eligible(game) and p.level>=Arts.LEVEL and Grand.progress(game.flags,p.class_id)==3 and Grand.Astral.Orders.Skills.knows(p.build(),str(Grand.Arts.ID))
static func eligible(game:Node)->bool:
 return foundation(game) and missing_records(game.flags).is_empty() and research_key(game.player.class_id) in game.flags.chests
static func read_library(game:Node)->bool:
 if game.in_combat() or not game.player.alive:return false
 var presence:Node=game.shared_presence
 if is_instance_valid(presence) and (presence.connected or presence.connecting or presence.home_active()):return false
 var lore:="The suppressed folio compares the Starweft lens and orrery with a copy of the lower-root survey. All three repeat an interval, but none identifies its maker. Preserve the discrepancy: the first flight remains an open question."
 var missing:=missing_records(game.flags)
 if not missing.is_empty():
  game.say(lore+" Recover both guarded records: "+", ".join(PackedStringArray(missing))+".")
  return true
 if not foundation(game):
  game.say(lore+" Complete Grandmaster Ascension and reach level 100.")
  return true
 var k:=research_key(game.player.class_id)
 if not k in game.flags.chests:
  game.flags.chests.append(k)
  if not game.save_game():
   game.flags.chests.erase(k)
   game._deny("The folio could not be saved.")
   return true
 game.say(lore+" The palace is now open to your calling.")
 return true
static func sync(game:Node,id:String,c:Vector3)->void:
 if not is_instance_valid(game):return
 var active:bool=id==ROOM and eligible(game)
 var cls:String=game.player.class_id
 var n:=progress(game.flags,cls) if active else -1
 var existing:=false
 for e in game.enemies.duplicate():
  if not is_instance_valid(e) or not e.has_meta("eternal_trial"):continue
  if active and e.get_meta("eternal_trial")==cls and int(e.get_meta("eternal_index"))==n and e.alive:
   existing=true
   continue
  if game.target==e:game.target=null
  game.enemies.erase(e)
  e.queue_free()
 if not active or n>=2 or existing:return
 var row:Array=PHASES[n]
 var e:Node3D=game._spawn(row[0],c+Vector3(0,0,-.8),row[3],row[2])
 e.title=row[1]
 e.set_meta("eternal_trial",cls)
 e.set_meta("eternal_index",n)
 e.local_pocket=Rect2(c.x-5.4,c.z-4,10.8,8)
 e.local_zone=NAME
static func defeat(game:Node,e:Node)->bool:
 var cls:String=e.get_meta("eternal_trial","")
 var n:int=e.get_meta("eternal_index",-1)
 if not eligible(game) or game.player.class_id!=cls or n<0 or n>=2 or e.alive:return false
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
 if n<2:
  sync(game,ROOM,c)
  game.say("The final accord: guardian "+str(n+1)+"/2. Return to the reliquary after victory.")
  return true
 var b:Dictionary=game.player.build()
 var old:Array=b.get("learned",[]).duplicate()
 var before:Dictionary=game.flags.duplicate(true)
 var id:=str(Arts.ID)
 if not id in old:
  if Grand.Astral.Orders.Skills.points(b,game.player.level)<1:
   game.say("Reserve one skill point for your Eternal art.")
   return true
  b.learned.append(id)
 if not reward_key(cls) in game.flags.chests:
  game.flags.chests.append(reward_key(cls))
  Grand.Astral.Orders.Items.add(game.flags,REWARDS[cls],1)
 if not game.save_game():
  b.learned=old
  game.flags=before
  game._deny("The Eternal reward could not be saved.")
  return true
 game.say("Eternal Scholar: "+str(Arts.skill(cls).name)+" learned. The roots and sky share a question, not a final answer.")
 return true
