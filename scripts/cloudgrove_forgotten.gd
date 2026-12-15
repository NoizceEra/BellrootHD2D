extends RefCounted
## An optional survey expedition, distinct from the campaign and per-calling trials.
const Archive=preload("res://scripts/cloudgrove_skyroot.gd")
const ROOM:="cloudgrove_forgotten_citadel"
const NAME:="Forgotten Citadel"
const BASE:=Vector3(5,0,-242)
const LEVEL:=24
const COMPLETE:="forgotten_citadel_recovered"
const PHASES:=[["echoburl","Survey Automaton","forgotten_guardian_survey",24],["starspool","Anchor Warden","forgotten_guardian_warden",26]]
static func key(n:int)->String:return "forgotten_citadel_defeat_"+str(n)
static func progress(flags:Dictionary)->int:
 var n:=0
 while n<2 and key(n) in flags.chests:n+=1
 return n
static func eligible(game:Node)->bool:
 var p:Node=game.player
 var presence:Node=game.shared_presence
 return p.alive and p.level>=LEVEL and Archive.unlocked(game.flags) and (not is_instance_valid(presence) or not (presence.connected or presence.connecting or presence.home_active()))
static func sync(game:Node,id:String,c:Vector3)->void:
 if not is_instance_valid(game):return
 var active:bool=id==ROOM and eligible(game)
 var n:=progress(game.flags) if active else -1
 var existing:=false
 for e in game.enemies.duplicate():
  if not is_instance_valid(e) or not e.has_meta("forgotten_trial"):continue
  if active and int(e.get_meta("forgotten_trial"))==n and e.alive:
   existing=true
   continue
  if game.target==e:game.target=null
  game.enemies.erase(e)
  e.queue_free()
 if not active or n>=2 or existing:return
 var row:Array=PHASES[n]
 var e:Node3D=game._spawn(row[0],c+Vector3(0,0,-.8),row[3],row[2])
 e.title=row[1]
 e.set_meta("forgotten_trial",n)
 e.local_pocket=Rect2(c.x-5.4,c.z-4,10.8,8)
 e.local_zone=NAME
static func defeat(game:Node,e:Node)->bool:
 var n:int=e.get_meta("forgotten_trial",-1)
 if not eligible(game) or n<0 or n>=2 or e.alive:return false
 if not e.local_pocket.has_point(Vector2(game.player.global_position.x,game.player.global_position.z)):return false
 if key(n) in game.flags.chests:return true
 if n!=progress(game.flags):return false
 game.flags.chests.append(key(n))
 if game.save_game():return true
 game.flags.chests.erase(key(n))
 return false
static func inspect(game:Node,c:Vector3)->bool:
 if not eligible(game) or game.in_combat():return false
 var n:=progress(game.flags)
 if n<2:
  sync(game,ROOM,c)
  game.say("The anchor mechanism is guarded. Defeat construct "+str(n+1)+"/2, then consult the engine again.")
  return true
 if COMPLETE in game.flags.chests:
  game.say("The restored engine repeats three tones. The direction of the old lift remains uncertain.")
  return true
 var before:Dictionary=game.flags.duplicate(true)
 game.flags.chests.append(COMPLETE)
 game.flags.coins+=360
 Archive.Civic.Items.add(game.flags,"driftglass",5)
 Archive.Civic.Items.add(game.flags,"kite_silk",3)
 if not game.save_game():
  game.flags=before
  game._deny("The recovered survey could not be saved.")
  return true
 game.say("A maintenance plate shows the sky anchor and a lower-root lift sharing a signal. Their dates disagree. The evidence is recovered. +360 Chimes, five Driftglass Fragments and three Kitefen Silk.")
 return true
