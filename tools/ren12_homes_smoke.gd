extends SceneTree
const Main:=preload("res://main.tscn")
const Ren:=preload("res://scripts/renaissance_journeys.gd")
const Rooms:=preload("res://scripts/interiors.gd")
const Items:=preload("res://scripts/items.gd")
const Save:=preload("res://scripts/save_store.gd")
const Lite:=preload("res://scripts/lite.gd")
var fails:=0
func _initialize()->void:
	call_deferred("_run")
func check(ok:bool,msg:String)->void:
	if not ok:
		fails+=1
		push_error(msg)
func _run()->void:
	var qa:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if qa.is_empty():
		quit(2)
		return
	Lite.cached=1
	var world:=Main.instantiate()
	root.add_child(world)
	var game:Node=world.game
	game.save_path=qa.path_join("home.json")
	game.new_game("bellstaff")
	game.started=true
	game.flags.coins=2000
	for item in ["spark","bark","shard","mist"]:
		Items.add(game.flags,item,20)
	check(not Ren.furnish(game.flags,"rug"),"No furnishing without deed")
	check(Ren.buy_home(game.flags),"Deed")
	game.player.global_position=Rooms.LIST.bellkeeper_cottage.door
	check(Rooms.interact(game),"Enter actual cottage")
	game.hud.windows.close()
	for id in Ren.FURNISHINGS:
		check(Ren.furnish(game.flags,id),"Acquire "+id)
	world.room_stream.refresh_home()
	var group:Node3D=world.room_stream.live.bellkeeper_cottage
	var decor:Node3D=group.get_node("Furnishings")
	check(decor.get_child_count()==15,"All six furniture models installed")
	var old_coins:int=game.flags.coins
	var old_bag:Dictionary=game.flags.bag.duplicate(true)
	var pos:Vector3=decor.get_child(0).global_position
	check(Ren.move_furniture(game.flags,"lantern"),"Alternate position")
	world.room_stream.refresh_home()
	check(group.get_node("Furnishings").get_child(0).global_position!=pos,"Actual mesh moves")
	check(Ren.set_placed(game.flags,"lantern",false),"Store")
	world.room_stream.refresh_home()
	check(group.get_node("Furnishings").get_child_count()==14,"Mesh removed")
	check(not Ren.move_furniture(game.flags,"lantern"),"Stored furniture cannot move")
	check(Ren.set_placed(game.flags,"lantern",true),"Place without payment")
	world.room_stream.refresh_home()
	check(game.flags.coins==old_coins and game.flags.bag==old_bag,"No duplicate cost")
	var save_path:String=game.save_path
	var blocker:=FileAccess.open(qa.path_join("blocker"),FileAccess.WRITE)
	blocker.store_string("not a directory")
	blocker.close()
	game.save_path=qa.path_join("blocker/fail.json")
	var old:Dictionary=game.flags.renaissance.duplicate(true)
	game.hud.windows._journey_action(func():
		if not Ren.set_placed(game.flags,"lantern",false):return false
		world.room_stream.refresh_home()
		return true)
	check(game.flags.renaissance==old and group.get_node("Furnishings").get_child_count()==15,"Failed save restores furniture and scene")
	game.save_path=save_path
	check(game.save_game() and game.load_game() and Ren.layout_slot(game.flags,"lantern")==1 and Ren.placed(game.flags).size()==6,"Persist ownership and layout")
	var data:Dictionary=Save.read(game.save_path)
	data.flags.renaissance.furniture_layout.lantern=2
	check(not Save.valid(data),"Reject invalid slot")
	data.flags.renaissance.furniture_layout.lantern=1
	data.flags.renaissance.furniture_stored=["unknown"]
	check(not Save.valid(data),"Reject unowned stored item")
	game.player.global_position=Rooms.LIST.bellkeeper_cottage.door
	Rooms.interact(game)
	game.hud.windows.open("home")
	check(game.hud.windows.body.get_child_count()>=12,"Home management UI")
	print("REN12_HOME failures=",fails)
	world.queue_free()
	await process_frame
	quit(0 if fails==0 else 1)
