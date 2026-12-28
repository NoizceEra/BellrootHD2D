extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not OS.get_environment("BELLROOT_WORLD_URL").is_empty():
		quit(2)
		return
	var main:Node3D=load("res://main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var game:Node=main.game
	game.save_path=scratch.path_join("follow-qa.json")
	game.new_game("bellstaff")
	var p:Node=game.player
	for e in game.enemies:e.process_mode=Node.PROCESS_MODE_DISABLED
	var tests:Variant=load("res://scripts/tests.gd").new()
	tests.world=main
	tests.game=game
	p.position=Vector3(6.6,0,1.8)
	# Test-only fixed 300fps runtime option, unchanged physics ticks.
	await physics_frame
	await process_frame
	var before:=Engine.get_physics_frames()
	p.toggle_follow("__missing_probe","Missing")
	p.touch_input=Vector2.LEFT
	await tests.frames(3)
	var advanced:=Engine.get_physics_frames()-before
	print("FOLLOW_TIMING_PROBE idle=3 physics=",advanced," stale=",p.follow_id!=""," tick_rate=",Engine.physics_ticks_per_second)
	tests.check(advanced==0 and p.follow_id!="","old idle-frame assertion reproduces stale latch")
	await tests.physics_steps(2)
	tests.check(p.follow_id=="","actual physics clears old latch")
	p.touch_input=Vector2.ZERO
	p.position=Vector3(6.6,0,1.8)
	await tests.party_follow_checks()
	print("FOLLOW_TIMING_PROBE failures=",tests.fails)
	main.process_mode=Node.PROCESS_MODE_DISABLED
	for child in main.find_children("*","AudioStreamPlayer",true,false):
		child.stop()
		child.stream=null
	await create_timer(.25,true,false,true).timeout
	main.queue_free()
	await process_frame
	quit(0 if tests.fails==0 else 1)
