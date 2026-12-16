extends RefCounted
## Sedgewater Gardens seed kiosk: the fen's walled seed garden east of the landing.
## The kiosk sells fen provisions and runs the Seed Pouch Order errand.
const Items=preload("res://scripts/items.gd")
const KIOSK:="willow_sedge_kiosk"
const BASE:=Vector3(-61,0,-129)
const SHOP:Dictionary={"wickthread":16,"lantern_amber":26,"lantern_broth":46}
const REQUEST:="sedge_seed_pouch_request"
const POUCHES:="sedge_seed_pouch_pouches"
const COMPLETE:="sedge_seed_pouch_complete"
const COST:Dictionary={"wickthread":2,"lantern_amber":1}
const REWARD:=160
static func phase(flags:Dictionary)->int:
	if COMPLETE in flags.chests:return 3
	if POUCHES in flags.chests:return 2
	if REQUEST in flags.chests:return 1
	return 0
static func available(game:Node)->bool:
	var presence:Node=game.shared_presence
	return game.player.alive and not game.in_combat() and (not is_instance_valid(presence) or not (presence.connected or presence.connecting or presence.home_active()))
static func buy(flags:Dictionary,id:String)->bool:
	if not SHOP.has(id) or int(flags.get("coins",0))<SHOP[id]:
		return false
	flags.coins-=SHOP[id]
	Items.add(flags,id,1)
	return true
static func transaction(game:Node,action:Callable)->bool:
	var old:Dictionary=game.flags.duplicate(true)
	if not action.call():
		return false
	if not game.save_game():
		game.flags=old
		game._deny("The seed kiosk record could not be saved.")
		return false
	return true
static func visit(game:Node)->bool:
	if not available(game):
		game._deny("Seed kiosk visits are available in solo play outside combat.")
		return true
	var f:Dictionary=game.flags
	var stage:=phase(f)
	var before:Dictionary=f.duplicate(true)
	var line:=""
	match stage:
		0:
			f.chests.append(REQUEST)
			line="Seed Pouch Order: the growers' pouches need fresh thread and lamp oil. Bring two Rainwick Thread and one Lantern Amber to the kiosk, and the garden will pack a season of seeds for the fen."
		1:
			if Items.count(f,"wickthread")<COST.wickthread or Items.count(f,"lantern_amber")<COST.lantern_amber:
				game.say("Two Rainwick Thread and one Lantern Amber will finish the seed pouches.")
				return true
			Items.add(f,"wickthread",-COST.wickthread)
			Items.add(f,"lantern_amber",-COST.lantern_amber)
			f.chests.append(POUCHES)
			line="The seed pouches are sewn and tied. The counter stock is ready for the growers' thanks."
		2:
			f.chests.append(COMPLETE)
			f.coins+=REWARD
			Items.add(f,"lantern_broth",2)
			line="The growers thank you for the seed pouches. +160 Chimes and two Lantern Broth."
		3:
			game.say("The kiosk shelves are stocked for the season. The counter is open.")
			return true
	if not game.save_game():
		game.flags=before
		game._deny("The seed kiosk record could not be saved.")
		return true
	game.say(line)
	return true
