extends "res://tools/willowmere_earned_route.gd"
## Earned continuation after tide crossing. Native authored Fen skiff, actual
## collision geometry, ordinary prompts; never seed progress or warp.
const Fen := preload("res://scripts/willowmere_fen.gd")
const Dusk := preload("res://scripts/willowmere_chorus.gd")
const WILLOW_ALL_GRID := Rect2i(-306,-190,202,80)
const FEN_GRID := Rect2i(-252,-326,204,128)
var map_mode := "main"
var nav_step:=.5
var late_steps:Array=[]
var count_choice:=0
var lamps:Array=[]
var fen_travelled:=false
func to_cell(at:Vector3)->Vector2i:return Vector2i(roundi(at.x/nav_step),roundi(at.z/nav_step))
func at_cell(id:Vector2i)->Vector3:return Vector3(id.x*nav_step,0,id.y*nav_step)
func available_cell(at:Vector3,space:PhysicsDirectSpaceState3D,reach:float)->Vector2i:
	var origin:=to_cell(at);var best:=Vector2i(99999,99999);var distance:=INF;var n:=ceili(reach/nav_step)
	for y in range(-n,n+1):
		for x in range(-n,n+1):
			var id:=origin+Vector2i(x,y);var d:=at.distance_to(at_cell(id))
			if d<distance and d<=reach and grid.region.has_point(id) and not grid.is_point_solid(id):best=id;distance=d
	return best
func segment_clear(a:Vector3,b:Vector3,space:PhysicsDirectSpaceState3D)->bool:
	var count:=maxi(1,ceili(a.distance_to(b)/(.05 if nav_step<.5 else .15)))
	for i in range(count+1):
		if not shape_clear(a.lerp(b,float(i)/count),space):return false
	return true
func walk(at:Vector3,touch:=false,precision:=.55)->bool:
	if nav_step>=.5:return await super.walk(at,touch,precision)
	# Slow ordinary analog input near fine waypoints so the player does not
	# overshoot a narrow path beside rail colliders. No speed/position writes.
	var end:=mini(deadline,Time.get_ticks_msec()+16000)
	while g.player.alive and Time.get_ticks_msec()<end:
		var d:Vector3=at-g.player.global_position
		if d.length()<precision:break
		if g.input_locked():stop();return false
		if g.flags.talked:combat_tick(g.nearest_foe(12.0),false)
		g.player.touch_input=Vector2(d.x,d.z).normalized()*clampf(d.length()/.85,.18,1.0)
		await physics_frame
	stop()
	print("WALK fine target=",at," actual=",g.player.global_position," hp=",g.player.hp)
	return g.player.alive and g.player.global_position.distance_to(at)<precision+.10
func shape_clear(at:Vector3,space:PhysicsDirectSpaceState3D)->bool:
	if map_mode=="reed" and (not Willow.holds(at) or Fen.holds(at)):return false
	if map_mode=="fen" and not Fen.holds(at):return false
	query.transform=Transform3D(Basis.IDENTITY,at+Vector3(0,.60,0))
	return space.intersect_shape(query,1).is_empty()
# A free grid cell nearest the prompt may be a tiny isolated pocket. Search
# all reachable approach cells in the actual authored interaction radius.
func navigate(target:Vector3,reach:=1.0)->bool:
	for attempt in range(3):
		if g.player.global_position.distance_to(target)<reach:return true
		await physics_frame
		var space:PhysicsDirectSpaceState3D=g.player.get_world_3d().direct_space_state
		var start:=available_cell(g.player.global_position,space,1.5)
		if not grid.region.has_point(start):return false
		var candidates:Array[Vector2i]=[]
		var origin:=to_cell(target)
		var n:=ceili(reach/nav_step)
		for y in range(-n,n+1):
			for x in range(-n,n+1):
				var id:=origin+Vector2i(x,y)
				if grid.region.has_point(id) and not grid.is_point_solid(id) and at_cell(id).distance_to(target)<reach-.15:candidates.append(id)
		candidates.sort_custom(func(a:Vector2i,b:Vector2i):return at_cell(a).distance_to(target)<at_cell(b).distance_to(target))
		var ids:Array[Vector2i]=[]
		for id in candidates:
			ids=grid.get_id_path(start,id)
			if not ids.is_empty():break
		if ids.is_empty():print("NAV no reachable prompt approach ",start," target=",target," candidates=",candidates.size());return false
		var points:Array[Vector3]=[]
		var a:Vector3=g.player.global_position
		var i:=0
		while i<ids.size():
			var j:=i
			while j+1<ids.size() and segment_clear(a,at_cell(ids[j+1]),space):j+=1
			points.append(at_cell(ids[j]));a=points[-1];i=j+1
		print("NAV actual collision route from=",g.player.global_position," target=",target," cells=",ids.size()," waypoints=",points.size())
		var valid:=true
		for loc in points:
			if not await walk(loc,true,.12 if nav_step<.5 else .23):valid=false;break
			visited+=1
		if valid and g.player.global_position.distance_to(target)<reach:return true
	return false
func build_area(mode:String)->void:
	map_mode=mode
	var raw:=FEN_GRID if mode=="fen" else WILLOW_ALL_GRID
	var factor:=roundi(.5/nav_step)
	grid.region=Rect2i(raw.position*factor,raw.size*factor)
	grid.cell_size=Vector2(nav_step,nav_step);grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_NEVER;grid.update()
	await physics_frame
	var space:PhysicsDirectSpaceState3D=g.player.get_world_3d().direct_space_state
	var blocked:=0
	for z in range(grid.region.position.y,grid.region.end.y):
		for x in range(grid.region.position.x,grid.region.end.x):
			var id:=Vector2i(x,z)
			if not shape_clear(at_cell(id),space):grid.set_point_solid(id,true);blocked+=1
	print("GRID actual streamed ",mode," cells=",grid.region.size.x*grid.region.size.y," blocked=",blocked)
func safe_to_travel()->bool:
	var until:=mini(deadline,Time.get_ticks_msec()+15000)
	while g.player.alive and g.in_combat() and Time.get_ticks_msec()<until:
		combat_tick(g.nearest_foe(12.0),false)
		await physics_frame
	return g.player.alive and not g.in_combat()
func take_ferry()->bool:
	if not await near_prompt(Willow.FERRY,"[E]  Willowmere ferry",.6):return false
	if not check(await safe_to_travel(),"safe ordinary ferry travel"):return false
	var keys:Array=g.flags.chests.duplicate();var level:int=g.player.level;var xp:int=g.player.xp;var coins:int=g.flags.coins
	g.interact()
	for i in range(40):
		if Willow.reedgate_holds(g.player.global_position) and g.world.region_stream.live.has("willowmere"):break
		await process_frame
	var disk=Store.read(g.save_path)
	return check(Willow.reedgate_holds(g.player.global_position) and g.world.region_stream.live.has("willowmere") and g.flags.chests==keys and g.flags.discovered_regions.count(Willow.NAME)==1 and g.player.level==level and g.player.xp==xp and g.flags.coins==coins and disk is Dictionary and disk.flags.chests==keys,"ordinary re-ferry preserves progress without reward")
func skiff(to_fen:bool)->bool:
	var at:Vector3=Fen.GATE if to_fen else Fen.landing()
	var prompt:="[E]  Skiff to Lilyglass Fen" if to_fen else "[E]  Return to Reedgate"
	if not await near_prompt(at,prompt,.7):return false
	if not check(await safe_to_travel(),"safe actual skiff "+prompt):return false
	var keys:Array=g.flags.chests.duplicate();var level:int=g.player.level;var xp:int=g.player.xp;var coins:int=g.flags.coins
	g.interact()
	for i in range(40):
		if g.world.region_stream.live.has("willowmere_fen" if to_fen else "willowmere"):break
		await process_frame
	var target:Vector3=Fen.landing() if to_fen else Fen.GATE+Vector3(0,0,1.1)
	return check(g.player.global_position.distance_to(target)<1.0 and g.world.region_stream.live.has("willowmere_fen" if to_fen else "willowmere") and g.flags.chests==keys and g.player.level==level and g.player.xp==xp and g.flags.coins==coins,"authored skiff arrival, no synthetic warp/reward")
func count_reads()->bool:
	for i in range(Activities.WAITS.size()):
		var row:Dictionary=Activities.WAITS[i]
		if not await near_prompt(row.at,"[E]  Sit for the count",.7):return false
		if not await actual_action("[E]  Sit for the count"):return false
		if not await actual_action("[E]  Stay until the count is done",Activities.wait_key(i)):return false
		if not check(Activities.waits_done(g.flags)==i+1,"actual ordered count account "+str(i+1)):return false
	var i:=CALLINGS.find(calling)%Activities.CHOICES.size()
	count_choice=i+1
	var prompt:="[E]  Write %s first"%str(Activities.WAITS[i].name).to_lower()
	if not await near_prompt(Activities.CHOICES[i],prompt,.65):return false
	if not await actual_action(prompt,Activities.FIRST_PREFIX+str(count_choice)):return false
	return check(g.flags.chests.count(Activities.COUNT)==1 and Chain.willow_step(g.flags)=="reeds" and Activities.waits_done(g.flags)==3,"one earned Turtle Count choice, next reeds")
func reeds_route()->bool:
	var rows:Array=Legwork.ACTIVITIES.reeds.spots
	for i in range(rows.size()):
		var row:Dictionary=rows[i]
		if not await near_prompt(row.at,row.prompt,.8):return false
		if not await actual_action(row.prompt,Legwork.key("reeds",i)):return false
	return check(Legwork.done(g.flags,"reeds") and Legwork.count(g.flags,"reeds")==rows.size() and Chain.willow_step(g.flags)=="mere","all earned reed knots and next marker lamps")
func lamps_route()->bool:
	# Finer test-only route sampling for the actual pond-railed snail lamp.
	# Player capsule radius is .28; .29 keeps a small safety margin.
	nav_step=.25
	var capsule:=query.shape as CapsuleShape3D
	capsule.radius=.29
	await build_area("reed")
	var a:Dictionary=Legwork.ACTIVITIES.mere
	if not await near_prompt(a.clue.at,a.clue.prompt,.7):return false
	if not await actual_action(a.clue.prompt):return false
	var lit:Array=[]
	for i in a.solve:
		var row:Dictionary=a.spots[i]
		if not await near_prompt(row.at,row.prompt,1.65):return false
		var xp:int=g.player.xp;var coins:int=g.flags.coins;var level:int=g.player.level
		for n in a.flips[i]:
			if n in lit:lit.erase(n)
			else:lit.append(n)
		g.interact()
		var saved=Store.read(g.save_path)
		if not check(saved is Dictionary and saved.flags.chests==g.flags.chests and Legwork.count(g.flags,"mere")==lit.size() and g.player.xp==xp and g.flags.coins==coins and g.player.level==level,"actual marker weave persisted exact lit count "+str(lit.size())):return false
		if not await close_pages():return false
		lamps.append(lit.size())
	return check(lamps==[2,5] and Legwork.done(g.flags,"mere") and Chain.willow_step(g.flags)=="send","actual five marker lamps and next Bracken send-off")
func late_willow()->bool:
	if not await take_ferry():return false
	late_steps.append("ferry")
	await build_area("reed")
	if not await skiff(true):return false
	fen_travelled=true;late_steps.append("fen_skiff")
	await build_area("fen")
	if not await near_prompt(Dusk.CHOIR_AT,"[E]  The dusk choir",1.5):return false
	if not await actual_action("[E]  The dusk choir",Dusk.CHOIR):return false
	if not check(Chain.willow_step(g.flags)=="waits","actual dusk choir opens turtle count"):return false
	if not await repeat_event(Dusk.CHOIR_AT,"[E]  Cantor Lull's choir",Dusk.CHOIR):return false
	late_steps.append("choir")
	if not await skiff(false):return false
	late_steps.append("reedgate_return")
	await build_area("reed")
	if not await count_reads():return false
	late_steps.append("count")
	if not await reeds_route():return false
	late_steps.append("reeds")
	if not await lamps_route():return false
	late_steps.append("lamps")
	if not await near_prompt(Arrival.BOTTLE_AT,"[E]  Bracken is worried",.7):return false
	if not await actual_action("[E]  Bracken is worried",Chain.SENT):return false
	if not check(Chain.willow_step(g.flags)=="" and Chain.cloudgrove_open(g.flags) and g.quest_info()[0]=="II - The Owls' Post","correct earned Cloudgrove next gate after Turtle send-off"):return false
	late_steps.append("send")
	if not await repeat_event(Arrival.BOTTLE_AT,"[E]  The tide-letter rack",Chain.SENT):return false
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
	if not check(FileAccess.get_sha256(g.save_path)==start_sha,"immutable early Willowmere input SHA256"):quit(1);return
	if not check(g.load_game() and g.player.class_id==calling and g.flags.chorus and Finale.complete(g.flags) and g.flags.chests.count(Activities.CROSSING)==1 and Willow.NAME in g.flags.discovered_regions and Chain.willow_step(g.flags)=="choir" and g.player.global_position.distance_to(Willow.return_spot())<.15,"genuine prior tide crossing mainland checkpoint"):quit(1);return
	var gear:Dictionary=g.flags.gear.duplicate(true)
	g.started=true
	if g.world.arrival.locked():g.world.arrival.finish()
	g.world.arrival.story_available=false;g.hud.close_menus();g.options.reduced_motion=true;g.apply_options()
	stage="otherbells";earned_opening=true;Engine.time_scale=3.0;deadline=Time.get_ticks_msec()+400000
	await build_grid()
	var passed:=await late_willow();stop()
	if passed:
		passed=check(g.load_game() and g.player.class_id==calling and g.flags.gear==gear and g.flags.companion=="drizzlet" and g.flags.chorus and Finale.complete(g.flags) and Chain.willow_step(g.flags)=="" and Chain.cloudgrove_open(g.flags) and g.quest_info()[0]=="II - The Owls' Post" and g.player.global_position.distance_to(Willow.return_spot())<.15 and [Dusk.CHOIR,Activities.COUNT,Activities.FIRST_PREFIX+str(count_choice),Legwork.REEDS,Legwork.MERE,Chain.SENT].all(func(key):return g.flags.chests.count(key)==1),"durable complete Turtle handoff after documented reload")
	print("TURTLE_QA_RESULT "+JSON.stringify({"calling":calling,"passed":passed and failures==0,"checks":checks,"failures":failures,"input_sha256":start_sha,"steps":late_steps,"fen":fen_travelled,"count_choice":count_choice,"lamps":lamps,"owed":Chain.willow_step(g.flags),"objective":g.quest_info()[0],"alive":g.player.alive,"gear":g.flags.gear,"companion":g.flags.companion,"level":g.player.level,"xp":g.player.xp,"visited":visited,"min_hp":min_hp}))
	Engine.time_scale=1.0;main.process_mode=Node.PROCESS_MODE_DISABLED;g.sfx.music_on=false;g.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):child.stop();child.stream=null
	await create_timer(.25).timeout;main.queue_free();await process_frame
	quit(0 if passed and failures==0 else 1)