extends SceneTree
const Stream:=preload("res://scripts/world_stream.gd")
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var world:=Node3D.new()
	root.add_child(world)
	var stream:=Stream.new()
	stream.setup(world)
	var mesh:=BoxMesh.new()
	var factory:=func():return mesh
	# Synthetic expansion pressure: only local visual patches should allocate.
	for i in range(4096):
		var p:=Vector3(float(i%64)*24.0,0,float(i/64)*25.0)
		stream.register_patch(p,[Transform3D(Basis.IDENTITY,p)],factory,false)
	var p:=Vector3.ZERO
	var prior:=0
	var calls:=0
	while calls<64:
		stream.update(p)
		var current:=stream.loads
		if current-prior>Stream.MAX_BUILDS:
			push_error("Patch build budget exceeded")
			quit(1)
			return
		prior=current
		calls+=1
		if stream.pending.is_empty():
			break
	if stream.live.size()<=0 or stream.live.size()>64 or not stream.pending.is_empty():
		quit(1)
		return
	var first:=stream.live.size()
	stream.update(Vector3(1440,0,1500),true)
	if stream.unloads<first or stream.live.size()>64:
		quit(1)
		return
	print("PSERIES_BUDGET_PASS 4096 registered patches; initial=",first," destination=",stream.live.size()," incremental calls=",calls)
	world.queue_free()
	await process_frame
	quit(0)
