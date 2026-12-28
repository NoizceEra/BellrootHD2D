extends "res://tools/lebellia_earned_record_route.gd"
## Continue actual Chapter III post rounds, ordered chalk trail, meeting Rook.
const Rook := preload("res://scripts/lebellia_rook.gd")
var rounds_order:Array=[]
var marks_order:Array=[]
var denied_rook:=false
var denied_mark:=false
func premature_rook()->bool:
	if not await near_prompt(Rook.AT,"[E]  Rook, apprentice archivist",2.05):return false
	var before:Array=g.flags.chests.duplicate()
	var sha:=FileAccess.get_sha256(g.save_path)
	var level:int=g.player.level;var xp:int=g.player.xp;var coins:int=g.flags.coins
	g.interact()
	if not check(g.hud.dialog_panel.visible and g.hud.dialog_label.text.contains("Not yet.") and g.flags.chests==before and not Rook.done(g.flags) and FileAccess.get_sha256(g.save_path)==sha and g.player.level==level and g.player.xp==xp and g.flags.coins==coins,"premature Rook meeting names earlier duty without mutating save"):return false
	denied_rook=true
	return check(await close_pages(),"premature meeting closes")
func rounds_route()->bool:
	var a:Dictionary=Legwork.ACTIVITIES.rounds
	var order:Array=[2,0,1] if CALLINGS.find(calling)%2==0 else [1,2,0]
	for i in order:
		var row:Dictionary=a.spots[i]
		if not await near_prompt(row.at,row.prompt,1.55):return false
		var before:Array=g.flags.chests.duplicate()
		before.append(Legwork.key("rounds",i))
		if rounds_order.size()==2:before.append(Legwork.ROUNDS)
		if not await actual_action(row.prompt,Legwork.key("rounds",i)):return false
		rounds_order.append(i)
		var disk=Store.read(g.save_path)
		var finished:=rounds_order.size()==3
		if not check(g.flags.chests==before and disk is Dictionary and disk.flags.chests==before and Legwork.count(g.flags,"rounds")==rounds_order.size() and Legwork.done(g.flags,"rounds")==finished and Chain.city_step(g.flags)==("marks" if finished else "rounds") and not Chain.underroot_open(g.flags),"delivery persists exact state; all three open ordered chalk trail"):return false
		if not check(Legwork.prompt(g)!=row.prompt and g.nearby_prompt()!=row.prompt,"bag is not deliverable twice"):return false
	city_steps.append("rounds")
	return true
func marks_route()->bool:
	var a:Dictionary=Legwork.ACTIVITIES.marks
	var later:Dictionary=a.spots[4]
	var sha:=FileAccess.get_sha256(g.save_path)
	var before:Array=g.flags.chests.duplicate()
	if not check(await navigate(later.at,1.55) and Legwork.prompt(g)=="" and g.nearby_prompt()!=later.prompt and not later in Legwork.open_spots(g.flags,"marks") and FileAccess.get_sha256(g.save_path)==sha and g.flags.chests==before and Legwork.count(g.flags,"marks")==0,"last chalk mark cannot be used before preceding four"):return false
	denied_mark=true
	for i in range(a.spots.size()):
		var row:Dictionary=a.spots[i]
		if not await near_prompt(row.at,row.prompt,1.55):return false
		before=g.flags.chests.duplicate()
		before.append(Legwork.key("marks",i))
		if i==4:before.append(Legwork.MARKS)
		if not await actual_action(row.prompt,Legwork.key("marks",i)):return false
		marks_order.append(i)
		var disk=Store.read(g.save_path)
		if not check(g.flags.chests==before and disk is Dictionary and disk.flags.chests==before and Legwork.count(g.flags,"marks")==marks_order.size() and Legwork.done(g.flags,"marks")== (i==4) and Chain.city_step(g.flags)==("rook" if i==4 else "marks") and not Chain.underroot_open(g.flags),"each ordered chalk mark persists exactly once; only last opens Rook"):return false
		if not check(not row in Legwork.open_spots(g.flags,"marks") and Legwork.prompt(g)=="" and g.nearby_prompt()!=row.prompt,"chalk mark is no longer interactable"):return false
	city_steps.append("marks")
	return true
# The coarse navigation grid keeps a 0.15m safety margin; Rook's narrower
# repeat radius sits against the southern archive wall. Search only a local
# collision-cleared fine approach, then use ordinary analog movement.
func rook_repeat()->bool:
	await physics_frame
	var space:PhysicsDirectSpaceState3D=g.player.get_world_3d().direct_space_state
	var candidates:Array[Vector3]=[]
	for x in range(-22,23):
		for z in range(-22,23):
			var p:Vector3=Rook.AT+Vector3(x*.05,0,z*.05)
			if p.distance_to(Rook.AT)<Rook.AGAIN_RADIUS-.015 and shape_clear(p,space):
				candidates.append(p)
	candidates.sort_custom(func(a:Vector3,b:Vector3):return a.distance_to(g.player.global_position)<b.distance_to(g.player.global_position))
	var found:=false
	var old_step:=nav_step
	nav_step=.05
	for p in candidates:
		if not segment_clear(g.player.global_position,p,space):continue
		if await walk(p,true,.02) and g.player.global_position.distance_to(Rook.AT)<=Rook.AGAIN_RADIUS and g.nearby_prompt()=="[E]  Rook, apprentice archivist":
			found=true
			break
	nav_step=old_step
	print("ROOK_REPEAT actual=",g.player.global_position," distance=",g.player.global_position.distance_to(Rook.AT)," fine clear candidates=",candidates.size())
	if not check(found,"ordinary analog approach reaches narrow repeat prompt"):return false
	var old_sha:=FileAccess.get_sha256(g.save_path)
	var before:Array=g.flags.chests.duplicate()
	var level:int=g.player.level;var xp:int=g.player.xp;var coins:int=g.flags.coins
	g.interact()
	if not check(g.hud.dialog_panel.visible and g.flags.chests==before and g.flags.chests.count(Rook.DONE)==1 and FileAccess.get_sha256(g.save_path)==old_sha and g.player.level==level and g.player.xp==xp and g.flags.coins==coins,"repeat Rook narration cannot double flag or reward"):return false
	return check(await close_pages(),"repeat scene closed")
func rook_route()->bool:
	if not await near_prompt(Rook.AT,"[E]  Rook, apprentice archivist",2.05):return false
	var before:Array=g.flags.chests.duplicate()
	var sha:=FileAccess.get_sha256(g.save_path)
	if not await actual_action("[E]  Rook, apprentice archivist"):return false
	if not check(g.nearby_prompt()=="[E]  The leaf Rook is putting back" and Chain.city_step(g.flags)=="rook" and g.flags.chests==before and FileAccess.get_sha256(g.save_path)==sha,"Rook intro only opens next dialogue without early save"):return false
	if not await actual_action("[E]  The leaf Rook is putting back",Rook.DONE):return false
	var disk=Store.read(g.save_path)
	if not check(g.flags.chests==before+[Rook.DONE] and disk is Dictionary and disk.flags.chests==g.flags.chests and Rook.done(g.flags) and Chain.city_step(g.flags)=="survey" and not Chain.underroot_open(g.flags),"Rook promise durably unlocks survey, not lower road"):return false
	if not await rook_repeat():return false
	city_steps.append("rook")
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
	if not check(FileAccess.get_sha256(g.save_path)==start_sha,"immutable actual Chapter III input SHA256"):quit(1);return
	if not check(g.load_game() and g.player.class_id==calling and g.flags.chorus and Finale.complete(g.flags) and Chain.lebellia_open(g.flags) and City.Story.count(g.flags)==3 and Petition.heard(g.flags) and Chain.city_step(g.flags)=="rounds" and g.player.global_position.distance_to(City.RETURN)<.3 and Legwork.done(g.flags,"counts") and Hearing.spoke(g.flags)!="" and Ledger.stage(g.flags)=="done" and Legwork.done(g.flags,"record") and Legwork.done(g.flags,"tubes") and RatPost.done(g.flags) and Legwork.count(g.flags,"rounds")==0 and Legwork.count(g.flags,"marks")==0 and not Rook.done(g.flags),"genuine earned tunnel handoff"):quit(1);return
	var gear:Dictionary=g.flags.gear.duplicate(true);var retained:Array=g.flags.chests.duplicate();var old_quests:Dictionary=g.flags.quests.duplicate(true);var old_build:Dictionary=g.player.build().duplicate(true);var old_voices:Array=g.flags.testimonies.duplicate()
	start_choice=g.flags.sky;council_side=Hearing.spoke(g.flags);record_side=Legwork.choice(g.flags,"record")
	g.started=true;g.world.arrival.story_available=false;g.hud.close_menus();g.options.reduced_motion=true;g.apply_options()
	stage="otherbells";earned_opening=true;Engine.time_scale=3.0;deadline=Time.get_ticks_msec()+480000
	await create_timer(4.0).timeout
	var passed:=await reenter()
	if passed:passed=await premature_rook()
	if passed:passed=await rounds_route()
	if passed:passed=await marks_route()
	if passed:passed=await rook_route()
	stop()
	if passed:
		var disk=Store.read(g.save_path)
		passed=check(disk is Dictionary and g.load_game() and g.player.class_id==calling and g.flags.gear==gear and g.flags.companion=="drizzlet" and g.flags.sky==start_choice and g.player.build()==old_build and old_quests.keys().all(func(q):return g.flags.quests.get(q,{})==old_quests[q]) and retained.all(func(key):return g.flags.chests.count(key)==1) and g.flags.testimonies==old_voices and Legwork.done(g.flags,"counts") and Hearing.spoke(g.flags)==council_side and Ledger.stage(g.flags)=="done" and Legwork.done(g.flags,"record") and Legwork.choice(g.flags,"record")==record_side and Legwork.done(g.flags,"tubes") and RatPost.done(g.flags) and Legwork.done(g.flags,"rounds") and Legwork.done(g.flags,"marks") and Rook.done(g.flags) and Chain.city_step(g.flags)=="survey" and not Chain.underroot_open(g.flags) and g.quest_info()[0]=="III - The Charter of Open Roads" and g.player.global_position.distance_to(City.RETURN)<.3,"durable survey objective, original builds/choices, documented mainland checkpoint")
	print("CITY_ROOK_QA_RESULT "+JSON.stringify({"calling":calling,"passed":passed and failures==0,"checks":checks,"failures":failures,"input_sha256":start_sha,"steps":city_steps,"rounds_order":rounds_order,"marks_order":marks_order,"denied_rook":denied_rook,"denied_mark":denied_mark,"council":council_side,"record_side":record_side,"choice":start_choice,"city_owed":Chain.city_step(g.flags),"objective":g.quest_info()[0],"alive":g.player.alive,"gear":g.flags.gear,"companion":g.flags.companion,"level":g.player.level,"xp":g.player.xp,"coins":g.flags.coins,"rep":g.flags.sky_rep,"visited":visited,"min_hp":min_hp}))
	Engine.time_scale=1.0;main.process_mode=Node.PROCESS_MODE_DISABLED;g.sfx.music_on=false;g.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):child.stop();child.stream=null
	await create_timer(.25).timeout;main.queue_free();await process_frame
	quit(0 if passed and failures==0 else 1)

