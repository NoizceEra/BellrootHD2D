extends SceneTree
const Main=preload("res://main.tscn")
const Cloud=preload("res://scripts/cloudgrove.gd")
const Zones=preload("res://scripts/zones.gd")
const Rooms=preload("res://scripts/interiors.gd")
func _initialize()->void:
	call_deferred("_run")
func fail(msg:String)->void:
	push_error(msg)
	quit(1)
func _run()->void:
	var world=Main.instantiate()
	root.add_child(world)
	var game=world.game
	var stream=world.region_stream
	var initial:Dictionary=stream.stats()
	var eager:bool="--qa-eager-regions" in OS.get_cmdline_user_args()
	if initial.active!=(8 if eager else 0):
		fail("Initial region residency "+str(initial))
		return
	var nodes:=int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var memory:=int(Performance.get_monitor(Performance.MEMORY_STATIC))
	var lamps:int=world.lamps.size()
	var stages:Dictionary=world.startup_stages.duplicate()
	var start:=Time.get_ticks_usec()
	var checks:=0
	var home:Vector3=game.player.position
	var cloud_first:=0
	for cycle in 2:
		game.flags.sky="tie" if cycle==0 else "free"
		Cloud.apply(world,game.flags.sky)
		game.dungeon._move(Cloud.landing())
		await physics_frame
		await physics_frame
		if not stream.live.has("cloudgrove") or (not eager and stream.live.size()!=1):
			fail("Cloudgrove not ready")
			return
		if cycle==0:
			cloud_first=stream.live.cloudgrove.root.get_child_count()
		for side in ["tie","free"]:
			var props:=get_nodes_in_group("cg_"+side)
			if props.is_empty() or not props.all(func(n):return n.visible==(game.flags.sky==side)):
				fail("Cloudgrove quest dressing mismatch")
				return
		game.dungeon._move(Rooms.entry_spot("silverwind_herbarium"))
		if not stream.live.has("cloudgrove") or not world.room_stream.live.has("silverwind_herbarium"):
			fail("Indoor kingdom transition")
			return
		game.dungeon._move(home)
		await process_frame
		if not eager and (not stream.live.is_empty() or world.lamps.size()!=lamps):
			fail("Kingdom eviction or lamps leaked")
			return
		checks+=1
	for id in Zones.DUNGEONS:
		var center:Vector3=Zones.arena(id)
		game.dungeon._move(center+Vector3(0,0,2.5))
		await physics_frame
		await physics_frame
		if not stream.live.has("dungeon:"+id) or (not eager and stream.live.size()!=1):
			fail("Arena absent "+id)
			return
		var space=world.get_world_3d().direct_space_state
		var q:=PhysicsPointQueryParameters3D.new()
		q.position=center+Vector3(0,.8,-8.4)
		if not space.intersect_point(q).any(func(hit):return hit.collider is StaticBody3D):
			fail("Missing arena collision "+id)
			return
		game.dungeon._move(home)
		await process_frame
		if not eager and (not stream.live.is_empty() or world.lamps.size()!=lamps):
			fail("Arena eviction or lamps leaked "+id)
			return
		checks+=1
	var report:Dictionary={"mode":"eager" if eager else "stream","initial":initial,"final":stream.stats(),"initial_nodes":nodes,"static_memory":memory,"startup_stages_usec":stages,"cloud_direct_nodes":cloud_first,"transition_checks":checks,"walkthrough_usec":Time.get_ticks_usec()-start}
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/qa/pseries3"))
	var file:=FileAccess.open("res://build/qa/pseries3/regions-"+report.mode+".json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"  "))
	file.close()
	print("PSERIES_REGIONS_PASS ",JSON.stringify(report))
	world.queue_free()
	await process_frame
	quit(0)
