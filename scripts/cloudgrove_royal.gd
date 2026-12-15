extends RefCounted
const Civic=preload("res://scripts/cloudgrove_civic.gd")
const Harbor=preload("res://scripts/cloudgrove_harbor.gd")
const ROOM:="cloudgrove_royal_aerie"
const HONOR:="royal_aerie_commends"
static func visit(game:Node)->bool:
 if not Civic.available(game):
  game._deny("The royal salon welcomes visitors outside combat in solo play.")
  return true
 if HONOR in game.flags.chests:
  game.say("Your name remains in the register of service. A kingdom survives because someone keeps its bridges and gardens alive.")
  return true
 if Civic.phase(game.flags)!=3 or Harbor.phase(game.flags)!=3:
  game.say("The Royal Aerie records those who serve the islands. Complete the Commons bridge errand and Harbor nursery delivery before returning.")
  return true
 var before:Dictionary=game.flags.duplicate(true)
 game.flags.chests.append(HONOR)
 game.flags.coins+=300
 Civic.Items.add(game.flags,"driftglass",3)
 if not game.save_game():
  game.flags=before
  game._deny("The royal register could not be saved.")
  return true
 game.say("Your service is recorded in the Royal Aerie. +300 Chimes and three Driftglass Fragments. May the wind carry your name kindly.")
 return true
