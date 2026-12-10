extends SceneTree
const Rooms=preload("res://scripts/interiors.gd")
const Main=preload("res://main.tscn")
func _initialize()->void:
	call_deferred("_run")
func fail(message: String)->void:
	push_error(message)
	quit(1)
func _run()->void:
	var world=Main.instantiate()
	root.add_child(world)
	var game=world.game
	var stream=world.room_stream
	var first: Dictionary=stream.stats()
	var eager: bool="--qa-eager-rooms" in OS.get_cmdline_user_args()
	if first.active_rooms!=(Rooms.LIST.size() if eager else 0):
		fail("Unexpected initial room count")
		return
	var nodes:=int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var memory:=int(Performance.get_monitor(Performance.MEMORY_STATIC))
	var stages: Dictionary=world.startup_stages.duplicate()
	var started:=Time.get_ticks_usec()
	var checked:=0
	for id in Rooms.LIST:
		var destination:=Rooms.entry_spot(id)
		game.dungeon._move(destination)
		await physics_frame
		await physics_frame
		var group: Node=stream.live.get(id)
		if group==null or group.get_child_count()<10 or not group.is_inside_tree():
			fail("Room missing "+id)
			return
		var space=world.get_world_3d().direct_space_state
		var query:=PhysicsPointQueryParameters3D.new()
		query.collision_mask=1
		query.position=Rooms.centre(id)+Vector3(0,.8,-Rooms.D/2.0-.25)
		if not space.intersect_point(query).any(func(hit):return hit.collider is StaticBody3D):
			fail("Room wall missing "+id)
			return
		query.position=destination+Vector3(0,.5,0)
		if not space.intersect_point(query).is_empty():
			fail("Room entrance blocked "+id)
			return
		game.dungeon._move(Rooms.LIST[id].door+Vector3(0,0,.7))
		if not eager and stream.live.size()>2:
			fail("Room cache exceeded")
			return
		checked+=1
	var before: int=stream.loads
	game.dungeon._move(Rooms.entry_spot("inn"))
	await physics_frame
	if not eager and (stream.loads!=before+1 or stream.unloads<24):
		fail("Evicted room failed to reload")
		return
	var report: Dictionary={"mode":"eager" if eager else "stream","initial_rooms":first,"final_rooms":stream.stats(),"checked_rooms":checked,"initial_node_count":nodes,"initial_static_memory":memory,"startup_stages_usec":stages,"walkthrough_usec":Time.get_ticks_usec()-started}
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/qa/pseries2"))
	var f:=FileAccess.open("res://build/qa/pseries2/rooms-"+report.mode+".json",FileAccess.WRITE)
	if f==null:
		fail("Cannot write room audit report")
		return
	f.store_string(JSON.stringify(report,"  "))
	f.close()
	print("PSERIES_ROOM_PASS ",JSON.stringify(report))
	world.queue_free()
	await process_frame
	quit(0)
