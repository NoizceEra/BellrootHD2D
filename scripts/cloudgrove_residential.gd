extends RefCounted
const Civic=preload("res://scripts/cloudgrove_civic.gd")
const HEARTH:="cloudgrove_lapis_hearth"
const LOOM:="cloudgrove_sage_house"
const BASE:=Vector3(300,0,-150)
const REQUEST:="cloudgrove_neighbor_request"
const DELIVERY:="cloudgrove_neighbor_delivery"
const COMPLETE:="cloudgrove_neighbor_complete"
static func phase(f:Dictionary)->int:
 if COMPLETE in f.chests:return 3
 if DELIVERY in f.chests:return 2
 if REQUEST in f.chests:return 1
 return 0
static func visit(game:Node,room:String)->bool:
 if room not in [HEARTH,LOOM]:return false
 if not Civic.available(game):
  game._deny("Neighborhood visits are available in solo play outside combat.")
  return true
 var f:Dictionary=game.flags
 var stage:=phase(f)
 var before:Dictionary=f.duplicate(true)
 var line:=""
 if room==HEARTH:
  match stage:
   0:
    f.chests.append(REQUEST)
    line="Threads of Home: our neighbor is mending the storm curtains. Bring two Kitefen Silk to Sage House, then return for supper."
   1:
    game.say("Sage House needs two Kitefen Silk. The Windwright Exchange sells silk after its courier errand.")
    return true
   2:
    f.chests.append(COMPLETE)
    f.coins+=200
    Civic.Items.add(f,"driftglass",2)
    line="The curtains are mended, and the hearth is warm. Thank you, neighbor. +200 Chimes and two Driftglass Fragments."
   3:
    game.say("The hearth is always warm for a friend. Take a moment away from the wind.")
    return true
 else:
  if stage==0:
   game.say("My neighbor at Lapis Hearth is organizing the storm-curtain repairs.")
   return true
  if stage>=2:
   game.say("The curtains are finished. Lapis Hearth has set a place for you.")
   return true
  if Civic.Items.count(f,"kite_silk")<2:
   game.say("Two Kitefen Silk are needed to finish the new curtains.")
   return true
  Civic.Items.add(f,"kite_silk",-2)
  f.chests.append(DELIVERY)
  line="The silk is woven into storm curtains. Tell the hearthkeeper that the windows are ready."
 if not game.save_game():
  game.flags=before
  game._deny("The household record could not be saved.")
  return true
 game.say(line)
 return true
