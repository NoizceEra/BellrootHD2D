extends "res://tools/lebellia_earned_rook_route.gd"
## Genuine Chapter III continuation: survey stones, rhyme and the night yard.
var survey_order:Array=[]
var bell_counts:Array=[]
var denied_survey:=false
var hold_casts:=0
func survey_route()->bool:
	var a:Dictionary=Legwork.ACTIVITIES.survey
	var later:Dictionary=a.spots[2]
	var before:Array=g.flags.chests.duplicate()
	var sha:=FileAccess.get_sha256(g.save_path)
	if not check(await navigate(later.at,1.55) and Legwork.prompt(g)=="" and g.nearby_prompt()!=later.prompt and not later in Legwork.open_spots(g.flags,"survey") and FileAccess.get_sha256(g.save_path)==sha and g.flags.chests==before,"last survey stone gated before first two"):return false
	denied_survey=true
	for i in range(a.spots.size()):
		var row:Dictionary=a.spots[i]
		if not await near_prompt(row.at,row.prompt,1.55):return false
		before=g.flags.chests.duplicate()
		before.append(Legwork.key("survey",i))
		if i==2:before.append(Legwork.SURVEY)
		if not await actual_action(row.prompt,Legwork.key("survey",i)):return false
		survey_order.append(i)
		var disk=Store.read(g.save_path)
		if not check(disk is Dictionary and disk.flags.chests==before and g.flags.chests==before and Legwork.count(g.flags,"survey")==i+1 and Legwork.done(g.flags,"survey")== (i==2) and Chain.city_step(g.flags)==("bells" if i==2 else "survey") and not Chain.underroot_open(g.flags),"survey ordered checkpoint persists exactly once"):return false
		if not check(not row in Legwork.open_spots(g.flags,"survey") and Legwork.prompt(g)=="","read stone no longer interactable"):return false
	city_steps.append("survey")
	return true
func bells_route()->bool:
	var a:Dictionary=Legwork.ACTIVITIES.bells
	if not await near_prompt(a.clue.at,a.clue.prompt,1.5):return false
	var before:Array=g.flags.chests.duplicate()
	var sha:=FileAccess.get_sha256(g.save_path)
	if not await actual_action(a.clue.prompt):return false
	if not check(g.flags.chests==before and FileAccess.get_sha256(g.save_path)==sha,"reading posted bell rhyme does not grant progression"):return false
	var first:Dictionary=a.spots[0]
	if not await near_prompt(first.at,first.prompt,1.55):return false
	if not await actual_action(first.prompt,Legwork.key("bells",0)):return false
	var row:Dictionary=a.spots[3]
	if not await near_prompt(row.at,row.prompt,1.55):return false
	var coins:int=g.flags.coins;var level:int=g.player.level;var xp:int=g.player.xp
	g.interact()
	var disk=Store.read(g.save_path)
	if not check(disk is Dictionary and disk.flags.chests==before and g.flags.chests==before and Legwork.count(g.flags,"bells")==0 and not Legwork.done(g.flags,"bells") and g.flags.coins==coins and g.player.level==level and g.player.xp==xp and g.hud.dialog_label.text.contains("Back to the start"),"wrong order resets bells with no reward"):return false
	if not check(await close_pages(),"wrong-order bell dialogue closes"):return false
	bell_counts.append(0)
	for i in a.order:
		row=a.spots[i]
		if not await near_prompt(row.at,row.prompt,1.55):return false
		if not await actual_action(row.prompt,Legwork.key("bells",i)):return false
		before.append(Legwork.key("bells",i))
		if i==3:before.append(Legwork.BELLS)
		disk=Store.read(g.save_path)
		if not check(disk is Dictionary and disk.flags.chests==before and g.flags.chests==before and Legwork.count(g.flags,"bells")==i+1 and Chain.city_step(g.flags)==("gatehold" if i==3 else "bells"),"correct bell state persists" ):return false
		bell_counts.append(i+1)
	city_steps.append("bells")
	return check(Legwork.done(g.flags,"bells") and bell_counts==[0,1,2,3,4],"all authored bells and night-yard objective")
func gatehold_route()->bool:
	var row:Dictionary=Legwork.ACTIVITIES.gatehold.spots[0]
	var cast_before:int=int(casts.reduce(func(a,b):return a+b,0))
	for wave in range(row.waves.size()):
		var prompt:String=row.prompt if wave==0 else "[E]  Stand ready"
		if not await near_prompt(row.at,prompt,1.45):return false
		g.interact();await process_frame
		if not check(Legwork.foes_left()==row.waves[wave].size(),"actual authored night-yard wave "+str(wave+1)):return false
		wave_sizes.append(Legwork.foes_left())
		var roster:Array=[]
		for foe in Legwork._foes:
			if foe.alive:
				var uid:int=foe.get_instance_id()
				if not check(not wave_spawn.has(uid),"new actual night-yard foe "+str(uid)):return false
				wave_spawn[uid]=foe.kind;roster.append(foe.kind)
		roster.sort()
		var expected:Array=row.waves[wave].duplicate();expected.sort()
		if not check(roster==expected,"actual authored night-yard roster "+str(wave+1)):return false
		while Legwork.foes_left()>0 and g.player.alive:
			var foe:=field_foe()
			if not check(is_instance_valid(foe) and not wave_dead.has(foe.get_instance_id()),"no revived earlier night-yard foe"):return false
			if not check(await normal_fight(foe,45000),"ordinary night-yard combat"):return false
			for member in Legwork._foes:
				if not member.alive:wave_dead[member.get_instance_id()]=member.kind
	if not await near_prompt(row.at,"[E]  Catch your breath",1.45):return false
	if not await actual_action("[E]  Catch your breath",Legwork.key("gatehold",0)):return false
	hold_casts=int(casts.reduce(func(a,b):return a+b,0))-cast_before
	city_steps.append("gatehold")
	return check(wave_sizes==[2,2,2] and wave_spawn.size()==6 and wave_dead==wave_spawn and hold_casts>0 and Legwork.foes_left()==0 and Legwork.done(g.flags,"gatehold") and Chain.city_step(g.flags)=="northwatch","three genuine waves, six unique defeats, exact flag, next Northwatch")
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
	if not check(FileAccess.get_sha256(g.save_path)==start_sha,"immutable earned Rook input SHA256"):quit(1);return
	if not check(g.load_game() and g.player.class_id==calling and g.flags.chorus and Finale.complete(g.flags) and Chain.lebellia_open(g.flags) and City.Story.count(g.flags)==3 and Petition.heard(g.flags) and Chain.city_step(g.flags)=="survey" and g.player.global_position.distance_to(City.RETURN)<.3 and Legwork.done(g.flags,"rounds") and Legwork.done(g.flags,"marks") and Rook.done(g.flags) and Legwork.count(g.flags,"survey")==0 and Legwork.count(g.flags,"bells")==0 and not Legwork.done(g.flags,"gatehold"),"genuine earned survey handoff"):quit(1);return
	var gear:Dictionary=g.flags.gear.duplicate(true);var retained:Array=g.flags.chests.duplicate();var old_quests:Dictionary=g.flags.quests.duplicate(true);var old_build:Dictionary=g.player.build().duplicate(true);var old_voices:Array=g.flags.testimonies.duplicate()
	start_choice=g.flags.sky;council_side=Hearing.spoke(g.flags);record_side=Legwork.choice(g.flags,"record")
	g.started=true;g.world.arrival.story_available=false;g.hud.close_menus();g.options.reduced_motion=true;g.apply_options()
	stage="otherbells";earned_opening=true;Engine.time_scale=3.0;deadline=Time.get_ticks_msec()+480000
	await create_timer(4.0).timeout
	var passed:=await reenter()
	if passed:passed=await survey_route()
	if passed:passed=await bells_route()
	if passed:passed=await gatehold_route()
	stop()
	if passed:
		var disk=Store.read(g.save_path)
		passed=check(disk is Dictionary and g.load_game() and g.player.class_id==calling and g.flags.gear==gear and g.flags.companion=="drizzlet" and g.flags.sky==start_choice and g.player.build()==old_build and old_quests.keys().all(func(q):return g.flags.quests.get(q,{})==old_quests[q]) and retained.all(func(key):return g.flags.chests.count(key)==1) and g.flags.testimonies==old_voices and Hearing.spoke(g.flags)==council_side and Legwork.choice(g.flags,"record")==record_side and Legwork.done(g.flags,"survey") and Legwork.done(g.flags,"bells") and Legwork.done(g.flags,"gatehold") and Chain.city_step(g.flags)=="northwatch" and not Chain.underroot_open(g.flags) and g.quest_info()[0]=="III - The Charter of Open Roads" and g.player.global_position.distance_to(City.RETURN)<.3,"durable Northwatch objective and original build, gear, choices, mainland checkpoint")
	print("CITY_SURVEY_QA_RESULT "+JSON.stringify({"calling":calling,"passed":passed and failures==0,"checks":checks,"failures":failures,"input_sha256":start_sha,"steps":city_steps,"survey_order":survey_order,"bell_counts":bell_counts,"denied_survey":denied_survey,"waves":wave_sizes,"spawned":wave_spawn.size(),"defeated":wave_dead.size(),"hold_casts":hold_casts,"council":council_side,"record_side":record_side,"choice":start_choice,"city_owed":Chain.city_step(g.flags),"objective":g.quest_info()[0],"alive":g.player.alive,"gear":g.flags.gear,"companion":g.flags.companion,"level":g.player.level,"xp":g.player.xp,"coins":g.flags.coins,"rep":g.flags.sky_rep,"visited":visited,"min_hp":min_hp}))
	Engine.time_scale=1.0;main.process_mode=Node.PROCESS_MODE_DISABLED;g.sfx.music_on=false;g.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):child.stop();child.stream=null
	await create_timer(.25).timeout;main.queue_free();await process_frame
	quit(0 if passed and failures==0 else 1)
