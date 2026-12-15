extends RefCounted
## Optional historical expedition; no dependency on QA-only Underroot regions.
const Civic=preload("res://scripts/cloudgrove_civic.gd")
const Bark=preload("res://scripts/bark_caverns.gd")
const ROOM:="cloudgrove_skyroot_archive"
const ORRERY:="starweft_orrery"
const NAME:="Skyroot Memory Archive"
const BASE:=Vector3(5,0,-223)
const READ:="skyroot_archive_read"
const SOLVED:="skyroot_archive_solved"
const ORDER:=["root","wind","star"]
const SOURCES:=["starweft_crypt","starweft_orrery"]
const STATIONS:={"root":Vector3(-3.6,0,-1.5),"wind":Vector3(0,0,-1.5),"star":Vector3(3.6,0,-1.5)}
const ARCHIVE_GATE:=Vector3(4.0,0,2.7)
const ORRERY_GATE:=Vector3(0,0,2.8)
static func step_key(n:int)->String:return "skyroot_archive_step_"+str(n)
static func progress(flags:Dictionary)->int:
 var n:=0
 while n<3 and step_key(n) in flags.chests:n+=1
 return n
static func missing(flags:Dictionary)->Array:
 var out:Array=[]
 for id in SOURCES:
  if not Bark.claim_key(id) in flags.chests:out.append(Bark.ROOMS[id].name)
 return out
static func unlocked(flags:Dictionary)->bool:
 return SOLVED in flags.chests and missing(flags).is_empty()
static func action(p:Vector3,room:String,c:Vector3)->Array:
 if room==ROOM:
  if p.distance_to(c+ARCHIVE_GATE)<1.05:return ["skyroot_cross",ROOM]
  for id in STATIONS:
   if p.distance_to(c+STATIONS[id])<1.05:return ["skyroot_resonate",id]
  if p.distance_to(c+Vector3(-3.9,0,1.9))<1.05:return ["skyroot_read",ROOM]
 elif room==ORRERY and p.distance_to(c+ORRERY_GATE)<.95:
  return ["skyroot_cross",ORRERY]
 return []
static func read_record(game:Node)->bool:
 if not Civic.available(game):
  game._deny("The survey chamber is available in solo play outside combat.")
  return true
 if not READ in game.flags.chests:
  game.flags.chests.append(READ)
  if not game.save_game():
   game.flags.chests.erase(READ)
   game._deny("The survey could not be saved.")
   return true
 game.say("The old survey gives an order: root remembers, wind carries, star witnesses. A lower-root copy bears the same three signs in a different hand. Recover the guarded Starweft records to compare them, then sound the three resonators in that order.")
 return true
static func resonate(game:Node,id:String)->bool:
 if not STATIONS.has(id):return false
 if not Civic.available(game):
  game._deny("Resonance requires solo play outside combat.")
  return true
 if unlocked(game.flags):
  game.say("The archive is in harmony; the restored passage remains open.")
  return true
 if not READ in game.flags.chests:
  game.say("Read the survey tablet before attempting the resonance.")
  return true
 var absent:=missing(game.flags)
 if not absent.is_empty():
  game.say("The survey is incomplete. Recover "+", ".join(PackedStringArray(absent))+".")
  return true
 var before:Dictionary=game.flags.duplicate(true)
 var n:=progress(game.flags)
 var line:=""
 if n>=3 or id!=ORDER[n]:
  for i in 3:game.flags.chests.erase(step_key(i))
  line="The tones fall out of harmony. The three resonators reset."
 else:
  game.flags.chests.append(step_key(n))
  if n==2:
   game.flags.chests.append(SOLVED)
   game.flags.coins+=240
   Civic.Items.add(game.flags,"driftglass",4)
   line="The three records agree on the route, not its origin. Starweft passage restored. +240 Chimes, four Driftglass Fragments."
  else:line="The "+id+" resonator answers. "+str(n+1)+"/3 aligned."
 if not game.save_game():
  game.flags=before
  game._deny("The resonance record could not be saved.")
  return true
 game.say(line)
 return true
static func cross(game:Node,source:String,from_c:Vector3,to_c:Vector3)->bool:
 if source not in [ROOM,ORRERY]:return false
 if not Civic.available(game):
  game._deny("The passage is available in solo play outside combat.")
  return true
 if not unlocked(game.flags):
  game.say("The old passage is silent. Restore the three resonators at Skyroot Memory Archive near Zephyr Observatory.")
  return true
 var from_spot:=from_c+(ARCHIVE_GATE if source==ROOM else ORRERY_GATE)
 if game.player.global_position.distance_to(from_spot)>1.05:return false
 if not game.save_game():
  game._deny("Could not save before entering the passage.")
  return true
 var old:Vector3=game.player.global_position
 var arrival:=to_c+(Vector3(0,0,1.9) if source==ROOM else Vector3(3.2,0,2.4))
 game.dungeon._move(arrival)
 if not game.save_game():
  game.dungeon._move(old)
  game._deny("Arrival could not be saved; returned to the previous chamber.")
  return true
 game.say("The old root passage carries you to "+("Starweft Sunken Orrery." if source==ROOM else NAME+"."))
 return true
