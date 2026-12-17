extends SceneTree
## Chimecross from the player camera at several spots. Needs BELLROOT_QA_SAVE_ROOT. -- --dir=<folder>
const SPOTS:={"centre":Vector3(-8,0,0),"north":Vector3(-8,0,-12),"nw":Vector3(-16,0,-11),"west":Vector3(-17,0,2),"sw":Vector3(-14,0,9),"south":Vector3(-8,0,12),"east":Vector3(1,0,2)}
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var save:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	var dir:=save
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--dir="):dir=a.substr(6)
	root.size=Vector2i(1280,720)
	var w:Node=load("res://main.tscn").instantiate()
	root.add_child(w)
	var g:Node=w.game
	g.save_path=save.path_join("village_tour.json")
	g.new_game("bellstaff")
	if w.arrival!=null:
		w.arrival.elapsed=999.0
		w.arrival._process(0.01)
	g.hud.visible=false
	await create_timer(1.0).timeout
	for k in SPOTS:
		g.player.global_position=SPOTS[k]
		g.player.velocity=Vector3.ZERO
		await create_timer(1.6).timeout
		root.get_texture().get_image().save_png(dir.path_join("tour_%s.png"%k))
	print("TOUR done")
	quit()
