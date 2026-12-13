extends RefCounted
## Optional solo encounters; no campaign kill or guardian credit.
const ROOMS := {
 "seedroot_burrow":{"name":"Seedroot Burrow","links":["clover_pavilion","bramble_rootway"],"material":"wickthread","count":3,"coins":65,"foes":[["pealbud",4,-2.6,-1.6],["echoburl",5,2.6,-1.6]],"lore":"A seed press stands empty. Scratched names suggest travelers shared this cellar long before its current keepers.","palette":["775a40","91aa73"]},
 "starweft_crypt":{"name":"Starweft Echo Vault","links":["starweft_lens","sky_rootway"],"material":"driftglass","count":2,"coins":120,"foes":[["cloudray",15,-2.6,-1.6],["starspool",16,2.6,-1.6]],"lore":"A broken lens reflects two routes through the same root. Neither ends where the old chart predicts.","palette":["616f9a","c1c8e8"]},
 "shellsong_grotto":{"name":"Shellsong Flood Grotto","links":["shellsong_vault","fen_rootway"],"material":"lantern_amber","count":3,"coins":115,"foes":[["lanternsnail",15,-2.6,-1.6],["hushbloom",16,2.6,-1.6]],"lore":"The dry shell ledger records a flood with no date. A second hand adds a tiny drawing of a sheltered nest.","palette":["486d65","b4c9ac"]}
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
	return centre+Vector3(-3.7 if n==0 else 3.7,0,2.8)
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
		game.say("The root cache is guarded. Clear the two encounters first.")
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
