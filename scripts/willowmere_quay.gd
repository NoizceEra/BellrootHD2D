extends RefCounted
## Lantern Quay: the fen's stilt harbor south of Lilyglass Fen.
## Optional solo errand: refill and re-wick the quay's mooring lanterns.
const Items=preload("res://scripts/items.gd")
const HUT:="willow_quay_hut"
const QUAY:=Vector3(-100,0,-110)
const REQUEST:="willow_quay_lamps_request"
const DELIVERED:="willow_quay_lamps_delivered"
const COMPLETE:="willow_quay_lamps_complete"
const COST:Dictionary={"lantern_amber":2,"wickthread":1}
const REWARD:=180
static func phase(flags:Dictionary)->int:
	if COMPLETE in flags.chests:return 3
	if DELIVERED in flags.chests:return 2
	if REQUEST in flags.chests:return 1
	return 0
static func available(game:Node)->bool:
	var presence:Node=game.shared_presence
	return game.player.alive and not game.in_combat() and (not is_instance_valid(presence) or not (presence.connected or presence.connecting or presence.home_active()))
static func visit(game:Node)->bool:
	if not available(game):
		game._deny("Quay visits are available in solo play outside combat.")
		return true
	var f:Dictionary=game.flags
	var stage:=phase(f)
	var before:Dictionary=f.duplicate(true)
	var line:=""
	match stage:
		0:
			f.chests.append(REQUEST)
			line="The Quay's Quiet Light: the mooring lanterns have burnt dry. Bring two Lantern Amber and one Rainwick Thread to the keeper, and the quay will burn bright for the fen boats again."
		1:
			if Items.count(f,"lantern_amber")<COST.lantern_amber or Items.count(f,"wickthread")<COST.wickthread:
				game.say("Two Lantern Amber and one Rainwick Thread will refill and re-wick the quay lanterns.")
				return true
			Items.add(f,"lantern_amber",-COST.lantern_amber)
			Items.add(f,"wickthread",-COST.wickthread)
			f.chests.append(DELIVERED)
			line="The lanterns are filled and re-wicked. The quay burns bright again."
		2:
			f.chests.append(COMPLETE)
			f.coins+=REWARD
			Items.add(f,"lantern_broth",2)
			line="The mooring lanterns burn steady over the water. Thank you, traveler. +180 Chimes and two Lantern Broth."
		3:
			game.say("The quay lanterns burn low and warm. The fen boats always find their way home.")
			return true
	if not game.save_game():
		game.flags=before
		game._deny("The quay record could not be saved.")
		return true
	game.say(line)
	return true
