extends SceneTree
## Chimecross from the player camera at several spots. Needs BELLROOT_QA_SAVE_ROOT. -- --dir=<folder>
const WILLOW:=Vector3(-100,0,-75)
const CLOUD:=Vector3(30,0,-170)
const ORIGINS:={"sky":Vector3(30,0,-170),"sky2":Vector3(30,0,-170),"landing":Vector3(-100,0,-75),"quay":Vector3.ZERO,"willow":Vector3(-100,0,-75),"cloud":Vector3(30,0,-170)}
const SETS:={"sky":{"academy":Vector3(128,0,22),"lens":Vector3(108,0,22),"convoc":Vector3(128,0,39),"library":Vector3(168,0,22),"commons":Vector3(190,0,22),"harbor":Vector3(216,0,22)},"sky2":{"hanging":Vector3(216,0,40),"royal":Vector3(244,0,22),"festival":Vector3(244,0,40),"silkwind":Vector3(270,0,22),"observ":Vector3(0,0,-47),"silver":Vector3(99,0,-1)},"landing":{"a":Vector3(0,0,17),"b":Vector3(-6,0,16),"c":Vector3(6,0,16)},"quay":{"a":Vector3(-6,0,3),"b":Vector3(-10,0,6),"c":Vector3(-3,0,8)},"cloud":{"landing":Vector3(0,0,15),"market_s":Vector3(0,0,-1),"market_n":Vector3(0,0,-9),"market_w":Vector3(-9,0,-5),"court":Vector3(0,0,-27),"netters":Vector3(-28,0,-5),"netters_e":Vector3(-22,0,-8),"garden":Vector3(28,0,-5),"garden_n":Vector3(28,0,-10)},"willow":{"centre":Vector3(0,0,0),"east":Vector3(12,0,0),"west":Vector3(-12,0,0),"north":Vector3(0,0,-11),"south":Vector3(0,0,10),"festival":Vector3(4.6,0,11),"market":Vector3(-12,0,3.8),"ne":Vector3(10,0,-9),"sw":Vector3(-11,0,10),"edge_w":Vector3(-13,0,-9),"edge_e":Vector3(13,0,8)}}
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
	var spots:Dictionary=SPOTS
	var origin:=Vector3.ZERO
	var tag:=""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--set="):
			tag=a.substr(6)
			spots=SETS[tag]
			origin=ORIGINS[tag]
	for k in spots:
		g.player.global_position=origin+spots[k]
		g.player.velocity=Vector3.ZERO
		await create_timer(2.6 if tag!="" else 1.6).timeout
		root.get_texture().get_image().save_png(dir.path_join("tour_%s%s.png"%[tag,k]))
	print("TOUR done")
	quit()
