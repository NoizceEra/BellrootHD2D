extends "res://tools/lebellia_earned_survey_route.gd"
## Genuine Chapter III ending and Chapter IV survey lift handoff.
## No story flag writes, player teleports, stat grants or runtime edits.
const Northwatch := preload("res://scripts/lebellia_northwatch.gd")
const Lift := preload("res://scripts/lebellia_underroot_lift.gd")
const Charter := preload("res://scripts/underroot/charter.gd")
var repeat_distances:Array=[]
var gate_locked:=false
func fine_repeat(at:Vector3,prompt:String,key:String)->bool:
	await physics_frame
	var space:PhysicsDirectSpaceState3D=g.player.get_world_3d().direct_space_state
	var candidates:Array[Vector3]=[]
	for x in range(-20,21):
		for z in range(-20,21):
			var p:=at+Vector3(x*.05,0,z*.05)
			if p.distance_to(at)<1.08 and shape_clear(p,space):
				candidates.append(p)
	candidates.sort_custom(func(a:Vector3,b:Vector3):return a.distance_to(g.player.global_position)<b.distance_to(g.player.global_position))
	var found:=false
	var old_step:=nav_step
	nav_step=.05
	for p in candidates:
		if not segment_clear(g.player.global_position,p,space):continue
		if await walk(p,true,.02) and g.player.global_position.distance_to(at)<=1.1 and g.nearby_prompt()==prompt:
			found=true
			break
	nav_step=old_step
	if not check(found,"walk into authored narrow repeat radius: "+prompt):return false
	repeat_distances.append(g.player.global_position.distance_to(at))
	var sha:=FileAccess.get_sha256(g.save_path)
	var before:Array=g.flags.chests.duplicate()
	var level:int=g.player.level;var xp:int=g.player.xp;var coins:int=g.flags.coins
	g.interact()
	if not check(g.hud.dialog_panel.visible and g.flags.chests==before and g.flags.chests.count(key)==1 and FileAccess.get_sha256(g.save_path)==sha and g.player.level==level and g.player.xp==xp and g.flags.coins==coins,"repeat narration cannot double grant "+key):return false
	return check(await close_pages(),"repeat scene closes")
func ending_route()->bool:
	if not check(await navigate(Lift.AT,1.65) and Lift.prompt(g)=="" and not g.nearby_prompt().contains("survey lift") and not Lift.available(g.flags) and not Chain.underroot_open(g.flags),"lift not interactable before actual Northwatch opening"):return false
	gate_locked=true
	if not await near_prompt(Northwatch.AT,"[E]  The Northwatch lower-road gate",1.8):return false
	var before:Array=g.flags.chests.duplicate()
	var sha:=FileAccess.get_sha256(g.save_path)
	if not await actual_action("[E]  The Northwatch lower-road gate"):return false
	if not check(g.flags.chests==before and FileAccess.get_sha256(g.save_path)==sha and Chain.city_step(g.flags)=="northwatch" and g.nearby_prompt()=="[E]  Open the lower road","Pell introduction has no early grant"):return false
	if not await actual_action("[E]  Open the lower road",Northwatch.DONE):return false
	var disk=Store.read(g.save_path)
	if not check(disk is Dictionary and disk.flags.chests==before+[Northwatch.DONE] and g.flags.chests==disk.flags.chests and Northwatch.done(g.flags) and Chain.city_step(g.flags)=="lift" and not Chain.underroot_open(g.flags),"Pell's opening persists once; next Sallow lift, route still gated"):return false
	city_steps.append("northwatch")
	if not await fine_repeat(Northwatch.AT,"[E]  Road-keeper Pell",Northwatch.DONE):return false
	if not await near_prompt(Lift.AT,"[E]  The survey lift",1.8):return false
	before=g.flags.chests.duplicate()
	sha=FileAccess.get_sha256(g.save_path)
	if not await actual_action("[E]  The survey lift"):return false
	if not check(g.flags.chests==before and FileAccess.get_sha256(g.save_path)==sha and Chain.city_step(g.flags)=="lift" and g.nearby_prompt()=="[E]  Ride the lift down","Sallow introduction gives no early descent"):return false
	if not await actual_action("[E]  Ride the lift down",Lift.DONE):return false
	disk=Store.read(g.save_path)
	if not check(disk is Dictionary and disk.flags.chests==before+[Lift.DONE] and g.flags.chests==disk.flags.chests and Lift.done(g.flags) and Chain.city_step(g.flags)=="" and Chain.underroot_open(g.flags) and Charter.state(g.flags)=="unoffered","real narrated descent persists once; city complete and charter eligible, not granted"):return false
	city_steps.append("lift")
	return await fine_repeat(Lift.AT,"[E]  Tender Sallow",Lift.DONE)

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
	if not check(FileAccess.get_sha256(g.save_path)==start_sha,"immutable earned Northwatch input SHA256"):quit(1);return
	if not check(g.load_game() and g.player.class_id==calling and g.flags.chorus and Finale.complete(g.flags) and Chain.lebellia_open(g.flags) and City.Story.count(g.flags)==3 and Petition.heard(g.flags) and Chain.city_step(g.flags)=="northwatch" and g.player.global_position.distance_to(City.RETURN)<.3 and Legwork.done(g.flags,"rounds") and Legwork.done(g.flags,"marks") and Rook.done(g.flags) and Legwork.done(g.flags,"survey") and Legwork.done(g.flags,"bells") and Legwork.done(g.flags,"gatehold") and not Northwatch.done(g.flags) and not Lift.done(g.flags) and not Chain.underroot_open(g.flags),"genuine earned Northwatch handoff"):quit(1);return
	var gear:Dictionary=g.flags.gear.duplicate(true);var retained:Array=g.flags.chests.duplicate();var old_quests:Dictionary=g.flags.quests.duplicate(true);var old_build:Dictionary=g.player.build().duplicate(true);var old_voices:Array=g.flags.testimonies.duplicate()
	start_choice=g.flags.sky;council_side=Hearing.spoke(g.flags);record_side=Legwork.choice(g.flags,"record")
	g.started=true;g.world.arrival.story_available=false;g.hud.close_menus();g.options.reduced_motion=true;g.apply_options()
	stage="otherbells";earned_opening=true;Engine.time_scale=3.0;deadline=Time.get_ticks_msec()+480000
	await create_timer(4.0).timeout
	var passed:=await reenter()
	if passed:passed=await ending_route()
	stop()
	if passed:
		var disk=Store.read(g.save_path)
		passed=check(disk is Dictionary and g.load_game() and g.player.class_id==calling and g.flags.gear==gear and g.flags.companion=="drizzlet" and g.flags.sky==start_choice and g.player.build()==old_build and old_quests.keys().all(func(q):return g.flags.quests.get(q,{})==old_quests[q]) and retained.all(func(key):return g.flags.chests.count(key)==1) and g.flags.testimonies==old_voices and Hearing.spoke(g.flags)==council_side and Legwork.choice(g.flags,"record")==record_side and Legwork.done(g.flags,"survey") and Legwork.done(g.flags,"bells") and Legwork.done(g.flags,"gatehold") and Northwatch.done(g.flags) and Lift.done(g.flags) and Chain.city_step(g.flags)=="" and Chain.underroot_open(g.flags) and Charter.state(g.flags)=="unoffered" and g.flags.chests==retained+[Northwatch.DONE,Lift.DONE] and g.player.global_position.distance_to(City.RETURN)<.3,"durable completed Lebellia and original build, gear, choices, mainland checkpoint")
	print("CITY_NORTHWATCH_QA_RESULT "+JSON.stringify({"calling":calling,"passed":passed and failures==0,"checks":checks,"failures":failures,"input_sha256":start_sha,"steps":city_steps,"gated_lift":gate_locked,"repeat_distances":repeat_distances,"underroot_open":Chain.underroot_open(g.flags),"charter":Charter.state(g.flags),"council":council_side,"record_side":record_side,"choice":start_choice,"city_owed":Chain.city_step(g.flags),"objective":g.quest_info()[0],"alive":g.player.alive,"gear":g.flags.gear,"companion":g.flags.companion,"level":g.player.level,"xp":g.player.xp,"coins":g.flags.coins,"rep":g.flags.sky_rep,"visited":visited,"min_hp":min_hp}))
	Engine.time_scale=1.0;main.process_mode=Node.PROCESS_MODE_DISABLED;g.sfx.music_on=false;g.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):child.stop();child.stream=null
	await create_timer(.25).timeout;main.queue_free();await process_frame
	quit(0 if passed and failures==0 else 1)
