extends SceneTree
## First-run flow screenshots: title, calling select, the village at start, Wren's first talk. Needs BELLROOT_QA_SAVE_ROOT. -- --dir=<folder>
func _initialize()->void:
	call_deferred("_run")
func _shot(dir:String,name:String)->void:
	root.get_texture().get_image().save_png(dir.path_join(name+".png"))
func _run()->void:
	var save:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	var dir:=save
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--dir="):dir=a.substr(6)
	root.size=Vector2i(1280,720)
	var w:Node=load("res://main.tscn").instantiate()
	root.add_child(w)
	var g:Node=w.game
	g.save_path=save.path_join("early_visual.json")
	await create_timer(1.5).timeout
	_shot(dir,"1_title")
	g.hud.show_select()
	await create_timer(1.0).timeout
	_shot(dir,"2_select")
	g.hud.select_panel.visible=false
	g.new_game("bellstaff")
	if w.arrival!=null:
		w.arrival.elapsed=999.0
		w.arrival._process(0.01)
	await create_timer(1.5).timeout
	_shot(dir,"3_village")
	g._talk_wren()
	await create_timer(0.6).timeout
	_shot(dir,"4_wren_first")
	g.hud.dialog_panel.visible=false
	print("EARLY_VISUAL done")
	quit()
