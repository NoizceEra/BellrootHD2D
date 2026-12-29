extends SceneTree
## Frozen pre-W24 authored trail/fieldwork queries. Test-only flags are local
## dictionaries, never imported into a player. Actual normal entry separately.
const Moments=preload("res://scripts/world_moments.gd")
const Weather=preload("res://scripts/weather.gd")
var checks:=0
var failures:=0
var digest:=HashingContext.new()
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:
		failures+=1
		if failures<10:push_error("MOMENTS_FAIL "+msg)
func reference_count(flags:Dictionary,region:String)->int:
	if not Moments.TRAILS.has(region):return 0
	var n:=0
	for i in Moments.TRAILS[region].steps.size():
		if "clue_%s_%d" % [region,i] in flags.get("chests",[]):n+=1
	return n
func reference_clue(p:Vector3,flags:Dictionary,reach:float)->Array:
	for region in Moments.TRAILS:
		var index:=reference_count(flags,region)
		var steps:Array=Moments.TRAILS[region].steps
		if index<steps.size() and p.distance_to(steps[index].at)<=reach:
			return [region,reference_count(flags,region)]
	return []
func reference_recollection(p:Vector3,flags:Dictionary,reach:float)->String:
	for region in Moments.TRAILS:
		var steps:Array=Moments.TRAILS[region].steps
		if reference_count(flags,region)==steps.size() and p.distance_to(steps[-1].at)<=reach:return region
	return ""
func reference_field(p:Vector3,flags:Dictionary,reach:float)->String:
	for region in Moments.FIELDWORK:
		if reference_count(flags,region)==Moments.TRAILS[region].steps.size() and p.distance_to(Moments.FIELDWORK[region].at)<=reach:return region
	return ""
func compare(p:Vector3,flags:Dictionary,reach:float)->void:
	var actual:=[Moments.near_clue(p,flags,reach),Moments.near_recollection(p,flags,reach),Moments.near_fieldwork(p,flags,reach)]
	var expected:=[reference_clue(p,flags,reach),reference_recollection(p,flags,reach),reference_field(p,flags,reach)]
	check(actual==expected,"query parity "+str(p)+" "+str(reach))
	digest.update((str(actual)+"\n").to_utf8_buffer())
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	digest.start(HashingContext.HASH_SHA256)
	var rng:=RandomNumberGenerator.new()
	rng.seed=84241
	var scenery:Array[Vector3]=[]
	for region in Moments.TRAILS:
		for step in Moments.TRAILS[region].steps:
			scenery.append(step.at)
	for site in Moments.FIELDWORK.values():scenery.append(site.at)
	var filler:Array=[]
	for i in 220:filler.append("independent_test_chest_%d"%i)
	var points:Array[Vector3]=[]
	for site in scenery:
		for d in [Vector3.ZERO,Vector3(1.649,0,0),Vector3(1.65,0,0),Vector3(1.651,0,0),Vector3(0,1.65,0),Vector3(0,0,-1.65),Vector3(1.1,0,1.1),Vector3(-1.1,1.1,0),Vector3(1.899,0,0),Vector3(1.9,0,0),Vector3(1.901,0,0)]:
			points.append(site+d)
	# All individual sparse/normal prefix flag configurations; other trails
	# are seeded deterministically to stress actual first-match precedence.
	for region in Moments.TRAILS:
		for mask in 8:
			var flags:Dictionary={"chests":filler.duplicate()}
			for k in Moments.TRAILS:
				var m:=mask if k==region else rng.randi_range(0,7)
				for i in 3:
					if m & (1<<i):flags.chests.append("clue_%s_%d"%[k,i])
			var before:=flags.duplicate(true)
			for site in points:compare(site,flags,1.65)
			for site in scenery:
				for reach in [0.0,1.9,100.0,INF,-1.0,NAN]:compare(site,flags,reach)
			for site in [Vector3(NAN,0,0),Vector3(INF,0,0),Vector3.ZERO]:compare(site,flags,1.65)
			check(flags==before,"queries preserve flags")
	for i in 512:compare(Vector3(rng.randf_range(-30,300),rng.randf_range(-4,4),rng.randf_range(-180,120)),{},1.65)
	var bench:Array[Vector3]=[]
	for i in 1000:bench.append(Vector3(rng.randf_range(-20,20),0,rng.randf_range(-20,20)))
	bench.append_array(scenery)
	var flags:Dictionary={"chests":filler.duplicate()}
	for region in Moments.TRAILS:flags.chests.append("clue_%s_0"%region)
	var old_times:Array[int]=[]
	var new_times:Array[int]=[]
	var sums:Array[int]=[]
	for trial in 5:
		for old in ([true,false] if trial%2==0 else [false,true]):
			var sum:=0
			var start:=Time.get_ticks_usec()
			for site in bench:
				if old:
					sum+=reference_clue(site,flags,1.65).size()+reference_recollection(site,flags,1.65).length()+reference_field(site,flags,1.9).length()
				else:
					sum+=Moments.near_clue(site,flags,1.65).size()+Moments.near_recollection(site,flags,1.65).length()+Moments.near_fieldwork(site,flags,1.9).length()
			var elapsed:=Time.get_ticks_usec()-start
			if old:old_times.append(elapsed)
			else:new_times.append(elapsed)
			sums.append(sum)
	for n in sums:check(n==sums[0],"paired checksum")
	old_times.sort();new_times.sort()
	print("MOMENTS_TIMING calls=",bench.size()*3," reference_us=",JSON.stringify(old_times)," actual_us=",JSON.stringify(new_times)," median_reference_us=",old_times[2]," median_actual_us=",new_times[2])
	print("MOMENTS_PARITY sites=",scenery.size()," flags_cases=",Moments.TRAILS.size()*8," checks=",checks)
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch) or FileAccess.file_exists(scratch.path_join("hero.json")) or not "--world-url=off" in OS.get_cmdline_user_args():
		quit(2);return
	var world:Node=load("res://main.tscn").instantiate()
	root.add_child(world)
	await process_frame
	var g:Node=world.game
	g.save_path=scratch.path_join("hero.json")
	g.new_game("bow","MomentsQA")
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
	compare(before,g.flags,1.65)
	g.player.touch_input=Vector2(-.8,0)
	for i in 35:await physics_frame
	g.player.touch_input=Vector2.ZERO
	for i in 5:await physics_frame
	var after:Vector3=g.player.global_position
	check(after.distance_to(before)>.4 and after.distance_to(before)<4.,"actual touch movement")
	compare(after,g.flags,1.65)
	check(g.flags.quests==initial_flags.quests and g.flags.bag==initial_flags.bag and g.player.level==1 and g.player.hp==initial_hp,"no progression mutation")
	check(Weather.zone_at(after)==initial_zone,"same weather territory")
	print("MOMENTS_ENTRY moved_m=",after.distance_to(before)," zone=",initial_zone," world_children=",world.get_child_count())
	world.queue_free()
	await process_frame
	print("MOMENTS_RESULT checks=",checks," failures=",failures," digest=",digest.finish().hex_encode())
	quit(0 if failures==0 else 1)
