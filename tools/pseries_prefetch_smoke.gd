extends SceneTree
const Main=preload("res://main.tscn")
const Cloud=preload("res://scripts/cloudgrove.gd")
func _initialize()->void:
	call_deferred("_run")
func fail(msg:String)->void:
	push_error(msg)
	quit(1)
func _run()->void:
	var world=Main.instantiate()
	root.add_child(world)
	var s=world.region_stream
	var home:Vector3=world.player.position
	var ferry:=Vector3(-5.8,0,5.0)
	var lamps:int=world.lamps.size()
	s.prepare_near_ferry(ferry,false)
	if s.prep_root!=null:
		fail("Ineligible prefetch")
		return
	s.prepare_near_ferry(ferry,true)
	if s.prepared_steps!=1 or s.prep_root==null or s.live.has("cloudgrove"):
		fail("Partial scene marked ready")
		return
	s.prepare_near_ferry(Vector3(90,0,0),true)
	await process_frame
	if s.prep_root!=null or not s.live.is_empty() or world.lamps.size()!=lamps:
		fail("Partial cancellation leak")
		return
	for i in 64:
		s.prepare_near_ferry(ferry,true)
		await process_frame
		if s.live.has("cloudgrove"):
			break
	if not s.live.has("cloudgrove") or s.prep_root!=null:
		fail("Prefetch incomplete")
		return
	var root_before:Node=s.live.cloudgrove.root
	# The last deferred build slice must still create the original local
	# citizens and particles after the callable ownership fix.
	if root_before.get_node_or_null("cloudgrove_ecosystem_00")==null or root_before.get_node_or_null("cloudgrove_ecosystem_motes")==null:
		fail("Completed prefetch lost the settlement ecosystem slice")
		return
	var n:int=root_before.get_child_count()
	var before:int=s.prepared_steps
	var start:=Time.get_ticks_usec()
	world.game.dungeon._move(Cloud.landing())
	var transition:=Time.get_ticks_usec()-start
	if s.prepared_steps!=before or s.current!="cloudgrove" or s.live.cloudgrove.root!=root_before or s.live.cloudgrove.root.get_child_count()!=n or n==0:
		fail("Ready scene rebuilt or changed steps %d->%d current=%s children=%d"%[before,s.prepared_steps,s.current,n])
		return
	world.game.dungeon._move(home)
	await process_frame
	if not s.live.is_empty() or world.lamps.size()!=lamps:
		fail("Completed eviction leak")
		return
	# Rapid departure during partial preparation completes all outstanding work.
	s.prepare_near_ferry(ferry,true)
	world.game.dungeon._move(Cloud.landing())
	if not s.live.has("cloudgrove") or s.prep_root!=null:
		fail("Immediate transfer did not finish pending work")
		return
	if s.live.cloudgrove.root.get_node_or_null("cloudgrove_ecosystem_00")==null or s.live.cloudgrove.root.get_node_or_null("cloudgrove_ecosystem_motes")==null:
		fail("Immediate transfer lost the settlement ecosystem slice")
		return
	world.game.dungeon._move(home)
	await process_frame
	var report:Dictionary={"prepared_children":n,"steps":s.prepared_steps,"peak_step_usec":s.peak_step_usec,"prepared_transition_usec":transition,"cancelled_preparations":s.cancelled_preparations,"loads":s.loads,"unloads":s.unloads}
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/qa/pseries5"))
	var f:=FileAccess.open("res://build/qa/pseries5/prefetch.json",FileAccess.WRITE)
	f.store_string(JSON.stringify(report))
	f.close()
	print("PSERIES_PREFETCH_PASS ",JSON.stringify(report))
	world.queue_free()
	await process_frame
	quit(0)
