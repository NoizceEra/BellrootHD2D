extends RefCounted
## Optional solo encounters; no campaign kill or guardian credit.
const ROOMS := {
 "seedroot_burrow":{"name":"Seedroot Burrow","links":["clover_pavilion","bramble_rootway","bramble_archive","wickbun_nest"],"material":"wickthread","count":3,"coins":65,"foes":[["pealbud",4,-2.6,-1.6],["echoburl",5,2.6,-1.6]],"lore":"A seed press stands empty. Scratched names suggest travelers shared this cellar long before its current keepers.","palette":["775a40","91aa73"]},
 "starweft_crypt":{"name":"Starweft Echo Vault","links":["starweft_lens","sky_rootway","starweft_orrery","starpip_nest"],"material":"driftglass","count":2,"coins":120,"foes":[["cloudray",15,-2.6,-1.6],["starspool",16,2.6,-1.6]],"lore":"A broken lens reflects two routes through the same root. Neither ends where the old chart predicts.","palette":["616f9a","c1c8e8"]},
 "shellsong_grotto":{"name":"Shellsong Flood Grotto","links":["shellsong_vault","fen_rootway","shellsong_cistern","inknewt_nest"],"material":"lantern_amber","count":3,"coins":115,"foes":[["lanternsnail",15,-2.6,-1.6],["hushbloom",16,2.6,-1.6]],"lore":"The dry shell ledger records a flood with no date. A second hand adds a tiny drawing of a sheltered nest.","palette":["486d65","b4c9ac"]},
 "bramble_archive":{"name": "Bramble Memory Archive", "links": ["seedroot_burrow", "wickbun_nest"], "material": "bark", "count": 3, "coins": 80, "foes": [["rainwick", 5, -2.6, -1.6], ["pealbud", 6, 2.6, -1.6]], "lore": "The carved seed weights bear three distinct family marks.", "palette": ["775a40", "91aa73"], "form": "archive"},
 "wickbun_nest":{"name": "Wickbun Sanctuary", "links": ["seedroot_burrow", "bramble_archive"], "material": "mist", "count": 2, "coins": 30, "foes": [], "lore": "Wickbun nests among dry roots; a keeper left a bowl of seeds.", "palette": ["775a40", "91aa73"], "form": "sanctuary", "chorling": "wickbun"},
 "starweft_orrery":{"name": "Starweft Sunken Orrery", "links": ["starweft_crypt", "starpip_nest"], "material": "kite_silk", "count": 3, "coins": 140, "foes": [["cloudray", 16, -2.6, -1.6], ["starspool", 17, 2.6, -1.6]], "lore": "The orrery turns around a missing star. Its repair instructions are written in three hands.", "palette": ["616f9a", "c1c8e8"], "form": "archive"},
 "starpip_nest":{"name": "Starpip Observatory Nest", "links": ["starweft_crypt", "starweft_orrery"], "material": "sky_dew", "count": 2, "coins": 45, "foes": [], "lore": "A Starpip watches reflected light below the old lens.", "palette": ["616f9a", "c1c8e8"], "form": "sanctuary", "chorling": "starpip"},
 "shellsong_cistern":{"name": "Shellsong Ancient Cistern", "links": ["shellsong_grotto", "inknewt_nest"], "material": "lantern_amber", "count": 3, "coins": 135, "foes": [["lanternsnail", 16, -2.6, -1.6], ["hushbloom", 17, 2.6, -1.6]], "lore": "The cistern marks show a second waterline beneath the oldest one.", "palette": ["486d65", "b4c9ac"], "form": "archive"},
 "inknewt_nest":{"name": "Inknewt Quiet Pool", "links": ["shellsong_grotto", "shellsong_cistern"], "material": "wickthread", "count": 2, "coins": 40, "foes": [], "lore": "An Inknewt rests beneath a shell; a small current carries silt away.", "palette": ["486d65", "b4c9ac"], "form": "sanctuary", "chorling": "inknewt"}
}
const Items=preload("res://scripts/items.gd")
static func defeat_key(id:String,n:int)->String:return "bark_defeat_%s_%d"%[id,n]
static func claim_key(id:String)->String:return "bark_cache_"+id
static func cleared(flags:Dictionary,id:String)->bool:
	for n in ROOMS[id].foes.size():
		if not defeat_key(id,n) in flags.chests:return false
	return true
static func portal(centre:Vector3,root:bool)->Vector3:
	return centre+Vector3(0,0,-3.05) if root else centre+Vector3(4.6,0,2.65)
static func exit_spot(centre:Vector3,n:int)->Vector3:
	return centre+[Vector3(-3.7,0,2.8),Vector3(3.7,0,2.8),Vector3(-4.65,0,0),Vector3(4.65,0,0)][n]
static func cache(centre:Vector3)->Vector3:
	return centre+Vector3(0,0,-3.0)
static func sync(game:Node,id:String,c:Vector3)->void:
	if not is_instance_valid(game):return
	for e in game.enemies.duplicate():
		if not is_instance_valid(e) or not e.has_meta("bark_room"):continue
		if e.get_meta("bark_room")==id and (e.alive or defeat_key(id,int(e.get_meta("bark_index"))) in game.flags.chests):continue
		if game.target==e:game.target=null
		game.enemies.erase(e)
		e.queue_free()
	if not ROOMS.has(id):return
	var existing:Dictionary={}
	for e in game.enemies:
		if is_instance_valid(e) and e.get_meta("bark_room","")==id:existing[int(e.get_meta("bark_index"))]=true
	for i in ROOMS[id].foes.size():
		if existing.has(i) or defeat_key(id,i) in game.flags.chests:continue
		var f:Array=ROOMS[id].foes[i]
		var e:Node3D=game._spawn(f[0],c+Vector3(f[2],0,f[3]),f[1])
		e.set_meta("bark_room",id)
		e.set_meta("bark_index",i)
		e.local_pocket=Rect2(c.x-5.4,c.z-4.0,10.8,8.0)
		e.local_zone=ROOMS[id].name
static func defeat(game:Node,e:Node)->bool:
	var id:String=e.get_meta("bark_room","")
	var i:int=e.get_meta("bark_index",-1)
	if not ROOMS.has(id) or i<0 or i>=ROOMS[id].foes.size() or e.alive:return false
	var key:=defeat_key(id,i)
	if key in game.flags.chests:return true
	if not game.player.alive or not e.local_pocket.has_point(Vector2(game.player.global_position.x,game.player.global_position.z)):return false
	game.flags.chests.append(key)
	if game.save_game():return true
	game.flags.chests.erase(key)
	return false
static func claim(game:Node,id:String)->bool:
	if not game.player.alive:return true
	var presence:Node=game.shared_presence
	if is_instance_valid(presence) and (presence.connected or presence.connecting or presence.home_active()):
		game._deny("These caches are local-only.")
		return true
	if not cleared(game.flags,id):
		game.say("The root cache is guarded. Clear the encounters first.")
		return true
	if claim_key(id) in game.flags.chests:
		game.say("The cache is empty. Its record remains.")
		return true
	var old:Dictionary=game.flags.duplicate(true)
	var r:Dictionary=ROOMS[id]
	game.flags.chests.append(claim_key(id))
	Items.add(game.flags,r.material,r.count)
	game.flags.coins=int(game.flags.get("coins",0))+int(r.coins)
	if not game.save_game():
		game.flags=old
		game._deny("The cache could not be saved.")
		return true
	game.say(r.lore+" (+"+str(r.count)+" "+Items.ITEMS[r.material].name+", +"+str(r.coins)+" Chimes)")
	return true

const TRADERS := {
	"wickbun_nest":{"name":"Fern - Rootway provisioner","art":"merchant","item":"wickthread","price":18},
	"starpip_nest":{"name":"Kite - Sky salvage trader","art":"owl_wayfinder","item":"sky_dew","price":38},
	"inknewt_nest":{"name":"Pearl - Marsh provisioner","art":"turtle_bracken","item":"lantern_amber","price":32}
}
static func trade_spot(c:Vector3)->Vector3:return c+Vector3(3.3,0,-1.35)
static func trade(game:Node,id:String)->bool:
	if not TRADERS.has(id) or not game.player.alive:return false
	var presence:Node=game.shared_presence
	if game.in_combat() or (is_instance_valid(presence) and (presence.connected or presence.connecting or presence.home_active())):
		game._deny("Trade is available in solo play, outside combat.")
		return true
	var r:Dictionary=TRADERS[id]
	if int(game.flags.get("coins",0))<int(r.price):
		game._deny("Not enough Chimes.")
		return true
	var old:Dictionary=game.flags.duplicate(true)
	game.flags.coins-=int(r.price)
	Items.add(game.flags,r.item,1)
	if not game.save_game():
		game.flags=old
		game._deny("Trade could not be saved.")
		return true
	game.say(r.name+": "+Items.ITEMS[r.item].name+" for "+str(r.price)+" Chimes.")
	return true
