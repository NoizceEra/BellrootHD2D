extends SceneTree
const Main=preload("res://main.tscn")
const Cloud=preload("res://scripts/cloudgrove.gd")
const City=preload("res://scripts/lebellia.gd")
const Save=preload("res://scripts/save_store.gd")
var passed:=0
var failed:=0
func check(ok:bool,label:String)->void:
	if ok:
		passed+=1
	else:
		failed+=1
		push_error("TRAVEL_JOURNEY_FAIL: "+label)
func _initialize()->void:
	call_deferred("run")
func settle(world:Node)->bool:
	for i in 180:
		await process_frame
		if not world.region_stream.capital_transition:
			return true
	return false
func run()->void:
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="" or not "--qa-staged-cloud" in OS.get_cmdline_user_args() or not "--qa-staged-capital" in OS.get_cmdline_user_args():
		quit(2)
		return
	var world=Main.instantiate()
	root.add_child(world)
	await process_frame
	var game=world.game
	var save_path:=scratch.path_join("journey.json")
	if FileAccess.file_exists(save_path):
		quit(2)
		return
	game.save_path=save_path
	game.new_game("hammer")
	game.flags.chests.append("lebellia_test_road_open") # story gates have their own smoke (story_chain_smoke)
	game.hud.close_menus()
	if world.arrival.locked():world.arrival.finish()
	game.player.level=10
	game.player.refresh_stats()
	game.flags.coins=500
	var lotte:Vector3=game.town.npc_position("hopper")
	game.dungeon._move(lotte+Vector3(0,0,0.7))
	var departure:Vector3=game.player.global_position
	check(game.town.nearby()=="hopper","at ferry")
	game.waystones.append("Rimeshelf")
	game.save_path=scratch.path_join("missing/subdir/journey.json")
	check(not game.ferry("Rimeshelf") and game.player.global_position==departure and game.flags.coins==500,"ordinary ferry rejects failed checkpoint")
	check(not game.sky_ferry(true) and game.player.global_position==departure and game.flags.coins==500,"sky ferry rejects failed checkpoint")
	game.save_path=save_path
	for i in 2:
		var coins:int=game.flags.coins
		check(game.sky_ferry(true),"sky ferry accepts journey "+str(i))
		check(world.region_stream.capital_transition,"staged input lock")
		check(not game.sky_ferry(true),"duplicate request refused")
		check(await settle(world),"staged journey completed")
		check(not paused and Cloud.holds(game.player.global_position),"arrived and unpaused")
		check(game.flags.coins==coins-Cloud.FEE,"fee charged exactly once")
		check(world.region_stream.live.size()==1 and world.region_stream.live.has("cloudgrove"),"only destination resident")
		var saved:Variant=Save.read(save_path)
		check(saved is Dictionary and int(saved.flags.coins)==game.flags.coins,"arrival checkpoint")
		print("TRAVEL_JOURNEY_METRICS ",world.region_stream.stats())
		if world.arrival.locked():world.arrival.finish()
		game.dungeon._move(game.town.npc_position("gale")+Vector3(0,0,0.7))
		check(game.sky_ferry(false),"free return")
		check(not Cloud.holds(game.player.global_position) and world.region_stream.live.is_empty(),"sky scene unloaded")
		check(game.flags.coins==coins-Cloud.FEE,"no return fee")
		game.dungeon._move(departure)
		await process_frame
	var city_coins:int=game.flags.coins
	check(City.ferry_to_city(game),"capital charter accepted")
	check(world.region_stream.capital_transition,"capital staged input lock")
	check(await settle(world),"capital construction finished")
	check(City.holds(game.player.global_position) and not paused,"capital arrival and unpaused")
	check(world.region_stream.live.size()==1 and world.region_stream.live.has("lebellia"),"capital exclusively resident")
	var gate:Dictionary=City.npc("gate")
	game.dungeon._move(City.at(float(gate.x),float(gate.z)))
	check(City.nearby(game.player.global_position)=="gate","capital gate reached")
	check(City.travel(game,"Cloudgrove"),"capital to sky accepted")
	check(await settle(world),"cross-kingdom staged journey finished")
	check(Cloud.holds(game.player.global_position) and world.region_stream.live.size()==1 and not world.region_stream.live.has("lebellia"),"capital released before sky arrival")
	check(game.flags.coins==city_coins-Cloud.FEE,"cross-kingdom fee exactly once")
	game.dungeon._move(game.town.npc_position("gale")+Vector3(0,0,0.7))
	check(game.sky_ferry(false),"final return")
	check(world.region_stream.live.is_empty(),"final destination scene released")
	world.queue_free()
	await process_frame
	await process_frame
	print("TRAVEL_JOURNEY_PASS: ",passed," checks; failures=",failed)
	quit(0 if failed==0 else 1)
