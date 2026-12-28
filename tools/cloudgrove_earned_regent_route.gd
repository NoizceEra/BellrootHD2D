extends "res://tools/cloudgrove_earned_post_route.gd"
## Real Regent quests, authored dungeon and irreversible UI choice.
const Rooms := preload("res://scripts/interiors.gd")
const Zones := preload("res://scripts/zones.gd")
const Dungeon := preload("res://scripts/dungeon.gd")
const Encounters := preload("res://scripts/dungeon_encounters.gd")
const QUESTS := ["cg_watch","cg_chimes","cg_anchor"]
var regent_steps:Array=[]
var reward_receipts:Array=[]
var floor_receipts:Array=[]
var deeds:Dictionary={}
var tracked:Dictionary={}
var chosen:=""
var supply_receipts:Array=[]
var build_receipt:Dictionary={}
func shape_clear(at:Vector3,space:PhysicsDirectSpaceState3D)->bool:
	if map_mode=="arena":
		var relative:Vector3=at-g.dungeon.centre()
		if absf(relative.x)>9.4 or absf(relative.z)>7.4:return false
	if map_mode=="throne" and Rooms.at(at)!="throne":return false
	return super.shape_clear(at,space)
func grid_box(mode:String,region:Rect2i)->void:
	map_mode=mode
	grid.region=region;grid.cell_size=Vector2(.5,.5);grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_NEVER;grid.update()
	await physics_frame
	var space:PhysicsDirectSpaceState3D=g.player.get_world_3d().direct_space_state
	var blocked:=0
	for z in range(grid.region.position.y,grid.region.end.y):
		for x in range(grid.region.position.x,grid.region.end.x):
			var id:=Vector2i(x,z)
			if not shape_clear(at_cell(id),space):grid.set_point_solid(id,true);blocked+=1
	print("GRID ",mode," cells=",grid.region.size.x*grid.region.size.y," blocked=",blocked)
func cloud_grid()->void:
	await grid_box("cloud",Rect2i(-62,-454,256,146))
func interior_grid()->void:
	var c:=to_cell(Rooms.centre("throne"))
	await grid_box("throne",Rect2i(c-Vector2i(12,9),Vector2i(25,19)))
func arena_grid()->void:
	var c:=to_cell(g.dungeon.centre())
	await grid_box("arena",Rect2i(c-Vector2i(19,15),Vector2i(39,31)))
func observe_deed(kind:String,_discord:bool,aloft:bool)->void:
	if aloft:
		deeds[kind]=int(deeds.get(kind,0))+1
		for q in QUESTS:
			if q in tracked and not g.flags.quests.get(q,{}).get("done",false) and Items.QUESTS[q].target==kind:tracked[q]=int(tracked[q])+1
func talk_npc(id:String)->bool:
	for i in range(3):
		if not await navigate(g.town.npc_position(id),1.4):return check(false,"actual route to "+id)
		if g.town.nearby()==id:break
	if not check(g.town.nearby()==id and g.nearby_prompt()=="[E]  Talk to "+Items.NPCS[id].name,"ordinary NPC proximity "+id):return false
	g.interact()
	return check(g.hud.windows.visible and g.hud.windows.mode=="talk" and g.hud.windows.npc==id,"actual NPC talk panel "+id)
func buy_supplies()->bool:
	if not await talk_npc("brisa"):return false
	if not check(click_button("Trade") and g.hud.windows.mode=="shop","actual Brisa trade panel"):return false
	for item in ["potion_red","potion_blue"]:
		var qty:=15 if item=="potion_red" else 10
		for i in range(qty/5):
			var before:int=Items.count(g.flags,item);var coins:int=g.flags.coins
			var merchant:="brisa" if g.living_service_allowed("brisa") else ""
			var price:int=preload("res://scripts/living_world.gd").price(g.flags,merchant,item)
			var button:Button=null
			for label in g.hud.windows.find_children("*","Label",true,false):
				if label.text!=Items.ITEMS[item].name or not label.is_visible_in_tree():continue
				var row:Node=label.get_parent().get_parent()
				for b in row.find_children("*","Button",true,false):
					if b.text=="x5" and not b.disabled and b.is_visible_in_tree():button=b;break
				if button!=null:break
			if not check(button!=null,"actual five-item shop button "+item):return false
			button.pressed.emit()
			var disk=Store.read(g.save_path)
			if not check(Items.count(g.flags,item)==before+5 and g.flags.coins==coins-price*5 and disk is Dictionary and Items.count(disk.flags,item)==before+5 and int(disk.flags.coins)==coins-price*5,"legitimate paid five-item supply "+item):return false
			supply_receipts.append({"item":item,"qty":5,"cost":price*5})
			await process_frame
	if not check(click_button("Back") and click_button("Farewell") and not g.hud.windows.visible,"actual shop close"):return false
	regent_steps.append("supplies")
	return true
func skill_button(meta:String,id:String)->Button:
	for b in g.hud.skill_panel.find_children("*","Button",true,false):
		if str(b.get_meta(meta,""))==id and b.is_visible_in_tree() and not b.disabled:return b
	return null
func same_counts(a:Dictionary,b:Dictionary)->bool:
	return a.size()==b.size() and a.keys().all(func(key):return b.has(key) and int(a[key])==int(b[key]))
func invest_earned()->bool:
	# All allocations are already earned from the actual previous campaigns.
	# Exercise the real plus-buttons and talent node / Add point buttons.
	if not check(await safe_to_travel(),"safe legitimate earned build allocation"):return false
	var b:Dictionary=g.player.build();var level:int=g.player.level
	var old_attrs:=Skills.attr_points(b,level);var old_points:=Skills.points(b,level)
	var primary:="spirit" if calling=="bellstaff" else ("agility" if calling=="bow" else "might")
	var allocation:Dictionary={primary:int(old_attrs*2/3),"vigor":old_attrs-int(old_attrs*2/3)}
	if not check(old_attrs>=20 and old_points>=13,"actual unspent earned stat/skill points"):return false
	g.hud.toggle_skills(2)
	if not check(g.hud.skill_panel.visible and g.hud.skill_panel.tab==2,"actual character sheet opens"):return false
	for id in allocation:
		var before:=Skills.attr(b,id)
		for i in range(allocation[id]):
			var plus:Button=g.hud.skill_panel.attribute_buttons[id][1]
			if not check(plus.is_visible_in_tree() and not plus.disabled,"actual earned attribute button "+id):return false
			plus.pressed.emit()
			if not check(Skills.attr(b,id)==before+i+1,"spent earned attribute "+id):return false
	if not check(Skills.attr_points(b,level)==0,"all actual earned attributes spent exactly once"):return false
	g.hud.toggle_skills()
	g.hud.toggle_skills(1)
	var plan:Dictionary={"vigor":3,"ward":3,"second_wind":1,"power":3,"focus":3}
	for id in plan:
		for i in range(plan[id]):
			var node:=skill_button("talent_node",id)
			if node!=null:
				node.pressed.emit();await process_frame
			else:
				# Compact talent panel uses a branch tab and direct talent rows.
				var branch:String=Skills.TALENTS[id].path
				var branch_button:Button=null
				for button in g.hud.skill_panel.find_children("*","Button",true,false):
					if button.text==branch and button.is_visible_in_tree():branch_button=button;break
				if not check(branch_button!=null,"actual compact talent branch "+branch):return false
				branch_button.pressed.emit();await process_frame
			var buy:=skill_button("talent_id",id)
			if not check(buy!=null and buy.text=="Add point (1)","actual earned skill point button "+id):return false
			var before:=Skills.talent(b,id)
			buy.pressed.emit();await process_frame
			if not check(Skills.talent(b,id)==before+1,"spent one actual earned skill point "+id):return false
	g.hud.toggle_skills()
	var disk=Store.read(g.save_path)
	if not check(Skills.points(b,level)==old_points-13 and disk is Dictionary and same_counts(disk.builds[calling].attrs,b.attrs) and same_counts(disk.builds[calling].talents,b.talents),"actual earned build saved and exact skill cost"):return false
	build_receipt={"attrs_spent":old_attrs,"skills_spent":13,"attrs":b.attrs.duplicate(),"talents":b.talents.duplicate(),"level":level}
	regent_steps.append("invest")
	# A larger earned vitality pool does not magically heal. Ordinary stock
	# potions used with their real cooldown restore it.
	for i in range(3):
		if g.player.hp>=g.player.max_hp*.95:break
		g.town.use("potion_red");await create_timer(5.1).timeout
	return check(g.player.hp>=g.player.max_hp*.9,"ordinary recovery after increased vitality")
func accept_quest(q:String)->bool:
	var spec:Dictionary=Items.QUESTS[q]
	if not await talk_npc(spec.giver):return false
	if not check(g.town.quest_of(spec.giver)==q and not g.flags.quests.has(q) and click_button("Accept quest"),"actual quest acceptance "+q):return false
	var disk=Store.read(g.save_path)
	if not check(g.town.progress(q)==0 and disk is Dictionary and not disk.flags.quests[q].done and int(disk.flags.quests[q].n)==0,"accepted quest persisted at zero "+q):return false
	tracked[q]=0
	await process_frame
	if not check(click_button("Farewell") and not g.hud.windows.visible,"actual farewell "+q):return false
	regent_steps.append("accept_"+q)
	return true
func turn_quest(q:String)->bool:
	var spec:Dictionary=Items.QUESTS[q]
	if not check(g.town.can_finish(q) and int(g.flags.quests[q].n)==int(tracked[q]) and tracked[q]>=spec.count,"earned actual kill counter "+q):return false
	if not await talk_npc(spec.giver):return false
	var level:int=g.player.level;var xp:int=g.player.xp;var coins:int=g.flags.coins;var rep:int=g.flags.sky_rep
	var expected:Vector2i=Skills.advance_xp(level,xp,int(spec.xp))
	var counts:Dictionary={}
	for item in spec.reward:counts[item]=Items.count(g.flags,item)
	if not check(g.town.quest_of(spec.giver)==q and click_button("Complete quest"),"actual complete quest button "+q):return false
	var disk=Store.read(g.save_path)
	if not check(g.flags.quests[q].done and not g.town.can_finish(q) and g.flags.coins==coins+int(spec.coins) and g.flags.sky_rep==rep+int(spec.rep) and g.player.level==expected.x and g.player.xp==expected.y and counts.keys().all(func(item):return Items.count(g.flags,item)==int(counts[item])+int(spec.reward[item])),"exact immediate quest reward "+q):return false
	if not check(disk is Dictionary and disk.flags.quests[q].done and int(disk.flags.quests[q].n)==tracked[q] and int(disk.flags.coins)==g.flags.coins and int(disk.flags.sky_rep)==g.flags.sky_rep and int(disk.level)==expected.x and int(disk.xp)==expected.y and counts.keys().all(func(item):return Items.count(disk.flags,item)==int(counts[item])+int(spec.reward[item])),"durable exact quest reward "+q):return false
	reward_receipts.append({"q":q,"kills":tracked[q],"xp":spec.xp,"coins":spec.coins,"rep":spec.rep,"items":spec.reward})
	await process_frame
	if not check(g.town.quest_of(spec.giver)!=q and click_button("Farewell") and not g.hud.windows.visible,"completed quest no second turn-in "+q):return false
	regent_steps.append("finish_"+q)
	return true
func nearest_cloud_target(kind:String)->Node:
	var best:Node=null;var d:=INF
	for foe in g.enemies:
		if is_instance_valid(foe) and foe.alive and foe.kind==kind and Cloud.holds(foe.global_position) and not foe.has_meta("belfry"):
			var distance:float=foe.global_position.distance_to(g.player.global_position)
			if distance<d:best=foe;d=distance
	return best
func hunt_quest(q:String)->bool:
	var kind:String=Items.QUESTS[q].target
	var until:=mini(deadline,Time.get_ticks_msec()+180000)
	while g.player.alive and not g.town.can_finish(q) and Time.get_ticks_msec()<until:
		var foe:=nearest_cloud_target(kind)
		if foe==null:
			await create_timer(2.0).timeout;continue
		print("HUNT ",q," target=",foe.global_position," count=",g.town.progress(q))
		if not await navigate(foe.global_position,3.5):
			if not is_instance_valid(foe) or not foe.alive:continue
			if g.player.global_position.distance_to(foe.global_position)>8.0:return check(false,"ordinary field approach "+q)
		if is_instance_valid(foe) and foe.alive:
			if not await normal_fight(foe,40000):return check(false,"real field combat "+q)
		await process_frame
	return check(g.player.alive and g.town.can_finish(q) and int(g.flags.quests[q].n)==tracked[q] and tracked[q]>=Items.QUESTS[q].count,"actual field kills match live quest "+q)
func throne_enter()->bool:
	if not await near_prompt(Rooms.LIST.throne.door,"[E]  Enter The Skyhall",1.2):return false
	if not check(await safe_to_travel(),"safe ordinary throne entry"):return false
	g.interact()
	if not check(Rooms.at(g.player.global_position)=="throne","actual Skyhall interior entered"):return false
	await interior_grid()
	return true
func throne_exit()->bool:
	if not await near_prompt(Rooms.entry_spot("throne"),"[E]  Step outside",1.2):return false
	g.interact()
	if not check(Rooms.at(g.player.global_position)=="" and g.player.global_position.distance_to(Rooms.LIST.throne.door)<1.1,"actual Skyhall exit"):return false
	await cloud_grid()
	return true
func arena_fight(foe:Node)->bool:
	# Actual arena attacks and legal movement; react to the authored warning
	# using geometry (no health writes or artificial guard damage).
	var until:=mini(deadline,Time.get_ticks_msec()+80000)
	var centre:Vector3=g.dungeon.centre()
	var preferred:=1.6 if calling in ["blades","hammer"] else (2.5 if calling=="windhook" else 5.0)
	while g.player.alive and is_instance_valid(foe) and foe.alive and Time.get_ticks_msec()<until:
		var p:Vector3=g.player.global_position;var d:Vector3=foe.global_position-p
		var step:=Vector3.ZERO
		if d.length()>preferred+.5:step=d.normalized()
		elif d.length()<preferred-.6:step=-d.normalized()
		var frost_warning:bool=foe.kind=="rimewarden" and foe.winding>0.0
		if frost_warning and d.length()<5.15:step=-d.normalized() if d.length()>.1 else Vector3.RIGHT
		var hazard:String=g.dungeon.encounter.get("hazard","")
		if g.dungeon.hazard_phase==Dungeon.HAZARD_WARNING and hazard!="" and Encounters.contains(hazard,g.dungeon.hazard_origin,p):
			var best:=INF
			for i in range(16):
				var direction:=Vector3.RIGHT.rotated(Vector3.UP,TAU*float(i)/16.0)
				var target:=p+direction*3.5
				if absf(target.x-centre.x)>9.0 or absf(target.z-centre.z)>7.0 or Encounters.contains(hazard,g.dungeon.hazard_origin,target):continue
				var score:=target.distance_to(foe.global_position)
				if score<best:best=score;step=direction
		if absf(p.x-centre.x+step.x)>9.0:step.x=0
		if absf(p.z-centre.z+step.z)>7.0:step.z=0
		combat_tick(foe,not frost_warning)
		if g.player.mana<g.player.max_mana*.20 and Items.count(g.flags,"potion_blue")>0:g.town.use("potion_blue")
		g.player.touch_input=Vector2(step.x,step.z)
		await physics_frame
	stop()
	return g.player.alive and (not is_instance_valid(foe) or not foe.alive)
func undercroft()->bool:
	var spec:Dictionary=Zones.DUNGEONS.undercroft
	if not await near_prompt(spec.door,"[E]  Enter the Skyroot Undercroft  (level 10, 4 floors)",1.3):return false
	if not check(await safe_to_travel(),"safe ordinary Undercroft entry"):return false
	var before_clears:int=g.flags.dungeons.get("undercroft",0)
	g.interact()
	if not check(g.dungeon.inside() and g.dungeon.id=="undercroft" and g.dungeon.floor_no==1,"authored dungeon entry"):return false
	await arena_grid()
	for floor_no in range(1,5):
		if not check(g.dungeon.floor_no==floor_no and not g.dungeon.foes.is_empty(),"actual floor "+str(floor_no)):return false
		var count:int=g.dungeon.foes.size();var ids:Array=[];var enemy_coins:=0
		for foe in g.dungeon.foes:
			ids.append(foe.get_instance_id());enemy_coins+=maxi(1,int(foe.xp*.25))
		var coins:int=g.flags.coins;var rep:int=g.flags.sky_rep;var feather:int=Items.count(g.flags,"feather")
		while g.dungeon.remaining()>0 and g.player.alive:
			var target:Node=null;var distance:=INF
			for foe in g.dungeon.foes:
				if foe.alive and foe.global_position.distance_to(g.player.global_position)<distance:
					target=foe;distance=foe.global_position.distance_to(g.player.global_position)
			if not is_instance_valid(target) or not await arena_fight(target):return check(false,"actual arena combat floor "+str(floor_no))
		for i in range(6):await process_frame
		var disk=Store.read(g.save_path)
		var expected_coins:=enemy_coins+(6+int(spec.level))*floor_no
		if not check(g.player.alive and g.dungeon.cleared and g.dungeon.remaining()==0 and g.flags.coins==coins+expected_coins and disk is Dictionary and int(disk.flags.coins)==g.flags.coins,"actual floor clear and exact enemy/floor coins "+str(floor_no)):return false
		if floor_no==4:
			if not check(count==1 and g.dungeon.foes[0].kind=="rimewarden" and g.town.can_finish("cg_anchor") and tracked.cg_anchor==1 and int(g.flags.dungeons.undercroft)==before_clears+1 and int(disk.flags.dungeons.undercroft)==before_clears+1 and g.flags.sky_rep==rep+60 and Items.count(g.flags,"feather")==feather+(3 if before_clears==0 else 0),"actual Anchor guardian and durable one clear/cache/rep"):return false
		floor_receipts.append({"floor":floor_no,"foes":count,"coins":expected_coins})
		if floor_no==4:break
		var stair:Vector3=g.dungeon.stair()
		if not await near_prompt(stair,"[E]  Climb to floor %d"%(floor_no+1),1.5):return false
		g.interact()
	if not await near_prompt(g.dungeon.exit_spot(),"[E]  Leave the Skyroot Undercroft",1.5):return false
	g.interact()
	if not check(not g.dungeon.inside() and g.player.global_position.distance_to(spec.door)<1.6,"actual Undercroft exit"):return false
	await cloud_grid()
	regent_steps.append("undercroft")
	return true
func choose()->bool:
	if not await talk_npc("aurel"):return false
	var before:int=g.flags.sky_rep;var coins:int=g.flags.coins;var level:int=g.player.level;var xp:int=g.player.xp
	chosen="tie" if CALLINGS.find(calling)%2==0 else "free"
	if not check(click_button("Re-tie the branch" if chosen=="tie" else "Stay free"),"actual Regent irreversible choice UI"):return false
	var disk=Store.read(g.save_path)
	if not check(g.flags.sky==chosen and g.flags.sky_rep==before+100 and disk is Dictionary and disk.flags.sky==chosen and int(disk.flags.sky_rep)==before+100 and g.flags.coins==coins and g.player.level==level and g.player.xp==xp and Chain.cloud_step(g.flags)=="perches","exact durable choice reward and next perches"):return false
	regent_steps.append("choice")
	if not await talk_npc("aurel"):return false
	if not check(not click_button("Re-tie the branch") and not click_button("Stay free") and g.flags.sky==chosen and g.flags.sky_rep==before+100,"no second choice or reward offered"):return false
	if not check(click_button("Farewell"),"ordinary farewell after choice"):return false
	if not await throne_exit():return false
	return true
func regent_route()->bool:
	await cloud_grid()
	if not await buy_supplies():return false
	if not await invest_earned():return false
	if not await accept_quest("cg_chimes"):return false
	if not await accept_quest("cg_watch"):return false
	if not await hunt_quest("cg_watch"):return false
	if not await hunt_quest("cg_chimes"):return false
	if not await turn_quest("cg_chimes"):return false
	if not await turn_quest("cg_watch"):return false
	if not await throne_enter():return false
	if not await accept_quest("cg_anchor"):return false
	if not await throne_exit():return false
	if not await undercroft():return false
	if not await throne_enter():return false
	if not await turn_quest("cg_anchor"):return false
	if not await choose():return false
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
	if not check(FileAccess.get_sha256(g.save_path)==start_sha,"immutable actual Cloud Post input SHA256"):quit(1);return
	if not check(g.load_game() and g.player.class_id==calling and g.flags.chorus and Finale.complete(g.flags) and Chain.cloud_step(g.flags)=="choice" and Post.complete(g.flags) and Cloud.NAME in g.flags.discovered_regions and g.flags.get("cloudgrove_intro_seen")==true and QUESTS.all(func(q):return not g.flags.quests.has(q)) and g.flags.sky=="" and g.player.global_position.distance_to(Post.PYLON_AT)<2.0,"genuine earned Cloud Post checkpoint"):quit(1);return
	var gear:Dictionary=g.flags.gear.duplicate(true);var retained:Array=g.flags.chests.duplicate()
	g.started=true;g.world.arrival.story_available=false;g.hud.close_menus();g.options.reduced_motion=true;g.apply_options()
	g.town.deed_done.connect(observe_deed)
	stage="otherbells";earned_opening=true;Engine.time_scale=3.0;deadline=Time.get_ticks_msec()+600000
	await build_grid()
	await create_timer(4.0).timeout
	var passed:=await regent_route()
	stop()
	if g.hud.skill_panel.visible:g.hud.toggle_skills()
	if passed:
		var disk=Store.read(g.save_path)
		passed=check(disk is Dictionary and g.load_game() and g.player.class_id==calling and g.flags.gear==gear and g.flags.companion=="drizzlet" and g.flags.sky==chosen and same_counts(g.player.build().attrs,build_receipt.attrs) and same_counts(g.player.build().talents,build_receipt.talents) and QUESTS.all(func(q):return g.flags.quests[q].done and int(g.flags.quests[q].n)==tracked[q]) and Chain.cloud_step(g.flags)=="perches" and g.quest_info()[0]=="II - The Owls' Post" and retained.all(func(key):return g.flags.chests.count(key)==1) and int(g.flags.dungeons.undercroft)==1,"durable all earned Regent quests and choice, original gear/Drizzlet and next perches")
	print("REGENT_QA_RESULT "+JSON.stringify({"calling":calling,"passed":passed and failures==0,"checks":checks,"failures":failures,"input_sha256":start_sha,"steps":regent_steps,"supplies":supply_receipts,"build":build_receipt,"rewards":reward_receipts,"floors":floor_receipts,"deeds":deeds,"tracked":tracked,"choice":chosen,"owed":Chain.cloud_step(g.flags),"objective":g.quest_info()[0],"alive":g.player.alive,"gear":g.flags.gear,"companion":g.flags.companion,"level":g.player.level,"xp":g.player.xp,"coins":g.flags.coins,"rep":g.flags.sky_rep,"visited":visited,"min_hp":min_hp,"casts":casts}))
	Engine.time_scale=1.0;main.process_mode=Node.PROCESS_MODE_DISABLED;g.sfx.music_on=false;g.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):child.stop();child.stream=null
	await create_timer(.25).timeout;main.queue_free();await process_frame
	quit(0 if passed and failures==0 else 1)
