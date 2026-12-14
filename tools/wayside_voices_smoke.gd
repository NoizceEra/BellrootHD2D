extends SceneTree
const Main=preload("res://main.tscn")
const V=preload("res://scripts/wayside_voices.gd")
const I=preload("res://scripts/items.gd")
const Lite=preload("res://scripts/lite.gd")
var passed:=0
var failed:=0
func check(ok:bool,label:String)->void:
	if ok:passed+=1
	else:failed+=1;push_error("WAYSIDE_VOICE_FAIL "+label)
func _initialize()->void:call_deferred("run")
func run()->void:
	var save_root:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if save_root.is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":
		quit(2);return
	var world=Main.instantiate()
	root.add_child(world)
	var game=world.game
	game.save_path=save_root.path_join("wayside.json")
	if FileAccess.file_exists(game.save_path):quit(2);return
	game.choose_class("bellstaff")
	game.ensure_gear()
	game.flags.coins=1000
	check(game.save_game(),"initial save")
	for id in V.PEOPLE:
		check(I.ITEMS.has(V.PEOPLE[id][4]),"valid reward")
		game.dungeon._move(V.spot(id))
		check(V.action(game)==["talk",id],"actual position "+id)
		check(game.nearby_prompt().contains(V.PEOPLE[id][0]),"actual game prompt "+id)
		var prior:Dictionary=game.flags.duplicate(true)
		var saved_path:String=game.save_path
		game.save_path=save_root.path_join("absent/subdir/bad.json")
		game.interact()
		check(game.flags==prior,"failed save rollback "+id)
		game.save_path=saved_path
		game.interact()
		check(V.key("ask",id) in game.flags.chests and V.key("visit",id) in game.flags.chests,"accept "+id)
		if V.state(game.flags,id)=="seeking":
			prior=game.flags.duplicate(true)
			game.interact()
			check(game.flags==prior,"no reward before visit")
	# Every target is now visited; return to all nine.
	for id in V.PEOPLE:
		game.dungeon._move(V.spot(id))
		check(V.state(game.flags,id)=="ready","ready "+id)
		var r:Array=V.PEOPLE[id]
		var before:=I.count(game.flags,r[4])
		var coins:int=game.flags.coins
		var prior:Dictionary=game.flags.duplicate(true)
		var saved_path:String=game.save_path
		game.save_path=save_root.path_join("absent/subdir/bad.json")
		game.interact()
		check(game.flags==prior,"reward rollback "+id)
		game.save_path=saved_path
		game.interact()
		check(I.count(game.flags,r[4])==before+r[5] and game.flags.coins==coins+r[6],"reward "+id)
		game.interact()
		check(I.count(game.flags,r[4])==before+r[5] and game.flags.coins==coins+r[6],"duplicate blocked "+id)
		check(V.state(game.flags,id)=="complete","completed "+id)
	for id in V.STOCK:
		game.dungeon._move(V.stall(id))
		check(V.action(game)==["buy",id],"supply spot "+id)
		check(game.nearby_prompt().contains("Buy"),"actual buy prompt "+id)
		var before:=I.count(game.flags,V.STOCK[id][0])
		var coins:int=game.flags.coins
		var prior:Dictionary=game.flags.duplicate(true)
		var saved_path:String=game.save_path
		game.save_path=save_root.path_join("absent/subdir/bad.json")
		game.interact()
		check(game.flags==prior,"purchase rollback "+id)
		game.save_path=saved_path
		game.flags.coins=0
		game.interact()
		check(game.flags.coins==0 and V.stock_used(game.flags,id)==0,"insufficient funds")
		game.flags.coins=coins
		game.shared_presence.connecting=true
		check(V.interact(game) and game.flags==prior,"shared connection denied")
		game.shared_presence.connecting=false
		for i in V.LIMIT:game.interact()
		check(I.count(game.flags,V.STOCK[id][0])==before+V.LIMIT and game.flags.coins==coins-V.LIMIT*V.price(id),"exact inventory charge")
		game.interact()
		check(V.stock_used(game.flags,id)==V.LIMIT and game.flags.coins==coins-V.LIMIT*V.price(id),"sold out")
	check(game.save_game(),"final disk save")
	var earned:Dictionary=game.flags.duplicate(true)
	check(game.load_game(),"reload")
	check(game.flags.coins==earned.coins and game.flags.bag==earned.bag,"balance and inventory persisted")
	for id in V.PEOPLE:check(V.state(game.flags,id)=="complete","completion persisted")
	for id in V.STOCK:check(V.stock_used(game.flags,id)==V.LIMIT,"stock persisted")
	game.player.global_position=Vector3.ZERO
	check(V.action(game).is_empty() and not V.interact(game),"remote rejected")
	game.player.global_position=V.spot("bramble_watch")
	game.player.alive=false
	check(not V.allowed(game),"fallen player rejected")
	game.player.alive=true
	print("WAYSIDE_VOICES ",passed," passed; ",failed," failures; lite=",Lite.on())
	world.queue_free()
	await process_frame
	quit(0 if failed==0 else 1)
