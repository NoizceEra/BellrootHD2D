extends SceneTree
## Frozen pre-W28 interaction oracle. State combinations and local points below
## are comparison fixtures only; the actual starter save/movement is separate.
const Tales=preload("res://scripts/side_tales.gd")
const Weather=preload("res://scripts/weather.gd")
class ProbeGame extends Node:
	var player:Node3D
	var flags:Dictionary={}
var checks:=0
var failures:=0
var digest:=HashingContext.new()

func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:
		failures+=1
		if failures<10:push_error("SIDE_TALE_FAIL "+msg)

func reference(game:Node)->Array:
	if not is_instance_valid(game.player):return []
	for quest in Tales.QUESTS:
		if not Tales.unlocked(game.flags,quest):continue
		var at:=Tales.stage(game.flags,quest)
		if at<quest.steps.size() and game.player.global_position.distance_to(quest.steps[at][0])<=Tales.RADIUS:
			return [quest,at]
	return []

func signature(result:Array)->String:
	return "" if result.is_empty() else "%s:%d"%[result[0].id,result[1]]

func compare(game:Node,point:Vector3)->void:
	game.player.position=point
	var expected:=reference(game)
	var actual:=Tales._find(game)
	check(actual==expected,"position "+str(point))
	var prompt:="" if expected.is_empty() else "[E]  Side quest: "+str(expected[0].steps[expected[1]][1])
	check(Tales.prompt(game)==prompt,"prompt "+str(point))
	digest.update((signature(actual)+"|"+prompt+"\n").to_utf8_buffer())

func _initialize()->void:call_deferred("_run")

func _run()->void:
	digest.start(HashingContext.HASH_SHA256)
	var rng:=RandomNumberGenerator.new()
	rng.seed=28028
	var game:=ProbeGame.new()
	root.add_child(game)
	game.player=Node3D.new()
	game.add_child(game.player)
	var filler:Array=[]
	for i in 350:filler.append("independent_side_tale_test_%d"%i)
	var sites:Array[Vector3]=[]
	var all_needs:Array=filler.duplicate()
	var all_after:Dictionary={}
	for quest in Tales.QUESTS:
		for step in quest.steps:sites.append(step[0])
		for key in quest.needs:
			if not key in all_needs:all_needs.append(key)
		if quest.after!="":all_after[quest.after]={"done":true}
	var cases:Array=[{},{"chests":null},{"chests":filler.duplicate()},{"chests":all_needs.duplicate(),"quests":all_after.duplicate(true)}]
	for quest in Tales.QUESTS:
		for stage in range(quest.steps.size()+1):
			var flags:Array=all_needs.duplicate()
			for i in stage:flags.append(Tales.step_key(quest,i))
			cases.append({"chests":flags,"quests":all_after.duplicate(true)})
		var sparse:Array=all_needs.duplicate()
		if quest.steps.size()>1:sparse.append(Tales.step_key(quest,1))
		cases.append({"chests":sparse,"quests":all_after.duplicate(true)})
		# Explicitly reject a missing gate despite arriving at its active site.
		var locked:Array=all_needs.duplicate()
		for key in quest.needs:locked.erase(key)
		var incomplete:=all_after.duplicate(true)
		if quest.after!="":incomplete[quest.after]={"done":false}
		cases.append({"chests":locked,"quests":incomplete})
	for state in cases:
		game.flags=state
		var before:=game.flags.duplicate(true)
		for point in sites:
			for off in [Vector3.ZERO,Vector3(1.499,0,0),Vector3(1.5,0,0),Vector3(-1.501,0,0),Vector3(0,1.5,0),Vector3(0,0,-1.5),Vector3(.8,.8,.8)]:
				compare(game,point+off)
		for i in 24:compare(game,Vector3(rng.randf_range(-150,1450),rng.randf_range(-4,4),rng.randf_range(-220,500)))
		check(game.flags==before,"no flag writes")
	for point in [Vector3(NAN,0,0),Vector3(INF,0,0),Vector3(0,0,NAN),Vector3(1e12,0,1e12),Vector3(-1e12,0,-1e12)]:compare(game,point)
	var bench:Array[Vector3]=[]
	for i in 3000:bench.append(Vector3(rng.randf_range(-20,20),0,rng.randf_range(-20,20)))
	bench.append_array(sites)
	game.flags={"chests":all_needs.duplicate(),"quests":all_after.duplicate(true)}
	# Exercise later-stage lookups with realistic sparse and completed quests.
	for quest in Tales.QUESTS:
		for i in range(quest.steps.size()-1):game.flags.chests.append(Tales.step_key(quest,i))
	var old_times:Array[int]=[]
	var new_times:Array[int]=[]
	var sums:Array[int]=[]
	for trial in 7:
		for old in ([true,false] if trial%2==0 else [false,true]):
			var n:=0
			var start:=Time.get_ticks_usec()
			for point in bench:
				game.player.position=point
				n+=reference(game).size() if old else Tales._find(game).size()
			var elapsed:=Time.get_ticks_usec()-start
			if old:old_times.append(elapsed)
			else:new_times.append(elapsed)
			sums.append(n)
	for n in sums:check(n==sums[0],"paired checksum")
	old_times.sort();new_times.sort()
	print("SIDE_TALE_TIMING calls=",bench.size()," reference_us=",JSON.stringify(old_times)," actual_us=",JSON.stringify(new_times)," median_reference_us=",old_times[3]," median_actual_us=",new_times[3])
	print("SIDE_TALE_PARITY quests=",Tales.QUESTS.size()," sites=",sites.size()," cases=",cases.size()," checks=",checks)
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
	g.new_game("bow","SideTalesQA")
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
	check(Tales._find(g)==reference(g),"initial actual side query")
	g.player.touch_input=Vector2(-.8,0)
	for i in 35:await physics_frame
	g.player.touch_input=Vector2.ZERO
	for i in 5:await physics_frame
	var after:Vector3=g.player.global_position
	check(after.distance_to(before)>.4 and after.distance_to(before)<4.0,"actual touch movement")
	check(Tales._find(g)==reference(g),"moved actual side query")
	check(g.flags.quests==initial_flags.quests and g.flags.bag==initial_flags.bag and g.player.level==1 and g.player.hp==initial_hp,"no progression mutation")
	check(Weather.zone_at(after)==initial_zone,"same weather territory")
	print("SIDE_TALE_ENTRY moved_m=",after.distance_to(before)," zone=",initial_zone," world_children=",world.get_child_count())
	world.queue_free()
	await process_frame
	print("SIDE_TALE_RESULT checks=",checks," failures=",failures," digest=",digest.finish().hex_encode())
	quit(0 if failures==0 else 1)
