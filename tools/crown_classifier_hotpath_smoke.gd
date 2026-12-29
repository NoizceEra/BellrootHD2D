extends SceneTree
## Frozen independent reference for the pre-W21 rectangle construction/order.
## Native headless compiled Web pack test, not physical-device FPS.
const Outer = preload("res://scripts/lebellia_outskirts.gd")
const Ring = preload("res://scripts/lebellia_ring.gd")
const Weather = preload("res://scripts/weather.gd")
var checks := 0
var failures := 0
func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		if failures < 10: push_error("CROWN_CLASSIFIER_FAIL " + message)
func reference_outer(pos: Vector3)->String:
	if not is_finite(pos.x) or not is_finite(pos.z): return ""
	for id in Outer.IDS:
		var c: Vector3 = Outer.LAYOUT[id].centre
		if Rect2(Vector2(c.x,c.z)-Outer.SIZE*.5, Outer.SIZE).has_point(Vector2(pos.x,pos.z)): return id
	return ""
func reference_ring(pos: Vector3)->String:
	if not pos.is_finite(): return ""
	for id in Ring.IDS:
		var c: Vector3 = Ring.DATA[id][1]
		if Rect2(Vector2(c.x,c.z)-Ring.SIZE/2, Ring.SIZE).has_point(Vector2(pos.x,pos.z)): return id
	return ""
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var points: Array[Vector3] = [Vector3.ZERO, Vector3.INF, Vector3(NAN,0,0),Vector3(0,0,NAN),Vector3(560,NAN,0),Vector3(320,NAN,0),Vector3(560,INF,0),Vector3(320,-INF,0),Vector3(-1e30,0,1e30)]
	for script in [Outer,Ring]:
		for id in script.IDS:
			var box: Rect2=script.bounds(id)
			# Every min/max boundary, inside/outside increments, nonzero heights.
			for x in [box.position.x-1,box.position.x-.0001,box.position.x,box.position.x+.0001,box.get_center().x,box.end.x-.0001,box.end.x,box.end.x+.0001,box.end.x+1]:
				for z in [box.position.y-1,box.position.y-.0001,box.position.y,box.position.y+.0001,box.get_center().y,box.end.y-.0001,box.end.y,box.end.y+.0001,box.end.y+1]:
					for y in [-100,0,33,NAN,INF]:
						points.append(Vector3(x,y,z))
	var rng:=RandomNumberGenerator.new()
	rng.seed=20261229
	for i in 16000:
		points.append(Vector3(rng.randf_range(-300,1400),rng.randf_range(-35,35),rng.randf_range(-350,500)))
	for i in 4000:
		points.append(Vector3(float(i%300)-20,0,float(i%100)-50))
	var digest:=HashingContext.new()
	digest.start(HashingContext.HASH_SHA256)
	for p in points:
		var outer:=Outer.at(p)
		var ring:=Ring.at(p)
		check(outer==reference_outer(p),"outer "+str(p))
		check(ring==reference_ring(p),"ring "+str(p))
		var zone:=Weather.zone_at(p)
		digest.update((outer+"|"+ring+"|"+zone+"\n").to_utf8_buffer())
	var checksum:=digest.finish().hex_encode()
	print("CROWN_CLASSIFIER_PARITY points=",points.size()," checks=",checks," digest=",checksum)
	# Same-process alternate ordering resists cache and warm-up effects. Sample
	# all mainland coordinates (dominant repeated empty path) plus all edges.
	var bench: Array[Vector3]=points.slice(points.size()-4000)
	bench.append_array(points.slice(0,4059))
	var ref_times: Array[int]=[]
	var actual_times: Array[int]=[]
	var counts: Array[int]=[]
	for trial in 5:
		for reference in ([true,false] if trial%2==0 else [false,true]):
			var count:=0
			var before:=Time.get_ticks_usec()
			for repetition in 4:
				for p in bench:
					var a:=reference_outer(p) if reference else Outer.at(p)
					var b:=reference_ring(p) if reference else Ring.at(p)
					count+=int(a!="")+int(b!="")
			var elapsed:=Time.get_ticks_usec()-before
			if reference: ref_times.append(elapsed)
			else: actual_times.append(elapsed)
			counts.append(count)
	for n in counts: check(n==counts[0],"bench count")
	ref_times.sort()
	actual_times.sort()
	print("CROWN_CLASSIFIER_TIMING query_pairs=",bench.size()*4," reference_us=",JSON.stringify(ref_times)," actual_us=",JSON.stringify(actual_times)," median_reference_us=",ref_times[2]," median_actual_us=",actual_times[2])
	# Exercise the real title scene and normal new-game/save/Continue path, then
	# drive existing touch-input steering on the starter field. No gate grant.
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch) or FileAccess.file_exists(scratch.path_join("hero.json")) or not "--world-url=off" in OS.get_cmdline_user_args():
		quit(2);return
	var world:Node=load("res://main.tscn").instantiate()
	root.add_child(world)
	await process_frame
	var g:Node=world.game
	g.save_path=scratch.path_join("hero.json")
	g.new_game("bow","CrownQA")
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
	check(not g.input_locked() and not g.chat_typing(), "unlocked starter movement")
	var before:Vector3=g.player.global_position
	var initial_zone:=Weather.zone_at(before)
	var initial_hp:float=g.player.hp
	g.player.touch_input=Vector2(-.8,0)
	for i in 35:await physics_frame
	g.player.touch_input=Vector2.ZERO
	for i in 5:await physics_frame
	var after:Vector3=g.player.global_position
	check(after.distance_to(before)>.4 and after.distance_to(before)<4.0,"real touch movement "+str(before)+" "+str(after))
	check(g.player.level==1 and g.player.hp==initial_hp,"no combat/progression mutation")
	check(Weather.zone_at(after)==initial_zone,"same weather territory")
	check(Outer.at(after)=="" and Ring.at(after)=="","mainland movement no false crownland")
	print("CROWN_CLASSIFIER_ENTRY moved_m=",after.distance_to(before)," zone=",initial_zone," world_stream_nodes=",world.get_child_count())
	world.queue_free()
	await process_frame
	print("CROWN_CLASSIFIER_RESULT checks=",checks," failures=",failures)
	quit(0 if failures==0 else 1)
