extends RefCounted
## Public civic service, independent of calling and Academy level.
const Items=preload("res://scripts/items.gd")
const COMMONS:="cloudgrove_aerie_commons"
const EXCHANGE:="cloudgrove_windwright_exchange"
const DISPATCH:="cloudgrove_civic_dispatch"
const DELIVERED:="cloudgrove_civic_delivered"
const COMPLETE:="cloudgrove_civic_complete"
const PRICE:=42
static func phase(flags:Dictionary)->int:
 if COMPLETE in flags.chests:return 3
 if DELIVERED in flags.chests:return 2
 if DISPATCH in flags.chests:return 1
 return 0
static func available(game:Node)->bool:
 var presence:Node=game.shared_presence
 return game.player.alive and not game.in_combat() and (not is_instance_valid(presence) or not (presence.connected or presence.connecting or presence.home_active()))
static func visit(game:Node,room:String)->bool:
 if not available(game):
  game._deny("Civic services are available outside combat in solo play.")
  return true
 var stage:=phase(game.flags)
 var before:Dictionary=game.flags.duplicate(true)
 var line:=""
 if room==COMMONS:
  match stage:
   0:
    game.flags.chests.append(DISPATCH)
    line="Courier's Errand: take the signed bridge maintenance dispatch to the Windwright Exchange."
   1:
    game.say("The windwrights are waiting for the signed dispatch at the Exchange.")
    return true
   2:
    game.flags.chests.append(COMPLETE)
    game.flags.coins+=150
    Items.add(game.flags,"kite_silk",2)
    line="Civic service complete. The bridges will be tended before the next storm. +150 Chimes, +2 Kitefen Silk."
   3:
    game.say("The commons welcomes you. The bridge crews have their instructions; the signed record is safe.")
    return true
 elif room==EXCHANGE:
  if stage==0:
   game.say("We need the signed dispatch from Aerie Commons before assigning repair crews.")
   return true
  if stage>=2:
   game.say("The bridge crews have their assignment. Return to Aerie Commons for your service reward.")
   return true
  game.flags.chests.append(DELIVERED)
  line="Dispatch accepted. Take word of the repair schedule back to Aerie Commons."
 else:return false
 if not game.save_game():
  game.flags=before
  game._deny("The civic record could not be saved.")
  return true
 game.say(line)
 return true
static func purchase(game:Node)->bool:
 if not available(game):
  game._deny("Trade is available in solo play, outside combat.")
  return true
 if phase(game.flags)!=3:
  game.say("Finish the bridge courier errand to open the windwright supply counter.")
  return true
 if int(game.flags.coins)<PRICE:
  game._deny("Not enough Chimes.")
  return true
 var before:Dictionary=game.flags.duplicate(true)
 game.flags.coins-=PRICE
 Items.add(game.flags,"kite_silk",1)
 if not game.save_game():
  game.flags=before
  game._deny("The purchase could not be saved.")
  return true
 game.say("Windwright supplies: 1 Kitefen Silk for 42 Chimes.")
 return true
