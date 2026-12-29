extends "res://tools/lebellia_earned_council_route.gd"
## Earned Chapter III record, reversible post tubes, then Wicket's actual tunnel.
const RatPost := preload("res://scripts/lebellia_rat_post.gd")
var record_order:Array=[]
var record_side:=""
var valve_order:Array=[]
var valve_states:Array=[]
var blocked_tunnels:=false
func deny_tunnel()->bool:
	if not await near_prompt(RatPost.AT,"[E]  The rat post tunnels",1.9):return false
	var before:Array=g.flags.chests.duplicate()
	var sha:=FileAccess.get_sha256(g.save_path)
	var coins:int=g.flags.coins;var xp:int=g.player.xp
	g.interact()
	if not check(g.hud.dialog_panel.visible and g.hud.dialog_label.text.contains("Not yet.") and g.flags.chests==before and not RatPost.done(g.flags) and FileAccess.get_sha256(g.save_path)==sha and g.flags.coins==coins and g.player.xp==xp,"premature Wicket interaction names record first and changes nothing"):return false
	blocked_tunnels=true
	return check(await close_pages(),"premature tunnel scene closes")
func record_route()->bool:
	if not await deny_tunnel():return false
	var a:Dictionary=Legwork.ACTIVITIES.record
	var order:Array=[1,0,2] if CALLINGS.find(calling)%2==0 else [2,1,0]
	for i in order:
		var row:Dictionary=a.spots[i]
		if not await near_prompt(row.at,row.prompt,1.55):return false
		if not await actual_action(row.prompt,Legwork.key("record",i)):return false
		record_order.append(i)
		if not check(Legwork.count(g.flags,"record")==record_order.size() and Legwork.deciding(g.flags,"record")== (record_order.size()==3) and not Legwork.done(g.flags,"record") and Chain.city_step(g.flags)=="record","witness saved exactly; choice only after third"):return false
		if not check(Legwork.prompt(g)!=row.prompt and g.nearby_prompt()!=row.prompt,"record witness cannot be counted twice"):return false
	var chosen:Dictionary=a.choices[0] if record_side=="both" else a.choices[1]
	var key:String=Legwork.RECORD+"_"+record_side
	if not await near_prompt(chosen.at,chosen.prompt,1.55):return false
	if not await actual_action(chosen.prompt,key):return false
	if not check(Legwork.choice(g.flags,"record")==record_side and Legwork.done(g.flags,"record") and Chain.city_step(g.flags)=="tubes" and not Chain.underroot_open(g.flags),"chosen filing alone advances to tubes"):return false
	var opposite:Dictionary=a.choices[1] if record_side=="both" else a.choices[0]
	if not check(await navigate(opposite.at,1.55) and g.nearby_prompt()!=opposite.prompt and Legwork.prompt(g)!=opposite.prompt,"other record choice cannot overwrite filed record"):return false
	city_steps.append("record")
	return true
func tubes_route()->bool:
	var a:Dictionary=Legwork.ACTIVITIES.tubes
	if not await near_prompt(a.clue.at,a.clue.prompt,1.55):return false
	var sha:=FileAccess.get_sha256(g.save_path)
	if not await actual_action(a.clue.prompt):return false
	if not check(FileAccess.get_sha256(g.save_path)==sha and Legwork.count(g.flags,"tubes")==0,"chalk clue grants no valve state or reward"):return false
	# Try the same non-solution valve twice, then solve in two alternate orders.
	var order:Array=[1,1,0,2,4] if CALLINGS.find(calling)%2==0 else [3,3,4,2,0]
	var lit:Array=[]
	for i in order:
		var row:Dictionary=a.spots[i]
		if not await near_prompt(row.at,row.prompt,1.55):return false
		var before:Array=g.flags.chests.duplicate()
		var expected:Array=before.duplicate()
		var level:int=g.player.level;var xp:int=g.player.xp;var coins:int=g.flags.coins
		for j in a.flips[i]:
			var key:String=Legwork.key("tubes",j)
			if key in expected:expected.erase(key);lit.erase(j)
			else:expected.append(key);lit.append(j)
		var solved:=lit.size()==5
		if solved:expected.append(Legwork.TUBES)
		g.interact()
		var disk=Store.read(g.save_path)
		if not check(g.flags.chests==expected and disk is Dictionary and disk.flags.chests==expected and Legwork.count(g.flags,"tubes")==lit.size() and Legwork.done(g.flags,"tubes")==solved and g.player.level==level and g.player.xp==xp and g.flags.coins==coins,"actual valve persisted exact reversible flips "+str(i)):return false
		valve_order.append(i);valve_states.append(lit.duplicate())
		if not check(Chain.city_step(g.flags)==("tunnels" if solved else "tubes") and not Chain.underroot_open(g.flags),"only five flowing tubes open tunnel objective"):return false
		if not check(await close_pages(),"valve narration safely closed"):return false
	if not check(valve_states[1].is_empty() and Legwork.done(g.flags,"tubes") and Legwork.count(g.flags,"tubes")==5,"wrong turn is reversible; all five solved"):return false
	city_steps.append("tubes")
	return true
func tunnel_route()->bool:
	if not await near_prompt(RatPost.AT,"[E]  The rat post tunnels",1.9):return false
	if not await actual_action("[E]  The rat post tunnels"):return false
	if not check(g.nearby_prompt()=="[E]  The tray with no senders" and Chain.city_step(g.flags)=="tunnels","Wicket first meeting opens warm wax tray, not completed yet"):return false
	if not await actual_action("[E]  The tray with no senders",RatPost.DONE):return false
	if not check(RatPost.done(g.flags) and Chain.city_step(g.flags)=="rounds" and not Chain.underroot_open(g.flags),"seal found opens rounds, lower road remains locked"):return false
	if not await repeat_event(RatPost.AT,"[E]  Post-runner Wicket",RatPost.DONE):return false
	city_steps.append("tunnels")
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
	if not check(g.load_game() and g.player.class_id==calling and g.flags.chorus and Finale.complete(g.flags) and Chain.lebellia_open(g.flags) and City.Story.count(g.flags)==3 and Petition.heard(g.flags) and Chain.city_step(g.flags)=="record" and g.player.global_position.distance_to(City.RETURN)<.3 and Legwork.done(g.flags,"counts") and Hearing.spoke(g.flags)!="" and Ledger.stage(g.flags)=="done" and not Legwork.done(g.flags,"record") and Legwork.count(g.flags,"record")==0 and Legwork.count(g.flags,"tubes")==0 and not RatPost.done(g.flags),"genuine earned council handoff"):quit(1);return
	var gear:Dictionary=g.flags.gear.duplicate(true);var retained:Array=g.flags.chests.duplicate();var old_quests:Dictionary=g.flags.quests.duplicate(true);var old_build:Dictionary=g.player.build().duplicate(true);var old_voices:Array=g.flags.testimonies.duplicate()
	start_choice=g.flags.sky
	council_side=Hearing.spoke(g.flags)
	record_side="both" if CALLINGS.find(calling)%2==0 else "blank"
	g.started=true;g.world.arrival.story_available=false;g.hud.close_menus();g.options.reduced_motion=true;g.apply_options()
	stage="otherbells";earned_opening=true;Engine.time_scale=3.0;deadline=Time.get_ticks_msec()+480000
	await create_timer(4.0).timeout
	var passed:=await reenter()
	if passed:passed=await record_route()
	if passed:passed=await tubes_route()
	if passed:passed=await tunnel_route()
	stop()
	if passed:
		var disk=Store.read(g.save_path)
		passed=check(disk is Dictionary and g.load_game() and g.player.class_id==calling and g.flags.gear==gear and g.flags.companion=="drizzlet" and g.flags.sky==start_choice and g.player.build()==old_build and old_quests.keys().all(func(q):return g.flags.quests.get(q,{})==old_quests[q]) and retained.all(func(key):return g.flags.chests.count(key)==1) and g.flags.testimonies==old_voices and Legwork.done(g.flags,"counts") and Hearing.spoke(g.flags)==council_side and Ledger.stage(g.flags)=="done" and Legwork.done(g.flags,"record") and Legwork.choice(g.flags,"record")==record_side and Legwork.done(g.flags,"tubes") and RatPost.done(g.flags) and Chain.city_step(g.flags)=="rounds" and not Chain.underroot_open(g.flags) and g.quest_info()[0]=="III - The Charter of Open Roads" and g.player.global_position.distance_to(City.RETURN)<.3,"durable chapter III rounds objective, original builds/choices, documented mainland checkpoint")
	print("CITY_RECORD_QA_RESULT "+JSON.stringify({"calling":calling,"passed":passed and failures==0,"checks":checks,"failures":failures,"input_sha256":start_sha,"steps":city_steps,"record_order":record_order,"record_side":record_side,"valve_order":valve_order,"valve_states":valve_states,"blocked_tunnels":blocked_tunnels,"council":council_side,"choice":start_choice,"city_owed":Chain.city_step(g.flags),"objective":g.quest_info()[0],"alive":g.player.alive,"gear":g.flags.gear,"companion":g.flags.companion,"level":g.player.level,"xp":g.player.xp,"coins":g.flags.coins,"rep":g.flags.sky_rep,"visited":visited,"min_hp":min_hp}))
	Engine.time_scale=1.0;main.process_mode=Node.PROCESS_MODE_DISABLED;g.sfx.music_on=false;g.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):child.stop();child.stream=null
	await create_timer(.25).timeout;main.queue_free();await process_frame
	quit(0 if passed and failures==0 else 1)
