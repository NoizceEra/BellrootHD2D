extends SceneTree
const Main=preload("res://main.tscn")
const Cloud=preload("res://scripts/cloudgrove.gd")
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var qa:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if qa.is_empty():
		quit(2)
		return
	OS.set_environment("BELLROOT_WORLD_URL","")
	var world=Main.instantiate()
	root.add_child(world)
	var game=world.game
	game.save_path=qa.path_join("region_save_smoke.json")
	game.new_game("bellstaff")
	game.flags.sky="free"
	game.flags.coins=123
	game.dungeon._move(Cloud.landing())
	game.save_game()
	game.dungeon._move(Vector3(.6,0,1.8))
	if not world.region_stream.live.is_empty() or not game.load_game():
		push_error("Save or eviction failed")
		quit(1)
		return
	await physics_frame
	await physics_frame
	var ok:bool=Cloud.holds(game.player.global_position) and world.region_stream.live.has("cloudgrove") and game.flags.coins==123 and game.flags.sky=="free"
	ok=ok and get_nodes_in_group("cg_free").all(func(n):return n.visible) and not get_nodes_in_group("cg_free").is_empty()
	ok=ok and get_nodes_in_group("cg_tie").all(func(n):return not n.visible)
	print("PSERIES_REGION_SAVE_PASS" if ok else "PSERIES_REGION_SAVE_FAIL")
	world.queue_free()
	await process_frame
	quit(0 if ok else 1)
