extends "res://tools/chimecross_earned_callings_smoke.gd"
## Native earned Other Bells lineage continuation. TEST ONLY path planner: it
## samples the actual collision mask, never modifies a body, flag or transform.
const Finale = preload("res://scripts/m24_finale.gd")
const Legwork = preload("res://scripts/chapter_legwork.gd")
const CELL := .5
const REGION := Rect2i(-46,-98,267,197)
var grid := AStarGrid2D.new()
var query := PhysicsShapeQueryParameters3D.new()
var steps_completed: Array = []
var visited := 0
var start_sha := ""
var stage_requested := "crossing"
var chorus_reward := false
var crossing_rewards: Array = []
var orchard_casts := 0
var orchard_waves: Array = []
var orchard_spawned: Dictionary = {}
var orchard_defeated: Dictionary = {}
func shape_clear(at: Vector3, space: PhysicsDirectSpaceState3D) -> bool:
	query.transform = Transform3D(Basis.IDENTITY, at + Vector3(0,.60,0))
	return space.intersect_shape(query, 1).is_empty()
func segment_clear(a: Vector3,b: Vector3,space:PhysicsDirectSpaceState3D) -> bool:
	# Read-only samples include both endpoints; the margin exceeds sampling gap.
	var n := maxi(1,ceili(a.distance_to(b)/.15))
	for i in range(n+1):
		if not shape_clear(a.lerp(b,float(i)/n),space): return false
	return true
func to_cell(at: Vector3) -> Vector2i:
	return Vector2i(roundi(at.x/CELL),roundi(at.z/CELL))
func at_cell(id: Vector2i) -> Vector3:
	return Vector3(id.x*CELL,0,id.y*CELL)
func build_grid() -> void:
	grid.region=REGION
	grid.cell_size=Vector2(CELL,CELL)
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_NEVER
	grid.update()
	var capsule := CapsuleShape3D.new()
	capsule.radius=.38
	capsule.height=1.1
	query.shape=capsule
	query.collision_mask=g.player.collision_mask
	query.exclude=[g.player.get_rid()]
	query.collide_with_areas=false
	query.collide_with_bodies=true
	await physics_frame
	var space: PhysicsDirectSpaceState3D = g.player.get_world_3d().direct_space_state
	var blocked := 0
	for z in range(REGION.position.y,REGION.end.y):
		for x in range(REGION.position.x,REGION.end.x):
			var id:=Vector2i(x,z)
			if not shape_clear(at_cell(id),space):
				grid.set_point_solid(id,true)
				blocked+=1
	print("GRID native collision cells=",REGION.size.x*REGION.size.y," blocked=",blocked)
func available_cell(at: Vector3,space: PhysicsDirectSpaceState3D, reach:float) -> Vector2i:
	var origin:=to_cell(at)
	var best:=Vector2i(99999,99999)
	var distance:=INF
	var n:=ceili(reach/CELL)
	for y in range(-n,n+1):
		for x in range(-n,n+1):
			var p:=origin+Vector2i(x,y)
			var d:=at.distance_to(at_cell(p))
			if d<distance and d<=reach and REGION.has_point(p) and not grid.is_point_solid(p):
				best=p;distance=d
	return best
func navigate(target:Vector3,reach:=1.0) -> bool:
	for attempt in range(3):
		if g.player.global_position.distance_to(target)<reach:return true
		await physics_frame
		var space:PhysicsDirectSpaceState3D=g.player.get_world_3d().direct_space_state
		var start:=available_cell(g.player.global_position,space,1.5)
		var finish:=available_cell(target,space,reach-.15)
		if not REGION.has_point(start) or not REGION.has_point(finish):
			print("NAV no clear start/target ",start," ",finish," at=",g.player.global_position," target=",target);return false
		var ids:=grid.get_id_path(start,finish)
		if ids.is_empty():print("NAV disconnected ",start," -> ",finish);return false
		var waypoints:Array[Vector3]=[]
		# Smooth only if the actual expanded shape's entire segment is clear.
		var a:Vector3=g.player.global_position
		var i:=0
		while i<ids.size():
			var j:=i
			while j+1<ids.size() and segment_clear(a, at_cell(ids[j+1]),space):j+=1
			waypoints.append(at_cell(ids[j]));a=waypoints[-1];i=j+1
		print("NAV route from=",g.player.global_position," target=",target," cells=",ids.size()," waypoints=",waypoints.size())
		var valid:=true
		for loc in waypoints:
			if not await walk(loc,true,.23):valid=false;break
			visited+=1
		if valid and g.player.global_position.distance_to(target)<reach:return true
		# Replan using the real current position; no warp, no override of collision.
	return false
func close_pages() -> bool:
	var n:=0
	while g.hud.dialog_panel.visible and n<30:
		g.interact();await process_frame;n+=1
	return not g.hud.dialog_panel.visible
func site(id:String,row:Dictionary,clue:=false)->bool:
	if not check(await navigate(row.at,1.4),"walk collision route to "+id+" "+str(row.at)):return false
	if not check(Legwork.current(g)==id and Legwork.prompt(g)==row.prompt and g.nearby_prompt()==row.prompt,"actual proximity interaction "+str(row.prompt)):return false
	var before:Array=g.flags.chests.duplicate()
	g.interact();await process_frame
	if not check(await close_pages(),"close actual scene pages"):return false
	var saved=Store.read(g.save_path)
	if clue:return check(g.flags.chests==before,"clue no progression grant")
	return check(saved is Dictionary and saved.flags.chests==g.flags.chests and before!=g.flags.chests,"immediate legwork persistence "+id)
func normal_fight(foe:Node, limit:=55000)->bool:
	var until:=mini(deadline,Time.get_ticks_msec()+limit)
	var preferred:=1.8 if calling in ["blades","hammer"] else (2.8 if calling=="windhook" else 6.0)
	var last_hp:float=foe.hp
	var progress_at:=Time.get_ticks_msec()
	var approaches:=0
	while g.player.alive and is_instance_valid(foe) and foe.alive and Time.get_ticks_msec()<until:
		var d:Vector3=foe.global_position-g.player.global_position
		if foe.hp<last_hp-.01:
			last_hp=foe.hp;progress_at=Time.get_ticks_msec()
		if Time.get_ticks_msec()-progress_at>2500 and approaches<5:
			# If an enemy and hero are separated by scenery or simple kiting is
			# ineffective, walk a fresh collision-checked approach instead of
			# pressing against a wall. Real casts continue during the approach.
			print("FIGHT_REPLAN kind=",foe.kind," hp=",foe.hp," player=",g.player.global_position," enemy=",foe.global_position," mana=",g.player.mana," casts=",casts)
			var dest:Vector3=foe.global_position
			if d.length()<2.2:
				var side:=d.normalized().rotated(Vector3.UP,PI*.5) if d.length()>.1 else Vector3.RIGHT
				dest+=side*2.5
			await navigate(dest,1.6)
			if not is_instance_valid(foe) or not foe.alive:break
			preferred=1.8 if calling!="windhook" else 2.5
			approaches+=1;progress_at=Time.get_ticks_msec()
			d=foe.global_position-g.player.global_position
		var step:=Vector3.ZERO
		if d.length()>preferred+.4:step=d.normalized()
		elif d.length()<preferred-.6:step=-d.normalized()
		combat_tick(foe,true)
		if g.player.mana<g.player.max_mana*.20 and Items.count(g.flags,"potion_blue")>0:g.town.use("potion_blue")
		g.player.touch_input=Vector2(step.x,step.z)
		await physics_frame
	stop()
	var success:bool=g.player.alive and (not is_instance_valid(foe) or not foe.alive)
	if not success and is_instance_valid(foe):print("FIGHT_BLOCKED kind=",foe.kind," hp=",foe.hp," player=",g.player.global_position," enemy=",foe.global_position," mana=",g.player.mana," casts=",casts)
	return success
func field_foe()->Node:
	var found:Node=null
	var best:=INF
	for foe in g.enemies:
		if is_instance_valid(foe) and foe.alive and foe.has_meta("field_wave"):
			var d:float=foe.global_position.distance_to(g.player.global_position)
			if d<best:best=d;found=foe
	return found
func orchard()->bool:
	var row:Dictionary=Legwork.ACTIVITIES.orchard.spots[0]
	var kills:=0
	var count:=int(casts.reduce(func(a,b):return a+b,0))
	for wave in range(row.waves.size()):
		if not check(await navigate(row.at,1.4) and Legwork.current(g)=="orchard" and (Legwork.prompt(g)==row.prompt if wave==0 else Legwork.prompt(g).contains("Stand ready")),"orchard proximity wave "+str(wave+1)):return false
		g.interact();await process_frame
		if not check(Legwork.foes_left()==row.waves[wave].size(),"authored field wave "+str(wave+1)):return false
		orchard_waves.append(Legwork.foes_left())
		for foe in Legwork._foes:
			if foe.alive:
				var uid:int=foe.get_instance_id()
				if not check(not orchard_spawned.has(uid),"new authored field identity "+str(uid)):return false
				orchard_spawned[uid]=true
		while Legwork.foes_left()>0 and g.player.alive:
			var foe:=field_foe()
			if not check(is_instance_valid(foe) and not orchard_defeated.has(foe.get_instance_id()),"no previously defeated field identity revived"):return false
			if not check(await normal_fight(foe),"ordinary field defeat"):return false
			# AoE/companion can legitimately quiet additional members together.
			for member in Legwork._foes:
				if not member.alive:orchard_defeated[member.get_instance_id()]=true
			kills+=1
	if not check(await navigate(row.at,1.4) and Legwork.prompt(g).contains("Catch your breath"),"actual final orchard interaction"):return false
	g.interact();await process_frame
	if not await close_pages():return false
	var saved=Store.read(g.save_path)
	orchard_casts=int(casts.reduce(func(a,b):return a+b,0))-count
	return check(Legwork.done(g.flags,"orchard") and Legwork.done(saved.flags,"orchard") and kills>0 and orchard_casts>0 and Legwork.foes_left()==0 and orchard_spawned.size()==8 and orchard_defeated.size()==8,"all actual orchard waves and durable conclusion")
func chorus() -> bool:
	for row in Legwork.ACTIVITIES.gauges.spots:
		if not await site("gauges",row):return false
	if not check(Legwork.done(g.flags,"gauges"),"all five actual gauges"):return false
	steps_completed.append("gauges")
	if not await site("ropes",Legwork.ACTIVITIES.ropes.clue,true):return false
	for i in Legwork.ACTIVITIES.ropes.solve:
		if not await site("ropes",Legwork.ACTIVITIES.ropes.spots[i]):return false
	if not check(Legwork.done(g.flags,"ropes"),"all five actual bell ropes lit"):return false
	steps_completed.append("ropes")
	if stage_requested=="gauges_ropes":return true
	if not await orchard():return false
	steps_completed.append("orchard")
	for id in ["table_ask","table_memories","table_lay","table_seat","table_supper"]:
		var a:Dictionary=Legwork.ACTIVITIES[id]
		if a.has("clue") and not await site(id,a.clue,true):return false
		var order:Array=a.order if a.has("order") else range(a.spots.size())
		for i in order:
			if not await site(id,a.spots[i]):return false
		if a.has("choices"):
			if not await site(id,a.choices[1 if calling in ["bow","windhook"] else 0]):return false
		if not check(Legwork.done(g.flags,id),"completed authored activity "+id):return false
		steps_completed.append(id)
	if not check(steps_completed==Legwork.CHAPTER_ONE and await navigate(Vector3(2.8,0,-2),.6) and g.nearby_prompt().contains("Wren"),"actual Wren chorus prompt after eight activities"):return false
	var earned:=Skills.advance_xp(g.player.level,g.player.xp,1500)
	g.interact()
	var saved=Store.read(g.save_path)
	if not check(g.flags.chorus and g.player.level==earned.x and g.player.xp==earned.y and saved.flags.chorus and int(saved.level)==earned.x and int(saved.xp)==earned.y,"exact durable 1500 XP Chorus reward"):return false
	g.interact();g.interact()
	var duplicate=Store.read(g.save_path)
	if not check(g.player.level==earned.x and g.player.xp==earned.y and int(duplicate.level)==earned.x and int(duplicate.xp)==earned.y and duplicate.flags.chorus,"Chorus same-frame repeat no duplicate reward"):return false
	if not await close_pages():return false
	chorus_reward=true
	if stage_requested=="chorus":return true
	return await crossing()
func quest_button(label:String)->bool:
	for b in g.hud.windows.find_children("*","Button",true,false):
		if b.text==label and b.visible and not b.disabled:
			b.pressed.emit();return true
	return false
func open_mina(q:String)->bool:
	if not check(await navigate(Items.NPCS["lantern-keeper"].at,.7) and g.town.nearby()=="lantern-keeper" and g.town.quest_of("lantern-keeper")==q,"actual Mina presence and offered quest "+q):return false
	g.interact();await process_frame
	return check(g.hud.windows.visible and g.hud.windows.npc=="lantern-keeper","ordinary Mina panel")
func accept_mina(q:String)->bool:
	if not await open_mina(q):return false
	if not check(quest_button("Accept quest") and g.flags.quests.has(q),"actual accept button "+q):return false
	var d=Store.read(g.save_path)
	g.hud.close_menus()
	return check(d.flags.quests.has(q) and not d.flags.quests[q].done,"accepted quest durable "+q)
func finish_mina(q:String)->bool:
	if not await open_mina(q):return false
	var d:Dictionary=g.town.quest_data(q)
	var coins:int=g.flags.coins
	var qty:=Items.count(g.flags,d.target) if d.kind=="bring" else 0
	var prev:Dictionary={}
	for id in d.reward:prev[id]=Items.count(g.flags,id)
	var earned:=Skills.advance_xp(g.player.level,g.player.xp,int(d.xp))
	if not check(g.town.can_finish(q) and quest_button("Complete quest"),"actual complete button "+q):return false
	var saved=Store.read(g.save_path)
	var reward_sha:=FileAccess.get_sha256(g.save_path)
	if not check(saved is Dictionary and saved.flags.quests[q].done and g.flags.coins==coins+d.coins and saved.flags.coins==coins+d.coins and int(saved.level)==earned.x and int(saved.xp)==earned.y and g.player.level==earned.x and g.player.xp==earned.y and (d.kind!="bring" or Items.count(saved.flags,d.target)==qty-d.count) and d.reward.keys().all(func(id):return Items.count(saved.flags,id)==prev[id]+d.reward[id]),"exact durable quest rewards and materials "+q):return false
	if not check(not g.town.finish(q) and g.flags.coins==coins+d.coins and g.player.level==earned.x and g.player.xp==earned.y and FileAccess.get_sha256(g.save_path)==reward_sha,"quest duplicate completion rejected "+q):return false
	g.hud.close_menus();crossing_rewards.append(q);return true
func target_foe(kind:String)->Node:
	var found:Node=null
	var best:=INF
	for foe in g.enemies:
		if not is_instance_valid(foe) or not foe.alive:continue
		if (kind=="discord" and not foe.is_discord()) or (kind=="bark" and not foe.kind in ["golem"]):continue
		var pos:Vector3=foe.global_position
		if not REGION.has_point(to_cell(pos)):continue
		var d:float=pos.distance_to(g.player.global_position)
		if d<best:best=d;found=foe
	return found
func crossing()->bool:
	if not await accept_mina(Finale.FIRST):return false
	for tries in range(8):
		if g.town.can_finish(Finale.FIRST):break
		var foe:=target_foe("discord")
		if not is_instance_valid(foe):break
		var at:Vector3=foe.global_position
		if not await navigate(at,3.0):return false
		if foe.alive and not await normal_fight(foe):return false
	if not check(g.town.can_finish(Finale.FIRST),"three actual Discord kill credits"):return false
	if not await finish_mina(Finale.FIRST) or not await accept_mina(Finale.LAST):return false
	# Carried bark is previously earned combat loot. If insufficient, use normal foes.
	for tries in range(8):
		if g.town.can_finish(Finale.LAST):break
		var foe:=target_foe("bark")
		if not is_instance_valid(foe):break
		var at:Vector3=foe.global_position
		if not await navigate(at,3.0):return false
		if foe.alive and not await normal_fight(foe):return false
	if not check(g.town.can_finish(Finale.LAST),"earned four Rootbark"):return false
	if not await finish_mina(Finale.LAST):return false
	await process_frame
	return check(Finale.complete(g.flags) and g.town.finale_sign.visible and g.town.finale_light.visible and g.town.finale_beacon.visible,"actual Lantern Crossing restored")
func _run() -> void:
	var folder:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	calling=OS.get_environment("BELLROOT_QA_CALLING")
	var requested:=OS.get_environment("BELLROOT_QA_CHORUS_STAGE")
	if requested in ["gauges_ropes","chorus","crossing"]:stage_requested=requested
	start_sha=OS.get_environment("BELLROOT_QA_INPUT_SHA256")
	if folder.is_empty() or not folder.is_absolute_path() or not calling in CALLINGS or not DirAccess.dir_exists_absolute(folder) or OS.get_environment("BELLROOT_WORLD_URL")!="off" or OS.has_feature("web"):quit(2);return
	for arg in OS.get_cmdline_args()+OS.get_cmdline_user_args():
		if arg.begins_with("--world-url=") and arg!="--world-url=off":quit(2);return
	var base:=folder.get_base_dir().simplify_path().replace("\\","/")
	var user_data:=OS.get_user_data_dir().simplify_path().replace("\\","/")
	if OS.get_name()=="Windows":base=base.to_lower();user_data=user_data.to_lower()
	if not user_data.begins_with(base+"/") or DirAccess.get_files_at(folder)!=PackedStringArray(["continued.json"]):
		print("CHORUS_QA_SETUP: isolated profile and copied checkpoint only");quit(2);return
	var main:=Main.instantiate();root.add_child(main);await process_frame;g=main.game
	g.save_path=folder.path_join("continued.json")
	if not check(FileAccess.get_sha256(g.save_path)==start_sha,"immutable input continuation SHA256"):quit(1);return
	if not check(g.load_game() and g.player.class_id==calling and g.flags.bells_restored==["rimewarden","fogwarden","stormwarden"] and g.flags.done and not g.flags.chorus and g.quest_info()[0]=="The Chorus" and Legwork.current(g)=="gauges","genuine earned Other Bells checkpoint"):quit(1);return
	var gear:Dictionary=g.flags.gear.duplicate(true)
	g.started=true
	if g.world.arrival.locked():g.world.arrival.finish()
	g.world.arrival.story_available=false;g.hud.close_menus();g.options.reduced_motion=true;g.apply_options()
	stage="otherbells";earned_opening=true
	Engine.time_scale=3.0;deadline=Time.get_ticks_msec()+300000
	await build_grid()
	var passed:=await chorus()
	stop()
	if passed:
		passed=check(g.load_game() and g.flags.gear==gear and g.player.class_id==calling and g.flags.bells_restored==["rimewarden","fogwarden","stormwarden"] and g.flags.companion=="drizzlet" and steps_completed.all(func(id):return Legwork.done(g.flags,id)) and (Legwork.current(g)=="orchard" and not g.flags.chorus if stage_requested=="gauges_ropes" else g.flags.chorus and (Finale.complete(g.flags) and g.quest_info()[0]=="A Light at the Garden Wall" if stage_requested=="crossing" else not Finale.complete(g.flags))),"durable earned stage after normal reload")
	print("CHORUS_QA_RESULT "+JSON.stringify({"calling":calling,"passed":passed and failures==0,"checks":checks,"failures":failures,"input_sha256":start_sha,"stage":stage_requested,"chorus_reward":chorus_reward,"crossing_rewards":crossing_rewards,"finale":Finale.complete(g.flags),"orchard_casts":orchard_casts,"orchard_waves":orchard_waves,"orchard_spawned":orchard_spawned.size(),"orchard_defeated":orchard_defeated.size(),"table_choice":Legwork.choice(g.flags,"table_seat"),"steps":steps_completed,"owed":Legwork.current(g),"objective":g.quest_info()[0],"chorus":g.flags.chorus,"visited":visited,"alive":g.player.alive,"level":g.player.level,"xp":g.player.xp,"min_hp":min_hp,"gear":g.flags.gear,"bells":g.flags.bells_restored,"companion":g.flags.companion}))
	Engine.time_scale=1.0;main.process_mode=Node.PROCESS_MODE_DISABLED;g.sfx.music_on=false;g.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):child.stop();child.stream=null
	await create_timer(.25).timeout;main.queue_free();await process_frame
	quit(0 if passed and failures==0 else 1)