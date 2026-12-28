extends "res://tools/chimecross_earned_chorus_route.gd"
## Native continuation of immutable completed Chapter I save. No authored
## state seeded: all gates are ordinary prompts and built-in ferry interaction.
const Pebble := preload("res://scripts/pebble_return.gd")
const Willow := preload("res://scripts/willowmere.gd")
const Arrival := preload("res://scripts/willowmere_arrival.gd")
const Activities := preload("res://scripts/willowmere_main.gd")
const Chain := preload("res://scripts/story_chain.gd")
const WILLOW_GRID := Rect2i(-242,-188,85,77)
var in_willow_grid := false
var willow_steps: Array = []
var letter_counts: Array = []
var signals: Array = []
var ferry_travelled := false
func shape_clear(at:Vector3,space:PhysicsDirectSpaceState3D)->bool:
	if in_willow_grid and not Willow.reedgate_holds(at):return false
	return super.shape_clear(at,space)
func available_cell(at:Vector3,space:PhysicsDirectSpaceState3D,reach:float)->Vector2i:
	var origin:=to_cell(at)
	var best:=Vector2i(99999,99999)
	var distance:=INF
	var n:=ceili(reach/CELL)
	for y in range(-n,n+1):
		for x in range(-n,n+1):
			var p:=origin+Vector2i(x,y)
			var d:=at.distance_to(at_cell(p))
			if d<distance and d<=reach and grid.region.has_point(p) and not grid.is_point_solid(p):best=p;distance=d
	return best
func navigate(target:Vector3,reach:=1.0)->bool:
	for attempt in range(3):
		if g.player.global_position.distance_to(target)<reach:return true
		await physics_frame
		var space:PhysicsDirectSpaceState3D=g.player.get_world_3d().direct_space_state
		var start:=available_cell(g.player.global_position,space,1.5)
		var finish:=available_cell(target,space,reach-.15)
		if not grid.region.has_point(start) or not grid.region.has_point(finish):
			print("NAV no clear start/target ",start," ",finish," actual=",g.player.global_position," target=",target);return false
		var ids:=grid.get_id_path(start,finish)
		if ids.is_empty():print("NAV disconnected ",start," -> ",finish);return false
		var points:Array[Vector3]=[]
		var a:Vector3=g.player.global_position
		var i:=0
		while i<ids.size():
			var j:=i
			while j+1<ids.size() and segment_clear(a,at_cell(ids[j+1]),space):j+=1
			points.append(at_cell(ids[j]));a=points[-1];i=j+1
		print("NAV actual collision route from=",g.player.global_position," target=",target," cells=",ids.size()," waypoints=",points.size())
		var ok:=true
		for loc in points:
			if not await walk(loc,true,.23):ok=false;break
			visited+=1
		if ok and g.player.global_position.distance_to(target)<reach:return true
	return false
func build_willow_grid()->void:
	in_willow_grid=true
	grid.region=WILLOW_GRID;grid.cell_size=Vector2(CELL,CELL);grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_NEVER;grid.update()
	await physics_frame
	var space:PhysicsDirectSpaceState3D=g.player.get_world_3d().direct_space_state
	var blocked:=0
	for z in range(grid.region.position.y,grid.region.end.y):
		for x in range(grid.region.position.x,grid.region.end.x):
			var id:=Vector2i(x,z)
			if not shape_clear(at_cell(id),space):grid.set_point_solid(id,true);blocked+=1
	print("GRID actual streamed Reedgate cells=",grid.region.size.x*grid.region.size.y," blocked=",blocked)
func near_prompt(at:Vector3,prompt:String,reach:=.7)->bool:
	if not check(await navigate(at,reach),"actual collision route "+prompt):return false
	return check(g.nearby_prompt()==prompt,"actual event prompt "+prompt)
func actual_action(prompt:String, key:String="")->bool:
	if not check(g.nearby_prompt()==prompt,"ordinary interact "+prompt):return false
	var level:int=g.player.level;var xp:int=g.player.xp;var coins:int=g.flags.coins
	var before:Array=g.flags.chests.duplicate()
	g.interact()
	var disk=Store.read(g.save_path)
	if not check(g.player.level==level and g.player.xp==xp and g.flags.coins==coins,"narrative interaction gives no unearned XP/coins"):return false
	if key!="":
		if not check(not key in before and g.flags.chests.count(key)==1 and disk is Dictionary and disk.flags.chests.count(key)==1,"immediate exact once story flag "+key):return false
	else:
		if not check(g.flags.chests==before,"in-memory story read no early progression"):return false
	return check(await close_pages(),"actual scene closed")
func repeat_event(at:Vector3,prompt:String,key:String)->bool:
	if not await near_prompt(at,prompt,.65):return false
	var old_sha:=FileAccess.get_sha256(g.save_path)
	var before:Array=g.flags.chests.duplicate()
	var level:int=g.player.level;var xp:int=g.player.xp;var coins:int=g.flags.coins
	g.interact()
	if not check(g.flags.chests==before and g.flags.chests.count(key)==1 and FileAccess.get_sha256(g.save_path)==old_sha and g.player.level==level and g.player.xp==xp and g.flags.coins==coins,"repeat narration cannot double flag or reward "+key):return false
	return check(await close_pages(),"repeat scene closed")
func willow_route()->bool:
	if not await near_prompt(Pebble.HATCHLING_AT,"[E]  Look in the wet grass",2.15):return false
	if not await actual_action("[E]  Look in the wet grass",Pebble.FOUND):return false
	if not check(Pebble.stage(g.flags)=="return" and Chain.willow_step(g.flags)=="pebble","Pebble found but not yet returned"):return false
	willow_steps.append("found")
	if not await near_prompt(Pebble.GATE_AT,"[E]  Bring Pebble to the gate",.8):return false
	if not await actual_action("[E]  Bring Pebble to the gate",Pebble.RETURNED):return false
	if not check(Chain.willow_step(g.flags)=="kettle" and g.quest_info()[0]=="II - The Turtles' Road","real Willowmere handoff objective"):return false
	if not await repeat_event(Pebble.GATE_AT,"[E]  The garden wall gate",Pebble.RETURNED):return false
	willow_steps.append("returned")
	if not await near_prompt(Willow.FERRY,"[E]  Willowmere ferry",.6):return false
	var deadline_wait:=Time.get_ticks_msec()+9000
	while g.in_combat() and Time.get_ticks_msec()<deadline_wait:await physics_frame
	if not check(not g.in_combat() and Willow.open(g.flags,g.player.level),"earned open ferry, safe to travel"):return false
	var coins:int=g.flags.coins;var xp:int=g.player.xp;var level:int=g.player.level
	g.interact()
	for i in range(20):
		if Willow.reedgate_holds(g.player.global_position) and g.world.region_stream.live.has("willowmere"):break
		await process_frame
	var saved=Store.read(g.save_path)
	if not check(g.player.global_position.distance_to(Willow.landing())<1.0 and g.world.region_stream.live.has("willowmere") and Willow.NAME in g.flags.discovered_regions and saved is Dictionary and Willow.NAME in saved.flags.discovered_regions,"actual ferry arrival stream and saved discovery"):return false
	if not check(saved.flags.coins==coins and int(saved.level)==level and int(saved.xp)==xp,"ferry exact free travel/no XP reward"):return false
	ferry_travelled=true;willow_steps.append("ferry")
	await build_willow_grid()
	if not await near_prompt(Arrival.KETTLE_AT,"[E]  Sit by the kettle",.8):return false
	if not await actual_action("[E]  Sit by the kettle"):return false
	if not check(Chain.willow_step(g.flags)=="kettle" and g.nearby_prompt()=="[E]  Wait for the kettle","kettle wait is genuine two-step beat"):return false
	if not await actual_action("[E]  Wait for the kettle",Arrival.KETTLE):return false
	if not check(Chain.willow_step(g.flags)=="tide","next Tide letters beat"):return false
	if not await repeat_event(Arrival.KETTLE_AT,"[E]  The landing kettle",Arrival.KETTLE):return false
	willow_steps.append("kettle")
	if not await near_prompt(Arrival.BOTTLE_AT,"[E]  Bracken and the tide-letters",.6):return false
	if not await actual_action("[E]  Bracken and the tide-letters",Arrival.TIDE):return false
	if not check(Chain.willow_step(g.flags)=="letters","next unanswered seven letters beat"):return false
	if not await repeat_event(Arrival.BOTTLE_AT,"[E]  The tide-letter rack",Arrival.TIDE):return false
	willow_steps.append("tide")
	for i in range(Activities.NETS.size()):
		var row:Dictionary=Activities.NETS[i]
		if not await near_prompt(row.at,"[E]  Check the net",.6):return false
		if not await actual_action("[E]  Check the net",Activities.net_key(i)):return false
		letter_counts.append(Activities.letters_found(g.flags))
	if not check(letter_counts==[2,4,6,7] and g.flags.chests.count(Activities.LETTERS)==1 and Chain.willow_step(g.flags)=="crossing","seven real letters in four nets, exact once"):return false
	willow_steps.append("letters")
	if not await near_prompt(Activities.MAST,"[E]  Signal mast",.6):return false
	if not await actual_action("[E]  Signal mast"):return false
	for i in range(Activities.SIGNALS.size()):
		var id:String=Activities.SIGNALS[i][0]
		var row:Dictionary=Activities.POSTS[id]
		var prompt:String="[E]  Light the "+str(row.name).to_lower()
		if not check(Activities._round==i,"authored tide signal order "+id):return false
		if not await near_prompt(row.at,prompt,.6):return false
		if not await actual_action(prompt,Activities.CROSSING if i==2 else ""):return false
		signals.append(id)
	if not check(signals==["lily","shell","reed"] and g.flags.chests.count(Activities.CROSSING)==1 and Chain.willow_step(g.flags)=="choir","actual three tide lanterns, next dusk choir"):return false
	willow_steps.append("tide_crossing")
	return true
func _run()->void:
	var folder:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	calling=OS.get_environment("BELLROOT_QA_CALLING");start_sha=OS.get_environment("BELLROOT_QA_INPUT_SHA256")
	if folder.is_empty() or not folder.is_absolute_path() or not calling in CALLINGS or not DirAccess.dir_exists_absolute(folder) or OS.get_environment("BELLROOT_WORLD_URL")!="off" or OS.has_feature("web"):quit(2);return
	for arg in OS.get_cmdline_args()+OS.get_cmdline_user_args():
		if arg.begins_with("--world-url=") and arg!="--world-url=off":quit(2);return
	var base:=folder.get_base_dir().simplify_path().replace("\\","/")
	var user_data:=OS.get_user_data_dir().simplify_path().replace("\\","/")
	if OS.get_name()=="Windows":base=base.to_lower();user_data=user_data.to_lower()
	if not user_data.begins_with(base+"/") or DirAccess.get_files_at(folder)!=PackedStringArray(["continued.json"]):quit(2);return
	var main:=Main.instantiate();root.add_child(main);await process_frame;g=main.game
	g.save_path=folder.path_join("continued.json")
	if not check(FileAccess.get_sha256(g.save_path)==start_sha,"immutable Chapter I continuation SHA256"):quit(1);return
	if not check(g.load_game() and g.player.class_id==calling and g.flags.bells_restored==["rimewarden","fogwarden","stormwarden"] and g.flags.chorus and Finale.complete(g.flags) and Chain.willow_step(g.flags)=="pebble" and g.quest_info()[0]=="A Light at the Garden Wall","genuine prior Chapter I checkpoint"):quit(1);return
	var gear:Dictionary=g.flags.gear.duplicate(true)
	g.started=true
	if g.world.arrival.locked():g.world.arrival.finish()
	g.world.arrival.story_available=false;g.hud.close_menus();g.options.reduced_motion=true;g.apply_options()
	stage="otherbells";earned_opening=true;Engine.time_scale=3.0;deadline=Time.get_ticks_msec()+300000
	await build_grid()
	var passed:=await willow_route();stop()
	if passed:
		# The established compatibility checkpoint stores Willowmere saves at
		# the mainland ferry, not in a disconnected region. Verify actual
		# documented position and preserved progress, then take normal ferry.
		var before=Store.read(g.save_path)
		var checkpoint:=Vector3(float(before.pos[0]),0,float(before.pos[1]))
		passed=check(checkpoint.distance_to(Willow.return_spot())<.1 and g.load_game() and g.player.global_position.distance_to(Willow.return_spot())<.1 and g.player.class_id==calling and g.flags.gear==gear and g.flags.companion=="drizzlet" and Finale.complete(g.flags) and Willow.NAME in g.flags.discovered_regions and Chain.willow_step(g.flags)=="choir" and [Pebble.FOUND,Pebble.RETURNED,Arrival.KETTLE,Arrival.TIDE,Activities.LETTERS,Activities.CROSSING].all(func(key):return g.flags.chests.count(key)==1),"durable exact story progress after documented mainland ferry checkpoint reload")
		if passed:
			var flags_before:Array=g.flags.chests.duplicate()
			var coins_before:int=g.flags.coins
			var level_before:int=g.player.level
			var xp_before:int=g.player.xp
			if check(g.nearby_prompt()=="[E]  Willowmere ferry","actual return checkpoint offers ferry"):
				g.interact()
				for i in range(20):
					if Willow.reedgate_holds(g.player.global_position) and g.world.region_stream.live.has("willowmere"):break
					await process_frame
				passed=check(Willow.reedgate_holds(g.player.global_position) and g.flags.chests==flags_before and g.flags.discovered_regions.count(Willow.NAME)==1 and g.flags.coins==coins_before and g.player.level==level_before and g.player.xp==xp_before and Chain.willow_step(g.flags)=="choir","ordinary re-ferry resumes earned tide crossing without duplicate progress/reward")
			else:passed=false
	print("WILLOW_QA_RESULT "+JSON.stringify({"calling":calling,"passed":passed and failures==0,"checks":checks,"failures":failures,"input_sha256":start_sha,"steps":willow_steps,"ferry":ferry_travelled,"letter_counts":letter_counts,"signals":signals,"owed":Chain.willow_step(g.flags),"objective":g.quest_info()[0],"alive":g.player.alive,"gear":g.flags.gear,"companion":g.flags.companion,"level":g.player.level,"xp":g.player.xp,"visited":visited,"min_hp":min_hp}))
	Engine.time_scale=1.0;main.process_mode=Node.PROCESS_MODE_DISABLED;g.sfx.music_on=false;g.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):child.stop();child.stream=null
	await create_timer(.25).timeout;main.queue_free();await process_frame
	quit(0 if passed and failures==0 else 1)