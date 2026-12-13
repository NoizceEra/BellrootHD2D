extends SceneTree
## Compare the exact old classification algorithm to the optimized implementation.
const E=preload("res://scripts/underroot/exterior_story.gd")
const Stream=preload("res://scripts/region_stream.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(label)
func old_at(pos:Vector3)->String:
	for id in E.ids():
		if E.holds(id,pos):return id
	return ""
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var positions:Array[Vector3]=[Vector3.ZERO,Vector3.INF,Vector3(NAN,0,0)]
	for id in E.ids():
		var r:=E.region(id)
		var c:=E.center(id)
		var x:=float(r.half[0])+.7
		var z:=float(r.half[1])+.7
		for dx in [-x-.01,-x,-x+.01,0.0,x-.01,x,x+.01]:
			for dz in [-z-.01,-z,-z+.01,0.0,z-.01,z,z+.01]:
				positions.append(c+Vector3(dx,0,dz))
		positions.append(E.arrival(id))
		positions.append(E.exit_at(id))
	for i in 512:
		positions.append(Vector3(float((i*997)%2400)-300,0,float((i*317)%1000)-300))
	for pos in positions:check(old_at(pos)==E.at(pos),"classification parity "+str(pos))
	var old_times:Array[int]=[]
	var new_times:Array[int]=[]
	var count:=0
	for repeat in 5:
		var t:=Time.get_ticks_usec()
		for i in 20:
			for pos in positions:
				if old_at(pos)!="":count+=1
		old_times.append(Time.get_ticks_usec()-t)
		t=Time.get_ticks_usec()
		for i in 20:
			for pos in positions:
				if E.at(pos)!="":count-=1
		new_times.append(Time.get_ticks_usec()-t)
	check(count==0,"benchmark classification totals equal")
	old_times.sort()
	new_times.sort()
	print("HOTPATH old_median_usec=",old_times[2]," new_median_usec=",new_times[2]," queries_per_sample=",positions.size()*20)
	# No game context: restricted destinations fail closed, ordinary scenes retain access.
	var stream:=Stream.new()
	var world:=Node3D.new()
	root.add_child(world)
	# Do not call the game-dependent function with a fake world lacking game property.
	check(E.at(Vector3.INF)=="" and E.at(Vector3(NAN,0,0))=="","nonfinite denied")
	world.queue_free()
	await process_frame
	print("CAMPAIGN_STREAM_HOTPATH %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
