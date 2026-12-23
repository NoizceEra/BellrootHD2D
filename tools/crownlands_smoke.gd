extends SceneTree
const Main=preload("res://main.tscn")
const R=preload("res://scripts/lebellia_ring.gd")
const L=preload("res://scripts/lebellia.gd")
const Z=preload("res://scripts/zones.gd")
const O=preload("res://scripts/lebellia_outskirts.gd")
const C=preload("res://scripts/underroot/charter.gd")
const U=preload("res://scripts/underroot/routes.gd")
const S=preload("res://scripts/save_store.gd")
var passed:=0
var failed:=0
func check(ok:bool,msg:String)->void:
	if ok:passed+=1
	else:failed+=1;push_error("CROWNLAND_FAIL "+msg)
func _initialize()->void:call_deferred("run")
func clear_at(space:PhysicsDirectSpaceState3D,p:Vector3)->bool:
	var q:=PhysicsPointQueryParameters3D.new()
	q.position=p+Vector3.UP*.7;q.collision_mask=1
	return not space.intersect_point(q).any(func(h):return h.collider is StaticBody3D)
# Actual local collision flood-fill: every dungeon doorway reachable from both ring gates.
func reachable(space:PhysicsDirectSpaceState3D,region:String,start:Vector3,goal:Vector3)->bool:
	var origin:Vector3=R.DATA[region][1]
	var a:=Vector2i(roundi(start.x-origin.x),roundi(start.z-origin.z))
	var b:=Vector2i(roundi(goal.x-origin.x),roundi(goal.z-origin.z))
	var visited:Dictionary={a:true}
	var queue:Array[Vector2i]=[a]
	var cursor:=0
	while cursor<queue.size():
		var p:Vector2i=queue[cursor];cursor+=1
		if p==b:return true
		for step in [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.UP,Vector2i.DOWN]:
			var next:Vector2i=p+step
			if visited.has(next) or absi(next.x)>22 or absi(next.y)>16:continue
			visited[next]=true
			if clear_at(space,origin+Vector3(next.x,0,next.y)):queue.append(next)
	return false
func run()->void:
	var path:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if path.is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":quit(2);return
	var world=Main.instantiate();root.add_child(world)
	await process_frame
	var game=world.game
	game.save_path=path.path_join("underroot-wave03.json")
	if FileAccess.file_exists(game.save_path):quit(2);return
	game.new_game("hammer")
	game.started=true;game.hud.close_menus()
	if world.arrival.locked():world.arrival.finish()
	world.arrival.story_available=false
	game.dungeon._move(L.ARRIVAL)
	await physics_frame
	await physics_frame
	var space=world.get_world_3d().direct_space_state
	for id in R.CITY_GATES:
		var pos:Vector3=R.CITY_GATES[id]
		check(clear_at(space,pos),"capital gate "+id)
		game.dungeon._move(pos)
		check(game.nearby_prompt().contains(R.name_of(id)),"capital prompt "+id)
		game.interact()
		check(R.at(game.player.global_position)==id,"capital entry "+id)
		game.dungeon._move(R.inner_gate(id))
		game.interact()
		check(L.holds(game.player.global_position),"capital return "+id)
		await physics_frame
		await physics_frame
	check(world.find_child("RoyalCanopyRoutes",true,false)!=null,"capital canopy")
	game.dungeon._move(R.arrival(R.CYCLE[0],-1))
	for side in [1,-1]:
		for j in R.CYCLE.size():
			var id:String=R.CYCLE[posmod(side*j,R.CYCLE.size())]
			check(world.region_stream.live.has(id) and world.region_stream.live.size()==1,"stream "+id)
			await physics_frame
			await physics_frame
			if id!="lebellia_rootwalk":
				var scene:Node3D=world.find_child("Crownland_"+id,true,false)
				check(scene!=null,"scene "+id)
				var actor:Sprite3D=scene.find_child("CrownlandCitizen",true,false)
				check(actor!=null and actor.texture.get_size()==Vector2(80,80),"unique costume "+id)
				check(game.shared_presence._map_id()=="","solo map "+id)
				check(game.zone_at(game.player.global_position)==R.name_of(id),"zone "+id)
				var c:Vector3=R.DATA[id][1]
				for x in range(-21,22,2):
					for z in [-1,0,1]:check(clear_at(space,c+Vector3(x,0,z)),"road "+id)
				game.dungeon._move(R.citizen(id))
				check(game.nearby_prompt().contains(R.DATA[id][5]),"dialogue "+id)
				var old:Dictionary=game.flags.duplicate(true)
				game.interact();check(game.flags==old,"no dialogue reward")
				check(game.save_game(),"save")
				var save:Dictionary=S.read(game.save_path)
				check(Vector2(save.pos[0],save.pos[1])==Vector2(L.RETURN.x,L.RETURN.z),"legacy safe")
			var center:Vector3=O.LAYOUT[id].centre if id=="lebellia_rootwalk" else R.DATA[id][1]
			var community=load("res://scripts/lebellia_ring_community.gd")
			var residents=world.find_child("CrownlandCommunity",true,false)
			check(residents!=null and residents.get_child_count()==2,"community "+id)
			for k in 2:
				var pos:Vector3=community.spot(center,k)
				check(clear_at(space,pos),"community walkable "+id)
				game.dungeon._move(pos)
				check(game.nearby_prompt().contains(community.PEOPLE[id][k][0]),"community prompt "+id)
				var before:Dictionary=game.flags.duplicate(true)
				game.interact();check(game.flags==before,"community no reward "+id)
			game.dungeon._move(R.gate(id,side))
			check(not R.target(game.player.global_position).is_empty(),"ring gate "+id)
			game.interact()
			var next:String=R.CYCLE[posmod(side*(j+1),R.CYCLE.size())]
			check(world.region_stream.live.has(next),"ring arrival "+next)
		check(world.region_stream.live.has(R.CYCLE[0]),"complete loop")
	game.dungeon._move(R.BRIDGE)
	check(game.nearby_prompt().contains("conquer"),"seal locked")
	check(not game.underroot_route("underroot_landing"),"no charter bypass")
	for id in game.dungeon.CROWN_DUNGEONS:
		var d:Dictionary=Z.DUNGEONS[id]
		game.dungeon._move(d.door)
		await physics_frame
		await physics_frame
		check(clear_at(space,d.door),"dungeon door "+id)
		var region:=R.at(d.door)
		for side in [-1,1]:check(reachable(space,region,R.arrival(region,side),d.door),"local route to "+id+" from "+str(side))
		game.player.level=int(d.level)-1
		check(not game.dungeon.enter(id),"level gate "+id)
		game.player.level=int(d.level)
		check(game.nearby_prompt().contains(d.name),"dungeon prompt "+id)
		game.interact()
		check(game.dungeon.inside() and game.dungeon.id==id,"enter "+id)
		if not game.dungeon.inside():continue
		for n in range(1,d.floors+1):
			check(game.dungeon.floor_no==n and not game.dungeon.foes.is_empty(),"floor "+id+str(n))
			for f in game.dungeon.foes:f.take_damage(9999999.0,"none")
			game.dungeon._process(.1)
			check(game.dungeon.cleared,"clear "+id+str(n))
			if n<d.floors:
				game.dungeon._move(game.dungeon.stair());game.interact()
		check(int(game.flags.dungeons.get(id,0))==1,"victory "+id)
		game.dungeon._move(game.dungeon.exit_spot());game.interact()
		check(not game.dungeon.inside() and game.player.global_position.distance_to(d.door)<2,"exit "+id)
		print("CROWN_DUNGEON ",id," floors=",d.floors)
	game.dungeon._move(R.BRIDGE)
	check(game.nearby_prompt().contains("Consult"),"charter still required")
	game.interact()
	check(L.nearby(game.player.global_position)=="watch","story desk handoff")
	if U.enabled():
		game.flags.quests["m24_lantern"]={"n":1,"done":true}
		game.flags.testimonies=["lebellia_charter","lebellia_council","lebellia_records"]
		game.flags.chests.append("underroot_test_road_open") # story order: story_chain_smoke
		check(game.accept_underroot_charter(),"real charter acceptance")
		game.hud.close_menus()
		game.dungeon._move(R.BRIDGE)
		check(game.underroot_route_allowed(),"underroot policy")
		check(game.nearby_prompt().contains("Lower Survey Landing"),"bridge open")
		game.interact()
		check(U.at(game.player.global_position)=="underroot_landing" and world.region_stream.live.has("underroot_landing"),"real Underroot arrival")
		game.dungeon._move(U.gate("underroot_landing",false));game.interact()
		check(L.nearby(game.player.global_position)=="watch","existing return")
	check(game.save_game(),"save clears")
	check(game.load_game(),"reload")
	for id in game.dungeon.CROWN_DUNGEONS:check(int(game.flags.dungeons.get(id,0))==1,"persistent clear "+id)
	print("CROWNLANDS ",passed," passed; ",failed," failures; preview=",U.enabled())
	world.queue_free();await process_frame
	quit(0 if failed==0 else 1)
