extends "res://tools/willowmere_earned_turtle_route.gd"
## Native earned Cloudgrove entry and Post Road. Read-only route query and
## actual town UI, discovery, cinematic and story proximity actions.
const Cloud := preload("res://scripts/cloudgrove.gd")
const Post := preload("res://scripts/cloudgrove_post_road.gd")
const CLOUD_GRID := Rect2i(14,-366,170,72)
var cloud_steps:Array=[]
var fare:=0
var listener_line:=""
var earned_coins:=0
func shape_clear(at:Vector3,space:PhysicsDirectSpaceState3D)->bool:
	if map_mode=="cloud" and not Cloud.walkable(at.x,at.z):return false
	return super.shape_clear(at,space)
func build_cloud()->void:
	map_mode="cloud"
	# Keep an expanded collision capsule and walkability map; actual bridge
	# rail collisions remain authoritative during ordinary movement.
	grid.region=CLOUD_GRID;grid.cell_size=Vector2(.5,.5);grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_NEVER;grid.update()
	await physics_frame
	var space:PhysicsDirectSpaceState3D=g.player.get_world_3d().direct_space_state
	var blocked:=0
	for z in range(grid.region.position.y,grid.region.end.y):
		for x in range(grid.region.position.x,grid.region.end.x):
			var id:=Vector2i(x,z)
			if not shape_clear(at_cell(id),space):grid.set_point_solid(id,true);blocked+=1
	print("GRID actual Cloudgrove cells=",grid.region.size.x*grid.region.size.y," blocked=",blocked)
func click_button(label:String)->bool:
	for b in g.hud.windows.find_children("*","Button",true,false):
		if b.text==label and b.is_visible_in_tree() and not b.disabled:
			b.pressed.emit();return true
	return false
func pod()->bool:
	if not check(await navigate(Items.NPCS.hopper.at,.75) and g.town.nearby()=="hopper","actual Skipper Lotte proximity"):return false
	if not check(await safe_to_travel() and Chain.cloudgrove_open(g.flags) and g.player.level>=Cloud.LEVEL and g.flags.coins>=Cloud.FEE,"earned fare and gate"):return false
	var before:int=g.flags.coins;var level:int=g.player.level;var xp:int=g.player.xp
	var chests:Array=g.flags.chests.duplicate()
	g.interact()
	if not check(g.hud.windows.visible and g.hud.windows.mode=="talk" and g.hud.windows.npc=="hopper","actual Lotte talk panel"):return false
	if not check(chests.all(func(key):return g.flags.chests.count(key)==1) and g.flags.chests.all(func(key):return key in chests or key in ["morning_hopper","morning_again_hopper"]),"Lotte actual greeting retains all previous story keys"):return false
	chests=g.flags.chests.duplicate()
	if not check(click_button("Travel") and g.hud.windows.mode=="travel","actual Travel selection"):return false
	if not check(click_button("Seed-pod to Cloudgrove  -  %d"%Cloud.FEE),"actual seed-pod fare button"):return false
	fare=before-int(g.flags.coins)
	var disk=Store.read(g.save_path)
	print("POD_DIAG fare=",fare," lv=",g.player.level,"/",level," xp=",g.player.xp,"/",xp," chests_equal=",g.flags.chests==chests," pos=",g.player.global_position," live=",g.world.region_stream.live.keys()," disk=",disk is Dictionary," coins=",disk.flags.coins if disk is Dictionary else -1," intro=",disk.flags.get("cloudgrove_intro_seen") if disk is Dictionary else null)
	if not check(fare==Cloud.FEE and g.player.level==level and g.player.xp==xp and g.flags.chests==chests and g.player.global_position.distance_to(Cloud.landing())<.15 and g.world.region_stream.live.has("cloudgrove") and disk is Dictionary and int(disk.flags.coins)==before-Cloud.FEE and disk.flags.get("cloudgrove_intro_seen")==false,"actual paid pod arrival and unfinished tour checkpoint"):return false
	cloud_steps.append("pod")
	# Let the full authored tour run naturally; no forced finish or intro flag.
	var until:=mini(deadline,Time.get_ticks_msec()+25000)
	while not g.world.arrival.locked() and Time.get_ticks_msec()<until:await process_frame
	if not check(g.world.arrival.locked() and g.world.arrival.active_town==Cloud.NAME and g.input_locked(),"first actual Cloudgrove tour opens"):return false
	while g.world.arrival.locked() and Time.get_ticks_msec()<until:await process_frame
	for i in range(30):await process_frame
	disk=Store.read(g.save_path)
	if not check(not g.world.arrival.locked() and g.flags.get("cloudgrove_intro_seen")==true and g.flags.discovered_regions.count(Cloud.NAME)==1 and g.player.global_position.distance_to(Cloud.landing())<.15 and disk is Dictionary and disk.flags.get("cloudgrove_intro_seen")==true and disk.flags.discovered_regions.count(Cloud.NAME)==1 and g.flags.coins==before-Cloud.FEE,"natural tour completion and durable unique region discovery"):return false
	cloud_steps.append("tour")
	return true
func cable_route()->bool:
	await build_cloud()
	if not await near_prompt(Post.PYLON_AT,"[E]  The stuck skyway",1.5):return false
	if not await actual_action("[E]  The stuck skyway"):return false
	cloud_steps.append("overview")
	if not await near_prompt(Post.NETTER_AT,"[E]  The net crew",1.25):return false
	if not await actual_action("[E]  The net crew",Post.NETTERS):return false
	if not check(Post.crews_heard(g.flags)==1 and Post.step(g.flags)=="crews","first crew evidence alone does not open listen"):return false
	cloud_steps.append("netter")
	if not await near_prompt(Post.RIGGER_AT,"[E]  The winch crew",1.25):return false
	if not await actual_action("[E]  The winch crew",Post.RIGGERS):return false
	if not check(Post.crews_heard(g.flags)==2 and Post.step(g.flags)=="listen","two crews open actual Quillan listen"):return false
	cloud_steps.append("rigger")
	if not await near_prompt(Post.PYLON_AT,"[E]  Listen at the cable",1.5):return false
	if not check(Post.listener(g.flags)=="drizzlet","earned original Drizzlet is cable listener"):return false
	var coins:int=g.flags.coins;var xp:int=g.player.xp;var level:int=g.player.level
	g.interact()
	var disk=Store.read(g.save_path)
	listener_line=g.hud.dialog_label.text
	if not check(g.hud.dialog_panel.visible and listener_line==Post.listen_line(g.flags,g.chorling_name("drizzlet")) and listener_line.contains("licks a drop off the cable") and disk is Dictionary and disk.flags.chests.count(Post.LISTENED)==1 and g.flags.chests.count(Post.LISTENED)==1 and g.flags.coins==coins and g.player.xp==xp and g.player.level==level,"actual Drizzlet cable dialogue, no reward, durable listen"):return false
	if not check(await close_pages() and Post.step(g.flags)=="gather","actual listen closes then crews can gather"):return false
	cloud_steps.append("listen")
	if not await actual_action("[E]  Call both crews",Post.DELIVERED):return false
	disk=Store.read(g.save_path)
	if not check(Post.complete(g.flags) and g.flags.chests.count(Post.SKYWAY)==1 and disk is Dictionary and disk.flags.chests.count(Post.SKYWAY)==1 and Chain.cloud_step(g.flags)=="choice" and g.quest_info()[0]=="II - The Owls' Post","post and legacy key each once; next earned choice quests"):return false
	cloud_steps.append("delivered")
	if not await repeat_event(Post.PYLON_AT,"[E]  The post car",Post.DELIVERED):return false
	cloud_steps.append("repeat")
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
	if not check(FileAccess.get_sha256(g.save_path)==start_sha,"immutable actual Turtle input SHA256"):quit(1);return
	if not check(g.load_game() and g.player.class_id==calling and g.flags.chorus and Finale.complete(g.flags) and Chain.willow_step(g.flags)=="" and Chain.cloud_step(g.flags)=="post" and g.flags.chests.count(Chain.SENT)==1 and Cloud.NAME not in g.flags.discovered_regions and not g.flags.get("cloudgrove_intro_seen",false) and g.player.global_position.distance_to(Willow.return_spot())<.15,"genuine earned mainland Owls' Post checkpoint"):quit(1);return
	var gear:Dictionary=g.flags.gear.duplicate(true);var coins:int=g.flags.coins;var level:int=g.player.level;var xp:int=g.player.xp
	var retained:Array=g.flags.chests.duplicate()
	g.started=true
	g.world.arrival.story_available=false;g.hud.close_menus();g.options.reduced_motion=true;g.apply_options()
	stage="otherbells";earned_opening=true;Engine.time_scale=3.0;deadline=Time.get_ticks_msec()+400000
	await build_grid()
	# Let arrival overlays settle naturally on mainland before movement.
	await create_timer(4.0).timeout
	var passed:=await pod()
	if passed:passed=await cable_route()
	stop()
	if passed:
		var saved_pos:Vector3=g.player.global_position
		var disk=Store.read(g.save_path)
		passed=check(disk is Dictionary and int(disk.flags.coins)==coins-Cloud.FEE and g.load_game() and g.player.class_id==calling and g.flags.gear==gear and g.flags.companion=="drizzlet" and g.flags.chorus and Finale.complete(g.flags) and g.flags.get("cloudgrove_intro_seen")==true and g.flags.discovered_regions.count(Cloud.NAME)==1 and g.player.global_position.distance_to(saved_pos)<1.0 and Chain.cloud_step(g.flags)=="choice" and g.quest_info()[0]=="II - The Owls' Post" and g.flags.coins==coins-Cloud.FEE and g.player.level==level and g.player.xp==xp and retained.all(func(key):return g.flags.chests.count(key)==1) and [Post.NETTERS,Post.RIGGERS,Post.LISTENED,Post.DELIVERED,Post.SKYWAY].all(func(key):return g.flags.chests.count(key)==1),"durable actual post route, all original gear/flags, exact one fare/no reward")
	earned_coins=coins
	print("CLOUD_POST_QA_RESULT "+JSON.stringify({"calling":calling,"passed":passed and failures==0,"checks":checks,"failures":failures,"input_sha256":start_sha,"steps":cloud_steps,"fare":fare,"before_coins":earned_coins,"coins":g.flags.coins,"listener":listener_line,"owed":Chain.cloud_step(g.flags),"objective":g.quest_info()[0],"alive":g.player.alive,"gear":g.flags.gear,"companion":g.flags.companion,"level":g.player.level,"xp":g.player.xp,"visited":visited,"min_hp":min_hp}))
	Engine.time_scale=1.0;main.process_mode=Node.PROCESS_MODE_DISABLED;g.sfx.music_on=false;g.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):child.stop();child.stream=null
	await create_timer(.25).timeout;main.queue_free();await process_frame
	quit(0 if passed and failures==0 else 1)


