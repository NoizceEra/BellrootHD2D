extends SceneTree
const Main:=preload("res://main.tscn")
const Willow:=preload("res://scripts/willowmere.gd")
const Fen:=preload("res://scripts/willowmere_fen.gd")
const Rooms:=preload("res://scripts/interiors.gd")
const Module:=preload("res://scripts/region_module.gd")
const Lite:=preload("res://scripts/lite.gd")
const Items:=preload("res://scripts/items.gd")
const Prof:=preload("res://scripts/professions.gd")
const Loot:=preload("res://scripts/loot_guide.gd")
const Save:=preload("res://scripts/save_store.gd")
const Zones:=preload("res://scripts/zones.gd")
const Journey:=preload("res://scripts/renaissance_journeys.gd")
const Profiles:=preload("res://scripts/chorling_profiles.gd")
const Hinterland:=preload("res://scripts/hinterland_data.gd")
# Chapter FOES plus hinterland annex foes, both tagged fen_spawn.
var foe_total:=0
var fails:=0
func _initialize()->void:
	call_deferred("_run")
func check(ok:bool,msg:String)->void:
	if not ok:
		fails+=1
		push_error(msg)
func move_and_use(game:Node,at:Vector3)->void:
	game.player.global_position=at
	game.interact()
	game.hud.dialog_panel.visible=false
func foes(game:Node)->Array:
	return game.enemies.filter(func(e):return e.has_meta("fen_spawn"))
func kill(game:Node,id:String)->void:
	for e in foes(game):
		if e.get_meta("fen_spawn")==id and e.alive:
			e.take_damage(999999.0,"none",game.player)
			return
	check(false,"Missing live encounter "+id)
func reachable(world:Node)->Dictionary:
	var space:PhysicsDirectSpaceState3D=world.get_world_3d().direct_space_state
	var grid:Dictionary={}
	var probe:=PhysicsPointQueryParameters3D.new()
	probe.collision_mask=1
	# Clear a conservative 0.35m radius around each one-metre cell.
	for x in range(-23,84):
		for z in range(-20,21):
			var open:=true
			for off in [Vector2.ZERO,Vector2(.35,0),Vector2(-.35,0),Vector2(0,.35),Vector2(0,-.35)]:
				probe.position=Fen.CENTRE+Vector3(x+off.x,.5,z+off.y)
				for hit in space.intersect_point(probe,8):
					if hit.collider is StaticBody3D:
						open=false
						break
				if not open:
					break
			grid[Vector2i(x,z)]=open
	var start:=Vector2i(0,19)
	var seen:Dictionary={start:true}
	var queue:Array[Vector2i]=[start]
	var cursor:=0
	while cursor<queue.size():
		var cell:Vector2i=queue[cursor]
		cursor+=1
		for dir in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
			var next:Vector2i=cell+dir
			if grid.get(next,false) and not seen.has(next):
				seen[next]=true
				queue.append(next)
	return seen
func _run()->void:
	var qa:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if qa.is_empty():
		quit(2)
		return
	Lite.cached=0 if "--ren08-full" in OS.get_cmdline_user_args() else 1
	var layout:=Module.read("res://content/regions/willowmere_lilyglass.json")
	check(layout.get("objects",[]).size()==125,"Valid Fen layout")
	var world:=Main.instantiate()
	root.add_child(world)
	var game:Node=world.game
	game.save_path=qa.path_join("ren08.json")
	game.new_game("bellstaff")
	game.started=true
	game.hud.title_screen.visible=false
	game.hud.select_panel.visible=false
	game.hud.pause_menu.visible=false
	game.hud.close_menu_pages()
	paused=false
	foe_total=Fen.FOES.size()+Hinterland.FEN_FOES.size()
	var base_count:int=game.enemies.size()
	check(foes(game).is_empty() and not game.chorling_available("lilychime"),"Unvisited region and companion gated")
	move_and_use(game,Willow.FERRY)
	check(not Willow.holds(game.player.global_position),"Level gate")
	game.player.level=12
	game.player.refresh_stats()
	game.player.hp=game.player.max_hp
	move_and_use(game,Willow.FERRY)
	check(world.region_stream.current=="willowmere","Reedgate travel")
	for id in Willow.SITES:
		move_and_use(game,Willow.CENTRE+Willow.SITES[id].at)
	check(Willow.complete(game.flags),"Legacy testimonies retained")
	# Walkable front doors and real streamed interiors.
	move_and_use(game,Rooms.LIST.willow_reedmarket.door)
	check(Rooms.at(game.player.global_position)=="willow_reedmarket" and world.room_stream.live.has("willow_reedmarket"),"Inn entry")
	move_and_use(game,Rooms.centre("willow_reedmarket")+Vector3(2.8,0,-1.2))
	check(game.hud.windows.mode=="willow_shop","Local shop panel")
	game.hud.windows.close()
	game.flags.coins=500
	var potions:=Items.count(game.flags,"potion_red")
	check(Fen.transaction(game,func():return Fen.buy(game.flags,"potion_red")) and Items.count(game.flags,"potion_red")==potions+1 and game.flags.coins==482,"Merchant transaction")
	check(not Fen.buy(game.flags,"shard"),"Merchant allowlist")
	move_and_use(game,Rooms.entry_spot("willow_reedmarket"))
	check(Willow.reedgate_holds(game.player.global_position),"Inn exit")
	move_and_use(game,Rooms.LIST.willow_archive.door)
	check(Rooms.at(game.player.global_position)=="willow_archive" and world.room_stream.live.has("willow_archive"),"Archive entry")
	move_and_use(game,Rooms.inspect_spot("willow_archive"))
	move_and_use(game,Rooms.entry_spot("willow_archive"))
	check(Willow.reedgate_holds(game.player.global_position),"Archive exit")
	move_and_use(game,Fen.GATE)
	check(Fen.holds(game.player.global_position) and world.region_stream.current=="willowmere_fen","Fen skiff travel")
	check(not world.region_stream.live.has("willowmere") and foes(game).size()==foe_total and game.enemies.size()==base_count+foe_total,"Streamed ecology residency")
	check(game.zone_at(game.player.global_position)=="Willowmere" and game.shared_presence._map_id()=="willowmere","Presence-only map, no Fen authority")
	check("Willowmere" in Loot.habitats("rainwick",[]),"Unloaded bestiary habitat")
	var group:Node3D=world.region_stream.live.willowmere_fen.root
	var nodes:=group.get_child_count()
	# Measured 2026-12-21 after annex/quay/hinterland growth: 483 Lite /
	# 701 Full (was <340 pre-annex). Ceilings = actual + ~5%, mode-aware;
	# node count is residency, draw cost is gated by the census ceilings.
	check(nodes>=125 and nodes<(520 if Lite.on() else 740),"Fen node budget "+str(nodes))
	await physics_frame
	await physics_frame
	var probe:=PhysicsPointQueryParameters3D.new()
	probe.position=Fen.CENTRE+Vector3(24,.4,0)
	check(not world.get_world_3d().direct_space_state.intersect_point(probe).is_empty(),"Boundary collider")
	var routes:=reachable(world)
	var goals:Array=[Fen.STATION-Fen.CENTRE,Zones.DUNGEONS.siltvault.door-Fen.CENTRE,Vector3(-4,0,18)]
	goals.append_array(Fen.SLUICES.values())
	goals.append_array(Fen.CHOICES.values())
	for d in Fen.FOES.values():
		goals.append(d.at)
	for d in Fen.GATHERS.values():
		goals.append(d.at)
	for goal in goals:
		check(routes.has(Vector2i(roundi(goal.x),roundi(goal.z))),"Reachable collision cell "+str(goal))
	# Actual CharacterBody movement from landing toward station.
	game.player.forced_input=Vector2.UP
	var from:Vector3=game.player.global_position
	for i in 42:
		await physics_frame
	game.player.forced_input=Vector2.ZERO
	check(game.player.global_position.z<from.z-1.0 and Fen.holds(game.player.global_position),"Actual walking inside Fen")
	check(not game.dungeon.enter("siltvault"),"Chapter and level gate")
	move_and_use(game,Fen.STATION)
	check(Fen.phase(game.flags)==1,"Tidewatch accepts chapter")
	move_and_use(game,Fen.CENTRE+Fen.GATHERS.fen_reeds.at)
	var gathered:=Items.count(game.flags,"wickthread")
	var gather_marker:Node3D=group.get_node_or_null("FenGather_fen_reeds")
	check(gather_marker!=null and not gather_marker.visible,"Gather marker hides")
	check("fen_reeds" in game.flags.chests and not Fen.gather(game.flags,"fen_reeds") and Items.count(game.flags,"wickthread")==gathered,"One-time gathering")
	move_and_use(game,Fen.CENTRE+Fen.GATHERS.fen_resin.at)
	var rep:int=game.flags.sky_rep
	kill(game,"wick_west")
	check(game.flags.sky_rep==rep,"Fen does not grant Cloudgrove reputation")
	check(Fen.defeated(game.flags)==["wick_west"] and not Fen.record(game.flags,"wick_west"),"Actual death and duplicate encounter rejection")
	move_and_use(game,Fen.landing())
	check(foes(game).is_empty() and game.enemies.size()==base_count and not world.region_stream.live.has("willowmere_fen"),"Eviction unregisters enemies")
	check(game.load_game() and Fen.defeated(game.flags)==["wick_west"] and not Willow.holds(game.player.global_position),"Quest survives reload at mainland dock")
	move_and_use(game,Willow.FERRY)
	move_and_use(game,Fen.GATE)
	check(foes(game).size()==foe_total and game.enemies.size()==base_count+foe_total,"Re-entry no duplicate nodes")
	for id in Fen.FOES:
		kill(game,id)
	check(Fen.phase(game.flags)==2 and Fen.all_defeated(game.flags,Fen.CHAPTER_REQUIRED),"All four required encounters")
	check(not Fen.choose(game.flags,"share"),"Choice gated until sluices")
	for id in Fen.SLUICES:
		move_and_use(game,Fen.CENTRE+Fen.SLUICES[id])
	check(Fen.sluices(game.flags).size()==2,"Both actual sluice interactions")
	var current_group:Node3D=world.region_stream.live.willowmere_fen.root
	var repair_w:Node3D=current_group.get_node_or_null("FenRepair_west")
	var repair_e:Node3D=current_group.get_node_or_null("FenRepair_east")
	check(repair_w!=null and repair_e!=null and repair_w.visible and repair_e.visible,"Repair markers reflect state")
	var before:int=game.flags.coins
	move_and_use(game,Fen.CENTRE+Fen.CHOICES.share)
	check(Fen.phase(game.flags)==3 and game.flags.coins==before+Fen.REWARD and Fen.state(game.flags).choice=="share","Permanent choice and chapter reward")
	check(not Fen.choose(game.flags,"preserve") and game.flags.coins==before+Fen.REWARD,"Choice/reward exactly once")
	check(game.chorling_available("lilychime"),"Regional companion unlock")
	move_and_use(game,game.chorlings.lilychime.global_position)
	check("lilychime" in game.flags.chorlings and game.flags.companion=="lilychime","Real Dewberry befriending")
	check(is_equal_approx(Profiles.bonus(game.flags,"ward"),.03),"Regional passive")
	Items.add(game.flags,"wickthread",2)
	Items.add(game.flags,"lantern_amber",1)
	var broth:=Items.count(game.flags,"lantern_broth")
	game.hud.windows.practice_profession("willow_cook")
	check(Items.count(game.flags,"lantern_broth")==broth+1 and Prof.count(game.flags,"willow_cook")==1,"Regional recipe")
	move_and_use(game,Fen.STATION)
	check(Fen.patrol(game.flags) and not Fen.claim_patrol(game.flags),"Patrol accepts and cannot claim early")
	for e in foes(game):
		e.reset()
	var enemy:Node=foes(game)[0]
	game.player.global_position=enemy.home+Vector3(0,0,2)
	enemy.target=game.player
	game.player.mana=1.0
	game.chorlings.lilychime.act_cd=0.0
	check(game.command_chorling() and game.player.mana>1.0 and Profiles.bond(game.flags,"lilychime")==1,"Lilychime combat assist")
	for id in Fen.FOES:
		kill(game,id)
	var reward:int=game.flags.coins
	move_and_use(game,Fen.STATION)
	check(Fen.patrols(game.flags)==1 and not Fen.patrol(game.flags) and game.flags.coins==reward+Fen.PATROL_REWARD,"Repeatable patrol reward")
	check(not Fen.claim_patrol(game.flags),"No duplicate patrol claim")
	game.player.level=14
	game.player.refresh_stats()
	check(Journey.accept(game.flags,"siltvault",game.player.level),"Vault expedition acceptance")
	var vault:Dictionary=Zones.DUNGEONS.siltvault
	var clear_before:int=game.flags.dungeons.get("siltvault",0)
	move_and_use(game,vault.door)
	check(game.dungeon.inside() and game.dungeon.id=="siltvault" and game.dungeon.floor_no==1 and game.dungeon.expedition_modifier=="lanes","Actual vault entry")
	check(world.region_stream.current=="dungeon:siltvault" and foes(game).is_empty(),"Vault streams in, Fen evicted")
	for floor in range(1,4):
		check(game.dungeon.floor_no==floor,"Vault floor %d"%floor)
		for foe in game.dungeon.foes:
			foe.take_damage(999999.0,"none",game.player)
		game.dungeon._process(.1)
		check(game.dungeon.cleared,"Actual floor clear")
		if floor<3:
			move_and_use(game,game.dungeon.stair())
	check(int(game.flags.dungeons.get("siltvault",0))==clear_before+1 and Journey.ready(game.flags),"Final vault clear and contract")
	move_and_use(game,game.dungeon.exit_spot())
	check(not game.dungeon.inside() and world.region_stream.current=="willowmere_fen" and foes(game).size()==foe_total,"Vault exit restores Fen")
	check(Fen.transaction(game,func():return Journey.claim(game.flags)) and not Journey.claim(game.flags),"Vault expedition exact-once reward")
	check(not Fen.heritage_ready(game.flags),"Heritage requires festival")
	game.flags.willow_festival=true
	check(Fen.heritage_ready(game.flags),"Heritage unlock after chapter and vault")
	check(not Fen.claim_heritage(game.flags,"preserve"),"Wrong shrine cannot claim")
	var legacy_coins:int=game.flags.coins
	var legacy_thread:int=Items.count(game.flags,"wickthread")
	move_and_use(game,Fen.CENTRE+Fen.CHOICES.share)
	check(game.flags.get("willow_heritage",false) and game.flags.coins==legacy_coins+120 and Items.count(game.flags,"wickthread")==legacy_thread+3,"Actual heritage reward")
	check(not Fen.claim_heritage(game.flags,"share"),"Heritage exact once")
	var old:Dictionary=game.flags.duplicate(true)
	var file:=FileAccess.open(qa.path_join("blocker"),FileAccess.WRITE)
	check(file!=null,"Blocker file writable")
	if file!=null:
		file.store_string("file blocks directory")
		file.close()
	var path:String=game.save_path
	game.save_path=qa.path_join("blocker/save.json")
	check(not Fen.transaction(game,func():return Fen.begin_patrol(game.flags)) and game.flags==old,"Failed save rollback")
	game.save_path=path
	check(game.save_game() and game.load_game() and Fen.phase(game.flags)==3 and Fen.patrols(game.flags)==1 and game.flags.companion=="lilychime" and game.flags.willow_heritage,"Full persisted chapter and friendship")
	var data:=Save.read(path)
	if not data.flags.get("willowmere_journey") is Dictionary:
		data.flags.willowmere_journey={"phase":3,"choice":"share","sluices":["west","east"]}
	data.flags.willowmere_journey.defeated=["shell","shell"]
	check(not Save.valid(data),"Reject duplicate saved encounter")
	print("REN08_LIVING_KINGDOM mode=",("Lite" if Lite.on() else "Full")," nodes=",nodes," foes=",foe_total," reachable_cells=",routes.size()," failures=",fails)
	world.queue_free()
	await process_frame
	quit(0 if fails==0 else 1)
