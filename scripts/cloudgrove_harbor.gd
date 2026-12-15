extends RefCounted
const Civic=preload("res://scripts/cloudgrove_civic.gd")
const Items=preload("res://scripts/items.gd")
const HARBOR:="cloudgrove_celestial_harbor"
const GARDENS:="cloudgrove_hanging_gardens"
const CONTRACT:="skyharbor_manifest"
const SEEDS:="skyharbor_seed_delivery"
const DONE:="skyharbor_garden_complete"
static func phase(flags:Dictionary)->int:
 if DONE in flags.chests:return 3
 if SEEDS in flags.chests:return 2
 if CONTRACT in flags.chests:return 1
 return 0
static func interact(game:Node,room:String)->bool:
 if not Civic.available(game):
  game._deny("Sky harbor services require solo play outside combat.")
  return true
 var before:Dictionary=game.flags.duplicate(true)
 var stage:=phase(game.flags)
 var line:=""
 if room==HARBOR:
  match stage:
   0:
    game.flags.chests.append(CONTRACT)
    line="Cargo of the Clouds: take the nursery manifest to the Hanging Gardens. The ship has brought seed stock from the western terraces."
   1:
    game.say("The garden keeper is expecting the nursery manifest.")
    return true
   2:
    game.flags.chests.append(DONE)
    game.flags.coins+=180
    Items.add(game.flags,"sky_dew",3)
    line="The seed cargo is accounted for. +180 Chimes and three Dewdrift Seeds. Thank you for keeping our gardens alive."
   3:
    game.say("The skyships carry more than freight: seeds, letters and news from every island.")
    return true
 elif room==GARDENS:
  if stage==0:
   game.say("The harbor has a seed cargo for us. Ask the dispatch keeper for its manifest.")
   return true
  if stage>=2:
   game.say("The seeds are planted. The gardens will hold the mist until the next ship arrives.")
   return true
  game.flags.chests.append(SEEDS)
  line="Nursery manifest accepted. Return to the Celestial Harbor to confirm the delivery."
 else:return false
 if not game.save_game():
  game.flags=before
  game._deny("The cargo record could not be saved.")
  return true
 game.say(line)
 return true
