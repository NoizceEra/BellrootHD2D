extends SceneTree
## Frame-cost probe at the starting village (what the title screen renders):
##   godot --path . --resolution 1024x768 --script res://tools/start_perf.gd
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	root.size = Vector2i(1024, 768)
	var w: Node = load("res://main.tscn").instantiate()
	root.add_child(w)
	var g: Node = w.game
	g.save_path = "user://start_perf.json"
	g.new_game("bellstaff")
	if w.arrival != null:
		w.arrival.elapsed = 999.0
		w.arrival._process(0.01)
	for k in 3:
		await create_timer(4.0).timeout
		print("STARTPERF t=", (k + 1) * 4, "s draw_calls=", int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)), " prims=", int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)), " objects=", int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)), " nodes=", int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), " vram=", int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576), "MB tex=", int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576), "MB")
	quit()
