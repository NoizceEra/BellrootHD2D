extends RefCounted
## Lilygate Row: Reedgate's western hamlet where reed-weavers and heron-keepers
## share a lane of lanterns. An optional solo errand, independent of the Fen chapter.
const Items=preload("res://scripts/items.gd")
const REED:="willow_row_reed"
const HERON:="willow_row_heron"
const REQUEST:="willow_row_reedlight_request"
const DELIVERY:="willow_row_reedlight_delivery"
const COMPLETE:="willow_row_reedlight_complete"
const BASE:=Vector3(-140,0,-75)
const REWARD:=220
static func phase(flags:Dictionary)->int:
	if COMPLETE in flags.chests:return 3
	if DELIVERY in flags.chests:return 2
	if REQUEST in flags.chests:return 1
	return 0
static func available(game:Node)->bool:
	var presence:Node=game.shared_presence
	return game.player.alive and not game.in_combat() and (not is_instance_valid(presence) or not (presence.connected or presence.connecting or presence.home_active()))
static func visit(game:Node,room:String)->bool:
	if room not in [REED,HERON]:return false
	if not available(game):
		game._deny("Row visits are available in solo play outside combat.")
		return true
	var f:Dictionary=game.flags
	var stage:=phase(f)
	var before:Dictionary=f.duplicate(true)
	var line:=""
	if room==REED:
		match stage:
			0:
				f.chests.append(REQUEST)
				line="Reedlight for the Row: our lantern frames are braided, but the row is short of thread and amber. Bring two Rainwick Thread and one Lantern Amber to Heron House, then come back to light the row."
			1:
				game.say("Heron House is waiting for two Rainwick Thread and one Lantern Amber. The Fen gatherers keep both.")
				return true
			2:
				f.chests.append(COMPLETE)
				f.coins+=REWARD
				Items.add(f,"lantern_amber",2)
				Items.add(f,"lantern_broth",1)
				line="Every lantern on the row burns again. Thank you, neighbor. +220 Chimes, two Lantern Amber and one Lantern Broth."
			3:
				game.say("The lanterns of Lilygate Row burn steady. Orra's loom is never quiet for long.")
				return true
	else:
		if stage==0:
			game.say("Orra at the Reedsmith Cottage is braiding new lantern frames for the row.")
			return true
		if stage>=2:
			game.say("The lantern braids are hung along the lane. Orra has the lighting ready at the Reedsmith Cottage.")
			return true
		if Items.count(f,"wickthread")<2 or Items.count(f,"lantern_amber")<1:
			game.say("Two Rainwick Thread and one Lantern Amber will finish the lantern braids.")
			return true
		Items.add(f,"wickthread",-2)
		Items.add(f,"lantern_amber",-1)
		f.chests.append(DELIVERY)
		line="The braids are tied: two Rainwick Thread and one Lantern Amber woven into the frames. Tell Orra at the Reedsmith Cottage that Heron House is ready."
	if not game.save_game():
		game.flags=before
		game._deny("The row record could not be saved.")
		return true
	game.say(line)
	return true
