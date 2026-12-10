extends SceneTree
const Ren:=preload("res://scripts/renaissance_journeys.gd")
const Heritage:=preload("res://scripts/heritage.gd")
const Zones:=preload("res://scripts/zones.gd")
const Store:=preload("res://scripts/save_store.gd")
func _initialize()->void:call_deferred("_run")
func check(ok:bool,msg:String)->bool:
	if not ok:
		push_error("W23_TRIAL_FAIL "+msg)
		quit(1)
	return ok
func _run()->void:
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if not check(not scratch.is_empty() and DirAccess.dir_exists_absolute(scratch),"scratch directory"):return
	var world:Node=load("res://main.tscn").instantiate()
	root.add_child(world)
	await process_frame
	var game:Node=world.game
	game.save_path=scratch.path_join("w23_trial.json")
	game.new_game("hammer")
	game.started=true
	game.player.level=50
	var dungeon:Node=game.dungeon
	for oath in ["keepers","wayfarers"]:
		game.flags.discovered_regions=Ren.STORY_REGIONS.duplicate()
		game.flags.restored_sites=Heritage.SITES.keys()
		game.flags.renaissance={"pledge":oath,"legacy_oath":oath,"expedition_seals":Ren.CONTRACTS.keys(),"expeditions":4}
		game.player.global_position=Zones.DUNGEONS.deep.door
		if not check(not Ren.can_trial(game.flags,43) and Ren.can_trial(game.flags,50),"level gate"):return
		if not check(dungeon.enter("deep",true),"entry"):return
		if not check(dungeon.encounter.profile==Ren.trial_profile(game.flags,1),"oath formation"):return
		dungeon.leave()
		if not check(not Ren.trial_completed(game.flags) and dungeon.oath_trial_clears==0,"abandon clears state"):return
		game.player.global_position=Zones.DUNGEONS.deep.door
		if oath=="keepers":
			if not check(dungeon.enter("deep",true),"skipped-floor fixture"):return
			dungeon.build_floor(6)
			for f in dungeon.foes:f.alive=false
			dungeon._process(0.0)
			if not check(not Ren.trial_completed(game.flags) and dungeon.oath_trial_clears==0,"skipped floor cannot award trial"):return
			dungeon.leave()
			game.player.global_position=Zones.DUNGEONS.deep.door
			if not check(dungeon.enter("deep",true),"failed-save fixture"):return
			dungeon.oath_trial_clears=5
			dungeon.build_floor(6)
			var path:String=game.save_path
			game.save_path=scratch.path_join("missing_directory/rollback.json")
			var before:int=game.flags.coins
			for f in dungeon.foes:f.alive=false
			dungeon._process(0.0)
			if not check(not Ren.trial_completed(game.flags) and game.flags.coins==before+(6+Zones.DUNGEONS.deep.level)*6,"failed-save bonus rollback"):return
			game.save_path=path
			dungeon.leave()
			game.player.global_position=Zones.DUNGEONS.deep.door
		game.hud.windows.open("journal","",4)
		var begin:Button
		for b in game.hud.windows.body.find_children("*","Button",true,false):
			if b.text=="Begin oath trial":begin=b
		if not check(begin!=null and not begin.disabled,"real journal entry button"):return
		begin.pressed.emit()
		if not check(dungeon.inside() and dungeon.oath_trial_active,"journal begins trial"):return
		for floor in range(1,7):
			if not check(dungeon.floor_no==floor and dungeon.encounter.profile==Ren.trial_profile(game.flags,floor),"floor profile "+str(floor)):return
			if floor==6:
				if not check(dungeon.encounter.hazard in ["lanes","runes"],"guardian hazard"):return
				dungeon._tick_hazard(10.0)
				if not check(is_instance_valid(dungeon.hazard_marker),"visible guardian warning"):return
			var coins:int=game.flags.coins
			for f in dungeon.foes:f.alive=false
			dungeon._process(0.0)
			if not check(dungeon.oath_trial_clears==floor,"ordered clear"):return
			if floor<6:
				game.player.global_position=dungeon.stair()
				if not check(dungeon.interact(),"stair transition"):return
			else:
				if not check(game.flags.coins==coins+(6+Zones.DUNGEONS.deep.level)*floor+Ren.OATH_TRIAL_COINS,"one-time bonus"):return
		dungeon.leave()
		if not check(Ren.trial_completed(game.flags) and not Ren.can_trial(game.flags,50) and not Ren.complete_trial(game.flags,50,6),"one time title"):return
		if not check(game.load_game() and Ren.trial_completed(game.flags),"saved title"):return
		if not check(not Ren.oath_response(game.flags,"lantern-keeper").is_empty(),"oath dialogue"):return
		var invalid:Dictionary=Store.read(game.save_path).duplicate(true)
		invalid.flags.renaissance.oath_trial="invalid"
		if not check(not Store.valid(invalid),"invalid oath rejected"):return
		game.player.level=50
	print("W23_TRIAL_PASS: both journal routes, sequential floors, guardian warning, abandon, skipped-floor rejection, save rollback, title reload")
	world.queue_free()
	await process_frame
	quit(0)
