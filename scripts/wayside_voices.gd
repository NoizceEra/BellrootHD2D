extends RefCounted
## Local-only resident errands and limited-stock supplies. Uses existing save flags.
const W=preload("res://scripts/hinterland_waystations.gd")
const D=preload("res://scripts/hinterland_data.gd")
const I=preload("res://scripts/items.gd")
const OFFSETS={"chimecross":Vector3.ZERO,"cloudgrove":Vector3(30,0,-170),"willowmere":Vector3(-100,0,-140)}
# [name, destination, request, answer, reward, quantity, chimes]
const PEOPLE={
 "bramble_watch":["Burr","clover_packing","Ask Nettle whether this year's seed crates have arrived.","Good. The little paths still bring us together.","wickthread",2,24],
 "clover_packing":["Nettle","oldroot_rest","Check with Pip about the travelers' seed tally.","Then we can set aside the next basket.","bark",2,24],
 "oldroot_rest":["Pip","bramble_watch","Ask Burr if the woodland watch has seen the lost trail marker.","I'll mark the crossing on our next chart.","mist",2,28],
 "aether_rig":["Kestrel","starweft_log","Ask Astra which wind direction the surveyors recorded.","We'll tie the rigging for that wind.","kite_silk",2,60],
 "starweft_log":["Astra","nimbus_post","Ask Quill whether the latest charts reached the parcel stop.","One more route safely charted.","driftglass",1,65],
 "nimbus_post":["Quill","aether_rig","Check that Kestrel has a spare length of sail cord.","A parcel for a friend is never wasted.","sky_dew",2,55],
 "moonreed_dry":["Rush","shellsong_bench","Ask Cress whether the reed bundles are ready for repair.","We can finish the new baskets together.","wickthread",3,54],
 "shellsong_bench":["Cress","tideglass_rest","Ask Fenna what the travelers need at the landing.","I'll put the spare shells aside for them.","lantern_amber",2,60],
 "tideglass_rest":["Fenna","moonreed_dry","Ask Rush when the drying racks will be clear.","Then there will be room for the next boat.","mist",3,56]
}
const REPLIES={
 "bramble_watch":"I saw the fallen marker beside the old woodland trail.",
 "clover_packing":"The seed crates arrived this morning, dry and safe.",
 "oldroot_rest":"The tally is complete; every traveler has a seed basket.",
 "aether_rig":"There is a spare coil of sail cord on the bench.",
 "starweft_log":"The survey recorded a steady wind from the western boughs.",
 "nimbus_post":"All three charts reached the parcel stop intact.",
 "moonreed_dry":"The drying racks will be clear by the next crossing.",
 "shellsong_bench":"The reed bundles are dry and ready to mend.",
 "tideglass_rest":"The travelers asked for spare shells to patch their boats."
}
const STOCK={"clover_packing":["bark",18],"nimbus_post":["kite_silk",48],"tideglass_rest":["wickthread",28]}
const LIMIT:=3
static func camp(id:String)->Vector3:
	for region in W.CAMPS:
		for row in W.CAMPS[region]:
			if row[0]==id:return OFFSETS[region]+Vector3(row[2],0,row[3])
	return Vector3(INF,0,INF)
static func spot(id:String)->Vector3:return camp(id)+Vector3(.58,0,.23)
static func stall(id:String)->Vector3:return camp(id)+Vector3(-.88,0,.42)
static func key(kind:String,id:String)->String:return "wayside_"+kind+"_"+id
static func stock_used(flags:Dictionary,id:String)->int:
	var n:=0
	for i in LIMIT:
		if key("buy",id+"_"+str(i)) in flags.chests:n+=1
	return n
static func price(id:String)->int:return maxi(int(STOCK[id][1]),int(I.ITEMS[STOCK[id][0]].value))
static func state(flags:Dictionary,id:String)->String:
	if key("done",id) in flags.chests:return "complete"
	if not key("ask",id) in flags.chests:return "offer"
	return "ready" if key("visit",PEOPLE[id][1]) in flags.chests else "seeking"
static func allowed(game:Node)->bool:
	var p:Node=game.shared_presence
	return game.player.alive and not game.in_combat() and not (is_instance_valid(p) and (p.connected or p.connecting or p.home_active() or p.housing_pending))
static func action(game:Node)->Array:
	var p:Vector3=game.player.global_position
	if not D.local_only(p):return []
	for id in PEOPLE:
		if p.distance_to(spot(id))<=.72:return ["talk",id]
		if STOCK.has(id) and p.distance_to(stall(id))<=.62:return ["buy",id]
	return []
static func prompt(game:Node)->String:
	var a:=action(game)
	if a.is_empty():return ""
	var id:String=a[1]
	if not allowed(game):return "Local resident — available outside combat in solo play"
	if a[0]=="buy":
		var left:=LIMIT-stock_used(game.flags,id)
		return "[E]  Buy "+I.ITEMS[STOCK[id][0]].name+" ("+str(price(id))+" Chimes; "+str(left)+" left)" if left>0 else "[E]  Supplies sold out"
	return "[E]  "+("Report to " if state(game.flags,id)=="ready" else "Speak to ")+PEOPLE[id][0]
static func interact(game:Node)->bool:
	var a:=action(game)
	if a.is_empty():return false
	if not allowed(game):
		game._deny("Visit in solo play outside combat.")
		return true
	var id:String=a[1]
	var old:Dictionary=game.flags.duplicate(true)
	var message:=""
	if a[0]=="buy":
		var n:=stock_used(game.flags,id)
		if n>=LIMIT:
			game.say("The supply basket is empty.")
			return true
		var cost:=price(id)
		if int(game.flags.coins)<cost:
			game._deny("Not enough Chimes.")
			return true
		for i in LIMIT:
			var k:=key("buy",id+"_"+str(i))
			if not k in game.flags.chests:
				game.flags.chests.append(k)
				break
		game.flags.coins-=cost
		I.add(game.flags,STOCK[id][0],1)
		message="Purchased "+I.ITEMS[STOCK[id][0]].name+"."
	else:
		var r:Array=PEOPLE[id]
		var current:=state(game.flags,id)
		var visit:=key("visit",id)
		if not visit in game.flags.chests:game.flags.chests.append(visit)
		match current:
			"offer":
				game.flags.chests.append(key("ask",id))
				message=r[0]+": "+r[2]
			"ready":
				game.flags.chests.append(key("done",id))
				I.add(game.flags,r[4],r[5])
				game.flags.coins+=int(r[6])
				message=r[0]+": "+r[3]+" (+"+str(r[5])+" "+I.ITEMS[r[4]].name+", +"+str(r[6])+" Chimes)"
			"seeking":message=r[0]+": "+r[2]
			"complete":message=r[0]+": "+r[3]
	if game.flags!=old and not game.save_game():
		game.flags=old
		game._deny("The wayside record could not be saved.")
		return true
	if a[0]=="talk":game.say(PEOPLE[id][0]+": "+REPLIES[id])
	game.say(message)
	return true
