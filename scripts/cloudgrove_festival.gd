extends RefCounted
const Civic=preload("res://scripts/cloudgrove_civic.gd")
const ROOM:="cloudgrove_wind_festival"
const BASE:=Vector3(274,0,-132)
const CHIMES:=BASE+Vector3(-6,0,-.6)
const FEAST:=BASE+Vector3(6,0,1.2)
const SIGNED:="cloudgrove_festival_signed"
const CHIME:="cloudgrove_festival_chime"
const TABLE:="cloudgrove_festival_table"
const COMPLETE:="cloudgrove_festival_complete"
const STOPS:={"landing":Vector3(27,0,-153),"harbor":Vector3(246,0,-145.2)}
const ARRIVAL:={"landing":Vector3(29,0,-153.5),"harbor":Vector3(247.8,0,-145.5)}
static func outdoor(p:Vector3)->Array:
 for id in STOPS:
  if p.distance_to(STOPS[id])<1.05:return ["sky_shuttle",id]
 if p.distance_to(CHIMES)<1.1:return ["festival_activity","chimes"]
 if p.distance_to(FEAST)<1.1:return ["festival_activity","feast"]
 return []
static func attend(game:Node,activity:String)->bool:
 if not Civic.available(game):
  game._deny("The festival welcomes solo visitors outside combat.")
  return true
 var f:Dictionary=game.flags
 var before:Dictionary=f.duplicate(true)
 var line:=""
 if activity=="register":
  if COMPLETE in f.chests:
   game.say("The wind festival remembers all who helped. Enjoy the music and feast.")
   return true
  if not SIGNED in f.chests:
   f.chests.append(SIGNED)
   line="Festival of the Winds: ring the courtyard chimes and help set the communal table, then return."
  elif CHIME in f.chests and TABLE in f.chests:
   f.chests.append(COMPLETE)
   f.coins+=220
   Civic.Items.add(f,"sky_dew",2)
   Civic.Items.add(f,"kite_silk",2)
   line="A blessing for the wind and all who live above the clouds. +220 Chimes, two Dewdrift Seeds and two Kitefen Silk."
  else:
   game.say("The courtyard still needs "+("a chime blessing" if not CHIME in f.chests else "")+(" and " if not CHIME in f.chests and not TABLE in f.chests else "")+("a table offering" if not TABLE in f.chests else "")+".")
   return true
 elif activity in ["chimes","feast"]:
  if not SIGNED in f.chests:
   game.say("Register at the festival pavilion before taking part.")
   return true
  var k:=CHIME if activity=="chimes" else TABLE
  if k in f.chests:
   game.say("The chimes carry your blessing." if activity=="chimes" else "The table is ready for the guests.")
   return true
  f.chests.append(k)
  line="You ring the wind chimes in remembrance of the first flight." if activity=="chimes" else "You arrange the shared feast for visitors and residents."
 else:return false
 if not game.save_game():
  game.flags=before
  game._deny("The festival record could not be saved.")
  return true
 game.say(line)
 return true
static func shuttle(game:Node,from:String)->bool:
 if not STOPS.has(from):return false
 if not Civic.available(game):
  game._deny("The sky shuttle operates in solo play outside combat.")
  return true
 if game.player.global_position.distance_to(STOPS[from])>=1.05:return false
 var old:Vector3=game.player.global_position
 if not game.save_game():
  game._deny("Could not save before boarding.")
  return true
 var to:="harbor" if from=="landing" else "landing"
 game.dungeon._move(ARRIVAL[to])
 if not game.save_game():
  game.dungeon._move(old)
  game._deny("Arrival could not be saved; returned to the departure dock.")
  return true
 game.say("Sky shuttle arrived at "+("Celestial Harbor." if to=="harbor" else "Seed-pod Landing."))
 return true
