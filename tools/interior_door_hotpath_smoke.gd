extends SceneTree
## Independent pre-W23 frozen exterior action and room geometry. Every
## authored entry, overlap, excluded room, SkyFestival stop, and strict
## 3-D reach boundary remains equivalent. Test-only world positions below
## cannot mutate real progression; actual title/create/Continue is separate.
const Rooms=preload("res://scripts/interiors.gd")
const Hidden=preload("res://scripts/hinterland_sites.gd")
const Bark=preload("res://scripts/bark_caverns.gd")
const Festival=preload("res://scripts/cloudgrove_festival.gd")
const Weather=preload("res://scripts/weather.gd")
class PositionOnly extends Node:
	var player:Node3D
var checks:=0
var failures:=0
var digest:=HashingContext.new()
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:
		failures+=1
		if failures<10:push_error("DOOR_FAIL "+msg)
func reference(p:Vector3)->Array:
	var sky:=Festival.outdoor(p)
	if not sky.is_empty():return sky
	for id in Rooms.LIST:
		if Hidden.PASSAGES.has(id) or Bark.ROOMS.has(id):continue
		if p.distance_to(Rooms.LIST[id].door)<1.5:return ["enter",id]
	return []
func reference_room(p:Vector3)->String:
	if not is_finite(p.x) or not is_finite(p.z) or absf(p.z-Rooms.ROOM_Z)>Rooms.D/2.0:return ""
	var keys:=Rooms.LIST.keys()
	for i in keys.size():
		if absf(p.x-float(i)*Rooms.SPACING)<=Rooms.W/2.0:return keys[i]
	return ""
func compare_action(mock:Node,p:Vector3)->void:
	check(reference_room(p)=="","outdoor sample")
	mock.player.global_position=p
	var actual:=Rooms.action(mock)
	var expected:=reference(p)
	check(actual==expected,"outside action "+str(p)+" expected "+str(expected)+" actual "+str(actual))
	digest.update((str(p)+"|"+str(actual)+"\n").to_utf8_buffer())
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	digest.start(HashingContext.HASH_SHA256)
	var mock:=PositionOnly.new()
	root.add_child(mock)
	mock.player=Node3D.new()
	mock.add_child(mock.player)
	var exterior:Array[Vector3]=[]
	for id in Rooms.LIST:
		var base:Vector3=Rooms.LIST[id].door
		# 3-D strict contact, cardinal + diagonals, exact boundary/cell edges.
		for offset in [Vector3.ZERO,Vector3(1.499,0,0),Vector3(1.5,0,0),Vector3(1.501,0,0),Vector3(-1.499,0,0),Vector3(-1.5,0,0),Vector3(-1.501,0,0),Vector3(0,0,1.499),Vector3(0,0,1.5),Vector3(0,0,1.501),Vector3(0,0,-1.499),Vector3(0,0,-1.5),Vector3(0,0,-1.501),Vector3(0,1.499,0),Vector3(0,1.5,0),Vector3(0,1.501,0),Vector3(0,-1.499,0),Vector3(0,-1.5,0),Vector3(0,-1.501,0),Vector3(1,0,1),Vector3(1.06,0,1.06),Vector3(1.1,0,1.1),Vector3(-1.06,0,-1.06),Vector3(1,1,0),Vector3(1,1.1,0)]:
			exterior.append(base+offset)
		for dx in [-2.0,-1.5,-.75,0,.75,1.5,2.0]:
			for dz in [-2.0,-1.5,-.75,0,.75,1.5,2.0]:exterior.append(base+Vector3(dx,0,dz))
	var sky_sites:Array=Festival.STOPS.values()+[Festival.CHIMES,Festival.FEAST]
	for base in sky_sites:
		for r in [0.0,1.049,1.05,1.051,1.099,1.1,1.101,1.499,1.5,1.501]:
			for direction in [Vector3.RIGHT,Vector3.LEFT,Vector3.FORWARD,Vector3.BACK,Vector3.UP]:exterior.append(base+r*direction)
	var rng:=RandomNumberGenerator.new()
	rng.seed=912830
	for i in 10000:
		var p:=Vector3(rng.randf_range(-260,1500),rng.randf_range(-3,3),rng.randf_range(-600,300))
		if reference_room(p)=="":exterior.append(p)
	for p in [Vector3(-1e8,0,-1e8),Vector3(1e8,0,1e8),Vector3(0,1e8,0),Vector3(-4.0,0,-4.0),Vector3(-0.0001,0,0.0001)]:exterior.append(p)
	var outdoor_count:=0
	for p in exterior:
		if reference_room(p)!="":continue
		compare_action(mock,p)
		outdoor_count+=1
	var room_count:=0
	for id in Rooms.LIST:
		var i:=Rooms.LIST.keys().find(id)
		var center:=Vector3(Rooms.SPACING*float(i),0,Rooms.ROOM_Z)
		check(Rooms.centre(id)==center,"room center "+id)
		for dx in [-15.,-6.001,-6.,-5.999,0.,5.999,6.,6.001,15.]:
			for dz in [-4.501,-4.5,-4.499,0.,4.499,4.5,4.501]:
				var p:=center+Vector3(dx,8.0,dz)
				var actual:=Rooms.at(p)
				check(actual==reference_room(p),"room bounds "+str(p))
				digest.update((str(p)+"|"+actual+"\n").to_utf8_buffer())
				room_count+=1
	check(Rooms.centre("not-a-room")==Vector3(-Rooms.SPACING,0,Rooms.ROOM_Z),"unknown room center")
	for p in [Vector3(INF,0,Rooms.ROOM_Z),Vector3(-INF,0,Rooms.ROOM_Z),Vector3(NAN,0,Rooms.ROOM_Z),Vector3(0,0,INF),Vector3(0,0,NAN)]:check(Rooms.at(p)=="","nonfinite classifier")
	print("DOOR_PARITY doors=",Rooms.LIST.size()," outdoor=",outdoor_count," interior=",room_count," checks=",checks," digest=",digest.finish().hex_encode())
	# Same-process alternating frozen and actual in a mixed starter/world sample.
	# Actual mock node transform overhead is identical on both sides.
	var bench:Array[Vector3]=[]
	for i in 1000:
		bench.append(Vector3(rng.randf_range(-18,22),0,rng.randf_range(-18,22)))
	for id in Rooms.LIST:
		var p:Vector3=Rooms.LIST[id].door
		if reference_room(p)=="":bench.append(p)
	var old_times:Array[int]=[]
	var new_times:Array[int]=[]
	var sums:Array[int]=[]
	for trial in 5:
		for old in ([true,false] if trial%2==0 else [false,true]):
			var sum:=0
			var start:=Time.get_ticks_usec()
			for rep in 6:
				for p in bench:
					mock.player.global_position=p
					var a:Array=reference(mock.player.global_position) if old else Rooms.action(mock)
					sum+=a.size()
			var elapsed:=Time.get_ticks_usec()-start
			if old:old_times.append(elapsed)
			else:new_times.append(elapsed)
			sums.append(sum)
	for n in sums:check(n==sums[0],"paired action checksum")
	old_times.sort();new_times.sort()
	print("DOOR_TIMING calls=",bench.size()*6," reference_us=",JSON.stringify(old_times)," actual_us=",JSON.stringify(new_times)," median_reference_us=",old_times[2]," median_actual_us=",new_times[2])
	mock.queue_free()
	await process_frame
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch) or FileAccess.file_exists(scratch.path_join("hero.json")) or not "--world-url=off" in OS.get_cmdline_user_args():
		quit(2);return
	var world:Node=load("res://main.tscn").instantiate()
	root.add_child(world)
	await process_frame
	var g:Node=world.game
	g.save_path=scratch.path_join("hero.json")
	g.new_game("bow","DoorQA")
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
	check(Rooms.action(g)==reference(before),"actual starter prompt")
	g.player.touch_input=Vector2(-.8,0)
	for i in 35:await physics_frame
	g.player.touch_input=Vector2.ZERO
	for i in 5:await physics_frame
	var after:Vector3=g.player.global_position
	check(after.distance_to(before)>.4 and after.distance_to(before)<4.,"actual touch movement")
	check(Rooms.action(g)==reference(after),"actual post-move prompt")
	check(g.flags.quests==initial_flags.quests and g.flags.bag==initial_flags.bag and g.player.level==1 and g.player.hp==initial_hp,"no progression mutation")
	check(Weather.zone_at(after)==initial_zone,"same weather territory")
	print("DOOR_ENTRY moved_m=",after.distance_to(before)," zone=",initial_zone," world_children=",world.get_child_count())
	world.queue_free()
	await process_frame
	print("DOOR_RESULT checks=",checks," failures=",failures)
	quit(0 if failures==0 else 1)
