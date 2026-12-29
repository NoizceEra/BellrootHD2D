extends "res://tools/cloudgrove_earned_regent_route.gd"
## Actual post-Regent chapter II conclusion from earned immutable saves.
const Skyway := preload("res://scripts/cloudgrove_skyway.gd")
const Seal := preload("res://scripts/cloudgrove_seal_wayfinder.gd")
var conclusion:Array=[]
var perch_counts:Array=[]
var lit_counts:Array=[]
var wave_sizes:Array=[]
var wave_spawn:Dictionary={}
var wave_dead:Dictionary={}
var roost_casts:=0
var start_choice:=""
func perches()->bool:
	var a:Dictionary=Legwork.ACTIVITIES.perches
	if not await near_prompt(a.clue.at,a.clue.prompt,1.5):return false
	if not await actual_action(a.clue.prompt):return false
	# Complete one correct ring then intentionally ring the west out of order.
	# The authored retry is a real interaction, not fixture state.
	var first:Dictionary=a.spots[0]
	if not await near_prompt(first.at,first.prompt,1.55):return false
	if not await actual_action(first.prompt,Legwork.key("perches",0)):return false
	var row:Dictionary=a.spots[3]
	if not await near_prompt(row.at,row.prompt,1.55):return false
	var before:int=g.flags.coins;var level:int=g.player.level;var xp:int=g.player.xp
	g.interact()
	var disk=Store.read(g.save_path)
	if not check(disk is Dictionary and Legwork.count(disk.flags,"perches")==0 and Legwork.count(g.flags,"perches")==0 and not Legwork.done(g.flags,"perches") and g.flags.coins==before and g.player.level==level and g.player.xp==xp and g.hud.dialog_label.text.contains("Back to the start"),"actual wrong-order perch retry saved, no reward"):return false
	if not check(await close_pages(),"actual perch retry closed"):return false
	perch_counts.append(0)
	for i in a.order:
		row=a.spots[i]
		if not await near_prompt(row.at,row.prompt,1.55):return false
		if not await actual_action(row.prompt,Legwork.key("perches",i)):return false
		if not check(Legwork.count(g.flags,"perches")==i+1,"ordered actual perch count "+str(i+1)):return false
		perch_counts.append(i+1)
	return check(Legwork.done(g.flags,"perches") and perch_counts==[0,1,2,3,4] and Chain.cloud_step(g.flags)=="owl","all four perches and genuine next owl")
func owl()->bool:
	if not await near_prompt(Skyway.OWL_AT,"[E]  The old owl at the perches",1.65):return false
	if not await actual_action("[E]  The old owl at the perches"):return false
	if not await actual_action("[E]  Answer the old owl",Skyway.OWL):return false
	if not check(Chain.cloud_step(g.flags)=="feathers","actual old owl confession opens feather trail"):return false
	return await repeat_event(Skyway.OWL_AT,"[E]  The old owl's lanterns",Skyway.OWL)
func feathers()->bool:
	var a:Dictionary=Legwork.ACTIVITIES.feathers
	for i in range(a.spots.size()):
		var row:Dictionary=a.spots[i]
		if not await near_prompt(row.at,row.prompt,1.55):return false
		if not await actual_action(row.prompt,Legwork.key("feathers",i)):return false
		if not check(Legwork.count(g.flags,"feathers")==i+1,"actual feather trail count "+str(i+1)):return false
	return check(Legwork.done(g.flags,"feathers") and Chain.cloud_step(g.flags)=="roost","all five feathers and next roost")
func roost()->bool:
	var row:Dictionary=Legwork.ACTIVITIES.roost.spots[0]
	var cast_before:int=int(casts.reduce(func(a,b):return a+b,0))
	for wave in range(row.waves.size()):
		var prompt:String=row.prompt if wave==0 else "[E]  Stand ready"
		if not await near_prompt(row.at,prompt,1.45):return false
		g.interact();await process_frame
		if not check(Legwork.foes_left()==row.waves[wave].size(),"actual authored roost wave "+str(wave+1)):return false
		wave_sizes.append(Legwork.foes_left())
		var roster:Array=[]
		for foe in Legwork._foes:
			if foe.alive:
				var uid:int=foe.get_instance_id()
				if not check(not wave_spawn.has(uid),"new genuine roost identity "+str(uid)):return false
				wave_spawn[uid]=foe.kind;roster.append(foe.kind)
		roster.sort()
		var expected:Array=row.waves[wave].duplicate();expected.sort()
		if not check(roster==expected,"actual authored roost roster "+str(wave+1)):return false
		while Legwork.foes_left()>0 and g.player.alive:
			var foe:=field_foe()
			if not check(is_instance_valid(foe) and not wave_dead.has(foe.get_instance_id()),"no revived prior roost foe"):return false
			if not check(await normal_fight(foe,45000),"ordinary roost combat"):return false
			for member in Legwork._foes:
				if not member.alive:wave_dead[member.get_instance_id()]=member.kind
	if not await near_prompt(row.at,"[E]  Catch your breath",1.45):return false
	if not await actual_action("[E]  Catch your breath",Legwork.key("roost",0)):return false
	roost_casts=int(casts.reduce(func(a,b):return a+b,0))-cast_before
	return check(wave_sizes==[2,3] and wave_spawn.size()==5 and wave_dead==wave_spawn and roost_casts>0 and Legwork.foes_left()==0 and Legwork.done(g.flags,"roost") and Chain.cloud_step(g.flags)=="seal","two actual waves, five unique defeats, exact roost flag, next seal")
func seal()->bool:
	if not await near_prompt(Seal.SEAL_AT,"[E]  The sender-less letter",1.65):return false
	if not await actual_action("[E]  The sender-less letter",Seal.SEAL):return false
	if not check(Chain.cloud_step(g.flags)=="skylamps","actual seal opens landing lanterns"):return false
	return await repeat_event(Seal.SEAL_AT,"[E]  The ring of small ears",Seal.SEAL)
func skylamps()->bool:
	var a:Dictionary=Legwork.ACTIVITIES.skylamps
	if not await near_prompt(a.clue.at,a.clue.prompt,1.5):return false
	if not await actual_action(a.clue.prompt):return false
	var lit:Array=[]
	for i in a.solve:
		var row:Dictionary=a.spots[i]
		if not await near_prompt(row.at,row.prompt,1.6):return false
		var coins:int=g.flags.coins;var level:int=g.player.level;var xp:int=g.player.xp
		for n in a.flips[i]:
			if n in lit:lit.erase(n)
			else:lit.append(n)
		g.interact()
		var disk=Store.read(g.save_path)
		if not check(disk is Dictionary and disk.flags.chests==g.flags.chests and Legwork.count(g.flags,"skylamps")==lit.size() and lit.all(func(n):return g.flags.chests.count(Legwork.key("skylamps",n))==1) and g.flags.coins==coins and g.player.level==level and g.player.xp==xp,"actual persisted sky lantern weave count "+str(lit.size())):return false
		if not await close_pages():return false
		lit_counts.append(lit.size())
	return check(lit_counts==[2,2,5] and Legwork.done(g.flags,"skylamps") and Chain.cloud_step(g.flags)=="wayfinder","actual five sky lanterns, next wayfinder")
func wayfinder()->bool:
	if not await near_prompt(Seal.WAYFINDER_AT,"[E]  The young owl wayfinder",1.65):return false
	if not await actual_action("[E]  The young owl wayfinder"):return false
	if not await actual_action("[E]  Answer the young wayfinder",Seal.WAYFINDER):return false
	if not check(Chain.cloud_step(g.flags)=="" and Chain.lebellia_open(g.flags) and Chain.city_step(g.flags)=="testimonies" and g.quest_info()[0]=="III - The Charter of Open Roads","actual wayfinder unlocks chapter III but city still unvisited"):return false
	# The shelf's repeat radius is 1.1m, so a .5-grid and expanded .38
	# capsule can miss the legal approach. Fine read-only sampling for
	# actual player .28 capsule plus margin, normal analog movement only.
	if g.player.global_position.distance_to(Seal.WAYFINDER_AT)>Seal.AGAIN_RADIUS:
		nav_step=.25
		var capsule:=query.shape as CapsuleShape3D
		capsule.radius=.29
		var c:=to_cell(Seal.WAYFINDER_AT)
		grid.region=Rect2i(c-Vector2i(16,16),Vector2i(33,33))
		grid.cell_size=Vector2(.25,.25);grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_NEVER;grid.update()
		await physics_frame
		var space:PhysicsDirectSpaceState3D=g.player.get_world_3d().direct_space_state
		for z in range(grid.region.position.y,grid.region.end.y):
			for x in range(grid.region.position.x,grid.region.end.x):
				var id:=Vector2i(x,z)
				if not shape_clear(at_cell(id),space):grid.set_point_solid(id,true)
		print("GRID fine actual wayfinder repeat at=",g.player.global_position)
	if not await near_prompt(Seal.WAYFINDER_AT,"[E]  The wayfinder's lantern",Seal.AGAIN_RADIUS):return false
	var sha:=FileAccess.get_sha256(g.save_path);var keys:Array=g.flags.chests.duplicate();var level:int=g.player.level;var xp:int=g.player.xp;var coins:int=g.flags.coins
	g.interact()
	if not check(g.flags.chests==keys and g.flags.chests.count(Seal.WAYFINDER)==1 and FileAccess.get_sha256(g.save_path)==sha and g.player.level==level and g.player.xp==xp and g.flags.coins==coins,"repeat wayfinder cannot duplicate flag or reward"):return false
	return check(await close_pages(),"repeat wayfinder scene closed")
func final_cloud()->bool:
	await cloud_grid()
	for id in ["perches","owl","feathers","roost","seal","skylamps","wayfinder"]:
		var passed:=false
		match id:
			"perches":passed=await perches()
			"owl":passed=await owl()
			"feathers":passed=await feathers()
			"roost":passed=await roost()
			"seal":passed=await seal()
			"skylamps":passed=await skylamps()
			"wayfinder":passed=await wayfinder()
		if not passed:return false
		conclusion.append(id)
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
	if not check(FileAccess.get_sha256(g.save_path)==start_sha,"immutable actual Regent input SHA256"):quit(1);return
	if not check(g.load_game() and g.player.class_id==calling and g.flags.chorus and Finale.complete(g.flags) and Chain.cloud_step(g.flags)=="perches" and Post.complete(g.flags) and Cloud.NAME in g.flags.discovered_regions and g.flags.get("cloudgrove_intro_seen")==true and QUESTS.all(func(q):return g.flags.quests[q].done) and g.flags.sky in ["tie","free"] and int(g.flags.dungeons.undercroft)==1 and g.player.global_position.distance_to(Rooms.LIST.throne.door)<2.0,"genuine earned Regent choice at palace checkpoint"):quit(1);return
	var gear:Dictionary=g.flags.gear.duplicate(true);var retained:Array=g.flags.chests.duplicate();var old_quests:Dictionary=g.flags.quests.duplicate(true);var old_build:Dictionary=g.player.build().duplicate(true)
	start_choice=g.flags.sky
	g.started=true;g.world.arrival.story_available=false;g.hud.close_menus();g.options.reduced_motion=true;g.apply_options()
	stage="otherbells";earned_opening=true;Engine.time_scale=3.0;deadline=Time.get_ticks_msec()+480000
	await build_grid()
	await create_timer(4.0).timeout
	var passed:=await final_cloud()
	stop()
	if passed:
		var disk=Store.read(g.save_path)
		passed=check(disk is Dictionary and g.load_game() and g.player.class_id==calling and g.flags.gear==gear and g.flags.companion=="drizzlet" and g.flags.sky==start_choice and g.player.build()==old_build and old_quests.keys().all(func(q):return g.flags.quests.get(q,{})==old_quests[q]) and retained.all(func(key):return g.flags.chests.count(key)==1) and Chain.cloud_step(g.flags)=="" and Chain.lebellia_open(g.flags) and not Chain.past_lebellia(g.flags) and Chain.city_step(g.flags)=="testimonies" and g.quest_info()[0]=="III - The Charter of Open Roads" and g.player.global_position.distance_to(Seal.WAYFINDER_AT)<2.0 and int(g.flags.dungeons.undercroft)==1,"durable chapter II, original earned build/gear/Drizzlet/quests/choice and chapter III next")
	print("CLOUD_FINAL_QA_RESULT "+JSON.stringify({"calling":calling,"passed":passed and failures==0,"checks":checks,"failures":failures,"input_sha256":start_sha,"steps":conclusion,"perch_counts":perch_counts,"lit_counts":lit_counts,"waves":wave_sizes,"spawned":wave_spawn.size(),"defeated":wave_dead.size(),"roost_casts":roost_casts,"choice":start_choice,"owed":Chain.cloud_step(g.flags),"city_owed":Chain.city_step(g.flags),"objective":g.quest_info()[0],"alive":g.player.alive,"gear":g.flags.gear,"companion":g.flags.companion,"level":g.player.level,"xp":g.player.xp,"coins":g.flags.coins,"rep":g.flags.sky_rep,"visited":visited,"min_hp":min_hp}))
	Engine.time_scale=1.0;main.process_mode=Node.PROCESS_MODE_DISABLED;g.sfx.music_on=false;g.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):child.stop();child.stream=null
	await create_timer(.25).timeout;main.queue_free();await process_frame
	quit(0 if passed and failures==0 else 1)
