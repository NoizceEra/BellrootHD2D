extends "res://tools/cloudgrove_earned_final_route.gd"
## Actual chapter III entry, first charter testimony gates, Talla petition.
const City := preload("res://scripts/lebellia.gd")
const Petition := preload("res://scripts/lebellia_petition.gd")
var city_steps:Array=[]
var voice_counts:Array=[]
var arrival_seen:=false
func shape_clear(at:Vector3,space:PhysicsDirectSpaceState3D)->bool:
	if map_mode=="city" and not City.holds(at):return false
	return super.shape_clear(at,space)
func passage()->bool:
	var capsule:=CapsuleShape3D.new()
	capsule.radius=.38;capsule.height=1.1;query.shape=capsule
	query.collision_mask=g.player.collision_mask;query.exclude=[g.player.get_rid()]
	query.collide_with_areas=false;query.collide_with_bodies=true
	await cloud_grid()
	if not await talk_npc("gale"):return false
	if not check(await safe_to_travel() and Chain.lebellia_open(g.flags),"ordinary Gale free charter gate"):return false
	var coins:int=g.flags.coins;var level:int=g.player.level;var xp:int=g.player.xp
	if not check(click_button("Travel") and g.hud.windows.mode=="travel","actual Gale travel panel"):return false
	if not check(click_button("Lebellia charter passage • Free"),"actual charter passage button"):return false
	if not check(City.holds(g.player.global_position) and g.player.global_position.distance_to(City.ARRIVAL)<.2 and g.world.region_stream.live.has("lebellia") and g.flags.coins==coins and g.player.level==level and g.player.xp==xp,"actual free charter passage arrives in streamed capital"):return false
	city_steps.append("passage")
	# Allow real capital arrival film; headless has an authored automatic fallback.
	var until:=mini(deadline,Time.get_ticks_msec()+40000)
	while not g.world.arrival.locked() and Time.get_ticks_msec()<until:await process_frame
	if not check(g.world.arrival.locked() and g.world.arrival.mode=="capital" and g.input_locked(),"actual capital arrival presentation"):return false
	while g.world.arrival.locked() and Time.get_ticks_msec()<until:await process_frame
	for i in range(30):await process_frame
	var disk=Store.read(g.save_path)
	if not check(not g.world.arrival.locked() and g.flags.get("lebellia_intro_seen")==true and g.flags.discovered_regions.count(City.NAME)==1 and disk is Dictionary and disk.flags.get("lebellia_intro_seen")==true and disk.flags.discovered_regions.count(City.NAME)==1,"natural capital film completion and durable discovery"):return false
	arrival_seen=true
	city_steps.append("arrival")
	await grid_box("city",Rect2i(720,-112,249,224))
	return true
func voice(id:String)->bool:
	var row:Dictionary=City.npc(id)
	var at:=City.at(float(row.x),float(row.z))
	var prompt:="[E]  "+str(row.name)+" - "+str(row.role)
	var key:String=City.Story.VOICES[id];var coins:int=g.flags.coins;var level:int=g.player.level;var xp:int=g.player.xp;var previous:Array=g.flags.testimonies.duplicate()
	if not check(await navigate(at,2.2),"actual collision route "+prompt):return false
	print("VOICE_DIAG actual=",g.nearby_prompt()," city=",City.prompt(g)," locked=",g.input_locked()," near=",City.nearby(g.player.global_position)," pos=",g.player.global_position)
	if not check(City.nearby(g.player.global_position)==id and not City.prompt(g).is_empty() and g.nearby_prompt()==City.prompt(g),"actual event prompt "+prompt):return false
	g.interact()
	var disk=Store.read(g.save_path)
	if not check(g.hud.windows.visible and g.hud.windows.mode=="lebellia" and g.flags.testimonies==previous+[key] and disk is Dictionary and disk.flags.testimonies==g.flags.testimonies and g.flags.coins==coins and g.player.level==level and g.player.xp==xp,"actual charter voice persisted once "+id):return false
	voice_counts.append(City.Story.count(g.flags))
	if not check(click_button("Close") and not g.hud.windows.visible,"actual civic panel closes"):return false
	var sha:=FileAccess.get_sha256(g.save_path)
	g.interact()
	if not check(g.hud.windows.visible and g.flags.testimonies.count(key)==1 and FileAccess.get_sha256(g.save_path)==sha and g.flags.coins==coins and g.player.level==level and g.player.xp==xp,"repeat charter voice grants nothing "+id):return false
	if not check(click_button("Close"),"repeat civic panel closes"):return false
	city_steps.append(id)
	return true
func testimony_route()->bool:
	# The city objective must remain locked through only two recorded voices.
	for id in ["guide","crown","archive"]:
		if not await voice(id):return false
		if not check(Chain.city_step(g.flags)==("petition" if id=="archive" else "testimonies") and not Chain.underroot_open(g.flags),"correct next charter gate after "+id):return false
	if not check(voice_counts==[1,2,3],"three unique charter testimonies"):return false
	if not await near_prompt(Petition.AT,"[E]  Steward Talla's petition desk",1.65):return false
	if not await actual_action("[E]  Steward Talla's petition desk"):return false
	if not await actual_action("[E]  Witness Talla's petition",Petition.HEARD):return false
	if not await repeat_event(Petition.AT,"[E]  The petition desk",Petition.HEARD):return false
	city_steps.append("petition")
	return check(Chain.city_step(g.flags)=="counts" and not Chain.underroot_open(g.flags),"actual petition opens counts, lower road still locked")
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
	if not check(FileAccess.get_sha256(g.save_path)==start_sha,"immutable actual Chapter II input SHA256"):quit(1);return
	if not check(g.load_game() and g.player.class_id==calling and g.flags.chorus and Finale.complete(g.flags) and Chain.cloud_step(g.flags)=="" and Chain.lebellia_open(g.flags) and not Chain.past_lebellia(g.flags) and Chain.city_step(g.flags)=="testimonies" and g.player.global_position.distance_to(Seal.WAYFINDER_AT)<2.0,"genuine earned Chapter II handoff"):quit(1);return
	var gear:Dictionary=g.flags.gear.duplicate(true);var retained:Array=g.flags.chests.duplicate();var old_quests:Dictionary=g.flags.quests.duplicate(true);var old_build:Dictionary=g.player.build().duplicate(true);var old_voices:Array=g.flags.testimonies.duplicate()
	start_choice=g.flags.sky
	g.started=true;g.world.arrival.story_available=false;g.hud.close_menus();g.options.reduced_motion=true;g.apply_options()
	stage="otherbells";earned_opening=true;Engine.time_scale=3.0;deadline=Time.get_ticks_msec()+480000
	await create_timer(4.0).timeout
	var passed:=await passage()
	if passed:passed=await testimony_route()
	stop()
	if passed:
		var disk=Store.read(g.save_path)
		passed=check(disk is Dictionary and g.load_game() and g.player.class_id==calling and g.flags.gear==gear and g.flags.companion=="drizzlet" and g.flags.sky==start_choice and g.player.build()==old_build and old_quests.keys().all(func(q):return g.flags.quests.get(q,{})==old_quests[q]) and retained.all(func(key):return g.flags.chests.count(key)==1) and old_voices.all(func(key):return g.flags.testimonies.count(key)==1) and City.Story.count(g.flags)==3 and Petition.heard(g.flags) and Chain.city_step(g.flags)=="counts" and not Chain.underroot_open(g.flags) and g.quest_info()[0]=="III - The Charter of Open Roads" and g.player.global_position.distance_to(City.RETURN)<.3 and int(g.flags.dungeons.undercroft)==1,"durable chapter III counts, documented mainland checkpoint, original build/gear/Drizzlet/quests/choices")
	print("CITY_EARNED_QA_RESULT "+JSON.stringify({"calling":calling,"passed":passed and failures==0,"checks":checks,"failures":failures,"input_sha256":start_sha,"steps":city_steps,"voice_counts":voice_counts,"arrival":arrival_seen,"choice":start_choice,"city_owed":Chain.city_step(g.flags),"objective":g.quest_info()[0],"alive":g.player.alive,"gear":g.flags.gear,"companion":g.flags.companion,"level":g.player.level,"xp":g.player.xp,"coins":g.flags.coins,"rep":g.flags.sky_rep,"visited":visited,"min_hp":min_hp}))
	Engine.time_scale=1.0;main.process_mode=Node.PROCESS_MODE_DISABLED;g.sfx.music_on=false;g.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):child.stop();child.stream=null
	await create_timer(.25).timeout;main.queue_free();await process_frame
	quit(0 if passed and failures==0 else 1)
