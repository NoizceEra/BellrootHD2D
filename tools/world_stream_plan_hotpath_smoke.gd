extends SceneTree
## Exact legacy planning comparator and rendered-node properties (headless geometry, not FPS).
const Stream:=preload("res://scripts/world_stream.gd")
const Lite:=preload("res://scripts/lite.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: ",label)
func _initialize()->void:call_deferred("run")
func legacy_plan(stream:RefCounted,pos:Vector3)->Array[int]:
	var expected:Array[int]=[]
	for i in stream.candidates(pos):
		if not stream.live.has(i) and stream._distance(pos,stream.records[i].center)<=58.0*58.0:
			expected.append(i)
	expected.sort_custom(func(a,b):return stream._distance(pos,stream.records[a].center)<stream._distance(pos,stream.records[b].center))
	return expected
func run()->void:
	var world:=Node3D.new()
	root.add_child(world)
	var stream:=Stream.new()
	stream.setup(world)
	var mesh:=BoxMesh.new()
	var factory:=func():return mesh
	# Dense but deterministic grid, exact duplicate centers, load-radius boundary,
	# negative cells and variable y (planning is x/z only).
	for z in range(-20,21):
		for x in range(-20,21):
			var p:=Vector3(x*11.0,0,z*11.0)
			stream.register_patch(p,[Transform3D(Basis.IDENTITY,p)],factory,false)
	for p in [Vector3(58,0,0),Vector3(-58,0,0),Vector3(0,0,58),Vector3(0,4,-58),Vector3(58.01,0,0),Vector3.ZERO,Vector3(0,10,0)]:
		stream.register_patch(p,[Transform3D(Basis.IDENTITY,p)],factory,false)
	var points:Array[Vector3]=[Vector3.ZERO,Vector3(0,100,0),Vector3(24,0,-24),Vector3(-24,0,24),Vector3(300,0,300),Vector3(-300,0,300)]
	var rng:=RandomNumberGenerator.new()
	rng.seed=3201
	for i in 500:
		points.append(Vector3(rng.randf_range(-250.0,250.0),rng.randf_range(-40.0,40.0),rng.randf_range(-250.0,250.0)))
	var pairs:=0
	for pos in points:
		var expected:=legacy_plan(stream,pos)
		stream._plan(pos)
		check(stream.pending==expected,"exact order at "+str(pos))
		check(stream.last_candidates==stream.candidates(pos).size(),"candidate statistic")
		check(stream.last_center==pos,"center statistic")
		pairs+=expected.size()
	# Cached keys must not become stale when a new destination is planned.
	# Use the same exact dense schedule for three paired, alternating passes.
	var old_times:Array[int]=[]
	var new_times:Array[int]=[]
	for rep in 3:
		if rep%2==0:
			var start:=Time.get_ticks_usec()
			for pos in points:legacy_plan(stream,pos)
			old_times.append(Time.get_ticks_usec()-start)
			start=Time.get_ticks_usec()
			for pos in points:stream._plan(pos)
			new_times.append(Time.get_ticks_usec()-start)
		else:
			var start:=Time.get_ticks_usec()
			for pos in points:stream._plan(pos)
			new_times.append(Time.get_ticks_usec()-start)
			start=Time.get_ticks_usec()
			for pos in points:legacy_plan(stream,pos)
			old_times.append(Time.get_ticks_usec()-start)
	# Full normal update budget and exact live exclusion/order at home.
	Lite.cached=0
	stream.update(Vector3.ZERO,true)
	var first:=stream.live.size()
	check(first>0,"normal immediate builds")
	stream._plan(Vector3.ZERO)
	check(stream.pending==legacy_plan(stream,Vector3.ZERO) and stream.pending.is_empty(),"live patches excluded")
	stream.update(Vector3(190,0,190),true)
	check(stream.unloads>=first,"far travel evicts original patches")
	stream.update(Vector3.ZERO,true)
	check(stream.live.size()==first,"return rebuilds same home residency")
	for id in stream.live:
		var node:MultiMeshInstance3D=stream.live[id]
		check(node.visibility_range_end==58.0 and node.visibility_range_end_margin==6.0,"standard range")
		check(node.position==stream.records[id].center,"same transforms origin")
		check(node.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"same shadow mode")
	# New isolated geometry for standard and Lite, small and large spread.
	for lite in [0,1]:
		Lite.cached=lite
		var sample:=Stream.new()
		sample.setup(world)
		var p:=Vector3(6,0,-3)
		var transforms:Array[Transform3D]=[Transform3D(Basis(Vector3.UP,0.6).scaled(Vector3(1,2,1)),p+Vector3(2,0,4)),Transform3D(Basis.IDENTITY,p+Vector3(-5,0,3))]
		sample.register_patch(p,transforms,factory,false)
		sample._make(0)
		var node:MultiMeshInstance3D=sample.live[0]
		var spread:=0.0
		var expected_aabb:=AABB()
		for i in transforms.size():
			var t:=transforms[i]
			spread=maxf(spread,Vector2(t.origin.x-p.x,t.origin.z-p.z).length())
			t.origin-=p
			var instance_aabb:=t*mesh.get_aabb()
			expected_aabb=instance_aabb if i==0 else expected_aabb.merge(instance_aabb)
		# Godot's headless dummy RS has no instance buffer; use the explicit
		# authored custom AABB for standard, and the same original Lite predicate.
		check(node.position==p and node.multimesh.instance_count==transforms.size(),"geometry residency")
		if lite==1:
			check(node.visibility_range_end==42.0-minf(spread,14.0) or node.visibility_range_end==58.0,"Lite original range")
			if node.visibility_range_end==58.0:
				check(node.custom_aabb==expected_aabb and node.visibility_range_end_margin==6.0,"large Lite fallback")
			else:
				check(node.visibility_range_end_margin==4.0,"Lite original margin")
		else:
			check(node.custom_aabb==expected_aabb and node.visibility_range_end==58.0 and node.visibility_range_end_margin==6.0,"standard exact transformed AABB")
	Lite.cached=-1
	old_times.sort();new_times.sort()
	print("WORLD_STREAM_PLAN_HOTPATH ",JSON.stringify({"checks":checks,"failures":failures,"queries":points.size(),"sorted_candidates":pairs,"legacy_us":old_times,"candidate_us":new_times,"home_patches":first}))
	world.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
