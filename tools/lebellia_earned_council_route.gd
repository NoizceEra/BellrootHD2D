extends "res://tools/lebellia_earned_entry_route.gd"
## Actual Chapter III continuation from separately hash-pinned earned city entry.
const Hearing := preload("res://scripts/lebellia_hearing.gd")
const Ledger := preload("res://scripts/lebellia_ledger.gd")
var count_receipts:Array=[]
var council_side:=""
var blocked_hearing:=false
func reenter()->bool:
	var capsule:=CapsuleShape3D.new()
	capsule.radius=.38;capsule.height=1.1;query.shape=capsule
	query.collision_mask=g.player.collision_mask;query.exclude=[g.player.get_rid()]
	query.collide_with_areas=false;query.collide_with_bodies=true
	if not check(await safe_to_travel() and g.nearby_prompt()=="[E]  Lebellia wayfarer gate","documented mainland checkpoint has actual wayfarer gate prompt"):return false
	var coins:int=g.flags.coins
	g.interact()
	if not check(City.holds(g.player.global_position) and g.player.global_position.distance_to(City.ARRIVAL)<.2 and g.world.region_stream.live.has("lebellia") and g.flags.coins==coins,"ordinary free gate re-enters streamed capital"):return false
	for i in range(30):await process_frame
	if not check(not g.world.arrival.locked() and g.flags.discovered_regions.count(City.NAME)==1 and g.flags.get("lebellia_intro_seen")==true,"repeat arrival does not replay film or duplicate discovery"):return false
	city_steps.append("reentry")
	await grid_box("city",Rect2i(720,-112,249,224))
	return true
func denied_hearing(at:Vector3)->bool:
	if not await near_prompt(at,"[E]  The council hearing",1.9):return false
	var before:Array=g.flags.chests.duplicate()
	var sha:=FileAccess.get_sha256(g.save_path)
	var coins:int=g.flags.coins;var xp:int=g.player.xp
	g.interact()
	if not check(g.hud.dialog_panel.visible and g.hud.dialog_label.text.contains("Before the hearing") and g.flags.chests==before and Hearing.spoke(g.flags)=="" and FileAccess.get_sha256(g.save_path)==sha and g.flags.coins==coins and g.player.xp==xp,"premature actual hearing explains counts and cannot progress"):return false
	blocked_hearing=true
	return check(await close_pages(),"premature hearing closes")
func count_route()->bool:
	var a:Dictionary=Legwork.ACTIVITIES.counts
	# The notices are unordered: exercise two authored orders using normal walk.
	var order:Array=[2,0,1] if CALLINGS.find(calling)%2==0 else [1,2,0]
	var before_hearing:Vector3=Hearing.ONE_AT if council_side=="one" else Hearing.MANY_AT
	if not await denied_hearing(before_hearing):return false
	for i in order:
		var row:Dictionary=a.spots[i]
		if not await near_prompt(row.at,row.prompt,1.55):return false
		if not await actual_action(row.prompt,Legwork.key("counts",i)):return false
		count_receipts.append(i)
		if not check(Legwork.count(g.flags,"counts")==count_receipts.size() and Legwork.done(g.flags,"counts")== (count_receipts.size()==3) and Chain.city_step(g.flags)==("hearing" if count_receipts.size()==3 else "counts") and not Chain.underroot_open(g.flags),"actual road count saves and only third opens hearing"):return false
		if not check(Legwork.prompt(g)!=row.prompt and g.nearby_prompt()!=row.prompt,"counted notice cannot be earned twice"):return false
	city_steps.append("counts")
	return true
func hearing_route()->bool:
	var at:Vector3=Hearing.ONE_AT if council_side=="one" else Hearing.MANY_AT
	var key:String=Hearing.SPOKE_ONE if council_side=="one" else Hearing.SPOKE_MANY
	var other:String=Hearing.SPOKE_MANY if council_side=="one" else Hearing.SPOKE_ONE
	if not await near_prompt(at,"[E]  The council hearing",1.9):return false
	if not check(Hearing.evidence(g.flags).size()>=4,"hearing evidence comes from real prior crossings"):return false
	if not await actual_action("[E]  The council hearing"):return false
	var prompt:String="[E]  Speak for one calendar" if council_side=="one" else "[E]  Speak for many calendars"
	if not await actual_action(prompt,key):return false
	if not check(Hearing.spoke(g.flags)==council_side and not other in g.flags.chests and Chain.city_step(g.flags)=="ledger" and not Chain.underroot_open(g.flags),"actual chosen hearing keeps charter open and leads to ledger"):return false
	if not await repeat_event(at,"[E]  The hearing record",key):return false
	city_steps.append("hearing")
	return true
func ledger_route()->bool:
	if not await near_prompt(Ledger.AT,"[E]  Archivist Luma's ledger",1.9):return false
	if not await actual_action("[E]  Archivist Luma's ledger"):return false
	if not await actual_action("[E]  Look where Luma points",Ledger.LEAF_READ):return false
	if not check(Chain.city_step(g.flags)=="letter" and not Chain.underroot_open(g.flags),"earned Sedge survey leaf opens Wren letter"):return false
	city_steps.append("ledger")
	if not await actual_action("[E]  A letter from Wren",Ledger.LETTER_READ):return false
	if not check(Chain.city_step(g.flags)=="record" and not Chain.underroot_open(g.flags),"real Wren letter opens archive record task, lower road remains locked"):return false
	if not await repeat_event(Ledger.AT,"[E]  Sedge's ledger leaf",Ledger.LEAF_READ):return false
	city_steps.append("letter")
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
	if not check(g.load_game() and g.player.class_id==calling and g.flags.chorus and Finale.complete(g.flags) and Chain.lebellia_open(g.flags) and City.Story.count(g.flags)==3 and Petition.heard(g.flags) and Chain.city_step(g.flags)=="counts" and g.player.global_position.distance_to(City.RETURN)<.3 and Legwork.count(g.flags,"counts")==0 and Hearing.spoke(g.flags)=="","genuine earned city entry handoff"):quit(1);return
	var gear:Dictionary=g.flags.gear.duplicate(true);var retained:Array=g.flags.chests.duplicate();var old_quests:Dictionary=g.flags.quests.duplicate(true);var old_build:Dictionary=g.player.build().duplicate(true);var old_voices:Array=g.flags.testimonies.duplicate()
	start_choice=g.flags.sky
	council_side="one" if CALLINGS.find(calling)%2==0 else "many"
	g.started=true;g.world.arrival.story_available=false;g.hud.close_menus();g.options.reduced_motion=true;g.apply_options()
	stage="otherbells";earned_opening=true;Engine.time_scale=3.0;deadline=Time.get_ticks_msec()+480000
	await create_timer(4.0).timeout
	var passed:=await reenter()
	if passed:passed=await count_route()
	if passed:passed=await hearing_route()
	if passed:passed=await ledger_route()
	stop()
	if passed:
		var disk=Store.read(g.save_path)
		passed=check(disk is Dictionary and g.load_game() and g.player.class_id==calling and g.flags.gear==gear and g.flags.companion=="drizzlet" and g.flags.sky==start_choice and g.player.build()==old_build and old_quests.keys().all(func(q):return g.flags.quests.get(q,{})==old_quests[q]) and retained.all(func(key):return g.flags.chests.count(key)==1) and g.flags.testimonies==old_voices and Legwork.done(g.flags,"counts") and Hearing.spoke(g.flags)==council_side and Ledger.stage(g.flags)=="done" and Chain.city_step(g.flags)=="record" and not Chain.underroot_open(g.flags) and g.quest_info()[0]=="III - The Charter of Open Roads" and g.player.global_position.distance_to(City.RETURN)<.3,"durable chapter III record objective, original builds/choices, documented mainland checkpoint")
	print("CITY_COUNCIL_QA_RESULT "+JSON.stringify({"calling":calling,"passed":passed and failures==0,"checks":checks,"failures":failures,"input_sha256":start_sha,"steps":city_steps,"count_order":count_receipts,"blocked_hearing":blocked_hearing,"council":council_side,"choice":start_choice,"city_owed":Chain.city_step(g.flags),"objective":g.quest_info()[0],"alive":g.player.alive,"gear":g.flags.gear,"companion":g.flags.companion,"level":g.player.level,"xp":g.player.xp,"coins":g.flags.coins,"rep":g.flags.sky_rep,"visited":visited,"min_hp":min_hp}))
	Engine.time_scale=1.0;main.process_mode=Node.PROCESS_MODE_DISABLED;g.sfx.music_on=false;g.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):child.stop();child.stream=null
	await create_timer(.25).timeout;main.queue_free();await process_frame
	quit(0 if passed and failures==0 else 1)
