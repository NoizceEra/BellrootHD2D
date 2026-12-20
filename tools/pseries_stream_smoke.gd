extends SceneTree
const Main=preload("res://main.tscn")
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var world=Main.instantiate()
	root.add_child(world)
	var stream=world.world_stream
	var first: Dictionary=stream.stats()
	var stages: Dictionary=world.startup_stages.duplicate()
	var eager: bool="--qa-eager-scenery" in OS.get_cmdline_user_args()
	var initial_nodes:=root.get_child_count(true)
	var initial_objects:=int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var initial_memory:=int(Performance.get_monitor(Performance.MEMORY_STATIC))
	if first.active_patches<=0 or (not eager and first.active_patches>=first.registered_patches):
		push_error("Initial stream residency invalid: "+str(first))
		quit(1)
		return
	var original=world.player.position
	# Stream to a distant mainland point, then revisit home. No saved state writes.
	stream.update(Vector3(138,0,33),true)
	var distant: Dictionary=stream.stats()
	stream.update(original,true)
	var returned: Dictionary=stream.stats()
	if not eager and (distant.unloads<=0 or returned.loads<=first.loads or returned.active_patches!=first.active_patches):
		# Hysteresis can retain patches within the larger unload radius.
		if distant.unloads<=0 or returned.loads<=first.loads:
			push_error("Patch eviction/revisit failed")
			quit(1)
			return
	var nodes_after:=int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var report={"mode":"eager" if eager else "stream","captured_unix":Time.get_unix_time_from_system(),"startup_stages_usec":stages,"initial":first,"distant":distant,"returned":returned,"node_count":initial_objects,"static_memory_bytes":initial_memory,"nodes_after_revisit":nodes_after}
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/qa/pseries"))
	var f:=FileAccess.open("res://build/qa/pseries/"+report.mode+".json",FileAccess.WRITE)
	f.store_string(JSON.stringify(report,"  "))
	f.close()
	print("PSERIES_STREAM_PASS ",JSON.stringify(report))
	world.queue_free()
	await process_frame
	quit(0)
