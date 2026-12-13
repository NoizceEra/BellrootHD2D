extends SceneTree
## Native combined-candidate test. Teleport only to interaction spots; controlled lethal damage
## exercises actual Enemy/Unit damage and death signals, not earned combat balancing.
const Main=preload("res://main.tscn")
const R=preload("res://scripts/interiors.gd")
const B=preload("res://scripts/bark_caverns.gd")
const E=preload("res://scripts/bark_room_ecology.gd")
const I=preload("res://scripts/items.gd")
const W=preload("res://scripts/weather.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error("NATIVE_ROOTS_FAIL "+label)
func _initialize()->void:call_deferred("run")
func run()->void:
	var save_root:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if save_root.is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":
		push_error("Requires isolated save root and no shared URL")
		quit(2)
		return
	var world=Main.instantiate()
	root.add_child(world)
	var game=world.game
	game.save_path=save_root.path_join("native-roots.json")
	if FileAccess.file_exists(game.save_path):
		push_error("Refusing to overwrite existing QA save")
		quit(2)
		return
	game.choose_class("bellstaff")
	game.ensure_gear()
	check(game.save_game(),"initial real save")
	var earned:Array[String]=[]
	for id in B.ROOMS:
		var row:Dictionary=B.ROOMS[id]
		var c:=R.centre(id)
		game.dungeon._move(c+Vector3(0,0,3))
		check(R.at(game.player.global_position)==id,"native arrival "+id)
		check(W.zone_at(game.player.global_position)==row.name,"native zone "+id)
		var active:Array=game.enemies.filter(func(e):return is_instance_valid(e) and e.get_meta("bark_room","")==id)
		check(active.size()==row.foes.size(),"real spawn "+id)
		for e in active:
			game.player.global_position=Vector3.ZERO
			check(e.take_damage(100000.0,"fire",game.player)==0.0 and e.alive,"remote damage denied")
			game.player.global_position=c
			var before:int=game.player.xp
			var dealt:float=e.take_damage(100000.0,"fire",game.player)
			check(dealt>0 and not e.alive,"actual death signal "+id)
			var key:=B.defeat_key(id,int(e.get_meta("bark_index")))
			check(key in game.flags.chests,"persistent defeat "+id)
			check(game.player.xp==before,"no campaign xp")
			earned.append(key)
		game.player.global_position=B.cache(c)
		var coins:int=game.flags.coins
		check(R.interact(game) and game.flags.coins==coins+row.coins,"real cache "+id)
		check(R.interact(game) and game.flags.coins==coins+row.coins,"no duplicate cache")
		earned.append(B.claim_key(id))
		for i in 2:
			game.player.global_position=E.spot(c,i)
			var item:String=E.item(id,i)
			var count:=I.count(game.flags,item)
			check(R.interact(game) and I.count(game.flags,item)==count+1,"actual harvest "+id)
			check(R.action(game).is_empty(),"harvest consumed")
			earned.append(E.key(id,i))
		if B.TRADERS.has(id):
			var tr:Dictionary=B.TRADERS[id]
			game.player.global_position=B.trade_spot(c)
			var count:=I.count(game.flags,tr.item)
			coins=game.flags.coins
			check(R.interact(game) and game.flags.coins==coins-tr.price and I.count(game.flags,tr.item)==count+1,"native trade "+id)
		for n in row.links.size():
			game.dungeon._move(c+Vector3(0,0,3))
			game.player.global_position=B.exit_spot(c,n)
			check(R.interact(game) and R.at(game.player.global_position)==row.links[n],"native portal "+id)
		check(world.room_stream.live.size()<=2,"room cache bound")
		print("NATIVE_ROOTS_ROOM ",id," checked")
		await process_frame
	check(game.save_game(),"final save")
	var bag:Dictionary=game.flags.bag.duplicate(true)
	var balance:int=game.flags.coins
	check(game.load_game(),"real reload")
	check(game.flags.bag==bag and game.flags.coins==balance,"inventory and balance retained")
	for key in earned:check(key in game.flags.chests,"retained "+key)
	for id in B.ROOMS:
		game.dungeon._move(R.centre(id))
		check(game.enemies.filter(func(e):return is_instance_valid(e) and e.get_meta("bark_room","")==id).is_empty(),"no respawn after reload")
	print("NATIVE_ROOTS ",checks," checks; ",failures," failures")
	world.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
