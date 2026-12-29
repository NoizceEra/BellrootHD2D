extends SceneTree
## Frozen pre-W25 _spot query: no cached gameplay flags. Synthetic local
## configurations are parity fixtures only; actual starter save/Continue below.
const Legwork=preload("res://scripts/chapter_legwork.gd")
const Weather=preload("res://scripts/weather.gd")
class ProbeGame extends Node:
	var player:Node3D
	var flags:Dictionary={}
	var ready_vault:=false
	var stage_vault:=0
	func vault_ready()->bool:return ready_vault
	func vault_stage()->int:return stage_vault
var checks:=0
var failures:=0
var digest:=HashingContext.new()

func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:
		failures+=1
		if failures<10:push_error("LEGWORK_FAIL "+msg)

func reference(game:Node)->Array:
	if not is_instance_valid(game.player):return []
	var id:=Legwork.current(game)
	if id=="":return []
	for row in Legwork.open_spots(game.flags,id):
		if game.player.global_position.distance_to(row.at)<=Legwork.RADIUS:return [id,row]
	return []

func compare(game:Node,point:Vector3)->void:
	game.player.position=point
	var actual:=Legwork._spot(game)
	var expected:=reference(game)
	check(actual==expected,"position "+str(point))
	digest.update((str(actual)+"\n").to_utf8_buffer())

func _initialize()->void:call_deferred("_run")

func _run()->void:
	digest.start(HashingContext.HASH_SHA256)
	var rng:=RandomNumberGenerator.new()
	rng.seed=85250
	var game:=ProbeGame.new()
	root.add_child(game)
	game.player=Node3D.new()
	game.add_child(game.player)
	var filler:Array=[]
	for i in 220:filler.append("independent_legwork_test_%d"%i)
	var sites:Array[Vector3]=[]
	for id in Legwork.ACTIVITIES:
		var activity:Dictionary=Legwork.ACTIVITIES[id]
		for row in activity.spots:sites.append(row.at)
		if activity.has("clue"):sites.append(activity.clue.at)
		for row in activity.get("choices",[]):sites.append(row.at)
	var cases:Array=[]
	cases.append([{"chests":filler.duplicate()},false,0])
	var first:Array=filler.duplicate()
	for id in Legwork.CHAPTER_ONE:
		cases.append([{"chests":first.duplicate(),"done":true,"chorus":false},false,0])
		first.append(Legwork.ACTIVITIES[id].done)
	var owed_by_stage:Array =[["lamps"],["night_ask","night_gather","night_round","night_stones","night_draught","night_watch","night_hatch","valves","names"],["hushers","grates","voices"]]
	for s in owed_by_stage.size():
		var flags:Array=filler.duplicate()
		for id in owed_by_stage[s]:
			cases.append([{"chests":flags.duplicate(),"underroot_act":{}},true,s])
			var active:Dictionary=Legwork.ACTIVITIES[id]
			var sparse:=flags.duplicate()
			for j in active.spots.size():
				if j%2==0:sparse.append(Legwork.key(id,j))
			cases.append([{"chests":sparse,"underroot_act":{}},true,s])
			if active.has("choices"):
				var all:=flags.duplicate()
				for j in active.spots.size():all.append(Legwork.key(id,j))
				cases.append([{"chests":all,"underroot_act":{}},true,s])
			flags.append(active.done)
	# Exercise all authored positions against different active states,
	# including every clue/choice, inclusive radius, y-offset and cell edges.
	var hits:=0
	for state in cases:
		game.flags=state[0]
		game.ready_vault=state[1]
		game.stage_vault=state[2]
		var before:=game.flags.duplicate(true)
		var active_id:=Legwork.current(game)
		if active_id!="":hits+=1
		for point in sites:
			compare(game,point)
			compare(game,point+Vector3(1.799,0,0))
			compare(game,point+Vector3(1.8,0,0))
			compare(game,point+Vector3(-1.801,0,0))
			compare(game,point+Vector3(0,1.8,0))
			compare(game,point+Vector3(0,0,-1.8))
			compare(game,point+Vector3(1.0,1.0,1.0))
		for i in 12:compare(game,Vector3(rng.randf_range(-200,1500),rng.randf_range(-4,4),rng.randf_range(-250,500)))
		check(game.flags==before,"no flag writes")
	# Nonfinite/global positions cannot represent a reachable authored spot.
	for point in [Vector3(NAN,0,0),Vector3(INF,0,0),Vector3(0,0,NAN),Vector3(1.0e12,0,1.0e12)]:
		compare(game,point)
	check(hits>20,"real current() selects owed activity")
	# Optional independent cell-superset proof for candidate. Baseline has
	# no filter. Each authored site, even currently locked, must survive.
	var cell_checks:=0
	var legwork_instance:RefCounted=Legwork.new()
	if legwork_instance.has_method("_near_legwork_site"):
		for point in sites:
			for angle in 64:
				var a:=TAU*float(angle)/64.0
				var off:=Vector3(cos(a)*1.8,0,sin(a)*1.8)
				cell_checks+=1
				if (point+off).distance_to(point)<=Legwork.RADIUS and not legwork_instance.call("_near_legwork_site",point+off):
					failures+=1
					if failures<10:push_error("LEGWORK_CELL_FAIL "+str(point+off))
	print("LEGWORK_CELL_SUPERSET checks=",cell_checks)
	var bench:Array[Vector3]=[]
	for i in 1600:bench.append(Vector3(rng.randf_range(-20,20),0,rng.randf_range(-20,20)))
	bench.append_array(sites)
	game.flags={"chests":filler.duplicate(),"underroot_act":{}}
	game.ready_vault=true
	game.stage_vault=1
	var old_times:Array[int]=[]
	var new_times:Array[int]=[]
	var sums:Array[int]=[]
	for trial in 5:
		for old in ([true,false] if trial%2==0 else [false,true]):
			var n:=0
			var start:=Time.get_ticks_usec()
			for point in bench:
				game.player.position=point
				n+=reference(game).size() if old else Legwork._spot(game).size()
			var elapsed:=Time.get_ticks_usec()-start
			if old:old_times.append(elapsed)
			else:new_times.append(elapsed)
			sums.append(n)
	for n in sums:check(n==sums[0],"paired checksum")
	old_times.sort();new_times.sort()
	print("LEGWORK_TIMING calls=",bench.size()," reference_us=",JSON.stringify(old_times)," actual_us=",JSON.stringify(new_times)," median_reference_us=",old_times[2]," median_actual_us=",new_times[2])
	print("LEGWORK_PARITY sites=",sites.size()," state_cases=",cases.size()," active_cases=",hits," checks=",checks)
	game.queue_free()
	await process_frame
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch) or FileAccess.file_exists(scratch.path_join("hero.json")) or not "--world-url=off" in OS.get_cmdline_user_args():
		quit(2);return
	var world:Node=load("res://main.tscn").instantiate()
	root.add_child(world)
	await process_frame
	var g:Node=world.game
	g.save_path=scratch.path_join("hero.json")
	g.new_game("bow","LegworkQA")
	if world.arrival.locked():world.arrival.finish()
	g.hud.close_menus()
	g.hud.dialog_panel.hide()
	check(g.save_game(),"starter save")
	var save_hash:=FileAccess.get_sha256(g.save_path)
	check(g.load_game() and FileAccess.get_sha256(g.save_path)==save_hash,"starter Continue")
	if world.arrival.locked():world.arrival.finish()
	g.hud.close_menus()
	g.hud.dialog_panel.hide()
	for i in 5:await process_frame
	check(not g.input_locked() and not g.chat_typing(),"starter unlocked")
	var before:Vector3=g.player.global_position
	var initial_flags:Dictionary=g.flags.duplicate(true)
	var initial_hp:float=g.player.hp
	var initial_zone:=Weather.zone_at(before)
	check(Legwork._spot(g)==reference(g),"initial real _spot")
	g.player.touch_input=Vector2(-.8,0)
	for i in 35:await physics_frame
	g.player.touch_input=Vector2.ZERO
	for i in 5:await physics_frame
	var after:Vector3=g.player.global_position
	check(after.distance_to(before)>.4 and after.distance_to(before)<4.0,"actual touch movement")
	check(Legwork._spot(g)==reference(g),"real moved _spot")
	check(g.flags.quests==initial_flags.quests and g.flags.bag==initial_flags.bag and g.player.level==1 and g.player.hp==initial_hp,"no progression mutation")
	check(Weather.zone_at(after)==initial_zone,"same weather territory")
	print("LEGWORK_ENTRY moved_m=",after.distance_to(before)," zone=",initial_zone," world_children=",world.get_child_count())
	world.queue_free()
	await process_frame
	print("LEGWORK_RESULT checks=",checks," failures=",failures," digest=",digest.finish().hex_encode())
	quit(0 if failures==0 else 1)
