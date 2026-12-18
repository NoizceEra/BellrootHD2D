extends SceneTree
## Chapter I hedge gap in the live world. Needs BELLROOT_QA_SAVE_ROOT. Run: -- --out=<png>
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var dir:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	root.size=Vector2i(1280,720)
	var w:Node=load("res://main.tscn").instantiate()
	root.add_child(w)
	var g:Node=w.game
	g.save_path=dir.path_join("hedge_gap_visual.json")
	g.new_game("bellstaff")
	if w.arrival!=null:
		w.arrival.elapsed=999.0
		w.arrival._process(0.01)
	await create_timer(1.0).timeout
	var C1=preload("res://scripts/chapter_one.gd")
	var out:="hedge_gap.png"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):out=a.substr(6)
	g.flags.done=true
	g.update_world()
	g.player.global_position=C1.PEEK+Vector3(0.0,0.0,1.4)
	g.player.velocity=Vector3.ZERO
	await create_timer(1.5).timeout
	print("prompt: ",C1.prompt(g)," at ",g.player.global_position)
	root.get_texture().get_image().save_png(out)
	quit()
